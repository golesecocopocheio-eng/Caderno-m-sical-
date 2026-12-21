import { $, esc, aviso } from './util.js';
import { listar, obter, obterMidia, adicionarFaixa, removerFaixa, salvar } from '../dados/banco.js';
import { decodificar, contexto, paraWav, mmss } from '../audio/wav.js';
import { carregar, audivel } from '../audio/mix.js';
import { entregar } from '../dados/entregar.js';
import { medidas, ganhar, limitar, fade, gate, espectro, picosOnda, PRESETS, BANDAS_EQ } from '../master/dsp.js';
import { onda, espectro as desEsp, COR } from './graficos.js';
import { abrirMotor } from './acertar.js';
import { criarFx, temFx } from '../audio/efeitos.js';
import { paraMp3 } from '../audio/mp3.js';

const SR = 44100, MAXSEG = 480; let ocupado = false, tocador = null;
export async function telaEscolher() {
  const l = (await listar()).filter((p) => (p.faixas || []).some((f) => f.midiaId));
  return `<main class="tela"><h1>Masterizar e editar o som</h1><p class="mute">Equalizador, compressor, limpeza de chiado, volume final padrão de streaming e limitador de picos. Compare antes e depois com gráficos.</p>
  ${l.length ? `<div class="lista">${l.map((p) => `<button class="item" data-ms="${esc(p.id)}"><span class="t"><b>${esc(p.titulo)}</b><small>${p.faixas.filter((f) => f.midiaId).length} faixa(s)</small></span></button>`).join('')}</div>` : '<div class="vazio"><p><b>Nenhum áudio ainda.</b></p><button class="ouro" id="irg">Gravar ou importar</button></div>'}</main>`;
}
export function ligarEscolher(ctx) { document.querySelectorAll('[data-ms]').forEach((b) => (b.onclick = () => ctx.ir('/masterizar/' + b.dataset.ms))); const g = $('#irg'); if (g) g.onclick = () => ctx.ir('/gravar'); }
export async function telaMaster(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p><button id="voltar">Voltar</button></div></main>';
  return `<main class="tela"><button id="voltar" style="min-height:44px">← ${esc(p.titulo)}</button><h1>Masterizar</h1><div id="ms"></div></main>`;
}
function paraBuf(canais, sr) { const b = contexto().createBuffer(canais.length, canais[0].length, sr); canais.forEach((c, i) => b.getChannelData(i).set(c)); return b; }

