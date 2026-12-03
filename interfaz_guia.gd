class_name InterfazGuia extends CanvasLayer

# --- Paleta de colores oficial del juego ---
const COL_FONDO := Color(0.018, 0.035, 0.052, 0.92)
const COL_BORDE := Color(0.18, 0.32, 0.38, 0.84)
const COL_VERDE := Color(0.2, 0.78, 0.72)
const COL_NARANJA := Color(0.96, 0.57, 0.22)
const COL_AMARILLO := Color(1.0, 0.78, 0.2)
const COL_ROJO := Color(0.9, 0.24, 0.2)
const COL_CIAN := Color(0.36, 0.78, 0.94)
const COL_TEXTO := Color(0.89, 0.95, 0.98)
const COL_TEXTO_MUTED := Color(0.6, 0.65, 0.7)
const COL_TECLA_FONDO := Color(0.12, 0.15, 0.18)
const COL_APAGADO := Color(0.5, 0.5, 0.5)

# Referencias
var interactuador: Node = null
var game_manager: GameManager = null
var camara: Camera3D = null

# Nodos de la UI
var raiz: Control
var reticula_draw: Control
var caja_accion: PanelContainer
var lbl_panel_titulo: Label
var lbl_tecla: Label
var lbl_accion: Label
var contenedor_progreso: VBoxContainer
var barra_progreso: ProgressBar
var lbl_progreso: Label
var lbl_feedback: Label

# Minijuego de golpe critico
var contenedor_skill: VBoxContainer
var draw_skill: Control
var lbl_skill_txt: Label
var skill_pos: float = 0.0
var skill_min: float = 0.72
var skill_max: float = 0.84

# Cabecera de objetivo
var cabecera_panel: PanelContainer
var lbl_objetivo_titulo: Label
var lbl_objetivo_desc: Label
var lbl_integridad: Label
var lbl_vida: Label
var lbl_herramienta_hud: Label
var capa_reloj_hud: CanvasLayer
var panel_reloj_hud: PanelContainer
var lbl_reloj_hud: Label
var lbl_reloj_titulo: Label

# Telemetria inferior
var contenedor_telemetria: HBoxContainer
var tarjetas_paneles: Dictionary = {}
var lbl_radio_estado: Label

# Flechas perimetrales
var contenedor_flechas: Control
var flecha_borde_objetivo: TextureRect
var panel_herramienta_guia: PanelContainer
var flecha_herramienta: TextureRect
var lbl_herramienta_requerida: Label
var lbl_herramienta_distancia: Label

# Navegación prioritaria de emergencias
var gestor_prioridad: GestorPrioridadEmergencias
var panel_navegacion: PanelContainer
var flecha_navegacion: TextureRect
var lbl_nav_prioridad: Label
var lbl_nav_mensaje: Label
var lbl_nav_distancia: Label
var lbl_nav_eta: Label
var barra_nav_riesgo: ProgressBar
var estado_navegacion: Dictionary = {}

# Estado interno
var panel_enfocado: Node3D = null
var expansion_reticula: float = 0.0
var color_reticula_actual: Color = Color(1, 1, 1, 0.4)
var tiempo_feedback: float = 0.0
var mensaje_objetivo_prioritario: String = ""
var aviso_parasito: PanelContainer = null
var lbl_aviso_parasito: Label = null
var tiempo_aviso_parasito: float = 0.0
var _aviso_activo: bool = false

func _ready() -> void:
	layer = 10 # Se dibuja encima de la escena 3D
	_construir_interfaz()
	_conectar_sistemas()

func _construir_interfaz() -> void:
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	
	_crear_cabecera_objetivo()
	_crear_reloj_hud()
	_crear_navegacion_emergencia()
	_crear_aviso_sanguijuela()
	_crear_reticula_y_accion()
	_crear_telemetria_inferior()
	_crear_capa_flechas()

func _crear_reloj_hud() -> void:
	capa_reloj_hud = CanvasLayer.new()
	capa_reloj_hud.name = "CapaRelojPermanente"
	capa_reloj_hud.layer = 30
	add_child(capa_reloj_hud)

	var ancla := CenterContainer.new()
	ancla.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ancla.offset_top = 82
	ancla.offset_bottom = 142
	ancla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_reloj_hud.add_child(ancla)

	panel_reloj_hud = PanelContainer.new()
	panel_reloj_hud.custom_minimum_size = Vector2(190, 54)
	panel_reloj_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_reloj_hud.add_theme_stylebox_override(
		"panel", _crear_estilo_panel(COL_FONDO, COL_BORDE, 6, 2))
	ancla.add_child(panel_reloj_hud)

	var columna := VBoxContainer.new()
	columna.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.add_theme_constant_override("separation", 0)
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_reloj_hud.add_child(columna)

	lbl_reloj_titulo = Label.new()
	lbl_reloj_titulo.text = "TIEMPO RESTANTE"
	lbl_reloj_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_reloj_titulo.add_theme_font_size_override("font_size", 10)
	lbl_reloj_titulo.add_theme_color_override("font_color", COL_CIAN)
	columna.add_child(lbl_reloj_titulo)

	lbl_reloj_hud = Label.new()
	lbl_reloj_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_reloj_hud.add_theme_font_size_override("font_size", 27)
	lbl_reloj_hud.add_theme_color_override("font_color", COL_TEXTO)
	columna.add_child(lbl_reloj_hud)

func _crear_aviso_sanguijuela() -> void:
	aviso_parasito = PanelContainer.new()
	aviso_parasito.name = "AvisoSanguijuela"
	aviso_parasito.set_anchors_preset(Control.PRESET_CENTER_TOP)
	aviso_parasito.offset_top = 154
	aviso_parasito.offset_left = -260
	aviso_parasito.offset_right = 260
	aviso_parasito.custom_minimum_size = Vector2(520, 46)
	aviso_parasito.visible = false
	aviso_parasito.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aviso_parasito.add_theme_stylebox_override("panel", _crear_estilo_panel(Color(0.14, 0.025, 0.02, 0.96), COL_ROJO, 8, 3))
	raiz.add_child(aviso_parasito)

	lbl_aviso_parasito = Label.new()
	lbl_aviso_parasito.text = "⚠ ANOMALÍA BIOLÓGICA DETECTADA"
	lbl_aviso_parasito.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_aviso_parasito.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_aviso_parasito.add_theme_color_override("font_color", COL_ROJO)
	lbl_aviso_parasito.add_theme_font_size_override("font_size", 18)
	aviso_parasito.add_child(lbl_aviso_parasito)

