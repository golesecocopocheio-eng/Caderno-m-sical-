// Efeitos por faixa (equalizador de 3 bandas, compressor, reverb e delay). Serve para ouvir ao vivo e para exportar.
const rev = new WeakMap();
function impulso(ac) { // reverb de sala pequena/média: ruído que decai
  if (rev.has(ac)) return rev.get(ac); const n = Math.floor(ac.sampleRate * 1.8), b = ac.createBuffer(2, n, ac.sampleRate);
  for (let c = 0; c < 2; c++) { const d = b.getChannelData(c); for (let i = 0; i < n; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / n, 2.6); }
  rev.set(ac, b); return b;
}
export const FX_PADRAO = { g: 0, m: 0, a: 0, comp: 0, rev: 0, del: 0 };
export const temFx = (fx) => !!fx && (fx.rev > 0 || fx.del > 0);
export function criarFx(ac, bpm = 100) {
  const ent = ac.createGain(), sai = ac.createGain(), lo = ac.createBiquadFilter(), md = ac.createBiquadFilter(), hi = ac.createBiquadFilter(), cp = ac.createDynamicsCompressor(), seco = ac.createGain();
  lo.type = 'lowshelf'; lo.frequency.value = 120; md.type = 'peaking'; md.frequency.value = 1200; md.Q.value = 0.8; hi.type = 'highshelf'; hi.frequency.value = 6000;
  ent.connect(lo); lo.connect(md); md.connect(hi); hi.connect(cp); cp.connect(seco); seco.connect(sai);
  const cv = ac.createConvolver(); cv.buffer = impulso(ac); const envR = ac.createGain(); cp.connect(envR); envR.connect(cv); cv.connect(sai);
  const dl = ac.createDelay(1.5), fb = ac.createGain(), envD = ac.createGain(); dl.delayTime.value = Math.max(0.12, Math.min(0.9, (60 / Math.max(40, bpm)) * 0.75)); fb.gain.value = 0.35; cp.connect(envD); envD.connect(dl); dl.connect(fb); fb.connect(dl); dl.connect(sai);
  const set = (fx = {}) => {
    lo.gain.value = fx.g || 0; md.gain.value = fx.m || 0; hi.gain.value = fx.a || 0;
    const c = fx.comp || 0; cp.threshold.value = c ? -14 - c * 8 : 0; cp.ratio.value = c ? 1.5 + c * 2.5 : 1; cp.knee.value = c ? 12 : 0; cp.attack.value = 0.02; cp.release.value = 0.25;
    envR.gain.value = (fx.rev || 0) * 0.7; envD.gain.value = (fx.del || 0) * 0.6;
  };
  set(); return { in: ent, out: sai, set };
}