async function renderFonte(p, fonte) {
  if (fonte === 'mix') {
    const fx = await carregar(p), ok = audivel(fx).bind(null), uso = fx.filter(ok); if (!uso.length) throw new Error('Nenhuma faixa audível (veja solo e mudo no Estúdio).');
    const dur = uso.reduce((m, x) => Math.max(m, (x.f.off || 0) / 1000 + x.buf.duration), 0); if (dur > MAXSEG) throw new Error('A música passa de ' + MAXSEG / 60 + ' minutos (limite do celular).');
    const oc = new OfflineAudioContext(2, Math.ceil((dur + (uso.some((x) => temFx(x.f.fx)) ? 2.5 : 0.2)) * SR), SR);
    for (const x of uso) { const s = oc.createBufferSource(), g = oc.createGain(), pn = oc.createStereoPanner(); s.buffer = x.buf; g.gain.value = x.f.vol == null ? 1 : x.f.vol; pn.pan.value = x.f.pan || 0; const fxn = criarFx(oc, p.bpm || 100); fxn.set(x.f.fx || {}); s.connect(g); g.connect(fxn.in); fxn.out.connect(pn); pn.connect(oc.destination); s.start(Math.max(0, (x.f.off || 0) / 1000)); }
    const r = await oc.startRendering(); return [r.getChannelData(0).slice(), r.getChannelData(1).slice()];
  }
  const f = (p.faixas || []).find((x) => x.id === fonte), m = f && await obterMidia(f.midiaId); if (!m || !m.blob) throw new Error('Áudio não encontrado.');
  const b = await decodificar(m.blob); if (b.duration > MAXSEG) throw new Error('Faixa com mais de ' + MAXSEG / 60 + ' minutos.');
  const oc = new OfflineAudioContext(2, Math.ceil(b.duration * SR), SR), s = oc.createBufferSource(); s.buffer = b; s.connect(oc.destination); s.start(0); const r = await oc.startRendering(); return [r.getChannelData(0).slice(), r.getChannelData(1).slice()];
}
async function cadeia(canais, o) {
  const oc = new OfflineAudioContext(2, canais[0].length, SR), buf = oc.createBuffer(2, canais[0].length, SR); canais.forEach((c, i) => buf.getChannelData(i).set(c));
  const s = oc.createBufferSource(); s.buffer = buf; let no = s;
  if (o.hpf > 0) { const f = oc.createBiquadFilter(); f.type = 'highpass'; f.frequency.value = o.hpf; f.Q.value = 0.707; no.connect(f); no = f; }
  for (const b of BANDAS_EQ) { const gdb = o.eq[b.id] || 0; if (!gdb) continue; const f = oc.createBiquadFilter(); f.type = b.tipo; f.frequency.value = b.f; f.Q.value = b.q; f.gain.value = gdb; no.connect(f); no = f; }
  if (o.comp) { const c = oc.createDynamicsCompressor(); c.threshold.value = o.comp.thr; c.knee.value = 12; c.ratio.value = o.comp.ratio; c.attack.value = o.comp.att; c.release.value = o.comp.rel; no.connect(c); no = c; }
  no.connect(oc.destination); s.start(0); const r = await oc.startRendering(); return [r.getChannelData(0).slice(), r.getChannelData(1).slice()];
}
const fmt = (v, d = 1) => (Number.isFinite(v) ? v.toFixed(d).replace('.', ',') : '—');

