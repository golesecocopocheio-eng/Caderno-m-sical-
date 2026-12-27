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
# vermelho da capa pintada do Gaston (medido na arte de 24/12/2026), de cima para baixo
CAPA_GASTON, CAPA_GASTON2 = (150, 30, 32), (112, 22, 25)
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
    # arte pintada nova (24/12/2026, do Sanka): a garrafa agora fica na mão de trás, com o braço abaixado
    "alexandre": {"neck": 0.16, "shoulder": 0.21, "hip": 0.50,
                  "joints": {"fsh": (0.66, 0.21), "fel": (0.76, 0.285), "fhand": (0.89, 0.25),
                             "bsh": (0.27, 0.23), "bel": (0.17, 0.40), "bhand": (0.075, 0.52),
                             "fhip": (0.60, 0.50), "fknee": (0.67, 0.73), "fankle": (0.73, 0.92),
                             "bhip": (0.38, 0.50), "bknee": (0.30, 0.73), "bankle": (0.22, 0.91)},
                  # garrafa na mão de trás; garrafas nos bolsos ficam no quadril
                  "attach": {"bfa": [(0.0, 0.41, 0.13, 0.59)], "hips": [(0.16, 0.50, 0.28, 0.58), (0.58, 0.47, 0.71, 0.56)]}},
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
    # Léo: arte pintada nova (24/12/2026, do Sanka): em pé, de frente, braços soltos; o pano vermelho
    # entre as pernas fica no quadril. Frente = lado esquerdo da imagem (como antes).
    "leo": {"neck": 0.20, "shoulder": 0.25, "hip": 0.52,
            "joints": {"fsh": (0.25, 0.27), "fel": (0.15, 0.45), "fhand": (0.12, 0.60),
                       "bsh": (0.74, 0.27), "bel": (0.84, 0.45), "bhand": (0.89, 0.60),
                       "fhip": (0.38, 0.56), "fknee": (0.30, 0.75), "fankle": (0.25, 0.90),
                       "bhip": (0.62, 0.56), "bknee": (0.70, 0.75), "bankle": (0.72, 0.90)},
            "arm_polys": {
                "fua": [(14, 22), (24, 21), (28, 25), (26, 32), (24, 40), (22, 46), (14, 47), (8, 44), (4, 38), (8, 34), (10, 26)],
                "ffa": [(6, 44), (20, 44), (22, 50), (22, 56), (21, 63), (12, 65), (4, 62), (2, 54), (3, 48)],
                "bua": [(72, 21), (82, 21), (88, 26), (91, 34), (92, 42), (90, 47), (80, 47), (78, 40), (76, 32), (74, 26)],
                "bfa": [(78, 45), (92, 45), (96, 50), (98, 56), (97, 62), (88, 64), (83, 60), (80, 54)]},
            "ombro_cap": 0.05, "sem_sec": True,
            # pano vermelho com dono fixo (attach_poly marca "fixo"; a caixa comum ia parar na coxa
            # da frente pela limpeza de ilhas) e virilha pintada no corpo (não abre fresta entre as coxas)
            "attach": {"hips": [(0.40, 0.60, 0.58, 0.84, "vermelho")]}, "attach_fixo": True,
            "preencher": [{"poly": [(38, 60), (62, 60), (62, 63), (56, 66), (44, 66), (38, 63)], "cor": (16, 28, 60), "cor2": (14, 24, 52)}], "preencher_fora_coxa": True},
    # Evilásio Pakadelao, o Rei da Resenha: arte pintada nova (24/12/2026, do Sanka): copo na mão da
    # frente, mão de trás na cintura, caixa de som no chão ao lado (vai com o quadril), capa solta
    "evilasio": {"neck": 0.18, "shoulder": 0.25, "hip": 0.52,
                 "joints": {"fsh": (0.70, 0.27), "fel": (0.80, 0.365), "fhand": (0.74, 0.21),
                            "bsh": (0.30, 0.27), "bel": (0.27, 0.41), "bhand": (0.37, 0.49),
                            "fhip": (0.58, 0.54), "fknee": (0.62, 0.74), "fankle": (0.68, 0.88),
                            "bhip": (0.42, 0.54), "bknee": (0.39, 0.74), "bankle": (0.33, 0.88)},
                 "arm_polys": {"fua": [(66, 24), (72, 23), (76, 27), (80, 31), (84, 35), (82, 39), (77, 39), (72, 35), (68, 32), (65, 28)],
                               "ffa": [(63, 13), (70, 12), (73, 17), (77, 20), (82, 24), (85, 29), (85, 35), (80, 37), (77, 33), (74, 28), (70, 26), (64, 25)],
                               "bua": [(24, 24), (30, 23), (34, 25), (34, 30), (31, 36), (30, 40), (26, 42), (22, 40), (22, 33)],
                               "bfa": [(26, 40), (31, 39), (34, 42), (38, 45), (41, 48), (40, 52), (36, 53), (32, 50), (29, 46), (25, 44)]},
                 "ombro_cap": 0.05, "sem_sec": True,
                 # a caixa de som sai do boneco: no jogo ela fica no chão ao lado dele (ficha "no_chao",
                 # tools/evilasio_caixa.py); a canela e o tênis que estão na frente dela continuam
                 "apagar_obj": [{"poly": [(0, 79), (17, 78.6), (18, 73), (28, 73), (29, 77.5), (44, 78.5), (44, 89), (40, 97), (30, 99.5),
                                          (5, 99.5), (0, 95)],
                                 "menos_pele": [[(30, 69), (41, 69), (39.5, 76), (36.5, 82), (35.5, 87), (27, 87), (28, 80), (29, 74)]],
                                 "menos": [[(27.5, 86), (28.1, 86.3), (32.7, 86.9), (34, 89.1), (34.6, 91.3), (34.6, 93.6), (33.3, 95.2), (30.7, 96.3),
                                            (26.1, 98), (21.6, 99.1), (20.3, 98), (21.6, 96.3), (24.8, 95.2), (27.5, 94.1), (28.8, 92.4),
                                            (28.1, 90.2), (27.5, 88)],
                                           [(19.9, 97.6), (20.8, 95.7), (22.8, 94.4), (26, 93.1), (28, 90.6), (34.6, 91), (35.2, 95), (33.2, 97), (30, 98.8), (27, 99.7), (21.5, 99.6)]]}],
                 "attach_poly": {
                     # a capa inteira vai com o tronco (só o tecido preto e dourado)
                     "torso": [{"cor": "capa", "poly": [(20, 24), (28, 20), (26, 27), (22, 30), (21, 38), (23, 44), (28, 50), (32, 54), (32, 70),
                                                        (28, 76), (18, 79), (5, 79), (2, 76), (8, 66), (13, 52), (16, 38)]},
                               {"cor": "capa", "poly": [(64, 40), (70, 40), (78, 40), (84, 45), (90, 56), (97, 70), (100, 78), (97, 82),
                                                        (90, 79), (84, 70), (76, 62), (68, 58), (64, 52)]}]}},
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
    # Fábio Mirabelli (dez/2026): kitesurfista em cima da prancha; a perna visível e a prancha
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
    # elenco novo (dez/2026): desenhos aprovados de corpo inteiro, de frente
    # Gaston com o corpo do pôster e os dois braços soltos ao lado, punhos fechados (dez/2026):
    # o punho é o do desenho do chute no pôster; o braço de trás é o da frente espelhado
    # Gaston Cara de Rato: arte pintada nova (24/12/2026, do Sanka), com a capa vermelha; braços soltos
    # ao lado do corpo. A capa (só o tecido vermelho) vai com o tronco.
    "gaston": {"neck": 0.19, "shoulder": 0.24, "hip": 0.50,
               "joints": {"fsh": (0.80, 0.28), "fel": (0.88, 0.43), "fhand": (0.94, 0.56),
                          "bsh": (0.45, 0.28), "bel": (0.36, 0.43), "bhand": (0.34, 0.57),
                          "fhip": (0.70, 0.53), "fknee": (0.76, 0.71), "fankle": (0.80, 0.89),
                          "bhip": (0.53, 0.53), "bknee": (0.51, 0.72), "bankle": (0.42, 0.91)},
               "arm_polys": {
                   "fua": [(78, 22), (84, 24), (88, 30), (89, 38), (91, 44), (86, 46), (82, 42), (80, 36), (78, 30)],
                   "ffa": [(84, 44), (91, 43), (94, 50), (99, 55), (99, 62), (94, 63), (90, 58), (86, 52)],
                   "bua": [(40, 24), (48, 22), (50, 28), (48, 34), (44, 38), (40, 44), (35, 45), (35, 38), (38, 30)],
                   "bfa": [(34, 42), (41, 42), (40, 50), (42, 56), (42, 63), (37, 66), (31, 64), (29, 58), (31, 52)]},
               "ombro_cap": 0.05, "sem_sec": True,
               # capa vermelha atrás das pernas: pintada por baixo (não abre buraco no chute)
               "preencher": [{"poly": [(44, 73.5), (62, 72.5), (74, 75), (76, 84), (60, 86), (46, 85)],
                              "cor": CAPA_GASTON, "cor2": CAPA_GASTON2}],
               "attach_poly": {"torso": [
                   {"cor": "vermelho", "poly": [(0, 88), (0, 80), (5, 70), (10, 62), (18, 52), (28, 42), (36, 34), (46, 22), (60, 18),
                                                (52, 24), (48, 30), (47, 40), (47, 62), (50, 70), (48, 80), (38, 78), (25, 82), (10, 86)]},
                   {"cor": "vermelho", "poly": [(40, 55), (82, 55), (82, 92), (40, 92)]}]}},
    # Kelvin Santana: arte pintada nova (24/12/2026, do Sanka): segura a coqueteleira com as duas mãos na
    # frente do peito. A coqueteleira vai com a mão de trás (a de cima); a mão da frente cruza o peito.
    "kelvin": {"neck": 0.15, "shoulder": 0.20, "hip": 0.50,
               "joints": {"fsh": (0.80, 0.22), "fel": (0.87, 0.39), "fhand": (0.40, 0.37),
                          "bsh": (0.20, 0.22), "bel": (0.07, 0.38), "bhand": (0.10, 0.27),
                          "fhip": (0.66, 0.53), "fknee": (0.72, 0.72), "fankle": (0.78, 0.92),
                          "bhip": (0.34, 0.53), "bknee": (0.28, 0.72), "bankle": (0.22, 0.92)},
               "arm_polys": {
                   "bua": [(10, 18), (20, 18), (22, 24), (18, 30), (14, 38), (8, 42), (2, 40), (3, 30), (6, 22)],
                   "bfa": [(0, 32), (4, 26), (6, 22), (12, 20), (20, 20), (26, 22), (32, 26), (38, 30), (42, 36), (40, 44), (32, 46),
                           (26, 42), (18, 40), (12, 42), (4, 42)],
                   "fua": [(76, 20), (84, 20), (90, 24), (94, 30), (95, 36), (92, 38), (86, 35), (80, 34), (78, 28)],
                   "ffa": [(28, 31), (36, 30), (46, 33), (60, 33), (75, 34), (86, 34), (92, 38), (90, 42), (80, 43), (65, 42),
                           (50, 42), (40, 42), (30, 41)]},
               # a mão da frente cruza o peito: o antebraço e o braço levam só a pele (a camiseta fica no corpo)
               "arm_skin": ["ffa", "bua"], "ombro_cap": 0.055},
    # SANKA BRUNELLI (dez/2026): as artes pintadas que o Sanka mandou, todas tocando o violão. O violão inteiro
    # vai com o tronco, como a guitarra do Curumim; as mãos continuam com os braços. A 1 (dreads) é o boneco
    # normal; a 2 e a 3 têm o mesmo corpo e o mesmo enquadramento e só trocam a figura nos golpes especiais
    # e no super; a 4 é o Modo Boas Vibrações (kit.tr.arte).
    # arte 1: dreads e óculos
    "sanka": {"neck": 0.213, "shoulder": 0.28, "hip": 0.539,
              "joints": {'fsh': (0.544, 0.284), 'fel': (0.616, 0.416), 'fhand': (0.743, 0.363), 'bsh': (0.108, 0.294), 'bel': (0.037, 0.377), 'bhand': (0.251, 0.456), 'fhip': (0.489, 0.543), 'fknee': (0.521, 0.715), 'fankle': (0.537, 0.881), 'bhip': (0.33, 0.543), 'bknee': (0.283, 0.719), 'bankle': (0.235, 0.886)},
              "attach_poly": {"torso": {"menos_so_pele": True, "poly": [(3.3, 44.1), (6.8, 39.7), (14.0, 36.8), (25.1, 35.0), (36.2, 34.2), (45.7, 34.8), (51.7, 36.8), (61.6, 33.8), (83.8, 28.4), (96.5, 26.2), (100.0, 29.1), (94.1, 32.1), (82.2, 32.6), (61.6, 37.9), (52.4, 41.8), (51.6, 48.0), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.0), (7.9, 57.7), (3.8, 51.9)]}}},
    # arte 2: turbante e óculos
    "sanka_2": {"neck": 0.213, "shoulder": 0.28, "hip": 0.539,
              "joints": {'fsh': (0.544, 0.284), 'fel': (0.616, 0.416), 'fhand': (0.743, 0.363), 'bsh': (0.108, 0.294), 'bel': (0.037, 0.377), 'bhand': (0.251, 0.456), 'fhip': (0.489, 0.543), 'fknee': (0.521, 0.715), 'fankle': (0.537, 0.881), 'bhip': (0.33, 0.543), 'bknee': (0.283, 0.719), 'bankle': (0.235, 0.886)},
              "attach_poly": {"torso": {"menos_so_pele": True, "poly": [(3.3, 44.1), (6.8, 39.7), (14.0, 36.8), (25.1, 35.0), (36.2, 34.2), (45.7, 34.8), (51.7, 36.8), (61.6, 33.8), (83.8, 28.4), (96.5, 26.2), (100.0, 29.1), (94.1, 32.1), (82.2, 32.6), (61.6, 37.9), (52.4, 41.8), (51.6, 48.0), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.0), (7.9, 57.7), (3.8, 51.9)]}}},
    # arte 3: turbante sem óculos
    "sanka_3": {"neck": 0.213, "shoulder": 0.28, "hip": 0.539,
              "joints": {'fsh': (0.544, 0.284), 'fel': (0.616, 0.416), 'fhand': (0.743, 0.363), 'bsh': (0.108, 0.294), 'bel': (0.037, 0.377), 'bhand': (0.251, 0.456), 'fhip': (0.489, 0.543), 'fknee': (0.521, 0.715), 'fankle': (0.537, 0.881), 'bhip': (0.33, 0.543), 'bknee': (0.283, 0.719), 'bankle': (0.235, 0.886)},
              "attach_poly": {"torso": {"menos_so_pele": True, "poly": [(3.3, 44.1), (6.8, 39.7), (14.0, 36.8), (25.1, 35.0), (36.2, 34.2), (45.7, 34.8), (51.7, 36.8), (61.6, 33.8), (83.8, 28.4), (96.5, 26.2), (100.0, 29.1), (94.1, 32.1), (82.2, 32.6), (61.6, 37.9), (52.4, 41.8), (51.6, 48.0), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.0), (7.9, 57.7), (3.8, 51.9)]}}},
    # arte 4: turbante maior, barra da calça dobrada
    "sanka_4": {"neck": 0.261, "shoulder": 0.31, "hip": 0.557,
              "joints": {'fsh': (0.595, 0.324), 'fel': (0.652, 0.47), 'fhand': (0.726, 0.387), 'bsh': (0.128, 0.334), 'bel': (0.062, 0.421), 'bhand': (0.226, 0.474), 'fhip': (0.456, 0.566), 'fknee': (0.489, 0.731), 'fankle': (0.57, 0.895), 'bhip': (0.325, 0.566), 'bknee': (0.325, 0.731), 'bankle': (0.325, 0.895)},
              "attach_poly": {"torso": {"menos_so_pele": True, "poly": [(0.5, 47.9), (3.8, 43.6), (11.1, 41.1), (22.6, 39.2), (34.1, 37.8), (42.3, 37.3), (47.2, 39.2), (60.3, 36.8), (83.3, 31.9), (96.4, 29.3), (100.0, 32.4), (93.9, 35.8), (81.6, 36.3), (60.3, 41.1), (50.5, 45.0), (49.7, 50.8), (45.6, 54.7), (37.4, 57.1), (27.5, 58.6), (21.0, 62.0), (12.0, 62.0), (4.6, 59.5), (0.7, 54.7)]}}},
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
              "ombro_cap": 0.05,
              # virilha: o corpo guarda o desenho do short entre as pernas, até o gancho (andando e
              # chutando não abre fresta escura até a cintura)
              "preencher": [{"poly": [(30, 46), (70, 46), (68, 56), (55, 60), (47, 61), (40, 59), (32, 55)], "desenho": True}]},
    # Mama Cadela: arte oficial de frente (Sanka, 26/12/2026), preparada em tools/mamacadela_arte.py. O cabelo
    # comprido cai na frente dos ombros: os braços levam só a pele, o cabelo fica com o tronco
    "mamacadela": {"neck": 0.145, "shoulder": 0.20, "hip": 0.445,
                   "joints": {"fsh": (0.77, 0.222), "fel": (0.812, 0.354), "fhand": (0.94, 0.52),
                              "bsh": (0.237, 0.222), "bel": (0.194, 0.354), "bhand": (0.06, 0.52),
                              "fhip": (0.64, 0.46), "fknee": (0.70, 0.68), "fankle": (0.80, 0.875),
                              "bhip": (0.36, 0.46), "bknee": (0.30, 0.68), "bankle": (0.247, 0.875)},
                   "arm_polys": {"fua": [(74.3, 19.2), (80.3, 19.4), (83.6, 22.9), (84.9, 27.8), (86.2, 33.3), (86.8, 35.0), (86.5, 36.2), (84.8, 37.2), (82.2, 37.7), (79.3, 37.6), (77.0, 36.9), (75.7, 35.8), (75.0, 32.6), (74.3, 28.5), (73.0, 24.3)],
                                 "ffa": [(75.8, 36.0), (76.0, 34.6), (78.0, 33.5), (81.2, 33.1), (84.5, 33.5), (86.5, 34.6), (86.7, 36.0), (89.5, 38.2), (93.4, 43.1), (96.7, 46.5), (100.0, 51.4), (100.0, 58.3), (89.5, 58.3), (88.2, 52.8), (84.9, 45.8), (78.9, 41.0), (75.7, 37.8)],
                                 "bua": [(27.0, 19.2), (20.4, 19.4), (16.8, 22.9), (15.5, 27.8), (14.1, 33.3), (13.9, 35.0), (14.2, 36.2), (15.8, 37.2), (18.4, 37.7), (21.3, 37.6), (23.7, 36.9), (24.9, 35.8), (25.7, 32.6), (26.3, 28.5), (28.3, 24.3)],
                                 "bfa": [(24.8, 36.0), (24.7, 34.6), (22.6, 33.5), (19.4, 33.1), (16.2, 33.5), (14.2, 34.6), (14.0, 36.0), (10.9, 38.2), (6.6, 43.1), (3.3, 46.5), (0.0, 51.4), (0.0, 58.3), (10.5, 58.3), (11.8, 51.4), (15.1, 45.8), (21.7, 41.0), (25.0, 37.8)]},
                   # coxas inteiras com a perna: o quadril vai só até o gancho da calça
                   # a divisa segue a dobra da calça, na altura da junta (em V até o gancho): girando a perna, o contorno
                   # do quadril continua liso, sem o degrau de antes. O cós e o botão ficam só no quadril.
                   "attach_poly": {"bth": {"poly": [(18, 47.4), (24, 48), (33, 49.4), (41, 51.2), (47, 52.6), (49.5, 53.4), (47, 66), (40, 72), (18, 72)]},
                                   "fth": {"poly": [(83, 47.4), (77, 48), (68, 49.4), (60, 51.2), (54, 52.6), (50.5, 53.4), (53, 66), (60, 72), (83, 72)]}},
                   "divisa_perna": [(0, 51), (19, 50.2), (23, 49), (27, 47.9), (32, 47), (40, 47), (45, 49), (50, 51.5), (55, 49), (60, 47), (68, 47), (73, 47.9), (77, 49), (81, 50.2), (100, 51)],
                   "divisa_corpo": [(0, 48.0), (20, 48.4), (24, 49.6), (30, 51.5), (38, 52.6), (50, 53), (62, 52.6), (70, 51.5), (77, 49.6), (81, 48.4), (100, 48.0)],
                   "gancho": 50, "gancho_y": 53, "braco_so_pele": True, "braco_frente_atras": True, "perna_atras": True, "braco_espelho": True,
                   "corpo_sem_pele": [[(12, 22), (29, 22), (29, 36), (12, 36)], [(74.6, 22), (88, 22), (88, 36), (74.6, 36)], [(71.6, 28.6), (76, 28.6), (76, 36), (71.6, 36)]], "ombro_redondo": 0.032,
                   "arm_skin": ["fua", "bua"], "ombro_cap": 0.05, "sem_sec": True},
    # Milly DJ Milagros: arte pintada nova (24/12/2026, do Sanka): braços soltos ao lado do corpo
    "milly": {"neck": 0.16, "shoulder": 0.21, "hip": 0.50,
              "joints": {"fsh": (0.80, 0.22), "fel": (0.89, 0.40), "fhand": (0.93, 0.56),
                         "bsh": (0.25, 0.22), "bel": (0.11, 0.39), "bhand": (0.06, 0.55),
                         "fhip": (0.65, 0.55), "fknee": (0.72, 0.74), "fankle": (0.72, 0.92),
                         "bhip": (0.38, 0.55), "bknee": (0.30, 0.73), "bankle": (0.22, 0.92)},
              "arm_polys": {
                  "fua": [(76, 19), (84, 19), (90, 23), (93, 30), (95, 38), (96, 42), (88, 43), (86, 36), (85, 30), (80, 26)],
                  "ffa": [(86, 41), (96, 40), (98, 47), (100, 52), (100, 60), (94, 62), (90, 58), (88, 50)],
                  "bua": [(16, 19), (24, 18), (27, 22), (20, 28), (18, 34), (16, 40), (8, 42), (7, 36), (10, 28), (12, 22)],
                  "bfa": [(7, 40), (16, 39), (16, 45), (14, 50), (15, 56), (13, 62), (6, 62), (0, 58), (1, 48), (4, 44)]},
              "ombro_cap": 0.05, "sem_sec": True,
              # braços levam só a pele (a alça do top e a beira da saia ficam no corpo)
              "arm_skin": ["fua", "ffa", "bua", "bfa"],
              # saia inteira com o quadril e as coxas começando na barra da saia: a saia não gira com a
              # coxa (a ponta preta saía embaixo da barra) e não fica pedaço de coxa solto na beira da saia
              "attach_poly": {"bth": {"poly": [(16.5, 55), (50, 55), (50, 70), (15, 70), (15, 59.5)]},
                              "fth": {"poly": [(50, 55), (84, 55), (84, 70), (50, 70)]},
                              "hips": {"poly": [(17, 44), (80, 44), (81.5, 52), (83.5, 60), (84, 61.8), (70, 61.2), (58, 61.1), (52, 60.8), (50, 60.6), (45, 60.9),
                                                (40, 59.9), (30, 58.3), (20, 58.1), (15.1, 59.6), (15.1, 57.4), (16.2, 56.5), (16.5, 52)], "so_roupa": True}},
              "legtop_sem_pele": True},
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


