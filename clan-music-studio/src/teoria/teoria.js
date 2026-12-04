// Teoria musical para estudar: campo harmônico, cadências, tendências, variantes de acordes, escalas.
// Tudo calculado aqui, sem internet. Os nomes de notas seguem a grafia correta (ex.: Db maior tem Gb, não F#).
export const LET = ['C', 'D', 'E', 'F', 'G', 'A', 'B'], LP = [0, 2, 4, 5, 7, 9, 11];
const ACC = { '-2': 'bb', '-1': 'b', 0: '', 1: '#', 2: '##' };
export const TONICAS = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'Ab', 'A', 'Bb', 'B'];
export const TONICAS_MENOR = ['C', 'C#', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'G#', 'A', 'Bb', 'B'];
export const bonito = (n) => n.replace(/bb/g, '𝄫').replace(/b/g, '♭').replace(/##/g, '𝄪').replace(/#/g, '♯');
export function lerNome(n) { const i = LET.indexOf(n[0]); const a = n.slice(1); const d = a === '#' ? 1 : a === 'b' ? -1 : a === '##' ? 2 : a === 'bb' ? -2 : 0; return { l: i, pc: (LP[i] + d + 12) % 12 }; }
// nota: letra da tônica + grau (1..13) + semitons a partir da tônica
export function nota(t, semi, grau) {
  const l = (t.l + ((grau - 1) % 7)) % 7, pc = (t.pc + semi) % 12, d = ((pc - LP[l] + 18) % 12) - 6;
  return LET[l] + ACC[d];
}
export const ESCALAS = {
  maior: { nome: 'Maior (jônio)', g: [[0, 1], [2, 2], [4, 3], [5, 4], [7, 5], [9, 6], [11, 7]], dica: 'A escala base da música ocidental. Som alegre e estável.' },
  menor: { nome: 'Menor natural (eólio)', g: [[0, 1], [2, 2], [3, 3], [5, 4], [7, 5], [8, 6], [10, 7]], dica: 'Som triste ou sério. É a relativa menor da maior que começa na sexta nota.' },
  harmonica: { nome: 'Menor harmônica', g: [[0, 1], [2, 2], [3, 3], [5, 4], [7, 5], [8, 6], [11, 7]], dica: 'Menor com sétima subida: cria o acorde V dominante (ex.: E7 em Lá menor) e a sonoridade árabe/flamenca.' },
  melodica: { nome: 'Menor melódica (subindo)', g: [[0, 1], [2, 2], [3, 3], [5, 4], [7, 5], [9, 6], [11, 7]], dica: 'Menor com sexta e sétima subidas. Muito usada no jazz.' },
  pentMaior: { nome: 'Pentatônica maior', g: [[0, 1], [2, 2], [4, 3], [7, 5], [9, 6]], dica: 'Cinco notas, não erra. Base de muita melodia de MPB, country, pop e reggae.' },
  pentMenor: { nome: 'Pentatônica menor', g: [[0, 1], [3, 3], [5, 4], [7, 5], [10, 7]], dica: 'A escala dos solos de blues e rock. Funciona sobre acordes menores.' },
  blues: { nome: 'Blues', g: [[0, 1], [3, 3], [5, 4], [6, 5], [7, 5], [10, 7]], dica: 'Pentatônica menor com a "blue note" (quinta diminuta) entre a quarta e a quinta.' },
  dorico: { nome: 'Modo dórico', g: [[0, 1], [2, 2], [3, 3], [5, 4], [7, 5], [9, 6], [10, 7]], dica: 'Menor com sexta maior. Som menor "aberto": reggae, funk e MPB. Ex.: Ré dórico = notas de Dó maior começando no Ré.' },
  frigio: { nome: 'Modo frígio', g: [[0, 1], [1, 2], [3, 3], [5, 4], [7, 5], [8, 6], [10, 7]], dica: 'Menor com segunda menor. Som flamenco/espanhol, tenso.' },
  lidio: { nome: 'Modo lídio', g: [[0, 1], [2, 2], [4, 3], [6, 4], [7, 5], [9, 6], [11, 7]], dica: 'Maior com quarta aumentada. Som flutuante, de trilha de cinema.' },
  mixolidio: { nome: 'Modo mixolídio', g: [[0, 1], [2, 2], [4, 3], [5, 4], [7, 5], [9, 6], [10, 7]], dica: 'Maior com sétima menor. Som de rock, reggae e forró (o acorde bVII aparece aqui).' },
  locrio: { nome: 'Modo lócrio', g: [[0, 1], [1, 2], [3, 3], [5, 4], [6, 5], [8, 6], [10, 7]], dica: 'Menor com quinta diminuta. Raro: é a escala do acorde meio-diminuto.' },
};
export function escala(tonica, tipo) { const t = lerNome(tonica); return ESCALAS[tipo].g.map(([s, g]) => ({ n: nota(t, s, g), semi: s, grau: g })); }

// ----- acordes
const ROM = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];
function qualidade(sem) { // sem = semitons da fundamental: [3ª, 5ª, 7ª]
  const [a, b, c] = sem; const tri = a === 4 && b === 7 ? 'M' : a === 3 && b === 7 ? 'm' : a === 3 && b === 6 ? 'dim' : a === 4 && b === 8 ? 'aug' : '?';
  return { tri, sete: c == null ? null : c };
}
export function campo(tonica, modo = 'maior') {
  const tipo = modo === 'maior' ? 'maior' : 'menor', e = escala(tonica, modo === 'harmonica' ? 'harmonica' : tipo), v = e.length, out = [];
  const rootPc = (i) => e[i % 7].semi;
  for (let i = 0; i < 7; i++) {
    const idx = [i, i + 2, i + 4, i + 6].map((k) => k % 7), semis = idx.map((k) => (e[k].semi - e[i].semi + 12) % 12), notasT = idx.slice(0, 3).map((k) => e[k].n), notas7 = idx.map((k) => e[k].n);
    const q = qualidade([semis[1], semis[2], semis[3]]); let suf3 = q.tri === 'M' ? '' : q.tri === 'm' ? 'm' : q.tri === 'dim' ? 'dim' : 'aug';
    let suf7; if (q.tri === 'M') suf7 = q.sete === 11 ? 'maj7' : '7'; else if (q.tri === 'm') suf7 = q.sete === 10 ? 'm7' : 'm(maj7)'; else if (q.tri === 'dim') suf7 = q.sete === 10 ? 'm7(b5)' : 'dim7'; else suf7 = q.sete === 11 ? 'maj7(#5)' : '7(#5)';
    const maiusc = q.tri === 'M' || q.tri === 'aug', rom = (maiusc ? ROM[i] : ROM[i].toLowerCase()) + (q.tri === 'dim' ? '°' : q.tri === 'aug' ? '+' : '');
    let fn; if (modo === 'maior') fn = [ 'Tônica', 'Subdominante', 'Tônica', 'Subdominante', 'Dominante', 'Tônica', 'Dominante'][i]; else fn = ['Tônica', 'Subdominante', 'Tônica', 'Subdominante', modo === 'harmonica' ? 'Dominante' : 'Dominante (fraca)', 'Subdominante', modo === 'harmonica' ? 'Dominante' : 'Dominante (subtônica)'][i];
    out.push({ grau: i + 1, rom, nome: e[i].n + suf3, nome7: e[i].n + suf7, notas: notasT, notas7, fn, raiz: e[i].n, semiRaiz: e[i].semi, tri: q.tri });
  }
  return out;
}
const FUNC_TXT = { Tônica: 'repouso, "casa"', Subdominante: 'afastamento, preparação', Dominante: 'tensão que pede resolução', 'Dominante (fraca)': 'tensão leve (no menor natural)', 'Dominante (subtônica)': 'tensão suave, tende ao I (ex.: G→Am)' };
export const explicaFuncao = (f) => FUNC_TXT[f] || '';

