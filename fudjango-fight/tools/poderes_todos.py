"""Poderes novos de 21 lutadores (lista aprovada pelo Sanka em 27/12/2026, no modelo do Sanka e da Milly).
Fonte única: nomes, cores, artes e sons de cada um. Rodar da pasta fudjango-fight:
  python3 tools/poderes_todos.py            -> gera scripts/todos_temas.gd e põe os poderes no kit de cada lutador
  python3 tools/make_fx_todos.py            -> desenha as artes (assets/img/fx/pd_*.png)
Cada lutador ganha 5 poderes de comando (mesmos botões e mesmo dano de todos) e 2 supremos pela direção.
  meia  ↓↘→ + SP  poder à distância que fura a defesa comum
  volta ↓↙← + SP  objeto que vai e volta (acerta na ida e na volta)
  frente →→ + SP  avanço que atropela
  baixo ↓↓ + SP   tremor no chão (quem está no ar escapa)
  tras  ←→ + SP   some e aparece atrás do adversário
  ults: → + ULT (sequência de golpes, cena "pd_seq") e ← + ULT (objeto gigante cai, cena "pd_cai")
"""
import os, re

SLOTS = ["meia", "volta", "frente", "baixo", "tras"]
CMD = {"meia": "↓↘→ + SP", "volta": "↓↙← + SP", "frente": "→→ + SP", "baixo": "↓↓ + SP", "tras": "←→ + SP"}
COST = {"meia": 25, "volta": 25, "frente": 20, "baixo": 25, "tras": 25}

