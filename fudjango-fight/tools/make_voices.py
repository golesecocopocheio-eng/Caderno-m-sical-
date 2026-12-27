"""Vozes dos lutadores (offline, sem internet): cada um grita o nome do especial, da
Ultimate, uma frase de vitória e o nome do fatality.

Usa o espeak-ng com as vozes brasileiras MBROLA (br1/br3 masculinas, br4 feminina) e o
ffmpeg para dar o tom de cada um (mais grave para os grandalhões, mais agudo para os
pequenos) e um pouco de eco de arena. Gera assets/audio/voz/<id>_<tipo>.ogg.

  apt-get install espeak-ng mbrola mbrola-br1 mbrola-br3 mbrola-br4
  python3 tools/make_voices.py [id ...]
"""
import os, re, subprocess, sys, tempfile

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "audio", "voz")
LUT = os.path.join(ROOT, "scripts", "lutadores")

# voz, tom (1.0 = normal; <1 mais grave), velocidade (palavras/min), frase de vitória, golpe
VOZ = {
    "alexandre": ("br1", 0.98, 150, "Calma, calma! O grande aqui sou eu!", "Alô, garotinho!"),
    "barolo":    ("br3", 0.92, 160, "Punk não morre! Vai uma macarronada?", "Magari!"),
    "carneiro":  ("br3", 0.97, 130, "Paz e amor, irmão. Mas pancada também!", "Mééé!"),
    "curumim":   ("br3", 1.12, 165, "A floresta canta pra mim!", "Oxe! Axé!"),
    "fujango":   ("br3", 1.08, 165, "Miau! Volte quando aprender a brigar, visse?", "Gato sou eu!"),
    "gaston":    ("br3", 1.08, 170, "Dale, dale, arriba muchacho!", "Arriba, muchacho!"),
    "kelvin":    ("br1", 0.95, 150, "Mistura, serve e faz a festa!", "Shake!"),
    "milly":     ("br4", 1.02, 160, "Dois passinhos pra lá, dois pra cá!", "Dois pra lá!"),
    "nikoloco":  ("br3", 0.98, 155, "Dentro da garrafa até o poder acabar!", "Fernet!"),
    "fabio":     ("br1", 1.0, 160, "Quando o vento chama, o oceano obedece!", "Olha a onda, tá de boa na Gamboa!"),
    "jacare":    ("br1", 0.80, 120, "Calma... eu tenho todo o tempo do mundo.", "Nhac!"),
    "jaguar":    ("br1", 0.86, 145, "O rei da selva sou eu!", "Grrr!"),
    "javali":    ("br1", 0.82, 150, "Sai da frente que eu passo por cima!", "Ronc!"),
    "jurema":    ("br4", 1.05, 160, "Dança comigo da próxima vez, meu bem!", "Olé!"),
    "leo":       ("br3", 0.95, 155, "A alcateia nunca perde!", "Auuuuuuuuuuu!"),
    "macaco":    ("br3", 1.15, 175, "Zoeira total! Hahaha!", "Hihi!"),
    "mamacadela": ("br4", 0.98, 165, "A dança virou arma, meu amor!", "Toma!"),
    "mathias":   ("br1", 0.96, 140, "Mais uma obra assinada por Mathias!", "Aí, brow!"),
    "onca":      ("br4", 0.90, 150, "Rainha da selva, querido!", "Grrr!"),
    "pantera":   ("br4", 1.05, 160, "Linda e perigosa!", "Rá!"),
    "puma":      ("br4", 1.00, 160, "A caçada acabou!", "Rá!"),
    "raposa":    ("br3", 1.05, 165, "Esperta demais pra você!", "Rá!"),
    "roqueiro":  ("br1", 0.93, 160, "Rock and roll, bebê!", "Iéé!"),
    "tatubala":  ("br3", 0.98, 170, "Rolei por cima de você!", "Bum!"),
    "evilasio":  ("br1", 0.92, 155, "Chegou o Rei da Resenha!", "Me chama de Evilásio, Evilazinho!"),
    "touro":     ("br1", 0.76, 135, "Olé! Mais um no chão!", "Muuu!"),
    "ze":        ("br1", 0.94, 150, "Serviço feito, e bem pregado!", "Toma!"),
}


# grito de golpe com outra voz (o Barolo é italiano: "Magari!", "Che casino!"...)
VOZ_GOLPE = {"barolo": "it3", "gaston": "es2"}

# frase da transformação (toca quando o lutador se transforma)
TRANSFORMA = {"fujango": "Eu sou o Gato Negro!",
              "gaston": "¡Dale, dale! ¡Ahora van a conocer al verdadero ratón!",
              "milly": "Rainha do Vinil! Solta o som!",
              "mamacadela": "Dona do Baile! Aumenta o som!"}

# fala de quem leva golpe (KIT "resposta")
RESPOSTA = {"mamacadela": "Brazilian boxe! Uhááá! Tum, tá! Toma! Sou uma dama!"}
# provocação dos adversários da Mama Condessa (KIT "apelido" dela)
APELIDO = ["Mama Cadela!", "Vem, Cadela!"]
VOZ_TRANSFORMA = {"gaston": "es2"}

