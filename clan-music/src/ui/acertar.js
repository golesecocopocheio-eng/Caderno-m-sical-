import { $, esc, aviso } from './util.js';
import { listar, obter, obterMidia, adicionarFaixa, removerFaixa } from '../dados/banco.js';
import { decodificar, paraWav, mmss } from '../audio/wav.js';
import { criarProcessador } from '../acertar/dsp.js';
import { criarExemploAcertar } from './comeco.js';

const MAXSEG = 480, DE_ORIGEM = ['gravacao', 'arquivo', 'corte'];
let ocupado = false;
const elegivel = (f) => DE_ORIGEM.includes(f.tipo) || !f.tipo;

// Um "motor" que roda fora da tela (Worker) e, se o aparelho não deixar, na própria página.
export function abrirMotor() {
  let w = null, dentro = criarProcessador(), pend = null;
  try { w = new Worker(new URL('../acertar/worker.js', import.meta.url), { type: 'module' }); w.onmessage = (e) => { const d = e.data; if (pend) { if (d.tipo === 'prog') pend.prog(d.t, d.v); else if (d.tipo === 'fim' || d.tipo === 'ref-ok') { const p = pend; pend = null; p.ok(d.r); } else { const p = pend; pend = null; p.erro(new Error(d.m)); } } }; w.onerror = () => { const p = pend; pend = null; w = null; if (p) p.erro(new Error('worker')); }; } catch (e) { w = null; }
  const chama = (msg, prog) => new Promise((ok, erro) => { pend = { ok, erro, prog }; w.postMessage(msg, msg.canais.map((c) => c.buffer)); });
  const tenta = async (msg, prog, local) => {
    if (w) { const copia = { ...msg, canais: msg.canais.map((c) => c.slice()) }; try { return await chama(copia, prog); } catch (e) { if (e.message !== 'worker') throw e; } }
    return local();
  };
  return {
    ref: (canais, sr) => tenta({ tipo: 'ref', canais, sr }, () => {}, () => dentro.definirRef(canais, sr)),
    faixa: (canais, sr, op, prog) => tenta({ tipo: 'faixa', canais, sr, op }, prog, () => dentro.faixa(canais, sr, op, prog)),
    fechar: () => { if (w) w.terminate(); },
  };
}
async function ler(f) {
  const m = await obterMidia(f.midiaId); if (!m || !m.blob) throw new Error('Áudio não encontrado.');
  const b = await decodificar(m.blob); if (b.duration > MAXSEG) throw new Error('Faixa com mais de ' + MAXSEG / 60 + ' minutos (limite do celular).');
  const canais = []; for (let c = 0; c < Math.min(2, b.numberOfChannels); c++) canais.push(b.getChannelData(c).slice());
  return { canais, sr: b.sampleRate };
}
function paraBuf(canais, sr) { const c = new OfflineAudioContext(canais.length, canais[0].length, sr), b = c.createBuffer(canais.length, canais[0].length, sr); canais.forEach((x, i) => b.getChannelData(i).set(x)); return b; }
async function guardar(p, f, r, sr, trocar) {
  if (trocar) { const q = await obter(p.id); for (const x of (q.faixas || []).filter((y) => y.tipo === 'acertada' && y.origem === f.id)) await removerFaixa(p.id, x.id); }
  const b = paraBuf(r.canais, sr); return adicionarFaixa(p.id, paraWav(b), { nome: (f.nome || 'Faixa') + ' (acertada)', inst: f.inst, tipo: 'acertada', dur: b.duration, origem: f.id, vol: 1 });
}

