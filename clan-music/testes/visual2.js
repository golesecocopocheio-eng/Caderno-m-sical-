// Teste da nova identidade: navegação, início em console, ondas coloridas, mesa, braço. Uso: node testes/visual2.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path');
const raiz = path.join(__dirname, '..'); const tipos = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.woff2': 'font/woff2', '.webmanifest': 'application/json', '.png': 'image/png' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': tipos[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8173);
let mal = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) mal++; };
(async () => {
  const b = await chromium.launch(); const pg = await (await b.newContext({ viewport: { width: 390, height: 844 } })).newPage(); const er = []; pg.on('pageerror', (e) => er.push(e.message));
  await pg.goto('http://localhost:8173/'); await pg.waitForSelector('.console');
  ok((await pg.locator('nav.baixo button').count()) === 5 && (await pg.locator('nav.baixo .nrec').count()) === 1, 'barra com 5 botões e gravar no centro');
  ok((await pg.locator('.pista.vazia').count()) === 3, 'início vazio mostra pistas vazias');
  await pg.click('#ex-criar'); await pg.waitForSelector('#ti'); await pg.click('[data-nav=inicio]'); await pg.waitForSelector('.console .pista:not(.vazia)');
  ok((await pg.locator('.console .pista:not(.vazia)').count()) >= 3, 'início mostra as faixas reais do projeto em cores');
  ok((await pg.locator('.painel b').allTextContents()).length === 3, 'painel de andamento, compasso e tom');
  await pg.click('.cardcirc'); await pg.waitForSelector('[data-ct]'); ok(/aba=campo|estudar/.test(pg.url()), 'círculo abre a harmonia');
  await pg.click('[data-ab=braco]'); await pg.waitForSelector('svg[aria-label^="Braço"] circle'); const n1 = await pg.locator('svg[aria-label^="Braço"] circle').count(); ok(n1 > 10, 'braço mostra notas coloridas (' + n1 + ')');
  await pg.selectOption('#br-m', 'int'); const n2 = await pg.locator('svg[aria-label^="Braço"] circle').count(); ok(n2 > n1, 'modo intervalos mostra mais notas');
  await pg.click('[data-nav=biblioteca]'); await pg.waitForSelector('[data-abrir]'); const id = await pg.getAttribute('[data-abrir]', 'data-abrir');
  await pg.evaluate((i) => { location.hash = '#/estudio/' + i; }, id); await pg.waitForSelector('canvas[data-w]');
  const pix = await pg.evaluate(() => { const c = document.querySelector('canvas[data-w]'), d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let n = 0; for (let i = 3; i < d.length; i += 4) if (d[i] > 200) n++; return n; }); ok(pix > 500, 'faixa desenha a onda em clipe colorido');
  await pg.click('#vis-m'); ok(await pg.evaluate(() => document.querySelector('#tr').classList.contains('mesa')), 'modo mesa de mixagem'); const alt = await pg.evaluate(() => document.querySelector('#tr input[data-v]').getBoundingClientRect().height); ok(alt > 100, 'fader vertical (altura ' + Math.round(alt) + ')');
  ok(er.length === 0, 'sem erros de página' + (er.length ? ': ' + er.join('|') : ''));
  await b.close(); srv.close(); console.log(mal ? mal + ' FALHA(S)' : 'TUDO OK'); process.exit(mal ? 1 : 0);
})();
