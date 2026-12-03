class_name Tutorial extends Control
# Tutorial explicativo de ULTIMO TURNO.
# Todo el contenido esta basado en el codigo real del proyecto:
#   game_manager.gd, PANEL.gd, interactuar.gd, personaje.gd,
#   camara_primera.gd, main.gd, project.godot y main.tscn.
#
# Se usa desde menu.gd:
#   - Modo.INICIO_PARTIDA: aparece tras "Nueva partida". Al terminar (o al
#     omitir) se pide iniciar la partida.
#   - Modo.CONSULTA: aparece desde "Como jugar". Al terminar se vuelve al menu.

signal tutorial_terminado(comenzar_partida: bool)

enum Modo { INICIO_PARTIDA, CONSULTA }

# --- Paleta del juego (sacada de PANEL.gd y main.tscn) ---
const COL_FONDO := Color(0.018, 0.035, 0.052)
const COL_MARCO := Color(0.055, 0.095, 0.125)
const COL_DIAL := Color(0.075, 0.12, 0.15)
const COL_CONSOLA := Color(0.09, 0.145, 0.18)
const COL_ESTRUCTURA := Color(0.16, 0.25, 0.29)
const COL_TEXTO := Color(0.89, 0.95, 0.98)
const COL_VERDE := Color(0.2, 0.78, 0.72)

# Mismos colores en formato BBCode para el RichTextLabel
const V := "[color=#35cfc0]"
const FIN := "[/color]"

# Se debe asignar ANTES de añadir el nodo al arbol (add_child).
var modo: Modo = Modo.INICIO_PARTIDA
var paso: int = 0
var _pasos: Array[Dictionary] = []
var _puntos: Array[ColorRect] = []

@onready var etiqueta_paso: Label = %EtiquetaPaso
@onready var titulo: Label = %Titulo
@onready var ilustracion: Control = %Ilustracion
@onready var texto: RichTextLabel = %Texto
@onready var contenedor_puntos: HBoxContainer = %Puntos
@onready var tarjeta: PanelContainer = %Tarjeta
@onready var boton_omitir: Button = %BotonOmitir
@onready var boton_anterior: Button = %BotonAnterior
@onready var boton_siguiente: Button = %BotonSiguiente
@onready var boton_comenzar: Button = %BotonComenzar

func _ready() -> void:
	_construir_pasos()
	_aplicar_estilo()
	_crear_puntos()

	# Conexion de señales de los botones
	boton_omitir.pressed.connect(_on_omitir_pressed)
	boton_anterior.pressed.connect(_on_anterior_pressed)
	boton_siguiente.pressed.connect(_on_siguiente_pressed)
	boton_comenzar.pressed.connect(_on_comenzar_pressed)

	# Textos de botones segun el modo
	if modo == Modo.INICIO_PARTIDA:
		boton_omitir.text = "Omitir tutorial"
		boton_comenzar.text = "Comenzar partida"
	else:
		boton_omitir.text = "Cerrar"
		boton_comenzar.text = "Volver al menú"

	_mostrar_paso()

# ------------------------------------------------------------ navegacion

func _mostrar_paso() -> void:
	var datos: Dictionary = _pasos[paso]
	etiqueta_paso.text = "PASO %d / %d" % [paso + 1, _pasos.size()]
	titulo.text = datos["titulo"]
	ilustracion.set("modo", datos["ilustracion"])
	texto.text = datos["texto"]

	var es_ultimo := paso == _pasos.size() - 1
	boton_anterior.disabled = paso == 0
	boton_siguiente.visible = not es_ultimo
	boton_comenzar.visible = es_ultimo

	for i in range(_puntos.size()):
		_puntos[i].color = COL_VERDE if i == paso else COL_ESTRUCTURA

	# Dejar el foco en el boton principal para poder usar Enter / Espacio
	if es_ultimo:
		boton_comenzar.grab_focus()
	else:
		boton_siguiente.grab_focus()

func _on_siguiente_pressed() -> void:
	if paso < _pasos.size() - 1:
		paso += 1
		_mostrar_paso()

func _on_anterior_pressed() -> void:
	if paso > 0:
		paso -= 1
		_mostrar_paso()

func _on_omitir_pressed() -> void:
	_terminar()

func _on_comenzar_pressed() -> void:
	_terminar()

func _terminar() -> void:
	# En INICIO_PARTIDA (omitir o comenzar) se inicia la partida.
	# En CONSULTA solo se vuelve al menu.
	tutorial_terminado.emit(modo == Modo.INICIO_PARTIDA)

