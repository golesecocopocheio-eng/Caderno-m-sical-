// Alinhar todos os instrumentos na aba Masterizar (e desfazer). Uso: node testes/alinhar.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path'); const raiz = path.join(__dirname, '..');
const T = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.woff2': 'font/woff2', '.webmanifest': 'application/json' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': T[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8186);
let f = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) f++; };
(async () => {
  const b = await chromium.launch(); const pg = await (await b.newContext({ viewport: { width: 390, height: 844 } })).newPage(); const er = []; pg.on('pageerror', (e) => er.push(e.message)); pg.on('dialog', (d) => d.accept());
  await pg.goto('http://localhost:8186/#/acertar'); await pg.waitForSelector('#acex'); await pg.click('#acex'); await pg.waitForSelector('#go', { timeout: 60000 });
  const id = await pg.evaluate(() => location.hash.split('/')[2]);
  const conta = () => pg.evaluate(async (i) => { const m = await import('/src/dados/banco.js'); const p = await m.obter(i); const fx = p.faixas; return { n: fx.length, ac: fx.filter((x) => x.tipo === 'acertada').length, mudas: fx.filter((x) => x.mute).length }; }, id);
  const a0 = await conta(); console.log(JSON.stringify(a0));
  await pg.evaluate((i) => { location.hash = '#/alinhar/' + i; }, id); await pg.waitForSelector('#al-go'); ok(true, 'aba Alinhar mostra o botão');
  await pg.click('#al-go'); await pg.waitForFunction(() => /Tudo alinhado|Não consegui/.test((document.querySelector('#al-r') || {}).textContent || ''), null, { timeout: 170000 });
  const txt = await pg.textContent('#al-r'); ok(/Tudo alinhado/.test(txt), 'alinhou: ' + txt.slice(0, 160));
  await pg.waitForTimeout(1500); const a1 = await conta(); console.log(JSON.stringify(a1)); ok(a1.ac === a0.n && a1.mudas === a0.n, 'uma faixa acertada por original, originais silenciadas');
  await pg.waitForSelector('[data-ff] [data-d="100"]'); await pg.click('[data-ff] [data-d="100"]'); await pg.waitForTimeout(500); const off = await pg.evaluate(async (i) => { const m = await import('/src/dados/banco.js'); return (await m.obter(i)).faixas.filter((x) => !x.mute).map((x) => x.off || 0); }, id); ok(off.some((o) => o === 100), 'ajuste manual +100 ms salvo');
  await pg.waitForSelector('#al-un'); await pg.click('#al-un'); await pg.waitForTimeout(1500); const a2 = await conta(); ok(a2.ac === 0 && a2.mudas === 0 && a2.n === a0.n, 'desfazer volta ao estado original');
  ok(er.length === 0, 'sem erros de página ' + er.join('|')); console.log(f ? f + ' FALHA(S)' : 'tudo certo'); await b.close(); srv.close(); process.exit(f ? 1 : 0);
})();