# Etapa 4 (dez/2026): braços recortados à mão, tronco pintado por baixo deles ("fundo") e rabo
# inteiro preso ao quadril ("rabo"). O desenho original (sprites/) não muda; parado fica igual.
#  fundo: lista de {"poly", "de": (x0,y0,x1,y1)} = estica um pedaço da própria roupa até ali;
#         {"poly", "cor", "cor2"} = tecido liso (de cima para baixo); {"linha", "cor", "larg"} = costura/dobra
#  braco_tras_frente: o braço de trás foi desenhado na frente do peito, então é desenhado por cima do corpo
ETAPA4 = {
    "jacare": {
        "grossura": {"fua": 0.05}, "braco_de": {"fua": (24, 27, 44, 38)},
        "joints": {"fsh": (0.80, 0.265), "fel": (0.92, 0.37), "fhand": (0.57, 0.297), "bsh": (0.23, 0.25), "bel": (0.42, 0.375), "bhand": (0.67, 0.36)},
        "arm_polys": {
            "bua": [(13, 27), (14.5, 24.3), (18, 22), (24, 21), (31, 21.5), (36, 23), (40, 25.3), (45, 27), (49, 29), (51, 30.4), (46, 34), (45, 41.5), (40, 41), (35, 39.3), (29, 38), (24, 36), (20, 33.5), (17, 33.3), (14.5, 30.5)],
            "bfa": [(39, 32.5), (44, 30.8), (50, 30.4), (55, 30.8), (60, 32), (64, 33.3), (67, 35), (70.5, 37.5), (71, 39), (66, 40.4), (60, 41.4), (53, 42), (46, 41.9), (41, 40.7), (39, 37)],
            "fua": [(74.5, 28.8), (79, 26.8), (84, 26.2), (88, 27.3), (92, 29), (95.5, 30.3), (98.7, 32.5), (98.7, 37), (90, 35), (84, 32), (79, 30)],
            "ffa": [(51, 29.4), (54.5, 28), (62, 28), (69, 28.2), (75, 29), (80, 29.8), (84, 30.8), (90, 30.4), (95, 31), (98.7, 33), (98.7, 41), (88, 41.4), (82, 40.7), (78, 38.6), (74, 37.2), (70.5, 34.5), (66, 33.2), (60, 31.8), (55, 31.1), (51, 30.6)]},
        "fundo": [
            {"poly": [(16, 24), (22, 20), (32, 19), (48, 21), (70, 24), (84, 24), (86, 28), (82, 34), (80, 43), (24, 43), (22, 37), (18, 31)], "cor": (34, 33, 44), "cor2": (17, 16, 24)},
            {"poly": [(55, 24), (72, 25), (75, 33), (75, 43), (59, 43), (58, 35), (54, 29)], "cor": (150, 112, 48), "cor2": (172, 128, 66)},
            {"linha": [(57, 28.5), (65, 30), (74, 28.7)], "cor": (118, 84, 34), "larg": 0.3}, {"linha": [(58, 32), (66, 33.6), (75, 32.2)], "cor": (118, 84, 34), "larg": 0.3},
            {"linha": [(59, 35.5), (67, 37), (75, 35.8)], "cor": (118, 84, 34), "larg": 0.3}, {"linha": [(59.5, 39), (67, 40.4), (75, 39.3)], "cor": (118, 84, 34), "larg": 0.3},
            {"linha": [(53, 24), (57, 33), (58.5, 43)], "cor": (84, 78, 96), "larg": 0.4}, {"linha": [(73, 25), (76, 33), (76, 43)], "cor": (84, 78, 96), "larg": 0.4},
            {"linha": [(47, 26), (51, 35), (52, 43)], "cor": (52, 50, 66), "larg": 0.3},
            {"linha": [(24, 27), (30, 34), (31, 42)], "cor": (56, 56, 82), "larg": 0.45}, {"linha": [(36, 25), (40, 33), (40, 42)], "cor": (10, 9, 15), "larg": 0.6}]},
    "carneiro": {
        "braco_de": {"fua": (37, 32.5, 62, 41)},
        "joints": {"fsh": (0.80, 0.26), "fel": (0.90, 0.385), "fhand": (0.58, 0.315), "bsh": (0.26, 0.25), "bel": (0.35, 0.37), "bhand": (0.64, 0.365)},
        "arm_polys": {
            "bua": [(15, 27.5), (17.5, 24), (24, 22), (32, 22.2), (40, 24.8), (46, 27.7), (51.5, 30.2), (50, 33), (42, 36), (36, 40.5), (31, 39.2), (27.5, 37.5), (21, 35), (17, 36), (14.5, 33.5)],
            "bfa": [(28, 36), (30, 33.8), (36, 31.3), (42, 30), (48, 30.2), (51, 32), (57, 32.2), (62, 33.4), (67, 35.3), (69.5, 38), (66, 40.4), (60, 41.6), (54, 42.6), (46, 43.2), (41, 42.2), (37, 40.7), (31, 39.3), (28, 37.8)],
            "fua": [(79, 25), (84, 26), (89, 29.5), (94.5, 33), (97, 36), (92, 38), (84, 34), (78, 31.5), (77.5, 30)],
            "ffa": [(51, 31.8), (55, 30.2), (62, 30.2), (68, 31), (76, 31.5), (81, 32.6), (90, 32), (95, 34), (97.5, 37), (97, 41), (91, 42.3), (84, 42.2), (79, 41), (76, 38.9), (71, 37.6), (67, 35), (62, 33.2), (56, 32.2)]},
        "fundo": [
            {"poly": [(12, 30), (18, 23), (28, 21), (46, 23), (72, 23), (82, 25), (86, 31), (82, 36), (80, 43), (20, 43), (14, 40)], "de": (30, 47, 72, 50)},
            {"poly": [(12, 30), (18, 23), (28, 21), (40, 24), (38, 30), (31, 36), (29, 43), (20, 43), (14, 40)], "cor": (20, 92, 22), "cor2": (6, 26, 8)},
            {"linha": [(40, 24), (38, 30), (31, 36), (29, 43)], "cor": (206, 146, 18), "larg": 0.6},
            {"linha": [(30, 22), (27, 30), (22, 41)], "cor": (8, 50, 12), "larg": 0.7},
            {"linha": [(55, 28), (62, 33), (68, 33), (73, 28)], "cor": (28, 12, 8), "larg": 0.5}]},
    "raposa": {
        "braco_de": {"fua": (30, 38, 45, 45)},
        "joints": {"fsh": (0.78, 0.24), "fel": (0.89, 0.375), "fhand": (0.81, 0.27), "bsh": (0.24, 0.215), "bel": (0.14, 0.34), "bhand": (0.27, 0.25)},
        "arm_polys": {
            "bua": [(1, 31), (3, 27), (8, 20.5), (13, 17.7), (20, 16.4), (27, 17.4), (33, 20), (37, 24), (36, 28), (31, 31), (27, 32.5), (26, 35), (22, 37), (14, 37.4), (7, 36.4), (2, 33.5)],
            "bfa": [(12, 24), (16, 21), (20, 19.2), (25, 18.7), (31, 19.7), (35, 21.4), (37.7, 23.5), (35, 27), (33, 28.7), (30, 30.1), (26, 30.4), (25, 32), (20, 34.3), (14, 34.3), (9, 32.7), (5.5, 30), (7, 26.5), (10, 25)],
            "fua": [(73.5, 23), (79, 20.2), (85, 22.3), (92, 25.5), (96, 30), (99, 32), (99, 37.3), (94, 40), (88, 40.6), (82, 39.3), (77, 36.8), (75.5, 33), (75, 30), (73.5, 26)],
            "ffa": [(73.5, 24.6), (79, 23.6), (85, 22.6), (90, 24.4), (94, 28.4), (97, 32), (98, 34), (96, 37), (90, 38.1), (85, 37.2), (81.5, 34.2), (80.5, 32), (76, 30.8), (72, 28.6)]},
        "fundo": [
            {"poly": [(17, 20), (21, 16), (32, 17), (42, 21), (42, 30), (34, 38), (23, 38), (24, 33), (21, 28)], "de": (29, 33.5, 43, 38)},
            {"poly": [(71, 21), (80, 19.5), (87, 23), (84, 29), (79, 33), (78, 38), (72, 38)], "de": (67, 24, 71, 38)},
            {"linha": [(29, 19), (34, 27), (31, 36)], "cor": (34, 74, 8), "larg": 0.6}, {"linha": [(77, 22), (76, 30), (77, 37)], "cor": (30, 66, 8), "larg": 0.5}]},
    "jaguar": {
        "joints": {"fsh": (0.685, 0.29), "fel": (0.80, 0.435), "fhand": (0.78, 0.25), "bsh": (0.365, 0.19), "bel": (0.18, 0.335), "bhand": (0.37, 0.28)},
        "sec_area": (0.0, 0.38, 0.31, 0.68),
        "arm_polys": {
            "bua": [(20, 25.5), (23, 22.6), (25, 21.8), (27, 18.8), (30, 16.3), (34, 14.8), (38, 14.9), (41, 16.3), (43.2, 19), (43.4, 24), (36, 27), (28, 30), (22, 31), (18, 28)],
            "bfa": [(15, 28), (18, 26), (22, 25.2), (27, 25), (30, 23), (33, 21.4), (38, 21.3), (42, 23.3), (44, 25.8), (44.6, 28.5), (43, 29.5), (45, 31), (44.8, 33.7), (43, 34.7), (41, 33), (38, 33), (36.5, 34.3), (34.5, 35.6), (31, 35.4), (28, 36.4), (26, 38), (22, 39), (17, 38.3), (14, 36.3), (14, 32)],
            "fua": [(67, 25), (70, 26), (72.7, 29), (73.2, 31.5), (76, 32.8), (78, 35.5), (78, 40), (80, 47), (74, 45.3), (69, 42.5), (64.6, 40), (67, 36), (68, 32), (67, 28.5)],
            "ffa": [(70.3, 24.5), (71.3, 21.5), (74, 20.2), (80, 19.7), (83.3, 21.3), (85.2, 26), (88.2, 29), (88.3, 35), (88.8, 40), (87.7, 45), (85, 48.5), (80, 48.3), (76, 44.2), (75.3, 39), (77, 35.6), (77, 31.5), (74, 30.2), (71.8, 28)]},
        "fundo": [
            {"poly": [(33, 15), (41, 14.5), (46, 20), (47, 30), (44, 37), (35, 38), (35, 32), (36, 26), (33, 20)], "cor": (46, 40, 46), "cor2": (24, 20, 24)},
            {"linha": [(37, 16), (39, 25), (37, 36)], "cor": (92, 78, 84), "larg": 0.25}, {"linha": [(43, 20), (42, 29), (39, 37)], "cor": (12, 10, 12), "larg": 0.5}]},
    "pantera": {
        "joints": {"fsh": (0.72, 0.285), "fel": (0.835, 0.375), "fhand": (0.81, 0.21), "bsh": (0.385, 0.225), "bel": (0.165, 0.375), "bhand": (0.33, 0.25)},
        "arm_polys": {
            "bua": [(25.5, 24.5), (27, 22), (30, 20), (35, 19), (40, 19.2), (44, 21), (46.5, 24), (46, 27), (43, 29), (40, 30.3), (36, 30.7), (33, 33), (30, 34.7), (27, 37), (25, 37), (26, 30)],
            "bfa": [(10.3, 33.5), (14, 31), (17.3, 30), (18, 28), (21, 26.3), (23.5, 25.3), (27, 23.8), (30, 21.8), (34, 21.4), (38, 22.2), (40.8, 24.4), (40.3, 26.5), (38.8, 28.2), (36, 29.5), (32, 29.5), (30.5, 32), (28, 34), (27.5, 36.5), (25, 38.5), (20, 40.6), (15, 41.2), (12.3, 39.7), (10.5, 36.5)],
            "fua": [(69.5, 34.8), (75, 30.3), (79, 31.5), (80, 36), (81, 39.3), (76, 38.2), (72, 36.7)],
            "ffa": [(70.7, 21), (72.7, 18.4), (77, 17.3), (82, 17.1), (86.3, 18.9), (87.3, 22), (88.3, 27), (89.8, 31), (89.4, 36), (86.2, 39.6), (82, 40), (78, 37.8), (78.5, 32), (78.8, 27), (80, 24.7), (76, 24.2), (72, 23.2)]},
        # restinho de fundo do pôster entre o peito e o braço (mancha rosada): sai das peças
        "apagar": [[(71.8, 23.4), (76, 24.4), (79.6, 25), (78.7, 30.8), (76.7, 31.1), (75.4, 29.4), (74.6, 27), (73.2, 25.5)]],
        "fundo": [
            {"poly": [(8, 26), (24, 20), (40, 18), (44, 23), (41, 31), (38, 38), (26, 37), (16, 36), (9, 34)], "de": (10, 13, 22, 26)},
            {"poly": [(38, 20), (46, 20.5), (48, 25), (45, 30), (37, 31.5), (36, 26)], "cor": (206, 116, 34), "cor2": (138, 66, 14)},
            {"linha": [(43, 20), (46.5, 24), (45, 28), (37, 31.3)], "cor": (20, 12, 18), "larg": 0.55}]},
    # (alexandre: braços recortados à mão da arte antiga saíram em 24/12/2026 com a arte nova)
    # rabos: a peça vai da ponta até o quadril, também por trás das pernas ("linha": centro e meia largura)
    "jurema_rabo": {"rabo": {"raiz": (0.40, 0.58),
        "polys": [[(0, 53), (18.5, 53), (18.5, 60), (12, 62), (11, 65), (15, 67), (23.3, 66.6), (22.2, 68.9), (24.7, 70.6), (25, 71.7), (28.3, 72.8), (27, 74.7), (18, 76), (8, 74), (0, 67)]],
        "linha": [(20, 71.2, 3.2), (26, 70.6, 3.0), (32, 68.6, 2.8), (37, 65, 2.7), (40, 60.5, 2.6), (41, 56, 2.6)]}},
    # 5.10.3 (dez/2026): corpos das artes novas de 24/12, recortados à mão (rostos e desenhos não mudam)
    "kelvin": {
        "corpo_fixo": True, "tirar": ["arm_skin"], "grossura": {"fua": 0.045}, "braco_de": {"fua": (48, 35.8, 88, 40)},
        "joints": {"fsh": (0.82, 0.23), "fel": (0.89, 0.37), "fhand": (0.36, 0.355), "bsh": (0.19, 0.225), "bel": (0.08, 0.385), "bhand": (0.09, 0.28)},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)],
            "bfa": [(2.5, 24), (7, 21.8), (11.5, 21.8), (15, 22.4), (18, 24.6), (21, 23.9), (23.3, 25.2), (27.4, 26.4), (34, 32.8), (41.2, 40), (36.8, 41.8), (28, 42.7), (24.3, 40.7), (21, 38), (18, 37.6), (14, 40), (9, 40.6), (5, 39.6), (0, 36.2), (0, 34), (3.2, 32), (1.7, 29), (2.7, 27)],
            "fua": [(75.5, 20), (82, 18.8), (88, 19.8), (91.5, 23), (93, 27), (97, 30.4), (94, 31), (94, 33.6), (90, 33.2), (85, 34.4), (80, 33.8), (75.5, 33.8), (71.7, 31), (70.8, 29.6), (72, 25), (73.5, 22)],
            "ffa": [(18.4, 33), (22, 31.8), (27, 31.6), (33, 32.8), (31.6, 30.8), (36, 31.8), (41, 33.8), (46, 35.2), (60, 35.4), (66, 34.6), (72, 33.7), (80, 33.4), (85, 34), (90, 32.8), (94.2, 33), (94.2, 36), (92.3, 39), (89, 40.6), (80, 41.3), (72, 41.2), (60, 40.4), (50, 39.7), (40, 40), (34, 39.3), (24, 39.9), (21.6, 38.7), (18.8, 37.9), (16.6, 36.3), (16.8, 34.9), (19.5, 34.1)]},
        # fiapo de fundo do pôster em cima do ombro
        "apagar": [[(82.4, 17), (89.5, 17), (89.5, 19), (87.2, 18.9), (82.6, 18.3)]],
        "fundo": [{"poly": [(13, 21), (22, 19.6), (80, 18.6), (87, 21), (85, 28), (79, 33), (77, 43), (21, 43), (20.5, 39), (16, 32)], "de": (42, 24, 67, 34)},
                  {"linha": [(24, 38.6), (40, 40.4), (58, 39.6), (76, 41)], "cor": (12, 9, 10), "larg": 0.5},
                  {"linha": [(74, 21), (72, 28), (74, 36)], "cor": (10, 8, 9), "larg": 0.5}],
        # virilha: o corpo guarda o desenho do short no alto das coxas (andando e chutando não abre
        # fresta escura entre as pernas do short); só a roupa escura, a pele fica na perna
        "preencher": [{"poly": [(28, 47), (74, 47), (70, 57), (60, 63), (50, 66), (40, 63), (30, 57)], "desenho": True, "escuro": 90}],
        # coqueteleira inteira por baixo dos dedos da mão da frente
        "fundo_bfa": [{"poly": [(16, 30.6), (31, 30.2), (41, 39.9), (28.5, 41.8), (24, 39)], "passo": (2.75, 2.7), "vezes": 5, "ate": 31.0}]},
    "barolo": {
        "attach": {}, "sem_sec": True,
        "joints": {"fsh": (0.405, 0.285), "fel": (0.345, 0.33), "fhand": (0.215, 0.43), "bsh": (0.67, 0.33), "bel": (0.70, 0.43), "bhand": (0.84, 0.43)},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(36.5, 27.2), (38.5, 25), (41, 25), (42.6, 28), (42.2, 31), (42.2, 33.8), (38, 35.2), (34, 36.4), (33, 32), (34, 29.3)],
            "ffa": [(35.3, 29), (35.3, 36), (31, 38.8), (30, 40.3), (26.3, 41.2), (31, 42.2), (35, 44.4), (38, 47.1), (40.7, 50.5), (40.7, 54.2), (37.3, 56.8), (35.5, 57.7), (30, 55.5), (29.5, 60), (28, 66), (25, 74.5), (19, 80), (8, 80), (0, 62), (0, 26), (12, 25), (20, 27), (23, 34), (28, 31.5), (33, 30.5)],
            "bfa": [(0, 0), (0.5, 0), (0, 0.5)]}, "corpo_fixo": True,
        # o braço de trás com o rolo de massa vai com o tronco (não sobe na frente do rosto)
        "attach_poly": {"torso": [(69.4, 39.4), (72, 39.9), (75, 39.6), (80, 39.6), (79.8, 38), (82.3, 37.2), (80, 35.6), (81.8, 31), (89.7, 6), (93.3, 6.3), (94.5, 0), (100, 0), (100, 10), (94, 31), (89.2, 37.6), (89.3, 40), (89.2, 45), (87, 48.2), (84.2, 50), (83.6, 54.2), (79, 54.3), (78.3, 51), (80.3, 47.4), (76, 47.6), (74, 46.6), (69.4, 45.9)],
                        # retalho da calça entre as pernas
                        "bth": [(59.3, 64.5), (66, 67.5), (66, 72.5), (63, 75), (60.3, 75)]},
        "fundo": [{"poly": [(38, 23), (44, 24), (45, 35), (40, 37), (37, 31)], "cor": (40, 33, 36), "cor2": (24, 20, 24)},
                  {"poly": [(36, 41), (42, 41), (43, 55), (36, 54)], "cor": (44, 40, 52), "cor2": (24, 22, 30)}]},
    "sanka": {"joints": {"fsh": (0.545, 0.275), "fel": (0.585, 0.395), "fhand": (0.74, 0.37)}, "corpo_fixo": True, "arm_skin": ["ffa"], "braco_baixo": {"r": 0.036, "de": (34, 26, 44, 34)}, "attach_poly": {"torso": [(3.3, 44.1), (0, 41), (0, 33), (12, 28), (45, 33), (51.7, 36.8), (54, 41.8), (53.5, 48), (52.6, 49.3), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.3), (7.9, 58), (3, 52)]},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)], "bfa": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(50.8, 23.5), (54, 24.8), (56, 28), (57.4, 30.2), (59.6, 33.2), (60.4, 34.9), (57, 36), (54.3, 36.8), (53.7, 35), (52.6, 31), (51.2, 27)],
            "ffa": [(68.2, 35.4), (70, 34.2), (71.5, 33.9), (73.3, 32.7), (76, 33.8), (78.3, 36), (78.3, 38.7), (76, 41.2), (72, 42.7), (66, 44.1), (57.3, 44.4), (54.8, 42), (57.5, 40.7), (63, 39.3), (68.2, 39.9), (69.3, 38), (68.3, 37)]},
        "fundo": [{"poly": [(47, 22), (54, 24), (57.5, 29), (60.6, 35.4), (54, 38), (49, 36)], "de": (34, 26, 44, 34)},
                  {"poly": [(66, 34.6), (79, 31.2), (79, 35.2), (66, 38.9)], "passo": (12, -3.3), "vezes": 1}]},
    "sanka_2": {"joints": {"fsh": (0.545, 0.275), "fel": (0.585, 0.395), "fhand": (0.74, 0.37)}, "corpo_fixo": True, "arm_skin": ["ffa"], "braco_baixo": {"r": 0.036, "de": (34, 26, 44, 34)}, "attach_poly": {"torso": [(3.3, 44.1), (0, 41), (0, 33), (12, 28), (45, 33), (51.7, 36.8), (54, 41.8), (53.5, 48), (52.6, 49.3), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.3), (7.9, 58), (3, 52)]},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)], "bfa": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(50.8, 23.5), (54, 24.8), (56, 28), (57.4, 30.2), (59.6, 33.2), (60.4, 34.9), (57, 36), (54.3, 36.8), (53.7, 35), (52.6, 31), (51.2, 27)],
            "ffa": [(68.2, 35.4), (70, 34.2), (71.5, 33.9), (73.3, 32.7), (76, 33.8), (78.3, 36), (78.3, 38.7), (76, 41.2), (72, 42.7), (66, 44.1), (57.3, 44.4), (54.8, 42), (57.5, 40.7), (63, 39.3), (68.2, 39.9), (69.3, 38), (68.3, 37)]},
        "fundo": [{"poly": [(47, 22), (54, 24), (57.5, 29), (60.6, 35.4), (54, 38), (49, 36)], "de": (34, 26, 44, 34)},
                  {"poly": [(66, 34.6), (79, 31.2), (79, 35.2), (66, 38.9)], "passo": (12, -3.3), "vezes": 1}]},
    "sanka_3": {"joints": {"fsh": (0.545, 0.275), "fel": (0.585, 0.395), "fhand": (0.74, 0.37)}, "corpo_fixo": True, "arm_skin": ["ffa"], "braco_baixo": {"r": 0.036, "de": (34, 26, 44, 34)}, "attach_poly": {"torso": [(3.3, 44.1), (0, 41), (0, 33), (12, 28), (45, 33), (51.7, 36.8), (54, 41.8), (53.5, 48), (52.6, 49.3), (47.3, 51.6), (39.4, 53.6), (30.2, 55.5), (23.8, 59.2), (15.6, 60.3), (7.9, 58), (3, 52)]},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)], "bfa": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(50.8, 23.5), (54, 24.8), (56, 28), (57.4, 30.2), (59.6, 33.2), (60.4, 34.9), (57, 36), (54.3, 36.8), (53.7, 35), (52.6, 31), (51.2, 27)],
            "ffa": [(68.2, 35.4), (70, 34.2), (71.5, 33.9), (73.3, 32.7), (76, 33.8), (78.3, 36), (78.3, 38.7), (76, 41.2), (72, 42.7), (66, 44.1), (57.3, 44.4), (54.8, 42), (57.5, 40.7), (63, 39.3), (68.2, 39.9), (69.3, 38), (68.3, 37)]},
        "fundo": [{"poly": [(47, 22), (54, 24), (57.5, 29), (60.6, 35.4), (54, 38), (49, 36)], "de": (34, 26, 44, 34)},
                  {"poly": [(66, 34.6), (79, 31.2), (79, 35.2), (66, 38.9)], "passo": (12, -3.3), "vezes": 1}]},
    "sanka_4": {"joints": {"fsh": (0.59, 0.305), "fel": (0.605, 0.43), "fhand": (0.73, 0.39)}, "corpo_fixo": True, "arm_skin": ["ffa"], "braco_baixo": {"r": 0.036, "de": (34, 30, 46, 36)}, "attach_poly": {"torso": [(0.3, 47.9), (2, 42), (4, 36), (15, 31), (42, 35), (48, 39.2), (52, 44), (52, 50.8), (45.6, 54.7), (37.4, 57.1), (27.5, 58.8), (21, 62.3), (12, 62.3), (4.6, 59.7), (0, 54.7)]},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)], "bfa": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(55.3, 27), (61, 28.8), (63.7, 32), (65.2, 35.5), (65.8, 36.3), (60, 38.6), (55, 40.4), (54.4, 38), (54.4, 32)],
            "ffa": [(56.5, 43.7), (60, 42.6), (66, 40.2), (68.2, 41.5), (68.1, 39), (67, 37.7), (69, 37), (70.5, 36.3), (73, 34.9), (77.2, 37.4), (77.5, 40.6), (74, 44.6), (70, 48.2), (63.5, 49.8), (59.3, 48), (56.8, 45.2)]},
        "fundo": [{"poly": [(53.5, 26), (61, 28), (64, 32), (66.5, 37), (60, 40), (53.5, 42)], "de": (34, 30, 46, 36)},
                  {"poly": [(65, 36.6), (78.5, 33.2), (78.5, 37.6), (65, 41.2)], "passo": (12, -3.2), "vezes": 1}]},
    "gaston": {
        "preencher": [[(50.5, 49), (83.5, 49), (87.5, 60), (69, 61), (47.5, 62)]], "corpo_fixo": True,
        # 5.10.30: o que é pintado por baixo da bermuda fica na cor da bermuda (a mistura com a pele das
        # pernas deixava um retângulo marrom claro aparecendo no quadril quando ele anda ou chuta)
        "fill_cor": [{"poly": [(40, 46), (90, 46), (90, 66), (40, 66)], "cor": (34, 34, 37)}],
        # a perna da frente da bermuda vai inteira com a coxa
        "attach_poly": {"fth": [(69, 58.5), (87.5, 58), (92.6, 66.8), (85, 69.2), (74, 70.4)],
                        "bth": [(47.3, 58.5), (68, 58.5), (66.5, 62), (63.2, 71.2), (57, 71.3), (47, 69.8), (42.8, 68), (45.3, 63)]},
        "joints": {"fsh": (0.83, 0.255), "fel": (0.88, 0.43), "fhand": (0.955, 0.56), "bsh": (0.455, 0.25), "bel": (0.375, 0.43), "bhand": (0.36, 0.56)},
        "arm_polys": {
            "bua": [(36.7, 31.3), (40, 26.5), (42, 23.8), (46, 20.8), (49, 22), (51.5, 26), (52, 29.5), (49.5, 35), (47.5, 35.6), (43.2, 38.5), (42.7, 43), (32.5, 42.5), (33, 38), (36.5, 34)],
            "bfa": [(32.2, 40.5), (43, 41.3), (42.2, 45), (37.9, 49.5), (40.7, 53), (41.4, 57), (39.8, 58), (38, 55.3), (36.7, 56), (38.4, 60), (37.5, 61), (32, 59.3), (29.6, 55.5), (31.1, 50), (31.8, 44)],
            "fua": [(80.8, 21.8), (84.5, 23.2), (86.3, 27.5), (89.2, 32.4), (87.7, 34), (89.2, 37), (92.3, 41), (92.8, 44), (84, 43.7), (81.3, 39), (80, 36.5), (80.3, 30), (80.3, 25)],
            "ffa": [(83.3, 41.8), (92.5, 41.3), (95.2, 47), (99.2, 53), (100, 56), (97.6, 59.5), (91.3, 57.8), (91, 55.5), (91.8, 54), (91.2, 51), (86.8, 46.7)]},
        "fundo": [{"poly": [(45, 20), (52, 21), (55, 34), (50, 37), (47, 30)], "cor": (50, 50, 53), "cor2": (34, 34, 37)},
                  {"poly": [(77, 21), (84, 22.5), (84, 31), (80.5, 37), (77, 37)], "cor": (48, 48, 51), "cor2": (32, 32, 35)}],
        # a capa é uma peça só atrás de tudo, inteira também por trás do corpo e das pernas; anda com o tronco
        "rabo": {"raiz": (0.60, 0.24), "tronco": True, "linha": [],
            "polys": [[(32.4, 41.8), (31.7, 44), (31, 50), (29.6, 55.5), (32, 59.4), (37.5, 61.1), (38.4, 60.1), (36.7, 56), (38, 55.3), (39.8, 58), (41.5, 57), (40.7, 53), (37.9, 49.5), (42.2, 45), (43.2, 38.5), (47.5, 35.6), (49.6, 34.8), (52, 40.5), (51.3, 44), (52, 46), (50, 48.5), (49.6, 53), (47, 60), (43, 67.7), (43.5, 69), (46.8, 69.8), (46, 72.4), (42.5, 74.8), (40.3, 78), (36.5, 77.9), (31, 80.6), (24, 79.7), (19, 77.2), (18.5, 74.2), (14, 73), (10.6, 73.6), (8.2, 85), (3, 81), (0, 76), (0, 67), (8, 60.5), (20, 54), (28, 47)],
                      [(67.6, 60), (73.8, 69.6), (74.8, 70.2), (73.2, 78), (70, 81), (62.6, 83.2), (66, 78.8), (61, 77.6), (56, 79), (52, 79.3), (53, 75.5), (57, 71.3), (63, 71), (64, 68)]],
            "inteira": [(46, 21), (60, 19), (80, 21.5), (82, 45), (81, 60), (76, 70), (73.2, 78), (70, 81), (62.6, 83.2), (66, 78.8), (61, 77.6), (56, 79), (51, 79), (40, 78), (30, 70), (32, 41)],
            "dobras": [[(56, 35), (52, 55), (46, 77)], [(64, 35), (61, 58), (57, 78)], [(73, 35), (72, 58), (70, 79)]]}},
    "alexandre": {
        "attach": {"hips": [(0.16, 0.50, 0.28, 0.58), (0.58, 0.47, 0.71, 0.56)]},
        "joints": {"fsh": (0.66, 0.205), "fel": (0.725, 0.285), "fhand": (0.87, 0.25), "bsh": (0.28, 0.225), "bel": (0.21, 0.37), "bhand": (0.09, 0.51)},
        "arm_polys": {
            "bua": [(22.7, 28), (24.7, 23), (28, 20.5), (32, 19.7), (31, 24), (28.6, 29), (27.6, 34), (26.6, 39.2), (22, 38.7), (16.8, 37), (16, 35), (18.5, 33), (19.8, 31.5)],
            "bfa": [(16.2, 36), (20, 35.7), (26.4, 39.2), (24.2, 43), (17.7, 46.6), (15.2, 50), (12.6, 52.3), (12.2, 54), (13.7, 57.2), (9, 58.7), (5.7, 57.6), (4.7, 56.6), (0.7, 54.6), (0, 50), (2.3, 48), (0.7, 42.3), (4.5, 41.8), (7.2, 46.8), (8.7, 44), (13.7, 38.5)],
            "fua": [(60, 17), (65, 15), (70, 15.2), (74.3, 18), (75.3, 20.4), (80.2, 23.5), (79, 24.4), (70, 24.6), (67.6, 28), (68.6, 30.5), (74.2, 32.8), (72, 33.9), (66, 31.7), (62.8, 28.6), (60, 25), (59.8, 20)],
            "ffa": [(66.9, 28), (68.9, 24.7), (74, 23.1), (79.9, 23.5), (80.4, 21.4), (84.2, 19.4), (85.8, 16.4), (89, 15.6), (90.5, 16.5), (88.3, 20.5), (88.3, 22.8), (98, 21.5), (100, 22.8), (98.3, 24.7), (91.5, 25.2), (96.2, 25.2), (96.2, 27.1), (90.8, 28), (91.2, 29.6), (88, 30.5), (86.2, 31.7), (80, 32.2), (74, 33), (68.8, 31)]},
        "fundo": [{"poly": [(24, 21), (34, 19), (34, 30), (30, 41), (25, 42), (25.5, 30)], "cor": (36, 29, 35), "cor2": (18, 13, 17)},
                  {"linha": [(30, 21), (29, 30), (27, 40)], "cor": (78, 68, 80), "larg": 0.22},
                  {"poly": [(57, 16), (67, 15), (71, 20), (67, 27), (65, 34), (60, 34)], "cor": (32, 26, 32), "cor2": (14, 10, 13)}]},
    # 5.10.4 (25/12/2026): corpo de mais nove lutadores recortado à mão (rostos, desenhos, vozes e golpes não mudam)
    "touro": {
        "apagar": [[(70.5, 80), (73.8, 80), (75, 86), (74.6, 91), (70.5, 91)]],
        "joints": {"fsh": (0.775, 0.25), "fel": (0.82, 0.43), "fhand": (0.92, 0.53), "bsh": (0.26, 0.20), "bel": (0.10, 0.385), "bhand": (0.32, 0.28)},
        "arm_polys": {
            "bua": [(10, 27.5), (15, 23), (18.5, 18.5), (24, 16.6), (30, 16.2), (35, 17.6), (33, 19), (28, 21), (24, 24.5), (19, 25.2), (14, 27.2)],
            "bfa": [(5, 39), (6, 33), (7, 30), (10, 28), (13, 26), (18, 24.6), (24, 22.8), (28, 20.4), (31, 18.6), (36, 18.8), (40, 21.2), (42, 24), (43.8, 27), (43.6, 28.8), (41, 30), (40.4, 32), (38, 31.9), (36.5, 33.2), (33, 35.6), (28.5, 36.8), (26, 40), (25, 43), (17, 44.2), (9, 43.4), (5, 40.6)],
            "fua": [(75.5, 21.5), (80, 23.5), (83.4, 27), (83, 31), (85, 36), (89, 39), (90, 41), (84, 42.5), (80, 45), (77, 46), (73.5, 44), (74.5, 38), (77, 33), (78.3, 30), (76, 26)],
            "ffa": [(83, 41), (90, 38.8), (94, 42.5), (98.6, 47), (99, 54), (95, 59), (88, 59), (85, 56), (84.5, 51.6), (79, 51), (76, 48), (73.5, 44.6), (78, 43)]},
        "fundo": [{"poly": [(16, 21), (22, 15.5), (34, 15), (44, 19), (46, 30), (43, 38), (30, 42), (27, 37), (22, 30)], "cor": (128, 10, 16), "cor2": (62, 4, 10)},
                  {"linha": [(38, 17), (42, 25), (40, 36)], "cor": (44, 4, 8), "larg": 0.7}, {"linha": [(30, 18), (34, 27), (33, 38)], "cor": (50, 4, 8), "larg": 0.6},
                  {"poly": [(70, 20), (77, 21), (79, 30), (76, 44), (70, 44)], "cor": (110, 10, 14), "cor2": (40, 6, 8)}]},
    "onca": {
        "joints": {"fsh": (0.745, 0.25), "fel": (0.775, 0.44), "fhand": (0.86, 0.31), "bsh": (0.33, 0.18), "bel": (0.125, 0.375), "bhand": (0.34, 0.26)},
        # retalhos do cartaz ao lado das botas e do cadarço (fundo que ficou na arte)
        "apagar": [[(68, 80), (73, 80), (73.4, 88), (72.4, 92), (71.6, 100), (68, 100)], [(19.6, 90.5), (24.5, 90.5), (24.5, 98), (19.2, 98)]],
        "arm_polys": {
            "bua": [(19, 22), (21, 17), (25, 13.8), (31, 11.8), (37, 12.2), (42, 15.5), (45, 20), (46, 27), (42.5, 31), (37, 32), (36, 28), (39.5, 26.5), (40, 23), (36, 20), (32, 19), (28, 22), (24, 22.6)],
            "bfa": [(5.5, 33), (6.5, 29), (10, 26), (13, 23), (15, 21.6), (20, 20.2), (26, 21.4), (30, 19.8), (34, 18.6), (38, 20), (41.3, 23), (39.6, 26.6), (39.2, 29.6), (36.8, 30.2), (36.8, 32.4), (31, 32.8), (30, 35), (27.6, 39), (24, 41.8), (17, 43.6), (9, 43), (6, 39.4)],
            "fua": [(72.5, 21), (77, 24.4), (79, 28.2), (80, 30), (79.4, 33), (80.4, 36.6), (76, 40.4), (71, 41.6), (68.6, 38.4), (71.5, 33), (73, 28)],
            "ffa": [(79.4, 26.4), (84, 25), (89, 25), (92, 28), (93, 34), (93, 41), (90.6, 47), (86, 50), (81, 51.4), (76, 49.6), (72, 46.6), (67.4, 42.8), (69.6, 40), (76, 40), (79.6, 36.6), (79.6, 32.4), (77.4, 31.4), (77.4, 28.2)]},
        "fundo": [{"poly": [(24, 16), (34, 11), (46, 14), (50, 22), (51, 32), (46, 38), (33, 40), (31, 33), (27, 25)], "cor": (70, 50, 42), "cor2": (22, 16, 16)},
                  {"linha": [(43, 15), (46, 24), (45, 36)], "cor": (108, 82, 66), "larg": 0.4}, {"linha": [(35, 14), (38, 24), (37, 37)], "cor": (16, 10, 10), "larg": 0.7},
                  {"poly": [(66, 20), (71, 21), (72.4, 30), (70.6, 40), (66, 42)], "cor": (66, 40, 18), "cor2": (24, 12, 8)}],
        "rabo": {"raiz": (0.37, 0.55), "linha": [(25, 54, 2.3), (30, 54, 2.3), (35, 55, 2.2)],
            "polys": [[(29, 50.8), (29, 56.8), (21, 58), (13, 59.4), (9.4, 61.8), (8.6, 64.6), (10, 67), (14, 67.4), (20, 66), (24, 62.6), (26, 63.6), (21, 67.4), (17.4, 69.4), (15.4, 73), (9, 73), (3.6, 71), (0.8, 67), (1.4, 61), (6, 56.6), (14, 53.6), (22, 52)]]}},
    "tatubala": {
        "joints": {"fsh": (0.69, 0.26), "fel": (0.79, 0.41), "fhand": (0.875, 0.24), "bsh": (0.27, 0.285), "bel": (0.155, 0.385), "bhand": (0.41, 0.27)},
        "arm_polys": {
            "bua": [(10.5, 35), (10.3, 33), (12.5, 29.4), (16, 27.4), (24, 26), (32, 26.4), (30, 28.6), (25.4, 30.6), (24.6, 34.4), (20, 35), (14, 36.4), (12, 38)],
            "bfa": [(11.6, 38), (13.5, 35.4), (20, 34.6), (24.6, 34), (24.6, 30.6), (30, 28), (33, 24.4), (38, 21.3), (43, 21.7), (47.4, 24.3), (48, 28), (45.8, 30.4), (44.4, 32.2), (41, 32.8), (37, 34.8), (33.4, 38), (28.6, 41), (24, 42.6), (17, 43.6), (14, 41.4)],
            "fua": [(69.5, 22), (72, 23.6), (75.3, 25), (75.3, 28), (77.4, 29), (77, 31), (75.4, 34), (74.4, 37.6), (71, 39.4), (66, 37.8), (62.8, 35.8), (66, 31), (68, 27)],
            "ffa": [(75.4, 31), (80, 29.8), (82.6, 28.4), (79, 25), (79, 22.8), (82.6, 21.8), (86, 19.8), (90, 19.8), (94.4, 23), (95.8, 28), (94.6, 32), (90.4, 36.8), (86, 40.4), (80, 43.2), (75.6, 42.2), (70.6, 39.6), (73.4, 37), (74.4, 34)]},
        "fundo": [{"poly": [(22, 25), (34, 21), (47, 21), (49, 30), (47, 39), (33, 41), (27, 38), (24, 32)], "cor": (204, 104, 16), "cor2": (92, 38, 8)},
                  {"linha": [(36, 22), (40, 30), (37, 40)], "cor": (110, 46, 8), "larg": 0.6}, {"linha": [(28, 26), (32, 33), (31, 40)], "cor": (70, 28, 8), "larg": 0.7},
                  {"poly": [(62, 22), (70, 21.5), (73, 30), (67, 37), (61, 38)], "cor": (150, 74, 14), "cor2": (66, 28, 8)}],
        "rabo": {"raiz": (0.33, 0.47), "linha": [(26, 47, 2.6), (33, 47, 2.4)],
            "polys": [[(28.5, 42.6), (20, 44.4), (13, 47.4), (8, 51), (4.6, 55), (3.6, 60), (5, 64), (9, 67.4), (14.4, 71), (14.4, 67.6), (12, 62.6), (15, 62), (14.4, 65.4), (17.6, 65), (19.4, 60), (23, 55), (27, 50), (30, 46.6)]]}},
    "puma": {
        "joints": {"fsh": (0.745, 0.29), "fel": (0.885, 0.405), "fhand": (0.78, 0.215), "bsh": (0.44, 0.25), "bel": (0.25, 0.345), "bhand": (0.42, 0.18)},
        "arm_polys": {
            "bua": [(31.5, 35), (33.4, 31), (34.4, 28.3), (38, 26), (40, 24.2), (44, 23.6), (46.4, 25), (44.6, 27.6), (41, 29.2), (38, 31.6), (34, 34.2)],
            "bfa": [(19.8, 35), (20.2, 32), (19.8, 30), (22, 27.8), (26.6, 26), (27.8, 24.4), (31, 21.2), (34.8, 19.2), (37.2, 16.2), (40, 14), (45.2, 14.7), (49.3, 17.8), (49.8, 19.6), (47.4, 22.2), (43, 22.8), (41, 24), (39, 25.7), (37, 28.2), (34.6, 28.7), (33.7, 32), (31.7, 34.6), (28, 36.2), (24, 37.4), (21, 36.6)],
            "fua": [(76.6, 28.2), (80, 29.4), (82.2, 32), (81.7, 37), (82.7, 39.2), (77, 38.2), (71.8, 35.2), (72.3, 33.6), (75.5, 32.5), (77, 30.5)],
            "ffa": [(70.6, 23.4), (72.6, 21.2), (75.7, 19.3), (80, 18.8), (83.4, 21.2), (87.4, 26), (90.4, 30), (90.4, 32), (93, 36), (92.4, 39.6), (89, 41.8), (85, 40.8), (81, 37.8), (81.8, 33), (80, 29.4), (80, 27.8), (76, 26.8), (72.3, 25.6)]},
        "fundo": [{"poly": [(26, 13), (40, 12), (50, 14), (50, 21), (40, 26), (26, 26)], "de": (31, 9.5, 46, 14)},
                  {"poly": [(39, 22.4), (50, 19.6), (51, 28), (42, 30)], "cor": (222, 128, 24), "cor2": (176, 88, 14)},
                  {"poly": [(69, 21), (77, 25), (79, 30), (75, 34), (70, 34)], "cor": (50, 42, 54), "cor2": (26, 22, 30)}],
        # a cauda inteira, com a ponta escura, é uma peça só
        "rabo": {"raiz": (0.33, 0.57), "linha": [(20, 59.4, 1.9), (26, 59, 1.9), (32, 57.5, 1.8)],
            "polys": [[(0, 54), (0, 45), (3, 40.6), (8, 37.6), (13, 36.6), (18, 37.8), (19, 40), (17, 42.4), (12, 45), (9, 48.6), (9.4, 52), (12.6, 55.6), (17.4, 57), (20.6, 58.8), (25.6, 60), (22, 62), (15, 62.6), (8, 61), (3, 58)]]}},
    "javali": {
        "joints": {"fsh": (0.795, 0.25), "fel": (0.82, 0.415), "fhand": (0.90, 0.32), "bsh": (0.19, 0.23), "bel": (0.085, 0.385), "bhand": (0.36, 0.355)},
        "arm_polys": {
            "bua": [(7.6, 25.4), (8.6, 22), (13, 19.2), (20, 19.2), (26, 21.8), (30.4, 25.5), (29.6, 30), (24, 29.6), (14, 28.6), (5.6, 28)],
            "bfa": [(2.6, 39), (1, 35), (1.4, 30), (4.6, 27), (9, 25.3), (16, 26), (24, 27.8), (28, 29.8), (34, 29.8), (40, 28.2), (45.4, 30.2), (49.6, 33.4), (51.6, 36.6), (48.4, 39.8), (42, 40.4), (38, 42.4), (33, 41.6), (30, 42.8), (25, 43.4), (13, 43.4), (6.6, 41.4)],
            "fua": [(76.6, 21), (81, 24.6), (84, 28.4), (81, 30), (80, 33), (83, 35), (82, 38), (76, 41.4), (74.8, 38), (76, 32), (79, 30), (78, 25)],
            "ffa": [(81.6, 29), (86, 26.7), (91, 26.3), (95.4, 29.2), (98.6, 33), (99.2, 37), (96, 41.2), (90, 44), (84, 44.7), (78, 43.4), (75.6, 41.4), (77, 37.6), (82, 38.5), (83, 35), (80.3, 33.3), (80.3, 31)]},
        "fundo": [{"poly": [(22, 21), (34, 20), (52, 28), (54, 40), (46, 44), (27, 44), (27, 32)], "cor": (50, 54, 78), "cor2": (22, 19, 26)},
                  {"linha": [(34, 24), (40, 32), (40, 42)], "cor": (16, 14, 22), "larg": 0.6}, {"linha": [(44, 26), (48, 34), (47, 42)], "cor": (84, 88, 116), "larg": 0.3},
                  {"poly": [(71, 19), (79, 21), (80, 32), (77, 43), (71, 43)], "cor": (40, 34, 42), "cor2": (22, 16, 18)}]},
    "macaco": {
        "joints": {"fsh": (0.30, 0.19), "fel": (0.21, 0.37), "fhand": (0.22, 0.235), "bsh": (0.755, 0.255), "bel": (0.86, 0.44), "bhand": (0.86, 0.36)},
        "braco_de": {"fua": (32, 31, 40, 38)}, "grossura": {"fua": 0.05},
        "arm_polys": {
            "fua": [(17.6, 33.8), (24, 33.6), (26.4, 36.5), (24.4, 40.5), (25.4, 42.6), (20, 44.4), (16.4, 40), (13.4, 37)],
            "ffa": [(5, 27), (5, 24), (6.4, 21), (9.6, 19.4), (13, 20), (20, 17.8), (25, 16.3), (31, 16.8), (36.4, 19.8), (40.6, 22.8), (40, 25.7), (36.4, 27.2), (36, 29.4), (30.4, 32.4), (27, 34), (21, 35), (11, 33.6), (6, 31)],
            "bua": [(72, 22.6), (77, 23.6), (81.4, 26.3), (85, 29.6), (82, 31.6), (79, 33), (75.6, 33), (74, 29)],
            "bfa": [(74, 34), (76.6, 32.5), (80, 32.2), (84, 30.3), (92, 30.6), (96, 33.3), (99, 38), (98.8, 43.2), (93, 46.5), (87, 47.4), (80, 46), (76, 42.2), (75.5, 38), (76.5, 36.5)]},
        "fundo": [{"poly": [(16, 16), (40, 15), (43, 30), (35, 41), (26, 43), (25, 32), (14, 25)], "cor": (40, 42, 66), "cor2": (20, 19, 28)},
                  {"linha": [(33, 17), (35, 28), (30, 40)], "cor": (12, 11, 18), "larg": 0.6},
                  {"poly": [(70, 22), (80, 24), (84, 32), (80, 46), (74, 45), (73, 34)], "cor": (38, 36, 46), "cor2": (24, 22, 28)}]},
    "roqueiro": {
        # sobra branca do fundo entre a bandana e o ombro
        "apagar_claro": [[(61.5, 22.5), (66, 24), (69, 26.5), (74, 27.2), (74, 29), (61.5, 29.5)]],
        "joints": {"fsh": (0.39, 0.385), "fel": (0.272, 0.45), "fhand": (0.272, 0.262), "bsh": (0.655, 0.335), "bel": (0.83, 0.345), "bhand": (0.85, 0.13)},
        "arm_polys": {
            "bua": [(64, 31), (66.4, 28.4), (71, 27.6), (76, 27), (78.4, 24.8), (80, 31), (82.6, 37.6), (79, 38.4), (72, 38.4), (68, 39), (65.4, 37.6), (64, 35)],
            "bfa": [(78, 2), (84, 1.5), (88, 6), (92, 4), (97, 4.5), (98.6, 7), (95, 14), (92, 19), (88, 24), (87, 30), (84.6, 38.4), (80, 38.4), (77, 30), (78, 24), (79, 18), (77, 12), (77, 6)],
            "fua": [(32.6, 37.6), (36, 35.8), (39.4, 33.6), (41, 36), (40.6, 42), (37, 43.8), (31.4, 46.4), (30, 44), (33, 41)],
            "ffa": [(20.6, 28.6), (21.4, 26), (26.6, 22), (31, 21.2), (33, 19.6), (37, 19), (41.6, 21.8), (42, 26), (39.4, 29.3), (35.8, 30.4), (32.6, 33), (31.4, 35), (33.8, 39), (33.8, 43), (30.4, 46.4), (29.4, 49.4), (25.6, 49), (23.4, 43), (23, 36.4), (22, 36), (17.6, 39.4), (15.8, 45), (20.6, 51), (23.6, 57), (23, 61), (20.4, 66.4), (15.8, 73), (14.6, 78), (16.5, 82), (18.4, 83.4), (16.6, 84.6), (13, 82.5), (11.2, 77), (13, 72), (18, 66), (20.6, 60), (20.6, 57), (17.8, 51.6), (14, 45), (15.4, 38.4), (16, 36.6), (20, 32)]},
        "fundo": [{"poly": [(58, 28), (68, 27), (73, 30), (71, 39), (62, 42), (58, 36)], "de": (54, 38, 64, 46)}]},
    "evilasio": {
        "tirar": ["attach_poly"], "corpo_fixo": True,
        # restos da caixa de som (ela é peça separada no chão)
        "apagar": [[(39.6, 77.8), (43, 79.2), (46, 80), (46, 92), (40, 97), (33.5, 99.5), (34, 96), (35.4, 92), (35.5, 88.5), (37, 84), (39, 80)], [(17.5, 73.4), (31, 73.4), (29.6, 79), (17.5, 79)]],
        # a capa é uma peça só atrás de tudo, inteira também por trás das pernas; anda com o tronco
        "rabo": {"raiz": (0.5, 0.25), "tronco": True, "linha": [], "cor": (30, 30, 28),
            "polys": [[(27, 40.8), (29, 44.4), (31, 46.6), (33, 49), (36, 53), (37.4, 53.8), (34.4, 56), (33.4, 60), (31.6, 65), (30.8, 67.6), (33, 69.4), (32.6, 73.4), (30, 79), (2, 79), (3, 74), (9, 62), (15, 52), (22, 46), (25.6, 40)],
                      [(50, 61), (52.4, 66), (53.2, 70.8), (58, 70.8), (59.2, 74), (59.6, 77.4), (55, 78.4), (50, 80), (45, 80), (39.6, 78.4), (40.6, 74), (41.4, 70.8), (45.7, 70.8), (47.4, 66)],
                      [(63.2, 50.4), (62.6, 45), (62.2, 40), (64.4, 35), (67, 31.2), (69, 32.6), (70.8, 36), (73.4, 45), (77.4, 51.4), (82, 56), (88, 60), (94, 66), (100, 73), (88, 86), (87, 78), (82, 79), (76, 80), (71, 79), (68.6, 75), (67.6, 70), (67.9, 66.8), (66.8, 64), (65.8, 58), (64.4, 56), (63.4, 53)]],
            "inteira": [(32, 25), (68, 25), (72, 40), (85, 60), (87, 77), (76, 79), (60, 77), (50, 79.6), (40, 78), (22, 74), (25, 50), (29, 36)]}},
    "ze": {
        "joints": {"bsh": (0.42, 0.21), "bel": (0.335, 0.265), "bhand": (0.22, 0.215)}},
    "jurema": {"attach": {},
        "joints": {"fsh": (0.715, 0.30), "fel": (0.80, 0.39), "fhand": (0.745, 0.225), "bsh": (0.36, 0.325), "bel": (0.275, 0.405), "bhand": (0.25, 0.50)},
        # xadrez do fundo da imagem que ficou entre o cabelo, o pescoço e a mão
        "apagar_claro": [[(65, 17), (72, 18.5), (69, 21), (67.8, 23.5), (72, 26), (75.4, 26.5), (75, 33), (73, 29.4), (69.5, 27.2), (67.4, 24.4), (64, 22), (64, 20)], [(20, 18), (28, 18), (28, 25), (21, 25)], [(22, 28), (31, 28), (30, 34), (22, 34)], [(35, 36), (47, 36), (47, 42.5), (35, 42.5)]],
        "arm_polys": {
            "bua": [(31, 31.4), (36, 30.8), (40, 32.3), (42.4, 34.6), (39.2, 36.2), (36.7, 38.7), (33.2, 41.8), (30, 42.2), (24.6, 40.2), (27, 37), (30, 33.8)],
            "bfa": [(23.6, 39.6), (30, 40.2), (32, 42.5), (30.4, 45.5), (31.4, 47.5), (33, 50), (32.5, 52.8), (29, 54.4), (25, 55.3), (19.6, 53.7), (19, 51), (19.6, 47.5), (18.8, 44), (21.6, 42)],
            "fua": [(71.6, 32), (74.6, 32.6), (74.6, 36), (76.2, 38.6), (80.2, 40.9), (74, 39.9), (68.6, 38), (70, 35.5), (72, 34)],
            "ffa": [(69, 20), (72, 18.6), (75, 18), (78.4, 19.8), (81.6, 24), (84, 26), (84.7, 30), (84, 33), (84, 36), (82.4, 39.4), (80, 41.3), (75.8, 38.9), (73.8, 35.5), (74.8, 32.5), (74.6, 26.8), (72.8, 26), (69.8, 25.2), (67.2, 23), (68, 21.4)]},
        "fundo": [{"poly": [(26, 30), (42, 30.6), (43, 36), (38, 41), (31, 43)], "cor": (124, 56, 12), "cor2": (62, 24, 6)}]},
    # LUCAS CURUMIM (arte nova de 25/12/2026, violão preto e microfone): o violão inteiro e a mão das cordas
    # vão com o tronco, como no Sanka; o braço do microfone é livre (abaixado parado, na boca quando canta)
    "lucas": {"neck": 0.178, "shoulder": 0.22, "hip": 0.525, "corpo_fixo": True, "sem_sec": True,
        "joints": {"fsh": (0.70, 0.225), "fel": (0.762, 0.345), "fhand": (0.72, 0.165),
                   "bsh": (0.34, 0.205), "bel": (0.14, 0.31), "bhand": (0.37, 0.40),
                   "fhip": (0.565, 0.592), "fknee": (0.55, 0.76), "fankle": (0.53, 0.925),
                   "bhip": (0.31, 0.614), "bknee": (0.24, 0.765), "bankle": (0.20, 0.925)},
        "attach_poly": {"torso": [(11, 49), (11, 27), (20, 21.5), (30, 17), (40, 16.8), (45, 29), (55, 30.5), (60, 35.5), (63, 38.5), (63, 44.5), (53, 47.6), (45, 48.9), (40, 51), (34, 53.8), (27, 54.3), (18, 52.4)],
                        # barra da regata: com o quadril, não com a coxa
                        "hips": [(41, 51.2), (46, 49), (54, 47.7), (63, 44.6), (66.8, 44), (67, 53.1), (55, 52.4), (41, 51.7)],
                        # cotovelo, embaixo do braço do violão
                        "ffa": [(69.6, 34.2), (75, 33.1), (82, 31.5), (82.2, 33), (79.4, 36.4), (76.5, 37.4), (73, 36.8), (69.5, 35.2)]},
        "arm_polys": {
            "bua": [(0, 0), (0.5, 0), (0, 0.5)], "bfa": [(0, 0), (0.5, 0), (0, 0.5)],
            "fua": [(66.8, 20.2), (69.5, 20.6), (71.8, 22.2), (73.4, 24.5), (73.8, 30.3), (70.5, 31), (67.4, 31.7), (67.2, 27), (66.8, 23.5)],
            "ffa": [(61.2, 13.9), (62.6, 12.9), (64.8, 12.8), (66.5, 13.7), (69, 13.3), (73.5, 14.2), (77, 16.6), (82.6, 18.6), (83, 19.4), (81.2, 20.6), (77.8, 19.8), (79.2, 22.6), (80.4, 24.5), (82.4, 27.4), (82.2, 28.3), (78, 29.3), (74.1, 30.2), (74, 25), (72.3, 22.3), (71.8, 20.8), (68, 19.6), (65.4, 17.2), (65.3, 16.2), (62.6, 15.9)]},
        # braço do microfone inteiro (o violão tapava o meio dele): peças prontas em tools/partes_lucas/
        "pecas": {"fua": "partes_lucas/fua.png", "ffa": "partes_lucas/ffa.png"},
        # a barba embaixo do microfone (só onde o microfone tapava; o rosto não muda)
        "fundo_head": [{"poly": [(60.8, 12.6), (63.9, 12.2), (64.6, 13.6), (64.2, 15.6), (63.2, 17), (61, 16.6)], "passo": (5.2, 0.4), "vezes": 1}]},
}
ETAPA4["jurema"].update(ETAPA4.pop("jurema_rabo"))
for _id, _e in ETAPA4.items():
    _e = dict(_e)
    if "attach_poly" in _e:
        _e["attach_poly"] = {_b: ({"poly": _v} if isinstance(_v[0], tuple) else _v) if isinstance(_v, list) else _v for _b, _v in _e["attach_poly"].items()}
    for _k in _e.pop("tirar", []):
        OVERRIDE.get(_id, {}).pop(_k, None)
    OVERRIDE.setdefault(_id, {}).setdefault("joints", {}).update(_e.pop("joints", {}))
    OVERRIDE[_id].update(_e)
    if "arm_polys" in _e:
        OVERRIDE[_id]["ombro_cap"] = 0.05
        OVERRIDE[_id]["braco_tras_frente"] = True

