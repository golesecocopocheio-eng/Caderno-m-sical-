"""Mede as gravações do teste _etapa3. Uso: python3 etapa3_mede.py PASTA PREFIXO [PREFIXO...]"""
import re, subprocess, sys
def L(f, ini, dur, rep=0):
    e = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', f'atrim={ini}:{ini+dur},asetpts=PTS-STARTPTS,'
        f'aloop=loop={rep}:size={int(48000*dur)},ebur128=peak=sample', '-f', 'null', '-'], capture_output=True, text=True).stderr
    i = re.findall(r'I:\s+(-?[\d.]+) LUFS', e); p = re.findall(r'Peak:\s+(-?[\d.]+|-inf) dBFS', e)
    return float(i[-1]), float(p[-1].replace('-inf', '-99'))
if __name__ == '__main__':
    M = "title menu fight china japao brasil eua canada alemanha capoeira".split()
    for pre in sys.argv[2:]:
        d = f'{sys.argv[1]}/a_{pre}_'
        m = [L(d + 'musicas.wav', 18 * k + .5, 17) for k in range(10)]
        v = [L(d + 'falas.wav', 5 * k, 5, 3) for k in range(108)]
        li = [x[0] for x in m]; lv = [x[0] for x in v]
        print(pre, 'musicas', dict(zip(M, li)), 'diferença %.1f' % (max(li) - min(li)))
        print(pre, 'falas média %.1f, min %.1f, max %.1f, pico %.1f | mudas %d | abaixo da média das músicas: %d de 108' % (
            sum(lv) / 108, min(lv), max(lv), max(x[1] for x in v), sum(x < -50 for x in lv), sum(x < sum(li) / 10 for x in lv)))
