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
import * as nv from './ui/novidades.js';
import { ligarVazio } from './ui/comeco.js';

const IC = {
  inicio: '<svg viewBox="0 0 24 24"><path d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></svg>',
  lib: '<svg viewBox="0 0 24 24"><path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/></svg>',
  mic: '<svg viewBox="0 0 24 24"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>',
  aj: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.5-2-3.4-2.3 1a7 7 0 0 0-2-1.2L14.3 3h-4l-.3 2.7a7 7 0 0 0-2 1.2l-2.3-1-2 3.4 2 1.5A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.5 2 3.4 2.3-1a7 7 0 0 0 2 1.2l.3 2.7h4l.3-2.7a7 7 0 0 0 2-1.2l2.3 1 2-3.4-2-1.5c.1-.4.1-.8.1-1.2z"/></svg>',
};
const ctx = { ir: (r) => { location.hash = '#' + r; }, p: null, instalar: null };
if (window.Capacitor) document.documentElement.style.setProperty('--satmin', '30px');

async function desenhar() {
  await sairGravacao(); es.sair();
  const [cam, qs] = (location.hash || '#/inicio').slice(1).split('?'); ctx.q = Object.fromEntries(new URLSearchParams(qs || ''));
  const rota = cam.split('/').filter(Boolean);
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
    else if (nome === 'metronomo') { aba = 'inicio'; html = await mt.tela(); }
    else if (nome === 'estudar') { aba = 'inicio'; html = await et.tela(); }
    else if (nome === 'novidades') { aba = 'inicio'; html = await nv.tela(); }
    else if (nome === 'ajustes') html = await ajustes();
    else { html = await inicio(); aba = 'inicio'; }
  } catch (e) {
    html = '<main class="tela"><div class="vazio"><p><b>Não consegui abrir os dados deste aparelho.</b></p><p>Feche e abra o app. Se continuar, avise.</p></div></main>';
  }
  $('#app').innerHTML = html + `<nav class="baixo" aria-label="Navegação">${[['inicio', 'Início', IC.inicio], ['gravar', 'Gravar', IC.mic], ['biblioteca', 'Biblioteca', IC.lib], ['ajustes', 'Ajustes', IC.aj]].map(([id, t, i]) => `<button data-nav="${id}" class="${aba === id ? 'on' : ''}" ${aba === id ? 'aria-current="page"' : ''}>${i}${t}</button>`).join('')}</nav>`;
  document.querySelectorAll('[data-nav]').forEach((b) => (b.onclick = () => ctx.ir('/' + b.dataset.nav)));
  if (nome === 'gravar') { if (rota[1] && ctx.p) ligarGravar(ctx, ctx.p); else if (!rota[1]) ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/gravar'); } }
  else if (nome === 'analise') { if (rota[1] && ctx.p) an.ligarAnalise(ctx, ctx.p); else if (!rota[1]) an.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'estudio') { if (rota[1] && ctx.p) es.ligarEstudio(ctx, ctx.p); else if (!rota[1]) es.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'banda') { if (rota[1] && ctx.p) bd.ligarBanda(ctx, ctx.p); else if (!rota[1]) bd.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'separar') { if (rota[1] && ctx.p) sp.ligarSeparar(ctx, ctx.p); else if (!rota[1]) sp.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'acertar') { if (rota[1] && ctx.p) ac.ligarAcertar(ctx, ctx.p); else if (!rota[1]) ac.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
  else if (nome === 'masterizar') { if (rota[1] && ctx.p) ms.ligarMaster(ctx, ctx.p); else if (!rota[1]) ms.ligarEscolher(ctx); else { const v = $('#voltar'); if (v) v.onclick = () => ctx.ir('/inicio'); } }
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
