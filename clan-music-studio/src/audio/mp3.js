// Exportar em MP3 com o codificador LAME (lamejs, LGPL) incluído no app: funciona sem internet.
let carregando = null;
function carregaLame() {
  if (window.lamejs && window.lamejs.Mp3Encoder) return Promise.resolve(window.lamejs);
  if (!carregando) carregando = new Promise((ok, erro) => { const s = document.createElement('script'); s.src = new URL('../../vendor/lame.min.js', import.meta.url).href; s.onload = () => (window.lamejs && window.lamejs.Mp3Encoder ? ok(window.lamejs) : erro(new Error('Codificador MP3 não carregou.'))); s.onerror = () => { carregando = null; erro(new Error('Não consegui carregar o codificador de MP3.')); }; document.head.appendChild(s); });
  return carregando;
}
const i16 = (f, a, z) => { const o = new Int16Array(z - a); for (let i = a; i < z; i++) { const v = Math.max(-1, Math.min(1, f[i])); o[i - a] = v < 0 ? v * 32768 : v * 32767; } return o; };
export async function paraMp3(buf, kbps = 192, prog = () => {}) {
  const L = await carregaLame(), nc = Math.min(2, buf.numberOfChannels), sr = buf.sampleRate, enc = new L.Mp3Encoder(nc, sr, kbps), l = buf.getChannelData(0), r = nc > 1 ? buf.getChannelData(1) : null, B = 1152 * 20, out = [];
  for (let i = 0; i < l.length; i += B) { const z = Math.min(l.length, i + B), b = nc > 1 ? enc.encodeBuffer(i16(l, i, z), i16(r, i, z)) : enc.encodeBuffer(i16(l, i, z)); if (b.length) out.push(new Uint8Array(b)); if ((i / B) % 8 === 0) { prog(i / l.length); await new Promise((q) => setTimeout(q, 0)); } }
  const f = enc.flush(); if (f.length) out.push(new Uint8Array(f)); prog(1);
  return new Blob(out, { type: 'audio/mpeg' });
}
