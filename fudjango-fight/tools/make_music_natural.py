"""Músicas dos países com som de instrumentos de verdade (5.9.16).

As notas são escritas aqui (melodias originais, sorteadas por melody_from do make_music.py) e tocadas
com o soundfont FluidR3_GM (Frank Wen, licença MIT: pode ser usado em jogo vendido) pelo FluidSynth (LGPL,
só usado aqui para gravar; não vai no jogo). Cada nota tem pequenas variações de tempo e de força, como
um músico tocando, e um pouco de sala (reverb). O soundfont NÃO vai no APK: só os OGG prontos.

Precisa: fluidsynth, o arquivo FluidR3_GM.sf2 (pacote fluid-soundfont-gm), python3 com numpy e mido.
Saída: assets/audio/music_<pais>.ogg (loop sem emenda). Uso: python3 tools/make_music_natural.py [nomes...]
"""
import os, subprocess, sys, tempfile, wave
import numpy as np
import mido

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_music import melody_from, chord_notes, m, OUT, SR  # noqa: E402

SF2 = os.environ.get("SF2", "/usr/share/sounds/sf2/FluidR3_GM.sf2")
TPB = 480

# programas General MIDI (começando do 0)
NYLON, STEEL, GUIT_LIMPA, GUIT_ABAFADA = 24, 25, 27, 28
BAIXO_ACUSTICO, BAIXO_DEDO = 32, 33
VIOLINO, CORDAS, PIZZ = 40, 48, 45
TROMPETE, ACORDEAO, GAITA, ORGAO = 56, 21, 22, 16
FLAUTA, SITAR, SHANAI = 73, 104, 111

# percussão (canal 10)
BUMBO, ARO, CAIXA, PALMA, CHIMBAL, CHIMBAL_ABERTO = 36, 37, 38, 39, 42, 46
PANDEIRO, BONGO_AGUDO, BONGO_GRAVE = 54, 60, 61
CONGA_ABAFADA, CONGA_AGUDA, CONGA_GRAVE, MARACA, CLAVES = 62, 63, 64, 70, 75