// ---------- alinhar todos os instrumentos de uma vez (mesma batida, mesmo andamento)
const ORIGEM = ['gravacao', 'arquivo', 'corte', 'edicao'];
const ehOrigem = (f) => f.midiaId && (ORIGEM.includes(f.tipo) || !f.tipo);
function escolherRef(fx) { // referência: o instrumento de ritmo mais marcado (violão, depois guitarra/baixo/teclado), a voz por último
  const pri = ['violao', 'guitarra', 'baixo', 'teclado', 'bateria', 'percussao', 'instrumento', 'voz', 'cantarolar'];
  return [...fx].sort((a, b) => { const pa = pri.indexOf(a.inst), pb = pri.indexOf(b.inst); return (pa < 0 ? 99 : pa) - (pb < 0 ? 99 : pb) || (b.dur || 0) - (a.dur || 0); })[0];
}
async function lerFaixa(f) {
  const m = await obterMidia(f.midiaId); if (!m || !m.blob) throw new Error('Áudio não encontrado.');
  const b = await decodificar(m.blob); if (b.duration > MAXSEG) throw new Error('Faixa com mais de ' + MAXSEG / 60 + ' minutos (limite do celular).');
  const canais = []; for (let c = 0; c < Math.min(2, b.numberOfChannels); c++) canais.push(b.getChannelData(c).slice());
  return { canais, sr: b.sampleRate };
}
export async function alinharTudo(ctx, p0, depoisMasterizar) {
  if (ocupado) return; ocupado = true; const box = $('#al-r'), bt = [$('#al-go'), $('#al-go2')]; bt.forEach((b) => b && (b.disabled = true));
  box.innerHTML = '<progress id="al-pg" max="1" value="0" style="width:100%"></progress><p class="mute peq" id="al-pt">Preparando…</p>';
  const m = abrirMotor(), linhas = [], avisos = [];
  try {
    const p = await obter(p0.id), fx = (p.faixas || []).filter(ehOrigem); if (fx.length < 2) throw new Error('Preciso de pelo menos 2 faixas gravadas para alinhar.');
    const ref = escolherRef(fx), ordem = [ref, ...fx.filter((f) => f.id !== ref.id)];
    for (let k = 0; k < ordem.length; k++) {
      const f = ordem[k]; $('#al-pt').textContent = `${k + 1}/${ordem.length}: lendo "${f.nome || 'faixa'}"…`; const d = await lerFaixa(f);
      if (k === 0) await m.ref(d.canais.map((c) => c.slice()), d.sr);
      const r = await m.faixa(d.canais, d.sr, { chiado: 0.35, nivel: true, alinhar: true, andamento: true, fino: true, ehRef: k === 0 }, (t, v) => { $('#al-pt').textContent = `${k + 1}/${ordem.length}: ${f.nome || 'Faixa'} — ${t}`; $('#al-pg').value = (k + v) / ordem.length; });
      const q = await obter(p.id); for (const x of (q.faixas || []).filter((y) => y.tipo === 'acertada' && y.origem === f.id)) await removerFaixa(p.id, x.id);
      const b = contexto().createBuffer(r.canais.length, r.canais[0].length, d.sr); r.canais.forEach((c, i) => b.getChannelData(i).set(c));
      await adicionarFaixa(p.id, paraWav(b), { nome: (f.nome || 'Faixa') + ' (acertada)', inst: f.inst, tipo: 'acertada', dur: b.duration, origem: f.id, vol: f.vol == null ? 1 : f.vol, mute: false });
      linhas.push(`<li><b>${esc(f.nome || 'Faixa')}</b>${k === 0 ? ' (referência)' : ''}: ${esc(r.rel.join(', ') || 'sem mudanças')}</li>`); r.aviso.forEach((a) => avisos.push(`${f.nome || 'Faixa'}: ${a}`));
    }
    const q = await obter(p.id); q.faixas = (q.faixas || []).map((x) => (ehOrigem(x) ? { ...x, mute: true, silenciadaPorAlinhar: true } : x)); await salvar(q);
    box.innerHTML = `<div class="card"><b>Tudo alinhado: ${ordem.length} faixas</b><ul class="peq" style="padding-left:18px">${linhas.join('')}</ul>${avisos.map((a) => `<p class="mute peq">⚠ ${esc(a)}</p>`).join('')}<p class="mute peq">As gravações originais foram guardadas e silenciadas; no lugar tocam as versões "(acertada)". Para voltar atrás, use "Desfazer alinhamento".</p></div>`;
    aviso('Faixas alinhadas.'); if (depoisMasterizar) { try { sessionStorage.setItem('clan-auto-master', '1'); } catch (e) {} } m.fechar(); ocupado = false; setTimeout(() => ctx.refazer(), 600); return;
  } catch (e) { box.innerHTML = `<div class="vazio"><p><b>Não consegui alinhar.</b></p><p>${esc(e.message || 'Tente de novo.')}</p></div>`; }
  m.fechar(); ocupado = false; bt.forEach((b) => b && (b.disabled = false));
}
export async function desfazerAlinhamento(ctx, p0) {
  const p = await obter(p0.id); for (const x of (p.faixas || []).filter((y) => y.tipo === 'acertada')) await removerFaixa(p.id, x.id);
  const q = await obter(p.id); q.faixas = (q.faixas || []).map((x) => (x.silenciadaPorAlinhar ? { ...x, mute: false, silenciadaPorAlinhar: false } : x)); await salvar(q); aviso('Alinhamento desfeito. Suas gravações voltaram a tocar.'); ctx.refazer();
}

