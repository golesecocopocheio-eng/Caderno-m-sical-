class_name Arena
extends Node3D
## Arena "Vila do Sertão": casario colorido, igrejinha com sino, mandacarus,
## bandeirinhas, cata-vento, plateia, poeira e rolo de mato seco. Tudo local.

const GROUND_SHADER := preload("res://shaders/ground.gdshader")
const FLAG_SHADER := preload("res://shaders/flags.gdshader")
const BANDEIRINHAS_SHADER := preload("res://shaders/bandeirinhas.gdshader")

var sun: DirectionalLight3D
var env_ref: Environment
var animated: Array = []     # [node, tipo, dados]
var crowd: Array[Node3D] = []
var tumble: Node3D
var tumble_x := -30.0
var windmill: Node3D
var t := 0.0
var cheer := 0.0


const THEMES := {
	"sertao": {"name": "Vila do Sertão", "sky_top": Color(0.2, 0.45, 0.85), "horizon": Color(0.98, 0.72, 0.45), "fog": Color(0.95, 0.75, 0.55), "fog_d": 0.006, "sun": Color(1.0, 0.9, 0.75), "sun_e": 1.25, "amb": 0.75,
		"sand_a": Color(0.80, 0.58, 0.33), "sand_b": Color(0.66, 0.43, 0.22), "path": Color(0.86, 0.68, 0.45)},
	"praia": {"name": "Praia Tropical", "sky_top": Color(0.1, 0.5, 0.95), "horizon": Color(0.75, 0.92, 1.0), "fog": Color(0.8, 0.92, 1.0), "fog_d": 0.004, "sun": Color(1.0, 0.97, 0.88), "sun_e": 1.35, "amb": 0.85,
		"sand_a": Color(0.86, 0.74, 0.52), "sand_b": Color(0.76, 0.62, 0.42), "path": Color(0.9, 0.8, 0.6)},
	"submarino": {"name": "Reino Submarino", "sky_top": Color(0.0, 0.12, 0.3), "horizon": Color(0.05, 0.45, 0.6), "fog": Color(0.1, 0.45, 0.6), "fog_d": 0.022, "sun": Color(0.7, 0.97, 1.0), "sun_e": 1.15, "amb": 1.3,
		"sand_a": Color(0.75, 0.7, 0.55), "sand_b": Color(0.5, 0.55, 0.45), "path": Color(0.8, 0.76, 0.62)},
	"nuvens": {"name": "Ilha das Nuvens", "sky_top": Color(0.35, 0.55, 0.98), "horizon": Color(1.0, 0.85, 0.95), "fog": Color(1.0, 0.92, 0.98), "fog_d": 0.01, "sun": Color(1.0, 0.95, 0.9), "sun_e": 1.2, "amb": 1.0,
		"sand_a": Color(0.82, 0.84, 0.92), "sand_b": Color(0.68, 0.72, 0.86), "path": Color(0.88, 0.9, 0.97)},
	"torre": {"name": "Torre da Raposa", "sky_top": Color(0.08, 0.06, 0.18), "horizon": Color(0.45, 0.22, 0.4), "fog": Color(0.3, 0.2, 0.35), "fog_d": 0.02, "sun": Color(0.75, 0.7, 1.0), "sun_e": 0.9, "amb": 0.65,
		"sand_a": Color(0.45, 0.4, 0.42), "sand_b": Color(0.3, 0.27, 0.3), "path": Color(0.55, 0.5, 0.5)},
	"selva": {"name": "Selva Encantada", "sky_top": Color(0.25, 0.55, 0.6), "horizon": Color(0.7, 0.9, 0.65), "fog": Color(0.45, 0.65, 0.45), "fog_d": 0.03, "sun": Color(1.0, 0.95, 0.75), "sun_e": 1.1, "amb": 0.9,
		"sand_a": Color(0.36, 0.52, 0.22), "sand_b": Color(0.26, 0.4, 0.16), "path": Color(0.5, 0.4, 0.25)},
	"noite": {"name": "Arraial de São João", "sky_top": Color(0.03, 0.04, 0.15), "horizon": Color(0.35, 0.18, 0.3), "fog": Color(0.2, 0.12, 0.2), "fog_d": 0.012, "sun": Color(0.6, 0.65, 1.0), "sun_e": 0.6, "amb": 0.7,
		"sand_a": Color(0.6, 0.42, 0.26), "sand_b": Color(0.45, 0.3, 0.18), "path": Color(0.7, 0.52, 0.34)},
	"deserto": {"name": "Deserto dos Mandacarus", "sky_top": Color(0.55, 0.3, 0.45), "horizon": Color(1.0, 0.55, 0.25), "fog": Color(1.0, 0.6, 0.35), "fog_d": 0.008, "sun": Color(1.0, 0.75, 0.5), "sun_e": 1.3, "amb": 0.8,
		"sand_a": Color(0.9, 0.55, 0.3), "sand_b": Color(0.75, 0.42, 0.22), "path": Color(0.95, 0.65, 0.4)},
	"palco": {"name": "Palco do Rock", "sky_top": Color(0.02, 0.02, 0.05), "horizon": Color(0.2, 0.05, 0.2), "fog": Color(0.12, 0.05, 0.15), "fog_d": 0.015, "sun": Color(0.8, 0.6, 1.0), "sun_e": 0.7, "amb": 0.6,
		"sand_a": Color(0.18, 0.16, 0.2), "sand_b": Color(0.12, 0.1, 0.14), "path": Color(0.25, 0.22, 0.28)},
	"china": {"name": "China Antiga", "painted": true, "sky_top": Color(0.23, 0.17, 0.42), "horizon": Color(1.0, 0.7, 0.42), "fog": Color(0.9, 0.65, 0.5), "fog_d": 0.0, "sun": Color(1.0, 0.85, 0.7), "sun_e": 1.15, "amb": 0.8,
		"sand_a": Color(0.64, 0.5, 0.36), "sand_b": Color(0.52, 0.4, 0.28), "path": Color(0.72, 0.6, 0.46)},
	"japao": {"name": "Japão Feudal", "painted": true, "sky_top": Color(0.18, 0.25, 0.48), "horizon": Color(1.0, 0.8, 0.63), "fog": Color(0.9, 0.7, 0.65), "fog_d": 0.0, "sun": Color(1.0, 0.85, 0.8), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.56, 0.45, 0.32), "sand_b": Color(0.45, 0.36, 0.25), "path": Color(0.66, 0.56, 0.42)},
	"brasil": {"name": "Brasil Colonial", "painted": true, "sky_top": Color(0.16, 0.47, 0.82), "horizon": Color(0.85, 0.94, 1.0), "fog": Color(0.85, 0.92, 1.0), "fog_d": 0.0, "sun": Color(1.0, 0.97, 0.88), "sun_e": 1.3, "amb": 0.9,
		"sand_a": Color(0.72, 0.6, 0.45), "sand_b": Color(0.6, 0.48, 0.35), "path": Color(0.78, 0.68, 0.52)},
	"eua": {"name": "Velho Oeste (EUA)", "painted": true, "sky_top": Color(0.23, 0.23, 0.54), "horizon": Color(1.0, 0.75, 0.38), "fog": Color(1.0, 0.7, 0.45), "fog_d": 0.0, "sun": Color(1.0, 0.82, 0.6), "sun_e": 1.25, "amb": 0.8,
		"sand_a": Color(0.82, 0.58, 0.34), "sand_b": Color(0.7, 0.46, 0.26), "path": Color(0.88, 0.68, 0.44)},
	"canada": {"name": "Canadá Selvagem", "painted": true, "sky_top": Color(0.05, 0.1, 0.23), "horizon": Color(0.66, 0.78, 0.91), "fog": Color(0.7, 0.8, 0.92), "fog_d": 0.0, "sun": Color(0.8, 0.88, 1.0), "sun_e": 1.0, "amb": 1.0,
		"sand_a": Color(0.88, 0.92, 0.96), "sand_b": Color(0.76, 0.82, 0.9), "path": Color(0.82, 0.86, 0.92)},
	"alemanha": {"name": "Alemanha Medieval", "painted": true, "sky_top": Color(0.23, 0.35, 0.6), "horizon": Color(0.94, 0.88, 0.75), "fog": Color(0.85, 0.85, 0.85), "fog_d": 0.0, "sun": Color(1.0, 0.95, 0.85), "sun_e": 1.2, "amb": 0.85,
		"sand_a": Color(0.6, 0.54, 0.44), "sand_b": Color(0.48, 0.43, 0.35), "path": Color(0.68, 0.62, 0.5)},
	# 21 países paradisíacos (tools/paint_paraisos.py)
	"maldivas": {"name": "Maldivas", "painted": true, "music": "maldivas", "sky_top": Color(0.10, 0.48, 0.85), "horizon": Color(0.88, 0.97, 1.00), "fog": Color(0.88, 0.97, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.70, 0.66, 0.55), "sand_b": Color(0.59, 0.56, 0.47), "path": Color(0.73, 0.70, 0.58)},
	"grecia": {"name": "Grécia (Santorini)", "painted": true, "music": "grecia", "sky_top": Color(0.10, 0.35, 0.69), "horizon": Color(0.97, 0.94, 0.88), "fog": Color(0.97, 0.94, 0.88), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.67, 0.66, 0.62), "sand_b": Color(0.57, 0.55, 0.53), "path": Color(0.71, 0.69, 0.65)},
	"tailandia": {"name": "Tailândia", "painted": true, "music": "tailandia", "sky_top": Color(0.16, 0.44, 0.78), "horizon": Color(1.00, 0.91, 0.78), "fog": Color(1.00, 0.91, 0.78), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.67, 0.63, 0.51), "sand_b": Color(0.57, 0.53, 0.44), "path": Color(0.71, 0.66, 0.53)},
	"bali": {"name": "Bali (Indonésia)", "painted": true, "music": "bali", "sky_top": Color(0.16, 0.41, 0.69), "horizon": Color(0.97, 0.88, 0.75), "fog": Color(0.97, 0.88, 0.75), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.44, 0.55, 0.28), "sand_b": Color(0.38, 0.47, 0.24), "path": Color(0.47, 0.58, 0.30)},
	"mexico": {"name": "México (Tulum)", "painted": true, "music": "mexico", "sky_top": Color(0.10, 0.47, 0.85), "horizon": Color(0.91, 0.98, 1.00), "fog": Color(0.91, 0.98, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.70, 0.68, 0.61), "sand_b": Color(0.60, 0.58, 0.52), "path": Color(0.74, 0.71, 0.64)},
	"taiti": {"name": "Taiti (Polinésia)", "painted": true, "music": "taiti", "sky_top": Color(0.91, 0.47, 0.29), "horizon": Color(1.00, 0.91, 0.75), "fog": Color(1.00, 0.91, 0.75), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.70, 0.64, 0.51), "sand_b": Color(0.59, 0.54, 0.44), "path": Color(0.73, 0.67, 0.53)},
	"fiji": {"name": "Fiji", "painted": true, "music": "fiji", "sky_top": Color(0.10, 0.50, 0.88), "horizon": Color(0.91, 0.99, 1.00), "fog": Color(0.91, 0.99, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.71, 0.69, 0.59), "sand_b": Color(0.61, 0.58, 0.50), "path": Color(0.75, 0.72, 0.62)},
	"seychelles": {"name": "Seychelles", "painted": true, "music": "seychelles", "sky_top": Color(0.10, 0.48, 0.85), "horizon": Color(0.92, 0.99, 1.00), "fog": Color(0.92, 0.99, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.72, 0.70, 0.63), "sand_b": Color(0.61, 0.59, 0.53), "path": Color(0.75, 0.73, 0.66)},
	"jamaica": {"name": "Jamaica", "painted": true, "music": "jamaica", "sky_top": Color(0.10, 0.47, 0.85), "horizon": Color(0.91, 0.97, 1.00), "fog": Color(0.91, 0.97, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.69, 0.65, 0.55), "sand_b": Color(0.58, 0.55, 0.47), "path": Color(0.73, 0.68, 0.58)},
	"cuba": {"name": "Cuba (Havana)", "painted": true, "music": "cuba", "sky_top": Color(0.10, 0.44, 0.82), "horizon": Color(0.94, 0.97, 1.00), "fog": Color(0.94, 0.97, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.63, 0.59, 0.53), "sand_b": Color(0.53, 0.50, 0.45), "path": Color(0.66, 0.62, 0.56)},
	"egito": {"name": "Egito", "painted": true, "music": "egito", "sky_top": Color(0.16, 0.41, 0.75), "horizon": Color(1.00, 0.91, 0.75), "fog": Color(1.00, 0.91, 0.75), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.65, 0.55, 0.40), "sand_b": Color(0.55, 0.47, 0.34), "path": Color(0.68, 0.58, 0.42)},
	"marrocos": {"name": "Marrocos", "painted": true, "music": "marrocos", "sky_top": Color(0.23, 0.38, 0.69), "horizon": Color(1.00, 0.85, 0.66), "fog": Color(1.00, 0.85, 0.66), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.65, 0.47, 0.28), "sand_b": Color(0.55, 0.39, 0.24), "path": Color(0.68, 0.49, 0.30)},
	"india": {"name": "Índia", "painted": true, "music": "india", "sky_top": Color(0.91, 0.54, 0.35), "horizon": Color(1.00, 0.88, 0.75), "fog": Color(1.00, 0.88, 0.75), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.63, 0.55, 0.47), "sand_b": Color(0.53, 0.47, 0.39), "path": Color(0.66, 0.58, 0.49)},
	"peru": {"name": "Peru (Machu Picchu)", "painted": true, "music": "peru", "sky_top": Color(0.16, 0.38, 0.69), "horizon": Color(0.91, 0.94, 0.97), "fog": Color(0.91, 0.94, 0.97), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.36, 0.47, 0.28), "sand_b": Color(0.30, 0.39, 0.24), "path": Color(0.37, 0.49, 0.30)},
	"australia": {"name": "Austrália", "painted": true, "music": "australia", "sky_top": Color(0.10, 0.41, 0.78), "horizon": Color(1.00, 0.88, 0.69), "fog": Color(1.00, 0.88, 0.69), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.61, 0.39, 0.21), "sand_b": Color(0.51, 0.33, 0.18), "path": Color(0.64, 0.41, 0.22)},
	"africa_sul": {"name": "África do Sul", "painted": true, "music": "africa_sul", "sky_top": Color(0.10, 0.41, 0.75), "horizon": Color(0.91, 0.96, 1.00), "fog": Color(0.91, 0.96, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.65, 0.61, 0.51), "sand_b": Color(0.55, 0.51, 0.44), "path": Color(0.68, 0.64, 0.53)},
	"italia": {"name": "Itália (Amalfi)", "painted": true, "music": "italia", "sky_top": Color(0.16, 0.42, 0.78), "horizon": Color(1.00, 0.94, 0.85), "fog": Color(1.00, 0.94, 0.85), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.63, 0.58, 0.49), "sand_b": Color(0.53, 0.50, 0.41), "path": Color(0.66, 0.61, 0.51)},
	"portugal": {"name": "Portugal (Algarve)", "painted": true, "music": "portugal", "sky_top": Color(0.16, 0.42, 0.78), "horizon": Color(0.94, 0.97, 1.00), "fog": Color(0.94, 0.97, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.67, 0.63, 0.51), "sand_b": Color(0.57, 0.53, 0.44), "path": Color(0.71, 0.66, 0.53)},
	"filipinas": {"name": "Filipinas", "painted": true, "music": "filipinas", "sky_top": Color(0.10, 0.47, 0.85), "horizon": Color(0.92, 0.99, 1.00), "fog": Color(0.92, 0.99, 1.00), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.70, 0.67, 0.58), "sand_b": Color(0.60, 0.57, 0.50), "path": Color(0.74, 0.70, 0.61)},
	"vietna": {"name": "Vietnã (Ha Long)", "painted": true, "music": "vietna", "sky_top": Color(0.42, 0.54, 0.72), "horizon": Color(0.94, 0.91, 0.85), "fog": Color(0.94, 0.91, 0.85), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.63, 0.61, 0.53), "sand_b": Color(0.53, 0.51, 0.45), "path": Color(0.66, 0.64, 0.56)},
	"costa_rica": {"name": "Costa Rica", "painted": true, "music": "costa_rica", "sky_top": Color(0.16, 0.44, 0.75), "horizon": Color(0.91, 0.97, 0.94), "fog": Color(0.91, 0.97, 0.94), "fog_d": 0.0, "sun": Color(1.0, 0.96, 0.88), "sun_e": 1.1, "amb": 0.8,
		"sand_a": Color(0.31, 0.44, 0.21), "sand_b": Color(0.26, 0.38, 0.18), "path": Color(0.33, 0.47, 0.22)},
	# >>> mundos realistas (gerado por tools/realista/gerar_temas.py; não editar à mão)
	"ruinas": {"name": "Ruínas de Pedra Musgosa", "realista": true, "bloco": "selva", "music": "costa_rica", "climas": ["humid_mist"], 
		"chao_fx": "water_ripple", "bichos": "passaros", "sky_top": Color(0.472, 0.602, 0.737), "horizon": Color(0.172, 0.202, 0.206), 
		"fog": Color(0.215, 0.253, 0.257), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.182, 0.222, 0.199), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.627, -0.574, -0.527), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"cachoeira": {"name": "Cachoeira do Véu Negro", "realista": true, "bloco": "selva", "music": "bali", "climas": ["mist_spray"], 
		"chao_fx": "water_ripple", "bichos": "passaros", "sky_top": Color(0.498, 0.621, 0.748), "horizon": Color(0.136, 0.167, 0.152), 
		"fog": Color(0.171, 0.209, 0.190), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.146, 0.183, 0.167), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.860, -0.400, -0.320), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "queda": [0.0, 1.8, 16.6, 3.6], "queda_x": 0.0, 
		"queda_z": -46.0},
	"ponte_cipo": {"name": "Ponte de Cipó do Abismo", "realista": true, "bloco": "selva", "music": "peru", "climas": ["humid_mist"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.517, 0.637, 0.766), "horizon": Color(0.133, 0.153, 0.142), "fog": Color(0.167, 0.191, 0.178), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.254, 0.277, 0.263), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.550, -0.560, -0.620), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"pantano": {"name": "Pântano dos Jacarés", "realista": true, "bloco": "selva", "music": "tailandia", "climas": ["humid_mist"], 
		"chao_fx": "water_ripple", "bichos": "passaros", "sky_top": Color(0.483, 0.601, 0.725), "horizon": Color(0.107, 0.119, 0.095), 
		"fog": Color(0.133, 0.149, 0.119), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.169, 0.209, 0.143), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.700, -0.550, -0.450), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"raizes": {"name": "Raízes da Árvore Gigante", "realista": true, "bloco": "selva", "music": "india", "climas": ["humid_mist"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.507, 0.614, 0.725), "horizon": Color(0.210, 0.233, 0.211), "fog": Color(0.262, 0.291, 0.264), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.196, 0.221, 0.172), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.500, -0.670, -0.550), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"templo_mata": {"name": "Templo Engolido pela Mata", "realista": true, "bloco": "selva", "music": "vietna", "climas": ["humid_mist"], 
		"chao_fx": "water_ripple", "bichos": "passaros", "sky_top": Color(0.524, 0.642, 0.767), "horizon": Color(0.214, 0.239, 0.223), 
		"fog": Color(0.268, 0.298, 0.279), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.252, 0.291, 0.258), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.620, -0.600, -0.500), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"praia_negra": {"name": "Praia das Pedras Negras", "realista": true, "bloco": "litoral", "music": "seychelles", "climas": ["maresia"], 
		"chao_fx": "poeira", "bichos": "gaivotas", "sky_top": Color(0.493, 0.614, 0.743), "horizon": Color(0.322, 0.340, 0.360), 
		"fog": Color(0.402, 0.425, 0.449), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.230, 0.252, 0.273), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.520, -0.600), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"pier_por_do_sol": {"name": "Píer dos Pescadores ao Pôr do Sol", "realista": true, "bloco": "litoral", "music": "filipinas", "climas": ["maresia"], 
		"chao_fx": "poeira", "bichos": "gaivotas", "sky_top": Color(0.783, 0.823, 0.868), "horizon": Color(0.575, 0.542, 0.515), 
		"fog": Color(0.719, 0.678, 0.644), "fog_d": 0.0, "sun": Color(1.000, 0.680, 0.420), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.781, 0.789, 0.798), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.550, -0.270, 0.790), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "por_do_sol": true},
	"farol_ventania": {"name": "Farol na Ventania", "realista": true, "bloco": "litoral", "music": "portugal", "climas": ["maresia", "vento"], 
		"chao_fx": "poeira", "bichos": "gaivotas", "sky_top": Color(0.337, 0.471, 0.614), "horizon": Color(0.306, 0.329, 0.349), 
		"fog": Color(0.383, 0.412, 0.436), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.493, 0.536, 0.574), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.500, 0.420, 0.500), "tile": 6.0, "sol": Vector3(0.500, -0.570, -0.650), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"recife_mare": {"name": "Recife na Maré Baixa", "realista": true, "bloco": "litoral", "music": "fiji", "climas": [], "chao_fx": "water_ripple", 
		"bichos": "gaivotas", "sky_top": Color(0.551, 0.662, 0.784), "horizon": Color(0.629, 0.641, 0.647), "fog": Color(0.786, 0.801, 0.808), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.519, 0.561, 0.581), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.550, -0.700, -0.450), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"caverna_mar": {"name": "Caverna do Mar", "realista": true, "bloco": "litoral", "music": "maldivas", "climas": ["maresia", "gotas"], 
		"chao_fx": "water_ripple", "bichos": "morcegos", "sky_top": Color(0.141, 0.175, 0.207), "horizon": Color(0.366, 0.378, 0.386), 
		"fog": Color(0.457, 0.472, 0.482), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.296, 0.324, 0.346), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.350, -0.400, 0.850), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"palafitas": {"name": "Vila de Palafitas", "realista": true, "bloco": "litoral", "music": "taiti", "climas": ["humid_mist"], 
		"chao_fx": "water_ripple", "bichos": "gaivotas", "sky_top": Color(0.526, 0.645, 0.770), "horizon": Color(0.332, 0.368, 0.371), 
		"fog": Color(0.415, 0.460, 0.464), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.497, 0.521, 0.531), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.620, -0.600, -0.500), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"trilha_neblina": {"name": "Trilha da Neblina", "realista": true, "bloco": "montanha", "music": "japao", "climas": ["humid_mist"], 
		"chao_fx": "poeira", "bichos": "passaros", "sky_top": Color(0.493, 0.604, 0.725), "horizon": Color(0.118, 0.136, 0.136), 
		"fog": Color(0.147, 0.169, 0.170), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.233, 0.245, 0.226), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.500, 0.440, 0.480), "tile": 6.0, "sol": Vector3(0.550, -0.580, -0.600), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"mosteiro_nuvens": {"name": "Mosteiro nas Nuvens", "realista": true, "bloco": "montanha", "music": "china", "climas": ["vento"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.557, 0.670, 0.793), "horizon": Color(0.357, 0.397, 0.443), "fog": Color(0.446, 0.496, 0.553), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.381, 0.439, 0.505), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.580, -0.550), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"lago_congelado": {"name": "Lago Congelado", "realista": true, "bloco": "montanha", "music": "canada", "climas": ["neve"], "chao_fx": "neve", 
		"bichos": "", "sky_top": Color(0.512, 0.634, 0.764), "horizon": Color(0.241, 0.291, 0.333), "fog": Color(0.302, 0.363, 0.416), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.413, 0.485, 0.562), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.500, -0.600), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "wet": 0.0},
	"geleira_azul": {"name": "Geleira Azul", "realista": true, "bloco": "montanha", "music": "alemanha", "climas": ["neve", "vento"], "chao_fx": "neve", 
		"bichos": "", "sky_top": Color(0.525, 0.644, 0.770), "horizon": Color(0.328, 0.434, 0.522), "fog": Color(0.410, 0.543, 0.653), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.620, 0.693, 0.766), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.650, -0.570, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "wet": 0.0},
	"ponte_pedra": {"name": "Ponte de Pedra do Vale", "realista": true, "bloco": "montanha", "music": "italia", "climas": [], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.536, 0.652, 0.776), "horizon": Color(0.286, 0.256, 0.232), "fog": Color(0.357, 0.320, 0.289), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.325, 0.358, 0.350), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.480, 0.420, 0.480), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"mina": {"name": "Mina Abandonada", "realista": true, "bloco": "montanha", "music": "grecia", "climas": ["poeira"], "chao_fx": "poeira", 
		"bichos": "morcegos", "sky_top": Color(0.517, 0.627, 0.747), "horizon": Color(0.275, 0.248, 0.226), "fog": Color(0.344, 0.310, 0.282), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.331, 0.326, 0.324), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.580, -0.550), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"canion": {"name": "Cânion Vermelho", "realista": true, "bloco": "deserto", "music": "eua", "climas": ["poeira"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.493, 0.520, 0.575), "horizon": Color(0.346, 0.227, 0.166), "fog": Color(0.433, 0.284, 0.207), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.430, 0.284, 0.208), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.650, -0.650, -0.400), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"dunas_entardecer": {"name": "Dunas ao Entardecer", "realista": true, "bloco": "deserto", "music": "egito", "climas": ["poeira", "vento"], 
		"chao_fx": "poeira", "bichos": "", "sky_top": Color(0.768, 0.814, 0.865), "horizon": Color(0.397, 0.360, 0.325), "fog": Color(0.497, 0.449, 0.406), 
		"fog_d": 0.0, "sun": Color(1.000, 0.680, 0.420), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.432, 0.407, 0.377), "rim": Color(0.720, 0.880, 0.950), 
		"rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.250, 0.750), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "por_do_sol": true},
	"oasis": {"name": "Oásis das Palmeiras", "realista": true, "bloco": "deserto", "music": "africa_sul", "climas": [], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.559, 0.667, 0.785), "horizon": Color(0.516, 0.494, 0.458), "fog": Color(0.645, 0.617, 0.572), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.590, 0.557, 0.505), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"cidade_barro": {"name": "Cidade de Barro", "realista": true, "bloco": "deserto", "music": "marrocos", "climas": ["poeira"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.537, 0.646, 0.763), "horizon": Color(0.418, 0.348, 0.286), "fog": Color(0.522, 0.435, 0.358), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.497, 0.418, 0.352), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"salinas": {"name": "Salinas Brancas", "realista": true, "bloco": "deserto", "music": "australia", "climas": [], "chao_fx": "poeira", "bichos": "", 
		"sky_top": Color(0.516, 0.640, 0.772), "horizon": Color(0.394, 0.419, 0.460), "fog": Color(0.493, 0.524, 0.575), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.656, 0.702, 0.757), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "wet": 0.4},
	"navio_areia": {"name": "Navio Encalhado na Areia", "realista": true, "bloco": "deserto", "music": "mexico", "climas": ["poeira", "vento"], 
		"chao_fx": "poeira", "bichos": "passaros", "sky_top": Color(0.543, 0.648, 0.762), "horizon": Color(0.492, 0.448, 0.413), 
		"fog": Color(0.615, 0.560, 0.516), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.601, 0.548, 0.497), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"feira": {"name": "Feira do Mercado", "realista": true, "bloco": "cidade", "music": "cuba", "climas": [], "chao_fx": "poeira", "bichos": "passaros", 
		"sky_top": Color(0.536, 0.652, 0.776), "horizon": Color(0.462, 0.475, 0.480), "fog": Color(0.578, 0.594, 0.600), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.328, 0.338, 0.360), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"beco_neon": {"name": "Beco da Chuva Neon", "realista": true, "bloco": "cidade", "music": "jamaica", "climas": ["chuva", "noite"], 
		"chao_fx": "water_ripple", "bichos": "", "sky_top": Color(0.002, 0.049, 0.123), "horizon": Color(0.097, 0.118, 0.156), 
		"fog": Color(0.122, 0.148, 0.195), "fog_d": 0.0, "sun": Color(0.550, 0.650, 1.000), "sun_e": 0.35, "amb": 0.35, "haze": Color(0.060, 0.077, 0.118), 
		"rim": Color(1.000, 0.300, 0.700), "rim_e": 0.90, "chao_tint": Color(0.900, 0.900, 0.900), "tile": 6.0, "sol": Vector3(0.300, -0.740, -0.600), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "noite": true},
	"arena_terra": {"name": "Arena de Terra Batida", "realista": true, "bloco": "cidade", "music": "brasil", "climas": ["poeira"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.555, 0.660, 0.774), "horizon": Color(0.338, 0.342, 0.330), "fog": Color(0.423, 0.427, 0.412), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.477, 0.427, 0.383), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "plateia": true},
	"estacao_trem": {"name": "Estação de Trem Velha", "realista": true, "bloco": "cidade", "music": "italia", "climas": ["fumaca"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.526, 0.635, 0.752), "horizon": Color(0.379, 0.340, 0.321), "fog": Color(0.474, 0.426, 0.401), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.307, 0.334, 0.345), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"telhados_luar": {"name": "Telhados ao Luar", "realista": true, "bloco": "cidade", "music": "grecia", "climas": ["noite"], "chao_fx": "poeira", 
		"bichos": "morcegos", "sky_top": Color(0.023, 0.107, 0.222), "horizon": Color(0.200, 0.151, 0.146), "fog": Color(0.250, 0.188, 0.183), "fog_d": 0.0, 
		"sun": Color(0.550, 0.650, 1.000), "sun_e": 0.35, "amb": 0.35, "haze": Color(0.321, 0.259, 0.244), "rim": Color(0.600, 0.700, 1.000), "rim_e": 0.90, 
		"chao_tint": Color(0.360, 0.300, 0.240), "tile": 6.0, "sol": Vector3(0.400, -0.700, 0.600), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27), "noite": true},
	"porto_carga": {"name": "Porto de Carga", "realista": true, "bloco": "cidade", "music": "portugal", "climas": ["maresia"], "chao_fx": "water_ripple", 
		"bichos": "gaivotas", "sky_top": Color(0.550, 0.642, 0.728), "horizon": Color(0.386, 0.415, 0.374), "fog": Color(0.482, 0.519, 0.467), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.403, 0.389, 0.370), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"vulcao": {"name": "Vulcão Desperto", "realista": true, "bloco": "final", "music": "fight", "climas": ["brasas", "fumaca"], "chao_fx": "brasa", 
		"bichos": "", "sky_top": Color(0.406, 0.357, 0.362), "horizon": Color(0.178, 0.103, 0.063), "fog": Color(0.222, 0.129, 0.079), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.316, 0.207, 0.133), "rim": Color(1.000, 0.450, 0.150), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.550, -0.630, -0.550), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"floresta_queimada": {"name": "Floresta Queimada", "realista": true, "bloco": "final", "music": "capoeira", "climas": ["brasas", "fumaca"], 
		"chao_fx": "poeira", "bichos": "morcegos", "sky_top": Color(0.368, 0.407, 0.478), "horizon": Color(0.234, 0.184, 0.159), 
		"fog": Color(0.292, 0.230, 0.199), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.202, 0.156, 0.131), 
		"rim": Color(1.000, 0.500, 0.200), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"fortaleza": {"name": "Fortaleza em Ruínas", "realista": true, "bloco": "final", "music": "alemanha", "climas": ["vento"], "chao_fx": "poeira", 
		"bichos": "passaros", "sky_top": Color(0.366, 0.498, 0.639), "horizon": Color(0.278, 0.290, 0.301), "fog": Color(0.348, 0.363, 0.376), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.273, 0.284, 0.297), "rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"campo_lava": {"name": "Campo de Lava", "realista": true, "bloco": "final", "music": "fight", "climas": ["brasas"], "chao_fx": "brasa", "bichos": "", 
		"sky_top": Color(0.152, 0.140, 0.167), "horizon": Color(0.208, 0.079, 0.009), "fog": Color(0.260, 0.099, 0.011), "fog_d": 0.0, 
		"sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.145, 0.091, 0.062), "rim": Color(1.000, 0.400, 0.100), "rim_e": 0.60, 
		"chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.600, -0.620, -0.500), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"ponte_abismo": {"name": "Ponte sobre o Abismo", "realista": true, "bloco": "final", "music": "china", "climas": ["vento", "humid_mist"], 
		"chao_fx": "poeira", "bichos": "morcegos", "sky_top": Color(0.229, 0.355, 0.517), "horizon": Color(0.153, 0.158, 0.181), 
		"fog": Color(0.192, 0.197, 0.226), "fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.178, 0.185, 0.214), 
		"rim": Color(0.720, 0.880, 0.950), "rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.500, -0.620, -0.600), 
		"sand_a": Color(0.3, 0.3, 0.27), "sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	"cume_tempestade": {"name": "Cume da Tempestade Final", "realista": true, "bloco": "final", "music": "fight", "climas": ["tempestade"], 
		"chao_fx": "brasa", "bichos": "", "sky_top": Color(0.027, 0.039, 0.068), "horizon": Color(0.084, 0.088, 0.102), "fog": Color(0.105, 0.110, 0.127), 
		"fog_d": 0.0, "sun": Color(1.000, 0.900, 0.780), "sun_e": 1.20, "amb": 0.72, "haze": Color(0.112, 0.091, 0.092), "rim": Color(0.600, 0.700, 1.000), 
		"rim_e": 0.60, "chao_tint": Color(0.600, 0.600, 0.600), "tile": 6.0, "sol": Vector3(0.400, -0.700, -0.600), "sand_a": Color(0.3, 0.3, 0.27), 
		"sand_b": Color(0.22, 0.22, 0.2), "path": Color(0.3, 0.3, 0.27)},
	# <<< mundos realistas
}
## lutas pelo mundo: 27 países em cenários pintados (6 antigos + 21 paradisíacos)
## 36 mundos realistas no lugar dos 27 países (pedido do Sanka, 2026-12-26). Os países seguem no THEMES, guardados.
const MUNDOS_REAIS := ["ruinas", "cachoeira", "ponte_cipo", "pantano", "raizes", "templo_mata", "praia_negra", "pier_por_do_sol", "farol_ventania", "recife_mare", "caverna_mar", "palafitas", "trilha_neblina", "mosteiro_nuvens", "lago_congelado", "geleira_azul", "ponte_pedra", "mina", "canion", "dunas_entardecer", "oasis", "cidade_barro", "salinas", "navio_areia", "feira", "beco_neon", "arena_terra", "estacao_trem", "telhados_luar", "porto_carga", "vulcao", "floresta_queimada", "fortaleza", "campo_lava", "ponte_abismo", "cume_tempestade"]
const PAISES := ["china", "japao", "brasil", "eua", "canada", "alemanha", "maldivas", "grecia", "tailandia", "bali", "mexico", "taiti", "fiji", "seychelles", "jamaica", "cuba", "egito", "marrocos", "india", "peru", "australia", "africa_sul", "italia", "portugal", "filipinas", "vietna", "costa_rica"]
const WORLD := MUNDOS_REAIS
const ALL := ["ruinas", "cachoeira", "ponte_cipo", "pantano", "raizes", "templo_mata", "praia_negra", "pier_por_do_sol", "farol_ventania", "recife_mare", "caverna_mar", "palafitas", "trilha_neblina", "mosteiro_nuvens", "lago_congelado", "geleira_azul", "ponte_pedra", "mina", "canion", "dunas_entardecer", "oasis", "cidade_barro", "salinas", "navio_areia", "feira", "beco_neon", "arena_terra", "estacao_trem", "telhados_luar", "porto_carga", "vulcao", "floresta_queimada", "fortaleza", "campo_lava", "ponte_abismo", "cume_tempestade", "sertao", "praia", "selva", "submarino", "noite", "nuvens", "deserto", "palco", "torre"]

