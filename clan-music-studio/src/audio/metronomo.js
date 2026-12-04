// Metrônomo e contagem. O clique é gerado no próprio aparelho, sem arquivos de áudio.
export const COMPASSOS = { '4/4': { n: 4, sub: 1, acentos: [0] }, '3/4': { n: 3, sub: 1, acentos: [0] }, '2/4': { n: 2, sub: 1, acentos: [0] }, '5/4': { n: 5, sub: 1, acentos: [0, 3] }, '6/8': { n: 6, sub: 3, acentos: [0, 3] }, '12/8': { n: 12, sub: 3, acentos: [0, 3, 6, 9] } };
// No 6/8 e 12/8 o andamento conta a semínima pontuada (3 colcheias), como na partitura.
export const passoSeg = (bpm, comp) => 60 / Math.max(30, bpm) / (COMPASSOS[comp] || COMPASSOS['4/4']).sub;
function clique(ac, t, forte, vol) { const o = ac.createOscillator(), g = ac.createGain(); o.frequency.value = forte ? 1600 : 1000; o.type = 'square'; g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(vol * (forte ? 0.5 : 0.3), t + 0.002); g.gain.exponentialRampToValueAtTime(0.0001, t + 0.04); o.connect(g); g.connect(ac.destination); o.start(t); o.stop(t + 0.05); }
// opcoes: { ac, bpm, comp, contagem: compassos antes (0 = só o metrônomo), vol, aoBatida(i, forte, contando), aoFimContagem() }
export function iniciarMetronomo(o) {
  const ac = o.ac, C = COMPASSOS[o.comp] || COMPASSOS['4/4'], vol = o.vol == null ? 1 : o.vol; let bpm = o.bpm, i = 0, prox = ac.currentTime + 0.08, vivo = true, fimAvisado = !(o.contagem > 0), timer = null, cancelado = false, paraLoop = false;
  const total = o.contagem > 0 ? o.contagem * C.n : 0;
  const tic = () => {
    while (vivo && !paraLoop && prox < ac.currentTime + 0.12) {
      const pos = i % C.n, forte = C.acentos.includes(pos), contando = i < total; if (contando || o.continuar !== false) clique(ac, prox, forte, vol);
      const delay = Math.max(0, (prox - ac.currentTime) * 1000), ii = i; setTimeout(() => { if (!cancelado && o.aoBatida) o.aoBatida(ii % C.n, forte, ii < total); }, delay);
      i++; prox += passoSeg(bpm, o.comp);
      if (!fimAvisado && i >= total) { fimAvisado = true; const parar = o.continuar === false; setTimeout(() => { if (!cancelado && o.aoFimContagem) o.aoFimContagem(); if (parar) vivo = false; }, Math.max(0, (prox - ac.currentTime) * 1000)); if (parar) paraLoop = true; }
    }
    if (vivo && !paraLoop) timer = setTimeout(tic, 25);
  };
  tic();
  return { parar() { vivo = false; cancelado = true; clearTimeout(timer); }, bpm(v) { bpm = v; } };
}
export function toque(historico, agora = performance.now()) { // tap tempo: devolve BPM médio dos últimos toques
  historico.push(agora); while (historico.length > 8) historico.shift(); if (historico.length && agora - historico[historico.length - 2] > 2500) { historico.splice(0, historico.length - 1); }
  if (historico.length < 3) return null; const d = []; for (let k = 1; k < historico.length; k++) d.push(historico[k] - historico[k - 1]); const m = d.reduce((a, b) => a + b, 0) / d.length; return Math.round(60000 / m);
}
