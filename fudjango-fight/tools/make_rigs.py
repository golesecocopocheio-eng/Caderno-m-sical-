"""Gera o "esqueleto 2D" de cada lutador a partir do recorte (assets/sprites/<id>.png).

11 ossos: 0 quadril, 1 tronco, 2 cabeça,
          3 braço frente, 4 antebraço frente, 5 braço trás, 6 antebraço trás,
          7 coxa frente, 8 canela frente, 9 coxa trás, 10 canela trás
Saídas em assets/rigs/:
  <id>_w0..w4.png  pesos (RGB, 3 ossos cada; 14 ossos, + 11 pé frente, 12 pé trás, 13 partes soltas)
  <id>.json   juntas (coordenadas normalizadas da imagem, y para baixo)
Uso: python3 tools/make_rigs.py [ids...]   (sem ids = todos os sprites)
"""
import json, os, re, sys
import cv2
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
OUT = os.path.join(ROOT, "assets", "rigs")
WRES = 192
NAMES = ["hips", "torso", "head", "fua", "ffa", "bua", "bfa", "fth", "fsh", "bth", "bsh", "ffoot", "bfoot", "sec"]
# juntas manuais (frações da imagem, x da esquerda, y de cima)
OVERRIDE = {
    # Fudjango pirata (dez/2026): gato tigrado cinza, chapéu de pirata, colete e faixa vermelhos
    "fujango": {"neck": 0.22, "shoulder": 0.28, "hip": 0.55, "joints": {"fsh": (0.44, 0.27), "fel": (0.28, 0.30), "fhand": (0.22, 0.44),
                           "bsh": (0.69, 0.33), "bel": (0.80, 0.42), "bhand": (0.87, 0.25),
                           "fhip": (0.43, 0.57), "fknee": (0.32, 0.74), "fankle": (0.27, 0.88),
                           "bhip": (0.64, 0.57), "bknee": (0.79, 0.73), "bankle": (0.84, 0.87)},
                # recorte em camadas (em % da imagem): cada parte é uma peça separada, o corpo é
                # preenchido por trás dos membros para não abrir buraco quando eles se mexem
                "sec": (0.31, 0.67),
                "polys": {
                    "farm": [(45, 21), (42, 23), (33, 24), (25, 27), (18, 31), (16, 37), (12, 40), (10, 45), (12, 53), (20, 55),
                             (29, 54), (38, 52), (38, 45), (35, 41), (39, 37), (43, 35), (46, 32)],
                    "barm": [(66, 33), (70, 37), (76, 43), (82, 46), (87, 43), (90, 38), (95, 35), (99, 28), (96, 22), (91, 17),
                             (84, 15), (78, 17), (75, 25), (78, 30), (75, 33), (71, 31), (68, 29)],
                    "tail": [(0, 58), (2, 53), (8, 52), (15, 54), (16, 59), (10, 62), (9, 66), (14, 70), (22, 70), (30, 67),
                             (34, 66), (34, 72), (28, 75), (20, 77), (10, 77), (3, 73)],
                    "fleg": [(46, 55), (52, 58), (53, 65), (48, 72), (42, 79), (38, 83), (34, 85), (31, 88), (32, 100), (9, 100),
                             (10, 94), (18, 88), (24, 83), (24, 78), (28, 70), (33, 63), (38, 57)],
                    "body": [(30, 4), (45, 0), (81, 0), (81, 14), (76, 16), (74, 25), (70, 30), (70, 45), (76, 52), (84, 56),
                             (88, 63), (80, 64), (68, 60), (64, 62), (63, 75), (59, 75), (56, 62), (47, 60), (40, 61), (30, 65),
                             (26, 63), (30, 56), (36, 52), (38, 48), (36, 42), (40, 37), (45, 33), (46, 22), (40, 20), (32, 15)],
                    "bleg": [(58, 56), (68, 57), (78, 62), (85, 70), (89, 77), (88, 82), (84, 84), (84, 88), (99, 92), (100, 100),
                             (76, 100), (77, 90), (79, 85), (76, 82), (70, 78), (63, 72), (57, 66)]}},
    # desenho novo (dez/2026): sem contorno manual, peças automáticas a partir das juntas
    "alexandre": {"neck": 0.15, "shoulder": 0.20, "hip": 0.50,
                  "joints": {"fsh": (0.65, 0.20), "fel": (0.76, 0.27), "fhand": (0.90, 0.22),
                             "bsh": (0.25, 0.22), "bel": (0.10, 0.33), "bhand": (0.20, 0.25),
                             "fhip": (0.60, 0.50), "fknee": (0.68, 0.72), "fankle": (0.72, 0.91),
                             "bhip": (0.40, 0.50), "bknee": (0.32, 0.72), "bankle": (0.20, 0.91)},
                  # garrafa na mão de trás; garrafas nos bolsos ficam no quadril
                  "attach": {"bfa": [(0.08, 0.04, 0.30, 0.31)], "hips": [(0.06, 0.48, 0.22, 0.59), (0.53, 0.46, 0.68, 0.56)]}},
    "barolo": {"neck": 0.31, "shoulder": 0.33, "hip": 0.54, "joints": {"fsh": (0.36, 0.31), "fel": (0.27, 0.36), "fhand": (0.21, 0.43),
                          "bsh": (0.66, 0.32), "bel": (0.74, 0.42), "bhand": (0.84, 0.43),
                          "fhip": (0.45, 0.57), "fknee": (0.36, 0.72), "fankle": (0.27, 0.88),
                          "bhip": (0.66, 0.57), "bknee": (0.79, 0.70), "bankle": (0.85, 0.86)},
               # espaguete na mão da frente, rolo de massa na mão de trás
               "attach": {"ffa": [(0.0, 0.25, 0.31, 0.79), (0.31, 0.40, 0.41, 0.62)], "bfa": [(0.77, 0.0, 1.0, 0.56)]}},
    "curumim": {"neck": 0.22, "shoulder": 0.27, "hip": 0.60, "joints": {"fsh": (0.60, 0.28), "fel": (0.68, 0.38), "fhand": (0.78, 0.26),
                           "bsh": (0.33, 0.27), "bel": (0.22, 0.37), "bhand": (0.37, 0.45),
                           "fhip": (0.58, 0.62), "fknee": (0.68, 0.74), "fankle": (0.78, 0.86),
                           "bhip": (0.40, 0.62), "bknee": (0.27, 0.74), "bankle": (0.17, 0.85)},
               # a guitarra INTEIRA (corpo, braço, escala e tarraxas) fica presa ao tronco, recortada
               # à mão; as duas mãos continuam com os braços (antes o meio do braço da guitarra ia
               # com a mão e a guitarra "quebrava" no soco)
               "attach_poly": {"torso": {"menos_so_pele": True, "poly": [(21.6, 48.3), (25.9, 42.6), (31.2, 38.4), (40.7, 36.0), (52.3, 33.2), (56.5, 30.9), (59.2, 31.3), (62.9, 33.2), (84.0, 19.1), (90.4, 15.3), (94.6, 12.5), (98.8, 12.1), (99.9, 14.4), (97.8, 19.1), (93.5, 21.5), (88.3, 22.4), (84.0, 23.8), (73.5, 32.3), (67.1, 36.0), (65.0, 38.9), (65.5, 43.6), (62.9, 46.4), (58.6, 47.3), (54.4, 48.3), (50.2, 53.0), (48.1, 57.7), (44.9, 62.4), (39.6, 64.7), (33.3, 64.3), (26.9, 61.4), (22.7, 55.8)],
                                         "menos": [[(21.6, 36.5), (43.3, 36.5), (43.3, 48.3), (21.6, 48.3)],
                                                   [(72.4, 21.9), (83.0, 21.9), (83.0, 33.7), (72.4, 33.7)]]}}},
    # Léo (arte nova, dez/2026): cabelo black power, mesma pose de lobo
    "leo": {"neck": 0.19, "shoulder": 0.25, "hip": 0.55, "joints": {"fsh": (0.44, 0.26), "fel": (0.27, 0.38), "fhand": (0.17, 0.55),
                       "bsh": (0.75, 0.29), "bel": (0.91, 0.46), "bhand": (0.88, 0.30),
                       "fhip": (0.42, 0.58), "fknee": (0.30, 0.70), "fankle": (0.17, 0.85),
                       "bhip": (0.68, 0.58), "bknee": (0.88, 0.68), "bankle": (0.80, 0.86)},
            "attach": {"hips": [(0.41, 0.64, 0.58, 0.98, "vermelho")]}},
    # Evilásio Pakadelao, o Rei da Resenha (dez/2026): copo na mão de trás, mão da frente nos
    # óculos, caixa de som no ombro (vai com o tronco), capa solta balançando
    "evilasio": {"neck": 0.19, "shoulder": 0.23, "hip": 0.52,
                 "joints": {"fsh": (0.675, 0.30), "fel": (0.79, 0.275), "fhand": (0.62, 0.14),
                            "bsh": (0.415, 0.25), "bel": (0.25, 0.32), "bhand": (0.37, 0.20),
                            "fhip": (0.62, 0.54), "fknee": (0.71, 0.72), "fankle": (0.77, 0.88),
                            "bhip": (0.42, 0.54), "bknee": (0.355, 0.72), "bankle": (0.295, 0.88)},
                 "attach": {"bfa": [(0.33, 0.13, 0.44, 0.235)]},
                 "arm_polys": {"fua": [(67.1, 26.9), (71.9, 25.9), (79.6, 27.8), (81.4, 31.5), (79.0, 34.3), (73.1, 34.3), (68.3, 32.4), (65.9, 29.6)],
                               "ffa": [(57.7, 11.1), (63.6, 8.3), (68.3, 12.0), (71.9, 18.5), (79.0, 22.2), (79.6, 27.8), (73.1, 27.8), (67.1, 23.1), (61.2, 19.4), (57.7, 15.7)],
                               "bua": [(23.3, 29.6), (28.0, 27.8), (34.0, 26.9), (38.7, 23.1), (42.8, 24.1), (42.3, 29.6), (36.3, 33.3), (29.2, 35.2), (24.5, 34.3)],
                               "bfa": [(34.0, 13.9), (42.3, 13.9), (41.7, 22.2), (38.7, 24.5), (34.0, 27.8), (29.2, 30.6), (24.5, 31.5), (22.7, 29.6), (25.7, 25.9), (30.4, 21.3), (32.8, 17.6)]},
                 "ombro_cap": 0.05, "sem_sec": True,
                 # a capa inteira vai com o tronco (antes ficava em tiras, metade em cada perna)
                 "attach_poly": {"torso": [{"menos_so_pele": True, "poly": [(58.9, 2.6), (67.8, 0.0), (97.8, 12.2), (96.7, 21.7), (86.7, 28.7), (73.3, 25.2), (70.0, 21.7), (57.8, 8.7)], "menos": [[(56.7, 10.4), (62.2, 8.7), (67.8, 12.2), (72.2, 17.4), (75.6, 20.9), (73.3, 24.3), (68.9, 24.3), (64.4, 20.9), (58.9, 17.4), (56.7, 13.9)]]},
                     {"cor": "capa", "poly": [(30, 32), (38, 30), (42, 32), (42, 40), (35, 52), (33, 62), (30, 70), (25, 76), (4, 76), (2, 70), (10, 58), (20, 42)]},
                     {"cor": "capa", "poly": [(73, 31), (80, 31), (86, 40), (92, 58), (98, 78), (100, 86), (93, 88), (86, 83), (82, 72), (80, 60), (76, 48), (73, 38)]}]}},
    # forma de poder do Evilásio (Rei da Resenha): segunda foto, hang loose e a caixa de som no alto
    "evilasio_rei": {"neck": 0.15, "shoulder": 0.19, "hip": 0.50,
                     "joints": {"fsh": (0.70, 0.21), "fel": (0.83, 0.27), "fhand": (0.86, 0.23),
                                "bsh": (0.43, 0.18), "bel": (0.39, 0.34), "bhand": (0.47, 0.27),
                                "fhip": (0.62, 0.52), "fknee": (0.667, 0.725), "fankle": (0.725, 0.887),
                                "bhip": (0.47, 0.52), "bknee": (0.45, 0.725), "bankle": (0.39, 0.887)},
                     "arm_polys": {"fua": [(68.7, 20.0), (74.2, 20.9), (78.6, 24.3), (83.0, 26.1), (84.1, 28.7), (79.7, 30.0), (74.2, 27.8), (69.8, 25.2)],
                                   "ffa": [(78.6, 20.9), (85.2, 21.7), (87.5, 25.2), (86.4, 28.7), (83.0, 29.1), (79.7, 26.1), (77.5, 23.0)],
                                   "bua": [(41.0, 15.7), (46.6, 15.2), (47.7, 19.1), (44.4, 22.6), (42.2, 26.1), (40.5, 28.7), (38.8, 34.8), (36.6, 35.7), (36.1, 30.4), (37.7, 21.7), (39.4, 17.4)],
                                   "bfa": [(38.3, 34.8), (39.9, 30.4), (40.5, 28.7), (43.3, 26.1), (46.6, 20.9), (48.8, 20.9), (50.4, 24.3), (53.8, 27.8), (54.5, 30.0), (52.1, 31.3), (46.6, 31.7), (44.4, 33.9), (42.2, 35.7)]},
                     "ombro_cap": 0.05, "sem_sec": True,
                     "attach": {"torso": [(0.58, 0.02, 1.0, 0.25)]},
                     "attach_poly": {"torso": [
                         {"cor": "capa", "poly": [(28, 24), (34, 24), (36, 38), (38, 45), (37, 55), (36, 62), (30, 68), (20, 70), (4, 64), (2, 58), (12, 46), (22, 32)]},
                         {"cor": "capa", "poly": [(70, 36), (76, 34), (80, 45), (84, 60), (86, 75), (87, 88), (82, 90), (78, 80), (76, 66), (73, 52)]}]}},
    # Fábio Mirabelle (dez/2026): kitesurfista em cima da prancha; a perna visível e a prancha
    # andam com o quadril (ele flutua, POSTURA "flutua"); a barra do kite vai com a mão de trás
    # Fábio em pé (forma normal, dez/2026): sem prancha; a prancha e o kite são a forma de poder
    "fabio": {"neck": 0.14, "shoulder": 0.19, "hip": 0.50,
              "joints": {"bsh": (0.20, 0.18), "bel": (0.04, 0.33), "bhand": (0.22, 0.24),
                         "fsh": (0.60, 0.21), "fel": (0.65, 0.31), "fhand": (0.90, 0.36),
                         "bhip": (0.33, 0.52), "bknee": (0.30, 0.73), "bankle": (0.25, 0.92),
                         "fhip": (0.53, 0.52), "fknee": (0.55, 0.73), "fankle": (0.56, 0.92)},
              # o "hang loose" é o braço de trás (fica parado); o da frente é o que soca: a mão fica por cima do braço
              "arm_polys": {"bua": [(20, 15.5), (26, 16), (28, 19), (22, 21), (16, 26), (12, 30), (10, 35), (6, 37), (2, 37),
                                    (0, 33), (2, 28), (6, 23), (12, 18)],
                            "bfa": [(1, 29), (6, 26), (12, 24), (16, 22), (19, 19), (22, 18.5), (24, 21), (26, 22.5), (33, 23),
                                    (34, 24), (34, 28.5), (31, 29.5), (26, 29), (23, 30), (16, 31), (11, 34), (8, 37), (3, 37)],
                            "fua": [(57, 19), (61, 20), (65, 24), (66.5, 29), (66.5, 34), (62, 34), (59, 30), (57, 26)],
                            "ffa": [(64, 28), (70, 28.5), (80, 30), (86, 31), (90, 33), (95, 34), (99, 37), (98, 41), (91, 41),
                                    (88, 38), (84, 37), (76, 35), (70, 35), (65, 35)]},
              "sem_sec": True},
    # Fábio na prancha com o kite: arte da forma de poder (só no SUPER)
    "fabio_kite": {"neck": 0.21, "shoulder": 0.27, "hip": 0.58,
              "joints": {"fsh": (0.27, 0.28), "fel": (0.19, 0.32), "fhand": (0.10, 0.28),
                         "bsh": (0.50, 0.29), "bel": (0.565, 0.28), "bhand": (0.63, 0.235),
                         "fhip": (0.55, 0.60), "fknee": (0.68, 0.55), "fankle": (0.80, 0.76),
                         "bhip": (0.42, 0.62), "bknee": (0.40, 0.70), "bankle": (0.42, 0.78)},
              "sem_sec": True,
              "attach": {"bfa": [(0.58, 0.13, 0.77, 0.30)], "hips": [(0.28, 0.46, 1.0, 1.0)]}},
    # Mathias (arte nova, dez/2026): pincel na mão da frente, paleta na mão de trás
    "mathias": {"neck": 0.19, "shoulder": 0.25, "hip": 0.53,
                "joints": {"fsh": (0.48, 0.205), "fel": (0.367, 0.326), "fhand": (0.245, 0.42),
                           "bsh": (0.715, 0.22), "bel": (0.765, 0.39), "bhand": (0.885, 0.515),
                           "fhip": (0.505, 0.535), "fknee": (0.352, 0.74), "fankle": (0.258, 0.91),
                           "bhip": (0.70, 0.545), "bknee": (0.82, 0.73), "bankle": (0.80, 0.90)},
                # braços recortados à mão + tampa do ombro (sem mancha no ombro com o braço abaixado)
                "arm_polys": {"fua": [(51, 15), (46, 15.5), (41, 17.5), (36.5, 21), (32.5, 25), (30, 29), (30, 33), (33, 36.5), (37, 38), (40.5, 36), (43, 31), (46.5, 27), (50, 23.5), (52, 19)],
                              "ffa": [(41.5, 27.5), (41, 33), (38.5, 38), (34, 39.5), (30, 42), (27, 45.5), (22, 46.5), (19, 44.5), (19.5, 40), (23, 36.5), (27, 33), (31, 30), (35, 27.5), (38.5, 26.5)],
                              "bua": [(70, 20.5), (73.5, 21), (76, 26), (77.5, 31), (78, 36), (77, 40), (74, 40), (72.5, 35), (71.5, 29), (70, 24)],
                              "bfa": [(74, 38.5), (78, 37.5), (81, 41), (85, 45), (90, 48), (94, 50), (93.5, 55), (87, 55.5), (81, 52), (77, 47), (74.5, 42)]},
                "ombro_cap": 0.05,
                "attach": {"ffa": [(0.0, 0.44, 0.24, 0.76), (0.16, 0.40, 0.26, 0.50)], "bfa": [(0.76, 0.35, 1.0, 0.54)],
                           "hips": [(0.54, 0.45, 0.66, 0.90, 'vermelho'), (0.32, 0.40, 0.45, 0.63)]}},
    "jurema": {"joints": {'fsh': (0.644, 0.296), 'fel': (0.798, 0.395), 'fhand': (0.74, 0.224), 'bsh': (0.269, 0.29), 'bel': (0.221, 0.395), 'bhand': (0.26, 0.501), 'fhip': (0.635, 0.599), 'fknee': (0.692, 0.771), 'fankle': (0.788, 0.922), 'bhip': (0.365, 0.599), 'bknee': (0.337, 0.777), 'bankle': (0.25, 0.938)},
               # o rabo inteiro (a curva de cima e o pedaço de baixo) é uma peça só: antes a parte
               # de baixo ia com a perna de trás e a ponta ficava solta no ar
               "attach": {"sec": [(0.0, 0.53, 0.205, 0.77)]}},
    # Zé Carpinteiro (desenho novo, dez/2026): martelo na mão de trás, bolsas de ferramenta no quadril
    "ze": {"neck": 0.18, "shoulder": 0.22, "hip": 0.50,
           "joints": {"fsh": (0.66, 0.25), "fel": (0.80, 0.42), "fhand": (0.83, 0.27),
                      "bsh": (0.40, 0.22), "bel": (0.30, 0.30), "bhand": (0.22, 0.20),
                      "fhip": (0.58, 0.55), "fknee": (0.78, 0.70), "fankle": (0.82, 0.87),
                      "bhip": (0.38, 0.55), "bknee": (0.25, 0.70), "bankle": (0.15, 0.86)},
           # braços recortados à mão (antes o martelo levava junto um retângulo inteiro com o ombro
           # e a manga, que manchavam o ombro quando o braço abaixava)
           "arm_polys": {"bua": [(33, 18), (37, 15.5), (42, 15), (46, 16.5), (47, 21), (46, 27), (43, 32), (37, 34.5), (31, 33.5), (30, 31), (34, 27), (35, 22)],
                         "bfa": [(15, 19), (18, 14.5), (25, 12.5), (31, 13.5), (34.5, 17), (35, 22), (34, 27), (31, 31), (26, 33), (21, 32), (17, 28)],
                         "fua": [(66, 21), (70, 22), (73, 27), (75, 33), (76.5, 38), (78, 42), (76, 45), (72, 45), (70, 40), (68, 33), (66, 27)],
                         "ffa": [(73, 22), (78, 20.5), (84, 22), (87, 26), (87.5, 32), (87, 38), (86, 44), (80, 46), (76, 44.5), (75.5, 38), (74, 32), (72.5, 27)]},
           "ombro_cap": 0.05,
           # só o martelo (cabeça + cabo) vai com a mão
           "attach": {"bfa": [(0.15, 0.0, 0.40, 0.135), (0.11, 0.27, 0.215, 0.37)], "hips": [(0.24, 0.38, 0.36, 0.60), (0.60, 0.44, 0.71, 0.60)]}},
    "ratoneon": {"joints": {'fsh': (0.731, 0.314), 'fel': (0.846, 0.479), 'fhand': (0.923, 0.622), 'bsh': (0.327, 0.314), 'bel': (0.231, 0.465), 'bhand': (0.188, 0.615), 'fhip': (0.635, 0.602), 'fknee': (0.76, 0.779), 'fankle': (0.76, 0.943), 'bhip': (0.452, 0.602), 'bknee': (0.433, 0.779), 'bankle': (0.427, 0.943)}},
    # elenco novo (dez/2026): desenhos aprovados de corpo inteiro, de frente
    # Gaston com o corpo do pôster e os dois braços soltos ao lado, punhos fechados (dez/2026):
    # o punho é o do desenho do chute no pôster; o braço de trás é o da frente espelhado
    "gaston": {"neck": 0.15, "shoulder": 0.20, "hip": 0.50,
               "joints": {"fsh": (0.719, 0.22), "fel": (0.819, 0.416), "fhand": (0.912, 0.543),
                          "bsh": (0.301, 0.217), "bel": (0.2, 0.413), "bhand": (0.108, 0.54),
                          "fhip": (0.594, 0.52), "fknee": (0.656, 0.72), "fankle": (0.703, 0.92),
                          "bhip": (0.391, 0.52), "bknee": (0.304, 0.72), "bankle": (0.234, 0.92)},
               "arm_polys": {
                   "fua": [(68.1, 18.2), (72.9, 18.9), (78.3, 22.7), (82.8, 30.5), (86.3, 37.4), (89.1, 44.3), (80.7, 45.7), (76.1, 41.9), (72.7, 38.0), (71.5, 33.6), (72.7, 31.0), (70.1, 25.1)],
                   "bua": [(33.9, 17.9), (29.0, 18.6), (23.7, 22.4), (19.2, 30.2), (15.6, 37.1), (12.9, 44.0), (21.3, 45.4), (25.9, 41.6), (29.3, 37.7), (30.4, 33.3), (29.3, 30.7), (31.9, 24.8)],
                   "ffa": [(77.1, 43.3), (88.8, 42.8), (92.3, 49.2), (100.6, 51.8), (101.9, 59.8), (96.0, 61.6), (83.3, 61.1), (81.2, 55.7), (81.9, 50.7)],
                   "bfa": [(24.8, 43.0), (13.1, 42.5), (9.7, 48.9), (1.4, 51.5), (0.0, 59.5), (6.0, 61.3), (18.6, 60.8), (20.7, 55.4), (20.0, 50.4)]},
               "ombro_cap": 0.05, "sem_sec": True,
               # a camiseta continua por baixo dos braços
               "corpo_sob_braco": [(29.7, 18), (46.1, 16.5), (53.1, 22), (45.3, 28), (36.7, 34), (34.4, 39), (31.6, 34.5), (28.9, 28.5), (29.3, 21)]},
    # Kelvin musculoso (tools/corpo_forte.py: ID=kelvin LARG=1.18 CX=0.5 Y0=0.6 Y1=0.7; rosto intacto; juntas convertidas)
    "kelvin": {"neck": 0.14, "shoulder": 0.19, "hip": 0.50,
               "joints": {"fsh": (0.800, 0.245), "fel": (0.874, 0.44), "fhand": (0.855, 0.57),
                          "bsh": (0.235, 0.245), "bel": (0.195, 0.43), "bhand": (0.136, 0.56),
                          "fhip": (0.628, 0.53), "fknee": (0.692, 0.71), "fankle": (0.717, 0.92),
                          "bhip": (0.362, 0.53), "bknee": (0.308, 0.71), "bankle": (0.283, 0.92)},
               "arm_polys": {
                   # braço começa na costura do ombro (antes levava uma cunha da camiseta até a gola,
                   # que virava uma "lasca" fina no ombro quando o braço subia)
                   "bua": [(25.0, 18.5), (20.5, 20.5), (17.5, 25), (16.5, 30), (16.5, 36), (15.5, 44), (25.4, 43), (29.3, 38), (30.0, 33), (27.5, 29), (26.5, 24)],
                   "bfa": [(13.6, 42), (26.4, 42), (24.4, 48), (20.4, 54), (18.5, 58), (14.7, 61), (8.6, 60), (6.7, 55), (9.6, 49)],
                   "fua": [(76.5, 18.5), (82.0, 19.5), (88.0, 22), (93.3, 25.5), (96.3, 31), (96.3, 38), (95.3, 45), (81.5, 45), (79.6, 38), (77.5, 32), (76.2, 27), (75.8, 22)],
                   "ffa": [(81.5, 43), (95.3, 43), (94.3, 50), (92.4, 55), (88.4, 59), (84.9, 62), (78.9, 64), (75.0, 63), (73.8, 59), (73.8, 55), (77.5, 51), (80.5, 49)]},
               # a mão da frente está em cima da bermuda preta: a bermuda fica no corpo
               "arm_skin": ["ffa", "bfa"],
               # "tampa" do ombro: o deltoide (com a manga) também fica no corpo, então ao levantar
               # o braço o ombro não some nem afina na axila (o braço desenha por cima dele)
               "ombro_cap": 0.055},
    # garrafa de Fernet Cola na mão da frente (vai junto com o antebraço)
    "nikoloco": {"neck": 0.14, "shoulder": 0.19, "hip": 0.48,
                 "joints": {"fsh": (0.80, 0.19), "fel": (0.97, 0.30), "fhand": (0.86, 0.37),
                            "bsh": (0.30, 0.20), "bel": (0.15, 0.32), "bhand": (0.33, 0.13),
                            "fhip": (0.62, 0.50), "fknee": (0.70, 0.74), "fankle": (0.76, 0.93),
                            "bhip": (0.38, 0.50), "bknee": (0.30, 0.74), "bankle": (0.20, 0.93)},
                 "arm_polys": {
                     "bua": [(25, 18), (32, 17), (33, 24), (29, 30), (22, 34), (15, 34), (17, 28), (21, 22)],
                     "bfa": [(24, 6), (28, 6), (30, 10), (36, 11), (40, 13), (45, 15), (44, 18), (36, 19), (30, 22), (24, 28), (20, 33), (12, 34), (11, 30), (15, 24), (20, 18), (23, 12)],
                     # manga preta (atrás da garrafa) até o cotovelo, na borda direita
                     "fua": [(73, 15), (80, 14), (88, 18), (95, 23), (99, 28), (97, 32), (90, 31), (82, 30), (76, 32), (73, 26)],
                     # antebraço tatuado + mão + garrafa
                     "ffa": [(80, 20), (86, 19), (92, 22), (97, 28), (100, 31), (100, 37), (96, 40), (88, 42), (80, 42), (76, 40), (76, 30)]},
              "ombro_cap": 0.05},
    "milly": {"neck": 0.151, "shoulder": 0.200, "hip": 0.491,
              "joints": {"fsh": (0.801, 0.229), "fel": (0.903, 0.374), "fhand": (0.792, 0.471),
                         "bsh": (0.322, 0.248), "bel": (0.05, 0.31), "bhand": (0.276, 0.190),
                         "fhip": (0.691, 0.520), "fknee": (0.737, 0.714), "fankle": (0.755, 0.917),
                         "bhip": (0.396, 0.520), "bknee": (0.340, 0.714), "bankle": (0.294, 0.917)},
              # arte inteira (dez/2026): cotovelo do "hang loose" não fica mais cortado
              # mão da frente na cintura e "hang loose" perto do rosto: braços recortados à mão
              "arm_polys": {
                  "fua": [(75.5, 19.0), (81.1, 20.0), (85.7, 23.8), (89.4, 26.7), (94.0, 29.7), (96.7, 34.5), (96.7, 37.4), (88.4, 38.4), (84.7, 36.4), (81.1, 34.5), (82.9, 30.6), (81.1, 26.7), (76.4, 23.8)],
                  "ffa": [(84.7, 36.4), (96.7, 36.4), (97.6, 41.3), (95.8, 45.2), (91.2, 47.1), (85.7, 49.1), (81.1, 51.0), (76.4, 51.0), (72.8, 50.0), (71.8, 48.1), (74.6, 46.1), (79.2, 45.2), (82.0, 43.2), (82.0, 39.4)],
                  "bua": [(9, 32), (13, 29), (16, 26), (22, 25.5), (28, 25), (31, 24), (33, 25), (32.5, 30), (30, 33), (24, 33.5), (18, 34), (12, 34.5), (6, 34), (3, 33)],
                  "bfa": [(17, 12), (21.5, 12), (21.5, 17), (28, 16), (31, 17.5), (32, 21), (34.5, 22.5), (33.5, 24.5), (28, 25), (22, 25.5), (16, 26), (13, 29), (9, 32), (4, 33), (1, 31), (1, 26), (4, 22), (9, 20), (14, 18), (16, 16)]},
              "ombro_cap": 0.05,
              # o braço da frente leva só a pele (a alça e o lado do top azul ficam no corpo)
              "arm_skin": ["fua"]},
}


