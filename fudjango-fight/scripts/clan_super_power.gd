class_name ClanSuperPowerSystem
## CLAN SUPER POWER ENGINEER: sistema de superpoderes individuais dos 29 lutadores.
##
## Cada lutador tem um kit próprio, só de dados (sem código repetido):
##   n     : 4 golpes normais exclusivos, nos botões A (p1), B (hp), X (k1), Y (k2)
##   sig   : golpe especial de assinatura (o 2º especial; o 1º é o poder à distância de Powers)
##   def   : habilidade defensiva especial (DEF + SP)
##   tr    : transformação (botão TRF) com aura, postura, atributos e especial próprio
##   ult   : ataque supremo (ULT) com efeito e finalização próprios
##   combo : sequência de botões exclusiva (finalizador mais forte)
##   win   : animação de vitória (pose + efeito)
##
## Modificadores dos golpes normais (todos opcionais):
##   dmg (×), spd (× tempo de preparação), reach (+m), hits (nº de acertos), launch (joga para o alto),
##   kd (derruba), low (baixo), over (aéreo/por cima), armor (não é interrompido), lunge (+avanço m),
##   stun (tonto s), drain (rouba energia), pull (puxa), hypno, push (× empurrão), fx (efeito do impacto)
##
## Tipos de defesa: counter (contra-golpe automático), reflect (devolve poderes), armor (aguenta golpes),
##   teleport (some e aparece atrás), heal (recupera vida), evade (esquiva com rastro),
##   thorns (quem bate se machuca), shell (casco: defende tudo), phase (fica intocável e anda)
## Mecânicas de assinatura: multi, pull, wave, teleport, pounce, drain, trap, grab, uppercut, stun, hypno
## Finalizações do supremo: launch, slam, spin, explode

const TR_COST := 50.0
const TR_TIME := 12.0
const DEF_COST := 25.0
const DEF_CD := 3.0
const COMBO_BONUS := 1.4

const BTN_MOVE := {"punch": "p1", "punch_h": "hp", "kick": "k1", "kick_h": "k2"}
const NORMAL_KEYS := ["p1", "hp", "k1", "k2"]

