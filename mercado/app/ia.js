/* MERCADO CONNECT · contagem de prateleira por foto
 *
 * A foto vai para um modelo de visão (Google Gemini) com a lista de produtos do
 * departamento. O modelo devolve, para cada produto que reconhece, quantas frentes
 * vê e com que confiança. O app multiplica as frentes pelas camadas cadastradas no
 * produto (o que fica atrás e a câmera não vê) e mostra tudo para o funcionário
 * conferir. Nada é gravado no estoque sem confirmação e aprovação.
 *
 * A chave da API é do próprio mercado e fica só neste aparelho (Ajustes).
 */
(function () {
  const MODELO_PADRAO = 'gemini-flash-latest';

  async function configuracao() {
    return {
      chave: (await MC.config('ia-chave')) || '',
      modelo: (await MC.config('ia-modelo')) || MODELO_PADRAO,
    };
  }

  function prompt(produtos) {
    const catalogo = produtos.map((p) => `- id=${p.id} | ${p.nome}${p.marca ? ' | marca ' + p.marca : ''}`).join('\n');
    return `Você confere prateleiras de supermercado. Olhe as fotos e conte as embalagens visíveis de frente (frentes) de cada produto.

Produtos cadastrados nesta seção:
${catalogo}

Regras:
- Use somente ids da lista. Se vir um produto que não está na lista, use produtoId null e descreva em "visto".
- Conte só o que dá para ver. Não invente quantidades escondidas.
- Produtos parecidos (mesma marca, sabor ou tamanho diferente): se não der para ler o rótulo, baixe a confiança.
- confianca vai de 0 a 1. Use menos de 0.6 quando estiver em dúvida.
- Conte também os espaços vazios na prateleira (lugares onde caberia produto e não há nada).

Responda só com JSON neste formato:
{"itens":[{"produtoId":"id ou null","visto":"o que você vê escrito","frentes":0,"confianca":0.0}],"vazios":0,"observacao":"texto curto"}`;
  }

  async function analisar(fotosDataUrl, produtos) {
    const { chave, modelo } = await configuracao();
    if (!chave) throw new MC.ErroRegra('Cadastre a chave da IA em Mais → Ajustes para usar a contagem por foto.');
    if (!navigator.onLine) throw new MC.ErroRegra('Sem internet: a identificação por IA precisa de conexão. Use a contagem manual.');
    const partes = [{ text: prompt(produtos) }];
    for (const url of fotosDataUrl) {
      const [cab, dados] = url.split(',');
      partes.push({ inline_data: { mime_type: (/data:([^;]+)/.exec(cab) || [])[1] || 'image/jpeg', data: dados } });
    }
    const resp = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(modelo)}:generateContent`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': chave },
      body: JSON.stringify({ contents: [{ parts: partes }], generationConfig: { responseMimeType: 'application/json', temperature: 0 } }),
    });
    if (!resp.ok) {
      const t = await resp.text().catch(() => '');
      throw new MC.ErroRegra(`A IA não respondeu (${resp.status}). ${t.slice(0, 160)}`);
    }
    const j = await resp.json();
    const texto = (((j.candidates || [])[0] || {}).content || {}).parts?.map((p) => p.text || '').join('') || '';
    return interpretar(texto, produtos, modelo);
  }

  function interpretar(texto, produtos, modelo) {
    let dados;
    try { dados = JSON.parse(texto.replace(/^```json|```$/g, '').trim()); } catch (e) {
      throw new MC.ErroRegra('A IA respondeu num formato inesperado. Tente outra foto ou conte à mão.');
    }
    const porId = Object.fromEntries(produtos.map((p) => [p.id, p]));
    const somados = {};
    const desconhecidos = [];
    for (const it of dados.itens || []) {
      const frentes = Math.max(0, Math.round(Number(it.frentes) || 0));
      const conf = Math.max(0, Math.min(1, Number(it.confianca) || 0));
      const p = it.produtoId && porId[it.produtoId];
      if (!p) { desconhecidos.push({ visto: String(it.visto || 'produto não identificado'), frentes, confianca: conf }); continue; }
      const s = somados[p.id] || (somados[p.id] = { produtoId: p.id, nome: p.nome, frentes: 0, confianca: 1 });
      s.frentes += frentes; s.confianca = Math.min(s.confianca, conf);
    }
    const itens = Object.values(somados).map((s) => {
      const p = porId[s.produtoId];
      return Object.assign(s, { camadas: p.camadas || 1, contado: s.frentes * (p.camadas || 1) * 1000, origem: 'ia' });
    });
    return { itens, desconhecidos, vazios: Math.max(0, Math.round(Number(dados.vazios) || 0)), observacao: String(dados.observacao || ''), modelo };
  }

  const faixa = (c) => (c == null ? '' : c >= 0.9 ? 'alta' : c >= 0.6 ? 'media' : 'baixa');

  window.MCIA = { analisar, interpretar, faixa, configuracao, MODELO_PADRAO };
})();
