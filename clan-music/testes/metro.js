// Teste do metrônomo, da contagem na gravação, dos efeitos por faixa, do MP3 e das favoritas. Uso: node testes/metro.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path');
const raiz = path.join(__dirname, '..');
const tipos = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.webmanifest': 'application/manifest+json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': tipos[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8161);
let mal = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) mal++; };
(async () => {
  const b = await chromium.launch({ args: ['--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream', '--autoplay-policy=no-user-gesture-required'] }); const erros = [];
  const ctx = await b.newContext({ viewport: { width: 390, height: 844 }, permissions: ['microphone'], acceptDownloads: true }); const pg = await ctx.newPage(); pg.on('pageerror', (e) => erros.push(e.message));
  await pg.goto('http://localhost:8161/'); await pg.waitForSelector('#novo'); await pg.click('#novo'); await pg.waitForSelector('#gnp'); const id = pg.url().split('/').pop();
  // metrônomo
  await pg.goto('http://localhost:8161/#/inicio'); await pg.click('[data-area=metronomo]'); await pg.waitForSelector('#mgo'); await pg.fill('#bp', '90'); await pg.evaluate(() => { const e = document.querySelector('#bp'); e.value = 90; e.dispatchEvent(new Event('input')); });
  ok((await pg.textContent('#mb')) === '90', 'BPM 90 no mostrador'); await pg.selectOption('#cp', '6/8'); ok((await pg.locator('[data-pt]').count()) === 6, '6/8 mostra 6 pulsos'); await pg.click('#mgo'); await pg.waitForTimeout(900); ok(/Parar/.test(await pg.textContent('#mgo')), 'metrônomo liga');
  const cor = await pg.evaluate(() => [...document.querySelectorAll('[data-pt]')].some((e) => e.style.background && e.style.background !== 'rgb(42, 38, 25)' && e.style.background !== '#2a2619')); ok(cor, 'pulso acende no tempo'); await pg.click('#mgo');
  await pg.selectOption('#mp-p', id); await pg.click('#ms'); await pg.waitForTimeout(300); const saved = await pg.evaluate(async (id) => { const db = await new Promise((r) => { const q = indexedDB.open('clan-music-studio'); q.onsuccess = () => r(q.result); }); return new Promise((r) => { const q = db.transaction('projetos').objectStore('projetos').get(id); q.onsuccess = () => r([q.result.bpm, q.result.compasso]); }); }, id); ok(saved[0] === 90 && saved[1] === '6/8', 'andamento e compasso salvos na música: ' + saved);
  // contagem na gravação (rápido: 2/4 a 220 BPM, 1 compasso)
  await pg.goto('http://localhost:8161/#/projeto/' + id); await pg.click('#gnp'); await pg.waitForSelector('#mt-n'); await pg.fill('#mt-b', '220'); await pg.selectOption('#mt-c', '2/4'); await pg.selectOption('#mt-n', '1');
  await pg.click('#rec'); await pg.waitForFunction(() => /Contagem/.test(document.querySelector('#msg')?.textContent || document.body.innerText), null, { timeout: 5000 }); ok(true, 'mostra "Contagem…"');
  await pg.waitForFunction(() => document.querySelector('#rec').classList.contains('on'), null, { timeout: 8000 }); ok(true, 'depois da contagem começa a gravar'); await pg.waitForTimeout(1800); await pg.click('#rec'); await pg.waitForFunction(() => /salva/i.test(document.body.innerText), null, { timeout: 20000 }); ok(true, 'gravação com contagem foi salva');
  // cancelar contagem
  await pg.selectOption('#mt-n', '2'); await pg.fill('#mt-b', '60'); await pg.click('#rec'); await pg.waitForTimeout(500); await pg.click('#rec'); await pg.waitForTimeout(300); ok(/cancelada/i.test(await pg.textContent('body')), 'dá para cancelar a contagem');
  // efeitos + mp3 no estúdio (projeto com 2 faixas já gravadas: grava uma segunda)
  await pg.selectOption('#mt-n', '0'); await pg.click('#rec'); await pg.waitForTimeout(1500); await pg.click('#rec'); await pg.waitForFunction(() => (document.body.innerText.match(/salva/gi) || []).length >= 1, null, { timeout: 20000 }); await pg.waitForTimeout(800);
  await pg.goto('http://localhost:8161/#/estudio/' + id); await pg.waitForSelector('[data-fxb]'); await pg.click('[data-fxb]'); await pg.waitForSelector('[data-fx=rev]', { state: 'visible' });
  await pg.evaluate(() => { const r = document.querySelector('[data-fx=rev]'); r.value = 0.5; r.dispatchEvent(new Event('input')); const d = document.querySelector('[data-fx=del]'); d.value = 0.4; d.dispatchEvent(new Event('input')); const g = document.querySelector('[data-fx=g]'); g.value = 4; g.dispatchEvent(new Event('input')); });
  await pg.waitForTimeout(700); await pg.click('#pl'); await pg.waitForTimeout(800); await pg.click('#pl'); ok(true, 'tocar com efeitos não quebra');
  await pg.goto('http://localhost:8161/#/inicio'); await pg.goto('http://localhost:8161/#/estudio/' + id); await pg.waitForSelector('[data-fxb]'); ok(/●/.test(await pg.textContent('[data-fxb]')), 'efeitos ficam salvos na faixa');
  const [dl] = await Promise.all([pg.waitForEvent('download', { timeout: 120000 }), pg.click('#ex3')]); const pth = await dl.path(); const bytes = fs.readFileSync(pth); ok(/\.mp3$/.test(dl.suggestedFilename()) && bytes.length > 5000 && (bytes[0] === 0xff || bytes.slice(0, 3).toString() === 'ID3'), 'MP3 gerado (' + dl.suggestedFilename() + ', ' + bytes.length + ' bytes)');
  // favoritas
  await pg.goto('http://localhost:8161/#/estudar'); await pg.waitForSelector('[data-ab=cad]'); await pg.click('[data-ab=cad]'); await pg.click('[data-fav]'); await pg.click('[data-ab=fav]'); ok((await pg.locator('[data-fav-del]').count()) === 1, 'progressão favorita salva e listada'); await pg.click('[data-fav-del]'); ok((await pg.locator('[data-fav-del]').count()) === 0, 'favorita apagada');
  ok(erros.length === 0, 'sem erros de página' + (erros.length ? ': ' + erros.join(' | ') : ''));
  await b.close(); srv.close(); console.log(mal ? mal + ' FALHA(S)' : 'TUDO OK'); process.exit(mal ? 1 : 0);
})();