# juntas no lugar da anatomia (dez/2026): cotovelo no cotovelo, joelho no joelho, tornozelo no
# alto do pé, conferidas na folha de cada lutador. Só a junta muda; arte, rosto e roupa não.
JUNTAS_ANATOMIA = {
    "barolo": {"fknee": (0.42, 0.725), "fankle": (0.40, 0.87), "bknee": (0.73, 0.71), "bankle": (0.74, 0.87)},
    "gaston": {"fhip": (0.75, 0.55), "fknee": (0.83, 0.735), "fankle": (0.81, 0.89)},
    "fabio": {"bknee": (0.235, 0.74), "bankle": (0.145, 0.91), "fhip": (0.51, 0.53), "fknee": (0.525, 0.74), "fankle": (0.51, 0.91)},
    "nikoloco": {"bhip": (0.33, 0.52), "bknee": (0.25, 0.725), "bankle": (0.165, 0.925), "fknee": (0.68, 0.74), "fankle": (0.69, 0.925)},
    "leo": {"fhip": (0.32, 0.56), "fknee": (0.255, 0.71), "fankle": (0.20, 0.885), "bhip": (0.67, 0.56), "bknee": (0.70, 0.71), "bankle": (0.71, 0.885),
            "fsh": (0.17, 0.29), "fel": (0.10, 0.45), "bsh": (0.82, 0.29), "bel": (0.875, 0.45)},
    "macaco": {"bankle": (0.62, 0.86), "fknee": (0.26, 0.71), "fankle": (0.16, 0.86)},
    "alexandre": {"bknee": (0.245, 0.73)},
    "raposa": {"fankle": (0.70, 0.845)},
    "javali": {"bknee": (0.24, 0.71), "fknee": (0.79, 0.71)},
    "roqueiro": {"fknee": (0.31, 0.70)},
    "touro": {"fknee": (0.79, 0.73), "bknee": (0.21, 0.72)},
    "evilasio": {"fknee": (0.64, 0.74)},
    "lucas": {"bsh": (0.28, 0.23)},
}
for _id, _j in JUNTAS_ANATOMIA.items():
    OVERRIDE.setdefault(_id, {}).setdefault("joints", {}).update(_j)


