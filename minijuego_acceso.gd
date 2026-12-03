extends CanvasLayer

signal desafio_resuelto
signal cerrado

const COLORES := [
	Color(0.95, 0.22, 0.16),
	Color(0.12, 0.65, 1.0),
	Color(0.2, 0.9, 0.42),
	Color(1.0, 0.72, 0.12)
]
const SIMBOLOS := ["▲", "◆", "●", "✚", "★"]
const ARRIBA := 1
const DERECHA := 2
const ABAJO := 4
const IZQUIERDA := 8

var nombre_puerta: String = ""
var tipo_puzzle: String = ""
var dificultad: int = 1

var _presentacion: HBoxContainer
var _contenido: VBoxContainer
var _instrucciones_label: Label
var _estado: Label
var _entrada_label: Label
var _boton_comprobar: Button
var _boton_pista: Button
var _botones_entrada: Array[Button] = []
var _secuencia: Array[int] = []
var _respuesta: Array[int] = []
var _secuencia_visible: bool = false
var _tiempo_secuencia: float = 0.0
var _circuito_objetivo: Array[int] = []
var _circuito_actual: Array[int] = []
var _botones_circuito: Array[Button] = []
var _controles_energia: Array[HSlider] = []
var _niveles_objetivo: Array[int] = []
var _codigo_objetivo: String = ""
var _codigo_entrada: String = ""
var _diagnostico_estado: Array[bool] = []
var _botones_diagnostico: Array[Button] = []
var _finalizado: bool = false
var _tiempo_desafio: float = 0.0
var _indice_pista_circuito: int = 0

func configurar(p_nombre_puerta: String, p_tipo_puzzle: String, p_dificultad: int) -> void:
	nombre_puerta = p_nombre_puerta
	tipo_puzzle = p_tipo_puzzle
	dificultad = clampi(p_dificultad, 1, 3)

func _ready() -> void:
	layer = 20
	_construir_interfaz()
	_construir_desafio()

func _construir_interfaz() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color(0.008, 0.018, 0.026, 0.88)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 480)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.025, 0.055, 0.075, 0.98)
	estilo.border_color = Color(0.12, 0.62, 0.75, 0.95)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	panel.add_child(columna)

	var titulo := Label.new()
	titulo.text = "CONTROL DE ACCESO // %s" % nombre_puerta.to_upper()
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.add_theme_color_override("font_color", Color(0.32, 0.86, 0.96))
	columna.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "DESAFÍO %s  •  NIVEL %d" % [_nombre_tipo_puzzle(), dificultad]
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 13)
	subtitulo.add_theme_color_override("font_color", Color(0.7, 0.82, 0.87))
	columna.add_child(subtitulo)

	_instrucciones_label = Label.new()
	_instrucciones_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_instrucciones_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_instrucciones_label.custom_minimum_size = Vector2(0, 38)
	_instrucciones_label.add_theme_color_override("font_color", Color(0.88, 0.94, 0.97))
	columna.add_child(_instrucciones_label)

	_presentacion = HBoxContainer.new()
	_presentacion.alignment = BoxContainer.ALIGNMENT_CENTER
	_presentacion.custom_minimum_size = Vector2(0, 42)
	columna.add_child(_presentacion)

	_entrada_label = Label.new()
	_entrada_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_entrada_label.add_theme_color_override("font_color", Color(0.65, 0.86, 0.92))
	columna.add_child(_entrada_label)

	_contenido = VBoxContainer.new()
	_contenido.add_theme_constant_override("separation", 8)
	_contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(_contenido)

	_estado = Label.new()
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_estado.add_theme_font_size_override("font_size", 15)
	columna.add_child(_estado)

	var fila_acciones := HBoxContainer.new()
	fila_acciones.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_acciones.add_theme_constant_override("separation", 12)
	columna.add_child(fila_acciones)

	_boton_comprobar = _crear_boton("VERIFICAR", Vector2(170, 44))
	_boton_comprobar.pressed.connect(_comprobar)
	fila_acciones.add_child(_boton_comprobar)

	_boton_pista = _crear_boton("PISTA", Vector2(130, 44))
	_boton_pista.visible = false
	_boton_pista.pressed.connect(_mostrar_pista_circuito)
	fila_acciones.add_child(_boton_pista)

	var boton_salir := _crear_boton("CERRAR  [ESC]", Vector2(170, 44))
	boton_salir.pressed.connect(_cerrar)
	fila_acciones.add_child(boton_salir)

