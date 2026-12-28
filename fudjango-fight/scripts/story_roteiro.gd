class_name Roteiro
extends RefCounted
## ROTEIRO DO MODO HISTÓRIA EM CENAS DE ANIME (pedido do Sanka, 27/12/2026)
## Cada capítulo tem uma cena "antes" e uma "depois" da luta; a seguinte começa de onde a anterior parou.
## Quadro: [quem, texto, plano, fundo]. quem: "" = narrador, "eu" = lutador escolhido, "boss" = chefe do capítulo,
## ou o id de um lutador. plano (opcional): "aberto", "close", "impacto". fundo (opcional): outro mundo.
## Fio da história: em cada passo aparece uma tampinha dourada do Clandestino. No fim, o Kelvin conta por quê.
## Capítulo sem roteiro próprio usa os textos do story_db.gd, separados em narração e fala (veja `auto`).

const CENAS := {
	"intro": [
		["", "Vila do Sertão. Todo dia, o Sino Sagrado toca e chama a chuva.", "aberto", "cidade_barro"],
		["", "Até a noite em que ele não tocou.", "impacto", "cume_tempestade"],
		["raposa", "Um sino por uma promessa... Negócio fechado.", "close", "cume_tempestade"],
		["", "De manhã, a torre estava vazia. No chão, só uma tampinha dourada de garrafa.", "aberto", "cidade_barro"],
		["eu", "Sem sino não tem chuva. Sem chuva não tem vila. Eu vou buscar.", "close", "cidade_barro"],
		["", "FUDJANGO FIGHT. Saga 1: O Sino Sagrado.", "impacto", "canion"],
	],
	"sertao": {
		"antes": [
			["", "Na saída da vila, um violão corta o silêncio.", "aberto"],
			["boss", "Quer passar? Paga pedágio, forasteiro!", "close"],
			["eu", "Alguém levou o sino. Não tenho tempo para música.", "close"],
			["boss", "Então me mostra que aguenta o que vem pela frente.", "impacto"],
		],
		"depois": [
			["boss", "Tá bom, tá bom! Você aguenta.", "close"],
			["boss", "Vi a Raposa Astuta correndo para o mar, com um saco que fazia blém... blém...", "aberto"],
			["eu", "O sino!", "impacto"],
			["", "Na areia da estrada, brilhava outra tampinha dourada.", "aberto"],
		],
	},
	"praia": {
		"antes": [
			["", "As pegadas da Raposa acabam na água. Na praia só tem um barco, e ele tem dono.", "aberto"],
			["boss", "¡Dale, dale, arriba muchacho! Só empresto pra quem me vencer!", "close"],
			["eu", "Se eu ganhar, você me leva até onde ela foi.", "close"],
			["boss", "E se eu ganhar, você paga a pizza!", "impacto"],
		],
		"depois": [
			["boss", "Trato é trato. Sobe aí, muchacho!", "close"],
			["", "No meio do mar, o motor para. Lá embaixo, uma luz pisca no escuro.", "aberto", "recife_mare"],
			["boss", "Ela desceu aí. Eu, nesse fundo, não vou nem por pizza.", "close"],
			["eu", "Então eu vou sem você.", "impacto"],
		],
	},
	"submarino": {
		"antes": [
			["", "No fundo do mar existe um palácio de conchas. E, no palácio, alguém serrando madeira.", "aberto"],
			["boss", "Bora trabalhar! Quem entra aqui sem bater, sai em tábuas.", "close"],
			["eu", "Procuro uma raposa com um sino.", "close"],
			["boss", "Fiz um mapa para ela. O seu, só se aguentar a minha motosserra!", "impacto"],
		],
		"depois": [
			["boss", "Madeira boa é madeira que não racha. Você é madeira boa.", "close"],
			["", "O Zé entrega um mapa entalhado. O caminho não continua no mar: ele sobe.", "aberto"],
			["eu", "Uma escada... de nuvens?", "close"],
			["boss", "E leva casaco. Lá em cima mora um lobo.", "aberto"],
		],
	},
	"nuvens": {
		"antes": [
			["", "Mil degraus depois, um uivo faz a ponte tremer.", "aberto"],
			["boss", "Daqui ninguém passa. Dei a minha palavra à Raposa.", "close"],
			["eu", "Ela roubou a chuva de uma vila inteira. Você sabia?", "close"],
			["boss", "...Palavra é palavra. Em guarda!", "impacto"],
		],
		"depois": [
			["boss", "Ela me disse que o sino era dela.", "close"],
			["eu", "Ela mentiu para você também.", "close"],
			["boss", "A torre fica dentro da tempestade. Vai. E toca esse sino por mim.", "aberto"],
		],
	},
	"torre": {
		"antes": [
			["", "No topo da torre, entre raios, o Sino Sagrado balança sem fazer som.", "aberto"],
			["boss", "Veio buscar o sino, forasteiro? Chegou tarde. Ele já tem dono.", "close"],
			["eu", "Tem. A Vila do Sertão.", "close"],
			["boss", "Então vem tirar da minha mão!", "impacto"],
		],
		"depois": [
			["boss", "Espera! Eu só fui paga para levar o sino... Quem quer ele é outro.", "close"],
			["eu", "Quem?", "close"],
			["", "A Raposa some na fumaça. No lugar dela, fica uma tampinha dourada.", "aberto"],
			["", "O sino volta para a vila. Toca uma vez. E a chuva cai.", "impacto", "cidade_barro"],
		],
	},
	"templo": {
		"antes": [
			["", "Um beco, um letreiro de neon e uma porta sem nome. O Clandestino.", "aberto"],
			["eu", "Essas tampinhas douradas... são daqui.", "close"],
			["boss", "Mistura, serve e faz a festa! Pergunta de graça eu não respondo, parceiro.", "close"],
			["boss", "Hoje o drinque é você!", "impacto"],
		],
		"depois": [
			["boss", "Tem sangue frio. Guarda essa tampinha, você ainda vai precisar dela.", "close"],
			["eu", "Precisar para quê?", "close"],
			["boss", "Quem chamou todo mundo para a Liga foi o Fábio Mirabelli. O resto da história eu conto quando a casa estiver mais vazia.", "aberto"],
			["", "No porto, o barco pirata do Nikoloco já está esperando.", "aberto", "pier_por_do_sol"],
		],
	},
	"t_castelo": {
		"depois": [
			["boss", "Magari! Você chegou longe, forasteiro.", "close"],
			["boss", "Mas na semifinal não vai ter raposa nem lobo. Vai ter o barman.", "close"],
			["eu", "O Kelvin?", "impacto"],
			["", "Na mão do Barolo, a última tampinha dourada. Atrás do castelo, os coqueiros da praia balançam: vai chover coco! FASE BÔNUS!", "aberto"],
		],
	},
	"t_semifinal": {
		"antes": [
			["", "SEMIFINAL. No meio da ponte sobre o abismo, alguém espera com uma coqueteleira na mão.", "aberto"],
			["boss", "A casa está vazia. Agora eu posso contar.", "close"],
			["eu", "As tampinhas. Desde a noite do sino. Era você.", "close"],
			["boss", "Cada tampinha era um convite. Eu escolho quem está pronto para encarar ele.", "close"],
			["eu", "Ele quem?", "close"],
			["boss", "Primeiro, a saideira. E presta atenção: a cada gole, o meu poder volta inteiro.", "impacto"],
		],
		"depois": [
			["boss", "Acabou a garrafa... e você continua de pé.", "close"],
			["boss", "Está pronto. O dono do Torneio é um gato. E ele tem sete vidas.", "close"],
			["eu", "Então são sete brindes.", "close"],
			["", "O Kelvin sorri e serve o último copo. Um barco pirata encosta devagar...", "aberto", "cume_tempestade"],
		],
	},
	"t_chefao": {
		"antes": [
			["", "Do barco desce uma sombra de chapéu. Os raios param no ar.", "aberto"],
			["boss", "Juntou todas as tampinhas, foi? O Kelvin nunca erra na escolha.", "close"],
			["eu", "Foi você que começou tudo isso?", "close"],
			["boss", "Eu precisava achar um lutador que não desistisse nem no fundo do mar, nem no céu.", "close"],
			["boss", "Chegou até aqui? Então vem, que eu não caio fácil!", "impacto"],
		],
		"depois": [
			["boss", "Arretado! Fazia tempo que ninguém me sentava no chão.", "close"],
			["eu", "E agora?", "close"],
			["boss", "Agora o Torneio Mundial é seu. E a festa é no Clandestino!", "impacto"],
			["", "Na Vila do Sertão, o sino toca. Desta vez, não é para chamar a chuva: é para chamar os amigos.", "aberto", "cidade_barro"],
		],
	},
}

