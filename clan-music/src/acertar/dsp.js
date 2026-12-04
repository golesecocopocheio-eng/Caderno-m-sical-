// Acertar faixas: tirar chiado, igualar volume (compensador), igualar andamento e alinhar no tempo.
// Tudo em JavaScript puro, sem internet. As faixas originais nunca são alteradas.
const PI2 = Math.PI * 2;

// ---------- FFT (radix 2)
export function fft(re, im) {
  const n = re.length;
  for (let i = 1, j = 0; i < n; i++) { let b = n >> 1; for (; j & b; b >>= 1) j ^= b; j ^= b; if (i < j) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; } }
  for (let len = 2; len <= n; len <<= 1) {
    const a = -PI2 / len, wr = Math.cos(a), wi = Math.sin(a);
    for (let i = 0; i < n; i += len) { let cr = 1, ci = 0; for (let k = 0; k < len / 2; k++) { const u = i + k, v = u + len / 2, xr = re[v] * cr - im[v] * ci, xi = re[v] * ci + im[v] * cr; re[v] = re[u] - xr; im[v] = im[u] - xi; re[u] += xr; im[u] += xi; const t = cr * wr - ci * wi; ci = cr * wi + ci * wr; cr = t; } }
  }
}
const hann = (n) => { const w = new Float32Array(n); for (let i = 0; i < n; i++) w[i] = 0.5 - 0.5 * Math.cos(PI2 * i / n); return w; };
export const mono = (canais) => { if (canais.length < 2) return canais[0]; const m = new Float32Array(canais[0].length); for (let i = 0; i < m.length; i++) m[i] = 0.5 * (canais[0][i] + canais[1][i]); return m; };
const db = (v) => 20 * Math.log10(Math.max(v, 1e-9));

// ---------- 1. Tirar chiado (corte espectral). forca de 0 a 1
export function tirarChiado(x, sr, forca = 0.5) {
  const N = sr >= 32000 ? 2048 : 1024, H = N / 4, n = x.length, w = hann(N), nf = Math.max(0, Math.floor((n - N) / H) + 1);
  if (nf < 8) return { y: x.slice(), aviso: 'Áudio curto demais para tirar o chiado.', ganho: 0 };
  const en = new Float64Array(nf); for (let f = 0; f < nf; f++) { let s = 0; for (let i = 0; i < N; i += 4) s += x[f * H + i] * x[f * H + i]; en[f] = s; }
  const ord = Array.from(en.keys()).sort((a, b) => en[a] - en[b]), q = Math.max(4, Math.floor(nf * 0.1)), calmos = ord.slice(0, q);
  const nb = N / 2 + 1, ruido = new Float64Array(nb), re = new Float64Array(N), im = new Float64Array(N);
  for (const f of calmos) { for (let i = 0; i < N; i++) { re[i] = x[f * H + i] * w[i]; im[i] = 0; } fft(re, im); for (let k = 0; k < nb; k++) ruido[k] += Math.hypot(re[k], im[k]) / q; }
  const med = en[ord[Math.floor(nf / 2)]], sepa = db(Math.sqrt(med / Math.max(en[ord[Math.floor(q / 2)]], 1e-20)));
  let aviso = ''; let fx = forca; if (sepa < 6) { fx = Math.min(forca, 0.35); aviso = 'Não achei um trecho só com chiado (a música não para), então reduzi pouco para não estragar o som.'; }
  const a = 1 + 2.2 * fx, piso = 0.04 + 0.3 * (1 - fx), y = new Float32Array(n), ant = new Float32Array(nb).fill(1), g = new Float32Array(nb), gs = new Float32Array(nb);
  for (let f = 0; f < nf; f++) {
    const o = f * H; for (let i = 0; i < N; i++) { re[i] = x[o + i] * w[i]; im[i] = 0; } fft(re, im);
    for (let k = 0; k < nb; k++) { const m = Math.hypot(re[k], im[k]) + 1e-12; g[k] = Math.max(piso, (m - a * ruido[k]) / m); }
    for (let k = 0; k < nb; k++) { const s = (g[Math.max(0, k - 1)] + g[k] + g[Math.min(nb - 1, k + 1)]) / 3; gs[k] = Math.max(s, ant[k] * 0.75); ant[k] = gs[k]; }
    for (let k = 0; k < nb; k++) { re[k] *= gs[k]; im[k] *= gs[k]; if (k > 0 && k < N / 2) { re[N - k] = re[k]; im[N - k] = -im[k]; } }
    for (let k = 0; k < N; k++) im[k] = -im[k]; fft(re, im);
    for (let i = 0; i < N; i++) y[o + i] += (re[i] / N) * w[i] / 1.5;
  }
  const t0 = nf * H; for (let i = t0; i < n; i++) y[i] = x[i] * Math.max(piso, 0.5); // sobra do final
  return { y, aviso, ganho: db(Math.sqrt(med)) - db(Math.sqrt(med) * piso) };
}

