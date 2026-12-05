// Aba Editar: escolhe um trecho na onda e gera uma NOVA faixa (a original nunca é alterada).
import { $, esc, aviso } from './util.js';
import { listar, obter, adicionarFaixa, removerFaixa } from '../dados/banco.js';
import { carregar } from '../audio/mix.js';
import { contexto, paraWav, mmss } from '../audio/wav.js';

let E = null;
export function sair() { if (E && E.src) { try { E.src.stop(); } catch (e) {} } E = null; }

export async function telaEscolher() {
  const l = (await listar()).filter((p) => (p.faixas || []).length);
  return `<main class="tela"><h1>Editar</h1><p class="mute">Escolha uma música para cortar, copiar e ajustar trechos.</p>
  ${l.length ? `<div class="lista" style="margin-top:12px">${l.map((p) => `<button class="item" data-ed="${p.id}"><span class="t"><b>${esc(p.titulo)}</b><small>${p.faixas.length} faixa(s)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhuma música com faixas.</b></p><p>Grave uma ideia primeiro.</p></div>'}</main>`;
}
export function ligarEscolher(ctx) { document.querySelectorAll('[data-ed]').forEach((b) => (b.onclick = () => ctx.ir('/editar/' + b.dataset.ed))); }
export async function telaEditar(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p></div></main>';
  return `<main class="tela"><h1>${esc(p.titulo)}</h1><div id="ed"><p class="mute">Carregando as faixas…</p></div></main>`;
}

const copiaBuf = (buf, segs) => { // segs = [[t0,t1],...] em segundos, junta em ordem
  const sr = buf.sampleRate, n = segs.reduce((s, [a, z]) => s + Math.max(0, Math.round((z - a) * sr)), 0);
  const out = contexto().createBuffer(buf.numberOfChannels, Math.max(1, n), sr);
  for (let c = 0; c < buf.numberOfChannels; c++) { const d = buf.getChannelData(c), o = out.getChannelData(c); let k = 0; for (const [a, z] of segs) { const i0 = Math.round(a * sr), i1 = Math.min(d.length, Math.round(z * sr)); for (let i = i0; i < i1; i++) o[k++] = d[i]; } }
  return out;
};

export async function ligarEditar(ctx, p) {
  const el = $('#ed'); const fx = await carregar(p);
  if (!fx.length) { el.innerHTML = '<div class="vazio"><p><b>Nenhuma faixa para editar.</b></p></div>'; return; }
  E = { fx, sel: 0, a: 0, z: 0, zoom: 1, src: null };
  el.innerHTML = `<div class="linha" id="ed-f" style="gap:6px;flex-wrap:nowrap;overflow-x:auto">${fx.map((x, i) => `<button class="chip-b ${i === 0 ? 'on' : ''}" data-i="${i}">${esc(x.f.nome || 'Faixa')}</button>`).join('')}</div>
  <div class="edonda" id="ed-sc"><canvas id="ed-c" height="150"></canvas></div>
  <div class="linha" style="justify-content:space-between;margin:6px 0"><span class="mute peq" id="ed-i">Arraste na onda para escolher um trecho.</span></div>
  <label class="linha"><span class="mute peq" style="min-width:48px">Zoom</span><input id="ed-z" type="range" min="1" max="12" step="0.5" value="1"></label>
  <div class="linha" style="margin:10px 0"><button id="ed-ou" style="flex:1">▶ Ouvir trecho</button><button id="ed-pa" style="flex:1">■ Parar</button></div>
  <button class="perigo" id="ed-ap" style="width:100%">Apagar esta faixa</button>
  <h2>Fazer uma nova faixa</h2><p class="mute peq">A faixa original fica como está. O resultado entra como faixa nova.</p>
  <div class="edgrade"><button data-op="copiar">Copiar trecho</button><button data-op="remover">Remover trecho</button><button data-op="dividir">Dividir no início</button><button data-op="fadein">Fade de entrada</button><button data-op="fadeout">Fade de saída</button><button data-op="duplicar">Duplicar faixa</button><button data-op="normalizar">Normalizar volume</button><button data-op="inverter">Tocar ao contrário</button></div>`;
  const cv = $('#ed-c'), cur = () => E.fx[E.sel], dur = () => cur().buf.duration;
  const desenha = () => {
    const sc = $('#ed-sc'), d = Math.min(2, window.devicePixelRatio || 1), w = Math.round(sc.clientWidth * E.zoom), h = 150;
    cv.style.width = w + 'px'; cv.width = Math.round(w * d); cv.height = h * d; const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0);
    c.fillStyle = '#EEF1F8'; c.fillRect(0, 0, w, h);
    const x = cur().buf.getChannelData(0), n = Math.floor(w), per = Math.max(1, Math.floor(x.length / n));
    const a = Math.min(E.a, E.z), z = Math.max(E.a, E.z), xa = (a / dur()) * w, xz = (z / dur()) * w;
    if (z > a) { c.fillStyle = 'rgba(91,61,245,.16)'; c.fillRect(xa, 0, xz - xa, h); }
    for (let i = 0; i < n; i++) { let m = 0; for (let j = i * per; j < (i + 1) * per && j < x.length; j += Math.max(1, per >> 3)) m = Math.max(m, Math.abs(x[j])); const bh = Math.max(1, m * (h / 2 - 6) * 1.6); c.fillStyle = i >= xa && i <= xz && z > a ? '#5B3DF5' : '#9AA6C2'; c.fillRect(i, h / 2 - bh, 1, bh * 2); }
    if (z > a) { c.fillStyle = '#5B3DF5'; c.fillRect(xa, 0, 2, h); c.fillRect(xz - 2, 0, 2, h); }
    $('#ed-i').textContent = z > a ? `Trecho: ${mmss(a)} até ${mmss(z)} (${(z - a).toFixed(1).replace('.', ',')} s)` : 'Arraste na onda para escolher um trecho. Sem trecho, vale a faixa toda.';
  };
  const tdoX = (ev) => { const r = cv.getBoundingClientRect(); return Math.max(0, Math.min(1, (ev.clientX - r.left) / r.width)) * dur(); };
  let arrasta = false;
  cv.onpointerdown = (ev) => { arrasta = true; cv.setPointerCapture(ev.pointerId); E.a = E.z = tdoX(ev); desenha(); };
  cv.onpointermove = (ev) => { if (!arrasta) return; E.z = tdoX(ev); desenha(); };
  cv.onpointerup = () => { arrasta = false; if (E.a > E.z) [E.a, E.z] = [E.z, E.a]; if (E.z - E.a < 0.05) E.a = E.z = 0; desenha(); };
  $('#ed-z').oninput = (ev) => { E.zoom = +ev.target.value; desenha(); };
  document.querySelectorAll('#ed-f [data-i]').forEach((b) => (b.onclick = () => { E.sel = +b.dataset.i; E.a = E.z = 0; document.querySelectorAll('#ed-f [data-i]').forEach((o) => o.classList.toggle('on', o === b)); desenha(); }));
  const parar = () => { if (E.src) { try { E.src.stop(); } catch (e) {} E.src = null; } };
  $('#ed-pa').onclick = parar;
  $('#ed-ou').onclick = () => { parar(); const ac = contexto(); if (ac.state === 'suspended') ac.resume(); const s = ac.createBufferSource(); s.buffer = cur().buf; s.connect(ac.destination); const a = E.z > E.a ? E.a : 0; s.start(0, a, E.z > E.a ? E.z - E.a : undefined); E.src = s; };
  $('#ed-ap').onclick = async () => { const f = cur().f; if (!confirm('Apagar a faixa "' + (f.nome || 'Faixa') + '"? Isso não dá para desfazer.')) return; parar(); await removerFaixa(p.id, f.id); aviso('Faixa apagada.'); ctx.refazer(); };
  const faixaNova = async (buf, rotulo) => { const f = cur().f; await adicionarFaixa(p.id, paraWav(buf), { nome: (f.nome || 'Faixa') + ' — ' + rotulo, inst: f.inst, tipo: 'edicao', vol: f.vol ?? 1, off: f.off || 0 }); aviso('Faixa nova criada: ' + rotulo + '. A original ficou como estava.'); };
  const OPS = {
    copiar: (b, a, z) => (z > a ? [copiaBuf(b, [[a, z]]), 'trecho copiado'] : null),
    remover: (b, a, z) => (z > a ? [copiaBuf(b, [[0, a], [z, b.duration]]), 'sem o trecho'] : null),
    dividir: (b, a) => (a > 0.05 && a < b.duration - 0.05 ? [[copiaBuf(b, [[0, a]]), 'parte 1'], [copiaBuf(b, [[a, b.duration]]), 'parte 2']] : null),
    fadein: (b, a, z) => { const o = copiaBuf(b, [[0, b.duration]]), t0 = z > a ? a : 0, t1 = z > a ? z : Math.min(2, b.duration); for (let c = 0; c < o.numberOfChannels; c++) { const d = o.getChannelData(c), i0 = Math.round(t0 * o.sampleRate), i1 = Math.round(t1 * o.sampleRate); for (let i = 0; i < d.length; i++) d[i] *= i < i0 ? 0 : i < i1 ? (i - i0) / Math.max(1, i1 - i0) : 1; } return [o, 'fade de entrada']; },
    fadeout: (b, a, z) => { const o = copiaBuf(b, [[0, b.duration]]), t1 = z > a ? z : b.duration, t0 = z > a ? a : Math.max(0, b.duration - 2); for (let c = 0; c < o.numberOfChannels; c++) { const d = o.getChannelData(c), i0 = Math.round(t0 * o.sampleRate), i1 = Math.round(t1 * o.sampleRate); for (let i = 0; i < d.length; i++) d[i] *= i < i0 ? 1 : i < i1 ? 1 - (i - i0) / Math.max(1, i1 - i0) : 0; } return [o, 'fade de saída']; },
    duplicar: (b) => [copiaBuf(b, [[0, b.duration]]), 'cópia'],
    normalizar: (b) => { const o = copiaBuf(b, [[0, b.duration]]); let m = 0; for (let c = 0; c < o.numberOfChannels; c++) for (const v of o.getChannelData(c)) m = Math.max(m, Math.abs(v)); const g = m > 0.001 ? 0.95 / m : 1; for (let c = 0; c < o.numberOfChannels; c++) { const d = o.getChannelData(c); for (let i = 0; i < d.length; i++) d[i] *= g; } return [o, 'volume normalizado']; },
    inverter: (b) => { const o = copiaBuf(b, [[0, b.duration]]); for (let c = 0; c < o.numberOfChannels; c++) o.getChannelData(c).reverse(); return [o, 'ao contrário']; },
  };
  document.querySelectorAll('[data-op]').forEach((b) => (b.onclick = async () => {
    const a = Math.min(E.a, E.z), z = Math.max(E.a, E.z), r = OPS[b.dataset.op](cur().buf, a, z);
    if (!r) { aviso(b.dataset.op === 'dividir' ? 'Toque na onda no ponto onde quer dividir.' : 'Arraste na onda para escolher um trecho primeiro.'); return; }
    if (b.disabled) return; b.disabled = true; try { for (const [buf, rot] of Array.isArray(r[0]) ? r : [r]) await faixaNova(buf, rot); } catch (e) { aviso('Não consegui criar a faixa. Tente de novo.'); } b.disabled = false;
  }));
  desenha(); addEventListener('resize', desenha);
}