// ----- cadências (em graus do campo; índice = grau-1). 7 = usar acorde com sétima
export function cadencias(tonica, modo) {
  const c = campo(tonica, modo === 'menor' ? 'harmonica' : 'maior'), n = (g, s) => (s ? c[g - 1].nome7 : c[g - 1].nome);
  if (modo === 'maior') return [
    { nome: 'Perfeita (autêntica)', rom: 'V7 – I', ac: [n(5, 1), n(1)], txt: 'A mais conclusiva. Dá sensação de ponto final.' },
    { nome: 'II–V–I', rom: 'ii7 – V7 – I', ac: [n(2, 1), n(5, 1), n(1)], txt: 'A cadência do jazz e da bossa nova: prepara, tensiona e resolve.' },
    { nome: 'Plagal ("amém")', rom: 'IV – I', ac: [n(4), n(1)], txt: 'Suave, de hino. Resolve sem a tensão do dominante.' },
    { nome: 'Meia cadência', rom: 'I – V (ou IV – V)', ac: [n(1), n(5)], txt: 'Termina em suspense, pedindo continuação. Ótima para fim de verso.' },
    { nome: 'Deceptiva (de engano)', rom: 'V – vi', ac: [n(5), n(6)], txt: 'Prepara o I e vai para o vi: surpresa gostosa.' },
    { nome: 'Mixolídia (rock/reggae)', rom: 'bVII – I', ac: [nota(lerNome(tonica), 10, 7) + '', n(1)], txt: 'Empréstimo do modo mixolídio. Som de rock e reggae. O acorde bVII é maior.' },
    { nome: 'Plagal menor (empréstimo)', rom: 'iv – I', ac: [nota(lerNome(tonica), 5, 4) + 'm', n(1)], txt: 'O IV vira menor, emprestado do tom menor. Emocionante, bem MPB e Beatles.' },
  ];
  return [
    { nome: 'Perfeita (com V7)', rom: 'V7 – i', ac: [n(5, 1), n(1)], txt: 'Usa o V maior da menor harmônica: a sétima do campo sobe para a tônica.' },
    { nome: 'II–V–I menor', rom: 'iiø7 – V7 – i', ac: [n(2, 1), n(5, 1), n(1)], txt: 'Cadência de jazz em tom menor.' },
    { nome: 'Plagal', rom: 'iv – i', ac: [n(4), n(1)], txt: 'Suave e melancólica.' },
    { nome: 'Andaluza', rom: 'i – bVII – bVI – V', ac: [n(1), nota(lerNome(tonica), 10, 7), nota(lerNome(tonica), 8, 6), n(5)], txt: 'Descendente, de flamenco. Ex.: Am – G – F – E.' },
    { nome: 'Subtônica (reggae/rock)', rom: 'bVII – i', ac: [nota(lerNome(tonica), 10, 7), n(1)], txt: 'O VII maior vai para o i. Muito usada em reggae roots. Ex.: G – Am.' },
    { nome: 'Meia cadência', rom: 'i – V', ac: [n(1), n(5)], txt: 'Termina em suspense.' },
  ];
}