const KITS := {
	"fujango": {
		"n": [["Arranhão Ligeiro", {"spd": 0.85, "fx": "slash"}], ["Patada Dupla", {"hits": 2, "fx": "slash"}],
			["Chute de Bota", {"lunge": 0.12, "fx": "spark"}], ["Rabo Chicote", {"launch": true, "reach": 0.2, "fx": "slash"}]],
		# Fudjango Claw Power: investida felina com três cortes, cortes de energia na diagonal,
		# garras cruzadas e explosão final de energia no supremo
		"sig": {"kind": "dash", "name": "Investida Felina", "mech": "multi", "hits": 3, "fx": "slash"},
		"spc": {"spin": {"name": "Garras Cruzadas", "mech": "cross", "fx": "cross"}},
		"names": {"projectile": "Cortes de Energia", "spin": "Garras Cruzadas", "dash": "Investida Felina"},
		"claw_trail": true, "react": true,
		"def": {"name": "Sete Vidas", "type": "evade"},
		"tr": {"name": "Gato Guerreiro", "aura": "claws", "col": Color(1.0, 0.62, 0.08), "scale": 1.12, "spd": 1.25, "dmg": 1.15, "pose": "low", "sp": "Garras Gigantes"},
		# 2º nível (TRF de novo, já transformado): energia branca e listras cinza e pretas
		"tr2": {"name": "Fudjango Supremo", "aura": "claws", "col": Color(0.92, 0.95, 1.0), "scale": 1.16, "spd": 1.4, "dmg": 1.35, "pose": "low", "sp": "Garras Supremas", "stripes": 1.0},
		"ult": {"name": "Fúria de Fudjango", "fx": "cross", "finish": "explode"},
		"combo": {"seq": ["punch", "punch", "kick_h"], "name": "Miado Relâmpago"},
		"win": {"pose": "spin", "fx": "slash"}},
	"leo": {
		"n": [["Soco de Corrente", {"reach": 0.15, "fx": "spark"}], ["Mordida do Lobo", {"stun": 0.45, "drain": 8, "fx": "slash"}],
			["Coice de Lobo", {"push": 1.4, "fx": "rock"}], ["Patada Uivante", {"kd": true, "fx": "ring"}]],
		"sig": {"kind": "dash", "name": "Carga da Alcateia", "mech": "grab", "fx": "slash"},
		"def": {"name": "Uivo de Alerta", "type": "counter"},
		"tr": {"name": "Lobo da Lua Cheia", "aura": "moon", "col": Color(0.65, 0.8, 1.0), "scale": 1.1, "spd": 1.2, "dmg": 1.2, "pose": "wild", "sp": "Fúria do Lobo"},
		"ult": {"name": "Noite de Lua Cheia", "fx": "ring", "finish": "slam"},
		"combo": {"seq": ["kick", "kick", "punch_h"], "name": "Matilha"},
		"win": {"pose": "howl", "fx": "ring"}},
	"barolo": {
		"n": [["Rolo na Testa", {"fx": "spark", "stun": 0.25}], ["Rolada de Massa", {"kd": true, "push": 1.5, "fx": "rock"}],
			["Bota Punk", {"fx": "star"}], ["Chicote de Espaguete", {"reach": 0.65, "pull": true, "fx": "pasta"}]],
		"sig": {"kind": "spin", "name": "Tornado de Macarrão", "mech": "multi", "hits": 5, "pull": true, "fx": "pasta"},
		"def": {"name": "Muralha de Massa", "type": "shell"},
		"tr": {"name": "Chef Punk Supremo", "aura": "pasta", "col": Color(1.0, 0.85, 0.45), "scale": 1.1, "spd": 1.05, "dmg": 1.25, "armor": true, "pose": "heavy", "sp": "Enrolada Total"},
		"ult": {"name": "Macarronada Suprema", "fx": "pasta", "finish": "spin"},
		"combo": {"seq": ["kick", "punch_h", "punch", "kick_h"], "name": "Al Dente"},
		"win": {"pose": "rock", "fx": "pasta"}},
	"curumim": {
		"n": [["Palhetada", {"spd": 0.85, "fx": "note"}], ["Guitarrada", {"kd": true, "fx": "note"}],
			["Passo de Reggae", {"fx": "peace"}], ["Riff Rasteiro", {"low": true, "reach": 0.25, "fx": "note"}]],
		"sig": {"kind": "sweep", "name": "Onda Sonora", "mech": "wave", "fx": "ring"},
		"def": {"name": "Acorde Defensivo", "type": "reflect"},
		"tr": {"name": "Rato Rockstar", "aura": "sound", "col": Color(1.0, 0.88, 0.25), "scale": 1.08, "spd": 1.2, "dmg": 1.15, "pose": "wild", "sp": "Solo Hipnótico", "sp_mech": "hypno"},
		"ult": {"name": "Arrastão do Curumim", "fx": "note", "finish": "launch"},
		"combo": {"seq": ["punch", "kick", "punch", "kick_h"], "name": "Ritmo Roots"},
		"win": {"pose": "point", "fx": "note"}},
	"ze": {
		"n": [["Spray na Cara", {"stun": 0.35, "reach": -0.1, "fx": "splash"}], ["Latada de Tinta", {"kd": true, "fx": "splash"}],
			["Rasteira do Andaime", {"low": true, "fx": "rock"}], ["Chute Grafite", {"launch": true, "fx": "splash"}]],
		"sig": {"kind": "sweep", "name": "Poça de Tinta", "mech": "trap", "fx": "splash"},
		"def": {"name": "Lona Protetora", "type": "armor"},
		"tr": {"name": "Grafiteiro Lendário", "aura": "paint", "col": Color(0.2, 0.85, 1.0), "scale": 1.08, "spd": 1.15, "dmg": 1.2, "pose": "tall", "sp": "Mural Relâmpago"},
		"ult": {"name": "Mural do Zé", "fx": "splash", "finish": "explode"},
		"combo": {"seq": ["punch", "punch_h", "kick"], "name": "Rabisco Triplo"},
		"win": {"pose": "paint", "fx": "splash"},
		"names": {"projectile": "Spray Triplo", "spin": "Rolinho Giratório", "sweep": "Poça de Tinta", "dash": "Grafite Relâmpago", "super": "Mural do Zé"}},
	"gastao": {
		"n": [["Jab Ligeirinho", {"spd": 0.65, "dmg": 0.85, "fx": "wind"}], ["Soco Turbinado", {"hits": 3, "dmg": 0.55, "fx": "wind"}],
			["Chute de Tênis", {"spd": 0.8, "fx": "spark"}], ["Voadora", {"lunge": 0.45, "kd": true, "fx": "wind"}]],
		"sig": {"kind": "dash", "name": "Arrancada do Gastão", "mech": "teleport", "fx": "wind"},
		"def": {"name": "Piscou, Sumiu", "type": "teleport"},
		"tr": {"name": "Modo Ventania", "aura": "wind", "col": Color(0.55, 1.0, 0.35), "scale": 1.05, "spd": 1.45, "dmg": 1.05, "pose": "low", "sp": "Ciclone Ligeiro"},
		"ult": {"name": "Mil Patadas por Segundo", "fx": "wind", "finish": "launch"},
		"combo": {"seq": ["punch", "punch", "punch", "kick"], "name": "Corrida Maluca"},
		"win": {"pose": "hop_punch", "fx": "wind"}},
	"ratoneon": {
		"n": [["Garra Neon", {"fx": "neon"}], ["Choque Neon", {"stun": 0.5, "fx": "neon"}],
			["Cauda Chicote", {"reach": 0.45, "fx": "neon"}], ["Bote das Sombras", {"over": true, "lunge": 0.25, "fx": "neon"}]],
		"sig": {"kind": "spin", "name": "Dreno Neon", "mech": "drain", "fx": "neon"},
		"def": {"name": "Sombra Fugidia", "type": "phase"},
		"tr": {"name": "Rato Neon Sombrio", "aura": "neon", "col": Color(0.2, 1.0, 0.9), "scale": 1.1, "spd": 1.25, "dmg": 1.15, "pose": "low", "sp": "Curto-Circuito"},
		"ult": {"name": "Apagão Neon", "fx": "neon", "finish": "explode"},
		"combo": {"seq": ["kick", "punch", "kick_h"], "name": "Beco Escuro"},
		"win": {"pose": "flex", "fx": "neon"}},
	"jaguar": {
		"n": [["Garra Dourada", {"fx": "slash"}], ["Patada da Mata", {"kd": true, "fx": "slash"}],
			["Chute Felino", {"spd": 0.9, "fx": "leaf"}], ["Salto do Jaguar", {"over": true, "launch": true, "fx": "leaf"}]],
		"sig": {"kind": "dash", "name": "Bote do Rei", "mech": "pounce", "fx": "slash"},
		"def": {"name": "Instinto Dourado", "type": "counter"},
		"tr": {"name": "Rei da Mata", "aura": "leaf", "col": Color(1.0, 0.78, 0.2), "scale": 1.12, "spd": 1.2, "dmg": 1.2, "pose": "low", "sp": "Salto Real"},
		"ult": {"name": "Fúria da Selva Dourada", "fx": "leaf", "finish": "slam"},
		"combo": {"seq": ["punch", "kick", "kick_h"], "name": "Trilha da Mata"},
		"win": {"pose": "kick_pose", "fx": "leaf"}},
	"pantera": {
		"n": [["Unhada Elegante", {"spd": 0.85, "fx": "heart"}], ["Giro de Argola", {"hits": 2, "fx": "star"}],
			["Chute Pantera", {"fx": "heart"}], ["Meia-Lua", {"launch": true, "reach": 0.2, "fx": "star"}]],
		"sig": {"kind": "spin", "name": "Pirueta da Pantera", "mech": "multi", "hits": 4, "fx": "heart"},
		"def": {"name": "Passo de Gata", "type": "evade"},
		"tr": {"name": "Pantera Escarlate", "aura": "heart", "col": Color(1.0, 0.25, 0.45), "scale": 1.06, "spd": 1.3, "dmg": 1.1, "pose": "tall", "sp": "Valsa Mortal"},
		"ult": {"name": "Dança Mortal", "fx": "heart", "finish": "spin"},
		"combo": {"seq": ["kick", "punch", "kick", "punch_h"], "name": "Passo Duplo"},
		"win": {"pose": "dance", "fx": "heart"}},
	"gorila": {
		"n": [["Tapa de Pilão", {"push": 1.3, "fx": "rock"}], ["Martelada", {"kd": true, "armor": true, "dmg": 1.15, "fx": "rock"}],
			["Pisão", {"low": true, "fx": "rock"}], ["Joelhada do Morro", {"launch": true, "armor": true, "fx": "rock"}]],
		"sig": {"kind": "sweep", "name": "Terremoto Local", "mech": "wave", "fx": "rock"},
		"def": {"name": "Peito de Aço", "type": "armor"},
		"tr": {"name": "Rei do Morro", "aura": "rock", "col": Color(0.85, 0.65, 0.35), "scale": 1.15, "spd": 0.95, "dmg": 1.35, "armor": true, "pose": "heavy", "sp": "Avalanche do Morro"},
		"ult": {"name": "Terremoto do Morro", "fx": "rock", "finish": "slam"},
		"combo": {"seq": ["punch", "punch_h", "punch_h", "kick_h"], "name": "Demolição"},
		"win": {"pose": "chest_beat", "fx": "rock"}},
	"cobra": {
		"n": [["Picada Dourada", {"spd": 0.8, "fx": "venom"}], ["Bote Real", {"stun": 0.4, "fx": "venom"}],
			["Cauda Rasteira", {"low": true, "reach": 0.3, "fx": "venom"}], ["Abraço da Cauda", {"pull": true, "kd": true, "fx": "venom"}]],
		"sig": {"kind": "dash", "name": "Bote Hipnótico", "mech": "hypno", "fx": "venom"},
		"def": {"name": "Escama Dourada", "type": "reflect"},
		"tr": {"name": "Rainha Serpente", "aura": "venom", "col": Color(0.95, 0.8, 0.2), "scale": 1.1, "spd": 1.15, "dmg": 1.2, "pose": "tall", "sp": "Olhar da Rainha", "sp_mech": "hypno"},
		"ult": {"name": "Abraço da Serpente", "fx": "venom", "finish": "spin"},
		"combo": {"seq": ["punch", "kick", "punch_h"], "name": "Espiral Real"},
		"win": {"pose": "sway", "fx": "venom"}},
	"boto": {
		"n": [["Tapa de Nadadeira", {"push": 1.3, "fx": "bubble"}], ["Cabeçada Risonha", {"stun": 0.35, "fx": "bubble"}],
			["Rabada Baiana", {"reach": 0.3, "fx": "splash"}], ["Onda de Bermuda", {"kd": true, "fx": "bubble"}]],
		"sig": {"kind": "sweep", "name": "Ressaca", "mech": "pull", "fx": "bubble"},
		"def": {"name": "Bolha Protetora", "type": "heal"},
		"tr": {"name": "Boto Encantado", "aura": "water", "col": Color(0.4, 0.8, 1.0), "scale": 1.1, "spd": 1.1, "dmg": 1.2, "pose": "float", "sp": "Redemoinho do Mar"},
		"ult": {"name": "Maremoto Baiano", "fx": "bubble", "finish": "spin"},
		"combo": {"seq": ["kick", "kick_h", "punch_h"], "name": "Maré Alta"},
		"win": {"pose": "dance", "fx": "bubble"}},
	"galoouro": {
		"n": [["Bicada de Fogo", {"spd": 0.85, "fx": "fire"}], ["Asa de Ouro", {"hits": 2, "fx": "feather"}],
			["Esporada", {"fx": "fire"}], ["Voo do Campeão", {"over": true, "launch": true, "fx": "fire"}]],
		"sig": {"kind": "spin", "name": "Redemoinho de Fogo", "mech": "multi", "hits": 4, "fx": "fire"},
		"def": {"name": "Penas Brasa", "type": "thorns"},
		"tr": {"name": "Fênix da Roça", "aura": "flame", "col": Color(1.0, 0.5, 0.05), "scale": 1.12, "spd": 1.2, "dmg": 1.25, "pose": "tall", "sp": "Asa Flamejante"},
		"ult": {"name": "Galo de Ouro Supremo", "fx": "fire", "finish": "explode"},
		"combo": {"seq": ["punch", "punch_h", "kick_h"], "name": "Rinha de Ouro"},
		"win": {"pose": "flex", "fx": "fire"}},
	"galoturbo": {
		"n": [["Joinha", {"fx": "star"}], ["Soco Estiloso", {"hits": 2, "fx": "star"}],
			["Chute de Marca", {"spd": 0.85, "fx": "star"}], ["Turbo Kick", {"lunge": 0.35, "kd": true, "fx": "wind"}]],
		"sig": {"kind": "dash", "name": "Arrancada Turbo", "mech": "multi", "hits": 3, "fx": "star"},
		"def": {"name": "Pose de Óculos", "type": "teleport"},
		"tr": {"name": "Modo Turbo", "aura": "star", "col": Color(1.0, 0.25, 0.25), "scale": 1.06, "spd": 1.4, "dmg": 1.1, "pose": "wild", "sp": "Turbo Giro Total"},
		"ult": {"name": "Show Turbo", "fx": "star", "finish": "launch"},
		"combo": {"seq": ["kick", "punch", "punch", "kick_h"], "name": "Estilo Livre"},
		"win": {"pose": "point", "fx": "star"},
		"names": {"super": "Show Turbo"}},
	"javali": {
		"n": [["Fuçada", {"push": 1.4, "fx": "rock"}], ["Presa Afiada", {"kd": true, "dmg": 1.1, "fx": "slash"}],
			["Coice Selvagem", {"armor": true, "fx": "rock"}], ["Investida Curta", {"lunge": 0.4, "armor": true, "kd": true, "fx": "rock"}]],
		"sig": {"kind": "dash", "name": "Investida do Javali", "mech": "grab", "fx": "rock"},
		"def": {"name": "Couro Grosso", "type": "armor"},
		"tr": {"name": "Fera Enfurecida", "aura": "flame", "col": Color(0.9, 0.3, 0.15), "scale": 1.14, "spd": 1.1, "dmg": 1.3, "armor": true, "pose": "heavy", "sp": "Estouro Selvagem"},
		"ult": {"name": "Estouro da Manada", "fx": "rock", "finish": "slam"},
		"combo": {"seq": ["kick", "punch", "punch_h"], "name": "Chiqueiro"},
		"win": {"pose": "chest_beat", "fx": "rock"}},
	"tatuferro": {
		"n": [["Laçada Curta", {"reach": 0.4, "pull": true, "fx": "spark"}], ["Coronhada", {"stun": 0.4, "fx": "spark"}],
			["Bota de Espora", {"fx": "spark"}], ["Casco Giratório", {"hits": 2, "kd": true, "fx": "rock"}]],
		"sig": {"kind": "spin", "name": "Bola de Ferro", "mech": "multi", "hits": 3, "fx": "rock"},
		"def": {"name": "Casca de Ferro", "type": "shell"},
		"tr": {"name": "Tatu Blindado", "aura": "iron", "col": Color(0.75, 0.75, 0.82), "scale": 1.08, "spd": 1.0, "dmg": 1.2, "armor": true, "pose": "heavy", "sp": "Rolo Compressor"},
		"ult": {"name": "Casco de Aço", "fx": "rock", "finish": "slam"},
		"combo": {"seq": ["punch", "kick", "punch", "punch_h"], "name": "Laço e Espora"},
		"win": {"pose": "hat_tip", "fx": "star"}},
	"jacare": {
		"n": [["Braço Cruzado", {"armor": true, "fx": "splash"}], ["Mordida de Aço", {"stun": 0.55, "dmg": 1.1, "fx": "slash"}],
			["Rabada Baixa", {"low": true, "reach": 0.35, "fx": "splash"}], ["Giro da Cauda", {"kd": true, "fx": "splash"}]],
		"sig": {"kind": "spin", "name": "Giro da Morte", "mech": "grab", "fx": "splash"},
		"def": {"name": "Couro de Jacaré", "type": "thorns"},
		"tr": {"name": "Jacaré do Pântano", "aura": "water", "col": Color(0.3, 0.75, 0.45), "scale": 1.14, "spd": 1.0, "dmg": 1.3, "armor": true, "pose": "heavy", "sp": "Bocada Final"},
		"ult": {"name": "Mandíbula de Aço", "fx": "splash", "finish": "slam"},
		"combo": {"seq": ["kick", "punch_h", "punch_h"], "name": "Pântano"},
		"win": {"pose": "flex", "fx": "splash"}},
	"macaco": {
		"n": [["Tapinha Zoeiro", {"spd": 0.7, "dmg": 0.85, "fx": "star"}], ["Cascudo", {"stun": 0.3, "fx": "star"}],
			["Chute de Galho", {"fx": "leaf"}], ["Cambalhota", {"over": true, "launch": true, "fx": "leaf"}]],
		"sig": {"kind": "dash", "name": "Pulo de Galho", "mech": "teleport", "fx": "leaf"},
		"def": {"name": "Casca de Banana", "type": "evade"},
		"tr": {"name": "Macaco Maluco", "aura": "leaf", "col": Color(1.0, 0.9, 0.2), "scale": 1.05, "spd": 1.35, "dmg": 1.1, "pose": "wild", "sp": "Chuva de Bananas"},
		"ult": {"name": "Zoeira Total", "fx": "star", "finish": "spin"},
		"combo": {"seq": ["punch", "punch", "kick", "kick"], "name": "Macacada"},
		"win": {"pose": "hop_punch", "fx": "leaf"}},
	"puma": {
		"n": [["Garra Rápida", {"spd": 0.85, "fx": "slash"}], ["Golpe da Caçadora", {"stun": 0.35, "fx": "slash"}],
			["Chute Silencioso", {"fx": "wind"}], ["Bote Alto", {"over": true, "kd": true, "fx": "slash"}]],
		"sig": {"kind": "dash", "name": "Salto da Puma", "mech": "pounce", "fx": "slash"},
		"def": {"name": "Olho da Caçadora", "type": "counter"},
		"tr": {"name": "Puma Selvagem", "aura": "claws", "col": Color(1.0, 0.55, 0.2), "scale": 1.08, "spd": 1.3, "dmg": 1.15, "pose": "low", "sp": "Caça Relâmpago"},
		"ult": {"name": "Caçada Final", "fx": "slash", "finish": "slam"},
		"combo": {"seq": ["punch", "punch_h", "kick", "kick_h"], "name": "Rastro de Caça"},
		"win": {"pose": "kick_pose", "fx": "slash"}},
	"raposa": {
		"n": [["Finta", {"spd": 0.8, "fx": "neon"}], ["Golpe Esperto", {"stun": 0.4, "fx": "neon"}],
			["Rasteira Astuta", {"low": true, "fx": "wind"}], ["Rabo Ilusório", {"over": true, "reach": 0.25, "fx": "neon"}]],
		"sig": {"kind": "dash", "name": "Bote Astuto", "mech": "teleport", "fx": "neon"},
		"def": {"name": "Ilusão", "type": "teleport"},
		"tr": {"name": "Raposa de Nove Caudas", "aura": "foxfire", "col": Color(0.35, 0.6, 1.0), "scale": 1.08, "spd": 1.25, "dmg": 1.15, "pose": "float", "sp": "Fogo-Fátuo"},
		"ult": {"name": "Golpe de Mestre", "fx": "neon", "finish": "explode"},
		"combo": {"seq": ["kick", "punch", "punch", "punch_h"], "name": "Truque Triplo"},
		"win": {"pose": "bow", "fx": "neon"}},
	"carneiro": {
		"n": [["Paz no Peito", {"push": 1.2, "fx": "peace"}], ["Cabeçada Roots", {"kd": true, "dmg": 1.1, "fx": "peace"}],
			["Passo do Poncho", {"fx": "leaf"}], ["Chifrada Alta", {"launch": true, "fx": "peace"}]],
		"sig": {"kind": "dash", "name": "Cabeçada Roots", "mech": "uppercut", "fx": "peace"},
		"def": {"name": "Vibração Boa", "type": "heal"},
		"tr": {"name": "Carneiro Zen", "aura": "peace", "col": Color(0.25, 0.85, 0.35), "scale": 1.1, "spd": 1.05, "dmg": 1.25, "armor": true, "pose": "tall", "sp": "Chifrada Cósmica"},
		"ult": {"name": "Paz e Pancada", "fx": "peace", "finish": "launch"},
		"combo": {"seq": ["kick", "kick_h", "punch"], "name": "Um Amor"},
		"win": {"pose": "peace", "fx": "peace"}},
	"onca": {
		"n": [["Unha da Onça", {"fx": "slash"}], ["Rugido no Ouvido", {"stun": 0.5, "fx": "ring"}],
			["Chute Pintado", {"fx": "slash"}], ["Salto Feroz", {"over": true, "kd": true, "lunge": 0.25, "fx": "slash"}]],
		"sig": {"kind": "spin", "name": "Garra Furacão", "mech": "multi", "hits": 4, "fx": "slash"},
		"def": {"name": "Território", "type": "thorns"},
		"tr": {"name": "Onça Ancestral", "aura": "claws", "col": Color(0.95, 0.7, 0.2), "scale": 1.12, "spd": 1.2, "dmg": 1.25, "pose": "wild", "sp": "Rugido Ancestral"},
		"ult": {"name": "Rainha da Selva", "fx": "slash", "finish": "slam"},
		"combo": {"seq": ["punch", "punch", "kick", "kick_h"], "name": "Pintas"},
		"win": {"pose": "howl", "fx": "slash"},
		"names": {"super": "Rainha da Selva"}},
	"touro": {
		"n": [["Murro de Arado", {"push": 1.4, "fx": "rock"}], ["Chifrada", {"kd": true, "dmg": 1.15, "armor": true, "fx": "fire"}],
			["Pisada", {"low": true, "fx": "rock"}], ["Coice do Sertão", {"launch": true, "fx": "fire"}]],
		"sig": {"kind": "dash", "name": "Investida do Touro", "mech": "grab", "fx": "fire"},
		"def": {"name": "Pele de Couro", "type": "armor"},
		"tr": {"name": "Touro em Chamas", "aura": "flame", "col": Color(1.0, 0.25, 0.05), "scale": 1.15, "spd": 1.05, "dmg": 1.35, "armor": true, "pose": "heavy", "sp": "Chifre de Fogo"},
		"ult": {"name": "Estouro da Boiada", "fx": "fire", "finish": "slam"},
		"combo": {"seq": ["kick", "punch_h", "kick", "kick_h"], "name": "Rodeio"},
		"win": {"pose": "chest_beat", "fx": "fire"}},
	"naja": {
		"n": [["Presa Verde", {"spd": 0.8, "fx": "venom"}], ["Veneno no Golpe", {"drain": 10, "stun": 0.3, "fx": "venom"}],
			["Rasteira Mortal", {"low": true, "fx": "venom"}], ["Bote Mortal", {"lunge": 0.3, "kd": true, "fx": "venom"}]],
		"sig": {"kind": "spin", "name": "Serpente Giratória", "mech": "stun", "fx": "venom"},
		"def": {"name": "Capuz Aberto", "type": "counter"},
		"tr": {"name": "Naja Imperial", "aura": "venom", "col": Color(0.35, 0.95, 0.25), "scale": 1.1, "spd": 1.15, "dmg": 1.25, "pose": "tall", "sp": "Nuvem Tóxica", "sp_mech": "drain"},
		"ult": {"name": "Veneno Supremo", "fx": "venom", "finish": "explode"},
		"combo": {"seq": ["punch", "punch", "punch_h"], "name": "Três Presas"},
		"win": {"pose": "sway", "fx": "venom"}},
	"tatubala": {
		"n": [["Soco de Casca", {"spd": 0.8, "fx": "spark"}], ["Bala Curta", {"lunge": 0.3, "fx": "wind"}],
			["Chute Ligeiro", {"spd": 0.8, "fx": "wind"}], ["Enrola e Bate", {"hits": 2, "kd": true, "fx": "rock"}]],
		"sig": {"kind": "dash", "name": "Disparo do Tatu", "mech": "multi", "hits": 4, "fx": "wind"},
		"def": {"name": "Enrolar", "type": "shell"},
		"tr": {"name": "Tatu Projétil", "aura": "wind", "col": Color(1.0, 0.55, 0.2), "scale": 1.06, "spd": 1.4, "dmg": 1.15, "pose": "low", "sp": "Ricochete"},
		"ult": {"name": "Tatu Bala Supremo", "fx": "wind", "finish": "spin"},
		"combo": {"seq": ["kick", "kick", "punch", "punch_h"], "name": "Rajada de Casca"},
		"win": {"pose": "spin", "fx": "wind"}},
	"jurema": {
		"n": [["Leque de Saia", {"fx": "coin"}], ["Rodopio", {"hits": 2, "fx": "coin"}],
			["Passo de Xote", {"fx": "star"}], ["Chute de Forró", {"launch": true, "fx": "coin"}]],
		"sig": {"kind": "spin", "name": "Rodopio da Saia", "mech": "pull", "fx": "coin"},
		"def": {"name": "Rodada de Forró", "type": "evade"},
		"tr": {"name": "Rainha do Forró", "aura": "coin", "col": Color(1.0, 0.82, 0.2), "scale": 1.06, "spd": 1.3, "dmg": 1.15, "pose": "float", "sp": "Xaxado Dourado"},
		"ult": {"name": "Dança da Jurema", "fx": "coin", "finish": "spin"},
		"combo": {"seq": ["kick", "kick", "kick_h"], "name": "Arrasta-Pé"},
		"win": {"pose": "dance", "fx": "coin"}},
	"galobravo": {
		"n": [["Bico Reto", {"spd": 0.85, "fx": "feather"}], ["Palma do Mestre", {"push": 1.5, "kd": true, "fx": "ring"}],
			["Esporão Baixo", {"low": true, "fx": "feather"}], ["Chute da Faixa", {"launch": true, "fx": "feather"}]],
		"sig": {"kind": "dash", "name": "Investida do Mestre", "mech": "uppercut", "fx": "feather"},
		"def": {"name": "Postura do Terreiro", "type": "counter"},
		"tr": {"name": "Mestre da Faixa Vermelha", "aura": "feather", "col": Color(1.0, 0.3, 0.2), "scale": 1.08, "spd": 1.2, "dmg": 1.2, "pose": "tall", "sp": "Furacão de Penas"},
		"ult": {"name": "Canto do Mestre", "fx": "feather", "finish": "launch"},
		"combo": {"seq": ["punch", "kick", "kick", "punch_h"], "name": "Kata do Terreiro"},
		"win": {"pose": "bow", "fx": "feather"}},
	"roqueiro": {
		"n": [["Microfonada", {"fx": "note"}], ["Grito no Ouvido", {"stun": 0.5, "fx": "ring"}],
			["Chute de Palco", {"fx": "star"}], ["Mosh", {"lunge": 0.35, "kd": true, "fx": "note"}]],
		"sig": {"kind": "spin", "name": "Microfone Giratório", "mech": "hypno", "fx": "note"},
		"def": {"name": "Microfonia", "type": "reflect"},
		"tr": {"name": "Porco Aranha no Palco", "aura": "sound", "col": Color(0.85, 0.3, 1.0), "scale": 1.1, "spd": 1.1, "dmg": 1.2, "pose": "wild", "sp": "Bis Hipnótico", "sp_mech": "hypno"},
		"ult": {"name": "Show de Encerramento", "fx": "note", "finish": "explode"},
		"combo": {"seq": ["punch", "punch_h", "punch"], "name": "Refrão"},
		"win": {"pose": "rock", "fx": "note"}},
	"mathias": {
		"n": [["Pincelada", {"reach": 0.3, "fx": "paint"}], ["Paletada", {"kd": true, "fx": "paint"}],
			["Chute Respingado", {"fx": "splash"}], ["Traço Longo", {"reach": 0.55, "fx": "paint"}]],
		"sig": {"kind": "dash", "name": "Traço de Mestre", "mech": "teleport", "fx": "paint"},
		"def": {"name": "Tela em Branco", "type": "phase"},
		"tr": {"name": "Mestre das Cores", "aura": "paint", "col": Color(0.3, 0.5, 1.0), "scale": 1.08, "spd": 1.15, "dmg": 1.2, "pose": "tall", "sp": "Arco-Íris Total"},
		"ult": {"name": "Obra-Prima", "fx": "paint", "finish": "explode"},
		"combo": {"seq": ["punch", "punch", "punch_h", "kick_h"], "name": "Três Pinceladas"},
		"win": {"pose": "paint", "fx": "paint"}},
	"alexandre": {
		"n": [["Soco Direto", {"spd": 0.9, "fx": "spark"}], ["Agarrão do Grande", {"throw": true, "reach": -0.3, "spd": 1.1, "anim": "grab", "fx": "star"}],
			["Chute Frontal", {"push": 1.35, "fx": "spark"}], ["Garrafada", {"stun": 0.6, "anim": "bottle", "limb": "hand_n", "reach": -0.2, "fx": "glass", "sound": "bottle"}]],
		"extra": {"lk": "Chute Baixo", "el": "Cotovelada", "kn": "Joelhada", "cp": "Gancho de Baixo"},
		# o poder do botão SP parado / ↓↘→ é a explosão dourada (no lugar do poder à distância)
		"remap": {"projectile": "burst"},
		"sig": {"kind": "dash", "name": "Abraço do Grande", "mech": "grab", "fx": "star"},
		"def": {"name": "Charme Irresistível", "type": "counter"},
		"tr": {"name": "Modo Lenda Dourada", "aura": "star", "col": Color(1.0, 0.8, 0.25), "scale": 1.08, "spd": 1.15, "dmg": 1.2, "pose": "tall", "sp": "Abraço Dourado"},
		"ult": {"name": "Saideira Lendária", "fx": "coin", "finish": "explode"},
		"combo": {"seq": ["punch", "punch", "kick"], "name": "Três Doses"},
		"win": {"pose": "hair", "fx": "coin"},
		"names": {"burst": "CHATGPT!"},
		"shout": "CHAT! CHATGPT! CHAAAAT!"},
}