func _construir_desafio() -> void:
	match tipo_puzzle:
		"circuitos":
			_construir_circuito()
		"secuencia":
			_construir_secuencia("secuencia")
		"colores":
			_construir_secuencia("colores")
		"energia":
			_construir_energia()
		"memoria":
			_construir_secuencia("memoria")
		"codigo":
			_construir_codigo()
		"diagnostico":
			_construir_diagnostico()
		_:
			push_error("Tipo de puzzle de acceso desconocido: %s" % tipo_puzzle)
			_cerrar()

func _construir_secuencia(modo: String) -> void:
	var instrucciones := _instrucciones()
	var longitud := 2 + dificultad
	if modo == "memoria":
		longitud += 1
	for _indice in range(longitud):
		var maximo := SIMBOLOS.size() - 1 if modo == "memoria" else (COLORES.size() - 1 if modo == "colores" else 8)
		_secuencia.append(randi_range(0, maximo))

	match modo:
		"secuencia":
			instrucciones.text = "Memoriza los números y repítelos en el mismo orden."
			var texto_numeros := ""
			for valor in _secuencia:
				if not texto_numeros.is_empty():
					texto_numeros += "   "
				texto_numeros += str(valor + 1)
			_mostrar_texto_secuencia(texto_numeros)
			_crear_teclado_secuencia(9, 3)
		"colores":
			instrucciones.text = "Observa las luces y reproduce el patrón en el mismo orden."
			_mostrar_secuencia_colores()
			_crear_botones_colores()
		"memoria":
			instrucciones.text = "Memoriza los símbolos y repite la secuencia completa."
			var texto := ""
			for valor in _secuencia:
				texto += SIMBOLOS[valor] + "   "
			_mostrar_texto_secuencia(texto)
			_crear_botones_simbolos()

	_secuencia_visible = true
	_tiempo_secuencia = 2.4 + float(dificultad) * 0.25
	_estado.text = "OBSERVA LA SECUENCIA..."
	_estado.add_theme_color_override("font_color", Color(0.32, 0.86, 0.96))
	_actualizar_entrada_secuencia()
	for boton in _botones_entrada:
		boton.disabled = true

func _instrucciones() -> Label:
	return _instrucciones_label

func _mostrar_texto_secuencia(texto: String) -> void:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", 28)
	etiqueta.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	_presentacion.add_child(etiqueta)

func _mostrar_secuencia_colores() -> void:
	for valor in _secuencia:
		var muestra := ColorRect.new()
		muestra.color = COLORES[valor]
		muestra.custom_minimum_size = Vector2(28, 28)
		_presentacion.add_child(muestra)

func _crear_teclado_secuencia(cantidad: int, columnas: int) -> void:
	var rejilla := GridContainer.new()
	rejilla.columns = columnas
	rejilla.add_theme_constant_override("h_separation", 8)
	rejilla.add_theme_constant_override("v_separation", 8)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contenido.add_child(rejilla)
	for valor in range(cantidad):
		var boton := _crear_boton(str(valor + 1), Vector2(84, 48))
		boton.pressed.connect(_registrar_respuesta.bind(valor))
		rejilla.add_child(boton)
		_botones_entrada.append(boton)

func _crear_botones_colores() -> void:
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 10)
	rejilla.add_theme_constant_override("v_separation", 8)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contenido.add_child(rejilla)
	var nombres := ["ROJO", "AZUL", "VERDE", "ÁMBAR"]
	for valor in range(COLORES.size()):
		var boton := _crear_boton(nombres[valor], Vector2(150, 42))
		boton.add_theme_color_override("font_color", COLORES[valor])
		boton.pressed.connect(_registrar_respuesta.bind(valor))
		rejilla.add_child(boton)
		_botones_entrada.append(boton)

