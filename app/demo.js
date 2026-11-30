/* 🎭 Modo demonstração do Bar Conect
 *
 * Para mostrar o app sem mostrar o bar de verdade:
 * - Entrar: guarda TUDO o que este celular tem (caixa, chave do Mercado Pago, código do bar,
 *   cardápio, estoque…) no IndexedDB, limpa e abre um bar de exemplo só neste celular, sem nuvem.
 * - Sair: apaga o bar de exemplo e põe de volta exatamente o que estava guardado.
 * Durante a demonstração o app não liga na nuvem (claude-local.js desliga o Firebase quando
 * existe "bar-demo"), então nada do bar de exemplo vai para a nuvem do bar de verdade e vice-versa.
 */
(function () {
  const BANCO = 'bar-demo', LOJA = 'guarda';
  const abrir = () => new Promise((ok, er) => { const r = indexedDB.open(BANCO, 1); r.onupgradeneeded = () => r.result.createObjectStore(LOJA); r.onsuccess = () => ok(r.result); r.onerror = () => er(r.error); });
  const op = async (modo, fn) => { const db = await abrir(); return new Promise((ok, er) => { const t = db.transaction(LOJA, modo); const s = t.objectStore(LOJA); let v; const r = fn(s); if (r) r.onsuccess = () => { v = r.result; }; t.oncomplete = () => ok(v); t.onerror = () => er(t.error); }); };
  const guardar = (v) => op('readwrite', (s) => s.put(v, 'real'));
  const ler = () => op('readonly', (s) => s.get('real'));
  const apagar = () => op('readwrite', (s) => s.delete('real'));
  const emDemo = () => !!localStorage.getItem('bar-demo');
  window.__barEmDemo = emDemo;

  /* ---------- bar de exemplo ---------- */
  const dia = (d) => { const x = new Date(Date.now() - 6 * 3600e3); x.setDate(x.getDate() - d); return x.toLocaleDateString('sv-SE'); };
  const tsDe = (noite, h, m) => { const t = new Date(noite + 'T00:00'); if (h < 6) t.setDate(t.getDate() + 1); t.setHours(h, m || 0, 0, 0); return Math.min(t.getTime(), Date.now() - 60000); };
  let semente = 7; const sorte = () => { semente = (semente * 9301 + 49297) % 233280; return semente / 233280; };
  const escolhe = (a) => a[Math.floor(sorte() * a.length)];
  function preencher() {
    const S = (k, v) => localStorage.setItem(k, JSON.stringify(v));
    localStorage.setItem('bar-codigo', 'demonstracao-bar-conect');
    localStorage.setItem('bar-nome', 'Demonstração');
    S('bar-intro', { on: 0 });
    // 🍽️ Cardápio
    const itens = {}; let o = 0;
    const add = (n, p, c, d) => { const id = 'i' + (++o); itens[id] = { n, p, c, d, o, on: true, t: Date.now() }; return id; };
    const A = [add('Sol do Sertão', 38, 'Drinks Autorais', 'cachaça, maracujá, mel e limão'), add('Brisa de Hibisco', 36, 'Drinks Autorais', 'gin, xarope de hibisco e tônica'), add('Noite Roxa', 40, 'Drinks Autorais', 'vodka, amora, limão e espuma de gengibre')];
    const C = [add('Negroni', 36, 'Clássicos', 'gin, Campari e vermute'), add('Caipirinha', 28, 'Clássicos', 'cachaça, limão e açúcar'), add('Old Fashioned', 40, 'Clássicos', 'bourbon, açúcar e angostura'), add('Gin Tônica', 32, 'Clássicos', 'gin, tônica e limão siciliano'), add('Mojito', 30, 'Clássicos', 'rum, hortelã, limão e soda')];
    const B = [add('Heineken long neck', 14, 'Cervejas'), add('Corona', 15, 'Cervejas'), add('Original 600 ml', 18, 'Cervejas')];
    const D = [add('Dose de whisky', 25, 'Doses'), add('Dose de cachaça', 12, 'Doses')];
    const N = [add('Água', 6, 'Sem álcool'), add('Refrigerante', 7, 'Sem álcool'), add('Suco natural', 10, 'Sem álcool')];
    const todos = [...A, ...C, ...B, ...D, ...N];
    const vendas = {}; let nv = 0;
    for (let d = 6; d >= 0; d--) {
      const noite = dia(d), qtd = d === 0 ? 18 : 22 + Math.floor(sorte() * 18);
      for (let k = 0; k < qtd; k++) {
        const linhas = []; const n = 1 + Math.floor(sorte() * 3);
        for (let j = 0; j < n; j++) { const id = escolhe(sorte() < 0.45 ? [...A, ...C] : todos); const it = itens[id]; const q = 1 + (sorte() < 0.2 ? 1 : 0); const ja = linhas.find((x) => x.i === id); if (ja) ja.q += q; else linhas.push({ i: id, n: it.n, p: it.p, q }); }
        const total = linhas.reduce((s, x) => s + x.p * x.q, 0), pg = escolhe(['pix', 'pix', 'credito', 'debito', 'credito', 'dinheiro']);
        const h = 20 + Math.floor(sorte() * 8) % 24, hh = h >= 24 ? h - 24 : h;
        const v = { itens: linhas, total, pg, noite, t: tsDe(noite, hh, Math.floor(sorte() * 60)), quem: escolhe(['Ana', 'Bruno', 'Carla']) };
        if (pg === 'credito' || pg === 'debito') v.via = sorte() < 0.75 ? 'mp' : 'sant'; else if (pg === 'pix') v.via = 'cmp';
        if (pg === 'dinheiro') { v.recebido = Math.ceil(total / 10) * 10; v.troco = v.recebido - total; }
        vendas['v' + (++nv)] = v;
      }
    }
    S('app-bar-db:cardapio.html', { itens, vendas, config: { pagamento: { maquinas: [{ id: 'mp', n: 'Mercado Pago (Point)' }, { id: 'sant', n: 'Santander (Getnet)' }], contas: [{ id: 'cmp', n: 'Mercado Pago', tipo: 'Conta digital', chave: 'exemplo@barconect.com', nome: 'BAR EXEMPLO', cidade: 'SAO PAULO' }, { id: 'csant', n: 'Santander', tipo: 'Banco físico', chave: '', nome: '', cidade: '' }], nome: 'Bar Exemplo', sub: 'Coquetelaria · Música ao vivo' } } });
    // 🚪 Portaria (noite de hoje ao vivo + noites anteriores)
    const entradas = {}, saidas = {}; let ne = 0, ns = 0;
    const nomes = ['Mariana Alves', 'João Pedro', 'Luiza Costa', 'Rafael Lima', 'Bianca Rocha', 'Thiago Melo', 'Camila Souza', 'Pedro Henrique'];
    for (let d = 6; d >= 0; d--) {
      const noite = dia(d), qtd = d === 0 ? 46 : 60 + Math.floor(sorte() * 50);
      for (let k = 0; k < qtd; k++) {
        const cat = escolhe(['turista', 'turista', 'turista', 'morador', 'morador', 'lista', 'clan']);
        const valor = { turista: 30, morador: 20, lista: 15, clan: 0 }[cat];
        const pg = valor ? escolhe(['dinheiro', 'pix', 'pix', 'cartao', 'cartao']) : 'cortesia';
        const e = { cat, pg, valor, noite, ts: tsDe(noite, (21 + Math.floor(k / qtd * 6)) % 24, Math.floor(sorte() * 60)), quem: escolhe(['Joana', 'Marcos']) };
        if (cat === 'lista') e.nome = escolhe(nomes);
        entradas['e' + (++ne)] = e;
      }
      const sai = Math.floor(qtd * (d === 0 ? 0.25 : 0.9));
      for (let k = 0; k < sai; k++) saidas['s' + (++ns)] = { noite, ts: tsDe(noite, (23 + Math.floor(k / sai * 5)) % 24, Math.floor(sorte() * 60)), quem: 'Marcos' };
    }
    S('app-bar-db:portaria.html', { config: { precos: { turista: 30, morador: 20, clan: 0, lista: 15 } }, entradas, saidas });
    // 📦 Estoque
    const ei = {}, mov = {}, price = {}; let nm = 0;
    [['Gin Tanqueray 750 ml', 'Destilados', 4, 3, 89.9], ['Vodka Absolut 1 L', 'Destilados', 3, 2, 79.9], ['Cachaça Salinas 600 ml', 'Destilados', 6, 3, 32], ['Whisky Red Label 1 L', 'Destilados', 2, 2, 119.9], ['Rum Bacardi 980 ml', 'Destilados', 1, 2, 54.9],
      ['Campari 998 ml', 'Licores e aperitivos', 2, 2, 42], ['Vermute Martini Rosso', 'Licores e aperitivos', 3, 1, 39.9], ['Heineken long neck', 'Cervejas', 48, 72, 5.2], ['Corona long neck', 'Cervejas', 30, 48, 5.9], ['Original 600 ml', 'Cervejas', 24, 24, 8.5],
      ['Água mineral', 'Refrigerantes e mixers', 30, 24, 1.8], ['Água tônica', 'Refrigerantes e mixers', 18, 24, 3.2], ['Refrigerante lata', 'Refrigerantes e mixers', 40, 36, 2.9], ['Limão taiti (kg)', 'Frutas e ervas', 3, 4, 6.99], ['Maracujá (kg)', 'Frutas e ervas', 2, 2, 12.9], ['Hortelã (maço)', 'Frutas e ervas', 4, 3, 3.5]]
      .forEach(([n, g, base, min, pu], k) => { const id = 'it' + k; ei[id] = { n, g, base, min, bt: 0 }; price[id] = { pu: String(pu).replace('.', ',') }; if (sorte() < 0.5) mov['m' + (++nm)] = { d: -Math.ceil(base * 0.3), i: id, k: 's', t: Date.now() - 86400e3 }; });
    S('app-bar-db:estoque.html', { items: ei, mov, price });
    // 🍸 Caixa: fechamentos dos últimos dias, equipe e ficha técnica de exemplo
    const days = {}; let ficou = 150;
    for (let d = 7; d >= 1; d--) {
      const k = dia(d), r = (a, b) => String(Math.round((a + sorte() * (b - a)) * 100) / 100).replace('.', ',');
      const cont = 120 + Math.floor(sorte() * 80);
      days[k] = { fundo: String(ficou), fundoAuto: true, bd: r(250, 600), bc: r(900, 2200), bp: r(700, 1800), pd: r(200, 500), pc: r(600, 1400), pp: r(500, 1200), dj: d % 2 ? '200' : '', ex: '120', cont: String(cont), pAuto: false, bAuto: false };
      ficou = cont;
    }
    S('caixa-bar', days);
    S('caixa-bar-meta', {
      nomes: ['Ana', 'Bruno', 'Carla', 'Diego', 'Elisa'], doseMl: 50,
      fichas: [
        { n: 'Sol do Sertão', i: ['50 ml cachaça', '30 ml suco de maracujá', '15 ml mel', '20 ml suco de limão'], p: '38' },
        { n: 'Brisa de Hibisco', i: ['50 ml gin', '20 ml xarope de hibisco', '100 ml tônica'], p: '36' },
        { n: 'Noite Roxa', i: ['50 ml vodka', '30 ml xarope de amora', '20 ml suco de limão', 'espuma de gengibre'], p: '40' },
        { n: 'Negroni', i: ['30 ml gin', '30 ml campari', '30 ml vermute'], p: '36' },
        { n: 'Caipirinha', i: ['50 ml cachaça', '25 ml limão taiti', '2 colheres de açúcar'], p: '28' },
        { n: 'Old Fashioned', i: ['60 ml whisky', '1 colher de açúcar', '3 gotas angostura bitter'], p: '40' },
      ],
      custo: { gin: { p: '89,90', v: '750' }, campari: { p: '42,00', v: '998' }, cachaça: { p: '32,00', v: '600' }, vodka: { p: '79,90', v: '1000' }, whisky: { p: '119,90', v: '1000' }, 'limão taiti': { p: '6,99', v: '400' }, 'angostura bitter': { p: '89,90', v: '200', g: '1', m: 'gota', q: '3' } },
      tabPrecos: { produtos: {
        'gin tanqueray 750 ml': { nome: 'Gin Tanqueray 750 ml', un: 'GF', preco: 89.9, conteudo: 750, tipo: 'ml', ficha: 'gin', estoque: 'it0', rende: 1, data: dia(3), nf: 'Distribuidora Exemplo' },
        'vodka absolut 1 l': { nome: 'Vodka Absolut 1 L', un: 'GF', preco: 79.9, conteudo: 1000, tipo: 'ml', ficha: 'vodka', estoque: 'it1', rende: 1, data: dia(3), nf: 'Distribuidora Exemplo' },
        'campari 998 ml': { nome: 'Campari 998 ml', un: 'GF', preco: 42, conteudo: 998, tipo: 'ml', ficha: 'campari', estoque: 'it5', rende: 1, data: dia(3), nf: 'Distribuidora Exemplo' },
        'heineken long neck': { nome: 'Heineken long neck', un: 'PCT', preco: 124.8, conteudo: 7920, tipo: 'ml', pack: 24, mlUn: 330, ficha: '', estoque: 'it7', rende: 1, data: dia(2), nf: 'Atacado Exemplo' },
        'limao taiti': { nome: 'Limão taiti', un: 'KG', preco: 6.99, conteudo: 1000, tipo: 'g', ficha: 'limão taiti', estoque: 'it13', rende: 1, usoKg: 'ml', mlkg: 400, data: dia(1), nf: 'Hortifruti Exemplo' },
      }, alias: {} },
    });
  }

  /* ---------- entrar e sair ---------- */
  window.__barEntrarDemo = async function () {
    if (emDemo()) return;
    const real = {}; for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); real[k] = localStorage.getItem(k); }
    await guardar({ t: Date.now(), dados: real });
    const conf = await ler(); // confere que guardou tudo antes de limpar
    if (!conf || !conf.dados || Object.keys(conf.dados).length !== Object.keys(real).length) throw new Error('não consegui guardar os dados deste celular');
    localStorage.clear();
    localStorage.setItem('bar-demo', String(Date.now()));
    preencher();
    location.reload();
  };
  window.__barSairDemo = async function () {
    const g = await ler();
    if (!g || !g.dados) { if (!confirm('Não achei os dados guardados deste celular. Sair da demonstração mesmo assim (o app abre vazio)?')) return; }
    localStorage.clear();
    if (g && g.dados) Object.entries(g.dados).forEach(([k, v]) => { try { localStorage.setItem(k, v); } catch (e) {} });
    try { await apagar(); } catch (e) {}
    location.reload();
  };

  /* ---------- faixa "DEMONSTRAÇÃO" e botões ---------- */
  function faixa() {
    if (!emDemo()) return;
    const f = document.createElement('div');
    f.id = 'demoFaixa';
    f.innerHTML = '🎭 <b>DEMONSTRAÇÃO</b> · dados de exemplo <button id="demoSair">Sair da demonstração</button>';
    f.style.cssText = 'position:fixed;left:0;right:0;top:0;z-index:9997;background:linear-gradient(90deg,#f59e0b,#d97706);color:#1c1917;font:600 13px system-ui,sans-serif;padding:calc(6px + env(safe-area-inset-top,0px)) 10px 6px;display:flex;gap:8px;align-items:center;justify-content:center;box-shadow:0 2px 10px rgba(0,0,0,.25)';
    document.body.appendChild(f);
    document.body.style.paddingTop = (f.offsetHeight || 34) + 'px';
    const b = f.querySelector('#demoSair');
    b.style.cssText = 'margin:0 0 0 6px;width:auto;padding:5px 10px;border:0;border-radius:99px;background:#1c1917;color:#fff;font-weight:700;font-size:12.5px';
    b.onclick = () => { if (b.dataset.s) { b.textContent = 'Voltando…'; window.__barSairDemo(); return; } b.dataset.s = 1; b.textContent = 'Toque de novo para sair'; setTimeout(() => { b.dataset.s = ''; b.textContent = 'Sair da demonstração'; }, 3000); };
  }
  function botoes() {
    const caixaDemo = (id, txt) => { const b = document.createElement('button'); b.type = 'button'; b.id = id; b.className = 'sec'; b.textContent = txt; return b; };
    const entrar = async (b) => {
      if (!b.dataset.s) { b.dataset.s = 1; b.textContent = 'Toque de novo para abrir a demonstração'; setTimeout(() => { b.dataset.s = ''; b.textContent = '🎭 Modo demonstração'; }, 4000); return; }
      b.textContent = 'Guardando os seus dados…'; b.disabled = true;
      try { await window.__barEntrarDemo(); } catch (e) { b.disabled = false; b.textContent = '🎭 Modo demonstração'; alert('Não consegui abrir a demonstração: ' + (e.message || e) + '. Nada foi mudado.'); }
    };
    // Ajustes
    const aj = document.getElementById('f-ajustes');
    if (aj && !emDemo()) {
      const box = document.createElement('div'); box.className = 'info'; box.style.marginTop = '12px';
      box.innerHTML = '<b>🎭 Mostrar o app para alguém</b><p style="margin:6px 0">Abre um <b>bar de exemplo</b> (cardápio, vendas, portaria, estoque e caixa de mentira). Os seus dados ficam guardados e voltam do jeito que estavam quando você tocar em <b>Sair da demonstração</b>. Nada vai para a nuvem do seu bar.</p>';
      const b = caixaDemo('demoEntrar', '🎭 Modo demonstração'); b.style.marginTop = '4px'; b.onclick = () => entrar(b);
      box.appendChild(b); const tro = document.getElementById('trocar'); if (tro) tro.parentNode.insertBefore(box, tro); else aj.appendChild(box);
    }
    if (aj && emDemo()) { const tro = document.getElementById('trocar'); if (tro) tro.hidden = true; const dono = document.getElementById('donoBox'); if (dono) dono.remove(); }
    // tela de entrada (antes de ter código de bar)
    const form = document.getElementById('entrar');
    if (form && !emDemo()) { const b = caixaDemo('demoEntrar2', '🎭 Ver demonstração'); b.style.marginTop = '10px'; b.onclick = () => entrar(b); form.appendChild(b); }
  }
  const iniciar = () => { faixa(); botoes(); };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar); else iniciar();
})();
