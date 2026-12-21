import { $ } from './ui/util.js';
import { inicio, biblioteca, projeto, ajustes, ligar } from './ui/telas.js';
import { obter } from './dados/banco.js';
import { telaEscolher, ligarEscolher, telaGravar, ligarGravar, sair as sairGravacao } from './ui/gravar.js';
import * as an from './ui/analise.js';
import * as es from './ui/estudio.js';
import * as bd from './ui/banda.js';
import * as dg from './ui/diagnostico.js';
import * as cp from './ui/compor.js';
import * as sp from './ui/separar.js';
import * as ac from './ui/acertar.js';
import * as et from './ui/estudar.js';
import * as ms from './ui/master.js';
import * as mt from './ui/metronomo.js';
import * as ec from './ui/estrutura.js';
import * as ed from './ui/editar.js';
import * as ps from './ui/passos.js';
import * as al from './ui/alinhar.js';
import * as nv from './ui/novidades.js';
import { ligarVazio } from './ui/comeco.js';

const IC = {
  marca: '<svg viewBox="0 0 32 32"><rect width="32" height="32" rx="8" fill="#5B3DF5"/><path d="M5 16h3l2-6 4 13 3-10 2 3h8" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  rec: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
  teo: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3"/><path d="M12 3v6M20 15l-5-3M4 15l5-3"/></svg>',
  mix: '<svg viewBox="0 0 24 24"><path d="M6 3v18M12 3v18M18 3v18"/><rect x="4" y="13" width="4" height="3" rx="1"/><rect x="10" y="7" width="4" height="3" rx="1"/><rect x="16" y="15" width="4" height="3" rx="1"/></svg>',
  inicio: '<svg viewBox="0 0 24 24"><path d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></svg>',
  lib: '<svg viewBox="0 0 24 24"><path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/></svg>',
  mic: '<svg viewBox="0 0 24 24"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>',
  alinhar: '<svg viewBox="0 0 24 24"><path d="M4 6h9M4 12h16M4 18h12M17 3v18"/></svg>',
  pistas: '<svg viewBox="0 0 24 24"><path d="M3 6h10M3 12h18M3 18h13"/></svg>',
  tesoura: '<svg viewBox="0 0 24 24"><circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M8.5 7.5L21 18M8.5 16.5L21 6"/></svg>',
  acorde: '<svg viewBox="0 0 24 24"><path d="M7 3v18M12 3v18M17 3v18M4 8h16M4 15h16"/></svg>',
  braco: '<svg viewBox="0 0 24 24"><rect x="2" y="6" width="20" height="12" rx="2"/><path d="M8 6v12M14 6v12"/></svg>',
  blocos: '<svg viewBox="0 0 24 24"><rect x="3" y="5" width="6" height="6" rx="1"/><rect x="11" y="5" width="10" height="6" rx="1"/><rect x="3" y="13" width="10" height="6" rx="1"/><rect x="15" y="13" width="6" height="6" rx="1"/></svg>',
  passos: '<svg viewBox="0 0 24 24"><path d="M5 12l4 4 10-10"/></svg>',
  aj: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.5-2-3.4-2.3 1a7 7 0 0 0-2-1.2L14.3 3h-4l-.3 2.7a7 7 0 0 0-2 1.2l-2.3-1-2 3.4 2 1.5A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.5 2 3.4 2.3-1a7 7 0 0 0 2 1.2l.3 2.7h4l.3-2.7a7 7 0 0 0 2-1.2l2.3 1 2-3.4-2-1.5c.1-.4.1-.8.1-1.2z"/></svg>',
};
const ULT = 'clan-ult';
const ctx = { ult: () => { try { return localStorage.getItem(ULT); } catch (e) { return null; } }, refazer: () => desenhar(), ir: (r) => { location.hash = '#' + r; }, p: null, instalar: null };
if (window.Capacitor) document.documentElement.style.setProperty('--satmin', '30px');

