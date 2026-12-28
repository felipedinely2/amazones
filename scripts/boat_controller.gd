extends RigidBody3D
## Barco regional: telégrafo (W/S), leme (A/D), buzina (H), câmeras (C).

signal telegrafo_mudou(valor: float)

@export var potencia_maxima: float = 140000.0
@export var forca_leme: float = 42000.0
@export var empuxo: float = 65000.0

var telegrafo: float = 0.0
var cameras: Array[Camera3D] = []
var camera_atual: int = 0
var buzina: AudioStreamPlayer

func _ready() -> void:
	for nome in ["CameraExterna", "CameraComando", "CameraConves", "CameraProa", "CameraAerea"]:
		var cam := get_node_or_null(nome) as Camera3D
		if cam:
			cameras.append(cam)
	if cameras.size() > 0:
		cameras[0].current = true
	buzina = AudioStreamPlayer.new()
	add_child(buzina)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C and cameras.size() > 0:
			camera_atual = (camera_atual + 1) % cameras.size()
			cameras[camera_atual].current = true
		if event.keycode == KEY_H:
			_tocar_buzina()

func _tocar_buzina() -> void:
	var gerador := AudioStreamGenerator.new()
	gerador.mix_rate = 22050.0
	gerador.buffer_length = 1.2
	buzina.stream = gerador
	buzina.play()
	var playback := buzina.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback:
		var frames := int(22050.0 * 1.1)
		for i in frames:
			var t := float(i) / 22050.0
			var envelope := clampf(1.0 - t / 1.1, 0.0, 1.0)
			var amostra := (sin(TAU * 98.0 * t) + 0.6 * sin(TAU * 147.0 * t)) * 0.35 * envelope
			playback.push_frame(Vector2(amostra, amostra))

func velocidade_nos() -> float:
	return linear_velocity.length() * 1.944

func _physics_process(delta: float) -> void:
	var antes := telegrafo
	if Input.is_key_pressed(KEY_W):
		telegrafo = clampf(telegrafo + delta * 0.3, -0.35, 1.0)
	elif Input.is_key_pressed(KEY_S):
		telegrafo = clampf(telegrafo - delta * 0.3, -0.35, 1.0)
	if not is_equal_approx(antes, telegrafo):
		telegrafo_mudou.emit(telegrafo)

	var frente := -global_transform.basis.z
	apply_central_force(frente * telegrafo * potencia_maxima)

	var velocidade := linear_velocity.length()
	var fator := clampf(velocidade / 8.0, 0.0, 1.0)
	if Input.is_key_pressed(KEY_A):
		apply_torque(Vector3.UP * forca_leme * fator)
	elif Input.is_key_pressed(KEY_D):
		apply_torque(Vector3.DOWN * forca_leme * fator)

	var profundidade := -global_position.y
	if profundidade > -1.8:
		apply_central_force(Vector3.UP * empuxo * clampf(profundidade + 1.8, 0.0, 3.5))

	# Arrasto da água: o barco perde velocidade devagar
	linear_velocity = linear_velocity.move_toward(Vector3.ZERO, delta * 0.35)
	angular_velocity = angular_velocity.move_toward(Vector3.ZERO, delta * 0.25)
