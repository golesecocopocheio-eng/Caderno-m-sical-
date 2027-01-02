"""Sons dos pássaros que voam no fundo dos mundos realistas (pedido do Sanka, 26/12/2026: "som dos pássaros").
Tudo sintetizado aqui (sem gravação de terceiros). Rodar da pasta fudjango-fight: python3 tools/make_passaros.py
Gera assets/audio/passaro_a..c.wav (passarinhos) e gaivota_a..b.wav (gaivotas da praia)."""
import numpy as np, wave
SR = 44100
rng = np.random.default_rng(26)


def save(name, x, pico=0.8):
    x = x - np.mean(x)
    x = np.clip(x / (np.max(np.abs(x)) + 1e-9) * pico, -1, 1)
    with wave.open(f"assets/audio/{name}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def eco(x, tempo=0.35, forca=0.18):
    """ambiente de mata: rabo curto de eco (ruído que some), para o pássaro soar longe, no fundo"""
    n = int(tempo * SR); tt = np.arange(n) / SR
    ir = rng.normal(0, 1, n) * np.exp(-tt * 14)
    ir[0] = 0
    ir = ir / np.sqrt(np.sum(ir ** 2)) * forca
    m = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, m * 2) * np.fft.rfft(ir, m * 2), m * 2)[:m]
    out = np.zeros(m); out[:len(x)] = x
    return out + y


def silaba(dur, f0, f1, curva=1.0, harm=0.12, vib=0.0, vibf=0.0):
    """uma nota de passarinho: tom quase puro que desliza de f0 a f1"""
    n = int(dur * SR); tt = np.arange(n) / SR; u = tt / dur
    f = f0 + (f1 - f0) * u ** curva
    if vib:
        f = f + vib * np.sin(2 * np.pi * vibf * tt)
    ph = np.cumsum(f) / SR * 2 * np.pi
    env = np.sin(np.pi * np.clip(u, 0, 1)) ** 1.5
    return (np.sin(ph) + harm * np.sin(2 * ph)) * env


def junta(partes):
    """partes = [(início em s, som, volume)]"""
    fim = max(int(a * SR) + len(s) for a, s, _ in partes)
    x = np.zeros(fim + int(0.02 * SR))
    for a, s, v in partes:
        i = int(a * SR); x[i:i + len(s)] += s * v
    return x


# A: "piu-piu" (duas notas que descem) e uma terceira mais curta
a = junta([(0.00, silaba(0.09, 4800, 3000, 0.7), 1.0),
           (0.16, silaba(0.09, 4700, 2900, 0.7), 0.9),
           (0.30, silaba(0.05, 4200, 3600), 0.6)])
save("passaro_a", eco(a))

# B: trinado (notas rápidas repetidas, subindo um pouco no fim)
partes = []
for k in range(11):
    f = 3600 + k * 45
    partes.append((k * 0.055, silaba(0.035, f + 500, f - 300, 1.0, 0.08), 0.55 + 0.45 * np.sin(np.pi * (k + 1) / 12)))
save("passaro_b", eco(junta(partes)))

# C: canto de três notas (curta, curta, longa que sobe e desce), como um passarinho de quintal
c = junta([(0.00, silaba(0.07, 3000, 3300), 0.8),
           (0.12, silaba(0.07, 3300, 3600), 0.85),
           (0.25, silaba(0.28, 2600, 3900, 0.6, 0.1, 160, 28), 1.0)])
save("passaro_c", eco(c))


def grito_gaivota(dur, f_ini, f_pico, f_fim, aspereza=0.25):
    """gaivota: voz anasalada, muitos harmônicos, tom que sobe rápido e cai devagar"""
    n = int(dur * SR); tt = np.arange(n) / SR; u = tt / dur
    sobe = np.clip(u / 0.25, 0, 1)
    desce = np.clip((u - 0.25) / 0.75, 0, 1)
    f = np.where(u < 0.25, f_ini + (f_pico - f_ini) * sobe ** 0.6, f_pico + (f_fim - f_pico) * desce ** 1.3)
    f = f * (1 + 0.012 * np.sin(2 * np.pi * 31 * tt))
    ph = np.cumsum(f) / SR * 2 * np.pi
    x = np.zeros(n)
    for k in range(1, 14):
        fk = f * k
        peso = (1 / k ** 0.6) * (1.0 + 1.6 * np.exp(-((fk - 2600) / 1100) ** 2))   # "nariz" perto de 2,6 kHz
        x += np.where(fk < SR / 2 - 500, np.sin(ph * k) * peso, 0)
    x += rng.normal(0, 1, n) * aspereza * np.abs(np.sin(ph * 0.5))
    env = np.minimum(1, u / 0.06) * np.clip((1 - u) / 0.35, 0, 1) ** 1.2
    return x * env


# A: um grito longo "quiaaau"
save("gaivota_a", eco(junta([(0.0, grito_gaivota(0.55, 700, 1250, 820), 1.0)]), 0.5, 0.22))

# B: risada de gaivota (quatro gritos curtos que vão ficando mais baixos)
partes = []
for k in range(4):
    partes.append((k * 0.17, grito_gaivota(0.14, 800, 1150 - k * 40, 950 - k * 30, 0.3), 1.0 - k * 0.16))
save("gaivota_b", eco(junta(partes), 0.5, 0.22))
print("ok")
