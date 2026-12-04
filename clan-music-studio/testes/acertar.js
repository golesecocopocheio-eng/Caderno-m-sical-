// Teste de "Acertar faixas": 3 violões sintéticos com volumes, tempos e começos diferentes. Uso: node testes/acertar.js
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path'), os = require('os');
const raiz = path.join(__dirname, '..');
const tipos = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.webmanifest': 'application/manifest+json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); } else { r.writeHead(200, { 'content-type': tipos[path.extname(f)] || 'application/octet-stream' }); r.end(d); } }); }).listen(8159);
let mal = 0; const ok = (c, m) => { console.log((c ? 'OK   ' : 'FALHA ') + m); if (!c) mal++; };
const sr = 22050, dur = 30; const rng = (s) => () => (s = (s * 1664525 + 1013904223) >>> 0) / 4294967296;
const padrao = (() => { const r = rng(5), p = []; for (let i = 0; i < 16; i++) p.push(r() < 0.65 ? 1 : 0); p[0] = 1; return p; })();
function violao(bpm, ini, pico, ruidoDb, seed, nota, nome) {
  const n = sr * dur, x = new Float32Array(n), r = rng(seed), passo = 60 / bpm / 2; let t = ini, k = 0;
  while (t < dur - 1) { if (padrao[k % 16]) { const f = nota * (k % 32 < 16 ? 1 : 1.335), i0 = Math.round(t * sr); for (let i = 0; i < sr * 0.6 && i0 + i < n; i++) { const e = Math.exp(-i / (sr * 0.18)); let v = 0; for (let h = 1; h <= 4; h++) v += Math.sin(2 * Math.PI * f * h * i / sr) / h; x[i0 + i] += e * v * 0.4; } } t += passo; k++; }
  let m = 0; for (const v of x) m = Math.max(m, Math.abs(v)); const g = Math.pow(10, pico / 20) / m, nz = Math.pow(10, ruidoDb / 20);
  const b = Buffer.alloc(44 + n * 2); b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(sr, 24); b.writeUInt32LE(sr * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x[i] * g + (r() * 2 - 1) * nz)) * 32767), 44 + i * 2);
  const f = path.join(os.tmpdir(), nome + '.wav'); fs.writeFileSync(f, b); return f;
}
(async () => {
  const arq = [violao(100, 0.5, -3, -50, 1, 196, 'vioa'), violao(96, 1.8, -20, -42, 2, 220, 'viob'), violao(104, 0.2, -14, -46, 3, 247, 'vioc')];
  const b = await chromium.launch(); const erros = []; const pg = await (await b.newContext({ viewport: { width: 390, height: 844 } })).newPage(); pg.on('pageerror', (e) => erros.push(e.message));
  await pg.goto('http://localhost:8159/'); await pg.waitForSelector('#novo'); await pg.click('#novo'); await pg.waitForSelector('#gnp'); const id = pg.url().split('/').pop();
  await pg.click('#gnp'); await pg.waitForSelector('#imp');
  for (let i = 0; i < 3; i++) { const [fc] = await Promise.all([pg.waitForEvent('filechooser'), pg.click('#imp')]); await fc.setFiles(arq[i]); await pg.waitForFunction((n) => document.body.innerText.includes(n), ['vioa', 'viob', 'vioc'][i], { timeout: 30000 }); }
  await pg.goto('http://localhost:8159/#/projeto/' + id); await pg.waitForSelector('#acp'); await pg.click('#acp'); await pg.waitForSelector('#go');
  ok((await pg.locator('[data-f]').count()) === 3, '3 faixas listadas'); await pg.click('#go'); await pg.waitForSelector('#ve', { timeout: 150000 });
  const txt = await pg.textContent('#res'); console.log(txt.replace(/\s+/g, ' ').slice(0, 500));
  ok(/referência/.test(txt), 'uma é a referência'); ok(/volume/.test(txt) && /chiado/.test(txt), 'relata chiado e volume'); ok(/andamento/.test(txt), 'relata andamento'); ok(/atrasada|adiantada/.test(txt), 'relata o atraso');
  const d = await pg.evaluate(async (id) => { const db = await new Promise((r) => { const q = indexedDB.open('clan-music-studio'); q.onsuccess = () => r(q.result); }); const get = (s, k) => new Promise((r) => { const q = db.transaction(s).objectStore(s).get(k); q.onsuccess = () => r(q.result); }); const p = await get('projetos', id); const nov = p.faixas.filter((f) => f.tipo === 'acertada'), org = p.faixas.filter((f) => f.tipo !== 'acertada'); const out = []; for (const f of nov) { const m = await get('midias', f.midiaId); const bu = await new AudioContext().decodeAudioData(await m.blob.arrayBuffer()); const x = bu.getChannelData(0), B = 2205; const v = []; for (let k = 0; k + B < x.length; k += B) { let s = 0; for (let i = 0; i < B; i++) s += x[k + i] ** 2; v.push(10 * Math.log10(s / B + 1e-12)); } const o = [...v].sort((a, c) => a - c); const lim = o[Math.floor(o.length * 0.9)] - 25; const at = v.filter((q) => q > lim); out.push({ n: f.nome, rms: 10 * Math.log10(at.reduce((s, q) => s + Math.pow(10, q / 10), 0) / at.length), dur: bu.duration }); } return { out, org: org.length, nov: nov.length }; }, id);
  console.log(JSON.stringify(d.out)); ok(d.nov === 3 && d.org === 3, '3 acertadas + 3 originais intactas'); const r = d.out.map((x) => x.rms); ok(Math.max(...r) - Math.min(...r) < 1.5, 'volumes iguais (diferença ' + (Math.max(...r) - Math.min(...r)).toFixed(2) + ' dB)');
  // de novo: troca só as acertadas
  await pg.click('#go'); await pg.waitForSelector('#ve', { timeout: 150000 }); const n2 = await pg.evaluate(async (id) => { const db = await new Promise((r) => { const q = indexedDB.open('clan-music-studio'); q.onsuccess = () => r(q.result); }); return new Promise((r) => { const q = db.transaction('projetos').objectStore('projetos').get(id); q.onsuccess = () => r(q.result.faixas.length); }); }, id); ok(n2 === 6, 'rodar de novo troca só as acertadas (total ' + n2 + ')');
  // todas as músicas
  await pg.goto('http://localhost:8159/#/acertar'); await pg.waitForSelector('#tdo'); await pg.click('#tdo'); await pg.waitForFunction(() => /Pronto:/.test(document.body.innerText), null, { timeout: 150000 }); ok(/3 já estavam acertadas/.test(await pg.textContent('#tt')), 'todas as músicas pula as já acertadas: ' + (await pg.textContent('#tt')));
  ok(erros.length === 0, 'sem erros de página' + (erros.length ? ': ' + erros.join(' | ') : ''));
  await b.close(); srv.close(); console.log(mal ? mal + ' FALHA(S)' : 'TUDO OK'); process.exit(mal ? 1 : 0);
})();