# juntas conferidas à mão, uma por uma, em cima de cada desenho (x, y em frações da imagem)
# ordem: ombro, cotovelo, mão (frente e trás) e quadril, joelho, tornozelo (frente e trás)
JUNTAS = {
    "touro": {"fsh": (0.74, 0.27), "fel": (0.85, 0.42), "fhand": (0.88, 0.52), "bsh": (0.30, 0.28), "bel": (0.10, 0.37), "bhand": (0.27, 0.24), "fhip": (0.65, 0.58), "fknee": (0.75, 0.75), "fankle": (0.82, 0.87), "bhip": (0.40, 0.58), "bknee": (0.20, 0.75), "bankle": (0.15, 0.87)},
    "carneiro": {"fsh": (0.75, 0.25), "fel": (0.80, 0.42), "fhand": (0.35, 0.36), "bsh": (0.22, 0.25), "bel": (0.17, 0.40), "bhand": (0.62, 0.35), "fhip": (0.62, 0.56), "fknee": (0.65, 0.72), "fankle": (0.70, 0.86), "bhip": (0.38, 0.56), "bknee": (0.30, 0.72), "bankle": (0.20, 0.86)},
    "jacare": {"fsh": (0.72, 0.25), "fel": (0.85, 0.38), "fhand": (0.40, 0.30), "bsh": (0.28, 0.25), "bel": (0.17, 0.38), "bhand": (0.65, 0.30), "fhip": (0.62, 0.58), "fknee": (0.70, 0.75), "fankle": (0.72, 0.87), "bhip": (0.38, 0.58), "bknee": (0.25, 0.75), "bankle": (0.22, 0.87)},
    "jaguar": {'fsh': (0.62, 0.27), 'fel': (0.82, 0.42), 'fhand': (0.72, 0.24), 'bsh': (0.38, 0.16), 'bel': (0.13, 0.32), 'bhand': (0.38, 0.26), 'fhip': (0.6, 0.55), 'fknee': (0.76, 0.72), 'fankle': (0.82, 0.86), 'bhip': (0.42, 0.55), 'bknee': (0.27, 0.72), 'bankle': (0.18, 0.86)},
    "javali": {"fsh": (0.72, 0.24), "fel": (0.90, 0.42), "fhand": (0.82, 0.31), "bsh": (0.18, 0.23), "bel": (0.08, 0.40), "bhand": (0.37, 0.34), "fhip": (0.62, 0.58), "fknee": (0.78, 0.75), "fankle": (0.78, 0.87), "bhip": (0.38, 0.58), "bknee": (0.25, 0.75), "bankle": (0.20, 0.87)},
    "macaco": {"fsh": (0.27, 0.23), "fel": (0.14, 0.33), "fhand": (0.08, 0.25), "bsh": (0.70, 0.24), "bel": (0.88, 0.43), "bhand": (0.85, 0.33), "fhip": (0.38, 0.58), "fknee": (0.30, 0.74), "fankle": (0.20, 0.87), "bhip": (0.62, 0.58), "bknee": (0.70, 0.74), "bankle": (0.75, 0.86)},
    "onca": {"fsh": (0.70, 0.25), "fel": (0.90, 0.42), "fhand": (0.85, 0.30), "bsh": (0.20, 0.27), "bel": (0.10, 0.38), "bhand": (0.37, 0.28), "fhip": (0.65, 0.58), "fknee": (0.80, 0.74), "fankle": (0.82, 0.87), "bhip": (0.40, 0.58), "bknee": (0.25, 0.74), "bankle": (0.15, 0.87)},
    "pantera": {"fsh": (0.68, 0.26), "fel": (0.85, 0.38), "fhand": (0.80, 0.21), "bsh": (0.38, 0.27), "bel": (0.15, 0.37), "bhand": (0.30, 0.24), "fhip": (0.60, 0.57), "fknee": (0.68, 0.73), "fankle": (0.72, 0.88), "bhip": (0.42, 0.57), "bknee": (0.33, 0.73), "bankle": (0.20, 0.88)},
    "puma": {'fsh': (0.68, 0.26), 'fel': (0.86, 0.4), 'fhand': (0.77, 0.22), 'bsh': (0.34, 0.27), 'bel': (0.22, 0.37), 'bhand': (0.36, 0.2), 'fhip': (0.6, 0.55), 'fknee': (0.75, 0.72), 'fankle': (0.78, 0.88), 'bhip': (0.38, 0.55), 'bknee': (0.25, 0.72), 'bankle': (0.13, 0.89)},
    "raposa": {"fsh": (0.70, 0.23), "fel": (0.90, 0.38), "fhand": (0.80, 0.27), "bsh": (0.25, 0.23), "bel": (0.10, 0.37), "bhand": (0.27, 0.25), "fhip": (0.60, 0.57), "fknee": (0.72, 0.73), "fankle": (0.78, 0.88), "bhip": (0.38, 0.57), "bknee": (0.30, 0.73), "bankle": (0.25, 0.88)},
    "roqueiro": {"fsh": (0.37, 0.37), "fel": (0.27, 0.45), "fhand": (0.28, 0.30), "bsh": (0.60, 0.32), "bel": (0.83, 0.37), "bhand": (0.85, 0.13), "fhip": (0.42, 0.58), "fknee": (0.35, 0.72), "fankle": (0.25, 0.83), "bhip": (0.58, 0.58), "bknee": (0.68, 0.72), "bankle": (0.75, 0.83)},
    "tatubala": {"fsh": (0.62, 0.28), "fel": (0.88, 0.40), "fhand": (0.80, 0.25), "bsh": (0.20, 0.27), "bel": (0.12, 0.40), "bhand": (0.30, 0.24), "fhip": (0.60, 0.58), "fknee": (0.72, 0.74), "fankle": (0.80, 0.87), "bhip": (0.40, 0.58), "bknee": (0.25, 0.75), "bankle": (0.15, 0.87)},
}
for _id, _j in JUNTAS.items():
    _j = dict(_j)
    if _j.pop("rabo_na_perna", False):
        OVERRIDE.setdefault(_id, {})["rabo_na_perna"] = True
    OVERRIDE.setdefault(_id, {}).setdefault("joints", {}).update(_j)

