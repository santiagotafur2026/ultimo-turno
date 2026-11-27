class_name PuertaAcceso extends Node3D

signal estado_puerta_cambiado(estado: int)

enum EstadoPuerta { CLOSED, OPENING, OPEN, CLOSING }

const MINIJUEGO_SCRIPT = preload("res://minijuego_acceso.gd")
const TIEMPO_PUERTA_ABIERTA: float = 6.0
const DISTANCIA_SEGURA_CIERRE: float = 7.0
const DISTANCIA_INTERACCION: float = 2.0
const FACTOR_PROGRESION_APERTURA: float = 0.2

@export_range(1.5, 2.5, 0.1, "suffix:s") var duracion_animacion_puerta: float = 2.0

var puerta_id: String = ""
var nombre_puerta: String = ""
var tipo_puzzle: String = "secuencia"
var dificultad: int = 1
var desbloqueada: bool = false

var _hoja_puerta: AnimatableBody3D
var _colision_puerta: CollisionShape3D
var _materiales_led_marco: Array[StandardMaterial3D] = []
var _paneles_visuales: Array[MeshInstance3D] = []
var _luces_acceso: Array[OmniLight3D] = []
var _etiquetas_panel: Array[Label3D] = []
var _minijuego: Node
var _jugador: CharacterBody3D
var _interactuador: Node
var _jugador_procesaba: bool = true
var _interactuador_procesaba: bool = true
var _modo_mouse_previo: int = Input.MOUSE_MODE_CAPTURED
var _arbol_pausado_previo: bool = false
var _animacion_puerta_activa: bool = false
var _tiempo_para_cerrar: float = 0.0
var _indicador_interaccion_activado: bool = false
var estado_puerta: EstadoPuerta = EstadoPuerta.CLOSED
var _color_acento: Color = Color(1.0, 0.38, 0.08)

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
	_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	_construir_puerta()
	_construir_panel()
	_actualizar_visual_estado_puerta()
	_actualizar_indicador_interaccion()

func _construir_puerta() -> void:
	_color_acento = _obtener_color_acento()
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
	_construir_detalles_hoja()

	_colision_puerta = CollisionShape3D.new()
	_colision_puerta.name = "ColisionPuerta"
	var forma := BoxShape3D.new()
	forma.size = malla.size
	_colision_puerta.shape = forma
	_hoja_puerta.add_child(_colision_puerta)

	var material_marco := StandardMaterial3D.new()
	material_marco.albedo_color = Color(0.32, 0.38, 0.42)
	material_marco.metallic = 0.78
	material_marco.roughness = 0.48
	for lado in [-1, 1]:
		var montante_mesh := BoxMesh.new()
		montante_mesh.size = Vector3(0.12, 3.25, 0.18)
		var montante := MeshInstance3D.new()
		montante.mesh = montante_mesh
		montante.position = Vector3(2.08 * lado, 1.62, 0.0)
		montante.material_override = material_marco
		add_child(montante)

	_crear_caja_visual(self, "DintelIndustrial", Vector3(4.48, 0.22, 0.42),
		Vector3(0, 3.34, 0), material_marco)
	_crear_caja_visual(self, "UmbralIndustrial", Vector3(4.28, 0.1, 0.42),
		Vector3(0, 0.05, 0), material_marco)
	_construir_senalizacion_puerta()

