extends Node3D

const REGISTRAR_CORRER = true
const CINEMATICA_SCRIPT = preload("res://cinematica_inicio.gd")
const PAUSA_SCRIPT = preload("res://pausa.gd")

var particulas_polvo: CPUParticles3D
var luz_principal_node: OmniLight3D
var luz_emergencia_node: OmniLight3D
var tiempo_inmersivo: float = 0.0
var luces_sector: Array[OmniLight3D] = []
var luces_criticas: Array[OmniLight3D] = []
var entorno: WorldEnvironment
var manager: Node

func _ready():
	_registrar("move_left", [KEY_A, KEY_LEFT])
	_registrar("move_right", [KEY_D, KEY_RIGHT])
	_registrar("move_up", [KEY_W, KEY_UP])
	_registrar("move_down", [KEY_S, KEY_DOWN])
	if REGISTRAR_CORRER:
		_registrar("correr", [KEY_SHIFT])
	
	# Mapeos de acción para Último Turno
	_registrar("reiniciar", [KEY_E])
	_registrar("pedir_ayuda", [KEY_F])
	_registrar("pausa", [KEY_ESCAPE])
	_registrar("reintentar", [KEY_ENTER, KEY_KP_ENTER])
	_registrar("golpe_critico", [KEY_SPACE])
	_registrar("usar_herramienta", [KEY_Q])

	_crear_particulas_atmosfericas()
	manager = get_node_or_null("GameManager")
	_construir_nivel_protocolo()
	var menu_pausa := PAUSA_SCRIPT.new()
	menu_pausa.name = "MenuPausa"
	menu_pausa.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_pausa)
	_iniciar_cinematica_inicio()

func _iniciar_cinematica_inicio() -> void:
	get_tree().paused = true
	var cinematica := CINEMATICA_SCRIPT.new()
	add_child(cinematica)

func _registrar(nombre: String, teclas: Array):
	if InputMap.has_action(nombre):
		return
	InputMap.add_action(nombre)
	for k in teclas:
		var e = InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(nombre, e)

func _crear_particulas_atmosfericas() -> void:
	particulas_polvo = CPUParticles3D.new()
	particulas_polvo.name = "PolvoAtmosferico"
	particulas_polvo.amount = 45
	particulas_polvo.lifetime = 7.0
	particulas_polvo.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particulas_polvo.emission_box_extents = Vector3(6.0, 2.0, 6.0)
	particulas_polvo.direction = Vector3(0.08, 0.02, 0.0)
	particulas_polvo.gravity = Vector3(0.0, 0.01, 0.0)
	particulas_polvo.initial_velocity_min = 0.01
	particulas_polvo.initial_velocity_max = 0.035
	particulas_polvo.scale_amount_min = 0.004
	particulas_polvo.scale_amount_max = 0.012
	particulas_polvo.color = Color(0.75, 0.82, 0.88, 0.22)
	particulas_polvo.position = Vector3(0, 1.8, 0)
	var malla_polvo := SphereMesh.new()
	malla_polvo.radius = 0.5
	malla_polvo.height = 1.0
	var material_polvo := StandardMaterial3D.new()
	material_polvo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_polvo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_polvo.albedo_color = Color(0.48, 0.74, 0.82, 0.24)
	malla_polvo.material = material_polvo
	particulas_polvo.mesh = malla_polvo
	add_child(particulas_polvo)

func _construir_nivel_protocolo() -> void:
	var nivel := NivelProtocolo.new()
	nivel.name = "NivelProtocoloContencion"
	add_child(nivel)

func _process(delta: float) -> void:
	tiempo_inmersivo += delta
	if luz_principal_node != null:
		luz_principal_node.light_energy = 1.15 + sin(tiempo_inmersivo * 0.7) * 0.025
	if luz_emergencia_node != null and luz_emergencia_node.visible:
		luz_emergencia_node.light_energy = 0.35 + (sin(tiempo_inmersivo * 4.0) * 0.5 + 0.5) * 0.55
	_actualizar_ambiente_progresivo()

func _actualizar_ambiente_progresivo() -> void:
	if manager == null:
		return
	var restante := manager.get("tiempo_restante") as float
	var transcurrido := clampf(300.0 - restante, 0.0, 300.0)
	var fase := int(transcurrido / 60.0)
	var rojo := clampf(float(fase) / 5.0, 0.0, 1.0)
	for luz in luces_criticas:
		if luz != null:
			luz.light_energy = lerpf(0.35, 1.8, rojo) + sin(tiempo_inmersivo * 3.0) * rojo * 0.25
	if entorno != null and entorno.environment != null:
		var ambiente := entorno.environment
		ambiente.fog_light_color = lerp(Color(0.11, 0.18, 0.23), Color(0.22, 0.05, 0.045), rojo)
		ambiente.fog_density = lerpf(0.008, 0.018, rojo)