// ---------- 2. Compensador: deixa todas as faixas no mesmo nível
export function nivelDe(x, sr) {
  const B = Math.max(1, Math.round(sr * 0.05)), nb = Math.floor(x.length / B), v = new Float64Array(nb);
  for (let b = 0; b < nb; b++) { let s = 0; for (let i = 0; i < B; i++) s += x[b * B + i] * x[b * B + i]; v[b] = db(Math.sqrt(s / B)); }
  if (!nb) return { rms: -90, v, B };
  const o = Array.from(v).sort((p, q) => p - q), p90 = o[Math.floor(nb * 0.9)], lim = Math.max(-60, p90 - 25);
  let s = 0, c = 0; for (let b = 0; b < nb; b++) if (v[b] > lim) { s += Math.pow(10, v[b] / 10); c++; }
  return { rms: c ? 10 * Math.log10(s / c) : -90, v, B, lim };
}
export function compensar(canais, sr, { alvoDb = -20, forca = 0.6 } = {}) {
  const m = mono(canais), nv = nivelDe(m, sr); if (nv.rms < -75) return { canais, antes: nv.rms, depois: nv.rms, aviso: 'Faixa quase muda: não mexi no volume.' };
  const g0 = Math.pow(10, Math.max(-30, Math.min(36, alvoDb - nv.rms)) / 20), B = nv.B, nb = nv.v.length, alvoB = new Float32Array(nb);
  for (let b = 0; b < nb; b++) { const d = nv.v[b] > nv.lim ? Math.max(-6, Math.min(6, alvoDb - (nv.v[b] + db(g0)))) : 0; alvoB[b] = Math.pow(10, d * forca / 20); }
  const out = canais.map((c) => new Float32Array(c.length)), n = m.length, ka = 1 - Math.exp(-1 / (sr * 0.03)), kr = 1 - Math.exp(-1 / (sr * 0.35)); let g = 1;
  const lim = (v) => { const a = Math.abs(v); return a < 0.8 ? v : Math.sign(v) * (0.8 + 0.2 * Math.tanh((a - 0.8) / 0.2)); };
  for (let i = 0; i < n; i++) { const t = alvoB[Math.min(nb - 1, Math.floor(i / B))]; g += (t - g) * (t < g ? ka : kr); const gg = g * g0; for (let c = 0; c < canais.length; c++) out[c][i] = lim(canais[c][i] * gg); }
  return { canais: out, antes: nv.rms, depois: nivelDe(mono(out), sr).rms, aviso: '' };
}

