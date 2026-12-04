// Motor de gravação nativo do Android (Oboe, WAV/PCM). Só existe dentro do APK; no navegador usa o gravador comum.
export const plugin = () => { const c = window.Capacitor; try { return c && c.isNativePlatform && c.isNativePlatform() && c.Plugins && c.Plugins.MotorAudio ? c.Plugins.MotorAudio : null; } catch (e) { return null; } };
export const temNativo = () => !!plugin();

async function lerArquivo(nome) {
  const c = window.Capacitor, P = plugin();
  const dir = await P.caminho({ arquivo: nome });
  try { const r = await fetch(c.convertFileSrc('file://' + dir.caminho)); if (r.ok) { const b = await r.blob(); if (b.size > 44) return new Blob([b], { type: 'audio/wav' }); } } catch (e) {}
  const F = c.Plugins.Filesystem; const r = await F.readFile({ path: 'gravacoes/' + nome, directory: 'DATA' });
  const bin = atob(r.data), u = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i); return new Blob([u], { type: 'audio/wav' });
}
export { lerArquivo };

export class GravadorNativo {
  constructor(cb) { this.cb = cb; this.estado = 'parado'; this.t = 0; this.info = null; this.ouv = []; }
  async iniciar() {
    const P = plugin(); this.P = P;
    this.ouv.push(await P.addListener('nivel', (n) => { this.t = n.seg; this.cb.nivel && this.cb.nivel({ pico: n.pico, rms: n.rms, seg: n.seg, estado: this.estado }); }));
    this.ouv.push(await P.addListener('interrompido', (o) => { this.estado = 'pausado'; this.cb.pausa && this.cb.pausa(o.motivo); }));
    this.ouv.push(await P.addListener('erro', (o) => { this.cb.erro && this.cb.erro(o.motivo); }));
    try { this.info = await P.iniciar({}); } catch (e) { this.limpar(); const x = new Error(e.message || 'x'); x.name = e.code === 'NotAllowedError' || /permiss/i.test(e.message || '') ? 'NotAllowedError' : 'NotReadableError'; throw x; }
    this.estado = 'gravando';
  }
  duracao() { return this.t; }
  pausar() { if (this.estado !== 'gravando') return; this.estado = 'pausado'; this.P.pausar(); }
  continuar() { if (this.estado !== 'pausado') return; this.estado = 'gravando'; this.P.continuar(); }
  async parar(op = {}) {
    this.estado = 'parado'; let r = null;
    try { r = await this.P.parar(); } catch (e) { r = null; }
    this.limpar(); if (!r) return { blob: new Blob([]), dur: this.t };
    this.arquivo = r.arquivo; this.resumo = r; // o arquivo só é apagado depois de salvo no banco do app
    if (op.ler === false) return { blob: new Blob([]), dur: r.duracao };
    return { blob: await lerArquivo(r.arquivo), dur: r.duracao };
  }
  limpar() { this.ouv.forEach((h) => { try { h.remove(); } catch (e) {} }); this.ouv = []; }
}

export const descartar = async (nome) => { const P = plugin(); if (P && nome) { try { await P.apagar({ arquivo: nome }); } catch (e) {} } };
export const sobras = async () => { const P = plugin(); if (!P) return []; try { return (await P.listar()).itens || []; } catch (e) { return []; } };
