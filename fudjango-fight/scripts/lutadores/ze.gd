extends RefCounted
## ZÉ CARPINTEIRO — O Marceneiro
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).
## (Antes era o Zé Artista, pintor; os golpes de tinta ficaram com o Mathias.)

const INFO := {
	"name": "ZÉ CARPINTEIRO",
	"title": "O Marceneiro",
	"height": 1.85,
	"face": 1,
	"bio": "Carpinteiro da vila, de chapéu de palha, camisa xadrez e cinto cheio de ferramentas. Resolve tudo no martelo e, quando a coisa aperta, liga a motosserra.",
	"style": "Marteladas pesadas, serra circular arremessada e a motosserra no corpo a corpo.",
	"color": Color(0.85, 0.32, 0.15),
	"speed": 3.0,
	"power": 1.264,
	"specials": {
		"projectile": "Serra Circular",
		"spin": "Motosserra Giratória",
		"sweep": "Rasteira da Tábua",
		"dash": "Martelada Certeira",
		"super": "Motosserra Furiosa",
	},
	"win_quotes": [
		"Serviço feito, e bem pregado!",
		"Madeira boa é madeira que não racha. Você rachou.",
		"Mais um trabalho do Zé, com garantia!",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers) — a serra circular vai e volta
const PODER := {"shape": "ring", "color": Color(0.8, 0.82, 0.86), "motion": "boomerang"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.03, "lean": 2.0, "guard": 0.4, "bounce": 0.3, "swag": 0.4, "v": "hat_tip", "d": "sit", "descanso": {"f": [0.12, -0.9], "b": [-0.15, -0.9]}}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_ze_meia", "volta": "pd_ze_volta", "frente": "pd_ze_frente", "baixo": "pd_ze_baixo", "tras": "pd_ze_tras"},
	"cpu_cmds": {"perto": ["pd_ze_volta", "pd_ze_frente", "pd_ze_baixo"], "meio": ["pd_ze_frente", "pd_ze_volta", "pd_ze_baixo", "pd_ze_tras"], "longe": ["pd_ze_meia", "pd_ze_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Obra Relâmpago; ← + ULT = Viga Mestra
	"ults": {"frente": {"name": "Obra Relâmpago", "cena": "pd_seq"}, "tras": {"name": "Viga Mestra", "cena": "pd_cai"}},
	"spc": {
		"pd_ze_meia": {"name": "Prego Voador", "fx": "rock", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_ze_volta": {"name": "Serrote Vai e Volta", "fx": "rock", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_ze_frente": {"name": "Carrinho de Mão", "fx": "rock", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_ze_baixo": {"name": "Martelada no Chão", "fx": "rock", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_ze_tras": {"name": "Sumiço na Serragem", "fx": "rock", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Martelada", {"stun": 0.35, "reach": -0.1, "fx": "spark"}],
		["Golpe de Marreta", {"kd": true, "fx": "rock"}],
		["Rasteira de Serrote", {"low": true, "fx": "rock"}],
		["Bicuda de Bota", {"launch": true, "fx": "rock"}],
	],
	"sig": {"kind": "spin", "name": "Motosserra Ligada", "mech": "multi", "fx": "spark"},
	"def": {"name": "Tábua de Proteção", "type": "armor"},
	"tr": {
		"name": "Mestre da Serraria",
		"aura": "iron",
		"col": Color(1.0, 0.55, 0.15),
		"scale": 1.08,
		"spd": 1.1,
		"dmg": 1.25,
		"pose": "tall",
		"sp": "Serra Elétrica",
	},
	"ult": {"name": "Motosserra Furiosa", "fx": "spark", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch_h", "kick"],
		"name": "Prego, Martelo e Bota",
	},
	"win": {"pose": "hat_tip", "fx": "spark"},
	"names": {
		"projectile": "Serra Circular",
		"spin": "Motosserra Ligada",
		"sweep": "Rasteira da Tábua",
		"dash": "Martelada Certeira",
		"super": "Motosserra Furiosa",
	},
}
