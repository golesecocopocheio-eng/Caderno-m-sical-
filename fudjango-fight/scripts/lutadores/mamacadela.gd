extends RefCounted
## MAMA CONDESSA — A Dança Virou Arma! (pedido do Sanka, 26/12/2026: entra no lugar do Javali)
## O nome na tela era Mama Cadela: agora "Mama Cadela" é só a provocação dos adversários. O id do arquivo
## continua "mamacadela" para não perder o progresso salvo.
## Tudo desta lutadora num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "MAMA CONDESSA",
	"title": "A Dança Virou Arma!",
	"height": 1.78,
	"face": 1,
	"bio": "Dançarina de afro dance criada na roda e no ringue. Boné da patinha, fone no ouvido e resposta na ponta da língua: quem chama ela de Mama Cadela vê a dama virar boxeadora.",
	"style": "Afro dance e boxe brasileiro: socos em sequência, giros e a hipnose que faz o adversário dançar.",
	"color": Color(0.85, 0.2, 0.95),
	"speed": 3.3,
	"power": 1.0,
	"specials": {
		"projectile": "Hipnose Mama Condessa",
		"spin": "Giro da Rua",
		"sweep": "Onda do Grave",
		"dash": "Passo que Derruba",
		"super": "Dança em Grupo",
	},
	"win_quotes": ["A dança virou arma, meu amor!", "Respeita a coreografia!", "Quem mandou me chamar assim?"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "hypno", "color": Color(0.8, 0.25, 1.0), "motion": "straight", "hypno": true}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"frontal": true, "stance": 0.0, "lean": 0.0, "guard": 0.3, "bounce": 0.9, "swag": 0.4, "v": "dance", "d": "head_shake"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_mamacadela_meia", "volta": "pd_mamacadela_volta", "frente": "pd_mamacadela_frente", "baixo": "pd_mamacadela_baixo", "tras": "pd_mamacadela_tras"},
	"cpu_cmds": {"perto": ["pd_mamacadela_volta", "pd_mamacadela_frente", "pd_mamacadela_baixo"], "meio": ["pd_mamacadela_frente", "pd_mamacadela_volta", "pd_mamacadela_baixo", "pd_mamacadela_tras"], "longe": ["pd_mamacadela_meia", "pd_mamacadela_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Batalha de Dança; ← + ULT = Coroa da Condessa
	"ults": {"frente": {"name": "Batalha de Dança", "cena": "pd_seq"}, "tras": {"name": "Coroa da Condessa", "cena": "pd_cai"}},
	"n": [
		["Soco de Boxe Brasileiro", {"spd": 0.9, "fx": "spark"}],
		["Agarrão com Giro de Dança", {"throw": true, "reach": -0.3, "spd": 1.1, "anim": "grab", "fx": "note"}],
		["Chute Afro", {"fx": "note"}],
		["Sequência de Socos", {"hits": 3, "dmg": 0.36, "reach": -0.1, "anim": "rajada", "limb": "hand_n", "sound": "punch", "fx": "spark"}],
	],
	"spc": {
		"pd_mamacadela_meia": {"name": "Beijo da Condessa", "fx": "note", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_mamacadela_volta": {"name": "Boné Bumerangue", "fx": "note", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_mamacadela_frente": {"name": "Passinho Deslizante", "fx": "note", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_mamacadela_baixo": {"name": "Pisada do Afro", "fx": "note", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_mamacadela_tras": {"name": "Troca de Passo", "fx": "note", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
		
		"spin": {"name": "Giro da Rua", "mech": "multi", "hits": 2, "fx": "wind"},
		"sweep": {"name": "Onda do Grave", "mech": "wave", "fx": "note"},
	},
	## Hipnose: põe os óculos e os fones, a onda roxa pega o adversário e ele dança sem querer
	"sig": {"kind": "projectile", "name": "Hipnose Mama Condessa", "fx": "note", "pspeed": 8.0, "psize": 1.35, "dmg_mul": 1.5},
	"hipnose_danca": true,
	"visuais": {"special": "mamacadela_2", "super": "mamacadela_2"},
	"def": {"name": "Me Chamou de Quê?", "type": "counter"},
	"tr": {
		"name": "Dona do Baile",
		"aura": "sound",
		"col": Color(0.95, 0.25, 0.85),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "dance",
		"sp": "Hipnose do Baile",
	},
	## golpes próprios durante o turbo
	"tr_n": [
		["Direto no Ritmo", {"spd": 0.85, "fx": "note"}],
		["Giro Arrastado", {"throw": true, "reach": -0.25, "anim": "grab", "fx": "wind"}],
		["Chute do Tambor", {"kd": true, "fx": "ring"}],
		["Rajada do Baile", {"hits": 4, "dmg": 0.28, "reach": -0.1, "anim": "rajada", "limb": "hand_n", "sound": "punch", "fx": "note"}],
	],
	## Dança em Grupo: os dançarinos entram, fazem a coreografia e batem junto (só visual: a soma é a do super de todos)
	"ult": {"name": "Dança em Grupo", "fx": "note", "finish": "spin", "grupo": 4},
	"combo": {"seq": ["punch", "kick", "punch", "kick_h"], "name": "Desce e Sobe"},
	"win": {"pose": "dance", "fx": "note"},
	## os adversários a chamam pelo apelido (quando ela usa o poder, quando acertam nela e de vez em quando);
	## ela fica furiosa, vai para cima e responde (no máximo uma vez a cada 12 s; a força não muda)
	"apelido": ["MAMA CADELA!", "VEM, CADELA!"],
	"resposta": "BRAZILIAN BOXE!\nUHAAA! TUM, TÁ! TOMA!\nSOU UMA DAMA!",
}
