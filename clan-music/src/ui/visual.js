// Desenhos em SVG para estudar: teclado, braço do violão, diagramas de acorde, círculo das quintas.
import { lerNome, TONICAS, TONICAS_MENOR, bonito } from '../teoria/teoria.js';
const OURO = '#5B3DF5', ROXO = '#8C9BFF', LIN = '#B7C0D4', BR = '#121826', PR = '#FFFFFF', MU = '#5B6578';
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// notas: nomes (ex.: ['C','E','G']), raiz: nome da fundamental
export function piano(notas, raiz, oit = 2) {
  const pcs = new Set(notas.map((n) => lerNome(n).pc)), rpc = raiz ? lerNome(raiz).pc : -1, brancas = [0, 2, 4, 5, 7, 9, 11], pretas = { 1: 0, 3: 1, 6: 3, 8: 4, 10: 5 }, W = 22, H = 84, n = 7 * oit, tw = n * W; let s = `<svg viewBox="0 0 ${tw} ${H + 14}" role="img" aria-label="Teclado de piano com as notas: ${esc(notas.join(' '))}" style="width:100%;max-width:${tw * 1.6}px">`;
  for (let o = 0; o < oit; o++) brancas.forEach((pc, i) => { const x = (o * 7 + i) * W, on = pcs.has(pc); s += `<rect x="${x}" y="0" width="${W}" height="${H}" fill="${on ? (pc === rpc ? OURO : ROXO) : BR}" stroke="#222" rx="2"/>`; if (on) s += `<text x="${x + W / 2}" y="${H - 6}" text-anchor="middle" font-size="9" font-weight="700" fill="${PR}">${esc(bonito(notas.find((q) => lerNome(q).pc === pc)))}</text>`; });
  for (let o = 0; o < oit; o++) for (const [pc, i] of Object.entries(pretas)) { const x = (o * 7 + i) * W + W * 0.68, on = pcs.has(+pc); s += `<rect x="${x}" y="0" width="${W * 0.62}" height="${H * 0.6}" fill="${on ? (+pc === rpc ? OURO : ROXO) : '#111'}" stroke="#000" rx="2"/>`; if (on) s += `<text x="${x + W * 0.31}" y="${H * 0.6 - 5}" text-anchor="middle" font-size="7" font-weight="700" fill="${PR}">${esc(bonito(notas.find((q) => lerNome(q).pc === +pc)))}</text>`; }
  return s + '</svg>';
}
const CORDAS = [4, 9, 2, 7, 11, 4]; // E A D G B E (grave para agudo)
// braço do violão com as notas de uma escala/acorde destacadas (trastes 0 a 15)
export function braco(notas, raiz, trastes = 15) {
  const pcs = new Set(notas.map((n) => lerNome(n).pc)), rpc = raiz ? lerNome(raiz).pc : -1, ML = 16, W = 22, SP = 16, w = ML + (trastes + 1) * W + 4, h = SP * 5 + 30; let s = `<svg viewBox="0 0 ${w} ${h}" role="img" aria-label="Braço do violão" style="width:100%;min-width:520px">`;
  for (let f = 0; f <= trastes; f++) s += `<line x1="${ML + f * W}" y1="6" x2="${ML + f * W}" y2="${6 + SP * 5}" stroke="${f === 0 ? BR : LIN}" stroke-width="${f === 0 ? 3 : 1}"/>`;
  for (let c = 0; c < 6; c++) s += `<line x1="${ML}" y1="${6 + SP * (5 - c)}" x2="${ML + trastes * W}" y2="${6 + SP * (5 - c)}" stroke="${MU}" stroke-width="${1 + (5 - c) * 0.15}"/>`;
  for (const f of [3, 5, 7, 9, 12, 15]) if (f <= trastes) s += `<text x="${ML + (f - 0.5) * W}" y="${h - 4}" text-anchor="middle" font-size="9" fill="${MU}">${f}</text>`;
  CORDAS.forEach((base, c) => { for (let f = 0; f <= trastes; f++) { const pc = (base + f) % 12; if (!pcs.has(pc)) continue; const x = f === 0 ? ML - 8 : ML + (f - 0.5) * W, y = 6 + SP * (5 - c), nome = notas.find((q) => lerNome(q).pc === pc); s += `<circle cx="${x}" cy="${y}" r="6.8" fill="hsl(${(pc * 30 + 350) % 360} 85% 55%)" stroke="${pc === rpc ? '#fff' : 'none'}" stroke-width="1.6"/><text x="${x}" y="${y + 3}" text-anchor="middle" font-size="7.5" font-weight="700" fill="${PR}">${esc(bonito(nome))}</text>`; } });
  return `<div style="overflow-x:auto">${s}</svg></div>`;
}
// braço inteiro (0 a 12) com notas coloridas, para explorar escalas, acordes e intervalos
const GRAUS12 = ['1', '♭2', '2', '♭3', '3', '4', '♭5', '5', '♭6', '6', '♭7', '7'];
export function bracoExplorar(mapa, rpc, graus = false, trastes = 12) { // mapa: Map(pc -> nome da nota)
  const ML = 30, W = 52, SP = 30, TOP = 16, w = ML + trastes * W + 14, h = TOP + SP * 5 + 44; let s = `<svg viewBox="0 0 ${w} ${h}" role="img" aria-label="Braço do violão com as notas escolhidas" style="width:100%;min-width:680px;display:block">`;
  s += `<rect x="${ML}" y="${TOP - 10}" width="${trastes * W}" height="${SP * 5 + 20}" fill="#5a3a22" rx="4"/>`;
  for (const f of [3, 5, 7, 9, 12]) if (f <= trastes) { const x = ML + (f - 0.5) * W; s += f === 12 ? `<circle cx="${x}" cy="${TOP + SP * 1.5}" r="5" fill="#d9c7a8" opacity=".7"/><circle cx="${x}" cy="${TOP + SP * 3.5}" r="5" fill="#d9c7a8" opacity=".7"/>` : `<circle cx="${x}" cy="${TOP + SP * 2.5}" r="5" fill="#d9c7a8" opacity=".7"/>`; }
  for (let f = 0; f <= trastes; f++) s += `<line x1="${ML + f * W}" y1="${TOP - 10}" x2="${ML + f * W}" y2="${TOP + SP * 5 + 10}" stroke="${f === 0 ? '#121826' : '#cfc7b8'}" stroke-width="${f === 0 ? 5 : 2}"/>`;
  for (let c = 0; c < 6; c++) s += `<line x1="${ML}" y1="${TOP + SP * (5 - c)}" x2="${ML + trastes * W}" y2="${TOP + SP * (5 - c)}" stroke="#e8dcc4" stroke-width="${1 + c * 0.25}" opacity=".85"/>`;
  CORDAS.forEach((base, c) => { for (let f = 0; f <= trastes; f++) { const pc = (base + f) % 12; if (!mapa.has(pc)) continue; const x = f === 0 ? ML - 14 : ML + (f - 0.5) * W, y = TOP + SP * (5 - c), rot = graus ? GRAUS12[(pc - rpc + 12) % 12] : bonito(mapa.get(pc));
    s += `<circle cx="${x}" cy="${y}" r="12.5" fill="hsl(${(pc * 30 + 350) % 360} 85% 55%)" stroke="${pc === rpc ? '#fff' : '#F3F5FA'}" stroke-width="${pc === rpc ? 2.5 : 1}"/><text x="${x}" y="${y + 4}" text-anchor="middle" font-size="11.5" font-weight="800" fill="#071018">${esc(rot)}</text>`; } });
  for (let f = 1; f <= trastes; f++) s += `<text x="${ML + (f - 0.5) * W}" y="${h - 8}" text-anchor="middle" font-size="12" fill="${MU}">${f}</text>`;
  return `<div style="overflow-x:auto;border-radius:12px">${s}</svg></div>`;
}
// ---------- diagramas de acorde (cordas da 6ª para a 1ª; null = não toca, 0 = solta)
const FORMA_E = { '': [0, 2, 2, 1, 0, 0], m: [0, 2, 2, 0, 0, 0], 7: [0, 2, 0, 1, 0, 0], m7: [0, 2, 0, 0, 0, 0], maj7: [0, 2, 1, 1, 0, 0] };
const FORMA_A = { '': [null, 0, 2, 2, 2, 0], m: [null, 0, 2, 2, 1, 0], 7: [null, 0, 2, 0, 2, 0], m7: [null, 0, 2, 0, 1, 0], maj7: [null, 0, 2, 1, 2, 0] };
const ABERTOS = { C: [null, 3, 2, 0, 1, 0], D: [null, null, 0, 2, 3, 2], E: [0, 2, 2, 1, 0, 0], G: [3, 2, 0, 0, 0, 3], A: [null, 0, 2, 2, 2, 0], Am: [null, 0, 2, 2, 1, 0], Dm: [null, null, 0, 2, 3, 1], Em: [0, 2, 2, 0, 0, 0], G7: [3, 2, 0, 0, 0, 1], C7: [null, 3, 2, 3, 1, 0], D7: [null, null, 0, 2, 1, 2], E7: [0, 2, 0, 1, 0, 0], A7: [null, 0, 2, 0, 2, 0], B7: [null, 2, 1, 2, 0, 2], Cmaj7: [null, 3, 2, 0, 0, 0], Fmaj7: [null, null, 3, 2, 1, 0], Gmaj7: [3, 2, 0, 0, 0, 2], Amaj7: [null, 0, 2, 1, 2, 0], Dmaj7: [null, null, 0, 2, 2, 2], Em7: [0, 2, 0, 0, 0, 0], Am7: [null, 0, 2, 0, 1, 0], Dm7: [null, null, 0, 2, 1, 1] };
export function diagrama(titulo, casas, sub = '') {
  const fr = casas.filter((x) => x != null && x > 0), ini = fr.length && Math.max(...fr) > 4 ? Math.min(...fr) : 1, W = 70, H = 84, ML = 14, MT = 18, DX = 10, DY = 14; let s = `<svg viewBox="0 0 ${W + 14} ${H + 20}" role="img" aria-label="Diagrama de ${esc(titulo)}" style="width:100%;max-width:130px"><text x="${(W + 14) / 2}" y="10" text-anchor="middle" font-size="10" font-weight="700" fill="${BR}">${esc(bonito(titulo))}</text>`;
  for (let c = 0; c < 6; c++) s += `<line x1="${ML + c * DX}" y1="${MT}" x2="${ML + c * DX}" y2="${MT + DY * 5}" stroke="${MU}"/>`;
  for (let f = 0; f <= 5; f++) s += `<line x1="${ML}" y1="${MT + f * DY}" x2="${ML + 5 * DX}" y2="${MT + f * DY}" stroke="${f === 0 && ini === 1 ? BR : LIN}" stroke-width="${f === 0 && ini === 1 ? 3 : 1}"/>`;
  if (ini > 1) s += `<text x="${ML + 5 * DX + 4}" y="${MT + DY * 0.8}" font-size="9" fill="${MU}">${ini}ª</text>`;
  casas.forEach((f, c) => { const x = ML + c * DX; if (f == null) s += `<text x="${x}" y="${MT - 3}" text-anchor="middle" font-size="9" fill="${MU}">×</text>`; else if (f === 0) s += `<circle cx="${x}" cy="${MT - 6}" r="2.6" fill="none" stroke="${MU}"/>`; else s += `<circle cx="${x}" cy="${MT + (f - ini + 0.5) * DY}" r="4.2" fill="${OURO}"/>`; });
  return s + `</svg>${sub ? `<div class="mute peq" style="text-align:center">${esc(sub)}</div>` : ''}`;
}
const trasteDe = (raizPc, cordaPc) => (raizPc - cordaPc + 12) % 12;
// qual: '', 'm', '7', 'm7', 'maj7'
export function diagramasDoAcorde(raiz, qual) {
  const pc = lerNome(raiz).pc, nome = raiz + qual, out = [];
  if (ABERTOS[nome]) out.push(diagrama(nome, ABERTOS[nome], 'Aberto'));
  const fe = trasteDe(pc, 4), fa = trasteDe(pc, 9);
  const e = FORMA_E[qual], a = FORMA_A[qual];
  if (e) { const c = e.map((x) => (x == null ? null : x + fe)); if (!(fe === 0 && ABERTOS[nome])) out.push(diagrama(nome, c, fe ? `Pestana na casa ${fe} (forma de Mi)` : 'Forma de Mi')); }
  if (a) { const c = a.map((x) => (x == null ? null : x + fa)); if (!(fa === 0 && ABERTOS[nome])) out.push(diagrama(nome, c, fa ? `Pestana na casa ${fa} (forma de Lá)` : 'Forma de Lá')); }
  return out;
}

