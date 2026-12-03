extends CanvasLayer

enum AccionConfirmada { NINGUNA, VOLVER_MENU, SALIR }

const ESCENA_MENU := "res://menu.tscn"
const CALIDADES_MSAA: Array[int] = [
	Viewport.MSAA_DISABLED,
	Viewport.MSAA_2X,
	Viewport.MSAA_4X
]
const RESOLUCIONES_COMUNES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]
const COLOR_FONDO := Color(0.018, 0.035, 0.052, 0.98)
const COLOR_BORDE := Color(0.18, 0.32, 0.38, 0.92)
const COLOR_TEXTO := Color(0.89, 0.95, 0.98)
const COLOR_CIAN := Color(0.36, 0.78, 0.94)
const COLOR_VERDE := Color(0.2, 0.78, 0.72)
const COLOR_ROJO := Color(0.9, 0.24, 0.2)

var _raiz: Control
var _panel: PanelContainer
var _dialogo: ConfirmationDialog
var _selector_calidad: OptionButton
var _selector_resolucion: OptionButton
var _pantalla_completa: CheckButton
var _boton_continuar: Button
var _abierto := false
var _accion_confirmada: AccionConfirmada = AccionConfirmada.NINGUNA
var _tamano_ventana: Vector2i = Vector2i(1280, 720)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_construir_interfaz()
	_crear_dialogo_confirmacion()
	_inicializar_opciones_graficas()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pausa") or (event is InputEventKey and event.echo):
		return

	if _abierto:
		_cerrar_pausa()
	elif not get_tree().paused:
		_abrir_pausa()
	else:
		return

	get_viewport().set_input_as_handled()

func _construir_interfaz() -> void:
	_raiz = Control.new()
	_raiz.name = "InterfazPausa"
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.visible = false
	add_child(_raiz)

	var velo := ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.005, 0.012, 0.018, 0.78)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(velo)

	var centrador := CenterContainer.new()
	centrador.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centrador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(centrador)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(500, 0)
	_panel.add_theme_stylebox_override(
		"panel", _crear_estilo(COLOR_FONDO, COLOR_BORDE, 8, 2))
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	centrador.add_child(_panel)

	var contenido := VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 10)
	_panel.add_child(contenido)

	var titulo := Label.new()
	titulo.text = "TURNO EN PAUSA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", COLOR_CIAN)
	titulo.add_theme_font_size_override("font_size", 28)
	contenido.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "SISTEMAS DETENIDOS  //  ESC PARA REANUDAR"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_color_override("font_color", COLOR_TEXTO)
	subtitulo.add_theme_font_size_override("font_size", 12)
	contenido.add_child(subtitulo)

	var separador := HSeparator.new()
	contenido.add_child(separador)

	_boton_continuar = _crear_boton("CONTINUAR  [ESC]", COLOR_VERDE)
	_boton_continuar.pressed.connect(_cerrar_pausa)
	contenido.add_child(_boton_continuar)

	var titulo_graficos := Label.new()
	titulo_graficos.text = "AJUSTES DE PANTALLA Y CALIDAD"
	titulo_graficos.add_theme_color_override("font_color", COLOR_CIAN)
	titulo_graficos.add_theme_font_size_override("font_size", 13)
	contenido.add_child(titulo_graficos)

	var fila_calidad := _crear_fila_opcion("CALIDAD 3D")
	_selector_calidad = OptionButton.new()
	_selector_calidad.custom_minimum_size = Vector2(220, 36)
	_selector_calidad.add_item("Rendimiento · MSAA desactivado")
	_selector_calidad.add_item("Equilibrada · MSAA 2×")
	_selector_calidad.add_item("Alta · MSAA 4×")
	_selector_calidad.item_selected.connect(_aplicar_calidad)
	fila_calidad.add_child(_selector_calidad)
	contenido.add_child(fila_calidad)

	var fila_resolucion := _crear_fila_opcion("RESOLUCIÓN")
	_selector_resolucion = OptionButton.new()
	_selector_resolucion.custom_minimum_size = Vector2(220, 36)
	_selector_resolucion.item_selected.connect(_aplicar_resolucion)
	fila_resolucion.add_child(_selector_resolucion)
	contenido.add_child(fila_resolucion)

	_pantalla_completa = CheckButton.new()
	_pantalla_completa.text = "Pantalla completa"
	_pantalla_completa.add_theme_color_override("font_color", COLOR_TEXTO)
	contenido.add_child(_pantalla_completa)

	var separador_acciones := HSeparator.new()
	contenido.add_child(separador_acciones)

	var volver := _crear_boton("VOLVER AL MENÚ PRINCIPAL", COLOR_CIAN)
	volver.pressed.connect(_solicitar_volver_menu)
	contenido.add_child(volver)

	var salir := _crear_boton("SALIR DEL JUEGO", COLOR_ROJO)
	salir.pressed.connect(_solicitar_salir)
	contenido.add_child(salir)

func _crear_dialogo_confirmacion() -> void:
	_dialogo = ConfirmationDialog.new()
	_dialogo.process_mode = Node.PROCESS_MODE_ALWAYS
	_dialogo.title = "CONFIRMAR ACCIÓN"
	_dialogo.ok_button_text = "Confirmar"
	_dialogo.cancel_button_text = "Cancelar"
	_dialogo.confirmed.connect(_confirmar_accion)
	add_child(_dialogo)

