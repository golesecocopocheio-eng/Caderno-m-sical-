#!/usr/bin/env python3
"""Mede as falas (assets/audio/voz) e gera scripts/ganhos_voz.gd: quanto subir ou baixar cada uma
para todas soarem no mesmo nível. Não altera nenhum áudio. Rode de novo quando trocar ou incluir vozes.
Precisa de ffmpeg. Uso: python3 tools/medir_vozes.py"""
import glob, os, re, subprocess
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ALVO = -16.0    # LUFS de cada fala
PICO = -0.8     # pico máximo depois do ajuste (não estoura)


def mede(f):
    # repete a fala: gravações curtas demais não têm medida confiável
    e = subprocess.run(['ffmpeg', '-hide_banner', '-stream_loop', '7', '-i', f, '-af', 'ebur128=peak=sample',
                        '-f', 'null', '-'], capture_output=True, text=True).stderr
    i = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', e)[-1]); p = float(re.findall(r'Peak:\s+(-?[\d.]+) dBFS', e)[-1])
    return os.path.basename(f)[:-4], i, p, round(min(ALVO - i, PICO - p), 1)


if __name__ == '__main__':
    fs = sorted(glob.glob('assets/audio/voz/*.ogg'))
    with ThreadPoolExecutor() as ex:
        r = list(ex.map(mede, fs))
    with open('scripts/ganhos_voz.gd', 'w') as o:
        o.write('class_name GanhosVoz\n## Gerado por tools/medir_vozes.py (não editar à mão): ajuste de volume de cada fala, em dB.\n\nconst DB := {\n')
        o.write(''.join('\t"%s": %.1f,\n' % (n, g) for n, _, _, g in r) + '}\n')
    d = [i + g for _, i, _, g in r]
    print(len(r), 'falas | antes %.1f a %.1f LUFS | depois %.1f a %.1f LUFS, média %.1f | ganho %.1f a %.1f dB' % (
        min(x[1] for x in r), max(x[1] for x in r), min(d), max(d), sum(d) / len(d), min(x[3] for x in r), max(x[3] for x in r)))
    print('abaixo de -19:', [(n, round(i + g, 1)) for n, i, _, g in r if i + g < -19][:40], sum(x < -19 for x in d))
