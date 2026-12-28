extends CanvasLayer
## HUD: velocidade, telégrafo, próximo porto, passageiros, caixa e casco.

const PORTOS := [
	{"nome": "Manaus", "z": 0.0},
	{"nome": "Itacoatiara", "z": -900.0},
	{"nome": "Parintins", "z": -2100.0},
	{"nome": "Santarém", "z": -3600.0},
	{"nome": "Belém", "z": -5400.0},
]

var barco: RigidBody3D
var rotulo: Label
var mensagem: Label
var porto_atual: int = 0
var passageiros: int = 0
var caixa: int = 0
var casco: float = 100.0
var atracado_em: int = -1

func _ready() -> void:
	barco = get_tree().get_first_node_in_group("barco")
	rotulo = Label.new()
	rotulo.position = Vector2(18, 14)
	rotulo.add_theme_font_size_override("font_size", 26)
	rotulo.add_theme_color_override("font_shadow_color", Color.BLACK)
	add_child(rotulo)
	mensagem = Label.new()
	mensagem.position = Vector2(18, 120)
	mensagem.add_theme_font_size_override("font_size", 30)
	mensagem.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	mensagem.add_theme_color_override("font_shadow_color", Color.BLACK)
	add_child(mensagem)
	var ajuda := Label.new()
	ajuda.text = "W/S motor · A/D leme · H buzina · C câmera"
	ajuda.position = Vector2(18, 660)
	ajuda.add_theme_font_size_override("font_size", 20)
	add_child(ajuda)

func _process(_delta: float) -> void:
	if barco == null:
		return
	var alvo: Dictionary = PORTOS[mini(porto_atual, PORTOS.size() - 1)]
	var distancia := absf(barco.global_position.z - float(alvo["z"]))
	var velocidade: float = barco.call("velocidade_nos")
	rotulo.text = "Velocidade: %.1f nós   Motor: %d%%\nPróximo porto: %s (%.0f m)\nPassageiros: %d   Caixa: R$ %d   Casco: %d%%" % [
		velocidade, int(round(float(barco.get("telegrafo")) * 100.0)),
		alvo["nome"], distancia, passageiros, caixa, int(casco)]

	# Atracação: perto do pier, devagar, encostado na margem direita
	var perto := distancia < 45.0 and barco.global_position.x > 55.0
	if perto and velocidade < 2.5 and atracado_em != porto_atual:
		atracado_em = porto_atual
		var embarque := 18 + porto_atual * 7
		passageiros += embarque
		var ganho := embarque * 85
		caixa += ganho
		mensagem.text = "Atracou em %s! +%d passageiros, +R$ %d" % [alvo["nome"], embarque, ganho]
		if porto_atual < PORTOS.size() - 1:
			porto_atual += 1
		else:
			mensagem.text = "Chegou a Belém! Viagem completa. Caixa final: R$ %d" % caixa
	elif perto and velocidade >= 2.5:
		mensagem.text = "Reduza a velocidade para atracar em %s" % alvo["nome"]
	elif not perto and atracado_em == porto_atual - 1:
		mensagem.text = ""