func _crear_botones_simbolos() -> void:
	var rejilla := GridContainer.new()
	rejilla.columns = 5
	rejilla.add_theme_constant_override("h_separation", 8)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contenido.add_child(rejilla)
	for valor in range(SIMBOLOS.size()):
		var boton := _crear_boton(SIMBOLOS[valor], Vector2(76, 52))
		boton.add_theme_font_size_override("font_size", 24)
		boton.pressed.connect(_registrar_respuesta.bind(valor))
		rejilla.add_child(boton)
		_botones_entrada.append(boton)

func _registrar_respuesta(valor: int) -> void:
	if _secuencia_visible or _finalizado:
		return
	if _respuesta.size() >= _secuencia.size():
		return
	_reproducir_sfx("beep_boton")
	_respuesta.append(valor)
	_actualizar_entrada_secuencia()
	if _respuesta.size() == _secuencia.size():
		_validar_secuencia()

func _actualizar_entrada_secuencia() -> void:
	var texto := "Respuesta: "
	for valor in _respuesta:
		if tipo_puzzle == "memoria":
			texto += SIMBOLOS[valor] + " "
		elif tipo_puzzle == "colores":
			texto += ["R", "A", "V", "Á"][valor] + " "
		else:
			texto += str(valor + 1) + " "
	_entrada_label.text = texto if not _respuesta.is_empty() else "Respuesta: —"

func _validar_secuencia() -> void:
	if _respuesta == _secuencia:
		_resolver()
	else:
		_error("Secuencia incorrecta. Inténtalo otra vez.")
		_respuesta.clear()
		_actualizar_entrada_secuencia()

func _construir_circuito() -> void:
	var n := 2 if dificultad == 1 else 3
	var ruta: Array[int]
	if dificultad == 1:
		ruta = [0, 1, 3]
	elif dificultad == 2:
		ruta = [0, 1, 4, 7, 8]
	else:
		ruta = [0, 1, 2, 5, 4, 3, 6, 7, 8]
	_instrucciones().text = "Haz clic en cada tramo para girarlo 90°. Une IN con OUT: las conexiones de tramos vecinos deben coincidir."
	_boton_pista.tooltip_text = "Las pistas opcionales aparecen si el circuito tarda en resolverse."

	var ejemplo := Label.new()
	ejemplo.text = "BITÁCORA DE MANTENIMIENTO  //  EJEMPLO DE UNIÓN:  [→] + [←]"
	ejemplo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ejemplo.add_theme_font_size_override("font_size", 15)
	ejemplo.add_theme_color_override("font_color", Color(0.35, 0.83, 0.88))
	_presentacion.add_child(ejemplo)

	_circuito_objetivo.resize(n * n)
	_circuito_objetivo.fill(0)
	for i in range(ruta.size() - 1):
		var desde := ruta[i]
		var hacia := ruta[i + 1]
		var delta := Vector2i(hacia % n - desde % n, hacia / n - desde / n)
		var bit_desde := _bit_direccion(delta)
		var bit_hacia := _bit_opuesto(bit_desde)
		_circuito_objetivo[desde] = _circuito_objetivo[desde] | bit_desde
		_circuito_objetivo[hacia] = _circuito_objetivo[hacia] | bit_hacia

	_circuito_actual = _circuito_objetivo.duplicate()
	for i in range(_circuito_actual.size()):
		for _giro in range(randi_range(0, 3)):
			_circuito_actual[i] = _rotar_mascara(_circuito_actual[i])

	var rejilla := GridContainer.new()
	rejilla.columns = n
	rejilla.add_theme_constant_override("h_separation", 8)
	rejilla.add_theme_constant_override("v_separation", 8)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contenido.add_child(rejilla)
	for i in range(_circuito_actual.size()):
		var boton := _crear_boton("", Vector2(82, 66))
		boton.add_theme_font_size_override("font_size", 25)
		boton.tooltip_text = "Tramo %d: clic para girar 90°." % (i + 1)
		if i == 0:
			_resaltar_terminal_circuito(boton, Color(0.2, 0.82, 0.92))
		elif i == _circuito_actual.size() - 1:
			_resaltar_terminal_circuito(boton, Color(1.0, 0.72, 0.28))
		boton.pressed.connect(_girar_pista.bind(i))
		rejilla.add_child(boton)
		_botones_circuito.append(boton)
	_actualizar_circuito()