// ---------- escolher a música (e acertar todas de uma vez)
export async function telaEscolher() {
  const l = await listar(), com = l.filter((p) => (p.faixas || []).some(elegivel)), n = com.reduce((s, p) => s + p.faixas.filter(elegivel).length, 0);
  return `<main class="tela"><h1>Acertar faixas</h1><p class="mute">Tira o chiado, deixa todas no mesmo volume e põe as faixas no mesmo tempo. Cada resultado vira uma faixa nova; as suas gravações ficam como estão.</p>
  ${n ? `<div class="card" style="margin:12px 0"><b>Todas as músicas de uma vez</b><p class="mute peq">Passa em ${n} faixa(s) de ${com.length} música(s): tira o chiado e iguala o volume. O tempo você acerta dentro de cada música, porque precisa escolher a faixa de referência.</p><button class="ouro" id="tdo">Acertar todas as músicas</button><div id="tdr"></div></div>` : ''}
  ${com.length ? `<h2>Acertar dentro de uma música</h2><div class="lista">${com.map((p) => `<button class="item" data-ac="${p.id}"><span class="t"><b>${esc(p.titulo)}</b><small>${p.faixas.filter(elegivel).length} gravação(ões)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhuma gravação ainda.</b></p><p>Grave ou importe os áudios primeiro.</p><button class="ouro" id="irg">Gravar ou importar</button></div>'}
  <h2>Quer ver funcionando?</h2><p class="mute peq">Cria uma música com baixo, violão e teclado propositalmente desencontrados (volumes, chiado, tempo). Depois é só acertar.</p><button id="acex" style="width:100%">Criar música de exemplo para acertar</button></main>`;
}
export function ligarEscolher(ctx) {
  document.querySelectorAll('[data-ac]').forEach((b) => (b.onclick = () => ctx.ir('/acertar/' + b.dataset.ac)));
  const g = $('#irg'); if (g) g.onclick = () => ctx.ir('/gravar');
  const ex = $('#acex'); if (ex) ex.onclick = async () => { ex.disabled = true; ex.textContent = 'Montando o exemplo…'; try { const p = await criarExemploAcertar(); ctx.ir('/acertar/' + p.id); } catch (e) { aviso('Não consegui montar o exemplo.'); ex.disabled = false; ex.textContent = 'Tentar de novo'; } };
  const t = $('#tdo'); if (!t) return;
  t.onclick = async () => {
    if (ocupado) return; ocupado = true; t.disabled = true; const box = $('#tdr'); box.innerHTML = '<progress id="tp" max="1" value="0" style="width:100%;margin-top:8px"></progress><p class="mute peq" id="tt">Começando…</p><div id="tl"></div>';
    const m = abrirMotor(), log = []; let feitas = 0, puladas = 0, falhas = 0;
    try {
      const todos = (await listar()).filter((p) => (p.faixas || []).some(elegivel)), total = todos.reduce((s, p) => s + p.faixas.filter(elegivel).length, 0); let k = 0;
      for (const p0 of todos) for (const f of p0.faixas.filter(elegivel)) {
        const p = await obter(p0.id); k++;
        if ((p.faixas || []).some((x) => x.tipo === 'acertada' && x.origem === f.id)) { puladas++; continue; }
        $('#tt').textContent = `${k}/${total}: ${p.titulo} — ${f.nome || 'faixa'}`;
        try { const d = await ler(f); await m.ref(d.canais.map((c) => c.slice()), d.sr); const r = await m.faixa(d.canais, d.sr, { chiado: 0.6, nivel: true, alinhar: false }, (tt, v) => { $('#tp').value = (k - 1 + v) / total; }); await guardar(p, f, r, d.sr, false); feitas++; log.push(`<li>${esc(p.titulo)} — ${esc(f.nome || 'faixa')}: ${esc(r.rel.join(', '))}</li>`); }
        catch (e) { falhas++; log.push(`<li>${esc(p.titulo)} — ${esc(f.nome || 'faixa')}: não deu (${esc(e.message || 'erro')})</li>`); }
        $('#tp').value = k / total;
      }
    } finally { m.fechar(); ocupado = false; }
    $('#tt').textContent = `Pronto: ${feitas} faixa(s) acertada(s)${puladas ? `, ${puladas} já estavam acertadas` : ''}${falhas ? `, ${falhas} com problema` : ''}.`; $('#tl').innerHTML = `<ul class="peq" style="padding-left:18px">${log.join('')}</ul><p class="mute peq">Cada uma virou uma faixa nova "(acertada)" na própria música. Abra o Estúdio da música para ouvir.</p>`; t.disabled = false; aviso('Acertar todas: pronto.');
  };
}

// ---------- acertar as faixas de uma música
export async function telaAcertar(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p><button id="voltar">Voltar</button></div></main>';
  return `<main class="tela"><button id="voltar" style="min-height:44px">← ${esc(p.titulo)}</button><h1>Acertar faixas</h1><div id="ac"></div></main>`;
}
export async function ligarAcertar(ctx, p) {
  $('#voltar').onclick = () => ctx.ir('/projeto/' + p.id);
  const box = $('#ac'), fx = (p.faixas || []).filter(elegivel);
  if (!fx.length) { box.innerHTML = '<div class="vazio"><p><b>Esta música não tem gravações.</b></p><button class="ouro" id="gr">Gravar ou importar</button></div>'; $('#gr').onclick = () => ctx.ir('/gravar/' + p.id); return; }
  box.innerHTML = `<p class="mute">Marque as faixas que quer deixar certas (por exemplo, os 3 violões). Escolha uma como referência: as outras se ajustam a ela.</p>
  <div class="lista" id="fl">${fx.map((f, i) => `<label class="item" style="gap:10px;align-items:center"><input type="checkbox" data-f="${f.id}" checked style="width:24px;min-height:24px"><span class="t"><b>${esc(f.nome || 'Faixa')}</b><small>${esc(f.inst || '')}${f.dur ? ' · ' + mmss(f.dur) : ''}</small></span><span class="mute peq">Referência <input type="radio" name="rf" value="${f.id}" ${i === 0 ? 'checked' : ''} style="width:22px;min-height:22px"></span></label>`).join('')}</div>
  <h2>O que fazer</h2>
  <label class="linha"><input type="checkbox" id="o-c" checked style="width:24px;min-height:24px"> <span>Tirar o chiado</span></label>
  <label class="linha" id="fo"><span>Força</span><select id="o-cf"><option value="0.35">Leve</option><option value="0.6" selected>Média</option><option value="0.85">Forte</option></select></label>
  <label class="linha"><input type="checkbox" id="o-n" checked style="width:24px;min-height:24px"> <span>Igualar o volume (compensador)</span></label>
  <label class="linha"><input type="checkbox" id="o-t" checked style="width:24px;min-height:24px"> <span>Colocar no mesmo tempo (acertar o atraso)</span></label>
  <label class="linha"><input type="checkbox" id="o-a" checked style="width:24px;min-height:24px"> <span>Igualar o andamento (acelera ou desacelera sem mudar o tom)</span></label>
  <label class="linha"><input type="checkbox" id="o-f" checked style="width:24px;min-height:24px"> <span>Ajuste fino (corrige os trechos em que a faixa ficou um pouco fora do tempo)</span></label>
  <button class="ouro cta" id="go" style="margin-top:12px">Acertar as faixas</button>
  <div id="pr" hidden style="margin-top:10px"><progress id="pg" max="1" value="0" style="width:100%"></progress><p class="mute peq" id="pt">Preparando…</p></div>
  <p class="mute peq">Não é mágica: o tempo se acerta pelos ataques (as batidas do violão) e funciona melhor com ritmo marcado e andamento constante. Se a pessoa tocou sem seguir um tempo fixo, o app avisa e não força. Chiado em "Forte" pode deixar o som um pouco "aguado". Suas gravações originais não são alteradas. Pode levar alguns minutos.</p><div id="res"></div>`;
  $('#o-c').onchange = () => { $('#fo').hidden = !$('#o-c').checked; };
  $('#o-t').onchange = () => { const t = $('#o-t').checked; $('#o-a').disabled = !t; $('#o-f').disabled = !t; if (!t) { $('#o-a').checked = false; $('#o-f').checked = false; } };
  $('#go').onclick = async () => {
    if (ocupado) return; const sel = fx.filter((f) => $(`[data-f="${f.id}"]`).checked); if (!sel.length) return aviso('Marque pelo menos uma faixa.');
    const op = { chiado: $('#o-c').checked ? +$('#o-cf').value : 0, nivel: $('#o-n').checked, alinhar: $('#o-t').checked && sel.length > 1, andamento: $('#o-a').checked && $('#o-t').checked, fino: $('#o-f').checked && $('#o-t').checked };
    if (!op.chiado && !op.nivel && !op.alinhar) return aviso('Escolha o que fazer.');
    let rid = $('input[name=rf]:checked').value; if (!sel.some((f) => f.id === rid)) rid = sel[0].id;
    ocupado = true; $('#go').disabled = true; $('#pr').hidden = false; $('#res').innerHTML = ''; const pg = $('#pg'), pt = $('#pt'), m = abrirMotor(), linhas = [], avisos = [];
    try {
      const ordem = [sel.find((f) => f.id === rid), ...sel.filter((f) => f.id !== rid)];
      for (let k = 0; k < ordem.length; k++) {
        const f = ordem[k]; pt.textContent = `Lendo "${f.nome || 'faixa'}"…`; const d = await ler(f);
        if (op.alinhar && k === 0) await m.ref(d.canais.map((c) => c.slice()), d.sr);
        const r = await m.faixa(d.canais, d.sr, { ...op, ehRef: k === 0 }, (t, v) => { pt.textContent = `${f.nome || 'Faixa'}: ${t}`; pg.value = (k + v) / ordem.length; });
        const nova = await guardar(p, f, r, d.sr, true); linhas.push(`<li><b>${esc(f.nome || 'Faixa')}</b>${k === 0 && op.alinhar ? ' (referência)' : ''}: ${esc(r.rel.join(', ') || 'sem mudanças')}</li>`); r.aviso.forEach((a) => avisos.push(`${f.nome || 'Faixa'}: ${a}`));
      }
      $('#res').innerHTML = `<div class="card"><b>Pronto: ${ordem.length} faixa(s) nova(s)</b><ul class="peq" style="padding-left:18px">${linhas.join('')}</ul>${avisos.map((a) => `<p class="mute peq">⚠ ${esc(a)}</p>`).join('')}<p class="mute peq">As originais continuam intactas. Cada nova tem "(acertada)" no nome. Abra o Estúdio, silencie as originais e ouça só as acertadas.</p><button class="ouro" id="ve">Ouvir no Estúdio</button></div>`;
      $('#ve').onclick = () => ctx.ir('/estudio/' + p.id); aviso('Faixas acertadas.');
    } catch (e) { $('#res').innerHTML = `<div class="vazio"><p><b>Não consegui acertar.</b></p><p>${esc(e.message || 'Tente de novo.')}</p></div>`; }
    m.fechar(); ocupado = false; $('#go').disabled = false; $('#pr').hidden = true;
  };
}