def peito_escamas(cor, W, H):
    """Peito do Jacaré por baixo dos braços cruzados: colete de couro com dobras e a barriga de placas."""
    e = 6
    g = cv2.resize(cor, (W * e, H * e), interpolation=cv2.INTER_CUBIC).astype(np.float32)
    yy, xx = np.mgrid[0:H * e, 0:W * e].astype(np.float32); u = xx / (W * e) * 100; v = yy / (H * e) * 100
    # colete: brilho do couro em dobras inclinadas
    dob = np.sin((u * 0.42 + v * 0.55) + 1.3 * np.sin(v * 0.35)) * 0.5 + 0.5
    luz = 16 + 30 * dob ** 3 + 12 * np.exp(-((u - 38) / 9) ** 2)
    g[:] = np.dstack([luz * 0.95, luz * 0.98, luz * 1.35])
    # barriga: abertura do colete em V, placas curvas com brilho em cima e sombra embaixo
    esq = 53.5 + (v - 22) * 0.22 - 1.2 * np.sin((v - 22) * 0.2); dire = 74.5 + (v - 22) * 0.02
    meio = (esq + dire) / 2; lar = (dire - esq) / 2
    q = np.clip((u - meio) / lar, -1.2, 1.2)
    f = ((v + 1.5 * q ** 2 - 1.2) % 3.1) / 3.1
    vol = (1 - 0.55 * q ** 2) * (0.62 + 0.55 * np.sin(np.clip(f, 0, 1) * np.pi) ** 0.6) * (1.05 - 0.012 * (v - 24))
    bar = np.dstack([206 * vol, 170 * vol, 92 * vol])
    risco = np.clip((0.1 - np.minimum(f, 1 - f)) / 0.1, 0, 1)[..., None]
    bar = bar * (1 - 0.72 * risco) + np.array([52, 36, 14]) * 0.72 * risco
    den = np.clip((1 - np.abs(q)) * 14, 0, 1)[..., None]
    g = g * (1 - den) + bar * den
    # beira do colete: contorno escuro, costura clara e sombra em cima da barriga
    for b_, s_ in ((esq, -1), (dire, 1)):
        d = (u - b_) * s_
        som = np.exp(-((d + 1.2) / 1.6) ** 2)[..., None] * 0.55; g *= 1 - som
        g *= 1 - 0.9 * np.exp(-(d / 0.55) ** 2)[..., None]
        co = np.exp(-((d - 1.6) / 0.35) ** 2)[..., None] * 0.6
        g = g * (1 - co) + np.array([104, 98, 116]) * co
    g = cv2.resize(np.clip(g, 0, 255), (W, H), interpolation=cv2.INTER_AREA)
    gr = cv2.GaussianBlur(np.random.default_rng(3).normal(0, 1, (H, W)).astype(np.float32), (0, 0), 0.7)
    return np.clip(g * (1 + 0.07 * gr / gr.std())[..., None], 0, 255).astype(np.uint8)


