import { $, esc, aviso } from './util.js';
import { contexto } from '../audio/wav.js';
import * as T from '../teoria/teoria.js';

const ABAS = [['campo', 'Campo harmônico'], ['cad', 'Cadências'], ['tend', 'Tendências'], ['acorde', 'Acorde'], ['escalas', 'Escalas']];
const S = { tom: 'C', modo: 'maior', aba: 'campo', raiz: 'C', escala: 'maior' };
const RAIZES = ['C', 'C#', 'Db', 'D', 'Eb', 'E', 'F', 'F#', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'];
const b = T.bonito;

export async function tela() { return `<main class="tela"><h1>Estudar harmonia e melodia</h1><p class="mute">Escolha o tom e veja os acordes, para onde eles costumam ir, as variantes e as escalas. Toque em Ouvir para escutar.</p><div id="es"></div></main>`; }

// "G7", "Bm7(b5)", "Fm", "Cdim" → notas
function notasDe(nome) {
  const m = /^([A-G][b#]?)(.*)$/.exec(nome); if (!m) return [];
  const v = T.variantes(m[1]).find((x) => x.cifra === nome); if (v) return v.notas;
  const suf = m[2]; const base = T.variantes(m[1]).find((x) => x.cifra === m[1] + (suf.startsWith('m') && !suf.startsWith('maj') ? 'm' : suf.startsWith('dim') ? 'dim' : '')); return base ? base.notas : [];
}
let tocando = [];
function tocar(seq) { // seq: lista de listas de notas
  const ac = contexto(); if (ac.state === 'suspended') ac.resume(); tocando.forEach((o) => { try { o.stop(); } catch (e) {} }); tocando = []; let t = ac.currentTime + 0.05;
  for (const notas of seq) {
    const fr = T.freqs(notas, 3), g = ac.createGain(); g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(0.3 / Math.sqrt(fr.length), t + 0.02); g.gain.exponentialRampToValueAtTime(0.001, t + 1.4); g.connect(ac.destination);
    for (const f of fr) { const o = ac.createOscillator(); o.type = 'triangle'; o.frequency.value = f; o.connect(g); o.start(t); o.stop(t + 1.5); tocando.push(o); }
    t += seq.length > 1 ? 0.95 : 0;
  }
}
const chip = (nome, extra = '') => `<span class="chip ok" style="font-size:15px;padding:4px 10px">${esc(b(nome))}</span>${extra}`;
const seqBtn = (nomes, rotulo = 'Ouvir') => `<button data-seq="${esc(nomes.join('|'))}" style="min-height:44px">▶ ${rotulo}</button> <button data-cp="${esc(nomes.join('  '))}" style="min-height:44px" aria-label="Copiar a cifra">Copiar cifra</button>`;

function abaCampo(c, t) {
  const rel = T.relativa(S.tom, S.modo), v = T.vizinhos(S.tom, S.modo);
  return `<div class="card"><b>${esc(b(S.tom))} ${S.modo === 'maior' ? 'maior' : 'menor'}</b><p class="mute peq">Relativo: ${esc(b(rel))}. Dominante (uma quinta acima): ${esc(b(v.dominante))}. Subdominante (uma quinta abaixo): ${esc(b(v.subdominante))}.</p>
  <p class="peq">Notas da escala: ${T.escala(S.tom, S.modo === 'maior' ? 'maior' : 'menor').map((x) => esc(b(x.n))).join(' · ')}</p></div>
  <h2>Os 7 acordes do tom</h2><div class="lista">${c.map((a) => `<div class="item" style="flex-direction:column;align-items:stretch;gap:4px"><div style="display:flex;gap:10px;align-items:center"><span class="tom">${esc(a.rom)}</span><span class="t"><b>${esc(b(a.nome))}</b> <small>com sétima: ${esc(b(a.nome7))}</small></span><button data-seq="${esc(a.nome)}" style="margin-left:auto;min-width:60px;min-height:44px">▶</button></div><small class="mute">${esc(a.fn)}: ${esc(T.explicaFuncao(a.fn))}. Notas: ${a.notas.map((n) => esc(b(n))).join(' ')}</small></div>`).join('')}</div>
  <div style="margin-top:10px">${seqBtn(c.map((a) => a.nome), 'Ouvir o campo todo')}</div>
  ${S.modo === 'menor' ? '<p class="mute peq">Este é o menor natural. Na menor harmônica, o V vira maior com sétima (ex.: E7 em Lá menor), que resolve melhor no i.</p>' : ''}
  <h2>Funções</h2><p class="mute peq">Tônica = repouso. Subdominante = afasta e prepara. Dominante = tensão que pede voltar à tônica. Acordes da mesma função podem trocar de lugar (ex.: vi no lugar do I).</p>`;
}
function abaCad() {
  const l = T.cadencias(S.tom, S.modo); return `<p class="mute">Cadência é a "pontuação" da música: como a frase termina. No tom de ${esc(b(S.tom))}${S.modo === 'menor' ? ' menor' : ''}:</p><div class="lista">${l.map((x) => `<div class="card"><b>${esc(x.nome)}</b><p class="peq"><b>${esc(x.rom)}</b> → ${x.ac.map((a) => esc(b(a))).join(' – ')}</p><p class="mute peq">${esc(x.txt)}</p><div>${seqBtn(x.ac.map((a) => a))}</div></div>`).join('')}</div>`;
}
function abaTend() {
  const l = T.tendencias(S.tom, S.modo), p = T.progressoes(S.tom, S.modo), e = T.emprestimosEDominantes(S.tom, S.modo);
  return `<p class="mute">Para onde cada acorde costuma ir. "Forte" é o caminho mais natural; "surpresa" é o desvio que emociona.</p><div class="lista">${l.map((x) => `<div class="card"><b>${esc(x.de.rom)} · ${esc(b(x.de.nome))}</b><p class="peq">${x.vai.map((v) => `${esc(v.ac.rom)} ${esc(b(v.ac.nome))} <span class="mute">(${v.forca})</span>`).join(' · ')}</p></div>`).join('')}</div>
  <h2>Progressões famosas neste tom</h2><div class="lista">${p.map((x) => `<div class="card"><b>${esc(x.rom)}</b><p class="peq">${x.ac.map((a) => esc(b(a))).join(' – ')}</p><p class="mute peq">${esc(x.txt)}</p><div>${seqBtn(x.ac)}</div></div>`).join('')}</div>
  <h2>Dominantes secundários</h2><p class="mute peq">Um acorde dominante (com sétima) emprestado para "apontar" para outro acorde do tom e dar mais direção.</p><div class="card"><p class="peq">${e.secundarios.map((s) => `${esc(s.rom)}: <b>${esc(b(s.nome))}</b> → ${esc(b(s.alvo))}`).join('<br>')}</p></div>
  <h2>Acordes de empréstimo</h2><p class="mute peq">Acordes que vêm de outro modo para colorir a música.</p><div class="card"><p class="peq">${e.emprestimos.map((s) => `${esc(s.rom)}: <b>${esc(b(s.nome))}</b> <span class="mute">(${esc(s.de)})</span>`).join('<br>')}</p></div>`;
}
function abaAcorde() {
  const v = T.variantes(S.raiz), q = S.modo === 'menor' ? 'menor' : 'maior', inv = T.inversoes(S.raiz, 'maior'), onde = T.ondeAparece(S.raiz, 'maior'), ondem = T.ondeAparece(S.raiz, 'menor');
  return `<label class="campo"><span>Acorde (fundamental)</span><select id="rz">${RAIZES.map((r) => `<option ${r === S.raiz ? 'selected' : ''} value="${r}">${esc(b(r))}</option>`).join('')}</select></label>
  <h2>Onde ${esc(b(S.raiz))} aparece</h2><div class="card"><p class="peq"><b>${esc(b(S.raiz))} (maior)</b> é diatônico em: ${onde.map((o) => `${esc(b(o.tom))} (${esc(o.rom)})`).join(', ') || '—'}.</p><p class="peq"><b>${esc(b(S.raiz))}m (menor)</b> é diatônico em: ${ondem.map((o) => `${esc(b(o.tom))} (${esc(o.rom)})`).join(', ') || '—'}.</p></div>
  <h2>Variantes</h2><div class="lista">${v.map((x) => `<div class="item" style="flex-direction:column;align-items:stretch;gap:2px"><div style="display:flex;gap:10px;align-items:center"><span class="t"><b>${esc(b(x.cifra))}</b> <small>${esc(x.nome)}</small></span><button data-seq="${esc(x.cifra)}" style="margin-left:auto;min-width:60px;min-height:44px">▶</button></div><small class="mute">Notas: ${x.notas.map((n) => esc(b(n))).join(' ')}</small><small class="mute">${esc(x.uso)}</small></div>`).join('')}</div>
  <h2>Inversões (baixo diferente)</h2><div class="lista">${inv.map((x) => `<div class="card"><b>${esc(b(x[0]))}</b> <span class="mute peq">${esc(x[1])}</span><p class="mute peq">${esc(x[2])}</p></div>`).join('')}</div>`;
}
function abaEscalas() {
  const k = Object.keys(T.ESCALAS), e = T.escala(S.tom, S.escala);
  return `<label class="campo"><span>Escala ou modo</span><select id="es-t">${k.map((x) => `<option value="${x}" ${x === S.escala ? 'selected' : ''}>${esc(T.ESCALAS[x].nome)}</option>`).join('')}</select></label>
  <div class="card"><b>${esc(b(S.tom))} — ${esc(T.ESCALAS[S.escala].nome)}</b><p style="font-size:20px;margin:6px 0">${e.map((x) => esc(b(x.n))).join(' · ')}</p><p class="mute peq">${esc(T.ESCALAS[S.escala].dica)}</p><div><button data-seq="${esc(e.map((x) => x.n).join('|'))}" data-linha="1" style="min-height:44px">▶ Ouvir a escala</button></div></div>
  <h2>Para melodia</h2><div class="card"><p class="peq">• Sobre acordes <b>maiores</b>, use a escala maior ou a pentatônica maior do mesmo tom.</p><p class="peq">• Sobre acordes <b>menores</b>, a pentatônica menor funciona quase sempre.</p><p class="peq">• Notas do acorde (fundamental, terça, quinta) nas sílabas fortes dão firmeza; notas de passagem nas fracas dão movimento.</p><p class="peq">• Terminar a frase na fundamental dá repouso; na quinta ou na terça, suspense.</p><p class="peq">• Saltos grandes pedem volta por grau conjunto (passo a passo).</p></div>
  <h2>Intervalos (a distância entre duas notas)</h2><div class="card"><p class="peq">2ª menor (1 semitom) tensa · 2ª maior (2) passo · 3ª menor (3) triste · 3ª maior (4) alegre · 4ª justa (5) aberta · trítono (6) instável · 5ª justa (7) firme · 6ª menor (8) · 6ª maior (9) doce · 7ª menor (10) bluesy · 7ª maior (11) tensa · oitava (12).</p></div>`;
}
function desenha() {
  const mod = S.aba === 'escalas' ? '' : `<div class="duas" style="margin-bottom:10px"><label class="campo"><span>Tom</span><select id="tm">${(S.modo === 'maior' ? T.TONICAS : T.TONICAS_MENOR).map((x) => `<option value="${x}" ${x === S.tom ? 'selected' : ''}>${esc(b(x))}</option>`).join('')}</select></label><label class="campo"><span>Modo</span><select id="md"><option value="maior" ${S.modo === 'maior' ? 'selected' : ''}>Maior</option><option value="menor" ${S.modo === 'menor' ? 'selected' : ''}>Menor</option></select></label></div>`;
  const tomSel = S.aba === 'escalas' ? `<label class="campo"><span>Tônica</span><select id="tm">${RAIZES.map((x) => `<option value="${x}" ${x === S.tom ? 'selected' : ''}>${esc(b(x))}</option>`).join('')}</select></label>` : '';
  const c = T.campo(S.tom, S.modo);
  $('#es').innerHTML = `<div class="duas" role="tablist" style="grid-template-columns:repeat(2,1fr);margin-bottom:10px">${ABAS.map(([k, n]) => `<button role="tab" data-ab="${k}" aria-pressed="${S.aba === k}" style="min-height:44px">${n}</button>`).join('')}</div>${mod}${tomSel}<div id="corpo">${({ campo: () => abaCampo(c), cad: abaCad, tend: abaTend, acorde: abaAcorde, escalas: abaEscalas }[S.aba])()}</div>`;
  document.querySelectorAll('[data-ab]').forEach((x) => (x.onclick = () => { S.aba = x.dataset.ab; if (S.aba === 'acorde') S.raiz = RAIZES.includes(S.tom) ? S.tom : S.raiz; desenha(); }));
  const tm = $('#tm'); if (tm) tm.onchange = () => { S.tom = tm.value; if (S.aba === 'acorde') S.raiz = S.tom; desenha(); };
  const md = $('#md'); if (md) md.onchange = () => { S.modo = md.value; S.tom = S.modo === 'maior' ? (T.TONICAS.includes(S.tom) ? S.tom : T.TONICAS.find((x) => T.lerNome(x).pc === T.lerNome(S.tom).pc) || 'C') : (T.TONICAS_MENOR.find((x) => T.lerNome(x).pc === T.lerNome(S.tom).pc) || 'A'); desenha(); };
  const rz = $('#rz'); if (rz) rz.onchange = () => { S.raiz = rz.value; desenha(); };
  const et = $('#es-t'); if (et) et.onchange = () => { S.escala = et.value; desenha(); };
  document.querySelectorAll('[data-seq]').forEach((x) => (x.onclick = () => { const ns = x.dataset.seq.split('|'); if (x.dataset.linha) tocar(ns.map((n) => [n])); else tocar(ns.map(notasDe).filter((l) => l.length)); }));
  document.querySelectorAll('[data-cp]').forEach((x) => (x.onclick = async () => { try { await navigator.clipboard.writeText(x.dataset.cp); aviso('Cifra copiada. Cole no campo de cifra do projeto.'); } catch (e) { aviso('Não deu para copiar: ' + x.dataset.cp); } }));
}
export function ligar(ctx) { S.aba = 'campo'; desenha(); }
