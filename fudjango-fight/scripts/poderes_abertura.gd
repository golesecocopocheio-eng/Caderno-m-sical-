class_name PoderesAbertura
## O que voa na tela quando cada lutador solta o poder na abertura. O nome mostrado é o da
## transformação de cada um (kit.tr.name) e a cor é a do poder dele.
const P := "res://assets/img/poder/%s.png"
const F := "res://assets/img/fx/%s.png"

const DB := {
	"ze": [P % "serra", P % "serra", P % "estrela"],
	"gaston": [F % "pizza"],
	"leo": [P % "lua", P % "garra_azul"],
	"barolo": [P % "macarrao", F % "nhoque", F % "campari"],
	"jaguar": [P % "garra_ouro"],
	"pantera": [P % "coracao"],
	"fabio": [P % "agua", F % "onda"],
	"kelvin": [F % "martini", F % "garrafa_verde", F % "coqueteleira"],
	"nikoloco": [F % "garrafa_fernet"],
	"milly": [F % "vinil", P % "nota"],
	"mamacadela": [P % "hipnose", P % "nota"],
	"evilasio": [P % "som", P % "estrela"],
	"jacare": [P % "pantano", P % "folha"],
	"macaco": [P % "banana"],
	"puma": [P % "garra_fogo"],
	"raposa": [P % "fogo_azul"],
	"carneiro": [P % "paz", P % "folha"],
	"touro": [P % "fogo"],
	"jurema": [P % "moeda", P % "estrela"],
	"roqueiro": [P % "raio", P % "hipnose", P % "nota"],
	"mathias": [P % "tinta_azul", P % "tinta_rosa", P % "tinta_amarela", P % "tinta_verde"],
	"alexandre": [P % "estrela", F % "garrafa_fernet"],
	"sanka": [P % "nota_verde", P % "paz"],
	"lucas": [F % "peixe_1", F % "peixe_2", F % "onda", P % "nota_azul"],
}


static func imagens(id: String) -> Array:
	return DB.get(id, [P % "estrela"])


## arte da forma de poder (Gaston vira rato, Fábio sobe no kite...) ou a própria arte
static func forma(id: String) -> String:
	return String(ClanSuperPowerSystem.kit(id).get("tr", {}).get("arte", id))


static func cor(id: String) -> Color:
	return ClanSuperPowerSystem.kit(id).get("tr", {}).get("col", Color(1, 0.6, 0.2))


static func nome(id: String) -> String:
	return String(ClanSuperPowerSystem.kit(id).get("tr", {}).get("name", "")).to_upper()