var theme := "sertao"
var bubbles: Array[Node3D] = []
var fish: Array[Node3D] = []
var floaters: Array[Node3D] = []
var lightning_t := 3.0
var flash_light: OmniLight3D


var weather := ""
var rim_light: DirectionalLight3D
var chao_real: ShaderMaterial
var passo := [{"t": 0.0, "y": 0.0, "lado": 1.0}, {"t": 0.0, "y": 0.0, "lado": 1.0}]
var respingos: Array[CPUParticles3D] = []
var passaros: Array = []
## 5.10.70: som dos pássaros (pedido do Sanka, 26/12). Piam enquanto o bando está no céu; golpe forte assusta e eles piam na hora.
## Sons em assets/audio/passaro_*.wav e gaivota_*.wav (tools/make_passaros.py). Morcegos não piam.
const SONS_BICHOS := {"passaros": ["passaro_a", "passaro_b", "passaro_c"], "gaivotas": ["gaivota_a", "gaivota_b"]}
const PIADO_VOL := {"passaros": 0.32, "gaivotas": 0.26}
var passaros_som := ""
var piado_t := 2.0
var piados := 0
var piado_rng := RandomNumberGenerator.new()   # sorteio próprio: o piado não mexe no sorteio da luta
var chao_fx := ""
var queda_mat: ShaderMaterial
var n_marca := 0


