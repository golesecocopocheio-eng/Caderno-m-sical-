// Estrutura da música: blocos (intro, verso, refrão…) com um acorde por compasso, escolhidos na escala do tom da música.
import { $, esc, aviso, debounce } from './util.js';
import { listar, obter, salvar } from '../dados/banco.js';
import { contexto } from '../audio/wav.js';
import * as T from '../teoria/teoria.js';

const TIPOS = [['Intro', '#5B6578'], ['Verso', '#4DC3FF'], ['Pré-refrão', '#7BE35A'], ['Refrão', '#FF7AC6'], ['Ponte', '#FFB84D'], ['Solo', '#C58CFF'], ['Final', '#FF6B6B']];
const COR = Object.fromEntries(TIPOS), FN = { Tônica: '#4DC3FF', Subdominante: '#7BE35A', Dominante: '#FF6B6B' };
const corFn = (f) => FN[String(f).split(' ')[0]] || '#5B6578';
const b = T.bonito, LARG = 58;
let P = null, C = null, SEL = { bl: 0, ci: 0 }, tocando = null;
const modoDe = (p) => (p.modo === 'm' ? 'menor' : 'maior');
const campoDe = (p) => T.campo(p.tom || 'C', modoDe(p));
const uid = () => 'b' + Math.random().toString(36).slice(2, 8);
function padrao(c) {
  const g = (...ns) => ns.map((n) => c[n - 1].nome), rep = (a, k) => Array.from({ length: k }, () => a).flat();
  const m = P && P.modo === 'm', base = m ? g(1, 6, 3, 7) : g(1, 5, 6, 4), ref = m ? g(6, 7, 1, 1) : g(4, 1, 5, 6);
  return [{ id: uid(), tipo: 'Intro', acordes: [c[0].nome, c[4].nome] }, { id: uid(), tipo: 'Verso', acordes: rep(base, 2) }, { id: uid(), tipo: 'Refrão', acordes: rep(ref, 2) }, { id: uid(), tipo: 'Ponte', acordes: g(6, 4, 1, 5) }, { id: uid(), tipo: 'Final', acordes: [c[0].nome, c[0].nome] }];
}
const guarda = debounce(async () => { if (!P) return; const q = await obter(P.id); if (!q) return; q.estrutura = P.estrutura; await salvar(q); }, 400);
const romDe = (nome) => { const x = C.find((k) => k.nome === nome); return x ? x.rom : ''; };

