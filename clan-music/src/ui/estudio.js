import { $, esc, aviso, debounce } from './util.js';
import { listar, obter, salvar, removerFaixa } from '../dados/banco.js';
import { contexto, mmss } from '../audio/wav.js';
import { carregar, montar, atualizar, duracao, exportar, nivelDe } from '../audio/mix.js';
import { entregar } from '../dados/entregar.js';
import { paraMp3 } from '../audio/mp3.js';
import { picosOnda } from '../master/dsp.js';
import { FX_PADRAO } from '../audio/efeitos.js';

let E = null; // estado do estúdio aberto
export function sair() { if (E) { parar(); E = null; } }
function parar() { document.querySelectorAll('.vu b,.vu2 b,.vuh b').forEach((el) => { el.style.transform = el.parentNode.classList.contains('vuh') ? 'scaleX(0)' : 'scaleY(0)'; }); if (!E) return; if (E.m) { E.m.fim(); E.m = null; } cancelAnimationFrame(E.raf); E.tocando = false; const b = $('#pl'); if (b) b.textContent = '▶ Tocar'; }

export async function telaEscolher() {
  const l = (await listar()).filter((p) => (p.faixas || []).length);
  return `<main class="tela"><h1>Estúdio</h1><p class="mute">Ouça todas as faixas juntas, ajuste volume e posição de cada uma e feche a mixagem.</p>
  ${l.length ? `<div class="lista" style="margin-top:12px">${l.map((p) => `<button class="item" data-es="${p.id}"><span class="t"><b>${esc(p.titulo)}</b><small>${p.faixas.length} faixa(s)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhum projeto com faixas.</b></p><p>Grave uma ideia ou importe um áudio primeiro.</p></div>'}</main>`;
}
const CORES = { voz: '#FF6B6B', cantarolar: '#FF6B6B', violao: '#FFB84D', guitarra: '#4DC3FF', instrumento: '#4DC3FF', baixo: '#7BE35A', teclado: '#C58CFF', bateria: '#FF7AC6', percussao: '#FF7AC6' };
const corFaixa = (f) => CORES[f.inst] || CORES[String(f.nome || f.name || '').split(/[ (]/)[0].toLowerCase()] || '#5B6578';
export async function telaEstudio(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p><button id="voltar">Voltar</button></div></main>';
  return `<main class="tela"><button id="voltar" style="min-height:44px">← ${esc(p.titulo)}</button><h1>Estúdio</h1><div id="est"><p class="mute">Carregando as faixas…</p></div></main>`;
}
export function ligarEscolher(ctx) { document.querySelectorAll('[data-es]').forEach((b) => (b.onclick = () => ctx.ir('/estudio/' + b.dataset.es + (ctx.q && ctx.q.foco ? '?foco=' + ctx.q.foco : '')))); }

const fmtOff = (ms) => (ms >= 0 ? '+' : '−') + (Math.abs(ms) / 1000).toFixed(1).replace('.', ',') + ' s';
export async function ligarEstudio(ctx, p) {
  sair(); $('#voltar').onclick = () => ctx.ir('/projeto/' + p.id);
  const fx = await carregar(p); const box = $('#est');
  if (!fx.length) { box.innerHTML = '<div class="vazio"><p><b>Este projeto não tem áudio para tocar.</b></p><button class="ouro" id="gr">Gravar uma faixa</button></div>'; $('#gr').onclick = () => ctx.ir('/gravar/' + p.id); return; }
  E = { p, fx, mestre: 1, pos: 0, tocando: false, m: null, t0: 0, raf: 0 };
  const grava = debounce(async () => { const q = await obter(p.id); if (!q) return; q.faixas = q.faixas.map((f) => { const x = E && E.fx.find((y) => y.f.id === f.id); return x ? { ...f, vol: x.f.vol, pan: x.f.pan || 0, mute: !!x.f.mute, solo: !!x.f.solo, off: x.f.off || 0, fx: x.f.fx || undefined } : f; }); await salvar(q); }, 400);
  const total = () => Math.max(1, duracao(E.fx));
  box.innerHTML = `<div class="card"><div class="transp"><button id="pa" aria-label="Voltar ao início">⏮</button><button class="ouro" id="pl" style="min-width:104px">▶ Tocar</button><button id="stp" aria-label="Parar">⏹</button><button id="rcb" class="rec-mini" aria-label="Gravar uma nova faixa neste projeto">●</button><b id="tp" style="margin-left:auto">0:00 / ${mmss(total())}</b></div><div class="linha" style="margin-top:8px"><span class="chip ok">${E.p.bpm || 100} BPM</span><span class="chip">${esc(E.p.compasso || '4/4')}</span><span class="chip">${esc(E.p.tom || '')}${E.p.modo === 'm' ? 'm' : ''}</span></div><div class="vuh" aria-label="Nível geral"><b></b></div></div>
  <input type="range" id="sk" min="0" max="1000" value="0" aria-label="Posição" style="width:100%;margin:10px 0">
  <label class="linha"><span>Volume geral</span><input type="range" id="mv" min="0" max="150" value="100" aria-label="Volume geral"></label>
  <div id="lanes" aria-label="Linha do tempo das faixas"></div>
  <div class="linha" style="justify-content:space-between;margin-top:18px"><h2 style="margin:0">Faixas (${fx.length})</h2><div class="linha" style="gap:6px"><button id="al-ir" class="ouro" style="min-height:40px">Alinhar</button><button id="vis-l" aria-pressed="true" style="min-height:40px">Linha do tempo</button><button id="vis-m" aria-pressed="false" style="min-height:40px">Mesa</button></div></div><div class="lista" id="tr" style="margin-top:10px">${fx.map((x) => `<div class="item" style="flex-direction:column;align-items:stretch;gap:8px;border-left:5px solid ${corFaixa(x.f)};--cor:${corFaixa(x.f)}" data-f="${x.f.id}"><div style="display:flex;gap:8px;align-items:center"><span class="t"><b>${esc(x.f.name || x.f.nome || 'Faixa')}</b><small>${esc(x.f.inst || '')} · ${mmss(x.buf.duration)}</small></span><button data-m aria-pressed="${!!x.f.mute}" style="margin-left:auto;min-width:48px" aria-label="Silenciar">M</button><button data-s aria-pressed="${!!x.f.solo}" style="min-width:48px" aria-label="Solo">S</button><button data-del class="perigo" aria-label="Apagar faixa" style="min-width:44px;margin-left:4px">🗑</button></div>
    <div class="clipe"><canvas data-w></canvas><i class="ph"></i></div>
    <button data-fxb aria-expanded="false" style="min-height:44px">Efeitos${x.f.fx && (x.f.fx.g || x.f.fx.m || x.f.fx.a || x.f.fx.comp || x.f.fx.rev || x.f.fx.del) ? ' ●' : ''}</button>
    <div data-fxp hidden class="card" style="gap:6px"><canvas data-eq style="width:100%;height:110px;border-radius:8px;background:#F3F5FA"></canvas>${[['g', 'Graves', -12, 12, 0.5], ['m', 'Médios', -12, 12, 0.5], ['a', 'Agudos', -12, 12, 0.5], ['comp', 'Compressor', 0, 3, 1], ['rev', 'Reverb', 0, 1, 0.05], ['del', 'Delay (eco)', 0, 1, 0.05]].map(([k, n, mi, ma, st]) => `<label class="linha"><span>${n}</span><input type="range" data-fx="${k}" min="${mi}" max="${ma}" step="${st}" value="${(x.f.fx && x.f.fx[k]) || 0}" aria-label="${n}"></label>`).join('')}<button data-fxz style="min-height:40px">Zerar efeitos desta faixa</button></div>
    <label class="linha"><span>Volume</span><div class="faixav"><input type="range" data-v min="0" max="150" value="${Math.round((x.f.vol == null ? 1 : x.f.vol) * 100)}" aria-label="Volume da faixa"><i class="vu2"><b></b></i></div></label>
    <label class="linha"><span>Lado</span><input type="range" data-p min="-100" max="100" value="${Math.round((x.f.pan || 0) * 100)}" aria-label="Esquerda e direita"></label>
    <div style="display:flex;gap:8px;align-items:center"><span class="mute peq">Começa em</span><button data-o="-100" aria-label="Adiantar 0,1 segundo">−0,1</button><b data-ov style="min-width:70px;text-align:center">${fmtOff(x.f.off || 0)}</b><button data-o="100" aria-label="Atrasar 0,1 segundo">+0,1</button></div></div>`).join('')}</div>
  <h2>Fechar a mixagem</h2><label class="linha"><input type="checkbox" id="nm" checked style="width:24px;min-height:24px"> <span>Normalizar o volume final</span></label>
  <button class="ouro cta" id="ex" style="margin-top:10px">Exportar mixagem (WAV)</button>
  <div class="linha" style="margin-top:8px"><select id="kb" aria-label="Qualidade do MP3"><option value="128">MP3 128 kbps</option><option value="192" selected>MP3 192 kbps</option><option value="320">MP3 320 kbps</option></select><button id="ex3" style="flex:1">Exportar MP3</button></div><p class="mute peq" id="exm">O arquivo sai em WAV, sem perda de qualidade. As faixas originais não são alteradas.</p>`;
  // curva do equalizador (resposta real dos mesmos filtros usados no áudio)
  const curvaEq = (pf, fxv) => { const cv = pf.querySelector('canvas[data-eq]'); if (!cv || !cv.clientWidth) return; const ac = contexto(), N = 120, fr = new Float32Array(N), mag = new Float32Array(N), ph = new Float32Array(N); for (let i = 0; i < N; i++) fr[i] = 20 * Math.pow(1000, i / (N - 1));
    const total = new Float32Array(N).fill(1); const fs = [['lowshelf', 120, fxv.g || 0, 1], ['peaking', 1200, fxv.m || 0, 0.8], ['highshelf', 6000, fxv.a || 0, 1]];
    for (const [tp, f, g, q] of fs) { const bq = ac.createBiquadFilter(); bq.type = tp; bq.frequency.value = f; bq.gain.value = g; bq.Q.value = q; bq.getFrequencyResponse(fr, mag, ph); for (let i = 0; i < N; i++) total[i] *= mag[i]; }
    const d = Math.min(2, window.devicePixelRatio || 1), w = cv.clientWidth, h = 110; cv.width = w * d; cv.height = h * d; const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0); c.clearRect(0, 0, w, h);
    c.strokeStyle = '#DDE3EE'; c.fillStyle = '#5B6578'; c.font = '10px sans-serif'; for (const db of [-12, -6, 0, 6, 12]) { const y = h / 2 - (db / 12) * (h / 2 - 8); c.beginPath(); c.moveTo(24, y); c.lineTo(w, y); c.stroke(); c.fillText(db + '', 2, y + 3); }
    for (const [f, n] of [[100, '100'], [1000, '1k'], [10000, '10k']]) { const x = 24 + (Math.log(f / 20) / Math.log(1000)) * (w - 28); c.beginPath(); c.moveTo(x, 4); c.lineTo(x, h - 12); c.stroke(); c.fillText(n, x - 8, h - 2); }
    c.strokeStyle = '#5B3DF5'; c.lineWidth = 2.5; c.beginPath(); for (let i = 0; i < N; i++) { const db = 20 * Math.log10(total[i]), x = 24 + (i / (N - 1)) * (w - 28), y = h / 2 - Math.max(-12, Math.min(12, db)) / 12 * (h / 2 - 8); i ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); };
  const desenharClipes = () => { const T = total(); document.querySelectorAll('[data-f]').forEach((it) => { const x = E.fx.find((y) => y.f.id === it.dataset.f), cv = it.querySelector('canvas[data-w]'); if (!x || !cv) return; const cor = corFaixa(x.f), d = Math.min(2, window.devicePixelRatio || 1), w = cv.clientWidth || 320, h = 64; cv.width = Math.round(w * d); cv.height = h * d; const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0); c.clearRect(0, 0, w, h); c.fillStyle = 'rgba(0,0,0,.05)'; c.fillRect(0, 0, w, h);
    const x0 = Math.max(0, ((x.f.off || 0) / 1000 / T) * w), wc = Math.max(4, (x.buf.duration / T) * w); c.fillStyle = cor; c.beginPath(); c.roundRect ? c.roundRect(x0, 3, Math.min(wc, w - x0), h - 6, 6) : c.rect(x0, 3, Math.min(wc, w - x0), h - 6); c.fill();
    const n = Math.max(8, Math.floor(Math.min(wc, w - x0))), pk = picosOnda([x.buf.getChannelData(0)], n); let m = 0.02; for (const v of pk) m = Math.max(m, v); c.fillStyle = 'rgba(5,12,18,.62)'; for (let i = 0; i < n; i++) { const a = Math.max(1, (pk[i] / m) * (h / 2 - 8)); c.fillRect(x0 + i, h / 2 - a, 1, a * 2); } }); };
  desenharClipes(); window.addEventListener('resize', desenharClipes);
  const modoVis = (m) => { $('#tr').classList.toggle('mesa', m); $('#lanes').hidden = m; if (!m) setTimeout(desenharLanes, 30); $('#vis-m').setAttribute('aria-pressed', String(m)); $('#vis-l').setAttribute('aria-pressed', String(!m)); if (!m) setTimeout(desenharClipes, 30); };
  $('#vis-m').onclick = () => modoVis(true); $('#vis-l').onclick = () => modoVis(false); if (ctx.q && ctx.q.mesa) modoVis(true); $('#al-ir').onclick = () => ctx.ir('/alinhar/' + p.id);
  document.querySelectorAll('#tr [data-del]').forEach((b) => (b.onclick = async () => { const it = b.closest('[data-f]'), x = E.fx.find((y) => y.f.id === it.dataset.f); if (!x || !confirm('Apagar a faixa "' + (x.f.nome || x.f.name || 'Faixa') + '"? As outras faixas ficam como estão. Isso não dá para desfazer.')) return; b.disabled = true; parar(); await removerFaixa(p.id, x.f.id); aviso('Faixa apagada.'); ctx.refazer(); }));
  if (ctx.q && ctx.q.foco === 'exportar') setTimeout(() => { const e = $('#ex'); if (e) e.scrollIntoView({ block: 'center' }); }, 60);
  const tempo = () => { if (!E) return 0; if (!E.tocando) return E.pos; return Math.min(total(), E.pos + (contexto().currentTime - E.t0)); };
  const seg = {}; const poe = (el, v, id) => { const q = Math.max(v, (seg[id] || 0) - 0.04); seg[id] = q; el.style.transform = el.parentNode.classList.contains('vuh') ? `scaleX(${q})` : `scaleY(${q})`; };
  const medidores = () => { const mm = E.m; E.fx.forEach((x) => { const n = mm && E.tocando ? mm.nos.get(x.f.id) : null, v = n ? nivelDe(n.an) : 0; document.querySelectorAll(`.lane[data-lane="${x.f.id}"] .vu b, #tr .item[data-f="${x.f.id}"] .vu2 b`).forEach((el, k) => poe(el, v, x.f.id + k)); }); const mv = mm && E.tocando ? nivelDe(mm.anM) : 0; document.querySelectorAll('.vuh b').forEach((el) => poe(el, mv, 'mestre')); };
  const pinta = () => { if (!E) return; const t = tempo(); $('#tp').textContent = mmss(t) + ' / ' + mmss(total()); $('#sk').value = Math.round(t / total() * 1000); document.querySelectorAll('.ph').forEach((e) => { e.style.left = (t / total() * 100) + '%'; }); medidores(); if (E.tocando) { if (t >= total()) { E.pos = 0; parar(); $('#tp').textContent = '0:00 / ' + mmss(total()); $('#sk').value = 0; return; } E.raf = requestAnimationFrame(pinta); } };
  const tocar = async (de) => { const ac = contexto(); if (ac.state === 'suspended') await ac.resume(); if (E.m) E.m.fim(); E.m = montar(ac, E.fx, E.mestre, de, E.p.bpm || 100); E.pos = de; E.t0 = E.m.t0; E.tocando = true; $('#pl').textContent = '⏸ Pausar'; cancelAnimationFrame(E.raf); pinta(); };
  $('#pl').onclick = async () => { if (E.tocando) { E.pos = tempo(); parar(); } else await tocar(E.pos >= total() ? 0 : E.pos); };
  $('#stp').onclick = () => { const t = E.tocando; if (t) parar(); E.pos = 0; $('#sk').value = 0; $('#tp').textContent = '0:00 / ' + mmss(total()); pinta(); };
  $('#rcb').onclick = () => { if (E.tocando) { E.pos = tempo(); parar(); } ctx.ir('/gravar/' + p.id); };
  $('#pa').onclick = async () => { const t = E.tocando; parar(); E.pos = 0; $('#sk').value = 0; $('#tp').textContent = '0:00 / ' + mmss(total()); if (t) await tocar(0); };
  $('#sk').oninput = async () => { const t = +$('#sk').value / 1000 * total(), tc = E.tocando; if (tc) parar(); E.pos = t; $('#tp').textContent = mmss(t) + ' / ' + mmss(total()); if (tc) await tocar(t); };
  // ---- linha do tempo: faixas empilhadas com clipes de onda coloridos, régua em compassos e uma só linha de reprodução
  const barSeg = () => { const [n, dn] = String(E.p.compasso || '4/4').split('/').map(Number); return ((n || 4) * 4 / (dn || 4)) * 60 / (E.p.bpm || 100); };
  const desenharLanes = () => {
    const T = total(), box = $('#lanes'); if (!box) return; const bs = barSeg(), w0 = box.clientWidth || 340;
    const rg = box.querySelector('.regua2'); if (rg) { const nb = Math.max(1, Math.floor(T / bs)), passo = Math.max(1, Math.ceil(nb / Math.max(2, Math.floor(w0 / 46)))); let h = ''; for (let b = 0; b <= nb; b += passo) h += `<span style="left:${(b * bs / T) * 100}%">${b + 1}</span>`; rg.innerHTML = h; }
    box.querySelectorAll('.lane').forEach((ln) => { const x = E.fx.find((y) => y.f.id === ln.dataset.lane), cv = ln.querySelector('canvas'); if (!x || !cv) return;
      const cor = corFaixa(x.f), d = Math.min(2, window.devicePixelRatio || 1), w = ln.clientWidth || w0, h = 76; cv.width = Math.round(w * d); cv.height = h * d; const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0); c.clearRect(0, 0, w, h);
      c.fillStyle = '#E9EDF6'; c.fillRect(0, 0, w, h);
      const x0 = Math.max(0, ((x.f.off || 0) / 1000 / T) * w), wc = Math.min(w - x0, Math.max(4, (x.buf.duration / T) * w)), g = c.createLinearGradient(0, 0, 0, h); g.addColorStop(0, cor); g.addColorStop(1, cor + 'AA'); c.fillStyle = g; c.fillRect(x0, 0, wc, h);
      const n = Math.max(8, Math.floor(wc)), pk = picosOnda([x.buf.getChannelData(0)], n); let m = 0.02; for (const v of pk) m = Math.max(m, v); c.fillStyle = 'rgba(5,12,18,.6)'; for (let i = 0; i < n; i++) { const a = Math.max(1, (pk[i] / m) * (h / 2 - 6)); c.fillRect(x0 + i, h / 2 - a, 1, a * 2); }
      c.strokeStyle = 'rgba(0,0,0,.10)'; c.lineWidth = 1; for (let t = 0; t < T; t += bs) { const xx = Math.round((t / T) * w) + .5; c.beginPath(); c.moveTo(xx, 0); c.lineTo(xx, h); c.stroke(); }
      ln.classList.toggle('mudo', !!x.f.mute); });
  };
  const montarLanes = () => { const box = $('#lanes'); box.innerHTML = '<div class="regua2"></div>' + E.fx.map((x) => `<div class="lane" data-lane="${esc(x.f.id)}" style="--cor:${corFaixa(x.f)}"><canvas></canvas><i class="vu"><b></b></i><span class="nm">${esc(String(x.f.name || x.f.nome || 'Faixa').replace(/\s*\(.*$/, ''))}</span></div>`).join('') + '<i class="ph"></i>'; desenharLanes(); };
  const escolher = (id) => { document.querySelectorAll('.lane').forEach((l) => l.classList.toggle('on', l.dataset.lane === id)); document.querySelectorAll('#tr .item[data-f]').forEach((it) => it.classList.toggle('sel', it.dataset.f === id)); };
  montarLanes(); escolher(E.fx[0].f.id);
  $('#lanes').onclick = async (ev) => { const ln = ev.target.closest('.lane'); if (!ln) return; escolher(ln.dataset.lane); const r = ln.getBoundingClientRect(), t = Math.max(0, Math.min(1, (ev.clientX - r.left) / r.width)) * total(), tc = E.tocando; if (tc) parar(); E.pos = t; $('#tp').textContent = mmss(t) + ' / ' + mmss(total()); pinta(); if (tc) await tocar(t); };
  $('#tr').addEventListener('click', () => setTimeout(desenharLanes, 0)); window.addEventListener('resize', desenharLanes);
  $('#mv').oninput = () => { E.mestre = +$('#mv').value / 100; if (E.m) E.m.mg.gain.value = E.mestre; };
  const refl = () => { if (E.m) atualizar(E.m, E.fx); };
  box.querySelectorAll('[data-f]').forEach((el) => {
    const x = E.fx.find((y) => y.f.id === el.dataset.f);
    el.querySelector('[data-v]').oninput = (e) => { x.f.vol = +e.target.value / 100; refl(); grava(); };
    el.querySelector('[data-p]').oninput = (e) => { x.f.pan = +e.target.value / 100; refl(); grava(); };
    const pf = el.querySelector('[data-fxp]'), bf = el.querySelector('[data-fxb]');
    bf.onclick = () => { pf.hidden = !pf.hidden; bf.setAttribute('aria-expanded', String(!pf.hidden)); if (!pf.hidden) curvaEq(pf, x.f.fx || {}); };
    pf.querySelectorAll('[data-fx]').forEach((r) => (r.oninput = () => { x.f.fx = { ...FX_PADRAO, ...(x.f.fx || {}), [r.dataset.fx]: +r.value }; curvaEq(pf, x.f.fx); refl(); grava(); }));
    pf.querySelector('[data-fxz]').onclick = () => { x.f.fx = undefined; pf.querySelectorAll('[data-fx]').forEach((r) => (r.value = 0)); curvaEq(pf, {}); refl(); grava(); };
    el.querySelector('[data-m]').onclick = (e) => { x.f.mute = !x.f.mute; e.currentTarget.setAttribute('aria-pressed', x.f.mute); refl(); grava(); };
    el.querySelector('[data-s]').onclick = (e) => { x.f.solo = !x.f.solo; e.currentTarget.setAttribute('aria-pressed', x.f.solo); refl(); grava(); };
    el.querySelectorAll('[data-o]').forEach((b) => (b.onclick = async () => { x.f.off = Math.max(0, (x.f.off || 0) + +b.dataset.o); el.querySelector('[data-ov]').textContent = fmtOff(x.f.off); grava(); const tc = E.tocando; if (tc) { const t = tempo(); parar(); await tocar(t); } $('#tp').textContent = mmss(tempo()) + ' / ' + mmss(total()); }));
  });
  $('#ex3').onclick = async () => {
    const b = $('#ex3'); b.disabled = true; b.textContent = 'Fechando a mixagem…'; grava.agora(); const tc = E.tocando; if (tc) { E.pos = tempo(); parar(); }
    try {
      if (!E.fx.some((x) => !x.f.mute && (!E.fx.some((y) => y.f.solo) || x.f.solo))) throw new Error('Todas as faixas estão silenciadas.');
      const r = await exportar(E.fx, E.mestre, $('#nm').checked, p.bpm || 100, true); b.textContent = 'Codificando MP3…';
      const blob = await paraMp3(r.buf, +$('#kb').value, (v) => { b.textContent = 'Codificando MP3… ' + Math.round(v * 100) + '%'; }), nome = (p.titulo || 'musica').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^\p{L}\p{N} _-]+/gu, '').trim().replace(/\s+/g, '-') + '-mix.mp3';
      const via = await entregar(blob, nome, p.titulo || 'Mixagem'); if (via === 'cancelado') aviso('Cancelado.'); else { $('#exm').textContent = `Pronto: ${nome} (${mmss(r.dur)}, ${(blob.size / 1048576).toFixed(1).replace('.', ',')} MB).`; aviso(via === 'baixar' ? 'MP3 baixado.' : 'MP3 pronto para compartilhar.'); }
    } catch (e) { aviso(e.message || 'Não consegui exportar o MP3.'); }
    b.disabled = false; b.textContent = 'Exportar MP3';
  };
  $('#ex').onclick = async () => {
    const b = $('#ex'); b.disabled = true; b.textContent = 'Fechando a mixagem…'; grava.agora(); const tc = E.tocando; if (tc) { E.pos = tempo(); parar(); }
    try {
      if (!E.fx.some((x) => !x.f.mute && (!E.fx.some((y) => y.f.solo) || x.f.solo))) throw new Error('Todas as faixas estão silenciadas.');
      const r = await exportar(E.fx, E.mestre, $('#nm').checked, p.bpm || 100), nome = (p.titulo || 'musica').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^\p{L}\p{N} _-]+/gu, '').trim().replace(/\s+/g, '-') + '-mix.wav';
      const via = await entregar(r.blob, nome, p.titulo || 'Mixagem'); if (via === 'cancelado') aviso('Cancelado.'); else { $('#exm').textContent = `Pronto: ${nome} (${mmss(r.dur)}, ${(r.blob.size / 1048576).toFixed(1).replace('.', ',')} MB).`; aviso(via === 'baixar' ? 'Mixagem baixada.' : 'Mixagem pronta para compartilhar.'); }
    } catch (e) { aviso(e.message || 'Não consegui exportar.'); }
    b.disabled = false; b.textContent = 'Exportar mixagem (WAV)';
  };
}
