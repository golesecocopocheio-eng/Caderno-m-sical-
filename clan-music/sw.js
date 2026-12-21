// Funciona offline: usa a rede quando há internet e a cópia salva quando não há.
const VERSAO = 'clan-studio-v26';
const ARQUIVOS = [
  './', './index.html', './manifest.webmanifest', './icon.svg',
  './icons/icon-192.png', './icons/icon-512.png', './icons/maskable-512.png', './icons/apple-touch-icon.png',
  './fonts/onest-latin-wght-normal.woff2', './fonts/unbounded-latin-700-normal.woff2', './fonts/bricolage-grotesque-latin-wght-normal.woff2', './fonts/jetbrains-mono-latin-400-normal.woff2', './fonts/jetbrains-mono-latin-700-normal.woff2',
  './src/ui/tema.css', './src/main.js', './src/ui/telas.js', './src/ui/estrutura.js', './src/ui/editar.js', './src/ui/alinhar.js', './src/ui/passos.js',  './src/dados/banco.js', './src/dados/backup.js', './src/dados/importar-antigo.js', './src/ui/util.js', './src/ui/gravar.js', './src/audio/gravador.js', './src/audio/nativo.js', './src/audio/wav.js', './src/ui/analise.js', './src/ui/estudio.js', './src/ui/banda.js', './src/ui/compor.js', './src/ui/separar.js', './src/ui/acertar.js', './src/ui/master.js', './src/audio/mp3.js', './src/audio/efeitos.js', './vendor/lame.min.js', './src/audio/metronomo.js', './src/ui/metronomo.js', './src/ui/graficos.js', './src/master/dsp.js', './src/ui/estudar.js', './src/ui/visual.js', './src/teoria/exercicios.js', './src/teoria/teoria.js', './src/acertar/dsp.js', './src/acertar/worker.js', './src/ui/novidades.js', './src/ui/comeco.js', './src/separar/dsp.js', './src/separar/worker.js', './src/audio/legenda.js', './src/compor/dic.js', './src/compor/rimas.js', './src/compor/letra.js', './src/compor/harmonia.js', './src/compor/versoes.js', './src/ui/diagnostico.js', './src/banda/gerar.js', './src/audio/mix.js', './src/dados/entregar.js', './src/analise/dsp.js', './src/analise/analisar.js', './src/analise/worker.js',
];
self.addEventListener('install', (e) => { e.waitUntil(caches.open(VERSAO).then((c) => c.addAll(ARQUIVOS))); self.skipWaiting(); });
self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k.startsWith('clan-studio-') && k !== VERSAO).map((k) => caches.delete(k)))));
  self.clients.claim();
});
self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  e.respondWith(
    fetch(e.request)
      .then((r) => { if (r.ok) { const c = r.clone(); caches.open(VERSAO).then((x) => x.put(e.request, c)); } return r; })
      .catch(() => caches.match(e.request).then((r) => r || caches.match('./index.html')))
  );
});