func build(shadows := true, th := "sertao", wx := "auto") -> void:
	theme = th if THEMES.has(th) else "sertao"
	# clima: varia a cada luta (chuva em alguns cenários)
	weather = wx
	if wx == "auto" and THEMES[theme].get("realista", false):
		weather = ""
	elif wx == "auto":
		weather = "rain" if theme == "torre" or (theme in ["selva", "praia", "sertao"] and randf() < 0.3) else ""
	_environment(shadows)
	if THEMES[theme].get("realista", false):
		_mundo_real()
		return
	_ground()
	if weather == "rain":
		_rain()
	if THEMES[theme].get("painted", false):
		_painted()
		_bichos()
		if FIGURANTES.has(theme):
			_figurantes()
		return
	match theme:
		"sertao":
			_mountains(); _houses(); _church(); _cacti(); _flags(); _windmill(); _crowd(); _props(); _dust(); _tumbleweed()
		"praia":
			_beach()
			_crowd()
		"submarino":
			_underwater()
		"nuvens":
			_clouds_world()
		"torre":
			_tower_world()
		"selva":
			_jungle()
		"noite":
			_mountains(); _houses(); _church(); _flags(); _crowd(); _saojoao()
		"deserto":
			_desert()
		"palco":
			_stage(); _crowd()


func mat(c: Color, rough := 0.85, emit := 0.0) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c
	mt.roughness = rough
	if emit > 0:
		mt.emission_enabled = true
		mt.emission = c
		mt.emission_energy_multiplier = emit
	return mt


func add(mesh: Mesh, mt: Material, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mt
	mi.position = pos; mi.rotation_degrees = rot; mi.scale = scl
	(parent if parent else self).add_child(mi)
	return mi


func _environment(shadows: bool) -> void:
	var env := Environment.new()
	env_ref = env
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	var T: Dictionary = THEMES[theme]
	sm.sky_top_color = T.sky_top
	sm.sky_horizon_color = T.horizon
	sm.ground_horizon_color = T.horizon.darkened(0.15)
	sm.ground_bottom_color = T.fog.darkened(0.4)
	sm.sun_angle_max = 8.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = T.amb * 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.95
	# visual moderno: brilho (bloom), contraste e cor
	var q: String = Game.settings.get("graphics", "normal")
	env.glow_enabled = q != "leve"
	env.glow_intensity = 0.55
	env.glow_strength = 0.9
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 0.95
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.1
	env.adjustment_saturation = 1.12
	if T.get("realista", false):
		env.adjustment_contrast = 1.04
		env.adjustment_saturation = 1.0
	env.fog_enabled = true
	env.fog_light_color = T.fog
	env.fog_density = T.fog_d
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.light_color = T.sun
	sun.light_energy = T.sun_e * 0.8
	sun.rotation_degrees = Vector3(-38, -35, 0)
	sun.shadow_enabled = shadows
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 30.0
	sun.shadow_bias = 0.05
	sun.shadow_blur = 1.5
	add_child(sun)
	# luz de recorte (contra-luz) que destaca os lutadores do fundo
	var rim := DirectionalLight3D.new()
	rim_light = rim
	rim.light_color = Color(0.75, 0.85, 1.0) if theme != "torre" else Color(0.9, 0.6, 1.0)
	rim.light_energy = 0.55
	if T.get("realista", false):
		rim.light_color = T.rim; rim.light_energy = T.rim_e
		# o sol vem do mesmo lado que no Blender (frente-esquerda), para as sombras baterem com o fundo
		sun.basis = Basis.looking_at(T.get("sol", Vector3(0.627, -0.574, -0.527)), Vector3.UP)
	rim.rotation_degrees = Vector3(-15, 160, 0)
	rim.shadow_enabled = false
	rim.light_cull_mask = 2  # só afeta a camada dos personagens
	add_child(rim)


## cenário pintado em 2D: fundo (céu e montanhas) bem longe e construções no meio (parallax com a câmera)
func _painted() -> void:
	for layer in [["far", Vector3(0, 15.75, -52), Vector2(140, 52.5)], ["mid", Vector3(0, 6.4, -21), Vector2(41, 12.8)]]:
		var path := "res://assets/arenas/%s_%s.png" % [theme, layer[0]]
		if not ResourceLoader.exists(path):
			continue
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = load(path)
		m.disable_fog = true
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if layer[0] == "mid":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		var q := QuadMesh.new(); q.size = layer[2]
		var mi := add(q, m, layer[1])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ground() -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(90, 50); pm.subdivide_width = 1; pm.subdivide_depth = 1
	var gm := ShaderMaterial.new(); gm.shader = GROUND_SHADER
	var T: Dictionary = THEMES[theme]
	for k in ["sand_a", "sand_b"]:
		gm.set_shader_parameter(k, Vector3(T[k].r, T[k].g, T[k].b))
	gm.set_shader_parameter("path_c", Vector3(T.path.r, T.path.g, T.path.b))
	if theme in ["nuvens", "torre"]:
		pm.size = Vector2(40, 14)
		add(pm, gm, Vector3(0, 0, -1))
		var under := CylinderMesh.new(); under.top_radius = 1.0; under.bottom_radius = 0.2; under.height = 6.0; under.radial_segments = 10
		add(under, mat(T.sand_b if theme == "nuvens" else Color(0.3, 0.26, 0.3)), Vector3(0, -3.05, -1), Vector3.ZERO, Vector3(20, 1, 7))
		return
	add(pm, gm, Vector3(0, 0, -8))


func _mountains() -> void:
	var rock := mat(Color(0.62, 0.42, 0.3), 1.0)
	var rock2 := mat(Color(0.5, 0.36, 0.28), 1.0)
	var rng := RandomNumberGenerator.new(); rng.seed = 11
	for i in 9:
		var x := -48.0 + i * 12.0 + rng.randf_range(-3, 3)
		var h := rng.randf_range(6, 12)
		var c := CylinderMesh.new(); c.top_radius = rng.randf_range(1.5, 4.0); c.bottom_radius = rng.randf_range(8, 12); c.height = h; c.radial_segments = 7
		add(c, rock if i % 2 == 0 else rock2, Vector3(x, h * 0.5 - 0.5, -38 - rng.randf_range(0, 6)), Vector3(0, rng.randf() * 60, 0))


func _house(x: float, z: float, w: float, col: Color, door: Color) -> void:
	var h := 3.0
	var bm := BoxMesh.new(); bm.size = Vector3(w, h, 3.2)
	add(bm, mat(col), Vector3(x, h * 0.5, z))
	var trim := BoxMesh.new(); trim.size = Vector3(w + 0.1, 0.25, 3.3)
	add(trim, mat(col.lightened(0.45)), Vector3(x, h - 0.1, z))
	var roof := PrismMesh.new(); roof.size = Vector3(w + 0.5, 1.2, 3.8)
	add(roof, mat(Color(0.72, 0.3, 0.17)), Vector3(x, h + 0.6, z))
	var dm := BoxMesh.new(); dm.size = Vector3(0.9, 1.9, 0.1)
	add(dm, mat(door), Vector3(x - w * 0.18, 0.95, z + 1.62))
	var wm := BoxMesh.new(); wm.size = Vector3(0.8, 0.8, 0.1)
	add(wm, mat(door), Vector3(x + w * 0.22, 1.75, z + 1.62))
	var fm := BoxMesh.new(); fm.size = Vector3(1.0, 1.0, 0.06)
	add(fm, mat(Color(1, 1, 1)), Vector3(x + w * 0.22, 1.75, z + 1.6))


func _houses() -> void:
	var cols := [Color(0.35, 0.65, 0.85), Color(0.95, 0.55, 0.6), Color(0.98, 0.82, 0.3), Color(0.45, 0.8, 0.5), Color(0.9, 0.45, 0.25), Color(0.7, 0.5, 0.85), Color(0.98, 0.95, 0.88)]
	var doors := [Color(0.15, 0.35, 0.7), Color(0.6, 0.15, 0.2), Color(0.2, 0.55, 0.3), Color(0.5, 0.25, 0.1)]
	var x := -26.0
	var i := 0
	while x < 27:
		if absf(x) < 4.5:
			x = 5.0
		var w := 4.0 + (i % 3) * 0.7
		_house(x + w * 0.5, -11.5, w, cols[i % cols.size()], doors[i % doors.size()])
		x += w + 0.05
		i += 1


func _church() -> void:
	var white := mat(Color(0.97, 0.96, 0.92))
	var blue := mat(Color(0.2, 0.45, 0.8))
	var b := BoxMesh.new(); b.size = Vector3(6, 5, 4)
	add(b, white, Vector3(0, 2.5, -13))
	var roof := PrismMesh.new(); roof.size = Vector3(6.6, 2.2, 4.4)
	add(roof, mat(Color(0.72, 0.3, 0.17)), Vector3(0, 6.1, -13))
	var tw := BoxMesh.new(); tw.size = Vector3(2, 8.5, 2)
	add(tw, white, Vector3(0, 4.25, -10.6))
	var top := PrismMesh.new(); top.size = Vector3(2.3, 1.6, 2.3)
	add(top, blue, Vector3(0, 9.3, -10.6))
	var cross := BoxMesh.new(); cross.size = Vector3(0.12, 0.9, 0.12)
	add(cross, mat(Color(0.95, 0.8, 0.3), 0.3), Vector3(0, 10.5, -10.6))
	cross = BoxMesh.new(); cross.size = Vector3(0.55, 0.12, 0.12)
	add(cross, mat(Color(0.95, 0.8, 0.3), 0.3), Vector3(0, 10.65, -10.6))
	# janela do sino (vazia: a Raposa roubou o sino!)
	var hole := BoxMesh.new(); hole.size = Vector3(1.1, 1.4, 0.1)
	add(hole, mat(Color(0.12, 0.08, 0.06)), Vector3(0, 7.0, -9.58))
	var door := BoxMesh.new(); door.size = Vector3(1.4, 2.4, 0.1)
	add(door, blue, Vector3(0, 1.2, -9.58))
	var circ := CylinderMesh.new(); circ.top_radius = 0.5; circ.bottom_radius = 0.5; circ.height = 0.1
	add(circ, blue, Vector3(0, 4.6, -9.57), Vector3(90, 0, 0))


func _cactus(pos: Vector3, h: float) -> void:
	var g := mat(Color(0.25, 0.55, 0.28))
	var c := CylinderMesh.new(); c.top_radius = 0.22; c.bottom_radius = 0.28; c.height = h; c.radial_segments = 8
	var root := Node3D.new(); root.position = pos; add_child(root)
	add(c, g, Vector3(0, h * 0.5, 0), Vector3.ZERO, Vector3.ONE, root)
	var sp := SphereMesh.new(); sp.radius = 0.22; sp.height = 0.3
	add(sp, g, Vector3(0, h, 0), Vector3.ZERO, Vector3.ONE, root)
	for s in [-1.0, 1.0]:
		var ah := h * 0.4
		var arm := CylinderMesh.new(); arm.top_radius = 0.15; arm.bottom_radius = 0.17; arm.height = ah; arm.radial_segments = 8
		var hz := CylinderMesh.new(); hz.top_radius = 0.15; hz.bottom_radius = 0.15; hz.height = 0.55; hz.radial_segments = 8
		var yy := h * (0.4 if s < 0 else 0.55)
		add(hz, g, Vector3(s * 0.4, yy, 0), Vector3(0, 0, 90), Vector3.ONE, root)
		add(arm, g, Vector3(s * 0.65, yy + ah * 0.5, 0), Vector3.ZERO, Vector3.ONE, root)
		add(sp, g, Vector3(s * 0.65, yy + ah, 0), Vector3.ZERO, Vector3(0.7, 0.7, 0.7), root)
	var fl := SphereMesh.new(); fl.radius = 0.1; fl.height = 0.15
	add(fl, mat(Color(0.95, 0.3, 0.5), 0.5, 0.3), Vector3(0, h + 0.15, 0), Vector3.ZERO, Vector3.ONE, root)


func _cacti() -> void:
	for p in [Vector3(-12, 0, -6), Vector3(13, 0, -5.5), Vector3(-17, 0, -3.5), Vector3(18.5, 0, -8), Vector3(-7, 0, -8.5), Vector3(8.5, 0, -8.8), Vector3(-22, 0, -7), Vector3(23, 0, -4)]:
		_cactus(p, 2.4 + absf(sin(p.x)) * 1.6)


func _flags() -> void:
	var colors := [Color(0.95, 0.2, 0.2), Color(0.98, 0.82, 0.15), Color(0.2, 0.5, 0.95), Color(0.25, 0.8, 0.35), Color(0.95, 0.45, 0.8), Color(1, 0.55, 0.1)]
	var pole := mat(Color(0.45, 0.3, 0.18))
	for row in 2:
		var z := -7.0 - row * 2.0
		var y := 4.3 + row * 0.5
		for px in [-14.0, 14.0]:
			var c := CylinderMesh.new(); c.top_radius = 0.07; c.bottom_radius = 0.09; c.height = y + 0.3
			add(c, pole, Vector3(px, (y + 0.3) * 0.5, z))
		var n := 40
		for i in n:
			var x := -14.0 + 28.0 * (i + 0.5) / n
			var sag := (1.0 - pow(x / 14.0, 2)) * 1.0
			var tri := PrismMesh.new(); tri.size = Vector3(0.45, 0.5, 0.01)
			var mt := ShaderMaterial.new(); mt.shader = FLAG_SHADER
			var col: Color = colors[(i + row * 2) % colors.size()]
			mt.set_shader_parameter("col", Vector3(col.r, col.g, col.b))
			mt.set_shader_parameter("phase", float(i) * 0.7)
			add(tri, mt, Vector3(x, y - sag - 0.28, z), Vector3(0, 0, 180))


func _windmill() -> void:
	var wood := mat(Color(0.5, 0.33, 0.2))
	var tower := CylinderMesh.new(); tower.top_radius = 0.12; tower.bottom_radius = 0.35; tower.height = 7.0; tower.radial_segments = 6
	add(tower, wood, Vector3(-9.5, 3.5, -10.0))
	windmill = Node3D.new(); windmill.position = Vector3(-9.5, 7.0, -9.65)
	add_child(windmill)
	var blade := mat(Color(0.92, 0.9, 0.85))
	for i in 6:
		var b := BoxMesh.new(); b.size = Vector3(0.28, 1.6, 0.04)
		var piv := Node3D.new(); piv.rotation_degrees = Vector3(0, 0, i * 60.0); windmill.add_child(piv)
		add(b, blade, Vector3(0, 0.85, 0), Vector3(0, 20, 0), Vector3.ONE, piv)
	var hub := SphereMesh.new(); hub.radius = 0.18; hub.height = 0.36
	add(hub, mat(Color(0.8, 0.2, 0.15)), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, windmill)


func _crowd() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	var shirts := [Color(0.9, 0.2, 0.2), Color(0.2, 0.5, 0.9), Color(0.95, 0.85, 0.2), Color(0.3, 0.75, 0.4), Color(0.95, 0.95, 0.95), Color(0.8, 0.4, 0.8)]
	var skins := [Color(0.95, 0.75, 0.6), Color(0.72, 0.5, 0.35), Color(0.5, 0.33, 0.22), Color(0.85, 0.62, 0.45)]
	var straw := mat(Color(0.9, 0.78, 0.45))
	for i in 22:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(4.5, 13.0)
		var z := -4.6 - rng.randf_range(0, 2.2)
		var p := Node3D.new(); p.position = Vector3(x, 0, z); add_child(p)
		var body := CapsuleMesh.new(); body.radius = 0.25; body.height = 1.2
		add(body, mat(shirts[i % shirts.size()]), Vector3(0, 0.75, 0), Vector3.ZERO, Vector3.ONE, p)
		var leg := CapsuleMesh.new(); leg.radius = 0.12; leg.height = 0.6
		add(leg, mat(Color(0.25, 0.25, 0.35)), Vector3(0, 0.25, 0), Vector3.ZERO, Vector3(1.6, 1, 1), p)
		var hd := SphereMesh.new(); hd.radius = 0.2; hd.height = 0.4
		add(hd, mat(skins[i % skins.size()]), Vector3(0, 1.55, 0), Vector3.ZERO, Vector3.ONE, p)
		if i % 3 != 0:
			var hat := CylinderMesh.new(); hat.top_radius = 0.16; hat.bottom_radius = 0.38; hat.height = 0.14
			add(hat, straw, Vector3(0, 1.72, 0), Vector3.ZERO, Vector3.ONE, p)
		for s in [-1.0, 1.0]:
			var arm := CapsuleMesh.new(); arm.radius = 0.08; arm.height = 0.6
			var piv := Node3D.new(); piv.name = "arm%d" % (0 if s < 0 else 1); piv.position = Vector3(s * 0.3, 1.2, 0); p.add_child(piv)
			add(arm, mat(shirts[(i + 2) % shirts.size()]), Vector3(0, -0.25, 0), Vector3.ZERO, Vector3.ONE, piv)
		p.set_meta("phase", rng.randf() * TAU)
		p.set_meta("speed", rng.randf_range(4.0, 7.0))
		p.rotation_degrees.y = rng.randf_range(-20, 20)
		crowd.append(p)


func _props() -> void:
	var wood := mat(Color(0.55, 0.36, 0.2))
	# carroça de feira
	var cart := BoxMesh.new(); cart.size = Vector3(2.2, 0.8, 1.3)
	add(cart, wood, Vector3(15.5, 0.9, -6.5))
	for s in [-1.0, 1.0]:
		var wheel := CylinderMesh.new(); wheel.top_radius = 0.55; wheel.bottom_radius = 0.55; wheel.height = 0.12
		add(wheel, mat(Color(0.35, 0.22, 0.12)), Vector3(15.5, 0.55, -6.5 + s * 0.72), Vector3(90, 0, 0))
	for k in 6:
		var fr := SphereMesh.new(); fr.radius = 0.18; fr.height = 0.36
		add(fr, mat([Color(1, 0.5, 0.1), Color(0.95, 0.85, 0.2), Color(0.3, 0.7, 0.2)][k % 3]), Vector3(14.8 + k * 0.28, 1.45, -6.5 + (k % 2) * 0.3))
	# barris e pote de barro
	for p in [Vector3(-15.5, 0, -6.2), Vector3(-16.4, 0, -6.6)]:
		var bar := CylinderMesh.new(); bar.top_radius = 0.42; bar.bottom_radius = 0.42; bar.height = 1.0
		add(bar, wood, p + Vector3(0, 0.5, 0))
	var pot := SphereMesh.new(); pot.radius = 0.45; pot.height = 0.8
	add(pot, mat(Color(0.7, 0.35, 0.2)), Vector3(-14.4, 0.4, -6.0))


func _dust() -> void:
	var p := CPUParticles3D.new()
	p.amount = 40
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14, 1.5, 4)
	p.position = Vector3(0, 1.0, -2)
	p.direction = Vector3(1, 0.1, 0)
	p.spread = 15
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.4; p.initial_velocity_max = 1.2
	var qm := QuadMesh.new(); qm.size = Vector2(0.08, 0.08)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(1, 0.9, 0.7, 0.5)
	qm.material = mt
	p.mesh = qm
	add_child(p)