# 26/12/2026: corpos do Jacaré, Carneiro, Evilásio e braço da Milly. O desenho (sprites/) e os
# rostos não mudam; só as peças do corpo que se mexem.
#  mao: mão que os braços cruzados escondiam ({"pulso", "ang" em graus, "larg" do pulso em % da altura, "cor"})
#  corpo_com: roupa que continua inteira no corpo mesmo quando a perna leva a parte dela (não abre fresta)
#  tapar: pedaço branco que o recorte do fundo apagou; capa_livre/barra: capa inteira atrás das pernas
#  espelho_baixo: braço inteiro (o outro, espelhado) por trás do corpo, liga o ombro ao antebraço no soco
CORPOS_51026 = {
    "jacare": {"peito": peito_escamas,
        "mao": {"bfa": {"pulso": (65.5, 36.6), "ang": -84, "larg": 4.7, "tex": (22, 27, 44, 38), "cor": [(10, 16, 4), (70, 92, 12), (178, 190, 62)]}}},
    "carneiro": {
        "mao": {"bfa": {"pulso": (64.5, 36.8), "ang": -80, "larg": 4.2, "cor": [(34, 22, 16), (150, 122, 104), (240, 224, 206)]}}},
    "evilasio": {
        "tapar": [{"poly": [(19.9, 97.6), (20.8, 95.7), (22.8, 94.4), (26, 93.1), (28, 90.6), (34.6, 91), (35.2, 95), (33.2, 97), (30, 98.8), (27, 99.7), (21.5, 99.6)], "cor": (238, 238, 242)}],
        "corpo_sem": [[(28, 55), (37.6, 55), (39.4, 63.5), (28, 63.5)]],
        "apagar": [[(39.6, 77.8), (43, 79.2), (46, 80), (46, 92), (40, 97), (35.6, 98), (35.4, 92), (35.5, 88.5), (37, 84), (39, 80)], [(17.5, 73.4), (31, 73.4), (29.6, 79), (17.5, 79)],
                   [(26, 81), (29.4, 81), (29.2, 86), (26, 86.6)], [(39.2, 75.4), (42, 75.4), (42, 85), (36.9, 85), (38, 80.5)]],
        "corpo_com": [[(37, 49), (62, 50), (61.4, 57), (56, 61), (50, 60.4), (44, 61), (38.4, 57)]],
        "attach_poly": {"bth": {"poly": [(32, 51), (36.5, 50), (46, 51), (50, 60.6), (47, 66), (46, 71.5), (30, 69.5)], "menos_pele": [[(28, 44), (46, 44), (46, 55), (28, 55)]]}},
        "capa_livre": [(30, 26), (68, 26), (72, 42), (86, 62), (87, 74), (76, 78.6), (68, 76.4), (56, 77), (47, 79), (38, 78.8), (28, 77), (20, 77.4), (12, 76.4), (14, 62), (24, 46)],
        "barra": [(0, 76.2), (5, 75.4), (10, 76.4), (16, 77), (22, 76), (30, 77.4), (38, 79), (47, 79.2), (56, 77.2), (64, 75.8), (70, 77.2)],
        "tecido_de": (69, 47, 84, 73), "refaz": [(33.5, 56), (64, 56), (68, 66), (69.4, 80), (3, 80), (12, 73.4), (27, 73.4), (31, 60)]},
}
for _id, _e in CORPOS_51026.items():
    _e = dict(_e)
    OVERRIDE.setdefault(_id, {}).setdefault("joints", {}).update(_e.pop("joints", {}))
    OVERRIDE[_id].update(_e)


# Lucas sem a tampa do ombro (a tampa copiava o ombro do braço antigo, dobrado para a boca,
# e ficava como um toco no ombro quando o braço novo (partes_lucas) se mexe)
OVERRIDE["lucas"]["ombro_cap"] = 0.0
# Lucas (26/12/2026): o violão é desenhado de novo POR CIMA do braço do microfone e das pernas, como na arte
# (o braço passa por trás do braço do violão). Pontos em pixels do desenho (404 x 760).
_px = lambda pts: [(x * 100.0 / 404, y * 100.0 / 760) for x, y in pts]
OVERRIDE["lucas"]["frente"] = {"nome": "violao", "osso": 1, "polys": [
    # braço e mão do violão (contorno justo: em volta dele é o braço do microfone)
    _px([(200, 270), (222, 261), (240, 253), (260, 246), (280, 238), (300, 230), (320, 222), (330, 218), (337, 212), (341, 200), (347, 197),
         (354, 202), (357, 195), (363, 191), (368, 196), (370, 189), (377, 187), (382, 193), (388, 190), (404, 205), (403, 224), (391, 229),
         (396, 236), (389, 242), (381, 236), (381, 243), (373, 244), (368, 241), (368, 247), (361, 251), (352, 241), (338, 240), (320, 246),
         (300, 254), (280, 263), (262, 271), (240, 280), (225, 300)]),
    # caixa do violão com a mão das cordas
    _px([(44, 372), (46, 290), (58, 268), (84, 268), (100, 250), (120, 251), (145, 256), (165, 246), (180, 235), (194, 231), (208, 234),
         (218, 245), (226, 262), (240, 268), (250, 290), (254, 315), (248, 340), (232, 354), (210, 360), (190, 364), (178, 376), (162, 390),
         (150, 401), (136, 409), (118, 412), (100, 408), (84, 396), (70, 382)])]}
# atrás do violão a bermuda é pintada na perna (antes a perna levava um pedaço preto do violão junto)
OVERRIDE["lucas"]["crop4"] = True
OVERRIDE["lucas"]["perna_sem_frente"] = {"passo": (0, 52)}
# barba inteira atrás do microfone (aparecia cortada quando o microfone saía da frente)
OVERRIDE["lucas"]["fundo_corpo"] = [{"poly": _px([(243, 97), (256, 95), (264, 98), (265, 106), (261, 116), (254, 125), (246, 130), (242, 120)]), "de": (55.7, 14.9, 60.4, 17.9)}]
# ponta da coxa de trás que ia com a perna da frente (virava um bico preto no chute)
OVERRIDE["lucas"]["para_bleg"] = _px([(160, 390), (190, 390), (186, 440), (181, 468), (174, 490), (160, 490)])
# virilha da própria arte também no corpo (abria uma fresta clara no pulo e no chute)
OVERRIDE["lucas"]["preencher"] = [{"poly": _px([(168, 420), (216, 420), (210, 455), (192, 474), (180, 474), (172, 455)]), "arte": True}]

# 26/12/2026 (Sanka reenviou as artes): Kelvin, Milly e Fudjango com os braços inteiros. Só recorte e juntas:
# nenhum pixel do rosto, do cabelo ou da roupa é repintado.
OVERRIDE["milly"]["joints"].update({"fsh": (0.815, 0.225), "fel": (0.855, 0.395), "bel": (0.14, 0.385)})
OVERRIDE["milly"]["arm_polys"] = {
    # braço de trás inteiro, até encostar no top (antes ia só a metade de fora e a outra ficava no corpo)
    "bua": [(30, 17.2), (32.5, 21), (32.5, 24.6), (29.4, 27.8), (28, 32), (26, 36.4), (22, 39.5), (6, 40.5), (7, 34.7), (11, 27.8), (14, 22.9), (19, 19), (25, 17.2)],
    "bfa": [(5.5, 39), (24, 38), (21, 43), (17, 47.5), (13, 51), (13, 56), (12, 62), (6, 62), (0, 58), (0, 49), (3, 44)],
    # braço da frente: só a pele de fora do top; a parte escondida atrás do busto é a peça "fua_baixo"
    "fua": [(77, 19.4), (81.5, 19.2), (87, 21.5), (90.5, 26), (92, 31), (93.5, 36), (95.5, 41), (77.5, 41), (78.5, 38.4), (79.6, 37), (82, 36), (86.6, 33.6), (88.6, 30.6), (88, 27), (85.4, 23.6), (81, 21)],
    "ffa": [(77.5, 39.5), (95.5, 38.5), (98, 45), (100, 52), (100, 61), (93, 62), (89, 59), (88, 53), (84, 47.5), (80, 43)]}
# a quina da saia atrás da mão é da saia, e o contorno da coxa logo abaixo é da coxa
OVERRIDE["milly"]["attach_poly"]["hips"]["poly"][11:15] = [(20, 58.1), (12, 58.4), (10.5, 57), (15.2, 55.6)]
OVERRIDE["milly"]["arm_skin"] = ["bua", "bfa"]
OVERRIDE["milly"].update({"braco_tras_frente": True, "grossura": {"fua": 0.034, "bua": 0.034}, "braco_baixo": {"r": 0.034, "de": (17, 25, 28, 30)},
                          # a coxa continua por baixo da saia, e as duas pernas passam por trás dela
                          "perna_atras": True, "braco_atras": True,
                          "coxa_sob_roupa": {"r": 0.074, "eixo_f": (0.655, 0.555, 0.655, 0.64), "eixo_b": (0.335, 0.52, 0.325, 0.62), "ate_f": 0.613, "ate_b": 0.592, "de_f": (56, 65, 72, 70), "de_b": (22, 61, 42, 68)}})
OVERRIDE["kelvin"]["arm_polys"].update({
    # o cotovelo dobrado (a quina de fora) é do braço; o antebraço começa dentro dele, sem a ponta que
    # ficava espetada quando o braço esticava
    "fua": [(73, 20), (80, 18), (90, 18.6), (94, 23), (96, 27), (98, 30.8), (95, 31.4), (94.6, 36), (92, 37.6), (84, 35.4), (76, 34.6), (71.7, 31), (70.8, 29.6), (72, 25)],
    "ffa": [(18.4, 33), (22, 31.8), (27, 31.6), (33, 32.8), (31.6, 30.8), (36, 31.8), (41, 33.8), (46, 35.2), (60, 35.4), (66, 34.6), (72, 33.9), (78, 34.4), (84, 35.2), (90, 36.6), (93, 37.4), (92.3, 39), (89, 40.6), (80, 41.3), (72, 41.2), (60, 40.4), (50, 39.7), (40, 40), (34, 39.3), (24, 39.9), (21.6, 38.7), (18.8, 37.9), (16.6, 36.3), (16.8, 34.9), (19.5, 34.1)]})
