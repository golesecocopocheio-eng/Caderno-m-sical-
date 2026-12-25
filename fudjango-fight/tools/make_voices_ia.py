"""Vozes naturais dos lutadores com IA gratuita e offline (Kokoro).

Gera as mesmas falas do tools/make_voices.py (mesmos textos e nomes de arquivo, em
assets/audio/voz/<id>_<tipo>.ogg), mas com o Kokoro, um gerador de voz gratuito e de
código aberto (modelo Kokoro-82M, licença Apache-2.0; biblioteca kokoro-onnx, licença MIT).
O jogo continua 100% offline: as falas viram arquivos .ogg dentro do jogo.

Mathias, Gaston e Alexandre NÃO passam por aqui: ficam com as vozes deles (Mathias e Gaston
terão as vozes oficiais do Sanka; o Alexandre fica com a voz de antes, a pedido dele). O tools/make_voices.py (voz de computador espeak) continua
no repositório para recuperar as vozes antigas, se for preciso.

O Kokoro só tem três vozes em português do Brasil (pf_dora, pm_alex, pm_santa). Cada lutador
ganha a sua mistura dessas vozes, velocidade própria e um ajuste pequeno de tom. O Barolo é italiano: usa a voz italiana do Kokoro (im_nicola), grita em italiano
e fala português com sotaque italiano (os sons do português trocados pelos do italiano).

  python3 -m pip install kokoro-onnx soundfile
  python3 tools/make_voices_ia.py [id ...]       # sem id: todos menos Mathias, Gaston e Alexandre
  python3 tools/medir_vozes.py                   # depois: refaz o ajuste de volume

O modelo (cerca de 350 MB) não vai para o repositório: fica em ~/.cache/fudjango-kokoro
(ou na pasta da variável KOKORO_DIR) e é baixado do GitHub do kokoro-onnx se faltar.
"""
import os, re, subprocess, sys, tempfile, urllib.request

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_voices as mv  # noqa: E402  (textos das falas: uma fonte só para as duas versões)

OUT = mv.OUT
KDIR = os.environ.get("KOKORO_DIR", os.path.expanduser("~/.cache/fudjango-kokoro"))
URL = "https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/"
ARQ = ("kokoro-v1.0.onnx", "voices-v1.0.bin")

# lutador: (mistura de vozes, velocidade, tom em semitons)
# Versão natural (aprovada pelo Sanka em 2026-12-23): o tom muda só um pouco, por reamostragem,
# sem rubberband nem eco por cima (eram eles que deixavam a voz metálica e robótica).
VOZ = {
    "barolo":    ({"im_nicola": 0.8, "pm_santa": 0.2}, 1.05, 0.0),   # italiano
    "carneiro":  ({"pm_alex": 1.0}, 0.92, -0.5),
    "curumim":   ({"pm_alex": 0.7, "pf_dora": 0.3}, 1.08, 1.5),
    "evilasio":  ({"pm_alex": 0.6, "pm_santa": 0.4}, 1.05, -0.5),
    "fabio":     ({"pm_alex": 0.6, "pm_santa": 0.4}, 1.05, 0.0),
    "fujango":   ({"pm_alex": 1.0}, 1.10, 1.0),                      # amostra natural aprovada
    "jacare":    ({"pm_santa": 1.0}, 0.92, -1.5),                    # amostra natural aprovada
    "jaguar":    ({"pm_santa": 1.0}, 0.98, -1.0),
    "javali":    ({"pm_santa": 0.6, "pm_alex": 0.4}, 1.05, -1.5),
    "jurema":    ({"pf_dora": 1.0}, 1.08, 1.0),
    "kelvin":    ({"pm_alex": 0.7, "pm_santa": 0.3}, 1.03, -0.5),
    "leo":       ({"pm_alex": 0.5, "pm_santa": 0.5}, 0.98, -0.5),
    "macaco":    ({"pm_alex": 0.6, "pf_dora": 0.4}, 1.15, 1.5),
    "milly":     ({"pf_dora": 1.0}, 1.06, 0.0),                      # amostra natural aprovada
    "nikoloco":  ({"pm_santa": 0.5, "pm_alex": 0.5}, 1.00, 0.0),
    "onca":      ({"pf_dora": 0.85, "pm_alex": 0.15}, 0.95, -1.0),
    "pantera":   ({"pf_dora": 1.0}, 0.98, 0.5),
    "puma":      ({"pf_dora": 0.9, "pm_santa": 0.1}, 1.08, -0.5),
    "raposa":    ({"pm_alex": 0.8, "pf_dora": 0.2}, 1.10, 0.5),
    "ratoneon":  ({"pm_santa": 0.6, "pf_dora": 0.4}, 1.10, 1.5),
    "roqueiro":  ({"pm_santa": 0.6, "pm_alex": 0.4}, 1.05, -1.0),
    "tatubala":  ({"pm_alex": 0.5, "pm_santa": 0.5}, 1.10, 0.5),
    "touro":     ({"pm_santa": 1.0}, 0.92, -2.0),
    "ze":        ({"pm_santa": 0.7, "pm_alex": 0.3}, 1.00, -0.5),
}
GRITO = 1.08  # gritos e golpes saem um pouco mais rápidos que as falas de vitória
FICAM = ("mathias", "gaston", "alexandre")  # vozes próprias: este gerador nunca mexe nelas
# falas com gravação oficial enviada pelo Sanka (25/12/2026): o gerador pula estas
GRAVADAS = {"barolo": {"golpe", "golpe_2", "golpe_3", "provoca", "provoca_2", "entrada", "especial", "ult",
                       "fatal", "vitoria"}}