class Musica:
    """Junta as notas de um loop. Os tempos são em batidas; o loop tem bars*4 batidas."""

    def __init__(self, nome, bpm, bars, seed):
        self.nome, self.bpm, self.bars = nome, bpm, bars
        self.len = bars * 4
        self.rng = np.random.default_rng(seed)
        self.notas = []        # (inicio, canal, nota, forca, duracao)
        self.canais = {}       # canal -> (programa, volume, pan, reverb)

    def canal(self, ch, prog, vol=100, pan=64, rev=40):
        self.canais[ch] = (prog, vol, pan, rev)

    def n(self, beat, ch, nota, forca, dur, solto=0.012):
        """uma nota com variação humana: um pouco antes/depois do tempo e mais forte/fraca"""
        b = beat + self.rng.normal(0, solto)
        f = int(np.clip(forca + self.rng.normal(0, 6), 12, 127))
        d = max(0.05, dur * self.rng.uniform(0.92, 1.0))
        self.notas.append((b, ch, int(nota), f, d))

    def acorde(self, beat, ch, notas, forca, dur, rasgo=0.03, sobe=True):
        """acorde tocado como no violão: uma corda depois da outra"""
        ordem = notas if sobe else list(reversed(notas))
        for i, nt in enumerate(ordem):
            self.n(beat + i * rasgo, ch, nt, forca - i * 3, dur, 0.008)

    def bateria(self, beat, nota, forca, solto=0.006):
        self.n(beat, 9, nota, forca, 0.2, solto)

    # ------------------------------------------------------------ gravação
    def _midi(self, path, vezes):
        mid = mido.MidiFile(ticks_per_beat=TPB)
        tr = mido.MidiTrack(); mid.tracks.append(tr)
        tr.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(self.bpm), time=0))
        ev = []
        for ch, (prog, vol, pan, rev) in self.canais.items():
            if ch != 9:
                ev.append((0, 0, mido.Message("program_change", channel=ch, program=prog)))
            for cc, v in ((7, vol), (10, pan), (91, rev), (93, 8)):
                ev.append((0, 0, mido.Message("control_change", channel=ch, control=cc, value=v)))
        for k in range(vezes):
            off = k * self.len
            for (b, ch, nt, f, d) in self.notas:
                t0 = max(0, int(round((b + off) * TPB)))
                ev.append((t0, 2, mido.Message("note_on", channel=ch, note=nt, velocity=f)))
                ev.append((t0 + int(d * TPB), 1, mido.Message("note_off", channel=ch, note=nt, velocity=0)))
        end = int((vezes * self.len + 8) * TPB)
        ev.append((end, 3, mido.Message("control_change", channel=0, control=121, value=0)))
        ev.sort(key=lambda e: (e[0], e[1]))
        now = 0
        for t, _, msg in ev:
            tr.append(msg.copy(time=t - now)); now = t
        mid.save(path)

    def render(self):
        """grava 3 voltas e corta a do meio: o fim do loop emenda certinho no começo (o eco já está lá)"""
        with tempfile.TemporaryDirectory() as tmp:
            mp, wp = os.path.join(tmp, "m.mid"), os.path.join(tmp, "m.wav")
            self._midi(mp, 3)
            subprocess.run(["fluidsynth", "-ni", "-q", "-g", "0.6", "-r", str(SR), "-F", wp,
                            "-o", "synth.reverb.room-size=0.55", "-o", "synth.reverb.level=0.8",
                            "-o", "synth.reverb.damp=0.35", "-o", "synth.reverb.width=0.9",
                            "-o", "synth.chorus.active=1", SF2, mp], check=True)
            w = wave.open(wp); ch = w.getnchannels()
            x = np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(np.float64).reshape(-1, ch) / 32768
            w.close()
        L = int(round(self.len * 60 / self.bpm * SR))
        x = x[L:2 * L]
        x = x / (np.abs(x).max() + 1e-9)
        x = np.tanh(x * 1.3) / np.tanh(1.3) * 0.93     # segura os picos sem achatar
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
            tmpw = f.name
        o = wave.open(tmpw, "wb"); o.setnchannels(2); o.setsampwidth(2); o.setframerate(SR)
        o.writeframes((x * 32767).astype("<i2").tobytes()); o.close()
        os.makedirs(OUT, exist_ok=True)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmpw, "-c:a", "libvorbis", "-q:a", "3",
                        os.path.join(OUT, self.nome + ".ogg")], check=True)
        os.remove(tmpw)


def melodia(s, ch, key, escala, prog, semente, densidade, inicio=0, ornamento=False, forca=92, alto=10, oitava=12):
    """melodia original; frase com começo mais fraco, meio mais forte; notas longas ganham apojatura"""
    for deg, p, d in melody_from(escala, prog, s.bars, semente, density=densidade, high=alto):
        if p < inicio:
            continue
        nota = key + oitava + deg
        arco = 1 - abs(((p % 16) / 16) - 0.55)
        f = forca * (0.82 + 0.25 * arco)
        if ornamento and d >= 1 and s.rng.random() < 0.5:
            s.n(p - 0.12, ch, nota + (1 if (deg % 12) in escala and ((deg + 1) % 12) in escala else 2), f * 0.7, 0.12, 0.004)
        s.n(p, ch, nota, f, d * 0.97)


