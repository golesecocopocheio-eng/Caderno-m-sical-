extends RefCounted
## JACARÉ ZÉ — O Implacável
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JACARÉ ZÉ",
	"title": "O Implacável",
	"height": 1.95,
	"face": 1,
	"bio": "Jacaré de boné, colete de couro e calça camuflada. Fica de braços cruzados esperando você errar.",
	"style": "Paciente e pesado: mordidas devastadoras.",
	"color": Color(0.4, 0.65, 0.25),
	"speed": 2.6,
	"power": 1.151,
	"specials": {
		"projectile": "Bocada d'Água",
		"spin": "Giro da Morte",
		"sweep": "Rabada do Pântano",
		"dash": "Bote do Jacaré",
		"super": "Mandíbula de Aço",
	},
	"win_quotes": ["Calma... eu espero.", "O rio é meu território.", "Implacável, já dizia o nome."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "wave", "color": Color(0.3, 0.7, 0.5), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.06, "lean": 5.0, "guard": 0.6, "bounce": 0.1, "swag": 0.3, "v": "flex", "d": "slump"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_jacare_meia", "volta": "pd_jacare_volta", "frente": "pd_jacare_frente", "baixo": "pd_jacare_baixo", "tras": "pd_jacare_tras"},
	"cpu_cmds": {"perto": ["pd_jacare_volta", "pd_jacare_frente", "pd_jacare_baixo"], "meio": ["pd_jacare_frente", "pd_jacare_volta", "pd_jacare_baixo", "pd_jacare_tras"], "longe": ["pd_jacare_meia", "pd_jacare_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Ataque do Bando; ← + ULT = Tora do Rio
	"ults": {"frente": {"name": "Ataque do Bando", "cena": "pd_seq"}, "tras": {"name": "Tora do Rio", "cena": "pd_cai"}},
	"spc": {
		"pd_jacare_meia": {"name": "Cuspe de Lama", "fx": "splash", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_jacare_volta": {"name": "Mordida Dupla", "fx": "splash", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_jacare_frente": {"name": "Deslize no Pântano", "fx": "splash", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_jacare_baixo": {"name": "Rabada no Chão", "fx": "splash", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_jacare_tras": {"name": "Mergulho no Pântano", "fx": "splash", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Braço Cruzado", {"armor": true, "fx": "splash"}],
		["Mordida de Aço", {"stun": 0.55, "dmg": 1.1, "fx": "slash"}],
		["Rabada Baixa", {"low": true, "reach": 0.35, "fx": "splash"}],
		["Giro da Cauda", {"kd": true, "fx": "splash"}],
	],
	"sig": {"kind": "spin", "name": "Giro da Morte", "mech": "grab", "fx": "splash"},
	"def": {"name": "Couro de Jacaré", "type": "thorns"},
	"tr": {
		"name": "Jacaré do Pântano",
		"aura": "water",
		"col": Color(0.3, 0.75, 0.45),
		"scale": 1.14,
		"spd": 1.0,
		"dmg": 1.3,
		"armor": true,
		"pose": "heavy",
		"sp": "Bocada Final",
	},
	"ult": {"name": "Mandíbula de Aço", "fx": "splash", "finish": "slam"},
	"combo": {
		"seq": ["kick", "punch_h", "punch_h"],
		"name": "Pântano",
	},
	"win": {"pose": "flex", "fx": "splash"},
}
