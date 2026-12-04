// Masterização: medir volume (aproximação de LUFS), limitar picos, espectro e presets. JavaScript puro.
import { fft, mono } from '../acertar/dsp.js';
const PI = Math.PI;
const db = (v) => 20 * Math.log10(Math.max(v, 1e-9));

// ---------- medidor de volume (K-weighting da norma BS.1770, com porta). Valores em LUFS aproximados.
function biq(b0, b1, b2, a1, a2) { return { b0, b1, b2, a1, a2 }; }
function kFiltros(sr) {
  const f0 = 1681.974450955533, G = 3.999843853973347, Q = 0.7071752369554196, K = Math.tan(PI * f0 / sr), Vh = Math.pow(10, G / 20), Vb = Math.pow(Vh, 0.4996667741545416), a0 = 1 + K / Q + K * K;
  const s1 = biq((Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0);
  const f1 = 38.13547087602444, Q1 = 0.5003270373238773, K1 = Math.tan(PI * f1 / sr), b0 = 1 / (1 + K1 / Q1 + K1 * K1);
  const s2 = biq(1, -2, 1, 2 * (K1 * K1 - 1) * b0, (1 - K1 / Q1 + K1 * K1) * b0);
  return [s1, s2];
}
function aplica(x, f) { const y = new Float32Array(x.length); let x1 = 0, x2 = 0, y1 = 0, y2 = 0; for (let i = 0; i < x.length; i++) { const v = f.b0 * x[i] + f.b1 * x1 + f.b2 * x2 - f.a1 * y1 - f.a2 * y2; x2 = x1; x1 = x[i]; y2 = y1; y1 = v; y[i] = v; } return y; }
export function loudness(canais, sr) {
  const w = canais.map((c) => { let y = c; for (const f of kFiltros(sr)) y = aplica(y, f); return y; });
  const B = Math.round(0.4 * sr), H = Math.round(0.1 * sr), n = w[0].length, blocos = [];
  for (let a = 0; a + B <= n; a += H) { let s = 0; for (const c of w) { let q = 0; for (let i = a; i < a + B; i++) q += c[i] * c[i]; s += q / B; } blocos.push(s); }
  if (!blocos.length) return { lufs: -70, curto: [] };
  const l = (s) => -0.691 + 10 * Math.log10(s + 1e-12), g1 = blocos.filter((s) => l(s) > -70); if (!g1.length) return { lufs: -70, curto: [] };
  const rel = l(g1.reduce((p, q) => p + q, 0) / g1.length) - 10, g2 = g1.filter((s) => l(s) > rel);
  const lufs = l(g2.reduce((p, q) => p + q, 0) / (g2.length || 1));
  // volume de curto prazo (3 s) para estimar a faixa dinâmica
  const S = Math.round(3 / 0.1), curto = []; for (let i = 0; i + S <= blocos.length; i += 5) { let s = 0; for (let k = i; k < i + S; k++) s += blocos[k]; curto.push(l(s / S)); }
  return { lufs, curto };
}
export function medidas(canais, sr) {
  let pico = 0; for (const c of canais) for (let i = 0; i < c.length; i++) { const v = Math.abs(c[i]); if (v > pico) pico = v; }
  const L = loudness(canais, sr), cu = L.curto.filter((v) => v > -60).sort((a, b) => a - b), faixa = cu.length > 4 ? cu[Math.floor(cu.length * 0.95)] - cu[Math.floor(cu.length * 0.1)] : 0;
  return { lufs: L.lufs, picoDb: db(pico), dinamica: faixa };
}
export function ganhar(canais, g) { return canais.map((c) => { const y = new Float32Array(c.length); for (let i = 0; i < c.length; i++) y[i] = c[i] * g; return y; }); }

// ---------- limitador de picos (olha à frente, sem estourar o teto)
export function limitar(canais, sr, tetoDb = -1, relMs = 120, olhaMs = 5) {
  const n = canais[0].length, teto = Math.pow(10, tetoDb / 20), L = Math.max(2, Math.round(olhaMs / 1000 * sr)), need = new Float32Array(n);
  for (let i = 0; i < n; i++) { let p = 0; for (const c of canais) { const v = Math.abs(c[i]); if (v > p) p = v; } need[i] = p > teto ? teto / p : 1; }
  // mínimo deslizante em [i, i+L]
  const gm = new Float32Array(n), dq = new Int32Array(n + L + 2); let h = 0, t = 0;
  for (let i = n - 1; i >= -L; i--) { if (i >= 0) { while (t > h && need[dq[t - 1]] >= need[i]) t--; dq[t++] = i; } while (t > h && dq[h] > i + L) h++; if (i >= 0) gm[i] = need[dq[h]]; }
  const kr = 1 - Math.exp(-1 / (relMs / 1000 * sr)), gr = new Float32Array(n); let g = 1;
  for (let i = 0; i < n; i++) { g = gm[i] < g ? gm[i] : g + (1 - g) * kr; gr[i] = g; }
  const pre = new Float64Array(n + 1); for (let i = 0; i < n; i++) pre[i + 1] = pre[i] + gr[i];
  return canais.map((c) => { const y = new Float32Array(n); for (let i = 0; i < n; i++) { const a = Math.max(0, i - L), m = (pre[i + 1] - pre[a]) / (i + 1 - a); y[i] = Math.max(-teto, Math.min(teto, c[i] * m)); } return y; });
}
// gate: silencia (até -50 dB) os trechos abaixo do limiar, com entrada e saída suaves
export function gate(canais, sr, limDb = -50, holdMs = 90, relMs = 160) {
  const n = canais[0].length, B = Math.max(1, Math.round(sr * 0.01)), nb = Math.floor(n / B), lim = Math.pow(10, limDb / 20), hold = Math.round(holdMs / 10), g = new Float32Array(nb); let seg = 0;
  for (let b = 0; b < nb; b++) { let s = 0; for (const c of canais) for (let i = b * B; i < (b + 1) * B; i++) s += c[i] * c[i]; const rms = Math.sqrt(s / (B * canais.length)); if (rms > lim) seg = hold; g[b] = seg > 0 ? 1 : 0.003; if (seg > 0 && rms <= lim) seg--; }
  const ka = 1 - Math.exp(-1 / (0.005 * sr)), kr = 1 - Math.exp(-1 / (relMs / 1000 * sr)); let ga = 1;
  return canais.map((c) => { const y = new Float32Array(n); ga = 1; for (let i = 0; i < n; i++) { const t = g[Math.min(nb - 1, Math.floor(i / B))]; ga += (t - ga) * (t > ga ? ka : kr); y[i] = c[i] * ga; } return y; });
}
export function fade(canais, sr, entra = 0, sai = 0) {
  return canais.map((c) => { const y = c.slice(), a = Math.round(entra * sr), z = Math.round(sai * sr), n = y.length; for (let i = 0; i < Math.min(a, n); i++) y[i] *= i / a; for (let i = 0; i < Math.min(z, n); i++) y[n - 1 - i] *= i / z; return y; });
}

// ---------- espectro médio em bandas de 1/3 de oitava (25 Hz a 16 kHz), em dB relativos
export const BANDAS = (() => { const f = []; for (let k = 0; k <= 29; k++) f.push(25 * Math.pow(2, k / 3)); return f.filter((x) => x <= 16000); })();
export function espectro(canais, sr) {
  const x = mono(canais), N = 4096, w = new Float32Array(N); for (let i = 0; i < N; i++) w[i] = 0.5 - 0.5 * Math.cos(2 * PI * i / N);
  const nf = Math.max(0, Math.floor((x.length - N) / N)), passo = Math.max(1, Math.floor(nf / 200)), re = new Float64Array(N), im = new Float64Array(N), acc = new Float64Array(N / 2); let cnt = 0;
  for (let f = 0; f < nf; f += passo) { for (let i = 0; i < N; i++) { re[i] = x[f * N + i] * w[i]; im[i] = 0; } fft(re, im); for (let k = 0; k < N / 2; k++) acc[k] += re[k] * re[k] + im[k] * im[k]; cnt++; }
  if (!cnt) return BANDAS.map(() => -90);
  return BANDAS.map((fc) => { const lo = fc / Math.pow(2, 1 / 6), hi = fc * Math.pow(2, 1 / 6); let s = 0, c = 0; for (let k = Math.max(1, Math.floor(lo * N / sr)); k <= Math.min(N / 2 - 1, Math.ceil(hi * N / sr)); k++) { s += acc[k]; c++; } return 10 * Math.log10((s / Math.max(1, c)) / cnt + 1e-14); });
}
export function picosOnda(canais, n) { const m = mono(canais), t = Math.max(1, Math.floor(m.length / n)), p = new Float32Array(n); for (let i = 0; i < n; i++) { let q = 0; const a = i * t; for (let k = 0; k < t && a + k < m.length; k += 2) { const v = Math.abs(m[a + k]); if (v > q) q = v; } p[i] = q; } return p; }

// ---------- presets
export const BANDAS_EQ = [{ id: 'g', nome: 'Graves', f: 100, tipo: 'lowshelf', q: 0.7 }, { id: 'm', nome: 'Médios-graves', f: 300, tipo: 'peaking', q: 1 }, { id: 'p', nome: 'Presença', f: 3000, tipo: 'peaking', q: 1 }, { id: 'a', nome: 'Agudos', f: 10000, tipo: 'highshelf', q: 0.7 }];
export const PRESETS = {
  equilibrada: { nome: 'Equilibrada (para ouvir e postar)', desc: 'Corta o grave que não se ouve, dá brilho e deixa forte sem estourar.', hpf: 30, eq: { g: 1, m: -1.5, p: 1.5, a: 2 }, comp: { thr: -18, ratio: 2.5, att: 0.02, rel: 0.25 }, alvo: -14, teto: -1, chiado: 0 },
  voz: { nome: 'Voz', desc: 'Tira o rumble, afasta o "abafado" e põe a voz na frente.', hpf: 80, eq: { g: -2, m: -2, p: 2.5, a: 1.5 }, comp: { thr: -22, ratio: 3, att: 0.012, rel: 0.2 }, alvo: -16, teto: -1, chiado: 0.35 },
  violao: { nome: 'Violão', desc: 'Tira o "caixote" do meio, abre os agudos.', hpf: 70, eq: { g: 0, m: -2.5, p: 1, a: 2.5 }, comp: { thr: -20, ratio: 2.5, att: 0.02, rel: 0.25 }, alvo: -16, teto: -1, chiado: 0.35 },
  reggae: { nome: 'Reggae roots (graves cheios)', desc: 'Graves fortes e redondos, médio limpo, compressão firme.', hpf: 25, eq: { g: 3.5, m: -2, p: 1, a: 1 }, comp: { thr: -16, ratio: 3, att: 0.03, rel: 0.3 }, alvo: -14, teto: -1, chiado: 0 },
  brilho: { nome: 'Brilho e clareza', desc: 'Abre a música: menos grave embolado, mais presença e ar.', hpf: 40, eq: { g: -1, m: -2, p: 2.5, a: 3.5 }, comp: { thr: -18, ratio: 2, att: 0.015, rel: 0.2 }, alvo: -14, teto: -1, chiado: 0 },
  suave: { nome: 'Só igualar o volume', desc: 'Sem equalizar nem comprimir: só deixa no volume alvo.', hpf: 0, eq: { g: 0, m: 0, p: 0, a: 0 }, comp: null, alvo: -16, teto: -1, chiado: 0 },
};
