extends CanvasLayer

const COL_FONDO := Color(0.008, 0.018, 0.026, 1.0)
const COL_CIAN := Color(0.28, 0.82, 0.91)
const COL_ROJO := Color(0.92, 0.18, 0.15)
const DURACION_PASO := 2.8
const PASOS := [
	{
		"etiqueta": "ESTACIÓN SUBTERRÁNEA // TURNO 184",
		"titulo": "SIN CONTACTO CON SUPERFICIE",
		"texto": "El ascensor no responde. La radio solo devuelve estática."
	},
	{
		"etiqueta": "ALERTA // FALLO EN CASCADA",
		"titulo": "LOS SISTEMAS ESTÁN CAYENDO",
		"texto": "Una descarga sacudió la estación. Los cuatro sistemas críticos fallaron."
	},
	{
		"etiqueta": "REINICIO MANUAL // 05:00",
		"titulo": "MANTÉN LOS CUATRO PANELES",
		"texto": "Los cuatro paneles sostienen el reinicio. Mantenlos activos durante cinco minutos."
	},
	{
		"etiqueta": "ALERTA DE CONTENCIÓN",
		"titulo": "NO ESTÁS SOLO",
		"texto": "Algo se mueve en los conductos. No habrá relevo."
	}
]

class IlustracionCinematica extends Control:
	const CIAN := Color(0.28, 0.82, 0.91)
	const ROJO := Color(0.92, 0.18, 0.15)
	const VERDE := Color(0.22, 0.88, 0.53)
	const NARANJA := Color(1.0, 0.55, 0.16)
	const ACERO := Color(0.25, 0.34, 0.39)
	const TINTA := Color(0.012, 0.028, 0.038)

	var etapa: int = 0
	var tiempo: float = 0.0
	var fuente: Font

	func _ready() -> void:
		fuente = get_theme_default_font()

	func _draw() -> void:
		if fuente == null:
			fuente = get_theme_default_font()
		var zoom := 1.0 + sin(tiempo * 0.55) * 0.012
		var escala := Vector2(size.x / 480.0, size.y / 300.0) * zoom
		var paneo := Vector2(sin(tiempo * 0.38) * 2.0, cos(tiempo * 0.31) * 1.4)
		var origen := (size - Vector2(480, 300) * escala) * 0.5 + paneo
		draw_set_transform(origen, 0.0, escala)
		draw_rect(Rect2(0, 0, 480, 300), TINTA, true)
		draw_rect(Rect2(8, 8, 464, 284), ACERO, false, 2.0)
		draw_rect(Rect2(14, 14, 452, 272), Color(0.025, 0.055, 0.068), false, 1.0)
		match etapa:
			0:
				_dibujar_aislamiento()
			1:
				_dibujar_fallo()
			2:
				_dibujar_sistemas()
			_:
				_dibujar_amenaza()
		_dibujar_ambiente()
		_dibujar_marcas_de_camara()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _dibujar_ambiente() -> void:
		var pulso := 0.5 + 0.5 * sin(tiempo * 2.2)
		var brillo := Color(ROJO.r, ROJO.g, ROJO.b, 0.025 + pulso * 0.025)
		draw_circle(Vector2(30, 30), 38.0, brillo)
		draw_circle(Vector2(450, 30), 38.0, brillo)
		var barrido_y := 20.0 + fposmod(tiempo * 24.0, 260.0)
		draw_line(Vector2(18, barrido_y), Vector2(462, barrido_y), Color(CIAN.r, CIAN.g, CIAN.b, 0.1), 1.0)
		for i in range(10):
			var x := 22.0 + fposmod(float(i * 83) + tiempo * (7.0 + i % 3), 436.0)
			var y := 24.0 + fposmod(float(i * 47) + sin(tiempo * 0.8 + i) * 15.0, 252.0)
			var alpha := 0.18 + 0.18 * (0.5 + 0.5 * sin(tiempo * 1.5 + i))
			draw_circle(Vector2(x, y), 1.0 + float(i % 2), Color(CIAN.r, CIAN.g, CIAN.b, alpha))

	func _dibujar_aislamiento() -> void:
		var pulso := 0.5 + 0.5 * sin(tiempo * 7.0)
		draw_rect(Rect2(25, 35, 91, 62), Color(0.025, 0.07, 0.09), true)
		draw_rect(Rect2(25, 35, 91, 62), ACERO, false, 2.0)
		_texto(Vector2(34, 51), "RADIO // RX", 11, CIAN)
		var onda := PackedVector2Array()
		for i in range(25):
			var x := 31.0 + i * 3.2
			var y := 72.0 + sin(float(i) * 2.3 + tiempo * 12.0) * (2.0 + pulso * 7.0)
			onda.append(Vector2(x, y))
		draw_polyline(onda, CIAN, 2.0)
		_texto(Vector2(35, 90), "SIN ENLACE", 10, ROJO)

		for i in range(5):
			var x := 126.0 + i * 54.0
			draw_line(Vector2(x, 35), Vector2(190 + (x - 126) * 0.43, 102), ACERO, 2.0)
			draw_line(Vector2(x, 270), Vector2(190 + (x - 126) * 0.43, 218), ACERO, 2.0)
		for y in range(3):
			draw_line(Vector2(28, 128 + y * 42), Vector2(452, 128 + y * 42), Color(0.08, 0.15, 0.17), 1.0)

		draw_rect(Rect2(167, 60, 146, 160), Color(0.045, 0.085, 0.1), true)
		draw_rect(Rect2(167, 60, 146, 160), ACERO, false, 3.0)
		draw_line(Vector2(240, 64), Vector2(240, 216), Color(0.45, 0.54, 0.57), 3.0)
		draw_rect(Rect2(180, 77, 12, 125), Color(0.1, 0.17, 0.19), true)
		draw_rect(Rect2(288, 77, 12, 125), Color(0.1, 0.17, 0.19), true)
		for y in [86, 190]:
			draw_line(Vector2(174, y), Vector2(306, y), NARANJA, 3.0)

		draw_circle(Vector2(353, 93), 7.0, ROJO if pulso > 0.45 else Color(0.28, 0.04, 0.035))
		_texto(Vector2(329, 114), "ASCENSOR", 10, CIAN)
		_texto(Vector2(329, 128), "BLOQUEADO", 9, ROJO)
		_dibujar_figura(Vector2(239, 230), 0.72)
		_texto(Vector2(29, 264), "PRESIÓN NEGATIVA  //  SECTOR -04", 11, Color(0.62, 0.74, 0.77))

	func _dibujar_figura(origen: Vector2, escala: float) -> void:
		draw_circle(origen + Vector2(0, -37) * escala, 10.0 * escala, Color(0.012, 0.022, 0.027))
		draw_rect(Rect2(origen + Vector2(-9, -27) * escala, Vector2(18, 35) * escala), Color(0.012, 0.022, 0.027), true)
		draw_line(origen + Vector2(-5, 6) * escala, origen + Vector2(-12, 29) * escala, Color(0.012, 0.022, 0.027), 6.0 * escala)
		draw_line(origen + Vector2(5, 6) * escala, origen + Vector2(12, 29) * escala, Color(0.012, 0.022, 0.027), 6.0 * escala)
		draw_line(origen + Vector2(-7, -15) * escala, origen + Vector2(-19, -1) * escala, Color(0.012, 0.022, 0.027), 5.0 * escala)
		draw_line(origen + Vector2(7, -15) * escala, origen + Vector2(18, -4) * escala, Color(0.012, 0.022, 0.027), 5.0 * escala)

	func _dibujar_fallo() -> void:
		var centro := Vector2(240, 132)
		var pulso := 0.5 + 0.5 * sin(tiempo * 15.0)
		draw_circle(centro, 72.0 + pulso * 5.0, Color(0.18, 0.035, 0.022, 0.45))
		draw_circle(centro, 57.0, Color(0.06, 0.12, 0.14))
		draw_arc(centro, 67.0, 0, TAU, 64, ACERO, 7.0)
		draw_arc(centro, 47.0, tiempo * 0.7, tiempo * 0.7 + PI * 1.55, 48, NARANJA, 4.0)
		draw_circle(centro, 30.0 + pulso * 4.0, Color(0.74, 0.12, 0.035))
		draw_circle(centro, 14.0, Color(1.0, 0.56, 0.13))
		draw_line(Vector2(240, 25), Vector2(240, 57), ACERO, 8.0)
		draw_line(Vector2(240, 207), Vector2(240, 248), ACERO, 8.0)
		draw_line(Vector2(127, 132), Vector2(168, 132), ACERO, 8.0)
		draw_line(Vector2(312, 132), Vector2(353, 132), ACERO, 8.0)

		var descarga := PackedVector2Array([
			Vector2(201, 49), Vector2(222, 75), Vector2(208, 91),
			Vector2(240, 108), Vector2(226, 130), Vector2(259, 148),
			Vector2(244, 171), Vector2(280, 207)
		])
		for i in range(descarga.size()):
			var punto: Vector2 = descarga[i]
			punto.x += sin(tiempo * 21.0 + i * 2.0) * (3.0 + pulso * 5.0)
			descarga[i] = punto
		draw_polyline(descarga, Color(0.52, 0.92, 1.0), 3.0)
		for i in range(9):
			var angulo := float(i) * TAU / 9.0 + tiempo * 0.3
			var punto := centro + Vector2(cos(angulo), sin(angulo)) * (88.0 + fposmod(tiempo * 38.0 + i * 13.0, 27.0))
			draw_line(punto, punto + Vector2(cos(angulo), sin(angulo)) * 6.0, NARANJA, 2.0)

		_texto(Vector2(32, 43), "SOBRECARGA DEL NÚCLEO", 11, ROJO)
		_texto(Vector2(30, 260), "DESCARGA  //  CONTENCIÓN AUTOMÁTICA FALLIDA", 10, Color(0.72, 0.79, 0.79))
		if int(tiempo * 8.0) % 2 == 0:
			draw_rect(Rect2(18, 18, 444, 262), Color(0.9, 0.08, 0.035, 0.07), true)

	func _dibujar_sistemas() -> void:
		var nombres := ["ENERGÍA", "REFRIG.", "COMMS", "SOPORTE"]
		var valores := [0.88, 0.69, 0.78, 0.61]
		for i in range(4):
			var x := 22.0 + i * 112.0
			var y := 39.0
			draw_rect(Rect2(x, y, 100, 145), Color(0.045, 0.085, 0.1), true)
			draw_rect(Rect2(x, y, 100, 145), ACERO, false, 2.0)
			draw_rect(Rect2(x + 7, y + 8, 86, 20), Color(0.02, 0.04, 0.05), true)
			_texto(Vector2(x + 12, y + 22), nombres[i], 10, CIAN)
			var lectura := float(valores[i]) + sin(tiempo * 4.0 + i) * 0.035
			draw_circle(Vector2(x + 50, y + 78), 31.0, Color(0.025, 0.045, 0.052))
			draw_arc(Vector2(x + 50, y + 78), 26.0, PI * 0.75, PI * 2.25, 32, ACERO, 4.0)
			draw_arc(Vector2(x + 50, y + 78), 26.0, PI * 0.75, PI * (0.75 + 1.5 * lectura), 32, ROJO, 4.0)
			var angulo := lerpf(PI * 0.75, PI * 2.25, lectura)
			draw_line(Vector2(x + 50, y + 78), Vector2(x + 50, y + 78) + Vector2(cos(angulo), sin(angulo)) * 19.0, Color(0.95, 0.85, 0.72), 2.0)
			draw_circle(Vector2(x + 50, y + 78), 4.0, ROJO)
			_texto(Vector2(x + 22, y + 124), "%d°C  //  CRÍTICO" % int(lectura * 100.0), 9, ROJO)
			var luz := VERDE if i == 3 and sin(tiempo * 5.0) > 0.0 else ROJO
			draw_circle(Vector2(x + 50, y + 137), 3.0, luz)

		draw_rect(Rect2(22, 201, 436, 63), Color(0.025, 0.05, 0.06), true)
		draw_rect(Rect2(22, 201, 436, 63), Color(0.14, 0.26, 0.29), false, 1.0)
		_dibujar_llave(Vector2(94, 232), 0.82)
		_dibujar_extintor(Vector2(192, 213), 0.68)
		_texto(Vector2(239, 229), "LLAVE // EXTINTOR CO₂", 10, Color(0.74, 0.82, 0.83))
		_texto(Vector2(239, 245), "ESTABILIZA LOS CUATRO", 10, CIAN)

	func _dibujar_llave(origen: Vector2, escala: float) -> void:
		draw_line(origen + Vector2(-17, 11) * escala, origen + Vector2(11, -11) * escala, Color(0.72, 0.79, 0.8), 7.0 * escala)
		draw_arc(origen + Vector2(15, -15) * escala, 10.0 * escala, -PI * 0.75, PI * 0.75, 20, NARANJA, 5.0 * escala)
		draw_line(origen + Vector2(-20, 7) * escala, origen + Vector2(-13, 16) * escala, Color(0.72, 0.79, 0.8), 5.0 * escala)

	func _dibujar_extintor(origen: Vector2, escala: float) -> void:
		draw_rect(Rect2(origen + Vector2(-13, 12) * escala, Vector2(27, 38) * escala), Color(0.72, 0.12, 0.08), true)
		draw_rect(Rect2(origen + Vector2(-13, 12) * escala, Vector2(27, 38) * escala), Color(0.9, 0.48, 0.3), false, 2.0)
		draw_rect(Rect2(origen + Vector2(-5, 1) * escala, Vector2(12, 12) * escala), ACERO, true)
		draw_line(origen + Vector2(0, 4) * escala, origen + Vector2(20, -3) * escala, ACERO, 3.0 * escala)
		draw_line(origen + Vector2(20, -3) * escala, origen + Vector2(26, 7) * escala, ACERO, 3.0 * escala)

	func _dibujar_amenaza() -> void:
		var alarma := 0.5 + 0.5 * sin(tiempo * 12.0)
		draw_rect(Rect2(56, 37, 368, 92), Color(0.035, 0.06, 0.068), true)
		draw_rect(Rect2(56, 37, 368, 92), ACERO, false, 3.0)
		for i in range(8):
			draw_line(Vector2(66 + i * 49, 45), Vector2(66 + i * 49, 121), Color(0.18, 0.26, 0.29), 4.0)
		var sombra := Color(0.008, 0.014, 0.018)
		draw_rect(Rect2(216, 103, 48, 47), sombra, true)
		draw_circle(Vector2(240, 111), 20.0, sombra)
		draw_colored_polygon(PackedVector2Array([
			Vector2(216, 113), Vector2(190, 138), Vector2(215, 145)
		]), sombra)
		draw_colored_polygon(PackedVector2Array([
			Vector2(264, 113), Vector2(290, 138), Vector2(265, 145)
		]), sombra)
		draw_circle(Vector2(225, 117), 3.0 + alarma * 1.5, Color(1.0, 0.19, 0.08))
		draw_circle(Vector2(254, 117), 3.0 + alarma * 1.5, Color(1.0, 0.19, 0.08))
		draw_rect(Rect2(27, 47, 13, 13), Color(0.35 + alarma * 0.55, 0.025, 0.02), true)
		draw_rect(Rect2(440, 47, 13, 13), Color(0.35 + alarma * 0.55, 0.025, 0.02), true)
		_texto(Vector2(29, 82), "VENTILACIÓN", 9, Color(0.65, 0.74, 0.76))
		_texto(Vector2(367, 82), "SEÑAL // 0%", 9, ROJO)

		for i in range(4):
			var x := 49.0 + i * 104.0
			var estable := i == 0 and sin(tiempo * 3.0) > 0.4
			draw_rect(Rect2(x, 174, 78, 51), Color(0.03, 0.06, 0.07), true)
			draw_rect(Rect2(x, 174, 78, 51), ACERO, false, 1.0)
			draw_circle(Vector2(x + 15, 189), 4.0, VERDE if estable else ROJO)
			draw_line(Vector2(x + 11, 207), Vector2(x + 66, 207), Color(0.24, 0.37, 0.4), 2.0)
		_dibujar_llave(Vector2(355, 251), 0.75)
		_texto(Vector2(28, 257), "CÁMARA 04  //  CONTENCIÓN", 10, Color(0.71, 0.79, 0.8))
		if int(tiempo * 7.0) % 2 == 0:
			draw_rect(Rect2(18, 18, 444, 262), Color(0.82, 0.03, 0.02, 0.06), true)

	func _dibujar_marcas_de_camara() -> void:
		var y := 279.0
		draw_line(Vector2(19, y), Vector2(80, y), CIAN, 1.0)
		draw_line(Vector2(400, y), Vector2(461, y), CIAN, 1.0)
		_texto(Vector2(190, 283), "ARCHIVO // %02d" % (etapa + 1), 9, Color(0.48, 0.64, 0.68))

	func _texto(posicion: Vector2, contenido: String, tamano: int, color: Color) -> void:
		draw_string(fuente, posicion, contenido, HORIZONTAL_ALIGNMENT_LEFT, -1.0, tamano, color)

