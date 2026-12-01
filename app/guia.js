/* 🚀 Primeiros passos: guia para quem acabou de criar o bar.
   Mostra um botão "🚀 Primeiros passos 2/7" em cima do menu; tocando abre a lista do que falta,
   cada passo com um botão que leva para a aba certa. Os passos se marcam sozinhos quando o app
   vê que já foram feitos (ex.: o cardápio tem itens). Dá para pular os opcionais ou esconder o guia.
   Só aparece para o dono, fora do modo demonstração, e só em bar novo (bar que já tinha quase
   tudo pronto quando o guia chegou não vê nada). */
(function () {
  const $ = (s) => document.querySelector(s);
  const codigo = () => localStorage.getItem('bar-codigo') || '';
  const CH = () => 'bar-guia:' + (codigo() || 'local');
  const ler = () => { try { return JSON.parse(localStorage.getItem(CH()) || '{}'); } catch (e) { return {}; } };
  const gravar = (g) => localStorage.setItem(CH(), JSON.stringify(g));
  const fr = (id) => { try { const f = document.getElementById('f-' + id); return f && f.contentWindow; } catch (e) { return null; } };
  const jl = (k) => { try { return JSON.parse(localStorage.getItem(k) || 'null'); } catch (e) { return null; } };
  let estado = null, temFuncao = false, ultFun = 0, logado = false;

  const PASSOS = [
    { id: 'pin', ic: '👑', t: 'Criar o PIN do dono', d: 'Serve para liberar outro celular seu como dono (ou este, se trocar de aparelho).', aba: 'ajustes', nuvem: true,
      ok: () => !!(estado && estado.temPin) },
    { id: 'login', ic: '🔐', t: 'Criar o seu login', d: 'Em Ajustes, crie login com e-mail e senha: se trocar ou perder o celular, entra com ele e volta tudo.', aba: 'ajustes', opcional: true, nuvem: true,
      ok: () => logado },
    { id: 'portaria', ic: '🚪', t: 'Valores da entrada', d: 'Na Portaria, toque em ✏️ e coloque o preço de cada tipo de entrada.', aba: 'portaria',
      ok: () => { const W = fr('portaria'); const p = W && W.__precosPortaria; return !!(p && (p.turista || p.morador || p.lista || p.clan)); } },
    { id: 'cardapio', ic: '🍽️', t: 'Montar o cardápio', d: 'Tire uma foto do cardápio (o app lê os itens e preços) ou adicione um por um.', aba: 'cardapio',
      ok: () => { const W = fr('cardapio'); const i = W && W.__cardItens && W.__cardItens(); return !!(i && i.length); } },
    { id: 'estoque', ic: '📦', t: 'Cadastrar as bebidas do estoque', d: 'Coloque as garrafas que você tem e o mínimo de cada uma; o app avisa o que comprar.', aba: 'estoque',
      ok: () => { const W = fr('estoque'); const i = W && W.__estItens && W.__estItens(); return !!(i && i.length); } },
    { id: 'precos', ic: '💲', t: 'Preços de compra', d: 'Fotografe uma nota de compra: o app monta a tabela de preços e o custo de cada drink.', aba: 'precos',
      ok: () => { const m = jl('caixa-bar-meta'); return !!(m && m.tabPrecos && Object.keys(m.tabPrecos.produtos || {}).length); } },
    { id: 'maquina', ic: '💳', t: 'Ligar a maquininha', d: 'Cardápio → 💳 Receber → Mercado Pago. Assim as vendas no cartão vão sozinhas para a máquina.', aba: 'cardapio', opcional: true,
      ok: () => !!localStorage.getItem('mp-token') },
    { id: 'equipe', ic: '👥', t: 'Funções da equipe', d: 'Em Ajustes, crie um PIN para Caixa, Portaria, Estoque e Gerente. Cada pessoa só vê o que é dela.', aba: 'ajustes', opcional: true, nuvem: true,
      ok: () => temFuncao },
  ];
  const nuvem = () => !!window.FIREBASE_CONFIG && !!codigo();
  const passos = () => PASSOS.filter((p) => !p.nuvem || nuvem());
  const feito = (p, g) => { if ((g.feitos || {})[p.id]) return true; let ok = false; try { ok = p.ok(); } catch (e) {} if (ok) { g.feitos = g.feitos || {}; g.feitos[p.id] = 1; gravar(g); } return ok; };

  function css() {
    if ($('#guiaCss')) return;
    const s = document.createElement('style'); s.id = 'guiaCss';
    s.textContent = `#guiaBtn{all:unset;position:fixed;left:12px;bottom:calc(86px + env(safe-area-inset-bottom,0px));z-index:40;cursor:pointer;background:linear-gradient(120deg,#6d28d9,#a21caf);color:#fff;font:800 14px/1 system-ui,sans-serif;padding:11px 14px;border-radius:999px;box-shadow:0 8px 22px rgba(60,10,120,.45);display:flex;gap:8px;align-items:center}
#guiaBtn b{background:#facc15;color:#2e1065;border-radius:999px;padding:3px 7px;font-size:12px}
#guiaFundo{position:fixed;inset:0;z-index:60;background:rgba(18,5,31,.55);display:flex;align-items:flex-end;justify-content:center}
#guia{background:#fff;width:100%;max-width:520px;max-height:86vh;overflow:auto;border-radius:22px 22px 0 0;padding:18px 16px calc(18px + env(safe-area-inset-bottom,0px));font:15px/1.4 system-ui,sans-serif;color:#1f2030;box-sizing:border-box}
#guia h2{margin:0 0 4px;font-size:21px}#guia .sb{color:#667;margin:0 0 10px;font-size:14px}
#guia .bar{height:10px;background:#eee;border-radius:9px;overflow:hidden;margin:6px 0 12px}#guia .bar i{display:block;height:100%;background:linear-gradient(90deg,#7c3aed,#22c55e);border-radius:9px}
#guia .ps{display:flex;gap:10px;align-items:flex-start;border:1px solid #e6e3f0;border-radius:14px;padding:10px;margin-top:8px}
#guia .ps.ok{background:#f0fdf4;border-color:#bbf7d0}#guia .ps .ic{font-size:24px;line-height:1}#guia .ps .tx{flex:1}#guia .ps small{color:#667;display:block;margin-top:2px}
#guia .ps button{all:unset;cursor:pointer;background:#6d28d9;color:#fff;font-weight:700;padding:8px 12px;border-radius:10px;font-size:14px;white-space:nowrap}
#guia .ps .pl{background:none;color:#6d28d9;padding:4px 0;font-size:13px;display:block;margin-top:6px;text-align:center}
#guia .fim{display:flex;gap:8px;margin-top:14px}#guia .fim button{all:unset;cursor:pointer;flex:1;text-align:center;padding:12px;border-radius:12px;font-weight:700;background:#f1eefb;color:#4c1d95}`;
    document.head.appendChild(s);
  }

  function mostrarBtn() {
    const g = ler(); let b = $('#guiaBtn');
    if (!g.ativo || g.fechado) { if (b) b.remove(); return; }
    const L = passos(), n = L.filter((p) => feito(p, g) || (g.pulou || {})[p.id]).length;
    if (n >= L.length) { g.fechado = 1; gravar(g); if (b) b.remove(); fechar(); if (!g.parabens) { g.parabens = 1; gravar(g); aviso('🎉 Pronto! O bar está configurado.'); } return; }
    css();
    if (!b) { b = document.createElement('button'); b.id = 'guiaBtn'; b.onclick = abrirGuia; document.body.appendChild(b); }
    b.innerHTML = '🚀 Primeiros passos <b>' + n + '/' + L.length + '</b>';
    if ($('#guiaFundo')) desenhar();
  }
  function aviso(t) { const a = document.createElement('div'); a.textContent = t; a.style.cssText = 'position:fixed;left:50%;top:18px;transform:translateX(-50%);z-index:70;background:#15803d;color:#fff;font:700 15px system-ui,sans-serif;padding:12px 18px;border-radius:14px;box-shadow:0 8px 24px rgba(0,0,0,.25)'; document.body.appendChild(a); setTimeout(() => a.remove(), 3500); }
  function fechar() { const f = $('#guiaFundo'); if (f) f.remove(); }
  function abrirGuia() {
    css(); fechar();
    const f = document.createElement('div'); f.id = 'guiaFundo'; f.innerHTML = '<div id="guia"></div>';
    f.onclick = (e) => { if (e.target === f) fechar(); };
    document.body.appendChild(f); desenhar();
  }
  function desenhar() {
    const box = $('#guia'); if (!box) return; const g = ler(), L = passos();
    const st = L.map((p) => ({ p, ok: feito(p, g), pulou: !!(g.pulou || {})[p.id] }));
    const n = st.filter((x) => x.ok || x.pulou).length;
    box.innerHTML = '<h2>🚀 Primeiros passos</h2><p class="sb">Faça na ordem que quiser. Cada passo se marca sozinho quando fica pronto.</p>'
      + '<div class="bar"><i style="width:' + Math.round(n * 100 / L.length) + '%"></i></div>'
      + st.map(({ p, ok, pulou }) => '<div class="ps' + (ok ? ' ok' : '') + '"><span class="ic">' + (ok ? '✅' : pulou ? '⏭️' : p.ic) + '</span><span class="tx"><b>' + p.t + '</b>' + (p.opcional ? ' <small style="display:inline;color:#7c3aed">(opcional)</small>' : '') + '<small>' + (ok ? 'Feito.' : pulou ? 'Pulado. Dá para fazer depois.' : p.d) + '</small></span>'
        + (ok ? '' : '<span><button data-gir="' + p.id + '">Ir</button>' + (pulou ? '' : '<button class="pl" data-gpl="' + p.id + '">Pular</button>') + '</span>') + '</div>').join('')
      + '<div class="fim"><button id="gFechar">Fechar</button><button id="gEsconder">Esconder o guia</button></div>';
    box.querySelectorAll('[data-gir]').forEach((b) => b.onclick = () => { const p = PASSOS.find((x) => x.id === b.dataset.gir); fechar(); try { abrir(p.aba); } catch (e) {} });
    box.querySelectorAll('[data-gpl]').forEach((b) => b.onclick = () => { const g2 = ler(); g2.pulou = g2.pulou || {}; g2.pulou[b.dataset.gpl] = 1; gravar(g2); mostrarBtn(); desenhar(); });
    $('#gFechar').onclick = fechar;
    $('#gEsconder').onclick = () => { if (!$('#gEsconder').dataset.s) { $('#gEsconder').dataset.s = 1; $('#gEsconder').textContent = 'Esconder? Volta em Ajustes'; return; } const g2 = ler(); g2.fechado = 1; gravar(g2); fechar(); mostrarBtn(); };
  }
  async function atualizarEstado() {
    if (nuvem() && window.__barDono) { try { estado = await window.__barDono.estado(); } catch (e) {} }
    if (!logado && window.__barConta) { try { logado = !!(await window.__barConta.estado()).logado; } catch (e) {} }
    if (!temFuncao && estado && estado.donoReal && window.__barFuncoes && Date.now() - ultFun > 60000) { ultFun = Date.now(); try { const v = await window.__barFuncoes.ver(); temFuncao = !!(v && Object.values(v.tem).some(Boolean)); } catch (e) {} }
  }
  // reabrir pelo Ajustes
  window.__barGuiaAbrir = () => { const g = ler(); g.ativo = 1; g.fechado = 0; gravar(g); mostrarBtn(); abrirGuia(); };

  async function comecar() {
    if (localStorage.getItem('bar-demo') || !codigo() && nuvem()) return;
    if (!$('#nav') || $('#nav').hidden) return; // ainda na tela de entrar
    if (window.__barFuncao && window.__barFuncao !== 'dono') return; // só o dono
    await atualizarEstado();
    if (estado && estado.nuvem && !estado.donoReal) return;
    const g = ler();
    if (g.ativo === undefined) {
      // primeira vez: espera as abas carregarem e vê se o bar é novo
      await new Promise((ok) => setTimeout(ok, 6000));
      const L = passos(), n = L.filter((p) => { try { return p.ok(); } catch (e) { return false; } }).length;
      const dias = Object.keys(jl('caixa-bar') || {}).length;
      g.ativo = n <= 2 && dias < 3 ? 1 : 0; gravar(g);
      if (g.ativo) setTimeout(abrirGuia, 400);
    }
    mostrarBtn();
    setInterval(() => { if (ler().ativo && !ler().fechado) { atualizarEstado().then(mostrarBtn); } }, 5000);
  }
  window.addEventListener('load', () => setTimeout(comecar, 2500));
})();