func _resaltar_terminal_circuito(boton: Button, color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.12, 0.15)
	normal.border_color = color
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(5)
	boton.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.09, 0.24, 0.29)
	boton.add_theme_stylebox_override("hover", hover)

func _girar_pista(indice: int) -> void:
	_circuito_actual[indice] = _rotar_mascara(_circuito_actual[indice])
	_actualizar_circuito()
	_reproducir_sfx("beep_boton")

func _actualizar_circuito() -> void:
	for i in range(_botones_circuito.size()):
		var marca := _glifo_circuito(_circuito_actual[i])
		if i == 0:
			marca = "IN\n" + marca
		elif i == _circuito_actual.size() - 1:
			marca = "OUT\n" + marca
		_botones_circuito[i].text = marca

func _mostrar_pista_circuito() -> void:
	var pistas := [
		"BITÁCORA 01 // IN y OUT marcan el origen y el destino. Empieza observando esos dos terminales.",
		"BITÁCORA 02 // Cada conexión debe continuar en el tramo vecino; un extremo sin pareja interrumpe el flujo.",
		"BITÁCORA 03 // Forma un recorrido continuo por la cuadrícula desde IN, arriba a la izquierda, hasta OUT, abajo a la derecha."
	]
	if _indice_pista_circuito >= pistas.size():
		return
	_estado.text = pistas[_indice_pista_circuito]
	_estado.add_theme_color_override("font_color", Color(1.0, 0.78, 0.32))
	_indice_pista_circuito += 1
	_boton_pista.visible = false

func _bit_direccion(delta: Vector2i) -> int:
	if delta == Vector2i(1, 0):
		return DERECHA
	if delta == Vector2i(-1, 0):
		return IZQUIERDA
	if delta == Vector2i(0, 1):
		return ABAJO
	return ARRIBA

func _bit_opuesto(bit: int) -> int:
	match bit:
		ARRIBA:
			return ABAJO
		DERECHA:
			return IZQUIERDA
		ABAJO:
			return ARRIBA
		_:
			return DERECHA

func _rotar_mascara(mascara: int) -> int:
	return ((mascara << 1) & 15) | (mascara >> 3)

func _glifo_circuito(mascara: int) -> String:
	if mascara == ARRIBA:
		return "↑"
	if mascara == DERECHA:
		return "→"
	if mascara == ABAJO:
		return "↓"
	if mascara == IZQUIERDA:
		return "←"
	if mascara == (ARRIBA | ABAJO):
		return "↕"
	if mascara == (DERECHA | IZQUIERDA):
		return "↔"
	if mascara == (ARRIBA | DERECHA):
		return "└"
	if mascara == (DERECHA | ABAJO):
		return "┌"
	if mascara == (ABAJO | IZQUIERDA):
		return "┐"
	if mascara == (IZQUIERDA | ARRIBA):
		return "┘"
	return "·"

func _construir_energia() -> void:
	_instrucciones().text = "Ajusta cada canal al porcentaje de salida indicado."
	var cantidad := 2 + dificultad
	for indice in range(cantidad):
		var objetivo := randi_range(1, 9) * 10
		_niveles_objetivo.append(objetivo)
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		_contenido.add_child(fila)

		var nombre := Label.new()
		nombre.text = "CANAL %d → %d%%" % [indice + 1, objetivo]
		nombre.custom_minimum_size = Vector2(150, 0)
		fila.add_child(nombre)

		var control := HSlider.new()
		control.min_value = 0
		control.max_value = 100
		control.step = 5
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inicial := randi_range(0, 20) * 5
		if inicial == objetivo:
			inicial = (inicial + 25) % 100
		control.value = inicial
		fila.add_child(control)

		var lectura := Label.new()
		lectura.text = "%d%%" % inicial
		lectura.custom_minimum_size = Vector2(52, 0)
		lectura.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		fila.add_child(lectura)
		control.value_changed.connect(_actualizar_lectura_energia.bind(lectura))
		_controles_energia.append(control)