let passos = 0;
async function desenhar() {
  await sairGravacao(); es.sair(); ec.sair(); ed.sair();
  const [cam, qs] = (location.hash || '#/inicio').slice(1).split('?'); ctx.q = Object.fromEntries(new URLSearchParams(qs || ''));
  const rota = cam.split('/').filter(Boolean);
  if (rota[1] && ['projeto', 'estudio', 'editar', 'estrutura', 'gravar', 'analise', 'compor', 'banda', 'masterizar', 'acertar', 'separar', 'alinhar'].includes(rota[0])) { try { localStorage.setItem(ULT, rota[1]); } catch (e) {} }
  const nome = rota[0] || 'inicio';
  let html, aba = nome;
  try {
    if (nome === 'biblioteca') html = await biblioteca();
    else if (nome === 'projeto') { ctx.p = await obter(rota[1]); html = await projeto(rota[1]); aba = 'biblioteca'; }
    else if (nome === 'gravar') { aba = 'gravar'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await telaGravar(rota[1]); } else html = await telaEscolher(); }
    else if (nome === 'analise') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await an.telaAnalise(rota[1]); } else html = await an.telaEscolher(); }
    else if (nome === 'estudio') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await es.telaEstudio(rota[1]); } else html = await es.telaEscolher(); }
    else if (nome === 'banda') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await bd.telaBanda(rota[1]); } else html = await bd.telaEscolher(); }
    else if (nome === 'teste-audio') { aba = 'ajustes'; html = await dg.tela(); }
    else if (nome === 'compor') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await cp.telaCompor(rota[1]); } else html = await cp.telaEscolher(); }
    else if (nome === 'separar') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await sp.telaSeparar(rota[1]); } else html = await sp.telaEscolher(); }
    else if (nome === 'acertar') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await ac.telaAcertar(rota[1]); } else html = await ac.telaEscolher(); }
    else if (nome === 'masterizar') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await ms.telaMaster(rota[1]); } else html = await ms.telaEscolher(); }
    else if (nome === 'estrutura') { aba = 'inicio'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await ec.telaEstrutura(rota[1]); } else html = await ec.telaEscolher(); }
    else if (nome === 'editar') { aba = 'editar'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await ed.telaEditar(rota[1]); } else html = await ed.telaEscolher(); }
    else if (nome === 'alinhar') { aba = 'alinhar'; if (rota[1]) { ctx.p = await obter(rota[1]); html = await al.telaAlinhar(rota[1]); } else html = await al.telaEscolher(); }
    else if (nome === 'passos') { aba = 'passos'; html = await ps.tela(); }
    else if (nome === 'metronomo') { aba = 'inicio'; html = await mt.tela(); }
    else if (nome === 'estudar') { aba = 'estudar'; html = await et.tela(); }
    else if (nome === 'novidades') { aba = 'inicio'; html = await nv.tela(); }
    else if (nome === 'ajustes') html = await ajustes();
    else { html = await inicio(); aba = 'inicio'; }
  } catch (e) {
    html = '<main class="tela"><div class="vazio"><p><b>Não consegui abrir os dados deste aparelho.</b></p><p>Feche e abra o app. Se continuar, avise.</p></div></main>';
  }
  if (['estudar'].includes(nome)) aba = 'estudar'; else if (['estudio', 'masterizar', 'acertar'].includes(nome)) aba = 'estudio'; else if (nome === 'ajustes' || nome === 'teste-audio') aba = 'ajustes'; else if (nome === 'projeto') aba = 'biblioteca';
  const TIT = { inicio: 'Clan Music Studio', biblioteca: 'Projetos', projeto: 'Música', gravar: 'Gravar', analise: 'BPM, notas e acordes', estudio: 'Estúdio e mixagem', banda: 'Minha banda', compor: 'Compositor', separar: 'Separar instrumentos', acertar: 'Acertar faixas', masterizar: 'Masterizar', metronomo: 'Metrônomo', estudar: 'Teoria e harmonia', estrutura: 'Estrutura da música', editar: 'Editar', alinhar: 'Alinhar faixas', passos: 'Passo a passo', novidades: 'Novidades', ajustes: 'Ajustes', 'teste-audio': 'Testar o áudio' };
  const esq = nome === 'inicio' || !nome ? `<span class="marca">${IC.marca}</span>` : '<button id="voltar" aria-label="Voltar"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg></button>';
  const barra = `<header class="appbar"><div>${esq}<b class="tit">${TIT[nome] || 'Clan Music Studio'}</b><button data-nav="ajustes" aria-label="Ajustes">${IC.aj}</button></div></header>`;
  const U = ctx.ult(), com = (r) => (U ? r + '/' + U : r);
  const ABAS = [
    ['inicio', 'Início', IC.inicio, '/inicio', ['inicio']],
    ['biblioteca', 'Projetos', IC.lib, '/biblioteca', ['biblioteca', 'projeto']],
    ['estudio', 'Multipista', IC.pistas, com('/estudio'), ['estudio', 'acertar', 'masterizar', 'separar', 'banda']],
    ['mesa', 'Mesa', IC.mix, com('/estudio') + '?mesa=1', []],
    ['alinhar', 'Alinhar', IC.alinhar, com('/alinhar'), ['alinhar']],
    ['editar', 'Editar', IC.tesoura, com('/editar'), ['editar']],
    ['circulo', 'Círculo', IC.teo, '/estudar?aba=campo', []],
    ['acorde', 'Acorde', IC.acorde, '/estudar?aba=acorde', []],
    ['braco', 'Braço', IC.braco, '/estudar?aba=braco', []],
    ['estrutura', 'Estrutura', IC.blocos, com('/estrutura'), ['estrutura', 'compor']],
    ['passos', 'Passos', IC.passos, '/passos', ['passos', 'metronomo']],
  ];
  const aq = (ctx.q && ctx.q.aba) || '', ativa = nome === 'estudar' ? ({ campo: 'circulo', cad: 'circulo', tend: 'circulo', acorde: 'acorde', braco: 'braco' }[aq] || 'circulo') : nome === 'estudio' && ctx.q && ctx.q.mesa ? 'mesa' : (ABAS.find((a) => a[4].includes(nome)) || [''])[0];
  const faixa = `<nav class="abas" aria-label="Abas">${ABAS.map(([id, t, i, r]) => `<button data-aba="${r}" ${id === 'biblioteca' || id === 'inicio' ? `data-nav="${id}"` : ''} class="${ativa === id ? 'on' : ''}" ${ativa === id ? 'aria-current="page"' : ''}><span>${i}</span>${t}</button>`).join('')}</nav>`;
  const fab = nome === 'gravar' ? '' : `<button class="fab" data-nav="gravar" aria-label="Gravar">${IC.rec}</button>`;
  $('#app').innerHTML = barra + faixa + html + fab;
  document.querySelectorAll('[data-aba]').forEach((b) => (b.onclick = () => ctx.ir(b.dataset.aba)));
  const at = document.querySelector('.abas .on'); if (at) at.scrollIntoView({ inline: 'center', block: 'nearest' });
  document.querySelectorAll('[data-nav]').forEach((b) => (b.onclick = () => ctx.ir('/' + b.dataset.nav)));
  const vb0 = $('#voltar'); if (vb0 && vb0.closest('.appbar')) vb0.onclick = () => { if (passos > 0) history.back(); else ctx.ir('/inicio'); };
  passos++;
  if (nome === 'gravar') { if (rota[1] && ctx.p) ligarGravar(ctx, ctx.p); else if (!rota[1]) ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/gravar'); } }
  else if (nome === 'analise') { if (rota[1] && ctx.p) an.ligarAnalise(ctx, ctx.p); else if (!rota[1]) an.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'estudio') { if (rota[1] && ctx.p) es.ligarEstudio(ctx, ctx.p); else if (!rota[1]) es.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'banda') { if (rota[1] && ctx.p) bd.ligarBanda(ctx, ctx.p); else if (!rota[1]) bd.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'separar') { if (rota[1] && ctx.p) sp.ligarSeparar(ctx, ctx.p); else if (!rota[1]) sp.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'acertar') { if (rota[1] && ctx.p) ac.ligarAcertar(ctx, ctx.p); else if (!rota[1]) ac.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'masterizar') { if (rota[1] && ctx.p) ms.ligarMaster(ctx, ctx.p); else if (!rota[1]) ms.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'estrutura') { if (rota[1] && ctx.p) ec.ligarEstrutura(ctx, ctx.p); else if (!rota[1]) ec.ligarEscolher(ctx); }
  else if (nome === 'editar') { if (rota[1] && ctx.p) ed.ligarEditar(ctx, ctx.p); else if (!rota[1]) ed.ligarEscolher(ctx); }
  else if (nome === 'alinhar') { if (rota[1] && ctx.p) al.ligarAlinhar(ctx, ctx.p); else if (!rota[1]) al.ligarEscolher(ctx); }
  else if (nome === 'passos') ps.ligar(ctx);
  else if (nome === 'metronomo') mt.ligar(ctx);
  else if (nome === 'estudar') et.ligar(ctx);
  else if (nome === 'novidades') nv.ligar(ctx);
  else if (nome === 'teste-audio') dg.ligar(ctx);
  else if (nome === 'compor') { if (rota[1] && ctx.p) cp.ligarCompor(ctx, ctx.p); else if (!rota[1]) cp.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else ligar(nome === 'projeto' ? 'projeto' : nome, ctx);
  if (['gravar', 'analise', 'estudio', 'banda', 'compor', 'separar', 'acertar', 'masterizar', 'biblioteca'].includes(nome) && (!rota[1] || nome === 'biblioteca')) ligarVazio(ctx);
  window.scrollTo(0, 0);
}
window.addEventListener('hashchange', desenhar);
window.addEventListener('pagehide', () => { sairGravacao(); es.sair(); });
window.addEventListener('beforeinstallprompt', (e) => { e.preventDefault(); ctx.instalar = e; if (location.hash === '#/ajustes') desenhar(); });
desenhar();
if ('serviceWorker' in navigator) window.addEventListener('load', () => navigator.serviceWorker.register('sw.js').catch(() => {}));