// ---------- 3. Tempo: envelope de ataques, achar atraso e diferença de andamento
export function envelope(x, sr, hz) {
  const hop = Math.max(1, Math.round(sr / hz)), nb = Math.floor(x.length / hop), l = new Float32Array(nb);
  for (let b = 0; b < nb; b++) { let s = 0; for (let i = 0; i < hop; i++) s += Math.abs(x[b * hop + i]); l[b] = Math.log(1e-3 + s / hop); }
  const f = new Float32Array(nb); for (let b = 1; b < nb; b++) f[b] = Math.max(0, l[b] - l[b - 1]);
  const W = Math.max(3, Math.round(hz * 0.5)), p = new Float64Array(nb + 1); for (let b = 0; b < nb; b++) p[b + 1] = p[b] + f[b];
  for (let b = 0; b < nb; b++) { const a = Math.max(0, b - W), z = Math.min(nb, b + W); f[b] = Math.max(0, f[b] - (p[z] - p[a]) / (z - a)); }
  return { e: f, hz: sr / hop };
}
// Atraso L (em passos) que melhor casa ref[j] com w[j-L+base]. lo..hi = atrasos testados
function melhorAtraso(ref, M, w, base, lo, hi, pen = 0) {
  let er = 0; for (let j = 0; j < M; j++) er += ref[j] * ref[j]; er = Math.sqrt(er) + 1e-9;
  const pre = new Float64Array(w.length + 1); for (let i = 0; i < w.length; i++) pre[i + 1] = pre[i] + w[i] * w[i];
  let best = -1, bl = 0;
  for (let L = lo; L <= hi; L++) {
    const j0 = Math.max(0, L - base), j1 = Math.min(M, w.length + L - base); if (j1 - j0 < M * 0.3) continue;
    let c = 0; for (let j = j0; j < j1; j++) c += ref[j] * w[j - L + base];
    const ew = Math.sqrt(pre[j1 - L + base] - pre[j0 - L + base]) + 1e-9, s = (c / (er * ew)) * Math.sqrt((j1 - j0) / M) * (1 - pen * Math.abs(L) / Math.max(1, Math.abs(lo), Math.abs(hi)));
    if (s > best) { best = s; bl = L; }
  }
  return { L: bl, score: best };
}
const interp = (e, p) => { if (p < 0 || p >= e.length - 1) return 0; const i = Math.floor(p), f = p - i; return e[i] * (1 - f) + e[i + 1] * f; };
// acha quanto esticar (s) e quanto atrasar (segundos) para a faixa bater com a referência
export function acharAjuste(ref, env, { maxSeg = 8, andamento = true } = {}) {
  const hz = ref.hz, M = Math.min(ref.e.length, Math.round(60 * hz)), lag = Math.round(maxSeg * hz), r = ref.e.subarray(0, M);
  if (M < hz * 4 || env.e.length < hz * 4) return { ok: false, motivo: 'trecho curto demais' };
  const tenta = (s) => { const len = M + 2 * lag, w = new Float32Array(len); for (let k = 0; k < len; k++) w[k] = interp(env.e, (k - lag) / s); const m = melhorAtraso(r, M, w, lag, -lag, lag, 0.12); return { s, L: m.L, score: m.score, adj: m.score * (1 - 0.6 * Math.abs(s - 1)) }; };
  const um = tenta(1); let melhor = um;
  if (andamento) for (let s = 0.84; s <= 1.19; s += 0.004) { if (Math.abs(s - 1) < 0.003) continue; const t = tenta(s); if (t.adj > melhor.adj) melhor = t; }
  const usa = melhor !== um && melhor.score >= um.score * 1.15 && melhor.score > 0.12 && Math.abs(melhor.s - 1) > 0.006 ? melhor : um;
  return { ok: usa.score > 0.08, s: usa.s, atraso: usa.L / hz, score: usa.score, scoreUm: um.score };
}
export function refinarAtraso(ref, env, centroSeg, raioSeg = 0.06) {
  const hz = ref.hz, M = Math.min(ref.e.length, Math.round(60 * hz)), c = Math.round(centroSeg * hz), rr = Math.round(raioSeg * hz);
  const m = melhorAtraso(ref.e.subarray(0, M), M, env.e, 0, c - rr, c + rr); return { atraso: m.L / hz, score: m.score };
}

