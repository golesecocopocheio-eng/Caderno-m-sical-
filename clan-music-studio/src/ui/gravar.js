import { $, esc, aviso } from './util.js';
import { Gravador, erroAmigavel } from '../audio/gravador.js';
import { temNativo, GravadorNativo, descartar, sobras, lerArquivo } from '../audio/nativo.js';
import { decodificar, picos, paraWav, mmss, contexto } from '../audio/wav.js';
import { iniciarLegenda, legendaDisponivel } from '../audio/legenda.js';
import { iniciarMetronomo, COMPASSOS } from '../audio/metronomo.js';
import { adicionarAoFim } from '../compor/versoes.js';
import { listar, obter, salvar, novoProjeto, obterMidia, adicionarFaixa, removerFaixa, salvarPedaco, pedacosPendentes, apagarRascunho } from '../dados/banco.js';

const MODOS = [['voz', 'Cantar'], ['cantarolar', 'Cantarolar'], ['violao', 'Violão'], ['instrumento', 'Instrumento']];
const NOME = { voz: 'Voz', cantarolar: 'Cantarolar', violao: 'Violão', instrumento: 'Instrumento' };
let metro = null, contando = false;
let rec = null, fila = Promise.resolve(), modo = 'voz', rid = null, barras = [], ultimo = 0, leg = null, legPid = null;
async function fechaLegenda() { if (!leg) return []; const l = leg.parar(); leg = null; const pid = legPid; if (l.length && pid) { const q = await obter(pid); if (q) { q.ouvido = (q.ouvido ? q.ouvido.replace(/\s+$/, '') + '\n' : '') + l.join('\n'); await salvar(q); } } return l; }

export const gravando = () => !!(rec && rec.estado !== 'parado');

// ---------- tela para escolher onde gravar ----------
export async function telaEscolher() {
  const l = await listar();
  return `<main class="tela"><h1>Gravar</h1><p class="mute">Cante, cantarole ou toque. A gravação só começa quando você tocar em Gravar.</p>
  <div id="pend"></div><button class="ouro cta" id="ideia">Cantar uma ideia</button>
  ${l.length ? `<h2>Ou gravar em um projeto</h2><div class="lista">${l.slice(0, 12).map((p) => `<button class="item" data-gp="${p.id}"><span class="t"><b>${esc(p.titulo)}</b><small>${(p.faixas || []).length} faixa(s)</small></span></button>`).join('')}</div>` : ''}</main>`;
}
export function ligarEscolher(ctx) {
  $('#ideia').onclick = async () => {
    const d = new Date(), p = novoProjeto('Ideia ' + d.toLocaleDateString('pt-BR', { day: '2-digit', month: '2-digit' }) + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }));
    p.fase = 'ideia'; await salvar(p); ctx.ir('/gravar/' + p.id);
  };
  document.querySelectorAll('[data-gp]').forEach((b) => (b.onclick = () => ctx.ir('/gravar/' + b.dataset.gp)));
  pendentes($('#pend'), ctx);
}