static func kit(id: String) -> Dictionary:
	return KITS.get(id, {})


static func has_kit(id: String) -> bool:
	return KITS.has(id)


## Nome mostrado para um golpe normal (p2 é a continuação do p1).
static func normal_name(id: String, nm: String) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var key := "p1" if nm == "p2" else nm
	var i := NORMAL_KEYS.find(key)
	if i < 0 and k.has("extra"):
		return String(k.extra.get(nm, ""))
	return String(k.n[i][0]) if i >= 0 else ""


## Nome de um especial (o kit pode sobrescrever os nomes do CharDB).
static func special_name(id: String, kind: String, transformed := false) -> String:
	var k := kit(id)
	if transformed and not k.is_empty() and kind == String(k.sig.kind):
		return String(k.tr.sp)
	if not k.is_empty() and k.has("spc") and k.spc.has(kind) and k.spc[kind].has("name"):
		return String(k.spc[kind].name)
	if not k.is_empty() and k.has("names") and k.names.has(kind):
		return String(k.names[kind])
	if not k.is_empty() and kind == String(k.sig.kind):
		return String(k.sig.name)
	if not k.is_empty() and kind == "super":
		return String(k.ult.name)
	return String(CharDB.get_char(id).specials.get(kind, kind))


## Aplica o golpe normal exclusivo do lutador sobre o golpe base.
static func mod_normal(id: String, nm: String, a: Dictionary, transformed: bool) -> Dictionary:
	var k := kit(id)
	if k.is_empty():
		return a
	var key := "p1" if nm == "p2" else nm
	var i := NORMAL_KEYS.find(key)
	if i < 0:
		if k.has("extra") and k.extra.has(nm):
			a["move_name"] = String(k.extra[nm])
		if transformed:
			a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		return a
	var m: Dictionary = k.n[i][1]
	a["move_name"] = String(k.n[i][0])
	a.dmg = float(a.dmg) * float(m.get("dmg", 1.0))
	a.startup = float(a.startup) * float(m.get("spd", 1.0))
	a.reach = float(a.get("reach", 1.3)) + float(m.get("reach", 0.0))
	if m.has("push"): a.push = float(a.get("push", 1.5)) * float(m.push)
	for f in ["launch", "low", "armor", "pull", "hypno", "throw"]:
		if m.get(f, false): a[f] = true
	for f in ["anim", "limb", "sound"]:
		if m.has(f): a[f] = m[f]
	if m.get("kd", false): a["knockdown"] = true
	if m.get("over", false): a["overhead"] = true
	if m.has("stun"): a["stagger_t"] = float(m.stun)
	if m.has("drain"): a["drain"] = float(m.drain)
	if m.has("lunge"): a["lunge"] = float(m.lunge)
	var hits := int(m.get("hits", 1))
	if hits > 1:
		a["hits"] = hits
		a.active = maxf(float(a.active), 0.07 * hits)
	a["fx"] = String(m.get("fx", "spark"))
	if transformed:
		a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		a.startup = float(a.startup) * 0.92
	return a