// ---------- 4. Esticar sem mudar o tom (WSOLA). s = duração nova / duração antiga
export function esticar(canais, s, sr, prog = () => {}) {
  const n = canais[0].length, W = (Math.round(0.046 * sr) >> 1) << 1, Hs = W / 2, Ha = Hs / s, tol = Math.round(0.012 * sr), D = 8;
  const m = mono(canais), pc = new Float64Array(n + 1); for (let i = 0; i < n; i++) pc[i + 1] = pc[i] + m[i];
  const lp = new Float32Array(n); for (let i = 0; i + D <= n; i++) lp[i] = (pc[i + D] - pc[i]) / D;
  const w = hann(W), nOut = Math.round(n * s), out = canais.map(() => new Float32Array(nOut + W));
  const corr = (a, b, passo, tam) => { let c = 0, e = 1e-9; for (let i = 0; i < tam; i += passo) { c += lp[a + i] * lp[b + i]; e += lp[a + i] * lp[a + i]; } return c / Math.sqrt(e); };
  let ant = 0, mm = 0;
  for (let t = 0; t * Hs < nOut; t++) {
    let ini; if (t === 0) ini = 0; else {
      const nom = Math.round(t * Ha), alvo = ant + Hs; if (alvo + W >= n) { ini = Math.min(n - W, Math.max(0, nom)); } else {
        let bi = Math.max(0, Math.min(n - W, nom)), bc = -1e18; const lo = Math.max(0, nom - tol), hi = Math.min(n - W, nom + tol);
        for (let d = lo; d <= hi; d += D) { const c = corr(d, alvo, D, W); if (c > bc) { bc = c; bi = d; } }
        const l2 = Math.max(0, bi - D), h2 = Math.min(n - W, bi + D); let b2 = bi, c2 = -1e18; for (let d = l2; d <= h2; d++) { const c = corr(d, alvo, 4, W); if (c > c2) { c2 = c; b2 = d; } } ini = b2;
      }
    }
    if (ini + W > n) break; const o = t * Hs; for (let c = 0; c < canais.length; c++) { const src = canais[c], dst = out[c]; for (let i = 0; i < W; i++) dst[o + i] += src[ini + i] * w[i]; }
    ant = ini; if (t % 200 === 0) prog(Math.min(1, (t * Hs) / nOut));
  }
  return out.map((c) => c.subarray(0, nOut));
}
// aplica um atraso (segundos): positivo = põe silêncio no começo, negativo = corta o começo
export function deslocar(canais, sr, seg) {
  const k = Math.round(seg * sr); if (!k) return canais;
  return canais.map((c) => { if (k > 0) { const o = new Float32Array(c.length + k); o.set(c, k); return o; } return c.slice(Math.min(c.length, -k)); });
}

// ---------- 5. Ajuste fino: corrige trechos em que a faixa foi ficando adiantada/atrasada (violão "um pouquinho fora")
export function corrigirDeriva(canais, sr, refF, { janSeg = 8, passoSeg = 4, maxMs = 150 } = {}) {
  const env = envelope(mono(canais), sr, refF.hz), hz = refF.hz, W = Math.round(janSeg * hz), P = Math.round(passoSeg * hz), lagMax = Math.round(maxMs / 1000 * hz), n = Math.min(env.e.length, refF.e.length);
  const cs = [], ls = [];
  for (let a = 0; a + W <= n; a += P) { const seg = refF.e.subarray(a, a + W), m = melhorAtraso(seg, W, env.e, a, -lagMax, lagMax); cs.push((a + W / 2) / hz); ls.push(m.score > 0.15 ? m.L / hz : null); }
  if (cs.length < 2) return { canais, max: 0, trechos: 0 };
  let ult = 0; for (let i = 0; i < ls.length; i++) { if (ls[i] == null) ls[i] = ult; else ult = ls[i]; }
  const md = ls.map((v, i) => { const t = [ls[Math.max(0, i - 1)], v, ls[Math.min(ls.length - 1, i + 1)]].sort((p, q) => p - q); return t[1]; });
  for (let i = 1; i < md.length; i++) { const lim = 0.03 * passoSeg; md[i] = Math.max(md[i - 1] - lim, Math.min(md[i - 1] + lim, md[i])); }
  const max = Math.max(...md.map(Math.abs)); if (max < 0.015) return { canais, max, trechos: 0 };
  const lagEm = (t) => { if (t <= cs[0]) return md[0]; if (t >= cs[cs.length - 1]) return md[md.length - 1]; let k = 0; while (cs[k + 1] < t) k++; const f = (t - cs[k]) / (cs[k + 1] - cs[k]); return md[k] * (1 - f) + md[k + 1] * f; };
  const out = canais.map((c) => { const y = new Float32Array(c.length); for (let i = 0; i < c.length; i++) { const p = i - lagEm(i / sr) * sr, k = Math.floor(p), f = p - k; y[i] = k >= 0 && k + 1 < c.length ? c[k] * (1 - f) + c[k + 1] * f : 0; } return y; });
  return { canais: out, max, trechos: md.filter((v) => Math.abs(v) > 0.015).length };
}