OVERRIDE["kelvin"].pop("apagar", None)     # o recorte novo já não tem o fiapo do fundo
OVERRIDE["kelvin"].update({"tampa_cotovelo": 0.022, "objeto_inteiro": True})
OVERRIDE["kelvin"]["fundo"] = [{"poly": [(13, 21), (22, 19.6), (74, 16.6), (83, 17.4), (88, 21), (85, 28), (79, 33), (77, 43), (21, 43), (20.5, 39), (16, 32)], "de": (42, 24, 67, 34)}] + OVERRIDE["kelvin"]["fundo"][1:]
OVERRIDE["kelvin"]["so_mao"] = ["ffa"]      # o metal entre os dedos fica com a coqueteleira
# virilha: o desenho do short só até o gancho (no chute sobravam duas pontas penduradas)
OVERRIDE["kelvin"]["preencher"] = [{"poly": [(28, 47), (74, 47), (69, 55), (60, 60), (50, 61.6), (41, 60), (31, 55)], "desenho": True, "escuro": 90}]
OVERRIDE["fujango"]["joints"].update({"fsh": (0.40, 0.27), "fel": (0.25, 0.335)})
OVERRIDE["fujango"]["arm_polys"] = {
    # o antebraço começa na faixa do punho; as franjas do colete ficam no ombro
    "ffa": [(14.5, 38), (15.5, 34), (18, 31), (21, 29.8), (26, 31.6), (31, 33), (34, 36), (33.6, 41), (36.2, 43.8), (38.5, 47), (38.5, 53), (34, 55), (10, 55), (9, 44), (14, 41)],
    "fua": [(21.5, 36), (21, 32.5), (22.5, 30), (27, 28.5), (26, 25), (37, 20.4), (45.5, 21.5), (47, 24), (50, 30), (49, 34), (44.5, 37), (39.5, 39.5), (34.5, 37.5), (31, 35), (24, 34)]}
OVERRIDE["fujango"].update({"braco_tras_frente": True, "grossura": {"fua": 0.06}, "braco_de": {"fua": (27, 27.5, 41, 33.5), "bua": (72, 37, 80, 43)}, "ombro_cap": 0.05, "tampa_sem_vermelho": True})
# 5.10.30: o pedaço escondido do braço (que liga a manga ao antebraço no soco e no deitado) era uma cor
# lisa, e aparecia como uma mancha (Puma no soco, Jurema, Touro caído). Agora leva a textura do próprio
# braço do desenho, com volume ("braco_de", caixas em %). Rosto, roupa e o resto do desenho não mudam.
OVERRIDE["puma"].setdefault("braco_de", {}).update({"fua": (80, 31, 89, 38), "bua": (23, 29, 32, 35)})
OVERRIDE["jurema"].setdefault("braco_de", {}).update({"fua": (71, 31, 79, 38), "bua": (28, 33, 35, 40)})
OVERRIDE["touro"].setdefault("braco_de", {}).update({"bua": (12, 40, 20, 44)})
# a ponta da faixa vermelha que cai entre as pernas é toda do quadril (não vai com a coxa no chute)
OVERRIDE["fujango"]["polys"]["body"] = [(66.5, 61.5) if q == (64, 62) else q for q in OVERRIDE["fujango"]["polys"]["body"]]
OVERRIDE["fujango"]["polys"]["body"] = [(66, 71) if q == (63, 75) else q for q in OVERRIDE["fujango"]["polys"]["body"]]
OVERRIDE["fujango"]["polys"]["body"] = [(62.5, 76.5) if q == (59, 75) else q for q in OVERRIDE["fujango"]["polys"]["body"]]



# Hipnose da Mama Cadela (óculos e fones): mesmo corpo e mesmas juntas
OVERRIDE["mamacadela_2"] = dict(OVERRIDE["mamacadela"])


# ficha do Gaston antigo (até 23/12/2026): a arte do Rato Poderoso foi feita dela e não muda
GASTON_ANTIGO = {"neck": 0.15, "shoulder": 0.20, "hip": 0.50,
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
               "corpo_sob_braco": [(29.7, 18), (46.1, 16.5), (53.1, 22), (45.3, 28), (36.7, 34), (34.4, 39), (31.6, 34.5), (28.9, 28.5), (29.3, 21)]}

# Rato Poderoso (transformação do Gaston): mesma ficha do Gaston com as medidas da arte nova
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gaston_rato
OVERRIDE["gaston_rato"] = gaston_rato.esqueleto(GASTON_ANTIGO)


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
    o = OVERRIDE.get(id_, {})
    if o.get("apagar"):
        arr0 = np.array(im)
        for q in o["apagar"]:
            arr0[..., 3][poly_mask(q, im.width, im.height)] = 0
        im = Image.fromarray(arr0, "RGBA")
    if o.get("apagar_claro"):
        # sobra clara do fundo da imagem (branco e cinza sem cor): sai só dentro dos contornos
        arr0 = np.array(im); hsv0 = cv2.cvtColor(arr0[..., :3], cv2.COLOR_RGB2HSV)
        claro = (hsv0[..., 1] < 26) & (hsv0[..., 2] > 170)
        for q in o["apagar_claro"]:
            mk0 = poly_mask(q, im.width, im.height)
            arr0[..., 3][ndimage.binary_dilation(claro & mk0, iterations=2) & mk0 & (hsv0[..., 1] < 70)] = 0
        im = Image.fromarray(arr0, "RGBA")
    if o.get("apagar_obj"):
        # objeto que sai do boneco (vira peça separada no jogo, ex.: a caixa de som do Evilásio no chão);
        # o que está na frente dele (canela: só a pele; tênis: inteiro) continua no boneco
        arr0 = np.array(im)
        hsv0 = cv2.cvtColor(arr0[..., :3], cv2.COLOR_RGB2HSV).astype(int)
        pele0 = (hsv0[..., 0] >= 3) & (hsv0[..., 0] <= 28) & (hsv0[..., 1] > 50) & (hsv0[..., 2] > 35)
        for sp_ in o["apagar_obj"]:
            mk0 = poly_mask(sp_["poly"], im.width, im.height)
            for q in sp_.get("menos_pele", []):
                mk0 &= ~(poly_mask(q, im.width, im.height) & pele0)
            for q in sp_.get("menos", []):
                mk0 &= ~poly_mask(q, im.width, im.height)
            arr0[..., 3][mk0] = 0
        im = Image.fromarray(arr0, "RGBA")
    if o.get("tapar"):
        arr0 = np.array(im)
        for q in o["tapar"]:
            mk0 = poly_mask(q["poly"], im.width, im.height)
            al0 = arr0[..., 3:].astype(float) / 255.0
            novo0 = arr0[..., :3] * al0 + np.array(q["cor"], float) * (1 - al0)
            arr0[..., :3] = np.where(mk0[..., None], novo0, arr0[..., :3]).astype(np.uint8)
            arr0[..., 3][mk0] = 255
        im = Image.fromarray(arr0, "RGBA")
    a = np.array(im)[..., 3] > 60
    H, W = a.shape
    ys = np.where(a.any(1))[0]; top, bot = ys[0], ys[-1]; h = bot - top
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
    if "sec_area" in o:
        # só o rabo de verdade é parte solta (o lado do colete balançava junto)
        bx0, by0, bx1, by1 = o["sec_area"]
        sec = sec & (xx >= bx0 * W) & (xx <= bx1 * W) & (yy >= by0 * H) & (yy <= by1 * H)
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
            if bone in o.get("so_mao", []):
                # mão em cima de um objeto de metal: cinza claro sem cor é do objeto, não da mão; e a roupa
                # preta em volta (mais longe que o contorno) fica no corpo
                hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
                pele_ = (hsv_[..., 0] >= 3) & (hsv_[..., 0] <= 28) & (hsv_[..., 1] > 90) & (hsv_[..., 2] > 60) & pm
                pele_ = ndimage.binary_closing(pele_, iterations=2)
                lab_, n_ = ndimage.label(pele_)
                if n_:
                    pele_ = lab_ == np.argmax(ndimage.sum(pele_, lab_, range(1, n_ + 1))) + 1
                metal_ = ndimage.binary_opening((hsv_[..., 1] < 70) & (hsv_[..., 2] > 80), iterations=1)
                pm = pm & ndimage.binary_dilation(pele_, iterations=2) & ~metal_
            if o.get("braco_sem_azul"):
                hz_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
                pm &= ~ndimage.binary_dilation((hz_[..., 0] > 95) & (hz_[..., 0] < 135) & (hz_[..., 1] > 120) & (hz_[..., 2] > 50), iterations=3)
            # leva junto o contorno preto do desenho em volta do braço (senão fica uma
            # linha fina "solta" no corpo quando o braço se mexe)
            dk = max(3, int(h * 0.008)) | 1
            if bone not in o.get("so_mao", []):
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
        if o.get("braco_tras_frente"):
            give &= dmin < h * 0.01   # recorte já vai até a borda: só o fio de contorno colado no braço
        if o.get("braco_baixo"):
            give &= False   # Sanka: as cordas e a escala do violão são finas, mas não são do braço
        for i, k in enumerate(armsm):
            sel = give & (idx == i)
            for kk in NAMES:
                m[kk] = m[kk] & ~sel
            m[k] = m[k] | sel
    # objetos presos a um osso (armas, instrumentos): caixas em frações da imagem
    presos = []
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
            if o.get("attach_fixo"):
                presos.append(bx)   # dono escolhido à mão; a limpeza de ilhas não muda
    # objeto com contorno à mão (ex.: a guitarra do Curumim): vai inteiro com um osso, menos
    # as mãos que estão em cima dele (continuam com os braços)
    fixo = np.zeros((H, W), bool)   # pixels com dono escolhido à mão (a limpeza de ilhas não mexe)
    for bx_ in presos:
        fixo |= bx_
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
        elif spec.get("cor") == "vermelho":
            # só o tecido vermelho (matiz vermelho e saturado); pele, braço e perna continuam onde estão
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            pm &= ((hsv_[..., 0] <= 6) | (hsv_[..., 0] >= 168)) & (hsv_[..., 1] > 110)
            pm = ndimage.binary_fill_holes(ndimage.binary_closing(pm, iterations=2)) & a
        elif spec.get("cor") == "vermelho_puro":
            # só o pano vermelho, sem fechar buracos (não leva a calça junto)
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            pm &= ndimage.binary_dilation(ndimage.binary_opening(((hsv_[..., 0] <= 6) | (hsv_[..., 0] >= 168)) & (hsv_[..., 1] > 110) & (hsv_[..., 2] > 60), iterations=1), iterations=2)
        if spec.get("so_roupa"):
            # só a roupa (escura ou zíper claro): a pele clara e alaranjada continua onde está
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            pm &= ~((hsv_[..., 0] >= 3) & (hsv_[..., 0] <= 28) & (hsv_[..., 1] > 90) & (hsv_[..., 2] > 80))
        cor = None
        if spec.get("menos_so_pele"):
            # dentro das mãos, só o que não tem cor de instrumento sai com a mão (vermelho,
            # creme/metal e a escala escura continuam no instrumento)
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            cor = (hsv_[..., 1] < 60) | (hsv_[..., 2] < 90) | (((hsv_[..., 0] < 7) | (hsv_[..., 0] > 170)) & (hsv_[..., 1] > 110))
        for q in spec.get("menos_pele", []):
            hsv_ = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
            pele = (hsv_[..., 0] >= 3) & (hsv_[..., 0] <= 28) & (hsv_[..., 1] > 50) & (hsv_[..., 2] > 35)
            pele = ndimage.binary_closing(pele, iterations=2)
            pm &= ~(poly_mask(q, W, H) & pele)
        for q in spec.get("menos", []):
            mq = poly_mask(q, W, H)
            if cor is not None:
                mq &= ~cor
            pm &= ~mq
        fixo |= pm
        for k in NAMES:
            m[k] = m[k] & ~pm
        m[bone] = m[bone] | pm
    if o.get("corpo_fixo"):
        # o que os braços separam do tronco (barra da camiseta, ponta do violão) continua sendo do tronco
        # (só pedaço grande; farelo continua indo para a peça em que encosta)
        tr_ = m["torso"] | m["hips"] | m["head"]
        lt_, nt_ = ndimage.label(tr_, structure=np.ones((3, 3), bool))
        if nt_:
            tam_ = ndimage.sum(np.ones_like(lt_), lt_, range(1, nt_ + 1))
            fixo |= np.isin(lt_, [k_ + 1 for k_ in range(nt_) if tam_[k_] > (h * 0.04) ** 2])
    if o.get("objeto_inteiro"):
        fixo |= m["bfa"] & a   # a ponta do objeto que aparece embaixo da outra mão continua com ele
    if "rabo" in o:
        # rabo inteiro numa peça só, girando em volta de onde nasce no quadril
        pm = np.zeros((H, W), bool)
        for q in o["rabo"]["polys"]:
            pm |= poly_mask(q, W, H) & a
        solto = m["sec"] & ~pm
        for k in NAMES:
            m[k] = m[k] & ~pm
        m["sec"] = pm; m["hips"] = m["hips"] | solto; fixo |= pm
        J["sec"] = (o["rabo"]["raiz"][0] * W, o["rabo"]["raiz"][1] * H)
    if o.get("corpo_fixo"):
        # farelo do tronco (fiapo de contorno, retalho) vai para a peça mais perto dele
        tr_ = (m["torso"] | m["hips"] | m["head"]) & a
        lt_, nt_ = ndimage.label(tr_, structure=np.ones((3, 3), bool))
        peq_ = np.zeros((H, W), bool)
        for k_ in range(1, nt_ + 1):
            if (lt_ == k_).sum() <= (h * 0.04) ** 2: peq_ |= lt_ == k_
        if peq_.any():
            dono_ = np.full((H, W), -1, np.int32)
            for i_, k_ in enumerate(NAMES): dono_[m[k_] & a & ~peq_] = i_
            _, (iy_, ix_) = ndimage.distance_transform_edt(dono_ < 0, return_indices=True)
            for i_, k_ in enumerate(NAMES): m[k_] = (m[k_] & ~peq_) | (peq_ & (dono_[iy_, ix_] == i_))
            fixo |= peq_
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
    if o.get("legtop_sem_pele"):
        # saia curta: a pele do alto da coxa fica só na perna (o corpo não guarda uma cópia
        # dela, que ficava como um pedaço de coxa solto embaixo da saia quando a perna se mexe)
        hsv_l = cv2.cvtColor(np.array(im)[..., :3], cv2.COLOR_RGB2HSV).astype(int)
        pele_l = (hsv_l[..., 0] >= 3) & (hsv_l[..., 0] <= 28) & (hsv_l[..., 1] > 50) & (hsv_l[..., 2] > 35)
        legtop &= ~ndimage.binary_dilation(ndimage.binary_closing(pele_l, iterations=2), iterations=1)
    core = (core | legtop) & ~rabo   # o corpo nunca pinta uma cópia do rabo
    own = ilhas_soltas(own, a, h, fixo)
    rw = max(8, int(round(WRES * W / H)))
    lay = export_layers(id_, im, own, core, reach, W, H, h, m, h * 0.012, rw, J, legtop, float(o.get("ombro_cap", 0.0)), o)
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

# 26/12/2026 (reconstrução autorizada pelo Sanka): coxas inteiras em cada perna (antes metade da coxa ficava no
# quadril e virava retalho no chute), panos da cintura presos ao quadril e rabos inteiros numa peça só.
RECONSTRUCAO = {
    "ze": {"fth": [(69, 55), (76, 57), (88, 65), (88, 72), (72, 72), (62, 64), (50, 61), (49, 52), (61, 52), (62, 61), (68, 61.5)],
           "bth": [(40, 54), (49, 52), (49, 62), (38, 68), (30, 73), (18, 73), (24, 64), (30, 59)]},
    "raposa": {"fth": [(60, 50), (82, 48), (88, 52), (96, 60), (98, 72), (70, 72), (66, 64), (60, 58)],
               "bth": [(22, 50), (60, 50), (56, 62), (46, 74), (18, 74), (20, 60)]},
    "puma": {"fth": [(62, 48), (88, 48), (99, 68), (97, 74), (74, 74), (66, 64), (60, 60)],
             "bth": [(20, 50), (55, 50), (54, 62), (40, 72), (30, 76), (14, 76), (20, 64)],
             "hips": {"poly": [(14, 40), (95, 40), (95, 63), (14, 63)], "cor": "vermelho_puro"}},
    "jacare": {"fth": [(62, 53), (84, 52), (90, 62), (88, 76), (56, 76), (58, 64)],
               "bth": [(24, 52), (60, 53), (56, 64), (44, 78), (14, 78), (18, 62)]},
    "macaco": {"fth": [(20, 53), (56, 53), (56, 64), (44, 76), (4, 76), (8, 62)],
               "bth": [(57, 53), (82, 53), (92, 70), (90, 78), (60, 78), (58, 64)],
               "torso": [(14, 35.2), (34, 35.2), (34, 43), (14, 43)]},   # a ponta da manga fica no casaco
    "leo": {"fth": [(22, 56), (50, 56), (44, 66), (39, 78), (10, 78), (14, 68)],
            "bth": [(51, 56), (82, 56), (83, 78), (60, 78), (57, 66)],
            "hips": {"poly": [(44, 60), (52, 58), (59, 68), (58, 81), (40, 84), (40, 72)], "cor": "vermelho"}},
    "touro": {"hips": {"poly": [(44, 47), (61, 47), (61, 75), (43, 75)], "cor": "vermelho"}},
}
for _i, _e in RECONSTRUCAO.items():
    _a = OVERRIDE[_i].setdefault("attach_poly", {})
    for _b, _v in _e.items():
        _v = _v if isinstance(_v, dict) else {"poly": _v}
        _a[_b] = ([_a[_b]] if isinstance(_a.get(_b), dict) else list(_a.get(_b, []))) + [_v]
OVERRIDE["touro"]["sem_sec"] = True      # o "rabo" era um pedaço do colete (abria um buraco na axila)
OVERRIDE["jaguar"]["rabo"] = {"raiz": (0.30, 0.60), "linha": [(22, 61.4, 2.7), (28, 60.4, 2.7), (34, 58, 2.5)],
    "polys": [[(0, 41), (14, 41), (26, 42.6), (26, 51), (18, 52), (12, 54), (11, 57), (15, 59), (24, 57.6), (27.4, 58), (26, 62), (23, 66), (14, 68), (4, 65), (0, 56)]]}
OVERRIDE["roqueiro"]["rabo"] = {"raiz": (0.68, 0.58), "linha": [(74, 62.6, 0.9), (68, 60, 0.9)],
    "polys": [[(73.4, 53), (85, 53), (85, 66.5), (74, 66.5), (71, 62.4), (72.4, 60)]]}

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


