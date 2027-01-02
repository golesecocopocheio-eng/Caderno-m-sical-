"""Acertos no corpo de quem ganhou braços inteiros (ver make_bracos.py), em pixels do desenho:
apaga = tira o resto do braço antigo; clona = repete o tecido que está em (x + dx, y + dy)."""
CORPO = {
    "fujango": [{"op": "clona", "poly": [(262, 236), (318, 190), (330, 236), (322, 296), (290, 300), (250, 300), (240, 288)], "de": (10, 74), "mole": 4}],
    "evilasio": [{"op": "apaga", "poly": [(150, 215), (222, 228), (233, 262), (241, 300), (246, 322), (243, 345), (240, 372), (236, 405), (150, 405)]}],
    "nikoloco": [{"op": "clona", "poly": [(238, 222), (262, 222), (262, 300), (236, 300)], "de": (-22, 0), "mole": 1.5}],
    "macaco": [{"op": "apaga", "poly": [(20, 60), (58, 78), (50, 110), (47, 150), (50, 176), (44, 210), (20, 212)], "mole": 1.2}],
    "puma": [{"op": "apaga", "poly": [(95, 138), (118, 152), (146, 166), (172, 170), (190, 166), (196, 180), (172, 200), (95, 205)], "mole": 1.5}],
    "roqueiro": [{"op": "apaga", "poly": [(500, 205), (535, 205), (535, 310), (500, 310), (504, 262), (497, 232)]}],
}