func _tumbleweed() -> void:
	tumble = Node3D.new(); add_child(tumble)
	var mt := mat(Color(0.6, 0.45, 0.25))
	for i in 7:
		var tor := TorusMesh.new(); tor.inner_radius = 0.38; tor.outer_radius = 0.45; tor.rings = 10; tor.ring_segments = 4
		add(tor, mt, Vector3.ZERO, Vector3(i * 26.0, i * 51.0, i * 13.0), Vector3.ONE, tumble)
	tumble.position = Vector3(-30, 0.45, -3.2)


func _process(delta: float) -> void:
	t += delta
	cheer = maxf(0.0, cheer - delta * 0.6)
	baile_t = maxf(0.0, baile_t - delta)
	if not bichos.is_empty():
		_update_bichos(delta)
	if not figs.is_empty() or not enfeites.is_empty():
		_update_figurantes(delta)
	_update_worlds(delta)
	if THEMES[theme].get("realista", false):
		_update_real(delta)
	if windmill:
		windmill.rotation_degrees.z += delta * 90.0
	tumble_x += delta * 3.2
	if tumble_x > 30:
		tumble_x = -30 - randf() * 20
	if tumble:
		tumble.position.x = tumble_x
		tumble.position.y = 0.45 + absf(sin(t * 3.0)) * 0.35
		tumble.rotation.z = -tumble_x / 0.45
	for c in crowd:
		var ph: float = c.get_meta("phase")
		var sp: float = c.get_meta("speed")
		var hop := absf(sin(t * sp + ph)) * (0.05 + cheer * 0.25)
		c.position.y = hop
		var a0: Node3D = c.get_node("arm0")
		var a1: Node3D = c.get_node("arm1")
		var raise := 160.0 * cheer + 10.0
		c.rotation.z = 0.0
		if baile_t > 0.0:
			var bt := t * baile_bpm / 60.0 + ph * 0.1
			c.position.y = absf(sin(bt * PI)) * 0.12; c.rotation.z = sin(bt * PI) * 0.16
			raise = 100.0 + 55.0 * sin(bt * PI)
		a0.rotation_degrees.z = -raise - sin(t * sp + ph) * 15.0
		a1.rotation_degrees.z = raise + sin(t * sp + ph) * 15.0


func _rain() -> void:
	# chuva: gotas finas caindo, céu e luz mais fechados
	var p := CPUParticles3D.new()
	p.amount = 650; p.lifetime = 0.9; p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(14, 0.5, 7)
	p.position = Vector3(0, 9, -2); p.direction = Vector3(-0.15, -1, 0); p.spread = 3
	p.gravity = Vector3(0, -30, 0); p.initial_velocity_min = 10; p.initial_velocity_max = 14
	var q := BoxMesh.new(); q.size = Vector3(0.022, 0.5, 0.022)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.85, 0.92, 1.0, 0.6)
	q.material = m; p.mesh = q
	add_child(p)
	# respingos no chão
	var sp := CPUParticles3D.new()
	sp.amount = 60; sp.lifetime = 0.3
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; sp.emission_box_extents = Vector3(10, 0.02, 4)
	sp.position = Vector3(0, 0.05, 0); sp.direction = Vector3(0, 1, 0); sp.spread = 40
	sp.initial_velocity_min = 0.8; sp.initial_velocity_max = 1.6; sp.gravity = Vector3(0, -9, 0)
	var q2 := SphereMesh.new(); q2.radius = 0.02; q2.height = 0.04; q2.material = m
	sp.mesh = q2
	add_child(sp)
	if env_ref:
		env_ref.fog_density *= 2.2
		env_ref.ambient_light_energy *= 0.8
	if sun:
		sun.light_energy *= 0.6


## Baile: a plateia inteira dança no compasso enquanto alguém canta (a luta chama a cada quadro).
var baile_t := 0.0
var baile_bpm := 100.0
func dancar(bpm: float) -> void:
	baile_t = 0.3; baile_bpm = bpm


func excite(v: float) -> void:
	cheer = clampf(cheer + v, 0, 1)
	if v >= 0.5:
		susto = maxf(susto, 2.2 if v >= 1.0 else 1.4)   # golpe forte ou nocaute: os bichos se assustam/comemoram
		for b in bichos:
			if b.tipo == "golfinho" and b.fase > 1.2:
				b.fase = 0.0   # golfinho pula na hora
		for m in macacos:
			if m.st != "pula" and randf() < 0.7:
				_macaco_pula(m)
		if passaros_som != "":
			piado_t = minf(piado_t, 0.2)   # o bando se assusta e pia


# ================================================================ bichos dos países (interagem com a luta)
## cada país tem os seus bichos: aves voando, golfinhos pulando no mar, bichos andando atrás da luta
## e alguns parados. Golpe forte ou nocaute assusta: aves fogem, caranguejo corre, os outros pulam.
const BICHOS := {
	"maldivas": ["gaivota", "gaivota", "golfinho", "caranguejo", "tartaruga"],
	"grecia": ["gaivota", "gaivota", "gato", "golfinho"],
	"tailandia": ["elefante", "macaco", "caranguejo"],
	"bali": ["macaco", "macaco", "arara"],
	"mexico": ["gaivota", "flamingo", "tartaruga", "arara"],
	"taiti": ["golfinho", "gaivota", "caranguejo"],
	"fiji": ["golfinho", "caranguejo", "gaivota", "tartaruga"],
	"seychelles": ["tartaruga", "caranguejo", "gaivota"],
	"jamaica": ["gaivota", "caranguejo", "flamingo"],
	"cuba": ["flamingo", "flamingo", "gaivota"],
	"egito": ["camelo", "camelo"],
	"marrocos": ["camelo", "gato"],
	"india": ["elefante", "macaco"],
	"peru": ["lhama", "lhama"],
	"australia": ["canguru", "canguru", "arara"],
	"africa_sul": ["pinguim", "pinguim", "pinguim", "gaivota"],
	"italia": ["gaivota", "gato"],
	"portugal": ["gaivota", "gaivota", "gato"],
	"filipinas": ["golfinho", "caranguejo", "gaivota"],
	"vietna": ["gaivota", "caranguejo"],
	"costa_rica": ["arara", "arara", "macaco", "tartaruga"],
	"brasil": ["arara", "macaco"],
}
const BICHO_INFO := {
	"gaivota": {"h": 0.7, "jeito": "voa", "vel": 2.6}, "arara": {"h": 0.8, "jeito": "voa", "vel": 2.2},
	"golfinho": {"h": 1.4, "jeito": "pula"},
	"caranguejo": {"h": 0.45, "jeito": "anda", "vel": 1.1}, "tartaruga": {"h": 0.55, "jeito": "anda", "vel": 0.3},
	"camelo": {"h": 2.5, "jeito": "anda", "vel": 0.7}, "lhama": {"h": 1.9, "jeito": "anda", "vel": 0.8},
	"elefante": {"h": 2.7, "jeito": "anda", "vel": 0.5}, "pinguim": {"h": 0.75, "jeito": "anda", "vel": 0.5},
	"canguru": {"h": 1.7, "jeito": "salta", "vel": 1.8},
	"flamingo": {"h": 1.5, "jeito": "parado"}, "gato": {"h": 0.55, "jeito": "parado"}, "macaco": {"h": 0.9, "jeito": "parado"},
}
var bichos: Array = []
var susto := 0.0


func _bicho_sprite(nome: String, altura: float) -> Sprite3D:
	var sp := Sprite3D.new()
	var tx: Texture2D = load("res://assets/img/bichos/%s.png" % nome)
	sp.texture = tx
	sp.pixel_size = altura / float(tx.get_height())
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.offset = Vector2(0, tx.get_height() * 0.5)   # a base fica no chão
	add_child(sp)
	return sp


func _bichos() -> void:
	var rng := RandomNumberGenerator.new(); rng.randomize()
	for nome in BICHOS.get(theme, []):
		var inf: Dictionary = BICHO_INFO[nome]
		var sp := _bicho_sprite(nome, float(inf.h) * rng.randf_range(0.9, 1.1))
		var b := {"node": sp, "nome": nome, "tipo": String(inf.jeito), "vel": float(inf.get("vel", 1.0)) * rng.randf_range(0.8, 1.2),
			"dir": 1.0 if rng.randf() < 0.5 else -1.0, "fase": rng.randf_range(0.0, 6.0), "t": rng.randf() * 10.0,
			"x": rng.randf_range(-16.0, 16.0), "y": 0.0, "z": -10.0, "vy": 0.0}
		match b.tipo:
			"voa":
				b.y = rng.randf_range(5.0, 8.5); b.z = rng.randf_range(-18.0, -12.0); b.x = rng.randf_range(-30.0, 30.0)
				b["tex2"] = load("res://assets/img/bichos/%s_2.png" % nome); b["tex1"] = sp.texture
			"pula":
				b.z = -44.0; b.x = rng.randf_range(-22.0, 22.0); b.fase = rng.randf_range(1.5, 6.0)
			"parado":
				b.z = rng.randf_range(-12.0, -8.0)
				b.x = (rng.randf_range(7.0, 15.0)) * (1.0 if rng.randf() < 0.5 else -1.0)
			_:
				b.z = rng.randf_range(-12.0, -7.0)
		sp.position = Vector3(b.x, b.y, b.z)
		bichos.append(b)