func _inicializar_opciones_graficas() -> void:
	var msaa_actual := int(get_viewport().msaa_3d)
	var indice_calidad := CALIDADES_MSAA.find(msaa_actual)
	if indice_calidad < 0:
		indice_calidad = 1
	_selector_calidad.select(indice_calidad)
	_aplicar_calidad(indice_calidad)

	var modo_actual := DisplayServer.window_get_mode()
	_pantalla_completa.set_pressed_no_signal(modo_actual != DisplayServer.WINDOW_MODE_WINDOWED)
	var tamano_actual := DisplayServer.window_get_size()
	if modo_actual == DisplayServer.WINDOW_MODE_WINDOWED and tamano_actual.x > 0 and tamano_actual.y > 0:
		_tamano_ventana = tamano_actual
	_actualizar_opciones_resolucion(tamano_actual)
	_selector_resolucion.disabled = _pantalla_completa.button_pressed
	_pantalla_completa.toggled.connect(_alternar_pantalla_completa)

func _actualizar_opciones_resolucion(tamano_actual: Vector2i) -> void:
	var resoluciones := RESOLUCIONES_COMUNES.duplicate()
	var tamano_pantalla := DisplayServer.screen_get_size()
	if tamano_pantalla.x > 0 and tamano_pantalla.y > 0 \
			and not resoluciones.has(tamano_pantalla):
		resoluciones.append(tamano_pantalla)
	resoluciones = resoluciones.filter(func(tamano: Vector2i) -> bool:
		return tamano_pantalla.x <= 0 or tamano.x <= tamano_pantalla.x \
				and tamano.y <= tamano_pantalla.y
	)
	if tamano_actual.x > 0 and tamano_actual.y > 0 and not resoluciones.has(tamano_actual):
		resoluciones.append(tamano_actual)
	if resoluciones.is_empty():
		resoluciones.append(Vector2i(1280, 720))

	_selector_resolucion.clear()
	var indice_actual := 0
	for tamano in resoluciones:
		var indice := _selector_resolucion.item_count
		_selector_resolucion.add_item("%d × %d" % [tamano.x, tamano.y])
		_selector_resolucion.set_item_metadata(indice, tamano)
		if tamano == tamano_actual:
			indice_actual = indice
	_selector_resolucion.select(indice_actual)

func _crear_fila_opcion(texto: String) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	etiqueta.add_theme_color_override("font_color", COLOR_TEXTO)
	fila.add_child(etiqueta)
	return fila

func _crear_boton(texto: String, color_borde: Color) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(0, 42)
	boton.add_theme_stylebox_override("normal", _crear_estilo(Color(0.055, 0.095, 0.125), COLOR_BORDE, 4, 1))
	boton.add_theme_stylebox_override("hover", _crear_estilo(Color(0.09, 0.145, 0.18), color_borde, 4, 2))
	boton.add_theme_stylebox_override("pressed", _crear_estilo(COLOR_FONDO, color_borde, 4, 2))
	boton.add_theme_stylebox_override("focus", _crear_estilo(Color(0.055, 0.095, 0.125), color_borde, 4, 2))
	boton.add_theme_color_override("font_color", COLOR_TEXTO)
	boton.add_theme_font_size_override("font_size", 16)
	return boton

func _crear_estilo(fondo: Color, borde: Color, radio: int, ancho_borde: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(ancho_borde)
	estilo.set_corner_radius_all(radio)
	estilo.content_margin_left = 14
	estilo.content_margin_right = 14
	estilo.content_margin_top = 8
	estilo.content_margin_bottom = 8
	return estilo

func _abrir_pausa() -> void:
	_abierto = true
	_raiz.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_boton_continuar.grab_focus()

func _cerrar_pausa() -> void:
	_abierto = false
	_raiz.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _solicitar_volver_menu() -> void:
	_solicitar_confirmacion(
		AccionConfirmada.VOLVER_MENU,
		"¿Abandonar esta partida y volver al menú principal?"
	)

func _solicitar_salir() -> void:
	_solicitar_confirmacion(
		AccionConfirmada.SALIR,
		"¿Quieres cerrar el juego? Se perderá el progreso de esta partida."
	)

func _solicitar_confirmacion(accion: AccionConfirmada, texto: String) -> void:
	_accion_confirmada = accion
	_dialogo.dialog_text = texto
	_dialogo.popup_centered(Vector2i(480, 170))

func _confirmar_accion() -> void:
	match _accion_confirmada:
		AccionConfirmada.VOLVER_MENU:
			_cambiar_al_menu()
		AccionConfirmada.SALIR:
			_abierto = false
			_raiz.visible = false
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_tree().quit()
	_accion_confirmada = AccionConfirmada.NINGUNA

func _cambiar_al_menu() -> void:
	_abierto = false
	_raiz.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var error := get_tree().change_scene_to_file(ESCENA_MENU)
	if error != OK:
		push_error("No se pudo volver al menú principal: %s" % error_string(error))
		_abrir_pausa()

func _aplicar_calidad(indice: int) -> void:
	if indice < 0 or indice >= CALIDADES_MSAA.size():
		return
	get_viewport().msaa_3d = CALIDADES_MSAA[indice]

func _aplicar_resolucion(indice: int) -> void:
	var tamano: Vector2i = _selector_resolucion.get_item_metadata(indice)
	_tamano_ventana = tamano
	if _pantalla_completa.button_pressed:
		return
	var tamano_anterior := DisplayServer.window_get_size()
	var posicion_anterior := DisplayServer.window_get_position()
	DisplayServer.window_set_size(tamano)
	DisplayServer.window_set_position(posicion_anterior + (tamano_anterior - tamano) / 2)

func _alternar_pantalla_completa(activa: bool) -> void:
	if activa:
		var tamano_actual := DisplayServer.window_get_size()
		if tamano_actual.x > 0 and tamano_actual.y > 0:
			_tamano_ventana = tamano_actual
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(_tamano_ventana)
	_selector_resolucion.disabled = activa
