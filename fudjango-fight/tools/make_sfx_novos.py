"""Sons dos poderes novos: scratch de DJ (Milly) e congelamento (Garrafa Congelada).
Rodar da pasta fudjango-fight: python3 tools/make_sfx_novos.py"""
import numpy as np, wave
SR = 44100
rng = np.random.default_rng(5)


def save(name, x):
    x = np.clip(x / (np.max(np.abs(x)) + 1e-9) * 0.85, -1, 1)
    with wave.open(f"assets/audio/{name}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def lowpass(x, k):
    a = np.exp(-2 * np.pi * k / SR); y = np.zeros_like(x); s = 0.0
    for i, v in enumerate(x):
        s = a * s + (1 - a) * v; y[i] = s
    return y


# scratch: vai e volta do disco (ruído filtrado com tom que sobe e desce)
d = 0.55; n = int(d * SR); tt = np.arange(n) / SR
speed = np.sin(2 * np.pi * tt / d * 2.0)
ph = np.cumsum(220 + 900 * np.abs(speed)) / SR * 2 * np.pi
tone = np.sin(ph) * 0.5 + np.sign(np.sin(ph * 0.5)) * 0.2
nz = lowpass(rng.uniform(-1, 1, n), 2500) * (0.4 + 0.6 * np.abs(speed))
env = np.minimum(1, tt * 60) * np.exp(-tt * 1.5)
save("scratch", (tone * np.abs(speed) + nz) * env)

# congelar: cristais (sinos agudos) + chiado que esfria
d = 0.8; n = int(d * SR); tt = np.arange(n) / SR
x = np.zeros(n)
for k, f in enumerate([2600, 3300, 4100, 5200, 3900, 6100]):
    st = int(k * 0.07 * SR); m = n - st
    tk = np.arange(m) / SR
    x[st:] += np.sin(2 * np.pi * f * tk) * np.exp(-tk * 9) * 0.5
hiss = lowpass(rng.uniform(-1, 1, n), 6000) - lowpass(rng.uniform(-1, 1, n), 1500)
x += hiss * np.exp(-tt * 3) * 0.6
save("freeze", x)
print("ok")