# Só a pronúncia muda (o texto que aparece no jogo continua igual).
PRON = [
    (r"\bCHATGPT\b|\bChatGPT\b", "Tchat Gê Pê Tê"), (r"\bCHAT\b", "Tchat"),
    (r"\bShake\b", "Xêiqui"), (r"\bRock and roll\b", "Róque en rôu"), (r"\bRock\b", "Róque"),
    (r"\bHihihi\b", "Rirrirri"), (r"\bHihi\b", "Rirri"), (r"\bHahaha\b", "Rarrarrá"),
    (r"\bGrrr\b", "Grâu"), (r"\bOxe\b", "Óchi"), (r", é\?", ", éh?"),
    (r"\bTsunami\b", "Tsunâmi"), (r"\bMirabelli\b", "Mirabéli"), (r"\bCorporal\b", "Cor poral"),
]

# Barolo é italiano: estas falas saem em italiano, com a mesma voz dele.
ITALIANO = {"barolo": {"golpe", "golpe_2", "golpe_3", "provoca", "provoca_2"}}
# Sotaque italiano no português: os sons que o italiano não tem viram os mais parecidos dele
# (sem nasal, "rr" vibrado, "de" e "te" sem chiado, final "e" e "o" abertos).
SOTAQUE = {"barolo"}
ITALIANIZA = [("ˈaʊ ", "ˈal "), ("ɐ̃ʊ̃", "ao"), ("ɐ̃ŋ", "an"), ("ũŋ", "un"), ("eɪŋ", "en"), ("ĩŋ", "in"),
              ("õŋ", "on"), ("ɐ̃", "a"), ("\u0303", ""), ("tʃ", "t"), ("dʒ", "d"), ("x", "r"), ("ɾə", "ɾ"),
              ("ow", "o"), ("ʊ", "o"), ("y", "e"), ("æ", "a"), ("sw", "so"), ("ɐ", "a")]


def italianiza(fon):
    for a, b in ITALIANIZA:
        fon = fon.replace(a, b)
    return re.sub(r"(?<= )i(?= )", "e", fon)  # "e" sozinho: "e", não "i"


# fala que mistura as duas línguas: pedaços (língua, texto)
MISTA = {("barolo", "entrada"): [("it", "Diocan!"), ("pt-br", "Chegou o Barolo!")]}


def pron(t):
    for a, b in PRON:
        t = re.sub(a, b, t)
    return t


def modelo():
    os.makedirs(KDIR, exist_ok=True)
    for a in ARQ:
        p = os.path.join(KDIR, a)
        if not os.path.exists(p):
            print("baixando", a, "...", flush=True)
            urllib.request.urlretrieve(URL + a, p + ".part")
            os.replace(p + ".part", p)
    from kokoro_onnx import Kokoro
    return Kokoro(os.path.join(KDIR, ARQ[0]), os.path.join(KDIR, ARQ[1]))


