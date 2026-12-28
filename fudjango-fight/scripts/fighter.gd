class_name Fighter
extends Node3D
## Lógica de um lutador: movimento, golpes, combos, especiais, defesa,
## contra-ataque, esquiva 3D, vida e energia. Atualizado pela luta via step().

signal struck(attacker: Fighter, defender: Fighter, result: String, atk: Dictionary, point: Vector3)
signal special_started(f: Fighter, kind: String)
signal super_hit(f: Fighter, n: int, point: Vector3)
signal spawn_projectile(f: Fighter, atk: Dictionary)
## eventos do sistema de superpoderes: tr_in, tr_out, def, counter, combo, ult_start, blink, thorns
signal power_event(f: Fighter, kind: String, text: String)

const GRAVITY := 40.0     # pulo rápido e firme (subida e descida curtas)
const JUMP_V := 11.6
const ARENA_HALF := 8.6
const MAX_HP := 1000.0
const MAX_EN := 100.0

class FInput:
	var x := 0          # -1, 0, 1 (mundo)
	var down := false
	var up := false
	var jump := false   # apertado neste quadro
	var punch := false    # A: soco rápido
	var punch_h := false  # B: soco forte
	var kick := false     # X: chute rápido
	var kick_h := false   # Y: chute forte
	var block := false  # segurando
	var block_pressed := false
	var special := false
	var super_ := false
	var transform := false   # botão TRF: transformação
	var charge := false      # TRF segurado: carrega a energia (não é apagado a cada quadro)
	func clear_presses() -> void:
		jump = false; punch = false; kick = false; punch_h = false; kick_h = false; special = false; super_ = false; block_pressed = false
		transform = false

# ---- MESMA FORÇA PARA TODOS (pedido do Sanka, 26/12/2026): o dano sai só destas tabelas, nunca da ficha.
## poder = 90 no total, super = 330 no total, turbo = +20%. Golpe de vários acertos, vários tiros ou
## captura divide o total (_dano_igual): ninguém bate mais forte por ter mais acertos.
const VEL_IGUAL := 1.0        # andar, correr e investida: igual para todos (27/12/2026)
const TURBO_VEL := 1.15       # turbo: +15% de velocidade, igual para todos
const RECARGA := 0.5          # energia ganha lutando: 50% para TODOS, sem exceção (pedido do Sanka, 27/12/2026)
const DANO_PODER := 90.0
const DANO_SUPER := 330.0
const TURBO_DANO := 1.2
const CAP_PARTE := 0.6        # poder que prende: 40% na pancada, 60% ao soltar
const ALMA_PARTE := 40.0 / 330.0   # Desenha a Alma (Mathias): a alma leva a parte dela de dentro do total

# ---- QUEBRA DE GUARDA (documento de combos do Sanka, 26/12/2026): defender gasta a guarda; golpe pesado gasta mais.
## Guarda zerada = QUEBRA: fica tonto e aberto. Sem defender por GUARDA_ESPERA ela volta sozinha. Igual para todos.
const GUARDA_MAX := 100.0
const GUARDA_ESPERA := 1.2
const GUARDA_VOLTA := 22.0      # por segundo
const GUARDA_LEVE := 9.0
const GUARDA_MEDIO := 15.0
const GUARDA_PODER := 25.0
const GUARDA_PESADO := 34.0     # três golpes pesados defendidos seguidos quebram
const QUEBRA_T := 0.9
const QUEBRA_GOLPES := 6         # depois da quebra leva no máximo isto; no último cai e pode se levantar
# ---- COMBO AÉREO: ↓ + B (soco pesado agachado) lança o adversário; no ar ele leva até AR_MAX golpes
const AR_MAX := 3
const AR_GRAV := 0.52           # quem foi lançado cai mais devagar, para dar tempo de subir e bater
const LANCA_V := 7.0
const LANCA_PULO := 0.76        # o pulo atrás de quem foi lançado é mais baixo, para os dois ficarem na tela

# ---- golpes normais (tempo em segundos)
const ATK := {
	"hp": {"startup": 0.16, "active": 0.09, "recovery": 0.3, "dmg": 85.0, "reach": 1.45, "hy": 1.35, "hitstun": 0.48, "blockstun": 0.26, "push": 3.2, "sound": "kick", "limb": "hand_n", "knockdown": false},
	"lk": {"startup": 0.1, "active": 0.1, "recovery": 0.26, "dmg": 50.0, "reach": 1.55, "hy": 0.3, "hitstun": 0.38, "blockstun": 0.2, "push": 1.8, "sound": "kick", "limb": "foot_n", "low": true},
	"cp": {"startup": 0.07, "active": 0.08, "recovery": 0.15, "dmg": 32.0, "reach": 1.2, "hy": 0.8, "hitstun": 0.3, "blockstun": 0.16, "push": 1.4, "sound": "punch", "limb": "hand_n", "chain_k": "lk"},
	"p1": {"startup": 0.07, "active": 0.08, "recovery": 0.14, "dmg": 40.0, "reach": 1.3, "hy": 1.3, "hitstun": 0.32, "blockstun": 0.18, "push": 1.6, "sound": "punch", "chain_p": "p2", "chain_k": "k1", "limb": "hand_n"},
	"p2": {"startup": 0.08, "active": 0.08, "recovery": 0.18, "dmg": 45.0, "reach": 1.35, "hy": 1.3, "hitstun": 0.34, "blockstun": 0.2, "push": 1.8, "sound": "punch", "chain_k": "k2", "limb": "hand_f"},
	"k1": {"startup": 0.11, "active": 0.1, "recovery": 0.24, "dmg": 60.0, "reach": 1.6, "hy": 0.9, "hitstun": 0.36, "blockstun": 0.22, "push": 2.2, "sound": "kick", "chain_k": "k2", "limb": "foot_n"},
	"k2": {"startup": 0.13, "active": 0.12, "recovery": 0.34, "dmg": 80.0, "reach": 1.65, "hy": 1.2, "hitstun": 0.5, "blockstun": 0.26, "push": 3.0, "sound": "kick", "knockdown": true, "limb": "foot_n"},
	"el": {"startup": 0.09, "active": 0.08, "recovery": 0.22, "dmg": 55.0, "reach": 1.05, "hy": 1.3, "hitstun": 0.4, "blockstun": 0.2, "push": 2.2, "sound": "punch", "limb": "hand_n"},
	"kn": {"startup": 0.1, "active": 0.1, "recovery": 0.26, "dmg": 62.0, "reach": 1.0, "hy": 0.95, "hitstun": 0.45, "blockstun": 0.22, "push": 2.6, "sound": "kick", "limb": "knee_n"},
	"jp": {"startup": 0.06, "active": 0.2, "recovery": 0.1, "dmg": 45.0, "reach": 1.2, "hy": 1.0, "hitstun": 0.34, "blockstun": 0.18, "push": 1.5, "sound": "punch", "limb": "hand_n", "overhead": true},
	"jk": {"startup": 0.08, "active": 0.25, "recovery": 0.1, "dmg": 62.0, "reach": 1.45, "hy": 0.6, "hitstun": 0.4, "blockstun": 0.2, "push": 2.0, "sound": "kick", "limb": "foot_n", "overhead": true},
}
# ---- combos: golpe atual -> botão apertado durante a janela -> próximo golpe
const CHAINS := {
	"p1": {"punch": "p2", "punch_h": "hp", "kick": "k1", "kick_h": "k2"},
	"p2": {"punch_h": "hp", "kick": "k2", "kick_h": "k2"},
	"hp": {"kick_h": "k2", "kick": "k1"},
	"k1": {"kick": "k2", "kick_h": "k2", "punch_h": "hp"},
	"cp": {"kick": "lk", "kick_h": "lk", "punch_h": "hp"},
	"lk": {"punch": "cp", "punch_h": "cp"},
	"jp": {"kick": "jk", "kick_h": "jk"},
	"el": {"kick": "kn", "kick_h": "kn", "punch_h": "hp"},   # cotovelada -> joelhada -> gancho/chute alto
	"kn": {"punch_h": "hp", "kick_h": "k2"},
}