// ---------- tudo junto
export function criarProcessador() {
  let ref = null;
  return {
    definirRef(canais, sr) { const m = mono(canais), a = envelope(m, sr, 50); ref = { e: a.e, hz: a.hz, f: envelope(m, sr, 200) }; },
    // opcoes: { chiado: 0..1|0, nivel: bool, alvoDb, alinhar: bool, andamento: bool, ehRef: bool }
    faixa(canais, sr, op, prog = () => {}) {
      const rel = []; let cs = canais, aviso = [];
      if (op.chiado > 0) { prog('Tirando o chiado…', 0.05); const r = cs.map((c) => tirarChiado(c, sr, op.chiado)); cs = r.map((x) => x.y); if (r[0].aviso) aviso.push(r[0].aviso); rel.push('chiado reduzido'); }
      if (op.alinhar && ref && !op.ehRef) {
        prog('Procurando o tempo…', 0.3); const env = envelope(mono(cs), sr, 50), a = acharAjuste(ref, env, { andamento: !!op.andamento });
        if (!a.ok) aviso.push('Não achei batidas em comum com a referência: não mexi no tempo desta faixa.');
        else {
          if (a.score < 0.3) aviso.push('Alinhamento incerto (confiança ' + Math.round(a.score * 100) + '%): ritmos muito diferentes entre os instrumentos atrapalham. Confira no Estúdio e ajuste com os botões −0,1/+0,1 se precisar.');
          let s = a.s; if (op.andamento && Math.abs(s - 1) > 0.006) { prog('Igualando o andamento…', 0.4); cs = esticar(cs, s, sr, (v) => prog('Igualando o andamento…', 0.4 + v * 0.35)); rel.push('andamento ' + (s < 1 ? 'acelerado ' : 'desacelerado ') + (Math.abs(1 / s - 1) * 100).toFixed(1).replace('.', ',') + '%'); } else s = 1;
          prog('Alinhando…', 0.78); const f2 = envelope(mono(cs), sr, 200), rf = refinarAtraso(ref.f, f2, a.atraso, 0.08), seg = rf.score > 0.05 ? rf.atraso : a.atraso;
          cs = deslocar(cs, sr, seg);
          if (op.fino) { prog('Ajuste fino…', 0.82); const d = corrigirDeriva(cs, sr, ref.f); if (d.trechos) { cs = d.canais; rel.push('ajuste fino em ' + d.trechos + ' trecho(s), até ' + Math.round(d.max * 1000) + ' ms'); } else rel.push('ajuste fino: já estava firme'); }
          rel.push(Math.abs(seg) < 0.005 ? 'já estava no tempo' : seg > 0 ? 'atrasada ' + seg.toFixed(2).replace('.', ',') + ' s' : 'adiantada ' + (-seg).toFixed(2).replace('.', ',') + ' s');
        }
      }
      let antes = null, depois = null;
      if (op.nivel) { prog('Igualando o volume…', 0.88); const r = compensar(cs, sr, { alvoDb: op.alvoDb ?? -20, forca: 0.6 }); cs = r.canais; antes = r.antes; depois = r.depois; if (r.aviso) aviso.push(r.aviso); rel.push('volume ' + Math.round(antes) + ' → ' + Math.round(depois) + ' dB'); }
      prog('Pronto', 1); return { canais: cs, rel, aviso, antes, depois };
    },
  };
}
