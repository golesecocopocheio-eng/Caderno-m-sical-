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
        self.curvas = []       # (inicio, canal, valor do pitch bend)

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

    def desliza(self, beat, ch, nota, forca, dur, de=-1.0, tempo=0.15):
        """nota que começa um pouco abaixo (de = semitons) e escorrega até o lugar (pitch bend de +-2)"""
        passos = 6
        for i in range(passos + 1):
            v = int(8191 * (de / 2) * (1 - i / passos))
            self.curvas.append((beat - 0.01 + tempo * i / passos, ch, max(-8192, min(8191, v))))
        self.n(beat, ch, nota, forca, dur, 0.004)

    def tremolo(self, beat, ch, nota, forca, dur, passo=0.125):
        """a mesma nota repetida rápido (bandolim, buzuki)"""
        k = 0
        while k * passo < dur - 0.01:
            self.n(beat + k * passo, ch, nota, forca * (1.0 if k == 0 else 0.78), passo * 1.05, 0.006)
            k += 1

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
            for (b, ch, v) in self.curvas:
                ev.append((max(0, int(round((b + off) * TPB))), 0, mido.Message("pitchwheel", channel=ch, pitch=v)))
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


# ------------------------------------------------------------------ mais instrumentos e ajudantes (5.9.16)
PIANO, VIBRAFONE, MARIMBA, XILOFONE, SINOS, SALTERIO = 0, 11, 12, 13, 14, 15
BANDONEON, GUIT_JAZZ, BAIXO_FRETLESS, VIOLONCELO, HARPA = 23, 26, 35, 42, 46
CORO, TROMBONE, METAIS, CLARINETE, OBOE, FAGOTE = 52, 57, 61, 71, 68, 70
FLAUTA_PA, APITO, OCARINA, BANJO, KOTO, KALIMBA, RABECA, AGOGO_MEL, TAIKO = 75, 78, 79, 105, 107, 108, 110, 113, 116
PRATO, CONDUCAO, CHOCALHO_VACA, TIMBAL_AGUDO, TIMBAL_GRAVE = 49, 51, 56, 65, 66
AGOGO_AGUDO, AGOGO_GRAVE, CABACA, GUIRO, BLOCO_AGUDO, BLOCO_GRAVE, TRIANGULO = 67, 68, 69, 73, 76, 77, 81
SURDO_TOM, TOM_MEDIO = 41, 45


def kit(s, B, forte=1.0, caixa=True, chimbal=True):
    """bateria leve por baixo, para manter a energia de luta"""
    s.bateria(B, BUMBO, 96 * forte); s.bateria(B + 2, BUMBO, 86 * forte)
    if caixa:
        s.bateria(B + 1, CAIXA, 84 * forte); s.bateria(B + 3, CAIXA, 88 * forte)
    if chimbal:
        for e in range(8): s.bateria(B + e * 0.5, CHIMBAL, (66 if e % 2 == 0 else 48) * forte)