# p: forma do poder à distância (forma pronta de Powers ou "img:arte"); v: objeto que vai e volta; g: objeto gigante
# bx: estouros (fight._power_burst); sons: [lança, acerta, gigante]; fx: efeito do nome no menu
T = {
    "ze": dict(cores=[(1.0, 0.55, 0.15), (0.85, 0.62, 0.35), (1.0, 0.9, 0.45)],
               nomes=["Prego Voador", "Serrote Vai e Volta", "Carrinho de Mão", "Martelada no Chão", "Sumiço na Serragem"],
               ults=["Obra Relâmpago", "Viga Mestra"], p="img:pd_ze_p", ph=0.42, pgira=False, v="pd_ze_v", vh=0.9, g="pd_ze_g", gh=1.3,
               bx=["rock", "star", "ring"], sons=["whoosh", "block", "thunder"], fx="rock", fim="OBRA ENTREGUE!"),
    "gaston": dict(cores=[(1.0, 0.85, 0.25), (0.95, 0.25, 0.15), (1.0, 0.6, 0.2)],
               nomes=["Fatia Voadora", "Chinelo Bumerangue", "Corrida do Rato", "Pulo do Rato Gordo", "Toca do Rato"],
               ults=["Entrega Expressa", "Queijo Gigante"], p="img:pizza", ph=0.75, pgira=True, v="pd_gaston_v", vh=0.62, g="pd_gaston_g", gh=1.7,
               bx=["pizza", "star", "ring"], sons=["whoosh", "punch", "thunder"], fx="pizza", fim="SAIU A ENTREGA!"),
    "leo": dict(cores=[(0.7, 0.82, 1.0), (0.45, 0.5, 0.6), (0.95, 0.95, 1.0)],
               nomes=["Garra da Lua", "Corrente Vai e Volta", "Corrida da Alcateia", "Uivo que Treme o Chão", "Sombra da Noite"],
               ults=["Alcateia Fantasma", "Lua Cheia Desaba"], p="slashes", ph=0.0, pgira=False, v="pd_leo_v", vh=0.7, g="pd_leo_g", gh=2.6,
               bx=["slash", "ring", "wind"], sons=["screech", "kick", "thunder"], fx="slash", fim="AUUUUU!"),
    "barolo": dict(cores=[(0.95, 0.2, 0.15), (1.0, 0.85, 0.4), (0.3, 0.75, 0.3)],
               nomes=["Almôndega Bala", "Rolo Vai e Volta", "Pogo Punk", "Panelada no Chão", "Fumaça do Molho"],
               ults=["Cozinha Punk", "Panelão de Macarrão"], p="img:pd_barolo_p", ph=0.4, pgira=True, v="pd_barolo_v", vh=0.95, g="pd_barolo_g", gh=1.9,
               bx=["nhoque", "splash", "pasta"], sons=["whoosh", "block", "thunder"], fx="nhoque", fim="MACARRONADA PUNK!"),
    "jaguar": dict(cores=[(1.0, 0.78, 0.2), (0.35, 0.75, 0.25), (1.0, 0.95, 0.6)],
               nomes=["Folha Navalha", "Garra Dupla", "Corrida da Mata", "Pisada da Onça", "Camuflagem"],
               ults=["Chuva de Folhas Douradas", "Tronco da Mata"], p="img:pd_jaguar_p", ph=0.45, pgira=True, v="pd_jaguar_v", vh=0.85, g="pd_jaguar_g", gh=1.5,
               bx=["slash", "feather", "star"], sons=["screech", "kick", "thunder"], fx="slash", fim="A MATA É MINHA!"),
    "pantera": dict(cores=[(0.95, 0.15, 0.25), (1.0, 0.82, 0.3), (1.0, 0.55, 0.7)],
               nomes=["Argola Voadora", "Faixa Chicote", "Corrida Felina", "Salto da Gata", "Sombra Escarlate"],
               ults=["Mil Beijos", "Coração Gigante"], p="img:pd_pantera_p", ph=0.42, pgira=True, v="pd_pantera_v", vh=0.9, g="pd_pantera_g", gh=1.9,
               bx=["heart", "slash", "star"], sons=["whoosh", "kick", "special"], fx="heart", fim="ELEGÂNCIA FATAL!"),
    "fabio": dict(cores=[(0.2, 0.7, 1.0), (0.6, 0.95, 1.0), (1.0, 1.0, 1.0)],
               nomes=["Gota Bala", "Prancha Bumerangue", "Surfando no Chão", "Maré que Treme", "Mergulho"],
               ults=["Série de Ondas", "Prancha Gigante"], p="img:pd_fabio_p", ph=0.4, pgira=False, v="pd_fabio_v", vh=1.1, g="pd_fabio_v", gh=3.0,
               bx=["splash", "bubble", "wind"], sons=["onda", "punch", "onda"], fx="splash", fim="DROPOU A ONDA!"),
    "nikoloco": dict(cores=[(0.35, 0.85, 0.3), (0.8, 0.55, 0.2), (0.95, 0.9, 0.7)],
               nomes=["Tampinha Bala", "Garrafa Bumerangue", "Escorregão no Convés", "Barril no Chão", "Some no Barril"],
               ults=["Canhonaço Pirata", "Âncora Gigante"], p="img:pd_nikoloco_p", ph=0.3, pgira=True, v="garrafa_fernet", vh=0.62, g="pd_nikoloco_g", gh=2.3,
               bx=["fernet", "glass", "splash"], sons=["bottle", "bottle", "thunder"], fx="vidro", fim="AO MAR!"),
    "mamacadela": dict(cores=[(0.9, 0.25, 0.95), (1.0, 0.8, 0.3), (1.0, 0.5, 0.75)],
               nomes=["Beijo da Condessa", "Boné Bumerangue", "Passinho Deslizante", "Pisada do Afro", "Troca de Passo"],
               ults=["Batalha de Dança", "Coroa da Condessa"], p="heart", ph=0.0, pgira=False, v="pd_mamacadela_v", vh=0.6, g="pd_mamacadela_g", gh=1.6,
               bx=["heart", "note", "star"], sons=["whoosh", "beat", "ml_drop"], fx="note", fim="A DANÇA VIROU ARMA!"),
    "evilasio": dict(cores=[(1.0, 0.8, 0.2), (0.6, 0.25, 0.85), (1.0, 0.95, 0.6)],
               nomes=["Copo Voador", "Cetro Vai e Volta", "Chegada do Rei", "Grave do Paredão", "Capa Mágica"],
               ults=["Resenha Sem Fim", "Paredão Gigante"], p="img:pd_evilasio_p", ph=0.4, pgira=True, v="pd_evilasio_v", vh=1.0, g="evilasio_caixa", gh=2.6,
               bx=["note", "coin", "ring"], sons=["whoosh", "beat", "ml_grave"], fx="note", fim="ACABOU A RESENHA!"),
    "jacare": dict(cores=[(0.4, 0.7, 0.25), (0.5, 0.36, 0.2), (0.75, 0.95, 0.5)],
               nomes=["Cuspe de Lama", "Mordida Dupla", "Deslize no Pântano", "Rabada no Chão", "Mergulho no Pântano"],
               ults=["Ataque do Bando", "Tora do Rio"], p="venom", ph=0.0, pgira=False, v="pd_jacare_v", vh=0.75, g="pd_jacare_g", gh=1.4,
               bx=["splash", "venom", "rock"], sons=["onda", "punch", "thunder"], fx="splash", fim="IMPLACÁVEL!"),
    "macaco": dict(cores=[(1.0, 0.85, 0.2), (0.6, 0.4, 0.2), (0.5, 0.85, 0.3)],
               nomes=["Casca de Banana", "Coco Bumerangue", "Cipó Voador", "Pulo do Galho", "Sumiu no Mato"],
               ults=["Chuva de Bananas", "Cacho Gigante"], p="banana", ph=0.0, pgira=False, v="pd_macaco_v", vh=0.45, g="pd_macaco_g", gh=2.0,
               bx=["star", "rock", "coin"], sons=["whoosh", "block", "thunder"], fx="star", fim="ZOEIRA TOTAL!"),
    "puma": dict(cores=[(0.95, 0.6, 0.2), (0.2, 0.15, 0.15), (1.0, 0.9, 0.6)],
               nomes=["Garra Lança", "Garra Cruzada", "Bote Rasteiro", "Patada no Chão", "Emboscada"],
               ults=["Caçada em Bando", "Pedra da Montanha"], p="claw", ph=0.0, pgira=False, v="pd_puma_v", vh=0.85, g="pd_puma_g", gh=1.8,
               bx=["slash", "cross", "rock"], sons=["screech", "kick", "thunder"], fx="slash", fim="PRESA ABATIDA!"),
    "raposa": dict(cores=[(1.0, 0.55, 0.15), (0.3, 0.8, 0.35), (1.0, 0.95, 0.85)],
               nomes=["Truque Falso", "Rabo Chicote", "Corrida Esperta", "Armadilha no Chão", "Ilusão da Raposa"],
               ults=["Nove Caudas", "Bigorna da Pegadinha"], p="foxfire", ph=0.0, pgira=False, v="pd_raposa_v", vh=0.9, g="pd_raposa_g", gh=1.4,
               bx=["neon", "star", "wind"], sons=["whoosh", "kick", "thunder"], fx="neon", fim="CAIU NA PEGADINHA!"),
    "carneiro": dict(cores=[(0.2, 0.75, 0.3), (1.0, 0.85, 0.2), (0.95, 0.2, 0.15)],
               nomes=["Onda Positiva", "Chifre Bumerangue", "Cabeçada Corrida", "Pisada Roots", "Fumaça Zen"],
               ults=["Vibração Total", "Novelo Gigante"], p="peace", ph=0.0, pgira=False, v="pd_carneiro_v", vh=0.7, g="pd_carneiro_g", gh=1.8,
               bx=["note", "star", "ring"], sons=["beat", "block", "thunder"], fx="note", fim="PAZ E AMOR!"),
    "touro": dict(cores=[(0.95, 0.2, 0.1), (1.0, 0.6, 0.15), (1.0, 0.9, 0.5)],
               nomes=["Bufo Bala", "Chifrada Dupla", "Arrancada do Touro", "Casco no Chão", "Poeira do Sertão"],
               ults=["Rodeio de Fogo", "Ferradura Gigante"], p="fire", ph=0.0, pgira=False, v="pd_touro_v", vh=0.85, g="pd_touro_g", gh=1.9,
               bx=["fire", "rock", "ring"], sons=["kv_fogo", "punch", "thunder"], fx="fire", fim="FORÇA DO SERTÃO!"),
    "jurema": dict(cores=[(1.0, 0.82, 0.25), (0.92, 0.2, 0.2), (1.0, 0.95, 0.7)],
               nomes=["Moeda Certeira", "Leque Vai e Volta", "Xote Deslizante", "Pisada do Forró", "Rodopio Sumido"],
               ults=["Arrasta-Pé", "Sanfona Gigante"], p="coin", ph=0.0, pgira=False, v="pd_jurema_v", vh=0.8, g="pd_jurema_g", gh=1.8,
               bx=["coin", "star", "note"], sons=["whoosh", "kick", "beat"], fx="coin", fim="FORRÓ BOM!"),
    "roqueiro": dict(cores=[(0.95, 0.2, 0.15), (0.2, 0.2, 0.25), (1.0, 0.85, 0.3)],
               nomes=["Grito Bala", "Microfone no Fio", "Mergulho do Palco", "Bumbo no Chão", "Teia do Palco"],
               ults=["Roda Punk", "Amplificador Gigante"], p="wave", ph=0.0, pgira=False, v="sk_microfone", vh=0.55, g="pd_roqueiro_g", gh=2.3,
               bx=["note", "neon", "wind"], sons=["screech", "sk_tambor", "ml_drop"], fx="note", fim="FIM DO SHOW!"),
    "mathias": dict(cores=[(0.2, 0.5, 1.0), (1.0, 0.3, 0.3), (1.0, 0.85, 0.2)],
               nomes=["Gota de Tinta", "Pincel Vai e Volta", "Pincelada Corrida", "Balde no Chão", "Some na Tela"],
               ults=["Galeria de Arte", "Moldura Gigante"], p="paint", ph=0.0, pgira=False, v="pd_mathias_v", vh=0.9, g="pd_mathias_g", gh=2.2,
               bx=["splash", "star", "neon"], sons=["whoosh", "punch", "thunder"], fx="splash", fim="OBRA-PRIMA!"),
    "alexandre": dict(cores=[(1.0, 0.8, 0.2), (0.15, 0.12, 0.12), (1.0, 0.95, 0.6)],
               nomes=["Garrafa do Bolso", "Colar Vai e Volta", "Corrida de Bermuda", "Pisão do Grande", "Piada e Sumiço"],
               ults=["Rodada por Conta da Casa", "Troféu Gigante"], p="img:garrafa_verde", ph=0.6, pgira=True, v="pd_alexandre_v", vh=0.7, g="pd_alexandre_g", gh=2.0,
               bx=["coin", "glass", "star"], sons=["bottle", "punch", "thunder"], fx="coin", fim="O GRANDE ENTRE OS GRANDES!"),
    "lucas": dict(cores=[(0.15, 0.6, 1.0), (1.0, 0.8, 0.25), (0.6, 0.95, 1.0)],
               nomes=["Nota Certeira", "Rede Vai e Volta", "Chinelo Deslizante", "Batida do Violão", "Maré Baixa"],
               ults=["Arrastão", "Canoa Gigante"], p="note", ph=0.0, pgira=False, v="rede", vh=0.9, g="pd_lucas_g", gh=1.4,
               bx=["note", "splash", "wind"], sons=["violao", "punch", "onda"], fx="note", fim="MÚSICA, PESCA E RESISTÊNCIA!"),
}