// ---------- tela de gravação ----------
export async function telaGravar(id) {
  const p = await obter(id);
  if (!p) return '<main class="tela"><div class="vazio"><p><b>Não achei esse projeto.</b></p><button id="voltar">Voltar</button></div></main>';
  return `<main class="tela"><button id="voltar" style="min-height:44px">← ${esc(p.titulo)}</button>
  <div id="pend"></div>
  <div class="chips" role="radiogroup" aria-label="O que você vai gravar">${MODOS.map(([k, t]) => `<button role="radio" data-modo="${k}" class="${k === modo ? 'on' : ''}" aria-checked="${k === modo}">${t}</button>`).join('')}</div>
  <canvas id="onda" aria-label="Forma de onda ao vivo"></canvas>
  <div class="tempo" id="tempo">0:00</div>
  <div class="medidor" aria-hidden="true"><i id="nv"></i></div><p class="peq mute" id="alerta" style="min-height:20px;text-align:center"></p>
  ${legendaDisponivel() ? `<label class="linha" style="justify-content:center"><input type="checkbox" id="leg-on" checked style="width:24px;min-height:24px"> <span>Escrever a letra enquanto eu canto</span></label>` : ''}
  <div id="leg" class="card" aria-live="polite" hidden style="margin:8px 0"></div>
  <div class="card" style="margin:8px 0"><div class="duas"><label class="campo"><span>Andamento (BPM)</span><input type="number" id="mt-b" min="40" max="220" value="${p.bpm || 100}"></label><label class="campo"><span>Compasso</span><select id="mt-c">${Object.keys(COMPASSOS).map((k) => `<option ${k === (p.compasso || '4/4') ? 'selected' : ''}>${k}</option>`).join('')}</select></label></div>
  <label class="campo"><span>Contagem antes de gravar</span><select id="mt-n"><option value="0" selected>Sem contagem</option><option value="1">1 compasso</option><option value="2">2 compassos</option></select></label>
  <label class="campo"><span>Atraso do aparelho (ms): se a gravação sai atrasada em relação ao metrônomo, aumente (comece com 80)</span><input id="mt-l" type="number" inputmode="numeric" min="0" max="400" value="${latMs()}"></label>
  <label class="linha"><input type="checkbox" id="mt-t" style="width:24px;min-height:24px"> <span>Manter o metrônomo durante a gravação (use fones)</span></label></div>
  <div class="gcontrole"><button id="pau" disabled>Pausar</button><button id="rec" class="grande" aria-label="Gravar"><span></span></button><button id="imp">Importar áudio</button></div>
  <p class="mute peq" id="msg" style="text-align:center">Toque no botão vermelho para gravar.</p>
  <input type="file" id="impf" accept="audio/*" multiple hidden>
  <h2>Gravações deste projeto</h2><div class="lista" id="faixas"></div></main>`;
}

function desenharOnda() {
  const c = $('#onda'); if (!c) return; const r = c.getBoundingClientRect(), dpr = window.devicePixelRatio || 1;
  if (c.width !== Math.round(r.width * dpr)) { c.width = Math.round(r.width * dpr); c.height = Math.round(r.height * dpr); }
  const g = c.getContext('2d'), w = c.width, h = c.height; g.clearRect(0, 0, w, h);
  const larg = 3 * dpr, gap = 2 * dpr, n = Math.floor(w / (larg + gap)), v = barras.slice(-n);
  g.fillStyle = '#5B3DF5'; v.forEach((a, i) => { const bh = Math.max(2 * dpr, a * h * .95); g.globalAlpha = .45 + .55 * (i / v.length); g.fillRect(w - (v.length - i) * (larg + gap), (h - bh) / 2, larg, bh); }); g.globalAlpha = 1;
}

async function listarFaixas(p, ctx) {
  const box = $('#faixas'); if (!box) return;
  const cur = await obter(p.id); const fx = (cur && cur.faixas) || [];
  box.innerHTML = fx.length ? fx.slice().reverse().map((f) => `<div class="item" style="flex-direction:column;align-items:stretch"><span class="t"><b>${esc(f.nome)}</b><small>${esc(NOME[f.inst] || f.inst || '')}${f.dur ? ' · ' + mmss(f.dur) : ''}${f.tipo === 'corte' ? ' · corte' : ''}</small></span>
    <audio data-m="${esc(f.midiaId)}" controls preload="none" style="width:100%"></audio><div class="linha"><button data-cortar="${f.id}">Cortar</button><button class="perigo" data-apagar="${f.id}">Apagar</button></div></div>`).join('') : '<p class="mute">Nenhuma gravação ainda.</p>';
  box.querySelectorAll('audio[data-m]').forEach(async (a) => { const m = await obterMidia(a.dataset.m); if (m && m.blob) a.src = URL.createObjectURL(m.blob); });
  box.querySelectorAll('[data-cortar]').forEach((b) => (b.onclick = () => cortar(p, fx.find((x) => x.id === b.dataset.cortar), () => listarFaixas(p, ctx))));
  box.querySelectorAll('[data-apagar]').forEach((b) => (b.onclick = async () => { const f = fx.find((x) => x.id === b.dataset.apagar); if (!confirm('Apagar "' + f.nome + '"? Isso não dá para desfazer.')) return; await removerFaixa(p.id, f.id); aviso('Faixa apagada.'); listarFaixas(p, ctx); }));
}