func _actualizar_lectura_energia(valor: float, lectura: Label) -> void:
	lectura.text = "%d%%" % int(round(valor))
	_reproducir_sfx("beep_teclado")

func _construir_codigo() -> void:
	var instrucciones := _instrucciones()
	var longitud := 3 + dificultad
	var pistas: Array[String] = []
	for _indice in range(longitud):
		var digito := randi_range(1, 9)
		_codigo_objetivo += str(digito)
		if randf() < 0.5:
			var parte := randi_range(0, digito)
			pistas.append("%d+%d" % [parte, digito - parte])
		else:
			var minuendo := randi_range(digito, 9)
			pistas.append("%d-%d" % [minuendo, minuendo - digito])
	var texto_pistas := ""
	for indice in range(pistas.size()):
		if indice > 0:
			texto_pistas += "  |  "
		texto_pistas += pistas[indice]
	instrucciones.text = "Resuelve las operaciones en orden e introduce cada resultado: %s" % texto_pistas

	var teclado := GridContainer.new()
	teclado.columns = 3
	teclado.add_theme_constant_override("h_separation", 8)
	teclado.add_theme_constant_override("v_separation", 8)
	teclado.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contenido.add_child(teclado)
	for tecla in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "⌫"]:
		var boton := _crear_boton(tecla, Vector2(74, 42))
		boton.pressed.connect(_tecla_codigo.bind(tecla))
		teclado.add_child(boton)
	_entrada_label.text = "Código: "

func _construir_diagnostico() -> void:
	_instrucciones().text = "Los interruptores cambian su bus y los buses vecinos. Deja los tres en verde."
	var configuracion := 7
	var orden_interruptores: Array[int] = [0, 1, 2]
	orden_interruptores.shuffle()
	for indice in range(dificultad):
		var interruptor := orden_interruptores[indice]
		for bus in range(3):
			if abs(bus - interruptor) <= 1:
				configuracion = configuracion ^ (1 << bus)
	for indice in range(3):
		_diagnostico_estado.append((configuracion & (1 << indice)) != 0)
		var boton := _crear_boton("", Vector2(150, 88))
		boton.add_theme_font_size_override("font_size", 16)
		boton.pressed.connect(_alternar_diagnostico.bind(indice))
		_presentacion.add_child(boton)
		_botones_diagnostico.append(boton)
	_actualizar_diagnostico()

func _alternar_diagnostico(indice: int) -> void:
	_reproducir_sfx("beep_boton")
	for bus in range(_diagnostico_estado.size()):
		if abs(bus - indice) <= 1:
			_diagnostico_estado[bus] = not _diagnostico_estado[bus]
	_actualizar_diagnostico()

func _actualizar_diagnostico() -> void:
	var estables := 0
	for indice in range(_diagnostico_estado.size()):
		var activo := _diagnostico_estado[indice]
		if activo:
			estables += 1
		_botones_diagnostico[indice].text = "BUS %s\n%s" % [
			["A", "B", "C"][indice],
			"● ESTABLE" if activo else "● SIN TENSIÓN"
		]
		_botones_diagnostico[indice].modulate = Color(0.55, 1.0, 0.72) if activo else Color(1.0, 0.48, 0.4)
	_entrada_label.text = "BUSES ESTABLES: %d / 3" % estables

func _tecla_codigo(tecla: String) -> void:
	_reproducir_sfx("beep_teclado")
	if tecla == "C":
		_codigo_entrada = ""
	elif tecla == "⌫":
		_codigo_entrada = _codigo_entrada.left(maxi(0, _codigo_entrada.length() - 1))
	elif _codigo_entrada.length() < _codigo_objetivo.length():
		_codigo_entrada += tecla
	_entrada_label.text = "Código: %s" % _codigo_entrada

