// Bar Conect para computador (Windows). Abre o mesmo app do site, então está sempre atualizado
// e os dados são os mesmos do celular (mesmo código do bar).
const { app, BrowserWindow, shell, session, Menu } = require('electron');
const path = require('path');

const SITE = 'https://golesecocopocheio-eng.github.io/Caderno-m-sical-/index.html';
const DOMINIO = 'golesecocopocheio-eng.github.io';

function criar() {
  const w = new BrowserWindow({
    width: 1280, height: 800, minWidth: 380, minHeight: 600, show: false,
    title: 'Bar Conect', icon: path.join(__dirname, 'icon.png'), backgroundColor: '#12051f',
    autoHideMenuBar: true,
    webPreferences: { contextIsolation: true, sandbox: true, spellcheck: false },
  });
  Menu.setApplicationMenu(null);
  // câmera (foto do cardápio, notas e comprovantes) e área de transferência
  session.defaultSession.setPermissionRequestHandler((wc, perm, ok) => ok(['media', 'clipboard-sanitized-write', 'clipboard-read', 'notifications'].includes(perm)));
  // links de fora (WhatsApp, Google Drive, GitHub...) abrem no navegador do computador
  const deFora = (u) => { try { return new URL(u).host !== DOMINIO; } catch (e) { return true; } };
  w.webContents.setWindowOpenHandler(({ url }) => { if (deFora(url)) { shell.openExternal(url); return { action: 'deny' }; } return { action: 'allow' }; });
  w.webContents.on('will-navigate', (e, url) => { if (deFora(url) && !url.startsWith('file:')) { e.preventDefault(); shell.openExternal(url); } });
  // sem internet ao abrir: tela com "tentar de novo"
  w.webContents.on('did-fail-load', (e, code, desc, url, principal) => { if (principal && code !== -3) w.loadFile(path.join(__dirname, 'offline.html')); });
  // F5 recarrega, Ctrl + / Ctrl - mudam o tamanho
  w.webContents.on('before-input-event', (e, i) => {
    if (i.type !== 'keyDown') return;
    if (i.key === 'F5') w.webContents.reload();
    if (i.key === 'F11') { e.preventDefault(); w.setFullScreen(!w.isFullScreen()); }
    if (i.control && (i.key === '=' || i.key === '+')) w.webContents.setZoomLevel(w.webContents.getZoomLevel() + 0.5);
    if (i.control && i.key === '-') w.webContents.setZoomLevel(w.webContents.getZoomLevel() - 0.5);
    if (i.control && i.key === '0') w.webContents.setZoomLevel(0);
  });
  // abre em tela cheia (maximizada), como programa de computador
  w.once('ready-to-show', () => { w.maximize(); w.show(); });
  // sempre a versão mais nova do site: limpa só o cache de arquivos (os dados e o login ficam)
  session.defaultSession.clearStorageData({ storages: ['serviceworkers', 'cachestorage'] })
    .catch(() => {}).then(() => session.defaultSession.clearCache()).catch(() => {})
    .then(() => w.loadURL(SITE));
}

if (!app.requestSingleInstanceLock()) app.quit();
else {
  app.on('second-instance', () => { const w = BrowserWindow.getAllWindows()[0]; if (w) { if (w.isMinimized()) w.restore(); w.focus(); } });
  app.whenReady().then(criar);
  app.on('window-all-closed', () => app.quit());
}