# frase de entrada (apresentação antes da luta): o bordão de cada um
ENTRADA = {
    "alexandre": "ChatGPT! Alô, garotinho!", "barolo": "Agora vou jogar mais um!",
    "carneiro": "Paz, amor e pancada!", "curumim": "Oxe! Axé!",
    "fujango": "Gato sou eu!",
    "gaston": "Dale, dale, arriba muchacho!", "kelvin": "Mistura, serve e faz a festa!", "milly": "Dois passinhos pra lá, dois pra cá!", "nikoloco": "Fernet com cola, vem!", "fabio": "Quando o vento chama, o oceano obedece!",
    "jacare": "Calma... vem cá.", "jaguar": "O rei chegou!", "javali": "Sai da frente!",
    "jurema": "Vem dançar comigo, meu bem!", "leo": "Auuuuuuuuuuu!", "macaco": "Hihi! Bora zoar!",
    "mamacadela": "O quê? Me chamou de Mama Cadela?",
    "mathias": "Aí, brow!", "onca": "A rainha chegou!",
    "pantera": "Linda e perigosa!", "puma": "A caçada começou!", "raposa": "Esperta demais pra você!",
    "roqueiro": "Rock and roll, bebê!", "tatubala": "Rolando pra cima de você!",
    "evilasio": "Chegou o Rei da Resenha! Aumenta o som!", "touro": "Olé! Vem, toureiro!", "ze": "Bora trabalhar!",
}
VOZ_ENTRADA = {"barolo": "it3", "gaston": "es2"}


def kit_names(id_):
    s = open(os.path.join(LUT, id_ + ".gd"), encoding="utf-8").read()
    def nm(key):
        m = re.search(r'"%s":\s*\{[^}]*?"name":\s*"([^"]+)"' % key, s)
        return m.group(1) if m else ""
    return nm("sig"), nm("ult")


def fatal_name(id_):
    s = open(os.path.join(ROOT, "scripts", "fatalities.gd"), encoding="utf-8").read()
    m = re.search(r'"%s":\s*\{[^}]*?"name":\s*"([^"]+)"' % id_, s)
    return m.group(1) if m else ""


def say(text, voice, tom, wpm, dst, grito=True, uivo=False):
    with tempfile.TemporaryDirectory() as td:
        raw = os.path.join(td, "r.wav")
        subprocess.run(["espeak-ng", "-v", "mb-" + voice, "-s", str(wpm), "-p", "50", "-a", "180", text, "-w", raw],
                       check=True, capture_output=True)
        sr = 16000
        filt = ["asetrate=%d" % int(sr * tom), "aresample=22050", "atempo=%.3f" % (1.0 / tom),
                "highpass=f=90", "acompressor=threshold=0.1:ratio=6:attack=5:release=80",
                "aecho=0.8:0.5:40|80:0.25|0.12" if grito else "anull",
                # uivo do lobo: tom sobe e desce devagar (vibrato) e eco longo de noite
                "vibrato=f=5:d=0.35,aecho=0.8:0.7:300|600:0.4|0.2" if uivo else "anull",
                "volume=2.2" if grito else "volume=1.6", "alimiter=limit=0.95"]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-af", ",".join(filt),
                        "-ac", "1", "-c:a", "libvorbis", "-q:a", "3", dst], check=True)


def falas_extras(id_):
    """Variações: gritos a mais e falas espontâneas (scripts/falas.gd) + frases de vitória da ficha."""
    import json
    t = open(os.path.join(ROOT, "scripts", "falas.gd"), encoding="utf-8").read()
    js = t[t.index("const FALAS := ") + len("const FALAS := "):t.index("\n}\n", t.index("const FALAS")) + 2]
    f = json.loads(js).get(id_, {})
    g = open(os.path.join(LUT, id_ + ".gd"), encoding="utf-8").read()
    m = re.search(r'"win_quotes":\s*\[(.*?)\]', g, re.S)
    wq = re.findall(r'"([^"]+)"', m.group(1)) if m else []
    out = {"resposta": RESPOSTA[id_]} if id_ in RESPOSTA else {}
    if id_ != "mamacadela":
        out["apelido"], out["apelido_2"] = APELIDO
    for i, txt in enumerate(f.get("golpe", [])):
        out["golpe_%d" % (i + 2)] = txt
    for i, txt in enumerate(f.get("provoca", [])):
        out["provoca" if i == 0 else "provoca_%d" % (i + 1)] = txt
    for i, txt in enumerate(wq[:3]):
        out["vitoria_%d" % (i + 2)] = txt
    return out


# voz oficial gravada por gente: este gerador nunca troca por voz de computador
VOZ_OFICIAL = ("mathias", "sanka", "lucas")


def main(ids):
    os.makedirs(OUT, exist_ok=True)
    for id_ in ids:
        if id_ in VOZ_OFICIAL:
            print(id_, "tem voz oficial gravada: não mexi")
            continue
        voice, tom, wpm, vit, golpe = VOZ[id_]
        sig, ult = kit_names(id_)
        fat = fatal_name(id_)
        linhas = {"especial": sig + "!", "ult": ult + "!", "vitoria": vit, "golpe": golpe, "entrada": ENTRADA.get(id_, "")}
        voz_golpe = VOZ_GOLPE.get(id_, voice)
        if fat:
            linhas["fatal"] = fat + "!"
        linhas.update(falas_extras(id_))
        if id_ in TRANSFORMA:
            linhas["transforma"] = TRANSFORMA[id_]
        for tipo, txt in linhas.items():
            if txt.strip("!"):
                v = VOZ_TRANSFORMA.get(id_, voice) if tipo == "transforma" else voz_golpe if tipo.startswith("golpe") or tipo.startswith("provoca") and id_ == "barolo" else (VOZ_ENTRADA.get(id_, voice) if tipo == "entrada" else voice)
                uivo = id_ == "leo" and (tipo in ("golpe", "entrada") or "Auuu" in txt)
                say(txt, v, tom, 70 if uivo else wpm, os.path.join(OUT, "%s_%s.ogg" % (id_, tipo)),
                    grito=not tipo.startswith("vitoria"), uivo=uivo)
        print(id_, "ok")


if __name__ == "__main__":
    main(sys.argv[1:] or sorted(VOZ))