def pinta_fundo(arr, ops, W, H, grao_=0.10):
    """Tronco por baixo dos braços: devolve (cor, máscara 0..1) pintadas com a roupa do lutador."""
    esc = 4   # pinta ampliado e reduz: borda lisa
    cor = arr[..., :3].astype(np.float32).copy(); masc = np.zeros((H, W), np.float32)
    px = lambda p: np.array([[x * W / 100.0 * esc, y * H / 100.0 * esc] for x, y in p]).round().astype(np.int32)
    for op in ops:
        mk = np.zeros((H * esc, W * esc), np.uint8)
        if "poly" in op:
            cv2.fillPoly(mk, [px(op["poly"])], 255)
        else:
            cv2.polylines(mk, [px(op["linha"])], False, 255, max(1, int(op["larg"] * H / 100.0 * esc)), cv2.LINE_AA)
        mk = cv2.resize(mk, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255.0
        if "linha" in op:
            mk = cv2.GaussianBlur(mk, (0, 0), H * 0.0012) * 0.85
        ys_, xs_ = np.where(mk > 0)
        y0, y1, x0, x1 = ys_[0], ys_[-1] + 1, xs_.min(), xs_.max() + 1
        novo = np.zeros((H, W, 3), np.float32)
        if "de" in op:
            u0, v0, u1, v1 = op["de"]
            src = arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3]
            novo[y0:y1, x0:x1] = cv2.resize(src, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC).astype(np.float32)
            novo *= 0.82   # um pouco mais escuro: fica atrás do braço
        elif "passo" in op:
            yy_, xx_ = np.mgrid[0:H, 0:W].astype(np.float32)
            n_ = np.full((H, W), float(op["vezes"]), np.float32)
            if "ate" in op:
                n_ = np.clip(np.ceil((yy_ * 100 / H - op["ate"]) / op["passo"][1]), 1, op["vezes"]).astype(np.float32)
            novo = cv2.remap(arr[..., :3], xx_ - n_ * op["passo"][0] * W / 100, yy_ - n_ * op["passo"][1] * H / 100, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).astype(np.float32)
        else:
            t = np.clip((np.arange(H) - y0) / max(1, y1 - y0), 0, 1)[:, None, None]
            novo[:] = np.array(op["cor"], np.float32) * (1 - t) + np.array(op.get("cor2", op["cor"]), np.float32) * t
        cor = cor * (1 - mk[..., None]) + np.clip(novo, 0, 255) * mk[..., None]
        if "poly" in op:
            masc = np.maximum(masc, mk)
    # grão leve de tinta, como no resto do desenho
    grao = cv2.GaussianBlur(np.random.default_rng(7).normal(0, 1, (H, W)).astype(np.float32), (0, 0), H * 0.0016)
    cor = cor * (1 + grao_ * (grao / max(grao.std(), 1e-6)))[..., None]
    return np.clip(cor, 0, 255).astype(np.uint8), masc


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


def cor_pele(arr):
    c = cv2.cvtColor(arr[..., :3], cv2.COLOR_RGB2HSV)
    return (c[..., 0] >= 4) & (c[..., 0] <= 22) & (c[..., 1] > 95) & (c[..., 2] > 110)


def rampa(linha, W, H, mole=0.014):
    """0 acima da linha (x, y em %), 1 abaixo, com passagem suave"""
    xs = np.array([p_[0] for p_ in linha], float) * W / 100; ys = np.array([p_[1] for p_ in linha], float) * H / 100
    y_ = np.interp(np.arange(W), xs, ys)[None, :]
    t = np.clip((np.arange(H)[:, None] - y_) / (mole * H) + 0.5, 0, 1)
    return t * t * (3 - 2 * t)


def soft_tudo(arr):
    return arr[..., 3] / 255.0


def lado_perna(name, W, H, o):
    """cada coxa só leva o seu lado, dividido no gancho da calça"""
    g = o.get("gancho", 50) * W / 100; x = np.arange(W)[None, :]
    alto = np.arange(H)[:, None] < o.get("gancho_y", 54) * H / 100
    ok = x >= g if name == "fleg" else x < g
    return np.where(alto & ~ok, 0.0, 1.0)