# Roqueiro: o braço da mão do rock recortado à mão (antes a mão ia junto com a cabeça e o braço
# não conseguia abaixar). O braço do microfone fica como está.
OVERRIDE["roqueiro"]["ombro_cap"] = 0.085
OVERRIDE["roqueiro"]["arm_polys"] = {
    "bua": [(64, 30), (69, 28.5), (74, 27), (78, 24.5), (80, 31), (82, 37), (79, 39), (72, 38), (66, 37), (63, 34)],
    "bfa": [(78, 2), (84, 1.5), (88, 6), (92, 4), (97, 5), (98, 9), (95, 14), (92, 19), (88, 24), (87, 30), (88, 36), (84, 38), (79, 37), (77, 30), (78, 24), (79, 18), (77, 12), (77, 6)],
}


def seg_dist(xx, yy, p, q):
    px, py = p; qx, qy = q
    vx, vy = qx - px, qy - py
    L = max(vx * vx + vy * vy, 1e-6)
    t = np.clip(((xx - px) * vx + (yy - py) * vy) / L, 0, 1)
    return np.hypot(xx - (px + t * vx), yy - (py + t * vy))


def faces():
    """Para que lado cada arte olha ("face" na ficha de scripts/lutadores/<id>.gd)."""
    res = {}
    d = os.path.join(ROOT, "scripts", "lutadores")
    for fn in os.listdir(d):
        if fn.endswith(".gd"):
            f = re.search(r'"face": (-?\d)', open(os.path.join(d, fn), encoding="utf-8").read())
            if f: res[fn[:-3]] = int(f.group(1))
    return res