DESC = {"meia": "voa longe e fura a defesa", "volta": "vai e volta: acerta na ida e na volta",
        "frente": "avança e atropela", "baixo": "treme o chão e derruba (quem pula escapa)",
        "tras": "some e aparece atrás do adversário"}
CPU = '{"perto": ["%(v)s", "%(f)s", "%(b)s"], "meio": ["%(f)s", "%(v)s", "%(b)s", "%(t)s"], "longe": ["%(m)s", "%(t)s"]}'


def col(c):
    return "Color(%s, %s, %s)" % c


def kind(i, s):
    return "pd_%s_%s" % (i, s)


def temas_gd():
    out = ["class_name TodosTemas", "## GERADO por tools/poderes_todos.py (não editar à mão): tema dos poderes novos de cada lutador.",
           "## c: cores; p: forma do poder à distância; v: objeto que vai e volta; g: objeto gigante; bx: estouros; sons: [lança, acerta, gigante]", "",
           "const T := {"]
    for i, d in T.items():
        out.append('\t"%s": {"c": [%s], "p": "%s", "ph": %s, "pgira": %s, "v": "%s", "vh": %s, "g": "%s", "gh": %s, "bx": %s, "sons": %s, "ults": %s, "fim": "%s"},' % (
            i, ", ".join(col(c) for c in d["cores"]), d["p"], d["ph"], str(d["pgira"]).lower(), d["v"], d["vh"], d["g"], d["gh"],
            str(d["bx"]).replace("'", '"'), str(d["sons"]).replace("'", '"'), str(d["ults"]).replace("'", '"'), d["fim"]))
    out.append("}")
    return "\n".join(out) + "\n"