var _tiempo: float = 0.0
var _paso_actual: int = -1
var _terminada: bool = false
var _raiz: Control
var _ilustracion: Control
var _etiqueta: Label
var _titulo: Label
var _texto: Label
var _aviso: Label
var _barra_alerta: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	_construir_interfaz()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_mostrar_paso(0)
	_reproducir_sonido("radio_chirp")

func _construir_interfaz() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)

	var fondo := ColorRect.new()
	fondo.color = COL_FONDO
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(fondo)

	var linea_superior := ColorRect.new()
	linea_superior.color = Color(0.08, 0.22, 0.27, 0.9)
	linea_superior.position = Vector2(0, 64)
	linea_superior.anchor_right = 1.0
	linea_superior.offset_bottom = 2
	linea_superior.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(linea_superior)

	_barra_alerta = ColorRect.new()
	_barra_alerta.color = COL_ROJO
	_barra_alerta.position = Vector2(0, 0)
	_barra_alerta.anchor_right = 1.0
	_barra_alerta.offset_bottom = 5
	_barra_alerta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_barra_alerta)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.offset_top = 54
	centro.offset_bottom = -42
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(centro)

	var marco := PanelContainer.new()
	marco.custom_minimum_size = Vector2(1060, 390)
	var estilo_marco := StyleBoxFlat.new()
	estilo_marco.bg_color = Color(0.018, 0.038, 0.048, 0.98)
	estilo_marco.border_color = Color(0.16, 0.31, 0.36)
	estilo_marco.set_border_width_all(2)
	estilo_marco.set_corner_radius_all(4)
	estilo_marco.set_content_margin_all(18)
	marco.add_theme_stylebox_override("panel", estilo_marco)
	centro.add_child(marco)

	var contenido := HBoxContainer.new()
	contenido.add_theme_constant_override("separation", 24)
	marco.add_child(contenido)

	var viñeta := IlustracionCinematica.new()
	viñeta.name = "Viñeta"
	viñeta.custom_minimum_size = Vector2(520, 340)
	viñeta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viñeta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenido.add_child(viñeta)
	_ilustracion = viñeta

	var columna := VBoxContainer.new()
	columna.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.custom_minimum_size = Vector2(460, 0)
	columna.add_theme_constant_override("separation", 18)
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenido.add_child(columna)

	_etiqueta = Label.new()
	_etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiqueta.add_theme_font_size_override("font_size", 17)
	_etiqueta.add_theme_color_override("font_color", COL_CIAN)
	columna.add_child(_etiqueta)

	_titulo = Label.new()
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_titulo.add_theme_font_size_override("font_size", 38)
	_titulo.add_theme_color_override("font_color", Color(0.9, 0.95, 0.98))
	columna.add_child(_titulo)

	var separador := ColorRect.new()
	separador.custom_minimum_size = Vector2(130, 2)
	separador.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	separador.color = COL_ROJO
	columna.add_child(separador)

	_texto = Label.new()
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(0, 100)
	_texto.add_theme_font_size_override("font_size", 21)
	_texto.add_theme_color_override("font_color", Color(0.72, 0.81, 0.85))
	columna.add_child(_texto)

	var registro := ColorRect.new()
	registro.custom_minimum_size = Vector2(130, 2)
	registro.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	registro.color = Color(0.14, 0.28, 0.32)
	columna.add_child(registro)

	var estado := Label.new()
	estado.text = "PROTOCOLO DE CONTENCIÓN  //  REGISTRO PARCIAL"
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	estado.add_theme_font_size_override("font_size", 12)
	estado.add_theme_color_override("font_color", Color(0.4, 0.59, 0.63))
	columna.add_child(estado)

	_aviso = Label.new()
	_aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_aviso.offset_top = -50
	_aviso.offset_bottom = -20
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.text = "ENTER / ESPACIO / CLIC  —  OMITIR"
	_aviso.add_theme_font_size_override("font_size", 13)
	_aviso.add_theme_color_override("font_color", Color(0.48, 0.59, 0.64))
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_aviso)