## respostas do lutador escolhido nos capítulos que ainda não têm roteiro próprio
const RESPOSTAS := ["Eu cheguei até aqui. Não vou parar agora.", "Fala menos e luta mais.", "Se é esse o caminho, eu passo por ele.",
	"Já ouvi pior de gente maior.", "Então vamos resolver logo.", "Eu não vim passear.", "Depois a gente fica amigo. Agora, em guarda!"]


## quadros da cena de um capítulo ("antes" ou "depois")
static func quadros(i: int, momento: String) -> Array:
	var w: Dictionary = StoryDB.WORLDS[i]
	var q: Array = (CENAS.get(w.id, {}) as Dictionary).get(momento, []) if CENAS.get(w.id, {}) is Dictionary else []
	if q.is_empty():
		q = auto(String(w["before" if momento == "antes" else "after"]))
		if momento == "antes":
			q.append(["eu", RESPOSTAS[i % RESPOSTAS.size()], "impacto"])
	return q


## separa um texto corrido em narração e falas (o que está entre aspas é fala do chefe)
static func auto(txt: String) -> Array:
	var r := []
	var ps := txt.split("\"")
	for k in ps.size():
		var s := String(ps[k]).strip_edges()
		if s.length() < 2: continue
		if k % 2 == 1:
			r.append(["boss", s, "close"])
		else:
			if s.ends_with(":"): s = s.trim_suffix(":") + "."
			r.append(["", s, "aberto"])
	return r


## fala gravada que é igual ao texto do quadro ("" = não tem gravação dessa frase)
static func voz(id: String, txt: String) -> String:
	var t := txt.to_lower()
	var ps: Array = Falas.provoca(id)
	for k in ps.size():
		if t.begins_with(String(ps[k]).to_lower().replace("\n", " ").trim_suffix(".").trim_suffix("!")):
			return "provoca" if k == 0 else "provoca_%d" % (k + 1)
	var qs: Array = CharDB.get_char(id).get("win_quotes", [])
	for k in mini(qs.size(), 3):
		if t.begins_with(String(qs[k]).to_lower().trim_suffix(".").trim_suffix("!")):
			return "vitoria_%d" % (k + 2)
	return ""
