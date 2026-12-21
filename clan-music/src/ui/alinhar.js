// Aba Alinhar: põe todas as faixas na mesma batida e no mesmo andamento, e deixa corrigir à mão o que sobrar.
import { $, esc, aviso } from './util.js';
import { listar, obter, salvar } from '../dados/banco.js';
import { alinharTudo, desfazerAlinhamento } from './master.js';

export async function telaEscolher() {
  const l = (await listar()).filter((p) => (p.faixas || []).filter((f) => f.midiaId).length >= 2);
  return `<main class="tela"><h1>Alinhar faixas</h1><p class="mute">Escolha a música para deixar todas as faixas na mesma batida.</p>
  ${l.length ? `<div class="lista" style="margin-top:12px">${l.map((p) => `<button class="item" data-al="${p.id}"><span class="t"><b>${esc(p.titulo)}</b><small>${p.faixas.filter((f) => f.midiaId).length} faixa(s)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhuma música com 2 faixas ou mais.</b></p><p>Grave ou importe pelo menos duas faixas.</p></div>'}</main>`;
}
export function ligarEscolher(ctx) { document.querySelectorAll('[data-al]').forEach((b) => (b.onclick = () => ctx.ir('/alinhar/' + b.dataset.al))); }
export async function telaAlinhar(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p></div></main>';
  return `<main class="tela"><h1>${esc(p.titulo)}</h1><div id="alv"></div></main>`;
}
const fmt = (ms) => (ms === 0 ? '0 ms' : (ms > 0 ? '+' : '−') + Math.abs(ms) + ' ms');
export async function ligarAlinhar(ctx, p) {
  const fx = (p.faixas || []).filter((f) => f.midiaId), ativas = fx.filter((f) => !f.mute), jaAl = fx.some((f) => f.tipo === 'acertada');
  $('#alv').innerHTML = `<div class="card" style="border:2px solid var(--ouro)"><b style="font-size:17px">Alinhar automaticamente</b>
  <p class="mute peq">Põe todas as faixas (voz, violões, baixo…) na mesma batida e no mesmo andamento, tira o chiado e iguala o volume. As gravações originais ficam guardadas.</p>
  <button class="ouro cta" id="al-go" style="margin-top:6px">Alinhar todas as faixas</button>${jaAl ? '<button class="perigo" id="al-un" style="width:100%;margin-top:8px">Desfazer alinhamento</button>' : ''}
  <div id="al-r"></div><span id="al-go2" hidden></span></div>
  <h2>Corrigir à mão</h2><p class="mute peq">Se alguma faixa ainda ficar adiantada ou atrasada, empurre ela aqui (1000 ms = 1 segundo). Ouça no Estúdio e volte para ajustar.</p>
  <div class="lista" id="aj">${ativas.map((f) => `<div class="item" style="flex-direction:column;align-items:stretch;gap:8px" data-ff="${f.id}"><div class="linha" style="justify-content:space-between"><b>${esc(f.nome || 'Faixa')}</b><span class="chip" data-of>${fmt(Math.round(f.off || 0))}</span></div>
    <div class="edgrade" style="grid-template-columns:repeat(4,1fr)">${[-100, -10, 10, 100].map((d) => `<button data-d="${d}" style="min-height:48px">${d > 0 ? '+' : '−'}${Math.abs(d)}</button>`).join('')}</div><button data-z style="min-height:44px">Zerar ajuste</button></div>`).join('') || '<p class="mute">Nenhuma faixa audível.</p>'}</div>
  <button id="al-es" class="ouro" style="width:100%;margin-top:14px">Ouvir no Estúdio</button>`;
  if (fx.filter((f) => f.tipo !== 'acertada').length < 2) { const b = $('#al-go'); b.disabled = true; $('#al-r').innerHTML = '<p class="mute peq">Precisa de pelo menos 2 faixas gravadas.</p>'; }
  $('#al-go').onclick = () => alinharTudo(ctx, p, false);
  const u = $('#al-un'); if (u) u.onclick = () => desfazerAlinhamento(ctx, p);
  $('#al-es').onclick = () => ctx.ir('/estudio/' + p.id);
  const mexe = async (id, fn) => { const q = await obter(p.id), f = q.faixas.find((x) => x.id === id); if (!f) return; f.off = Math.max(-5000, Math.min(20000, fn(f.off || 0))); await salvar(q); const el = document.querySelector(`[data-ff="${id}"] [data-of]`); if (el) el.textContent = fmt(Math.round(f.off)); };
  document.querySelectorAll('[data-ff]').forEach((it) => { const id = it.dataset.ff; it.querySelectorAll('[data-d]').forEach((b) => (b.onclick = () => mexe(id, (o) => o + +b.dataset.d))); it.querySelector('[data-z]').onclick = () => mexe(id, () => 0); });
}