// O MediaRecorder entrega um arquivo sem duração certa (a barra do player fica quebrada). Convertemos para WAV: duração exata e abre em qualquer lugar.
const LAT = 'clan-lat-ms', latMs = () => { try { return Math.max(0, Math.min(400, +localStorage.getItem(LAT) || 0)); } catch (e) { return 0; } };
async function finalizar(blob, durFallback, cortarMs = 0) {
  try { const b = await decodificar(blob), t0 = Math.min(cortarMs / 1000, Math.max(0, b.duration - 0.2)); return { blob: paraWav(b, t0), dur: b.duration - t0 }; } catch (e) { return { blob, dur: durFallback }; }
}
const proximoNome = async (pid, inst) => { const p = await obter(pid); return NOME[inst] + ' ' + (((p.faixas || []).filter((f) => f.inst === inst).length) + 1); };

export function ligarGravar(ctx, p) {
  $('#voltar').onclick = () => ctx.ir('/projeto/' + p.id);
  const rb = $('#rec'), pb = $('#pau'), msg = $('#msg'), tempo = $('#tempo');
  document.querySelectorAll('[data-modo]').forEach((b) => (b.onclick = () => { if (gravando()) return aviso('Pare a gravação para trocar.'); modo = b.dataset.modo; document.querySelectorAll('[data-modo]').forEach((x) => { x.classList.toggle('on', x === b); x.setAttribute('aria-checked', x === b); }); }));
  const estado = (e) => { rb.classList.toggle('on', e !== 'parado'); rb.setAttribute('aria-label', e === 'parado' ? 'Gravar' : 'Parar'); pb.disabled = e === 'parado'; pb.textContent = e === 'pausado' ? 'Continuar' : 'Pausar'; };
  const ligaLegenda = () => { const on = $('#leg-on'); if (!on || !on.checked || !['voz', 'cantarolar'].includes(modo) || leg) return; const box = $('#leg'); legPid = p.id; box.hidden = false; box.textContent = 'Ouvindo…'; leg = iniciarLegenda({ aoTexto: (ls, parc) => { box.textContent = [...ls.slice(-3), parc].filter(Boolean).join('\n') || 'Ouvindo…'; }, aoErro: (m) => { box.textContent = m; } }); };
  const mostraTexto = (ls) => { const box = $('#leg'); if (!box) return; box.hidden = false; box.innerHTML = `<b>Letra ouvida (${ls.length} linha${ls.length > 1 ? 's' : ''})</b><pre style="white-space:pre-wrap;font:inherit;margin:6px 0">${esc(ls.join('\n'))}</pre><button id="leg-add" class="ouro">Levar para a letra</button><p class="mute peq">Já ficou guardado no rascunho do projeto. Se levar para a letra, dá para desfazer em Compositor › Versões.</p>`; $('#leg-add').onclick = async () => { await adicionarAoFim(p.id, ls.join('\n'), 'Letra ouvida ao gravar'); $('#leg-add').disabled = true; aviso('Levado para a letra. Dá para desfazer em Versões.'); }; };
  const terminar = async (aviso2) => {
    if (!rec) return; const g = rec, r = rid; rec = null; estado('parado'); if (metro) { metro.parar(); metro = null; }
    const textoLeg = await fechaLegenda(); const cru = await g.parar(); await fila;
    if (textoLeg.length) mostraTexto(textoLeg);
    if (cru.blob.size < 200) { await apagarRascunho(r); msg.textContent = 'Não gravou nada. Tente de novo.'; return; }
    msg.textContent = 'Salvando…'; const { blob, dur } = await finalizar(cru.blob, cru.dur, g.comMetro ? latMs() : 0);
    const f = await adicionarFaixa(p.id, blob, { nome: await proximoNome(p.id, modo), inst: modo, tipo: 'gravacao', dur });
    await apagarRascunho(r); if (g.arquivo) await descartar(g.arquivo); msg.textContent = (aviso2 || 'Gravação salva.') + ' ' + mmss(dur); aviso('Gravação salva em "' + f.nome + '".'); tempo.textContent = '0:00'; listarFaixas(p, ctx);
  };
  rb.onclick = async () => {
    if (contando) { contando = false; if (metro) { metro.parar(); metro = null; } rec = null; estado('parado'); msg.textContent = 'Contagem cancelada.'; return; }
    if (rec) return terminar();
    try {
      barras = []; rid = 'r' + Date.now().toString(36); const inst = modo;
      rec = new (temNativo() ? GravadorNativo : Gravador)({
        pausa: (m) => { estado('pausado'); fechaLegenda(); msg.textContent = 'Gravação pausada: ' + m + '. Toque em Continuar para seguir.'; aviso('Gravação pausada.'); },
        nivel: ({ pico, rms, seg, estado: e }) => { tempo.textContent = mmss(seg); $('#nv').style.width = Math.min(100, Math.round(rms * 400)) + '%'; const a = $('#alerta'); a.textContent = pico > .98 ? 'Muito alto: afaste um pouco do microfone.' : (e === 'gravando' && rms < .004 && seg > 3 ? 'Quase sem som: aproxime do microfone.' : ''); const t = performance.now(); if (t - ultimo > 50 && e === 'gravando') { ultimo = t; barras.push(Math.min(1, rms * 5)); } desenharOnda(); },
        pedaco: (b, n) => { fila = fila.then(() => salvarPedaco(rid, n, b, { projetoId: p.id, inst, mime: b.type, em: Date.now() })).catch(() => {}); },
        erro: (m) => { aviso(m); terminar('Gravação interrompida, mas guardada.'); },
      });
      const nC = +$('#mt-n').value, manter = $('#mt-t').checked; rec.comMetro = nC > 0 || manter; try { localStorage.setItem(LAT, String(Math.max(0, Math.min(400, +$('#mt-l').value || 0)))); } catch (e) {} const  bpmV = Math.max(40, Math.min(220, +$('#mt-b').value || 100)), comp = $('#mt-c').value;
      if (bpmV !== p.bpm || comp !== p.compasso) { const q = await obter(p.id); if (q) { q.bpm = bpmV; q.compasso = comp; await salvar(q); p.bpm = bpmV; p.compasso = comp; } }
      if (nC > 0 || manter) {
        const ac = contexto(); if (ac.state === 'suspended') await ac.resume(); msg.textContent = nC > 0 ? 'Contagem…' : 'Gravando…';
        contando = nC > 0; const iniciaGrav = async () => { contando = false; if (!rec) return; try { await rec.iniciar(); estado('gravando'); msg.textContent = 'Gravando… cada trecho é salvo na hora.'; ligaLegenda(); } catch (e) { rec = null; estado('parado'); msg.textContent = erroAmigavel(e); aviso(erroAmigavel(e)); } };
        if (metro) metro.parar();
        metro = iniciarMetronomo({ ac, bpm: bpmV, comp, contagem: nC, continuar: manter, aoBatida: (i, f, cont) => { if (cont) msg.textContent = 'Contagem… ' + (i + 1); }, aoFimContagem: iniciaGrav });
        if (nC === 0) await iniciaGrav();
        return;
      }
      await rec.iniciar(); estado('gravando'); msg.textContent = 'Gravando… cada trecho é salvo na hora.'; ligaLegenda();
    } catch (e) { rec = null; estado('parado'); msg.textContent = erroAmigavel(e); aviso(erroAmigavel(e)); }
  };
  pb.onclick = () => { if (!rec) return; if (rec.estado === 'gravando') { rec.pausar(); fechaLegenda(); estado('pausado'); msg.textContent = 'Pausado.'; } else { rec.continuar(); estado('gravando'); msg.textContent = 'Gravando…'; ligaLegenda(); } };
  $('#imp').onclick = () => $('#impf').click();
  $('#impf').onchange = async (e) => {
    const fs = [...e.target.files]; e.target.value = ''; let n = 0;
    for (const f of fs) { if (!/^audio\//.test(f.type) && !/\.(wav|mp3|m4a|aac|ogg|opus|webm|flac)$/i.test(f.name)) continue; let dur = 0; try { dur = (await decodificar(f)).duration; } catch (x) { aviso('Não consegui ler "' + f.name + '".'); continue; }
      await adicionarFaixa(p.id, f, { nome: f.name.replace(/\.[^.]+$/, '').slice(0, 60), inst: modo, tipo: 'arquivo', dur }); n++; }
    if (n) { aviso(n + ' áudio(s) importado(s). O arquivo original foi mantido.'); listarFaixas(p, ctx); }
  };
  pendentes($('#pend'), ctx); listarFaixas(p, ctx); desenharOnda();
}

// Sair da tela ou fechar o app no meio da gravação: salva o que já foi gravado.
export async function sair() { if (rec) { const g = rec, r = rid; rec = null; if (g instanceof GravadorNativo) { try { await g.parar({ ler: false }); } catch (e) {} return; } try { const cru = await g.parar(); await fila; const { blob, dur } = await finalizar(cru.blob, cru.dur, g.comMetro ? latMs() : 0); const pend = (await pedacosPendentes()).find((x) => x.rid === r); if (pend && blob.size > 200) { await adicionarFaixa(pend.projetoId, blob, { nome: 'Gravação ' + new Date().toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }), inst: pend.inst || 'voz', tipo: 'gravacao', dur }); await apagarRascunho(r); aviso('Gravação salva.'); } } catch (e) {} } }

