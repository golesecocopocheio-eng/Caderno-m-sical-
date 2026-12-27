class_name Falas
## Falas extras de cada lutador (as que já existiam continuam: golpe, especial, ult, vitória,
## entrada e fatality). Aqui ficam as VARIAÇÕES:
##   golpe   : gritos curtos a mais, sorteados junto com o grito antigo quando o golpe acerta
##   provoca : falas espontâneas que o lutador solta sozinho no meio da luta
## As vitórias a mais vêm das frases de vitória da ficha (win_quotes).
## tools/make_voices.py lê este arquivo (é JSON) e gera <id>_golpe_2.ogg, <id>_provoca_1.ogg...

const FALAS := {
	"alexandre": {"golpe": ["Garotinho!", "Toma, campeão!"], "provoca": ["O grande aqui sou eu, viu?", "Vem cá, garotinho, vem!"]},
	"barolo": {"golpe": ["Che casino!", "Allora!", "Non importa!"], "provoca": ["Agora vou jogar mais um!", "Não, agora vou jogar todos!"]},
	"carneiro": {"golpe": ["Paz e chifrada!", "Bééé!"], "provoca": ["Respira fundo, irmão.", "Paz, amor e pancada!"]},
	"curumim": {"golpe": ["Oxe!", "Axé!"], "provoca": ["Oxe, tá com medo, é?", "A floresta tá comigo!"]},
	"fujango": {"golpe": ["Miau!", "Arretado!"], "provoca": ["Gato sou eu, visse?", "Vem, cabra, vem!"]},
	"gaston": {"golpe": ["Dale!", "Ándale!"], "provoca": ["¡Dale, dale, arriba muchacho!", "Rato pequeno, mordida grande!"]},
	"fabio": {"golpe": ["Olha a onda, tá de boa na Gamboa!", "Onda!"], "provoca": ["Olha a onda, tá de boa na Gamboa!", "Quando o vento chama, o oceano obedece!", "Vem pegar onda comigo!"]},
	"jacare": {"golpe": ["Nhac!", "Morde!"], "provoca": ["Calma... vem cá.", "Eu espero, eu tenho tempo."]},
	"jaguar": {"golpe": ["Grrr!", "Rei!"], "provoca": ["O rei da selva sou eu!", "Ajoelha, súdito!"]},
	"javali": {"golpe": ["Ronc!", "Sai!"], "provoca": ["Sai da frente!", "Vou passar por cima!"]},
	"jurema": {"golpe": ["Olé!", "Xote!"], "provoca": ["Dança comigo, meu bem!", "Arrasta o pé, gatinho!"]},
	"sanka": {"golpe": ["Espere!"], "provoca": ["Espere! Vai pra onde?\nVai pra onde?", "O que tem pra ver?", "Vem cá pra ver, neném,\no que tem pra ser?"]},
	"lucas": {"golpe": ["Olha a onda!", "Na batida!"], "provoca": ["Canta comigo!", "A maré tá cheia!"]},
	"kelvin": {"golpe": ["Shake!", "Saideira!"], "provoca": ["Mistura, serve e faz a festa!", "Um drinque pra você, por conta da casa!"]},
	"leo": {"golpe": ["Grrr!", "Auuu!"], "provoca": ["A alcateia tá olhando!", "Auuuuuu!"]},
	"macaco": {"golpe": ["Hihi!", "Banana!"], "provoca": ["Zoeira total!", "Pega eu se puder!"]},
	"mamacadela": {"golpe": ["Segura!", "No ritmo!"], "provoca": ["Vem dançar, vem!", "Aumenta o grave aí!"]},
	"mathias": {"golpe": ["Aí, brow!", "Pinta!"], "provoca": ["Melhorar algumas paredes,\nalgumas pinturas, algumas ideias aí!", "Fazer algumas coisas boas aí!", "Vou desenhar a sua alma, brow!", "Fica parado que eu te pinto!"]},
	"milly": {"golpe": ["Dois pra cá!", "Toca!"], "provoca": ["Dois passinhos pra lá, dois pra cá!", "Quem é que tá comigo?"]},
	"nikoloco": {"golpe": ["Fernet!", "Garrafa!"], "provoca": ["Dentro da garrafa até o poder acabar!", "Bem-vindo ao meu barco!"]},
	"onca": {"golpe": ["Grrr!", "Rainha!"], "provoca": ["A rainha chegou!", "Querido, você não aguenta."]},
	"pantera": {"golpe": ["Rá!", "Pisca!"], "provoca": ["Linda e perigosa!", "Se piscar, perdeu."]},
	"puma": {"golpe": ["Rá!", "Caça!"], "provoca": ["A caçada começou!", "Te achei!"]},
	"raposa": {"golpe": ["Rá!", "Truque!"], "provoca": ["Esperta demais pra você!", "Olha o truque!"]},
	"roqueiro": {"golpe": ["Iéé!", "Rock!"], "provoca": ["Rock and roll, bebê!", "Aumenta o som!"]},
	"tatubala": {"golpe": ["Bum!", "Rola!"], "provoca": ["Rolando pra cima de você!", "Mais rápido que bala!"]},
	"evilasio": {"golpe": ["Chama de Evilásio, Evilazinho!", "Aumenta!"], "provoca": ["Chegou o Rei da Resenha!", "Vem pra resenha!"]},
	"touro": {"golpe": ["Muuu!", "Olé!"], "provoca": ["Olé! Vem, toureiro!", "Tô vendo vermelho!"]},
	"ze": {"golpe": ["Toma!", "Martelada!"], "provoca": ["Bora trabalhar!", "Liga a motosserra!"]}
}


static func provoca(id: String) -> Array:
	return FALAS.get(id, {}).get("provoca", [])