def kit_txt(i, d):
    spc = []
    for k, s in enumerate(SLOTS):
        n = d["nomes"][k]
        spc.append('\t\t"%s": {"name": "%s", "fx": "%s", "cmd": "%s", "desc": "%s"},' % (kind(i, s), n, d["fx"], CMD[s], DESC[s]))
    m = {"m": kind(i, "meia"), "v": kind(i, "volta"), "f": kind(i, "frente"), "b": kind(i, "baixo"), "t": kind(i, "tras")}
    extra = ['\t## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões',
             '\t"cmds": {"meia": "%(m)s", "volta": "%(v)s", "frente": "%(f)s", "baixo": "%(b)s", "tras": "%(t)s"},' % m,
             '\t"cpu_cmds": ' + CPU % m + ",",
             '\t## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = %s; ← + ULT = %s' % tuple(d["ults"]),
             '\t"ults": {"frente": {"name": "%s", "cena": "pd_seq"}, "tras": {"name": "%s", "cena": "pd_cai"}},' % tuple(d["ults"])]
    return spc, extra


MARCA = "## poderes de comando novos (27/12/2026"


def aplica_kits():
    for i, d in T.items():
        arq = "scripts/lutadores/%s.gd" % i
        txt = open(arq, encoding="utf-8").read()
        if MARCA in txt:
            continue
        spc, extra = kit_txt(i, d)
        a = txt.index("const KIT := {")
        corpo = txt[a:]
        if '"spc": {' in corpo:
            j = a + corpo.index('"spc": {') + len('"spc": {')
            txt = txt[:j] + "\n" + "\n".join(spc) + "\n\t\t" + txt[j:].lstrip(" ")
            b = txt.index("const KIT := {") + len("const KIT := {")
            txt = txt[:b] + "\n" + "\n".join(extra) + txt[b:]
        else:
            b = a + len("const KIT := {")
            txt = txt[:b] + "\n" + "\n".join(extra) + '\n\t"spc": {\n' + "\n".join(spc) + "\n\t}," + txt[b:]
        open(arq, "w", encoding="utf-8").write(txt)


