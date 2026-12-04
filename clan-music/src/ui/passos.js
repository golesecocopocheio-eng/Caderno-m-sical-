// Aba Passos: o caminho de uma música em etapas, com progresso salvo neste aparelho.
import { $, esc } from './util.js';
import { listar } from '../dados/banco.js';
import { acordePainel } from './visual.js';
import { variantes } from '../teoria/teoria.js';

const PASSOS = [
  ['Escolher o tom', 'Defina em que nota a música começa e se ela é maior ou menor.', '/projeto'],
  ['Montar o andamento', 'Acerte o BPM e o compasso com o metrônomo.', '/metronomo'],
  ['Gravar a ideia', 'Cante ou toque a ideia inteira, sem se preocupar com erros.', '/gravar'],
  ['Desenhar a estrutura', 'Organize intro, verso, refrão e ponte, com os acordes de cada compasso.', '/estrutura'],
  ['Estudar os acordes', 'Veja a forma de cada acorde no violão e no teclado.', '/estudar?aba=acorde'],
  ['Misturar as faixas', 'Equilibre volume, lado e efeitos na mesa de mixagem.', '/estudio'],
  ['Fechar a música', 'Exporte em MP3 ou WAV e guarde a versão final.', '/masterizar'],
];
const CH = 'clan-passos';
const ler = () => { try { return JSON.parse(localStorage.getItem(CH) || '{}'); } catch (e) { return {}; } };
const gravar = (o) => { try { localStorage.setItem(CH, JSON.stringify(o)); } catch (e) {} };

export async function tela() {
  const f = ler(), ok = PASSOS.filter((_, i) => f[i]).length, pc = Math.round((ok / PASSOS.length) * 100);
  return `<main class="tela"><h1>Passo a passo</h1><p class="mute">Do tom até a música pronta. Marque o que já fez.</p>
  <div class="prog"><div class="prog-t"><b>${ok} de ${PASSOS.length}</b><span class="mute peq">${pc}% concluído</span></div><div class="barra" style="margin-top:8px"><i style="width:${pc}%"></i></div></div>
  <div class="passos">${PASSOS.map((p, i) => `<div class="passo ${f[i] ? 'feito' : ''}"><button class="ck" data-ck="${i}" aria-label="Marcar passo ${i + 1}" aria-pressed="${!!f[i]}">${f[i] ? '✓' : i + 1}</button><div class="t"><b>${esc(p[0])}</b><span class="mute peq">${esc(p[1])}</span></div><button class="ir" data-ir="${p[2]}" aria-label="Abrir ${esc(p[0])}">›</button></div>`).join('')}</div>
  <h2>Treino de acorde</h2><div class="card" id="treino"></div></main>`;
}
export function ligar(ctx) {
  document.querySelectorAll('[data-ck]').forEach((b) => (b.onclick = () => { const f = ler(); f[b.dataset.ck] = !f[b.dataset.ck]; gravar(f); ctx.refazer(); }));
  document.querySelectorAll('[data-ir]').forEach((b) => (b.onclick = async () => { let r = b.dataset.ir; if (['/estrutura', '/estudio', '/masterizar'].includes(r)) { const id = ctx.ult && ctx.ult(); if (id) r += '/' + id; } else if (r === '/projeto') { const id = ctx.ult && ctx.ult(); r = id ? '/projeto/' + id : '/biblioteca'; } ctx.ir(r); }));
  let i = 0; const T = ['C', 'G', 'Am', 'F', 'D', 'Em'];
  const desenhaT = () => { const n = T[i % T.length], raiz = n.replace('m', ''), qual = n.endsWith('m') ? 'm' : ''; let h = ''; try { const vq = variantes(raiz).find((x) => x.cifra === raiz + qual); h = acordePainel(raiz, qual, vq.notas, 0, n); } catch (e) { h = `<b style="font-size:34px">${n}</b>`; } $('#treino').innerHTML = `${h}<button class="ouro" id="prox" style="width:100%;margin-top:10px">Próximo acorde</button>`; $('#prox').onclick = () => { i++; desenhaT(); }; };
  desenhaT();
}