const SPC := {
	"projectile": {"startup": 0.28, "active": 0.05, "recovery": 0.3, "dmg": 70.0, "chip": 0.15, "hitstun": 0.45, "blockstun": 0.25, "push": 2.0, "sound": "special"},
	"dash": {"limb": "hand_n", "startup": 0.12, "active": 0.38, "recovery": 0.32, "dmg": 90.0, "reach": 1.2, "hy": 1.1, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 12.0},
	"spin": {"limb": "foot_n", "startup": 0.1, "active": 0.5, "recovery": 0.3, "dmg": 52.0, "reach": 1.6, "hy": 1.0, "chip": 0.1, "hitstun": 0.35, "blockstun": 0.2, "push": 1.4, "hits": 2, "sound": "kick", "speed": 3.0},
	"sweep": {"startup": 0.16, "active": 0.16, "recovery": 0.38, "dmg": 88.0, "reach": 2.25, "hy": 0.4, "chip": 0.15, "low": true, "hitstun": 0.5, "blockstun": 0.28, "push": 2.5, "knockdown": true, "sound": "thunder"},
	"super": {"startup": 0.25, "active": 0.35, "recovery": 0.6, "dmg": 330.0, "reach": 1.6, "hy": 1.0, "sound": "special", "speed": 11.0},
	# poderes de comando do Kelvin (_kv_update)
	"kv_tornado": {"partes": 4.0, "startup": 0.12, "active": 0.66, "recovery": 0.22, "dmg": 27.0, "hits": 4, "reach": 1.35, "hy": 1.1, "chip": 0.1, "hitstun": 0.4, "blockstun": 0.22, "push": 1.0, "knockdown": true, "kb": 1.7, "sound": "kick", "speed": 3.0},
	"kv_fogo": {"partes": 1.0, "startup": 0.56, "active": 0.05, "recovery": 0.26, "dmg": 92.0, "chip": 0.15, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "special"},
	"kv_escorrega": {"partes": 1.17, "startup": 0.1, "active": 0.4, "recovery": 0.24, "dmg": 90.0, "reach": 0.95, "hy": 0.45, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 0.6, "sound": "kick", "speed": 9.0},
	"kv_gelo": {"partes": 5.0, "startup": 0.3, "active": 0.54, "recovery": 0.2, "dmg": 23.0, "chip": 0.12, "hitstun": 0.42, "blockstun": 0.2, "push": 0.8, "sound": "special"},
	"kv_malabar": {"partes": 2.3, "startup": 0.62, "active": 0.32, "recovery": 0.22, "dmg": 46.0, "chip": 0.12, "hitstun": 0.62, "blockstun": 0.25, "push": 0.8, "sound": "kick"},
	# poderes de comando do Sanka (scripts/sanka_fx.gd). "partes": em quantas partes o dano igual para todos se divide
	"sk_cordas": {"startup": 0.32, "active": 0.3, "recovery": 0.24, "dmg": 30.0, "partes": 3.0, "chip": 0.12, "hitstun": 0.45, "blockstun": 0.2, "push": 0.9, "sound": "special"},
	"sk_loop": {"startup": 0.34, "active": 0.05, "recovery": 0.26, "dmg": 30.0, "partes": 3.0, "chip": 0.12, "hitstun": 0.45, "blockstun": 0.22, "push": 0.5, "sound": "special"},
	"sk_joelhos": {"startup": 0.12, "active": 0.42, "recovery": 0.28, "dmg": 90.0, "partes": 1.0, "reach": 1.15, "hy": 0.7, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"sk_fora": {"startup": 0.38, "active": 0.05, "recovery": 0.28, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 1.4, "sound": "special"},
	"sk_rebobina": {"startup": 0.3, "active": 0.08, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 4.4, "hy": 1.0, "chip": 0.1, "hitstun": 0.62, "blockstun": 0.3, "push": 0.0, "sound": "special"},
	# poderes de comando da Milly (scripts/milly_fx.gd). "fura": passa pela defesa comum
	"ml_agulha": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"ml_scratch": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"ml_patins": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"ml_grave": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"ml_faixa": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	# >>> poderes novos de todos (GERADO por tools/poderes_todos.py)
	"pd_ze_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_ze_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_ze_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_ze_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_ze_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_gaston_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_gaston_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_gaston_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_gaston_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_gaston_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_leo_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_leo_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_leo_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_leo_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_leo_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_barolo_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_barolo_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_barolo_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_barolo_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_barolo_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_jaguar_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_jaguar_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_jaguar_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_jaguar_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_jaguar_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_pantera_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_pantera_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_pantera_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_pantera_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_pantera_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_fabio_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_fabio_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_fabio_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_fabio_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_fabio_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_nikoloco_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_nikoloco_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_nikoloco_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_nikoloco_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_nikoloco_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_mamacadela_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_mamacadela_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_mamacadela_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_mamacadela_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_mamacadela_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_evilasio_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_evilasio_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_evilasio_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_evilasio_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_evilasio_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_jacare_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_jacare_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_jacare_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_jacare_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_jacare_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_macaco_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_macaco_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_macaco_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_macaco_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_macaco_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_puma_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_puma_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_puma_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_puma_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_puma_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_raposa_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_raposa_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_raposa_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_raposa_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_raposa_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_carneiro_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_carneiro_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_carneiro_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_carneiro_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_carneiro_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_touro_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_touro_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_touro_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_touro_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_touro_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_jurema_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_jurema_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_jurema_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_jurema_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_jurema_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_roqueiro_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_roqueiro_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_roqueiro_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_roqueiro_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_roqueiro_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_mathias_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_mathias_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_mathias_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_mathias_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_mathias_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_alexandre_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_alexandre_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_alexandre_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_alexandre_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_alexandre_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	"pd_lucas_meia": {"startup": 0.5, "active": 0.05, "recovery": 0.32, "dmg": 90.0, "partes": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.3, "push": 2.6, "fura": true, "knockdown": true, "sound": "special"},
	"pd_lucas_volta": {"startup": 0.2, "active": 0.62, "recovery": 0.24, "dmg": 45.0, "partes": 2.0, "hits": 2, "reach": 2.35, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.24, "push": 0.8, "knockdown": true, "sound": "special"},
	"pd_lucas_frente": {"startup": 0.14, "active": 0.42, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.1, "hy": 0.8, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 3.0, "knockdown": true, "sound": "kick", "speed": 9.0},
	"pd_lucas_baixo": {"startup": 0.42, "active": 0.1, "recovery": 0.34, "dmg": 90.0, "partes": 1.0, "reach": 3.4, "hy": 0.2, "low": true, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.0, "knockdown": true, "sound": "thunder"},
	"pd_lucas_tras": {"startup": 0.3, "active": 0.3, "recovery": 0.26, "dmg": 90.0, "partes": 1.0, "reach": 1.5, "hy": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.3, "push": 2.6, "knockdown": true, "sound": "punch"},
	# <<< poderes novos de todos
	# explosão em área (só de quem tem no kit, ex.: CHATGPT! do Alexandre): preparação longa, acerta dos dois lados
	"burst": {"startup": 1.15, "active": 0.2, "recovery": 0.5, "dmg": 78.0, "reach": 2.8, "hy": 1.0, "chip": 0.12, "hitstun": 0.55, "blockstun": 0.32, "push": 6.0, "sound": "special"},
}

## lutadores felinos que atacam com as garras em vez de socos
const CLAW_USERS := ["fujango"]
var char_id := "fujango"
var data := {}
var model: FighterModel
var opponent: Fighter
var inp := FInput.new()
var is_cpu := false
var training_dummy := false
var low_guard := false
var cd := {}            # dados de combate do lutador (CombatData)
var air_attacks_left := 1
var last_hit_y := 1.0   # altura do último golpe recebido (reação alta x baixa)
var last_hit_kind := "light"  # light, heavy, kick, special, air
var hypno_t := 0.0     # tempo restante hipnotizado (espiral sobre a cabeça)
## preso por um poder (garrafa, coqueteleira, vinil, gelo): não age até o tempo acabar
var cap_kind := ""
var cap_t := 0.0
var cap_dmg := 0.0
var cap_by: Fighter = null
## Mixagem Corporal (Milly): de cabeça para baixo e com os lados trocados por um tempo
var mix_t := 0.0

var pos := Vector2.ZERO
var vel := Vector2.ZERO
var facing := 1
var hp := MAX_HP
var parceiro_id := ""     # auxiliar desta luta ("" = regra antiga: dupla oficial, sem socorro)
var sem_apoio := false    # o chefão luta sozinho
## Carga do turbo: segurar TRF (sem energia para transformar) enche a barra com o poder do lutador.
## Parado e sem defesa enquanto carrega: qualquer golpe interrompe.
const CHARGE_RATE := 20.0   # energia por segundo
var charge_tick := 0.0
var energy := 0.0
var state := "idle"
var state_t := 0.0
var cur_atk := {}
var cur_name := ""
var hits_done := 0
var air_attack_used := false
var invuln := 0.0
var block_press_t := 9.0
var buffer := ""
var buffer_t := 0.0
var guarda := GUARDA_MAX  # quanto ainda aguenta defender
var guarda_t := 0.0       # tempo até a guarda voltar a encher
var quebrado := 0         # golpes que ainda pode levar nesta quebra (0 = não está quebrado)
var pulo_ar := false      # pulo que segue o lançador
var ar_left := 0          # golpes que ainda pode levar no ar depois de lançado (0 = não é combo aéreo)
var combo_taken := 0       # golpes recebidos em sequência (para o contador)
var stun_t := 0.0
var spin_angle := 0.0
var dodge_z := 0.0
var dodge_cd := 0.0
var super_victim := false
var cinematic := false
var super_step := 0
var anim_t := 0.0
var flash_t := 0.0
var speed_mul := 1.0
var super_var := ""         # supremo escolhido pela direção: "", "frente" ou "tras" (kit "ults")
var gelado_t := 0.0         # Chuva de Gelo: tempo restante andando mais devagar
const GELADO_T := 2.6
const GELADO_VEL := 0.55
var cpu_escolhe := false    # CPU: sorteia os poderes de comando em vez de fazer o movimento
var sp_pedido := ""; var ult_pedido := ""
var jump_mul := 1.0     # altura do pulo própria de cada lutador
var jump_dir := 0
const PREJUMP_T := 0.05  # preparação do pulo (joelhos dobram antes do impulso)
var ko := false
var won_round := false
var running := false
var fwd_hold := 0.0      # tempo segurando para frente (caminhada acelerada)
var last_hit_pos := Vector3.INF   # para visualização das caixas
var last_hit_r := 0.0
var hitbox_active := false
var stat_try := 0
var stat_hit := 0
var last_fwd_tap := -9.0
var last_back_tap := -9.0
const RECUO_V := 7.0        # velocidade inicial do recuo rápido
const RECUO_FREIO := 22.0   # freio do recuo (anda cerca de 1,1 m)
const RECUO_T := 0.3        # duração do recuo (18 passos)
var prev_dir := 0
# ---- superpoderes (ClanSuperPowerSystem)
var kit := {}
var transformed := false
var tr_t := 0.0          # tempo restante da transformação
var vidas := 0           # chefe com vidas extras (Gato Negro: 7); 0 = normal
var escala_uid := -1     # último golpe que acertou e o desconto de combo dele
var escala_val := 1.0
var forma_fixa := false  # transformação que não acaba (chefe)
## Chefão FUDJANGO (pedido do Sanka, 27/12/2026): uma barra de vida só, sem recargas, e mais forte.
## Aguenta CHEFE_VIDA vezes mais pancada e bate CHEFE_DANO vezes mais forte (além da forma Gato Negro).
var chefe := false
const CHEFE_VIDA := 1.4
const CHEFE_DANO := 1.12
var base_speed := 1.0
var def_t := 0.0         # tempo restante da defesa especial
var def_cd := 0.0        # espera até poder usar de novo
var def_type := ""
var combo_done := []     # botões do combo atual (para o combo exclusivo)
var multi_t := -9.0      # tempo do último acerto de um golpe de vários acertos
const GETUP_T := 0.55
var furia_t := 0.0       # furiosa com a provocação (Mama Condessa): anda mais rápido e vai para cima; a força não muda
var furia_ida := 0.0     # ida automática para cima do adversário (só se o jogador não estiver apertando nada)
var burst_cd := 0.0      # espera da explosão em área (não pode repetir sem parar)
var supreme := false     # 2º nível da transformação (kit "tr2", ex.: Fudjango Supremo)
const BURST_CD := 4.0
# ---- proteção contra golpe sem saída: repetir o mesmo golpe na mesma sequência segura cada vez menos
const VENTO_FASE := 0.6      # som de vento a 60% da preparação do golpe
const CONTRA_DMG := 1.1      # contra-golpe: 10% a mais de dano
const CONTRA_STUN := 0.1     # e 6 passos a mais de atordoamento
const PUNI_DMG := 1.1        # punição (golpe errado ou defendido): 10% a mais de dano
const STALE_MUL := 0.45      # quanto sobra do atordoamento a cada golpe repetido
const PUXA_QUEDA := 2.0       # golpe que puxa e derruba: velocidade para perto de quem bateu
const PUXA_MULTI := 2.4       # golpe que puxa e acerta várias vezes: puxão a cada acerto
const COMBO_MAX := 12        # sequência máxima: depois disso o adversário cai e pode se levantar
var combo_log := {}          # golpes já recebidos na sequência atual
var combo_uid := -1          # último golpe contado (golpes de vários acertos contam uma vez)
var stale := 0               # quantos golpes repetidos já vieram na sequência atual
static var _uid := 0
# ---- pulo e esquiva
const JUMP_BUF_T := 0.25     # pulo apertado durante um golpe fica guardado e sai assim que o golpe termina
const DODGE_TAP_T := 0.1     # esquiva: DEF e direção apertados juntos (quem já vinha andando defende)
const BUFFER_T := 0.2        # memória do botão apertado um pouco antes da hora (toque no celular)
var jump_buf := 0.0
var dir_t := 9.0             # tempo desde que a direção atual foi apertada
var held_x := 0


func setup(id: String) -> void:
	char_id = id
	data = CharDB.get_char(id)
	# "speed" e "power" da ficha só mudam o jeito de se mexer (peso e leveza no desenho), nunca a luta
	speed_mul = VEL_IGUAL
	cd = CombatData.get_for(id)
	jump_mul = float(cd.jump)   # altura do pulo: do estilo de luta
	kit = ClanSuperPowerSystem.kit(id)
	base_speed = speed_mul
	model = FighterModel.new()
	add_child(model)
	model.build(id)


func reset_round(x: float) -> void:
	pos = Vector2(x, 0); vel = Vector2.ZERO
	hp = MAX_HP
	state = "intro"; state_t = 0.0
	cur_atk = {}; invuln = 0; combo_taken = 0; guarda = GUARDA_MAX; guarda_t = 0.0; quebrado = 0; ar_left = 0; pulo_ar = false; spin_angle = 0; dodge_z = 0
	super_victim = false; cinematic = false; ko = false; won_round = false
	model.show_fx("bolt", false); model.show_fx("aura", false)
	model.reset_visual()
	if transformed:
		transformed = false
		model.set_power_mode(false, {})
	supreme = false
	tr_t = 0.0; def_t = 0.0; def_cd = 0.0; def_type = ""; speed_mul = base_speed; combo_done = []; burst_cd = 0.0; furia_t = 0.0; furia_ida = 0.0; gelado_t = 0.0; sp_pedido = ""; ult_pedido = ""
	combo_log = {}; combo_uid = -1; stale = 0; jump_buf = 0.0
	facing = 1 if x < 0 else -1
	_update_transform()


func on_ground() -> bool:
	return pos.y <= 0.001


func dir_rel() -> int:
	# +1 = para frente (na direção do adversário), -1 = para trás
	return inp.x * facing


func can_act() -> bool:
	return state in ["idle", "walk", "block", "crouch"]


func set_state(s: String) -> void:
	if state == "charge" and s != "charge" and s != "idle":
		_end_charge()
	state = s
	state_t = 0.0


# ============================================================ passo de simulação
func step(dt: float) -> void:
	hitbox_active = false
	anim_t += dt
	state_t += dt
	block_press_t += dt
	hypno_t = maxf(hypno_t - dt, 0.0)
	mix_t = maxf(mix_t - dt, 0.0)
	gelado_t = maxf(gelado_t - dt, 0.0)
	invuln -= dt
	dodge_cd -= dt
	flash_t -= dt
	dir_t += dt
	if inp.x != held_x:
		held_x = inp.x; dir_t = 0.0
	if state != "attack": jump_buf -= dt
	if inp.block_pressed:
		block_press_t = 0.0
	if state in ["idle", "walk", "block", "jump", "crouch"]:
		combo_taken = 0
	_track_dir()
	feed_input()
	_power_timers(dt)
	buffer_t -= dt
	if buffer_t <= 0:
		buffer = ""

	match state:
		"intro", "victory", "defeat", "frozen":
			vel.x = 0
		"idle", "walk", "block", "crouch":
			_ground_control(dt)
		"prejump":
			if inp.x != 0: jump_dir = inp.x
			if state_t >= PREJUMP_T:
				set_state("jump"); air_attack_used = false; air_attacks_left = int(cd.get("air_attacks", 1))
				vel.y = JUMP_V * (LANCA_PULO if pulo_ar else jump_mul); pulo_ar = false; vel.x = jump_dir * 4.6 * speed_mul * _lento()
				Sfx.play("whoosh", 1.6, 0.5)
		"jump":
			_air_control(dt)
		"attack":
			_attack_update(dt)
		"special":
			_special_update(dt)
		"super":
			_super_update(dt)
		"hitstun", "blockstun":
			vel.x = move_toward(vel.x, 0, 14 * dt)
			if state_t >= stun_t:
				set_state("jump" if not on_ground() else "idle")
		"stagger":
			vel.x = 0
			if state_t >= stun_t:
				set_state("idle")
		"captured":
			vel.x = 0
			if cap_kind == "rede":
				# os peixes mordem quem está na rede (nunca derruba sozinho: o golpe final é ao soltar)
				var m0 := int(maxf(state_t - dt, 0.0) / MORDIDA_T)
				if int(state_t / MORDIDA_T) > m0 and state_t < cap_t:
					hp = maxf(hp - MORDIDA_DANO, minf(hp, 1.0))
			if state_t >= cap_t:
				_cap_release()
		"knockdown":
			if on_ground() and state_t > 0.25:
				vel.x = move_toward(vel.x, 0, 20 * dt)
			if state_t > 1.0 and not ko and on_ground():
				set_state("getup"); invuln = 0.5
		"getup":
			# levantar em etapas (senta, ajoelha, fica de pé): 0,55 s sem poder ser atingido
			if state_t > GETUP_T:
				set_state("idle")
		"transform":
			vel.x = 0
			if state_t >= 0.8:
				set_state("idle")
		"charge":
			_charge_update(dt)
		"transform_out":
			vel.x = move_toward(vel.x, 0, 20 * dt)
			if state_t >= 0.35:
				set_state("idle")
		"skill":
			vel.x = 0
			if state_t >= 0.55:
				set_state("idle")
		"recuo":
			vel.x = move_toward(vel.x, 0.0, RECUO_FREIO * speed_mul * dt)   # mesma distância para rápidos e lentos
			if state_t >= RECUO_T:
				set_state("idle")
		"dodge":
			dodge_z = sin(clampf(state_t / 0.42, 0, 1) * PI) * -1.3
			vel.x = 0
			if state_t >= 0.42:
				dodge_z = 0; set_state("idle")
		"superhit":
			vel = Vector2.ZERO

	# física
	if state not in ["superhit", "frozen"]:
		if not on_ground() or vel.y > 0:
			vel.y -= GRAVITY * (AR_GRAV if ar_left > 0 else 1.0) * dt
		pos += vel * dt
		if pos.y < 0:
			pos.y = 0
			if vel.y < 0:
				vel.y = 0
				if state == "jump":
					set_state("idle")
				elif state == "attack" and cur_name in ["jp", "jk"]:
					set_state("idle")
				elif state == "knockdown":
					vel.x *= 0.4
	pos.x = clampf(pos.x, -ARENA_HALF, ARENA_HALF)
	_update_transform()
	_animate(dt)


# ---- rede: estado compacto do lutador (quem cria a sala envia; o outro aplica)
func net_pack() -> Array:
	var tim := [float(cur_atk.get("startup", 0.1)), float(cur_atk.get("active", 0.1)), float(cur_atk.get("recovery", 0.1))] if not cur_atk.is_empty() else [0.1, 0.1, 0.1]
	return [pos.x, pos.y, vel.x, vel.y, facing, hp, energy, state, state_t, cur_name, String(cur_atk.get("kind", "")),
		tim, stun_t, dodge_z, spin_angle, cinematic, super_step, flash_t, ko, running, jump_dir, low_guard,
		last_hit_y, last_hit_kind, hypno_t, combo_taken, invuln, transformed, tr_t, def_t, def_type, supreme, mix_t, guarda, ar_left, super_var, gelado_t]


func net_apply(a: Array) -> void:
	pos = Vector2(a[0], a[1]); vel = Vector2(a[2], a[3]); facing = int(a[4])
	hp = float(a[5]); energy = float(a[6])
	if state != String(a[7]):
		state = String(a[7])
	state_t = float(a[8]); cur_name = String(a[9])
	var kind := String(a[10])
	if state == "attack" and ATK.has(cur_name):
		cur_atk = ClanSuperPowerSystem.mod_normal(char_id, cur_name, ATK[cur_name].duplicate(), transformed)
	elif state in ["special", "super"] and SPC.has(kind):
		cur_atk = SPC[kind].duplicate(); cur_atk["kind"] = kind
	else:
		cur_atk = {}
	if not cur_atk.is_empty():
		cur_atk.startup = a[11][0]; cur_atk.active = a[11][1]; cur_atk.recovery = a[11][2]
	stun_t = float(a[12]); dodge_z = float(a[13]); spin_angle = float(a[14]); cinematic = bool(a[15])
	super_step = int(a[16]); flash_t = float(a[17]); ko = bool(a[18]); running = bool(a[19])
	jump_dir = int(a[20]); low_guard = bool(a[21]); last_hit_y = float(a[22]); last_hit_kind = String(a[23])
	hypno_t = float(a[24]); combo_taken = int(a[25]); invuln = float(a[26])
	if a.size() > 30:
		var tr := bool(a[27])
		if tr != transformed:
			transformed = tr
			model.set_power_mode(tr, kit.get("tr", {}) if tr else {})
		tr_t = float(a[28]); def_t = float(a[29]); def_type = String(a[30])
		if a.size() > 31 and bool(a[31]) != supreme:
			supreme = bool(a[31])
			if transformed:
				model.set_power_mode(true, kit.get("tr2", {}) if supreme else kit.get("tr", {}))
		if a.size() > 32:
			if a.size() > 34:
				guarda = float(a[33]); ar_left = int(a[34])
			mix_t = float(a[32])   # Mixagem Corporal: aparece também para quem entrou na sala
		if a.size() > 36:
			super_var = String(a[35]); gelado_t = float(a[36])


func net_visual(dt: float) -> void:
	# só a parte visual (o cálculo da luta acontece no celular de quem criou a sala)
	anim_t += dt
	_update_transform()
	_animate(dt)


# ---- comandos de direção (↓↘→, ↓↙←, →→) para os golpes especiais
var dir_hist := []   # [código numérico relativo, tempo]


func _rel_code() -> int:
	# notação do teclado numérico, relativa ao adversário: 6 = frente, 4 = trás, 2 = baixo, 3 = baixo-frente...
	var d := dir_rel()
	var row := 0 if inp.down else (2 if inp.up else 1)
	var grid := [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
	return int(grid[row][d + 1])


func _track_dir() -> void:
	var c := _rel_code()
	if dir_hist.is_empty() or int(dir_hist[-1][0]) != c:
		dir_hist.append([c, anim_t])
		if dir_hist.size() > 12: dir_hist.pop_front()


func _seq_in(seq: Array, window: float) -> bool:
	# procura a sequência (em ordem) nos comandos recentes
	var i := 0
	for e in dir_hist:
		if anim_t - float(e[1]) > window: continue
		if int(e[0]) == int(seq[i]):
			i += 1
			if i >= seq.size(): return true
	return false


## poder de comando próprio (kit "cmds": Kelvin e Sanka; {movimento: poder}). "" = nenhum comando feito: valem os quatro especiais de sempre.
func _comando_extra() -> String:
	var cm: Dictionary = kit.get("cmds", {})
	if cm.is_empty(): return ""
	if sp_pedido != "": return sp_pedido
	var now := _rel_code()
	if _seq_in([2, 3, 6], 0.5) or (_seq_in([2, 6], 0.4) and now in [3, 6]): return String(cm.meia)     # ↓↘→
	if _seq_in([2, 1, 4], 0.5) or (_seq_in([2, 4], 0.4) and now in [1, 4]): return String(cm.volta)    # ↓↙←
	if _seq_in([4, 5, 6], 0.4) or (_seq_in([4, 6], 0.35) and now == 6): return String(cm.tras)         # ←→
	if _seq_in([6, 5, 6], 0.35): return String(cm.frente)                                              # →→
	if _seq_in([2, 5, 2], 0.45): return String(cm.baixo)                                               # ↓↓
	return ""


## a CPU sorteia um poder de comando que sirva para a distância (4 em cada 10 vezes; senão, os de sempre)
func _cpu_sorteia() -> void:
	sp_pedido = ""; ult_pedido = ""
	if not cpu_escolhe or not kit.has("cmds") or opponent == null: return
	if inp.special and not inp.block and randf() < 0.4:
		var d := absf(opponent.pos.x - pos.x)
		sp_pedido = String((kit.cpu_cmds["perto" if d < 1.7 else ("meio" if d < 3.2 else "longe")] as Array).pick_random())
		if energy < CharDB.SPECIAL_INFO[sp_pedido].cost: sp_pedido = ""
	if inp.super_: ult_pedido = ["", "frente", "tras"].pick_random()


## qual supremo sai agora: ULT, → + ULT ou ← + ULT (só para quem tem kit "ults")
func _super_direcao() -> String:
	var us: Dictionary = kit.get("ults", {})
	if us.is_empty(): return ""
	var v := ult_pedido if cpu_escolhe else ("frente" if dir_rel() > 0 else ("tras" if dir_rel() < 0 else ""))
	return v if us.has(v) else ""


func super_name(v: String) -> String:
	return String(kit.get("ults", {}).get(v, {}).get("name", ClanSuperPowerSystem.special_name(char_id, "super")))


func _special_from_motion() -> String:
	var ex := _comando_extra()
	if ex != "": return ex
	var now := _rel_code()
	if _seq_in([2, 3, 6], 0.5) or (_seq_in([2, 6], 0.4) and now in [3, 6]):
		return "projectile"   # ↓↘→ + SP
	if _seq_in([2, 1, 4], 0.5) or (_seq_in([2, 4], 0.4) and now in [1, 4]):
		return "spin"         # ↓↙← + SP
	if _seq_in([6, 5, 6], 0.35):
		return "dash"         # →→ + SP
	# atalhos simples (mais fáceis na tela do celular)
	if inp.down: return "sweep"
	if dir_rel() > 0: return "dash"
	if dir_rel() < 0: return "spin"
	return "projectile"


## Nome do especial que o botão SP soltaria agora (direção + DEF), para mostrar no botão.
func preview_special() -> String:
	if not kit.is_empty() and inp.block:
		return String(kit.get("def", {}).get("name", "Defesa"))
	var k := "projectile"
	if _comando_extra() != "": k = _comando_extra()
	elif inp.down: k = "sweep"
	elif dir_rel() > 0: k = "dash"
	elif dir_rel() < 0: k = "spin"
	return ClanSuperPowerSystem.special_name(char_id, ClanSuperPowerSystem.remap_special(char_id, k), transformed)


## Nomes fixos de cada botão para este lutador (A, B, X, Y, ULT, TRF).
func button_names() -> Dictionary:
	var d := {}
	for pair in [["a", "p1"], ["b", "hp"], ["x", "k1"], ["y", "k2"]]:
		var nm := ClanSuperPowerSystem.normal_name(char_id, pair[1], transformed)
		if nm != "": d[pair[0]] = nm
	d["ult"] = ClanSuperPowerSystem.special_name(char_id, "super")
	if not kit.is_empty():
		d["tr"] = String(kit.get("tr", {}).get("name", "transformar"))
	return d


## Guarda o botão apertado (também chamado durante a pausa de impacto, para não perder o toque).
func feed_input() -> void:
	if inp.jump and state not in ["jump", "prejump"] and on_ground():
		jump_buf = JUMP_BUF_T
	elif inp.punch or inp.punch_h or inp.kick or inp.kick_h or inp.special or inp.super_ or inp.transform:
		jump_buf = 0.0   # vale o último botão apertado
	if inp.special or inp.super_: _cpu_sorteia()
	# dois botões no mesmo toque: vale o mais forte (ULT > TRF > SP > fortes > leves), nenhum se perde de bobeira
	if inp.super_ and energy >= MAX_EN: _buffer("super")
	elif inp.transform: _buffer("transform")
	elif inp.special: _buffer("special")
	elif inp.punch_h: _buffer("punch_h")
	elif inp.kick_h: _buffer("kick_h")
	elif inp.punch: _buffer("punch")
	elif inp.kick: _buffer("kick")
	elif inp.super_: _buffer("super")   # ULT sem a barra cheia: guarda mesmo assim (não faz nada, como antes)
	if inp.block_pressed:
		block_press_t = 0.0


func _buffer(a: String) -> void:
	buffer = a
	buffer_t = BUFFER_T


func _face_opponent() -> void:
	if opponent and on_ground():
		var d := opponent.pos.x - pos.x
		if absf(d) > 0.05:
			facing = 1 if d > 0 else -1


func _ground_control(_dt: float) -> void:
	_face_opponent()
	# esquiva 3D: DEFESA e direção apertadas juntas. Quem já vinha andando e aperta DEF defende.
	if inp.block and inp.x != 0 and block_press_t <= DODGE_TAP_T and dir_t <= DODGE_TAP_T and dodge_cd <= 0:
		set_state("dodge"); invuln = 0.36; dodge_cd = 0.7
		Sfx.play("whoosh", 1.3)
		return
	if buffer == "super" and energy >= MAX_EN:
		buffer = ""; _start_special("super"); return
	if buffer == "transform":
		buffer = ""
		if not transformed and not kit.is_empty() and energy >= ClanSuperPowerSystem.TR_COST:
			_start_transform()
			return
		if transformed and not supreme and kit.has("tr2") and energy >= ClanSuperPowerSystem.TR_COST:
			_start_supreme()
			return
		# sem energia para transformar: segurando TRF, carrega o turbo
		if inp.charge and not kit.is_empty() and energy < MAX_EN:
			_start_charge()
			return
	if buffer == "special" and inp.block and not kit.is_empty():
		# DEF + SP: habilidade defensiva especial
		buffer = ""
		if def_cd <= 0.0 and energy >= ClanSuperPowerSystem.DEF_COST:
			_start_defense()
		return
	if buffer == "special":
		buffer = ""
		var kind := ClanSuperPowerSystem.remap_special(char_id, _special_from_motion())
		if kind == "burst" and burst_cd > 0.0:
			return
		if energy >= ClanSuperPowerSystem.special_cost(char_id, kind, CharDB.SPECIAL_INFO[kind].cost, transformed):
			_start_special(kind)
			return
	if buffer == "punch":
		buffer = ""
		combo_done = ["punch"]
		if inp.down: _start_attack("cp")
		elif dir_rel() > 0 and _close(): _start_attack("el")   # colado no adversário: cotovelada
		elif dir_rel() > 0: _start_attack("p2"); cur_atk["medio"] = true   # frente + A: soco médio
		else: _start_attack("p1")
		return
	if buffer == "kick":
		buffer = ""
		combo_done = ["kick"]
		if inp.down: _start_attack("lk")
		elif dir_rel() > 0 and _close(): _start_attack("kn")   # colado no adversário: joelhada
		elif dir_rel() > 0: _start_attack("k1"); _medio()     # frente + X: chute médio
		else: _start_attack("k1")
		return
	if buffer == "punch_h":
		buffer = ""
		combo_done = ["punch_h"]
		_start_attack("cp" if inp.down else "hp")
		if inp.down: _lancador()
		return
	if buffer == "kick_h":
		buffer = ""
		combo_done = ["kick_h"]
		_start_attack("lk" if inp.down else "k2")
		return
	if inp.jump or jump_buf > 0.0:
		jump_buf = 0.0
		running = false
		set_state("prejump"); jump_dir = inp.x
		vel.x = 0
		return
	if inp.down and not inp.jump:
		running = false; fwd_hold = 0.0
		if state != "crouch": set_state("crouch")
		vel.x = inp.x * 1.15 * speed_mul * _lento()   # andar agachado (devagar)
		return
	if inp.block:
		if state != "block": set_state("block")
		vel.x = 0
		return
	if furia_ida > 0.0:
		if inp.x == 0 and opponent != null and absf(opponent.pos.x - pos.x) > 1.2:
			inp.x = 1 if opponent.pos.x > pos.x else -1
			running = true
		elif inp.x != 0: furia_ida = 0.0   # o jogador manda
	# corrida: tocar duas vezes para frente
	var d := dir_rel()
	if d > 0 and prev_dir <= 0:
		if anim_t - last_fwd_tap < 0.3:
			running = true
		last_fwd_tap = anim_t
	# recuo rápido: tocar duas vezes para trás (um passo largo para trás, sem poder atacar no meio)
	if d < 0 and prev_dir >= 0:
		if anim_t - last_back_tap < 0.3 and on_ground():
			last_back_tap = -9.0; prev_dir = d
			set_state("recuo"); vel.x = -facing * RECUO_V * speed_mul
			Sfx.play("whoosh", 1.4, 0.4)
			return
		last_back_tap = anim_t
	if d <= 0:
		running = false
	prev_dir = d
	fwd_hold = fwd_hold + _dt if d > 0 and not running else 0.0
	if inp.x != 0:
		if state != "walk": set_state("walk")
		# três velocidades: caminhada, caminhada acelerada (segurando para frente) e corrida (dois toques)
		var accel := clampf((fwd_hold - 0.5) / 0.4, 0.0, 1.0)
		var spd := (3.6 * (1.0 + 0.3 * accel) if d > 0 else 2.9) * speed_mul
		if running:
			spd = 6.4 * speed_mul
		spd *= _lento()
		if furia_t > 0.0 and d > 0: spd *= 1.2
		# inércia: arranca e muda de direção com peso, sem velocidade instantânea
		var acc := 32.0 if signf(vel.x) == signf(inp.x) or absf(vel.x) < 0.05 else 42.0
		vel.x = move_toward(vel.x, inp.x * spd, acc * _dt)
	else:
		if state != "idle": set_state("idle")
		vel.x = move_toward(vel.x, 0.0, 26.0 * _dt)   # freia com peso ao soltar o direcional


## 1,0 normal; menos enquanto dura o gelo do Kelvin (só andar, correr e pular; os golpes continuam iguais)
func _lento() -> float:
	return GELADO_VEL if gelado_t > 0.0 else 1.0


func _air_control(_dt: float) -> void:
	if not air_attack_used and buffer in ["punch", "kick", "punch_h", "kick_h"]:
		var nm := "jp" if buffer.begins_with("punch") else "jk"
		buffer = ""
		air_attacks_left -= 1
		air_attack_used = air_attacks_left <= 0
		_start_attack(nm, true)


## ↓ + B: gancho de baixo para cima que lança o adversário. Se acertar, o pulo sai na hora para seguir no ar.
func _lancador() -> void:
	cur_atk["lanca"] = true; cur_atk["hy"] = 1.0
	cur_atk.startup = float(cur_atk.startup) * 1.7; cur_atk.recovery = float(cur_atk.recovery) * 2.0
	cur_atk.dmg = 60.0 * _turbo_mul(); cur_atk["sound"] = "kick"; cur_atk["blockstun"] = 0.2


func _start_attack(nm: String, air := false) -> void:
	cur_name = nm
	cur_atk = CombatData.mod_attack(cd, ATK[nm]) if not cd.is_empty() else ATK[nm].duplicate()
	cur_atk = ClanSuperPowerSystem.mod_normal(char_id, nm, cur_atk, transformed)
	# golpe com animação trocada pelo kit (ex.: chute no botão de soco): o acerto sai do membro
	# certo (pé) e com o som certo
	if not kit.is_empty():
		var ki := ["p1", "hp", "k1", "k2"].find("p1" if nm == "p2" else nm)
		if ki >= 0 and ki < kit.n.size():
			var pz := String(kit.n[ki][1].get("pose", ""))
			if pz != "" and ATK.has(pz):
				cur_atk["limb"] = ATK[pz].get("limb", cur_atk.get("limb", ""))
				cur_atk["sound"] = ATK[pz].get("sound", cur_atk.get("sound", ""))
				cur_atk["hy"] = ATK[pz].get("hy", cur_atk.get("hy", 1.0))
	cur_atk.dmg = float(ATK[nm].dmg) * _turbo_mul() / maxi(int(cur_atk.get("hits", 1)), 1)
	_tag_attack(nm)
	# no meio do combo exclusivo o golpe não derruba (senão o combo quebra); só o finalizador derruba
	var cl := ClanSuperPowerSystem.combo_len(char_id)
	if cl > 0 and combo_done.size() >= 2 and combo_done.size() < cl and ClanSuperPowerSystem.combo_prefix(char_id, combo_done):
		for fl in ["knockdown", "launch", "throw"]:
			cur_atk.erase(fl)
		if cur_atk.has("stagger_t"): cur_atk.stagger_t = minf(float(cur_atk.stagger_t), 0.35)
	hits_done = 0
	multi_t = -9.0
	set_state("attack")
	rm_prev = 0.0
	if not air:
		vel.x = 0.0   # o avanço do golpe vem do root motion (curva própria de cada golpe)
	vento_t = -1.0   # o som de vento sai no meio do movimento, não no começo (ver _attack_update)


## Chute médio (frente + X): o mesmo chute, um pouco mais lento, mais forte e empurrando mais.
const MEDIO := {"dmg": 1.15, "startup": 1.0 / 60.0, "push": 1.2, "hitstun": 2.0 / 60.0}


func _medio() -> void:
	cur_atk.dmg = float(cur_atk.dmg) * MEDIO.dmg
	cur_atk.startup = float(cur_atk.startup) + MEDIO.startup
	cur_atk.push = float(cur_atk.get("push", 1.5)) * MEDIO.push
	cur_atk.hitstun = float(cur_atk.get("hitstun", 0.3)) + MEDIO.hitstun
	cur_atk["medio"] = true


## Marca o golpe para a contagem de repetição do adversário.
func _tag_attack(nm: String) -> void:
	_uid += 1
	cur_atk["uid"] = _uid
	cur_atk["mid"] = nm


## root motion: quanto cada golpe avança o corpo (metros), distribuído por uma curva suave
const ADVANCE := {"p1": 0.08, "p2": 0.16, "hp": 0.34, "cp": 0.04, "k1": 0.14, "k2": 0.3, "lk": 0.1,
	"el": 0.12, "kn": 0.22}
var rm_prev := 0.0


func _root_motion() -> void:
	if not on_ground() or not (ADVANCE.has(cur_name) or cur_atk.has("lunge")):
		return
	# avança durante a preparação final e o golpe; desacelera até parar (ease in/out)
	var x := clampf((_phase() - 0.55) / 1.1, 0.0, 1.0)
	var e := x * x * (3.0 - 2.0 * x)
	var d: float = (float(ADVANCE.get(cur_name, 0.0)) + float(cur_atk.get("lunge", 0.0))) * speed_mul * (e - rm_prev)
	rm_prev = e
	if opponent != null and absf(opponent.pos.x - pos.x) < (model.body_radius() + opponent.model.body_radius()) + 0.02 and signf(opponent.pos.x - pos.x) == float(facing):
		return   # já encostado: não atravessa o adversário
	pos.x += d * facing


var vento_t := -1.0   # quando o som de vento do golpe tocou (testes)


func _attack_update(dt: float) -> void:
	_root_motion()
	var a := cur_atk
	# som de vento quando o braço ou a perna passa mais rápido (fim da preparação), não no começo
	var vt := float(a.startup) * VENTO_FASE
	if vento_t < 0.0 and state_t >= vt:
		vento_t = state_t
		Sfx.play("whoosh", 1.2 + randf() * 0.3, 0.6)
	if state_t >= a.startup and state_t - dt < a.startup:
		stat_try += 1
	if on_ground():
		vel.x = move_toward(vel.x, 0, 10 * dt)
	var act_start: float = a.startup
	var act_end: float = a.startup + a.active
	var nh := int(a.get("hits", 1))
	if state_t >= act_start and state_t <= act_end and hits_done < nh and state_t - multi_t > float(a.active) / nh * 0.9:
		if _try_hit(a) != "miss":
			multi_t = state_t
	# cancelamento em combo
	if hits_done > 0 and state_t > act_start + 0.04:
		# combo exclusivo do lutador: a sequência certa de botões leva ao finalizador
		if buffer in ClanSuperPowerSystem.BTN_MOVE:
			var cn := ClanSuperPowerSystem.combo_next(char_id, combo_done, buffer, cur_name)
			if cn != "":
				combo_done.append(buffer)
				buffer = ""
				_start_attack(cn, not on_ground())
				# dentro do combo exclusivo o golpe avança um pouco para não perder o contato
				cur_atk["lunge"] = float(cur_atk.get("lunge", 0.0)) + 0.18
				cur_atk.reach = float(cur_atk.get("reach", 1.3)) + 0.15
				cur_atk["combo_ex"] = true   # o combo exclusivo pode repetir golpe
				if combo_done.size() == ClanSuperPowerSystem.combo_len(char_id):
					cur_atk.dmg = float(cur_atk.dmg) * ClanSuperPowerSystem.COMBO_BONUS
					cur_atk["knockdown"] = true
					cur_atk["finisher"] = true
					gain(10)
					emit_signal("power_event", self, "combo", String(kit.combo.name))
				return
		var ch: Dictionary = CHAINS.get(cur_name, {}).duplicate()
		if not cd.is_empty() and cd.combo.from == cur_name:
			ch[cd.combo.btn] = cd.combo.to   # combo exclusivo do estilo
		if buffer != "" and ch.has(buffer):
			var nxt: String = ch[buffer]
			combo_done.append(buffer)
			buffer = ""
			_start_attack(nxt, not on_ground())
			return
		if buffer == "special" or buffer == "super":
			# só interrompe o golpe se o poder puder mesmo sair (energia e tempo de espera)
			if can_cancel_special() and can_pay(buffer):
				set_state("idle"); _ground_control(0); return
	if a.get("lanca", false) and a.get("lancou", false) and on_ground() and (jump_buf > 0.0 or inp.jump) and state_t >= act_end:
		jump_buf = 0.0; set_state("prejump"); pulo_ar = true
		jump_dir = facing if opponent != null and absf(opponent.pos.x - pos.x) > 0.9 else 0
		vel.x = 0
		return
	if state_t >= act_end + a.recovery:
		set_state("idle" if on_ground() else "jump")


func can_cancel_special() -> bool:
	return on_ground()


## O poder do botão SP ou ULT pode sair agora?
func can_pay(b: String) -> bool:
	if b == "super":
		return energy >= MAX_EN
	if inp.block and not kit.is_empty():
		return def_cd <= 0.0 and energy >= ClanSuperPowerSystem.DEF_COST
	var kind := ClanSuperPowerSystem.remap_special(char_id, _special_from_motion())
	if kind == "burst" and burst_cd > 0.0:
		return false
	return energy >= ClanSuperPowerSystem.special_cost(char_id, kind, CharDB.SPECIAL_INFO[kind].cost, transformed)


func _close() -> bool:
	return opponent != null and absf(opponent.pos.x - pos.x) < 1.3 and absf(opponent.pos.y - pos.y) < 0.5


func _in_reach(a: Dictionary) -> bool:
	if opponent == null:
		return false
	var dx := (opponent.pos.x - pos.x) * facing
	var dy := absf((opponent.pos.y + 0.9) - (pos.y + float(a.get("hy", 1.0))))
	return dx > -0.3 and dx < float(a.get("reach", 1.3)) + 0.35 and dy < 1.25 and absf(opponent.dodge_z) < 0.4


## Posição (mundo) da parte do corpo que acerta o golpe: punho, pé...
func limb_world(limb: String) -> Vector3:
	if model == null or not model.has_bones():
		return Vector3.INF
	if limb in ["cauda", "head"]:
		return model.sprite_point(limb)   # rabada e mordida (Rato Poderoso)
	# desenho 2D: _n = braço/perna da frente, _f = de trás; a mão inclui a arma
	# braço de trás fica longe do adversário no desenho: socos usam a mão da frente
	if limb.begins_with("hand") and model.pts.has("violao"):
		return model.sprite_point("violao")   # Sanka: quem bate é a ponta do violão
	var k := "f" if limb.ends_with("_n") or limb.begins_with("hand") else "b"
	var part := "tip_" if limb.begins_with("hand") else ("kn_" if limb.begins_with("knee") else "foot_")
	return model.sprite_point(part + k)


## Caixas de dano do corpo (cápsulas no plano da luta): [a, b, raio].
func hurt_capsules() -> Array:
	var out := []
	if model and model.has_bones():
		var sc: float = model.body_scale()
		var full: bool = model.bone_world("neck") != Vector3.INF
		var segs := [["hips", "neck" if full else "head", 0.27], ["neck" if full else "head", "head", 0.2], ["sh_l", "el_l", 0.1], ["el_l", "hand_l", 0.09], ["sh_r", "el_r", 0.1], ["el_r", "hand_r", 0.09],
			["hip_l", "kn_l", 0.12], ["kn_l", "foot_l", 0.11], ["hip_r", "kn_r", 0.12], ["kn_r", "foot_r", 0.11]]
		for sg in segs:
			var a: Vector3 = model.bone_world(sg[0])
			var b: Vector3 = model.bone_world(sg[1])
			if a == Vector3.INF:
				continue
			if b == Vector3.INF:
				if String(sg[1]).begins_with("foot"):
					b = Vector3(a.x, pos.y + 0.05, a.z)
				else:
					continue
			if sg[1] == "head":
				b = a + (model.bone_world("head") - a) + Vector3(0, 0.32 * sc, 0)
			out.append([a, b, float(sg[2]) * sc])
		if out.size() > 3:
			return out
	var top := 1.75
	if state == "crouch" or (state == "attack" and cur_name in ["lk", "cp"]):
		top = 1.05
	elif state == "knockdown" and on_ground():
		top = 0.35
	out = [[Vector3(pos.x, pos.y + 0.25, 0), Vector3(pos.x, pos.y + top, 0), 0.32]]
	return out


static func _seg_dist2d(p: Vector3, a: Vector3, b: Vector3) -> float:
	var P := Vector2(p.x, p.y); var A := Vector2(a.x, a.y); var B := Vector2(b.x, b.y)
	var ab := B - A
	var t := 0.0 if ab.length_squared() < 1e-6 else clampf((P - A).dot(ab) / ab.length_squared(), 0, 1)
	return P.distance_to(A + ab * t)


func touches(p: Vector3, r: float, other: Fighter) -> bool:
	for c in other.hurt_capsules():
		if _seg_dist2d(p, c[0], c[1]) < r + float(c[2]):
			return true
	return false


## Quanto o alcance do golpe foi aumentado (+) ou encurtado (-) em relação ao golpe básico, em metros.
func reach_bonus(a: Dictionary) -> float:
	var base: Dictionary = SPC.get(String(a.kind), {}) if a.has("kind") else ATK.get(cur_name, {})
	if not base.has("reach") or not a.has("reach"):
		return 0.0
	return float(a.reach) - float(base.reach)


func _try_hit(a: Dictionary) -> String:
	if opponent == null:
		return "miss"
	var limb: String = a.get("limb", "")
	var lp := limb_world(limb) if limb != "" else Vector3.INF
	var point: Vector3
	if lp != Vector3.INF and opponent.model and opponent.model.has_bones():
		var sc: float = model.body_scale()
		var r := (0.3 if model.rigged else 0.25) * sc
		lp += Vector3(facing * (0.2 if model.rigged else 0.16) * sc, 0, 0)   # área de impacto à frente do punho/pé
		last_hit_pos = lp; last_hit_r = r; hitbox_active = true
		# colado no adversário a ponta da mão/pé pode passar do desenho: o contato dos corpos também vale
		var dxc := (opponent.pos.x - pos.x) * facing
		var colado := dxc > -0.2 and dxc < model.body_radius() + opponent.model.body_radius() + 0.25 and absf(opponent.pos.y - pos.y) < 0.9
		# alcance próprio do golpe: a área de impacto vai além do punho/pé (ou fica antes dele)
		var extra := reach_bonus(a)
		if extra < 0.0:
			lp.x += facing * extra
		var tocou := touches(lp, r, opponent)
		var ext := 0.0
		while not tocou and ext < extra - 0.001:
			ext = minf(ext + 0.1, extra)
			tocou = touches(lp + Vector3(facing * ext, 0, 0), r, opponent)
		lp.x += facing * ext
		last_hit_pos = lp
		if absf(opponent.dodge_z) > 0.4 or not (tocou or colado):
			if OS.has_environment("HITDBG"):
				var best := 99.0
				for c in opponent.hurt_capsules(): best = minf(best, _seg_dist2d(lp, c[0], c[1]) - r - float(c[2]))
				print("MISS %s %s dist=%.2f gap=%.2f" % [char_id, cur_name, absf(opponent.pos.x - pos.x), best])
			return "miss"
		point = Vector3(lp.x, lp.y, 0.3)
	else:
		if not _in_reach(a):
			return "miss"
		point = Vector3(pos.x + facing * minf(float(a.get("reach", 1.3)), absf(opponent.pos.x - pos.x)), pos.y + float(a.get("hy", 1.0)), 0.3)
	# golpe de vários acertos: só o último derruba, agarra ou prende. Antes o primeiro derrubava e os outros se
	# perdiam, e o golpe tirava menos vida que o dos outros lutadores
	if hits_done + 1 < int(a.get("hits", 1)):
		a = a.duplicate()
		for fl in ["knockdown", "launch", "throw", "cap", "stagger_t"]: a.erase(fl)
	var res := opponent.receive_hit(self, a)
	if res != "whiff":
		hits_done += 1
		if state == "attack": stat_hit += 1
		emit_signal("struck", self, opponent, res, a, point)
	return res


func _gasta_guarda(a: Dictionary) -> void:
	var g := GUARDA_LEVE
	if a.has("kind") or a.get("projectile", false): g = GUARDA_PODER
	elif float(a.get("blockstun", 0.0)) >= 0.25 or a.get("knockdown", false): g = GUARDA_PESADO
	elif float(a.get("blockstun", 0.0)) >= 0.21: g = GUARDA_MEDIO
	guarda -= g / maxi(int(a.get("hits", 1)), 1)
	guarda_t = GUARDA_ESPERA
	if guarda <= 0.0:
		guarda = GUARDA_MAX
		combo_taken = 0
		stagger(QUEBRA_T); quebrado = QUEBRA_GOLPES
		emit_signal("power_event", self, "quebra", "")


## Retorna "hit", "block", "parry" ou "whiff".
func receive_hit(attacker: Fighter, a: Dictionary) -> String:
	var no_ar := state == "knockdown" and ar_left > 0 and not on_ground()   # lançado: ainda pode levar golpe
	if invuln > 0 or (state in ["knockdown", "getup", "superhit", "transform", "captured"] and not no_ar) or ko:
		return "whiff"
	if state == "dodge":
		return "whiff"
	# ---- defesas especiais
	if def_t > 0.0:
		match def_type:
			"phase":
				return "whiff"
			"counter":
				if state == "skill" and not a.get("projectile", false):
					attacker.hp = maxf(attacker.hp - 60.0, 1.0)
					attacker.stagger(0.6)
					attacker.model.set_flash(1.0, ClanSuperPowerSystem.color(char_id))
					def_t = 0.0; gain(10)
					set_state("idle")
					emit_signal("power_event", self, "counter", String(kit.def.name))
					return "parry"
			"reflect":
				if state == "skill":
					gain(6)
					return "reflect" if a.get("projectile", false) else "block"
			"shell":
				set_state("blockstun"); stun_t = float(a.get("blockstun", 0.2)) * 0.8
				vel.x = -facing * float(a.get("push", 1.5)) * 0.5
				gain(3)
				return "block"
	var toward := signi(int(signf(attacker.pos.x - pos.x)))
	var holding := inp.block and on_ground() and state in ["idle", "walk", "block", "blockstun", "crouch", "prejump"]
	# defesa alta x baixa: golpe baixo só se defende agachado; golpe aéreo, só em pé
	var crouching := state == "crouch" or (state == "blockstun" and low_guard)
	if holding and a.get("low", false) and not crouching:
		holding = false
	if holding and a.get("overhead", false) and crouching:
		holding = false
	if a.get("fura", false):   # Agulha Certeira da Milly: a defesa comum não segura (pular, esquivar e as defesas especiais, sim)
		holding = false
	if holding and toward == facing:
		low_guard = crouching
		if block_press_t < float(cd.get("parry", 0.14)) and not a.get("projectile", false):
			# CONTRA-ATAQUE (defesa no tempo certo)
			attacker.stagger(0.55)
			gain(12)
			set_state("idle")
			return "parry"
		hp -= float(a.dmg) * float(a.get("chip", 0.0))
		hp = maxf(hp, 1.0)   # defender nunca nocauteia: sobra pelo menos 1 de vida
		set_state("blockstun"); stun_t = float(a.get("blockstun", 0.2))
		vel.x = -facing * float(a.get("push", 1.5)) * 0.8
		gain(3)
		_gasta_guarda(a)
		return "block"
	var cai_quebra := false
	if quebrado > 0:
		quebrado -= 1; cai_quebra = quebrado == 0
	last_hit_y = float(a.get("hy", 1.0))
	if a.get("projectile", false) or a.has("kind"):
		last_hit_kind = "special"
	elif not attacker.on_ground():
		last_hit_kind = "air"
	elif String(a.get("limb", "")).begins_with("foot"):
		last_hit_kind = "kick"
	elif float(a.get("dmg", 0.0)) >= 55.0:
		last_hit_kind = "heavy"
	else:
		last_hit_kind = "light"
	# estilo pesado: golpes fortes não são interrompidos por golpes leves (armadura)
	if cd.get("armor", false) and state == "attack" and cur_name in ["hp", "k2"] and state_t < float(cur_atk.startup) and float(a.dmg) < 42.0 \
			and hp - float(a.dmg) * 0.8 > 0.0:   # sem vida para aguentar: o golpe entra e vale o K.O.
		hp -= float(a.dmg) * 0.8
		flash_t = 0.12
		gain(3); attacker.gain(4)
		return "hit"
	# em combo cada golpe seguinte tira menos; os acertos do mesmo golpe contam como um só
	var scale := pow(0.88, maxi(combo_taken - 1, 0))
	if combo_taken > 0 and int(a.get("uid", -1)) >= 0 and int(a.uid) == escala_uid:
		scale = escala_val
	escala_uid = int(a.get("uid", -1)); escala_val = scale
	var dmg := float(a.dmg) * scale
	if vidas > 1:
		dmg *= 2.5   # cada vida do chefe dura menos que uma barra inteira
	# CONTRA-GOLPE: acertou enquanto este lutador ainda preparava o golpe dele (o super não conta)
	var contra := state in ["attack", "special"] and not cur_atk.is_empty() and cur_name != "super" \
		and state_t < float(cur_atk.get("startup", 0.0))
	# PUNIÇÃO: acertou enquanto este lutador se recuperava de um golpe (errado ou defendido)
	var punido := not contra and state == "attack" and not cur_atk.is_empty() and _phase() >= 2.0
	if contra: dmg *= CONTRA_DMG
	elif punido: dmg *= PUNI_DMG
	if chefe: dmg /= CHEFE_VIDA
	if attacker.chefe: dmg *= CHEFE_DANO
	if training_dummy:
		dmg = minf(dmg, hp - 1.0)
	# espinhos: quem bate de perto também se machuca
	if def_t > 0.0 and def_type == "thorns" and not a.get("projectile", false):
		attacker.hp = maxf(attacker.hp - dmg * 0.4, 1.0)
		attacker.model.set_flash(0.8, ClanSuperPowerSystem.color(char_id))
		emit_signal("power_event", self, "thorns", "")
	# armadura (defesa especial ou transformação blindada): aguenta sem ser interrompido
	var armored := def_t > 0.0 and def_type == "armor"
	if transformed and kit.tr.get("armor", false) and float(a.dmg) < 60.0 and state in ["attack", "special", "idle", "walk"]:
		armored = true
	if cur_atk.get("armor", false) and state == "attack" and state_t < float(cur_atk.get("startup", 0.1)) + float(cur_atk.get("active", 0.1)):
		armored = true
	var full_armor := def_t > 0.0 and def_type == "armor"
	if armored and hp - dmg * 0.5 > 0.0 and (full_armor or not a.get("knockdown", false)):
		hp -= dmg * 0.5
		flash_t = 0.12
		model.set_flash(0.6, Color(1, 1, 1))
		gain(4); attacker.gain(4)
		return "hit"
	hp -= dmg
	if a.get("gelado", false): gelado_t = GELADO_T
	combo_taken += 1
	jump_buf = 0.0
	_count_repeat(a)
	gain(4)
	attacker.gain(6)
	model.set_flash(0.9, Color(1, 0.9, 0.7))
	flash_t = 0.08
	var dirx := signf(pos.x - attacker.pos.x)
	if dirx == 0: dirx = -facing
	# golpe de vários acertos: só o último derruba ou joga para o alto (os outros seguram no lugar)
	var nh := int(a.get("hits", 1))
	var ultimo: bool = nh <= 1 or bool(a.get("projectile", false)) or attacker.hits_done + 1 >= nh
	if a.has("drain"):
		var dr := minf(float(a.drain), energy)
		energy -= dr; attacker.gain(dr)
	if combo_taken >= 3:
		attacker.gain(2)   # energia extra por combo
	if a.has("mix") and hp > 0:
		mix_t = float(a.mix)
		emit_signal("power_event", self, "mix", "")
	if hp <= 0 and _vida_extra():
		set_state("knockdown"); vel = Vector2(dirx * 6.5, 7.0)
	elif hp <= 0:
		hp = 0; ko = true
		set_state("knockdown"); vel = Vector2(dirx * 6.5, 7.0)
	elif no_ar:
		# combo aéreo: cada golpe segura no ar um pouco menos; o último joga longe
		ar_left -= 1
		set_state("knockdown")
		if ar_left > 0: vel = Vector2(dirx * 1.5, 2.4 + 0.5 * ar_left)
		else: vel = Vector2(dirx * 5.0, 5.0)
	elif a.get("lanca", false) and not armored:
		set_state("knockdown"); vel = Vector2(dirx * 1.0, LANCA_V); ar_left = AR_MAX
		attacker.cur_atk["lancou"] = true
	elif a.has("cap"):
		_cap_start(attacker, a)
	elif a.get("throw", false):
		# agarrão: passa para o outro lado de quem agarrou e cai
		pos.x = clampf(attacker.pos.x - attacker.facing * 0.6, -ARENA_HALF, ARENA_HALF)
		set_state("knockdown"); vel = Vector2(-dirx * 5.5, 7.5)
	elif a.get("launch", false) and ultimo:
		set_state("knockdown"); vel = Vector2(dirx * 2.6, 9.5)
	elif (a.get("knockdown", false) and ultimo) or not on_ground() or combo_taken >= COMBO_MAX or cai_quebra:
		set_state("knockdown"); vel = Vector2(dirx * 5.0 * float(a.get("kb", 1.0)), 6.0 + 1.5 * (float(a.get("kb", 1.0)) - 1.0))
		if a.get("pull", false):
			vel.x = -dirx * PUXA_QUEDA   # golpe que puxa: cai perto de quem bateu, não longe
	elif a.get("hypno", false):
		# canto hipnótico: fica tonto, sem atacar nem defender
		set_state("stagger"); stun_t = 1.25; vel = Vector2.ZERO
		hypno_t = 1.25
	elif a.has("stagger_t"):
		set_state("stagger"); stun_t = float(a.stagger_t); vel = Vector2.ZERO
	else:
		set_state("hitstun"); stun_t = float(a.hitstun)
		# dentro de um combo o empurrão diminui para os golpes seguintes alcançarem
		vel.x = dirx * float(a.get("push", 1.5)) * (0.5 if combo_taken >= 2 else 1.0)
		if true:   # padrão 9, etapa 5: vale para todos (antes só Fudjango, Gaston, Kelvin e Milly)
			# reação proporcional à força do golpe: golpes fortes empurram mais e dão um tranco para cima
			var inten := clampf(float(a.dmg) / 60.0, 0.6, 1.8)
			vel.x *= 0.7 + 0.45 * inten
			if inten > 1.15 and on_ground():
				vel.y = 1.6 * (inten - 1.0) * 3.0
			stun_t *= 0.9 + 0.15 * inten
		if int(a.get("hits", 1)) > 1:
			stun_t = maxf(stun_t, float(a.get("active", 0.2)) + 0.12)   # segura para os próximos acertos
			vel.x *= 0.3
			vel.y = 0.0   # sem tranco para cima: no ar o próximo acerto derrubaria antes da hora
		if a.get("pull", false):
			# puxa para perto de quem bateu (depois do ajuste de vários acertos, que antes anulava o puxão)
			vel.x = -dirx * (PUXA_MULTI if int(a.get("hits", 1)) > 1 else 3.2)
			stun_t += 0.12
	if contra and state in ["hitstun", "stagger"]:
		stun_t += CONTRA_STUN   # segura um pouco mais: dá tempo de emendar o combo
	if contra or punido:
		attacker.gain(6.0 if contra else 3.0)
		emit_signal("power_event", attacker, "contragolpe" if contra else "punicao", "")
	if stale > 0 and state in ["hitstun", "stagger"]:
		# golpe repetido: segura menos tempo e empurra mais, para dar chance de defender
		stun_t = maxf(stun_t * pow(STALE_MUL, stale), 0.06)
		hypno_t = minf(hypno_t, stun_t)
		if not a.get("pull", false):
			vel.x = dirx * maxf(absf(vel.x), 2.6)
	cur_atk = {}
	return "hit"


## Conta os golpes repetidos dentro da mesma sequência (cada golpe conta uma vez, mesmo com vários acertos).
func _count_repeat(a: Dictionary) -> void:
	if combo_taken <= 1:
		combo_log = {}; stale = 0; combo_uid = -1
	var uid := int(a.get("uid", -1))
	if uid < 0 or uid == combo_uid:
		return
	combo_uid = uid
	var m := String(a.get("mid", ""))
	if combo_log.has(m) and not a.get("combo_ex", false):
		stale += 1
	combo_log[m] = true


## rede do Lucas Curumim: tempo entre as mordidas dos peixes e dano de cada uma
const MORDIDA_T := 0.36
const MORDIDA_DANO := 6.0


## preso dentro de um poder (o visual da garrafa/coqueteleira/vinil/gelo fica na luta)
func _cap_start(attacker: Fighter, a: Dictionary) -> void:
	cap_kind = String(a.cap)
	cap_t = float(a.get("cap_t", 2.0))
	cap_dmg = float(a.get("cap_dmg", 0.0))
	cap_by = attacker
	set_state("captured")
	vel = Vector2(0.0, minf(vel.y, 0.0))
	cur_atk = {}
	emit_signal("power_event", self, "cap_start", cap_kind)


const CAP_FOLGA := 0.3   # segundos livres e protegidos depois de sair de uma captura


func _cap_release() -> void:
	var k := cap_kind
	cap_kind = ""
	var dirx := -float(facing)
	if is_instance_valid(cap_by):
		dirx = signf(pos.x - cap_by.pos.x)
		if dirx == 0.0: dirx = -float(facing)
	hp -= cap_dmg
	emit_signal("power_event", self, "cap_end", k)
	if hp <= 0 and _vida_extra():
		set_state("knockdown"); vel = Vector2(dirx * 5.0, 7.0)
	elif hp <= 0:
		hp = 0; ko = true
		set_state("knockdown"); vel = Vector2(dirx * 5.0, 7.0)
	elif k == "chumana":
		set_state("knockdown"); vel = Vector2(dirx * 12.0, 10.0)   # arremessado com violência para longe
	elif k == "udrink" or PoderesFX.captura(k) != null:
		set_state("knockdown"); vel = Vector2(dirx * 8.5, 9.5)
	elif k in ["coqueteleira", "vinil", "alma", "rede", "farol", "drinque"]:
		# devolvido à arena: sai voando e cai
		set_state("knockdown"); vel = Vector2(dirx * 5.5, 8.5)
	else:
		# a proteção dura mais que a tontura: dá tempo de defender, pular ou sair antes de outra captura
		set_state("stagger"); stun_t = 0.35; invuln = stun_t + CAP_FOLGA


func stagger(t: float) -> void:
	set_state("stagger"); stun_t = t; vel = Vector2.ZERO


func gain(v: float) -> void:
	energy = clampf(energy + v * RECARGA, 0, MAX_EN)


# ============================================================ especiais
func _start_special(kind: String) -> void:
	cur_name = kind
	cur_atk = CombatData.mod_special(cd, kind, SPC[kind]) if not cd.is_empty() else SPC[kind].duplicate()
	cur_atk = ClanSuperPowerSystem.mod_special(char_id, kind, cur_atk, transformed)
	cur_atk["kind"] = kind
	_tag_attack(kind)
	cur_atk["name"] = ClanSuperPowerSystem.special_name(char_id, kind, transformed)
	if supreme and kind == String(kit.sig.kind):
		cur_atk["name"] = String(kit.tr2.sp)
	energy -= ClanSuperPowerSystem.special_cost(char_id, kind, CharDB.SPECIAL_INFO[kind].cost, transformed)
	hits_done = 0
	multi_t = -9.0
	spin_angle = 0
	_apply_mech(cur_atk)
	_dano_igual(cur_atk, kind)
	if kind == "super":
		super_var = _super_direcao(); cur_atk["name"] = super_name(super_var)
		set_state("super"); super_step = 0; invuln = 0.6
		model.show_fx("aura", true)
		emit_signal("power_event", self, "ult_start", super_name(super_var))
	else:
		set_state("special")
	sp_pedido = ""; ult_pedido = ""
	vel.x = 0
	emit_signal("special_started", self, kind)
	Sfx.play("special", 1.0 if kind != "super" else 0.8, 0.8)


func _special_update(dt: float) -> void:
	var a := cur_atk
	var kind: String = a.kind
	var t := state_t
	var act_s: float = a.startup
	var act_e: float = a.startup + a.active
	if kind != "projectile" and String(a.get("mech", "")) in ["shot", "capzone"]:
		# especial que solta um poder próprio (garrafa, onda...) em vez do golpe de corpo
		if t >= act_s and hits_done == 0:
			hits_done = 1
			var ps := a.duplicate(); ps["projectile"] = true
			if String(a.mech) == "capzone": ps["pmotion"] = "capzone"
			emit_signal("spawn_projectile", self, ps)
		if t >= act_e + float(a.recovery):
			set_state("idle")
		return
	if kind.begins_with("kv_"):
		_kv_update(a, kind, t, dt)
		return
	if PoderesFX.poder(kind) != null:
		PoderesFX.poder(kind).golpe(self, a, kind, t, dt)
		return
	match kind:
		"projectile":
			if t >= act_s and hits_done == 0:
				hits_done = 1
				var pa := a.duplicate(); pa["projectile"] = true
				emit_signal("spawn_projectile", self, pa)
			# técnico: segundo projétil logo em seguida
			if a.get("double", false) and t >= act_s + 0.2 and hits_done == 1:
				hits_done = 2
				var pb := a.duplicate(); pb["projectile"] = true; pb["py"] = 0.7
				emit_signal("spawn_projectile", self, pb)
		"dash":
			# investida que puxa: depois de pegar, para de avançar (senão empurra o adversário para longe)
			var pegou: bool = a.get("pull", false) and hits_done >= int(a.get("hits", 1))
			if t >= act_s and t <= act_e and not pegou:
				vel.x = facing * float(a.speed) * speed_mul
				if a.has("leap") and on_ground() and t < act_s + 0.04:
					vel.y = float(a.leap)   # acrobático: investida com salto
				var dh := int(a.get("hits", 1))
				if hits_done < dh and t - multi_t > 0.08:
					if _try_hit(a) != "miss":
						multi_t = t
						if hits_done >= dh:
							vel.x = 0
						else:
							vel.x *= 0.35
			else:
				vel.x = move_toward(vel.x, 0, 30 * dt)
		"spin":
			if a.get("mech", "") == "cross":
				# garras cruzadas: pulinho para frente e um corte só, sem girar
				spin_angle = 0
				if t >= act_s and t <= act_e:
					vel.x = facing * 4.0 * speed_mul
					if on_ground() and t < act_s + 0.04: vel.y = 3.0
					if hits_done == 0: _try_hit(a)
				else:
					vel.x = move_toward(vel.x, 0, 20 * dt)
			elif t >= act_s and t <= act_e:
				spin_angle = (t - act_s) / float(a.active) * 720.0
				vel.x = facing * float(a.speed)
				var slot := int((t - act_s) / float(a.active) * float(a.hits))
				if hits_done <= slot and hits_done < int(a.hits):
					var r := _try_hit(a)
					if r == "miss" and hits_done <= slot:
						pass
				if on_ground() and t < act_s + 0.05:
					vel.y = float(a.get("leap", 3.0))
			else:
				vel.x = move_toward(vel.x, 0, 20 * dt)
				spin_angle = 0
		"burst":
			# 1) mão no cabelo  2) olhos fechados, sorriso, energia dourada  3) grito  4) explosão em volta
			if t >= 0.12 and hits_done == 0 and not a.get("charged", false):
				a["charged"] = true
				emit_signal("power_event", self, "charge", "")
			if t >= 0.3 and not a.get("shouted", false):
				a["shouted"] = true
				emit_signal("power_event", self, "shout", String(kit.get("shout", "")))
			if t >= act_s and hits_done == 0:
				hits_done = 1
				burst_cd = BURST_CD
				var rad: float = float(a.reach) * (1.2 if a.get("big", false) else 1.0)
				emit_signal("power_event", self, "burst", str(rad))
				if opponent and absf(opponent.pos.x - pos.x) <= rad and absf(opponent.pos.y - pos.y) < 1.8 and absf(opponent.dodge_z) < 0.4:
					var ba := a.duplicate()
					var res := opponent.receive_hit(self, ba)
					if res != "whiff":
						# empurra para longe do centro da explosão (dos dois lados)
						var away := signf(opponent.pos.x - pos.x)
						if away == 0.0: away = float(facing)
						opponent.vel.x = away * float(a.push) * (1.0 if res == "hit" else 0.45)
						emit_signal("struck", self, opponent, res, a, Vector3(opponent.pos.x, opponent.pos.y + 1.0, 0.3))
		"sweep":
			if a.get("mech", "") == "trap":
				# armadilha: deixa uma poça no chão à frente
				if t >= act_s and hits_done == 0:
					hits_done = 1
					var pt := a.duplicate(); pt["projectile"] = true; pt["trap"] = true
					pt["stagger_t"] = 0.9
					emit_signal("spawn_projectile", self, pt)
			else:
				model.show_fx("bolt", t >= act_s - 0.04 and t <= act_e + 0.08)
				if t >= act_s and t <= act_e and hits_done < int(a.get("hits", 1)) and t - multi_t > 0.08:
					if _try_hit(a) != "miss":
						multi_t = t
	if t >= act_e + float(a.recovery):
		model.show_fx("bolt", false)
		spin_angle = 0
		set_state("idle")


## Poderes de comando do Kelvin (o desenho e o som ficam em scripts/barman_fx.gd)
func _kv_update(a: Dictionary, kind: String, t: float, dt: float) -> void:
	var act_s: float = a.startup
	var act_e: float = act_s + float(a.active)
	var fim: float = act_e + float(a.recovery)
	match kind:
		"kv_tornado":
			# gira avançando: até 4 acertos; o último joga o adversário para trás
			if t >= act_s and t <= act_e:
				var n := int(a.hits)
				spin_angle = (t - act_s) / float(a.active) * 1440.0
				vel.x = facing * float(a.speed) * speed_mul
				if t > act_e - 0.12 and hits_done > 0 and hits_done < n - 1: hits_done = n - 1
				if hits_done < n and t - multi_t > 0.15 and (hits_done < n - 1 or t > act_e - 0.2):
					if _try_hit(a) != "miss": multi_t = t
			else:
				spin_angle = 0.0; vel.x = move_toward(vel.x, 0, 30 * dt)
		"kv_escorrega":
			# desliza com a rasteira; se pegar, para e sobe a joelhada (spin_angle = tempo desde a rasteira, para a pose)
			if hits_done == 0:
				if t >= act_s and t <= act_e:
					vel.x = facing * float(a.speed) * speed_mul * (1.0 - 0.45 * (t - act_s) / float(a.active))
					var r := a.duplicate(); r.dmg = float(a.dmg) * 0.45; r["low"] = true
					if _try_hit(r) != "miss": multi_t = t; vel.x = facing * 1.5
				else:
					vel.x = move_toward(vel.x, 0, 30 * dt)
			else:
				spin_angle = maxf(t - multi_t, 0.001)
				vel.x = move_toward(vel.x, 0, 20 * dt)
				if spin_angle >= 0.2 and hits_done == 1 and spin_angle < 0.42:
					var j := a.duplicate(); j.dmg = float(a.dmg) * 0.72; j["launch"] = true; j.reach = 1.35; j.hy = 1.0; j["hits"] = 1
					vel.x = facing * 2.5
					_try_hit(j)
				fim = multi_t + 0.6
		_:
			# lançamentos: [quando sai, o que muda no golpe]
			var lan := []
			match kind:
				"kv_fogo": lan = [[act_s, {"pshape": "img:kv_onda_fogo", "pmotion": "fogo", "pcolor": Color(1.0, 0.5, 0.1), "pspeed": 7.0}]]
				"kv_gelo":
					for k in 5: lan.append([act_s + 0.13 * k, {"pshape": "img:kv_cubo", "pmotion": "arc", "pcolor": Color(0.7, 0.92, 1.0), "pspeed": 11.0 + 0.5 * k, "gelado": true}])
				"kv_malabar": lan = [[act_s, {"pshape": "img:garrafa_verde", "pmotion": "straight", "pcolor": Color(0.4, 0.85, 0.45), "pspeed": 12.0, "py": 1.35}],
					[act_s + 0.3, {"pshape": "img:campari", "pmotion": "straight", "pcolor": Color(1.0, 0.35, 0.3), "pspeed": 13.0, "py": 1.2, "psize": 1.25, "knockdown": true, "dmg": float(a.dmg) * 1.3}]]
			if hits_done < lan.size() and t >= float(lan[hits_done][0]):
				var pa := a.duplicate(); pa["projectile"] = true
				pa.merge(lan[hits_done][1], true)
				hits_done += 1
				emit_signal("spawn_projectile", self, pa)
	if t >= fim:
		spin_angle = 0.0
		set_state("idle")


func _super_update(dt: float) -> void:
	var a := cur_atk
	var t := state_t
	if super_step == 0:
		# investida inicial
		if t >= a.startup:
			vel.x = facing * float(a.speed) * speed_mul
			var dx := (opponent.pos.x - pos.x) * facing
			if dx < 1.5 and dx > -0.3 and opponent.state not in ["knockdown", "getup", "dodge"] and absf(opponent.pos.y) < 1.0 and opponent.invuln <= 0 and not opponent.ko:
				# acertou: começa a cena cinematográfica
				super_step = 1; set_state("super"); state = "super"
				vel = Vector2.ZERO
				cinematic = true; invuln = 5.0
				opponent.set_state("superhit"); opponent.super_victim = true
				opponent.vel = Vector2.ZERO
				pos.x = opponent.pos.x - facing * 1.0
				state_t = 0.0
				_apoio_super()
			elif t >= a.startup + a.active:
				vel.x = 0; super_step = 9; state_t = 0
		return
	if super_step == 9:
		vel.x = move_toward(vel.x, 0, 30 * dt)
		if t > a.recovery:
			model.show_fx("aura", false); set_state("idle")
		return
	if super_step == SUPER_APOIO:
		# o parceiro de apoio faz a cena (ex.: Milly mixando o disco); termina quando o adversário
		# sai da captura (o disco explodiu) ou, por segurança, logo depois do tempo da cena
		var cna := Apoio.de(char_id, "super", super_var)
		var dur := float(Apoio.cena(cna).get("dur", 3.0))
		if String(cna.get("cena", "")) == "coqueteleira_humana":
			# Kelvin caminha até a coqueteleira gigante
			var falta := (opponent.pos.x - pos.x) * facing - 1.0
			vel.x = facing * minf(1.9, falta / maxf(dt, 0.001)) if t >= BarmanFX.CH_ANDA and t < BarmanFX.CH_APERTA and falta > 0.02 else 0.0
		if opponent.state != "captured" or t > dur + 0.8:
			cinematic = false; invuln = 0.3
			model.show_fx("aura", false)
			set_state("idle")
			vel = Vector2.ZERO
		return
	# sequência de golpes (cinemática)
	var times := SUPER_TEMPOS
	var n := super_step - 1
	if n < times.size() and t >= times[n]:
		var final := n == times.size() - 1
		var alma := String(kit.get("ult", {}).get("finish", "")) == "alma"
		var dmg := float(a.dmg) * ((1.0 - ALMA_PARTE) if alma else 1.0) / times.size() * (2.5 if opponent.vidas > 1 else 1.0) * _fator_chefe()
		if opponent.training_dummy:
			dmg = minf(dmg, opponent.hp - 1.0)
		opponent.hp -= dmg
		opponent.model.set_flash(1.0, Color(1, 0.6, 0.1)); opponent.flash_t = 0.1
		gain(0)
		var pt := Vector3(opponent.pos.x, opponent.pos.y + 1.1 + randf_range(-0.3, 0.3), 0.3)
		emit_signal("super_hit", self, n, pt)
		super_step += 1
		if final:
			opponent.super_victim = false
			var dirx := float(facing)
			if opponent.hp <= 0 and not opponent._vida_extra():
				opponent.hp = 0; opponent.ko = true
			opponent.set_state("knockdown"); opponent.vel = Vector2(dirx * 7.0, 10.0)
			if String(kit.get("ult", {}).get("finish", "")) == "alma" and not opponent.ko:
				# Desenha a Alma: a alma sai do corpo, é desenhada no ar e volta (27/12/2026: não rouba mais energia, para os supremos serem iguais)
				opponent._cap_start(self, {"cap": "alma", "cap_t": 2.2, "cap_dmg": float(a.dmg) * ALMA_PARTE})
			match String(kit.get("ult", {}).get("finish", "launch")):
				"slam": opponent.vel = Vector2(dirx * 3.0, 3.0)
				"spin": opponent.vel = Vector2(dirx * 10.0, 6.0)
				"explode": opponent.vel = Vector2(dirx * 6.0, 12.5)
			opponent.combo_taken += 7
	if super_step > times.size() and t > 2.5:
		cinematic = false; invuln = 0.3
		model.show_fx("aura", false)
		set_state("idle")
		vel = Vector2.ZERO


const SUPER_TEMPOS := [0.35, 0.6, 0.85, 1.1, 1.35, 1.6, 2.1]   # as 7 pancadas do supremo (o parceiro de apoio lê daqui)
const SUPER_APOIO := 50   # super_step enquanto o parceiro de apoio faz a cena dele


## Super com parceiro de apoio (kit "apoio", ver scripts/apoio.gd): em vez da sequência de golpes,
## o adversário é capturado (vira o disco, no Super Disco do Sanka) e leva o dano inteiro do super
## quando a captura termina, junto com a explosão final.
func _apoio_super() -> void:
	var ap := Apoio.de(char_id, "super", super_var)
	if ap.is_empty():
		return
	var cn := Apoio.cena(ap)
	var dmg := float(cur_atk.dmg) * (2.5 if opponent.vidas > 1 else 1.0) * _fator_chefe()
	if opponent.training_dummy:
		dmg = minf(dmg, opponent.hp - 1.0)
	super_step = SUPER_APOIO
	invuln = maxf(invuln, float(cn.get("dur", 3.0)) + 1.0)
	if cn.has("dist"):
		pos.x = clampf(opponent.pos.x - facing * float(cn.dist), -ARENA_HALF + 0.4, ARENA_HALF - 0.4)
	opponent.super_victim = false
	opponent._cap_start(self, {"cap": String(cn.get("cap", "remix")), "cap_t": float(cn.get("dur", 3.0)), "cap_dmg": dmg})
	opponent.combo_taken += 7


# ============================================================ superpoderes
func _power_timers(dt: float) -> void:
	def_cd -= dt
	burst_cd -= dt
	guarda_t = maxf(guarda_t - dt, 0.0)
	if quebrado > 0 and state not in ["stagger", "hitstun"]: quebrado = 0
	if guarda_t <= 0.0: guarda = minf(guarda + GUARDA_VOLTA * dt, GUARDA_MAX)
	if state != "knockdown" or (on_ground() and state_t > 0.1): ar_left = 0
	furia_t = maxf(furia_t - dt, 0.0); furia_ida = maxf(furia_ida - dt, 0.0)
	if def_t > 0.0:
		def_t -= dt
		if def_type == "heal":
			hp = minf(hp + 40.0 * dt, MAX_HP)
		if def_t <= 0.0:
			def_type = ""
	if transformed and forma_fixa:
		tr_t = 999.0
	if transformed and not cinematic:
		tr_t -= dt
		if tr_t <= 0.0 or ko:
			_end_transform()


## dano do supremo contra o chefão (menos) ou do chefão (mais)
func _fator_chefe() -> float:
	return (1.0 / CHEFE_VIDA if opponent.chefe else 1.0) * (CHEFE_DANO if chefe else 1.0)


## Chefe com vidas: em vez de cair nocauteado, perde uma vida e volta com a vida cheia.
func _vida_extra() -> bool:
	if vidas <= 1:
		return false
	vidas -= 1
	hp = MAX_HP
	invuln = 1.2
	emit_signal("power_event", self, "vida", str(vidas))
	return true


## Entra na forma transformada sem gastar energia e sem acabar (chefe do Arcade).
func forma_de_chefe() -> void:
	energy += ClanSuperPowerSystem.TR_COST
	_start_transform()
	forma_fixa = true
	tr_t = 999.0


## gole da garrafa (só o Kelvin chefão): dura GOLE_T parado e sem defesa; um golpe interrompe e ele perde o gole
const GOLE_T := 1.2
var gole_t := 0.0


func toma_gole() -> void:
	_start_charge()
	gole_t = GOLE_T


func _start_charge() -> void:
	gole_t = 0.0
	set_state("charge"); vel = Vector2.ZERO
	charge_tick = 0.45
	emit_signal("power_event", self, "tr_charge", String(kit.tr.name))


func _charge_update(dt: float) -> void:
	vel.x = 0
	if gole_t > 0.0:
		# gole do penúltimo chefão (Kelvin no modo história): se ninguém interromper, a barra volta cheia
		gole_t -= dt
		if gole_t <= 0.0:
			energy = MAX_EN
			emit_signal("power_event", self, "gole", "")
			_end_charge(); set_state("idle")
		return
	energy = clampf(energy + CHARGE_RATE * dt, 0, MAX_EN)   # segurar para carregar: igual para todos
	charge_tick -= dt
	if charge_tick <= 0.0:
		charge_tick = 0.45
		emit_signal("power_event", self, "tr_charge_tick", "")
	# soltou o TRF, encheu a barra ou apertou outro botão: para de carregar (o botão apertado sai em seguida)
	if not inp.charge or energy >= MAX_EN or (buffer != "" and buffer != "transform") or inp.block or inp.jump:
		_end_charge()
		set_state("idle")


func _end_charge() -> void:
	emit_signal("power_event", self, "tr_charge_end", "")


func _start_transform() -> void:
	energy -= ClanSuperPowerSystem.TR_COST
	transformed = true
	tr_t = ClanSuperPowerSystem.TR_TIME
	speed_mul = base_speed * (float(kit.tr.get("spd", 1.0)) if forma_fixa else TURBO_VEL)
	set_state("transform"); vel = Vector2.ZERO; invuln = 0.85
	model.set_power_mode(true, kit.tr)
	emit_signal("power_event", self, "tr_in", String(kit.tr.name))


func _start_supreme() -> void:
	energy -= ClanSuperPowerSystem.TR_COST
	supreme = true
	tr_t = maxf(tr_t, 10.0)
	speed_mul = base_speed * (float(kit.tr2.get("spd", 1.0)) if forma_fixa else TURBO_VEL)
	set_state("transform"); vel = Vector2.ZERO; invuln = 0.85
	var visual: Dictionary = kit.tr2
	if forma_fixa and kit.tr.has("pele"):
		visual = visual.duplicate(); visual["pele"] = kit.tr.pele   # o chefão continua Gato Negro no supremo
	model.set_power_mode(true, visual)
	emit_signal("power_event", self, "tr_in", String(kit.tr2.name))


## Turbo: +20% de dano, igual para todos.
func _turbo_mul() -> float:
	if forma_fixa:   # o chefão continua com a força dele
		return float((kit.tr2 if supreme else kit.tr).get("dmg", 1.0)) * float(data.get("power", 1.0))
	return TURBO_DANO if transformed else 1.0


## Dano de um poder ou do super, igual para todos: o total da tabela dividido pelos acertos possíveis.
func _dano_igual(a: Dictionary, kind: String) -> void:
	if kind == "super":
		a.dmg = DANO_SUPER * _turbo_mul()
		return
	var total := DANO_PODER * _turbo_mul()
	if a.has("partes"):   # poderes de comando: a soma dos acertos dá o mesmo dano dos outros poderes
		a.dmg = total / float(a.partes); return
	if a.get("throw", false): a["hits"] = 1   # agarrão arremessa no primeiro acerto, com o dano inteiro
	var n := maxi(int(a.get("hits", 1)), 1)
	if kind == "projectile" or String(a.get("mech", "")) in ["shot", "capzone", "trap"]:
		var mov := String(a.get("pmotion", Powers.get_for(char_id).get("motion", "")))
		n = 3 if mov == "spread" else (2 if a.get("double", false) else 1)
	if a.has("cap"):
		# captura: a rede do Lucas ainda tem as mordidas dos peixes, que saem de dentro do total
		a["cap_dmg"] = total * CAP_PARTE
		if String(a.cap) == "rede":
			a.cap_dmg = maxf(float(a.cap_dmg) - MORDIDA_DANO * floorf(float(a.get("cap_t", 0.0)) / MORDIDA_T - 0.001), 0.0)
		total *= 1.0 - CAP_PARTE
	a.dmg = total / n


func _end_transform() -> void:
	if not transformed:
		return
	supreme = false
	transformed = false
	tr_t = 0.0
	speed_mul = base_speed
	model.set_power_mode(false, {})
	if state in ["idle", "walk", "crouch", "block"]:
		set_state("transform_out")
	emit_signal("power_event", self, "tr_out", String(kit.tr.name))


func _start_defense() -> void:
	energy -= ClanSuperPowerSystem.DEF_COST
	def_cd = ClanSuperPowerSystem.DEF_CD
	def_type = String(kit.def.type)
	match def_type:
		"counter", "reflect":
			def_t = 0.55; set_state("skill")
		"armor": def_t = 3.0
		"shell": def_t = 1.6
		"thorns": def_t = 3.0
		"heal": def_t = 3.0   # recupera 120 de vida em 3 s
		"phase": def_t = 1.2
		"teleport":
			def_t = 0.0
			if opponent:
				var side := 1.0 if opponent.pos.x > pos.x else -1.0
				pos.x = clampf(opponent.pos.x + side * 1.0, -ARENA_HALF, ARENA_HALF)
				facing = -int(side)
			invuln = 0.3; vel = Vector2.ZERO
			emit_signal("power_event", self, "blink", "")
		"evade":
			def_t = 0.0
			set_state("dodge"); invuln = 0.55; dodge_cd = 0.7
			pos.x = clampf(pos.x - facing * 1.2, -ARENA_HALF, ARENA_HALF)
			emit_signal("power_event", self, "blink", "")
	emit_signal("power_event", self, "def", String(kit.def.name))


## Mecânica do especial de assinatura (e da versão transformada).
func _apply_mech(a: Dictionary) -> void:
	for mk in [String(a.get("mech", "")), String(a.get("mech2", ""))]:
		match mk:
			"teleport":
				if opponent:
					pos.x = clampf(opponent.pos.x + facing * 1.1, -ARENA_HALF, ARENA_HALF)
					facing = -facing
					emit_signal("power_event", self, "blink", "")
			"pounce":
				a["leap"] = 7.0; a["overhead"] = true; a["knockdown"] = true
			"grab":
				a["throw"] = true; a.reach = minf(float(a.get("reach", 1.2)), 1.2)
			"uppercut":
				a["launch"] = true
			"stun":
				a["stagger_t"] = 0.9
			"hypno":
				a["hypno"] = true
			"drain":
				a["drain"] = 20.0
			"wave":
				ClanSuperPowerSystem._divide_multi(a, 2, int(a.get("hits", 1)))
				a.reach = 3.6; a["low"] = true; a["hits"] = 2
			"pull":
				a["pull"] = true
			"cross":
				# garras cruzadas: um corte forte em X que derruba e joga longe
				a["knockdown"] = true; a["hits"] = 1; a["kb"] = 1.6; a.reach = 1.7; a["limb"] = "hand_n"


# ============================================================ visual
func _update_transform() -> void:
	position = Vector3(pos.x, pos.y, dodge_z + (-0.05 if is_cpu else 0.05))
	model.rotation_degrees.y = 0.0


## Anima o desenho (esqueleto 2D) conforme o estado do lutador.
func _animate(dt: float) -> void:
	if flash_t <= 0:
		model.set_flash(0.28 if gelado_t > 0.0 and state != "captured" else 0.0, Color(0.85, 0.45, 1.0) if opponent and opponent.char_id == "sanka" else Color(0.5, 0.8, 1.0))
	model.sprite_update(self, dt)


func _phase() -> float:
	# 0..1 = preparação, 1..2 = golpe ativo, 2..3 = recuperação
	var a := cur_atk
	if a.is_empty():
		return 3.0
	var t := state_t
	if t < a.startup: return t / a.startup
	if t < a.startup + a.active: return 1.0 + (t - a.startup) / a.active
	return 2.0 + (t - a.startup - a.active) / maxf(a.recovery, 0.01)
