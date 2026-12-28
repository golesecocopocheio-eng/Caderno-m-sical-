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
	## poderes de comando próprios (scripts/fichas/mamacadela.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "mc_luvas", "volta": "mc_corrente", "frente": "mc_passinho", "baixo": "mc_grave", "tras": "mc_fone"},
	"cpu_cmds": {"perto": ["mc_corrente", "mc_passinho", "mc_grave"], "meio": ["mc_passinho", "mc_grave", "mc_fone", "mc_corrente"], "longe": ["mc_luvas", "mc_grave", "mc_fone"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Nocaute no Ringue", "cena": "nocaute_ringue"}, "tras": {"name": "Trio Elétrico", "cena": "trio_eletrico"}},
	"n": [
		["Soco de Boxe Brasileiro", {"spd": 0.9, "fx": "spark"}],
		["Agarrão com Giro de Dança", {"throw": true, "reach": -0.3, "spd": 1.1, "anim": "grab", "fx": "note"}],
		["Chute Afro", {"fx": "note"}],
		["Sequência de Socos", {"hits": 3, "dmg": 0.36, "reach": -0.1, "anim": "rajada", "limb": "hand_n", "sound": "punch", "fx": "spark"}],
	],
	"spc": {
		"mc_luvas": {"name": "Rajada de Luvas", "fx": "star", "cmd": "↓↘→ + SP", "desc": "três luvas de boxe, uma atrás da outra"},
		"mc_corrente": {"name": "Corrente de Ouro", "fx": "coin", "cmd": "↓↙← + SP", "desc": "duas chicotadas com a corrente"},
		"mc_passinho": {"name": "Passinho na Pista", "fx": "note", "cmd": "→→ + SP", "desc": "desliza no piso de luz e atropela"},
		"mc_grave": {"name": "Caixa de Grave", "fx": "ring", "cmd": "↓↓ + SP", "desc": "uma caixa de som sobe do chão e joga para o alto"},
		"mc_fone": {"name": "Cabo do Fone", "fx": "note", "cmd": "←→ + SP", "desc": "prende de longe e puxa para dançar"},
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