func _crear_cabecera_objetivo() -> void:
	var margen := MarginContainer.new()
	margen.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margen.offset_left = 20
	margen.offset_right = -20
	margen.offset_top = 16
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(margen)
	
	cabecera_panel = PanelContainer.new()
	cabecera_panel.add_theme_stylebox_override("panel", _crear_estilo_panel(COL_FONDO, COL_BORDE, 6, 2))
	cabecera_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_child(cabecera_panel)
	
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cabecera_panel.add_child(hbox)
	
	# Indicador de estado de mision
	var caja_izq := VBoxContainer.new()
	caja_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caja_izq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(caja_izq)
	
	lbl_objetivo_titulo = Label.new()
	lbl_objetivo_titulo.text = "SUPERVISIÓN DEL TURNO — SALA DE CONTROL"
	lbl_objetivo_titulo.add_theme_color_override("font_color", COL_CIAN)
	lbl_objetivo_titulo.add_theme_font_size_override("font_size", 12)
	caja_izq.add_child(lbl_objetivo_titulo)
	
	lbl_objetivo_desc = Label.new()
	lbl_objetivo_desc.text = "Iniciando turno: mantén las cuatro consolas térmicamente estables."
	lbl_objetivo_desc.add_theme_color_override("font_color", COL_TEXTO)
	lbl_objetivo_desc.add_theme_font_size_override("font_size", 16)
	caja_izq.add_child(lbl_objetivo_desc)
	
	# Estado vital e integridad
	var caja_der := HBoxContainer.new()
	caja_der.add_theme_constant_override("separation", 18)
	caja_der.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(caja_der)
	
	lbl_integridad = Label.new()
	lbl_integridad.text = "INTEGRIDAD: 100%"
	lbl_integridad.add_theme_color_override("font_color", COL_VERDE)
	lbl_integridad.add_theme_font_size_override("font_size", 14)
	caja_der.add_child(lbl_integridad)
	
	lbl_vida = Label.new()
	lbl_vida.text = "OXÍGENO: 100%"
	lbl_vida.add_theme_color_override("font_color", COL_CIAN)
	lbl_vida.add_theme_font_size_override("font_size", 14)
	caja_der.add_child(lbl_vida)
	
	lbl_herramienta_hud = Label.new()
	lbl_herramienta_hud.text = "MANOS LIBRES"
	lbl_herramienta_hud.add_theme_color_override("font_color", COL_TEXTO_MUTED)
	lbl_herramienta_hud.add_theme_font_size_override("font_size", 14)
	caja_der.add_child(lbl_herramienta_hud)

func _crear_reticula_y_accion() -> void:
	# Nodo de dibujo personalizado para la reticula
	reticula_draw = Control.new()
	reticula_draw.name = "Reticula"
	reticula_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	reticula_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticula_draw.draw.connect(_on_reticula_draw)
	raiz.add_child(reticula_draw)
	
	# Contenedor central de accion
	caja_accion = PanelContainer.new()
	caja_accion.name = "CajaAccion"
	caja_accion.add_theme_stylebox_override("panel", _crear_estilo_panel(COL_FONDO, COL_BORDE, 6, 2))
	caja_accion.custom_minimum_size = Vector2(280, 0)
	caja_accion.visible = false
	caja_accion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(caja_accion)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja_accion.add_child(vbox)
	
	# Titulo del panel enfocado
	lbl_panel_titulo = Label.new()
	lbl_panel_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_panel_titulo.add_theme_color_override("font_color", COL_CIAN)
	lbl_panel_titulo.add_theme_font_size_override("font_size", 14)
	lbl_panel_titulo.text = "⚡ PANEL ENERGÍA"
	vbox.add_child(lbl_panel_titulo)
	
	# Fila de tecla e instruccion
	var fila_accion := HBoxContainer.new()
	fila_accion.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_accion.add_theme_constant_override("separation", 10)
	fila_accion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(fila_accion)
	
	var marco_tecla := PanelContainer.new()
	marco_tecla.add_theme_stylebox_override("panel", _crear_estilo_panel(COL_TECLA_FONDO, COL_CIAN, 4, 1))
	marco_tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila_accion.add_child(marco_tecla)
	
	lbl_tecla = Label.new()
	lbl_tecla.text = " [ E ] "
	lbl_tecla.add_theme_color_override("font_color", Color.WHITE)
	lbl_tecla.add_theme_font_size_override("font_size", 13)
	marco_tecla.add_child(lbl_tecla)
	
	lbl_accion = Label.new()
	lbl_accion.text = "Mantén presionado para reiniciar"
	lbl_accion.add_theme_color_override("font_color", COL_TEXTO)
	lbl_accion.add_theme_font_size_override("font_size", 13)
	fila_accion.add_child(lbl_accion)
	
	# Barra de progreso para reinicio
	contenedor_progreso = VBoxContainer.new()
	contenedor_progreso.visible = false
	contenedor_progreso.add_theme_constant_override("separation", 4)
	contenedor_progreso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(contenedor_progreso)
	
	barra_progreso = ProgressBar.new()
	barra_progreso.min_value = 0.0
	barra_progreso.max_value = 1.0
	barra_progreso.value = 0.0
	barra_progreso.show_percentage = false
	barra_progreso.custom_minimum_size = Vector2(0, 10)
	
	var estilo_fondo := StyleBoxFlat.new()
	estilo_fondo.bg_color = Color(0.1, 0.12, 0.15)
	estilo_fondo.set_corner_radius_all(3)
	barra_progreso.add_theme_stylebox_override("background", estilo_fondo)
	
	var estilo_lleno := StyleBoxFlat.new()
	estilo_lleno.bg_color = COL_VERDE
	estilo_lleno.set_corner_radius_all(3)
	barra_progreso.add_theme_stylebox_override("fill", estilo_lleno)
	contenedor_progreso.add_child(barra_progreso)
	
	lbl_progreso = Label.new()
	lbl_progreso.text = "REINICIANDO... 0%"
	lbl_progreso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_progreso.add_theme_color_override("font_color", COL_VERDE)
	lbl_progreso.add_theme_font_size_override("font_size", 11)
	contenedor_progreso.add_child(lbl_progreso)
	
	# Mensajes de retroalimentacion (exito / cancelado)
	lbl_feedback = Label.new()
	lbl_feedback.text = ""
	lbl_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_feedback.add_theme_font_size_override("font_size", 12)
	lbl_feedback.visible = false
	vbox.add_child(lbl_feedback)
	
	# Minijuego de golpe critico
	contenedor_skill = VBoxContainer.new()
	contenedor_skill.visible = false
	contenedor_skill.alignment = BoxContainer.ALIGNMENT_CENTER
	contenedor_skill.add_theme_constant_override("separation", 3)
	contenedor_skill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(contenedor_skill)
	
	draw_skill = Control.new()
	draw_skill.custom_minimum_size = Vector2(240, 14)
	draw_skill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_skill.draw.connect(_on_draw_skill)
	contenedor_skill.add_child(draw_skill)
	
	lbl_skill_txt = Label.new()
	lbl_skill_txt.text = "🎯 [ESPACIO] Purga Crítica (-30°C)"
	lbl_skill_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_skill_txt.add_theme_font_size_override("font_size", 11)
	lbl_skill_txt.add_theme_color_override("font_color", COL_CIAN)
	contenedor_skill.add_child(lbl_skill_txt)

