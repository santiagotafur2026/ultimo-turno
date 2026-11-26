class_name PuertaAcceso extends Node3D

const MINIJUEGO_SCRIPT = preload("res://minijuego_acceso.gd")

var puerta_id: String = ""
var nombre_puerta: String = ""
var tipo_puzzle: String = "secuencia"
var dificultad: int = 1
var desbloqueada: bool = false

var _hoja_puerta: AnimatableBody3D
var _colision_puerta: CollisionShape3D
var _luces_acceso: Array[OmniLight3D] = []
var _minijuego: Node
var _jugador: CharacterBody3D
var _interactuador: Node
var _jugador_procesaba: bool = true
var _interactuador_procesaba: bool = true
var _modo_mouse_previo: int = Input.MOUSE_MODE_CAPTURED

func configurar(p_id: String, p_nombre: String, p_posicion: Vector3,
		p_rotacion_y: float, p_tipo_puzzle: String, p_dificultad: int) -> void:
	puerta_id = p_id
	nombre_puerta = p_nombre
	position = p_posicion
	rotation.y = p_rotacion_y
	tipo_puzzle = p_tipo_puzzle
	dificultad = clampi(p_dificultad, 1, 3)
	name = "Acceso_" + p_id

func _ready() -> void:
	add_to_group("interactivos")
	add_to_group("paneles_acceso")
	_construir_puerta()
	_construir_panel()

func _construir_puerta() -> void:
	_hoja_puerta = AnimatableBody3D.new()
	_hoja_puerta.name = "HojaPuerta"
	_hoja_puerta.position.y = 1.55
	_hoja_puerta.sync_to_physics = true
	add_child(_hoja_puerta)

	var malla := BoxMesh.new()
	malla.size = Vector3(4.1, 3.1, 0.32)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.13, 0.19, 0.22)
	material.metallic = 0.72
	material.roughness = 0.34
	material.emission_enabled = true
	material.emission = Color(0.12, 0.025, 0.01)
	material.emission_energy_multiplier = 0.28

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "MallaPuerta"
	mesh_inst.mesh = malla
	mesh_inst.material_override = material
	_hoja_puerta.add_child(mesh_inst)

	_colision_puerta = CollisionShape3D.new()
	_colision_puerta.name = "ColisionPuerta"
	var forma := BoxShape3D.new()
	forma.size = malla.size
	_colision_puerta.shape = forma
	_hoja_puerta.add_child(_colision_puerta)

	var material_marco := StandardMaterial3D.new()
	material_marco.albedo_color = Color(0.18, 0.27, 0.3)
	material_marco.metallic = 0.82
	material_marco.roughness = 0.3
	for lado in [-1, 1]:
		var montante_mesh := BoxMesh.new()
		montante_mesh.size = Vector3(0.12, 3.25, 0.18)
		var montante := MeshInstance3D.new()
		montante.mesh = montante_mesh
		montante.position = Vector3(2.08 * lado, 1.62, 0.0)
		montante.material_override = material_marco
		add_child(montante)

func _construir_panel() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.025, 0.065, 0.08)
	material.metallic = 0.45
	material.roughness = 0.25
	for lado in [-1, 1]:
		var panel := MeshInstance3D.new()
		panel.name = "PanelVisual_%d" % lado
		var malla := BoxMesh.new()
		malla.size = Vector3(0.46, 0.64, 0.1)
		panel.mesh = malla
		panel.position = Vector3(1.62, 1.28, 0.24 * lado)
		panel.material_override = material
		add_child(panel)

		var etiqueta := Label3D.new()
		etiqueta.text = "E  //  %s" % nombre_puerta.to_upper()
		etiqueta.position = Vector3(1.62, 1.72, 0.31 * lado)
		etiqueta.font_size = 16
		etiqueta.outline_size = 3
		etiqueta.modulate = Color(0.72, 0.88, 0.92)
		etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(etiqueta)

		var luz := OmniLight3D.new()
		luz.name = "IndicadorAcceso_%d" % lado
		luz.position = Vector3(1.62, 1.12, 0.38 * lado)
		luz.light_color = Color(1.0, 0.42, 0.12)
		luz.light_energy = 0.7
		luz.omni_range = 1.8
		luz.shadow_enabled = false
		add_child(luz)
		_luces_acceso.append(luz)

func interactuar_con_jugador(jugador_ref: Node) -> void:
	if desbloqueada or _minijuego != null:
		return

	var escena := get_tree().current_scene
	if escena == null:
		push_error("No se puede abrir el puzzle sin una escena activa.")
		return

	_jugador = jugador_ref as CharacterBody3D
	if _jugador == null:
		_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	if _jugador == null:
		push_error("No se encontró al jugador para abrir el puzzle de acceso.")
		return

	_interactuador = _jugador.get_node_or_null("Interactuar")
	_jugador_procesaba = _jugador.is_physics_processing()
	_jugador.set_physics_process(false)
	if _interactuador != null:
		_interactuador_procesaba = _interactuador.is_physics_processing()
		_interactuador.set_physics_process(false)
	_modo_mouse_previo = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var ui = MINIJUEGO_SCRIPT.new()
	ui.configurar(nombre_puerta, tipo_puzzle, dificultad)
	ui.desafio_resuelto.connect(_desbloquear)
	ui.cerrado.connect(_cerrar_minijuego)
	_minijuego = ui
	escena.add_child(ui)

func _desbloquear() -> void:
	if desbloqueada:
		return
	desbloqueada = true
	remove_from_group("interactivos")
	remove_from_group("paneles_acceso")
	for luz in _luces_acceso:
		luz.light_color = Color(0.2, 1.0, 0.42)
		luz.light_energy = 1.4
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(_hoja_puerta, "position:y", 4.9, 0.65)
	tween.tween_callback(func() -> void:
		_colision_puerta.set_deferred("disabled", true)
	)
	_reproducir_sfx("radio_chirp")
	print(">>> ACCESO DESBLOQUEADO: %s <<<" % nombre_puerta)

func _cerrar_minijuego() -> void:
	_minijuego = null
	if is_instance_valid(_jugador):
		if "avance" in _jugador:
			_jugador.set("avance", Vector3.ZERO)
		_jugador.velocity = Vector3.ZERO
		_jugador.set_physics_process(_jugador_procesaba)
	if is_instance_valid(_interactuador):
		_interactuador.set_physics_process(_interactuador_procesaba)
	Input.mouse_mode = _modo_mouse_previo

func _reproducir_sfx(clave: String) -> void:
	var audio := get_tree().root.find_child("SistemaAudio", true, false)
	if audio != null and audio.has_method("reproducir_sfx_2d"):
		audio.call("reproducir_sfx_2d", clave)