def falas(id_):
    """As mesmas falas do make_voices.py: especial, ult, vitória, golpe, entrada, fatal e extras."""
    _, _, _, vit, golpe = mv.VOZ[id_]
    sig, ult = mv.kit_names(id_)
    fat = mv.fatal_name(id_)
    linhas = {"especial": sig + "!", "ult": ult + "!", "vitoria": vit, "golpe": golpe,
              "entrada": mv.ENTRADA.get(id_, "")}
    if fat:
        linhas["fatal"] = fat + "!"
    linhas.update(mv.falas_extras(id_))
    if id_ in mv.TRANSFORMA:
        linhas["transforma"] = mv.TRANSFORMA[id_]
    return {k: v for k, v in linhas.items() if v.strip("!") and k not in GRAVADAS.get(id_, ())}


def gera(k, id_):
    import numpy as np
    import soundfile as sf
    mix, vel, semi = VOZ[id_]
    estilo = sum(k.get_voice_style(v) * w for v, w in mix.items())
    os.makedirs(OUT, exist_ok=True)
    for tipo, txt in falas(id_).items():
        if (id_, tipo) in MISTA:
            partes = MISTA[(id_, tipo)]
        else:
            partes = [("it" if tipo in ITALIANO.get(id_, ()) else "pt-br", txt)]
        uivo = id_ == "leo" and (tipo in ("golpe", "entrada") or "Auuu" in txt)
        grito = not tipo.startswith("vitoria")
        audio, sr = [], 24000
        for lang, t in partes:
            vv = 0.7 if uivo else vel * (GRITO if grito else 1.0)
            if lang == "pt-br" and id_ in SOTAQUE:
                fon = italianiza(k.tokenizer.phonemize(pron(t), "pt-br"))
                s, sr = k.create(fon, voice=estilo, speed=vv, lang=lang, is_phonemes=True)
            else:
                s, sr = k.create(pron(t) if lang == "pt-br" else t, voice=estilo, speed=vv, lang=lang)
            audio += [s, np.zeros(int(sr * 0.12), dtype=s.dtype)]
        with tempfile.TemporaryDirectory() as td:
            raw = os.path.join(td, "r.wav")
            sf.write(raw, np.concatenate(audio[:-1]), sr)
            f = []
            if semi:  # tom: reamostragem simples, natural para poucos semitons
                r = 2 ** (semi / 12)
                f += ["asetrate=%d" % int(sr * r), "aresample=%d" % sr, "atempo=%.4f" % (1 / r)]
            f += ["silenceremove=start_periods=1:start_threshold=-50dB",
                  "areverse,silenceremove=start_periods=1:start_threshold=-50dB,areverse",
                  "highpass=f=70", "acompressor=threshold=0.25:ratio=2:attack=10:release=120",
                  # uivo do lobo: tom que sobe e desce devagar e eco longo de noite
                  # (o atrim tira um estalo que o vibrato solta no começo e baixava o volume da fala)
                  "vibrato=f=5:d=0.35,atrim=start=0.03,aecho=0.8:0.7:300|600:0.4|0.2" if uivo else "anull",
                  # limitador suave: corta só os picos, para todas as falas chegarem ao mesmo volume
                  "alimiter=limit=0.5:attack=5:release=50:level=false",
                  "loudnorm=I=-16:TP=-1.5:LRA=11", "aresample=22050"]
            subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-af", ",".join(f),
                            "-ac", "1", "-c:a", "libvorbis", "-q:a", "4",
                            os.path.join(OUT, "%s_%s.ogg" % (id_, tipo))], check=True)
    print(id_, "ok", flush=True)


def main(ids):
    for id_ in ids:
        if id_ in FICAM:
            sys.exit("%s fica com a voz própria: este gerador não mexe nela." % id_)
        if id_ not in VOZ:
            sys.exit("lutador desconhecido: %s" % id_)
    k = modelo()
    for id_ in ids:
        gera(k, id_)


if __name__ == "__main__":
    main(sys.argv[1:] or sorted(VOZ))
