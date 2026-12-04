import { $, esc, aviso } from './util.js';
import { contexto } from '../audio/wav.js';
import * as T from '../teoria/teoria.js';
import * as V from './visual.js';
import * as X from '../teoria/exercicios.js';

const ABAS = [['campo', 'Campo harmônico'], ['cad', 'Cadências'], ['tend', 'Tendências'], ['acorde', 'Acorde'], ['escalas', 'Escalas'], ['braco', 'Braço'], ['ritmos', 'Ritmos'], ['escola', 'Escola'], ['fav', 'Favoritas'], ['gloss', 'Glossário']];
const S = { braRaiz: 'C', braModo: 'escala', braEsc: 'maior', braAc: '', braGraus: false, tom: 'C', modo: 'maior', aba: 'campo', raiz: 'C', escala: 'maior', qual: '', ritmo: 'onedrop' };
let parar = null, EX = null;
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
const seqBtn = (nomes, rotulo = 'Ouvir') => `<button data-seq="${esc(nomes.join('|'))}" style="min-height:44px">▶ ${rotulo}</button> <button data-fav="${esc(nomes.join('|'))}" style="min-height:44px" aria-label="Salvar nas favoritas">★ Salvar</button> <button data-cp="${esc(nomes.join('  '))}" style="min-height:44px" aria-label="Copiar a cifra">Copiar cifra</button>`;