func _crear_telemetria_inferior() -> void:
	var margen := MarginContainer.new()
	margen.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	margen.offset_left = 20
	margen.offset_right = -20
	margen.offset_bottom = -14
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(margen)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_child(vbox)
	
	# Fila de tarjetas de paneles
	contenedor_telemetria = HBoxContainer.new()
	contenedor_telemetria.add_theme_constant_override("separation", 10)
	contenedor_telemetria.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(contenedor_telemetria)
	
	var nombres = ["Energia", "Refrigeracion", "Comunicaciones", "SoporteVital"]
	var iconos = {"Energia": "⚡", "Refrigeracion": "❄", "Comunicaciones": "📡", "SoporteVital": "🫁"}
	var etiquetas = {"Energia": "ENERGÍA", "Refrigeracion": "REFRIG.", "Comunicaciones": "COMMS", "SoporteVital": "SOPORTE"}
	
	for n in nombres:
		var panel_card := PanelContainer.new()
		panel_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel_card.add_theme_stylebox_override("panel", _crear_estilo_panel(COL_FONDO, COL_BORDE, 4, 1))
		panel_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		contenedor_telemetria.add_child(panel_card)
		
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 8)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel_card.add_child(h)
		
		var ico := Label.new()
		ico.text = iconos[n]
		ico.add_theme_font_size_override("font_size", 14)
		h.add_child(ico)
		
		var lbl := Label.new()
		lbl.text = "%s: 30°C" % etiquetas[n]
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", COL_VERDE)
		h.add_child(lbl)
		
		tarjetas_paneles[n] = {
			"panel": panel_card,
			"icono": ico,
			"label": lbl,
			"nombre_corto": etiquetas[n]
		}
	
	# Indicador de estado de la radio de emergencia
	var panel_radio := PanelContainer.new()
	panel_radio.add_theme_stylebox_override("panel", _crear_estilo_panel(COL_FONDO, Color(0.2, 0.4, 0.5, 0.6), 4, 1))
	panel_radio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(panel_radio)
	
	lbl_radio_estado = Label.new()
	lbl_radio_estado.text = "📻 [F] AUXILIO POR RADIO: DISPONIBLE (Soplado térmico general de -25°C)"
	lbl_radio_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_radio_estado.add_theme_color_override("font_color", COL_CIAN)
	lbl_radio_estado.add_theme_font_size_override("font_size", 12)
	panel_radio.add_child(lbl_radio_estado)

func _crear_capa_flechas() -> void:
	contenedor_flechas = Control.new()
	contenedor_flechas.name = "FlechasPerimetrales"
	contenedor_flechas.set_anchors_preset(Control.PRESET_FULL_RECT)
	contenedor_flechas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(contenedor_flechas)
	flecha_borde_objetivo = TextureRect.new()
	flecha_borde_objetivo.name = "FlechaObjetivoPrioritario"
	flecha_borde_objetivo.custom_minimum_size = Vector2(44, 44)
	flecha_borde_objetivo.size = Vector2(44, 44)
	flecha_borde_objetivo.pivot_offset = Vector2(22, 22)
	flecha_borde_objetivo.texture = _crear_textura_flecha()
	flecha_borde_objetivo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flecha_borde_objetivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flecha_borde_objetivo.visible = false
	contenedor_flechas.add_child(flecha_borde_objetivo)

	panel_herramienta_guia = PanelContainer.new()
	panel_herramienta_guia.name = "GuiaHerramienta"
	panel_herramienta_guia.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel_herramienta_guia.offset_left = -320
	panel_herramienta_guia.offset_right = -20
	panel_herramienta_guia.offset_top = 208
	panel_herramienta_guia.offset_bottom = 270
	panel_herramienta_guia.custom_minimum_size = Vector2(300, 62)
	panel_herramienta_guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_herramienta_guia.visible = false
	panel_herramienta_guia.add_theme_stylebox_override(
		"panel", _crear_estilo_panel(COL_FONDO, COL_NARANJA, 6, 2))
	contenedor_flechas.add_child(panel_herramienta_guia)

	var fila_herramienta := HBoxContainer.new()
	fila_herramienta.add_theme_constant_override("separation", 10)
	fila_herramienta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_herramienta_guia.add_child(fila_herramienta)

	flecha_herramienta = TextureRect.new()
	flecha_herramienta.name = "FlechaHerramienta"
	flecha_herramienta.custom_minimum_size = Vector2(40, 40)
	flecha_herramienta.pivot_offset = Vector2(20, 20)
	flecha_herramienta.texture = _crear_textura_flecha()
	flecha_herramienta.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flecha_herramienta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila_herramienta.add_child(flecha_herramienta)

	var detalles_herramienta := VBoxContainer.new()
	detalles_herramienta.alignment = BoxContainer.ALIGNMENT_CENTER
	detalles_herramienta.add_theme_constant_override("separation", 2)
	detalles_herramienta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila_herramienta.add_child(detalles_herramienta)

	lbl_herramienta_requerida = Label.new()
	lbl_herramienta_requerida.add_theme_font_size_override("font_size", 12)
	detalles_herramienta.add_child(lbl_herramienta_requerida)

	lbl_herramienta_distancia = Label.new()
	lbl_herramienta_distancia.add_theme_font_size_override("font_size", 11)
	lbl_herramienta_distancia.add_theme_color_override("font_color", COL_TEXTO_MUTED)
	detalles_herramienta.add_child(lbl_herramienta_distancia)

func _crear_navegacion_emergencia() -> void:
	panel_navegacion = PanelContainer.new()
	panel_navegacion.name = "NavegacionEmergencia"
	panel_navegacion.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel_navegacion.position = Vector2(20, 112)
	panel_navegacion.custom_minimum_size = Vector2(360, 0)
	panel_navegacion.size = Vector2(360, 150)
	panel_navegacion.visible = false
	panel_navegacion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_navegacion.add_theme_stylebox_override(
		"panel", _crear_estilo_panel(Color(0.018, 0.035, 0.052, 0.94), COL_BORDE, 6, 2))
	raiz.add_child(panel_navegacion)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_navegacion.add_child(fila)

	flecha_navegacion = TextureRect.new()
	flecha_navegacion.name = "FlechaNavegacion"
	flecha_navegacion.custom_minimum_size = Vector2(48, 48)
	flecha_navegacion.pivot_offset = Vector2(24, 24)
	flecha_navegacion.texture = _crear_textura_flecha()
	flecha_navegacion.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flecha_navegacion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(flecha_navegacion)

	var detalles := VBoxContainer.new()
	detalles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detalles.add_theme_constant_override("separation", 3)
	detalles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(detalles)

	lbl_nav_prioridad = Label.new()
	lbl_nav_prioridad.add_theme_font_size_override("font_size", 12)
	detalles.add_child(lbl_nav_prioridad)

	lbl_nav_mensaje = Label.new()
	lbl_nav_mensaje.add_theme_font_size_override("font_size", 16)
	lbl_nav_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalles.add_child(lbl_nav_mensaje)

	var fila_datos := HBoxContainer.new()
	fila_datos.add_theme_constant_override("separation", 14)
	fila_datos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detalles.add_child(fila_datos)

	lbl_nav_distancia = Label.new()
	lbl_nav_distancia.add_theme_color_override("font_color", COL_TEXTO)
	lbl_nav_distancia.add_theme_font_size_override("font_size", 12)
	fila_datos.add_child(lbl_nav_distancia)

	lbl_nav_eta = Label.new()
	lbl_nav_eta.add_theme_color_override("font_color", COL_TEXTO_MUTED)
	lbl_nav_eta.add_theme_font_size_override("font_size", 12)
	fila_datos.add_child(lbl_nav_eta)

	barra_nav_riesgo = ProgressBar.new()
	barra_nav_riesgo.custom_minimum_size = Vector2(0, 8)
	barra_nav_riesgo.min_value = 0.0
	barra_nav_riesgo.max_value = 100.0
	barra_nav_riesgo.show_percentage = false
	barra_nav_riesgo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra_nav_riesgo.add_theme_stylebox_override(
		"background", _crear_estilo_panel(Color(0.07, 0.09, 0.11), Color.TRANSPARENT, 3, 0))
	barra_nav_riesgo.add_theme_stylebox_override(
		"fill", _crear_estilo_panel(COL_NARANJA, COL_NARANJA, 3, 0))
	detalles.add_child(barra_nav_riesgo)