def track_leg(a, side_mask, y0, y1, x_start):
    """Segue a perna linha a linha (ignora rabo e outros pedaços)."""
    H, W = a.shape
    leg = np.zeros_like(a)
    cx = x_start
    centers = {}
    for y in range(int(y0), int(y1) + 1):
        row = a[y] & side_mask[y]
        xs = np.where(row)[0]
        if len(xs) == 0:
            continue
        # quebra em trechos contínuos
        splits = np.where(np.diff(xs) > 2)[0]
        runs = np.split(xs, splits + 1)
        best = min(runs, key=lambda r: abs((r[0] + r[-1]) / 2 - cx))
        if abs((best[0] + best[-1]) / 2 - cx) > W * 0.18:
            continue
        leg[y, best[0]:best[-1] + 1] = True
        cx = 0.7 * cx + 0.3 * (best[0] + best[-1]) / 2
        centers[y] = (best[0] + best[-1]) / 2
    return leg, centers


def rig(id_, face):
    im = Image.open(os.path.join(SPR, id_ + ".png")).convert("RGBA")
    a = np.array(im)[..., 3] > 60
    H, W = a.shape
    ys = np.where(a.any(1))[0]; top, bot = ys[0], ys[-1]; h = bot - top
    o = OVERRIDE.get(id_, {})
    Y = lambda f: top + h * f
    neck_y = Y(o.get("neck", 0.21)); sh_y = Y(o.get("shoulder", 0.29)); hip_y = Y(o.get("hip", 0.56))
    rows = []
    for r in range(int(sh_y + (hip_y - sh_y) * 0.55), int(hip_y)):
        xs = np.where(a[r])[0]
        if len(xs): rows.append((xs[0], xs[-1]))
    ws = np.array(rows)
    cx = float(np.median((ws[:, 0] + ws[:, 1]) / 2)) + o.get("cx", 0.0) * h
    hw = min(float(np.median(ws[:, 1] - ws[:, 0])) / 2, h * 0.16)
    head_cols = np.where(a[top:int(neck_y)].any(0))[0]
    hx = float(np.mean(head_cols)) if len(head_cols) else cx
    fs = face
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    rel = (xx - cx) * fs
    J = {}
    # ---------------- pernas
    leg_y0 = hip_y + h * 0.02
    legs = {}
    for name, sgn in (("f", 1), ("b", -1)):
        side = (rel * sgn) >= -hw * 0.1
        start = cx + fs * sgn * hw * 0.45
        leg, cen = track_leg(a, side, leg_y0, bot, start)
        legs[name] = leg
        # joelho um pouco acima do meio; tornozelo no alto do sapato/bota (não na sola),
        # assim o pé inteiro fica com o osso do pé e a canela não leva a bota esticada
        ky = hip_y + (bot - hip_y) * 0.46
        ay = bot - (bot - hip_y) * 0.2
        def cy(y):
            ks = [k for k in cen if abs(k - y) < h * 0.03]
            return float(np.mean([cen[k] for k in ks])) if ks else start
        J[name + "hip"] = (cy(leg_y0 + h * 0.03), hip_y + h * 0.04)
        J[name + "knee"] = (cy(ky), ky)
        J[name + "ankle"] = (cy(ay), ay)
    # ---------------- braços
    arm_band = (yy > sh_y - h * 0.08) & (yy < hip_y + h * 0.04)
    arms = {}
    manual = o.get("joints", {})
    R = h * 0.075
    for name, sgn in (("f", 1), ("b", -1)):
        sh = (cx + fs * sgn * hw * 0.85, sh_y)
        reg = arm_band & a & ((rel * sgn) > hw * 0.6)
        py, px = np.where(reg)
        if len(px) >= 30:
            # punho = ponto mais para fora na altura do peito
            score = (px - cx) * fs * sgn - 0.6 * np.abs(py - (sh_y + h * 0.1))
            sel = score >= np.percentile(score, 98)
            hand = (float(px[sel].mean()), float(py[sel].mean()))
        else:
            hand = (sh[0] + fs * sgn * h * 0.08, sh[1] + h * 0.18)
        el = (sh[0] * 0.45 + hand[0] * 0.55 + fs * sgn * h * 0.02, max(sh[1], hand[1]) + h * 0.07)
        if name + "sh" in manual: sh = tuple(np.array(manual[name + "sh"]) * [W, H])
        if name + "el" in manual: el = tuple(np.array(manual[name + "el"]) * [W, H])
        if name + "hand" in manual: hand = tuple(np.array(manual[name + "hand"]) * [W, H])
        J[name + "sh"] = sh; J[name + "el"] = el; J[name + "hand"] = hand
        d1 = seg_dist(xx, yy, sh, el); d2 = seg_dist(xx, yy, el, hand)
        near = a & (np.minimum(d1, d2) < R) & (yy > neck_y)
        dh = np.hypot(xx - hand[0], yy - hand[1])
        near |= a & (dh < R * 1.4) & (yy > neck_y - h * 0.03)
        arms[name] = (near & (d1 < d2), near & (d1 >= d2))
    for key in ("fhip", "fknee", "fankle", "bhip", "bknee", "bankle"):
        if key in manual:
            J[key] = tuple(np.array(manual[key]) * [W, H])
    J["neck"] = (hx, neck_y); J["hip"] = (cx, hip_y)
    # ---------------- máscaras
    m = {}
    m["fua"], m["ffa"] = arms["f"]; m["bua"], m["bfa"] = arms["b"]
    armall = m["fua"] | m["ffa"] | m["bua"] | m["bfa"]
    # pernas: cada pixel abaixo do quadril vai para o osso de perna mais próximo
    below = a & (yy > hip_y - h * 0.02) & ~armall
    segs = {}
    for name in ("f", "b"):
        segs[name + "th"] = seg_dist(xx, yy, J[name + "hip"], J[name + "knee"])
        segs[name + "sh"] = seg_dist(xx, yy, J[name + "knee"], J[name + "ankle"])
        # pé: região em volta do tornozelo até a sola
        fa = J[name + "ankle"]
        segs[name + "sh"] = np.minimum(segs[name + "sh"], np.hypot((xx - fa[0]) * 0.6, np.maximum(yy - fa[1], 0) * 0.3 + np.maximum(fa[1] - yy, 0)))
    keys = ["fth", "fsh", "bth", "bsh"]
    stack = np.stack([segs[k] for k in keys])
    nearest = np.argmin(stack, 0); dmin = stack.min(0)
    tracked = legs["f"] | legs["b"]
    legzone = below & ((dmin < h * 0.11) | tracked | (yy > bot - h * 0.15))
    for i, k in enumerate(keys):
        m[k] = legzone & (nearest == i)
    # pé (abaixo do tornozelo) fica com o osso do pé, que não gira com a canela
    for name in ("f", "b"):
        ay = J[name + "ankle"][1] - h * 0.015
        m[name + "foot"] = m[name + "sh"] & (yy > ay)
        m[name + "sh"] = m[name + "sh"] & ~m[name + "foot"]
    legall = legzone
    m["head"] = (yy < neck_y) & ~armall
    m["hips"] = (yy >= hip_y - h * 0.06) & ~armall & ~legall & (yy >= neck_y)
    m["torso"] = (yy >= neck_y) & (yy < hip_y - h * 0.06) & ~armall
    # movimento secundário: partes soltas fora da coluna do corpo (rabo, saia, acessórios)
    out_col = np.abs(xx - cx) > hw * 1.15
    loose = a & (yy > neck_y + h * 0.1) & ~armall & ~legall
    sec = loose & out_col
    lab, n = ndimage.label(sec)
    if n:
        sz = ndimage.sum(sec, lab, range(1, n + 1))
        sec = np.isin(lab, 1 + np.where(sz > h * h * 0.002)[0])
    if o.get("sem_sec"):
        # lutador sem parte solta (o desenho inclinado fazia um pedaço do tronco balançar sozinho)
        sec = np.zeros_like(sec)
    m["sec"] = sec
    m["hips"] = m["hips"] & ~sec
    m["torso"] = m["torso"] & ~sec
    if sec.any():
        py, px = np.where(sec)
        side = np.sign(np.mean(px) - cx) or -fs
        J["sec"] = (cx + side * hw * 0.95, float(np.clip(np.mean(py), hip_y - h * 0.1, hip_y + h * 0.08)))
    else:
        J["sec"] = (cx - fs * hw, hip_y)
    if "polys" in o:
        m, J = poly_masks(o, a, J, W, H, h, neck_y, hip_y)
    # braços com contorno manual (em % da imagem): para braço dobrado, mão na cintura ou
    # "hang loose" perto do rosto, onde o recorte automático levaria pedaço de roupa ou do rosto
    if "arm_polys" in o:
        for bone, pts in o["arm_polys"].items():
            pm = poly_mask(pts, W, H) & a
            if bone in o.get("arm_skin", []):
                # mão em cima da roupa: só a pele (e o contorno colado nela) vai com a mão
                hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
                sk = (hsv_[..., 0] >= 3) & (hsv_[..., 0] <= 28) & (hsv_[..., 1] > 70) & (hsv_[..., 2] > 70) & pm
                sk = ndimage.binary_fill_holes(ndimage.binary_closing(sk, iterations=2))
                lab_, n_ = ndimage.label(sk)
                if n_:
                    big = np.argmax(ndimage.sum(sk, lab_, range(1, n_ + 1))) + 1
                    sk = lab_ == big
                pm = pm & ndimage.binary_dilation(sk, iterations=3)
            # leva junto o contorno preto do desenho em volta do braço (senão fica uma
            # linha fina "solta" no corpo quando o braço se mexe)
            dk = max(3, int(h * 0.008)) | 1
            pm = cv2.dilate(pm.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (dk, dk))).astype(bool) & a
            freed = m[bone] & ~pm
            for k in NAMES:
                m[k] = m[k] & ~pm
            m[bone] = pm
            # o que era braço e não é mais volta para o tronco (em cima) ou quadril (embaixo)
            m["torso"] |= freed & (yy < hip_y - h * 0.06) & (yy >= neck_y)
            m["head"] |= freed & (yy < neck_y)
            m["hips"] |= freed & (yy >= hip_y - h * 0.06)
        # lascas finas (contorno, brilho branco da arte) que sobraram no corpo do lado de
        # fora do braço vão junto com o braço mais perto
        armsm = {k: m[k] for k in ("fua", "ffa", "bua", "bfa")}
        rest = a & ~(armsm["fua"] | armsm["ffa"] | armsm["bua"] | armsm["bfa"])
        thin = rest & ~(cv2.morphologyEx(rest.astype(np.uint8), cv2.MORPH_OPEN, np.ones((15, 15), np.uint8)) > 0)
        dists = {k: ndimage.distance_transform_edt(~v) for k, v in armsm.items()}
        stack = np.stack([dists[k] for k in armsm]); idx = np.argmin(stack, 0); dmin = stack.min(0)
        give = thin & (dmin < h * 0.05)
        if o.get("ombro_cap"):
            # com a tampa do ombro, o contorno da camiseta acima da axila é do tronco (no braço
            # ele virava uma lasca fina espetada no ombro quando o braço subia)
            ytop = (J["fsh"][1] + J["bsh"][1]) * 0.5 + h * 0.06
            # ... mas o contorno do lado de fora do ombro (a borda da manga) continua com o braço
            fora = (xx > max(J["fsh"][0], J["bsh"][0])) | (xx < min(J["fsh"][0], J["bsh"][0]))
            give &= (yy > ytop) | fora
        for i, k in enumerate(armsm):
            sel = give & (idx == i)
            for kk in NAMES:
                m[kk] = m[kk] & ~sel
            m[k] = m[k] | sel
    # objetos presos a um osso (armas, instrumentos): caixas em frações da imagem
    for bone, boxes in o.get("attach", {}).items():
        for box in boxes:
            x0, y0, x1, y1 = box[:4]
            bx = a & (xx >= x0 * W) & (xx <= x1 * W) & (yy >= y0 * H) & (yy <= y1 * H)
            if len(box) > 4 and box[4] == "madeira":
                # só a paleta de madeira (e as tintas em cima dela)
                hsvb = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV)
                wood = bx & (hsvb[..., 0] >= 5) & (hsvb[..., 0] <= 24) & (hsvb[..., 1] > 50) & (hsvb[..., 2] > 110)
                wood = ndimage.binary_opening(wood, iterations=1)
                lab_, n_ = ndimage.label(wood)
                if n_:
                    big = np.argmax(ndimage.sum(np.ones_like(lab_), lab_, range(1, n_ + 1))) + 1
                    wood = ndimage.binary_fill_holes(ndimage.binary_closing(lab_ == big, iterations=4))
                bx = bx & ndimage.binary_dilation(wood, iterations=2)
            if len(box) > 4 and box[4] == "vermelho":
                # só o pano vermelho dentro da caixa (a perna que passa atrás continua sendo perna)
                rgb = np.array(im)[..., :3].astype(int)
                red = bx & (rgb[..., 0] > 70) & (rgb[..., 0] > rgb[..., 1] * 1.5) & (rgb[..., 0] > rgb[..., 2] * 1.5)
                red = ndimage.binary_opening(red, iterations=1)
                # o pano inteiro, com as dobras escuras: fecha buracos e pega a borda
                red = ndimage.binary_fill_holes(ndimage.binary_closing(red, iterations=3))
                bx = bx & ndimage.binary_dilation(red, iterations=2)
            for k in NAMES:
                m[k] = m[k] & ~bx
            m[bone] = m[bone] | bx
    # objeto com contorno à mão (ex.: a guitarra do Curumim): vai inteiro com um osso, menos
    # as mãos que estão em cima dele (continuam com os braços)
    fixo = np.zeros((H, W), bool)   # pixels com dono escolhido à mão (a limpeza de ilhas não mexe)
    ap = []
    for bone, spec in o.get("attach_poly", {}).items():
        for sp_ in (spec if isinstance(spec, list) else [spec]):
            ap.append((bone, sp_))
    for bone, spec in ap:
        pm = poly_mask(spec["poly"], W, H) & a
        if spec.get("cor") == "capa":
            # só o tecido da capa (preto ou dourado); pele, mão e roupa continuam onde estão
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            pm &= (hsv_[..., 2] < 70) | ((hsv_[..., 0] >= 12) & (hsv_[..., 0] <= 35) & (hsv_[..., 1] > 110) & (hsv_[..., 2] > 120))
            pm = ndimage.binary_closing(pm, iterations=2) & a
        cor = None
        if spec.get("menos_so_pele"):
            # dentro das mãos, só o que não tem cor de instrumento sai com a mão (vermelho,
            # creme/metal e a escala escura continuam no instrumento)
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            cor = (hsv_[..., 1] < 60) | (hsv_[..., 2] < 90) | (((hsv_[..., 0] < 7) | (hsv_[..., 0] > 170)) & (hsv_[..., 1] > 110))
        for q in spec.get("menos", []):
            mq = poly_mask(q, W, H)
            if cor is not None:
                mq &= ~cor
            pm &= ~mq
        fixo |= pm
        for k in NAMES:
            m[k] = m[k] & ~pm
        m[bone] = m[bone] | pm
    # rabo que nasce por trás da perna de trás (o desenho mostra ele em pedaços dos dois
    # lados da perna): anda junto com a coxa de trás, senão os pedaços se soltam
    rabo = m["sec"].copy()
    if o.get("rabo_na_perna"):
        m["bth"] = m["bth"] | m["sec"]; m["sec"] = np.zeros_like(m["sec"])
    sig = h * 0.025
    # cada pixel do desenho tem um dono; o que sobrar (rabo, saia larga...) segue o quadril
    lab = np.full((H, W), -1, np.int32)
    for i, k in enumerate(NAMES):
        lab[m[k] & a & (lab < 0)] = i
    lab[a & (lab < 0)] = 0
    # o fundo transparente em volta de cada membro anda junto com o membro mais perto
    # (antes ficava preso ao quadril e esticava a bota/a mão em "lascas" no chute e no soco)
    own = lab >= 0
    _, (iy, ix) = ndimage.distance_transform_edt(~own, return_indices=True)
    lab = lab[iy, ix]
    wl = [ndimage.gaussian_filter((lab == i).astype(float), sig) for i in range(len(NAMES))]
    tot = np.maximum(sum(wl), 1e-4)
    wl = [w / tot for w in wl]
    os.makedirs(OUT, exist_ok=True)
    # recorte em peças: com contorno manual (polys) ou automático, a partir dos ossos.
    # Braço = duas peças rígidas (braço e antebraço), como num boneco de recorte: ao esticar
    # um braço desenhado dobrado nada estica, o antebraço só gira em volta do cotovelo.
    arms = {k: m[k] & a for k in ("fua", "ffa", "bua", "bfa")}
    armall = arms["fua"] | arms["ffa"] | arms["bua"] | arms["bfa"]
    if "polys" in o:
        own = layer_owner(o, a, W, H)
        left = (own.pop("farm") | own.pop("barm")) & ~armall
        for k in ("fleg", "bleg", "tail", "body"):
            own[k] = own[k] & ~armall
        own["body"] = own["body"] | left
        own.update(arms)
        core = cv2.dilate(poly_mask(o["polys"]["body"], W, H).astype(np.uint8), np.ones((9, 9), np.uint8)) > 0
        reach = h * 0.05
    else:
        own = auto_owner(m, a)
        # contorno do corpo "fechado": cobre onde o braço passava na frente do peito,
        # mas não onde o braço estava solto no ar
        k = max(3, int(h * 0.14)) | 1
        # braço desenhado na frente da barriga (braços cruzados, punho no peito): o corpo
        # continua por baixo dele; braço solto para fora do tronco não vira corpo
        torso_col = (np.abs(xx - cx) < hw * 1.25) & (yy > neck_y) & (yy < hip_y + h * 0.04)
        core = cv2.morphologyEx((own["body"] | (armall & torso_col)).astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))) > 0
        reach = h * 0.2
        if "arm_polys" in o:
            # braço recortado à mão: o corpo só se completa por dentro do contorno do tronco
            # (o vão entre o braço e o tronco fica vazio, sem mancha quando o braço se mexe)
            k2 = max(3, int(h * 0.02)) | 1
            core = cv2.morphologyEx(own["body"].astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k2, k2))) > 0
            reach = h * 0.06
    if "corpo_sob_braco" in o:
        core = core | (poly_mask(o["corpo_sob_braco"], W, H) & a)
        reach = h * 0.12
    # o corpo também tem preenchimento por baixo do alto das coxas (não abre buraco na virilha)
    yy_, xx_ = np.mgrid[0:H, 0:W]
    legtop = (own["fleg"] | own["bleg"]) & (yy_ < hip_y + h * 0.08) & ~rabo
    core = (core | legtop) & ~rabo   # o corpo nunca pinta uma cópia do rabo
    own = ilhas_soltas(own, a, h, fixo)
    rw = max(8, int(round(WRES * W / H)))
    lay = export_layers(id_, im, own, core, reach, W, H, h, m, h * 0.012, rw, J, legtop, float(o.get("ombro_cap", 0.0)))
    # 5 imagens RGB (3 ossos cada), sem canal alfa: redimensionar ou comprimir uma imagem
    # RGBA apaga as cores onde o alfa é zero, e com isso sumiam os pesos de vários ossos.
    for t in range(5):
        ch = [cv2.resize(np.clip(w * 255, 0, 255).astype(np.float32), (rw, WRES), interpolation=cv2.INTER_AREA)
              for w in wl[t * 3:t * 3 + 3]]
        while len(ch) < 3: ch.append(np.zeros_like(ch[0]))
        Image.fromarray(np.clip(np.dstack(ch) + 0.5, 0, 255).astype(np.uint8), "RGB").save(os.path.join(OUT, "%s_w%d.png" % (id_, t)))
        open(os.path.join(OUT, "%s_w%d.png.import" % (id_, t)), "w").write(
            '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/rigs/%s_w%d.png"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=false\nprocess/fix_alpha_border=false\nprocess/premult_alpha=false\n' % (id_, t))
    piv = {k: [float(v[0]) / W, float(v[1]) / H] for k, v in J.items()}
    piv["body_h"] = h / H; piv["bottom"] = bot / H
    piv["layers"] = lay
    # contorno de cada peça (pontos do casco convexo + o osso que move cada ponto): o jogo usa
    # para achar o ponto mais baixo do corpo deitado e não deixar nada entrar no chão
    hull = []
    labw = np.argmax(np.stack(wl), 0)
    for name in own:
        mk = own[name].astype(np.uint8)
        if mk.sum() < 20:
            continue
        cs, _ = cv2.findContours(mk, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        pts_ = np.vstack([c.reshape(-1, 2) for c in cs])
        hp = cv2.convexHull(pts_).reshape(-1, 2)
        step = max(1, len(hp) // 18)
        for x, y in hp[::step]:
            hull.append([round(float(x) / W, 4), round(float(y) / H, 4), int(labw[y, x])])
    piv["hull"] = hull
    json.dump(piv, open(os.path.join(OUT, id_ + ".json"), "w"), indent=1)
    for old in (id_ + "_w0.png",):
        pass
    return im, wl, J


# camadas, de trás para a frente, e os ossos que cada uma usa (índices de NAMES)
# o braço de trás fica atrás do corpo, mas o antebraço/punho de trás fica na frente
# (nas guardas de luta os dois punhos ficam na frente do peito)
LAYERS = [("bua", [5], 5), ("tail", [13], 13), ("bleg", [9, 10, 12], 9), ("body", [0, 1, 2], 0),
          ("fleg", [7, 8, 11], 7), ("bfa", [6], 6), ("fua", [3], 3), ("ffa", [4], 4)]
# quem fica com o pixel quando dois recortes se sobrepõem
LAYER_PRIO = ["farm", "barm", "tail", "body", "fleg", "bleg"]


def poly_mask(pts, W, H):
    img = Image.new("L", (W, H), 0)
    if not pts:
        return np.zeros((H, W), bool)
    ImageDraw.Draw(img).polygon([(x * W / 100.0, y * H / 100.0) for x, y in pts], fill=255)
    return np.array(img) > 127


def layer_owner(o, a, W, H):
    own = {}
    taken = np.zeros((H, W), bool)
    for k in LAYER_PRIO:
        mk = poly_mask(o["polys"].get(k, []), W, H) & a & ~taken
        own[k] = mk; taken |= mk
    # sobras (pontas de garra, beiradas) vão para a peça mais próxima
    left = a & ~taken
    if left.any():
        ks = list(own)
        d = np.stack([cv2.distanceTransform((~own[k]).astype(np.uint8), cv2.DIST_L2, 5) for k in ks])
        near = np.argmin(d, 0)
        for i, k in enumerate(ks):
            own[k] = own[k] | (left & (near == i))
    return own


def poly_masks(o, a, J, W, H, h, neck_y, hip_y):
    """Máscaras dos ossos a partir do recorte manual (uma peça por membro)."""
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    own = layer_owner(o, a, W, H)
    m = {k: np.zeros((H, W), bool) for k in NAMES}
    for s in ("f", "b"):
        arm = own[s + "arm"]
        d1 = seg_dist(xx, yy, J[s + "sh"], J[s + "el"]); d2 = seg_dist(xx, yy, J[s + "el"], J[s + "hand"])
        m[s + "ua"] = arm & (d1 < d2); m[s + "fa"] = arm & (d1 >= d2)
        leg = own[s + "leg"]
        d1 = seg_dist(xx, yy, J[s + "hip"], J[s + "knee"]); d2 = seg_dist(xx, yy, J[s + "knee"], J[s + "ankle"])
        foot = leg & (yy > J[s + "ankle"][1] - h * 0.015)
        m[s + "foot"] = foot
        m[s + "th"] = leg & ~foot & (d1 < d2); m[s + "sh"] = leg & ~foot & (d1 >= d2)
    m["sec"] = own["tail"]
    body = own["body"]
    m["head"] = body & (yy < neck_y)
    m["torso"] = body & (yy >= neck_y) & (yy < hip_y - h * 0.06)
    m["hips"] = body & (yy >= hip_y - h * 0.06)
    if "sec" in o:
        J["sec"] = (o["sec"][0] * W, o["sec"][1] * H)
    return m, J


def auto_owner(m, a):
    """Peças a partir das máscaras dos ossos (lutadores sem contorno manual)."""
    own = {"fua": m["fua"] & a, "ffa": m["ffa"] & a, "bua": m["bua"] & a, "bfa": m["bfa"] & a,
           "fleg": (m["fth"] | m["fsh"] | m["ffoot"]) & a, "bleg": (m["bth"] | m["bsh"] | m["bfoot"]) & a,
           "tail": m["sec"] & a}
    taken = np.zeros_like(a)
    for k in ("ffa", "fua", "bfa", "bua", "fleg", "bleg", "tail"):
        own[k] = own[k] & ~taken; taken |= own[k]
    own["body"] = a & ~taken
    return own


def layer_weights(own_mk, bones, m, sig, rw):
    """Pesos só com os ossos da própria peça (RGB): cada ponto da peça, e o fundo em volta
    dela, segue o osso da peça mais perto. Assim a borda nunca fica presa a um osso de
    outra peça (era isso que esticava a borda do braço em leque no soco)."""
    H, W = own_mk.shape
    lab = np.full((H, W), -1, np.int32)
    for j, b in enumerate(bones):
        lab[own_mk & m[NAMES[b]] & (lab < 0)] = j
    if (lab >= 0).sum() == 0:
        lab[own_mk] = 0
    known = lab >= 0
    _, (iy, ix) = ndimage.distance_transform_edt(~known, return_indices=True)
    lab = lab[iy, ix]
    ch = []
    for j in range(3):
        w = ndimage.gaussian_filter((lab == j).astype(float), sig) if j < len(bones) else np.zeros((H, W))
        ch.append(w)
    tot = np.maximum(sum(ch), 1e-4)
    ch = [cv2.resize((c / tot * 255).astype(np.float32), (rw, WRES), interpolation=cv2.INTER_AREA) for c in ch]
    return Image.fromarray(np.clip(np.dstack(ch) + 0.5, 0, 255).astype(np.uint8), "RGB")


def smooth_fill(rgb, known, hole):
    """Preenche o buraco com as cores da própria peça, espalhadas de leve (convolução
    normalizada em várias escalas). Fica um tom liso da roupa, sem as "estrelas" riscadas
    do inpaint comum e sem puxar cor do braço/objeto que estava na frente."""
    out = rgb.astype(np.float32).copy()
    kn = known.astype(np.float32)
    todo = hole.copy()
    for sg in (2, 4, 8, 16, 32, 64):
        wsum = cv2.GaussianBlur(kn, (0, 0), sg)
        csum = cv2.GaussianBlur(rgb.astype(np.float32) * kn[..., None], (0, 0), sg)
        ok = todo & (wsum > 0.08)
        out[ok] = csum[ok] / wsum[ok][:, None]
        todo &= ~ok
        if not todo.any():
            break
    if todo.any():
        out[todo] = rgb[known].mean(0) if known.any() else 0
    # textura: o "grão" do pixel conhecido mais perto, por cima do tom liso (não fica chapado)
    if known.any():
        dist, (iy, ix) = ndimage.distance_transform_edt(~known, return_indices=True)
        near = rgb[iy, ix].astype(np.float32)
        det = near - cv2.GaussianBlur(near, (0, 0), 3)
        # só perto da borda (longe dela a cópia vira risco esticado)
        wdet = np.clip(1.0 - dist / 6.0, 0, 1)[..., None] * 0.7
        out[hole] += (wdet * det)[hole]
    return np.clip(out, 0, 255).astype(np.uint8)


def ilhas_soltas(own, a, h, fixo=None):
    """Pedaço pequeno de uma peça que ficou separado do resto dela (ponta do rabo, pedaço de
    bandana, cabo do martelo...) e encosta em outra peça: passa para a peça em que encosta,
    senão ele anda sozinho e fica "voando" quando o corpo se mexe."""
    nomes = [k for k in own if own[k].any()]
    lim = (h * 0.13) ** 2   # só pedaços pequenos (bem menores que uma mão)
    st = np.ones((3, 3), bool)
    for _ in range(2):
        mudou = False
        for k in nomes:
            lab_, n_ = ndimage.label(own[k] & a, structure=st)
            if n_ < 2:
                continue
            sz = ndimage.sum(np.ones_like(lab_), lab_, range(1, n_ + 1))
            big = int(np.argmax(sz)) + 1
            for j in range(1, n_ + 1):
                if j == big or sz[j - 1] > lim:
                    continue
                isl = lab_ == j
                if fixo is not None and (isl & fixo).sum() > 0.5 * isl.sum():
                    continue
                anel = ndimage.binary_dilation(isl, iterations=2) & ~isl & a
                melhor, cont = None, 0
                for kk in nomes:
                    if kk == k:
                        continue
                    c_ = int((anel & own[kk]).sum())
                    if c_ > cont:
                        melhor, cont = kk, c_
                if melhor is not None and cont >= 3:
                    own[k] = own[k] & ~isl
                    own[melhor] = own[melhor] | isl
                    mudou = True
        if not mudou:
            break
    return own


def export_layers(id_, im, own, core, reach, W, H, h, m, sig, rw, J, legtop=None, ombro=0.0):
    """Uma imagem por peça. O corpo ganha um preenchimento por baixo dos membros."""
    arr = np.array(im)
    a = arr[..., 3] > 60
    out = []
    for name, bones, main in LAYERS:
        mk = own[name]
        if not mk.any():
            continue   # peça que este lutador não tem (ex.: rabo)
        capfade = None
        if name == "body" and ombro > 0:
            # tampa do ombro: um disco em volta da junta do ombro, com os pixels de verdade da manga
            # (com o braço parado fica exatamente embaixo dele; com o braço erguido vira o ombro)
            yy0, xx0 = np.mgrid[0:H, 0:W]
            capm = np.zeros((H, W), bool); capfade = np.zeros((H, W))
            for s_ in ("f", "b"):
                sx, sy = J[s_ + "sh"]
                dd = np.hypot(xx0 - sx, yy0 - sy)
                r_ = ombro * h
                c_ = a & (dd < r_) & own[s_ + "ua"]
                capm |= c_
                capfade = np.maximum(capfade, np.where(c_, np.clip((r_ - dd) / (r_ * 0.05), 0, 1), 0))
            capfade = np.where(mk, 1.0, capfade)
            mk = mk | capm
        if name == "body":
            # pinta (inpaint) o que estava escondido atrás dos braços, pernas e rabo, perto do corpo
            reach = int(reach)
            dist = cv2.distanceTransform((~mk).astype(np.uint8), cv2.DIST_L2, 5)
            # só dentro do contorno do corpo (não cria mancha onde o braço estava no ar)
            # nunca pinta por cima do braço de trás (ele fica atrás do corpo e apareceria borrado)
            fill = a & ~mk & (dist <= reach) & core & ~own.get("bua", np.zeros_like(mk))
            hole = fill.astype(np.uint8) * 255
            rgb = smooth_fill(arr[..., :3], mk & a, fill)
            layer = arr.copy()
            # no alto das coxas fica o próprio desenho da calça (não a mancha do preenchimento)
            paint = fill & ~legtop if legtop is not None else fill
            layer[..., :3] = np.where(paint[..., None], rgb, arr[..., :3])
            # o preenchimento some aos poucos na borda (não vira um recorte duro)
            fa = np.clip((reach - dist) / (reach * 0.35), 0, 1)
            alpha = np.where(mk, arr[..., 3] / 255.0, np.where(fill, fa, 0.0))
            if capfade is not None:
                alpha = np.where(mk, alpha * capfade, alpha)
        elif name in ("fua", "bua"):
            # braço: pinta por baixo de onde o antebraço passava por cima dele
            sib = own[name[0] + "fa"]
            ra = int(h * 0.045)
            dist = cv2.distanceTransform((~mk).astype(np.uint8), cv2.DIST_L2, 5)
            kk = max(3, int(h * 0.08)) | 1
            hull = cv2.morphologyEx(mk.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (kk, kk))) > 0
            fill = sib & (dist <= ra) & hull
            layer = arr.copy()
            if fill.any():
                rgb = smooth_fill(arr[..., :3], mk & a, fill)
                layer[..., :3] = np.where(fill[..., None], rgb, arr[..., :3])
            fa = np.clip((ra - dist) / (ra * 0.4), 0, 1)
            soft = cv2.GaussianBlur(cv2.dilate(mk.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = np.where(fill, fa, soft) * arr[..., 3] / 255.0
        elif name in ("fleg", "bleg"):
            # perna com "tampa" redonda no quadril: o alto da coxa leva junto um círculo do
            # quadril, então ao levantar a perna no chute não aparece a quina reta (o "corte na coxa")
            hx, hy = J[name[0] + "hip"]
            kx, ky = J[name[0] + "knee"]
            yy, xx = np.mgrid[0:H, 0:W]
            r = max(h * 0.055, 0.45 * np.hypot(kx - hx, ky - hy) * 0.5)
            cap = a & (np.hypot(xx - hx, yy - hy) < r) & ~own.get("ffa", mk & False) & ~own.get("fua", mk & False)
            cap &= ~own.get("bfa", mk & False)
            mk2 = mk | cap
            layer = arr.copy()
            soft = cv2.GaussianBlur(cv2.dilate(mk2.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            # a tampa some suave na borda do círculo (não vira um disco recortado)
            dist_c = np.hypot(xx - hx, yy - hy)
            fade = np.where(mk, 1.0, np.clip((r - dist_c) / (r * 0.35), 0, 1))
            alpha = soft * fade * arr[..., 3] / 255.0
            mk = mk2
        elif name in ("ffa", "bfa"):
            # antebraço por cima, com uma "tampa" redonda no cotovelo que esconde a emenda
            ex, ey = J[name[0] + "el"]
            yy, xx = np.mgrid[0:H, 0:W]
            cap = own[name[0] + "ua"] & (np.hypot(xx - ex, yy - ey) < h * 0.035)
            mk2 = mk | cap
            layer = arr.copy()
            soft = cv2.GaussianBlur(cv2.dilate(mk2.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = soft * arr[..., 3] / 255.0
            mk = mk2
        else:
            layer = arr.copy()
            soft = cv2.GaussianBlur(cv2.dilate(mk.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = soft * arr[..., 3] / 255.0
        # migalhas soltas (pedacinho de preenchimento ou de borda que não encosta no resto da
        # peça): saem, senão ficam "voando" do lado do lutador quando a peça se mexe
        vis_ = alpha > 0.03
        lab_, n_ = ndimage.label(ndimage.binary_dilation(vis_, iterations=1), structure=np.ones((3, 3), bool))
        if n_ > 1:
            sz_ = ndimage.sum(vis_, lab_, range(1, n_ + 1))
            real_ = ndimage.sum(vis_ & mk & a, lab_, range(1, n_ + 1))
            big_ = int(np.argmax(sz_)) + 1
            for j in range(1, n_ + 1):
                if j != big_ and sz_[j - 1] < (h * 0.035) ** 2 and real_[j - 1] < 0.5 * sz_[j - 1]:
                    alpha = np.where(lab_ == j, 0.0, alpha)
        layer[..., 3] = np.clip(alpha * 255, 0, 255).astype(np.uint8)
        # fora da peça a cor não importa (o Godot recalcula a borda ao importar): zerar deixa o arquivo leve
        layer[..., :3][layer[..., 3] == 0] = 0
        # cor nas bordas transparentes = cor vizinha (sem halo escuro no filtro linear)
        fn = "%s_L%s.png" % (id_, name)
        # só o retângulo onde a peça existe (o resto era transparente): arquivo e memória menores
        vis = layer[..., 3] > 0
        crop = [0.0, 0.0, 1.0, 1.0]
        if vis.any():
            ys_ = np.where(vis.any(1))[0]; xs_ = np.where(vis.any(0))[0]
            pad = 4
            cy0, cy1 = max(0, ys_[0] - pad), min(H, ys_[-1] + pad + 1)
            cx0, cx1 = max(0, xs_[0] - pad), min(W, xs_[-1] + pad + 1)
            layer = layer[cy0:cy1, cx0:cx1]
            crop = [round(cx0 / W, 6), round(cy0 / H, 6), round((cx1 - cx0) / W, 6), round((cy1 - cy0) / H, 6)]
        Image.fromarray(np.ascontiguousarray(layer), "RGBA").save(os.path.join(OUT, fn))
        imp = os.path.join(OUT, fn + ".import")
        # peça: compressão de vídeo (ETC2/ASTC no celular, 4x menos memória) e mipmaps
        if True:
            open(imp, "w").write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/rigs/%s"\n\n[params]\n\ncompress/mode=2\nmipmaps/generate=false\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\n' % fn)
        wfn = "%s_L%s_w.png" % (id_, name)
        layer_weights(mk, bones, m, sig, rw).save(os.path.join(OUT, wfn))
        wimp = os.path.join(OUT, wfn + ".import")
        open(wimp, "w").write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/rigs/%s"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=false\nprocess/fix_alpha_border=false\nprocess/premult_alpha=false\n' % wfn)
        out.append({"name": name, "tex": fn, "wtex": wfn, "bones": bones, "main": main, "crop": crop})
    return out


def debug_sheet(items, path, tw=190, th=300):
    cols = [(255, 160, 0), (60, 140, 255), (255, 255, 255), (255, 40, 40), (255, 150, 150), (180, 0, 200), (230, 140, 255),
            (40, 220, 40), (170, 255, 120), (0, 120, 60), (90, 170, 120), (255, 255, 0), (0, 255, 255), (255, 0, 255)]
    tiles = []
    for id_, im, wl, J in items:
        arr = np.array(im).astype(float)
        over = sum(w[..., None] * np.array(c) for w, c in zip(wl, cols))
        base = np.where(arr[..., 3:4] > 60, arr[..., :3] * 0.4 + over * 0.6, 30)
        t = Image.fromarray(base.astype(np.uint8)); d = ImageDraw.Draw(t)
        for chain in (("fsh", "fel", "fhand"), ("bsh", "bel", "bhand"), ("fhip", "fknee", "fankle"), ("bhip", "bknee", "bankle")):
            pts = [J[k] for k in chain]
            d.line(pts, fill=(255, 255, 0), width=5)
            for x, y in pts:
                d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(255, 255, 0), outline=(0, 0, 0))
        d.text((6, 6), id_, fill=(255, 255, 255))
        t.thumbnail((tw, th)); tiles.append(t)
    c = 8; r = (len(tiles) + c - 1) // c
    c = min(c, len(tiles)); sheet = Image.new("RGB", (c * tw, r * th), (20, 20, 20))
    for i, t in enumerate(tiles):
        sheet.paste(t, ((i % c) * tw, (i // c) * th))
    sheet.save(path)


if __name__ == "__main__":
    fc = faces()
    ids = sys.argv[1:] or sorted(f[:-4] for f in os.listdir(SPR) if f.endswith(".png"))
    items = [(i,) + rig(i, fc.get(i, 1)) for i in ids]
    big = len(items) <= 2
    debug_sheet(items, "/home/claude/shots/rigs.jpg", 520 if big else 190, 800 if big else 300)
    print(len(items), "rigs")