# ================================================================== países
def egito():
    s = Musica("music_egito", 132, 32, 101); key = m("D", 3)
    hijaz = [0, 1, 4, 5, 7, 8, 10]
    prog = [(key, "M"), (key, "M"), (key + 1, "M"), (key - 2, "m")]
    s.canal(0, SHANAI, 104, 70, 50)          # mizmar
    s.canal(1, NYLON, 96, 44, 35)            # oud
    s.canal(2, CORDAS, 70, 84, 70)           # cordas
    s.canal(3, BAIXO_ACUSTICO, 100, 64, 20)
    s.canal(9, 0, 110, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        # darbuka no ritmo maqsum: DUM tek . tek DUM . tek tek
        for p, nt, f in ((0, CONGA_GRAVE, 112), (0.5, BONGO_AGUDO, 84), (1.5, BONGO_AGUDO, 92), (2, CONGA_GRAVE, 104),
                         (3, BONGO_AGUDO, 94), (3.5, CONGA_ABAFADA, 70)):
            s.bateria(B + p, nt, f)
        if b % 2:
            for p in (3.25, 3.75): s.bateria(B + p, BONGO_AGUDO, 60)
        for p in (1, 3): s.bateria(B + p, PANDEIRO, 66)       # riq
        if b >= 4:
            s.bateria(B, BUMBO, 90); s.bateria(B + 2, BUMBO, 80)
            if b % 4 == 3: s.bateria(B + 3, PALMA, 70)
        # oud: ostinato na escala
        for e, iv in enumerate([0, 0, 7, 0, 8, 7, 5, 4]):
            s.n(B + e * 0.5, 1, key + iv + (12 if b % 8 >= 4 else 0), 78 if e % 2 else 92, 0.45)
        if b % 2 == 0:
            for nt in chord_notes(r + 12, k): s.n(B, 2, nt, 58, 7.8, 0.02)
        s.n(B, 3, r - 12, 96, 1.8); s.n(B + 2, 3, r - 5, 86, 1.6)
    melodia(s, 0, key, hijaz, prog, 21, 0.75, inicio=16, ornamento=True, alto=11)
    s.render()


def india():
    s = Musica("music_india", 120, 32, 202); key = m("C#", 3)
    bhairav = [0, 1, 4, 5, 7, 8, 11]
    prog = [(key, "5"), (key, "5"), (key + 1, "5"), (key, "5")]
    s.canal(0, SITAR, 112, 58, 45)
    s.canal(1, FLAUTA, 92, 76, 60)          # bansuri
    s.canal(2, SITAR, 60, 64, 70)            # tanpura (bordão)
    s.canal(3, BAIXO_ACUSTICO, 82, 64, 25)
    s.canal(9, 0, 112, 64, 30)
    for b in range(32):
        B = b * 4
        for p, nt in ((0, key - 5), (1, key), (2, key), (3, key - 12)):   # Pa Sa Sa Sa (tanpura)
            s.n(B + p, 2, nt, 60, 1.9, 0.03)
        # tabla: dha dhin dhin dha | dha dhin dhin dha (teental em colcheias)
        for e, (bay, dayan, f) in enumerate([(1, CONGA_AGUDA, 100), (0, BONGO_AGUDO, 72), (1, CONGA_ABAFADA, 84),
                                             (0, BONGO_AGUDO, 70), (1, CONGA_AGUDA, 96), (1, CONGA_ABAFADA, 82),
                                             (0, BONGO_GRAVE, 74), (0, BONGO_AGUDO, 66)]):
            if bay: s.bateria(B + e * 0.5, CONGA_GRAVE, f - 6)
            s.bateria(B + e * 0.5, dayan, f)
        if b % 4 == 3:
            for e in range(4): s.bateria(B + 2 + e * 0.25, BONGO_AGUDO, 60 + e * 10)
        if b >= 8:
            s.n(B, 3, key - 12, 90, 1.5); s.n(B + 2.5, 3, key - 5, 76, 1.2)
    # sitar nas partes A, bansuri nas partes B (8 compassos cada)
    for deg, p, d in melody_from(bhairav, prog, 32, 33, density=0.8, high=11):
        parte = (p // 32) % 4
        ch = 1 if parte == 2 else 0
        nota = key + 12 + deg + (12 if ch == 1 else 0)
        f = 88 + 14 * (1 - abs(((p % 16) / 16) - 0.5))
        if ch == 0 and d >= 1 and s.rng.random() < 0.5:
            s.n(p - 0.1, 0, nota - 1 if ((deg - 1) % 12) in bhairav else nota - 2, f * 0.6, 0.1, 0.004)   # meend (deslize)
        s.n(p, ch, nota, f, d * (1.3 if ch == 0 else 0.97))
    s.render()


def mexico():
    s = Musica("music_mexico", 144, 32, 303); key = m("A", 3)
    prog = [(key, "m"), (key - 2, "M"), (key - 4, "M"), (key - 5, "7")]   # Am G F E
    harm = [0, 2, 3, 5, 7, 8, 11]
    s.canal(0, TROMPETE, 104, 50, 45)
    s.canal(1, TROMPETE, 94, 82, 45)
    s.canal(2, VIOLINO, 92, 70, 60)
    s.canal(3, BAIXO_ACUSTICO, 110, 64, 20)  # guitarrón
    s.canal(4, NYLON, 92, 36, 35)            # vihuela
    s.canal(5, STEEL, 78, 96, 35)            # violão
    s.canal(9, 0, 100, 64, 25)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        s.n(B, 3, r - 12, 104, 0.9); s.n(B + 2, 3, r - 5, 92, 0.9)          # guitarrón: bum
        if b % 2: s.n(B + 3.5, 3, r - 13 if k == "m" else r - 14, 80, 0.45)  # passagem
        for p in (1, 3, 1.5, 3.5):                                          # vihuela: tchá
            s.acorde(B + p, 4, chord_notes(r + 12, k), 84 if p in (1, 3) else 64, 0.35, 0.018, p in (1, 3))
        for p in (0, 2):
            s.acorde(B + p + 0.5, 5, chord_notes(r, k) + [r + 12], 62, 0.8, 0.025)
        for e in range(8): s.bateria(B + e * 0.5, MARACA, 72 if e % 2 else 52)
        for p in (0, 1, 2.5): s.bateria(B + p, CLAVES, 76)
        if b >= 4:
            s.bateria(B, BUMBO, 88); s.bateria(B + 2, BUMBO, 76)
    # violinos nas partes A, os dois trompetes em terças nas partes B e no fim
    for deg, p, d in melody_from(harm, prog, 32, 44, density=0.75):
        nota = key + 12 + deg
        f = 86 + 14 * (1 - abs(((p % 16) / 16) - 0.5))
        if (p // 32) % 4 in (1, 3):
            s.n(p, 0, nota, f, d * 0.9)
            s.n(p, 1, nota + (4 if (deg % 12) in (0, 5, 7) else 3), f - 8, d * 0.9)
        else:
            s.n(p, 2, nota + 12, f, d)
            s.n(p, 2, nota, f - 14, d)
    s.render()


def jamaica():
    s = Musica("music_jamaica", 84, 24, 404); key = m("G", 3)
    prog = [(key, "m"), (key + 5, "m"), (key + 3, "M"), (key + 5, "m")]
    s.canal(0, GAITA, 98, 74, 50)            # escaleta
    s.canal(1, GUIT_ABAFADA, 86, 92, 45)     # skank
    s.canal(2, ORGAO, 70, 40, 45)            # bubble
    s.canal(3, BAIXO_DEDO, 118, 64, 15)
    s.canal(9, 0, 110, 64, 35)
    swing = 0.08
    for b in range(24):
        r, k = prog[b % 4]; B = b * 4
        # one drop: bumbo e aro juntos no 3
        s.bateria(B + 2, BUMBO, 112); s.bateria(B + 2, ARO, 96)
        if b % 4 == 3: s.bateria(B + 3.5 + swing, ARO, 70)
        for e in range(8):
            s.bateria(B + e * 0.5 + (swing if e % 2 else 0), CHIMBAL, 78 if e % 2 == 0 else 56)
        if b % 8 == 7: s.bateria(B + 3.5 + swing, CHIMBAL_ABERTO, 70)
        for p in (1, 3):                                       # skank no 2 e no 4
            s.acorde(B + p, 1, chord_notes(r + 12, k) + [r + 24], 92, 0.22, 0.006, False)
        for p in (0.5, 1.5, 2.5, 3.5):                         # órgão no contratempo
            s.acorde(B + p + swing, 2, chord_notes(r, k), 62, 0.2, 0.004)
        for p, off, d in ((0, 0, 0.9), (1, 7, 0.4), (1.5, 10, 0.45), (2.5, 12, 0.4), (3, 7, 0.7)):
            s.n(B + p + (swing if p % 1 else 0), 3, r - 12 + off, 104, d)
    melodia(s, 0, key, [0, 3, 5, 7, 10], prog, 55, 0.6, inicio=16, forca=96, alto=9)
    s.render()


ALL = {"music_egito": egito, "music_india": india, "music_mexico": mexico, "music_jamaica": jamaica}

if __name__ == "__main__":
    for nome in (sys.argv[1:] or ALL.keys()):
        ALL[nome](); print(nome)