SPC_LINHA = {  # mesmos tempos e dano da Milly (5.10.45): todos iguais
    "meia": '{"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"}',
    "volta": '{"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"}',
    "frente": '{"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0}',
    "baixo": '{"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"}',
    "tras": '{"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"}',
}
INI, FIM = "\t# >>> poderes novos de todos (GERADO por tools/poderes_todos.py)", "\t# <<< poderes novos de todos"


def bloco(linhas):
    return INI + "\n" + "\n".join(linhas) + "\n" + FIM + "\n"


def troca_bloco(arq, ancora, linhas):
    txt = open(arq, encoding="utf-8").read()
    if INI in txt:
        a = txt.index(INI); b = txt.index(FIM) + len(FIM) + 1
        txt = txt[:a] + bloco(linhas) + txt[b:]
    else:
        j = txt.index(ancora)
        txt = txt[:j] + bloco(linhas) + txt[j:]
    open(arq, "w", encoding="utf-8").write(txt)


def aplica_tabelas():
    spc = ['\t"%s": %s,' % (kind(i, s), SPC_LINHA[s]) for i in T for s in SLOTS]
    troca_bloco("scripts/fighter.gd", '\t# explosão em área (só de quem tem no kit', spc)
    info = ['\t"%s": {"cmd": "%s", "cost": %d},' % (kind(i, s), CMD[s], COST[s]) for i in T for s in SLOTS]
    troca_bloco("scripts/char_db.gd", "}\n\nconst SPECIAL_ORDER", info)
    # tamanho das artes de projétil
    txt = open("scripts/powers.gd", encoding="utf-8").read()
    novos = {d["p"][4:]: d["ph"] for d in T.values() if d["p"].startswith("img:pd_")}
    m = re.search(r"const IMG_SIZE := \{(.*)\}\n", txt)
    atual = m.group(1)
    for n, h in novos.items():
        if '"%s"' % n not in atual:
            atual += ', "%s": %s' % (n, h)
    txt = txt[:m.start(1)] + atual + txt[m.end(1):]
    open("scripts/powers.gd", "w", encoding="utf-8").write(txt)


if __name__ == "__main__":
    assert os.path.isdir("scripts/lutadores"), "rode da pasta fudjango-fight"
    open("scripts/todos_temas.gd", "w", encoding="utf-8").write(temas_gd())
    aplica_kits(); aplica_tabelas()
    print("ok: %d lutadores" % len(T))