## Especial de assinatura (e a versão turbinada durante a transformação).
static func mod_special(id: String, kind: String, a: Dictionary, transformed: bool) -> Dictionary:
	var k := kit(id)
	if k.is_empty():
		return a
	var sig: Dictionary = k.sig
	a["fx"] = String(sig.get("fx", "spark"))
	if k.has("spc") and k.spc.has(kind):
		var sp: Dictionary = k.spc[kind]
		if sp.has("mech"): a["mech"] = String(sp.mech)
		if sp.has("fx"): a["fx"] = String(sp.fx)
	if kind == String(sig.kind):
		a["mech"] = String(sig.get("mech", ""))
		if sig.has("hits"):
			a["hits"] = int(sig.hits)
			a.active = maxf(float(a.active), 0.09 * int(sig.hits))
		if sig.get("pull", false): a["pull"] = true
		if transformed:
			a.dmg = float(a.dmg) * 1.35
			a["hits"] = int(a.get("hits", 1)) + 1
			a.active = maxf(float(a.active), 0.09 * int(a.hits))
			a["big"] = true
			if k.tr.has("sp_mech"): a["mech2"] = String(k.tr.sp_mech)
	if transformed:
		a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		if kind == "projectile":
			a["psize"] = float(a.get("psize", 1.0)) * 1.4
			a["pspeed"] = float(a.get("pspeed", 8.0)) * 1.2
	return a


