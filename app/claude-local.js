/* Banco de dados do aplicativo do bar, para rodar fora do claude.ai.
 *
 * Faz o papel de claude.use("db") e claude.use("user") nos projetos originais
 * (Caixa bar, Portaria do Bar e Estoque do Bar), sem mudar nada neles.
 *
 * - Com o Firebase configurado (firebase-config.js) e um código do bar escolhido,
 *   os dados ficam no Firebase e sincronizam ao vivo entre os celulares.
 * - Sem isso, os dados ficam salvos só no próprio aparelho (localStorage).
 * - Dentro do claude.ai este arquivo não faz nada.
 */
(function () {
  // 🎭 Modo demonstração (demo.js): bar de exemplo só neste celular, sem ligar na nuvem do bar de verdade
  try { if (localStorage.getItem('bar-demo')) window.FIREBASE_CONFIG = null; } catch (e) {}
  if (typeof window.claude !== 'undefined') return;

  const APP = (location.pathname.split('/').pop() || 'index').replace(/\.html?$/, '');
  const codigo = () => (localStorage.getItem('bar-codigo') || '').trim();
  const nome = () => (localStorage.getItem('bar-nome') || '').trim();

  function loadScript(src) {
    return new Promise((ok, fail) => {
      const s = document.createElement('script');
      s.src = src;
      s.onload = ok;
      s.onerror = () => fail(new Error('Não carregou ' + src));
      document.head.appendChild(s);
    });
  }

  /* ---------------- Histórico de alterações ----------------
   * Cada gravação (criar, mudar ou apagar) guarda uma cópia do documento como ficou (ou, ao
   * apagar, como era antes), com data, hora e quem fez. Com o Firebase ligado, o histórico fica
   * na nuvem (bares/{codigo}/historico); sem ele, fica neste aparelho (últimas alterações). */
  const HIST_KEY = 'bar-historico';
  const HIST_MAX = 400, HIST_BYTES = 1500000;
  function histLocal(entrada) {
    let h = [];
    try { h = JSON.parse(localStorage.getItem(HIST_KEY)) || []; } catch (e) {}
    const ult = [...h].reverse().find((x) => x.app === entrada.app && x.col === entrada.col && x.id === entrada.id);
    if (ult && ult.op === entrada.op && ult.dados === entrada.dados) return;
    h.push(entrada);
    while (h.length > HIST_MAX) h.shift();
    let txt = JSON.stringify(h);
    while (txt.length > HIST_BYTES && h.length > 1) { h.shift(); txt = JSON.stringify(h); }
    try { localStorage.setItem(HIST_KEY, txt); } catch (e) {}
  }
  const quem = () => nome() || 'Este aparelho';


  /* ---------------- Realtime Database com cara de Firestore ----------------
   * O Firestore pede cartão em alguns projetos; o Realtime Database é grátis sem cartão.
   * Este adaptador oferece as mesmas funções que o app usa do Firestore (collection, doc,
   * where, orderBy, limit, get, set, update, delete, add, onSnapshot, batch).
   * Cada documento fica em <caminho>/_d como texto JSON (assim nada se perde), e os campos
   * "noite" e "t" ficam ao lado para as buscas rápidas no servidor. */
  function fsDoRtdb(rdb) {
    const IDX = ['noite', 't'];
    const ler = (v) => { try { return v && typeof v._d === 'string' ? JSON.parse(v._d) : undefined; } catch (e) { return undefined; } };
    const gravar = (dados) => {
      const o = { _d: JSON.stringify(dados ?? {}) };
      IDX.forEach((k) => { const x = dados && dados[k]; o[k] = (typeof x === 'string' || typeof x === 'number') ? x : null; });
      return o;
    };
    const docSnap = (id, dados) => ({ id, exists: dados !== undefined, data: () => (dados === undefined ? undefined : JSON.parse(JSON.stringify(dados))) });
    const qSnap = (lista) => ({ docs: lista, size: lista.length, empty: !lista.length, forEach: (f) => lista.forEach(f) });
    const fs = {};
    function docRef(colPath, colId, id) {
      const path = colPath + '/' + id;
      const ref = rdb.ref(path);
      const d = {
        id, path, firestore: fs, parent: { id: colId, path: colPath },
        collection: (n) => colRef(path + '/' + n, n),
        get: async () => docSnap(id, ler((await ref.once('value')).val())),
        set: async (v, o) => {
          let dados = JSON.parse(JSON.stringify(v ?? {}));
          if (o && o.merge) { const atual = ler((await ref.once('value')).val()); if (atual) dados = Object.assign(atual, dados); }
          await ref.update(gravar(dados));
        },
        update: async (v) => { const atual = ler((await ref.once('value')).val()) || {}; await ref.update(gravar(Object.assign(atual, JSON.parse(JSON.stringify(v ?? {}))))); },
        delete: () => ref.remove(),
        onSnapshot: (...args) => { if (typeof args[0] !== 'function') args.shift(); const [cb, err] = args;
          const h = (s) => cb(docSnap(id, ler(s.val())));
          ref.on('value', h, (e) => err && err(e));
          return () => ref.off('value', h);
        },
      };
      return d;
    }
    function colRef(colPath, colId, filtros = [], ordem = null, lim = null) {
      const base = rdb.ref(colPath);
      const montar = () => {
        let q = base;
        const f = filtros.find(([c, op]) => op === '==' && IDX.includes(c));
        if (f) q = q.orderByChild(f[0]).equalTo(f[2]);
        else if (ordem && IDX.includes(ordem[0]) && lim) q = ordem[1] === 'desc' ? q.orderByChild(ordem[0]).limitToLast(lim) : q.orderByChild(ordem[0]).limitToFirst(lim);
        return q;
      };
      const comparar = (a, op, b) => op === '==' ? a === b : op === '!=' ? a !== b : op === '<' ? a < b : op === '<=' ? a <= b : op === '>' ? a > b : op === '>=' ? a >= b : op === 'in' ? (b || []).includes(a) : true;
      const resultado = (val) => {
        let lista = [];
        Object.entries(val || {}).forEach(([id, v]) => { const dados = ler(v); if (dados !== undefined) lista.push([id, dados]); });
        lista = lista.filter(([, x]) => filtros.every(([c, op, b]) => comparar(x[c], op, b)));
        if (ordem) { const [c, dir] = ordem; lista.sort((a, b) => { const p = a[1][c], q = b[1][c]; const r = p < q ? -1 : p > q ? 1 : 0; return dir === 'desc' ? -r : r; }); }
        if (lim) lista = lista.slice(0, lim);
        return qSnap(lista.map(([id, x]) => docSnap(id, x)));
      };
      return {
        id: colId, path: colPath,
        doc: (id) => docRef(colPath, colId, id || base.push().key),
        add: async (v) => { const r = docRef(colPath, colId, base.push().key); await r.set(v); return r; },
        where: (c, op, v) => colRef(colPath, colId, [...filtros, [c, op, v]], ordem, lim),
        orderBy: (c, dir) => colRef(colPath, colId, filtros, [c, dir || 'asc'], lim),
        limit: (n) => colRef(colPath, colId, filtros, ordem, n),
        get: async () => resultado((await montar().once('value')).val()),
        onSnapshot: (...args) => { if (typeof args[0] !== 'function') args.shift(); const [cb, err] = args;
          const q = montar(), h = (s) => cb(resultado(s.val()));
          q.on('value', h, (e) => err && err(e));
          return () => q.off('value', h);
        },
      };
    }
    fs.collection = (n) => colRef(n, n);
    fs.batch = () => {
      const mudancas = {};
      return {
        set: (r, v) => { const g = gravar(JSON.parse(JSON.stringify(v ?? {}))); Object.entries(g).forEach(([k, x]) => { mudancas[r.path + '/' + k] = x; }); },
        commit: () => rdb.ref().update(mudancas),
      };
    };
    return fs;
  }

  /* ---------------- Modo nuvem (Firebase) ---------------- */
  // A conexão (login e dono do bar) é feita uma única vez, na tela principal do app,
  // e as abas (Caixa, Portaria, Estoque) usam essa mesma conexão. Assim o aparelho
  // tem uma só identidade, mesmo com as três abas abrindo ao mesmo tempo.
  let core = null, base = null;
  // Liga o Firebase (sem precisar do código do bar: o login por e-mail usa antes de entrar no bar)
  function abrirFirebase() {
    if (base) return base;
    base = (async () => {
      if (typeof window.FIREBASE_CONFIG === 'undefined') await loadScript('firebase-config.js');
      const cfg = window.FIREBASE_CONFIG;
      if (!cfg) return null;
      await loadScript('vendor/firebase-app-compat.js');
      await loadScript('vendor/firebase-auth-compat.js');
      // Com databaseURL usa o Realtime Database (grátis, sem cartão); sem ele, o Firestore.
      const rt = !!cfg.databaseURL;
      await loadScript(rt ? 'vendor/firebase-database-compat.js' : 'vendor/firebase-firestore-compat.js');
      const fb = window.firebase;
      const app = fb.apps.length ? fb.app() : fb.initializeApp(cfg);
      const auth = app.auth();
      const emu = localStorage.getItem('bar-fb-emulador'); // só para testes: host:portaBanco:portaAuth
      let fs;
      if (rt) {
        const rdb = app.database();
        if (emu) { const [host, dbPort, authPort] = emu.split(':'); rdb.useEmulator(host, Number(dbPort)); auth.useEmulator('http://' + host + ':' + authPort, { disableWarnings: true }); }
        fs = fsDoRtdb(rdb);
      } else {
        fs = app.firestore();
        if (emu) {
          const [host, fsPort, authPort] = emu.split(':');
          fs.useEmulator(host, Number(fsPort));
          auth.useEmulator('http://' + host + ':' + authPort, { disableWarnings: true });
        }
        fs.settings({ ignoreUndefinedProperties: true, merge: true });
        try { await fs.enablePersistence({ synchronizeTabs: true }); } catch (e) { /* sem cache offline neste navegador */ }
      }
      return { app, auth, fs };
    })();
    return base;
  }
  function iniciarCore() {
    if (core) return core;
    core = (async () => {
      if (!codigo()) return null;
      const B = await abrirFirebase();
      if (!B) return null;
      const { auth, fs } = B;

      const user = await new Promise((ok) => {
        const off = auth.onAuthStateChanged((u) => {
          if (u) { off(); ok(u); } else auth.signInAnonymously().catch(() => {});
        });
      });

      const bar = fs.collection('bares').doc(codigo());
      let info = null, naoExiste = false;
      // Bar novo: só o dono do aplicativo cria. O banco só aceita se este celular já for dono
      // de outro bar (campo "de"); os bares de que este celular é dono ficam em bar-meus.
      const meus = () => { let l = []; try { l = JSON.parse(localStorage.getItem('bar-meus') || '[]'); } catch (e) {} for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (k.indexOf('bar-espaco:') === 0) l.push(k.slice(11)); } return [...new Set(l)].filter((x) => x && x !== codigo() && x !== '_sem_codigo'); };
      // Proteção: se o Firebase do aparelho travar (cópia local antiga, de antes de uma mudança de
      // acesso), limpa a cópia local e abre de novo, uma vez por sessão.
      const vigia = setTimeout(async () => {
        if (sessionStorage.getItem('bar-fb-limpo')) return;
        sessionStorage.setItem('bar-fb-limpo', '1');
        try { await fs.terminate(); await fs.clearPersistence(); } catch (e) {}
        location.reload();
      }, 25000);
      try {
        const snap = await bar.get({ source: 'server' }).catch(() => bar.get());
        if (snap.exists) info = snap.data();
        else {
          for (const de of meus()) {
            try { const novo = { dono: user.uid, criado: Date.now(), de }; await bar.set(novo); info = novo; break; } catch (e) {}
          }
          if (!info) naoExiste = true;
        }
      } catch (e) {
        try { const snap = await bar.get(); info = snap.exists ? snap.data() : null; } catch (e2) {}
      }
      clearTimeout(vigia);
      if (naoExiste) { const mostra = () => { if (!document.body) return setTimeout(mostra, 100); telaNaoExiste(); }; mostra(); return null; }
      if (nome()) bar.collection('pessoas').doc(user.uid).set({ nome: nome(), t: Date.now() }).catch(() => {});
      // Dono: quem criou o código do bar OU quem liberou este celular com o PIN do dono
      // (bares/{codigo}/acesso/donos: { pin: hash, uids: [...] }).
      let acesso = {};
      try { const a = await bar.collection('acesso').doc('donos').get(); if (a.exists) acesso = a.data() || {}; } catch (e) {}
      let liberado = false;
      try { const d = await bar.collection('donos').doc(user.uid).get(); liberado = d.exists; } catch (e) {}
      const donoReal = (!!info && info.dono === user.uid) || liberado || (Array.isArray(acesso.uids) && acesso.uids.includes(user.uid));
      // 👥 Função da pessoa (Gerente, Caixa, Estoque, Portaria), liberada com o PIN daquela função.
      let funcao = donoReal ? 'dono' : '';
      let fixo = false;
      if (!donoReal) { try { const f = await bar.collection('funcoes').doc(user.uid).get(); if (f.exists) { funcao = (f.data() || {}).f || ''; fixo = !!(f.data() || {}).fixo; } }
        catch (e) { if (/permission/.test((e && e.code) || '')) { const l = liberadoLocal(); if (l) funcao = l; } } }
      // o gerente mexe em tudo, como o dono (só não troca PINs nem libera pessoas)
      const dono = donoReal || funcao === 'gerente';
      if (donoReal) { try { const l = JSON.parse(localStorage.getItem('bar-meus') || '[]'); if (!l.includes(codigo())) { l.push(codigo()); localStorage.setItem('bar-meus', JSON.stringify(l)); } } catch (e) {} }
      // Uma vez por bar: sobe para a nuvem o que a Portaria e o Estoque já tinham guardado só
      // neste celular. Não apaga nada; registros com o mesmo id são substituídos. Valores e
      // configurações só sobem do celular do dono. Do celular da equipe sobem só as entradas e
      // saídas da Portaria lançadas nele (marcadas como dele), porque é só isso que a equipe pode gravar.
      const MIG = 'bar-migrado:' + codigo();
      if (!localStorage.getItem(MIG) && (dono || funcao === 'portaria')) {
        try {
          let lote = fs.batch(); let n = 0;
          for (const app of (dono ? ['portaria', 'estoque'] : ['portaria'])) {
            let local = {};
            try { local = JSON.parse(localStorage.getItem('app-bar-db:' + app + '.html')) || {}; } catch (e) {}
            for (const [col, docs] of Object.entries(local)) {
              if (!dono && !['entradas', 'saidas', 'log'].includes(col)) continue;
              for (const [id, v0] of Object.entries(docs || {})) { const v = dono ? v0 : { ...v0, u: user.uid }; lote.set(bar.collection(app + '_' + col).doc(id), v); if (++n === 400) { await lote.commit(); lote = fs.batch(); n = 0; } }
            }
          }
          if (n) await lote.commit();
          localStorage.setItem(MIG, String(Date.now()));
        } catch (e) { /* tenta de novo na próxima abertura */ }
      }
      // Com login (e-mail ou Google): guarda a lista de bares da pessoa, para entrar fácil em outro celular
      if (!user.isAnonymous) try { fs.collection('usuarios').doc(user.uid).set({ bares: window.firebase.firestore.FieldValue.arrayUnion(codigo()), ultimo: codigo(), email: user.email || '', t: Date.now() }, { merge: true }).catch(() => {}); } catch (e) {}
      const pronto = { bar, user, dono, donoReal, funcao, fixo, info, acesso };
      try { vigiarAcesso(pronto); } catch (e) {}
      return pronto;
    })();
    return core;
  }
  window.__barIniciarCore = iniciarCore;

  /* 🏠 Cada bar com o seu espaço neste celular: caixa, vales, chave e maquininhas do Mercado Pago,
     cópias locais das abas e rascunhos. Ao trocar o código do bar, o espaço do bar atual é guardado
     (bar-espaco:<código>) e o do outro bar volta. Nada de um bar aparece no outro. */
  const DO_BAR = (k) => /^(caixa-bar|caixa-bar-meta|caixa-bar-sync|mp-token|mp-papeis|mp-device|mp-maquina|bar-porta-precos|bar-precos-rascunho|bar-historico|bar-backup-auto)$/.test(k) || k.indexOf('app-bar-db:') === 0;
  window.__barTrocarLocal = function (novo) {
    const atual = localStorage.getItem('bar-codigo') || localStorage.getItem('bar-codigo-anterior') || '';
    localStorage.removeItem('bar-codigo-anterior');
    if (!novo || atual === novo) { if (novo) localStorage.setItem('bar-codigo', novo); return true; }
    const chaves = []; for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (DO_BAR(k)) chaves.push(k); }
    const guarda = {}; chaves.forEach((k) => { guarda[k] = localStorage.getItem(k); });
    // dados sem bar conhecido (não deveria acontecer): ficam guardados à parte, nunca vão para o outro bar
    if (chaves.length) { try { localStorage.setItem('bar-espaco:' + (atual || '_sem_codigo'), JSON.stringify(guarda)); } catch (e) { alert('Não consegui guardar os dados deste bar no celular (sem espaço). Nada foi mudado.'); return false; } }
    chaves.forEach((k) => localStorage.removeItem(k));
    let volta = null; try { volta = JSON.parse(localStorage.getItem('bar-espaco:' + novo) || 'null'); } catch (e) {}
    if (volta) { Object.entries(volta).forEach(([k, v]) => { try { localStorage.setItem(k, v); } catch (e) {} }); localStorage.removeItem('bar-espaco:' + novo); }
    localStorage.setItem('bar-codigo', novo);
    return true;
  };

  /* 👑 Dono do bar pelo PIN (Ajustes). O PIN fica guardado só como código embaralhado (hash). */
  const hashPin = async (pin) => {
    const b = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(codigo() + '|' + String(pin).trim()));
    return [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, '0')).join('');
  };
  window.__barDono = {
    // temPin: true/false para o dono; null para a equipe (ela não pode ver se existe PIN).
    async estado() { const c = await iniciarCore().catch(() => null); if (!c) return { nuvem: false, dono: true, donoReal: true, funcao: 'dono' }; if (!c.donoReal && c.funcao) { try { const f = await c.bar.collection('funcoes').doc(c.user.uid).get(); c.fixo = f.exists && !!(f.data() || {}).fixo; } catch (e) {} }
      return { nuvem: true, dono: c.dono, donoReal: c.donoReal, funcao: c.funcao, fixo: !!c.fixo, temPin: c.donoReal ? !!(c.acesso && c.acesso.pin) : null }; },
    async virar(pin) {
      const c = await iniciarCore(); if (!c) throw new Error('a nuvem não está ligada');
      if (!/^\d{4,8}$/.test(String(pin).trim())) throw new Error('o PIN precisa ter de 4 a 8 números');
      const h = await hashPin(pin);
      if (c.donoReal) {
        // Dono cria ou troca o PIN. Só o dono lê e grava este documento.
        const ref = c.bar.collection('acesso').doc('donos'); const s = await ref.get(); const a = s.exists ? (s.data() || {}) : {};
        const uids = [...new Set([...(a.uids || []), c.user.uid, ...(c.info && c.info.dono ? [c.info.dono] : [])])];
        await ref.set({ pin: h, uids, t: Date.now() });
        return { novoPin: !a.pin || a.pin !== h };
      }
      // Equipe: o banco só aceita se o PIN for igual ao do dono (conferido nas regras do Firebase).
      try { await c.bar.collection('donos').doc(c.user.uid).set({ pin: h, nome: nome() || '', t: Date.now() }); }
      catch (e) { throw new Error('PIN errado (ou o dono ainda não criou o PIN)'); }
      return { novoPin: false };
    },
    // O dono, no celular do funcionário: digita o PIN e escolhe a função. Por um instante o celular
    // vira dono (só assim o banco aceita dar a função), grava a função e deixa de ser dono.
    async liberarAqui(pin, f) {
      const c = await iniciarCore(); if (!c) throw new Error('sem conexão com o bar');
      if (!FUNCOES.includes(f)) throw new Error('escolha a função');
      const h = await hashPin(pin), ref = c.bar.collection('donos').doc(c.user.uid);
      // regras antigas do Firebase (sem "funcoes"): a pessoa não consegue ler a própria função
      let antigas = false;
      try { await c.bar.collection('funcoes').doc(c.user.uid).get({ source: 'server' }); } catch (e) { antigas = /permission/.test((e && e.code) || ''); }
      if (antigas && f !== 'portaria') throw new Error('Para liberar ' + f + ' precisa publicar as regras novas do Firebase. A 🚪 Portaria já dá para liberar aqui.');
      try { await ref.set({ pin: h, nome: nome() || '', t: Date.now() }); }
      catch (e) { throw new Error('PIN errado (ou o dono ainda não criou o PIN em Ajustes)'); }
      if (antigas) {
        // PIN conferido pelo Firebase (o celular virou dono por um instante); volta a não ser dono e
        // libera a Portaria neste celular. Com as regras antigas a Portaria já grava para quem tem o link.
        await ref.delete().catch(() => {});
        localStorage.setItem('bar-libera-local:' + codigo(), JSON.stringify({ f, t: Date.now() }));
        return;
      }
      try { await c.bar.collection('funcoes').doc(c.user.uid).set({ f, nome: nome() || '', t: Date.now(), por: 'pin' }); }
      catch (e) {
        await ref.delete().catch(() => {});
        throw new Error('O Firebase recusou (' + ((e && e.code) || e) + ').');
      }
      await ref.delete().catch(() => {});
      await c.bar.collection('pedidos').doc(c.user.uid).delete().catch(() => {});
    },
  };

  /* 🔐 Login de verdade. O celular entra sozinho com uma conta "anônima"; criando login com e-mail
     e senha, essa mesma conta ganha e-mail e senha (continua dona do bar). Em outro celular, é só
     entrar com o e-mail e a senha: volta a ser dono, sem PIN. Google: só no site (no app instalado
     o Google não deixa abrir a janela de login). */
  const ERR = (e) => {
    const c = (e && e.code) || '';
    const m = { 'auth/email-already-in-use': 'esse e-mail já tem login. Use "Já tenho login".', 'auth/credential-already-in-use': 'essa conta já tem login. Use "Já tenho login".', 'auth/invalid-email': 'e-mail inválido', 'auth/weak-password': 'a senha precisa ter pelo menos 6 caracteres',
      'auth/wrong-password': 'senha errada', 'auth/invalid-credential': 'e-mail ou senha errados', 'auth/invalid-login-credentials': 'e-mail ou senha errados', 'auth/user-not-found': 'não achei login com esse e-mail', 'auth/too-many-requests': 'muitas tentativas; espere alguns minutos',
      'auth/operation-not-allowed': 'o login por e-mail ainda não foi ligado no Firebase (Authentication → Sign-in method)', 'auth/network-request-failed': 'sem internet', 'auth/popup-blocked': 'o navegador bloqueou a janela; libere pop-ups', 'auth/popup-closed-by-user': 'a janela foi fechada', 'auth/unauthorized-domain': 'este endereço não está liberado no Firebase (Authentication → Settings → Authorized domains)' };
    return new Error(m[c] || (e && e.message) || String(e));
  };
  const nativo = () => { try { return !!(window.Capacitor && window.Capacitor.isNativePlatform && window.Capacitor.isNativePlatform()); } catch (e) { return false; } };
  async function authPronto() {
    const B = await abrirFirebase(); if (!B) throw new Error('a nuvem não está ligada');
    await new Promise((ok) => { const off = B.auth.onAuthStateChanged(() => { off(); ok(); }); });
    return B;
  }
  async function baresDe(B) { try { const s = await B.fs.collection('usuarios').doc(B.auth.currentUser.uid).get(); return s.exists ? (s.data() || {}) : {}; } catch (e) { return {}; } }
  window.__barConta = {
    google: !nativo(),
    async estado() {
      if (!window.FIREBASE_CONFIG) return { nuvem: false };
      try { const B = await authPronto(); const u = B.auth.currentUser; return { nuvem: true, logado: !!u && !u.isAnonymous, email: (u && (u.email || (u.providerData[0] || {}).email)) || '' }; } catch (e) { return { nuvem: false }; }
    },
    // cria login para a conta deste celular (continua com tudo o que já tem)
    async criar(email, senha) {
      const B = await authPronto(); const fb = window.firebase; email = String(email || '').trim();
      const cred = fb.auth.EmailAuthProvider.credential(email, String(senha || ''));
      try { if (B.auth.currentUser) await B.auth.currentUser.linkWithCredential(cred); else await B.auth.createUserWithEmailAndPassword(email, senha); } catch (e) { throw ERR(e); }
    },
    // entra numa conta que já tem login (outro celular). Devolve os bares dessa conta.
    async entrar(email, senha) {
      const B = await authPronto();
      try { await B.auth.signInWithEmailAndPassword(String(email || '').trim(), String(senha || '')); } catch (e) { throw ERR(e); }
      return baresDe(B);
    },
    async entrarGoogle() {
      const B = await authPronto(); const fb = window.firebase; const prov = new fb.auth.GoogleAuthProvider(); const u = B.auth.currentUser;
      try { if (u && u.isAnonymous) await u.linkWithPopup(prov); else await B.auth.signInWithPopup(prov); }
      catch (e) {
        // essa conta Google já tem login: entra nela
        if (e && e.code === 'auth/credential-already-in-use' && e.credential) { try { await B.auth.signInWithCredential(e.credential); } catch (e2) { throw ERR(e2); } }
        else throw ERR(e);
      }
      return baresDe(B);
    },
    async esqueci(email) { const B = await authPronto(); try { await B.auth.sendPasswordResetEmail(String(email || '').trim()); } catch (e) { throw ERR(e); } },
    async sair() { const B = await authPronto(); await B.auth.signOut(); },
  };

  /* 👥 Equipe: ninguém entra sem o dono liberar. Quem digita o código do bar manda um pedido
     (pedidos/{uid}); o dono escolhe a função (Gerente, Caixa, Estoque, Portaria) ou recusa.
     No fechamento (🔒 trancar o dia no Caixa) todo mundo perde o acesso. */
  const FUNCOES = ['gerente', 'caixa', 'estoque', 'portaria'];
  window.__barFuncoes = {
    lista: FUNCOES,
    async ver() {
      const c = await iniciarCore(); if (!c || !c.dono) return null;
      const pedidos = [], pessoas = [];
      let erro = '';
      try { const s = await c.bar.collection('pedidos').get({ source: 'server' }); s.docs.forEach((d) => pedidos.push({ uid: d.id, nome: (d.data() || {}).nome || 'Sem nome', t: (d.data() || {}).t || 0, quer: (d.data() || {}).quer || '' })); } catch (e) { erro = (e && (e.code || e.message)) || String(e); }
      try { const s = await c.bar.collection('funcoes').get(); s.docs.forEach((d) => pessoas.push({ uid: d.id, f: (d.data() || {}).f, nome: (d.data() || {}).nome || 'Sem nome', t: (d.data() || {}).t || 0, fixo: !!(d.data() || {}).fixo })); } catch (e) {}
      // último acesso de cada liberado (cada celular grava a hora em que abriu o app)
      await Promise.all(pessoas.map(async (p) => { try { const x = await c.bar.collection('pessoas').doc(p.uid).get(); if (x.exists) { p.ult = (x.data() || {}).t || 0; if (p.nome === 'Sem nome' && x.data().nome) p.nome = x.data().nome; } } catch (e) {} }));
      pedidos.sort((a, b) => a.t - b.t);
      return { pedidos: pedidos.filter((p) => !pessoas.some((x) => x.uid === p.uid)), pessoas, podeLiberar: c.donoReal, erro };
    },
    async liberar(uid, f, nomeP) {
      const c = await iniciarCore(); if (!c || !c.donoReal) throw new Error('só o dono libera');
      if (!FUNCOES.includes(f)) throw new Error('função desconhecida');
      await c.bar.collection('funcoes').doc(uid).set({ f, nome: nomeP || '', t: Date.now(), por: c.user.uid });
      await c.bar.collection('pedidos').doc(uid).delete().catch(() => {});
    },
    async recusar(uid) { const c = await iniciarCore(); if (!c) return; await c.bar.collection('pedidos').doc(uid).delete(); },
    // 📌 fixo: não perde o acesso no fechamento
    async fixar(uid, sim) { const c = await iniciarCore(); if (!c || !c.donoReal) throw new Error('só o dono'); await c.bar.collection('funcoes').doc(uid).update({ fixo: !!sim }); },
    async tirar(uid) { const c = await iniciarCore(); if (!c) return; await c.bar.collection('funcoes').doc(uid).delete(); },
    // fechamento: tira o acesso de todo mundo (menos o dono e quem é 📌 fixo) e apaga os pedidos
    async encerrar() {
      const c = await iniciarCore(); if (!c || !c.dono) return 0; let n = 0;
      for (const col of ['funcoes', 'pedidos']) {
        try { const s = await c.bar.collection(col).get(); for (const d of s.docs) { if (d.id === c.user.uid) continue; if (col === 'funcoes' && (d.data() || {}).fixo) continue; await d.ref.delete(); if (col === 'funcoes') n++; } } catch (e) {}
      }
      return n;
    },
    // dono: avisa dos pedidos ao vivo e também confere no servidor a cada 15 s e ao voltar para o app
    ouvirPedidos(cb) {
      iniciarCore().then((c) => {
        if (!c || !c.donoReal) return;
        let ult = '';
        const entregar = (docs) => { const l = docs.map((d) => ({ uid: d.id, ...(d.data() || {}) })); const k = l.map((x) => x.uid).sort().join(','); if (k === ult) return; ult = k; cb(l); };
        c.bar.collection('pedidos').onSnapshot((s) => entregar(s.docs), (e) => { window.__barPedidosErro = (e && (e.code || e.message)) || String(e); });
        const conferir = () => c.bar.collection('pedidos').get({ source: 'server' }).then((s) => { window.__barPedidosErro = ''; entregar(s.docs); }).catch((e) => { window.__barPedidosErro = (e && (e.code || e.message)) || String(e); });
        setInterval(() => { if (!document.hidden) conferir(); }, 15000);
        document.addEventListener('visibilitychange', () => { if (!document.hidden) conferir(); });
        window.addEventListener('online', conferir);
      }).catch(() => {});
    },
    async sair() { const c = await iniciarCore(); if (!c) return; await c.bar.collection('funcoes').doc(c.user.uid).delete(); },
  };

  /* ⏳ Tela de espera: quem ainda não foi liberado pelo dono não vê nada do bar. */
  function telaEspera(c) {
    if (document.getElementById('barEspera')) return;
    const d = document.createElement('div'); d.id = 'barEspera';
    d.style.cssText = 'position:fixed;inset:0;z-index:9990;background:radial-gradient(circle at 50% 30%,#4c1d95,#1a0633 75%);color:#fff;display:flex;align-items:center;justify-content:center;padding:24px;font:16px/1.45 system-ui,sans-serif;box-sizing:border-box;overflow:auto';
    const esc = (t) => String(t || '').replace(/[&<>"]/g, (x) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[x]));
    d.innerHTML = '<div style="max-width:380px;width:100%;text-align:center"><div style="font-size:54px">⏳</div><h2 style="margin:6px 0">Aguardando o dono liberar</h2>'
      + '<p style="opacity:.9">Olá, <b>' + esc(nome() || 'sem nome') + '</b>. Para entrar no bar <b>' + esc(codigo()) + '</b>, o dono precisa liberar no celular dele. Vai aparecer uma janela para ele confirmar. Quando ele liberar, abre sozinho.</p><p id="esperaStatus" style="font-weight:700;margin:8px 0"></p>'
      + '<details style="margin-top:18px;text-align:left;background:rgba(255,255,255,.08);border-radius:14px;padding:10px 12px"><summary style="cursor:pointer;font-weight:700">👑 Sou o dono</summary><p style="font-size:14px;opacity:.85;margin:6px 0">Digite o PIN do dono para liberar este celular.</p>'
      + '<input id="esperaPin" type="password" inputmode="numeric" maxlength="8" placeholder="PIN do dono" style="width:100%;box-sizing:border-box;padding:12px;border-radius:12px;border:0;font-size:17px;letter-spacing:.2em"><button id="esperaPinOk" style="width:100%;margin-top:8px;padding:12px;border:0;border-radius:12px;background:#facc15;color:#2e1065;font-weight:800;font-size:16px">Liberar como dono</button><p id="esperaMsg" style="margin:6px 0 0;font-size:14px"></p></details>'
      + '<details id="esperaAqui" style="margin-top:14px;text-align:left;background:rgba(250,204,21,.14);border:1px solid rgba(250,204,21,.5);border-radius:14px;padding:10px 12px"><summary style="cursor:pointer;font-weight:800">🔓 Dono: liberar este funcionário aqui</summary><p style="font-size:14px;opacity:.85;margin:6px 0">O dono escolhe a função e digita o PIN dele neste celular.</p>'
      + '<div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">' + [['estoque', '📦 Estoque'], ['portaria', '🚪 Portaria'], ['caixa', '🛒 Caixa'], ['gerente', '🧑‍💼 Gerente']].map(([k, t]) => '<button data-aqf="' + k + '" style="padding:10px 4px;border-radius:10px;border:2px solid rgba(255,255,255,.35);background:none;color:#fff;font-weight:700;font-size:14px">' + t + '</button>').join('') + '</div>'
      + '<input id="esperaAquiPin" type="password" inputmode="numeric" maxlength="8" placeholder="PIN do dono" style="width:100%;box-sizing:border-box;margin-top:8px;padding:12px;border-radius:12px;border:0;font-size:17px;letter-spacing:.2em"><button id="esperaAquiOk" style="width:100%;margin-top:8px;padding:12px;border:0;border-radius:12px;background:#22c55e;color:#fff;font-weight:800;font-size:16px">✅ Liberar</button><p id="esperaAquiMsg" style="margin:6px 0 0;font-size:14px"></p></details>'
      + '<button id="esperaConferir" style="margin-top:14px;width:100%;padding:12px;border:0;border-radius:12px;background:#facc15;color:#2e1065;font-weight:800;font-size:16px">🔄 Já fui liberado? Conferir</button><p id="esperaMsg2" style="margin:6px 0 0;font-size:14px"></p>'
      + '<button id="esperaTrocar" style="margin-top:14px;width:100%;padding:12px;border:1px solid rgba(255,255,255,.4);border-radius:12px;background:none;color:#fff;font-size:15px">Trocar de bar ou de nome</button></div>';
    document.body.appendChild(d);
    { const pag = location.pathname.split('/').pop(); let fq = pag === 'porta.html' ? 'portaria' : pag === 'contagem.html' ? 'estoque' : '';
      const marca = () => d.querySelectorAll('[data-aqf]').forEach((b) => { const on = b.dataset.aqf === fq; b.style.background = on ? '#facc15' : 'none'; b.style.color = on ? '#2e1065' : '#fff'; b.style.borderColor = on ? '#facc15' : 'rgba(255,255,255,.35)'; });
      marca(); d.querySelectorAll('[data-aqf]').forEach((b) => b.onclick = () => { fq = b.dataset.aqf; marca(); });
      d.querySelector('#esperaAquiOk').onclick = async () => { const m = d.querySelector('#esperaAquiMsg'); if (!fq) { m.textContent = 'Escolha a função primeiro.'; return; } m.textContent = 'Liberando…';
        try { await window.__barDono.liberarAqui(d.querySelector('#esperaAquiPin').value, fq); m.textContent = '✅ Liberado! Abrindo…'; setTimeout(() => window.__barRecarregarLimpo(), 700); } catch (e) { m.textContent = '❌ ' + (e.message || e); } }; }
    d.querySelector('#esperaConferir').onclick = () => { const m = d.querySelector('#esperaMsg2'); m.textContent = 'Conferindo…'; if (window.__barConferirAcesso) window.__barConferirAcesso(true); };
    d.querySelector('#esperaPinOk').onclick = async () => { const m = d.querySelector('#esperaMsg'); m.textContent = 'Conferindo…'; try { await window.__barDono.virar(d.querySelector('#esperaPin').value); m.textContent = '✅ Liberado! Abrindo…'; setTimeout(() => location.reload(), 900); } catch (e) { m.textContent = '❌ ' + (e.message || e); } };
    d.querySelector('#esperaTrocar').onclick = () => { localStorage.setItem('bar-codigo-anterior', codigo()); localStorage.removeItem('bar-codigo'); location.reload(); };
  }
  function telaNaoExiste() {
    if (document.getElementById('barEspera')) return;
    const d = document.createElement('div'); d.id = 'barEspera';
    d.style.cssText = 'position:fixed;inset:0;z-index:9990;background:radial-gradient(circle at 50% 30%,#4c1d95,#1a0633 75%);color:#fff;display:flex;align-items:center;justify-content:center;padding:24px;font:16px/1.45 system-ui,sans-serif;box-sizing:border-box';
    const esc = (t) => String(t || '').replace(/[&<>"]/g, (x) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[x]));
    d.innerHTML = '<div style="max-width:380px;width:100%;text-align:center"><div style="font-size:54px">🔎</div><h2 style="margin:6px 0">Esse bar não existe</h2><p style="opacity:.9">Não achei o bar <b>' + esc(codigo()) + '</b>. Confira o código com o dono. Bar novo só o dono do aplicativo cria.</p>'
      + '<button id="esperaTrocar" style="margin-top:14px;width:100%;padding:12px;border:0;border-radius:12px;background:#facc15;color:#2e1065;font-weight:800;font-size:16px">Digitar outro código</button></div>';
    document.body.appendChild(d);
    d.querySelector('#esperaTrocar').onclick = () => { localStorage.setItem('bar-codigo-anterior', codigo()); localStorage.removeItem('bar-codigo'); location.reload(); };
  }
  // Recarrega limpo: fecha o Firebase e apaga a cópia local (cache) antes. Sem isso, o celular que
  // perdeu o acesso pode ficar travado no cache depois de recarregar. Também tira do celular da
  // equipe os dados do bar que ficaram guardados.
  let recarregando = false;
  async function recarregarLimpo(c) {
    if (recarregando) return; recarregando = true;
    try { const fs = c.bar.firestore; await fs.terminate(); await fs.clearPersistence(); } catch (e) {}
    location.reload();
  }
  window.__barRecarregarLimpo = () => core ? core.then((c) => c ? recarregarLimpo(c) : location.reload()) : location.reload();
  // Portaria liberada pelo PIN do dono neste celular, quando as regras do Firebase ainda são as
  // antigas (sem "funcoes"). Vale até o fim da noite (14 horas); com as regras novas não é usada.
  function liberadoLocal() {
    try { const l = JSON.parse(localStorage.getItem('bar-libera-local:' + codigo()) || 'null'); if (l && l.f === 'portaria' && Date.now() - l.t < 14 * 3600e3) return l.f; } catch (e) {}
    return '';
  }
  function vigiarAcesso(c) {
    if (c.donoReal) return;
    const pronto = () => { if (!document.body) return setTimeout(pronto, 100); if (!c.funcao) telaEspera(c); };
    // manda o pedido (e manda de novo se não foi: internet ruim, app em segundo plano)
    const pag = location.pathname.split('/').pop();
    const quer = pag === 'porta.html' ? 'portaria' : pag === 'contagem.html' ? 'estoque' : '';
    const status = (t, cor) => { const el = document.getElementById('esperaStatus'); if (el) { el.textContent = t; el.style.color = cor || ''; } };
    const pedir = () => {
      status('📨 Mandando o pedido para o dono…');
      const tempo = new Promise((ok, no) => setTimeout(() => no(new Error('sem resposta do servidor (internet?)')), 15000));
      return Promise.race([c.bar.collection('pedidos').doc(c.user.uid).set({ nome: nome() || '', t: Date.now(), quer }), tempo])
        .then(() => { status('✅ Pedido enviado às ' + new Date().toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }) + '. Aguardando o dono liberar.', '#86efac'); return true; })
        .catch((e) => { const cod = (e && (e.code || e.message)) || String(e);
          if (/permission/.test(cod)) { const dt = document.getElementById('esperaAqui'); if (dt) dt.open = true; }
          status(/permission/.test(cod) ? '⚠️ O pedido não chega no celular do dono (regras do Firebase antigas). Dono: libere aqui embaixo com o seu PIN.' : '⚠️ Não consegui mandar o pedido: ' + cod + '. Tentando de novo…', '#fca5a5'); return false; });
    };
    if (!c.funcao) { pronto(); setTimeout(pedir, 50); }
    // confere direto no servidor (não depende da conexão ao vivo): liberou, mudou ou tirou → recarrega
    let conferindo = false;
    const conferir = async (manual) => {
      if (conferindo) return; conferindo = true;
      try {
        const s = await c.bar.collection('funcoes').doc(c.user.uid).get({ source: 'server' });
        const f = s.exists ? ((s.data() || {}).f || '') : '';
        if (f !== (c.funcao || '')) { recarregarLimpo(c); return; }
        if (!c.funcao) { const p = await c.bar.collection('pedidos').doc(c.user.uid).get({ source: 'server' }).catch(() => null); if (p && !p.exists) await pedir(); }
        if (manual) { const m = document.getElementById('esperaMsg2'); if (m) m.textContent = '⏳ Ainda não liberado. O dono libera na janela que aparece para ele (ou aqui com o PIN dele).'; }
      } catch (e) { if (manual) { const m = document.getElementById('esperaMsg2'); if (m) m.textContent = '⚠️ Sem internet agora. Tente de novo.'; } }
      finally { conferindo = false; }
    };
    window.__barConferirAcesso = conferir;
    setInterval(() => { if (!document.hidden) conferir(); }, c.funcao ? 60000 : 8000);
    document.addEventListener('visibilitychange', () => { if (!document.hidden) conferir(); });
    window.addEventListener('online', () => conferir());
    // liberou, mudou a função ou tirou (fechamento): recarrega
    let primeiro = true;
    c.bar.collection('funcoes').doc(c.user.uid).onSnapshot((s) => {
      if (primeiro) { primeiro = false; return; }
      if (s.metadata && (s.metadata.hasPendingWrites || s.metadata.fromCache)) return; // só o que veio do servidor
      const f = s.exists ? ((s.data() || {}).f || '') : '';
      if (f !== (c.funcao || '')) recarregarLimpo(c);
    }, () => {});
  }

  async function iniciarNuvem() {
    let c = null;
    let pai = null;
    try { pai = window.parent !== window && window.parent.__barIniciarCore; } catch (e) {}
    c = await (pai ? pai() : iniciarCore());
    if (!c) return null;
    const { bar, user, dono } = c;
    // O Firebase roda na tela principal; os dados criados nesta aba são copiados para lá
    // antes de gravar, senão o Firebase não os reconhece como objetos simples.
    const copiar = pai ? (v) => (v === undefined ? v : window.parent.structuredClone(v)) : (v) => v;
    const colNome = (ref) => ref.parent.id.slice(APP.length + 1);
    const hist = (ref, op, dados) => {
      let j = JSON.stringify(dados ?? null); if (j && j.length > 40000) j = JSON.stringify('(registro grande: foto)'); // fotos não vão para o histórico
      const e = { app: APP, col: colNome(ref), id: ref.id, op, dados: j, quem: quem(), uid: user.uid, t: Date.now() };
      bar.collection('historico').add(copiar(e)).catch(() => {});
    };
    const depois = (ref, op) => ref.get().then((s) => hist(ref, op, s.exists ? s.data() : null)).catch(() => {});
    const doc = (ref) => ({
      id: ref.id,
      get: () => ref.get(),
      set: (v, o) => ref.set(copiar(v), copiar(o)).then((r) => { if (o && o.merge) depois(ref, 'set'); else hist(ref, 'set', v); return r; }),
      update: (v) => ref.update(copiar(v)).then((r) => { depois(ref, 'update'); return r; }),
      delete: async () => { let antes = null; try { const s = await ref.get(); antes = s.exists ? s.data() : null; } catch (e) {} await ref.delete(); hist(ref, 'delete', antes); },
      onSnapshot: (...a) => ref.onSnapshot(...a),
    });
    const query = (q) => ({
      where: (...a) => query(q.where(...a)),
      orderBy: (...a) => query(q.orderBy(...a)),
      limit: (n) => query(q.limit(n)),
      get: () => q.get(),
      onSnapshot: (...a) => q.onSnapshot(...a),
    });
    const col = (n) => {
      const ref = bar.collection(APP + '_' + n);
      return Object.assign(query(ref), {
        doc: (id) => doc(id ? ref.doc(id) : ref.doc()),
        add: (v) => ref.add(copiar(v)).then((r) => { hist(r, 'add', v); return doc(r); }),
      });
    };
    const db = {
      collection: (n) => col(n),
      doc: (path) => { const [n, id] = path.split('/'); return col(n).doc(id); },
    };
    const usuario = {
      isOwner: async () => dono,
      id: async () => user.uid,
      canEdit: () => dono,
      can: () => true,
      profiles: async (ids) => {
        const out = {};
        await Promise.all(ids.map(async (i) => {
          try { const s = await bar.collection('pessoas').doc(i).get(); out[i] = { name: (s.exists && s.data().nome) || 'Alguém' }; }
          catch (e) { out[i] = { name: 'Alguém' }; }
        }));
        return out;
      },
    };
    return { db, usuario };
  }

  /* ---------------- Modo local (só neste aparelho) ---------------- */
  function bancoLocal() {
    const KEY = 'app-bar-db:' + location.pathname.split('/').pop();
    const load = () => { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } };
    let data = load();
    const listeners = new Set();
    const notify = () => listeners.forEach((l) => { try { l(); } catch (e) {} });
    const persist = () => { localStorage.setItem(KEY, JSON.stringify(data)); notify(); };
    window.addEventListener('storage', (e) => { if (e.key === KEY) { data = load(); notify(); } });
    const newId = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 10);
    const coll = (name) => (data[name] = data[name] || {});
    const clone = (o) => JSON.parse(JSON.stringify(o));
    const APPL = KEY.slice('app-bar-db:'.length).replace(/\.html?$/, '');
    const registrar = (c, id, op, dados) => histLocal({ app: APPL, col: c, id, op, dados: (() => { const j = JSON.stringify(dados ?? null); return j && j.length > 40000 ? JSON.stringify('(registro grande: foto)') : j; })(), quem: quem(), t: Date.now() });
    const docSnap = (c, id) => {
      const v = (data[c] || {})[id];
      return { id, exists: v !== undefined, data: () => (v === undefined ? undefined : clone(v)) };
    };
    const listen = (compute, cb) => {
      const fn = () => cb(compute());
      listeners.add(fn);
      setTimeout(fn, 0);
      return () => listeners.delete(fn);
    };
    const OPS = {
      '==': (a, b) => a === b, '!=': (a, b) => a !== b, '<': (a, b) => a < b,
      '<=': (a, b) => a <= b, '>': (a, b) => a > b, '>=': (a, b) => a >= b,
    };
    function docRef(c, id) {
      return {
        id,
        async get() { return docSnap(c, id); },
        async set(v, opt) { coll(c)[id] = opt && opt.merge ? { ...(coll(c)[id] || {}), ...clone(v) } : clone(v); persist(); registrar(c, id, 'set', coll(c)[id]); },
        async update(v) { coll(c)[id] = { ...(coll(c)[id] || {}), ...clone(v) }; persist(); registrar(c, id, 'update', coll(c)[id]); },
        async delete() { const antes = (data[c] || {})[id]; delete coll(c)[id]; persist(); registrar(c, id, 'delete', antes); },
        onSnapshot(a, b) { return listen(() => docSnap(c, id), typeof a === 'function' ? a : b); },
      };
    }
    function query(c, filters = [], lim = Infinity, order = null) {
      const run = () => {
        let docs = Object.keys(data[c] || {}).map((id) => docSnap(c, id))
          .filter((d) => filters.every(([f, op, v]) => (OPS[op] || OPS['=='])(d.data()[f], v)));
        if (order) {
          const [f, dir] = order;
          docs.sort((a, b) => (a.data()[f] > b.data()[f] ? 1 : a.data()[f] < b.data()[f] ? -1 : 0) * (dir === 'desc' ? -1 : 1));
        }
        docs = docs.slice(0, lim);
        return { docs, size: docs.length, empty: !docs.length, forEach: (f) => docs.forEach(f) };
      };
      return {
        where: (f, op, v) => query(c, [...filters, [f, op, v]], lim, order),
        orderBy: (f, dir) => query(c, filters, lim, [f, dir]),
        limit: (n) => query(c, filters, n, order),
        async get() { return run(); },
        onSnapshot(a, b) { return listen(run, typeof a === 'function' ? a : b); },
      };
    }
    return {
      collection(c) {
        return Object.assign(query(c), {
          doc: (id) => docRef(c, id || newId()),
          async add(v) { const id = newId(); coll(c)[id] = clone(v); persist(); registrar(c, id, 'add', coll(c)[id]); return docRef(c, id); },
        });
      },
      doc(path) { const [c, id] = path.split('/'); return docRef(c, id); },
    };
  }
  let local = null;
  const usuarioLocal = {
    isOwner: async () => true,
    id: async () => 'este-aparelho',
    canEdit: () => true,
    can: () => true,
    profiles: async (ids) => Object.fromEntries(ids.map((i) => [i, { name: 'Este aparelho' }])),
  };

  async function escolher() {
    try {
      const n = await iniciarNuvem();
      if (n) return n;
    } catch (e) {
      console.warn('Firebase indisponível, usando dados só deste aparelho:', e);
    }
    local = local || bancoLocal();
    return { db: local, usuario: usuarioLocal };
  }

  /* ---------------- Importar dados (aba Ajustes) ----------------
   * dados = { apps: { caixa: { cxdays: { id: {...} } }, portaria: {...}, estoque: {...} } }
   * Grava cada documento no banco que a aba usa: no Firebase (se estiver ligado)
   * ou no banco deste aparelho. Documentos com o mesmo id são substituídos. */
  window.__barImportar = async function (dados) {
    const apps = (dados && dados.apps) || {};
    let total = 0;
    const c = await iniciarCore().catch(() => null);
    if (c) {
      let lote = c.bar.firestore.batch();
      let n = 0;
      for (const [app, cols] of Object.entries(apps)) {
        for (const [col, docs] of Object.entries(cols)) {
          for (const [id, v] of Object.entries(docs)) {
            lote.set(c.bar.collection(app + '_' + col).doc(id), v);
            total++;
            if (++n === 400) { await lote.commit(); lote = c.bar.firestore.batch(); n = 0; }
          }
        }
      }
      if (n) await lote.commit();
      return { total, onde: 'nuvem' };
    }
    for (const [app, cols] of Object.entries(apps)) {
      const KEY = 'app-bar-db:' + app + '.html';
      let atual = {};
      try { atual = JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) {}
      for (const [col, docs] of Object.entries(cols)) {
        atual[col] = atual[col] || {};
        for (const [id, v] of Object.entries(docs)) { atual[col][id] = v; total++; }
      }
      localStorage.setItem(KEY, JSON.stringify(atual));
    }
    return { total, onde: 'aparelho' };
  };

  /* ---------------- Apagar registros (Ferramentas → editor avançado) ---------------- */
  window.__barApagar = async function (app, col, ids) {
    if (!ids || !ids.length) return 0;
    const c = await iniciarCore().catch(() => null);
    if (c) {
      for (const id of ids) await c.bar.collection(app + '_' + col).doc(id).delete();
      return ids.length;
    }
    const KEY = 'app-bar-db:' + app + '.html';
    let atual = {};
    try { atual = JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) {}
    ids.forEach((id) => { if (atual[col]) delete atual[col][id]; });
    localStorage.setItem(KEY, JSON.stringify(atual));
    return ids.length;
  };

  /* ---------------- Exportar tudo (aba Backup) ----------------
   * Junta Caixa, Portaria e Estoque no mesmo formato que __barImportar aceita.
   * O Caixa vem do próprio celular (é onde ele grava primeiro); Portaria e Estoque vêm
   * do Firebase, se estiver ligado, ou do banco deste aparelho. */
  const COLECOES = { portaria: ['entradas', 'log', 'config', 'saidas'], estoque: ['items', 'mov', 'meta', 'price', 'pg', 'cont'], cardapio: ['itens', 'vendas', 'config'] };
  // Totais da portaria de uma noite (para o fechamento do Caixa puxar sozinho): dinheiro, pix, cartão
  /* 📦 Fechamento do estoque do mês: os movimentos de antes do dia 1 do mês passado viram o
     saldo de cada item ("Em casa") e são apagados. O estoque mostra o mesmo número, mas não
     cresce para sempre. Só o dono/gerente, só na nuvem, e só quando passa de "minimo" registros. */
  window.__barEstoqueConsolidar = async function (minimo) {
    const c = await iniciarCore().catch(() => null); if (!c || !c.dono) return null;
    const d = new Date(); d.setDate(1); d.setHours(0, 0, 0, 0); d.setMonth(d.getMonth() - 1); const cut = d.getTime();
    const fs = c.bar.firestore;
    const ms = await c.bar.collection('estoque_mov').where('t', '<=', cut).get();
    if (ms.size < (minimo === undefined ? 300 : minimo)) return { n: 0, cut };
    const its = await c.bar.collection('estoque_items').get();
    const por = {}; ms.docs.forEach((x) => { const m = x.data(); (por[m.i] = por[m.i] || []).push(m); });
    let lote = fs.batch(), n = 0; const enviar = async () => { if (n) { await lote.commit(); lote = fs.batch(); n = 0; } };
    // 1) saldo de cada item até o corte (se a interrupção vier depois disto, os movimentos antigos já ficam ignorados)
    for (const it of its.docs) {
      const v = it.data() || {}, bt = Number(v.bt) || 0; if (bt >= cut) continue;
      const add = (por[it.id] || []).filter((m) => (Number(m.t) || 0) > bt).reduce((a, m) => a + (Number(m.d) || 0), 0);
      lote.update(it.ref, { base: Math.round(((Number(v.base) || 0) + add) * 1000) / 1000, bt: cut }); if (++n >= 400) await enviar();
    }
    await enviar();
    // 2) apaga os movimentos antigos
    for (const x of ms.docs) { lote.delete(x.ref); if (++n >= 400) await enviar(); }
    await enviar();
    c.bar.collection('historico').add({ app: 'estoque', col: 'mov', id: 'fechamento-' + d.toISOString().slice(0, 7), op: 'fechamento', dados: JSON.stringify({ movimentos: ms.size, ate: d.toISOString().slice(0, 10) }), quem: quem(), uid: c.user.uid, t: Date.now() }).catch(() => {});
    return { n: ms.size, cut };
  };

  window.__barPortariaNoite = async function (noite) {
    const c = await iniciarCore().catch(() => null);
    let ents = [];
    if (c) { const s = await c.bar.collection('portaria_entradas').where('noite', '==', noite).get(); ents = s.docs.map((d) => d.data()); }
    else { let local = {}; try { local = JSON.parse(localStorage.getItem('app-bar-db:portaria.html')) || {}; } catch (e) {} ents = Object.values(local.entradas || {}).filter((e) => e.noite === noite); }
    const t = { dinheiro: 0, pix: 0, cartao: 0 }; let cort = 0;
    ents.forEach((e) => { const v = Math.round((Number(e.valor) || 0) * 100); if (e.pg in t) t[e.pg] += v; else if (e.pg === 'cortesia') cort++; });
    return { n: ents.length, pd: t.dinheiro / 100, pp: t.pix / 100, pc: t.cartao / 100, cort, mp: ents.filter((e) => e.mp).length, mpIds: ents.filter((e) => e.mp).map((e) => String(e.mp)) };
  };
  // Totais das vendas do bar (aba Cardápio) de uma noite: dinheiro, pix e cartão (crédito + débito)
  window.__barVendasNoite = async function (noite) {
    const c = await iniciarCore().catch(() => null);
    let vs = [];
    if (c) { const s = await c.bar.collection('cardapio_vendas').where('noite', '==', noite).get(); vs = s.docs.map((d) => d.data()); }
    else { let local = {}; try { local = JSON.parse(localStorage.getItem('app-bar-db:cardapio.html')) || {}; } catch (e) {} vs = Object.values(local.vendas || {}).filter((v) => v.noite === noite); }
    const t = { dinheiro: 0, pix: 0, cartao: 0 };
    vs.forEach((v) => { const x = Math.round((Number(v.total) || 0) * 100); if (v.pg === 'dinheiro') t.dinheiro += x; else if (v.pg === 'pix') t.pix += x; else if (v.pg === 'credito' || v.pg === 'debito') t.cartao += x; });
    return { n: vs.length, bd: t.dinheiro / 100, bp: t.pix / 100, bc: t.cartao / 100, mp: vs.filter((v) => v.mp).length, mpIds: vs.filter((v) => v.mp).map((v) => String(v.mp)) };
  };
  /* Vendas aprovadas da noite na conta Mercado Pago (feitas pelo app ou direto na maquininha).
     Usa a chave (Access Token) guardada neste celular. Separa por maquininha pelo número de série
     (🍸 bar / 🚪 portaria, como marcado em Cardápio → Receber). Noite = 6h do dia até 6h do dia seguinte. */
  // folhas (caminho=valor) dos dados que podem dizer de qual maquininha veio a venda
  const folhasMP = (p) => {
    const o = {}, ir = (v, cam) => { if (v == null) return; if (typeof v === 'object') { if (Array.isArray(v)) return; Object.keys(v).forEach((k) => { if (!/qr|ticket|url|bank|payer|email|cpf|document|name/i.test(k)) ir(v[k], cam ? cam + '.' + k : k); }); } else if (String(v).length <= 60) o[cam] = String(v); };
    ir({ poi: p.point_of_interaction, pos_id: p.pos_id, store_id: p.store_id, md: p.metadata, coll: p.collector_id, ref: p.external_reference && /^(bar|porta)-/.test(p.external_reference) ? p.external_reference.split('-')[0] : null }, '');
    return o;
  };
  /* Vendas aprovadas da noite na conta Mercado Pago (pelo app ou direto na maquininha), separadas sozinhas:
     🚪 portaria = cobrada pela aba Portaria (referência porta-) ou que o Mercado Pago diz que veio da maquininha
     da portaria (número de série, ou o caixa/loja dela); 🍸 bar = todo o resto que passou nas maquininhas.
     Pix na chave e vendas online (que não são de maquininha) ficam de fora. */
  window.__barMPNoite = async function (noite) {
    const tk = localStorage.getItem('mp-token') || ''; if (!tk) return { semChave: true };
    let pap = {}; try { pap = JSON.parse(localStorage.getItem('mp-papeis') || '{}') || {}; } catch (e) {}
    const serial = (id) => String(id || '').split('__').pop().replace(/[^0-9A-Za-z]/g, '');
    const maq = { bar: [], portaria: [] }; Object.entries(pap).forEach(([id, v]) => { if (v && maq[v.papel]) maq[v.papel].push(serial(id)); });
    const off = (() => { const m = -new Date(noite + 'T12:00').getTimezoneOffset(); const a = Math.abs(m); return (m >= 0 ? '+' : '-') + String(Math.floor(a / 60)).padStart(2, '0') + ':' + String(a % 60).padStart(2, '0'); })();
    const d1 = new Date(noite + 'T12:00'); d1.setDate(d1.getDate() + 1); const amanha = d1.getFullYear() + '-' + String(d1.getMonth() + 1).padStart(2, '0') + '-' + String(d1.getDate()).padStart(2, '0');
    const ini = noite + 'T06:00:00.000' + off, fim = amanha + 'T05:59:59.999' + off;
    const pedir = async (url) => {
      const headers = { Authorization: 'Bearer ' + tk };
      let H = null; try { H = (window.Capacitor || (window.parent && window.parent.Capacitor)).Plugins.CapacitorHttp; } catch (e) {}
      if (H) { const r = await H.request({ url, method: 'GET', headers }); let d = r.data; if (typeof d === 'string') { try { d = JSON.parse(d); } catch (e) {} } if (r.status >= 400) throw new Error('Mercado Pago respondeu ' + r.status); return d; }
      const r = await fetch(url, { headers }); if (!r.ok) throw new Error('Mercado Pago respondeu ' + r.status); return r.json();
    };
    // caixa (pos) e loja de cada maquininha, para reconhecer as vendas feitas direto nela
    const pos = { bar: [], portaria: [] };
    try { const dv = await pedir('https://api.mercadopago.com/point/integration-api/devices?limit=50'); ((dv && dv.devices) || []).forEach((d) => { const pp = (pap[d.id] || {}).papel; if (pos[pp] && d.pos_id != null) pos[pp].push(String(d.pos_id)); }); } catch (e) {}
    ['bar', 'portaria'].forEach((k) => { const o = k === 'bar' ? 'portaria' : 'bar'; pos[k] = pos[k].filter((x) => !pos[o].includes(x)); }); // caixa igual nas duas não separa
    const todos = [];
    for (let offset = 0; offset < 1000; offset += 100) {
      const u = 'https://api.mercadopago.com/v1/payments/search?sort=date_created&criteria=asc&range=date_created&begin_date=' + encodeURIComponent(ini) + '&end_date=' + encodeURIComponent(fim) + '&status=approved&limit=100&offset=' + offset;
      const d = await pedir(u); const rs = (d && d.results) || []; todos.push(...rs); if (rs.length < 100) break;
    }
    const out = { bar: { lista: [] }, portaria: { lista: [] }, fora: 0, total: todos.length, semMaq: 0 };
    todos.forEach((p) => {
      const id = String(p.id), f = folhasMP(p), txt = Object.values(f).join('|').replace(/[^0-9A-Za-z|]/g, '');
      const ehPoint = /POINT/i.test(JSON.stringify(p.point_of_interaction || '')) || /^(bar|porta)-/.test(p.external_reference || '');
      let onde = /^porta-/.test(p.external_reference || '') ? 'portaria' : /^bar-/.test(p.external_reference || '') ? 'bar' : null;
      if (!onde) onde = maq.portaria.some((x) => x && txt.includes(x)) ? 'portaria' : maq.bar.some((x) => x && txt.includes(x)) ? 'bar' : null;
      if (!onde && p.pos_id != null) onde = pos.portaria.includes(String(p.pos_id)) ? 'portaria' : pos.bar.includes(String(p.pos_id)) ? 'bar' : null;
      if (!onde && ehPoint) { onde = 'bar'; out.semMaq++; } // passou numa maquininha e não dá para saber qual: é do bar
      if (!onde) onde = 'fora';
      if (onde === 'fora') { out.fora++; return; }
      const pix = p.payment_method_id === 'pix' || p.payment_type_id === 'bank_transfer' || p.payment_type_id === 'account_money';
      out[onde].lista.push({ id, v: Math.round((Number(p.transaction_amount) || 0) * 100) / 100, pix, hora: new Date(p.date_created || p.date_approved || Date.now()).toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }), tipo: pix ? 'Pix' : p.payment_type_id === 'debit_card' ? 'Débito' : 'Crédito', f });
    });
    out.temBar = maq.bar.length > 0; out.temPortaria = maq.portaria.length > 0;
    return out;
  };
  /* 📦 Baixa do estoque pela venda: soma no movimento da noite de cada item (um registro por item
     por noite, tipo 'v' = vendido). sinal -1 dá baixa; +1 devolve (venda apagada). */
  /* 👑 Pessoas do Clã (cadastradas na Portaria): o Cardápio usa para abrir comanda pelo nome. */
  window.__barClaOuvir = function (cb) {
    let fim = null, parou = false;
    iniciarCore().then((c) => { if (!c || parou) return cb([]); fim = c.bar.collection('portaria_config').doc('cla').onSnapshot((s) => cb((s.exists && Array.isArray(s.data().nomes)) ? s.data().nomes : []), () => cb([])); }).catch(() => cb([]));
    return () => { parou = true; if (fim) fim(); };
  };
  window.__barEstoqueBaixa = async function (noite, baixa, sinal) {
    const ents = Object.entries(baixa || {}).filter(([, q]) => q); if (!ents.length) return;
    const c = await iniciarCore().catch(() => null);
    if (c && window.firebase && window.firebase.firestore) {
      const inc = window.firebase.firestore.FieldValue.increment;
      await Promise.all(ents.map(([id, q]) => c.bar.collection('estoque_mov').doc('vd_' + noite + '_' + id).set({ d: inc(Math.round(sinal * q * 1000) / 1000), i: id, k: 'v', t: Date.now(), noite }, { merge: true })));
      return;
    }
    let local = {}; try { local = JSON.parse(localStorage.getItem('app-bar-db:estoque.html')) || {}; } catch (e) {}
    local.mov = local.mov || {};
    ents.forEach(([id, q]) => { const k = 'vd_' + noite + '_' + id, m = local.mov[k] || { d: 0, i: id, k: 'v', noite }; m.d = Math.round(((Number(m.d) || 0) + sinal * q) * 1000) / 1000; m.t = Date.now(); local.mov[k] = m; });
    localStorage.setItem('app-bar-db:estoque.html', JSON.stringify(local));
    try { const f = document.getElementById('f-estoque'); if (f && f.src) f.contentWindow.location.reload(); } catch (e) {}
  };
  window.__barExportar = async function () {
    const apps = {};
    const t = Date.now();
    let days = {}, meta = {};
    try { days = JSON.parse(localStorage.getItem('caixa-bar') || '{}'); } catch (e) {}
    try { meta = JSON.parse(localStorage.getItem('caixa-bar-meta') || '{}'); } catch (e) {}
    const cxdays = {}, cxmeta = {};
    Object.keys(days).forEach((k) => { const m = k.slice(0, 7); (cxdays[m] = cxdays[m] || {})[k] = days[k]; });
    Object.keys(cxdays).forEach((m) => { cxdays[m] = { j: JSON.stringify(cxdays[m]), t }; });
    Object.keys(meta).forEach((k) => { const j = JSON.stringify(meta[k]); if (j !== undefined) cxmeta[k] = { j, t }; });
    apps.caixa = { cxdays, cxmeta };
    const c = await iniciarCore().catch(() => null);
    for (const [app, cols] of Object.entries(COLECOES)) {
      apps[app] = {};
      if (c) {
        for (const col of cols) {
          const s = await c.bar.collection(app + '_' + col).get();
          apps[app][col] = {};
          s.docs.forEach((d) => { apps[app][col][d.id] = d.data(); });
        }
      } else {
        let local = {};
        try { local = JSON.parse(localStorage.getItem('app-bar-db:' + app + '.html')) || {}; } catch (e) {}
        cols.forEach((col) => { apps[app][col] = local[col] || {}; });
      }
    }
    return { tipo: 'bar-backup', versao: 1, criado: new Date().toISOString(), apps };
  };

  window.__barHistorico = async function (limite = 200) {
    const c = await iniciarCore().catch(() => null);
    if (c) {
      const s = await c.bar.collection('historico').orderBy('t', 'desc').limit(limite).get();
      return { onde: 'nuvem', dono: c.dono, itens: s.docs.map((d) => ({ hid: d.id, ...d.data() })) };
    }
    let h = [];
    try { h = JSON.parse(localStorage.getItem(HIST_KEY)) || []; } catch (e) {}
    return { onde: 'aparelho', dono: true, itens: h.slice(-limite).reverse().map((x, i) => ({ hid: 'l' + i, ...x })) };
  };

  window.claude = {
    async use(what) {
      const m = await escolher();
      if (what === 'db') return m.db;
      if (what === 'user') return m.usuario;
      return null;
    },
  };
})();