// ----- tendências: para onde cada acorde costuma ir ( [grau destino, força] )
const TEND_MAIOR = { 1: [[4, 'comum'], [5, 'comum'], [6, 'comum'], [2, 'ocasional'], [3, 'ocasional']], 2: [[5, 'forte'], [7, 'comum'], [4, 'ocasional']], 3: [[6, 'forte'], [4, 'comum'], [2, 'ocasional']], 4: [[5, 'forte'], [1, 'forte'], [2, 'comum']], 5: [[1, 'forte'], [6, 'surpresa'], [4, 'ocasional']], 6: [[2, 'comum'], [4, 'comum'], [5, 'comum'], [3, 'ocasional']], 7: [[1, 'forte'], [3, 'ocasional']] };
const TEND_MENOR = { 1: [[4, 'comum'], [7, 'comum'], [6, 'comum'], [5, 'comum']], 2: [[5, 'forte'], [4, 'ocasional']], 3: [[6, 'comum'], [7, 'comum'], [4, 'ocasional']], 4: [[5, 'forte'], [1, 'forte'], [7, 'comum']], 5: [[1, 'forte'], [6, 'surpresa']], 6: [[7, 'comum'], [3, 'comum'], [4, 'comum'], [5, 'comum']], 7: [[3, 'comum'], [1, 'forte'], [6, 'comum']] };
export function tendencias(tonica, modo) {
  const c = campo(tonica, modo === 'menor' ? 'menor' : 'maior'), t = modo === 'menor' ? TEND_MENOR : TEND_MAIOR;
  return c.map((a) => ({ de: a, vai: (t[a.grau] || []).map(([g, f]) => ({ ac: c[g - 1], forca: f })) }));
}
const PROG_MAIOR = [['I – V – vi – IV', [1, 5, 6, 4], 'A progressão do pop (milhares de músicas).'], ['I – vi – IV – V', [1, 6, 4, 5], 'Anos 50, "Stand by Me".'], ['vi – IV – I – V', [6, 4, 1, 5], 'Mesmas quatro, começando no relativo menor: soa emotiva.'], ['I – IV – V', [1, 4, 5], 'A base do rock, samba-canção e forró.'], ['ii – V – I', [2, 5, 1], 'Bossa nova e jazz.'], ['I – IV – I – V', [1, 4, 1, 5], 'Folk e country.'], ['I – iii – IV – V', [1, 3, 4, 5], 'Subida de grau, clima de abertura.']];
const PROG_MENOR = [['i – VII – VI – V', [1, 7, 6, 5], 'Andaluza: descendente, dramática.'], ['i – iv – v', [1, 4, 5], 'Base do blues menor e do reggae.'], ['i – VI – III – VII', [1, 6, 3, 7], 'Muito usada no pop atual e no rock.'], ['i – VII', [1, 7], 'Dois acordes que sustentam um reggae inteiro.'], ['ii° – V – i', [2, 5, 1], 'II–V–I em tom menor.']];
export function progressoes(tonica, modo) {
  const c = campo(tonica, modo === 'menor' ? 'menor' : 'maior'); const l = modo === 'menor' ? PROG_MENOR : PROG_MAIOR;
  return l.map(([rom, gs, txt]) => ({ rom, txt, ac: gs.map((g) => c[g - 1].nome) }));
}
export function emprestimosEDominantes(tonica, modo) {
  const t = lerNome(tonica), c = campo(tonica, modo === 'menor' ? 'harmonica' : 'maior'), sec = [];
  const grausAlvo = modo === 'maior' ? [2, 3, 4, 5, 6] : [3, 4, 5, 6, 7];
  for (const g of grausAlvo) { const alvo = c[g - 1], rt = { l: lerNome(alvo.raiz).l, pc: lerNome(alvo.raiz).pc }, d = { l: (rt.l + 4) % 7, pc: (rt.pc + 7) % 12 }, nome = nota({ l: d.l, pc: d.pc }, 0, 1); sec.push({ nome: nome + '7', alvo: alvo.nome, rom: 'V7/' + alvo.rom.replace(/[°+]/g, '') }); }
  const emp = modo === 'maior' ? [['bVII', nota(t, 10, 7), 'do modo mixolídio'], ['bVI', nota(t, 8, 6), 'do tom menor paralelo'], ['bIII', nota(t, 3, 3), 'do tom menor paralelo'], ['iv', nota(t, 5, 4) + 'm', 'do tom menor paralelo']] : [['IV (maior)', nota(t, 5, 4), 'do modo dórico: sexta maior'], ['V (maior)', nota(t, 7, 5), 'da menor harmônica'], ['I (maior)', tonica, 'terça de Picardia: final em maior']];
  return { secundarios: sec, emprestimos: emp.map(([rom, nome, de]) => ({ rom, nome, de })) };
}