func _crear_textura_flecha() -> ImageTexture:
	var imagen := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	imagen.fill(Color.TRANSPARENT)
	for y in range(48):
		var ancho_cabeza := int(float(y) * 0.9) if y <= 22 else 0
		for x in range(48):
			var dentro_cabeza: bool = y <= 22 and abs(x - 24) <= ancho_cabeza
			var dentro_mango: bool = y >= 18 and abs(x - 24) <= 4
			if dentro_cabeza or dentro_mango:
				imagen.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(imagen)

func _crear_estilo_panel(fondo: Color, borde: Color, radio: int, ancho_borde: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fondo
	sb.border_color = borde
	sb.set_border_width_all(ancho_borde)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

# ---------------------------------------------------------------- Conexiones
func _conectar_sistemas() -> void:
	game_manager = get_tree().get_first_node_in_group("game_manager") as GameManager
	if game_manager != null:
		game_manager.integridad_cambiada.connect(_on_integridad_cambiada)
		game_manager.vida_cambiada.connect(_on_vida_cambiada)
		game_manager.segundo_actualizado.connect(_on_segundo_actualizado)
		game_manager.partida_terminada.connect(_on_partida_terminada)
		game_manager.amenaza_inminente.connect(_on_amenaza_inminente)
		game_manager.sanguijuela_aparecida.connect(_on_sanguijuela_aparecida)
		_actualizar_reloj_hud(game_manager.tiempo_restante)

		gestor_prioridad = GestorPrioridadEmergencias.new()
		gestor_prioridad.name = "GestorPrioridadEmergencias"
		add_child(gestor_prioridad)
		gestor_prioridad.objetivo_actualizado.connect(_on_objetivo_emergencia_actualizado)
		gestor_prioridad.configurar(game_manager)
	
	camara = get_viewport().get_camera_3d()
	
	# Conectar con el interactuador
	interactuador = get_tree().get_first_node_in_group("interactuador")
	if interactuador != null:
		interactuador.panel_enfocado.connect(_on_panel_enfocado)
		interactuador.panel_desenfocado.connect(_on_panel_desenfocado)
		interactuador.reinicio_iniciado.connect(_on_reinicio_iniciado)
		interactuador.reinicio_progreso.connect(_on_reinicio_progreso)
		interactuador.reinicio_cancelado.connect(_on_reinicio_cancelado)
		interactuador.reinicio_exitoso.connect(_on_reinicio_exitoso)
		interactuador.enfriando.connect(_on_enfriando)
		interactuador.enfriamiento_detenido.connect(_on_enfriamiento_detenido)
		interactuador.skill_check_actualizado.connect(_on_skill_check_actualizado)
		interactuador.skill_check_resultado.connect(_on_skill_check_resultado)
		interactuador.herramienta_cambiada.connect(_on_herramienta_cambiada)
		interactuador.extintor_disparado.connect(_on_extintor_disparado)
		interactuador.golpe_parasito_ejecutado.connect(_on_golpe_parasito_ejecutado)

func _process(delta: float) -> void:
	if camara == null:
		camara = get_viewport().get_camera_3d()
	if game_manager != null:
		_actualizar_color_reloj(game_manager.tiempo_restante)
	
	_actualizar_posicion_caja_accion(delta)
	if _aviso_activo:
		tiempo_aviso_parasito -= delta
		if tiempo_aviso_parasito <= 0.0:
			_aviso_activo = false
			aviso_parasito.visible = false
		elif aviso_parasito != null:
			var parpadeo = int(Time.get_ticks_msec() / 180) % 2 == 0
			aviso_parasito.modulate = Color(1, 1, 1, 1) if parpadeo else Color(1, 0.55, 0.45, 0.78)
			aviso_parasito.position.x = raiz.size.x * 0.5 - 260.0
	_actualizar_telemetria_y_alertas()
	_actualizar_flechas_perimetrales()
	_actualizar_orientacion_navegacion()
	_actualizar_guia_herramienta()
	reticula_draw.queue_redraw()

func _on_objetivo_emergencia_actualizado(estado: Dictionary) -> void:
	estado_navegacion = estado
	if estado.is_empty():
		panel_navegacion.visible = false
		flecha_borde_objetivo.visible = false
		return

	panel_navegacion.visible = true
	var prioridad := int(estado["prioridad"])
	var color := _color_prioridad(prioridad)
	var distancia := float(estado["distancia"])
	var nombre := str(estado["nombre"])
	var mensaje := str(estado["mensaje"])

	lbl_nav_prioridad.text = "%s  //  %s" % [str(estado["prioridad_texto"]), nombre]
	lbl_nav_prioridad.add_theme_color_override("font_color", color)
	lbl_nav_mensaje.text = "HAS LLEGADO AL PANEL" if distancia <= _distancia_llegada() else mensaje
	lbl_nav_mensaje.add_theme_color_override("font_color", COL_TEXTO)
	lbl_nav_distancia.text = "DISTANCIA  %.1f m" % distancia
	if bool(estado["apagado"]):
		lbl_nav_eta.text = "COLAPSADO"
	elif bool(estado["eta_disponible"]):
		lbl_nav_eta.text = "COLAPSO EST.  %.0f s" % float(estado["segundos_colapso"])
	else:
		lbl_nav_eta.text = "COLAPSO EST.  —"
	barra_nav_riesgo.value = float(estado["temperatura"])

	var estilo_panel := panel_navegacion.get_theme_stylebox("panel") as StyleBoxFlat
	if estilo_panel != null:
		estilo_panel.border_color = color
	var estilo_barra := barra_nav_riesgo.get_theme_stylebox("fill") as StyleBoxFlat
	if estilo_barra != null:
		estilo_barra.bg_color = color
	flecha_navegacion.modulate = color
	flecha_navegacion.visible = distancia > _distancia_llegada()

func _color_prioridad(prioridad: int) -> Color:
	match prioridad:
		GestorPrioridadEmergencias.Prioridad.CRITICO:
			return COL_ROJO
		GestorPrioridadEmergencias.Prioridad.ALTO:
			return COL_NARANJA
		GestorPrioridadEmergencias.Prioridad.PREVENTIVO:
			return COL_AMARILLO
	return COL_VERDE

func _distancia_llegada() -> float:
	if interactuador != null and "alcance" in interactuador:
		return float(interactuador.get("alcance"))
	return 2.0

func _actualizar_orientacion_navegacion() -> void:
	if estado_navegacion.is_empty() or camara == null:
		return
	var panel := estado_navegacion["panel"] as Node3D
	if panel == null or not is_instance_valid(panel):
		return
	var posicion_local := camara.to_local(panel.global_position)
	var direccion := Vector2(posicion_local.x, posicion_local.z)
	if direccion.length_squared() <= 0.001:
		return
	flecha_navegacion.rotation = direccion.angle() + PI * 0.5

# ------------------------------------------------------------- Dibujo Retícula
func _on_reticula_draw() -> void:
	var centro := reticula_draw.size * 0.5
	var color := color_reticula_actual
	
	# Punto central
	reticula_draw.draw_circle(centro, 2.5, color)
	
	# Brackets esquineros que se abren suavemente
	var gap := 8.0 + expansion_reticula * 12.0
	var largo := 6.0
	var grosor := 1.5
	
	# Arriba
	reticula_draw.draw_line(centro + Vector2(-largo, -gap), centro + Vector2(largo, -gap), color, grosor)
	# Abajo
	reticula_draw.draw_line(centro + Vector2(-largo, gap), centro + Vector2(largo, gap), color, grosor)
	# Izquierda
	reticula_draw.draw_line(centro + Vector2(-gap, -largo), centro + Vector2(-gap, largo), color, grosor)
	# Derecha
	reticula_draw.draw_line(centro + Vector2(gap, -largo), centro + Vector2(gap, largo), color, grosor)

func _actualizar_posicion_caja_accion(delta: float) -> void:
	var centro := raiz.size * 0.5
	# Posicionar la caja de accion centrada horizontalmente, 40px debajo del centro
	var meta_pos := Vector2(centro.x - (caja_accion.size.x * 0.5), centro.y + 36)
	caja_accion.position = caja_accion.position.lerp(meta_pos, delta * 15.0)
	
	# Suavizado de la expansion de la reticula
	var meta_exp := 1.0 if panel_enfocado != null else 0.0
	expansion_reticula = lerpf(expansion_reticula, meta_exp, delta * 12.0)

func _on_draw_skill() -> void:
	if draw_skill == null:
		return
	var w = draw_skill.size.x
	var h = draw_skill.size.y
	draw_skill.draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.1, 0.12, 0.95))
	var x_min = w * skill_min
	var x_w = w * (skill_max - skill_min)
	draw_skill.draw_rect(Rect2(x_min, 0, x_w, h), Color(0.2, 0.9, 0.45, 0.9))
	var x_cur = w * skill_pos
	draw_skill.draw_line(Vector2(x_cur, -2), Vector2(x_cur, h + 2), Color.WHITE, 2.5)

