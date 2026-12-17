/* MERCADO CONNECT · regras de negócio
 *
 * Estoque = soma das movimentações. Nenhuma função altera ou apaga uma movimentação:
 * corrigir é lançar um estorno. Quantidades em milésimos (1 un = 1000, 1 kg = 1000 g)
 * e dinheiro em centavos, sempre inteiros.
 */
(function () {
  const { transacao, pedido, ler, todos, porIndice, gravar } = window.MCDB;

  // ---------- utilidades ----------
  const uuid = () => (crypto.randomUUID ? crypto.randomUUID()
    : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
      const r = (Math.random() * 16) | 0; return (c === 'x' ? r : (r & 3) | 8).toString(16);
    }));
  const agora = () => new Date().toISOString();
  const diaDe = (d) => {
    const x = d ? new Date(d) : new Date();
    return `${x.getFullYear()}-${String(x.getMonth() + 1).padStart(2, '0')}-${String(x.getDate()).padStart(2, '0')}`;
  };
  const Q = (n) => Math.round(Number(n || 0) * 1000);       // quantidade digitada → milésimos
  const C = (n) => Math.round(Number(String(n || 0).replace(',', '.')) * 100); // reais → centavos
  const qtdTexto = (m, un) => {
    const v = m / 1000;
    if (un === 'KG') return v.toLocaleString('pt-BR', { minimumFractionDigits: 3, maximumFractionDigits: 3 }) + ' kg';
    return v.toLocaleString('pt-BR', { maximumFractionDigits: 3 }) + (un && un !== 'UN' ? ' ' + un.toLowerCase() : '');
  };
  const reais = (c) => (c / 100).toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
  const diasAte = (iso) => Math.floor((Date.parse(iso + 'T00:00:00') - Date.parse(diaDe() + 'T00:00:00')) / 864e5);

  class ErroRegra extends Error {}
  const falhar = (msg) => { throw new ErroRegra(msg); };

  // ---------- perfis e permissões ----------
  const PERMISSOES = {
    vender: 'Vender e receber pagamento',
    cancelar_venda: 'Cancelar venda finalizada',
    cadastrar_produto: 'Cadastrar produto',
    alterar_preco: 'Alterar preço',
    inativar_produto: 'Inativar produto',
    conferir_recebimento: 'Conferir recebimento',
    aprovar_recebimento: 'Aprovar recebimento',
    contar: 'Fotografar e contar',
    pedir_reposicao: 'Pedir reposição',
    transferir: 'Repor prateleira (transferir)',
    registrar_perda: 'Registrar perda',
    aprovar_ajuste: 'Aprovar ajuste de inventário',
    ver_custo: 'Ver custo e margem',
    ver_financeiro: 'Ver financeiro',
    gerenciar_equipe: 'Gerenciar funcionários',
  };
  const tudo = Object.keys(PERMISSOES);
  const PERFIS = {
    proprietario: { nome: 'Proprietário', perms: tudo },
    gerente: { nome: 'Gerente', perms: tudo.filter((p) => p !== 'gerenciar_equipe') },
    caixa: { nome: 'Operador de caixa', perms: ['vender', 'pedir_reposicao'] },
    estoquista: { nome: 'Estoquista', perms: ['cadastrar_produto', 'conferir_recebimento', 'contar', 'pedir_reposicao', 'transferir', 'registrar_perda', 'ver_custo'] },
    acougue: { nome: 'Funcionário de açougue', perms: ['cadastrar_produto', 'conferir_recebimento', 'contar', 'pedir_reposicao', 'transferir', 'registrar_perda'] },
    hortifruti: { nome: 'Funcionário de hortifrúti', perms: ['cadastrar_produto', 'conferir_recebimento', 'contar', 'pedir_reposicao', 'transferir', 'registrar_perda'] },
    repositor: { nome: 'Repositor', perms: ['contar', 'pedir_reposicao', 'transferir'] },
    conferente: { nome: 'Conferente', perms: ['conferir_recebimento', 'contar'] },
  };

  const DEPARTAMENTOS_PADRAO = [
    ['acougue', 'Açougue', '#c0392b'], ['bebidas', 'Bebidas', '#2471a3'], ['hortifruti', 'Hortifrúti', '#27ae60'],
    ['mercearia', 'Mercearia', '#b9770e'], ['frios', 'Frios e laticínios', '#5dade2'], ['padaria', 'Padaria', '#a0522d'],
    ['congelados', 'Congelados', '#48c9b0'], ['limpeza', 'Limpeza', '#8e44ad'], ['higiene', 'Higiene pessoal', '#d35400'],
    ['descartaveis', 'Descartáveis', '#7f8c8d'], ['utilidades', 'Utilidades domésticas', '#34495e'],
  ];

  const TIPOS = {
    VENDA: 'Venda', ESTORNO: 'Estorno', DEVOLUCAO_CLIENTE: 'Devolução de cliente', RECEBIMENTO: 'Recebimento',
    DEVOLUCAO_FORNECEDOR: 'Devolução a fornecedor', TRANSFERENCIA: 'Reposição / transferência',
    CONSUMO_INTERNO: 'Consumo interno', PERDA_VALIDADE: 'Perda por validade', AVARIA: 'Avaria',
    DETERIORACAO: 'Deterioração', PERDA_OUTRA: 'Outra perda', AJUSTE_INVENTARIO: 'Ajuste de inventário',
  };
  const TIPOS_PERDA = ['PERDA_VALIDADE', 'AVARIA', 'DETERIORACAO', 'PERDA_OUTRA'];
  const LOCAIS = { deposito: 'Depósito', gondola: 'Prateleira' };

  // ---------- sessão ----------
  let usuario = null;
  let aparelho = null;

  async function hashPin(pin, sal) {
    const dados = new TextEncoder().encode(sal + ':' + pin);
    const h = await crypto.subtle.digest('SHA-256', dados);
    return Array.from(new Uint8Array(h)).map((b) => b.toString(16).padStart(2, '0')).join('');
  }

  async function iniciar() {
    let ap = await ler('config', 'aparelho');
    if (!ap) { ap = { chave: 'aparelho', valor: uuid() }; await gravar('config', ap); }
    aparelho = ap.valor;
    const deps = await todos('departamentos');
    if (!deps.length) {
      await transacao(['departamentos'], 'readwrite', async (l) => {
        for (const [id, nome, cor] of DEPARTAMENTOS_PADRAO) {
          await pedido(l.departamentos.put({ id, nome, cor, responsavelId: null, alertas: [30, 15, 7] }));
        }
      });
    }
    return { temUsuarios: (await todos('usuarios')).length > 0 };
  }

  const pode = (perm) => !!usuario && (PERFIS[usuario.perfil] || { perms: [] }).perms.includes(perm);
  function exigir(perm) {
    if (!usuario) falhar('Entre com seu usuário.');
    if (!pode(perm)) falhar(`Seu perfil não pode: ${PERMISSOES[perm] || perm}.`);
  }
  const vejoDepartamento = (depId) => !usuario || !usuario.departamentos || !usuario.departamentos.length || usuario.departamentos.includes(depId);
  function exigirDepartamento(produto) {
    if (!vejoDepartamento(produto.departamentoId)) falhar('Este produto é de outro departamento.');
  }

  function auditoria(lojas, acao, entidade, id, antes, depois) {
    return pedido(lojas.auditoria.put({
      id: uuid(), quando: agora(), usuarioId: usuario ? usuario.id : null, usuarioNome: usuario ? usuario.nome : '—',
      aparelho, acao, entidade, entidadeId: id, antes: antes || null, depois: depois || null,
    }));
  }

  // ---------- usuários ----------
  async function criarUsuario({ nome, perfil, pin, departamentos }) {
    const existentes = await todos('usuarios');
    if (existentes.length) exigir('gerenciar_equipe');
    else perfil = 'proprietario';
    nome = String(nome || '').trim();
    if (!nome) falhar('Informe o nome.');
    if (!/^\d{4,6}$/.test(String(pin || ''))) falhar('O PIN precisa ter de 4 a 6 números.');
    if (!PERFIS[perfil]) falhar('Perfil inválido.');
    const sal = uuid();
    const u = { id: uuid(), nome, perfil, sal, pinHash: await hashPin(pin, sal), departamentos: departamentos || [], ativo: true, criadoEm: agora() };
    await transacao(['usuarios', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.usuarios.put(u));
      await auditoria(l, 'criar', 'usuario', u.id, null, { nome, perfil, departamentos: u.departamentos });
    });
    if (!existentes.length) usuario = u;
    return u;
  }

  async function alterarUsuario(id, mudancas) {
    exigir('gerenciar_equipe');
    const u = await ler('usuarios', id);
    if (!u) falhar('Usuário não encontrado.');
    const antes = { perfil: u.perfil, ativo: u.ativo, departamentos: u.departamentos };
    if (mudancas.perfil && PERFIS[mudancas.perfil]) u.perfil = mudancas.perfil;
    if (typeof mudancas.ativo === 'boolean') {
      if (u.id === usuario.id && !mudancas.ativo) falhar('Você não pode desativar a si mesmo.');
      u.ativo = mudancas.ativo;
    }
    if (Array.isArray(mudancas.departamentos)) u.departamentos = mudancas.departamentos;
    if (mudancas.pin) {
      if (!/^\d{4,6}$/.test(String(mudancas.pin))) falhar('O PIN precisa ter de 4 a 6 números.');
      u.sal = uuid(); u.pinHash = await hashPin(mudancas.pin, u.sal);
    }
    await transacao(['usuarios', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.usuarios.put(u));
      await auditoria(l, 'alterar', 'usuario', u.id, antes, { perfil: u.perfil, ativo: u.ativo, departamentos: u.departamentos, pinTrocado: !!mudancas.pin });
    });
    return u;
  }

  async function entrar(id, pin) {
    const u = await ler('usuarios', id);
    if (!u || !u.ativo) falhar('Usuário inativo ou não encontrado.');
    if ((await hashPin(pin, u.sal)) !== u.pinHash) falhar('PIN incorreto.');
    usuario = u;
    await transacao(['auditoria'], 'readwrite', (l) => auditoria(l, 'entrar', 'usuario', u.id));
    return u;
  }
  const sair = () => { usuario = null; };

  // ---------- produtos ----------
  function normalizarProduto(p, antigo) {
    const r = Object.assign({}, antigo || {}, p);
    r.nome = String(r.nome || '').trim();
    if (!r.nome) falhar('Informe o nome do produto.');
    if (!r.departamentoId) falhar('Escolha o departamento.');
    r.unidade = ['UN', 'KG', 'CX', 'FD', 'L'].includes(r.unidade) ? r.unidade : 'UN';
    r.porPeso = r.unidade === 'KG';
    r.embalagens = (r.embalagens || []).map((e) => ({ ean: String(e.ean || '').replace(/\D/g, ''), fator: Math.max(1, Math.round(Number(e.fator) || 1)) }))
      .filter((e) => e.ean.length >= 8);
    r.eans = r.embalagens.map((e) => e.ean);
    for (const k of ['custo', 'preco']) r[k] = Math.max(0, Math.round(Number(r[k]) || 0));
    for (const k of ['minimo', 'maximo', 'minimoGondola']) r[k] = Math.max(0, Math.round(Number(r[k]) || 0));
    r.camadas = Math.max(1, Math.round(Number(r.camadas) || 1));
    r.prazoEntregaDias = Math.max(0, Math.round(Number(r.prazoEntregaDias) || 0));
    if (r.ativo === undefined) r.ativo = true;
    return r;
  }

  async function salvarProduto(p) {
    const antigo = p.id ? await ler('produtos', p.id) : null;
    if (!antigo) exigir('cadastrar_produto');
    const r = normalizarProduto(p, antigo);
    exigirDepartamento(r);
    if (antigo) {
      if (antigo.preco !== r.preco) exigir('alterar_preco');
      if (antigo.ativo && !r.ativo) exigir('inativar_produto');
      if (!pode('cadastrar_produto') && !pode('alterar_preco')) falhar('Seu perfil não pode alterar produtos.');
      if (antigo.custo !== r.custo && !pode('ver_custo')) r.custo = antigo.custo;
    } else {
      r.id = uuid(); r.criadoEm = agora();
      if (!r.codigo) r.codigo = String(Date.now()).slice(-7);
    }
    // EAN repetido em outro produto
    for (const ean of r.eans) {
      const outros = await porIndice('produtos', 'eans', ean);
      if (outros.some((o) => o.id !== r.id)) falhar(`O código ${ean} já está em outro produto.`);
    }
    r.alteradoEm = agora();
    await transacao(['produtos', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.produtos.put(r));
      const resumo = (x) => x && { nome: x.nome, preco: x.preco, custo: x.custo, eans: x.eans, minimo: x.minimo, ativo: x.ativo };
      await auditoria(l, antigo ? 'alterar' : 'criar', 'produto', r.id, resumo(antigo), resumo(r));
    });
    return r;
  }

  async function buscarCodigo(codigo) {
    codigo = String(codigo || '').trim();
    const digitos = codigo.replace(/\D/g, '');
    // etiqueta de balança: EAN-13 começando com 2 → 2 CCCCC VVVVVV D (código do produto com 5 dígitos + peso em gramas ou preço em centavos com 6)
    if (/^2\d{12}$/.test(digitos)) {
      const cod = digitos.slice(1, 6).replace(/^0+/, '');
      const valor = Number(digitos.slice(6, 12));
      const lista = await todos('produtos');
      const p = lista.find((x) => x.porPeso && String(x.codigo).replace(/^0+/, '') === cod);
      if (p) {
        const modo = (await ler('config', 'balanca') || { valor: 'peso' }).valor;
        if (modo === 'preco') return { produto: p, qtd: p.preco ? Math.round(valor / p.preco * 1000) : 0, balanca: true };
        return { produto: p, qtd: valor, balanca: true }; // gramas = milésimos de kg
      }
    }
    if (digitos.length >= 8) {
      const lista = await porIndice('produtos', 'eans', digitos);
      if (lista.length) {
        const p = lista[0];
        const emb = p.embalagens.find((e) => e.ean === digitos);
        return { produto: p, qtd: (emb ? emb.fator : 1) * 1000 };
      }
    }
    const porCodigo = await porIndice('produtos', 'codigo', codigo);
    if (porCodigo.length) return { produto: porCodigo[0], qtd: 1000 };
    return null;
  }

  async function listarProdutos(filtro) {
    const lista = (await todos('produtos')).filter((p) => vejoDepartamento(p.departamentoId));
    const saldos = await todos('saldos');
    const porProduto = {};
    for (const s of saldos) {
      const r = porProduto[s.produtoId] || (porProduto[s.produtoId] = { deposito: 0, gondola: 0, total: 0 });
      r[s.local] += s.qtd; r.total += s.qtd;
    }
    const f = filtro || {};
    const termo = (f.termo || '').toLowerCase();
    return lista
      .filter((p) => (f.incluirInativos || p.ativo) && (!f.departamentoId || p.departamentoId === f.departamentoId))
      .filter((p) => !termo || p.nome.toLowerCase().includes(termo) || p.eans.some((e) => e.includes(termo)) || String(p.codigo).includes(termo))
      .map((p) => Object.assign({}, p, { saldo: porProduto[p.id] || { deposito: 0, gondola: 0, total: 0 } }))
      .sort((a, b) => a.nome.localeCompare(b.nome, 'pt-BR'));
  }

  // ---------- movimentações (o coração) ----------
  /* Grava uma movimentação e atualiza o saldo na MESMA transação.
   * m: { produtoId, qtd (milésimos, + entra / − sai), local, loteId, tipo, docId, docTipo, motivo, custo, estornaId } */
  async function lancar(l, m) {
    if (!TIPOS[m.tipo]) falhar('Tipo de movimentação inválido.');
    if (!LOCAIS[m.local]) falhar('Local inválido.');
    if (!Number.isInteger(m.qtd) || m.qtd === 0) falhar('Quantidade inválida.');
    const mov = {
      id: m.id || uuid(), produtoId: m.produtoId, qtd: m.qtd, local: m.local, loteId: m.loteId || '',
      tipo: m.tipo, docId: m.docId || null, docTipo: m.docTipo || null, motivo: m.motivo || '',
      custo: Math.round(m.custo || 0), quando: agora(), dia: diaDe(),
      usuarioId: usuario ? usuario.id : null, usuarioNome: usuario ? usuario.nome : '—', aparelho,
    };
    if (m.estornaId) mov.estornaId = m.estornaId;
    await pedido(l.movimentacoes.add(mov)); // add: falha se o id já existir (não duplica)
    const chave = `${mov.produtoId}|${mov.local}|${mov.loteId}`;
    const s = (await pedido(l.saldos.get(chave))) || { id: chave, produtoId: mov.produtoId, local: mov.local, loteId: mov.loteId, qtd: 0 };
    s.qtd += mov.qtd;
    await pedido(l.saldos.put(s));
    return mov;
  }
  const LOJAS_MOV = ['movimentacoes', 'saldos', 'auditoria'];

  /* Escolhe de quais lotes sai a quantidade: validade mais próxima primeiro. */
  async function alocarSaida(l, produtoId, local, qtd) {
    const saldos = (await pedido(l.saldos.index('produtoId').getAll(produtoId))).filter((s) => s.local === local && s.qtd > 0);
    const lotes = {};
    for (const s of saldos) if (s.loteId) lotes[s.loteId] = await pedido(l.lotes.get(s.loteId));
    saldos.sort((a, b) => {
      const va = a.loteId && lotes[a.loteId] ? lotes[a.loteId].validade || '9999' : '9999';
      const vb = b.loteId && lotes[b.loteId] ? lotes[b.loteId].validade || '9999' : '9999';
      return va.localeCompare(vb);
    });
    const partes = []; let resta = qtd;
    for (const s of saldos) {
      if (resta <= 0) break;
      const tira = Math.min(resta, s.qtd);
      partes.push({ loteId: s.loteId, qtd: tira }); resta -= tira;
    }
    if (resta > 0) partes.push({ loteId: '', qtd: resta }); // estoque fica negativo e aparece como divergência
    return partes;
  }

  async function saldoDe(produtoId) {
    const lista = await porIndice('saldos', 'produtoId', produtoId);
    const r = { deposito: 0, gondola: 0, total: 0, lotes: {} };
    for (const s of lista) { r[s.local] += s.qtd; r.total += s.qtd; if (s.loteId) r.lotes[s.loteId] = (r.lotes[s.loteId] || 0) + s.qtd; }
    return r;
  }

  // ---------- caixa ----------
  async function sessaoAberta() {
    const id = (await ler('config', 'sessaoAtual') || {}).valor;
    return id ? ler('sessoes', id) : null;
  }
  async function abrirCaixa(fundoCentavos) {
    exigir('vender');
    if (await sessaoAberta()) falhar('Já existe um caixa aberto.');
    const s = { id: uuid(), abertaEm: agora(), abertaPor: usuario.id, operador: usuario.nome, fundo: Math.max(0, Math.round(fundoCentavos || 0)), status: 'aberta' };
    await transacao(['sessoes', 'config', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.sessoes.put(s));
      await pedido(l.config.put({ chave: 'sessaoAtual', valor: s.id }));
      await auditoria(l, 'abrir', 'caixa', s.id, null, { fundo: s.fundo });
    });
    return s;
  }
  async function resumoSessao(id) {
    const vendas = (await todos('vendas')).filter((v) => v.sessaoId === id);
    const r = { vendas: 0, canceladas: 0, total: 0, porForma: {} };
    for (const v of vendas) {
      if (v.status === 'cancelada') { r.canceladas++; continue; }
      r.vendas++; r.total += v.total - (v.devolvido || 0);
      for (const p of v.pagamentos) r.porForma[p.forma] = (r.porForma[p.forma] || 0) + p.valor - (p.forma === 'dinheiro' ? v.troco || 0 : 0);
      if (v.devolvido) r.porForma.dinheiro = (r.porForma.dinheiro || 0) - v.devolvido;
    }
    return r;
  }
  async function fecharCaixa(contadoCentavos) {
    exigir('vender');
    const s = await sessaoAberta();
    if (!s) falhar('Nenhum caixa aberto.');
    const r = await resumoSessao(s.id);
    s.status = 'fechada'; s.fechadaEm = agora(); s.fechadaPor = usuario.nome;
    s.esperadoDinheiro = s.fundo + (r.porForma.dinheiro || 0);
    s.contado = Math.round(contadoCentavos || 0);
    s.diferenca = s.contado - s.esperadoDinheiro;
    s.resumo = r;
    await transacao(['sessoes', 'config', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.sessoes.put(s));
      await pedido(l.config.delete('sessaoAtual'));
      await auditoria(l, 'fechar', 'caixa', s.id, null, { contado: s.contado, esperado: s.esperadoDinheiro, diferenca: s.diferenca });
    });
    return s;
  }

  /* venda: { id?, itens: [{produtoId, qtd, preco}], pagamentos: [{forma, valor}], desconto } */
  async function finalizarVenda(venda) {
    exigir('vender');
    const sessao = await sessaoAberta();
    if (!sessao) falhar('Abra o caixa antes de vender.');
    const itens = (venda.itens || []).filter((i) => i.qtd > 0);
    if (!itens.length) falhar('Nenhum item na venda.');
    const produtos = {};
    for (const i of itens) {
      const p = await ler('produtos', i.produtoId);
      if (!p || !p.ativo) falhar('Produto inválido na venda.');
      produtos[p.id] = p;
    }
    const linhas = itens.map((i) => {
      const p = produtos[i.produtoId];
      const preco = Number.isInteger(i.preco) ? i.preco : p.preco;
      return { produtoId: p.id, nome: p.nome, unidade: p.unidade, qtd: i.qtd, preco, custo: p.custo, total: Math.round(preco * i.qtd / 1000) };
    });
    const bruto = linhas.reduce((a, x) => a + x.total, 0);
    const desconto = Math.max(0, Math.min(bruto, Math.round(venda.desconto || 0)));
    const total = bruto - desconto;
    const pagamentos = (venda.pagamentos || []).filter((p) => p.valor > 0).map((p) => ({ forma: p.forma, valor: Math.round(p.valor) }));
    const pago = pagamentos.reduce((a, p) => a + p.valor, 0);
    if (pago < total) falhar(`Falta receber ${reais(total - pago)}.`);
    const troco = pago - total;
    if (troco > 0 && !pagamentos.some((p) => p.forma === 'dinheiro')) falhar('Troco só com pagamento em dinheiro.');
    const v = {
      id: venda.id || uuid(), sessaoId: sessao.id, numero: Date.now() % 1000000, status: 'finalizada',
      itens: linhas, bruto, desconto, total, pagamentos, troco, devolvido: 0,
      quando: agora(), dia: diaDe(), operadorId: usuario.id, operador: usuario.nome,
    };
    await transacao(['vendas', 'lotes', ...LOJAS_MOV], 'readwrite', async (l) => {
      if (await pedido(l.vendas.get(v.id))) falhar('Esta venda já foi registrada.');
      await pedido(l.vendas.add(v));
      for (const it of linhas) {
        const partes = await alocarSaida(l, it.produtoId, 'gondola', it.qtd);
        for (const pt of partes) {
          await lancar(l, { produtoId: it.produtoId, qtd: -pt.qtd, local: 'gondola', loteId: pt.loteId, tipo: 'VENDA', docId: v.id, docTipo: 'venda', custo: it.custo });
        }
      }
      await auditoria(l, 'vender', 'venda', v.id, null, { total, itens: linhas.length });
    });
    return v;
  }

  async function cancelarVenda(vendaId, motivo) {
    exigir('cancelar_venda');
    if (!String(motivo || '').trim()) falhar('Informe o motivo do cancelamento.');
    return transacao(['vendas', ...LOJAS_MOV], 'readwrite', async (l) => {
      const v = await pedido(l.vendas.get(vendaId));
      if (!v) falhar('Venda não encontrada.');
      if (v.status === 'cancelada') falhar('Esta venda já foi cancelada.');
      if (v.devolvido) falhar('Venda com devolução: use devolução para o restante.');
      const movs = (await pedido(l.movimentacoes.index('docId').getAll(vendaId))).filter((m) => m.tipo === 'VENDA');
      for (const m of movs) {
        await lancar(l, { produtoId: m.produtoId, qtd: -m.qtd, local: m.local, loteId: m.loteId, tipo: 'ESTORNO', docId: v.id, docTipo: 'venda', custo: m.custo, motivo, estornaId: m.id });
      }
      v.status = 'cancelada'; v.canceladaEm = agora(); v.canceladaPor = usuario.nome; v.motivoCancelamento = motivo;
      await pedido(l.vendas.put(v));
      await auditoria(l, 'cancelar', 'venda', v.id, { status: 'finalizada' }, { status: 'cancelada', motivo });
      return v;
    });
  }

  /* devolução parcial: itens [{produtoId, qtd}], destino 'gondola' (volta) ou 'perda' */
  async function devolverItens(vendaId, itens, destino, motivo) {
    exigir('cancelar_venda');
    return transacao(['vendas', 'lotes', ...LOJAS_MOV], 'readwrite', async (l) => {
      const v = await pedido(l.vendas.get(vendaId));
      if (!v || v.status === 'cancelada') falhar('Venda não encontrada ou cancelada.');
      v.devolucoes = v.devolucoes || [];
      let valor = 0;
      for (const d of itens) {
        const linha = v.itens.find((x) => x.produtoId === d.produtoId);
        if (!linha) falhar('Item não está na venda.');
        const jaDev = v.devolucoes.filter((x) => x.produtoId === d.produtoId).reduce((a, x) => a + x.qtd, 0);
        if (d.qtd <= 0 || d.qtd + jaDev > linha.qtd) falhar(`Quantidade maior que a vendida: ${linha.nome}.`);
        const docId = v.id;
        await lancar(l, { produtoId: d.produtoId, qtd: d.qtd, local: 'gondola', tipo: 'DEVOLUCAO_CLIENTE', docId, docTipo: 'venda', custo: linha.custo, motivo });
        if (destino === 'perda') {
          await lancar(l, { produtoId: d.produtoId, qtd: -d.qtd, local: 'gondola', tipo: 'AVARIA', docId, docTipo: 'venda', custo: linha.custo, motivo: 'Devolvido avariado: ' + (motivo || '') });
        }
        const val = Math.round(linha.preco * d.qtd / 1000);
        valor += val;
        v.devolucoes.push({ produtoId: d.produtoId, qtd: d.qtd, valor: val, destino, quando: agora(), por: usuario.nome });
      }
      v.devolvido = (v.devolvido || 0) + valor;
      await pedido(l.vendas.put(v));
      await auditoria(l, 'devolver', 'venda', v.id, null, { valor, destino, motivo });
      return v;
    });
  }

  // ---------- fornecedores ----------
  async function salvarFornecedor(f) {
    exigir('conferir_recebimento');
    const antigo = f.id ? await ler('fornecedores', f.id) : null;
    const r = Object.assign({}, antigo || {}, f);
    r.nome = String(r.nome || '').trim();
    if (!r.nome) falhar('Informe o nome do fornecedor.');
    r.cnpj = String(r.cnpj || '').replace(/\D/g, '');
    r.prazoEntregaDias = Math.max(0, Math.round(Number(r.prazoEntregaDias) || 0));
    if (!r.id) { r.id = uuid(); r.criadoEm = agora(); }
    await transacao(['fornecedores', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.fornecedores.put(r));
      await auditoria(l, antigo ? 'alterar' : 'criar', 'fornecedor', r.id, antigo && { nome: antigo.nome }, { nome: r.nome, cnpj: r.cnpj });
    });
    return r;
  }

  // ---------- recebimento ----------
  /* rec: { id?, fornecedorId, notaNumero, fotos:[ids], itens:[{produtoId, pedida, recebida, avariada, custo, lote, validade}] } */
  async function salvarRecebimento(rec) {
    exigir('conferir_recebimento');
    const antigo = rec.id ? await ler('recebimentos', rec.id) : null;
    if (antigo && antigo.status !== 'conferencia') falhar('Recebimento já foi fechado.');
    const r = Object.assign({}, antigo || {}, rec);
    if (!r.fornecedorId) falhar('Escolha o fornecedor.');
    r.itens = (r.itens || []).map((i) => ({
      produtoId: i.produtoId, nome: i.nome, pedida: Math.max(0, Math.round(i.pedida || 0)),
      recebida: Math.max(0, Math.round(i.recebida || 0)), avariada: Math.max(0, Math.round(i.avariada || 0)),
      custo: Math.max(0, Math.round(i.custo || 0)), lote: String(i.lote || '').trim(), validade: i.validade || '',
    }));
    if (!r.id) { r.id = uuid(); r.criadoEm = agora(); r.status = 'conferencia'; r.conferente = usuario.nome; }
    r.alteradoEm = agora();
    await transacao(['recebimentos', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.recebimentos.put(r));
      await auditoria(l, antigo ? 'alterar' : 'criar', 'recebimento', r.id, null, { itens: r.itens.length, nota: r.notaNumero || '' });
    });
    return r;
  }

  function divergencias(rec) {
    return rec.itens.map((i) => {
      const boa = i.recebida - i.avariada;
      let situacao = 'ok';
      if (i.pedida && i.recebida < i.pedida) situacao = 'faltou';
      else if (i.pedida && i.recebida > i.pedida) situacao = 'sobrou';
      if (i.avariada) situacao += '+avaria';
      return Object.assign({}, i, { boa, situacao });
    });
  }

  async function aprovarRecebimento(id) {
    exigir('aprovar_recebimento');
    return transacao(['recebimentos', 'produtos', 'lotes', ...LOJAS_MOV], 'readwrite', async (l) => {
      const r = await pedido(l.recebimentos.get(id));
      if (!r) falhar('Recebimento não encontrado.');
      if (r.status !== 'conferencia') falhar('Este recebimento já foi fechado.');
      if (!r.itens.length) falhar('Recebimento sem itens.');
      for (const i of r.itens) {
        const boa = i.recebida - i.avariada;
        if (boa < 0) falhar('Avariada maior que recebida.');
        const p = await pedido(l.produtos.get(i.produtoId));
        if (!p) falhar('Produto do recebimento não existe mais.');
        if (boa > 0) {
          // custo médio ponderado
          const saldos = await pedido(l.saldos.index('produtoId').getAll(p.id));
          const atual = Math.max(0, saldos.reduce((a, s) => a + s.qtd, 0));
          const custo = i.custo || p.custo;
          const antesCusto = p.custo;
          p.custo = atual + boa > 0 ? Math.round((atual * p.custo + boa * custo) / (atual + boa)) : custo;
          p.ultimoCusto = custo; p.fornecedorId = r.fornecedorId;
          await pedido(l.produtos.put(p));
          let loteId = '';
          if (i.lote || i.validade) {
            loteId = uuid();
            await pedido(l.lotes.put({ id: loteId, produtoId: p.id, codigo: i.lote, validade: i.validade, entrada: diaDe(), custo, recebimentoId: r.id }));
          }
          await lancar(l, { produtoId: p.id, qtd: boa, local: 'deposito', loteId, tipo: 'RECEBIMENTO', docId: r.id, docTipo: 'recebimento', custo });
          if (antesCusto !== p.custo) await auditoria(l, 'custo_medio', 'produto', p.id, { custo: antesCusto }, { custo: p.custo });
        }
      }
      r.status = 'aprovado'; r.aprovadoEm = agora(); r.aprovador = usuario.nome;
      r.valorTotal = r.itens.reduce((a, i) => a + Math.round((i.recebida - i.avariada) * i.custo / 1000), 0);
      r.contaPagar = { valor: r.valorTotal, vencimento: r.vencimento || '', pago: false };
      await pedido(l.recebimentos.put(r));
      await auditoria(l, 'aprovar', 'recebimento', r.id, { status: 'conferencia' }, { status: 'aprovado', valor: r.valorTotal });
      return r;
    });
  }

  async function recusarRecebimento(id, motivo) {
    exigir('aprovar_recebimento');
    const r = await ler('recebimentos', id);
    if (!r || r.status !== 'conferencia') falhar('Recebimento não está em conferência.');
    r.status = 'recusado'; r.motivo = motivo || ''; r.aprovador = usuario.nome; r.fechadoEm = agora();
    await transacao(['recebimentos', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.recebimentos.put(r));
      await auditoria(l, 'recusar', 'recebimento', r.id, null, { motivo });
    });
    return r;
  }

  async function pagarConta(recebimentoId) {
    exigir('ver_financeiro');
    const r = await ler('recebimentos', recebimentoId);
    if (!r || !r.contaPagar) falhar('Conta não encontrada.');
    r.contaPagar.pago = true; r.contaPagar.pagoEm = diaDe();
    await transacao(['recebimentos', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.recebimentos.put(r));
      await auditoria(l, 'pagar', 'conta', r.id, null, { valor: r.contaPagar.valor });
    });
  }

  // ---------- perdas, consumo e reposição ----------
  async function registrarSaida({ produtoId, qtd, tipo, local, motivo }) {
    if (!TIPOS_PERDA.includes(tipo) && tipo !== 'CONSUMO_INTERNO' && tipo !== 'DEVOLUCAO_FORNECEDOR') falhar('Tipo inválido.');
    exigir('registrar_perda');
    if (!(qtd > 0)) falhar('Informe a quantidade.');
    const p = await ler('produtos', produtoId);
    if (!p) falhar('Produto não encontrado.');
    exigirDepartamento(p);
    const docId = uuid();
    await transacao(['lotes', ...LOJAS_MOV], 'readwrite', async (l) => {
      const partes = await alocarSaida(l, produtoId, local || 'gondola', qtd);
      for (const pt of partes) await lancar(l, { produtoId, qtd: -pt.qtd, local: local || 'gondola', loteId: pt.loteId, tipo, docId, docTipo: 'saida', custo: p.custo, motivo });
      await auditoria(l, 'saida', 'produto', produtoId, null, { tipo, qtd, motivo });
    });
    return docId;
  }

  async function transferir(produtoId, qtd, de, para) {
    exigir('transferir');
    if (!(qtd > 0)) falhar('Informe a quantidade.');
    if (!LOCAIS[de] || !LOCAIS[para] || de === para) falhar('Locais inválidos.');
    const p = await ler('produtos', produtoId);
    if (!p) falhar('Produto não encontrado.');
    exigirDepartamento(p);
    const docId = uuid();
    await transacao(['lotes', 'tarefas', ...LOJAS_MOV], 'readwrite', async (l) => {
      const partes = await alocarSaida(l, produtoId, de, qtd);
      for (const pt of partes) {
        await lancar(l, { produtoId, qtd: -pt.qtd, local: de, loteId: pt.loteId, tipo: 'TRANSFERENCIA', docId, docTipo: 'transferencia', custo: p.custo });
        await lancar(l, { produtoId, qtd: pt.qtd, local: para, loteId: pt.loteId, tipo: 'TRANSFERENCIA', docId, docTipo: 'transferencia', custo: p.custo });
      }
      // fecha pedidos de reposição abertos deste produto
      const tarefas = await pedido(l.tarefas.getAll());
      for (const t of tarefas) if (t.produtoId === produtoId && t.status === 'aberta' && para === 'gondola') {
        t.status = 'feita'; t.feitaPor = usuario.nome; t.feitaEm = agora(); await pedido(l.tarefas.put(t));
      }
      await auditoria(l, 'transferir', 'produto', produtoId, null, { qtd, de, para });
    });
    return docId;
  }

  async function pedirReposicao(produtoId, qtd, origem) {
    exigir('pedir_reposicao');
    const t = { id: uuid(), produtoId, qtd: Math.round(qtd || 0), origem: origem || 'pedido', status: 'aberta', pedidoPor: usuario.nome, quando: agora() };
    await gravar('tarefas', t);
    return t;
  }

  // ---------- contagem e inventário ----------
  /* c: { modo: manual|codigo|foto, local, departamentoId, fotos:[], itens:[{produtoId, contado, sistema, confianca, origem}] } */
  async function salvarContagem(c) {
    exigir('contar');
    if (!LOCAIS[c.local]) falhar('Escolha o local contado.');
    const itens = [];
    for (const i of c.itens || []) {
      if (!i.produtoId) falhar('Há item sem produto: escolha o produto ou remova a linha.');
      const s = await saldoDe(i.produtoId);
      itens.push({
        produtoId: i.produtoId, nome: i.nome, contado: Math.max(0, Math.round(i.contado || 0)), sistema: s[c.local],
        confianca: i.confianca == null ? null : Number(i.confianca), origem: i.origem || 'manual', corrigido: !!i.corrigido,
      });
    }
    if (!itens.length) falhar('Nenhum item contado.');
    const r = {
      id: uuid(), modo: c.modo || 'manual', local: c.local, departamentoId: c.departamentoId || null, fotos: c.fotos || [],
      itens, status: 'pendente', quando: agora(), responsavel: usuario.nome, responsavelId: usuario.id, modelo: c.modelo || null,
    };
    await transacao(['contagens', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.contagens.put(r));
      await auditoria(l, 'contar', 'contagem', r.id, null, { modo: r.modo, itens: itens.length, local: r.local });
    });
    return r;
  }

  async function aprovarContagem(id) {
    exigir('aprovar_ajuste');
    return transacao(['contagens', 'produtos', ...LOJAS_MOV], 'readwrite', async (l) => {
      const c = await pedido(l.contagens.get(id));
      if (!c || c.status !== 'pendente') falhar('Contagem não está pendente.');
      for (const i of c.itens) {
        const dif = i.contado - i.sistema;
        if (!dif) continue;
        const p = await pedido(l.produtos.get(i.produtoId));
        await lancar(l, { produtoId: i.produtoId, qtd: dif, local: c.local, tipo: 'AJUSTE_INVENTARIO', docId: c.id, docTipo: 'contagem', custo: p ? p.custo : 0, motivo: `Contagem ${c.modo}` });
      }
      c.status = 'aprovada'; c.aprovador = usuario.nome; c.aprovadaEm = agora();
      await pedido(l.contagens.put(c));
      await auditoria(l, 'aprovar', 'contagem', c.id, { status: 'pendente' }, { status: 'aprovada' });
      return c;
    });
  }
  async function recusarContagem(id) {
    exigir('aprovar_ajuste');
    const c = await ler('contagens', id);
    if (!c || c.status !== 'pendente') falhar('Contagem não está pendente.');
    c.status = 'recusada'; c.aprovador = usuario.nome;
    await transacao(['contagens', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.contagens.put(c));
      await auditoria(l, 'recusar', 'contagem', c.id, null, null);
    });
  }

  // ---------- fotos ----------
  async function salvarFoto(dataUrl, tipo) {
    const f = { id: uuid(), tipo, dataUrl, quando: agora(), por: usuario ? usuario.nome : '—' };
    await gravar('fotos', f);
    return f.id;
  }

  // ---------- despesas ----------
  async function lancarDespesa({ descricao, categoria, valor, dia }) {
    exigir('ver_financeiro');
    if (!(valor > 0)) falhar('Informe o valor.');
    const d = { id: uuid(), descricao: String(descricao || '').trim() || categoria, categoria: categoria || 'Outras', valor: Math.round(valor), dia: dia || diaDe(), por: usuario.nome, quando: agora() };
    await transacao(['despesas', 'auditoria'], 'readwrite', async (l) => {
      await pedido(l.despesas.put(d));
      await auditoria(l, 'criar', 'despesa', d.id, null, { valor: d.valor, categoria: d.categoria });
    });
    return d;
  }

  // ---------- relatórios ----------
  async function movimentosPeriodo(de, ate) {
    const movs = await todos('movimentacoes');
    return movs.filter((m) => m.dia >= de && m.dia <= ate);
  }

  async function financeiro(de, ate) {
    const vendas = (await todos('vendas')).filter((v) => v.dia >= de && v.dia <= ate && v.status !== 'cancelada');
    const movs = await movimentosPeriodo(de, ate);
    const despesas = (await todos('despesas')).filter((d) => d.dia >= de && d.dia <= ate);
    const recebs = (await todos('recebimentos')).filter((r) => r.status === 'aprovado' && (r.aprovadoEm || '').slice(0, 10) >= de && (r.aprovadoEm || '').slice(0, 10) <= ate);
    const produtos = Object.fromEntries((await todos('produtos')).map((p) => [p.id, p]));
    const deps = Object.fromEntries((await todos('departamentos')).map((d) => [d.id, d]));
    let faturamento = 0, cmv = 0;
    const porDep = {}, porProd = {};
    for (const v of vendas) {
      faturamento += v.total - (v.devolvido || 0);
      const fator = v.bruto ? (v.total / v.bruto) : 1; // rateia o desconto
      for (const it of v.itens) {
        const dev = (v.devolucoes || []).filter((d) => d.produtoId === it.produtoId).reduce((a, d) => a + d.qtd, 0);
        const qtd = it.qtd - dev;
        const receita = Math.round(it.preco * qtd / 1000 * fator);
        const custo = Math.round(it.custo * qtd / 1000);
        cmv += custo;
        const p = produtos[it.produtoId] || {};
        const dep = p.departamentoId || '—';
        const d = porDep[dep] || (porDep[dep] = { nome: deps[dep] ? deps[dep].nome : dep, receita: 0, custo: 0, perdas: 0 });
        d.receita += receita; d.custo += custo;
        const pp = porProd[it.produtoId] || (porProd[it.produtoId] = { nome: it.nome, unidade: it.unidade, qtd: 0, receita: 0, custo: 0 });
        pp.qtd += qtd; pp.receita += receita; pp.custo += custo;
      }
    }
    let perdas = 0;
    for (const m of movs) if (TIPOS_PERDA.includes(m.tipo) || m.tipo === 'CONSUMO_INTERNO') {
      const val = Math.round(-m.qtd * m.custo / 1000);
      perdas += val;
      const p = produtos[m.produtoId] || {};
      const dep = p.departamentoId || '—';
      const d = porDep[dep] || (porDep[dep] = { nome: deps[dep] ? deps[dep].nome : dep, receita: 0, custo: 0, perdas: 0 });
      d.perdas += val;
    }
    const totalDespesas = despesas.reduce((a, d) => a + d.valor, 0);
    const compras = recebs.reduce((a, r) => a + (r.valorTotal || 0), 0);
    const lucroBruto = faturamento - cmv;
    const todosRecebs = await todos('recebimentos');
    const contasPagar = todosRecebs.filter((r) => r.contaPagar && !r.contaPagar.pago)
      .map((r) => ({ id: r.id, valor: r.contaPagar.valor, vencimento: r.contaPagar.vencimento, nota: r.notaNumero || '' }));
    return {
      faturamento, cmv, lucroBruto, margemBruta: faturamento ? lucroBruto / faturamento : 0,
      perdas, despesas: totalDespesas, lucroLiquido: lucroBruto - perdas - totalDespesas,
      compras, vendas: vendas.length, porDepartamento: porDep, porProduto: porProd, listaDespesas: despesas, contasPagar,
    };
  }

  async function painel() {
    const hoje = diaDe();
    const produtos = await listarProdutos();
    const lotes = await todos('lotes');
    const saldos = await todos('saldos');
    const fin = await financeiro(hoje, hoje);
    const movsHoje = await movimentosPeriodo(hoje, hoje);
    const valorEstoque = produtos.reduce((a, p) => a + Math.max(0, p.saldo.total) * p.custo / 1000, 0);
    const baixo = produtos.filter((p) => p.minimo && p.saldo.total > 0 && p.saldo.total < p.minimo);
    const esgotados = produtos.filter((p) => p.saldo.total <= 0);
    const val = await validade();
    // parados: com estoque e sem venda nos últimos 30 dias
    const desde = diaDe(Date.now() - 30 * 864e5);
    const vendidos30 = new Set((await movimentosPeriodo(desde, hoje)).filter((m) => m.tipo === 'VENDA').map((m) => m.produtoId));
    const parados = produtos.filter((p) => p.saldo.total > 0 && !vendidos30.has(p.id));
    const maisVendidos = Object.values(fin.porProduto).sort((a, b) => b.receita - a.receita).slice(0, 5);
    // vendas dos últimos 7 dias
    const vendas = await todos('vendas');
    const semana = [];
    for (let i = 6; i >= 0; i--) {
      const d = diaDe(Date.now() - i * 864e5);
      semana.push({ dia: d, total: vendas.filter((v) => v.dia === d && v.status !== 'cancelada').reduce((a, v) => a + v.total - (v.devolvido || 0), 0) });
    }
    const rep = await reposicao();
    void lotes; void saldos;
    return {
      valorEstoque: Math.round(valorEstoque), produtos: produtos.length, faturamentoHoje: fin.faturamento, vendasHoje: fin.vendas,
      itensVendidosHoje: Object.values(fin.porProduto).reduce((a, p) => a + p.qtd, 0),
      entradasHoje: movsHoje.filter((m) => m.qtd > 0 && m.tipo === 'RECEBIMENTO').length,
      saidasHoje: movsHoje.filter((m) => m.qtd < 0 && m.tipo !== 'TRANSFERENCIA').length,
      perdasHoje: fin.perdas, baixo, esgotados, vencendo: val.filter((x) => x.dias >= 0), vencidos: val.filter((x) => x.dias < 0),
      parados, maisVendidos, semana, reposicao: rep,
    };
  }

  async function validade() {
    const lotes = await todos('lotes');
    const saldos = await todos('saldos');
    const produtos = Object.fromEntries((await todos('produtos')).map((p) => [p.id, p]));
    const deps = Object.fromEntries((await todos('departamentos')).map((d) => [d.id, d]));
    const qtdLote = {};
    for (const s of saldos) if (s.loteId) qtdLote[s.loteId] = (qtdLote[s.loteId] || 0) + s.qtd;
    const r = [];
    for (const l of lotes) {
      const q = qtdLote[l.id] || 0;
      if (q <= 0 || !l.validade) continue;
      const p = produtos[l.produtoId];
      if (!p || !vejoDepartamento(p.departamentoId)) continue;
      const alertas = (deps[p.departamentoId] || {}).alertas || [30, 15, 7];
      const dias = diasAte(l.validade);
      if (dias > Math.max(...alertas)) continue;
      const faixa = dias < 0 ? 'vencido' : dias <= Math.min(...alertas) ? `até ${Math.min(...alertas)} dias` : dias <= alertas[1] ? `até ${alertas[1]} dias` : `até ${alertas[0]} dias`;
      r.push({ produto: p, lote: l, qtd: q, dias, faixa, valor: Math.round(q * p.custo / 1000) });
    }
    return r.sort((a, b) => a.dias - b.dias);
  }

  async function reposicao() {
    const produtos = await listarProdutos();
    const tarefas = (await todos('tarefas')).filter((t) => t.status === 'aberta');
    const lista = [];
    for (const p of produtos) {
      const pedidoAberto = tarefas.find((t) => t.produtoId === p.id);
      const minG = p.minimoGondola || 0;
      if (pedidoAberto || (minG && p.saldo.gondola < minG && p.saldo.deposito > 0) || (p.saldo.gondola <= 0 && p.saldo.deposito > 0)) {
        const falta = Math.max((minG || p.minimo || 1000) - p.saldo.gondola, pedidoAberto ? pedidoAberto.qtd : 0, 1000);
        lista.push({ produto: p, sugerido: Math.min(falta, Math.max(p.saldo.deposito, 0)) || falta, motivo: pedidoAberto ? `Pedido de ${pedidoAberto.pedidoPor}` : p.saldo.gondola <= 0 ? 'Prateleira vazia' : 'Abaixo do mínimo da prateleira', tarefa: pedidoAberto || null });
      }
    }
    return lista;
  }

  /* Sugestão de compra: média de venda diária dos últimos 30 dias × (prazo de entrega + 7 dias de cobertura) */
  async function sugestaoCompra() {
    const produtos = await listarProdutos();
    const hoje = diaDe();
    const movs = (await movimentosPeriodo(diaDe(Date.now() - 30 * 864e5), hoje)).filter((m) => m.tipo === 'VENDA' || (m.tipo === 'ESTORNO' && m.docTipo === 'venda'));
    const vendido = {};
    for (const m of movs) vendido[m.produtoId] = (vendido[m.produtoId] || 0) - m.qtd;
    const fornecedores = Object.fromEntries((await todos('fornecedores')).map((f) => [f.id, f]));
    const r = [];
    for (const p of produtos) {
      const mediaDia = (vendido[p.id] || 0) / 30;
      const f = fornecedores[p.fornecedorId];
      const prazo = p.prazoEntregaDias || (f ? f.prazoEntregaDias : 0) || 3;
      const necessario = Math.max(p.minimo || 0, Math.round(mediaDia * (prazo + 7)));
      const alvo = p.maximo ? Math.min(p.maximo, Math.max(necessario, p.minimo)) : necessario;
      const comprar = alvo - p.saldo.total;
      if (comprar > 0 && (p.minimo || mediaDia > 0)) r.push({ produto: p, mediaDia: Math.round(mediaDia), prazo, comprar, fornecedor: f ? f.nome : '—', valor: Math.round(comprar * (p.ultimoCusto || p.custo) / 1000) });
    }
    return r.sort((a, b) => b.valor - a.valor);
  }

  async function comparaFornecedores() {
    const recebs = (await todos('recebimentos')).filter((r) => r.status === 'aprovado');
    const forn = Object.fromEntries((await todos('fornecedores')).map((f) => [f.id, f.nome]));
    const porProduto = {};
    for (const r of recebs) for (const i of r.itens) {
      const pp = porProduto[i.produtoId] || (porProduto[i.produtoId] = { nome: i.nome, precos: {} });
      const k = forn[r.fornecedorId] || '—';
      const atual = pp.precos[k];
      if (!atual || (r.aprovadoEm > atual.quando)) pp.precos[k] = { custo: i.custo, quando: r.aprovadoEm };
    }
    return Object.values(porProduto).filter((p) => Object.keys(p.precos).length)
      .map((p) => {
        const lista = Object.entries(p.precos).map(([f, v]) => ({ fornecedor: f, custo: v.custo })).sort((a, b) => a.custo - b.custo);
        return { nome: p.nome, melhor: lista[0], lista };
      });
  }

  /* Confere se o saldo guardado bate com a soma de todas as movimentações. */
  async function verificarIntegridade() {
    const movs = await todos('movimentacoes');
    const soma = {};
    for (const m of movs) { const k = `${m.produtoId}|${m.local}|${m.loteId}`; soma[k] = (soma[k] || 0) + m.qtd; }
    const saldos = await todos('saldos');
    const erros = [];
    for (const s of saldos) if ((soma[s.id] || 0) !== s.qtd) erros.push(s.id);
    for (const k of Object.keys(soma)) if (!saldos.find((s) => s.id === k) && soma[k] !== 0) erros.push(k);
    return { movimentacoes: movs.length, saldos: saldos.length, erros };
  }

  // ---------- backup ----------
  async function exportar() {
    const nomes = await window.MCDB.lojasTodas();
    const dados = { app: 'mercado-connect', versaoBanco: window.MCDB.VERSAO, quando: agora(), lojas: {} };
    for (const n of nomes) dados.lojas[n] = await todos(n);
    return dados;
  }
  /* Restaurar só acrescenta o que não existe (por id). Nunca apaga nem sobrescreve movimentações. */
  async function importar(dados) {
    exigir('gerenciar_equipe');
    if (!dados || dados.app !== 'mercado-connect') falhar('Arquivo não é um backup do MERCADO CONNECT.');
    const nomes = (await window.MCDB.lojasTodas()).filter((n) => dados.lojas[n]);
    let novos = 0;
    await transacao(nomes, 'readwrite', async (l) => {
      for (const n of nomes) {
        const chave = n === 'config' ? 'chave' : 'id';
        for (const obj of dados.lojas[n]) {
          if (n === 'config' && (obj.chave === 'aparelho' || obj.chave === 'sessaoAtual')) continue;
          if (!(await pedido(l[n].get(obj[chave])))) { await pedido(l[n].add(obj)); novos++; }
        }
      }
    });
    // saldos recalculados a partir das movimentações, para nunca ficarem tortos
    await transacao(['movimentacoes', 'saldos'], 'readwrite', async (l) => {
      const movs = await pedido(l.movimentacoes.getAll());
      await pedido(l.saldos.clear());
      const soma = {};
      for (const m of movs) {
        const k = `${m.produtoId}|${m.local}|${m.loteId}`;
        const s = soma[k] || (soma[k] = { id: k, produtoId: m.produtoId, local: m.local, loteId: m.loteId, qtd: 0 });
        s.qtd += m.qtd;
      }
      for (const s of Object.values(soma)) await pedido(l.saldos.put(s));
    });
    return novos;
  }

  window.MC = {
    // utilidades
    uuid, diaDe, Q, C, qtdTexto, reais, diasAte, ErroRegra,
    PERMISSOES, PERFIS, TIPOS, TIPOS_PERDA, LOCAIS,
    get usuario() { return usuario; }, get aparelho() { return aparelho; },
    pode, vejoDepartamento, iniciar,
    usuarios: () => todos('usuarios'), criarUsuario, alterarUsuario, entrar, sair,
    departamentos: () => todos('departamentos'),
    salvarDepartamento: async (d) => { exigir('gerenciar_equipe'); await gravar('departamentos', d); },
    produto: (id) => ler('produtos', id), salvarProduto, buscarCodigo, listarProdutos, saldoDe,
    lotesDe: (produtoId) => porIndice('lotes', 'produtoId', produtoId),
    movimentosDe: (produtoId) => porIndice('movimentacoes', 'produtoId', produtoId),
    sessaoAberta, abrirCaixa, fecharCaixa, resumoSessao, finalizarVenda, cancelarVenda, devolverItens,
    vendasDoDia: (dia) => porIndice('vendas', 'dia', dia || diaDe()),
    fornecedores: () => todos('fornecedores'), salvarFornecedor,
    recebimentos: () => todos('recebimentos'), recebimento: (id) => ler('recebimentos', id),
    salvarRecebimento, aprovarRecebimento, recusarRecebimento, divergencias, pagarConta,
    registrarSaida, transferir, pedirReposicao,
    contagens: () => todos('contagens'), salvarContagem, aprovarContagem, recusarContagem,
    salvarFoto, foto: (id) => ler('fotos', id),
    lancarDespesa, financeiro, painel, validade, reposicao, sugestaoCompra, comparaFornecedores,
    auditoria: async (limite) => (await todos('auditoria')).sort((a, b) => b.quando.localeCompare(a.quando)).slice(0, limite || 300),
    verificarIntegridade, exportar, importar,
    config: async (chave) => ((await ler('config', chave)) || {}).valor,
    setConfig: (chave, valor) => gravar('config', { chave, valor }),
  };
})();