// ----- explorar um acorde: variantes
const VAR = [
  ['Maior', '', [[0, 1], [4, 3], [7, 5]], 'O acorde básico, estável e aberto.'],
  ['Menor', 'm', [[0, 1], [3, 3], [7, 5]], 'Triste ou sério.'],
  ['Power chord', '5', [[0, 1], [7, 5]], 'Só fundamental e quinta. Rock e punk: nem maior nem menor.'],
  ['Suspenso 2', 'sus2', [[0, 1], [2, 2], [7, 5]], 'Sem terça: aberto e flutuante.'],
  ['Suspenso 4', 'sus4', [[0, 1], [5, 4], [7, 5]], 'Pede para resolver na terça (Csus4 → C).'],
  ['Com sexta', '6', [[0, 1], [4, 3], [7, 5], [9, 6]], 'Maior com um brilho. Samba, bossa, fim de música.'],
  ['Menor com sexta', 'm6', [[0, 1], [3, 3], [7, 5], [9, 6]], 'Menor elegante, bossa nova.'],
  ['Maior com sétima maior', 'maj7', [[0, 1], [4, 3], [7, 5], [11, 7]], 'Suave e sofisticado. Bossa, MPB, pop.'],
  ['Dominante (com sétima)', '7', [[0, 1], [4, 3], [7, 5], [10, 7]], 'Pede resolução. É o acorde de tensão do campo harmônico (V7).'],
  ['Menor com sétima', 'm7', [[0, 1], [3, 3], [7, 5], [10, 7]], 'Menor macio. Soul, reggae, MPB.'],
  ['Menor com sétima maior', 'm(maj7)', [[0, 1], [3, 3], [7, 5], [11, 7]], 'Misterioso, de trilha de suspense.'],
  ['Com nona adicionada', 'add9', [[0, 1], [4, 3], [7, 5], [2, 9]], 'Maior com a nona, sem sétima. Pop e violão.'],
  ['Maior com nona e sétima', '9', [[0, 1], [4, 3], [7, 5], [10, 7], [2, 9]], 'Dominante com nona. Funk, soul, samba-jazz.'],
  ['Maior com sétima maior e nona', 'maj9', [[0, 1], [4, 3], [7, 5], [11, 7], [2, 9]], 'Bem aberto, flutuante.'],
  ['Menor com nona', 'm9', [[0, 1], [3, 3], [7, 5], [10, 7], [2, 9]], 'Menor sofisticado. Neo-soul e R&B.'],
  ['Dominante com 13', '13', [[0, 1], [4, 3], [10, 7], [2, 9], [9, 13]], 'Cheio de cor. Jazz e blues.'],
  ['Dominante com nona menor', '7(b9)', [[0, 1], [4, 3], [7, 5], [10, 7], [1, 9]], 'Tensão forte antes de um acorde menor. Ex.: E7(b9) → Am.'],
  ['Dominante com nona aumentada', '7(#9)', [[0, 1], [4, 3], [7, 5], [10, 7], [3, 9]], 'Acorde do blues-rock ("Hendrix chord").'],
  ['Dominante suspenso', '7sus4', [[0, 1], [5, 4], [7, 5], [10, 7]], 'Tensão sem terça. Resolve no dominante normal.'],
  ['Diminuto', 'dim', [[0, 1], [3, 3], [6, 5]], 'Tenso e instável. Aparece no sétimo grau e em passagens.'],
  ['Diminuto com sétima', 'dim7', [[0, 1], [3, 3], [6, 5], [9, 7]], 'Simétrico: pode ser tocado de quatro jeitos. Passagem entre acordes.'],
  ['Meio-diminuto', 'm7(b5)', [[0, 1], [3, 3], [6, 5], [10, 7]], 'O ii do tom menor (o "ø").'],
  ['Aumentado', 'aug', [[0, 1], [4, 3], [8, 5]], 'Suspense e sonho. Transição.'],
];
export function variantes(raiz) { const t = lerNome(raiz); return VAR.map(([nome, suf, g, uso]) => ({ nome, cifra: raiz + suf, notas: g.map(([s, gr]) => nota(t, s, gr)), semis: g.map(([s]) => s), uso })); }
export function inversoes(raiz, quali = 'maior') { const t = lerNome(raiz), terc = quali === 'menor' ? 3 : 4, n = [nota(t, 0, 1), nota(t, terc, 3), nota(t, 7, 5)]; return [[raiz + (quali === 'menor' ? 'm' : ''), 'Posição fundamental', 'Baixo na fundamental: firme.'], [(raiz + (quali === 'menor' ? 'm' : '')) + '/' + n[1], '1ª inversão', 'Baixo na terça: mais leve, ótimo para fazer linha de baixo descendo.'], [(raiz + (quali === 'menor' ? 'm' : '')) + '/' + n[2], '2ª inversão', 'Baixo na quinta: instável, usado em passagens.']]; }
// em que tons este acorde (tríade) aparece e com que função
export function ondeAparece(raiz, quali) {
  const r = lerNome(raiz), out = [];
  for (const [modo, lista, rotulo] of [['maior', TONICAS, 'maior'], ['menor', TONICAS_MENOR, 'menor']]) for (const t of lista) {
    const c = campo(t, modo); for (const a of c) { const ar = lerNome(a.raiz); if (ar.pc === r.pc && ((quali === 'maior' && a.tri === 'M') || (quali === 'menor' && a.tri === 'm') || (quali === 'dim' && a.tri === 'dim'))) out.push({ tom: t + (modo === 'menor' ? 'm' : ''), rotulo, rom: a.rom, fn: a.fn }); }
  }
  return out;
}
export const relativa = (t, modo) => { const x = lerNome(t); const pc = (x.pc + (modo === 'maior' ? 9 : 3)) % 12; return modo === 'maior' ? TONICAS_MENOR.find((n) => lerNome(n).pc === pc) + 'm' : TONICAS.find((n) => lerNome(n).pc === pc); };
// tom vizinhos no círculo das quintas
export function vizinhos(t, modo) { const x = lerNome(t), lst = modo === 'maior' ? TONICAS : TONICAS_MENOR, f = (d) => lst.find((n) => lerNome(n).pc === (x.pc + d + 12) % 12) + (modo === 'menor' ? 'm' : ''); return { dominante: f(7), subdominante: f(5) }; }
// frequências para ouvir
export const freqs = (nomes, base = 4) => { let ult = -1, oc = base; return nomes.map((n) => { const x = lerNome(n); const midi = 12 * (oc + 1) + x.pc; let m = midi; if (ult >= 0 && m <= ult) { oc++; m = 12 * (oc + 1) + x.pc; } ult = m; return 440 * Math.pow(2, (m - 69) / 12); }); };
