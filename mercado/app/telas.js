/* MERCADO CONNECT · telas */
(function () {
  const $ = (s, el) => (el || document).querySelector(s);
  const $$ = (s, el) => Array.from((el || document).querySelectorAll(s));
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const R = MC.reais, QT = MC.qtdTexto, Q = MC.Q;
  const num = (v) => { let t = String(v == null ? '' : v).trim(); if (t.includes(',')) t = t.replace(/\./g, '').replace(',', '.'); return Number(t) || 0; };
  const qtdDigitada = (v) => Q(num(v));
  const centavos = (v) => Math.round(num(v) * 100);
  const paraCampo = (m) => (m / 1000).toString().replace('.', ',');
  const dinheiroCampo = (c) => (c / 100).toFixed(2).replace('.', ',');
  const dataBR = (iso) => (iso ? iso.slice(0, 10).split('-').reverse().join('/') : '');
  const horaBR = (iso) => (iso ? new Date(iso).toLocaleString('pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '');

  const conteudo = $('#conteudo');
  const estado = { aba: 'painel', sub: null, carrinho: [], vendaId: MC.uuid(), filtroDep: '', termo: '', rec: null, cont: null, ia: null, periodo: 'mes' };
  let deps = {};
  let acoes = {};

  // ---------- avisos, modais e ações ----------
  function aviso(msg, tipo) {
    const d = document.createElement('div');
    d.className = 'aviso ' + (tipo || '');
    d.textContent = msg;
    const caixa = $('#avisos');
    while (caixa.children.length >= 2) caixa.firstChild.remove();
    caixa.appendChild(d);
    setTimeout(() => d.remove(), tipo === 'erro' ? 5000 : 2800);
  }
  async function tentar(fn) {
    try { return await fn(); } catch (e) { console.error(e); aviso(e && e.message ? e.message : String(e), 'erro'); return undefined; }
  }
  function modal(html, aoFechar) {
    const f = document.createElement('div');
    f.className = 'fundo-modal';
    f.innerHTML = `<div class="modal">${html}</div>`;
    f.addEventListener('click', (e) => { if (e.target === f) { f.remove(); if (aoFechar) aoFechar(); } });
    document.body.appendChild(f);
    const primeiro = $('input,select', f);
    if (primeiro) setTimeout(() => primeiro.focus(), 60);
    return f;
  }
  function confirmar(msg, ok, perigo) {
    return new Promise((res) => {
      const m = modal(`<p class="resposta">${esc(msg)}</p><div class="linha-btns"><button class="btn" data-n>Voltar</button><button class="btn ${perigo ? 'perigo' : 'prim'}" data-s>${esc(ok || 'Confirmar')}</button></div>`, () => res(false));
      $('[data-n]', m).onclick = () => { m.remove(); res(false); };
      $('[data-s]', m).onclick = () => { m.remove(); res(true); };
    });
  }
  /* formulário rápido: campos [{nome, rotulo, tipo, valor, opcoes:[[v,t]], ajuda}] */
  function perguntar(titulo, campos, ok) {
    return new Promise((res) => {
      const html = campos.map((c) => {
        const id = 'f_' + c.nome;
        if (c.tipo === 'select') return `<label for="${id}">${esc(c.rotulo)}</label><select id="${id}" name="${c.nome}">${c.opcoes.map(([v, t]) => `<option value="${esc(v)}" ${String(v) === String(c.valor) ? 'selected' : ''}>${esc(t)}</option>`).join('')}</select>`;
        if (c.tipo === 'textarea') return `<label for="${id}">${esc(c.rotulo)}</label><textarea id="${id}" name="${c.nome}" rows="3">${esc(c.valor || '')}</textarea>`;
        const tipo = c.tipo === 'numero' ? 'text" inputmode="decimal' : c.tipo === 'pin' ? 'password" inputmode="numeric' : c.tipo || 'text';
        return `<label for="${id}">${esc(c.rotulo)}</label><input id="${id}" name="${c.nome}" type="${tipo}" value="${esc(c.valor == null ? '' : c.valor)}" autocomplete="off">${c.ajuda ? `<div class="sub">${esc(c.ajuda)}</div>` : ''}`;
      }).join('');
      const m = modal(`<h2>${esc(titulo)}</h2><form>${html}<div class="linha-btns"><button type="button" class="btn" data-n>Voltar</button><button class="btn prim">${esc(ok || 'Confirmar')}</button></div></form>`, () => res(null));
      $('[data-n]', m).onclick = () => { m.remove(); res(null); };
      $('form', m).onsubmit = (e) => {
        e.preventDefault();
        const r = {};
        campos.forEach((c) => { r[c.nome] = $(`[name="${c.nome}"]`, m).value; });
        m.remove(); res(r);
      };
    });
  }
  conteudo.addEventListener('click', (e) => {
    const b = e.target.closest('[data-acao]');
    if (!b || !acoes[b.dataset.acao]) return;
    e.preventDefault();
    tentar(() => acoes[b.dataset.acao](b.dataset, b));
  });
  function tela(html, novasAcoes) { acoes = novasAcoes || {}; conteudo.innerHTML = html; window.scrollTo(0, 0); }
  const voltar = (para) => `<button class="voltar" data-acao="voltar" data-para="${para || 'mais'}">‹ Voltar</button>`;

  // ---------- câmera e leitor ----------
  function tirarFoto(max) {
    return new Promise((res) => {
      const inp = document.createElement('input');
      inp.type = 'file'; inp.accept = 'image/*'; inp.capture = 'environment';
      inp.onchange = () => {
        const arq = inp.files && inp.files[0];
        if (!arq) return res(null);
        const img = new Image();
        img.onload = () => {
          const lim = max || 1280;
          const esc2 = Math.min(1, lim / Math.max(img.width, img.height));
          const c = document.createElement('canvas');
          c.width = Math.round(img.width * esc2); c.height = Math.round(img.height * esc2);
          c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
          URL.revokeObjectURL(img.src);
          res(c.toDataURL('image/jpeg', 0.75));
        };
        img.onerror = () => res(null);
        img.src = URL.createObjectURL(arq);
      };
      inp.click();
    });
  }
  async function lerCodigo() {
    const BS = window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.BarcodeScanner;
    if (BS && window.Capacitor.isNativePlatform && window.Capacitor.isNativePlatform()) {
      try {
        if (BS.isGoogleBarcodeScannerModuleAvailable) {
          const d = await BS.isGoogleBarcodeScannerModuleAvailable();
          if (d && d.available === false) {
            await BS.installGoogleBarcodeScannerModule();
            aviso('Instalando o leitor de código do Google. Tente de novo em alguns segundos.');
            return null;
          }
        }
        const r = await BS.scan();
        const c = r && r.barcodes && r.barcodes[0];
        return c ? c.rawValue || c.displayValue : null;
      } catch (e) {
        if (!/cancel/i.test(e.message || '')) aviso('Leitor: ' + (e.message || e), 'erro');
        return null;
      }
    }
    const r = await perguntar('Código de barras', [{ nome: 'c', rotulo: 'Digite ou use um leitor USB/Bluetooth', tipo: 'text' }], 'OK');
    return r && r.c.trim() ? r.c.trim() : null;
  }

  // ---------- pequenos componentes ----------
  const corDep = (id) => (deps[id] ? deps[id].cor : '#999');
  const nomeDep = (id) => (deps[id] ? deps[id].nome : '—');
  function fotoProd(p) {
    return p.fotoUrl ? `<img class="foto-prod" src="${esc(p.fotoUrl)}" alt="">` : `<div class="foto-prod">${p.porPeso ? '⚖️' : '📦'}</div>`;
  }
  function seloEstoque(p) {
    if (p.saldo.total < 0) return '<span class="selo ruim">divergência</span>';
    if (p.saldo.total === 0) return '<span class="selo ruim">esgotado</span>';
    if (p.minimo && p.saldo.total < p.minimo) return '<span class="selo alerta">baixo</span>';
    if (p.saldo.gondola <= 0 && p.saldo.deposito > 0) return '<span class="selo info">repor</span>';
    return '';
  }
  function chipsDep(acao) {
    const lista = Object.values(deps).filter((d) => MC.vejoDepartamento(d.id));
    return `<div class="chips"><button class="chip ${!estado.filtroDep ? 'ativa' : ''}" data-acao="${acao}" data-dep="">Todos</button>${lista.map((d) => `<button class="chip ${estado.filtroDep === d.id ? 'ativa' : ''}" data-acao="${acao}" data-dep="${d.id}"><span class="dep" style="background:${d.cor}"></span> ${esc(d.nome)}</button>`).join('')}</div>`;
  }
  function graficoBarras(dados) {
    const max = Math.max(1, ...dados.map((d) => d.total));
    const w = 320, h = 140, bw = w / dados.length;
    const barras = dados.map((d, i) => {
      const alt = Math.round((d.total / max) * 100);
      const x = i * bw + 6, y = 110 - alt;
      const dia = d.dia.slice(8) + '/' + d.dia.slice(5, 7);
      return `<rect x="${x}" y="${y}" width="${bw - 12}" height="${Math.max(alt, 1)}" rx="4" fill="var(--marca)"/><text x="${x + (bw - 12) / 2}" y="128" font-size="10" text-anchor="middle" fill="var(--suave)">${dia}</text>${d.total ? `<text x="${x + (bw - 12) / 2}" y="${y - 4}" font-size="9" text-anchor="middle" fill="var(--texto)">${Math.round(d.total / 100)}</text>` : ''}`;
    }).join('');
    return `<svg class="grafico" viewBox="0 0 ${w} ${h}" role="img" aria-label="Vendas dos últimos 7 dias em reais">${barras}</svg>`;
  }

  // ---------- início, login ----------
  async function aplicarTema() {
    const t = (await MC.config('tema')) || 'auto';
    const escuro = t === 'escuro' || (t === 'auto' && window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
    document.documentElement.dataset.tema = escuro ? 'escuro' : 'claro';
  }
  function mostrarNav(sim) {
    $('#abas').hidden = !sim;
    const b = $('#btn-usuario');
    b.hidden = !sim;
    if (sim) b.textContent = '👤 ' + MC.usuario.nome.split(' ')[0];
  }

  function telaBoasVindas() {
    mostrarNav(false);
    tela(`<h1>Bem-vindo ao Mercado Connect</h1>
      <div class="cartao"><p>Vamos criar o acesso do proprietário. Depois você cadastra a equipe, cada um com seu PIN.</p>
      <form id="f-ini">
        <label>Nome do mercado</label><input name="mercado" required>
        <label>Seu nome</label><input name="nome" required>
        <label>PIN de 4 a 6 números</label><input name="pin" type="password" inputmode="numeric" required>
        <label>Repita o PIN</label><input name="pin2" type="password" inputmode="numeric" required>
        <div class="linha-btns"><button class="btn prim grande">Começar</button></div>
      </form></div>`);
    $('#f-ini').onsubmit = (e) => {
      e.preventDefault();
      const f = e.target;
      tentar(async () => {
        if (f.pin.value !== f.pin2.value) throw new Error('Os PINs não são iguais.');
        await MC.criarUsuario({ nome: f.nome.value, pin: f.pin.value });
        await MC.setConfig('mercado', f.mercado.value.trim());
        aviso('Pronto! Agora cadastre os produtos.', 'ok');
        entrouNoApp();
      });
    };
  }

  async function telaLogin() {
    mostrarNav(false);
    const usuarios = (await MC.usuarios()).filter((u) => u.ativo).sort((a, b) => a.nome.localeCompare(b.nome));
    const mercado = (await MC.config('mercado')) || '';
    tela(`<h1>${esc(mercado || 'Entrar')}</h1><p class="sub">Toque no seu nome e digite o PIN.</p>
      <ul class="lista cartao">${usuarios.map((u) => `<li class="toque" data-acao="pin" data-id="${u.id}"><div class="foto-prod">👤</div><div class="cresce"><div class="nome">${esc(u.nome)}</div><div class="sub">${esc(MC.PERFIS[u.perfil].nome)}</div></div><span>›</span></li>`).join('')}</ul>`, {
      pin: (d) => tecladoPin(usuarios.find((u) => u.id === d.id)),
    });
  }
  function tecladoPin(u) {
    let pin = '';
    const m = modal(`<h2>${esc(u.nome)}</h2><div class="pin-pontos" id="pontos"></div>
      <div class="teclado">${[1, 2, 3, 4, 5, 6, 7, 8, 9, '⌫', 0, '✓'].map((k) => `<button data-k="${k}">${k}</button>`).join('')}</div>`);
    const pontos = $('#pontos', m);
    const enviar = () => tentar(async () => { await MC.entrar(u.id, pin); m.remove(); entrouNoApp(); }).then(() => { pin = ''; pontos.textContent = ''; });
    $$('[data-k]', m).forEach((b) => {
      b.onclick = () => {
        const k = b.dataset.k;
        if (k === '⌫') pin = pin.slice(0, -1);
        else if (k === '✓') { if (pin.length >= 4) enviar(); return; } else if (pin.length < 6) pin += k;
        pontos.textContent = '•'.repeat(pin.length);
      };
    });
  }
  async function entrouNoApp() {
    deps = Object.fromEntries((await MC.departamentos()).map((d) => [d.id, d]));
    mostrarNav(true);
    ir(MC.pode('ver_financeiro') ? 'painel' : MC.pode('vender') ? 'caixa' : 'estoque');
  }
  $('#btn-usuario').onclick = async () => {
    if (await confirmar(`${MC.usuario.nome} · ${MC.PERFIS[MC.usuario.perfil].nome}\n\nTrocar de usuário?`, 'Sair')) { MC.sair(); telaLogin(); }
  };

  // ---------- navegação ----------
  function ir(aba, sub) {
    estado.aba = aba; estado.sub = sub || null;
    $$('#abas button').forEach((b) => b.classList.toggle('ativa', b.dataset.aba === aba));
    const f = { painel: telaPainel, caixa: telaCaixa, estoque: telaEstoque, entrada: telaEntrada, mais: telaMais }[aba];
    if (aba === 'mais' && sub && SUBTELAS[sub]) return tentar(SUBTELAS[sub]);
    return tentar(f);
  }
  $$('#abas button').forEach((b) => { b.onclick = () => ir(b.dataset.aba); });

  // ---------- PAINEL ----------
  async function telaPainel() {
    const p = await MC.painel();
    const v = MC.pode('ver_custo');
    const kpi = (rot, val, extra, cls, acao) => `<button class="kpi ${cls || ''}" ${acao ? `data-acao="${acao}"` : ''}><div class="r">${rot}</div><div class="v">${val}</div>${extra ? `<div class="r">${extra}</div>` : ''}</button>`;
    tela(`<h1>Painel de hoje</h1>
      <div class="grade">
        ${MC.pode('ver_financeiro') ? kpi('Faturamento do dia', R(p.faturamentoHoje), `${p.vendasHoje} vendas`, 'bom', 'financeiro') : ''}
        ${kpi('Itens vendidos hoje', QT(p.itensVendidosHoje), '')}
        ${v ? kpi('Valor do estoque (custo)', R(p.valorEstoque), '', '', 'perguntas') : ''}
        ${kpi('Produtos cadastrados', p.produtos, '', '', 'estoque')}
        ${kpi('Entradas hoje', p.entradasHoje, 'lançamentos de recebimento', '', 'entrada')}
        ${kpi('Saídas hoje', p.saidasHoje, 'vendas, perdas, consumo')}
        ${kpi('Estoque baixo', p.baixo.length, 'abaixo do mínimo', p.baixo.length ? 'alerta' : '', 'compras')}
        ${kpi('Esgotados', p.esgotados.length, '', p.esgotados.length ? 'ruim' : '', 'estoque')}
        ${kpi('Vencendo', p.vencendo.length, 'lotes em alerta', p.vencendo.length ? 'alerta' : '', 'validade')}
        ${kpi('Vencidos', p.vencidos.length, 'lotes com saldo', p.vencidos.length ? 'ruim' : '', 'validade')}
        ${v ? kpi('Perdas hoje', R(p.perdasHoje), '', p.perdasHoje ? 'ruim' : '', 'perdas') : ''}
        ${kpi('Reposição', p.reposicao.length, 'produtos para a prateleira', p.reposicao.length ? 'alerta' : '', 'reposicao')}
        ${kpi('Parados 30 dias', p.parados.length, 'com estoque e sem venda', '', 'perguntas')}
      </div>
      ${MC.pode('ver_financeiro') ? `<div class="cartao"><h2 style="margin-top:0">Vendas dos últimos 7 dias (R$)</h2>${graficoBarras(p.semana)}</div>` : ''}
      <div class="cartao"><h2 style="margin-top:0">Mais vendidos hoje</h2>${p.maisVendidos.length ? `<table><tr><th>Produto</th><th class="num">Qtd</th><th class="num">Receita</th></tr>${p.maisVendidos.map((x) => `<tr><td>${esc(x.nome)}</td><td class="num">${QT(x.qtd, x.unidade)}</td><td class="num">${R(x.receita)}</td></tr>`).join('')}</table>` : '<div class="vazio">Nenhuma venda hoje ainda.</div>'}</div>`, {
      financeiro: () => ir('mais', 'financeiro'), estoque: () => ir('estoque'), entrada: () => ir('entrada'),
      compras: () => ir('mais', 'compras'), validade: () => ir('mais', 'validade'), perdas: () => ir('mais', 'perdas'),
      reposicao: () => ir('mais', 'reposicao'), perguntas: () => ir('mais', 'perguntas'),
    });
  }

  // ---------- CAIXA ----------
  async function telaCaixa() {
    if (!MC.pode('vender')) return tela('<div class="vazio">Seu perfil não usa o caixa.</div>');
    const sessao = await MC.sessaoAberta();
    if (!sessao) {
      return tela(`<h1>Caixa fechado</h1><div class="cartao"><label>Fundo de troco (R$)</label><input id="fundo" inputmode="decimal" value="0,00">
        <div class="linha-btns"><button class="btn prim grande" data-acao="abrir">Abrir caixa</button></div></div>
        <div class="linha-btns"><button class="btn" data-acao="vendas">Vendas do dia</button></div>`, {
        abrir: async () => { await MC.abrirCaixa(centavos($('#fundo').value)); aviso('Caixa aberto', 'ok'); telaCaixa(); },
        vendas: telaVendasDia,
      });
    }
    desenharCaixa(sessao);
  }
  function totalCarrinho() { return estado.carrinho.reduce((a, i) => a + Math.round(i.preco * i.qtd / 1000), 0); }
  function desenharCaixa(sessao) {
    const itens = estado.carrinho;
    tela(`<div class="busca"><input id="codigo" placeholder="Código de barras ou nome" autocomplete="off" enterkeyhint="go"><button class="btn prim" data-acao="ler" aria-label="Ler código">📷</button></div>
      <div id="sugestoes"></div>
      <ul class="lista cartao carrinho" style="margin-top:10px">${itens.length ? itens.map((i, n) => `<li><div class="cresce"><div class="nome">${esc(i.nome)}</div><div class="sub">${QT(i.qtd, i.unidade)} × ${R(i.preco)}${i.unidade === 'KG' ? '/kg' : ''}</div></div>
        <div class="qtd">${i.unidade === 'KG' ? `<button data-acao="peso" data-n="${n}">⚖️</button>` : `<button data-acao="menos" data-n="${n}">−</button><button data-acao="mais1" data-n="${n}">+</button>`}</div>
        <div style="min-width:80px;text-align:right;font-weight:700">${R(Math.round(i.preco * i.qtd / 1000))}</div></li>`).join('') : '<li class="vazio">Leia um código ou digite o nome do produto.</li>'}</ul>
      <div class="total-caixa">${R(totalCarrinho())}</div>
      <div class="linha-btns"><button class="btn prim grande" data-acao="receber" ${itens.length ? '' : 'disabled'}>Receber</button></div>
      <div class="linha-btns">${itens.length ? '<button class="btn" data-acao="limpar">Limpar</button>' : ''}<button class="btn" data-acao="vendas">Vendas do dia</button><button class="btn" data-acao="fechar">Fechar caixa</button></div>
      <p class="sub">Caixa aberto por ${esc(sessao.operador)} às ${horaBR(sessao.abertaEm)} · fundo ${R(sessao.fundo)}</p>`, {
      ler: async () => { const c = await lerCodigo(); if (c) await adicionarPorCodigo(c); },
      menos: (d) => { const i = itens[d.n]; i.qtd -= 1000; if (i.qtd <= 0) itens.splice(d.n, 1); desenharCaixa(sessao); },
      mais1: (d) => { itens[d.n].qtd += 1000; desenharCaixa(sessao); },
      peso: async (d) => { const r = await perguntar('Peso (kg)', [{ nome: 'k', rotulo: 'Peso em kg', tipo: 'numero', valor: paraCampo(itens[d.n].qtd) }]); if (r) { const q = qtdDigitada(r.k); if (q > 0) itens[d.n].qtd = q; else itens.splice(d.n, 1); desenharCaixa(sessao); } },
      limpar: async () => { if (await confirmar('Tirar todos os itens?', 'Limpar', true)) { estado.carrinho = []; desenharCaixa(sessao); } },
      receber: () => receber(sessao),
      vendas: telaVendasDia,
      fechar: fecharCaixa,
      sug: async (d) => { const p = await MC.produto(d.id); await adicionarProduto(p, null); },
    });
    const inp = $('#codigo');
    inp.focus();
    inp.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); const v = inp.value.trim(); inp.value = ''; if (v) tentar(() => adicionarPorCodigo(v)); } });
    inp.addEventListener('input', async () => {
      const t = inp.value.trim();
      const box = $('#sugestoes');
      if (t.length < 3 || /^\d+$/.test(t)) { box.innerHTML = ''; return; }
      const lista = (await MC.listarProdutos({ termo: t })).slice(0, 6);
      box.innerHTML = lista.length ? `<ul class="lista cartao">${lista.map((p) => `<li class="toque" data-acao="sug" data-id="${p.id}"><div class="cresce"><div class="nome">${esc(p.nome)}</div><div class="sub">${R(p.preco)}${p.porPeso ? '/kg' : ''} · prateleira ${QT(p.saldo.gondola, p.unidade)}</div></div></li>`).join('')}</ul>` : '';
    });
  }
  async function adicionarPorCodigo(codigo) {
    const r = await MC.buscarCodigo(codigo);
    if (!r) { aviso('Produto não encontrado: ' + codigo, 'erro'); return; }
    await adicionarProduto(r.produto, r.balanca ? r.qtd : r.produto.porPeso ? null : r.qtd);
  }
  async function adicionarProduto(p, qtd) {
    if (!p.ativo) { aviso('Produto inativo.', 'erro'); return; }
    if (qtd == null && p.porPeso) {
      const r = await perguntar(p.nome, [{ nome: 'k', rotulo: 'Peso em kg', tipo: 'numero' }], 'Adicionar');
      if (!r) return;
      qtd = qtdDigitada(r.k);
      if (!(qtd > 0)) return;
    }
    qtd = qtd || 1000;
    const existente = !p.porPeso && estado.carrinho.find((i) => i.produtoId === p.id);
    if (existente) existente.qtd += qtd;
    else estado.carrinho.push({ produtoId: p.id, nome: p.nome, unidade: p.unidade, preco: p.preco, qtd });
    if (!p.preco) aviso('Atenção: produto sem preço de venda.', 'erro');
    desenharCaixa(await MC.sessaoAberta());
  }
  function receber(sessao) {
    const total = totalCarrinho();
    const formas = [['dinheiro', 'Dinheiro'], ['pix', 'Pix'], ['debito', 'Débito'], ['credito', 'Crédito']];
    const m = modal(`<h2>Receber ${R(total)}</h2>
      <div class="tres" style="grid-template-columns:repeat(4,1fr)">${formas.map(([f, t]) => `<button class="btn peq" data-tudo="${f}">${t}</button>`).join('')}</div>
      <p class="sub">Toque numa forma para receber tudo nela, ou divida abaixo.</p>
      ${formas.map(([f, t]) => `<label>${t}</label><input data-forma="${f}" inputmode="decimal" placeholder="0,00">`).join('')}
      <label>Desconto (R$)</label><input id="desc" inputmode="decimal" placeholder="0,00">
      <p id="resumo-pag" class="resposta" style="font-weight:700"></p>
      <div class="linha-btns"><button class="btn" data-n>Voltar</button><button class="btn prim" data-ok>Finalizar venda</button></div>`);
    const calc = () => {
      const desc = centavos($('#desc', m).value);
      const t = total - desc;
      const pago = $$('[data-forma]', m).reduce((a, i) => a + centavos(i.value), 0);
      $('#resumo-pag', m).textContent = pago >= t ? `Troco: ${R(pago - t)}` : `Falta: ${R(t - pago)}`;
      return { desc, t };
    };
    $$('input', m).forEach((i) => i.addEventListener('input', calc));
    $$('[data-tudo]', m).forEach((b) => { b.onclick = () => { const { t } = calc(); $$('[data-forma]', m).forEach((i) => { i.value = i.dataset.forma === b.dataset.tudo ? dinheiroCampo(t) : ''; }); calc(); }; });
    $('[data-n]', m).onclick = () => m.remove();
    const ok = $('[data-ok]', m);
    ok.onclick = () => tentar(async () => {
      ok.disabled = true;
      try {
        const { desc } = calc();
        const pagamentos = $$('[data-forma]', m).map((i) => ({ forma: i.dataset.forma, valor: centavos(i.value) }));
        const v = await MC.finalizarVenda({ id: estado.vendaId, itens: estado.carrinho, pagamentos, desconto: desc });
        m.remove();
        estado.carrinho = []; estado.vendaId = MC.uuid();
        aviso(v.troco ? `Venda finalizada. Troco ${R(v.troco)}` : 'Venda finalizada', 'ok');
        desenharCaixa(sessao);
      } finally { ok.disabled = false; }
    });
    calc();
  }
  async function fecharCaixa() {
    const s = await MC.sessaoAberta();
    const r = await MC.resumoSessao(s.id);
    const esperado = s.fundo + (r.porForma.dinheiro || 0);
    const f = await perguntar('Fechar caixa', [{ nome: 'c', rotulo: `Dinheiro contado na gaveta (esperado ${R(esperado)})`, tipo: 'numero' }], 'Fechar');
    if (!f) return;
    const fech = await MC.fecharCaixa(centavos(f.c));
    await confirmar(`Caixa fechado.\n\nVendas: ${r.vendas} · ${R(r.total)}\nDinheiro ${R(r.porForma.dinheiro || 0)} · Pix ${R(r.porForma.pix || 0)} · Débito ${R(r.porForma.debito || 0)} · Crédito ${R(r.porForma.credito || 0)}\n\nEsperado na gaveta: ${R(fech.esperadoDinheiro)}\nContado: ${R(fech.contado)}\nDiferença: ${R(fech.diferenca)}`, 'OK');
    telaCaixa();
  }
  async function telaVendasDia() {
    const vendas = (await MC.vendasDoDia()).sort((a, b) => b.quando.localeCompare(a.quando));
    tela(`${voltar('caixa')}<h1>Vendas de hoje</h1><ul class="lista cartao">${vendas.length ? vendas.map((v) => `<li><div class="cresce"><div class="nome">${R(v.total)} ${v.status === 'cancelada' ? '<span class="selo ruim">cancelada</span>' : v.devolvido ? `<span class="selo alerta">devolvido ${R(v.devolvido)}</span>` : ''}</div><div class="sub">${horaBR(v.quando)} · ${esc(v.operador)} · ${v.itens.length} itens · ${v.pagamentos.map((p) => p.forma).join(', ')}</div></div>
      ${v.status !== 'cancelada' && MC.pode('cancelar_venda') ? `<button class="btn peq" data-acao="dev" data-id="${v.id}">Devolver</button><button class="btn peq" data-acao="canc" data-id="${v.id}">Cancelar</button>` : ''}</li>`).join('') : '<li class="vazio">Nenhuma venda hoje.</li>'}</ul>`, {
      voltar: () => ir('caixa'),
      canc: async (d) => {
        const r = await perguntar('Cancelar venda', [{ nome: 'm', rotulo: 'Motivo' }], 'Cancelar venda');
        if (!r) return;
        await MC.cancelarVenda(d.id, r.m); aviso('Venda cancelada e estoque devolvido', 'ok'); telaVendasDia();
      },
      dev: async (d) => {
        const v = vendas.find((x) => x.id === d.id);
        const r = await perguntar('Devolução', [
          { nome: 'p', rotulo: 'Produto', tipo: 'select', opcoes: v.itens.map((i) => [i.produtoId, `${i.nome} (${QT(i.qtd, i.unidade)})`]) },
          { nome: 'q', rotulo: 'Quantidade devolvida', tipo: 'numero', valor: '1' },
          { nome: 'dest', rotulo: 'O produto', tipo: 'select', opcoes: [['gondola', 'Está bom: volta para a prateleira'], ['perda', 'Está avariado: vai para perda']] },
          { nome: 'm', rotulo: 'Motivo' },
        ], 'Devolver');
        if (!r) return;
        await MC.devolverItens(d.id, [{ produtoId: r.p, qtd: qtdDigitada(r.q) }], r.dest, r.m);
        aviso('Devolução registrada', 'ok'); telaVendasDia();
      },
    });
  }

  // ---------- ESTOQUE ----------
  async function telaEstoque() {
    const lista = await MC.listarProdutos({ departamentoId: estado.filtroDep, termo: estado.termo });
    tela(`<h1>Estoque</h1>
      <div class="busca"><input id="termo" placeholder="Buscar por nome ou código" value="${esc(estado.termo)}"><button class="btn" data-acao="ler">📷</button>${MC.pode('cadastrar_produto') ? '<button class="btn prim" data-acao="novo">+ Novo</button>' : ''}</div>
      ${chipsDep('dep')}
      <ul class="lista cartao">${lista.length ? lista.map((p) => `<li class="toque" data-acao="abrir" data-id="${p.id}">${fotoProd(p)}<div class="cresce"><div class="nome"><span class="dep" style="background:${corDep(p.departamentoId)}"></span> ${esc(p.nome)}</div>
        <div class="sub">${QT(p.saldo.total, p.unidade)} · prat. ${QT(p.saldo.gondola, p.unidade)} · dep. ${QT(p.saldo.deposito, p.unidade)} · ${R(p.preco)}${p.porPeso ? '/kg' : ''}</div></div>${seloEstoque(p)}</li>`).join('') : `<li class="vazio">${estado.termo || estado.filtroDep ? 'Nada encontrado.' : 'Nenhum produto cadastrado. Toque em + Novo.'}</li>`}</ul>`, {
      dep: (d) => { estado.filtroDep = d.dep; telaEstoque(); },
      abrir: (d) => telaProduto(d.id),
      novo: () => formProduto(null),
      ler: async () => {
        const c = await lerCodigo(); if (!c) return;
        const r = await MC.buscarCodigo(c);
        if (r) telaProduto(r.produto.id);
        else if (MC.pode('cadastrar_produto') && await confirmar(`Código ${c} não cadastrado. Cadastrar agora?`, 'Cadastrar')) formProduto({ embalagens: [{ ean: c, fator: 1 }] });
      },
    });
    const t = $('#termo');
    let atraso;
    t.addEventListener('input', () => { clearTimeout(atraso); atraso = setTimeout(() => { estado.termo = t.value.trim(); telaEstoque().then(() => { const n = $('#termo'); n.focus(); n.setSelectionRange(n.value.length, n.value.length); }); }, 300); });
  }

  async function telaProduto(id) {
    const p = (await MC.listarProdutos({ incluirInativos: true })).find((x) => x.id === id);
    if (!p) return aviso('Produto não encontrado', 'erro');
    const lotes = await MC.lotesDe(id);
    const s = await MC.saldoDe(id);
    const movs = (await MC.movimentosDe(id)).sort((a, b) => b.quando.localeCompare(a.quando)).slice(0, 40);
    const margem = p.preco ? ((p.preco - p.custo) / p.preco * 100) : 0;
    const lotesAtivos = lotes.filter((l) => (s.lotes[l.id] || 0) > 0).sort((a, b) => (a.validade || '9').localeCompare(b.validade || '9'));
    tela(`${voltar('estoque')}<div class="cartao" style="display:flex;gap:12px;align-items:center">${fotoProd(p)}<div class="cresce"><h1 style="margin:0">${esc(p.nome)}</h1>
      <div class="sub"><span class="dep" style="background:${corDep(p.departamentoId)}"></span> ${esc(nomeDep(p.departamentoId))} · cód. ${esc(p.codigo)}${p.eans.length ? ' · EAN ' + p.eans.join(', ') : ''}${p.ativo ? '' : ' · <b>inativo</b>'}</div></div></div>
      <div class="grade">
        <div class="kpi"><div class="r">Estoque total</div><div class="v">${QT(s.total, p.unidade)}</div></div>
        <div class="kpi"><div class="r">Prateleira</div><div class="v">${QT(s.gondola, p.unidade)}</div></div>
        <div class="kpi"><div class="r">Depósito</div><div class="v">${QT(s.deposito, p.unidade)}</div></div>
        <div class="kpi"><div class="r">Preço de venda</div><div class="v">${R(p.preco)}</div></div>
        ${MC.pode('ver_custo') ? `<div class="kpi"><div class="r">Custo médio</div><div class="v">${R(p.custo)}</div><div class="r">margem ${margem.toFixed(1)}%</div></div>` : ''}
        <div class="kpi"><div class="r">Mín. / máx.</div><div class="v">${QT(p.minimo, p.unidade)}</div><div class="r">máx. ${QT(p.maximo, p.unidade)}</div></div>
      </div>
      <div class="linha-btns">
        ${MC.pode('transferir') ? '<button class="btn prim" data-acao="repor">Repor prateleira</button><button class="btn" data-acao="devolverDep">Prateleira → depósito</button>' : ''}
        ${MC.pode('pedir_reposicao') ? '<button class="btn" data-acao="pedir">Pedir reposição</button>' : ''}
        ${MC.pode('registrar_perda') ? '<button class="btn" data-acao="perda">Perda / consumo</button>' : ''}
        ${MC.pode('cadastrar_produto') || MC.pode('alterar_preco') ? '<button class="btn" data-acao="editar">Editar</button>' : ''}
      </div>
      <div class="cartao"><h2 style="margin-top:0">Lotes e validade</h2>${lotesAtivos.length ? `<table><tr><th>Lote</th><th>Validade</th><th class="num">Saldo</th></tr>${lotesAtivos.map((l) => { const d = l.validade ? MC.diasAte(l.validade) : null; return `<tr><td>${esc(l.codigo || '—')}</td><td>${dataBR(l.validade)} ${d != null && d < 0 ? '<span class="selo ruim">vencido</span>' : d != null && d <= 7 ? `<span class="selo alerta">${d} dias</span>` : ''}</td><td class="num">${QT(s.lotes[l.id], p.unidade)}</td></tr>`; }).join('')}</table>` : '<div class="sub">Sem lotes com saldo.</div>'}
      ${p.localFisico ? `<p class="sub">Localização: ${esc(p.localFisico)}</p>` : ''}</div>
      <div class="cartao"><h2 style="margin-top:0">Histórico de movimentações</h2><div class="tabela-rola"><table><tr><th>Quando</th><th>Tipo</th><th>Local</th><th class="num">Qtd</th><th>Quem</th></tr>${movs.map((m) => `<tr><td>${horaBR(m.quando)}</td><td>${esc(MC.TIPOS[m.tipo])}${m.motivo ? `<div class="sub">${esc(m.motivo)}</div>` : ''}</td><td>${MC.LOCAIS[m.local]}</td><td class="num ${m.qtd > 0 ? 'pos' : 'neg'}">${m.qtd > 0 ? '+' : ''}${QT(m.qtd, p.unidade)}</td><td>${esc(m.usuarioNome)}</td></tr>`).join('') || '<tr><td colspan="5" class="sub">Sem movimentações.</td></tr>'}</table></div></div>`, {
      voltar: () => ir('estoque'),
      editar: () => formProduto(p),
      repor: async () => {
        const r = await perguntar('Repor prateleira', [{ nome: 'q', rotulo: `Quantidade (depósito tem ${QT(s.deposito, p.unidade)})`, tipo: 'numero', valor: paraCampo(Math.max(0, s.deposito)) }], 'Repor');
        if (r) { await MC.transferir(id, qtdDigitada(r.q), 'deposito', 'gondola'); aviso('Reposição registrada', 'ok'); telaProduto(id); }
      },
      devolverDep: async () => {
        const r = await perguntar('Prateleira → depósito', [{ nome: 'q', rotulo: 'Quantidade', tipo: 'numero' }], 'Transferir');
        if (r) { await MC.transferir(id, qtdDigitada(r.q), 'gondola', 'deposito'); aviso('Transferência registrada', 'ok'); telaProduto(id); }
      },
      pedir: async () => {
        const r = await perguntar('Pedir reposição', [{ nome: 'q', rotulo: 'Quantidade sugerida', tipo: 'numero', valor: '1' }], 'Pedir');
        if (r) { await MC.pedirReposicao(id, qtdDigitada(r.q), 'pedido'); aviso('Pedido enviado para a lista de reposição', 'ok'); }
      },
      perda: async () => {
        const r = await perguntar('Registrar saída', [
          { nome: 't', rotulo: 'Motivo', tipo: 'select', opcoes: [['PERDA_VALIDADE', 'Vencido'], ['AVARIA', 'Avaria / quebra'], ['DETERIORACAO', 'Deterioração / estragou'], ['CONSUMO_INTERNO', 'Consumo interno'], ['DEVOLUCAO_FORNECEDOR', 'Devolução ao fornecedor'], ['PERDA_OUTRA', 'Outro']] },
          { nome: 'l', rotulo: 'De onde sai', tipo: 'select', opcoes: [['gondola', 'Prateleira'], ['deposito', 'Depósito']] },
          { nome: 'q', rotulo: 'Quantidade', tipo: 'numero' },
          { nome: 'm', rotulo: 'Observação' },
        ], 'Registrar');
        if (r) { await MC.registrarSaida({ produtoId: id, qtd: qtdDigitada(r.q), tipo: r.t, local: r.l, motivo: r.m }); aviso('Saída registrada', 'ok'); telaProduto(id); }
      },
    });
  }

  async function formProduto(p) {
    p = p || {};
    const novo = !p.id;
    const verCusto = MC.pode('ver_custo');
    const so = !MC.pode('cadastrar_produto') && MC.pode('alterar_preco');
    const emb = p.embalagens || [];
    const e1 = emb[0] || { ean: '', fator: 1 }, e2 = emb[1] || { ean: '', fator: 6 };
    let foto = p.fotoUrl || '';
    const depsVis = Object.values(deps).filter((d) => MC.vejoDepartamento(d.id));
    tela(`${voltar('estoque')}<h1>${novo ? 'Novo produto' : 'Editar produto'}</h1>
      <form id="fp" class="cartao">
        <div style="display:flex;gap:12px;align-items:center"><div id="foto-box">${foto ? `<img class="foto-prod" src="${foto}" style="width:72px;height:72px">` : '<div class="foto-prod" style="width:72px;height:72px">📦</div>'}</div><button type="button" class="btn" data-acao="foto">📷 Foto do produto</button></div>
        <label>Nome</label><input name="nome" value="${esc(p.nome)}" required ${so ? 'readonly' : ''}>
        <div class="duas"><div><label>Departamento</label><select name="departamentoId">${depsVis.map((d) => `<option value="${d.id}" ${p.departamentoId === d.id ? 'selected' : ''}>${esc(d.nome)}</option>`).join('')}</select></div>
        <div><label>Unidade</label><select name="unidade">${[['UN', 'Unidade'], ['KG', 'Quilo (peso)'], ['L', 'Litro'], ['CX', 'Caixa'], ['FD', 'Fardo']].map(([v, t]) => `<option value="${v}" ${p.unidade === v ? 'selected' : ''}>${t}</option>`).join('')}</select></div></div>
        <div class="duas"><div><label>Marca</label><input name="marca" value="${esc(p.marca)}"></div><div><label>Categoria</label><input name="categoria" value="${esc(p.categoria)}"></div></div>
        <label>Código de barras (EAN) da unidade</label><div class="busca"><input name="ean1" inputmode="numeric" value="${esc(e1.ean)}"><button type="button" class="btn" data-acao="lerEan" data-campo="ean1">📷</button></div>
        <div class="duas"><div><label>EAN da caixa/fardo</label><div class="busca"><input name="ean2" inputmode="numeric" value="${esc(e2.ean)}"><button type="button" class="btn" data-acao="lerEan" data-campo="ean2">📷</button></div></div><div><label>Unidades na caixa/fardo</label><input name="fator2" inputmode="numeric" value="${esc(e2.fator)}"></div></div>
        <div class="duas"><div><label>Código interno${'' }</label><input name="codigo" value="${esc(p.codigo)}" placeholder="automático"><div class="sub">Itens de balança: o código da etiqueta (5 dígitos)</div></div><div><label>Localização física</label><input name="localFisico" value="${esc(p.localFisico)}" placeholder="Corredor 3, prateleira B"></div></div>
        <div class="duas"><div><label>Preço de venda (R$)</label><input name="preco" inputmode="decimal" value="${p.preco != null ? dinheiroCampo(p.preco) : ''}"></div>
        ${verCusto ? `<div><label>Custo de aquisição (R$)</label><input name="custo" inputmode="decimal" value="${p.custo != null ? dinheiroCampo(p.custo) : ''}"><div class="sub" id="margem"></div></div>` : ''}</div>
        <div class="tres"><div><label>Estoque mínimo</label><input name="minimo" inputmode="decimal" value="${p.minimo ? paraCampo(p.minimo) : ''}"></div><div><label>Estoque máximo</label><input name="maximo" inputmode="decimal" value="${p.maximo ? paraCampo(p.maximo) : ''}"></div><div><label>Mínimo na prateleira</label><input name="minimoGondola" inputmode="decimal" value="${p.minimoGondola ? paraCampo(p.minimoGondola) : ''}"></div></div>
        <div class="duas"><div><label>Camadas de profundidade</label><input name="camadas" inputmode="numeric" value="${p.camadas || 1}"><div class="sub">Quantas unidades ficam uma atrás da outra (usado na contagem por foto)</div></div><div><label>Prazo de entrega (dias)</label><input name="prazoEntregaDias" inputmode="numeric" value="${p.prazoEntregaDias || ''}"></div></div>
        ${!novo && MC.pode('inativar_produto') ? `<label><input type="checkbox" name="ativo" ${p.ativo ? 'checked' : ''} style="width:auto;min-height:0"> Produto ativo</label>` : ''}
        <div class="linha-btns"><button class="btn prim grande">Salvar</button></div>
      </form>`, {
      voltar: () => (novo ? ir('estoque') : telaProduto(p.id)),
      foto: async () => { const d = await tirarFoto(480); if (d) { foto = d; $('#foto-box').innerHTML = `<img class="foto-prod" src="${d}" style="width:72px;height:72px">`; } },
      lerEan: async (d) => { const c = await lerCodigo(); if (c) $(`[name="${d.campo}"]`).value = c.replace(/\D/g, ''); },
    });
    const f = $('#fp');
    const atualizaMargem = () => {
      if (!f.custo) return;
      const pr = centavos(f.preco.value), cu = centavos(f.custo.value);
      $('#margem').textContent = pr ? `Margem: ${((pr - cu) / pr * 100).toFixed(1)}% · lucro ${R(pr - cu)} por unidade` : '';
    };
    f.addEventListener('input', atualizaMargem); atualizaMargem();
    f.onsubmit = (e) => {
      e.preventDefault();
      tentar(async () => {
        const dados = Object.assign({}, p, {
          nome: f.nome.value, departamentoId: f.departamentoId.value, unidade: f.unidade.value, marca: f.marca.value.trim(), categoria: f.categoria.value.trim(),
          embalagens: [{ ean: f.ean1.value, fator: 1 }, { ean: f.ean2.value, fator: num(f.fator2.value) || 1 }],
          codigo: f.codigo.value.trim() || p.codigo, localFisico: f.localFisico.value.trim(), preco: centavos(f.preco.value),
          minimo: qtdDigitada(f.minimo.value), maximo: qtdDigitada(f.maximo.value), minimoGondola: qtdDigitada(f.minimoGondola.value),
          camadas: num(f.camadas.value) || 1, prazoEntregaDias: num(f.prazoEntregaDias.value), fotoUrl: foto,
        });
        if (f.custo) dados.custo = centavos(f.custo.value);
        if (f.ativo) dados.ativo = f.ativo.checked;
        delete dados.saldo;
        const salvo = await MC.salvarProduto(dados);
        aviso('Produto salvo', 'ok');
        telaProduto(salvo.id);
      });
    };
  }

  // ---------- ENTRADA (recebimento) ----------
  async function telaEntrada() {
    if (!MC.pode('conferir_recebimento') && !MC.pode('aprovar_recebimento')) return tela('<div class="vazio">Seu perfil não faz recebimento.</div>');
    const recs = (await MC.recebimentos()).sort((a, b) => (b.alteradoEm || '').localeCompare(a.alteradoEm || ''));
    const forn = Object.fromEntries((await MC.fornecedores()).map((f) => [f.id, f.nome]));
    const item = (r) => `<li class="toque" data-acao="abrir" data-id="${r.id}"><div class="cresce"><div class="nome">${esc(forn[r.fornecedorId] || '—')} ${r.notaNumero ? '· NF ' + esc(r.notaNumero) : ''}</div><div class="sub">${horaBR(r.criadoEm)} · ${r.itens.length} itens · conferente ${esc(r.conferente)}${r.aprovador ? ' · ' + esc(r.aprovador) : ''}</div></div>
      <span class="selo ${r.status === 'conferencia' ? 'alerta' : r.status === 'recusado' ? 'ruim' : ''}">${r.status === 'conferencia' ? 'em conferência' : r.status}</span></li>`;
    const abertos = recs.filter((r) => r.status === 'conferencia'), fechados = recs.filter((r) => r.status !== 'conferencia').slice(0, 30);
    tela(`<h1>Recebimento de mercadorias</h1>
      ${MC.pode('conferir_recebimento') ? '<div class="linha-btns"><button class="btn prim grande" data-acao="novo">+ Novo recebimento</button></div>' : ''}
      <h2>Em conferência</h2><ul class="lista cartao">${abertos.map(item).join('') || '<li class="vazio">Nenhum.</li>'}</ul>
      <h2>Histórico de entregas</h2><ul class="lista cartao">${fechados.map(item).join('') || '<li class="vazio">Nenhum ainda.</li>'}</ul>`, {
      novo: () => { estado.rec = { itens: [], fotos: [] }; formRecebimento(); },
      abrir: async (d) => { estado.rec = await MC.recebimento(d.id); formRecebimento(); },
    });
  }

  async function formRecebimento() {
    const r = estado.rec;
    const fornecedores = (await MC.fornecedores()).sort((a, b) => a.nome.localeCompare(b.nome));
    const aberto = !r.status || r.status === 'conferencia';
    const fotos = [];
    for (const id of r.fotos || []) { const f = await MC.foto(id); if (f) fotos.push(f); }
    const div = r.itens.length ? MC.divergencias(r) : [];
    const resumo = { faltou: div.filter((i) => i.situacao.startsWith('faltou')).length, sobrou: div.filter((i) => i.situacao.startsWith('sobrou')).length, avaria: div.filter((i) => i.avariada).length };
    const total = r.itens.reduce((a, i) => a + Math.round((i.recebida - i.avariada) * i.custo / 1000), 0);
    const ro = aberto ? '' : 'disabled';
    tela(`${voltar('entrada')}<h1>${r.id ? 'Recebimento' : 'Novo recebimento'} ${!aberto ? `<span class="selo">${r.status}</span>` : ''}</h1>
      <div class="cartao">
        <label>Fornecedor</label><div class="busca"><select id="forn" ${ro}><option value="">Escolha…</option>${fornecedores.map((f) => `<option value="${f.id}" ${r.fornecedorId === f.id ? 'selected' : ''}>${esc(f.nome)}</option>`).join('')}</select>${aberto ? '<button class="btn" data-acao="novoForn">+</button>' : ''}</div>
        <div class="duas"><div><label>Número da nota</label><input id="nota" value="${esc(r.notaNumero)}" ${ro}></div><div><label>Vencimento do pagamento</label><input id="venc" type="date" value="${esc(r.vencimento)}" ${ro}></div></div>
        <label>Fotos (nota fiscal, mercadoria, avarias)</label><div class="fotos-mini">${fotos.map((f) => `<img src="${f.dataUrl}" alt="">`).join('')}${aberto ? '<button class="btn" data-acao="foto">📷 Adicionar</button>' : ''}</div>
      </div>
      <h2>Itens (${r.itens.length})</h2>
      ${aberto ? '<div class="busca"><input id="busca-item" placeholder="Nome ou código do produto" autocomplete="off"><button class="btn prim" data-acao="lerItem">📷</button></div><div id="sug-item"></div>' : ''}
      ${r.itens.map((i, n) => {
        const d = div[n];
        return `<div class="cartao"><div style="display:flex;justify-content:space-between;gap:8px"><b>${esc(i.nome)}</b>${d.situacao !== 'ok' ? `<span class="selo ${d.situacao.startsWith('ok') ? 'alerta' : 'ruim'}">${d.situacao.replace('+avaria', ' + avaria').replace('ok', '')}</span>` : ''}</div>
        <div class="tres"><div><label>Pedida</label><input data-i="${n}" data-c="pedida" inputmode="decimal" value="${i.pedida ? paraCampo(i.pedida) : ''}" ${ro}></div><div><label>Recebida</label><input data-i="${n}" data-c="recebida" inputmode="decimal" value="${paraCampo(i.recebida)}" ${ro}></div><div><label>Avariada</label><input data-i="${n}" data-c="avariada" inputmode="decimal" value="${i.avariada ? paraCampo(i.avariada) : ''}" ${ro}></div></div>
        <div class="tres"><div><label>Custo unit. (R$)</label><input data-i="${n}" data-c="custo" inputmode="decimal" value="${dinheiroCampo(i.custo)}" ${ro}></div><div><label>Lote</label><input data-i="${n}" data-c="lote" value="${esc(i.lote)}" ${ro}></div><div><label>Validade</label><input data-i="${n}" data-c="validade" type="date" value="${esc(i.validade)}" ${ro}></div></div>
        ${aberto ? `<button class="btn peq" data-acao="remover" data-n="${n}">Remover</button>` : ''}</div>`;
      }).join('')}
      <div class="cartao"><b>Entra no estoque: ${R(total)}</b><div class="sub">Faltantes: ${resumo.faltou} · a mais: ${resumo.sobrou} · com avaria: ${resumo.avaria}</div></div>
      ${aberto ? `<div class="linha-btns"><button class="btn" data-acao="salvar">Salvar conferência</button>${MC.pode('aprovar_recebimento') && r.id ? '<button class="btn prim" data-acao="aprovar">Aprovar e dar entrada</button>' : ''}</div>
      ${MC.pode('aprovar_recebimento') && r.id ? '<div class="linha-btns"><button class="btn perigo" data-acao="recusar">Recusar entrega</button></div>' : ''}
      <p class="sub">Nada entra no estoque até o gerente aprovar. A quantidade avariada não entra.</p>` : ''}`, {
      voltar: () => ir('entrada'),
      novoForn: async () => {
        const f = await perguntar('Novo fornecedor', [{ nome: 'nome', rotulo: 'Nome' }, { nome: 'cnpj', rotulo: 'CNPJ' }, { nome: 'prazo', rotulo: 'Prazo de entrega (dias)', tipo: 'numero' }], 'Salvar');
        if (!f) return;
        lerCampos();
        const novo = await MC.salvarFornecedor({ nome: f.nome, cnpj: f.cnpj, prazoEntregaDias: num(f.prazo) });
        r.fornecedorId = novo.id; formRecebimento();
      },
      foto: async () => { const d = await tirarFoto(1280); if (d) { lerCampos(); r.fotos = (r.fotos || []).concat(await MC.salvarFoto(d, 'recebimento')); formRecebimento(); } },
      lerItem: async () => { const c = await lerCodigo(); if (c) await addItemCodigo(c); },
      sug: async (d) => { const p = await MC.produto(d.id); addItem(p, 1000); },
      remover: (d) => { lerCampos(); r.itens.splice(d.n, 1); formRecebimento(); },
      salvar: async () => { lerCampos(); r.fornecedorId = $('#forn').value; estado.rec = await MC.salvarRecebimento(r); aviso('Conferência salva', 'ok'); formRecebimento(); },
      aprovar: async () => {
        lerCampos(); r.fornecedorId = $('#forn').value;
        estado.rec = await MC.salvarRecebimento(r);
        const d2 = MC.divergencias(estado.rec);
        const linhas = d2.filter((i) => i.situacao !== 'ok').map((i) => `• ${i.nome}: ${i.situacao}`).join('\n');
        if (!await confirmar(`Dar entrada de ${R(total)} no estoque?${linhas ? '\n\nDivergências:\n' + linhas : '\n\nSem divergências.'}`, 'Aprovar')) return;
        estado.rec = await MC.aprovarRecebimento(estado.rec.id);
        aviso('Entrada aprovada: estoque atualizado', 'ok'); formRecebimento();
      },
      recusar: async () => { const m = await perguntar('Recusar entrega', [{ nome: 'm', rotulo: 'Motivo' }], 'Recusar'); if (m) { estado.rec = await MC.recusarRecebimento(r.id, m.m); formRecebimento(); } },
    });
    function lerCampos() {
      if (!aberto) return;
      r.notaNumero = $('#nota').value.trim(); r.vencimento = $('#venc').value; r.fornecedorId = $('#forn').value;
      $$('[data-i]').forEach((inp) => {
        const it = r.itens[inp.dataset.i], c = inp.dataset.c;
        if (c === 'custo') it.custo = centavos(inp.value);
        else if (c === 'lote' || c === 'validade') it[c] = inp.value;
        else it[c] = qtdDigitada(inp.value);
      });
    }
    function addItem(p, qtd) {
      lerCampos();
      const ex = r.itens.find((i) => i.produtoId === p.id && !i.lote);
      if (ex) ex.recebida += qtd;
      else r.itens.push({ produtoId: p.id, nome: p.nome, pedida: 0, recebida: qtd, avariada: 0, custo: p.ultimoCusto || p.custo || 0, lote: '', validade: '' });
      formRecebimento();
    }
    async function addItemCodigo(c) {
      const achado = await MC.buscarCodigo(c);
      if (!achado) { aviso('Produto não cadastrado: ' + c + '. Cadastre em Estoque.', 'erro'); return; }
      addItem(achado.produto, achado.qtd);
    }
    const bi = $('#busca-item');
    if (bi) {
      bi.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); const v = bi.value.trim(); if (v) tentar(() => addItemCodigo(v)); } });
      bi.addEventListener('input', async () => {
        const t = bi.value.trim(), box = $('#sug-item');
        if (t.length < 3 || /^\d+$/.test(t)) { box.innerHTML = ''; return; }
        const lista = (await MC.listarProdutos({ termo: t })).slice(0, 6);
        box.innerHTML = `<ul class="lista cartao">${lista.map((p) => `<li class="toque" data-acao="sug" data-id="${p.id}"><div class="nome">${esc(p.nome)}</div></li>`).join('')}</ul>`;
      });
    }
  }

  // ---------- MAIS ----------
  function telaMais() {
    const itens = [
      ['inventario', '🧮', 'Contagem e inventário', 'manual, código ou foto', 'contar'],
      ['foto', '📸', 'Contar por foto (IA)', 'fotografe a prateleira', 'contar'],
      ['reposicao', '🔁', 'Reposição', 'o que levar à prateleira', 'pedir_reposicao'],
      ['validade', '⏳', 'Validade', '30, 15, 7 dias e vencidos', null],
      ['perdas', '🗑️', 'Perdas', 'por motivo e departamento', 'registrar_perda'],
      ['compras', '🧾', 'Sugestão de compra', 'pelo giro de vendas', 'ver_custo'],
      ['fornecedores', '🚚', 'Fornecedores', 'cadastro e preços', 'conferir_recebimento'],
      ['financeiro', '💰', 'Financeiro', 'faturamento, lucro, contas', 'ver_financeiro'],
      ['perguntas', '💬', 'Perguntas rápidas', 'respostas com seus dados', 'ver_custo'],
      ['equipe', '👥', 'Equipe', 'usuários e perfis', 'gerenciar_equipe'],
      ['departamentos', '🏷️', 'Departamentos', 'responsáveis e alertas', 'gerenciar_equipe'],
      ['historico', '📜', 'Histórico', 'auditoria de tudo', 'aprovar_ajuste'],
      ['ajustes', '⚙️', 'Ajustes', 'tema, IA, backup', null],
    ].filter((i) => !i[4] || MC.pode(i[4]));
    tela(`<h1>Mais</h1><div class="menu-mais">${itens.map(([id, ic, t, s]) => `<button data-acao="ir" data-id="${id}"><span class="ic">${ic}</span><b>${t}</b><span class="sub">${s}</span></button>`).join('')}</div>`, {
      ir: (d) => ir('mais', d.id),
    });
  }

  // ---------- contagem e inventário ----------
  async function telaInventario() {
    const conts = (await MC.contagens()).sort((a, b) => b.quando.localeCompare(a.quando));
    const pend = conts.filter((c) => c.status === 'pendente');
    const linha = (c) => `<li class="toque" data-acao="ver" data-id="${c.id}"><div class="cresce"><div class="nome">${c.modo === 'foto' ? '📸' : c.modo === 'codigo' ? '🔢' : '✍️'} ${MC.LOCAIS[c.local]} ${c.departamentoId ? '· ' + esc(nomeDep(c.departamentoId)) : ''}</div><div class="sub">${horaBR(c.quando)} · ${esc(c.responsavel)} · ${c.itens.length} itens · ${c.itens.filter((i) => i.contado !== i.sistema).length} diferenças</div></div><span class="selo ${c.status === 'pendente' ? 'alerta' : c.status === 'recusada' ? 'ruim' : ''}">${c.status}</span></li>`;
    tela(`${voltar()}<h1>Contagem e inventário</h1>
      <div class="linha-btns"><button class="btn prim" data-acao="nova" data-modo="manual">✍️ Contar à mão</button><button class="btn prim" data-acao="nova" data-modo="codigo">🔢 Contar lendo códigos</button><button class="btn prim" data-acao="foto">📸 Contar por foto</button></div>
      <h2>Aguardando aprovação</h2><ul class="lista cartao">${pend.map(linha).join('') || '<li class="vazio">Nenhuma.</li>'}</ul>
      <h2>Histórico de contagens</h2><ul class="lista cartao">${conts.filter((c) => c.status !== 'pendente').slice(0, 40).map(linha).join('') || '<li class="vazio">Nenhuma.</li>'}</ul>`, {
      voltar: () => ir('mais'),
      nova: (d) => { estado.cont = { modo: d.modo, local: 'gondola', departamentoId: estado.filtroDep || '', contados: {} }; telaContar(); },
      foto: () => ir('mais', 'foto'),
      ver: (d) => verContagem(conts.find((c) => c.id === d.id)),
    });
  }

  async function telaContar() {
    const c = estado.cont;
    const produtos = await MC.listarProdutos({ departamentoId: c.departamentoId });
    const depsVis = Object.values(deps).filter((d) => MC.vejoDepartamento(d.id));
    tela(`<button class="voltar" data-acao="sair">‹ Voltar</button><h1>${c.modo === 'codigo' ? 'Contar lendo códigos' : 'Contar à mão'}</h1>
      <div class="duas"><div><label>Local</label><select id="local"><option value="gondola" ${c.local === 'gondola' ? 'selected' : ''}>Prateleira</option><option value="deposito" ${c.local === 'deposito' ? 'selected' : ''}>Depósito</option></select></div>
      <div><label>Departamento</label><select id="dep"><option value="">Todos</option>${depsVis.map((d) => `<option value="${d.id}" ${c.departamentoId === d.id ? 'selected' : ''}>${esc(d.nome)}</option>`).join('')}</select></div></div>
      ${c.modo === 'codigo' ? '<div class="busca" style="margin-top:10px"><input id="cod" placeholder="Leia ou digite o código (cada leitura soma)" autocomplete="off"><button class="btn prim" data-acao="ler">📷</button></div>' : ''}
      <div class="cartao tabela-rola" style="margin-top:10px"><table><tr><th>Produto</th><th class="num">Sistema</th><th class="num">Contado</th><th class="num">Dif.</th></tr>
      ${produtos.map((p) => {
        const sis = p.saldo[c.local], cont = c.contados[p.id];
        const dif = cont == null ? '' : cont - sis;
        return `<tr><td>${esc(p.nome)}</td><td class="num">${QT(sis, p.unidade)}</td><td class="num" style="width:110px"><input data-p="${p.id}" inputmode="decimal" value="${cont == null ? '' : paraCampo(cont)}" style="min-height:40px;padding:6px;text-align:right"></td><td class="num ${dif > 0 ? 'pos' : dif < 0 ? 'neg' : ''}">${dif === '' ? '' : (dif > 0 ? '+' : '') + QT(dif, p.unidade)}</td></tr>`;
      }).join('') || '<tr><td colspan="4" class="sub">Nenhum produto.</td></tr>'}</table></div>
      <p class="sub">Só os produtos com quantidade preenchida entram na contagem. O ajuste só acontece depois da aprovação do gerente.</p>
      <div class="linha-btns"><button class="btn prim grande" data-acao="salvar">Enviar contagem</button></div>`, {
      sair: () => ir('mais', 'inventario'),
      ler: async () => { const cod = await lerCodigo(); if (cod) await somar(cod); },
      salvar: async () => {
        ler();
        const itens = Object.entries(c.contados).filter(([, v]) => v != null).map(([produtoId, contado]) => ({ produtoId, contado, nome: (produtos.find((p) => p.id === produtoId) || {}).nome, origem: c.modo }));
        await MC.salvarContagem({ modo: c.modo, local: c.local, departamentoId: c.departamentoId, itens });
        aviso('Contagem enviada para aprovação', 'ok'); ir('mais', 'inventario');
      },
    });
    function ler() {
      $$('[data-p]').forEach((i) => { c.contados[i.dataset.p] = i.value.trim() === '' ? null : qtdDigitada(i.value); });
      c.local = $('#local').value; c.departamentoId = $('#dep').value;
    }
    async function somar(cod) {
      const r = await MC.buscarCodigo(cod);
      if (!r) { aviso('Código não cadastrado: ' + cod, 'erro'); return; }
      ler();
      c.contados[r.produto.id] = (c.contados[r.produto.id] || 0) + r.qtd;
      aviso(`${r.produto.nome}: ${QT(c.contados[r.produto.id], r.produto.unidade)}`);
      await telaContar();
      const n = $('#cod'); if (n) n.focus();
    }
    $('#local').onchange = () => { ler(); telaContar(); };
    $('#dep').onchange = () => { ler(); telaContar(); };
    const cod = $('#cod');
    if (cod) { cod.focus(); cod.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); const v = cod.value.trim(); cod.value = ''; if (v) tentar(() => somar(v)); } }); }
  }

  async function verContagem(c) {
    const fotos = [];
    for (const id of c.fotos || []) { const f = await MC.foto(id); if (f) fotos.push(f); }
    const prods = Object.fromEntries((await MC.listarProdutos({ incluirInativos: true })).map((p) => [p.id, p]));
    const m = modal(`<h2>Contagem ${c.modo === 'foto' ? 'por foto' : c.modo === 'codigo' ? 'por código' : 'manual'} · ${MC.LOCAIS[c.local]}</h2>
      <p class="sub">${horaBR(c.quando)} · ${esc(c.responsavel)}${c.modelo ? ' · IA ' + esc(c.modelo) : ''}${c.aprovador ? ' · ' + c.status + ' por ' + esc(c.aprovador) : ''}</p>
      ${fotos.length ? `<div class="fotos-mini">${fotos.map((f) => `<img src="${f.dataUrl}" alt="">`).join('')}</div>` : ''}
      <div class="tabela-rola"><table><tr><th>Produto</th><th class="num">Contado</th><th class="num">Sistema</th><th class="num">Diferença</th></tr>${c.itens.map((i) => {
        const p = prods[i.produtoId] || {}, d = i.contado - i.sistema;
        return `<tr><td>${esc(i.nome || p.nome)}${i.confianca != null ? ` <span class="conf-${MCIA.faixa(i.confianca)}">${Math.round(i.confianca * 100)}%</span>` : ''}${i.corrigido ? ' <span class="selo info">corrigido</span>' : ''}</td><td class="num">${QT(i.contado, p.unidade)}</td><td class="num">${QT(i.sistema, p.unidade)}</td><td class="num ${d > 0 ? 'pos' : d < 0 ? 'neg' : ''}">${d > 0 ? '+' : ''}${QT(d, p.unidade)}</td></tr>`;
      }).join('')}</table></div>
      ${c.status === 'pendente' && MC.pode('aprovar_ajuste') ? '<div class="linha-btns"><button class="btn perigo" data-r>Recusar</button><button class="btn prim" data-a>Aprovar ajuste</button></div>' : '<div class="linha-btns"><button class="btn" data-f>Fechar</button></div>'}`);
    const a = $('[data-a]', m), r = $('[data-r]', m), f = $('[data-f]', m);
    if (f) f.onclick = () => m.remove();
    if (a) a.onclick = () => tentar(async () => { await MC.aprovarContagem(c.id); m.remove(); aviso('Ajuste aprovado e lançado no estoque', 'ok'); telaInventario(); });
    if (r) r.onclick = () => tentar(async () => { await MC.recusarContagem(c.id); m.remove(); aviso('Contagem recusada'); telaInventario(); });
  }

  // ---------- contagem por foto ----------
  async function telaFoto() {
    if (!estado.ia) estado.ia = { local: 'gondola', departamentoId: estado.filtroDep || '', fotos: [], resultado: null };
    const s = estado.ia;
    const cfg = await MCIA.configuracao();
    const produtos = await MC.listarProdutos({ departamentoId: s.departamentoId });
    const porId = Object.fromEntries(produtos.map((p) => [p.id, p]));
    const depsVis = Object.values(deps).filter((d) => MC.vejoDepartamento(d.id));
    const res = s.resultado;
    tela(`${voltar()}<h1>Contar por foto</h1>
      ${cfg.chave ? '' : '<div class="cartao"><b>IA não configurada.</b><p class="sub">Cadastre a chave da API em Mais → Ajustes. Sem ela, use a contagem manual ou por código.</p></div>'}
      <div class="duas"><div><label>Local</label><select id="local"><option value="gondola" ${s.local === 'gondola' ? 'selected' : ''}>Prateleira</option><option value="deposito" ${s.local === 'deposito' ? 'selected' : ''}>Depósito</option></select></div>
      <div><label>Departamento (ajuda a IA)</label><select id="dep"><option value="">Todos</option>${depsVis.map((d) => `<option value="${d.id}" ${s.departamentoId === d.id ? 'selected' : ''}>${esc(d.nome)}</option>`).join('')}</select></div></div>
      <div class="cartao" style="margin-top:10px"><div class="fotos-mini">${s.fotos.map((f) => `<img src="${f}" alt="">`).join('')}</div>
        <div class="linha-btns"><button class="btn" data-acao="tirar">📷 ${s.fotos.length ? 'Mais uma foto' : 'Fotografar seção'}</button>${s.fotos.length ? '<button class="btn" data-acao="limpar">Fotografar de novo</button><button class="btn prim" data-acao="analisar">Identificar produtos</button>' : ''}</div>
        <p class="sub">Dica: foto de frente, com boa luz, pegando a etiqueta de preço. Até 3 fotos por seção.</p></div>
      ${res ? `<h2>Resultado</h2><p class="sub">Quantidade = frentes vistas × camadas cadastradas. Verde: confiança alta. Amarelo: confira. Vermelho: confira obrigatoriamente.${res.vazios ? ` · ${res.vazios} espaços vazios vistos.` : ''}${res.observacao ? ' · ' + esc(res.observacao) : ''}</p>
        <div class="cartao tabela-rola"><table><tr><th>Produto</th><th class="num">Identificada</th><th class="num">Sistema</th><th class="num">Diferença</th><th></th></tr>
        ${res.itens.map((i, n) => {
          const p = porId[i.produtoId] || {}, sis = (p.saldo || { gondola: 0, deposito: 0 })[s.local], d = i.contado - sis, fx = MCIA.faixa(i.confianca);
          return `<tr class="conf-${fx}"><td>${esc(i.nome)}<div class="sub"><span class="conf-${fx}">${Math.round(i.confianca * 100)}%</span> · ${i.frentes} frentes × ${i.camadas}</div></td><td class="num" style="width:100px"><input data-n="${n}" inputmode="decimal" value="${paraCampo(i.contado)}" style="min-height:40px;padding:6px;text-align:right"></td><td class="num">${QT(sis, p.unidade)}</td><td class="num ${d > 0 ? 'pos' : d < 0 ? 'neg' : ''}">${d > 0 ? '+' : ''}${QT(d, p.unidade)}</td><td><button class="btn peq" data-acao="tirarItem" data-n="${n}">✕</button></td></tr>`;
        }).join('') || '<tr><td colspan="5" class="sub">Nenhum produto cadastrado foi reconhecido.</td></tr>'}</table></div>
        ${res.desconhecidos.length ? `<div class="cartao"><b>Vistos mas não identificados</b>${res.desconhecidos.map((x, n) => `<div style="margin-top:8px">${esc(x.visto)} · ${x.frentes} frentes<select data-desc="${n}"><option value="">Escolher produto…</option>${produtos.map((p) => `<option value="${p.id}">${esc(p.nome)}</option>`).join('')}</select></div>`).join('')}</div>` : ''}
        <div class="linha-btns"><button class="btn" data-acao="addManual">+ Produto que a IA não viu</button></div>
        <div class="linha-btns"><button class="btn prim grande" data-acao="confirmar">Confirmar contagem</button></div>
        <p class="sub">A contagem vai para aprovação do gerente. O estoque só muda depois disso.</p>` : ''}`, {
      voltar: () => ir('mais'),
      tirar: async () => { if (s.fotos.length >= 3) return aviso('Máximo de 3 fotos por seção', 'erro'); const d = await tirarFoto(1600); if (d) { s.fotos.push(d); s.resultado = null; telaFoto(); } },
      limpar: () => { s.fotos = []; s.resultado = null; telaFoto(); },
      analisar: async (d, b) => {
        b.disabled = true; b.textContent = 'Analisando…';
        try {
          if (!produtos.length) throw new Error('Nenhum produto cadastrado neste departamento.');
          s.resultado = await MCIA.analisar(s.fotos, produtos);
          const baixas = s.resultado.itens.filter((i) => i.confianca < 0.6).length;
          if (baixas) aviso(`${baixas} item(ns) com baixa confiança: confira antes de confirmar.`, 'erro');
        } finally { telaFoto(); }
      },
      tirarItem: (d) => { lerRes(); res.itens.splice(d.n, 1); telaFoto(); },
      addManual: async () => {
        const r = await perguntar('Adicionar produto', [{ nome: 'p', rotulo: 'Produto', tipo: 'select', opcoes: produtos.map((p) => [p.id, p.nome]) }, { nome: 'q', rotulo: 'Quantidade contada', tipo: 'numero' }], 'Adicionar');
        if (!r) return;
        lerRes();
        const p = porId[r.p];
        res.itens.push({ produtoId: p.id, nome: p.nome, frentes: 0, camadas: p.camadas || 1, contado: qtdDigitada(r.q), confianca: 1, origem: 'manual', corrigido: true });
        telaFoto();
      },
      confirmar: async () => {
        lerRes();
        const baixa = res.itens.filter((i) => i.confianca < 0.6 && !i.corrigido);
        if (baixa.length && !await confirmar(`Há ${baixa.length} item(ns) com baixa confiança que você não corrigiu:\n${baixa.map((i) => '• ' + i.nome).join('\n')}\n\nVocê conferiu na prateleira?`, 'Conferi, enviar')) return;
        const fotoIds = [];
        for (const f of s.fotos) fotoIds.push(await MC.salvarFoto(f, 'prateleira'));
        await MC.salvarContagem({ modo: 'foto', local: s.local, departamentoId: s.departamentoId, fotos: fotoIds, modelo: res.modelo, itens: res.itens.map((i) => ({ produtoId: i.produtoId, nome: i.nome, contado: i.contado, confianca: i.confianca, origem: i.origem, corrigido: i.corrigido })) });
        estado.ia = null;
        aviso('Contagem enviada para aprovação', 'ok'); ir('mais', 'inventario');
      },
    });
    function lerRes() {
      if (!res) return;
      $$('[data-n]').forEach((i) => {
        if (i.tagName !== 'INPUT') return;
        const it = res.itens[i.dataset.n], v = qtdDigitada(i.value);
        if (v !== it.contado) { it.contado = v; it.corrigido = true; }
      });
      $$('[data-desc]').forEach((sel) => {
        if (!sel.value) return;
        const x = res.desconhecidos[sel.dataset.desc], p = porId[sel.value];
        res.itens.push({ produtoId: p.id, nome: p.nome, frentes: x.frentes, camadas: p.camadas || 1, contado: x.frentes * (p.camadas || 1) * 1000, confianca: x.confianca, origem: 'ia', corrigido: true });
        x.usado = true;
      });
      res.desconhecidos = res.desconhecidos.filter((x) => !x.usado);
    }
    $('#local').onchange = () => { s.local = $('#local').value; telaFoto(); };
    $('#dep').onchange = () => { s.departamentoId = $('#dep').value; s.resultado = null; telaFoto(); };
  }

  // ---------- reposição, validade, perdas, compras ----------
  async function telaReposicao() {
    const lista = await MC.reposicao();
    tela(`${voltar()}<h1>Reposição de prateleira</h1><p class="sub">Produtos com estoque no depósito e prateleira vazia, abaixo do mínimo ou pedidos pela equipe.</p>
      <ul class="lista cartao">${lista.map((x, n) => `<li><div class="cresce"><div class="nome"><span class="dep" style="background:${corDep(x.produto.departamentoId)}"></span> ${esc(x.produto.nome)}</div><div class="sub">${esc(x.motivo)} · prat. ${QT(x.produto.saldo.gondola, x.produto.unidade)} · dep. ${QT(x.produto.saldo.deposito, x.produto.unidade)}${x.produto.localFisico ? ' · ' + esc(x.produto.localFisico) : ''}</div></div>${MC.pode('transferir') ? `<button class="btn peq prim" data-acao="repor" data-n="${n}">Repor ${QT(x.sugerido, x.produto.unidade)}</button>` : ''}</li>`).join('') || '<li class="vazio">Nada para repor agora.</li>'}</ul>`, {
      voltar: () => ir('mais'),
      repor: async (d) => {
        const x = lista[d.n];
        const r = await perguntar(x.produto.nome, [{ nome: 'q', rotulo: 'Quantidade levada para a prateleira', tipo: 'numero', valor: paraCampo(x.sugerido) }], 'Repor');
        if (r) { await MC.transferir(x.produto.id, qtdDigitada(r.q), 'deposito', 'gondola'); aviso('Reposição registrada', 'ok'); telaReposicao(); }
      },
    });
  }

  async function telaValidade() {
    const lista = await MC.validade();
    const grupos = {};
    lista.forEach((x) => { (grupos[x.faixa] = grupos[x.faixa] || []).push(x); });
    tela(`${voltar()}<h1>Validade</h1><p class="sub">Prazos de alerta configuráveis por departamento (Mais → Departamentos).</p>
      ${Object.keys(grupos).length ? Object.entries(grupos).map(([fx, itens]) => `<h2>${fx === 'vencido' ? 'Vencidos' : 'Vencem ' + fx}</h2><ul class="lista cartao">${itens.map((x) => `<li><div class="cresce"><div class="nome">${esc(x.produto.nome)}</div><div class="sub">lote ${esc(x.lote.codigo || '—')} · ${dataBR(x.lote.validade)} · ${QT(x.qtd, x.produto.unidade)}${MC.pode('ver_custo') ? ' · ' + R(x.valor) : ''}</div></div><span class="selo ${x.dias < 0 ? 'ruim' : 'alerta'}">${x.dias < 0 ? 'vencido' : x.dias + ' dias'}</span>${MC.pode('registrar_perda') && x.dias < 0 ? `<button class="btn peq" data-acao="perda" data-id="${x.produto.id}" data-q="${x.qtd}">Baixar</button>` : ''}</li>`).join('')}</ul>`).join('') : '<div class="vazio">Nenhum lote em alerta.</div>'}`, {
      voltar: () => ir('mais'),
      perda: async (d) => {
        const r = await perguntar('Baixar vencidos', [{ nome: 'l', rotulo: 'Onde está', tipo: 'select', opcoes: [['gondola', 'Prateleira'], ['deposito', 'Depósito']] }, { nome: 'q', rotulo: 'Quantidade', tipo: 'numero', valor: paraCampo(Number(d.q)) }], 'Registrar perda');
        if (r) { await MC.registrarSaida({ produtoId: d.id, qtd: qtdDigitada(r.q), tipo: 'PERDA_VALIDADE', local: r.l, motivo: 'Vencido' }); aviso('Perda registrada', 'ok'); telaValidade(); }
      },
    });
  }

  function periodoAtual() {
    const hoje = MC.diaDe();
    if (estado.periodo === 'hoje') return [hoje, hoje, 'Hoje'];
    if (estado.periodo === 'semana') return [MC.diaDe(Date.now() - 6 * 864e5), hoje, 'Últimos 7 dias'];
    return [hoje.slice(0, 8) + '01', hoje, 'Este mês'];
  }
  const chipsPeriodo = () => `<div class="chips">${[['hoje', 'Hoje'], ['semana', '7 dias'], ['mes', 'Este mês']].map(([v, t]) => `<button class="chip ${estado.periodo === v ? 'ativa' : ''}" data-acao="periodo" data-v="${v}">${t}</button>`).join('')}</div>`;

  async function telaPerdas() {
    const [de, ate, rot] = periodoAtual();
    const fin = await MC.financeiro(de, ate);
    const movs = (await window.MCDB.todos('movimentacoes')).filter((m) => m.dia >= de && m.dia <= ate && (MC.TIPOS_PERDA.includes(m.tipo) || m.tipo === 'CONSUMO_INTERNO')).sort((a, b) => b.quando.localeCompare(a.quando));
    const prods = Object.fromEntries((await MC.listarProdutos({ incluirInativos: true })).map((p) => [p.id, p]));
    const porMotivo = {};
    movs.forEach((m) => { porMotivo[m.tipo] = (porMotivo[m.tipo] || 0) + Math.round(-m.qtd * m.custo / 1000); });
    tela(`${voltar()}<h1>Perdas · ${rot}</h1>${chipsPeriodo()}
      <div class="grade"><div class="kpi ruim"><div class="r">Total em perdas (custo)</div><div class="v">${R(fin.perdas)}</div></div>${Object.entries(porMotivo).map(([t, v]) => `<div class="kpi"><div class="r">${MC.TIPOS[t]}</div><div class="v">${R(v)}</div></div>`).join('')}</div>
      <h2>Por departamento</h2><div class="cartao"><table>${Object.values(fin.porDepartamento).filter((d) => d.perdas).sort((a, b) => b.perdas - a.perdas).map((d) => `<tr><td>${esc(d.nome)}</td><td class="num">${R(d.perdas)}</td></tr>`).join('') || '<tr><td class="sub">Sem perdas no período.</td></tr>'}</table></div>
      <h2>Lançamentos</h2><div class="cartao tabela-rola"><table><tr><th>Quando</th><th>Produto</th><th>Motivo</th><th class="num">Qtd</th><th class="num">Valor</th></tr>${movs.slice(0, 100).map((m) => { const p = prods[m.produtoId] || {}; return `<tr><td>${horaBR(m.quando)}</td><td>${esc(p.nome)}</td><td>${MC.TIPOS[m.tipo]}${m.motivo ? `<div class="sub">${esc(m.motivo)}</div>` : ''}</td><td class="num">${QT(-m.qtd, p.unidade)}</td><td class="num">${R(Math.round(-m.qtd * m.custo / 1000))}</td></tr>`; }).join('') || '<tr><td colspan="5" class="sub">Nenhum.</td></tr>'}</table></div>`, {
      voltar: () => ir('mais'), periodo: (d) => { estado.periodo = d.v; telaPerdas(); },
    });
  }

  async function telaCompras() {
    const sug = await MC.sugestaoCompra();
    const comp = await MC.comparaFornecedores();
    tela(`${voltar()}<h1>Sugestão de compra</h1><p class="sub">Média de venda dos últimos 30 dias × (prazo de entrega + 7 dias), respeitando mínimo e máximo do produto.</p>
      <div class="cartao tabela-rola"><table><tr><th>Produto</th><th class="num">Estoque</th><th class="num">Venda/dia</th><th class="num">Comprar</th><th>Fornecedor</th><th class="num">Valor</th></tr>
      ${sug.map((x) => `<tr><td>${esc(x.produto.nome)}</td><td class="num">${QT(x.produto.saldo.total, x.produto.unidade)}</td><td class="num">${QT(x.mediaDia, x.produto.unidade)}</td><td class="num"><b>${QT(x.comprar, x.produto.unidade)}</b></td><td>${esc(x.fornecedor)}</td><td class="num">${R(x.valor)}</td></tr>`).join('') || '<tr><td colspan="6" class="sub">Nada a comprar agora.</td></tr>'}</table>
      ${sug.length ? `<p><b>Total estimado: ${R(sug.reduce((a, x) => a + x.valor, 0))}</b></p>` : ''}</div>
      <h2>Comparação de preços entre fornecedores</h2><div class="cartao tabela-rola"><table><tr><th>Produto</th><th>Melhor preço</th><th>Outros</th></tr>${comp.map((c) => `<tr><td>${esc(c.nome)}</td><td><b>${R(c.melhor.custo)}</b> · ${esc(c.melhor.fornecedor)}</td><td class="sub">${c.lista.slice(1).map((x) => `${esc(x.fornecedor)} ${R(x.custo)}`).join(' · ') || '—'}</td></tr>`).join('') || '<tr><td colspan="3" class="sub">Aparece depois dos primeiros recebimentos aprovados.</td></tr>'}</table></div>`, {
      voltar: () => ir('mais'),
    });
  }

  async function telaFornecedores() {
    const lista = (await MC.fornecedores()).sort((a, b) => a.nome.localeCompare(b.nome));
    const recs = (await MC.recebimentos()).filter((r) => r.status === 'aprovado');
    tela(`${voltar()}<h1>Fornecedores</h1><div class="linha-btns"><button class="btn prim" data-acao="editar">+ Novo fornecedor</button></div>
      <ul class="lista cartao">${lista.map((f) => { const rs = recs.filter((r) => r.fornecedorId === f.id); return `<li class="toque" data-acao="editar" data-id="${f.id}"><div class="cresce"><div class="nome">${esc(f.nome)}</div><div class="sub">${f.cnpj ? 'CNPJ ' + esc(f.cnpj) + ' · ' : ''}${esc(f.contato || '')} ${esc(f.telefone || '')} · prazo ${f.prazoEntregaDias || 0} dias · ${rs.length} entregas · ${R(rs.reduce((a, r) => a + (r.valorTotal || 0), 0))}</div></div><span>›</span></li>`; }).join('') || '<li class="vazio">Nenhum fornecedor.</li>'}</ul>`, {
      voltar: () => ir('mais'),
      editar: async (d) => {
        const f = lista.find((x) => x.id === d.id) || {};
        const r = await perguntar(f.id ? 'Editar fornecedor' : 'Novo fornecedor', [
          { nome: 'nome', rotulo: 'Nome', valor: f.nome }, { nome: 'cnpj', rotulo: 'CNPJ', valor: f.cnpj }, { nome: 'contato', rotulo: 'Contato', valor: f.contato },
          { nome: 'telefone', rotulo: 'Telefone / WhatsApp', valor: f.telefone }, { nome: 'email', rotulo: 'E-mail', valor: f.email },
          { nome: 'pagamento', rotulo: 'Condições de pagamento', valor: f.pagamento }, { nome: 'prazo', rotulo: 'Prazo de entrega (dias)', tipo: 'numero', valor: f.prazoEntregaDias },
          { nome: 'produtos', rotulo: 'Produtos fornecidos', tipo: 'textarea', valor: f.produtos },
        ], 'Salvar');
        if (!r) return;
        await MC.salvarFornecedor(Object.assign({}, f, r, { prazoEntregaDias: num(r.prazo) }));
        aviso('Fornecedor salvo', 'ok'); telaFornecedores();
      },
    });
  }

  // ---------- financeiro ----------
  async function telaFinanceiro() {
    const [de, ate, rot] = periodoAtual();
    const f = await MC.financeiro(de, ate);
    const k = (r, v, cls, extra) => `<div class="kpi ${cls || ''}"><div class="r">${r}</div><div class="v">${v}</div>${extra ? `<div class="r">${extra}</div>` : ''}</div>`;
    const deps2 = Object.values(f.porDepartamento).sort((a, b) => b.receita - a.receita);
    tela(`${voltar()}<h1>Financeiro · ${rot}</h1>${chipsPeriodo()}
      <div class="grade">
        ${k('Faturamento', R(f.faturamento), 'bom', `${f.vendas} vendas`)}
        ${k('Custo das mercadorias vendidas', R(f.cmv))}
        ${k('Lucro bruto estimado', R(f.lucroBruto), f.lucroBruto >= 0 ? 'bom' : 'ruim', `margem ${(f.margemBruta * 100).toFixed(1)}%`)}
        ${k('Perdas', R(f.perdas), f.perdas ? 'ruim' : '')}
        ${k('Despesas', R(f.despesas))}
        ${k('Lucro líquido estimado', R(f.lucroLiquido), f.lucroLiquido >= 0 ? 'bom' : 'ruim', 'bruto − perdas − despesas')}
        ${k('Compras aprovadas', R(f.compras))}
      </div>
      <h2>Margem por departamento</h2><div class="cartao tabela-rola"><table><tr><th>Departamento</th><th class="num">Receita</th><th class="num">Custo</th><th class="num">Margem</th><th class="num">Perdas</th></tr>${deps2.map((d) => `<tr><td>${esc(d.nome)}</td><td class="num">${R(d.receita)}</td><td class="num">${R(d.custo)}</td><td class="num">${d.receita ? ((d.receita - d.custo) / d.receita * 100).toFixed(1) + '%' : '—'}</td><td class="num">${R(d.perdas)}</td></tr>`).join('') || '<tr><td colspan="5" class="sub">Sem vendas no período.</td></tr>'}</table></div>
      <h2>Margem por produto</h2><div class="cartao tabela-rola"><table><tr><th>Produto</th><th class="num">Qtd</th><th class="num">Receita</th><th class="num">Margem</th></tr>${Object.values(f.porProduto).sort((a, b) => b.receita - a.receita).slice(0, 50).map((p) => `<tr><td>${esc(p.nome)}</td><td class="num">${QT(p.qtd, p.unidade)}</td><td class="num">${R(p.receita)}</td><td class="num">${p.receita ? ((p.receita - p.custo) / p.receita * 100).toFixed(1) + '%' : '—'}</td></tr>`).join('') || '<tr><td colspan="4" class="sub">Sem vendas.</td></tr>'}</table></div>
      <h2>Contas a pagar</h2><ul class="lista cartao">${f.contasPagar.map((c) => `<li><div class="cresce"><div class="nome">${R(c.valor)}</div><div class="sub">${c.nota ? 'NF ' + esc(c.nota) + ' · ' : ''}${c.vencimento ? 'vence ' + dataBR(c.vencimento) : 'sem vencimento'}</div></div><button class="btn peq" data-acao="pagar" data-id="${c.id}">Marcar paga</button></li>`).join('') || '<li class="vazio">Nenhuma conta em aberto.</li>'}</ul>
      <h2>Despesas</h2><div class="linha-btns"><button class="btn" data-acao="despesa">+ Lançar despesa</button></div><ul class="lista cartao">${f.listaDespesas.map((d) => `<li><div class="cresce"><div class="nome">${esc(d.descricao)}</div><div class="sub">${dataBR(d.dia)} · ${esc(d.categoria)} · ${esc(d.por)}</div></div><b>${R(d.valor)}</b></li>`).join('') || '<li class="vazio">Nenhuma no período.</li>'}</ul>
      <p class="sub">Faturamento = vendas menos devoluções. Lucro bruto = faturamento − custo médio do que foi vendido. Lucro líquido estimado também desconta perdas e despesas lançadas aqui.</p>`, {
      voltar: () => ir('mais'), periodo: (d) => { estado.periodo = d.v; telaFinanceiro(); },
      pagar: async (d) => { if (await confirmar('Marcar esta conta como paga?', 'Paga')) { await MC.pagarConta(d.id); telaFinanceiro(); } },
      despesa: async () => {
        const r = await perguntar('Nova despesa', [
          { nome: 'categoria', rotulo: 'Categoria', tipo: 'select', opcoes: ['Aluguel', 'Energia', 'Água', 'Folha de pagamento', 'Impostos', 'Manutenção', 'Transporte', 'Outras'].map((x) => [x, x]) },
          { nome: 'descricao', rotulo: 'Descrição' }, { nome: 'valor', rotulo: 'Valor (R$)', tipo: 'numero' }, { nome: 'dia', rotulo: 'Data', tipo: 'date', valor: MC.diaDe() },
        ], 'Lançar');
        if (r) { await MC.lancarDespesa({ descricao: r.descricao, categoria: r.categoria, valor: centavos(r.valor), dia: r.dia }); aviso('Despesa lançada', 'ok'); telaFinanceiro(); }
      },
    });
  }

  // ---------- perguntas rápidas (respostas só com dados reais) ----------
  const PERGUNTAS = [
    ['comprar', 'Quais produtos preciso comprar hoje?', async () => {
      const s = await MC.sugestaoCompra();
      return s.length ? s.slice(0, 15).map((x) => `• ${x.produto.nome}: ${QT(x.comprar, x.produto.unidade)} (${x.fornecedor}, ${R(x.valor)})`).join('\n') + `\n\nTotal estimado: ${R(s.reduce((a, x) => a + x.valor, 0))}` : 'Nenhum produto abaixo do necessário pelo giro e mínimos cadastrados.';
    }],
    ['perdas', 'Qual departamento tem mais perdas neste mês?', async () => {
      const d = MC.diaDe(); const f = await MC.financeiro(d.slice(0, 8) + '01', d);
      const l = Object.values(f.porDepartamento).filter((x) => x.perdas).sort((a, b) => b.perdas - a.perdas);
      return l.length ? l.map((x) => `• ${x.nome}: ${R(x.perdas)}`).join('\n') : 'Nenhuma perda registrada neste mês.';
    }],
    ['vendidos', 'Quais produtos estão vendendo mais (30 dias)?', async () => {
      const f = await MC.financeiro(MC.diaDe(Date.now() - 29 * 864e5), MC.diaDe());
      const l = Object.values(f.porProduto).sort((a, b) => b.qtd - a.qtd).slice(0, 10);
      return l.length ? l.map((x) => `• ${x.nome}: ${QT(x.qtd, x.unidade)} · ${R(x.receita)}`).join('\n') : 'Ainda não há vendas registradas nos últimos 30 dias.';
    }],
    ['prateleira', 'O que está acabando nas prateleiras?', async () => {
      const l = await MC.reposicao();
      const p = await MC.listarProdutos();
      const zerados = p.filter((x) => x.saldo.gondola <= 0 && x.saldo.deposito <= 0);
      return (l.length ? 'Repor do depósito:\n' + l.map((x) => `• ${x.produto.nome} (${x.motivo})`).join('\n') : 'Nada para repor do depósito.') + (zerados.length ? '\n\nSem estoque nenhum:\n' + zerados.map((x) => '• ' + x.nome).join('\n') : '');
    }],
    ['fornecedor', 'Qual fornecedor oferece melhor preço?', async () => {
      const c = await MC.comparaFornecedores();
      return c.length ? c.slice(0, 15).map((x) => `• ${x.nome}: ${x.melhor.fornecedor} a ${R(x.melhor.custo)}${x.lista.length > 1 ? ` (${x.lista.length} fornecedores)` : ''}`).join('\n') : 'Ainda não há recebimentos aprovados para comparar.';
    }],
    ['investido', 'Quanto tenho investido em estoque?', async () => {
      const p = await MC.listarProdutos();
      const porDep = {};
      let t = 0;
      p.forEach((x) => { const v = Math.round(Math.max(0, x.saldo.total) * x.custo / 1000); t += v; porDep[x.departamentoId] = (porDep[x.departamentoId] || 0) + v; });
      return `Total a preço de custo: ${R(t)}\n\n` + Object.entries(porDep).filter(([, v]) => v).sort((a, b) => b[1] - a[1]).map(([d, v]) => `• ${nomeDep(d)}: ${R(v)}`).join('\n');
    }],
    ['parados', 'Quais produtos estão parados?', async () => {
      const p = await MC.painel();
      return p.parados.length ? 'Com estoque e sem venda há 30 dias:\n' + p.parados.map((x) => `• ${x.nome}: ${QT(x.saldo.total, x.unidade)} (${R(Math.round(x.saldo.total * x.custo / 1000))})`).join('\n') : 'Nenhum produto parado há 30 dias.';
    }],
    ['vencimento', 'Quais produtos estão próximos do vencimento?', async () => {
      const v = await MC.validade();
      return v.length ? v.map((x) => `• ${x.produto.nome} · lote ${x.lote.codigo || '—'} · ${dataBR(x.lote.validade)} (${x.dias < 0 ? 'vencido' : x.dias + ' dias'}) · ${QT(x.qtd, x.produto.unidade)}`).join('\n') : 'Nenhum lote em alerta de validade.';
    }],
    ['lucro', 'Qual foi o lucro bruto estimado do mês?', async () => {
      const d = MC.diaDe(); const f = await MC.financeiro(d.slice(0, 8) + '01', d);
      return `Faturamento: ${R(f.faturamento)}\nCusto do que foi vendido: ${R(f.cmv)}\nLucro bruto estimado: ${R(f.lucroBruto)} (margem ${(f.margemBruta * 100).toFixed(1)}%)\n\nDescontando perdas (${R(f.perdas)}) e despesas (${R(f.despesas)}): ${R(f.lucroLiquido)}`;
    }],
  ];
  function telaPerguntas() {
    tela(`${voltar()}<h1>Perguntas rápidas</h1><p class="sub">As respostas saem direto dos dados do mercado. Quando não há dado, a resposta diz isso.</p>
      <div class="menu-mais" style="grid-template-columns:1fr">${PERGUNTAS.map(([id, t]) => `<button data-acao="p" data-id="${id}"><b>${t}</b><div class="resposta sub" id="r-${id}"></div></button>`).join('')}</div>`, {
      voltar: () => ir('mais'),
      p: async (d) => { const p = PERGUNTAS.find((x) => x[0] === d.id); $('#r-' + d.id).textContent = await p[2](); },
    });
  }

  // ---------- equipe e departamentos ----------
  async function telaEquipe() {
    const us = (await MC.usuarios()).sort((a, b) => a.nome.localeCompare(b.nome));
    const opPerfis = Object.entries(MC.PERFIS).filter(([k]) => k !== 'proprietario').map(([k, v]) => [k, v.nome]);
    tela(`${voltar()}<h1>Equipe</h1><div class="linha-btns"><button class="btn prim" data-acao="novo">+ Novo funcionário</button></div>
      <ul class="lista cartao">${us.map((u) => `<li><div class="cresce"><div class="nome">${esc(u.nome)} ${u.ativo ? '' : '<span class="selo ruim">inativo</span>'}</div><div class="sub">${esc(MC.PERFIS[u.perfil].nome)}${u.departamentos.length ? ' · ' + u.departamentos.map(nomeDep).join(', ') : ''}</div></div>
        ${u.perfil !== 'proprietario' ? `<button class="btn peq" data-acao="editar" data-id="${u.id}">Editar</button>` : ''}<button class="btn peq" data-acao="ativ" data-id="${u.id}">Atividade</button></li>`).join('')}</ul>
      <h2>O que cada perfil pode fazer</h2><div class="cartao tabela-rola"><table><tr><th>Ação</th>${Object.values(MC.PERFIS).map((p) => `<th>${esc(p.nome.split(' ')[0])}</th>`).join('')}</tr>${Object.entries(MC.PERMISSOES).map(([k, t]) => `<tr><td>${esc(t)}</td>${Object.values(MC.PERFIS).map((p) => `<td>${p.perms.includes(k) ? '✓' : '—'}</td>`).join('')}</tr>`).join('')}</table></div>`, {
      voltar: () => ir('mais'),
      novo: async () => {
        const r = await perguntar('Novo funcionário', [{ nome: 'nome', rotulo: 'Nome' }, { nome: 'perfil', rotulo: 'Perfil', tipo: 'select', opcoes: opPerfis }, { nome: 'pin', rotulo: 'PIN (4 a 6 números)', tipo: 'pin' }], 'Criar');
        if (!r) return;
        const u = await MC.criarUsuario(r);
        await escolherDeps(u);
        aviso('Funcionário criado', 'ok'); telaEquipe();
      },
      editar: async (d) => {
        const u = us.find((x) => x.id === d.id);
        const r = await perguntar(u.nome, [
          { nome: 'perfil', rotulo: 'Perfil', tipo: 'select', opcoes: opPerfis, valor: u.perfil },
          { nome: 'ativo', rotulo: 'Situação', tipo: 'select', opcoes: [['1', 'Ativo'], ['0', 'Inativo (não entra mais)']], valor: u.ativo ? '1' : '0' },
          { nome: 'pin', rotulo: 'Novo PIN (deixe vazio para manter)', tipo: 'pin' },
        ], 'Salvar');
        if (!r) return;
        await MC.alterarUsuario(u.id, { perfil: r.perfil, ativo: r.ativo === '1', pin: r.pin || undefined });
        await escolherDeps(Object.assign(u, { perfil: r.perfil }));
        aviso('Alterado', 'ok'); telaEquipe();
      },
      ativ: async (d) => {
        const aud = (await MC.auditoria(2000)).filter((a) => a.usuarioId === d.id).slice(0, 100);
        const m = modal(`<h2>Atividade</h2><div class="tabela-rola"><table>${aud.map((a) => `<tr><td>${horaBR(a.quando)}</td><td>${esc(a.acao)} ${esc(a.entidade)}</td></tr>`).join('') || '<tr><td class="sub">Nada registrado.</td></tr>'}</table></div><div class="linha-btns"><button class="btn" data-f>Fechar</button></div>`);
        $('[data-f]', m).onclick = () => m.remove();
      },
    });
    async function escolherDeps(u) {
      if (!['acougue', 'hortifruti', 'repositor', 'estoquista', 'conferente'].includes(u.perfil)) return;
      const sugestao = u.perfil === 'acougue' ? ['acougue'] : u.perfil === 'hortifruti' ? ['hortifruti'] : u.departamentos;
      const m = modal(`<h2>Departamentos de ${esc(u.nome)}</h2><p class="sub">Nenhum marcado = vê todos.</p>${Object.values(deps).map((d) => `<label><input type="checkbox" value="${d.id}" ${sugestao.includes(d.id) ? 'checked' : ''} style="width:auto;min-height:0"> ${esc(d.nome)}</label>`).join('')}<div class="linha-btns"><button class="btn prim" data-ok>Salvar</button></div>`);
      await new Promise((res) => { $('[data-ok]', m).onclick = () => tentar(async () => { await MC.alterarUsuario(u.id, { departamentos: $$('input:checked', m).map((i) => i.value) }); m.remove(); res(); }); });
    }
  }

  async function telaDepartamentos() {
    const us = await MC.usuarios();
    tela(`${voltar()}<h1>Departamentos</h1><ul class="lista cartao">${Object.values(deps).map((d) => `<li class="toque" data-acao="editar" data-id="${d.id}"><span class="dep" style="background:${d.cor};width:16px;height:16px"></span><div class="cresce"><div class="nome">${esc(d.nome)}</div><div class="sub">Responsável: ${esc((us.find((u) => u.id === d.responsavelId) || {}).nome || '—')} · alertas de validade ${d.alertas.join(', ')} dias</div></div><span>›</span></li>`).join('')}</ul>
      <div class="linha-btns"><button class="btn" data-acao="novo">+ Novo departamento</button></div>`, {
      voltar: () => ir('mais'),
      editar: (d) => editar(deps[d.id]),
      novo: () => editar({ id: 'dep-' + Date.now().toString(36), nome: '', cor: '#607d8b', alertas: [30, 15, 7] }),
    });
    async function editar(d) {
      const r = await perguntar(d.nome || 'Novo departamento', [
        { nome: 'nome', rotulo: 'Nome', valor: d.nome }, { nome: 'cor', rotulo: 'Cor', tipo: 'color', valor: d.cor },
        { nome: 'resp', rotulo: 'Responsável', tipo: 'select', opcoes: [['', '—']].concat(us.filter((u) => u.ativo).map((u) => [u.id, u.nome])), valor: d.responsavelId || '' },
        { nome: 'alertas', rotulo: 'Alertas de validade (dias, separados por vírgula)', valor: d.alertas.join(', ') },
      ], 'Salvar');
      if (!r) return;
      const al = r.alertas.split(/[,; ]+/).map(Number).filter((n) => n > 0).sort((a, b) => b - a).slice(0, 3);
      if (al.length < 3) throw new Error('Informe três prazos, por exemplo 30, 15, 7.');
      const novo = Object.assign({}, d, { nome: r.nome.trim() || d.nome, cor: r.cor, responsavelId: r.resp || null, alertas: al });
      await MC.salvarDepartamento(novo);
      deps[novo.id] = novo;
      aviso('Departamento salvo', 'ok'); telaDepartamentos();
    }
  }

  async function telaHistorico() {
    const aud = await MC.auditoria(300);
    tela(`${voltar()}<h1>Histórico (auditoria)</h1><p class="sub">Tudo o que foi feito no app, por quem e quando. Este registro não pode ser apagado.</p>
      <div class="cartao tabela-rola"><table><tr><th>Quando</th><th>Quem</th><th>O quê</th><th>Detalhe</th></tr>${aud.map((a) => `<tr><td>${horaBR(a.quando)}</td><td>${esc(a.usuarioNome)}</td><td>${esc(a.acao)} ${esc(a.entidade)}</td><td class="sub">${esc(JSON.stringify(a.depois || {}).slice(0, 120))}</td></tr>`).join('')}</table></div>`, { voltar: () => ir('mais') });
  }

  // ---------- ajustes ----------
  async function telaAjustes() {
    const cfg = await MCIA.configuracao();
    const tema = (await MC.config('tema')) || 'auto';
    const balanca = (await MC.config('balanca')) || 'peso';
    const mercado = (await MC.config('mercado')) || '';
    let versao = '';
    try { versao = (await (await fetch('versao.txt', { cache: 'no-store' })).text()).trim(); } catch (e) { versao = 'desenvolvimento'; }
    const dono = MC.pode('gerenciar_equipe');
    tela(`${voltar()}<h1>Ajustes</h1>
      <div class="cartao"><label>Tema</label><select id="tema">${[['auto', 'Automático'], ['claro', 'Claro'], ['escuro', 'Escuro']].map(([v, t]) => `<option value="${v}" ${tema === v ? 'selected' : ''}>${t}</option>`).join('')}</select></div>
      ${dono ? `<div class="cartao"><label>Nome do mercado</label><input id="mercado" value="${esc(mercado)}">
        <label>Etiqueta da balança (EAN começando com 2)</label><select id="balanca"><option value="peso" ${balanca === 'peso' ? 'selected' : ''}>Traz o peso em gramas</option><option value="preco" ${balanca === 'preco' ? 'selected' : ''}>Traz o preço em centavos</option></select>
        <div class="linha-btns"><button class="btn" data-acao="salvarGeral">Salvar</button></div></div>
      <div class="cartao"><h2 style="margin-top:0">IA da contagem por foto</h2><p class="sub">Usa o Google Gemini com a chave do próprio mercado (criada em aistudio.google.com). A chave fica só neste aparelho. Cobrança por uso, direto na conta Google do mercado.</p>
        <label>Chave da API</label><input id="ia-chave" type="password" value="${esc(cfg.chave)}" autocomplete="off">
        <label>Modelo</label><input id="ia-modelo" value="${esc(cfg.modelo)}">
        <div class="linha-btns"><button class="btn" data-acao="salvarIA">Salvar IA</button></div></div>
      <div class="cartao"><h2 style="margin-top:0">Backup</h2><p class="sub">Exporta tudo (produtos, movimentações, vendas, fotos, auditoria) num arquivo. Restaurar só acrescenta o que falta: nunca apaga nada.</p>
        <div class="linha-btns"><button class="btn prim" data-acao="exportar">Exportar backup</button><button class="btn" data-acao="importar">Restaurar backup</button></div>
        <div class="linha-btns"><button class="btn" data-acao="integridade">Conferir integridade do estoque</button></div></div>` : ''}
      <p class="sub">Mercado Connect · versão ${esc(versao)} · banco v${window.MCDB.VERSAO} · aparelho ${esc(MC.aparelho.slice(0, 8))}</p>
      <p class="sub">Esta versão guarda os dados neste aparelho. A sincronização na nuvem entre vários celulares entra na próxima etapa.</p>`, {
      voltar: () => ir('mais'),
      salvarGeral: async () => { await MC.setConfig('mercado', $('#mercado').value.trim()); await MC.setConfig('balanca', $('#balanca').value); aviso('Salvo', 'ok'); },
      salvarIA: async () => { await MC.setConfig('ia-chave', $('#ia-chave').value.trim()); await MC.setConfig('ia-modelo', $('#ia-modelo').value.trim() || MCIA.MODELO_PADRAO); aviso('IA configurada', 'ok'); },
      exportar: async () => {
        const dados = await MC.exportar();
        const texto = JSON.stringify(dados);
        const nome = `mercado-connect-backup-${MC.diaDe()}.json`;
        const P = window.Capacitor && window.Capacitor.Plugins;
        if (P && P.Filesystem && P.Share && window.Capacitor.isNativePlatform()) {
          const w = await P.Filesystem.writeFile({ path: nome, data: texto, directory: 'CACHE', encoding: 'utf8' });
          await P.Share.share({ title: 'Backup Mercado Connect', files: [w.uri] });
        } else {
          const a = document.createElement('a');
          a.href = URL.createObjectURL(new Blob([texto], { type: 'application/json' }));
          a.download = nome; a.click();
        }
        aviso(`Backup com ${dados.lojas.movimentacoes.length} movimentações gerado`, 'ok');
      },
      importar: () => {
        const inp = document.createElement('input');
        inp.type = 'file'; inp.accept = 'application/json,.json';
        inp.onchange = () => tentar(async () => {
          const texto = await inp.files[0].text();
          const n = await MC.importar(JSON.parse(texto));
          deps = Object.fromEntries((await MC.departamentos()).map((d) => [d.id, d]));
          aviso(`${n} registros restaurados`, 'ok');
        });
        inp.click();
      },
      integridade: async () => {
        const r = await MC.verificarIntegridade();
        await confirmar(r.erros.length ? `Atenção: ${r.erros.length} saldo(s) não batem com as movimentações. Restaure um backup ou fale com o suporte.` : `Tudo certo: os saldos batem com as ${r.movimentacoes} movimentações registradas.`, 'OK');
      },
    });
    $('#tema').onchange = async () => { await MC.setConfig('tema', $('#tema').value); aplicarTema(); };
  }

  const SUBTELAS = {
    inventario: telaInventario, foto: telaFoto, reposicao: telaReposicao, validade: telaValidade, perdas: telaPerdas,
    compras: telaCompras, fornecedores: telaFornecedores, financeiro: telaFinanceiro, perguntas: telaPerguntas,
    equipe: telaEquipe, departamentos: telaDepartamentos, historico: telaHistorico, ajustes: telaAjustes,
  };

  // botão voltar do Android
  document.addEventListener('backbutton', () => { if (estado.aba === 'mais' && estado.sub) ir('mais'); else if (estado.aba !== 'painel' && MC.usuario) ir('painel'); });
  try {
    const App = window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.App;
    if (App && App.addListener) App.addListener('backButton', () => { if (estado.aba === 'mais' && estado.sub) ir('mais'); else if (MC.usuario && estado.aba !== 'painel') ir('painel'); else if (App.minimizeApp) App.minimizeApp(); });
  } catch (e) { /* fora do Android */ }

  // ---------- partida ----------
  (async () => {
    try {
      const r = await MC.iniciar();
      await aplicarTema();
      if (navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {});
      if (!r.temUsuarios) telaBoasVindas(); else telaLogin();
    } catch (e) {
      conteudo.innerHTML = `<div class="cartao"><b>Erro ao abrir o banco de dados.</b><p>${esc(e.message || e)}</p></div>`;
    }
  })();
  window.MCTELAS = { ir };
})();