// ---------- recuperar gravação interrompida ----------
export async function pendentes(box, ctx) {
  if (!box) return; const l = (await pedacosPendentes()).filter((x) => !(rec && x.rid === rid)); const nat = (await sobras()).filter((x) => x.bytes > 2000);
  if (!l.length && !nat.length) { box.innerHTML = ''; return; }
  const natHtml = nat.map((x) => `<div class="item" style="flex-direction:column;align-items:stretch;border-color:var(--ouro);margin-bottom:10px"><b>Gravação guardada no aparelho (${mmss(Math.max(0, (x.bytes - 44) / 2 / 48000))})</b><small class="mute">O app foi fechado no meio ou a gravação não chegou a ser salva. Dá para recuperar.</small><div class="duas" style="margin-top:8px"><button class="ouro" data-nrec="${esc(x.arquivo)}">Recuperar</button><button class="perigo" data-ndesc="${esc(x.arquivo)}">Descartar</button></div></div>`).join('');
  box.innerHTML = natHtml + l.map((x) => `<div class="item" style="flex-direction:column;align-items:stretch;border-color:var(--ouro);margin-bottom:10px"><b>Gravação interrompida (${mmss(x.pedacos.length)})</b><small class="mute">O app foi fechado no meio. Dá para recuperar o que foi gravado.</small><div class="linha"><button class="ouro" data-rec="${x.rid}">Recuperar</button><button class="perigo" data-desc="${x.rid}">Descartar</button></div></div>`).join('');
  box.querySelectorAll('[data-nrec]').forEach((b) => (b.onclick = async () => { b.disabled = true; try { const blob = await lerArquivo(b.dataset.nrec); const np = novoProjeto('Gravação recuperada'); await salvar(np); const fin = await finalizar(blob, 0); await adicionarFaixa(np.id, fin.blob, { nome: 'Gravação recuperada', inst: 'voz', tipo: 'gravacao', dur: fin.dur }); await descartar(b.dataset.nrec); aviso('Gravação recuperada.'); ctx.ir('/projeto/' + np.id); } catch (e) { b.disabled = false; aviso('Não consegui recuperar. O arquivo continua guardado.'); } }));
  box.querySelectorAll('[data-ndesc]').forEach((b) => (b.onclick = async () => { if (!confirm('Descartar essa gravação? Isso não dá para desfazer.')) return; await descartar(b.dataset.ndesc); pendentes(box, ctx); }));
  box.querySelectorAll('[data-rec]').forEach((b) => (b.onclick = async () => {
    const x = l.find((y) => y.rid === b.dataset.rec); const blob = new Blob(x.pedacos.map((q) => q.blob), { type: x.mime || x.pedacos[0].blob.type });
    let pid = x.projetoId; if (!(await obter(pid))) { const np = novoProjeto('Gravação recuperada'); await salvar(np); pid = np.id; }
    const fin = await finalizar(blob, x.pedacos.length);
    await adicionarFaixa(pid, fin.blob, { nome: 'Gravação recuperada', inst: x.inst || 'voz', tipo: 'gravacao', dur: fin.dur }); await apagarRascunho(x.rid); aviso('Gravação recuperada.'); ctx.ir('/projeto/' + pid);
  }));
  box.querySelectorAll('[data-desc]').forEach((b) => (b.onclick = async () => { if (!confirm('Descartar essa gravação interrompida? Isso não dá para desfazer.')) return; await apagarRascunho(b.dataset.desc); pendentes(box, ctx); }));
}

