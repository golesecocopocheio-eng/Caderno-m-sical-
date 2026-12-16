/* CLAN SPEAK 2.0 · Início, Histórico, Clan AI, Aprender e Ajustes por categoria.
   Só organiza a interface e liga cada botão às funções que já existem (tradutor.js e demais). */
(function () {
  'use strict';
  const C = window.ClaSpeak;
  const $ = (s, el = document) => el.querySelector(s);
  if (!C) return;
  const esc = C.esc;

  // ---------- Início: saudação ----------
  function saudacao() {
    const h = new Date().getHours();
    const nome = ($('#nome').value || localStorage.getItem('trad-nome') || '').trim().split(/\s+/)[0];
    return (h < 5 ? 'Boa noite' : h < 12 ? 'Bom dia' : h < 18 ? 'Boa tarde' : 'Boa noite') + (nome ? ', ' + nome : '');
  }
  const olaTx = $('#olaTx');
  const atualizarOla = () => { if (olaTx) olaTx.textContent = saudacao(); };
  $('#nome').addEventListener('input', atualizarOla);
  atualizarOla(); setInterval(atualizarOla, 60000);

  // ---------- Início: atalhos (cada um leva a uma função real) ----------
  const rolarAte = (el) => { if (!el) return; el.scrollIntoView({ behavior: 'smooth', block: 'start' }); el.classList.remove('pisca'); void el.offsetWidth; el.classList.add('pisca'); };
  function mostrarFone() {
    const ligado = C.fone;
    const est = $('#atalhoFoneEst'); if (est) est.textContent = ligado ? 'Ligado' : 'Desligado';
    const bt = $('#atalhoFone'); if (bt) bt.classList.toggle('ligado', ligado);
  }
  document.querySelectorAll('.atalhos [data-ir]').forEach((b) => {
    b.onclick = () => {
      const ir = b.dataset.ir;
      if (ir === 'sala') rolarAte($('#cardSala'));
      else if (ir === 'texto') { rolarAte($('#cardTexto')); setTimeout(() => $('#txEntrada').focus(), 400); }
      else if (ir === 'fone') {
        // Fone tradutor: com fone de ouvido o microfone segue ouvindo enquanto a tradução toca no fone
        C.definirFone(!C.fone); mostrarFone();
        C.gatoInicio.dizer(C.fone ? 'Fone tradutor ligado: a tradução toca no fone e o microfone continua ouvindo.' : 'Fone tradutor desligado: sem fone, o microfone pausa enquanto a voz fala.', 4500);
      } else C.mostrarTela(ir);
    };
  });
  mostrarFone();
  ['#fone', '#ajFone'].forEach((id) => { const el = $(id); if (el) el.addEventListener('change', () => setTimeout(mostrarFone, 0)); });

  // ---------- Idiomas recentes (registrados de verdade a cada uso) ----------
  const REC = 'trad-idiomas-recentes';
  const recentes = () => { try { return JSON.parse(localStorage.getItem(REC) || '[]'); } catch (e) { return []; } };
  function usarIdioma(l) {
    if (!l) return;
    const r = recentes().filter((x) => x !== l); r.unshift(l);
    localStorage.setItem(REC, JSON.stringify(r.slice(0, 6))); mostrarRecentes();
  }
  function mostrarRecentes() {
    const r = recentes(), box = $('#recentes'), lista = $('#recentesLista');
    if (!box) return;
    box.hidden = !r.length;
    lista.innerHTML = r.map((l) => '<button data-l="' + esc(l) + '">' + C.bandeira(l) + ' ' + esc(C.nomeLingua(l).split(' (')[0]) + '</button>').join('');
    lista.querySelectorAll('button').forEach((b) => {
      // Toque num idioma recente: abre o Frente a frente com a outra pessoa nesse idioma
      b.onclick = () => {
        const sb = $('#f2f .lado[data-lado=b] select');
        if (sb) { sb.value = b.dataset.l; sb.dispatchEvent(new Event('change')); }
        $('#abrirF2f').click();
      };
    });
  }
  // registra o idioma quando a pessoa escolhe nos seletores do Frente a frente, da sala e do texto
  ['#f2f .lado[data-lado=a] select', '#f2f .lado[data-lado=b] select', '#lingua', '#txDe', '#txPara'].forEach((s) => {
    const el = $(s); if (el) el.addEventListener('change', () => usarIdioma(el.value));
  });
  $('#abrirF2f').addEventListener('click', () => { usarIdioma($('#f2f .lado[data-lado=a] select').value); usarIdioma($('#f2f .lado[data-lado=b] select').value); });
  mostrarRecentes();

  // ---------- Histórico (conversas do Frente a frente; mesma memória do botão Histórico de lá) ----------
  const H = C.historicoF2f;
  function mostrarHistorico() {
    const q = C.vozCtl.norm($('#histBusca').value || '');
    const lista = H.lista().slice().reverse().filter((h) => !q || C.vozCtl.norm(h.orig + ' ' + h.trad).includes(q));
    const tela = $('#histTela');
    if (!H.lista().length) { tela.innerHTML = '<div class="vazio"><b>Nenhuma conversa ainda</b><p class="mu">Use o Frente a frente: cada frase e a tradução aparecem aqui, com data, hora e idiomas.</p><button id="histIrF2f">Abrir Frente a frente</button></div>'; $('#histIrF2f').onclick = () => $('#abrirF2f').click(); return; }
    if (!lista.length) { tela.innerHTML = '<p class="mu">Nada encontrado para essa pesquisa.</p>'; return; }
    let dia = '';
    tela.innerHTML = lista.map((h) => {
      const d = new Date(h.t), nd = d.toLocaleDateString('pt-BR', { weekday: 'long', day: '2-digit', month: 'long' });
      const cab = nd !== dia ? '<h3 class="histDia">' + esc(nd) + '</h3>' : ''; dia = nd;
      const i = H.lista().indexOf(h);
      return cab + '<div class="turno ' + (h.lado === 'b' ? 'b' : 'a') + '"><div class="hora">' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }) + ' · ' + C.bandeira(h.de) + ' ' + esc(C.nomeLingua(h.de).split(' (')[0]) + ' → ' + C.bandeira(h.para) + ' ' + esc(C.nomeLingua(h.para).split(' (')[0]) + '</div>' +
        '<div class="orig">' + esc(h.orig) + '</div><div class="trad">' + esc(h.trad) + '</div><button class="sec" data-ouvir="' + i + '">🔊 Ouvir</button></div>';
    }).join('');
    tela.querySelectorAll('[data-ouvir]').forEach((b) => { b.onclick = () => { const h = H.lista()[Number(b.dataset.ouvir)]; if (h) C.falar(h.trad, h.para, { sempre: true }); }; });
  }
  $('#histBusca').addEventListener('input', mostrarHistorico);
  $('#histCopiar').onclick = () => {
    const txt = H.lista().map((h) => '[' + new Date(h.t).toLocaleString('pt-BR') + '] ' + h.orig + '\n→ ' + h.trad).join('\n\n');
    if (!txt) return;
    (navigator.clipboard ? navigator.clipboard.writeText(txt) : Promise.reject()).then(() => { $('#histCopiar').textContent = 'Copiado ✓'; setTimeout(() => { $('#histCopiar').textContent = 'Copiar tudo'; }, 1500); }).catch(() => prompt('Copie a conversa:', txt));
  };
  $('#histApagar').onclick = () => { if (!H.lista().length || !confirm('Apagar todo o histórico de conversas?')) return; H.apagar(); mostrarHistorico(); };
  C.ganchosAba.historico = mostrarHistorico;

  // ---------- Aprender: atalhos para Saber, Estudar, Karaokê e Conversar ----------
  document.querySelectorAll('.aprGrade [data-ir]').forEach((b) => { b.onclick = () => C.mostrarTela(b.dataset.ir); });
  // barra no topo de cada tela de Aprender, para trocar sem voltar
  const SUB = [['saber', 'Saber'], ['estudo', 'Estudar'], ['musica', 'Karaokê'], ['conversa', 'Conversar']];
  SUB.forEach(([id]) => {
    const sec = document.getElementById(id), hd = sec && sec.querySelector('header');
    if (!hd) return;
    const nav = document.createElement('div'); nav.className = 'subnav';
    nav.innerHTML = SUB.map(([i, n]) => '<button data-sub="' + i + '"' + (i === id ? ' class="on"' : '') + '>' + n + '</button>').join('');
    hd.insertAdjacentElement('afterend', nav);
    nav.querySelectorAll('button').forEach((b) => { b.onclick = () => { if (b.dataset.sub !== id) C.mostrarTela(b.dataset.sub); }; });
  });

  // ---------- Ajustes: idiomas principal e secundário (os mesmos do app) ----------
  const princ = $('#ajLinguaPrinc'), sec = $('#ajLinguaSec');
  if (princ && sec) {
    C.preencher(princ, $('#lingua').value);
    C.preencher(sec, $('#f2f .lado[data-lado=b] select').value);
    princ.onchange = () => { const l = $('#lingua'); l.value = princ.value; l.dispatchEvent(new Event('change')); localStorage.setItem('trad-lingua', princ.value); const a = $('#f2f .lado[data-lado=a] select'); a.value = princ.value; a.dispatchEvent(new Event('change')); usarIdioma(princ.value); };
    sec.onchange = () => { const b = $('#f2f .lado[data-lado=b] select'); b.value = sec.value; b.dispatchEvent(new Event('change')); usarIdioma(sec.value); };
  }
  $('#ajLimparRecentes').onclick = () => { localStorage.removeItem(REC); mostrarRecentes(); };
  $('#ajAbrirClan').onclick = () => C.mostrarTela('clanai');
  $('#ajAbrirBackup').onclick = () => C.mostrarTela('nuvem');
  // Internet: estado real da conexão
  function rede() {
    const el = $('#ajRede'); if (!el) return;
    el.innerHTML = navigator.onLine ? '<span class="ponto ok"></span> Conectado à internet' : '<span class="ponto off"></span> Sem internet agora';
  }
  window.addEventListener('online', rede); window.addEventListener('offline', rede); rede();
  const antesAj = C.ganchosAba.ajustes;
  C.ganchosAba.ajustes = function () {
    if (antesAj) antesAj.apply(this, arguments);
    if (princ) princ.value = $('#lingua').value;
    if (sec) sec.value = $('#f2f .lado[data-lado=b] select').value;
    rede();
  };
  C.ganchosAba.inicio = ((antes) => function () { if (antes) antes.apply(this, arguments); atualizarOla(); mostrarFone(); mostrarRecentes(); })(C.ganchosAba.inicio);
})();