func _construir_detalles_hoja() -> void:
	var acero := _crear_material_puerta(Color(0.34, 0.4, 0.44), 0.82, 0.56)
	var acero_claro := _crear_material_puerta(Color(0.48, 0.52, 0.54), 0.72, 0.62)
	var acero_oscuro := _crear_material_puerta(Color(0.07, 0.09, 0.1), 0.58, 0.72)
	var amarillo_seguridad := _crear_material_puerta(Color(0.95, 0.55, 0.08), 0.22, 0.7)
	var desgaste := _crear_material_puerta(Color(0.22, 0.25, 0.27), 0.52, 0.82)

	for cara in [-1, 1]:
		var z := float(cara) * 0.178
		for lado in [-1, 1]:
			_crear_caja_visual(_hoja_puerta, "RefuerzoLateral", Vector3(0.07, 2.78, 0.035),
				Vector3(1.72 * lado, 0, z), acero)
			for franja in range(8):
				var color_franja := amarillo_seguridad if franja % 2 == 0 else acero_oscuro
				var material_franja: Material = color_franja
				_crear_caja_visual(_hoja_puerta, "FranjaSeguridad", Vector3(0.14, 0.17, 0.04),
					Vector3(1.91 * lado, -1.39 + franja * 0.4, z), material_franja)

		for altura in [-1.12, 0.0, 1.12]:
			_crear_caja_visual(_hoja_puerta, "NervioHorizontal", Vector3(3.36, 0.045, 0.035),
				Vector3(0, altura, z), acero_claro)
		for altura in [-0.62, 0.62]:
			_crear_caja_visual(_hoja_puerta, "PanelReforzado", Vector3(3.34, 0.72, 0.025),
				Vector3(0, altura, z - cara * 0.008), desgaste)

		_crear_caja_visual(_hoja_puerta, "PlacaCierre", Vector3(0.5, 0.62, 0.045),
			Vector3(0.42, 0, z + cara * 0.012), acero_oscuro)
		_crear_caja_visual(_hoja_puerta, "ManijaIndustrial", Vector3(0.055, 0.32, 0.065),
			Vector3(0.42, 0, z + cara * 0.055), acero_claro)
		for lado in [-1, 1]:
			_crear_caja_visual(_hoja_puerta, "SoporteManija", Vector3(0.14, 0.045, 0.055),
				Vector3(0.42, 0.19 * lado, z + cara * 0.045), acero_claro)

			var perno_mesh := CylinderMesh.new()
			perno_mesh.top_radius = 0.025
			perno_mesh.bottom_radius = 0.025
			perno_mesh.height = 0.025
			var perno := MeshInstance3D.new()
			perno.name = "PernoIndustrial"
			perno.mesh = perno_mesh
			perno.material_override = acero_claro
			perno.position = Vector3(1.55 * lado, 1.28, z + cara * 0.025)
			perno.rotation.x = PI * 0.5
			_hoja_puerta.add_child(perno)
			var perno_inferior := perno.duplicate() as MeshInstance3D
			perno_inferior.position.y = -1.28
			_hoja_puerta.add_child(perno_inferior)

		var marca_desgaste := _crear_caja_visual(_hoja_puerta, "MarcaDesgaste",
			Vector3(0.32, 0.018, 0.012), Vector3(-0.88, 0.34, z + cara * 0.026), acero_claro)
		marca_desgaste.rotation.z = -0.08

func _construir_senalizacion_puerta() -> void:
	var material_placa := _crear_material_puerta(Color(0.055, 0.085, 0.1), 0.66, 0.5)
	_crear_caja_visual(self, "PlacaSenalizacionAcceso", Vector3(3.4, 0.46, 0.1),
		Vector3(0, 3.68, 0), material_placa)

	var rotulo := Label3D.new()
	rotulo.name = "RotuloAcceso"
	rotulo.text = nombre_puerta.to_upper()
	rotulo.position = Vector3(0, 3.68, 0.065)
	rotulo.font_size = 24
	rotulo.outline_size = 5
	rotulo.modulate = Color(0.72, 0.88, 0.92)
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(rotulo)

	for cara in [-1, 1]:
		for lado in [-1, 1]:
			var material_led := StandardMaterial3D.new()
			material_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material_led.emission_enabled = true
			material_led.albedo_color = _color_acento
			material_led.emission = _color_acento
			material_led.emission_energy_multiplier = 0.65
			_materiales_led_marco.append(material_led)
			_crear_caja_visual(self, "LEDMarco", Vector3(0.045, 0.34, 0.035),
				Vector3(2.17 * lado, 2.48, 0.22 * cara), material_led)