# -------------------------------------------------------------- Señales de foco
func _on_panel_enfocado(panel: Node3D) -> void:
	panel_enfocado = panel
	caja_accion.visible = true
	contenedor_progreso.visible = false
	lbl_feedback.visible = false
	if contenedor_skill != null:
		contenedor_skill.visible = false

	if panel.is_in_group("paneles_acceso"):
		if panel.has_method("puede_interactuar") and not bool(panel.call("puede_interactuar")):
			_on_panel_desenfocado()
			return
		var callback_estado_puerta := Callable(self, "_on_estado_puerta_cambiado").bind(panel)
		if panel.has_signal("estado_puerta_cambiado") \
				and not panel.is_connected("estado_puerta_cambiado", callback_estado_puerta):
			panel.connect("estado_puerta_cambiado", callback_estado_puerta)
		var nombre_puerta := str(panel.get("nombre_puerta"))
		if panel.get("desbloqueada") == true:
			lbl_panel_titulo.text = "ACCESO HABILITADO // %s" % nombre_puerta.to_upper()
			lbl_accion.text = "Pulsa para abrir la puerta"
		else:
			lbl_panel_titulo.text = "PANEL DE SEGURIDAD // %s" % nombre_puerta.to_upper()
			lbl_accion.text = "Completa el protocolo para desbloquear la puerta"
		lbl_panel_titulo.add_theme_color_override("font_color", COL_NARANJA)
		lbl_tecla.text = " [ E ] "
		color_reticula_actual = COL_NARANJA
		return
	
	if panel.is_in_group("estaciones_herramienta"):
		var nom = panel.get("nombre_item") if "nombre_item" in panel else "Herramienta"
		var ico = panel.get("icono") if "icono" in panel else "🔧"
		lbl_panel_titulo.text = "%s ESTACIÓN: %s" % [ico, nom.to_upper()]
		lbl_panel_titulo.add_theme_color_override("font_color", COL_CIAN)
		lbl_tecla.text = " [ E ] "
		lbl_accion.text = "Equipar / Devolver herramienta"
		color_reticula_actual = COL_CIAN
		return
	
	if panel.get("tiene_sanguijuela") == true:
		var nom = panel.get("nombre_sistema") if "nombre_sistema" in panel else panel.name
		lbl_panel_titulo.text = "⚠ %s — ¡PARÁSITO ADHERIDO!" % nom
		lbl_panel_titulo.add_theme_color_override("font_color", COL_ROJO)
		var tiene_llave = interactuador and interactuador.get("herramienta_equipada") == 1
		if tiene_llave:
			lbl_tecla.text = " [ Q ] "
			lbl_accion.text = "¡Golpear y eliminar parásito!"
		else:
			lbl_tecla.text = " [ AVISO ] "
			lbl_accion.text = "Equipa la Llave Inglesa en la pared oeste"
		color_reticula_actual = COL_ROJO
		return
	
	var es_apagado = panel.get("apagado") == true
	var calor = panel.get("calor") if "calor" in panel else 0.0
	var nombre_sistema = panel.get("nombre_sistema") if "nombre_sistema" in panel else panel.name
	var icono = panel.get("icono") if "icono" in panel else "⚙"
	
	if es_apagado:
		lbl_panel_titulo.text = "%s %s — [COLAPSADO]" % [icono, nombre_sistema]
		lbl_panel_titulo.add_theme_color_override("font_color", COL_ROJO)
		lbl_tecla.text = " [ E ] "
		lbl_accion.text = "Mantén presionado para reiniciar (2s)"
		color_reticula_actual = COL_ROJO
	else:
		lbl_panel_titulo.text = "%s %s — %.1f°C" % [icono, nombre_sistema, calor]
		lbl_panel_titulo.add_theme_color_override("font_color", COL_CIAN)
		lbl_tecla.text = " [ 🖱 CLIC IZQ ] "
		lbl_accion.text = "Mantén presionado para enfriar"
		color_reticula_actual = COL_VERDE if calor < 50.0 else (COL_NARANJA if calor < 90.0 else COL_ROJO)

func _on_estado_puerta_cambiado(_estado: int, puerta: Node3D) -> void:
	if puerta != panel_enfocado:
		return
	if puerta.has_method("puede_interactuar") and bool(puerta.call("puede_interactuar")):
		return
	panel_enfocado = null
	caja_accion.visible = false
	contenedor_progreso.visible = false
	lbl_feedback.visible = false
	if contenedor_skill != null:
		contenedor_skill.visible = false
	color_reticula_actual = Color(1, 1, 1, 0.4)

func _on_panel_desenfocado() -> void:
	panel_enfocado = null
	caja_accion.visible = false
	color_reticula_actual = Color(1, 1, 1, 0.4)

func _on_reinicio_iniciado(_panel: Node3D) -> void:
	contenedor_progreso.visible = true
	barra_progreso.value = 0.0
	lbl_progreso.text = "REINICIANDO... 0%"
	lbl_progreso.add_theme_color_override("font_color", COL_VERDE)
	lbl_feedback.visible = false

func _on_reinicio_progreso(progreso_norm: float, _segundos: float) -> void:
	contenedor_progreso.visible = true
	barra_progreso.value = progreso_norm
	var pct = int(progreso_norm * 100.0)
	lbl_progreso.text = "REINICIANDO... %d%%" % pct

func _on_reinicio_cancelado() -> void:
	contenedor_progreso.visible = false
	_mostrar_feedback("❌ REINICIO INTERRUMPIDO (Mantén presionada la tecla E)", COL_ROJO)

func _on_reinicio_exitoso(panel: Node3D) -> void:
	contenedor_progreso.visible = false
	_mostrar_feedback("✔ ¡SISTEMA RESTAURADO A 35°C!", COL_VERDE)
	if panel != null:
		_on_panel_enfocado(panel)

