/* MERCADO CONNECT · banco de dados local (IndexedDB)
 *
 * Regras:
 * - Cada versão nova do app só ACRESCENTA passos em MIGRACOES. Nunca se apaga um passo
 *   antigo nem um depósito (store) com dados: assim o APK novo instala por cima e
 *   mantém tudo o que já estava guardado.
 * - O IndexedDB roda cada passo que falta, em ordem, dentro de uma única transação.
 */
(function () {
  const NOME = 'mercado-connect';

  const MIGRACOES = [
    // versão 1: estrutura inicial
    function (db) {
      const s = (nome, opts) => db.createObjectStore(nome, opts || { keyPath: 'id' });
      s('config', { keyPath: 'chave' });
      s('usuarios');
      s('departamentos');
      const prod = s('produtos');
      prod.createIndex('eans', 'eans', { multiEntry: true });
      prod.createIndex('codigo', 'codigo', { unique: false });
      const lotes = s('lotes');
      lotes.createIndex('produtoId', 'produtoId');
      const mov = s('movimentacoes');
      mov.createIndex('produtoId', 'produtoId');
      mov.createIndex('dia', 'dia');
      mov.createIndex('docId', 'docId');
      // um lançamento só pode ser estornado uma vez (o banco recusa o segundo)
      mov.createIndex('estornaId', 'estornaId', { unique: true });
      const sal = s('saldos');
      sal.createIndex('produtoId', 'produtoId');
      const ven = s('vendas');
      ven.createIndex('dia', 'dia');
      s('sessoes');
      const rec = s('recebimentos');
      rec.createIndex('status', 'status');
      s('fornecedores');
      const cont = s('contagens');
      cont.createIndex('status', 'status');
      const desp = s('despesas');
      desp.createIndex('dia', 'dia');
      const aud = s('auditoria');
      aud.createIndex('quando', 'quando');
      s('fotos');
      s('tarefas');
    },
    // versões futuras: acrescentar aqui, por exemplo
    // function (db, tx) { tx.objectStore('produtos').createIndex('marca', 'marca'); },
  ];

  let conexao = null;

  function abrir() {
    if (conexao) return Promise.resolve(conexao);
    return new Promise((ok, falha) => {
      const req = indexedDB.open(NOME, MIGRACOES.length);
      req.onupgradeneeded = (ev) => {
        const db = req.result, tx = req.transaction;
        for (let v = ev.oldVersion; v < MIGRACOES.length; v++) MIGRACOES[v](db, tx);
      };
      req.onsuccess = () => {
        conexao = req.result;
        conexao.onversionchange = () => { conexao.close(); conexao = null; };
        ok(conexao);
      };
      req.onerror = () => falha(req.error);
      req.onblocked = () => falha(new Error('Feche outras janelas do app para atualizar o banco.'));
    });
  }

  const pedido = (req) => new Promise((ok, falha) => {
    req.onsuccess = () => ok(req.result);
    req.onerror = () => falha(req.error);
  });

  /* Transação: fn recebe um objeto com os depósitos pedidos. Tudo grava junto ou nada grava. */
  async function transacao(nomes, modo, fn) {
    const db = await abrir();
    const t = db.transaction(nomes, modo);
    const lojas = {};
    nomes.forEach((n) => { lojas[n] = t.objectStore(n); });
    const fim = new Promise((ok, falha) => {
      t.oncomplete = () => ok();
      t.onerror = () => falha(t.error);
      t.onabort = () => falha(t.error || new Error('Operação cancelada'));
    });
    let resultado;
    try {
      resultado = await fn(lojas, t);
    } catch (e) {
      try { t.abort(); } catch (_) {}
      await fim.catch(() => {});
      throw e;
    }
    await fim;
    return resultado;
  }

  const ler = (nome, id) => transacao([nome], 'readonly', (l) => pedido(l[nome].get(id)));
  const todos = (nome) => transacao([nome], 'readonly', (l) => pedido(l[nome].getAll()));
  const porIndice = (nome, indice, valor) =>
    transacao([nome], 'readonly', (l) => pedido(l[nome].index(indice).getAll(valor)));
  const gravar = (nome, obj) => transacao([nome], 'readwrite', (l) => pedido(l[nome].put(obj)));

  function lojasTodas() {
    return abrir().then((db) => Array.from(db.objectStoreNames));
  }

  window.MCDB = { abrir, transacao, pedido, ler, todos, porIndice, gravar, lojasTodas, VERSAO: MIGRACOES.length };
})();