function abaCampo(c, t) {
  const rel = T.relativa(S.tom, S.modo), v = T.vizinhos(S.tom, S.modo);
  return `<div class="card">${V.circulo(S.tom, S.modo)}</div><div class="card" style="margin-top:8px"><b>${esc(b(S.tom))} ${S.modo === 'maior' ? 'maior' : 'menor'}</b><p class="mute peq">Relativo: ${esc(b(rel))}. Dominante (uma quinta acima): ${esc(b(v.dominante))}. Subdominante (uma quinta abaixo): ${esc(b(v.subdominante))}.</p>
  <p class="peq">Notas da escala: ${T.escala(S.tom, S.modo === 'maior' ? 'maior' : 'menor').map((x) => esc(b(x.n))).join(' · ')}</p>${V.piano(T.escala(S.tom, S.modo === 'maior' ? 'maior' : 'menor').map((x) => x.n), S.tom)}<p class="mute peq">Dourado = tônica. Roxo = outras notas da escala.</p></div>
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
const GR12 = ['R', '♭2', '2', '3m', '3', '4', '♭5', '5', '♭6', '6', '7m', '7'];
const grausDoAcorde = (notas) => { const r = T.lerNome(notas[0]).pc; return `<div class="linha" style="justify-content:center;gap:14px;margin:10px 0">${notas.map((n) => `<div style="text-align:center"><b style="font:700 22px var(--disp)">${esc(b(n))}</b><div class="mute peq">${GR12[(T.lerNome(n).pc - r + 12) % 12]}</div></div>`).join('')}</div>`; };
function abaAcorde() {
  const v = T.variantes(S.raiz), q = S.modo === 'menor' ? 'menor' : 'maior', inv = T.inversoes(S.raiz, 'maior'), onde = T.ondeAparece(S.raiz, 'maior'), ondem = T.ondeAparece(S.raiz, 'menor');
  return `<label class="campo"><span>Acorde (fundamental)</span><select id="rz">${RAIZES.map((r) => `<option ${r === S.raiz ? 'selected' : ''} value="${r}">${esc(b(r))}</option>`).join('')}</select></label>
  <h2>Como tocar</h2><div class="chips" role="group" aria-label="Tipo de acorde">${[['', 'Maior'], ['m', 'Menor'], ['7', '7'], ['m7', 'm7'], ['maj7', 'maj7']].map(([q, n]) => `<button data-q="${q}" class="${S.qual === q ? 'on' : ''}">${n}</button>`).join('')}</div>${(() => { const vq = v.find((x) => x.cifra === S.raiz + S.qual), tit = esc(b(S.raiz + S.qual)); if (!vq) return `<div class="card"><b>${tit}</b></div>`; return V.acordePainel(S.raiz, S.qual, vq.notas, S.vi || 0, b(S.raiz + S.qual)) + `<div class="linha" style="margin:10px 0"><button data-seq="${esc(S.raiz + S.qual)}" class="ouro" style="min-height:48px">▶ Ouvir ${tit}</button></div><p class="mute peq" style="margin:10px 0 4px">No braço inteiro (os números são os graus; 1 = fundamental). Deslize para ver tudo:</p>` + V.bracoExplorar(new Map(vq.notas.map((n) => [T.lerNome(n).pc, n])), T.lerNome(S.raiz).pc, true) + `<h2>No piano</h2><div class="card">${V.piano(vq.notas, S.raiz)}</div>`; })()}
  <h2>Onde ${esc(b(S.raiz))} aparece</h2><div class="card"><p class="peq"><b>${esc(b(S.raiz))} (maior)</b> é diatônico em: ${onde.map((o) => `${esc(b(o.tom))} (${esc(o.rom)})`).join(', ') || '—'}.</p><p class="peq"><b>${esc(b(S.raiz))}m (menor)</b> é diatônico em: ${ondem.map((o) => `${esc(b(o.tom))} (${esc(o.rom)})`).join(', ') || '—'}.</p></div>
  <h2>Variantes</h2><div class="lista">${v.map((x) => `<div class="item" style="flex-direction:column;align-items:stretch;gap:2px"><div style="display:flex;gap:10px;align-items:center"><span class="t"><b>${esc(b(x.cifra))}</b> <small>${esc(x.nome)}</small></span><button data-seq="${esc(x.cifra)}" style="margin-left:auto;min-width:60px;min-height:44px">▶</button></div><small class="mute">Notas: ${x.notas.map((n) => esc(b(n))).join(' ')}</small><small class="mute">${esc(x.uso)}</small></div>`).join('')}</div>
  <h2>Inversões (baixo diferente)</h2><div class="lista">${inv.map((x) => `<div class="card"><b>${esc(b(x[0]))}</b> <span class="mute peq">${esc(x[1])}</span><p class="mute peq">${esc(x[2])}</p></div>`).join('')}</div>`;
}
function abaEscalas() {
  const k = Object.keys(T.ESCALAS), e = T.escala(S.tom, S.escala);
  return `<label class="campo"><span>Escala ou modo</span><select id="es-t">${k.map((x) => `<option value="${x}" ${x === S.escala ? 'selected' : ''}>${esc(T.ESCALAS[x].nome)}</option>`).join('')}</select></label>
  <div class="card"><b>${esc(b(S.tom))} — ${esc(T.ESCALAS[S.escala].nome)}</b><p style="font-size:20px;margin:6px 0">${e.map((x) => esc(b(x.n))).join(' · ')}</p><p class="mute peq">${esc(T.ESCALAS[S.escala].dica)}</p>${V.piano(e.map((x) => x.n), S.tom)}<p class="mute peq">Braço do violão (rolagem para o lado):</p>${V.braco(e.map((x) => x.n), S.tom)}<div><button data-seq="${esc(e.map((x) => x.n).join('|'))}" data-linha="1" style="min-height:44px">▶ Ouvir a escala</button></div></div>
  <h2>Para melodia</h2><div class="card"><p class="peq">• Sobre acordes <b>maiores</b>, use a escala maior ou a pentatônica maior do mesmo tom.</p><p class="peq">• Sobre acordes <b>menores</b>, a pentatônica menor funciona quase sempre.</p><p class="peq">• Notas do acorde (fundamental, terça, quinta) nas sílabas fortes dão firmeza; notas de passagem nas fracas dão movimento.</p><p class="peq">• Terminar a frase na fundamental dá repouso; na quinta ou na terça, suspense.</p><p class="peq">• Saltos grandes pedem volta por grau conjunto (passo a passo).</p></div>
  <h2>Intervalos (a distância entre duas notas)</h2><div class="card"><p class="peq">2ª menor (1 semitom) tensa · 2ª maior (2) passo · 3ª menor (3) triste · 3ª maior (4) alegre · 4ª justa (5) aberta · trítono (6) instável · 5ª justa (7) firme · 6ª menor (8) · 6ª maior (9) doce · 7ª menor (10) bluesy · 7ª maior (11) tensa · oitava (12).</p></div>`;
}
function abaBraco() {
  const r = S.braRaiz, rpc = T.lerNome(r).pc, vars = T.variantes(r), mapa = new Map(), NOM = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
  if (S.braModo === 'natural') ['C', 'D', 'E', 'F', 'G', 'A', 'B'].forEach((n) => mapa.set(T.lerNome(n).pc, n));
  else if (S.braModo === 'escala') T.escala(r, S.braEsc).forEach((x) => mapa.set(T.lerNome(x.n).pc, x.n));
  else if (S.braModo === 'acorde') { const v = vars.find((x) => x.nome === S.braAc) || vars[0]; v.notas.forEach((n) => mapa.set(T.lerNome(n).pc, n)); }
  else NOM.forEach((n, i) => mapa.set(i, i === rpc ? r : n));
  const sel = (id, ops, atual) => `<select id="${id}">${ops.map(([k, n]) => `<option value="${esc(k)}" ${k === atual ? 'selected' : ''}>${esc(n)}</option>`).join('')}</select>`;
  const lista = S.braModo === 'escala' ? `<label class="campo"><span>Escala</span>${sel('br-e', Object.entries(T.ESCALAS).map(([k, x]) => [k, x.nome]), S.braEsc)}</label>` : S.braModo === 'acorde' ? `<label class="campo"><span>Acorde</span>${sel('br-a', vars.map((x) => [x.nome, x.nome + ' (' + x.cifra + ')']), (vars.find((x) => x.nome === S.braAc) || vars[0]).nome)}</label>` : '';
  const nomes = [...mapa.values()];
  return `<p class="mute">Escolha a nota-raiz e o que mostrar. Cada nota tem a sua cor; a raiz tem borda branca. Deslize para os lados para ver o braço todo.</p>
  <div class="duas"><label class="campo"><span>Nota-raiz</span>${sel('br-r', RAIZES.map((x) => [x, b(x)]), S.braRaiz)}</label><label class="campo"><span>Mostrar</span>${sel('br-m', [['natural', 'Notas naturais'], ['escala', 'Escala'], ['acorde', 'Acorde'], ['int', 'Intervalos da raiz']], S.braModo)}</label></div>${lista}
  <div class="chips" style="margin:6px 0"><button data-brg="0" class="${S.braGraus ? '' : 'on'}">Nomes das notas</button><button data-brg="1" class="${S.braGraus ? 'on' : ''}">Graus</button></div>
  ${V.bracoExplorar(mapa, rpc, S.braGraus)}
  ${S.braModo === 'acorde' || S.braModo === 'escala' ? `<div class="linha" style="margin-top:10px">${seqBtn(nomes, 'Ouvir as notas')}</div>` : ''}`;
}
function abaRitmos() {
  const r = V.RITMOS.find((x) => x.id === S.ritmo) || V.RITMOS[0];
  return `<p class="mute">Grade de 1 compasso em 16 passos (4 tempos, cada tempo dividido em 4). Toque para ouvir.</p><label class="campo"><span>Ritmo</span><select id="rt">${V.RITMOS.map((x) => `<option value="${x.id}" ${x.id === r.id ? 'selected' : ''}>${esc(x.nome)}</option>`).join('')}</select></label><div class="card">${V.grade(r)}<p class="peq">${esc(r.txt)}</p><p class="mute peq">Andamento de referência: ${r.bpm} BPM.</p><button id="rt-p" style="min-height:44px">▶ Ouvir 4 compassos</button></div>`;
}
const CHF = 'clan-fav-prog';
const lerFav = () => { try { return JSON.parse(localStorage.getItem(CHF)) || []; } catch (e) { return []; } };
const gravaFav = (l) => { try { localStorage.setItem(CHF, JSON.stringify(l)); } catch (e) { aviso('Não deu para salvar neste aparelho.'); } };
function abaFav() { const l = lerFav(); return l.length ? `<p class="mute">Suas progressões salvas (guardadas neste aparelho).</p><div class="lista">${l.map((f, i) => `<div class="card"><b>${esc(f.ac.map(b).join(' – '))}</b><p class="mute peq">${esc(b(f.tom))} ${f.modo === 'menor' ? 'menor' : 'maior'}</p><div><button data-seq="${esc(f.ac.join('|'))}" style="min-height:44px">▶ Ouvir</button> <button data-cp="${esc(f.ac.join('  '))}" style="min-height:44px">Copiar cifra</button> <button data-fav-del="${i}" style="min-height:44px">Apagar</button></div></div>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhuma favorita ainda.</b></p><p>Nas abas Cadências e Tendências, toque em ★ Salvar numa progressão.</p></div>'; }
function abaGloss() { return `<p class="mute">Termos usados no app, em português simples.</p><div class="lista">${V.GLOSSARIO.map(([t, d]) => `<div class="card"><b>${esc(t)}</b><p class="peq">${esc(d)}</p></div>`).join('')}</div>`; }
// ---- Escola: exercícios com pontuação e níveis
function abaEscola() {
  const st = X.carregar(), nv = X.nivelDe(st.pontos), dif = X.maisDificil(st);
  if (EX && EX.q) return pergunta(st, nv);
  if (EX && EX.fim) return `<div class="card"><b>Fim da sessão</b><p>Você acertou <b>${EX.certas} de ${EX.n}</b> (${Math.round((EX.certas / EX.n) * 100)}%).</p><p class="mute peq">${EX.certas === EX.n ? 'Perfeito! Suba de nível praticando mais.' : 'Os erros voltam nas próximas sessões do mesmo tipo.'}</p><button class="ouro" data-ex="${EX.tipo}">Repetir ${esc(X.TIPOS.find((x) => x.id === EX.tipo).nome)}</button> <button data-ex="menu">Voltar ao menu</button></div>`;
  const pc = st.total ? Math.round((st.acertos / st.total) * 100) : 0;
  return `<div class="card"><b>Nível ${nv} de 4</b> <span class="mute peq">${st.pontos} pontos · ${st.acertos}/${st.total} acertos (${pc}%)</span><progress max="150" value="${st.pontos % 150}" style="width:100%"></progress><p class="mute peq">Cada acerto vale 10 pontos. A cada 150 pontos sobe o nível: o nível 1 usa só tons fáceis, o 4 usa todos os acordes e intervalos.</p></div>
  ${dif ? `<div class="card" style="margin-top:8px"><b>Treinar o que você mais erra</b><p class="peq">${esc(X.TIPOS.find((x) => x.id === dif).nome)} (${Math.round((st.tipos[dif].a / st.tipos[dif].t) * 100)}% de acertos)</p><button class="ouro" data-ex="${dif}">Treinar agora</button></div>` : ''}
  <h2>Módulos (10 perguntas cada)</h2><div class="lista">${X.TIPOS.map((t) => { const q = st.tipos[t.id]; return `<button class="item" data-ex="${t.id}"><span class="t"><b>${esc(t.nome)}</b><small>${esc(t.desc)}${q ? ` · ${q.a}/${q.t} acertos` : ''}</small></span></button>`; }).join('')}</div><p class="mute peq">O histórico fica guardado neste aparelho.</p>`;
}
function pergunta(st, nv) {
  const q = EX.q; return `<p class="mute peq">Pergunta ${EX.i + 1} de ${EX.n} · acertos: ${EX.certas}</p><div class="card"><b style="font-size:18px">${esc(q.pergunta)}</b>${q.som ? `<div style="margin-top:8px"><button data-ex-som="1" style="min-height:48px">▶ ${esc(q.tocarLabel || 'Ouvir')}</button></div>` : ''}</div><div class="lista" style="margin-top:8px">${q.opcoes.map((o, i) => `<button class="item" data-op="${i}" ${EX.resp != null ? 'disabled' : ''} style="${EX.resp != null ? (o.ok ? 'border-color:#4ade80' : i === EX.resp ? 'border-color:var(--perigo)' : '') : ''}"><span class="t"><b>${esc(o.txt)}</b></span></button>`).join('')}</div>${EX.resp != null ? `<div class="card" style="margin-top:8px"><b>${q.opcoes[EX.resp].ok ? 'Certo!' : 'Não foi dessa vez.'}</b><p class="peq">${esc(q.explica)}</p><button class="ouro" data-ex="prox">${EX.i + 1 >= EX.n ? 'Ver resultado' : 'Próxima'}</button></div>` : ''}<button data-ex="menu" style="margin-top:10px">Sair da sessão</button>`;
}
function ligaEscola() {
  document.querySelectorAll('[data-ex]').forEach((x) => (x.onclick = () => {
    const k = x.dataset.ex; const st = X.carregar(), nv = X.nivelDe(st.pontos);
    if (k === 'menu') { EX = null; return desenha(); }
    if (k === 'prox') { EX.i++; EX.resp = null; if (EX.i >= EX.n) { const f = { fim: true, tipo: EX.tipo, certas: EX.certas, n: EX.n }; st.historico.push({ t: Date.now(), tipo: EX.tipo, a: EX.certas, n: EX.n }); st.historico = st.historico.slice(-60); X.salvar(st); EX = f; } else EX.q = X.gerar(EX.tipo, nv); return desenha(); }
    EX = { tipo: k, i: 0, n: 10, certas: 0, resp: null, q: X.gerar(k, nv) }; desenha();
  }));
  document.querySelectorAll('[data-op]').forEach((x) => (x.onclick = () => { if (EX.resp != null) return; const i = +x.dataset.op, ok = EX.q.opcoes[i].ok, st = X.carregar(); EX.resp = i; if (ok) EX.certas++; X.registrar(st, EX.tipo, ok); X.salvar(st); desenha(); }));
  const sm = document.querySelector('[data-ex-som]'); if (sm) { sm.onclick = () => tocar(EX.q.som); }
}
function desenha() {
  const mod = ['escalas', 'braco', 'ritmos', 'escola', 'gloss', 'fav'].includes(S.aba) ? '' : `<div class="duas" style="margin-bottom:10px"><label class="campo"><span>Tom</span><select id="tm">${(S.modo === 'maior' ? T.TONICAS : T.TONICAS_MENOR).map((x) => `<option value="${x}" ${x === S.tom ? 'selected' : ''}>${esc(b(x))}</option>`).join('')}</select></label><label class="campo"><span>Modo</span><select id="md"><option value="maior" ${S.modo === 'maior' ? 'selected' : ''}>Maior</option><option value="menor" ${S.modo === 'menor' ? 'selected' : ''}>Menor</option></select></label></div>`;
  const tomSel = S.aba === 'escalas' ? `<label class="campo"><span>Tônica</span><select id="tm">${RAIZES.map((x) => `<option value="${x}" ${x === S.tom ? 'selected' : ''}>${esc(b(x))}</option>`).join('')}</select></label>` : '';
  const c = T.campo(S.tom, S.modo);
  $('#es').innerHTML = `<div class="duas" role="tablist" style="grid-template-columns:repeat(2,1fr);margin-bottom:10px">${ABAS.map(([k, n]) => `<button role="tab" data-ab="${k}" aria-pressed="${S.aba === k}" style="min-height:44px">${n}</button>`).join('')}</div>${mod}${tomSel}<div id="corpo">${({ campo: () => abaCampo(c), cad: abaCad, tend: abaTend, acorde: abaAcorde, escalas: abaEscalas, braco: abaBraco, ritmos: abaRitmos, escola: abaEscola, fav: abaFav, gloss: abaGloss }[S.aba])()}</div>`;
  document.querySelectorAll('[data-ab]').forEach((x) => (x.onclick = () => { S.aba = x.dataset.ab; if (S.aba === 'acorde') S.raiz = RAIZES.includes(S.tom) ? S.tom : S.raiz; desenha(); }));
  const tm = $('#tm'); if (tm) tm.onchange = () => { S.tom = tm.value; if (S.aba === 'acorde') S.raiz = S.tom; desenha(); };
  const md = $('#md'); if (md) md.onchange = () => { S.modo = md.value; S.tom = S.modo === 'maior' ? (T.TONICAS.includes(S.tom) ? S.tom : T.TONICAS.find((x) => T.lerNome(x).pc === T.lerNome(S.tom).pc) || 'C') : (T.TONICAS_MENOR.find((x) => T.lerNome(x).pc === T.lerNome(S.tom).pc) || 'A'); desenha(); };
  const bm = (id, k) => { const el = $(id); if (el) el.onchange = () => { S[k] = el.value; desenha(); }; }; bm('#br-r', 'braRaiz'); bm('#br-m', 'braModo'); bm('#br-e', 'braEsc'); bm('#br-a', 'braAc');
  document.querySelectorAll('[data-brg]').forEach((x) => (x.onclick = () => { S.braGraus = x.dataset.brg === '1'; desenha(); }));
  const rz = $('#rz'); if (rz) rz.onchange = () => { S.raiz = rz.value; S.vi = 0; desenha(); };
  document.querySelectorAll('[data-ct]').forEach((x) => (x.onclick = () => { const [m, n] = x.dataset.ct.split(':'); S.modo = m === 'M' ? 'maior' : 'menor'; S.tom = n; desenha(); }));
  document.querySelectorAll('[data-q]').forEach((x) => (x.onclick = () => { S.qual = x.dataset.q; S.vi = 0; desenha(); }));
  document.querySelectorAll('[data-vz]').forEach((x) => (x.onclick = () => { S.vi = +x.dataset.vz; desenha(); }));
  document.querySelectorAll('[data-vzp]').forEach((x) => (x.onclick = () => { S.vi = (S.vi || 0) + +x.dataset.vzp; if (S.vi < 0) S.vi = 9; desenha(); }));
  document.querySelectorAll('[data-fav]').forEach((x) => (x.onclick = () => { const ac = x.dataset.fav.split('|'), l = lerFav(); if (l.some((f) => f.ac.join('|') === ac.join('|') && f.tom === S.tom)) return aviso('Já está nas favoritas.'); l.push({ ac, tom: S.tom, modo: S.modo }); gravaFav(l); aviso('Salva nas favoritas.'); }));
  document.querySelectorAll('[data-fav-del]').forEach((x) => (x.onclick = () => { const l = lerFav(); l.splice(+x.dataset.favDel, 1); gravaFav(l); desenha(); }));
  const rt = $('#rt'); if (rt) rt.onchange = () => { S.ritmo = rt.value; desenha(); };
  const rp = $('#rt-p'); if (rp) rp.onclick = () => { const ac = contexto(); if (ac.state === 'suspended') ac.resume(); if (parar) parar(); parar = V.tocarRitmo(ac, V.RITMOS.find((x) => x.id === S.ritmo)); };
  if (S.aba === 'escola') ligaEscola();
  const et = $('#es-t'); if (et) et.onchange = () => { S.escala = et.value; desenha(); };
  document.querySelectorAll('[data-seq]').forEach((x) => (x.onclick = () => { const ns = x.dataset.seq.split('|'); if (x.dataset.linha) tocar(ns.map((n) => [n])); else tocar(ns.map(notasDe).filter((l) => l.length)); }));
  document.querySelectorAll('[data-cp]').forEach((x) => (x.onclick = async () => { try { await navigator.clipboard.writeText(x.dataset.cp); aviso('Cifra copiada. Cole no campo de cifra do projeto.'); } catch (e) { aviso('Não deu para copiar: ' + x.dataset.cp); } }));
}
export function ligar(ctx) { S.aba = ABAS.some((a) => a[0] === (ctx.q && ctx.q.aba)) ? ctx.q.aba : 'campo'; EX = null; desenha(); }