def export_layers(id_, im, own, core, reach, W, H, h, m, sig, rw, J, legtop=None, ombro=0.0, o={}):
    """Uma imagem por peça. O corpo ganha um preenchimento por baixo dos membros."""
    arr = np.array(im)
    a = arr[..., 3] > 60
    out = []
    camadas = list(LAYERS)
    if o.get("braco_tras_frente"):
        bt = camadas.pop(0)
        camadas.insert([c[0] for c in camadas].index("bfa"), bt)
    if o.get("braco_frente_atras"):
        # o cabelo comprido cai na frente do ombro: o braço da frente passa por baixo dele
        bf_ = camadas.pop([c[0] for c in camadas].index("fua"))
        camadas.insert([c[0] for c in camadas].index("body"), bf_)
    if o.get("perna_atras"):
        # saia: a perna da frente também passa por trás do corpo
        pf = camadas.pop([c[0] for c in camadas].index("fleg"))
        camadas.insert([c[0] for c in camadas].index("body"), pf)
    if o.get("braco_baixo"):
        # braço da frente inteiro (do ombro ao cotovelo) desenhado ATRÁS do corpo: parado fica escondido;
        # no soco liga a manga ao antebraço (o meio do braço estava atrás do violão no desenho)
        camadas.insert(0, ("fua_baixo", [3], 3))
    if o.get("braco_atras"):
        # o braço da frente sai de trás do busto, como no desenho (o antebraço continua na frente)
        ba = camadas.pop([c[0] for c in camadas].index("fua"))
        camadas.insert([c[0] for c in camadas].index("body"), ba)
    if o.get("capa_livre"):
        camadas.insert(1, camadas.pop(0))   # a capa fica atrás também do braço de trás
    if o.get("espelho_baixo"):
        camadas.insert(0, ("fua_baixo", [3], 3))
    if "para_bleg" in o:
        mv_ = poly_mask(o["para_bleg"], W, H) & own["fleg"]
        own["fleg"] = own["fleg"] & ~mv_; own["bleg"] = own["bleg"] | mv_
    frente = np.zeros((H, W), bool)
    if "frente" in o:
        # objeto do corpo desenhado também por cima dos braços e das pernas (o violão do Lucas)
        for pl_ in o["frente"]["polys"]:
            frente |= poly_mask(pl_, W, H)
        frente &= a & (own["body"] | own["fleg"] | own["bleg"])
        own[o["frente"]["nome"]] = frente
        camadas.append((o["frente"]["nome"], [o["frente"]["osso"]], o["frente"]["osso"]))
    for name, bones, main in camadas:
        if name == "fua_baixo" and o.get("espelho_baixo"):
            # o braço de trás inteiro, espelhado no lugar do braço da frente (escondido atrás do corpo)
            bs_, be_, fs_, fe_ = (np.array(J[k_], float) for k_ in ("bsh", "bel", "fsh", "fel"))
            c0, c1 = complex(-(be_ - bs_)[0], (be_ - bs_)[1]), complex(*(fe_ - fs_))
            z_ = c1 / c0
            M_ = np.array([[-z_.real, -z_.imag, 0], [-z_.imag, z_.real, 0]])
            M_[:, 2] = fs_ - M_[:, :2] @ bs_
            src_ = arr[..., :3].copy(); yy_, xx_ = np.mgrid[0:H, 0:W].astype(float)
            am_ = ((own["bua"] & (seg_dist(xx_, yy_, tuple(bs_ + 0.22 * (be_ - bs_)), tuple(be_)) < h * 0.047)) * 255).astype(np.uint8)
            layer = np.dstack([cv2.warpAffine(src_, M_, (W, H), flags=cv2.INTER_AREA), np.zeros((H, W), np.uint8)])
            alpha = cv2.warpAffine(am_, M_, (W, H)).astype(float) / 255.0 * (arr[..., 3] / 255.0)
            own[name] = alpha > 0.5
        elif name == "fua_baixo":
            yy, xx = np.mgrid[0:H, 0:W].astype(float)
            sj, ej = J["fsh"], J["fel"]; rb = o["braco_baixo"]["r"] * h
            q_ = seg_dist(xx, yy, sj, ej) / rb
            mk = a & (q_ < 1)
            u0, v0, u1, v1 = o["braco_baixo"]["de"]
            src = arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3]
            ty, tx = np.where(q_ < 1); y0, y1, x0, x1 = ty.min(), ty.max() + 1, tx.min(), tx.max() + 1
            layer = arr.copy(); tx_ = np.zeros((H, W, 3), np.float32)
            tx_[y0:y1, x0:x1] = cv2.resize(src, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC)
            luz = 1.0 - 0.3 * q_ ** 3 - 0.55 * np.clip((q_ - 0.88) / 0.12, 0, 1)
            layer[..., :3] = np.where(mk[..., None], np.clip(tx_ * luz[..., None], 0, 255), layer[..., :3]).astype(np.uint8)
            layer[..., 3] = np.clip(np.clip((1 - q_) * rb, 0, 1) * mk * arr[..., 3], 0, 255).astype(np.uint8)
            alpha = layer[..., 3] / 255.0
            own[name] = mk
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
        if name == "fua_baixo":
            pass   # já pintada acima
        elif name == "body":
            # pinta (inpaint) o que estava escondido atrás dos braços, pernas e rabo, perto do corpo
            reach = int(reach)
            dist = cv2.distanceTransform((~mk).astype(np.uint8), cv2.DIST_L2, 5)
            # só dentro do contorno do corpo (não cria mancha onde o braço estava no ar)
            # nunca pinta por cima do braço de trás (ele fica atrás do corpo e apareceria borrado)
            fill = a & ~mk & (dist <= reach) & core & ~own.get("bua", np.zeros_like(mk))
            cheio = np.zeros_like(mk)
            liso = []
            for q in o.get("preencher", []):
                # pano atrás das pernas (capa): pintado inteiro, sem sumir na borda, para não abrir
                # buraco quando a perna sai da frente ({"poly", "cor", "cor2"}: tecido liso, de cima para baixo)
                qq = q["poly"] if isinstance(q, dict) else q
                pq = poly_mask(qq, W, H) & a & ~mk
                if o.get("preencher_fora_coxa") and legtop is not None:
                    pq &= ~legtop & ~own["bleg"]   # só o vão (a perna de trás fica atrás do corpo: não pinta por cima dela)
                if isinstance(q, dict) and "escuro" in q:
                    # só a roupa escura (short, saia): a pele da coxa continua só na perna
                    esc_ = cv2.cvtColor(arr[..., :3], cv2.COLOR_RGB2HSV)[..., 2] < q["escuro"]
                    pq &= ndimage.binary_opening(ndimage.binary_closing(esc_, iterations=2), iterations=1)   # beira lisa, sem fiapo
                cheio |= pq
                if isinstance(q, dict) and ("cor" in q or q.get("desenho")):
                    liso.append((pq, q))
            fill = fill | cheio
            hole = fill.astype(np.uint8) * 255
            rgb = smooth_fill(arr[..., :3], mk & a, fill)
            layer = arr.copy()
            # no alto das coxas fica o próprio desenho da calça (não a mancha do preenchimento)
            paint = fill & ~legtop if legtop is not None else fill
            for q in o.get("preencher", []):
                if isinstance(q, dict) and q.get("arte"):
                    paint &= ~poly_mask(q["poly"], W, H)   # aqui fica o próprio desenho, sem mancha
            layer[..., :3] = np.where(paint[..., None], rgb, arr[..., :3])
            for q in o.get("fill_cor", []):
                # 5.10.30: só o que foi pintado por baixo (não o desenho): na cor pedida, com a luz da pintura
                pq = poly_mask(q["poly"], W, H) & paint
                if pq.any():
                    lum = layer[..., :3].astype(np.float32).mean(-1)
                    k_ = np.clip(lum / max(float(lum[pq].mean()), 1.0), 0.7, 1.3)
                    cq = np.clip(np.array(q["cor"], np.float32)[None, None, :] * k_[..., None], 0, 255)
                    layer[..., :3] = np.where(pq[..., None], cq, layer[..., :3]).astype(np.uint8)
            for pq, q in liso:
                if q.get("desenho"):
                    # o próprio desenho da roupa, inteiro (parado fica igual; andando e chutando a
                    # roupa do alto da coxa continua no corpo e não abre fresta na virilha)
                    layer[..., :3] = np.where(pq[..., None], arr[..., :3], layer[..., :3])
                    continue
                ys_ = np.where(pq.any(1))[0]
                if len(ys_):
                    t_ = np.clip((np.arange(H)[:, None] - ys_[0]) / max(ys_[-1] - ys_[0], 1), 0, 1)
                    c1, c2 = np.array(q["cor"], float), np.array(q.get("cor2", q["cor"]), float)
                    cc = c1 * (1 - t_[..., None]) + c2 * t_[..., None]
                    layer[..., :3] = np.where(pq[..., None], cc, layer[..., :3]).astype(np.uint8)
            # o preenchimento some aos poucos na borda (não vira um recorte duro)
            fa = np.where(cheio, 1.0, np.clip((reach - dist) / (reach * 0.35), 0, 1))
            alpha = np.where(mk, arr[..., 3] / 255.0, np.where(fill, fa, 0.0))
            for pq, q in liso:
                if q.get("desenho"):
                    alpha = np.where(pq, arr[..., 3] / 255.0, alpha)
            if capfade is not None:
                alpha = np.where(mk, alpha * capfade, alpha)
            if o.get("fundo_corpo"):
                # pedaço do corpo que a mão tapava no desenho (só onde estava tapado; o resto não muda)
                cc_, mc_ = pinta_fundo(arr, o["fundo_corpo"], W, H, 0.0)
                pc2 = (mc_ > 0) & ~mk
                layer[..., :3] = np.where(pc2[..., None], np.clip(cc_, 0, 255), layer[..., :3]).astype(np.uint8)
                alpha = np.where(pc2, np.maximum(mc_, alpha), alpha); mk = mk | pc2
            if o.get("fundo"):
                # tronco pintado: cobre tudo que os braços escondiam
                cor_, masc_ = pinta_fundo(arr, o["fundo"], W, H)
                if o.get("peito"):
                    cor_ = o["peito"](cor_, W, H)
                bracos = own["fua"] | own["ffa"] | own["bua"] | own["bfa"]
                pb = a & bracos & ~own[name] & (masc_ > 0)
                topo = np.where(pb, np.where(mk, alpha, 0.0), 0.0)[..., None]   # tampa do ombro por cima
                layer[..., :3] = np.where(pb[..., None], np.clip(arr[..., :3] * topo + cor_ * (1 - topo), 0, 255), layer[..., :3]).astype(np.uint8)
                alpha = np.where(bracos & ~mk & ~pb, 0.0, np.where(pb, np.maximum(masc_, topo[..., 0]), alpha))
                mk = mk | pb
            for q in o.get("corpo_com", []):
                cq_ = poly_mask(q, W, H) & a & (own["fleg"] | own["bleg"] | own["body"])
                layer[..., :3] = np.where(cq_[..., None], arr[..., :3], layer[..., :3])
                alpha = np.where(cq_, arr[..., 3] / 255.0, alpha); mk = mk | cq_
            for q in o.get("corpo_sem", []):
                alpha = np.where(poly_mask(q, W, H), 0.0, alpha)
            if o.get("corpo_sem_pele"):
                # resto do braço que ficou no tronco, na beira do cabelo (aparecia ao levantar o braço)
                lim_ = np.zeros((H, W), bool)
                for q in o["corpo_sem_pele"]: lim_ |= poly_mask(q, W, H)
                if o.get("ombro_redondo"):
                    yy_, xx_ = np.mgrid[0:H, 0:W]   # menos o disco do ombro
                    for s_ in ("fsh", "bsh"): lim_ &= np.hypot(xx_ - J[s_][0], yy_ - J[s_][1]) > o["ombro_redondo"] * h
                alpha = alpha * (1 - cv2.GaussianBlur((lim_ & ndimage.binary_dilation(cor_pele(arr), iterations=2)).astype(np.float32), (0, 0), 0.9))
            if o.get("divisa_corpo"):
                qd_ = a & ~(own["fua"] | own["ffa"] | own["bua"] | own["bfa"]) & (np.arange(H)[:, None] > 0.41 * H)
                layer[..., :3] = np.where(qd_[..., None], arr[..., :3], layer[..., :3]); alpha = np.where(qd_, arr[..., 3] / 255.0, alpha)   # quadril com o próprio desenho
                alpha = alpha * (1 - rampa(o["divisa_corpo"], W, H))   # o quadril termina em V, sumindo aos poucos por cima da coxa
        elif name in ("fua", "bua"):
            # braço: pinta por baixo de onde o antebraço passava por cima dele
            sib = own[name[0] + "fa"]
            ra = int(h * 0.045)
            dist = cv2.distanceTransform((~mk).astype(np.uint8), cv2.DIST_L2, 5)
            kk = max(3, int(h * 0.08)) | 1
            hull = cv2.morphologyEx(mk.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (kk, kk))) > 0
            fill = sib & (dist <= ra) & hull
            if o.get("braco_tras_frente"):
                # braço inteiro do ombro ao cotovelo, também onde o antebraço dobrado o escondia:
                # ao esticar no soco o antebraço continua ligado ao ombro
                yy, xx = np.mgrid[0:H, 0:W].astype(float)
                sj, ej = J[name[0] + "sh"], J[name[0] + "el"]
                rb = float(o.get("grossura", {}).get(name, 0.042)) * h
                tubo = seg_dist(xx, yy, sj, ej) < rb
                fill = sib & (tubo | fill)
                dist = np.where(tubo & fill, 0, dist)
            layer = arr.copy()
            if fill.any():
                rgb = smooth_fill(arr[..., :3], mk & a, fill)
                if name in o.get("braco_de", {}):
                    # textura do próprio lutador (escama, lã, manga), com volume e contorno escuro
                    u0, v0, u1, v1 = o["braco_de"][name]
                    src = arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3]
                    ty, tx = np.where(tubo)
                    y0, y1, x0, x1 = ty.min(), ty.max() + 1, tx.min(), tx.max() + 1
                    tex_ = arr[..., :3].astype(np.float32)
                    tex_[y0:y1, x0:x1] = cv2.resize(src, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC)
                    q_ = np.clip(seg_dist(xx, yy, sj, ej) / rb, 0, 1)
                    luz = 1.02 - 0.35 * q_ ** 3 - 0.45 * np.clip((q_ - 0.9) / 0.1, 0, 1)
                    rgb = np.where((tubo & fill)[..., None], np.clip(tex_ * luz[..., None], 0, 255), rgb).astype(np.uint8)
                layer[..., :3] = np.where(fill[..., None], rgb, arr[..., :3])
            fa = np.clip((ra - dist) / (ra * 0.4), 0, 1)
            soft = cv2.GaussianBlur(cv2.dilate(mk.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = np.where(fill, fa, soft) * arr[..., 3] / 255.0
            if o.get("braco_so_pele"):
                # sem fio de cabelo grudado no braço
                yy, xx = np.mgrid[0:H, 0:W]
                cot_ = own[name[0] + "fa"] & a & (np.hypot(xx - J[name[0] + "el"][0], yy - J[name[0] + "el"][1]) < 0.027 * h)
                layer[..., :3] = np.where(cot_[..., None], arr[..., :3], layer[..., :3]); alpha = np.where(cot_, arr[..., 3] / 255.0, alpha)
                pl_ = ndimage.binary_opening(cor_pele(arr) & (mk | cot_), iterations=4)
                lb_, nl_ = ndimage.label(pl_)
                if nl_ > 1: pl_ = lb_ == 1 + int(np.argmax(ndimage.sum(pl_, lb_, range(1, nl_ + 1))))
                # traços de cabelo desenhados por cima da pele: pinta com a pele do próprio braço
                ch_ = ndimage.binary_fill_holes(cv2.morphologyEx(pl_.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8)) > 0)
                dentro_ = ndimage.binary_erosion(ch_, iterations=3)
                fio_ = ndimage.binary_dilation(dentro_ & ~ndimage.binary_erosion(cor_pele(arr), iterations=1), iterations=1) & ch_
                layer[..., :3] = cv2.inpaint(layer[..., :3].copy(), fio_.astype(np.uint8) * 255, 3, cv2.INPAINT_TELEA)
                alpha = alpha * np.clip(cv2.GaussianBlur(ndimage.binary_dilation(pl_, iterations=3).astype(np.float32), (0, 0), 0.8), 0, 1)
            if name == "fua" and o.get("braco_espelho"):
                # o cabelo tapava metade do braço da frente no desenho: usa o braço de trás inteiro, espelhado
                eixo_ = (J["fsh"][0] + J["bsh"][0]); M_ = np.float32([[-1, 0, eixo_], [0, 1, J["fsh"][1] - J["bsh"][1]]])
                yy, xx = np.mgrid[0:H, 0:W]
                cot_ = own["bfa"] & a & (np.hypot(xx - J["bel"][0], yy - J["bel"][1]) < 0.027 * h)   # vai até passar do cotovelo: dobrado, não abre fresta
                pl_ = ndimage.binary_opening(cor_pele(arr) & (own["bua"] | cot_), iterations=4)
                am_ = ndimage.binary_dilation(pl_, iterations=3) & a & (own["bua"] | cot_)
                am_ = np.clip(cv2.GaussianBlur(am_.astype(np.float32), (0, 0), 0.8), 0, 1) * arr[..., 3] / 255.0
                pm_ = arr[..., :3].astype(np.float32) * am_[..., None]
                am2_ = cv2.warpAffine(am_.astype(np.float32), M_, (W, H)); pm2_ = cv2.warpAffine(pm_, M_, (W, H))
                layer[..., :3] = np.clip(pm2_ / np.maximum(am2_, 1e-3)[..., None], 0, 255).astype(np.uint8)
                alpha = am2_; mk = am2_ > 0.5
        elif name in ("fleg", "bleg"):
            # perna com "tampa" redonda no quadril: o alto da coxa leva junto um círculo do
            # quadril, então ao levantar a perna no chute não aparece a quina reta (o "corte na coxa")
            hx, hy = J[name[0] + "hip"]
            kx, ky = J[name[0] + "knee"]
            yy, xx = np.mgrid[0:H, 0:W]
            r = max(h * 0.055, 0.45 * np.hypot(kx - hx, ky - hy) * 0.5)
            cap = a & (np.hypot(xx - hx, yy - hy) < r) & ~own.get("ffa", mk & False) & ~own.get("fua", mk & False)
            cap &= ~own.get("bfa", mk & False)
            if o.get("tampa_sem_vermelho"):
                # a faixa vermelha é do quadril: a tampa da coxa não leva uma cópia dela
                c0_ = arr[..., :3].astype(int)
                verm_ = (c0_[..., 0] > 70) & (c0_[..., 0] > c0_[..., 1] * 1.6) & (c0_[..., 0] > c0_[..., 2] * 1.6)
                cap &= ~ndimage.binary_dilation(verm_, iterations=3)
            if o.get("corpo_com"):
                cap &= ~own["body"]   # a roupa já fica inteira no corpo: a coxa não leva cinto nem fivela
            mk2 = mk | cap
            layer = arr.copy()
            soft = cv2.GaussianBlur(cv2.dilate(mk2.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            # a tampa some suave na borda do círculo (não vira um disco recortado)
            dist_c = np.hypot(xx - hx, yy - hy)
            fade = np.where(mk, 1.0, np.clip((r - dist_c) / (r * 0.35), 0, 1))
            alpha = soft * fade * arr[..., 3] / 255.0
            if "perna_sem_frente" in o:
                dx_, dy_ = o["perna_sem_frente"]["passo"]
                gr = cv2.dilate(frente.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
                src_ = np.roll(arr[..., :3], (-dy_, -dx_), (0, 1))
                layer[..., :3] = np.where((gr & mk2)[..., None], src_, layer[..., :3])
            mk = mk2
            if o.get("coxa_sob_roupa"):
                # coxa continua por baixo da saia (pele da própria coxa), escondida quando está parado
                cs_ = o["coxa_sob_roupa"]; rc = cs_["r"] * h
                ex_ = cs_["eixo_" + name[0]]
                q_ = seg_dist(xx.astype(float), yy.astype(float), (ex_[0] * W, ex_[1] * H), (ex_[2] * W, ex_[3] * H)) / rc
                pele0 = own[name]
                tb = a & ~pele0 & (q_ < 1) & (yy < cs_["ate_" + name[0]] * H)
                u0, v0, u1, v1 = cs_["de_" + name[0]]
                src = arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3]
                ty, tx = np.where(q_ < 1); y0, y1, x0, x1 = ty.min(), ty.max() + 1, tx.min(), tx.max() + 1
                tex_ = np.zeros((H, W, 3), np.float32)
                tex_[y0:y1, x0:x1] = cv2.resize(src, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC)
                luz = 0.92 - 0.25 * q_ ** 3 - 0.6 * np.clip((q_ - 0.92) / 0.08, 0, 1)
                layer[..., :3] = np.where(tb[..., None], np.clip(tex_ * luz[..., None], 0, 255), arr[..., :3]).astype(np.uint8)
                mk = pele0 | tb
                alpha = np.where(tb, np.clip((1 - q_) * rc, 0, 1), np.where(pele0, 1.0, 0.0)) * arr[..., 3] / 255.0
            if o.get("divisa_perna"):
                # o alto da coxa segue o V da calça e some aos poucos: sem cópia do cós, do botão nem da pele do quadril
                alpha = np.where(mk | (own["body"] & a), soft_tudo(arr), alpha) * rampa(o["divisa_perna"], W, H) * lado_perna(name, W, H, o)
        elif name in ("ffa", "bfa"):
            # antebraço por cima, com uma "tampa" redonda no cotovelo que esconde a emenda
            ex, ey = J[name[0] + "el"]
            yy, xx = np.mgrid[0:H, 0:W]
            cap = own[name[0] + "ua"] & (np.hypot(xx - ex, yy - ey) < h * o.get("tampa_cotovelo", 0.035))
            mk2 = mk | cap
            layer = arr.copy()
            if name == "bfa" and o.get("fundo_bfa"):
                # objeto da mão de trás inteiro por baixo da mão da frente
                cb_, mb_ = pinta_fundo(arr, o["fundo_bfa"], W, H, 0.0)
                pb_ = a & (own["ffa"] | (own["bfa"] if o.get("objeto_inteiro") else False)) & (mb_ > 0.5)
                layer[..., :3] = np.where(pb_[..., None], cb_, layer[..., :3])
                mk2 = mk2 | pb_
            soft = cv2.GaussianBlur(cv2.dilate(mk2.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = soft * arr[..., 3] / 255.0
            mk = mk2
        elif name == "tail" and "rabo" in o:
            # completa o rabo por trás das pernas e da roupa, até onde ele nasce
            tubo = np.zeros((H, W), bool); yy, xx = np.mgrid[0:H, 0:W].astype(float)
            ln = o["rabo"]["linha"]
            for (x0, y0, r0), (x1, y1, r1) in zip(ln, ln[1:]):
                for t in np.linspace(0, 1, 40):
                    tubo |= np.hypot(xx - (x0 + (x1 - x0) * t) * W / 100, yy - (y0 + (y1 - y0) * t) * H / 100) < (r0 + (r1 - r0) * t) * H / 100
            if o.get("capa_livre"):
                tubo |= poly_mask(o["capa_livre"], W, H); bones, main = [1], 1
            elif "inteira" in o["rabo"]:
                tubo |= poly_mask(o["rabo"]["inteira"], W, H)
                bones, main = [1], 1   # capa: anda com o tronco
            if "refaz" in o:
                mk = mk & ~poly_mask(o["refaz"], W, H)   # retalhos entre as pernas e da caixa de som: tecido novo
            esc_ = tubo & ~mk & (a | bool(o.get("capa_livre")))
            layer = arr.copy()
            dentro = cv2.erode(mk.astype(np.uint8), np.ones((7, 7), np.uint8)) > 0
            layer[..., :3] = np.where(esc_[..., None], smooth_fill(arr[..., :3], dentro, esc_), arr[..., :3])
            if "cor" in o["rabo"]:
                # tecido liso (capa preta): a borda dourada não escorre para trás do corpo
                gr_ = cv2.GaussianBlur(np.random.default_rng(7).normal(0, 1, (H, W)).astype(np.float32), (0, 0), H * 0.0016)
                cl_ = np.array(o["rabo"]["cor"], float) * (1 + 0.1 * gr_ / max(gr_.std(), 1e-6))[..., None]
                layer[..., :3] = np.where(esc_[..., None], np.clip(cl_, 0, 255), layer[..., :3]).astype(np.uint8)
            if o.get("capa_livre"):
                # tecido de verdade da capa (com as dobras) esticado atrás das pernas
                u0, v0, u1, v1 = o["tecido_de"]
                src = arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3]
                ty, tx = np.where(tubo); y0, y1, x0, x1 = ty.min(), ty.max() + 1, tx.min(), tx.max() + 1
                tec_ = layer[..., :3].copy(); tec_[y0:y1, x0:x1] = cv2.resize(src, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC)
                layer[..., :3] = np.where(esc_[..., None], tec_, layer[..., :3])
            if o["rabo"].get("dobras"):
                cd_, _ = pinta_fundo(layer, [{"linha": q_, "cor": (74, 12, 16), "larg": 0.7} for q_ in o["rabo"]["dobras"]], W, H, 0.0)
                layer[..., :3] = np.where(esc_[..., None], cd_, layer[..., :3])
            mk = mk | esc_
            if "desenho" in o["rabo"]:
                # cauda com desenho próprio (Rato Poderoso): a peça já vem inteira
                cor_, al_ = o["rabo"]["desenho"]()
                layer[..., :3] = cor_.astype(np.uint8); mk = al_ > 0.5
            soft = cv2.GaussianBlur(cv2.dilate(mk.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = soft * arr[..., 3] / 255.0
            if "desenho" in o["rabo"]:
                alpha = al_
            if o.get("capa_livre"):
                alpha = np.where(mk, np.maximum(soft * np.where(esc_, 1.0, arr[..., 3] / 255.0), 0), 0)
                # barra de baixo: curva lisa com contorno, sem os cortes que a caixa de som deixava
                bx_, by_ = zip(*o["barra"])
                lim_ = np.interp(np.arange(W) * 100.0 / W, bx_, by_) * H / 100.0
                lim_ = cv2.GaussianBlur(lim_[None].astype(np.float32), (0, 0), W * 0.012)[0]
                lim_ = np.where(np.arange(W) * 100.0 / W > bx_[-1], H * 2.0, lim_)
                d_ = lim_[None, :] - yy
                alpha = alpha * np.clip(d_, 0, 1)
                layer[..., :3] = (layer[..., :3] * np.clip(d_ / 3.0, 0.12, 1)[..., None]).astype(np.uint8)
        else:
            layer = arr.copy()
            soft = cv2.GaussianBlur(cv2.dilate(mk.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0) / 255.0
            alpha = soft * arr[..., 3] / 255.0
            if name == "head" and o.get("fundo_head"):
                # parte da barba ou do cabelo que a mão da frente tapava no desenho
                ch_, mh_ = pinta_fundo(arr, o["fundo_head"], W, H, 0.0)
                ph_ = (mh_ > 0) & ~mk
                layer[..., :3] = np.where(ph_[..., None], np.clip(ch_, 0, 255), layer[..., :3]).astype(np.uint8)
                alpha = np.where(ph_, mh_, alpha); mk = mk | ph_
        if name in o.get("pecas", {}):
            # peça desenhada à parte, no mesmo tamanho do desenho do lutador
            pc_ = np.array(Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), o["pecas"][name])).convert("RGBA"))
            layer = pc_.copy(); alpha = pc_[..., 3] / 255.0; mk = alpha > 0.5
        if name in o.get("mao", {}):
            # mão pintada (tools/partes_corpos/mao.png) na cor do lutador, por baixo da ponta do antebraço
            q = o["mao"][name]
            mm_ = np.array(Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "partes_corpos", "mao.png"))).astype(np.float32)[4:]
            cs_ = np.array(q["cor"], float); l_ = mm_[..., 0]
            rgb_ = np.dstack([np.interp(l_, [20, 160, 216], cs_[:, c_]) for c_ in range(3)]).astype(np.float32)
            if "tex" in q:   # escamas do próprio braço por cima da mão
                u0, v0, u1, v1 = q["tex"]
                tx_ = cv2.cvtColor(arr[int(v0 * H / 100):int(v1 * H / 100), int(u0 * W / 100):int(u1 * W / 100), :3], cv2.COLOR_RGB2GRAY).astype(np.float32)
                tx_ = cv2.resize(tx_ / np.maximum(cv2.GaussianBlur(tx_, (0, 0), 6), 20), (l_.shape[1], l_.shape[0]), interpolation=cv2.INTER_CUBIC)
                rgb_ = np.clip(rgb_ * np.clip(0.35 + 0.65 * tx_, 0.45, 1.3)[..., None], 0, 255).astype(np.float32)
            am_ = mm_[..., 3] / 255.0
            es_ = q["larg"] * H / 100.0 / 27.0; t_ = np.deg2rad(q["ang"])
            A_ = np.array([[np.cos(t_), -np.sin(t_)], [np.sin(t_), np.cos(t_)]]) * es_ @ np.diag([float(q.get("vira", 1)), 1.0])
            pw_ = np.array([q["pulso"][0] * W / 100.0, q["pulso"][1] * H / 100.0])
            M_ = np.hstack([A_, (pw_ - A_ @ np.array([26.0, 0.0]))[:, None]])
            f_ = 4   # reduz com calma: borda lisa
            Mg_ = M_ * f_
            pm_ = cv2.resize(cv2.warpAffine(np.dstack([rgb_ * am_[..., None], am_ * 255]), Mg_, (W * f_, H * f_), flags=cv2.INTER_LINEAR), (W, H), interpolation=cv2.INTER_AREA)
            ma_ = pm_[..., 3] / 255.0
            tot_ = alpha + ma_ * (1 - alpha)
            layer[..., :3] = np.clip((layer[..., :3] * alpha[..., None] + pm_[..., :3] * (1 - alpha[..., None])) / np.maximum(tot_, 1e-3)[..., None], 0, 255).astype(np.uint8)
            alpha = tot_; mk = mk | (ma_ > 0.5)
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
            if o.get("crop4"):
                # lado múltiplo de 4: a compressão de vídeo repetia a última linha (pontinho embaixo do chinelo)
                cy0 = max(0, cy0 - (-(cy1 - cy0)) % 4); cx0 = max(0, cx0 - (-(cx1 - cx0)) % 4)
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


# KELVIN, arte nova (27/12/2026, do Sanka: três vistas; entra a de frente): braços soltos, punhos fechados e tênis.
# Sem coqueteleira na mão, nada das peças antigas serve: o esqueleto é todo novo. Frente = lado direito da imagem.
OVERRIDE["kelvin"] = {
    "neck": 0.143, "shoulder": 0.19, "hip": 0.47,
    "joints": {"fsh": (0.765, 0.205), "fel": (0.845, 0.345), "fhand": (0.90, 0.51),
               "bsh": (0.225, 0.205), "bel": (0.125, 0.345), "bhand": (0.095, 0.51),
               "fhip": (0.625, 0.49), "fknee": (0.735, 0.665), "fankle": (0.825, 0.885),
               "bhip": (0.365, 0.49), "bknee": (0.26, 0.665), "bankle": (0.18, 0.885)},
    "arm_polys": {
        "fua": [(71.5, 14.6), (78, 16.6), (84, 20), (87.5, 25), (91, 28), (92, 33), (91.5, 36.4), (80, 36.4), (75.5, 32), (73.6, 29.4), (73.8, 26), (72.8, 21.5)],
        "ffa": [(79.5, 34.4), (92, 34.4), (97, 40), (99.5, 47), (100, 54.8), (82, 54.8), (82, 49), (86, 46), (82.6, 40)],
        "bua": [(28.5, 14.6), (22, 16.6), (16, 20), (12.5, 25), (9, 28), (8, 33), (8.5, 36.4), (20, 36.4), (24.5, 32), (26.4, 29.4), (26.2, 26), (27.2, 21.5)],
        "bfa": [(20.5, 34.4), (8, 34.4), (3, 40), (0.5, 47), (0, 54.8), (18, 54.8), (18, 49), (14, 46), (17.4, 40)]},
    "ombro_cap": 0.05, "sem_sec": True, "corpo_fixo": True, "attach_fixo": True,
    # cada perna do short vai inteira com a coxa; a cintura fica no quadril
    "attach_poly": {"fth": [{"poly": [(55, 49.5), (73, 47), (90, 66), (52, 66), (51, 56)]}],
                    "bth": [{"poly": [(45, 49.5), (27, 47), (10, 66), (48, 66), (49, 56)]}]},
    # virilha por baixo das coxas: não abre fresta no chute
    "preencher": [{"poly": [(26, 47), (74, 47), (72, 54), (60, 59), (50, 60.5), (40, 59), (28, 54)], "desenho": True, "escuro": 90}]}


def kelvin_ombro():
    """Ombro escondido do corpo do Kelvin: tira o brilho da beira da manga, que aparecia como um risco claro quando o
    braço levanta. O brilho da manga de verdade está na peça do braço e não muda."""
    p = os.path.join(OUT, "kelvin_Lbody.png"); c = next(l["crop"] for l in json.load(open(os.path.join(OUT, "kelvin.json")))["layers"] if l["name"] == "body")
    a = np.array(Image.open(p).convert("RGBA")); H, W = a.shape[:2]
    x = c[0] + (np.arange(W) + .5) / W * (c[2] - c[0]); y = c[1] + (np.arange(H) + .5) / H * (c[3] - c[1])
    X, Y = np.meshgrid(x, y); rgb = a[..., :3].astype(np.float32); lum = rgb.max(2)
    lado = np.clip((np.abs(X - .495) - .215) / .03, 0, 1) * ((Y > .13) & (Y < .33))
    k = lado * np.clip((lum - 38) / 12, 0, 1)
    a[..., :3] = np.clip(rgb * (1 - k[..., None]) + np.array([30, 29, 34]) * k[..., None], 0, 255)
    Image.fromarray(a).save(p)


if __name__ == "__main__":
    fc = faces()
    ids = sys.argv[1:] or sorted(f[:-4] for f in os.listdir(SPR) if f.endswith(".png"))
    items = [(i,) + rig(i, fc.get(i, 1)) for i in ids]
    if "kelvin" in ids: kelvin_ombro()
    big = len(items) <= 2
    debug_sheet(items, "/home/claude/shots/rigs.jpg", 520 if big else 190, 800 if big else 300)
    print(len(items), "rigs")