func _crear_material_puerta(color: Color, metalizado: float, rugosidad: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metalizado
	material.roughness = rugosidad
	return material

func _crear_caja_visual(padre: Node3D, nombre: String, tamano: Vector3,
		posicion: Vector3, material: Material) -> MeshInstance3D:
	var malla := BoxMesh.new()
	malla.size = tamano
	var instancia := MeshInstance3D.new()
	instancia.name = nombre
	instancia.mesh = malla
	instancia.position = posicion
	instancia.material_override = material
	padre.add_child(instancia)
	return instancia

func _obtener_color_acento() -> Color:
	var identificador := (puerta_id + " " + nombre_puerta).to_lower()
	if identificador.contains("refriger") or identificador.contains("criogenia"):
		return Color(0.08, 0.76, 0.88)
	if identificador.contains("subestacion"):
		return Color(0.24, 0.52, 0.95)
	if identificador.contains("seguridad") or identificador.contains("comunic"):
		return Color(0.76, 0.3, 0.82)
	return Color(1.0, 0.38, 0.08)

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
		_paneles_visuales.append(panel)

		var etiqueta := Label3D.new()
		etiqueta.text = "E  //  %s" % nombre_puerta.to_upper()
		etiqueta.position = Vector3(1.62, 1.72, 0.31 * lado)
		etiqueta.font_size = 16
		etiqueta.outline_size = 3
		etiqueta.modulate = Color(0.72, 0.88, 0.92)
		etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		etiqueta.visible = false
		add_child(etiqueta)
		_etiquetas_panel.append(etiqueta)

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
	if _minijuego != null or estado_puerta != EstadoPuerta.CLOSED:
		return
	_jugador = jugador_ref as CharacterBody3D
	if _jugador == null:
		_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	if desbloqueada:
		_abrir_puerta()
		return

	var escena := get_tree().current_scene
	if escena == null:
		push_error("No se puede abrir el puzzle sin una escena activa.")
		return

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
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.desafio_resuelto.connect(_desbloquear)
	ui.cerrado.connect(_cerrar_minijuego)
	_minijuego = ui
	_actualizar_indicador_interaccion()
	_arbol_pausado_previo = get_tree().paused
	get_tree().paused = true
	escena.add_child(ui)

func _desbloquear() -> void:
	if desbloqueada:
		return
	desbloqueada = true
	for etiqueta in _etiquetas_panel:
		etiqueta.text = "E  //  ABRIR"
	for luz in _luces_acceso:
		luz.light_color = Color(0.2, 1.0, 0.42)
		luz.light_energy = 1.4
	_abrir_puerta()
	print(">>> ACCESO DESBLOQUEADO: %s <<<" % nombre_puerta)

func _abrir_puerta() -> void:
	if estado_puerta != EstadoPuerta.CLOSED or _animacion_puerta_activa:
		return
	_animacion_puerta_activa = true
	_cambiar_estado_puerta(EstadoPuerta.OPENING)
	remove_from_group("interactivos")
	remove_from_group("paneles_acceso")
	add_to_group("puertas_abriendose")
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_hoja_puerta, "position:y", 4.9, duracion_animacion_puerta)
	tween.tween_callback(func() -> void:
		_colision_puerta.set_deferred("disabled", true)
		remove_from_group("puertas_abriendose")
		_animacion_puerta_activa = false
		_tiempo_para_cerrar = TIEMPO_PUERTA_ABIERTA
		_cambiar_estado_puerta(EstadoPuerta.OPEN)
	)
	_reproducir_sfx("radio_chirp")

func _cerrar_puerta() -> void:
	if estado_puerta != EstadoPuerta.OPEN or _animacion_puerta_activa:
		return
	if _jugador_en_zona_de_paso():
		_tiempo_para_cerrar = 0.5
		return

	_animacion_puerta_activa = true
	_cambiar_estado_puerta(EstadoPuerta.CLOSING)
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_hoja_puerta, "position:y", 1.55, duracion_animacion_puerta)
	tween.tween_callback(func() -> void:
		_colision_puerta.set_deferred("disabled", false)
		_animacion_puerta_activa = false
		add_to_group("interactivos")
		add_to_group("paneles_acceso")
		_cambiar_estado_puerta(EstadoPuerta.CLOSED)
		_reproducir_sfx("beep_boton")
	)