func _update_bichos(dt: float) -> void:
	susto = maxf(susto - dt, 0.0)
	for b in bichos:
		var sp: Sprite3D = b.node
		b.t += dt
		match String(b.tipo):
			"voa":
				var v: float = b.vel * (2.6 if susto > 0.0 else 1.0)
				b.x += b.dir * v * dt
				if susto > 0.0:
					b.y = minf(b.y + dt * 3.0, 14.0)   # foge para o alto
				elif b.y > 9.0:
					b.y -= dt * 0.8
				if absf(b.x) > 32.0:
					b.x = -32.0 * b.dir; b.y = randf_range(5.0, 8.5)
				var bate := fmod(b.t * (9.0 if susto > 0.0 else 4.0), 1.0) < 0.5
				sp.texture = b.tex1 if bate else b.tex2
				sp.position = Vector3(b.x, b.y + sin(b.t * 2.0) * 0.25, b.z)
				sp.flip_h = b.dir < 0
			"pula":
				# golfinho: pula em arco de tempos em tempos e some no mar
				b.fase += dt
				var dur := 1.3
				if b.fase < dur:
					var k: float = b.fase / dur
					sp.visible = true
					sp.position = Vector3(b.x + b.dir * k * 4.0, -1.0 + sin(k * PI) * 5.0, b.z)
					sp.rotation.z = -b.dir * (k - 0.5) * 2.2
					sp.flip_h = b.dir < 0
				else:
					sp.visible = false
					if b.fase > dur + randf_range(2.5, 6.0):
						b.fase = 0.0; b.x = randf_range(-22.0, 22.0); b.dir = 1.0 if randf() < 0.5 else -1.0
			"anda", "salta":
				var v: float = b.vel
				if b.nome == "caranguejo" and susto > 0.0:
					v *= 5.0   # corre de lado, assustado
				b.x += b.dir * v * dt
				if absf(b.x) > 18.0:
					b.dir = -signf(b.x); b.x = clampf(b.x, -18.0, 18.0)
				var y := 0.0
				if b.tipo == "salta":
					y = absf(sin(b.t * 3.2)) * 0.9
				elif b.nome == "pinguim":
					sp.rotation.z = sin(b.t * 8.0) * 0.12   # gingado
				else:
					y = absf(sin(b.t * v * 4.0)) * 0.04 * float(BICHO_INFO[b.nome].h)
				if susto > 0.0 and b.nome != "caranguejo":
					y += absf(sin(b.t * 9.0)) * 0.35   # pulinhos de susto/comemoração
				sp.position = Vector3(b.x, y, b.z)
				sp.flip_h = b.dir < 0
			"parado":
				var y := 0.0
				if susto > 0.0:
					y = absf(sin(b.t * 8.0)) * (0.9 if b.nome == "macaco" else 0.4)
				sp.position = Vector3(b.x, y, b.z)
				sp.scale = Vector3(1.0, 1.0 + sin(b.t * 2.2) * 0.015, 1.0)
				sp.flip_h = b.x > 0.0   # olham para o meio, onde está a luta


# ================================================================ FIGURANTES E ENFEITES ANIMADOS
## Gente do lugar no fundo dos cenários pintados (assistindo, acenando e vibrando com a luta, ou passando)
## e coisas acontecendo (bandeirinhas, pipa, lanternas, pétalas, neve, folhas, veículos, balões) nos 27 países.
## Desenhos em tools/make_figurantes.py. Não são lutadores. No gráfico "leve" há menos gente e nada caindo do céu.
## cada enfeite: [tipo, opção]. Cores das bandeirinhas e dos objetos que caem vêm na opção.
const _BAND_FESTA := [Color(0.95, 0.2, 0.2), Color(0.98, 0.82, 0.15), Color(0.2, 0.5, 0.95), Color(0.25, 0.8, 0.35), Color(0.95, 0.45, 0.8), Color(1, 0.55, 0.1)]
const FIGURANTES := {
	"brasil": [["bandeirinhas", _BAND_FESTA], ["pipa"]],
	"japao": [["lanternas", Color.WHITE], ["particulas", "petala"]],
	"cuba": [["veiculos", [["carro_a", 1.55], ["carro_b", 1.55]]]],
	"egito": [["baloes"]],
	"china": [["lanternas", Color.WHITE], ["pipa"]],
	"eua": [["veiculos", [["carroca", 2.6]]]],
	"canada": [["particulas", "floco"]],
	"alemanha": [["bandeirinhas", [Color(0.2, 0.45, 0.9), Color(0.96, 0.96, 0.96)]]],
	"maldivas": [["pipa"]],
	"grecia": [["bandeirinhas", [Color(0.15, 0.4, 0.85), Color(0.97, 0.97, 0.97)]]],
	"tailandia": [["lanternas_ceu"], ["veiculos", [["tuktuk", 1.9]]]],
	"bali": [["pipa"], ["particulas", "flor"]],
	"mexico": [["bandeirinhas", [Color(0.95, 0.2, 0.5), Color(0.2, 0.75, 0.85), Color(0.98, 0.8, 0.15), Color(0.55, 0.3, 0.85), Color(0.3, 0.8, 0.35), Color(1, 0.5, 0.15)]]],
	"taiti": [["particulas", "flor"], ["pipa"]],
	"fiji": [["pipa"]],
	"seychelles": [["pipa"], ["particulas", "folha_verde"]],
	"jamaica": [["bandeirinhas", [Color(0.1, 0.6, 0.25), Color(0.98, 0.82, 0.1), Color(0.1, 0.1, 0.1)]]],
	"marrocos": [["lanternas", Color(1.0, 0.8, 0.35)]],
	"india": [["bandeirinhas", [Color(1.0, 0.55, 0.05), Color(0.98, 0.8, 0.1), Color(0.95, 0.35, 0.1)]], ["pipa"], ["veiculos", [["tuktuk", 1.9]]]],
	"peru": [["bandeirinhas", [Color(0.9, 0.15, 0.15), Color(1, 0.55, 0.1), Color(0.98, 0.85, 0.15), Color(0.25, 0.7, 0.3), Color(0.2, 0.5, 0.9), Color(0.5, 0.25, 0.75)]]],
	"australia": [["baloes"]],
	"africa_sul": [["bandeirinhas", [Color(0.1, 0.55, 0.3), Color(0.98, 0.75, 0.1), Color(0.85, 0.15, 0.15), Color(0.1, 0.25, 0.65)]]],
	"italia": [["veiculos", [["vespa", 1.75]]]],
	"portugal": [["bandeirinhas", _BAND_FESTA], ["veiculos", [["bonde", 2.9]]]],
	"filipinas": [["bandeirinhas", _BAND_FESTA], ["veiculos", [["jeepney", 2.1]]]],
	"vietna": [["lanternas", Color(1.0, 0.85, 0.4)], ["lanternas_ceu"]],
	"costa_rica": [["particulas", "folha_verde"], ["pipa"]],
}
const FIG_POSES := 5      # colunas da folha: parado, acena, vibra, anda A, anda B
const FIG_PESSOAS := 6    # linhas da folha
var figs: Array = []
var enfeites: Array = []


func _fig_sprite(tex: Texture2D, pessoa: int, altura: float) -> Sprite3D:
	var sp := Sprite3D.new()
	sp.texture = tex
	sp.hframes = FIG_POSES; sp.vframes = FIG_PESSOAS
	sp.frame = pessoa * FIG_POSES
	var cel := float(tex.get_height()) / FIG_PESSOAS
	sp.pixel_size = altura / cel
	sp.offset = Vector2(0, cel * 0.5 - cel * 8.0 / 256.0)   # os pés ficam no chão
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sp)
	return sp


func _enfeite_sprite(nome: String, altura: float, pos: Vector3) -> Sprite3D:
	var sp := Sprite3D.new()
	var tx: Texture2D = load("res://assets/img/figurantes/%s.png" % nome)
	sp.texture = tx
	sp.pixel_size = altura / float(tx.get_height())
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.position = pos
	add_child(sp)
	return sp


func _figurantes() -> void:
	var leve: bool = Game.settings.get("graphics", "normal") == "leve"
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var tex: Texture2D = load("res://assets/img/figurantes/%s.png" % theme)
	# plateia: fila atrás da luta, espalhada pela largura do cenário
	var n := 6 if leve else 11
	var ordem: Array = []
	for k in n:
		ordem.append(k % FIG_PESSOAS)
	ordem.shuffle()
	for k in n:
		var alt := rng.randf_range(1.6, 1.85)
		var sp := _fig_sprite(tex, ordem[k], alt)
		var x := -22.0 + 44.0 * (k + 0.5) / n + rng.randf_range(-1.2, 1.2)
		var z := rng.randf_range(-10.6, -9.0)
		sp.position = Vector3(x, 0, z)
		sp.flip_h = rng.randf() < 0.5
		figs.append({"node": sp, "pessoa": ordem[k], "tipo": "plateia", "x": x, "z": z, "fase": rng.randf() * TAU,
			"aceno": rng.randf_range(2.0, 9.0), "acenando": 0.0})
	# gente passando atrás da plateia
	for k in (1 if leve else 2):
		var sp := _fig_sprite(tex, rng.randi_range(0, FIG_PESSOAS - 1), rng.randf_range(1.65, 1.8))
		var dir := 1.0 if k % 2 == 0 else -1.0
		var x := rng.randf_range(-24.0, 24.0)
		figs.append({"node": sp, "pessoa": sp.frame / FIG_POSES, "tipo": "passa", "x": x, "z": -13.2 - k * 0.8, "dir": dir,
			"vel": rng.randf_range(1.0, 1.5), "fase": rng.randf() * TAU})
	for e in FIGURANTES[theme]:
		var op = e[1] if e.size() > 1 else null
		match String(e[0]):
			"bandeirinhas": _bandeirinhas(op)
			"pipa":
				var sp := _enfeite_sprite("pipa", 2.6, Vector3(rng.randf_range(-12, 12), 8.5, -30))
				enfeites.append({"node": sp, "tipo": "pipa", "x0": sp.position.x})
			"lanternas":
				var corda := BoxMesh.new(); corda.size = Vector3(36, 0.05, 0.05)
				add(corda, mat(Color(0.2, 0.15, 0.12)), Vector3(0, 5.35, -15.5)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				for k in 7:
					var sp := _enfeite_sprite("lanterna", 1.3, Vector3(-15.0 + k * 5.0, 5.35, -15.45))
					sp.offset = Vector2(0, -float(sp.texture.get_height()) * 0.5)   # pendurada pelo alto
					sp.modulate = op
					enfeites.append({"node": sp, "tipo": "lanterna", "fase": k * 1.3})
			"particulas":
				if not leve:
					_particulas(String(op))
			"veiculos":
				var lista: Array = op
				for k in (1 if leve else 2):
					var v: Array = lista[k % lista.size()]
					var sp := _enfeite_sprite(String(v[0]), float(v[1]), Vector3(0, 0, -17.0 - k * 1.2))
					sp.offset = Vector2(0, float(sp.texture.get_height()) * 0.5)
					var dir := 1.0 if k == 0 else -1.0
					sp.flip_h = dir < 0
					enfeites.append({"node": sp, "tipo": "veiculo", "dir": dir, "x": -30.0 * dir + k * 18.0 * dir, "vel": rng.randf_range(3.5, 5.0) * (0.55 if v[0] == "carroca" else 1.0), "espera": 0.0})
			"baloes":
				for k in (2 if leve else 3):
					var sp := _enfeite_sprite("balao", rng.randf_range(3.2, 4.4), Vector3(rng.randf_range(-26, 26), rng.randf_range(6.5, 10.5), -38.0 - k * 3.0))
					enfeites.append({"node": sp, "tipo": "balao", "fase": rng.randf() * TAU, "vel": rng.randf_range(0.25, 0.5)})
			"lanternas_ceu":
				for k in (5 if leve else 9):
					var sp := _enfeite_sprite("lanterna_ceu", rng.randf_range(0.7, 1.0), Vector3(rng.randf_range(-24, 24), rng.randf_range(3.5, 11.0), -rng.randf_range(24.0, 34.0)))
					enfeites.append({"node": sp, "tipo": "lanterna_ceu", "fase": rng.randf() * TAU, "vel": rng.randf_range(0.25, 0.45)})


## varais de bandeirinhas: uma única malha (MultiMesh) com todas as bandeirinhas balançando
func _bandeirinhas(cores: Array) -> void:
	var tri := PrismMesh.new(); tri.size = Vector3(0.5, 0.55, 0.01)
	var sm := ShaderMaterial.new(); sm.shader = BANDEIRINHAS_SHADER
	tri.material = sm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tri
	var por_varal := 34
	mm.instance_count = por_varal * 2
	for row in 2:
		var z := -15.5 - row * 2.0
		var y := 5.6 + row * 0.6
		for i in por_varal:
			var x := -20.0 + 40.0 * (i + 0.5) / por_varal
			var sag := (1.0 - pow(x / 20.0, 2)) * 1.1
			var tf := Transform3D(Basis(Vector3(0, 0, 1), PI), Vector3(x, y - sag - 0.3, z))
			mm.set_instance_transform(row * por_varal + i, tf)
			mm.set_instance_color(row * por_varal + i, cores[(i + row * 2) % cores.size()])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## coisas caindo devagar (uma malha só, partículas leves): pétalas, flores, folhas ou neve
func _particulas(nome: String) -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.16, 0.16)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var arq := "folha" if nome.begins_with("folha") else nome
	m.albedo_texture = load("res://assets/img/figurantes/%s.png" % arq)
	if nome == "folha_verde":
		m.albedo_color = Color(0.45, 0.8, 0.35)
	if nome == "flor":
		q.size = Vector2(0.2, 0.2)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	p.mesh = q
	p.amount = 46
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 0.5, 6)
	p.position = Vector3(0, 9.0, -6.0)
	p.direction = Vector3(1, -0.3, 0)
	p.spread = 30.0
	p.initial_velocity_min = 0.4; p.initial_velocity_max = 0.9
	p.gravity = Vector3(0.25, -0.55, 0)
	p.angular_velocity_min = -120.0; p.angular_velocity_max = 120.0
	p.angle_min = 0.0; p.angle_max = 360.0
	p.particle_flag_rotate_y = false
	if nome == "floco":   # neve: mais flocos, caindo reto e devagar
		q.size = Vector2(0.12, 0.12)
		p.amount = 90
		p.direction = Vector3(0, -1, 0); p.spread = 15.0
		p.gravity = Vector3(0.1, -0.35, 0)
		p.emission_box_extents = Vector3(20, 0.5, 7)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


