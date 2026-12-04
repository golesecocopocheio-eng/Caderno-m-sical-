import { $, esc, aviso } from './util.js';
import { listar, obter, salvar } from '../dados/banco.js';
import { contexto } from '../audio/wav.js';
import { iniciarMetronomo, COMPASSOS, toque } from '../audio/metronomo.js';

let M = null, taps = [];
const parar = () => { if (M) { M.parar(); M = null; } };
export function sair() { parar(); }
export async function tela() {
  const l = await listar();
  return `<main class="tela"><h1>Metrônomo</h1><p class="mute">Marque o andamento antes de gravar. Use fones se for gravar junto, para o clique não entrar no microfone.</p>
  <div class="card"><div style="text-align:center"><b id="mb" style="font-size:56px;line-height:1">100</b><div class="mute">BPM</div></div>
  <input type="range" id="bp" min="40" max="220" value="100" aria-label="Andamento em BPM" style="width:100%;margin:10px 0">
  <div class="duas"><button id="mm" aria-label="Diminuir 1 BPM" style="min-height:48px">−1</button><button id="mp" aria-label="Aumentar 1 BPM" style="min-height:48px">+1</button></div>
  <div class="duas" style="margin-top:8px"><button id="tap" style="min-height:56px">Toque no ritmo (tap)</button><label class="campo"><span>Compasso</span><select id="cp">${Object.keys(COMPASSOS).map((k) => `<option>${k}</option>`).join('')}</select></label></div>
  <div id="pts" style="display:flex;gap:8px;justify-content:center;margin:14px 0;flex-wrap:wrap" aria-hidden="true"></div>
  <button class="ouro cta" id="mgo">▶ Ligar o metrônomo</button><p class="mute peq">No 6/8 e no 12/8 o BPM conta a semínima pontuada (grupos de 3 colcheias).</p></div>
  <h2>Usar em uma música</h2>${l.length ? `<label class="campo"><span>Música</span><select id="mp-p">${l.map((p) => `<option value="${esc(p.id)}">${esc(p.titulo)} (${p.bpm} BPM${p.compasso ? ', ' + p.compasso : ''})</option>`).join('')}</select></label><div class="duas"><button id="mu">Carregar da música</button><button id="ms" class="ouro">Salvar nesta música</button></div><p class="mute peq">A gravação usa o BPM e o compasso salvos na música.</p>` : '<p class="mute">Crie uma música para guardar o andamento nela.</p>'}</main>`;
}
export function ligar(ctx) {
  parar(); const bp = $('#bp'), pts = $('#pts');
  const desenhaPts = () => { const n = COMPASSOS[$('#cp').value].n; pts.innerHTML = Array.from({ length: n }, (_, i) => `<span data-pt="${i}" style="width:22px;height:22px;border-radius:50%;background:#DDE3EE;display:inline-block"></span>`).join(''); };
  const sync = () => { $('#mb').textContent = bp.value; if (M) M.bpm(+bp.value); };
  bp.oninput = sync; $('#mm').onclick = () => { bp.value = Math.max(40, +bp.value - 1); sync(); }; $('#mp').onclick = () => { bp.value = Math.min(220, +bp.value + 1); sync(); };
  $('#tap').onclick = () => { const v = toque(taps); if (v) { bp.value = Math.max(40, Math.min(220, v)); sync(); } };
  $('#cp').onchange = () => { const on = !!M; parar(); desenhaPts(); $('#mgo').textContent = '▶ Ligar o metrônomo'; if (on) liga(); }; desenhaPts();
  const liga = () => { const ac = contexto(); if (ac.state === 'suspended') ac.resume(); M = iniciarMetronomo({ ac, bpm: +bp.value, comp: $('#cp').value, aoBatida: (i, forte) => { document.querySelectorAll('[data-pt]').forEach((e) => (e.style.background = +e.dataset.pt === i ? (forte ? '#5B3DF5' : '#8C9BFF') : '#DDE3EE')); } }); $('#mgo').textContent = '⏸ Parar'; };
  $('#mgo').onclick = () => { if (M) { parar(); $('#mgo').textContent = '▶ Ligar o metrônomo'; document.querySelectorAll('[data-pt]').forEach((e) => (e.style.background = '#DDE3EE')); } else liga(); };
  const sel = $('#mp-p'); if (sel) {
    $('#mu').onclick = async () => { const p = await obter(sel.value); if (!p) return; bp.value = Math.max(40, Math.min(220, p.bpm || 100)); $('#cp').value = p.compasso && COMPASSOS[p.compasso] ? p.compasso : '4/4'; sync(); desenhaPts(); };
    $('#ms').onclick = async () => { const p = await obter(sel.value); if (!p) return; p.bpm = +bp.value; p.compasso = $('#cp').value; await salvar(p); aviso('Andamento salvo em "' + p.titulo + '".'); };
  }
}