func puede_interactuar() -> bool:
	return estado_puerta == EstadoPuerta.CLOSED and _minijuego == null

func _cambiar_estado_puerta(nuevo_estado: EstadoPuerta) -> void:
	if estado_puerta == nuevo_estado:
		return
	estado_puerta = nuevo_estado
	if estado_puerta != EstadoPuerta.CLOSED:
		_indicador_interaccion_activado = false
	_actualizar_visual_estado_puerta()
	_actualizar_indicador_interaccion()
	estado_puerta_cambiado.emit(int(estado_puerta))

func _actualizar_visual_estado_puerta() -> void:
	var color_led := _color_acento
	var intensidad_led := 0.65
	var color_panel := Color(1.0, 0.42, 0.12)
	var intensidad_panel := 0.7
	match estado_puerta:
		EstadoPuerta.CLOSED:
			if desbloqueada:
				color_led = Color(0.2, 1.0, 0.42)
				color_panel = color_led
				intensidad_panel = 1.4
			else:
				color_led = _color_acento
		EstadoPuerta.OPENING, EstadoPuerta.CLOSING:
			color_led = Color(1.0, 0.22, 0.04)
			intensidad_led = 1.4
			color_panel = color_led
			intensidad_panel = 0.9
		EstadoPuerta.OPEN:
			color_led = _color_acento
			intensidad_led = 0.38
			color_panel = Color(0.2, 1.0, 0.42)
			intensidad_panel = 0.4

	for material in _materiales_led_marco:
		material.albedo_color = color_led
		material.emission = color_led
		material.emission_energy_multiplier = intensidad_led
	for luz in _luces_acceso:
		luz.light_color = color_panel
		luz.light_energy = intensidad_panel

func _actualizar_indicador_interaccion() -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	if is_instance_valid(_jugador):
		_interactuador = _jugador.get_node_or_null("Interactuar")

	var dentro_de_rango := false
	if is_instance_valid(_jugador):
		var delta_x := global_position.x - _jugador.global_position.x
		var delta_z := global_position.z - _jugador.global_position.z
		var distancia := sqrt(delta_x * delta_x + delta_z * delta_z)
		var alcance := DISTANCIA_INTERACCION
		if is_instance_valid(_interactuador) and "alcance" in _interactuador:
			alcance = float(_interactuador.get("alcance"))
		dentro_de_rango = distancia <= alcance

	if not puede_interactuar():
		_indicador_interaccion_activado = false
	elif dentro_de_rango:
		_indicador_interaccion_activado = true
	var visible := puede_interactuar() and _indicador_interaccion_activado
	for panel in _paneles_visuales:
		panel.visible = visible
	for luz in _luces_acceso:
		luz.visible = visible
	for etiqueta in _etiquetas_panel:
		etiqueta.visible = visible

func _jugador_en_zona_de_paso() -> bool:
	if not is_instance_valid(_jugador):
		return false
	var posicion_local := to_local(_jugador.global_position)
	return absf(posicion_local.x) < 2.4 and absf(posicion_local.z) < DISTANCIA_SEGURA_CIERRE

func _process(delta: float) -> void:
	_actualizar_indicador_interaccion()
	if estado_puerta != EstadoPuerta.OPEN or _animacion_puerta_activa:
		return
	_tiempo_para_cerrar -= delta
	if _tiempo_para_cerrar <= 0.0:
		_cerrar_puerta()

func _cerrar_minijuego() -> void:
	_minijuego = null
	if is_instance_valid(_jugador):
		if "avance" in _jugador:
			_jugador.set("avance", Vector3.ZERO)
		_jugador.velocity = Vector3.ZERO
		_jugador.set_physics_process(_jugador_procesaba)
	if is_instance_valid(_interactuador):
		_interactuador.set_physics_process(_interactuador_procesaba)
	get_tree().paused = _arbol_pausado_previo
	Input.mouse_mode = _modo_mouse_previo

func _reproducir_sfx(clave: String) -> void:
	var audio := get_tree().root.find_child("SistemaAudio", true, false)
	if audio != null and audio.has_method("reproducir_sfx_2d"):
		audio.call("reproducir_sfx_2d", clave)