func _on_enfriando(panel: Node3D, _delta: float) -> void:
	if panel == null:
		return
	var calor = panel.get("calor") if "calor" in panel else 0.0
	var nombre_sistema = panel.get("nombre_sistema") if "nombre_sistema" in panel else panel.name
	var icono = panel.get("icono") if "icono" in panel else "⚙"
	lbl_panel_titulo.text = "%s %s — %.1f°C" % [icono, nombre_sistema, calor]
	lbl_accion.text = "❄ ENFRIANDO (-8.0°C/s)"
	lbl_accion.add_theme_color_override("font_color", COL_CIAN)

func _on_enfriamiento_detenido() -> void:
	if contenedor_skill != null:
		contenedor_skill.visible = false
	if panel_enfocado != null and not panel_enfocado.get("apagado"):
		lbl_accion.text = "Mantén presionado para enfriar"
		lbl_accion.add_theme_color_override("font_color", COL_TEXTO)

func _on_skill_check_actualizado(pos: float, z_min: float, z_max: float) -> void:
	skill_pos = pos
	skill_min = z_min
	skill_max = z_max
	if contenedor_skill != null and not contenedor_skill.visible:
		contenedor_skill.visible = true
	if draw_skill != null:
		draw_skill.queue_redraw()

func _on_skill_check_resultado(exito: bool, _panel: Node3D) -> void:
	if exito:
		_mostrar_feedback("✔ ¡PURGA CRÍTICA! -30°C", COL_VERDE)
	else:
		_mostrar_feedback("⚡ ¡FALLO! CHISPAZO Y ATURDIMIENTO", COL_ROJO)

func _on_herramienta_cambiada(tipo: int) -> void:
	if lbl_herramienta_hud == null:
		return
	if tipo == 1:
		lbl_herramienta_hud.text = "🔧 LLAVE INGLESA [Q: Golpear]"
		lbl_herramienta_hud.add_theme_color_override("font_color", COL_NARANJA)
		_mostrar_feedback("🔧 Llave Inglesa equipada", COL_NARANJA)
	elif tipo == 2:
		var cargas = interactuador.get("cargas_extintor") if interactuador else 3
		lbl_herramienta_hud.text = "🧯 EXTINTOR CO₂ [%d/3] [Q: Ráfaga]" % cargas
		lbl_herramienta_hud.add_theme_color_override("font_color", COL_CIAN)
		_mostrar_feedback("🧯 Extintor de CO₂ equipado", COL_CIAN)
	else:
		lbl_herramienta_hud.text = "MANOS LIBRES"
		lbl_herramienta_hud.add_theme_color_override("font_color", COL_TEXTO_MUTED)

func _on_extintor_disparado(cargas: int, panel: Node3D) -> void:
	if lbl_herramienta_hud != null:
		lbl_herramienta_hud.text = "🧯 EXTINTOR CO₂ [%d/3] [Q: Ráfaga]" % cargas
	if panel != null:
		_mostrar_feedback("❄ ¡RÁFAGA CO₂ APLICADA! -35°C", COL_CIAN)
	else:
		_mostrar_feedback("❄ RÁFAGA DISPARADA (Cargas: %d)" % cargas, COL_CIAN)

func _on_golpe_parasito_ejecutado(panel: Node3D, exito: bool) -> void:
	if exito:
		_mostrar_feedback("💥 ¡PARÁSITO ELIMINADO!", COL_VERDE)
		if panel != null:
			_on_panel_enfocado(panel)
	else:
		_mostrar_feedback("¡GOLPE AL AIRE!", COL_TEXTO_MUTED)

func _mostrar_feedback(mensaje: String, color: Color) -> void:
	lbl_feedback.text = mensaje
	lbl_feedback.add_theme_color_override("font_color", color)
	lbl_feedback.visible = true
	lbl_feedback.modulate.a = 1.0
	
	var tween := create_tween()
	tween.tween_interval(1.8)
	tween.tween_property(lbl_feedback, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func(): lbl_feedback.visible = false)

# --------------------------------------------------- Telemetría y Guía Superior
func _actualizar_telemetria_y_alertas() -> void:
	if game_manager == null:
		return
	
	var peor_calor := -1.0
	var panel_critico: Node = null
	var hay_apagado := false
	var panel_apagado: Node = null
	
	for p in game_manager.paneles:
		var n = p.name
		if not tarjetas_paneles.has(n):
			continue
		
		var card = tarjetas_paneles[n]
		var calor: float = p.get("calor") if "calor" in p else 0.0
		var apagado: bool = p.get("apagado") if "apagado" in p else false
		var sin_senal: bool = p.get("sin_senal") if "sin_senal" in p else false
		
		var col: Color
		var txt: String
		if apagado:
			col = COL_ROJO
			txt = "%s: APAGADO" % card["nombre_corto"]
			hay_apagado = true
			panel_apagado = p
		elif sin_senal:
			col = COL_APAGADO
			txt = "%s: [SIN SEÑAL]" % card["nombre_corto"]
		elif calor >= 90.0:
			col = COL_ROJO
			txt = "%s: %.0f°C ⚠" % [card["nombre_corto"], calor]
			if calor > peor_calor:
				peor_calor = calor
				panel_critico = p
		elif calor >= 50.0:
			col = COL_NARANJA
			txt = "%s: %.0f°C" % [card["nombre_corto"], calor]
			if peor_calor < 90.0 and calor > peor_calor:
				peor_calor = calor
				panel_critico = p
		else:
			col = COL_VERDE
			txt = "%s: %.0f°C" % [card["nombre_corto"], calor]
		
		card["label"].text = txt
		card["label"].add_theme_color_override("font_color", col)
		
		# Borde parpadeante si esta critico o apagado
		if apagado or calor >= 90.0:
			var parpadeo = int(Time.get_ticks_msec() / 250) % 2 == 0
			var sb: StyleBoxFlat = card["panel"].get_theme_stylebox("panel")
			if sb != null:
				sb.border_color = COL_ROJO if parpadeo else COL_BORDE
		else:
			var sb: StyleBoxFlat = card["panel"].get_theme_stylebox("panel")
			if sb != null:
				sb.border_color = COL_BORDE
	
	# Actualizar estado de la radio de emergencia
	if game_manager.ayuda_usada:
		lbl_radio_estado.text = "📻 [F] AUXILIO POR RADIO: AGOTADO EN ESTE TURNO"
		lbl_radio_estado.add_theme_color_override("font_color", COL_TEXTO_MUTED)
	elif game_manager.tiempo_espera_ayuda > 0.0:
		lbl_radio_estado.text = "📻 [F] AUXILIO: ¡SOPLADO DE EMERGENCIA EN %.1f SEGUNDOS!" % game_manager.tiempo_espera_ayuda
		lbl_radio_estado.add_theme_color_override("font_color", COL_VERDE)
	elif game_manager._panel_esta_apagado("Comunicaciones"):
		lbl_radio_estado.text = "📻 [F] AUXILIO POR RADIO: SIN SEÑAL (Comunicaciones colapsadas)"
		lbl_radio_estado.add_theme_color_override("font_color", COL_ROJO)
	else:
		lbl_radio_estado.text = "📻 [F] AUXILIO POR RADIO: DISPONIBLE (Soplado general de -25°C a toda la sala)"
		lbl_radio_estado.add_theme_color_override("font_color", COL_CIAN)
	
	# Actualizar el Banner de Objetivo Dinamico segun situacion
	_actualizar_mensaje_objetivo(hay_apagado, panel_apagado, peor_calor, panel_critico)

