extends Node3D
## Constrói o mundo inicial por código: água, margens com mata e marcadores dos portos.
## Serve de base até o Terrain3D receber o heightmap real da rota (docs/roadmap.md).

const PORTOS := [
	{"nome": "Manaus", "z": 0.0},
	{"nome": "Itacoatiara", "z": -900.0},
	{"nome": "Parintins", "z": -2100.0},
	{"nome": "Santarém", "z": -3600.0},
	{"nome": "Belém", "z": -5400.0},
]

func _ready() -> void:
	_criar_agua()
	_criar_margens()
	_criar_portos()
	_criar_obstaculos()
	var barco := get_tree().get_first_node_in_group("barco")
	if barco:
		_criar_redes(barco)

func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	return m

func _criar_agua() -> void:
	var agua := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(700, 7000)
	agua.mesh = plano
	agua.position = Vector3(0, 0, -2700)
	agua.material_override = _material(Color(0.05, 0.28, 0.34, 1.0))
	add_child(agua)

func _criar_margens() -> void:
	# Duas faixas de terra com mata ao longo do rio (canal de ~260 m de largura)
	for lado in [-1.0, 1.0]:
		var margem := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(420, 14, 7000)
		margem.mesh = caixa
		margem.position = Vector3(lado * 340, 3, -2700)
		margem.material_override = _material(Color(0.08, 0.30, 0.12))
		add_child(margem)

		var corpo := StaticBody3D.new()
		var colisao := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = caixa.size
		colisao.shape = forma
		corpo.add_child(colisao)
		corpo.position = margem.position
		add_child(corpo)

	# Árvores simples espalhadas nas margens
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261227
	for i in 500:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var arvore := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.4
		cone.bottom_radius = rng.randf_range(3.0, 6.0)
		cone.height = rng.randf_range(10.0, 20.0)
		arvore.mesh = cone
		arvore.position = Vector3(
			lado * rng.randf_range(150.0, 520.0),
			10.0 + cone.height * 0.5,
			rng.randf_range(-6100.0, 500.0))
		arvore.material_override = _material(Color(0.05, 0.26, 0.09))
		add_child(arvore)

func _criar_portos() -> void:
	for porto in PORTOS:
		var rotulo := Label3D.new()
		rotulo.text = porto["nome"]
		rotulo.font_size = 128
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.position = Vector3(120, 26, porto["z"])
		add_child(rotulo)

		var pier := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(60, 4, 26)
		pier.mesh = caixa
		pier.position = Vector3(105, 2, porto["z"])
		pier.material_override = _material(Color(0.45, 0.34, 0.22))
		add_child(pier)

func _criar_obstaculos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 987654
	# Troncos boiando no canal
	for i in 60:
		var tronco := MeshInstance3D.new()
		var cilindro := CylinderMesh.new()
		cilindro.top_radius = 0.7
		cilindro.bottom_radius = 0.7
		cilindro.height = rng.randf_range(6.0, 12.0)
		tronco.mesh = cilindro
		tronco.rotation = Vector3(PI / 2.0, rng.randf_range(0.0, TAU), 0)
		tronco.position = Vector3(rng.randf_range(-95.0, 95.0), 0.2, rng.randf_range(-5600.0, -150.0))
		tronco.material_override = _material(Color(0.32, 0.22, 0.13))
		add_child(tronco)
	# Boias de sinalização
	for i in 28:
		var boia := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 1.4
		esfera.height = 2.8
		boia.mesh = esfera
		var lado := -1.0 if i % 2 == 0 else 1.0
		boia.position = Vector3(lado * 85.0, 0.6, -200.0 - i * 200.0)
		boia.material_override = _material(Color(0.85, 0.2, 0.12) if lado < 0 else Color(0.1, 0.6, 0.25))
		add_child(boia)
	# Canoas e barcos parados perto das margens
	for i in 24:
		var canoa := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(2.2, 1.0, 9.0)
		canoa.mesh = caixa
		var lado := -1.0 if i % 2 == 0 else 1.0
		canoa.position = Vector3(lado * rng.randf_range(105.0, 125.0), 0.5, rng.randf_range(-5600.0, -100.0))
		canoa.rotation.y = rng.randf_range(-0.4, 0.4)
		canoa.material_override = _material(Color(0.4, 0.28, 0.16))
		add_child(canoa)

func _criar_redes(barco: Node3D) -> void:
	# Redes coloridas nos conveses — a marca do barco regional
	var cores := [Color(0.9, 0.25, 0.2), Color(0.15, 0.45, 0.9), Color(0.95, 0.75, 0.15),
		Color(0.2, 0.75, 0.35), Color(0.85, 0.4, 0.8), Color(0.95, 0.5, 0.15)]
	for conves in [3.4, 6.4]:
		for i in 8:
			var rede := MeshInstance3D.new()
			var caixa := BoxMesh.new()
			caixa.size = Vector3(1.1, 0.25, 3.2)
			rede.mesh = caixa
			var lado := -1.0 if i % 2 == 0 else 1.0
			rede.position = Vector3(lado * 2.2, conves, -9.0 + float(i / 2) * 5.5)
			rede.rotation.z = lado * 0.18
			rede.material_override = _material(cores[i % cores.size()])
			barco.add_child(rede)
	var nome := Label3D.new()
	nome.text = "AMAZONÊS"
	nome.font_size = 96
	nome.position = Vector3(0, 2.2, -15.4)
	nome.rotation.y = PI
	barco.add_child(nome)