func _process(delta: float) -> void:
	if _terminada:
		return
	_tiempo += delta
	var nuevo_paso := mini(int(_tiempo / DURACION_PASO), PASOS.size() - 1)
	if nuevo_paso != _paso_actual:
		_mostrar_paso(nuevo_paso)
		if nuevo_paso > 0:
			_reproducir_sonido("beep_boton")
	_ilustracion.set("tiempo", fposmod(_tiempo, DURACION_PASO))
	_ilustracion.queue_redraw()
	_barra_alerta.color = COL_ROJO if int(Time.get_ticks_msec() / 360) % 2 == 0 else Color(0.3, 0.04, 0.035)
	if _tiempo >= DURACION_PASO * PASOS.size():
		_finalizar()

func _mostrar_paso(indice: int) -> void:
	_paso_actual = indice
	var datos: Dictionary = PASOS[indice]
	_etiqueta.text = str(datos["etiqueta"])
	_titulo.text = str(datos["titulo"])
	_texto.text = str(datos["texto"])
	_ilustracion.set("etapa", indice)
	_ilustracion.modulate.a = 0.0
	_ilustracion.scale = Vector2(0.97, 0.97)
	_titulo.modulate.a = 0.0
	_texto.modulate.a = 0.0
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_titulo, "modulate:a", 1.0, 0.55)
	tween.parallel().tween_property(_texto, "modulate:a", 1.0, 0.65)
	tween.parallel().tween_property(_ilustracion, "modulate:a", 1.0, 0.65)
	tween.parallel().tween_property(_ilustracion, "scale", Vector2.ONE, 0.75)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_finalizar()
	elif event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		_finalizar()

func _reproducir_sonido(clave: String) -> void:
	var audio := get_tree().root.find_child("SistemaAudio", true, false)
	if audio != null and audio.has_method("reproducir_sfx_2d"):
		audio.call("reproducir_sfx_2d", clave, -8.0)

func _finalizar() -> void:
	if _terminada:
		return
	_terminada = true
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_free()