func _actualizar_mensaje_objetivo(hay_apagado: bool, p_apagado: Node, peor_calor: float, p_critico: Node) -> void:
	if game_manager == null:
		return
	
	if game_manager.tiempo_restante <= 30.0:
		lbl_objetivo_titulo.text = "FASE FINAL — REINICIO DEL SISTEMA INMINENTE"
		lbl_objetivo_titulo.add_theme_color_override("font_color", COL_VERDE)
		lbl_objetivo_desc.text = "¡Resiste! El reloj está por llegar a 00:00. Mantén la sala con vida."
		return
	
	if game_manager._panel_esta_apagado("SoporteVital"):
		lbl_objetivo_titulo.text = "🚨 ALERTA CRÍTICA — PÉRDIDA DE PRESIÓN Y OXÍGENO"
		lbl_objetivo_titulo.add_theme_color_override("font_color", COL_ROJO)
		lbl_objetivo_desc.text = "¡Soporte Vital colapsado! Te estás asfixiando: ve de inmediato y mantén [E] 2 segundos."
		return
		
	if hay_apagado and p_apagado != null:
		var nombre = p_apagado.get("nombre_sistema") if "nombre_sistema" in p_apagado else p_apagado.name
		lbl_objetivo_titulo.text = "⚠ EMERGENCIA — SISTEMA EN COLAPSO"
		lbl_objetivo_titulo.add_theme_color_override("font_color", COL_ROJO)
		lbl_objetivo_desc.text = "%s está apagado y daña la sala. Acércate y mantén [E] para reiniciarlo." % nombre
		return
		
	if peor_calor >= 90.0 and p_critico != null:
		var nombre = p_critico.get("nombre_sistema") if "nombre_sistema" in p_critico else p_critico.name
		lbl_objetivo_titulo.text = "🚨 SOBRECALENTAMIENTO CRÍTICO (≥90°C)"
		lbl_objetivo_titulo.add_theme_color_override("font_color", COL_ROJO)
		lbl_objetivo_desc.text = "¡%s a punto de colapsar! Acércate y mantén Clic Izquierdo para enfriarlo." % nombre
		return
		
	if peor_calor >= 70.0 and p_critico != null:
		var nombre = p_critico.get("nombre_sistema") if "nombre_sistema" in p_critico else p_critico.name
		lbl_objetivo_titulo.text = "PRECAUCIÓN TÉRMICA — CARGA ELEVADA"
		lbl_objetivo_titulo.add_theme_color_override("font_color", COL_NARANJA)
		lbl_objetivo_desc.text = "%s supera los 70°C. Comienza a enfriarlo antes de que suene la alarma." % nombre
		return
	
	# Estado normal
	lbl_objetivo_titulo.text = "SUPERVISIÓN DEL TURNO — SALA ESTABLE"
	lbl_objetivo_titulo.add_theme_color_override("font_color", COL_CIAN)
	lbl_objetivo_desc.text = "Inspecciona los 4 paneles. Enfría las consolas que suban de temperatura."

# ------------------------------------------------ Flechas Perimetrales de Guía
func _actualizar_flechas_perimetrales() -> void:
	if camara == null or estado_navegacion.is_empty():
		flecha_borde_objetivo.visible = false
		return

	var panel := estado_navegacion["panel"] as Node3D
	if panel == null or not is_instance_valid(panel) \
			or float(estado_navegacion["distancia"]) <= _distancia_llegada():
		flecha_borde_objetivo.visible = false
		return

	var posicion_panel := panel.global_position + Vector3(0, 1.2, 0)
	var detras := camara.is_position_behind(posicion_panel)
	var posicion_2d := camara.unproject_position(posicion_panel)
	var rect_pantalla := raiz.get_viewport_rect()
	var centro_pantalla := rect_pantalla.size * 0.5
	
	var fuera_pantalla := detras or posicion_2d.x < 60 or posicion_2d.x > rect_pantalla.size.x - 60 \
		or posicion_2d.y < 60 or posicion_2d.y > rect_pantalla.size.y - 60
	if not fuera_pantalla:
		flecha_borde_objetivo.visible = false
		return

	var direccion: Vector2
	if detras:
		var local := camara.to_local(posicion_panel)
		direccion = Vector2(local.x, local.z).normalized()
	else:
		direccion = (posicion_2d - centro_pantalla).normalized()
	if direccion.length_squared() <= 0.001:
		direccion = Vector2.UP

	var mitad_x := rect_pantalla.size.x * 0.5 - 56.0
	var mitad_y := rect_pantalla.size.y * 0.5 - 56.0
	var escala_x := mitad_x / absf(direccion.x) if absf(direccion.x) > 0.001 else 99999.0
	var escala_y := mitad_y / absf(direccion.y) if absf(direccion.y) > 0.001 else 99999.0
	var posicion_flecha := centro_pantalla + direccion * minf(escala_x, escala_y)
	flecha_borde_objetivo.position = posicion_flecha - flecha_borde_objetivo.custom_minimum_size * 0.5
	flecha_borde_objetivo.rotation = direccion.angle() + PI * 0.5
	flecha_borde_objetivo.modulate = _color_prioridad(int(estado_navegacion["prioridad"]))
	flecha_borde_objetivo.visible = true

func _actualizar_guia_herramienta() -> void:
	var objetivo := _seleccionar_herramienta_requerida()
	if objetivo.is_empty():
		panel_herramienta_guia.visible = false
		return

	var estacion := objetivo["estacion"] as EstacionHerramienta
	if estacion == null or not is_instance_valid(estacion) or camara == null:
		panel_herramienta_guia.visible = false
		return

	var color: Color = COL_NARANJA if int(objetivo["tipo"]) == EstacionHerramienta.TipoHerramienta.LLAVE_INGLESA else COL_CIAN
	var distancia := camara.global_position.distance_to(estacion.global_position)
	lbl_herramienta_requerida.text = "%s NECESARIO: %s" % [estacion.icono, estacion.nombre_item.to_upper()]
	lbl_herramienta_requerida.add_theme_color_override("font_color", color)
	lbl_herramienta_distancia.text = "SIGUE LA FLECHA · %.0f m" % distancia
	var estilo := panel_herramienta_guia.get_theme_stylebox("panel") as StyleBoxFlat
	if estilo != null:
		estilo.border_color = color

	var posicion_local := camara.to_local(estacion.global_position)
	var direccion := Vector2(posicion_local.x, posicion_local.z)
	if direccion.length_squared() <= 0.001:
		direccion = Vector2.UP
	flecha_herramienta.rotation = direccion.angle() + PI * 0.5
	flecha_herramienta.modulate = color
	panel_herramienta_guia.visible = true

func _seleccionar_herramienta_requerida() -> Dictionary:
	if game_manager == null or interactuador == null:
		return {}

	var herramienta_equipada := int(interactuador.get("herramienta_equipada"))
	var hay_sanguijuela := false
	for panel in game_manager.paneles:
		if panel.get("tiene_sanguijuela") == true:
			hay_sanguijuela = true
			break

	if hay_sanguijuela:
		if herramienta_equipada == EstacionHerramienta.TipoHerramienta.LLAVE_INGLESA + 1:
			return {}
		var llave := _buscar_estacion_disponible(EstacionHerramienta.TipoHerramienta.LLAVE_INGLESA)
		if llave != null:
			return {
				"estacion": llave,
				"tipo": EstacionHerramienta.TipoHerramienta.LLAVE_INGLESA
			}
		return {}

	var cargas_extintor := int(interactuador.get("cargas_extintor"))
	if herramienta_equipada != EstacionHerramienta.TipoHerramienta.EXTINTOR + 1 and cargas_extintor > 0:
		for panel in game_manager.paneles:
			if panel.get("apagado") != true and float(panel.get("calor")) >= 90.0:
				var extintor := _buscar_estacion_disponible(EstacionHerramienta.TipoHerramienta.EXTINTOR)
				if extintor != null:
					return {
						"estacion": extintor,
						"tipo": EstacionHerramienta.TipoHerramienta.EXTINTOR
					}

	return {}