func _comprobar() -> void:
	if _finalizado:
		return
	match tipo_puzzle:
		"circuitos":
			if _circuito_actual == _circuito_objetivo:
				_resolver()
			else:
				_error("Sin continuidad: revisa que cada flecha se una con el tramo vecino entre IN y OUT.")
		"energia":
			var correcto := true
			for i in range(_controles_energia.size()):
				if int(round(_controles_energia[i].value)) != _niveles_objetivo[i]:
					correcto = false
					break
			if correcto:
				_resolver()
			else:
				_error("Los niveles no coinciden. Ajusta los canales e inténtalo otra vez.")
		"codigo":
			if _codigo_entrada == _codigo_objetivo:
				_resolver()
			else:
				_error("Código incorrecto. Revisa las operaciones.")
				_codigo_entrada = ""
				_entrada_label.text = "Código: "
		"diagnostico":
			var todos_estables := true
			for activo in _diagnostico_estado:
				if not activo:
					todos_estables = false
					break
			if todos_estables:
				_resolver()
			else:
				_error("Aún hay buses sin tensión. Revisa los indicadores.")
		"secuencia", "colores", "memoria":
			if _respuesta.size() == _secuencia.size():
				_validar_secuencia()
			else:
				_error("Completa la secuencia antes de verificar.")

func _crear_boton(texto: String, tamano: Vector2) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.custom_minimum_size = tamano
	boton.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.12, 0.15)
	normal.border_color = Color(0.15, 0.4, 0.48)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	boton.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.09, 0.24, 0.29)
	boton.add_theme_stylebox_override("hover", hover)
	return boton

func _nombre_tipo_puzzle() -> String:
	match tipo_puzzle:
		"circuitos":
			return "CONEXIÓN DE CIRCUITOS"
		"secuencia":
			return "SECUENCIA NUMÉRICA"
		"colores":
			return "PATRÓN DE COLORES"
		"energia":
			return "CONTROL DE ENERGÍA"
		"memoria":
			return "MEMORIA VISUAL"
		"codigo":
			return "CÓDIGO DE SEGURIDAD"
		"diagnostico":
			return "DIAGNÓSTICO DE BUSES"
		_:
			return "SISTEMA DE ACCESO"

func _resolver() -> void:
	if _finalizado:
		return
	_finalizado = true
	_estado.text = "ACCESO AUTORIZADO"
	_estado.add_theme_color_override("font_color", Color(0.25, 1.0, 0.48))
	_reproducir_sfx("critico_exito")
	desafio_resuelto.emit()
	await get_tree().create_timer(0.8, true).timeout
	cerrado.emit()
	queue_free()

func _error(mensaje: String) -> void:
	_estado.text = mensaje
	_estado.add_theme_color_override("font_color", Color(1.0, 0.3, 0.25))
	_reproducir_sfx("critico_fallo")

func _cerrar() -> void:
	if _finalizado:
		return
	_finalizado = true
	_reproducir_sfx("beep_boton")
	cerrado.emit()
	queue_free()

func _process(delta: float) -> void:
	_tiempo_desafio += delta
	if tipo_puzzle == "circuitos" and _indice_pista_circuito < 3:
		var siguiente_pista := float((_indice_pista_circuito + 1) * 45)
		if _tiempo_desafio >= siguiente_pista:
			_boton_pista.text = "VER PISTA %d" % (_indice_pista_circuito + 1)
			_boton_pista.visible = true

	if not _secuencia_visible:
		return
	_tiempo_secuencia -= delta
	if _tiempo_secuencia > 0.0:
		return
	_secuencia_visible = false
	for hijo in _presentacion.get_children():
		hijo.queue_free()
	_estado.text = "REPRODUCE LA SECUENCIA"
	_estado.add_theme_color_override("font_color", Color(0.32, 0.86, 0.96))
	for boton in _botones_entrada:
		boton.disabled = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cerrar()

func _reproducir_sfx(clave: String) -> void:
	var audio := get_tree().root.find_child("SistemaAudio", true, false)
	if audio != null and audio.has_method("reproducir_sfx_2d"):
		audio.call("reproducir_sfx_2d", clave)
