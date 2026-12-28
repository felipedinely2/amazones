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
	agua.material_override = _material(Color(0.13, 0.32, 0.38, 0.92))
	add_child(agua)

func _criar_margens() -> void:
	# Duas faixas de terra com mata ao longo do rio (canal de ~260 m de largura)
	for lado in [-1.0, 1.0]:
		var margem := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(420, 14, 7000)
		margem.mesh = caixa
		margem.position = Vector3(lado * 340, 3, -2700)
		margem.material_override = _material(Color(0.16, 0.38, 0.18))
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
		arvore.material_override = _material(Color(0.10, 0.32, 0.14))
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
