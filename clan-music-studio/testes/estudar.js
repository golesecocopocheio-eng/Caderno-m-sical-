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
  ok(erros.length === 0, 'sem erros de página' + (erros.length ? ': ' + erros.join(' | ') : ''));
  await b.close(); srv.close(); console.log(mal ? mal + ' FALHA(S)' : 'TUDO OK'); process.exit(mal ? 1 : 0);
})();
