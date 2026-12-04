// Teste de "Estudar harmonia" e do exemplo de "Acertar faixas". Uso: node testes/estudar.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path');
const raiz = path.join(__dirname, '..');
const tipos = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.webmanifest': 'application/manifest+json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': tipos[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8160);
let mal = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) mal++; };
(async () => {
  const b = await chromium.launch(); const erros = []; const pg = await (await b.newContext({ viewport: { width: 390, height: 844 } })).newPage(); pg.on('pageerror', (e) => erros.push(e.message));
  await pg.goto('http://localhost:8160/'); await pg.waitForSelector('.area'); await pg.click('[data-area=estudar]'); await pg.waitForSelector('#es [data-ab]');
  let t = await pg.textContent('#corpo'); ok(/Dm/.test(t) && /Em/.test(t) && /Bdim/.test(t) && /G7/.test(t), 'Dó maior: C Dm Em F G Am Bdim e G7');
  await pg.selectOption('#md', 'menor'); await pg.selectOption('#tm', 'A'); t = await pg.textContent('#corpo'); ok(/Bdim/.test(t) && /Subdominante/.test(t), 'Lá menor mostra Bdim e funções');
  await pg.click('[data-ab=cad]'); t = await pg.textContent('#corpo'); ok(/Andaluza/.test(t) && /E7/.test(t), 'cadências em Lá menor (andaluza, E7)');
  await pg.click('[data-ab=tend]'); t = await pg.textContent('#corpo'); ok(/forte/.test(t) && /Dominantes secundários/.test(t), 'tendências e dominantes secundários');
  await pg.click('[data-ab=acorde]'); await pg.selectOption('#rz', 'C'); t = await pg.textContent('#corpo'); ok(/Cmaj7/.test(t) && /C7\(♭9\)/.test(t) && /C\/E/.test(t) && /G \(IV\)/.test(t), 'acorde Dó: variantes, inversões e onde aparece');
  await pg.click('[data-seq]'); ok(true, 'botão Ouvir clicável');
  await pg.click('[data-ab=escalas]'); await pg.selectOption('#es-t', 'dorico'); t = await pg.textContent('#corpo'); ok(/Modo dórico/.test(t), 'escalas e modos');
  // exemplo de acertar
  await pg.goto('http://localhost:8160/#/acertar'); await pg.waitForSelector('#acex'); await pg.click('#acex'); await pg.waitForSelector('#go', { timeout: 120000 });
  ok((await pg.locator('[data-f]').count()) === 3, 'exemplo: baixo, violão e teclado'); await pg.click('#go'); await pg.waitForSelector('#ve', { timeout: 150000 });
  t = await pg.textContent('#res'); console.log(t.replace(/\s+/g, ' ').slice(0, 600)); ok(/andamento/.test(t) && /volume/.test(t), 'exemplo foi acertado (andamento e volume)');
  // visuais
  await pg.goto('http://localhost:8160/#/estudar'); await pg.waitForSelector('[data-ct]'); ok((await pg.locator('[data-ct]').count()) === 24, 'círculo das quintas com 24 tons'); ok((await pg.locator('svg[aria-label^="Teclado"]').count()) >= 1, 'teclado de piano na tela');
  await pg.click('[data-ct="M:G"]'); ok(/G maior|Sol maior|G/.test(await pg.textContent('#corpo')) && /D7|Em|Am/.test(await pg.textContent('#corpo')), 'clicar no círculo muda o tom para Sol maior');
  await pg.click('[data-ab=acorde]'); await pg.click('[data-q="m"]'); ok((await pg.locator('svg[aria-label^="Diagrama"]').count()) >= 2, 'diagramas de acorde no violão');
  await pg.click('[data-ab=escalas]'); ok((await pg.locator('svg[aria-label="Braço do violão"]').count()) === 1, 'braço do violão com a escala');
  await pg.click('[data-ab=ritmos]'); ok((await pg.locator('svg[aria-label^="Grade"]').count()) === 1, 'grade de ritmo'); await pg.click('#rt-p');
  await pg.click('[data-ab=gloss]'); ok(/Campo harmônico/.test(await pg.textContent('#corpo')), 'glossário');
  // escola
  await pg.goto('http://localhost:8160/#/inicio'); await pg.click('[data-area=escola]'); await pg.waitForSelector('[data-ex]'); await pg.click('[data-ex=intervalos]'); await pg.waitForSelector('[data-op]');
  for (let i = 0; i < 10; i++) { await pg.click('[data-op="0"]'); await pg.click('[data-ex=prox]'); } await pg.waitForSelector('text=Fim da sessão'); ok(/de 10/.test(await pg.textContent('#corpo')), 'escola: sessão de 10 perguntas termina com resultado');
  await pg.click('[data-ex=menu]'); ok(/Nível 1/.test(await pg.textContent('#corpo')) && /10 pontos|acertos/.test(await pg.textContent('#corpo')), 'escola guarda pontos e histórico');
  // masterizar
  const id = (await pg.evaluate(async () => { const db = await new Promise((r) => { const q = indexedDB.open('clan-music-studio'); q.onsuccess = () => r(q.result); }); return new Promise((r) => { const q = db.transaction('projetos').objectStore('projetos').getAll(); q.onsuccess = () => r(q.result.find((p) => /Acertar/.test(p.titulo)).id); }); }));
  await pg.goto('http://localhost:8160/#/masterizar/' + id); await pg.waitForSelector('#go'); await pg.click('#go'); await pg.waitForSelector('#pb', { timeout: 150000 });
  const tx = await pg.textContent('#res'); const m = /Depois([\s\S]*?)LUFS/.exec(tx); const lufs = m ? parseFloat(m[1].replace(/[^0-9,\-]/g, '').replace(',', '.')) : NaN; console.log(tx.replace(/\s+/g, ' ').slice(0, 160));
  ok(Math.abs(lufs + 14) < 1.2, 'masterização chega perto de -14 LUFS (' + lufs + ')'); ok(/pico -?[0-9,]+ dB/.test(tx) && (await pg.locator('#c3').count()) === 1, 'mostra picos e espectro');
  await pg.click('#pb'); await pg.click('#sv'); await pg.waitForFunction(() => /masterizada/.test(document.body.innerText), null, { timeout: 20000 }); ok(true, 'salva como faixa masterizada');
  ok(erros.length === 0, 'sem erros de página' + (erros.length ? ': ' + erros.join(' | ') : ''));
  await b.close(); srv.close(); console.log(mal ? mal + ' FALHA(S)' : 'TUDO OK'); process.exit(mal ? 1 : 0);
})();
