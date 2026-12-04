// Gráficos simples em canvas (sem bibliotecas): forma de onda e espectro.
import { BANDAS } from '../master/dsp.js';
const COR = { ouro: '#F5C242', roxo: '#9F7AEA', mute: '#A39C8A', linha: '#2A2619', tinta: '#F6F1E4' };
function prep(cv, alt) { const d = Math.min(2, window.devicePixelRatio || 1), w = cv.clientWidth || 340; cv.width = Math.round(w * d); cv.height = Math.round(alt * d); cv.style.height = alt + 'px'; const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0); c.clearRect(0, 0, w, alt); return { c, w, h: alt }; }
export function onda(cv, picos, cor = COR.ouro, alt = 70) {
  const { c, w, h } = prep(cv, alt), n = picos.length; let m = 0; for (const v of picos) m = Math.max(m, v); const k = (h / 2 - 2) / Math.max(m, 0.05);
  c.strokeStyle = COR.linha; c.beginPath(); c.moveTo(0, h / 2); c.lineTo(w, h / 2); c.stroke(); c.fillStyle = cor;
  for (let i = 0; i < n; i++) { const x = (i / n) * w, a = Math.max(1, picos[i] * k); c.fillRect(x, h / 2 - a, Math.max(1, w / n - 0.5), a * 2); }
  c.fillStyle = COR.mute; c.font = '10px sans-serif'; c.fillText('pico ' + (20 * Math.log10(Math.max(m, 1e-6))).toFixed(1) + ' dB', 4, 11);
}
export function espectro(cv, curvas, alt = 150) { // curvas: [{db:[], cor, nome}]
  const { c, w, h } = prep(cv, alt), padE = 26, padB = 16, W = w - padE - 4, H = h - padB - 6; let mx = -200; for (const q of curvas) for (const v of q.db) mx = Math.max(mx, v); const topo = Math.ceil((mx + 3) / 10) * 10, base = topo - 60;
  c.font = '10px sans-serif'; c.fillStyle = COR.mute; c.strokeStyle = COR.linha;
  for (let d = base; d <= topo; d += 20) { const y = 6 + H * (1 - (d - base) / 60); c.beginPath(); c.moveTo(padE, y); c.lineTo(w - 4, y); c.stroke(); c.fillText(String(d), 0, y + 3); }
  const x = (i) => padE + (i / (BANDAS.length - 1)) * W; for (const [f, t] of [[100, '100'], [1000, '1k'], [10000, '10k']]) { const i = BANDAS.reduce((b, v, k) => (Math.abs(Math.log(v / f)) < Math.abs(Math.log(BANDAS[b] / f)) ? k : b), 0); c.fillText(t, x(i) - 6, h - 3); }
  for (const q of curvas) { c.strokeStyle = q.cor; c.lineWidth = 2; c.beginPath(); q.db.forEach((v, i) => { const y = 6 + H * (1 - (Math.max(base, Math.min(topo, v)) - base) / 60); i ? c.lineTo(x(i), y) : c.moveTo(x(i), y); }); c.stroke(); }
  c.lineWidth = 1;
}
export { COR };