export async function ligarMaster(ctx, p) {
  $('#voltar').onclick = () => { parar(); ctx.ir('/projeto/' + p.id); };
  const box = $('#ms'), fx = (p.faixas || []).filter((f) => f.midiaId);
  if (!fx.length) { box.innerHTML = '<div class="vazio"><p><b>Sem áudio neste projeto.</b></p><button class="ouro" id="gr">Gravar ou importar</button></div>'; $('#gr').onclick = () => ctx.ir('/gravar/' + p.id); return; }
  const P0 = PRESETS.equilibrada;
  const nOrig = fx.filter(ehOrigem).length, jaAl = fx.some((f) => f.tipo === 'acertada');
  const cardAl = `<div class="card" style="margin-bottom:14px;border:2px solid var(--ouro)"><b style="font-size:17px">Alinhar todos os instrumentos</b><p class="mute peq">Para voz, violões, baixo e o que mais você gravou: o app escolhe uma faixa de referência (o instrumento de ritmo mais marcado), põe todas na mesma batida e no mesmo andamento, tira o chiado, iguala o volume e refaz a mixagem.</p>${nOrig >= 2 ? `<div id="al-b" class="duas"><button class="ouro" id="al-go2">Alinhar e masterizar tudo</button><button id="al-go">Só alinhar</button></div>${jaAl ? '<button class="perigo" id="al-un" style="width:100%;margin-top:8px">Desfazer alinhamento</button>' : ''}` : '<p class="mute peq"><b>Grave pelo menos 2 faixas nesta música para usar.</b></p>'}<div id="al-r"></div><p class="mute peq">Funciona melhor com ritmo marcado e andamento constante. Se algum instrumento não tiver batida clara, o app avisa e não força. As originais ficam guardadas.</p></div>`;
  box.innerHTML = cardAl + `<label class="campo"><span>O que masterizar</span><select id="fo"><option value="mix">Música inteira (mix de todas as faixas audíveis)</option>${fx.map((f) => `<option value="${esc(f.id)}">Só a faixa: ${esc(f.nome || 'Faixa')}</option>`).join('')}</select></label>
  <h2>Ponto de partida</h2><div class="lista" id="pr">${Object.entries(PRESETS).map(([k, v]) => `<button class="item" data-pr="${k}" aria-pressed="${k === 'equilibrada'}"><span class="t"><b>${esc(v.nome)}</b><small>${esc(v.desc)}</small></span></button>`).join('')}</div>
  <h2>Ajuste do seu jeito</h2><div class="card" id="ct">
  <label class="linha"><span>Cortar graves abaixo de <b id="v-hpf"></b> Hz</span><input type="range" id="hpf" min="0" max="200" step="5" aria-label="Corte de graves"></label>
  ${BANDAS_EQ.map((b) => `<label class="linha"><span>${b.nome} (${b.f >= 1000 ? b.f / 1000 + ' kHz' : b.f + ' Hz'}) <b id="v-${b.id}"></b> dB</span><input type="range" id="eq-${b.id}" min="-12" max="12" step="0.5" aria-label="${b.nome}"></label>`).join('')}
  <label class="linha"><input type="checkbox" id="cp-on" style="width:24px;min-height:24px"> <span>Compressor (deixa o volume mais parelho)</span></label>
  <label class="linha"><span>Começa a comprimir em <b id="v-thr"></b> dB</span><input type="range" id="thr" min="-40" max="-4" step="1" aria-label="Limiar"></label>
  <label class="linha"><span>Força (razão) <b id="v-rat"></b>:1</span><input type="range" id="rat" min="1.5" max="10" step="0.5" aria-label="Razão"></label>
  <label class="linha"><span>Chiado</span><select id="chi"><option value="0">Não mexer</option><option value="0.35">Leve</option><option value="0.6">Médio</option><option value="0.85">Forte</option></select></label>
  <label class="linha"><span>Gate (silenciar o que for mais baixo que <b id="v-gate"></b> dB)</span><input type="range" id="gate" min="-70" max="-25" step="1" value="-70" aria-label="Gate"></label>
  <label class="linha"><span>Volume final: <b id="v-alvo"></b> LUFS</span><input type="range" id="alvo" min="-23" max="-9" step="0.5" aria-label="Volume final"></label>
  <label class="linha"><span>Teto de pico: <b id="v-teto"></b> dB</span><input type="range" id="teto" min="-3" max="-0.1" step="0.1" aria-label="Teto"></label>
  <label class="linha"><span>Entrada suave (fade in) <b id="v-fin"></b> s</span><input type="range" id="fin" min="0" max="10" step="0.5" value="0" aria-label="Fade in"></label>
  <label class="linha"><span>Saída suave (fade out) <b id="v-fou"></b> s</span><input type="range" id="fou" min="0" max="20" step="0.5" value="0" aria-label="Fade out"></label></div>
  <p class="mute peq">Referência: -14 LUFS é o volume usado por Spotify e YouTube. Mais alto que isso, eles baixam; mais baixo, ficam fracos. Tudo roda no celular, sem internet.</p>
  <button class="ouro cta" id="go">Masterizar</button><div id="pr2" hidden style="margin-top:10px"><progress id="pg" max="1" value="0" style="width:100%"></progress><p class="mute peq" id="pt"></p></div><div id="res"></div>`;
  let preset = 'equilibrada'; const set = (k) => {
    preset = k; const v = PRESETS[k]; $('#hpf').value = v.hpf; for (const b of BANDAS_EQ) $('#eq-' + b.id).value = v.eq[b.id] || 0; $('#cp-on').checked = !!v.comp; $('#thr').value = v.comp ? v.comp.thr : -18; $('#rat').value = v.comp ? v.comp.ratio : 2.5; $('#alvo').value = v.alvo; $('#teto').value = v.teto; $('#chi').value = String(v.chiado);
    document.querySelectorAll('[data-pr]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.pr === k))); rot();
  };
  const rot = () => { $('#v-hpf').textContent = +$('#hpf').value || 'desligado'; for (const b of BANDAS_EQ) $('#v-' + b.id).textContent = (+$('#eq-' + b.id).value > 0 ? '+' : '') + $('#eq-' + b.id).value; $('#v-thr').textContent = $('#thr').value; $('#v-gate').textContent = +$('#gate').value <= -70 ? 'desligado' : $('#gate').value; $('#v-rat').textContent = $('#rat').value; $('#v-alvo').textContent = $('#alvo').value; $('#v-teto').textContent = $('#teto').value; $('#v-fin').textContent = $('#fin').value; $('#v-fou').textContent = $('#fou').value; };
  document.querySelectorAll('[data-pr]').forEach((b) => (b.onclick = () => set(b.dataset.pr))); document.querySelectorAll('#ct input').forEach((i) => (i.oninput = rot)); set('equilibrada');
  { const a = $('#al-go'), b = $('#al-go2'), u = $('#al-un'); if (a) a.onclick = () => alinharTudo(ctx, p, false); if (b) b.onclick = () => alinharTudo(ctx, p, true); if (u) u.onclick = () => desfazerAlinhamento(ctx, p); try { if (sessionStorage.getItem('clan-auto-master') === '1') { sessionStorage.removeItem('clan-auto-master'); setTimeout(() => $('#go') && $('#go').click(), 300); } } catch (e) {} }
  $('#go').onclick = async () => {
    if (ocupado) return; ocupado = true; parar(); $('#go').disabled = true; $('#pr2').hidden = false; $('#res').innerHTML = ''; const pg = $('#pg'), pt = $('#pt'), m = abrirMotor();
    const o = { hpf: +$('#hpf').value, eq: Object.fromEntries(BANDAS_EQ.map((b) => [b.id, +$('#eq-' + b.id).value])), comp: $('#cp-on').checked ? { thr: +$('#thr').value, ratio: +$('#rat').value, att: PRESETS[preset].comp ? PRESETS[preset].comp.att : 0.02, rel: PRESETS[preset].comp ? PRESETS[preset].comp.rel : 0.25 } : null, alvo: +$('#alvo').value, teto: +$('#teto').value, chiado: +$('#chi').value, gate: +$('#gate').value, fin: +$('#fin').value, fou: +$('#fou').value };
    try {
      pt.textContent = 'Lendo o áudio…'; pg.value = 0.05; const a = await renderFonte(p, $('#fo').value), antes = { ...medidas(a, SR), esp: espectro(a, SR), onda: picosOnda(a, 160) };
      let x = a; if (o.chiado > 0) { pt.textContent = 'Tirando o chiado…'; pg.value = 0.2; const r = []; for (const c of x) { const q = await m.faixa([c.slice()], SR, { chiado: o.chiado, nivel: false, alinhar: false }, () => {}); r.push(q.canais[0]); } x = r; }
      if (o.gate > -70) { pt.textContent = 'Aplicando o gate…'; x = gate(x, SR, o.gate); }
      pt.textContent = 'Equalizando e comprimindo…'; pg.value = 0.45; x = await cadeia(x, o);
      pt.textContent = 'Ajustando o volume final…'; pg.value = 0.7; if (o.fin || o.fou) x = fade(x, SR, o.fin, o.fou);
      for (let k = 0; k < 3; k++) { const md = medidas(x, SR); const g = Math.pow(10, Math.max(-24, Math.min(k ? 4 : 24, o.alvo - md.lufs)) / 20); x = limitar(ganhar(x, g), SR, o.teto); if (Math.abs(medidas(x, SR).lufs - o.alvo) < 0.4) break; }
      pg.value = 0.9; const depois = { ...medidas(x, SR), esp: espectro(x, SR), onda: picosOnda(x, 160) }; mostrar(p, a, x, antes, depois, o);
    } catch (e) { $('#res').innerHTML = `<div class="vazio"><p><b>Não consegui masterizar.</b></p><p>${esc(e.message || 'Tente de novo.')}</p></div>`; }
    m.fechar(); ocupado = false; $('#go').disabled = false; $('#pr2').hidden = true;
  };
  function mostrar(p, A, B, a, d, o) {
    const nome = $('#fo').value === 'mix' ? p.titulo : (fx.find((f) => f.id === $('#fo').value) || {}).nome || 'Faixa';
    $('#res').innerHTML = `<h2>Antes e depois</h2><div class="card"><div class="duas" style="text-align:center"><div><b>Antes</b><p class="peq">${fmt(a.lufs)} LUFS<br>pico ${fmt(a.picoDb)} dB<br>dinâmica ${fmt(a.dinamica)} LU</p></div><div><b style="color:var(--ouro)">Depois</b><p class="peq">${fmt(d.lufs)} LUFS<br>pico ${fmt(d.picoDb)} dB<br>dinâmica ${fmt(d.dinamica)} LU</p></div></div></div>
    <p class="mute peq" style="margin-top:8px">Forma de onda antes</p><canvas id="c1" style="width:100%"></canvas><p class="mute peq">Forma de onda depois</p><canvas id="c2" style="width:100%"></canvas>
    <p class="mute peq">Espectro (graves à esquerda, agudos à direita). Cinza: antes. Dourado: depois.</p><canvas id="c3" style="width:100%"></canvas>
    <h2>Ouvir</h2><div class="duas"><button id="pa">▶ Antes</button><button id="pb" class="ouro">▶ Depois</button></div><label class="linha"><input type="checkbox" id="eq1" checked style="width:24px;min-height:24px"> <span>Comparar no mesmo volume (para ouvir só a diferença de som)</span></label><input type="range" id="sk" min="0" max="1000" value="0" aria-label="Posição" style="width:100%"><p class="mute peq" id="tp">0:00</p>
    <div class="duas" style="margin-top:8px"><button id="sv" class="ouro">Salvar como faixa nova</button><button id="dl">Baixar WAV</button></div><div class="linha" style="margin-top:8px"><select id="kb" aria-label="Qualidade do MP3"><option value="128">MP3 128 kbps</option><option value="192" selected>MP3 192 kbps</option><option value="320">MP3 320 kbps</option></select><button id="d3" style="flex:1">Baixar MP3</button></div><p class="mute peq" id="sm">As faixas originais não mudam.</p>`;
    onda($('#c1'), a.onda, COR.mute); onda($('#c2'), d.onda, COR.ouro); desEsp($('#c3'), [{ db: a.esp, cor: COR.mute }, { db: d.esp, cor: COR.ouro }]);
    const bufA = paraBuf(A, SR), bufB = paraBuf(B, SR), difdb = d.lufs - a.lufs; tocador = { bufA, bufB, dif: difdb, pos: 0, qual: null, src: null, g: null, t0: 0 };
    $('#pa').onclick = () => tocar('A'); $('#pb').onclick = () => tocar('B'); $('#sk').oninput = (e) => { const t = tocador; const posNova = (e.target.value / 1000) * bufB.duration; const q = t.qual; t.pos = posNova; if (q) tocar(q, true); else $('#tp').textContent = mmss(posNova); };
    const nm = (nome || 'musica').normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[^\p{L}\p{N} _-]+/gu, '').trim().replace(/\s+/g, '-');
    $('#dl').onclick = async () => { const blob = paraWav(bufB); const via = await entregar(blob, nm + '-masterizada.wav', nome); if (via === 'cancelado') aviso('Cancelado.'); else aviso(via === 'baixar' ? 'WAV baixado.' : 'WAV pronto para compartilhar.'); };
    $('#d3').onclick = async () => { const b = $('#d3'); b.disabled = true; try { b.textContent = 'Codificando…'; const blob = await paraMp3(bufB, +$('#kb').value, (v) => { b.textContent = 'Codificando… ' + Math.round(v * 100) + '%'; }), via = await entregar(blob, nm + '-masterizada.mp3', nome); if (via === 'cancelado') aviso('Cancelado.'); else aviso(via === 'baixar' ? 'MP3 baixado.' : 'MP3 pronto para compartilhar.'); } catch (e) { aviso(e.message || 'Não consegui gerar o MP3.'); } b.disabled = false; b.textContent = 'Baixar MP3'; };
    $('#sv').onclick = async () => { $('#sv').disabled = true; await adicionarFaixa(p.id, paraWav(bufB), { nome: nome + ' (masterizada)', inst: 'mix', tipo: 'masterizada', dur: bufB.duration, vol: 1, mute: $('#fo').value === 'mix' ? true : false }); $('#sm').textContent = $('#fo').value === 'mix' ? 'Salva como faixa "(masterizada)", já silenciada no Estúdio para não somar com as outras. Para ouvir só ela, use o solo.' : 'Salva como faixa "(masterizada)" no projeto.'; aviso('Faixa masterizada salva.'); };
  }
}
function tocar(qual, mantem) {
  const t = tocador; if (!t) return; const ac = contexto(); if (ac.state === 'suspended') ac.resume();
  if (t.src && !mantem && t.qual === qual) { t.pos = agora(); parar(true); return; }
  if (t.src) { if (!mantem) t.pos = agora(); try { t.src.stop(); } catch (e) {} clearInterval(t.iv); }
  const s = ac.createBufferSource(), g = ac.createGain(); s.buffer = qual === 'A' ? t.bufA : t.bufB; g.gain.value = qual === 'A' && $('#eq1').checked ? Math.pow(10, t.dif / 20) : 1; s.connect(g); g.connect(ac.destination);
  if (t.pos >= s.buffer.duration - 0.1) t.pos = 0; s.start(0, t.pos); t.t0 = ac.currentTime - t.pos; t.src = s; t.qual = qual; t.g = g; s.onended = () => { if (t.src === s) { t.src = null; t.qual = null; t.pos = 0; clearInterval(t.iv); setBt(); } };
  t.iv = setInterval(() => { const p = agora(); const sk = $('#sk'); if (sk) sk.value = Math.min(1000, (p / t.bufB.duration) * 1000); const tp = $('#tp'); if (tp) tp.textContent = mmss(p); }, 250); setBt();
}
const agora = () => (tocador && tocador.src ? contexto().currentTime - tocador.t0 : tocador ? tocador.pos : 0);
function setBt() { const a = $('#pa'), b = $('#pb'); if (!a || !tocador) return; a.textContent = (tocador.qual === 'A' ? '⏸' : '▶') + ' Antes'; b.textContent = (tocador.qual === 'B' ? '⏸' : '▶') + ' Depois'; }
function parar(manter) { const t = tocador; if (!t) return; if (t.src) { try { t.src.onended = null; t.src.stop(); } catch (e) {} t.src = null; t.qual = null; } clearInterval(t.iv); if (!manter) tocador = null; setBt(); }