func _buscar_estacion_disponible(tipo: EstacionHerramienta.TipoHerramienta) -> EstacionHerramienta:
	for nodo in get_tree().get_nodes_in_group("estaciones_herramienta"):
		var estacion := nodo as EstacionHerramienta
		if estacion != null and estacion.tipo == tipo \
				and estacion.cuerpo_mesh != null and estacion.cuerpo_mesh.visible:
			return estacion
	return null

# ---------------------------------------------------- Respuestas de GameManager
func _on_integridad_cambiada(nueva_integridad: float) -> void:
	lbl_integridad.text = "INTEGRIDAD: %.0f%%" % nueva_integridad
	if nueva_integridad <= 40.0:
		lbl_integridad.add_theme_color_override("font_color", COL_ROJO)
	elif nueva_integridad <= 70.0:
		lbl_integridad.add_theme_color_override("font_color", COL_NARANJA)
	else:
		lbl_integridad.add_theme_color_override("font_color", COL_VERDE)

func _on_vida_cambiada(nueva_vida: float) -> void:
	lbl_vida.text = "OXÍGENO: %.0f%%" % nueva_vida
	if nueva_vida <= 40.0:
		lbl_vida.add_theme_color_override("font_color", COL_ROJO)
	elif nueva_vida <= 70.0:
		lbl_vida.add_theme_color_override("font_color", COL_NARANJA)
	else:
		lbl_vida.add_theme_color_override("font_color", COL_CIAN)

func _on_segundo_actualizado(tiempo: float) -> void:
	var m = int(tiempo) / 60
	var s = int(tiempo) % 60
	var formato_tiempo = "%02d:%02d" % [m, s]
	lbl_objetivo_titulo.text = "TURNO EN CURSO — TIEMPO RESTANTE: %s" % formato_tiempo
	_actualizar_reloj_hud(tiempo)

func _actualizar_reloj_hud(tiempo: float) -> void:
	if lbl_reloj_hud == null:
		return
	var segundos := maxi(0, int(ceil(tiempo)))
	lbl_reloj_hud.text = "%02d:%02d" % [int(segundos / 60), segundos % 60]
	_actualizar_color_reloj(tiempo)

func _actualizar_color_reloj(tiempo: float) -> void:
	if lbl_reloj_hud == null:
		return
	if tiempo <= 30.0:
		var parpadeo := int(Time.get_ticks_msec() / 220) % 2 == 0
		var color_alerta := COL_ROJO if parpadeo else Color(0.55, 0.08, 0.07)
		lbl_reloj_hud.add_theme_color_override("font_color", color_alerta)
		var estilo := panel_reloj_hud.get_theme_stylebox("panel") as StyleBoxFlat
		if estilo != null:
			estilo.border_color = color_alerta
	else:
		lbl_reloj_hud.add_theme_color_override("font_color", COL_TEXTO)
		var estilo := panel_reloj_hud.get_theme_stylebox("panel") as StyleBoxFlat
		if estilo != null:
			estilo.border_color = COL_BORDE

func _on_amenaza_inminente(segundos: float) -> void:
	_aviso_activo = true
	tiempo_aviso_parasito = segundos
	aviso_parasito.visible = true
	lbl_aviso_parasito.text = "⚠ POSIBLE SANGUIJUELA TÉRMICA — VIGILANCIA: %.0fs" % ceil(segundos)

func _on_sanguijuela_aparecida(nombre_panel: String) -> void:
	_aviso_activo = true
	tiempo_aviso_parasito = 4.0
	aviso_parasito.visible = true
	lbl_aviso_parasito.text = "☢ ¡SANGUIJUELA ADHERIDA A %s! BUSCA LA LLAVE INGLESA!" % nombre_panel.to_upper()
	_mostrar_feedback("⚠ AMENAZA ACTIVA — %s" % nombre_panel.to_upper(), COL_ROJO)

func _on_partida_terminada(victoria: bool, motivo: String, puntaje: int) -> void:
	capa_reloj_hud.visible = false
	cabecera_panel.visible = false
	panel_navegacion.visible = false
	caja_accion.visible = false
	contenedor_telemetria.get_parent().visible = false
	contenedor_flechas.visible = false
	reticula_draw.visible = false
	
	# Pantalla de resultados perfectamente centrada mediante contenedor de ancho completo.
	var capa_fin := Control.new()
	capa_fin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa_fin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(capa_fin)

	var centro_fin := CenterContainer.new()
	centro_fin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro_fin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_fin.add_child(centro_fin)

	var panel_fin := PanelContainer.new()
	panel_fin.custom_minimum_size = Vector2(500, 410)
	panel_fin.add_theme_stylebox_override("panel", _crear_estilo_panel(Color(0.025, 0.035, 0.045, 0.97), COL_VERDE if victoria else COL_ROJO, 10, 3))
	panel_fin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro_fin.add_child(panel_fin)
	
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	panel_fin.add_child(v)
	
	var tit := Label.new()
	tit.text = "¡TURNO COMPLETADO CON ÉXITO!" if victoria else "TURNO FALLIDO — " + motivo.to_upper()
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_color_override("font_color", COL_VERDE if victoria else COL_ROJO)
	tit.add_theme_font_size_override("font_size", 20)
	v.add_child(tit)

	var rango := Label.new()
	rango.text = "CLASIFICACIÓN: %s" % game_manager.clasificacion_final
	rango.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rango.add_theme_color_override("font_color", COL_NARANJA)
	rango.add_theme_font_size_override("font_size", 18)
	v.add_child(rango)
	
	var sub := Label.new()
	sub.text = "Puntuación final: %d / 1900 pts" % puntaje
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", COL_CIAN)
	sub.add_theme_font_size_override("font_size", 16)
	v.add_child(sub)

	var desglose_puntaje: Dictionary = game_manager.puntaje_desglose
	var desglose := Label.new()
	desglose.text = "INTEGRIDAD: %d / 600\nOXÍGENO: %d / 300\nPANELES OPERATIVOS: %d / 400\nGESTIÓN DE EMERGENCIAS: %d / 300\nUSO DE HERRAMIENTAS: %d / 200\nSUPERVIVENCIA: %d / 100" % [
		desglose_puntaje["integridad"],
		desglose_puntaje["oxigeno"],
		desglose_puntaje["paneles"],
		desglose_puntaje["emergencias"],
		desglose_puntaje["herramientas"],
		desglose_puntaje["supervivencia"]
	]
	desglose.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desglose.add_theme_color_override("font_color", COL_TEXTO)
	desglose.add_theme_font_size_override("font_size", 13)
	v.add_child(desglose)
	
	var desc := Label.new()
	desc.text = "Presiona [ENTER] para reiniciar el turno o [ESC] para salir"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_color_override("font_color", COL_TEXTO_MUTED)
	desc.add_theme_font_size_override("font_size", 13)
	v.add_child(desc)