export async function telaEscolher() {
  const l = await listar();
  return `<main class="tela"><h1>Estrutura da música</h1><p class="mute">Monte os blocos da música (intro, verso, refrão…) e escolha o acorde de cada compasso dentro da escala do tom.</p>
  ${l.length ? `<div class="lista" style="margin-top:12px">${l.map((p) => `<button class="item" data-es="${p.id}"><span class="tom">${esc(p.tom)}${p.modo === 'm' ? 'm' : ''}</span><span class="t"><b>${esc(p.titulo)}</b><small>${p.bpm} BPM · ${(p.estrutura || []).length} bloco(s)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Ainda não há músicas.</b></p><button class="ouro" id="novo">Novo projeto</button></div>'}</main>`;
}
export function ligarEscolher(ctx) { document.querySelectorAll('[data-es]').forEach((x) => (x.onclick = () => ctx.ir('/estrutura/' + x.dataset.es))); const n = $('#novo'); if (n) n.onclick = () => ctx.ir('/biblioteca'); }
export async function telaEstrutura(id) {
  const p = await obter(id); if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei essa música.</b></p></div></main>';
  return `<main class="tela"><div id="est2"></div></main>`;
}
export function ligarEstrutura(ctx, p) {
  P = p; C = campoDe(p); if (!P.estrutura || !P.estrutura.length) { P.estrutura = padrao(C); guarda(); } SEL = { bl: 0, ci: 0 };
  const desenha = () => {
    const E = P.estrutura, bpm = P.bpm || 100, comp = P.compasso || '4/4', total = E.reduce((s, x) => s + x.acordes.length, 0), bl = E[SEL.bl] || E[0];
    let n = 0; const numeros = E.map((x) => x.acordes.map(() => `<div class="cel num">${++n}</div>`).join('')).join('');
    const blocos = E.map((x, i) => `<button class="blk ${i === SEL.bl ? 'on' : ''}" data-bl="${i}" style="width:${x.acordes.length * LARG}px;--cor:${COR[x.tipo] || '#5B6578'}">${esc(x.tipo)}<small>${x.acordes.length} comp.</small></button>`).join('');
    const cels = E.map((x, i) => x.acordes.map((a, k) => `<button class="cel ac ${i === SEL.bl && k === SEL.ci ? 'on' : ''}" data-ci="${i}:${k}" style="--cor:${COR[x.tipo] || '#5B6578'}"><b>${esc(b(a))}</b><small>${esc(romDe(a))}</small></button>`).join('')).join('');
    $('#est2').innerHTML = `<div class="card" style="gap:8px"><div class="linha"><span class="chip ok">${esc(P.tom)}${P.modo === 'm' ? 'm' : ''} ${P.modo === 'm' ? 'menor' : 'maior'}</span><span class="chip">${bpm} BPM</span><span class="chip">${esc(comp)}</span><span class="chip">${total} compassos</span></div>
      <div class="linha"><button class="ouro" id="es-p" style="flex:1">${tocando ? '■ Parar' : '▶ Ouvir a música'}</button></div></div>
    <h2>Escala de ${esc(b(P.tom))}${P.modo === 'm' ? 'm' : ''}: toque num acorde para colocar no compasso escolhido</h2>
    <div class="escala">${C.map((c) => `<button data-ac="${esc(c.nome)}" style="--cor:${corFn(c.fn)}"><b>${esc(b(c.nome))}</b><small>${esc(c.rom)} · ${esc(c.fn.split(' ')[0])}</small></button>`).join('')}</div>
    <h2>Música inteira</h2><div class="rolagem" id="rol"><div class="linhaE" style="width:${total * LARG}px">${numeros}</div><div class="linhaE" style="width:${total * LARG}px">${blocos}</div><div class="linhaE" style="width:${total * LARG}px">${cels}</div></div>
    <h2>Bloco escolhido: ${esc(bl.tipo)}</h2><div class="card" style="gap:8px"><label class="campo" style="margin:0"><span>Tipo do bloco</span><select id="es-t">${TIPOS.map(([t]) => `<option ${t === bl.tipo ? 'selected' : ''}>${t}</option>`).join('')}</select></label>
      <div class="duas"><button id="es-menos">− compasso</button><button id="es-mais">+ compasso</button></div><div class="duas"><button id="es-esq">‹ Mover</button><button id="es-dir">Mover ›</button></div><div class="duas"><button id="es-dup">Duplicar bloco</button><button class="perigo" id="es-del">Apagar bloco</button></div>
      <button id="es-sug">Sugerir uma progressão para este bloco</button></div>
    <h2>Novo bloco no fim</h2><div class="chips">${TIPOS.map(([t]) => `<button data-novo="${t}">${t}</button>`).join('')}</div>
    <p class="mute peq">Tudo é salvo sozinho na música. A escala e os acordes seguem o tom da música; para mudar o tom, abra a música.</p>`;
    $('#es-p').onclick = () => (tocando ? parar() : ouvir());
    document.querySelectorAll('[data-bl]').forEach((x) => (x.onclick = () => { SEL = { bl: +x.dataset.bl, ci: 0 }; desenha(); }));
    document.querySelectorAll('[data-ci]').forEach((x) => (x.onclick = () => { const [i, k] = x.dataset.ci.split(':').map(Number); SEL = { bl: i, ci: k }; desenha(); }));
    document.querySelectorAll('[data-ac]').forEach((x) => (x.onclick = () => { const q = E[SEL.bl]; if (!q) return; q.acordes[SEL.ci] = x.dataset.ac; avancar(q); guarda(); desenha(); toque(x.dataset.ac); }));
    const mudar = (f) => { f(); SEL.bl = Math.max(0, Math.min(P.estrutura.length - 1, SEL.bl)); SEL.ci = Math.max(0, Math.min((P.estrutura[SEL.bl] || { acordes: [0] }).acordes.length - 1, SEL.ci)); guarda(); desenha(); };
    $('#es-t').onchange = (e) => mudar(() => { bl.tipo = e.target.value; });
    $('#es-mais').onclick = () => mudar(() => { bl.acordes.push(bl.acordes[bl.acordes.length - 1] || C[0].nome); });
    $('#es-menos').onclick = () => mudar(() => { if (bl.acordes.length > 1) bl.acordes.pop(); else aviso('O bloco precisa de pelo menos 1 compasso.'); });
    $('#es-esq').onclick = () => mudar(() => { if (SEL.bl > 0) { [E[SEL.bl - 1], E[SEL.bl]] = [E[SEL.bl], E[SEL.bl - 1]]; SEL.bl--; } });
    $('#es-dir').onclick = () => mudar(() => { if (SEL.bl < E.length - 1) { [E[SEL.bl + 1], E[SEL.bl]] = [E[SEL.bl], E[SEL.bl + 1]]; SEL.bl++; } });
    $('#es-dup').onclick = () => mudar(() => { E.splice(SEL.bl + 1, 0, { id: uid(), tipo: bl.tipo, acordes: [...bl.acordes] }); SEL.bl++; });
    $('#es-del').onclick = () => { if (E.length < 2) return aviso('A música precisa de pelo menos um bloco.'); if (!confirm('Apagar o bloco "' + bl.tipo + '"?')) return; mudar(() => { E.splice(SEL.bl, 1); }); };
    $('#es-sug').onclick = () => { const l = T.progressoes(P.tom, modoDe(P)); SUG = (SUG + 1) % l.length; const pr = l[SUG]; mudar(() => { const n = bl.acordes.length; bl.acordes = Array.from({ length: n }, (_, i) => pr.ac[i % pr.ac.length]); }); aviso('Progressão ' + pr.rom + ': ' + pr.txt); };
    document.querySelectorAll('[data-novo]').forEach((x) => (x.onclick = () => mudar(() => { E.push({ id: uid(), tipo: x.dataset.novo, acordes: Array.from({ length: 4 }, (_, i) => C[[0, 4, 5, 3][i]].nome) }); SEL = { bl: E.length - 1, ci: 0 }; })));
    const a = document.querySelector('.cel.ac.on'); if (a && !tocando) a.scrollIntoView({ block: 'nearest', inline: 'center' });
  };
  let SUG = -1; const avancar = (q) => { if (SEL.ci < q.acordes.length - 1) SEL.ci++; };
  const notasDe = (nome) => { const m = /^([A-G][b#]?)(.*)$/.exec(nome); if (!m) return []; const v = T.variantes(m[1]); const f = v.find((x) => x.cifra === nome) || v.find((x) => x.cifra === m[1] + (m[2].startsWith('m') && !m[2].startsWith('maj') ? 'm' : '')) || v[0]; return f ? f.notas : []; };
  const nota = (ac, ns, t, dur) => { const fr = T.freqs(ns, 3), g = ac.createGain(); g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(0.28 / Math.sqrt(fr.length), t + 0.02); g.gain.exponentialRampToValueAtTime(0.001, t + dur); g.connect(ac.destination); const os = []; for (const f of fr) { const o = ac.createOscillator(); o.type = 'triangle'; o.frequency.value = f; o.connect(g); o.start(t); o.stop(t + dur + 0.05); os.push(o); } return os; };
  const toque = (nome) => { const ac = contexto(); if (ac.state === 'suspended') ac.resume(); nota(ac, notasDe(nome), ac.currentTime + 0.03, 1.2); };
  const parar = () => { if (tocando) { tocando.os.forEach((o) => { try { o.stop(); } catch (e) {} }); tocando.ids.forEach(clearTimeout); tocando = null; document.querySelectorAll('.cel.ac.tocando').forEach((e) => e.classList.remove('tocando')); const bt = $('#es-p'); if (bt) bt.textContent = '▶ Ouvir a música'; } };
  const ouvir = () => {
    const ac = contexto(); if (ac.state === 'suspended') ac.resume(); const [nn, dn] = String(P.compasso || '4/4').split('/').map(Number), seg = ((nn || 4) * 4 / (dn || 4)) * 60 / (P.bpm || 100); let t = ac.currentTime + 0.1, k = 0; tocando = { os: [], ids: [] };
    P.estrutura.forEach((x) => x.acordes.forEach((a) => { tocando.os.push(...nota(ac, notasDe(a), t, seg * 0.95)); const idx = k++, espera = (t - ac.currentTime) * 1000; tocando.ids.push(setTimeout(() => { document.querySelectorAll('.cel.ac.tocando').forEach((e) => e.classList.remove('tocando')); const el = document.querySelectorAll('.cel.ac')[idx]; if (el) { el.classList.add('tocando'); el.scrollIntoView({ block: 'nearest', inline: 'center' }); } }, espera)); t += seg; }));
    tocando.ids.push(setTimeout(parar, (t - ac.currentTime) * 1000 + 100)); const bt = $('#es-p'); if (bt) bt.textContent = '■ Parar';
  };
  desenha();
}
export function sair() { if (tocando) { tocando.os.forEach((o) => { try { o.stop(); } catch (e) {} }); tocando.ids.forEach(clearTimeout); tocando = null; } }