## Custo de um especial (a assinatura sai pela metade transformado).
static func special_cost(id: String, kind: String, base: float, transformed: bool) -> float:
	var k := kit(id)
	if transformed and not k.is_empty() and kind == String(k.sig.kind):
		return base * 0.5
	return base


## Próximo golpe do combo exclusivo, ou "" se o botão não continua a sequência.
static func combo_next(id: String, done: Array, btn: String, cur: String) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var seq: Array = k.combo.seq
	if done.size() >= seq.size() or seq[done.size()] != btn:
		return ""
	for i in done.size():
		if done[i] != seq[i]:
			return ""
	var nm: String = BTN_MOVE[btn]
	if btn == "punch" and cur == "p1": nm = "p2"
	return nm


## Os botões já apertados ainda batem com o começo do combo exclusivo?
static func combo_prefix(id: String, done: Array) -> bool:
	var k := kit(id)
	if k.is_empty() or done.is_empty():
		return false
	var seq: Array = k.combo.seq
	if done.size() > seq.size():
		return false
	for i in done.size():
		if done[i] != seq[i]:
			return false
	return true


static func combo_len(id: String) -> int:
	var k := kit(id)
	return 0 if k.is_empty() else (k.combo.seq as Array).size()


## Texto da sequência do combo para a lista de golpes (A, B, X, Y).
static func combo_text(id: String) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var lbl := {"punch": "A", "punch_h": "B", "kick": "X", "kick_h": "Y"}
	var parts := []
	for b in k.combo.seq:
		parts.append(lbl[b])
	return "-".join(parts)


