import { criarProcessador } from './dsp.js';
const P = criarProcessador();
self.onmessage = (e) => {
  const d = e.data;
  try {
    if (d.tipo === 'ref') { P.definirRef(d.canais, d.sr); self.postMessage({ tipo: 'ref-ok' }); }
    else { const r = P.faixa(d.canais, d.sr, d.op, (t, v) => self.postMessage({ tipo: 'prog', t, v })); self.postMessage({ tipo: 'fim', r }, r.canais.map((c) => c.buffer)); }
  } catch (x) { self.postMessage({ tipo: 'erro', m: String((x && x.message) || x) }); }
};
