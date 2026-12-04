// Exercícios de teoria e de ouvido. Cada pergunta tem uma só resposta certa.
import { lerNome, nota, campo, TONICAS, TONICAS_MENOR, relativa, bonito } from './teoria.js';
export const PT = { C: 'Dó', D: 'Ré', E: 'Mi', F: 'Fá', G: 'Sol', A: 'Lá', B: 'Si' };
export const pt = (n) => PT[n[0]] + n.slice(1).replace(/##/g, '𝄪').replace(/bb/g, '𝄫').replace(/#/g, '♯').replace(/b/g, '♭');
const ptAc = (nome) => { const m = /^([A-G][b#]?)(.*)$/.exec(nome); return pt(m[1]) + m[2]; };
const sorteia = (a, r) => a[Math.floor(r() * a.length)];
const embaralha = (a, r) => { const x = a.slice(); for (let i = x.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [x[i], x[j]] = [x[j], x[i]]; } return x; };
const FACEIS = ['C', 'G', 'D', 'F', 'A', 'E', 'Bb'];
const tonsNivel = (nv) => (nv <= 1 ? FACEIS.slice(0, 5) : nv === 2 ? FACEIS : TONICAS);
const opcoes = (certa, erradas, r, fmt = (x) => x) => { const u = [...new Set(erradas.filter((e) => e !== certa && !/undefined/.test(e)))]; const op = embaralha([certa, ...embaralha(u, r).slice(0, 3)], r); return op.map((t) => ({ txt: fmt(t), ok: t === certa })); };

const INTERVALOS = [['segunda maior', 2, 2], ['terça menor', 3, 3], ['terça maior', 4, 3], ['quarta justa', 5, 4], ['quinta justa', 7, 5], ['sexta maior', 9, 6], ['sétima menor', 10, 7], ['sétima maior', 11, 7]];
export const TIPOS = [
  { id: 'intervalos', nome: 'Intervalos', desc: 'Qual é a quinta de Dó? A terça menor de Lá?' },
  { id: 'escalas', nome: 'Formação de escalas', desc: 'Quais notas formam a escala de Ré maior?' },
  { id: 'campo', nome: 'Campo harmônico', desc: 'Qual acorde é o IV de Ré maior? Qual a relativa menor de Dó?' },
  { id: 'triades', nome: 'Tríades e acordes com sétima', desc: 'Quais notas formam Dm? E G7?' },
  { id: 'ouvido-int', nome: 'Ouvido: intervalos', desc: 'Escute duas notas e diga o intervalo.' },
  { id: 'ouvido-acorde', nome: 'Ouvido: acordes', desc: 'Escute o acorde: maior, menor, diminuto ou com sétima?' },
  { id: 'ouvido-tom', nome: 'Ouvido: tonalidade', desc: 'Escute uma cadência e descubra se o tom é maior ou menor.' },
];
export function gerar(tipo, nivel, r = Math.random) {
  const tons = tonsNivel(nivel);
  if (tipo === 'intervalos') {
    const raiz = sorteia(tons, r), [nm, s, g] = sorteia(nivel <= 1 ? INTERVALOS.slice(0, 5) : INTERVALOS, r), certa = nota(lerNome(raiz), s, g), t = lerNome(raiz);
    const err = [nota(t, s + 1, g), nota(t, s - 1, g), nota(t, s + 2, g), nota(t, s - 2, g), nota(t, s, g === 7 ? 6 : g + 1), nota(t, s + 1, g === 1 ? 2 : g - 1)].filter((x) => x !== certa);
    return { tipo, pergunta: `Qual é a ${nm.replace(' justa', '')} de ${pt(raiz)}?`, opcoes: opcoes(certa, err, r, pt), explica: `A ${nm} de ${pt(raiz)} fica ${s} semitom(ns) acima: ${pt(certa)}.`, som: [[raiz], [certa]] };
  }
  if (tipo === 'escalas') {
    const raiz = sorteia(tons, r), esc = campoNotas(raiz), certa = esc.join(' ');
    const alt = esc.slice(); const i = 1 + Math.floor(r() * 6); const x = lerNome(alt[i]); alt[i] = nota({ l: x.l, pc: x.pc }, 1, 1);
    const fals = (k) => { const a = esc.slice(); const q = lerNome(a[k]); a[k] = nota(q, 11, 1); return a.join(' '); };
    return { tipo, pergunta: `Quais notas formam a escala de ${pt(raiz)} maior?`, opcoes: opcoes(certa, [alt.join(' '), fals(2), fals(6), fals(3), esc.slice().reverse().join(' ')], r, (t) => t.split(' ').map(pt).join(' · ')), explica: `Tom, tom, semitom, tom, tom, tom, semitom a partir de ${pt(raiz)}: ${esc.map(pt).join(' ')}.`, som: esc.map((n) => [n]).concat([[esc[0]]]) };
  }
  if (tipo === 'campo') {
    const q = Math.floor(r() * 3), raiz = sorteia(tons, r), c = campo(raiz, 'maior');
    if (q === 0) { const g = sorteia([2, 3, 4, 5, 6], r), certa = c[g - 1].nome; return { tipo, pergunta: `Em ${pt(raiz)} maior, qual acorde é o ${c[g - 1].rom}?`, opcoes: opcoes(certa, c.map((a) => a.nome), r, ptAc), explica: `O campo de ${pt(raiz)} maior: ${c.map((a) => ptAc(a.nome)).join(', ')}. O ${c[g - 1].rom} é ${ptAc(certa)}.`, som: [c[g - 1].notas] }; }
    if (q === 1) { const certa = relativa(raiz, 'maior'), erradas = [relativa(TONICAS[(TONICAS.indexOf(raiz) + 1) % 12], 'maior'), c[1].nome, c[2].nome, c[4].nome, c[0].nome + 'm']; return { tipo, pergunta: `Qual é a relativa menor de ${pt(raiz)} maior?`, opcoes: opcoes(certa, erradas, r, ptAc), explica: `A relativa menor começa na sexta nota da escala: ${ptAc(certa)}.`, som: null }; }
    const certa = [c[0], c[1], c[2], c[3], c[4], c[5]].map((a) => a.nome).slice(0, 3).join(' ');
    const g = sorteia([2, 3, 4, 5, 6], r), func = ['Tônica', 'Subdominante', 'Dominante'], f = c[g - 1].fn.split(' ')[0]; const cert = c[g - 1].nome;
    return { tipo, pergunta: `Em ${pt(raiz)} maior, o ${c[g - 1].rom} (${ptAc(cert)}) tem função de…`, opcoes: opcoes(f, func, r), explica: `${ptAc(cert)} é ${f.toLowerCase()} no campo de ${pt(raiz)} maior.`, som: [c[g - 1].notas] };
  }
  if (tipo === 'triades') {
    const raiz = sorteia(tons, r), t = lerNome(raiz), formas = [['', [[0, 1], [4, 3], [7, 5]], 'maior'], ['m', [[0, 1], [3, 3], [7, 5]], 'menor'], ['dim', [[0, 1], [3, 3], [6, 5]], 'diminuto'], ['7', [[0, 1], [4, 3], [7, 5], [10, 7]], 'com sétima'], ['m7', [[0, 1], [3, 3], [7, 5], [10, 7]], 'menor com sétima'], ['maj7', [[0, 1], [4, 3], [7, 5], [11, 7]], 'com sétima maior']];
    const lista = nivel <= 1 ? formas.slice(0, 2) : nivel === 2 ? formas.slice(0, 4) : formas, f = sorteia(lista, r), ns = (fm) => fm[1].map(([s, g]) => nota(t, s, g));
    const certa = ns(f).join(' '); return { tipo, pergunta: `Quais notas formam ${pt(raiz)}${f[0]} (${f[2]})?`, opcoes: opcoes(certa, formas.filter((x) => x !== f).map((x) => ns(x).join(' ')), r, (x) => x.split(' ').map(pt).join(' · ')), explica: `${ptAc(raiz + f[0])} = ${certa.split(' ').map(pt).join(' · ')}.`, som: [ns(f)] };
  }
  if (tipo === 'ouvido-int') {
    const raiz = sorteia(tons, r), lst = nivel <= 1 ? INTERVALOS.filter((x) => [3, 4, 7].includes(x[1])) : INTERVALOS, [nm, s, g] = sorteia(lst, r), o = nota(lerNome(raiz), s, g);
    return { tipo, pergunta: 'Escute as duas notas. Qual é o intervalo?', opcoes: opcoes(nm, lst.map((x) => x[0]), r), explica: `Era uma ${nm}: de ${pt(raiz)} para ${pt(o)}.`, som: [[raiz], [o]], tocarLabel: 'Ouvir as duas notas' };
  }
  if (tipo === 'ouvido-acorde') {
    const raiz = sorteia(tons, r), t = lerNome(raiz), fm = [['maior', [[0, 1], [4, 3], [7, 5]]], ['menor', [[0, 1], [3, 3], [7, 5]]], ['diminuto', [[0, 1], [3, 3], [6, 5]]], ['com sétima (dominante)', [[0, 1], [4, 3], [7, 5], [10, 7]]]], lst = nivel <= 1 ? fm.slice(0, 2) : nivel === 2 ? fm.slice(0, 3) : fm, f = sorteia(lst, r);
    return { tipo, pergunta: 'Escute o acorde. Como ele é?', opcoes: opcoes(f[0], lst.map((x) => x[0]), r), explica: `Era um acorde ${f[0]} (${pt(raiz)}).`, som: [f[1].map(([s, g]) => nota(t, s, g))], tocarLabel: 'Ouvir o acorde' };
  }
  const raiz = sorteia(tons, r), maior = r() < 0.5, c = campo(raiz, maior ? 'maior' : 'menor');
  return { tipo: 'ouvido-tom', pergunta: 'Escute a sequência. O tom é maior ou menor?', opcoes: [{ txt: 'Maior', ok: maior }, { txt: 'Menor', ok: !maior }], explica: `Era ${maior ? 'maior' : 'menor'} (${pt(raiz)}): I – IV – V – I.`, som: [c[0], c[3], c[4], c[0]].map((a) => a.notas), tocarLabel: 'Ouvir a sequência' };
}
function campoNotas(raiz) { return campo(raiz, 'maior').map((a) => a.raiz); }
// ----- pontuação e histórico
const CH = 'clan-escola-v1';
export function carregar() { try { return JSON.parse(localStorage.getItem(CH)) || novo(); } catch (e) { return novo(); } }
const novo = () => ({ pontos: 0, acertos: 0, total: 0, tipos: {}, historico: [] });
export function salvar(s) { try { localStorage.setItem(CH, JSON.stringify(s)); } catch (e) {} }
export const nivelDe = (pontos) => Math.min(4, 1 + Math.floor(pontos / 150));
export function registrar(s, tipo, acertou) { s.total++; if (acertou) { s.acertos++; s.pontos += 10; } const t = (s.tipos[tipo] = s.tipos[tipo] || { a: 0, t: 0 }); t.t++; if (acertou) t.a++; return s; }
export function maisDificil(s) { const l = Object.entries(s.tipos).filter(([, v]) => v.t >= 3).map(([k, v]) => [k, v.a / v.t]).sort((a, b) => a[1] - b[1]); return l.length && l[0][1] < 0.8 ? l[0][0] : null; }
