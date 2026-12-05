// Apagar faixa no Estúdio e na aba Editar; tela Gravar abre com o ajuste de atraso. Uso: node testes/apagar.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path'); const raiz = path.join(__dirname, '..');
const T = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.woff2': 'font/woff2', '.webmanifest': 'application/json' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': T[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8185);
let f = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) f++; };
(async () => {
  const b = await chromium.launch(); const pg = await (await b.newContext({ viewport: { width: 390, height: 844 } })).newPage(); const er = []; pg.on('pageerror', (e) => er.push(e.message)); pg.on('dialog', (d) => d.accept());
  await pg.goto('http://localhost:8185/'); await pg.waitForSelector('#ex-criar'); await pg.click('#ex-criar'); await pg.waitForSelector('#ti');
  const id = await pg.evaluate(() => location.hash.split('/')[2]);
  await pg.evaluate((i) => { location.hash = '#/estudio/' + i; }, id); await pg.waitForSelector('#tr [data-del]'); const n0 = await pg.locator('#tr [data-f]').count();
  await pg.click('#tr .item.sel [data-del]'); await pg.waitForFunction((n) => document.querySelectorAll('#tr [data-f]').length === n - 1, n0, { timeout: 8000 }).catch(() => {}); ok((await pg.locator('#tr [data-f]').count()) === n0 - 1, 'Estúdio: apagar uma faixa (' + n0 + ' -> ' + (n0 - 1) + ')');
  await pg.evaluate((i) => { location.hash = '#/editar/' + i; }, id); await pg.waitForSelector('#ed-ap'); const c0 = await pg.locator('#ed-f [data-i]').count();
  await pg.click('[data-op="duplicar"]'); await pg.waitForTimeout(800); await pg.evaluate((i) => { location.hash = '#/estudio/' + i; }, id); await pg.waitForSelector('#tr [data-del]'); ok((await pg.locator('#tr [data-f]').count()) === c0 + 1, 'Editar: duplicar cria 1 faixa só');
  await pg.evaluate((i) => { location.hash = '#/editar/' + i; }, id); await pg.waitForSelector('#ed-ap'); await pg.click('#ed-ap'); await pg.waitForFunction((n) => document.querySelectorAll('#ed-f [data-i]').length === n, c0, { timeout: 8000 }).catch(() => {}); ok((await pg.locator('#ed-f [data-i]').count()) === c0, 'Editar: apagar a faixa');
  await pg.evaluate((i) => { location.hash = '#/gravar/' + i; }, id); await pg.waitForSelector('#mt-l'); ok(true, 'Gravar mostra ajuste de atraso');
  ok(er.length === 0, 'sem erros de página ' + er.join('|')); console.log(f ? f + ' FALHA(S)' : 'tudo certo'); await b.close(); srv.close(); process.exit(f ? 1 : 0);
})();