def mel(s, key, escala, prog, semente, dens, canais, inicio=0, alto=10, forca=92, orn=None, oitavas=None, terca=None):
    """melodia original dividida em partes de 8 compassos (A A B A); cada parte num instrumento.
    canais: lista de canais por parte; orn: canais que ganham apojatura/deslize; terca: canal que dobra em terça"""
    oitavas = oitavas or {}
    for deg, p, d in melody_from(escala, prog, s.bars, semente, density=dens, high=alto):
        if p < inicio:
            continue
        ch = canais[int(p // 32) % len(canais)]
        nota = key + 12 + deg + oitavas.get(ch, 0)
        f = forca * (0.84 + 0.22 * (1 - abs(((p % 16) / 16) - 0.55)))
        if orn and ch in orn and d >= 1 and s.rng.random() < 0.45:
            if orn[ch] == "desliza":
                s.desliza(p, ch, nota, f, d * 0.97, -1.0 if s.rng.random() < 0.6 else -2.0)
                continue
            s.n(p - 0.12, ch, nota + 2, f * 0.7, 0.12, 0.004)
        if orn and ch in orn and orn[ch] == "tremolo" and d >= 1:
            s.tremolo(p, ch, nota, f, d)
        else:
            s.n(p, ch, nota, f, d * 0.97)
        if terca is not None and ch in terca:
            s.n(p, terca[ch], nota + (4 if (deg % 12) in (0, 5, 7) else 3), f - 10, d * 0.95)


def maldivas():
    # boduberu: tambores grandes de mão que vão acelerando, palmas e coro
    s = Musica("music_maldivas", 128, 32, 501); key = m("D", 3)
    prog = [(key, "M"), (key + 5, "M"), (key + 7, "M"), (key + 5, "M")]
    s.canal(0, FLAUTA_PA, 100, 56, 55); s.canal(1, MARIMBA, 92, 80, 45)
    s.canal(2, CORO, 66, 64, 75); s.canal(3, BAIXO_ACUSTICO, 96, 64, 20); s.canal(4, TAIKO, 92, 64, 30)
    s.canal(9, 0, 110, 64, 35)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        intens = 0.75 + 0.25 * ((b % 8) / 7)
        for e in range(8):
            s.bateria(B + e * 0.5, CONGA_GRAVE if e in (0, 3, 6) else CONGA_AGUDA, (104 if e in (0, 3, 6) else 78) * intens)
        for e in range(16):
            if e % 4 == 2 or (b % 8 >= 6 and e % 2): s.bateria(B + e * 0.25, BONGO_AGUDO, 64 * intens)
        s.n(B, 4, key - 12, 90 * intens, 1.5); s.n(B + 1.5, 4, key - 12, 70 * intens, 1)
        for p in (1, 3): s.bateria(B + p, PALMA, 74)
        if b % 2 == 0:
            for nt in chord_notes(r + 12, k): s.n(B, 2, nt, 56, 7.8, 0.02)
        s.n(B, 3, r - 12, 96, 1.4); s.n(B + 1.5, 3, r - 12, 76, 0.4); s.n(B + 2, 3, r - 5, 88, 1.4)
        for e in range(4): s.n(B + e + 0.5, 1, chord_notes(r + 12, k)[e % 3], 66, 0.4)
    mel(s, key, [0, 2, 4, 7, 9], prog, 61, 0.7, [0, 0, 1, 0], inicio=16, orn={0: "apoj"}, oitavas={1: 12})
    s.render()


def grecia():
    # sirtaki: buzuki em trêmolo, saltério, clarinete grego, bum-tchá do baixo e acordes
    s = Musica("music_grecia", 140, 32, 502); key = m("D", 3)
    prog = [(key, "m"), (key, "m"), (key + 5, "m"), (key + 7, "7")]
    harm = [0, 2, 3, 5, 7, 8, 11]
    s.canal(0, STEEL, 108, 50, 45); s.canal(1, CLARINETE, 98, 78, 50); s.canal(2, SALTERIO, 84, 30, 50)
    s.canal(3, BAIXO_ACUSTICO, 104, 64, 20); s.canal(4, NYLON, 84, 90, 35); s.canal(9, 0, 100, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for i in range(4):
            if i % 2 == 0: s.n(B + i, 3, r - 12 if i == 0 else r - 5, 100, 0.8)
            else: s.acorde(B + i, 4, chord_notes(r + 12, k), 82, 0.4, 0.012)
        for e in range(8): s.n(B + e * 0.5, 2, chord_notes(r + 12, k)[(e * 2) % 3] + (12 if e > 4 else 0), 60, 0.4)
        s.bateria(B, BUMBO, 90); s.bateria(B + 2, BUMBO, 80)
        for p in (1, 3): s.bateria(B + p, PANDEIRO, 80)
        for p in (0.5, 1.5, 2.5, 3.5): s.bateria(B + p, CHIMBAL, 52)
    mel(s, key, harm, prog, 72, 0.8, [0, 1, 0, 1], alto=11, orn={0: "tremolo", 1: "apoj"})
    s.render()


def tailandia():
    # piphat: ranat (xilofone), khim (saltério), pi (oboé), ching (pratinhos) e tambores
    s = Musica("music_tailandia", 124, 32, 503); key = m("F", 3)
    pent = [0, 2, 4, 7, 9]
    prog = [(key, "5"), (key + 7, "5"), (key + 5, "5"), (key + 7, "5")]
    s.canal(0, OBOE, 98, 70, 50); s.canal(1, XILOFONE, 92, 44, 45); s.canal(2, SALTERIO, 80, 86, 50)
    s.canal(3, BAIXO_ACUSTICO, 84, 64, 20); s.canal(9, 0, 104, 64, 35)
    for b in range(32):
        r, _ = prog[b % 4]; B = b * 4
        for p in (0, 1, 2, 3): s.bateria(B + p, TRIANGULO, 80 if p % 2 else 58)            # ching
        for p in (0.5, 1.5, 2.5, 3.5): s.bateria(B + p, CHIMBAL_ABERTO if p == 3.5 else CHIMBAL, 50)   # chap
        for p, nt, f in ((0, CONGA_GRAVE, 100), (1.5, CONGA_AGUDA, 80), (2, CONGA_GRAVE, 90), (2.75, CONGA_ABAFADA, 66), (3, CONGA_AGUDA, 84)):
            s.bateria(B + p, nt, f)
        for e in range(8):    # ranat: escala em colcheias, oitavada
            nt = key + 12 + pent[(e + b) % 5] + (12 if (e // 4 + b) % 2 else 0)
            s.n(B + e * 0.5, 1, nt, 70 if e % 2 else 82, 0.45)
            s.n(B + e * 0.5, 1, nt + 12, 54, 0.45)
        for e in range(4): s.n(B + e + 0.25, 2, key + 24 + pent[(e * 2 + b) % 5], 58, 0.7)
        s.n(B, 3, r - 12, 90, 1.8); s.n(B + 2, 3, r - 12, 76, 1.6)
        if b >= 4: kit(s, B, 0.6, chimbal=False)
    mel(s, key, pent, prog, 83, 0.75, [0, 0, 1, 0], inicio=16, orn={0: "desliza"}, oitavas={1: 12})
    s.render()


def bali():
    # gamelan: metalofones em pelog que se encaixam (kotekan), gongo grande e kendang
    s = Musica("music_bali", 132, 32, 504); key = m("E", 3)
    pelog = [0, 1, 3, 7, 8]
    prog = [(key, "5"), (key + 3, "5"), (key + 1, "5"), (key, "5")]
    s.canal(0, VIBRAFONE, 104, 64, 55); s.canal(1, MARIMBA, 86, 36, 45); s.canal(2, XILOFONE, 80, 92, 45)
    s.canal(3, SINOS, 86, 64, 70); s.canal(4, FLAUTA, 84, 70, 60); s.canal(9, 0, 104, 64, 35)
    pol = [0, 1, 0, 2, 1, 0, 1, 2]; sang = [2, 3, 2, 4, 3, 2, 3, 4]
    for b in range(32):
        r, _ = prog[b % 4]; B = b * 4
        if b % 4 == 0: s.n(B, 3, key - 12, 104, 7.5)          # gongo
        if b % 2 == 1: s.n(B + 2, 3, key - 5, 70, 3.5)        # kempur
        for e in range(16):   # kotekan: polos e sangsih revezando
            lst, ch = (pol, 1) if e % 2 == 0 else (sang, 2)
            s.n(B + e * 0.25, ch, key + 24 + pelog[lst[(e // 2 + b) % 8] % 5], 62, 0.24, 0.004)
        for p, nt, f in ((0, CONGA_GRAVE, 96), (0.75, CONGA_ABAFADA, 70), (1.5, CONGA_AGUDA, 80), (2, CONGA_GRAVE, 84),
                         (2.5, BONGO_AGUDO, 66), (3, CONGA_AGUDA, 84), (3.5, CONGA_ABAFADA, 64)):
            s.bateria(B + p, nt, f)
        for p in (1, 3): s.bateria(B + p, CHIMBAL, 66)         # ceng-ceng
        if b >= 8: s.bateria(B, BUMBO, 84); s.bateria(B + 2, BUMBO, 70)
    mel(s, key, pelog, prog, 94, 0.55, [0, 0, 4, 0], inicio=16, oitavas={4: 12}, orn={4: "desliza"})
    s.render()


def taiti():
    # tambores de tronco (to'ere) bem rápidos, ukulele, violão havaiano e pahu
    s = Musica("music_taiti", 144, 32, 505); key = m("G", 3)
    prog = [(key, "M"), (key + 5, "M"), (key + 7, "7"), (key, "M")]
    s.canal(0, STEEL, 104, 60, 55); s.canal(1, NYLON, 92, 86, 35); s.canal(2, CORO, 60, 64, 75)
    s.canal(3, BAIXO_ACUSTICO, 96, 64, 20); s.canal(4, TAIKO, 90, 64, 30); s.canal(9, 0, 112, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for e in range(16):
            s.bateria(B + e * 0.25, BLOCO_AGUDO if e % 4 in (0, 3) else BLOCO_GRAVE, 92 if e % 4 == 0 else 66)
        s.n(B, 4, key - 12, 96, 1.2); s.n(B + 2.5, 4, key - 12, 80, 1)
        for p in (0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5):   # ukulele: pra baixo e pra cima
            s.acorde(B + p, 1, chord_notes(r + 12, k) + [r + 24], 80 if p % 1 == 0 else 60, 0.4, 0.012, p % 1 == 0)
        if b % 2 == 0:
            for nt in chord_notes(r + 12, k): s.n(B, 2, nt, 52, 7.8, 0.02)
        s.n(B, 3, r - 12, 96, 0.9); s.n(B + 1.5, 3, r - 5, 80, 0.4); s.n(B + 2, 3, r - 12, 88, 0.9); s.n(B + 3, 3, r - 8 if k == "M" else r - 9, 78, 0.9)
    mel(s, key, [0, 2, 4, 7, 9], prog, 105, 0.6, [0, 0, 0, 0], inicio=16, orn={0: "desliza"}, alto=9)
    s.render()


def fiji():
    # meke: tambor lali de madeira, vozes em harmonia, violão e baixo
    s = Musica("music_fiji", 116, 32, 506); key = m("A", 3)
    prog = [(key, "M"), (key + 5, "M"), (key, "M"), (key + 7, "7")]
    s.canal(0, CORO, 104, 54, 60); s.canal(1, CORO, 88, 76, 60); s.canal(2, STEEL, 86, 88, 40)
    s.canal(3, BAIXO_ACUSTICO, 100, 64, 20); s.canal(4, TAIKO, 96, 64, 35); s.canal(5, KALIMBA, 78, 40, 45)
    s.canal(9, 0, 108, 64, 35)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for p, f in ((0, 104), (0.75, 70), (1.5, 88), (2, 96), (2.75, 68), (3.5, 84)):   # lali
            s.n(B + p, 4, key - 12, f, 0.7)
        for p in (0.5, 1.5, 2.5, 3.5): s.bateria(B + p, BLOCO_AGUDO, 70)
        for p in (1, 3): s.bateria(B + p, PALMA, 80)
        for p in (0, 1, 2, 3): s.acorde(B + p + 0.5, 2, chord_notes(r + 12, k), 72, 0.4, 0.015)
        for e in range(8): s.n(B + e * 0.5, 5, chord_notes(r + 24, k)[e % 3], 56, 0.4)
        s.n(B, 3, r - 12, 96, 1.4); s.n(B + 2, 3, r - 5, 86, 1.4)
        if b >= 8: s.bateria(B, BUMBO, 80); s.bateria(B + 2, BUMBO, 72)
    mel(s, key, [0, 2, 4, 5, 7, 9, 11], prog, 116, 0.55, [0, 0, 0, 0], inicio=16, terca={0: 1})
    s.render()


def seychelles():
    # sega / moutya: tambor ravanne, triângulo, maravane (chocalho), acordeão e violão, balanço em três
    s = Musica("music_seychelles", 112, 32, 507); key = m("C", 3)
    prog = [(key, "M"), (key + 5, "M"), (key + 7, "7"), (key, "M")]
    s.canal(0, ACORDEAO, 100, 58, 45); s.canal(1, NYLON, 90, 88, 35); s.canal(2, BANJO, 74, 40, 40)
    s.canal(3, BAIXO_ACUSTICO, 104, 64, 20); s.canal(9, 0, 108, 64, 30)
    T = 1 / 3
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for i in range(4):
            s.bateria(B + i, CONGA_GRAVE if i % 2 == 0 else CONGA_AGUDA, 100 if i % 2 == 0 else 84)   # ravanne
            s.bateria(B + i + 2 * T, CONGA_ABAFADA, 66)
            for t in range(3): s.bateria(B + i + t * T, MARACA, 74 if t == 0 else 52)
            s.bateria(B + i + 2 * T, TRIANGULO, 60)
            s.acorde(B + i + 2 * T, 1, chord_notes(r + 12, k), 72, 0.3, 0.012)
            s.n(B + i + T, 2, chord_notes(r + 24, k)[i % 3], 60, 0.3)
        s.n(B, 3, r - 12, 100, 0.9); s.n(B + 1 + 2 * T, 3, r - 5, 82, 0.3); s.n(B + 2, 3, r - 12, 92, 0.9); s.n(B + 3, 3, r - 5, 80, 0.9)
    mel(s, key, [0, 2, 4, 5, 7, 9, 11], prog, 127, 0.75, [0, 0, 0, 0], inicio=16, orn={0: "apoj"})
    s.render()


def cuba():
    # son cubano: clave 3-2, piano montuno, baixo tumbao, congas, bongô, cowbell e trompetes
    s = Musica("music_cuba", 108, 32, 508); key = m("A", 3)
    prog = [(key, "m"), (key + 5, "m"), (key + 7, "7"), (key, "m")]
    s.canal(0, TROMPETE, 106, 52, 45); s.canal(1, TROMBONE, 92, 80, 45); s.canal(2, PIANO, 92, 74, 35)
    s.canal(3, BAIXO_ACUSTICO, 112, 64, 15); s.canal(9, 0, 108, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for p in ((0, 1.5, 3) if b % 2 == 0 else (1, 2)): s.bateria(B + p, CLAVES, 92)       # clave 3-2
        for p, nt, f in ((0, CONGA_ABAFADA, 70), (1, CONGA_ABAFADA, 66), (1.5, CONGA_AGUDA, 86), (2, CONGA_ABAFADA, 68),
                         (3, CONGA_ABAFADA, 66), (3.5, CONGA_AGUDA, 90), (3.75, CONGA_GRAVE, 84)):
            s.bateria(B + p, nt, f)                                                      # tumbao das congas
        for e in range(8): s.bateria(B + e * 0.5, BONGO_AGUDO if e % 2 else BONGO_GRAVE, 70 if e % 4 == 0 else 54)
        if b >= 8:
            for p in (0, 1, 2, 3): s.bateria(B + p, CHOCALHO_VACA, 84)
        for e in range(8): s.bateria(B + e * 0.5, GUIRO, 50 if e % 2 else 64)
        s.n(B + 1.5, 3, r - 12 + 7, 104, 0.6); s.n(B + 3, 3, r - 12, 104, 0.9)          # tumbao do baixo (antecipa)
        ch = chord_notes(r + 12, k)
        for e, p in enumerate((0, 0.5, 1.5, 2, 2.5, 3.5)):                               # montuno
            s.n(B + p, 2, ch[e % len(ch)] + (12 if e % 3 == 2 else 0), 78, 0.4)
            s.n(B + p, 2, ch[0] + 12, 60, 0.4)
    mel(s, key, [0, 2, 3, 5, 7, 8, 11], prog, 138, 0.75, [0, 0, 0, 0], inicio=16, terca={0: 1}, alto=10)
    s.render()


def marrocos():
    # gnawa: guembri (baixo de três cordas), qraqeb (castanholas de ferro) em três, palmas, oud e violino
    s = Musica("music_marrocos", 116, 32, 509); key = m("E", 3)
    pent = [0, 3, 5, 7, 10]
    prog = [(key, "m"), (key, "m"), (key + 3, "M"), (key - 2, "M")]
    s.canal(0, VIOLINO, 100, 64, 55); s.canal(1, NYLON, 92, 40, 40); s.canal(3, BAIXO_DEDO, 118, 64, 15)
    s.canal(9, 0, 110, 64, 35)
    T = 1 / 3
    riff = [(0, 0, 0.6), (2 * T, 0, 0.3), (1, 7, 0.6), (1 + 2 * T, 10, 0.3), (2, 0, 0.6), (2 + 2 * T, 3, 0.3), (3, 5, 0.6), (3 + 2 * T, 3, 0.3)]
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for p, iv, d in riff: s.n(B + p, 3, key - 12 + iv, 108 if p % 1 == 0 else 84, d)
        for i in range(4):
            for t in (0, 1, 2): s.bateria(B + i + t * T, CABACA, 88 if t == 0 else (70 if t == 2 else 44))
            for t in (0, 2): s.bateria(B + i + t * T, CLAVES, 58 if t else 72)
        for p in (1, 3): s.bateria(B + p, PALMA, 86)
        s.bateria(B, CONGA_GRAVE, 96); s.bateria(B + 2, CONGA_GRAVE, 86)
        if b >= 8: s.bateria(B, BUMBO, 86); s.bateria(B + 2 + 2 * T, BUMBO, 70)
        for i in range(4): s.n(B + i + T, 1, chord_notes(r + 12, k)[i % 3], 64, 0.4)
    mel(s, key, pent, prog, 149, 0.65, [0, 1, 0, 0], inicio=16, orn={0: "desliza", 1: "apoj"}, oitavas={1: 0, 0: 12}, alto=9)
    s.render()


def peru():
    # huayno andino: flauta de pã (siku), quena, charango, violão e bombo
    s = Musica("music_peru", 124, 32, 510); key = m("A", 3)
    prog = [(key, "m"), (key + 3, "M"), (key - 2, "M"), (key + 7, "7")]
    s.canal(0, FLAUTA_PA, 106, 54, 60); s.canal(1, FLAUTA, 92, 76, 60); s.canal(2, STEEL, 88, 86, 40)
    s.canal(4, NYLON, 82, 40, 35); s.canal(3, BAIXO_ACUSTICO, 96, 64, 20); s.canal(9, 0, 108, 64, 35)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for p, f in ((0, 104), (0.75, 70), (1, 92), (2, 100), (2.75, 70), (3, 90)):   # bombo: longo-curto-curto
            s.bateria(B + p, SURDO_TOM, f); s.bateria(B + p, BUMBO, f * 0.6)
        for e in range(8): s.bateria(B + e * 0.5, MARACA, 70 if e % 2 else 50)
        for e in range(16):   # charango rasgueando rápido
            s.acorde(B + e * 0.25, 2, chord_notes(r + 24, k), 70 if e % 4 == 0 else 50, 0.2, 0.006, e % 2 == 0)
        for p in (0, 1, 2, 3): s.acorde(B + p + 0.5, 4, chord_notes(r + 12, k), 62, 0.4, 0.014)
        s.n(B, 3, r - 12, 96, 0.7); s.n(B + 1, 3, r - 5, 80, 0.7); s.n(B + 2, 3, r - 12, 92, 0.7); s.n(B + 3, 3, r - 5, 80, 0.7)
    mel(s, key, [0, 3, 5, 7, 10], prog, 150, 0.7, [0, 0, 1, 0], orn={0: "apoj", 1: "desliza"}, oitavas={1: 12}, terca={0: 1}, alto=9)
    s.render()


def australia():
    # bush band: rabeca, banjo e violão, com didjeridu (bordão grave) e bastões de bater (clapsticks)
    s = Musica("music_australia", 136, 32, 511); key = m("D", 3)
    prog = [(key, "M"), (key + 5, "M"), (key, "M"), (key + 7, "7")]
    s.canal(0, RABECA, 104, 60, 45); s.canal(1, BANJO, 86, 40, 35); s.canal(2, STEEL, 82, 88, 35)
    s.canal(3, BAIXO_ACUSTICO, 98, 64, 20); s.canal(4, FAGOTE, 84, 64, 40); s.canal(9, 0, 104, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        if b % 2 == 0:   # didjeridu: nota longa com pulsos
            for e in range(16): s.n(B + e * 0.5, 4, key - 24, 70 + (24 if e % 3 == 0 else 0), 0.55, 0.004)
        for e in range(8): s.bateria(B + e * 0.5, CLAVES, 80 if e % 2 == 0 else 54)
        for e in range(8): s.n(B + e * 0.5, 1, chord_notes(r + 12, k)[(0, 1, 2, 1, 2, 0, 2, 1)[e]] + (12 if e in (2, 4) else 0), 66, 0.35)
        for p in (1, 3): s.acorde(B + p, 2, chord_notes(r + 12, k), 76, 0.4, 0.015)
        s.n(B, 3, r - 12, 98, 0.9); s.n(B + 2, 3, r - 5, 88, 0.9)
        kit(s, B, 0.7 if b >= 4 else 0.45)
    mel(s, key, [0, 2, 4, 5, 7, 9, 11], prog, 161, 0.85, [0, 0, 0, 0], orn={0: "apoj"})
    s.render()


def africa_sul():
    # mbaqanga: guitarra brilhante dedilhada, baixo saltitante, marimba, coro e chimbal
    s = Musica("music_africa_sul", 122, 32, 512); key = m("E", 3)
    prog = [(key, "M"), (key + 5, "M"), (key, "M"), (key + 7, "M")]
    s.canal(0, MARIMBA, 104, 56, 45); s.canal(1, CORO, 80, 70, 65); s.canal(2, GUIT_LIMPA, 88, 88, 35)
    s.canal(3, BAIXO_DEDO, 116, 64, 15); s.canal(4, METAIS, 76, 40, 45); s.canal(9, 0, 106, 64, 30)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        kit(s, B, 0.75, caixa=True)
        for e in range(8): s.bateria(B + e * 0.5 + 0.25, CHIMBAL, 44)
        ch = chord_notes(r + 12, k)
        for e in range(8): s.n(B + e * 0.5, 2, ch[(0, 2, 1, 2, 0, 2, 1, 2)[e]] + 12, 72 if e % 2 == 0 else 58, 0.3)
        for p, iv, d in ((0, 0, 0.4), (0.5, 7, 0.3), (1, 12, 0.3), (1.5, 7, 0.4), (2, 4, 0.4), (2.75, 7, 0.3), (3.5, 12, 0.3)):
            s.n(B + p, 3, r - 12 + iv, 104, d)
        if b % 2 == 0:
            for nt in chord_notes(r + 12, k): s.n(B, 1, nt, 60, 7.6, 0.02)
        if b % 4 == 3: s.acorde(B + 3, 4, ch, 84, 0.4, 0.0)
    mel(s, key, [0, 2, 4, 7, 9], prog, 172, 0.75, [0, 0, 0, 0], oitavas={0: 12})
    s.render()


def italia():
    # tarantela: bandolim em trêmolo, acordeão, pandeiro italiano (tamburello), em três por tempo
    s = Musica("music_italia", 132, 32, 513); key = m("A", 3)
    prog = [(key, "m"), (key + 5, "m"), (key + 7, "7"), (key, "m")]
    harm = [0, 2, 3, 5, 7, 8, 11]
    s.canal(0, ACORDEAO, 100, 72, 45); s.canal(1, STEEL, 96, 48, 45); s.canal(2, NYLON, 84, 90, 35)
    s.canal(3, BAIXO_ACUSTICO, 104, 64, 20); s.canal(9, 0, 108, 64, 35)
    T = 1 / 3
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        for i in range(4):
            for t in range(3): s.bateria(B + i + t * T, PANDEIRO, 96 if t == 0 else 58)
            s.n(B + i, 3, r - 12 if i % 2 == 0 else r - 5, 100, 0.5)
            s.acorde(B + i + T, 2, chord_notes(r + 12, k), 70, 0.25, 0.01)
            s.acorde(B + i + 2 * T, 2, chord_notes(r + 12, k), 60, 0.25, 0.01, False)
        s.bateria(B, BUMBO, 86); s.bateria(B + 2, BUMBO, 78)
    mel(s, key, harm, prog, 183, 0.85, [1, 0, 1, 0], orn={1: "tremolo", 0: "apoj"}, alto=10)
    s.render()


def portugal():
    # fado animado: guitarra portuguesa, viola em arpejos e violoncelo no baixo
    s = Musica("music_portugal", 112, 32, 514); key = m("D", 3)
    prog = [(key, "m"), (key + 7, "7"), (key + 7, "7"), (key, "m"), (key + 5, "m"), (key, "m"), (key + 7, "7"), (key, "m")]
    harm = [0, 2, 3, 5, 7, 8, 11]
    s.canal(0, STEEL, 108, 58, 55); s.canal(1, NYLON, 88, 84, 40); s.canal(2, VIOLONCELO, 92, 50, 45)
    s.canal(4, CORDAS, 60, 64, 70); s.canal(9, 0, 92, 64, 35)
    for b in range(32):
        r, k = prog[b % 8]; B = b * 4
        ch = chord_notes(r + 12, k)
        for e in range(8): s.n(B + e * 0.5, 1, [ch[0] - 12, ch[1], ch[2], ch[1] + 12, ch[0] - 12, ch[1], ch[2], ch[1]][e], 66 if e % 4 else 80, 0.45)
        s.n(B, 2, r - 12, 96, 0.9); s.n(B + 1, 2, r - 5, 78, 0.9); s.n(B + 2, 2, r - 12, 92, 0.9); s.n(B + 3, 2, r - 8 if k != "m" else r - 9, 76, 0.9)
        if b % 2 == 0:
            for nt in ch: s.n(B, 4, nt, 48, 7.8, 0.02)
        if b >= 8:
            s.bateria(B, BUMBO, 70); s.bateria(B + 2, BUMBO, 62)
            for p in (1, 3): s.bateria(B + p, PANDEIRO, 62)
    mel(s, key, harm, prog, 194, 0.7, [0, 0, 0, 0], orn={0: "tremolo"}, alto=11)
    s.render()


def filipinas():
    # kulintang (fileira de gongos), agung (gongo grande), dabakan (tambor), bambu e rondalla
    s = Musica("music_filipinas", 124, 32, 515); key = m("G", 3)
    pent = [0, 2, 4, 7, 9]
    prog = [(key, "M"), (key + 5, "M"), (key + 7, "M"), (key, "M")]
    s.canal(0, KALIMBA, 108, 56, 50); s.canal(1, AGOGO_MEL, 80, 80, 50); s.canal(2, NYLON, 86, 40, 40)
    s.canal(4, STEEL, 84, 88, 45); s.canal(3, BAIXO_ACUSTICO, 92, 64, 20); s.canal(5, SINOS, 80, 64, 70)
    s.canal(9, 0, 104, 64, 35)
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        if b % 2 == 0: s.n(B, 5, key - 12, 94, 3.8)                    # agung
        for e in range(8): s.n(B + e * 0.5, 1, key + 12 + pent[(e * 3 + b) % 5], 70 if e % 2 else 86, 0.4)   # babandil/gongos
        for p, nt, f in ((0, CONGA_GRAVE, 96), (0.5, CONGA_ABAFADA, 64), (1, CONGA_AGUDA, 80), (1.75, CONGA_ABAFADA, 62),
                         (2, CONGA_GRAVE, 88), (3, CONGA_AGUDA, 82), (3.5, CONGA_AGUDA, 70)):
            s.bateria(B + p, nt, f)
        for e in range(8): s.bateria(B + e * 0.5, BLOCO_AGUDO if e % 2 else BLOCO_GRAVE, 60)
        if b >= 16:   # rondalla entra na segunda metade
            for p in (0, 1, 2, 3): s.acorde(B + p + 0.5, 2, chord_notes(r + 12, k), 66, 0.4, 0.014)
            s.n(B, 3, r - 12, 92, 1.8); s.n(B + 2, 3, r - 5, 84, 1.8)
    mel(s, key, pent, prog, 205, 0.7, [0, 0, 4, 0], orn={4: "tremolo"}, oitavas={0: 12}, alto=9)
    s.render()


def vietna():
    # dan tranh (cítara), dan nhi (rabeca de duas cordas que escorrega), sáo (flauta de bambu) e tambores
    s = Musica("music_vietna", 116, 32, 516); key = m("D", 3)
    pent = [0, 2, 5, 7, 9]
    prog = [(key, "5"), (key + 5, "5"), (key + 7, "5"), (key, "5")]
    s.canal(0, VIOLINO, 100, 60, 55); s.canal(1, KOTO, 92, 40, 50); s.canal(2, FLAUTA, 92, 80, 60)
    s.canal(3, BAIXO_ACUSTICO, 86, 64, 20); s.canal(4, HARPA, 70, 90, 55); s.canal(9, 0, 100, 64, 35)
    for b in range(32):
        r, _ = prog[b % 4]; B = b * 4
        for e in range(8):   # dan tranh em arpejo
            s.n(B + e * 0.5, 1, key + 12 + pent[(e + 2 * b) % 5] + (12 if e >= 4 else 0), 74 if e % 2 == 0 else 60, 0.9)
        for e in range(4): s.n(B + e + 0.25, 4, key + 24 + pent[(3 * e + b) % 5], 50, 0.6)
        for p, nt, f in ((0, CONGA_GRAVE, 92), (1, BLOCO_AGUDO, 70), (1.5, CONGA_AGUDA, 76), (2, CONGA_GRAVE, 84),
                         (2.5, BLOCO_AGUDO, 60), (3, CONGA_AGUDA, 80), (3.5, BLOCO_GRAVE, 64)):
            s.bateria(B + p, nt, f)
        s.n(B, 3, r - 12, 88, 1.8); s.n(B + 2, 3, r - 5, 76, 1.8)
        if b >= 8: kit(s, B, 0.5, chimbal=False)
    mel(s, key, pent, prog, 216, 0.6, [0, 0, 2, 0], inicio=8, orn={0: "desliza"}, oitavas={2: 12}, alto=9)
    s.render()


def costa_rica():
    # punto guanacasteco: marimba (instrumento nacional), violão, quijongo (baixo) e o balanço de 6/8 com 3/4
    s = Musica("music_costa_rica", 120, 32, 517); key = m("F", 3)
    prog = [(key, "M"), (key + 7, "7"), (key + 7, "7"), (key, "M")]
    s.canal(0, MARIMBA, 110, 56, 45); s.canal(1, MARIMBA, 84, 80, 45); s.canal(2, NYLON, 88, 88, 35)
    s.canal(3, BAIXO_ACUSTICO, 100, 64, 20); s.canal(9, 0, 104, 64, 30)
    T = 1 / 3
    for b in range(32):
        r, k = prog[b % 4]; B = b * 4
        ch = chord_notes(r + 12, k)
        # 6/8 na primeira metade do compasso, 3/4 na segunda (hemíola)
        for p in (0, 1.5): s.acorde(B + p, 2, ch, 80, 0.5, 0.014)
        for p in (2, 2 + 2 / 3, 2 + 4 / 3): s.acorde(B + p, 2, ch, 70, 0.4, 0.014, False)
        for p in (0, 1.5, 2, 3): s.n(B + p, 3, r - 12 if p in (0, 2) else r - 5, 96, 0.6)
        for i in range(4):
            for t in range(3): s.bateria(B + i + t * T, MARACA, 70 if t == 0 else 48)
        for p in (0, 1.5, 2.67, 3.33): s.bateria(B + p, CONGA_AGUDA if p else CONGA_GRAVE, 84)
        if b >= 8: s.bateria(B, BUMBO, 80); s.bateria(B + 2, BUMBO, 72)
        for e in range(12): s.n(B + e * T, 1, ch[e % 3] + 12, 52, 0.3)   # marimba de acompanhamento
    mel(s, key, [0, 2, 4, 5, 7, 9, 11], prog, 227, 0.75, [0, 0, 0, 0], orn={0: "tremolo"}, terca={0: 1}, oitavas={0: 12, 1: 12})
    s.render()


ALL.update({"music_maldivas": maldivas, "music_grecia": grecia, "music_tailandia": tailandia, "music_bali": bali,
            "music_taiti": taiti, "music_fiji": fiji, "music_seychelles": seychelles, "music_cuba": cuba,
            "music_marrocos": marrocos, "music_peru": peru, "music_australia": australia, "music_africa_sul": africa_sul,
            "music_italia": italia, "music_portugal": portugal, "music_filipinas": filipinas, "music_vietna": vietna,
            "music_costa_rica": costa_rica})

if __name__ == "__main__":
    for nome in (sys.argv[1:] or ALL.keys()):
        ALL[nome](); print(nome)
