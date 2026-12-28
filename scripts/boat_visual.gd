extends Node3D
## Visual do barco regional inspirado no F/B São Bartolomeu IV,
## rebatizado AMAZONÊS: casco creme com faixa azul, três conveses com
## aberturas e redes azuis, proa baixa de carga, pneus de defensa,
## boias salva-vidas, mastros e carga laranja no topo.

const CREME := Color(0.93, 0.90, 0.80)
const AZUL := Color(0.12, 0.35, 0.62)
const AZUL_REDE := Color(0.20, 0.45, 0.85)
const ESCURO := Color(0.10, 0.12, 0.14)
const LARANJA := Color(0.92, 0.42, 0.18)
const VERMELHO := Color(0.85, 0.18, 0.14)
const BRANCO := Color(0.97, 0.97, 0.95)

func _mat(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	return m

func _caixa(tamanho: Vector3, pos: Vector3, cor: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	mi.mesh = caixa
	mi.position = pos
	mi.material_override = _mat(cor)
	add_child(mi)
	return mi

func _cilindro(raio: float, altura: float, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = raio
	cil.bottom_radius = raio
	cil.height = altura
	mi.mesh = cil
	mi.position = pos
	mi.rotation = rot
	mi.material_override = _mat(cor)
	add_child(mi)
	return mi

func _ready() -> void:
	# Casco principal (proa em -Z, popa/comando em +Z)
	_caixa(Vector3(8.0, 3.2, 34.0), Vector3(0, 0.4, 2), CREME)
	_caixa(Vector3(8.2, 0.35, 34.2), Vector3(0, 1.9, 2), AZUL) # faixa azul
	_caixa(Vector3(7.6, 1.2, 33.0), Vector3(0, -1.2, 2), Color(0.55, 0.53, 0.48)) # fundo

	# Proa baixa de carga (convés aberto à frente)
	_caixa(Vector3(8.0, 0.5, 9.0), Vector3(0, 2.1, -19.5), Color(0.62, 0.70, 0.72))
	for lado in [-1.0, 1.0]:
		_caixa(Vector3(0.25, 1.1, 9.0), Vector3(lado * 3.9, 2.9, -19.5), CREME)
		_caixa(Vector3(0.3, 0.18, 9.0), Vector3(lado * 3.9, 3.5, -19.5), AZUL)
	_caixa(Vector3(1.6, 1.1, 1.6), Vector3(-2.2, 2.9, -20.5), LARANJA)
	_caixa(Vector3(1.6, 1.1, 1.6), Vector3(2.0, 2.9, -18.0), LARANJA)
	# Bandeira na proa
	_cilindro(0.06, 3.2, Vector3(-3.4, 4.2, -23.2), ESCURO)
	_caixa(Vector3(0.08, 0.9, 1.5), Vector3(-3.4, 5.3, -22.5), VERMELHO)

	# Três conveses com aberturas: pilares + redes azuis visíveis
	for convés in 3:
		var y := 3.6 + convés * 3.1
		_caixa(Vector3(8.0, 0.35, 30.0), Vector3(0, y + 1.55, 4), CREME) # laje
		_caixa(Vector3(8.2, 0.16, 30.2), Vector3(0, y + 1.35, 4), AZUL)
		for lado in [-1.0, 1.0]:
			# parede interna recuada (fundo das aberturas)
			_caixa(Vector3(0.3, 2.9, 30.0), Vector3(lado * 2.6, y, 4), Color(0.82, 0.85, 0.86))
			# pilares entre aberturas
			for i in 9:
				_caixa(Vector3(0.45, 2.9, 0.7), Vector3(lado * 3.95, y, -9.5 + i * 3.4), CREME)
			# redes azuis enfileiradas
			for i in 8:
				var rede := _caixa(Vector3(0.18, 1.0, 2.5), Vector3(lado * 3.55, y + 0.25, -7.8 + i * 3.4), AZUL_REDE)
				rede.rotation.x = 0.12

	# Bloco de comando na popa (três andares com janelas)
	_caixa(Vector3(7.4, 3.0, 6.0), Vector3(0, 5.0, 17.5), BRANCO)
	_caixa(Vector3(7.4, 3.0, 6.0), Vector3(0, 8.1, 17.5), BRANCO)
	_caixa(Vector3(7.8, 2.8, 6.4), Vector3(0, 11.1, 17.5), CREME)
	for lado in [-1.0, 1.0]:
		for i in 4:
			_caixa(Vector3(0.15, 0.9, 1.0), Vector3(lado * 3.95, 11.5, 15.4 + i * 1.4), ESCURO)
			_caixa(Vector3(0.15, 0.8, 0.9), Vector3(lado * 3.75, 8.4, 15.6 + i * 1.3), ESCURO)
	_caixa(Vector3(6.4, 1.1, 0.2), Vector3(0, 11.6, 14.2), ESCURO) # para-brisa

	# Convés superior traseiro com estrutura e nome
	_caixa(Vector3(7.6, 2.6, 8.0), Vector3(0, 11.2, 8.0), CREME)
	for lado in [-1.0, 1.0]:
		_caixa(Vector3(0.2, 1.5, 6.5), Vector3(lado * 3.85, 11.8, 8.0), Color(0.16, 0.38, 0.52))
	var nome := Label3D.new()
	nome.text = "AMAZONÊS"
	nome.font_size = 96
	nome.modulate = BRANCO
	nome.position = Vector3(4.05, 11.8, 8.0)
	nome.rotation.y = PI / 2.0
	add_child(nome)
	var nome2 := nome.duplicate() as Label3D
	nome2.position.x = -4.05
	nome2.rotation.y = -PI / 2.0
	add_child(nome2)

	# Carga laranja no topo
	for i in 6:
		_caixa(Vector3(3.6, 1.3, 1.9), Vector3(0, 13.2, -4.0 + i * 2.1), LARANJA)

	# Mastros
	_cilindro(0.09, 9.0, Vector3(0, 16.5, 13.0), BRANCO)
	_cilindro(0.07, 6.5, Vector3(0, 15.5, 5.0), BRANCO)
	_caixa(Vector3(2.4, 0.12, 0.12), Vector3(0, 19.6, 13.0), BRANCO)

	# Pneus de defensa ao longo do casco
	for lado in [-1.0, 1.0]:
		for i in 10:
			var pneu := MeshInstance3D.new()
			var toro := TorusMesh.new()
			toro.inner_radius = 0.38
			toro.outer_radius = 0.72
			pneu.mesh = toro
			pneu.position = Vector3(lado * 4.25, 0.5, -20.0 + i * 4.2)
			pneu.rotation.y = PI / 2.0
			pneu.material_override = _mat(ESCURO)
			add_child(pneu)

	# Boias salva-vidas no bloco de comando
	for lado in [-1.0, 1.0]:
		for y in [5.6, 8.7]:
			var boia := MeshInstance3D.new()
			var toro := TorusMesh.new()
			toro.inner_radius = 0.34
			toro.outer_radius = 0.58
			boia.mesh = toro
			boia.position = Vector3(lado * 3.85, y, 16.2)
			boia.rotation.y = PI / 2.0
			boia.material_override = _mat(VERMELHO)
			add_child(boia)

	# Nome na proa, dos dois lados
	for lado in [-1.0, 1.0]:
		var rotulo := Label3D.new()
		rotulo.text = "F/B AMAZONÊS"
		rotulo.font_size = 72
		rotulo.modulate = AZUL
		rotulo.position = Vector3(lado * 4.15, 1.0, -17.5)
		rotulo.rotation.y = lado * PI / 2.0
		add_child(rotulo)