# ------------------------------------------------------------ contenido

func _construir_pasos() -> void:
	_pasos = [
		{
			"titulo": "Aguanta 05:00",
			"ilustracion": "objetivo",
			"texto": "Mantén operativos los cuatro paneles. Todos se calientan con el tiempo.",
		},
		{
			"titulo": "Estabiliza los paneles",
			"ilustracion": "partida",
			"texto": "Acércate y mantén [b]clic izquierdo[/b] para enfriar. Si llega a 100°, mantén [b]E[/b] para reiniciarlo.",
		},
		{
			"titulo": "Muévete y actúa",
			"ilustracion": "controles",
			"texto": "[b]WASD[/b] mover · [b]Ratón[/b] mirar · [b]Shift[/b] correr\n"
				+ "[b]E[/b] usar · [b]Q[/b] herramienta · [b]F[/b] auxilio (una vez)",
		},
		{
			"titulo": "Observa y resuelve",
			"ilustracion": "mecanicas",
			"texto": "Pulsa [b]E[/b] en una puerta para resolver su acceso. [b]Espacio[/b] purga al acertar en verde; elimina sanguijuelas con la llave y [b]Q[/b].",
		},
		{
			"titulo": "Ya estás listo",
			"ilustracion": "ganar",
			"texto": "Prioriza el panel más caliente. Si uno cae, baja la integridad de la sala.",
		},
	]

# ------------------------------------------------------------ estilo

func _aplicar_estilo() -> void:
	# Tarjeta: colores de las consolas / estructura de la sala
	var estilo_tarjeta := StyleBoxFlat.new()
	estilo_tarjeta.bg_color = COL_MARCO
	estilo_tarjeta.border_color = COL_ESTRUCTURA
	estilo_tarjeta.set_border_width_all(2)
	estilo_tarjeta.set_corner_radius_all(6)
	tarjeta.add_theme_stylebox_override("panel", estilo_tarjeta)

	# Textos
	etiqueta_paso.add_theme_color_override("font_color", COL_VERDE)
	etiqueta_paso.add_theme_font_size_override("font_size", 16)
	titulo.add_theme_color_override("font_color", COL_TEXTO)
	titulo.add_theme_font_size_override("font_size", 34)
	texto.add_theme_color_override("default_color", COL_TEXTO)
	texto.add_theme_font_size_override("normal_font_size", 18)
	texto.add_theme_font_size_override("bold_font_size", 18)

	# Botones
	_estilizar_boton(boton_omitir, COL_DIAL, COL_ESTRUCTURA, COL_TEXTO)
	_estilizar_boton(boton_anterior, COL_CONSOLA, COL_ESTRUCTURA, COL_TEXTO)
	_estilizar_boton(boton_siguiente, COL_CONSOLA, COL_VERDE, COL_TEXTO)
	_estilizar_boton(boton_comenzar, Color(0.1, 0.4, 0.22), COL_VERDE, COL_TEXTO)

func _estilizar_boton(boton: Button, fondo: Color, borde: Color, color_texto: Color) -> void:
	boton.add_theme_stylebox_override("normal", _caja_boton(fondo, borde))
	boton.add_theme_stylebox_override("hover", _caja_boton(fondo.lightened(0.15), borde))
	boton.add_theme_stylebox_override("pressed", _caja_boton(fondo.darkened(0.25), borde))
	boton.add_theme_stylebox_override("focus", _caja_boton(fondo.lightened(0.1), COL_TEXTO))
	boton.add_theme_stylebox_override("disabled", _caja_boton(COL_FONDO, COL_CONSOLA))
	boton.add_theme_color_override("font_color", color_texto)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_focus_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", color_texto)
	boton.add_theme_color_override("font_disabled_color", COL_ESTRUCTURA)
	boton.add_theme_font_size_override("font_size", 18)
	boton.custom_minimum_size = Vector2(160, 44)

func _caja_boton(fondo: Color, borde: Color) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = fondo
	caja.border_color = borde
	caja.set_border_width_all(2)
	caja.set_corner_radius_all(4)
	caja.content_margin_left = 18
	caja.content_margin_right = 18
	caja.content_margin_top = 8
	caja.content_margin_bottom = 8
	return caja

func _crear_puntos() -> void:
	# Indicador de progreso: un cuadrado por paso (verde = paso actual)
	for i in range(_pasos.size()):
		var punto := ColorRect.new()
		punto.custom_minimum_size = Vector2(12, 12)
		punto.color = COL_ESTRUCTURA
		contenedor_puntos.add_child(punto)
		_puntos.append(punto)
