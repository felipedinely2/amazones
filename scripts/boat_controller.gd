extends RigidBody3D
## Controle do barco regional: telégrafo de máquina (W/S) e leme (A/D).
## Flutuação simples por pontos de empuxo — refinar com Jolt Physics.

@export var potencia_maxima: float = 90000.0
@export var forca_leme: float = 26000.0
@export var empuxo: float = 42000.0

var telegrafo: float = 0.0 # -0.35 (ré) .. 1.0 (toda força)

func _physics_process(delta: float) -> void:
	if Input.is_key_pressed(KEY_W):
		telegrafo = clampf(telegrafo + delta * 0.35, -0.35, 1.0)
	elif Input.is_key_pressed(KEY_S):
		telegrafo = clampf(telegrafo - delta * 0.35, -0.35, 1.0)

	# Propulsão ao longo da proa (-Z local)
	var frente := -global_transform.basis.z
	apply_central_force(frente * telegrafo * potencia_maxima)

	# Leme: só gira com o barco em movimento
	var velocidade := linear_velocity.length()
	if Input.is_key_pressed(KEY_A):
		apply_torque(Vector3.UP * forca_leme * clampf(velocidade / 6.0, 0.0, 1.0))
	elif Input.is_key_pressed(KEY_D):
		apply_torque(Vector3.DOWN * forca_leme * clampf(velocidade / 6.0, 0.0, 1.0))

	# Empuxo: empurra para cima quando o casco está abaixo da linha d'água (y=0)
	var profundidade := -global_position.y
	if profundidade > -1.5:
		apply_central_force(Vector3.UP * empuxo * clampf(profundidade + 1.5, 0.0, 3.0))