func _update_figurantes(dt: float) -> void:
	for f in figs:
		var sp: Sprite3D = f.node
		var base: int = int(f.pessoa) * FIG_POSES
		if f.tipo == "plateia":
			var pose := 0
			var y := 0.0
			var animo := maxf(cheer, minf(susto, 1.0))
			if animo > 0.3:
				pose = 2   # vibra com os braços para cima
				y = absf(sin(t * 7.0 + f.fase)) * 0.22 * animo
			else:
				f.aceno -= dt
				if f.aceno <= 0.0:
					f.acenando = randf_range(1.0, 2.2); f.aceno = randf_range(4.0, 11.0)
				if f.acenando > 0.0:
					f.acenando -= dt
					pose = 1 if fmod(t * 3.0 + f.fase, 1.0) < 0.6 else 0
				y = absf(sin(t * 1.6 + f.fase)) * 0.02   # respirando
			var dx := 0.0
			if baile_t > 0.0:
				# dança: passo para um lado e para o outro, braços alternando na batida
				var bt := t * baile_bpm / 60.0 + float(int(f.pessoa) % 2)
				pose = 2 if int(bt) % 2 == 0 else 1
				dx = sin(bt * PI) * 0.22; y = absf(sin(bt * PI)) * 0.14
				sp.rotation.z = sin(bt * PI) * 0.1
			elif sp.rotation.z != 0.0:
				sp.rotation.z = 0.0
			sp.frame = base + pose
			sp.position = Vector3(f.x + dx, y, f.z)
		else:
			var v: float = f.vel * (2.2 if susto > 0.0 else 1.0)
			f.x += f.dir * v * dt
			if absf(f.x) > 26.0:
				f.x = -26.0 * f.dir
			var passo := fmod(t * v * 1.6 + f.fase, 1.0) < 0.5
			sp.frame = base + (3 if passo else 4)
			sp.flip_h = f.dir < 0
			sp.position = Vector3(f.x, absf(sin(t * v * PI * 1.6 + f.fase)) * 0.05, f.z)
	for e in enfeites:
		var sp: Sprite3D = e.node
		match String(e.tipo):
			"pipa":
				sp.position.x = e.x0 + sin(t * 0.35) * 3.0
				sp.position.y = 8.5 + sin(t * 0.8) * 0.6
				sp.rotation.z = sin(t * 1.3) * 0.25
			"lanterna":
				sp.rotation.z = sin(t * 1.4 + e.fase) * (0.08 + minf(susto, 1.0) * 0.25)
			"lanterna_ceu":
				sp.position.y += e.vel * dt
				sp.position.x += sin(t * 0.6 + e.fase) * 0.2 * dt
				if sp.position.y > 14.0:
					sp.position.y = 2.5; sp.position.x = randf_range(-24.0, 24.0)
			"veiculo":
				if e.espera > 0.0:
					e.espera -= dt
					sp.visible = false
					continue
				sp.visible = true
				e.x += e.dir * e.vel * dt
				if absf(e.x) > 32.0:
					e.x = -32.0 * e.dir; e.espera = randf_range(2.0, 6.0)
				sp.position.x = e.x
				sp.position.y = absf(sin(t * 9.0 + float(e.dir))) * 0.03   # trepidando
			"balao":
				sp.position.x += e.vel * dt
				if sp.position.x > 34.0:
					sp.position.x = -34.0
				sp.position.y += sin(t * 0.5 + e.fase) * 0.15 * dt


# ================================================================ PRAIA TROPICAL
func _palm(pos: Vector3, h: float, lean: float) -> void:
	var root := Node3D.new(); root.position = pos; root.rotation_degrees.z = lean; add_child(root)
	var trunk := mat(Color(0.55, 0.4, 0.25))
	for i in 6:
		var c := CylinderMesh.new(); c.top_radius = 0.17; c.bottom_radius = 0.22; c.height = h / 6.0 + 0.05; c.radial_segments = 8
		add(c, trunk, Vector3(sin(i * 0.25) * 0.15 * i, h / 6.0 * (i + 0.5), 0), Vector3(0, 0, -i * 2.0), Vector3.ONE, root)
	var leaf := mat(Color(0.2, 0.65, 0.25))
	for k in 7:
		var piv := Node3D.new(); piv.position = Vector3(0.6, h, 0); piv.rotation_degrees = Vector3(0, k * 51.0, 0); root.add_child(piv)
		var b := BoxMesh.new(); b.size = Vector3(0.5, 0.04, 2.4)
		add(b, leaf, Vector3(0, -0.3, 1.1), Vector3(25, 0, 0), Vector3.ONE, piv)
	for k in 3:
		var co := SphereMesh.new(); co.radius = 0.16; co.height = 0.32
		add(co, mat(Color(0.4, 0.28, 0.12)), Vector3(0.6 + (k - 1) * 0.22, h - 0.25, 0.15), Vector3.ZERO, Vector3.ONE, root)
	floaters.append(root)


func _beach() -> void:
	var sea := PlaneMesh.new(); sea.size = Vector2(160, 60)
	var sm := mat(Color(0.1, 0.55, 0.75), 0.15)
	sm.metallic = 0.2
	add(sea, sm, Vector3(0, 0.05, -45))
	var foam := BoxMesh.new(); foam.size = Vector3(160, 0.08, 0.6)
	add(foam, mat(Color(0.95, 0.98, 1.0), 0.5, 0.2), Vector3(0, 0.06, -15.2))
	for p in [Vector3(-10, 0, -7), Vector3(-15, 0, -9), Vector3(11, 0, -8), Vector3(17, 0, -6), Vector3(-21, 0, -5), Vector3(22, 0, -10)]:
		_palm(p, 4.5 + absf(sin(p.x)) * 2.0, sin(p.x * 3.0) * 12.0)
	# barraca de praia, guarda-sol, jangada
	for i in 3:
		var x := -6.0 + i * 6.0
		var pole := CylinderMesh.new(); pole.top_radius = 0.05; pole.bottom_radius = 0.05; pole.height = 2.6
		add(pole, mat(Color(0.9, 0.9, 0.9)), Vector3(x, 1.3, -8))
		var um := CylinderMesh.new(); um.top_radius = 0.05; um.bottom_radius = 1.4; um.height = 0.6; um.radial_segments = 8
		add(um, mat([Color(0.95, 0.2, 0.2), Color(0.98, 0.85, 0.2), Color(0.2, 0.6, 0.95)][i]), Vector3(x, 2.7, -8))
	var raft := BoxMesh.new(); raft.size = Vector3(3.5, 0.3, 1.6)
	add(raft, mat(Color(0.6, 0.45, 0.28)), Vector3(9, 0.2, -18))
	var mast := CylinderMesh.new(); mast.top_radius = 0.06; mast.bottom_radius = 0.08; mast.height = 4.0
	add(mast, mat(Color(0.5, 0.35, 0.2)), Vector3(9, 2.2, -18))
	var sail := PrismMesh.new(); sail.size = Vector3(2.2, 3.2, 0.03)
	add(sail, mat(Color(0.98, 0.95, 0.88)), Vector3(9.9, 2.4, -18), Vector3(0, 20, 0))
	var sunm := SphereMesh.new(); sunm.radius = 4.0; sunm.height = 8.0
	add(sunm, mat(Color(1, 0.9, 0.5), 1.0, 2.0), Vector3(25, 18, -70))
	_dust()


# ================================================================ REINO SUBMARINO
func _underwater() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 21
	var corals := [Color(0.95, 0.35, 0.45), Color(1.0, 0.6, 0.2), Color(0.75, 0.3, 0.85), Color(0.95, 0.85, 0.3)]
	for i in 26:
		var x := rng.randf_range(-24, 24)
		var z := rng.randf_range(-16, -4.5)
		var root := Node3D.new(); root.position = Vector3(x, 0, z); add_child(root)
		var col: Color = corals[i % corals.size()]
		for k in 5:
			var c := CylinderMesh.new(); c.top_radius = 0.06; c.bottom_radius = 0.12; c.height = rng.randf_range(0.6, 1.6); c.radial_segments = 6
			add(c, mat(col, 0.6, 0.25), Vector3(rng.randf_range(-0.3, 0.3), c.height * 0.5, rng.randf_range(-0.3, 0.3)), Vector3(rng.randf_range(-30, 30), 0, rng.randf_range(-30, 30)), Vector3.ONE, root)
	# algas que balançam
	for i in 30:
		var root := Node3D.new(); root.position = Vector3(rng.randf_range(-22, 22), 0, rng.randf_range(-14, -4)); add_child(root)
		var h := rng.randf_range(1.5, 4.0)
		var b := BoxMesh.new(); b.size = Vector3(0.18, h, 0.04)
		add(b, mat(Color(0.15, 0.6, 0.3)), Vector3(0, h * 0.5, 0), Vector3.ZERO, Vector3.ONE, root)
		root.set_meta("ph", rng.randf() * TAU)
		floaters.append(root)
	# palácio de conchas ao fundo
	var shell := mat(Color(0.95, 0.85, 0.8), 0.35)
	var dome := SphereMesh.new(); dome.radius = 5.0; dome.height = 6.0
	add(dome, shell, Vector3(0, 0, -24))
	for s in [-1.0, 1.0]:
		var tw := CylinderMesh.new(); tw.top_radius = 0.4; tw.bottom_radius = 1.2; tw.height = 9.0
		add(tw, shell, Vector3(s * 6.5, 4.5, -23))
		var top := SphereMesh.new(); top.radius = 0.9; top.height = 1.8
		add(top, mat(Color(1, 0.85, 0.3), 0.3, 0.6), Vector3(s * 6.5, 9.2, -23))
	# baú do tesouro
	var chest := BoxMesh.new(); chest.size = Vector3(1.2, 0.7, 0.8)
	add(chest, mat(Color(0.5, 0.3, 0.12)), Vector3(-8, 0.35, -6))
	var gold := SphereMesh.new(); gold.radius = 0.35; gold.height = 0.4
	add(gold, mat(Color(1, 0.8, 0.2), 0.2, 0.8), Vector3(-8, 0.75, -6))
	# peixes
	var fcols := [Color(1, 0.55, 0.1), Color(0.3, 0.8, 1.0), Color(1, 0.9, 0.2), Color(0.9, 0.3, 0.6)]
	for i in 14:
		var f := Node3D.new(); add_child(f)
		var body := SphereMesh.new(); body.radius = 0.25; body.height = 0.4
		var fm := mat(fcols[i % fcols.size()], 0.4, 0.2)
		add(body, fm, Vector3.ZERO, Vector3.ZERO, Vector3(1.6, 1, 0.6), f)
		var tail := PrismMesh.new(); tail.size = Vector3(0.35, 0.35, 0.05)
		add(tail, fm, Vector3(-0.45, 0, 0), Vector3(0, 0, 90), Vector3.ONE, f)
		f.set_meta("y", rng.randf_range(1.5, 6.0)); f.set_meta("z", rng.randf_range(-14, -4)); f.set_meta("sp", rng.randf_range(1.0, 3.0) * (1 if i % 2 == 0 else -1)); f.set_meta("x", rng.randf_range(-25, 25))
		fish.append(f)
	# bolhas
	var bm := mat(Color(0.8, 0.95, 1.0), 0.1, 0.4)
	for i in 40:
		var b := SphereMesh.new(); b.radius = rng.randf_range(0.04, 0.12); b.height = b.radius * 2
		var n := add(b, bm, Vector3(rng.randf_range(-15, 15), rng.randf_range(0, 8), rng.randf_range(-10, 1)))
		bubbles.append(n)
	# raios de luz
	var ray := mat(Color(0.7, 0.95, 1.0), 1.0, 0.0)
	ray.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ray.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ray.albedo_color = Color(0.7, 0.95, 1.0, 0.07)
	ray.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 7:
		var r := BoxMesh.new(); r.size = Vector3(1.5, 30, 0.05)
		add(r, ray, Vector3(-18 + i * 6, 10, -10), Vector3(0, rng.randf_range(-20, 20), 20))


# ================================================================ ILHA DAS NUVENS
func _cloud(pos: Vector3, s: float, parent: Node3D = null) -> Node3D:
	var root := Node3D.new(); root.position = pos
	(parent if parent else self).add_child(root)
	var cm := mat(Color(1, 1, 1), 1.0, 0.15)
	for k in 5:
		var sp := SphereMesh.new(); sp.radius = s * (0.6 + (k % 3) * 0.2); sp.height = sp.radius * 1.6
		add(sp, cm, Vector3((k - 2) * s * 0.7, sin(k * 1.7) * s * 0.2, cos(k * 2.3) * s * 0.3), Vector3.ZERO, Vector3.ONE, root)
	return root


func _clouds_world() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 33
	for i in 24:
		var c := _cloud(Vector3(rng.randf_range(-40, 40), rng.randf_range(-6, 14), rng.randf_range(-40, -8)), rng.randf_range(1.0, 3.0))
		c.set_meta("ph", rng.randf() * TAU)
		floaters.append(c)
	# ilhas flutuantes com árvores e castelinho
	for i in 5:
		var isl := Node3D.new(); isl.position = Vector3(-24 + i * 12 + rng.randf_range(-2, 2), rng.randf_range(3, 9), -20 - rng.randf_range(0, 10)); add_child(isl)
		var rock := CylinderMesh.new(); rock.top_radius = 2.2; rock.bottom_radius = 0.3; rock.height = 2.6; rock.radial_segments = 8
		add(rock, mat(Color(0.55, 0.42, 0.35)), Vector3(0, -1.3, 0), Vector3.ZERO, Vector3.ONE, isl)
		var grass := CylinderMesh.new(); grass.top_radius = 2.25; grass.bottom_radius = 2.25; grass.height = 0.3
		add(grass, mat(Color(0.35, 0.75, 0.35)), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, isl)
		var tree := SphereMesh.new(); tree.radius = 0.8; tree.height = 1.4
		add(tree, mat(Color(0.25, 0.65, 0.3)), Vector3(0.6, 1.2, 0), Vector3.ZERO, Vector3.ONE, isl)
		var tk := CylinderMesh.new(); tk.top_radius = 0.12; tk.bottom_radius = 0.15; tk.height = 0.8
		add(tk, mat(Color(0.5, 0.35, 0.2)), Vector3(0.6, 0.5, 0), Vector3.ZERO, Vector3.ONE, isl)
		isl.set_meta("ph", rng.randf() * TAU)
		floaters.append(isl)
	# arco-íris
	var cols := [Color(1, 0.2, 0.2), Color(1, 0.6, 0.1), Color(1, 0.95, 0.2), Color(0.3, 0.85, 0.3), Color(0.25, 0.5, 1.0), Color(0.6, 0.3, 0.9)]
	for i in cols.size():
		var tor := TorusMesh.new(); tor.inner_radius = 18.0 - i * 0.6; tor.outer_radius = 18.6 - i * 0.6; tor.rings = 48; tor.ring_segments = 6
		var mt := mat(cols[i], 1.0, 0.6)
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.albedo_color = Color(cols[i], 0.55)
		add(tor, mt, Vector3(6, -4, -45), Vector3(90, 0, 0))
	# nuvens da plataforma
	for x in range(-18, 19, 4):
		_cloud(Vector3(x, -0.4, 5.5), 1.2)
		_cloud(Vector3(x + 2, -0.3, -7.5), 1.4)
	# pássaros (gaivotas)
	for i in 8:
		var b := Node3D.new(); add_child(b)
		for s in [-1.0, 1.0]:
			var w := BoxMesh.new(); w.size = Vector3(0.5, 0.03, 0.15)
			add(w, mat(Color(0.95, 0.95, 0.95)), Vector3(s * 0.25, 0, 0), Vector3(0, 0, s * 15.0), Vector3.ONE, b)
		b.set_meta("y", rng.randf_range(4, 10)); b.set_meta("z", rng.randf_range(-20, -8)); b.set_meta("sp", rng.randf_range(2, 4)); b.set_meta("x", rng.randf_range(-25, 25))
		fish.append(b)


# ================================================================ TORRE DO CARCARÁ
func _tower_world() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 44
	var stone := mat(Color(0.38, 0.33, 0.38))
	var dark := mat(Color(0.2, 0.17, 0.22))
	# torre gigante ao fundo com o Sino Sagrado no alto
	var tw := CylinderMesh.new(); tw.top_radius = 3.0; tw.bottom_radius = 4.5; tw.height = 40; tw.radial_segments = 10
	add(tw, stone, Vector3(0, -5, -22))
	var crown := CylinderMesh.new(); crown.top_radius = 4.2; crown.bottom_radius = 3.0; crown.height = 3.0; crown.radial_segments = 10
	add(crown, dark, Vector3(0, 16, -22))
	var bell := CylinderMesh.new(); bell.top_radius = 0.6; bell.bottom_radius = 1.4; bell.height = 1.8; bell.radial_segments = 16
	add(bell, mat(Color(1, 0.8, 0.25), 0.25, 1.2), Vector3(0, 19, -22))
	var glow := OmniLight3D.new(); glow.position = Vector3(0, 19, -20); glow.light_color = Color(1, 0.8, 0.4); glow.light_energy = 3.0; glow.omni_range = 12
	add_child(glow)
	# ameias da plataforma
	for x in range(-18, 19, 3):
		var b := BoxMesh.new(); b.size = Vector3(1.4, 1.4, 1.0)
		add(b, stone, Vector3(x, 0.7, -5.5))
	for s in [-1.0, 1.0]:
		var p := CylinderMesh.new(); p.top_radius = 0.35; p.bottom_radius = 0.45; p.height = 5.0
		add(p, stone, Vector3(s * 10, 2.5, -4.5))
		var fire := SphereMesh.new(); fire.radius = 0.4; fire.height = 0.9
		var fm := mat(Color(1, 0.5, 0.1), 1.0, 2.5)
		var f := add(fire, fm, Vector3(s * 10, 5.3, -4.5))
		floaters.append(f)
		var ol := OmniLight3D.new(); ol.position = Vector3(s * 10, 5.6, -4); ol.light_color = Color(1, 0.55, 0.2); ol.light_energy = 2.0; ol.omni_range = 9
		add_child(ol)
	for i in 18:
		var c := _cloud(Vector3(rng.randf_range(-40, 40), rng.randf_range(-8, 12), rng.randf_range(-45, -12)), rng.randf_range(1.5, 3.5))
		for mi in c.get_children():
			(mi as MeshInstance3D).material_override = mat(Color(0.35, 0.3, 0.45))
		c.set_meta("ph", rng.randf() * TAU)
		floaters.append(c)
	flash_light = OmniLight3D.new(); flash_light.position = Vector3(0, 20, -5); flash_light.omni_range = 60; flash_light.light_energy = 0.0
	flash_light.light_color = Color(0.85, 0.85, 1.0)
	add_child(flash_light)