// ---------- cortar início e fim (cria faixa nova, mantém a original) ----------
async function cortar(p, f, depois) {
  const m = await obterMidia(f.midiaId); if (!m) return aviso('Áudio não encontrado.');
  let buf; try { buf = await decodificar(m.blob); } catch (e) { return aviso('Não consegui abrir esse áudio para cortar.'); }
  const sh = document.createElement('div'); sh.className = 'folha'; const d = buf.duration, pk = picos(buf, 160);
  sh.innerHTML = `<div class="tela"><div class="linha"><h2 style="flex:1;margin:0">Cortar "${esc(f.nome)}"</h2><button id="cx">Fechar</button></div>
  <p class="mute peq">Arraste para escolher o começo e o fim. A gravação original continua guardada; o corte vira uma faixa nova.</p>
  <canvas id="cv" style="width:100%;height:110px;background:var(--card);border-radius:14px"></canvas>
  <label class="campo"><span>Começo: <b id="l0">0:00.0</b></span><input type="range" id="c0" min="0" max="${d}" step="0.01" value="0"></label>
  <label class="campo"><span>Fim: <b id="l1">${d.toFixed(1)}s</b></span><input type="range" id="c1" min="0" max="${d}" step="0.01" value="${d}"></label>
  <div class="linha"><button id="ouv">Ouvir trecho</button><button class="ouro" id="sv" style="flex:1">Salvar corte como faixa nova</button></div></div>`;
  document.body.appendChild(sh);
  const cv = $('#cv', sh), au = new Audio(URL.createObjectURL(m.blob)); let a = 0, z = d;
  const pintar = () => { const r = cv.getBoundingClientRect(), dpr = window.devicePixelRatio || 1; cv.width = Math.round(r.width * dpr); cv.height = Math.round(r.height * dpr); const g = cv.getContext('2d'), w = cv.width, h = cv.height, bw = w / pk.length;
    pk.forEach((v, i) => { const t = (i / pk.length) * d, dentro = t >= a && t <= z; g.fillStyle = dentro ? '#5B3DF5' : '#B7C0D4'; const bh = Math.max(2, v * h * .95); g.fillRect(i * bw, (h - bh) / 2, Math.max(1, bw - 1), bh); }); };
  const mover = () => { a = Math.min(+$('#c0', sh).value, +$('#c1', sh).value - .05); z = Math.max(+$('#c1', sh).value, a + .05); $('#l0', sh).textContent = a.toFixed(1) + 's'; $('#l1', sh).textContent = z.toFixed(1) + 's'; pintar(); };
  $('#c0', sh).oninput = $('#c1', sh).oninput = mover; setTimeout(mover, 0);
  $('#ouv', sh).onclick = () => { au.pause(); au.currentTime = a; au.play(); const t = setInterval(() => { if (au.paused || au.currentTime >= z) { au.pause(); clearInterval(t); } }, 40); };
  const fechar = () => { au.pause(); sh.remove(); };
  $('#cx', sh).onclick = fechar;
  $('#sv', sh).onclick = async () => { const w = paraWav(buf, a, z); await adicionarFaixa(p.id, w, { nome: f.nome + ' (corte)', inst: f.inst, tipo: 'corte', dur: z - a, origem: f.id }); aviso('Corte salvo. A original foi mantida.'); fechar(); depois(); };
}
