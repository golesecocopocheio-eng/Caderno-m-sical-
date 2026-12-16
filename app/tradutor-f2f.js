/* CLAN SPEAK 2.0 · Fase 2 — Frente a Frente
   Só interface: cabeçalho de cada pessoa (idioma + estado ao vivo), frase original com
   botão Ouvir. Não mexe no microfone nem na tradução; só lê o estado deles. */
(function () {
  const C = window.ClaSpeak; if (!C) return;
  const f2f = document.getElementById('f2f'); if (!f2f) return;
  const v = C.vozCtl, H = C.historicoF2f;
  const lados = {};
  f2f.querySelectorAll('.lado').forEach((el) => {
    const k = el.dataset.lado;
    const topo = document.createElement('div'); topo.className = 'ldTopo';
    topo.innerHTML = '<span class="ldQuem">' + (k === 'a' ? 'Pessoa A' : 'Pessoa B') + '</span><span class="ldLing"></span>' +
      '<span class="ldEst" data-e="pronto"><i class="ondas"><b></b><b></b><b></b><b></b></i><em>Pronto</em></span>';
    el.insertBefore(topo, el.firstChild);
    const orig = document.createElement('div'); orig.className = 'ldOrig'; orig.hidden = true;
    orig.innerHTML = '<div class="ldOrigTx"><small>Original</small><p></p></div><button type="button" class="ldOuvir" aria-label="Ouvir a tradução de novo">🔊<span> Ouvir</span></button>';
    el.insertBefore(orig, el.querySelector('.ctl'));
    lados[k] = { el, sel: el.querySelector('select'), mic: el.querySelector('.mic'), ling: topo.querySelector('.ldLing'), est: topo.querySelector('.ldEst'), orig, origP: orig.querySelector('p') };
  });
  const nome = (c) => C.bandeira(c) + ' ' + C.nomeLingua(c).split(' (')[0];
  function idiomas() { Object.values(lados).forEach((l) => { l.ling.textContent = nome(l.sel.value); }); }
  Object.values(lados).forEach((l) => l.sel.addEventListener('change', idiomas));
  idiomas();
  // quem falou por último (para saber de que lado está a tradução)
  let quem = null;
  const ROT = { pronto: 'Pronto', ouvindo: 'Ouvindo', entendendo: 'Entendendo', traduzindo: 'Traduzindo', falando: 'Falando', vez: 'Sua vez' };
  function pinta(l, e) { if (l.est.dataset.e === e) return; l.est.dataset.e = e; l.est.querySelector('em').textContent = ROT[e]; l.el.classList.toggle('ativo', e !== 'pronto'); }
  function estados() {
    const e = v.estado;
    const ouv = Object.keys(lados).find((k) => lados[k].mic.classList.contains('on'));
    if (ouv) quem = ouv;
    Object.entries(lados).forEach(([k, l]) => {
      let s = 'pronto';
      if (k === quem) {
        if (e === 'ESCUTANDO' && l.mic.classList.contains('on')) s = 'ouvindo';
        else if (e === 'PROCESSANDO') s = 'entendendo';
        else if (e === 'TRADUZINDO') s = 'traduzindo';
      } else if (quem && e === 'REPRODUZINDO') s = 'falando';
      pinta(l, s);
    });
  }
  v.aoMudar(estados);
  Object.values(lados).forEach((l) => new MutationObserver(estados).observe(l.mic, { attributes: true, attributeFilter: ['class'] }));
  // frase original embaixo da tradução de quem ouve
  let visto = 0;
  function originais() {
    const h = H.lista(); if (h.length === visto) return; visto = h.length;
    const u = h[h.length - 1]; if (!u) { Object.values(lados).forEach((l) => { l.orig.hidden = true; }); return; }
    const ouve = lados[u.lado === 'a' ? 'b' : 'a'], fala = lados[u.lado];
    fala.orig.hidden = true;
    ouve.origP.textContent = u.orig; ouve.orig.hidden = false; ouve.orig.dataset.i = h.length - 1;
  }
  v.aoMudar(originais);
  Object.values(lados).forEach((l) => {
    l.orig.querySelector('.ldOuvir').onclick = () => {
      if (v.estado === 'REPRODUZINDO') { C.pararVoz(); return; }
      const u = H.lista()[+l.orig.dataset.i]; if (!u) return;
      const o = C.ouvinte; if (o.ativo) o.segurar();
      C.falar(u.trad, u.para, { sempre: true, aoTerminar: () => { if (o.ativo) o.soltar(); } });
    };
  });
  const limpar = () => { Object.values(lados).forEach((l) => { l.orig.hidden = true; }); visto = H.lista().length; };
  document.getElementById('f2fLimpar')?.addEventListener('click', limpar);
  document.getElementById('f2fInverter')?.addEventListener('click', () => setTimeout(idiomas, 0));
  document.getElementById('abrirF2f')?.addEventListener('click', () => { idiomas(); estados(); });
  window.addEventListener('trad-idiomas', idiomas);
})();