# ================================================================ SELVA
func _tree(pos: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var tr := CylinderMesh.new(); tr.top_radius = 0.25; tr.bottom_radius = 0.45; tr.height = h; tr.radial_segments = 8
	add(tr, mat(Color(0.4, 0.27, 0.16)), pos + Vector3(0, h * 0.5, 0))
	var greens := [Color(0.18, 0.5, 0.2), Color(0.25, 0.6, 0.22), Color(0.14, 0.42, 0.2)]
	for k in 4:
		var c := SphereMesh.new(); c.radius = rng.randf_range(1.2, 2.0); c.height = c.radius * 1.6
		add(c, mat(greens[k % 3]), pos + Vector3(rng.randf_range(-1.2, 1.2), h + rng.randf_range(-0.4, 0.8), rng.randf_range(-0.8, 0.8)))


func _jungle() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 31
	for i in 26:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(6.0, 30.0)
		var z := -rng.randf_range(5.0, 26.0)
		_tree(Vector3(x, 0, z), rng.randf_range(4.0, 8.0), rng)
	for i in 10:
		_tree(Vector3(rng.randf_range(-25, 25), 0, -rng.randf_range(18, 32)), rng.randf_range(7.0, 11.0), rng)
	# arbustos, flores e cipós
	for i in 30:
		var b := SphereMesh.new(); b.radius = rng.randf_range(0.4, 0.9); b.height = b.radius * 1.3
		add(b, mat(Color(0.2, 0.55, 0.22)), Vector3(rng.randf_range(-20, 20), 0.2, -rng.randf_range(4.5, 9)))
	for i in 18:
		var f := SphereMesh.new(); f.radius = 0.14; f.height = 0.28
		add(f, mat([Color(1, 0.3, 0.4), Color(1, 0.85, 0.2), Color(0.8, 0.4, 1.0)][i % 3], 0.6, 0.4), Vector3(rng.randf_range(-18, 18), 0.5, -rng.randf_range(4.5, 8)))
	for i in 8:
		var v := CylinderMesh.new(); v.top_radius = 0.04; v.bottom_radius = 0.04; v.height = rng.randf_range(2.5, 4.5)
		var vn := add(v, mat(Color(0.2, 0.45, 0.15)), Vector3(rng.randf_range(-14, 14), 6.0 - v.height * 0.5, -rng.randf_range(6, 12)))
		vn.set_meta("ph", rng.randf() * TAU)
	# lago com cachoeira
	var lake := CylinderMesh.new(); lake.top_radius = 6.0; lake.bottom_radius = 6.0; lake.height = 0.05
	add(lake, mat(Color(0.15, 0.5, 0.6), 0.1), Vector3(-12, 0.04, -16), Vector3.ZERO, Vector3(1.6, 1, 0.7))
	var fall := BoxMesh.new(); fall.size = Vector3(3.0, 9.0, 0.2)
	add(fall, mat(Color(0.7, 0.9, 1.0), 0.2, 0.6), Vector3(-13, 4.5, -21))
	var rock := CylinderMesh.new(); rock.top_radius = 3.0; rock.bottom_radius = 5.0; rock.height = 10.0; rock.radial_segments = 7
	add(rock, mat(Color(0.4, 0.42, 0.38)), Vector3(-17.5, 5, -22)); add(rock, mat(Color(0.38, 0.4, 0.36)), Vector3(-8.5, 5, -22.5))
	# vaga-lumes
	var p := CPUParticles3D.new()
	p.amount = 50; p.lifetime = 5.0; p.preprocess = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(16, 2.5, 5)
	p.position = Vector3(0, 2.5, -5); p.gravity = Vector3.ZERO; p.initial_velocity_min = 0.1; p.initial_velocity_max = 0.4; p.spread = 180
	var q := SphereMesh.new(); q.radius = 0.04; q.height = 0.08
	q.material = mat(Color(0.9, 1.0, 0.4), 0.5, 3.0)
	p.mesh = q
	add_child(p)


# ================================================================ ARRAIAL DE SÃO JOÃO (noite)
func _saojoao() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 24
	# fogueira
	for k in 6:
		var lg := CylinderMesh.new(); lg.top_radius = 0.12; lg.bottom_radius = 0.12; lg.height = 1.8
		add(lg, mat(Color(0.4, 0.25, 0.12)), Vector3(0, 0.45, -6.5), Vector3(70, k * 30.0, 0))
	for k in 3:
		var fl := SphereMesh.new(); fl.radius = 0.5 - k * 0.12; fl.height = 1.4 - k * 0.3
		var f := add(fl, mat([Color(1, 0.35, 0.05), Color(1, 0.6, 0.1), Color(1, 0.9, 0.4)][k], 1.0, 3.0), Vector3(0, 0.8 + k * 0.25, -6.5))
		floaters.append(f)
	var fire := OmniLight3D.new(); fire.position = Vector3(0, 1.5, -5.5); fire.light_color = Color(1, 0.6, 0.25); fire.light_energy = 3.5; fire.omni_range = 14
	add_child(fire)
	# lanternas e balões de São João no céu
	for i in 14:
		var b := SphereMesh.new(); b.radius = 0.45; b.height = 1.1
		var bn := add(b, mat([Color(1, 0.4, 0.2), Color(1, 0.8, 0.3), Color(1, 0.3, 0.5)][i % 3], 0.6, 2.2), Vector3(rng.randf_range(-26, 26), rng.randf_range(7, 16), -rng.randf_range(14, 34)))
		bn.set_meta("ph", rng.randf() * TAU)
		floaters.append(bn)
	# lua e estrelas
	var moon := SphereMesh.new(); moon.radius = 3.0; moon.height = 6.0
	add(moon, mat(Color(1, 0.97, 0.85), 1.0, 2.0), Vector3(-25, 22, -70))
	for i in 60:
		var st := SphereMesh.new(); st.radius = 0.12; st.height = 0.24
		add(st, mat(Color(1, 1, 1), 1.0, 3.0), Vector3(rng.randf_range(-70, 70), rng.randf_range(15, 40), -75))


# ================================================================ DESERTO DOS MANDACARUS
func _desert() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 52
	for i in 14:
		var d := SphereMesh.new(); d.radius = rng.randf_range(6, 12); d.height = d.radius * 0.7
		add(d, mat([Color(0.88, 0.55, 0.3), Color(0.8, 0.48, 0.26)][i % 2], 1.0), Vector3(rng.randf_range(-55, 55), -d.height * 0.25, -rng.randf_range(22, 50)))
	for i in 28:
		var side := -1.0 if i % 2 == 0 else 1.0
		_cactus(Vector3(side * rng.randf_range(5, 28), 0, -rng.randf_range(4.8, 22)), rng.randf_range(1.6, 4.0))
	# pedras e caveira de boi
	for i in 10:
		var r := SphereMesh.new(); r.radius = rng.randf_range(0.3, 0.9); r.height = r.radius * 1.2
		add(r, mat(Color(0.55, 0.38, 0.28)), Vector3(rng.randf_range(-18, 18), 0.15, -rng.randf_range(4.6, 10)))
	var skull := SphereMesh.new(); skull.radius = 0.35; skull.height = 0.5
	add(skull, mat(Color(0.95, 0.92, 0.85)), Vector3(6.5, 0.25, -5.2))
	for s in [-1.0, 1.0]:
		var hn := CylinderMesh.new(); hn.top_radius = 0.02; hn.bottom_radius = 0.07; hn.height = 0.6
		add(hn, mat(Color(0.95, 0.92, 0.85)), Vector3(6.5 + s * 0.4, 0.35, -5.2), Vector3(0, 0, -s * 70))
	var sunm := SphereMesh.new(); sunm.radius = 7.0; sunm.height = 14.0
	add(sunm, mat(Color(1, 0.55, 0.25), 1.0, 2.0), Vector3(10, 9, -80))
	_dust(); _tumbleweed()


# ================================================================ PALCO DO ROCK
func _stage() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 77
	var black := mat(Color(0.08, 0.08, 0.1))
	var stage := BoxMesh.new(); stage.size = Vector3(26, 1.2, 8)
	add(stage, black, Vector3(0, 0.6, -14))
	var back := BoxMesh.new(); back.size = Vector3(26, 10, 0.4)
	add(back, mat(Color(0.12, 0.05, 0.18)), Vector3(0, 5, -18))
	# telão com cores
	var screen := BoxMesh.new(); screen.size = Vector3(12, 5, 0.2)
	add(screen, mat(Color(0.9, 0.2, 0.6), 0.5, 1.5), Vector3(0, 6.5, -17.7))
	# caixas de som
	for s in [-1.0, 1.0]:
		for k in 3:
			var sp := BoxMesh.new(); sp.size = Vector3(2.2, 1.8, 1.4)
			add(sp, black, Vector3(s * 11, 2.1 + k * 1.85, -14))
			var cone := CylinderMesh.new(); cone.top_radius = 0.6; cone.bottom_radius = 0.6; cone.height = 0.05
			add(cone, mat(Color(0.25, 0.25, 0.3), 0.3, 0.3), Vector3(s * 11, 2.1 + k * 1.85, -13.28), Vector3(90, 0, 0))
	# treliça de luzes e holofotes coloridos
	var truss := BoxMesh.new(); truss.size = Vector3(28, 0.4, 0.4)
	add(truss, mat(Color(0.6, 0.6, 0.65), 0.3), Vector3(0, 10, -12))
	var cols := [Color(1, 0.2, 0.3), Color(0.2, 0.5, 1), Color(0.3, 1, 0.4), Color(1, 0.8, 0.2), Color(0.8, 0.3, 1)]
	for i in 5:
		var x := -10.0 + i * 5.0
		var sl := SpotLight3D.new()
		sl.position = Vector3(x, 9.8, -11); sl.light_color = cols[i]; sl.light_energy = 6.0
		sl.spot_range = 22; sl.spot_angle = 22
		sl.rotation_degrees = Vector3(-60, 0, (x) * -2.0)
		add_child(sl)
		var bulb := SphereMesh.new(); bulb.radius = 0.25; bulb.height = 0.5
		add(bulb, mat(cols[i], 0.5, 3.0), Vector3(x, 9.6, -11.8))
	# guitarra e bateria no palco
	var drum := CylinderMesh.new(); drum.top_radius = 0.8; drum.bottom_radius = 0.8; drum.height = 0.7
	add(drum, mat(Color(0.8, 0.1, 0.15)), Vector3(0, 1.55, -15.5), Vector3(90, 0, 0))
	for s in [-1.0, 1.0]:
		var cy := CylinderMesh.new(); cy.top_radius = 0.5; cy.bottom_radius = 0.5; cy.height = 0.03
		add(cy, mat(Color(1, 0.8, 0.3), 0.2, 0.5), Vector3(s * 1.4, 2.6, -15.3))
	# fumaça
	var p := CPUParticles3D.new()
	p.amount = 30; p.lifetime = 6.0; p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(12, 0.3, 2)
	p.position = Vector3(0, 1.4, -13); p.gravity = Vector3(0, 0.15, 0); p.initial_velocity_min = 0.1; p.initial_velocity_max = 0.3
	var q := SphereMesh.new(); q.radius = 0.8; q.height = 1.6
	var qm := mat(Color(0.7, 0.6, 0.85)); qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; qm.albedo_color.a = 0.15
	q.material = qm; p.mesh = q
	add_child(p)


func _update_worlds(delta: float) -> void:
	for f in floaters:
		if not is_instance_valid(f): continue
		var ph: float = f.get_meta("ph", 0.0)
		if theme == "submarino":
			f.rotation_degrees.z = sin(t * 1.2 + ph) * 12.0
		elif theme == "praia":
			f.rotation_degrees.x = sin(t * 0.8 + f.position.x) * 2.0
		elif f.has_meta("ph"):
			f.position.y += sin(t * 0.6 + ph) * delta * 0.25
		else:
			f.scale = Vector3.ONE * (1.0 + sin(t * 12.0 + f.position.x) * 0.12)
	for f in fish:
		var x: float = f.get_meta("x") + f.get_meta("sp") * delta
		if x > 28: x = -28
		if x < -28: x = 28
		f.set_meta("x", x)
		f.position = Vector3(x, f.get_meta("y") + sin(t * 2.0 + x) * 0.2, f.get_meta("z"))
		f.rotation_degrees.y = 0.0 if f.get_meta("sp") > 0 else 180.0
		if theme == "nuvens":
			for w in f.get_children():
				w.rotation_degrees.z = signf(w.position.x) * (15.0 + sin(t * 10.0) * 25.0)
	for b in bubbles:
		b.position.y += delta * 1.2
		b.position.x += sin(t * 2.0 + b.position.y) * delta * 0.2
		if b.position.y > 9:
			b.position.y = 0
	if flash_light:
		lightning_t -= delta
		if lightning_t <= 0:
			lightning_t = randf_range(2.5, 6.0)
			flash_light.light_energy = 6.0
			Sfx.play("thunder", 0.6, 0.35)
		flash_light.light_energy = maxf(0.0, flash_light.light_energy - delta * 20.0)


# ================================================================ mundos realistas
## Mundo feito em 3D de verdade no Blender (tools/realista/): fundo e meio em imagem renderizada,
## chão com textura de verdade, névoa, bichos de fundo e efeitos no chão. Leve no celular:
## 2 imagens + 3 texturas de chão + poucas partículas.
const REAL_DIR := "res://assets/mundos/"

func _mundo_real() -> void:
	var T: Dictionary = THEMES[theme]
	chao_fx = String(T.get("chao_fx", ""))
	# fundo (céu, mata, templo) e meio (colunas, pedras, árvores), na mesma câmera da luta
	for layer in [["far", Vector3(0, 15.75, -52), Vector2(140, 52.5), "jpg"], ["mid", Vector3(0, 10.95, -21), Vector2(72, 22.5), "png"]]:
		var path := REAL_DIR + "%s_%s.%s" % [theme, layer[0], layer[3]]
		if not ResourceLoader.exists(path):
			continue
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = load(path)
		m.disable_fog = true
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if layer[0] == "mid":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		var q := QuadMesh.new(); q.size = layer[2]
		var mi := add(q, m, layer[1])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# chão: vai até o pé do fundo (z = -52), onde a imagem continua o mesmo chão
	var pm := PlaneMesh.new(); pm.size = Vector2(120, 72)
	chao_real = ShaderMaterial.new()
	chao_real.shader = preload("res://shaders/ground_real.gdshader")
	chao_real.set_shader_parameter("tex_cor", load(REAL_DIR + theme + "_chao_cor.png"))
	chao_real.set_shader_parameter("tex_normal", load(REAL_DIR + theme + "_chao_normal.png"))
	chao_real.set_shader_parameter("tex_brilho", load(REAL_DIR + theme + "_chao_brilho.png"))
	var hz: Color = T.haze
	chao_real.set_shader_parameter("haze_color", Vector3(hz.r, hz.g, hz.b))
	var ti: Color = T.get("chao_tint", Color.WHITE)
	chao_real.set_shader_parameter("tint", Vector3(ti.r, ti.g, ti.b))
	chao_real.set_shader_parameter("ripples", 1.0 if chao_fx == "water_ripple" else 0.0)
	if T.get("climas", []).has("chuva") or T.get("climas", []).has("tempestade"):
		chao_real.set_shader_parameter("ripples", 1.6)
	chao_real.set_shader_parameter("wet", float(T.get("wet", 1.0)))
	chao_real.set_shader_parameter("tile", float(T.get("tile", 6.0)))
	add(pm, chao_real, Vector3(0, 0, -16))
	# respingos de água nos passos (um emissor por lutador)
	for k in 2:
		respingos.append(_respingo())
	var nevoa_cor: Color = T.fog
	for clima in T.get("climas", []):
		match String(clima):
			"humid_mist":
				_neblina(nevoa_cor, 9, Vector2(-30, -6), 0.16)
			"mist_spray":
				_neblina(nevoa_cor, 8, Vector2(-30, -8), 0.12)
				_borrifo(Vector3(float(T.get("queda_x", 0.0)), 1.0, float(T.get("queda_z", -40.0))))
			"maresia":
				_neblina(nevoa_cor.lightened(0.2), 6, Vector2(-34, -10), 0.1)
			"poeira":
				_neblina(Color(0.75, 0.62, 0.48), 6, Vector2(-30, -6), 0.1)
				_graos(Color(0.8, 0.68, 0.5, 0.55), 70, 1.8)
			"vento":
				_graos(Color(0.9, 0.92, 0.95, 0.35), 40, 3.0)
			"fumaca":
				_neblina(Color(0.28, 0.26, 0.25), 8, Vector2(-34, -8), 0.18)
			"brasas":
				_brasas()
			"neve":
				_particulas("floco")
			"gotas":
				_rain_gotas()
			"chuva":
				_rain()
			"tempestade":
				_rain()
				flash_light = OmniLight3D.new(); flash_light.position = Vector3(0, 20, -8); flash_light.omni_range = 80; flash_light.light_energy = 0.0
				flash_light.light_color = Color(0.8, 0.85, 1.0)
				add_child(flash_light)
	if T.has("queda"):
		_queda_animada(T.queda)
	passaros_som = String(T.get("bichos", "")) if SONS_BICHOS.has(String(T.get("bichos", ""))) else ""
	match String(T.get("bichos", "")):
		"passaros":
			_passaros(7, Color(0.75, 0.78, 0.8), 5.0)
		"gaivotas":
			_passaros(6, Color(1.3, 1.3, 1.3), 4.0)
		"morcegos":
			_passaros(9, Color(0.25, 0.22, 0.22), 8.0)
	_macacos(int(MACACOS.get(theme, 0)))


## faixas de água descendo por cima da cachoeira do fundo (a imagem é parada; isto dá o movimento)
func _queda_animada(q: Array) -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float t_now = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 uv = UV;
	float edge = smoothstep(0.0, 0.18, uv.x) * smoothstep(1.0, 0.82, uv.x) * smoothstep(1.0, 0.9, uv.y);
	float a = vn(vec2(uv.x * 26.0, uv.y * 3.0 - t_now * 2.6)) * 0.6 + vn(vec2(uv.x * 60.0, uv.y * 7.0 - t_now * 4.1)) * 0.4;
	a = smoothstep(0.55, 0.95, a) * edge;
	ALBEDO = vec3(0.85, 0.9, 0.95) * a * 0.55;
}"""
	var m := ShaderMaterial.new(); m.shader = sh
	var qm := QuadMesh.new(); qm.size = Vector2(float(q[3]), float(q[2]) - float(q[1]))
	var mi := add(qm, m, Vector3(float(q[0]), (float(q[1]) + float(q[2])) * 0.5, -51.8))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	queda_mat = m


func _textura_nevoa() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 0.55))
	var gt := GradientTexture2D.new()
	gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128; gt.height = 128
	return gt


## nuvens baixas de neblina passando devagar atrás dos lutadores
func _neblina(cor: Color, n: int, faixa_z: Vector2, alfa: float) -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(14, 5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _textura_nevoa()
	m.albedo_color = Color(cor.r * 1.15, cor.g * 1.15, cor.b * 1.15, alfa)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.disable_receive_shadows = true
	q.material = m
	p.mesh = q
	p.amount = n
	p.lifetime = 40.0
	p.preprocess = 40.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(45, 1.0, (faixa_z.y - faixa_z.x) * 0.5)
	p.position = Vector3(-10, 1.6, (faixa_z.x + faixa_z.y) * 0.5)
	p.direction = Vector3(1, 0, 0); p.spread = 5.0
	p.initial_velocity_min = 0.25; p.initial_velocity_max = 0.6
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.8; p.scale_amount_max = 1.6
	var cr := Gradient.new()
	cr.set_color(0, Color(1, 1, 1, 0)); cr.set_color(1, Color(1, 1, 1, 0))
	cr.add_point(0.2, Color(1, 1, 1, 1)); cr.add_point(0.8, Color(1, 1, 1, 1))
	p.color_ramp = cr
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


## borrifo da cachoeira: névoa fina subindo do pé da queda d'água
func _borrifo(onde: Vector3) -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(5, 5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _textura_nevoa()
	m.albedo_color = Color(0.9, 0.95, 1.0, 0.22)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	p.amount = 18
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(4, 0.5, 1)
	p.position = onde
	p.direction = Vector3(0, 1, 0.3); p.spread = 35.0
	p.initial_velocity_min = 1.0; p.initial_velocity_max = 2.4
	p.gravity = Vector3(0.15, 0.05, 0)
	p.scale_amount_min = 0.7; p.scale_amount_max = 2.2
	var cr := Gradient.new()
	cr.set_color(0, Color(1, 1, 1, 0)); cr.set_color(1, Color(1, 1, 1, 0))
	cr.add_point(0.25, Color(1, 1, 1, 1))
	p.color_ramp = cr
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


func _respingo() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.05, 0.05)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _textura_nevoa()
	match chao_fx:
		"poeira":
			m.albedo_color = Color(0.62, 0.55, 0.45, 0.6)
		"neve":
			m.albedo_color = Color(0.95, 0.97, 1.0, 0.85)
		"brasa":
			m.albedo_color = Color(1.0, 0.55, 0.15, 0.9)
		_:
			m.albedo_color = Color(0.85, 0.92, 1.0, 0.75)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	p.amount = 16
	p.lifetime = 0.55
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.12
	p.direction = Vector3(0, 1, 0); p.spread = 55.0
	p.initial_velocity_min = 1.0; p.initial_velocity_max = 2.2
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.6; p.scale_amount_max = 1.4
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


## 5.10.36: macacos de verdade no fundo dos mundos da selva (figurantes do cenário, não são lutadores).
## Folha de 8 quadros feita no Blender (tools/realista/macaco.py): 0-3 andando, 4 sentado, 5 coçando,
## 6 pulando, 7 comendo. Ficam dos lados, atrás da luta; andam de vez em quando e pulam com golpe forte.
const MACACOS := {"ruinas": 3, "cachoeira": 2, "ponte_cipo": 3, "pantano": 2, "raizes": 4, "templo_mata": 3}
const MACACO_QUADRO := 160.0     # pixels de cada quadro
const MACACO_TAM := 1.25         # metros que o quadro mostra
var macacos: Array = []


func _macacos(n: int) -> void:
	var path := REAL_DIR + "macaco.png"
	if n <= 0 or not ResourceLoader.exists(path):
		return
	if Game.settings.get("graphics", "normal") == "leve":
		n = mini(n, 2)
	var tex: Texture2D = load(path)
	var rng := RandomNumberGenerator.new(); rng.randomize()
	for i in n:
		var s := Sprite3D.new()
		s.texture = tex; s.hframes = 8; s.frame = 4
		s.pixel_size = MACACO_TAM / MACACO_QUADRO * rng.randf_range(1.05, 1.2)
		s.offset = Vector2(0, MACACO_QUADRO * 0.5 - MACACO_QUADRO * 0.04)   # o chão do desenho fica no chão do mundo
		s.shaded = false
		s.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.modulate = Color(0.74, 0.68, 0.62)   # pelo mais escuro e quente, como a luz da mata
		add_child(s)
		var lado := -1.0 if i % 2 == 0 else 1.0
		var x := lado * rng.randf_range(4.0, 11.0)
		macacos.append({"s": s, "x": x, "y": 0.0, "z": -7.5 - float(i % 4) * 1.4 - rng.randf_range(0.0, 0.6), "st": "senta", "t": rng.randf_range(2.0, 9.0),
			"gesto": 0.0, "q": 4, "alvo": x, "vx": 0.0, "vy": 0.0, "dir": -signf(x)})


func _macaco_pula(m: Dictionary) -> void:
	m.st = "pula"; m.vy = randf_range(3.2, 4.2)
	m.vx = signf(m.x) * randf_range(1.5, 2.6)   # pula para longe da luta
	m.dir = signf(m.vx)


func _update_macacos(dt: float) -> void:
	for m in macacos:
		var s: Sprite3D = m.s
		m.t -= dt
		match String(m.st):
			"senta":
				m.q = 4
				if m.gesto > 0.0:
					m.gesto -= dt
					m.q = 5 if int(m.get("g", 5)) == 5 else 7
				elif randf() < dt * 0.25:
					m.gesto = randf_range(1.2, 2.5); m["g"] = 5 if randf() < 0.5 else 7
				m.dir = -signf(m.x)   # sentado, olha para a luta
				if m.t <= 0.0:
					# vai para outro lugar do mesmo lado
					m.alvo = signf(m.x) * randf_range(4.0, 12.0)
					m.st = "anda"; m.dir = signf(m.alvo - m.x)
			"anda":
				var passo: float = 1.3 * dt * float(m.dir)
				m.x += passo
				m.q = int(t * 7.0 + absf(m.x)) % 4
				if (m.alvo - m.x) * m.dir <= 0.0:
					m.st = "senta"; m.t = randf_range(5.0, 14.0)
			"pula":
				m.vy -= 9.8 * dt
				m.y += m.vy * dt
				m.x = clampf(m.x + m.vx * dt, -15.0, 15.0)
				m.q = 6
				if m.y <= 0.0 and m.vy < 0.0:
					m.y = 0.0; m.st = "senta"; m.t = randf_range(3.0, 8.0)
		if absf(m.x) < 3.5:
			m.x = signf(m.x if m.x != 0.0 else 1.0) * 3.5   # nunca entra no meio, atrás da luta
		s.frame = int(m.q)
		s.flip_h = m.dir < 0.0
		s.position = Vector3(m.x, m.y, m.z)


## bando de pássaros cruzando o céu de vez em quando (folha de 4 quadros do bater de asas)
func _passaros(n: int, cor := Color(0.75, 0.78, 0.8), vel := 5.0) -> void:
	var path := REAL_DIR + "passaro.png"
	if n <= 0 or not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path)
	for i in n:
		var s := Sprite3D.new()
		s.texture = tex; s.hframes = 4
		s.pixel_size = 0.012
		s.shaded = false
		s.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.modulate = cor
		add_child(s)
		passaros.append({"s": s, "x": -70.0 - i * 3.0 - randf() * 4.0, "y": 13.0 + randf() * 4.0 + i * 0.4,
			"z": -44.0 - randf() * 4.0, "v": vel * randf_range(0.85, 1.15), "ph": randf() * 4.0, "dy": randf() * 1.5})


## toca um piado de tempos em tempos enquanto algum pássaro do bando aparece no céu (não toca com a luta pausada)
func _piar(dt: float) -> void:
	if passaros_som == "" or passaros.is_empty():
		return
	var f := get_parent()
	if f and "paused" in f and f.paused:
		return
	if not passaros.any(func(b): return b.s.visible):
		return
	piado_t -= dt
	if piado_t > 0.0:
		return
	var lst: Array = SONS_BICHOS[passaros_som]
	var r := piado_rng
	Sfx.ambiente(lst[r.randi() % lst.size()], r.randf_range(0.9, 1.12), float(PIADO_VOL[passaros_som]) * r.randf_range(0.75, 1.0))
	piados += 1
	piado_t = r.randf_range(1.4, 3.6) if passaros_som == "passaros" else r.randf_range(2.4, 5.5)


func _update_real(dt: float) -> void:
	_update_macacos(dt)
	# contra-luz que mexe devagar (sol passando entre as folhas)
	if rim_light:
		var base: float = float(THEMES[theme].get("rim_e", 0.55))
		rim_light.light_energy = base * (0.85 + 0.15 * sin(t * 0.7) + 0.1 * sin(t * 1.9 + 1.3))
	# bando de pássaros: cruza o céu e volta depois de um tempo
	var reinicia := not passaros.is_empty() and passaros.all(func(b): return b.x > 75.0)
	for b in passaros:
		if reinicia:
			b.x -= 150.0 + randf() * 60.0
		b.x += b.v * dt
		var s: Sprite3D = b.s
		s.visible = b.x > -72.0 and b.x < 72.0
		s.position = Vector3(b.x, b.y + sin(t * 0.8 + b.ph) * 0.6 + b.dy, b.z)
		s.frame = int((t + b.ph) * 9.0) % 4
	_piar(dt)
	if queda_mat:
		queda_mat.set_shader_parameter("t_now", t)
	if not chao_real:
		return
	chao_real.set_shader_parameter("t_now", t)
	var f := get_parent()
	if f == null or not ("p1" in f):
		return
	var lut := [f.p1, f.p2]
	for k in 2:
		var ft = lut[k]
		if ft == null:
			continue
		var pp: Dictionary = passo[k]
		var no_chao: bool = ft.pos.y < 0.06
		var caiu: bool = no_chao and float(pp.y) > 0.5    # aterrissou de um pulo
		var andando: bool = no_chao and absf(ft.vel.x) > 0.9
		if caiu or (andando and t - float(pp.t) > 0.34):
			pp.t = t
			pp.lado = -float(pp.lado)
			var x: float = ft.pos.x + float(pp.lado) * 0.12
			var z: float = 0.1 * float(pp.lado)
			var forca := 1.0 if caiu else 0.55
			chao_real.set_shader_parameter("pe%d" % k, Vector4(x, forca, z, t))
			if caiu:
				# marca molhada/suja no chão onde aterrissou (some devagar)
				chao_real.set_shader_parameter("marca%d" % (n_marca % 2), Vector4(ft.pos.x, 0.0, t, 0.55))
				n_marca += 1
			var rp: CPUParticles3D = respingos[k]
			rp.position = Vector3(x, 0.03, z)
			rp.amount = 26 if caiu else 12
			rp.restart()
			rp.emitting = true
		pp.y = ft.pos.y


## grãos de poeira/areia ou fiapos de vento passando de lado, na frente e atrás dos lutadores
func _graos(cor: Color, n: int, vel: float) -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.05, 0.05)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _textura_nevoa()
	m.albedo_color = cor
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	p.amount = n
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(20, 1.5, 6)
	p.position = Vector3(-6, 1.6, -3)
	p.direction = Vector3(1, 0.05, 0); p.spread = 8.0
	p.initial_velocity_min = vel * 0.7; p.initial_velocity_max = vel * 1.3
	p.gravity = Vector3(0, -0.05, 0)
	p.scale_amount_min = 0.5; p.scale_amount_max = 1.6
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


## brasas subindo do chão (vulcão, lava, floresta queimada)
func _brasas() -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.06, 0.06)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = _textura_nevoa()
	m.albedo_color = Color(1.0, 0.5, 0.15, 1.0)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	p.amount = 60
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 0.2, 7)
	p.position = Vector3(0, 0.1, -4)
	p.direction = Vector3(0.2, 1, 0); p.spread = 25.0
	p.initial_velocity_min = 0.8; p.initial_velocity_max = 2.0
	p.gravity = Vector3(0.3, 0.25, 0)
	p.scale_amount_min = 0.5; p.scale_amount_max = 1.5
	var cr := Gradient.new()
	cr.set_color(0, Color(1, 1, 1, 0)); cr.set_color(1, Color(1, 0.3, 0.1, 0))
	cr.add_point(0.15, Color(1, 0.9, 0.6, 1)); cr.add_point(0.7, Color(1, 0.45, 0.1, 0.8))
	p.color_ramp = cr
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


## gotas pingando do teto da caverna
func _rain_gotas() -> void:
	var p := CPUParticles3D.new()
	p.amount = 24; p.lifetime = 1.2; p.preprocess = 1.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(14, 0.2, 5)
	p.position = Vector3(0, 9, -4); p.direction = Vector3(0, -1, 0); p.spread = 0
	p.gravity = Vector3(0, -20, 0); p.initial_velocity_min = 0.0; p.initial_velocity_max = 0.5
	var q := BoxMesh.new(); q.size = Vector3(0.02, 0.14, 0.02)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.85, 0.92, 1.0, 0.55)
	q.material = m; p.mesh = q
	add_child(p)