## Cor do poder do lutador.
static func color(id: String) -> Color:
	var k := kit(id)
	if not k.is_empty() and k.tr.has("col"):
		return k.tr.col
	return Powers.get_for(id).get("color", Color.WHITE)


const DEF_INFO := {
	"counter": "contra-golpe automático", "reflect": "devolve poderes e defende tudo", "armor": "aguenta golpes sem cair",
	"teleport": "some e aparece atrás", "heal": "recupera vida", "evade": "esquiva com rastro",
	"thorns": "quem bate se machuca", "shell": "casco que defende tudo", "phase": "fica intocável e anda",
}
const MECH_INFO := {
	"multi": "vários golpes seguidos", "pull": "puxa o adversário", "wave": "onda pelo chão", "teleport": "aparece atrás e ataca",
	"pounce": "salto que cai por cima", "drain": "rouba energia", "trap": "armadilha no chão", "grab": "agarra e arremessa",
	"uppercut": "joga para o alto", "stun": "deixa tonto", "hypno": "hipnotiza",
}


## Lista de golpes do lutador (tela de personagens e pausa).
static func move_list(id: String) -> Array:
	var k := kit(id)
	if k.is_empty():
		return []
	var out := []
	var btn := ["A", "B", "X", "Y"]
	for i in 4:
		out.append([btn[i], String(k.n[i][0])])
	if k.has("remap") and k.remap.has("projectile"):
		out.append(["SP parado ou ↓↘→ + SP", "%s (explosão dourada em volta)" % special_name(id, String(k.remap.projectile))])
	else:
		out.append(["↓↘→ + SP", special_name(id, "projectile")])
	out.append([_sig_cmd(String(k.sig.kind)), "%s (%s)" % [String(k.sig.name), MECH_INFO.get(String(k.sig.get("mech", "")), "")]])
	out.append(["DEF + SP", "%s (%s)" % [String(k.def.name), DEF_INFO.get(String(k.def.type), "")]])
	out.append(["TRF", "%s: %s" % [String(k.tr.name), String(k.tr.sp)]])
	out.append(["ULT", String(k.ult.name)])
	out.append([combo_text(id), "Combo %s" % String(k.combo.name)])
	if k.has("extra"):
		var cmd := {"lk": "↓ + X", "el": "→ + A colado", "kn": "→ + X colado", "cp": "↓ + A"}
		for e in k.extra:
			out.append([cmd.get(e, e), String(k.extra[e])])
	return out


## Especial trocado por um golpe próprio (ex.: Alexandre: poder à distância -> explosão dourada).
static func remap_special(id: String, kind: String) -> String:
	var k := kit(id)
	if k.is_empty() or not k.has("remap"):
		return kind
	return String(k.remap.get(kind, kind))


static func _sig_cmd(kind: String) -> String:
	match kind:
		"dash": return "→ + SP"
		"spin": return "← + SP"
		"sweep": return "↓ + SP"
	return "SP"