// ---------- tela de acorde no estilo dos apps de violão: nome e graus, diagrama grande, gráfico dos graus, outras posições e braço
const MIDI_CORDAS = [40, 45, 50, 55, 59, 64];
const GRAU_NOME = ['R', '♭2', '2', '3m', '3', '4', '♭5', '5', '♭6', '6', '7m', '7'];
export function formasDoAcorde(raiz, qual) {
  const pc = lerNome(raiz).pc, nome = raiz + qual, out = [], fe = trasteDe(pc, 4), fa = trasteDe(pc, 9), e = FORMA_E[qual], a = FORMA_A[qual];
  if (ABERTOS[nome]) out.push({ casas: ABERTOS[nome], rot: 'Aberto' });
  if (e && !(fe === 0 && ABERTOS[nome])) out.push({ casas: e.map((x) => (x == null ? null : x + fe)), rot: fe ? 'Pestana ' + fe + ' (forma de Mi)' : 'Forma de Mi' });
  if (a && !(fa === 0 && ABERTOS[nome])) out.push({ casas: a.map((x) => (x == null ? null : x + fa)), rot: fa ? 'Pestana ' + fa + ' (forma de Lá)' : 'Forma de Lá' });
  return out;
}
function diagGrande(casas, mapa, rpc, mini = false) {
  const fr = casas.filter((x) => x != null && x > 0), ini = fr.length && Math.max(...fr) > 4 ? Math.min(...fr) : 1, k = mini ? 0.42 : 1, SX = 30 * k, SY = 46 * k, X0 = 44 * k, Y0 = 48 * k, R = 12 * k, W = X0 + SX * 5 + 24 * k, H = Y0 + SY * 4 + 14 * k;
  let s = `<svg viewBox="0 0 ${W} ${H}" style="width:100%;display:block" role="img" aria-label="Diagrama do acorde">`;
  const min = fr.length ? Math.min(...fr) : 0, mesmos = casas.map((f, c) => (f === min && min > 0 ? c : -1)).filter((c) => c >= 0);
  for (let c = 0; c < 6; c++) s += `<line x1="${X0 + c * SX}" y1="${Y0}" x2="${X0 + c * SX}" y2="${Y0 + SY * 4}" stroke="#2b3138" stroke-width="${mini ? 1 : 1.6}"/>`;
  for (let r = 0; r <= 4; r++) s += `<line x1="${X0}" y1="${Y0 + r * SY}" x2="${X0 + SX * 5}" y2="${Y0 + r * SY}" stroke="#2b3138" stroke-width="${r === 0 && ini === 1 ? (mini ? 3 : 7) : mini ? 1 : 1.6}"/>`;
  if (mesmos.length >= 3 && min > 0) { const cy = Y0 + (min - ini + 0.5) * SY; s += `<rect x="${X0 + mesmos[0] * SX - R}" y="${cy - R}" width="${(mesmos[mesmos.length - 1] - mesmos[0]) * SX + 2 * R}" height="${2 * R}" rx="${R}" fill="#d5dadf"/>`; }
  if (!mini) for (let r = 0; r < 4; r++) s += `<text x="${X0 - 26}" y="${Y0 + (r + 0.5) * SY + 8}" text-anchor="middle" font-size="22" fill="#8b949e">${ini + r}</text>`;
  casas.forEach((f, c) => { const x = X0 + c * SX; if (f == null) { s += `<text x="${x}" y="${Y0 - 10 * k - 4}" text-anchor="middle" font-size="${mini ? 8 : 15}" fill="#4a525a">×</text>`; return; }
    const pc = (CORDAS[c] + f) % 12, nm = mapa.get(pc) || '', raizN = pc === rpc;
    if (f === 0) { s += `<circle cx="${x}" cy="${Y0 - 14 * k}" r="${R * 0.5}" fill="none" stroke="#4a525a" stroke-width="${mini ? 1 : 1.6}"/>`; return; }
    const cy = Y0 + (f - ini + 0.5) * SY; s += `<circle cx="${x}" cy="${cy}" r="${R}" fill="${raizN ? '#4BA3D8' : '#fff'}" stroke="${raizN ? '#4BA3D8' : '#4a525a'}" stroke-width="${mini ? 1 : 2}"/>${mini ? '' : `<text x="${x}" y="${cy + 5}" text-anchor="middle" font-size="14" font-weight="700" fill="${raizN ? '#fff' : '#4a525a'}">${esc(bonito(nm))}</text>`}`; });
  return s + '</svg>';
}
function rodaMini(notas, raiz) {
  const ord = ['C', 'G', 'D', 'A', 'E', 'B', 'F#', 'Db', 'Ab', 'Eb', 'Bb', 'F'], pcs = new Set(notas.map((n) => lerNome(n).pc)), rpc = lerNome(raiz).pc, cx = 50, cy = 50, R = 46, r0 = 16; let s = '<svg viewBox="0 0 100 100" style="width:92px;flex:0 0 92px" aria-hidden="true">';
  ord.forEach((n, i) => { const pc = lerNome(n).pc, a0 = (i * 30 - 15 - 90) * Math.PI / 180, a1 = (i * 30 + 15 - 90) * Math.PI / 180, am = (i * 30 - 90) * Math.PI / 180, p = (r, a) => `${cx + r * Math.cos(a)},${cy + r * Math.sin(a)}`, on = pcs.has(pc), rz = pc === rpc;
    s += `<path d="M${p(R, a0)} A${R},${R} 0 0 1 ${p(R, a1)} L${p(r0, a1)} A${r0},${r0} 0 0 0 ${p(r0, a0)} Z" fill="${rz ? '#4BA3D8' : on ? '#9ccbe8' : '#1b2733'}" stroke="#F3F5FA"/><text x="${cx + 32 * Math.cos(am)}" y="${cy + 32 * Math.sin(am) + 3}" text-anchor="middle" font-size="9" font-weight="700" fill="${on ? '#06131c' : '#5d7387'}">${esc(bonito(n))}</text>`; });
  return s + '</svg>';
}
export function acordePainel(raiz, qual, notas, idx = 0, titulo = '') {
  const formas = formasDoAcorde(raiz, qual); if (!formas.length) return `<div class="card"><b>${esc(titulo)}</b><p class="mute peq">Não tenho um desenho de braço para este acorde ainda. Veja as notas abaixo.</p></div>`;
  const i = ((idx % formas.length) + formas.length) % formas.length, f = formas[i], rpc = lerNome(raiz).pc, mapa = new Map(notas.map((n) => [lerNome(n).pc, n]));
  const soam = f.casas.map((x, c) => (x == null ? null : { pc: (CORDAS[c] + x) % 12, midi: MIDI_CORDAS[c] + x })).filter(Boolean), cont = {}; soam.forEach((q) => { const g = GRAU_NOME[(q.pc - rpc + 12) % 12]; cont[g] = (cont[g] || 0) + 1; });
  const graus = notas.map((n) => GRAU_NOME[(lerNome(n).pc - rpc + 12) % 12]), mx = Math.max(3, ...Object.values(cont)), BW = 34, BH = 90;
  const barras = `<svg viewBox="0 0 ${graus.length * 46 + 30} ${BH + 26}" style="width:100%;display:block">${[0, 1, 2, 3, 4, 5, 6].filter((t) => t <= mx + 1).map((t) => `<line x1="22" y1="${BH - (t / (mx + 1)) * BH + 4}" x2="${graus.length * 46 + 26}" y2="${BH - (t / (mx + 1)) * BH + 4}" stroke="#c4cad0"/><text x="14" y="${BH - (t / (mx + 1)) * BH + 8}" text-anchor="end" font-size="9" fill="#6b747d">${t}</text>`).join('')}${graus.map((g, k) => { const h = ((cont[g] || 0) / (mx + 1)) * BH; return `<rect x="${30 + k * 46}" y="${BH - h + 4}" width="${BW}" height="${h}" fill="#fff" stroke="#4a525a"/><text x="${30 + k * 46 + BW / 2}" y="${BH + 18}" text-anchor="middle" font-size="12" fill="#4a525a">${esc(g)}</text>`; }).join('')}</svg>`;
  const lista = soam.map((q) => esc(bonito(mapa.get(q.pc) || '')) + (Math.floor(q.midi / 12) - 1)).join('  ');
  const tira = formas.map((x, k) => `<button data-vz="${k}" aria-label="Posição ${k + 1}: ${esc(x.rot)}" style="flex:0 0 76px;min-height:0;padding:6px 4px;background:#eef1f4;border:${k === i ? '2px solid #4BA3D8' : '1px solid #c4cad0'};border-radius:10px">${diagGrande(x.casas, mapa, rpc, true)}<div style="font-size:10px;color:#4a525a;margin-top:2px">${k + 1}</div></button>`).join('');
  return `<div class="card" style="padding:12px;gap:10px">
    <div class="linha" style="flex-wrap:nowrap;gap:12px">${rodaMini(notas, raiz)}<div style="flex:1;text-align:center"><div style="font:700 34px var(--disp)">${esc(titulo)}</div><div class="linha" style="justify-content:center;gap:16px;margin-top:4px">${notas.map((n, k) => `<div style="text-align:center"><b style="font-size:20px">${esc(bonito(n))}</b><div class="mute peq" style="border-top:1px solid var(--line)">${esc(graus[k])}</div></div>`).join('')}</div></div></div>
    <div class="duas" style="grid-template-columns:1.25fr 1fr;align-items:start"><div style="background:#eef1f4;border-radius:12px;padding:8px">${diagGrande(f.casas, mapa, rpc)}<div style="text-align:center;font-size:12px;color:#4a525a">${esc(f.rot)}</div></div>
    <div style="background:#eef1f4;border-radius:12px;padding:8px;color:#4a525a">${barras}<div style="font-size:12px;margin-top:6px;letter-spacing:.02em">${lista}</div></div></div>
    <div class="linha" style="justify-content:space-between"><button data-vzp="-1" aria-label="Posição anterior" style="min-width:56px">‹</button><b>${i + 1}/${formas.length}</b><button data-vzp="1" aria-label="Próxima posição" style="min-width:56px">›</button></div>
    <div style="display:flex;gap:8px;overflow-x:auto;padding-bottom:4px">${tira}</div></div>`;
}
// ---------- círculo das quintas (clicável)
const cirCor = (i, ext, ativo, dim) => `hsl(${(i * 30 + 350) % 360} ${ativo ? 90 : 62}% ${ativo ? (ext ? 58 : 62) : dim ? (ext ? 46 : 50) : (ext ? 34 : 30)}%)`;
export function circulo(tom, modo) {
  const maiores = ['C', 'G', 'D', 'A', 'E', 'B', 'F#', 'Db', 'Ab', 'Eb', 'Bb', 'F'], menores = ['A', 'E', 'B', 'F#', 'C#', 'G#', 'Eb', 'Bb', 'F', 'C', 'G', 'D'], cx = 130, cy = 130, R1 = 108, R2 = 72, R3 = 40;
  const atual = modo === 'maior' ? maiores.findIndex((n) => lerNome(n).pc === lerNome(tom).pc) : menores.findIndex((n) => lerNome(n).pc === lerNome(tom).pc), vizinho = (i) => i === atual || i === (atual + 1) % 12 || i === (atual + 11) % 12;
  let s = `<svg viewBox="0 0 260 260" role="img" aria-label="Círculo das quintas" style="width:100%;max-width:300px;display:block;margin:auto">`;
  const fatia = (i, r0, r1, rotulo, ativo, dim, dado) => { const a0 = (i * 30 - 15 - 90) * Math.PI / 180, a1 = (i * 30 + 15 - 90) * Math.PI / 180, p = (r, a) => `${cx + r * Math.cos(a)},${cy + r * Math.sin(a)}`, am = (i * 30 - 90) * Math.PI / 180, rm = (r0 + r1) / 2;
    return `<g data-ct="${dado}" style="cursor:pointer"><path d="M${p(r1, a0)} A${r1},${r1} 0 0 1 ${p(r1, a1)} L${p(r0, a1)} A${r0},${r0} 0 0 0 ${p(r0, a0)} Z" fill="${cirCor(i, r0 > 60, ativo, dim)}" stroke="#F3F5FA" stroke-width="1.5"/><text x="${cx + rm * Math.cos(am)}" y="${cy + rm * Math.sin(am) + 4}" text-anchor="middle" font-size="${r0 > 60 ? 13 : 11}" font-weight="800" fill="${ativo ? '#071018' : '#fff'}">${esc(bonito(rotulo))}</text></g>`; };
  maiores.forEach((n, i) => (s += fatia(i, R2 + 2, R1, n, modo === 'maior' && i === atual, vizinho(i) && modo === 'maior', 'M:' + n)));
  menores.forEach((n, i) => (s += fatia(i, R3, R2, n + 'm', modo === 'menor' && i === atual, vizinho(i) && modo === 'menor', 'm:' + n)));
  return s + `<text x="130" y="127" text-anchor="middle" font-size="9" fill="${MU}">toque num tom</text><text x="130" y="139" text-anchor="middle" font-size="9" fill="${MU}">(vizinhos = parentes)</text></svg>`;
}
// ---------- ritmos: grade de 16 passos
export const RITMOS = [
  { id: 'onedrop', nome: 'Reggae — one drop', bpm: 76, txt: 'O bumbo e a caixa (aro) caem só no tempo 3: o "one drop". Chimbal em colcheias. O violão faz o "skank" nos contratempos.', k: [8], s: [8], h: [0, 2, 4, 6, 8, 10, 12, 14] },
  { id: 'rockers', nome: 'Reggae — rockers', bpm: 80, txt: 'Bumbo em todos os tempos (marcha) e caixa no 3. Mais ligado e dançante que o one drop.', k: [0, 4, 8, 12], s: [8], h: [0, 2, 4, 6, 8, 10, 12, 14] },
  { id: 'rock', nome: 'Rock / pop 4/4', bpm: 110, txt: 'Bumbo no 1 e no 3, caixa no 2 e no 4, chimbal em colcheias. A base de quase tudo.', k: [0, 8], s: [4, 12], h: [0, 2, 4, 6, 8, 10, 12, 14] },
  { id: 'bossa', nome: 'Bossa nova (clave)', bpm: 120, txt: 'A clave da bossa: 5 toques em 2 compassos, aqui mostrada em 1 compasso de 16 passos (x..x..x...x..x..). O polegar do violão segue o baixo em 1 e 3.', k: [0, 8], s: [0, 3, 6, 10, 13], h: [] },
  { id: 'samba', nome: 'Samba (simplificado)', bpm: 100, txt: 'Esquema simples: surdo marcando o 2 e o 4 (grave), pandeiro/chocalho em semicolcheias. O samba real tem muitas variações por instrumento.', k: [4, 12], s: [], h: Array.from({ length: 16 }, (_, i) => i) },
  { id: 'afro', nome: 'Afrobeat (simplificado)', bpm: 110, txt: 'Chimbal/ride em colcheias, bumbo sincopado e caixa no 2 e 4. O afrobeat real tem muitas camadas de percussão e guitarra em ostinato.', k: [0, 6, 10], s: [4, 12], h: [0, 2, 4, 6, 8, 10, 12, 14] },
];
export function grade(r) {
  const lin = [['Chimbal', r.h, '#8C9BFF'], ['Caixa', r.s, '#5B3DF5'], ['Bumbo', r.k, '#FF4D5A']];
  let s = `<svg viewBox="0 0 330 ${lin.length * 24 + 16}" role="img" aria-label="Grade do ritmo ${esc(r.nome)}" style="width:100%">`;
  lin.forEach(([nome, st, cor], li) => { for (let i = 0; i < 16; i++) { const x = 52 + i * 17, y = 4 + li * 24, on = st.includes(i); s += `<rect x="${x}" y="${y}" width="15" height="20" rx="3" fill="${on ? cor : (i % 4 === 0 ? '#DDE3EE' : '#EAEEF7')}"/>`; } s += `<text x="0" y="${li * 24 + 18}" font-size="10" fill="${MU}">${nome}</text>`; });
  for (let b = 0; b < 4; b++) s += `<text x="${52 + b * 68 + 6}" y="${lin.length * 24 + 12}" font-size="9" fill="${MU}">${b + 1}</text>`;
  return s + '</svg>';
}
export function tocarRitmo(ac, r, compassos = 4) {
  const passo = 60 / r.bpm / 4, t0 = ac.currentTime + 0.1, nos = [];
  const bumbo = (t) => { const o = ac.createOscillator(), g = ac.createGain(); o.frequency.setValueAtTime(130, t); o.frequency.exponentialRampToValueAtTime(45, t + 0.12); g.gain.setValueAtTime(0.9, t); g.gain.exponentialRampToValueAtTime(0.001, t + 0.25); o.connect(g); g.connect(ac.destination); o.start(t); o.stop(t + 0.3); nos.push(o); };
  const ruido = (t, dur, f, vol) => { const n = Math.floor(ac.sampleRate * dur), b = ac.createBuffer(1, n, ac.sampleRate), d = b.getChannelData(0); for (let i = 0; i < n; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / n); const s = ac.createBufferSource(), fl = ac.createBiquadFilter(), g = ac.createGain(); s.buffer = b; fl.type = 'highpass'; fl.frequency.value = f; g.gain.value = vol; s.connect(fl); fl.connect(g); g.connect(ac.destination); s.start(t); nos.push(s); };
  for (let c = 0; c < compassos; c++) for (let i = 0; i < 16; i++) { const t = t0 + (c * 16 + i) * passo; if (r.k.includes(i)) bumbo(t); if (r.s.includes(i)) ruido(t, 0.12, 1500, 0.5); if (r.h.includes(i)) ruido(t, 0.04, 7000, i % 4 === 0 ? 0.35 : 0.2); }
  return () => nos.forEach((n) => { try { n.stop(); } catch (e) {} });
}
export const GLOSSARIO = [
  ['Acorde', 'Três ou mais notas tocadas juntas. A forma mais comum é a tríade: fundamental, terça e quinta.'], ['Cifra', 'Escrita dos acordes por letras (C, Am, G7). A letra é a fundamental; o que vem depois diz a qualidade.'],
  ['Tom', 'A nota "de casa" da música e a escala que ela usa. Uma música em Dó maior gira em torno do acorde de Dó.'], ['Campo harmônico', 'Os acordes formados a partir das notas de uma escala. Em Dó maior: C, Dm, Em, F, G, Am e Bdim.'],
  ['Tônica / subdominante / dominante', 'As três funções. Tônica é repouso (I), subdominante prepara (IV), dominante cria tensão e pede para voltar (V).'], ['Cadência', 'Sequência de acordes que "pontua" uma frase: conclui, suspende ou surpreende.'],
  ['Relativa', 'Tom maior e menor que usam as mesmas notas: Dó maior e Lá menor. Dá para trocar um pelo outro na mesma música.'], ['Empréstimo modal', 'Acorde tomado de outro modo para dar cor, como o bVII em um tom maior ou o iv menor.'],
  ['Dominante secundário', 'Um V7 que aponta para outro acorde do tom, não para a tônica (ex.: D7 antes de G em Dó maior).'], ['Inversão', 'Acorde com outra nota no baixo (C/E). Muda a cor e suaviza a linha do baixo.'],
  ['Sus (suspenso)', 'Acorde em que a terça é trocada pela segunda ou quarta. Fica no ar e pede resolução.'], ['Power chord', 'Só fundamental e quinta (C5). Soa firme com distorção e não é nem maior nem menor.'],
  ['Semitom e tom', 'Semitom é a menor distância entre notas (uma casa do violão). Tom são dois semitons.'], ['Intervalo', 'A distância entre duas notas: segunda, terça, quinta, oitava…'], ['Escala', 'Sequência de notas ordenada. A maior tem 7 notas: tom-tom-semitom-tom-tom-tom-semitom.'],
  ['Modo', 'Escala maior começando em outra nota. Dórico (2ª), frígio (3ª), lídio (4ª), mixolídio (5ª), eólio (6ª), lócrio (7ª).'], ['Arpejo', 'Notas do acorde tocadas uma de cada vez.'], ['Compasso', 'Bloco de tempos que se repete. 4/4 tem quatro tempos por compasso.'],
  ['BPM', 'Batidas por minuto: a velocidade da música. Reggae roots costuma ficar entre 70 e 90.'], ['Síncope e contratempo', 'Síncope é acento fora do tempo forte. Contratempo é tocar entre as batidas, como o "skank" do reggae.'], ['Riff', 'Frase curta e marcante que se repete, normalmente de guitarra ou baixo.'],
  ['Verso, pré-refrão, refrão, ponte', 'Partes da canção: verso conta a história; pré-refrão sobe a tensão; refrão é o ponto alto; ponte traz variação antes do último refrão.'], ['Headroom', 'Espaço entre o pico da gravação e 0 dB. Gravar com folga evita distorção.'],
  ['LUFS', 'Medida de volume percebido de uma música inteira. Streaming usa cerca de -14 LUFS.'], ['Compressor', 'Reduz a diferença entre partes fortes e fracas. Deixa o som mais firme e parelho.'], ['Equalizador (EQ)', 'Aumenta ou reduz graves, médios ou agudos.'], ['Limitador', 'Compressor extremo que impede o som de passar de um teto, evitando estourar.'],
  ['Masterização', 'Último acabamento: equaliza, comprime, ajusta o volume final e o limite de pico para tocar bem em qualquer lugar.'], ['Pan', 'Posição do som entre esquerda e direita.'], ['Fade in / fade out', 'Entrada ou saída gradual do volume.'],
];
