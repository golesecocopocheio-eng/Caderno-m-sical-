package br.bar.clanmusicstudio;

import android.Manifest;
import android.content.Context;
import android.content.pm.PackageManager;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;

import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;

import java.io.File;

/** Gravação nativa em WAV/PCM com baixa latência (Oboe) para o Clan Music Studio. */
@CapacitorPlugin(name = "MotorAudio", permissions = {
        @Permission(strings = {Manifest.permission.RECORD_AUDIO}, alias = "microfone")
})
public class MotorAudioPlugin extends Plugin {
    private final Handler h = new Handler(Looper.getMainLooper());
    private boolean gravando = false, pausado = false;
    private File arquivo;
    private AudioFocusRequest foco;
    private AudioManager am;
    private final Runnable relogio = new Runnable() {
        @Override public void run() {
            if (!gravando) return;
            float[] n = MotorGravador.nivel();
            JSObject o = new JSObject();
            o.put("pico", n[0]); o.put("rms", n[1]); o.put("seg", n[2]); o.put("estado", pausado ? "pausado" : "gravando");
            notifyListeners("nivel", o);
            if (n[3] > 0.5f) {
                JSObject e = new JSObject(); e.put("motivo", "O microfone foi desligado pelo Android. O que já foi gravado está guardado.");
                notifyListeners("erro", e);
                return;
            }
            h.postDelayed(this, 40);
        }
    };

    private File pasta() {
        File d = new File(getContext().getFilesDir(), "gravacoes");
        if (!d.exists()) d.mkdirs();
        return d;
    }

    private final AudioManager.OnAudioFocusChangeListener focoOuvinte = new AudioManager.OnAudioFocusChangeListener() {
        @Override public void onAudioFocusChange(int mudanca) {
            if (!gravando) return;
            if (mudanca == AudioManager.AUDIOFOCUS_LOSS || mudanca == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) {
                pausar("outro app ou uma chamada usou o áudio");
            }
        }
    };

    private void pausar(String motivo) {
        if (!gravando || pausado) return;
        pausado = true; MotorGravador.pausar(true);
        JSObject o = new JSObject(); o.put("motivo", motivo);
        notifyListeners("interrompido", o);
    }

    @PluginMethod
    public void info(PluginCall call) {
        Context c = getContext(); AudioManager a = (AudioManager) c.getSystemService(Context.AUDIO_SERVICE);
        JSObject o = new JSObject();
        o.put("modelo", Build.MANUFACTURER + " " + Build.MODEL); o.put("android", Build.VERSION.SDK_INT);
        o.put("taxaSaida", a.getProperty(AudioManager.PROPERTY_OUTPUT_SAMPLE_RATE));
        o.put("quadrosPorBuffer", a.getProperty(AudioManager.PROPERTY_OUTPUT_FRAMES_PER_BUFFER));
        PackageManager pm = c.getPackageManager();
        o.put("baixaLatencia", pm.hasSystemFeature(PackageManager.FEATURE_AUDIO_LOW_LATENCY));
        o.put("pro", pm.hasSystemFeature(PackageManager.FEATURE_AUDIO_PRO));
        o.put("microfone", getPermissionState("microfone").toString());
        call.resolve(o);
    }

    @PluginMethod
    public void iniciar(PluginCall call) {
        if (getPermissionState("microfone") != com.getcapacitor.PermissionState.GRANTED) {
            requestPermissionForAlias("microfone", call, "aposPermissao");
            return;
        }
        comecar(call);
    }

    @PermissionCallback
    private void aposPermissao(PluginCall call) {
        if (getPermissionState("microfone") == com.getcapacitor.PermissionState.GRANTED) comecar(call);
        else call.reject("permissao", "NotAllowedError");
    }

    private void comecar(PluginCall call) {
        if (gravando) { call.reject("Já está gravando."); return; }
        am = (AudioManager) getContext().getSystemService(Context.AUDIO_SERVICE);
        try {
            if (Build.VERSION.SDK_INT >= 26) {
                foco = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE)
                        .setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                        .setOnAudioFocusChangeListener(focoOuvinte).build();
                am.requestAudioFocus(foco);
            } else {
                am.requestAudioFocus(focoOuvinte, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE);
            }
        } catch (Exception e) { /* segue sem foco */ }
        arquivo = new File(pasta(), "rec-" + System.currentTimeMillis() + ".wav");
        if (!MotorGravador.abrir(arquivo.getAbsolutePath())) {
            soltarFoco();
            call.reject("Não consegui abrir o microfone.", "NotReadableError");
            return;
        }
        gravando = true; pausado = false;
        h.post(relogio);
        JSObject o = new JSObject();
        try { o = new JSObject(MotorGravador.info()); } catch (Exception e) { /* sem detalhes */ }
        o.put("arquivo", arquivo.getName());
        call.resolve(o);
    }

    @PluginMethod
    public void pausar(PluginCall call) { pausar("pausado por você"); call.resolve(); }

    @PluginMethod
    public void continuar(PluginCall call) {
        if (gravando && pausado) { pausado = false; MotorGravador.pausar(false); }
        call.resolve();
    }

    @PluginMethod
    public void parar(PluginCall call) {
        if (!gravando) { call.reject("Não está gravando."); return; }
        gravando = false; h.removeCallbacks(relogio);
        long[] r = MotorGravador.parar(); soltarFoco();
        JSObject o = new JSObject();
        o.put("arquivo", arquivo.getName()); o.put("quadros", r[0]); o.put("taxa", r[1]); o.put("perdidos", r[2]);
        o.put("duracao", r[1] > 0 ? (double) r[0] / (double) r[1] : 0);
        o.put("bytes", arquivo.length());
        call.resolve(o);
    }

    /** Gravações que ficaram no aparelho (por exemplo, se o app fechou no meio). */
    @PluginMethod
    public void listar(PluginCall call) {
        JSArray l = new JSArray(); File[] fs = pasta().listFiles();
        if (fs != null) for (File f : fs) {
            if (!f.getName().endsWith(".wav") || (gravando && arquivo != null && f.equals(arquivo))) continue;
            JSObject o = new JSObject(); o.put("arquivo", f.getName()); o.put("bytes", f.length()); o.put("em", f.lastModified()); l.put(o);
        }
        JSObject r = new JSObject(); r.put("itens", l); call.resolve(r);
    }

    @PluginMethod
    public void caminho(PluginCall call) {
        String n = call.getString("arquivo", "");
        if (n.contains("/") || n.contains("..")) { call.reject("nome inválido"); return; }
        JSObject o = new JSObject(); o.put("caminho", new File(pasta(), n).getAbsolutePath()); call.resolve(o);
    }

    @PluginMethod
    public void apagar(PluginCall call) {
        String n = call.getString("arquivo", "");
        if (n.contains("/") || n.contains("..")) { call.reject("nome inválido"); return; }
        File f = new File(pasta(), n); if (f.exists()) f.delete();
        call.resolve();
    }

    private void soltarFoco() {
        try { if (am == null) return; if (Build.VERSION.SDK_INT >= 26 && foco != null) am.abandonAudioFocusRequest(foco); else am.abandonAudioFocus(focoOuvinte); } catch (Exception e) { /* nada */ }
    }

    /** O Android silencia o microfone de um app em segundo plano: pausamos e avisamos. */
    @Override
    protected void handleOnPause() {
        super.handleOnPause();
        if (gravando) pausar("o app foi para o segundo plano");
    }
}
