class_name GestorPrioridadEmergencias extends Node

enum Prioridad { NINGUNA, PREVENTIVO, ALTO, CRITICO }

signal objetivo_actualizado(estado: Dictionary)

const UMBRAL_PREVENTIVO: float = 50.0
const UMBRAL_ALTO: float = 70.0
const UMBRAL_CRITICO: float = 90.0
const INTERVALO_EVALUACION: float = 0.15
const TOLERANCIA_ETA: float = 6.0
const TOLERANCIA_TEMPERATURA: float = 4.0
const VENTAJA_DISTANCIA: float = 3.0
const TIEMPO_ESTABILIDAD_OBJETIVO: float = 1.0

var game_manager: GameManager
var jugador: Node3D
var _paneles: Array[Node] = []
var _panel_actual: Node3D
var _estado_actual: Dictionary = {}
var _temporizador_evaluacion: float = 0.0
var _tiempo_objetivo_actual: float = 0.0

func configurar(manager: GameManager) -> void:
	game_manager = manager
	jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	_paneles = manager.paneles

	for panel in _paneles:
		if panel.has_signal("panel_apagado"):
			panel.panel_apagado.connect(_on_panel_apagado)
		if panel.has_signal("panel_reiniciado"):
			panel.panel_reiniciado.connect(_on_panel_reiniciado)

	_evaluar_prioridad()

func _process(delta: float) -> void:
	_tiempo_objetivo_actual += delta
	_temporizador_evaluacion += delta
	if _temporizador_evaluacion < INTERVALO_EVALUACION:
		return
	_temporizador_evaluacion = 0.0
	_evaluar_prioridad()

func obtener_objetivo_actual() -> Dictionary:
	return _estado_actual.duplicate()

func _evaluar_prioridad() -> void:
	if jugador == null or not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	if jugador == null:
		_actualizar_objetivo(null, {})
		return

	var candidatos: Array[Dictionary] = []
	var factor_tiempo := 1.0
	if not get_tree().get_nodes_in_group("puertas_abriendose").is_empty():
		factor_tiempo *= PuertaAcceso.FACTOR_PROGRESION_APERTURA
	for nodo in _paneles:
		if not is_instance_valid(nodo) or not nodo is Node3D:
			continue
		var panel := nodo as Node3D
		var estado := _crear_estado_panel(panel, factor_tiempo)
		if int(estado["prioridad"]) > Prioridad.NINGUNA:
			candidatos.append(estado)

	var mejor: Dictionary = {}
	for candidato in candidatos:
		if mejor.is_empty() or _es_mas_urgente(candidato, mejor):
			mejor = candidato

	if mejor.is_empty():
		_actualizar_objetivo(null, {})
		return

	if _panel_actual == null or not is_instance_valid(_panel_actual):
		_actualizar_objetivo(mejor["panel"], mejor)
		return

	var estado_actual := _buscar_estado_panel(candidatos, _panel_actual)
	if estado_actual.is_empty():
		_actualizar_objetivo(mejor["panel"], mejor)
		return

	if mejor["panel"] == _panel_actual:
		_estado_actual = estado_actual
		objetivo_actualizado.emit(_estado_actual.duplicate())
		return

	var prioridad_mejor := int(mejor["prioridad"])
	var prioridad_actual := int(estado_actual["prioridad"])
	if prioridad_mejor > prioridad_actual or _debe_cambiar_objetivo(estado_actual, mejor):
		_actualizar_objetivo(mejor["panel"], mejor)
	else:
		_estado_actual = estado_actual
		objetivo_actualizado.emit(_estado_actual.duplicate())

func _crear_estado_panel(panel: Node3D, factor_tiempo: float) -> Dictionary:
	var calor := float(panel.get("calor"))
	var apagado := bool(panel.get("apagado"))
	var tasa := maxf(
		(float(panel.get("tasa_generacion")) + float(panel.get("tasa_extra"))) * factor_tiempo, 0.0)
	var eta_disponible := apagado or tasa > 0.0
	var segundos_colapso := 0.0
	if not apagado:
		segundos_colapso = maxf(100.0 - calor, 0.0) / tasa if tasa > 0.0 else 1.0e12

	var prioridad := Prioridad.NINGUNA
	if apagado or calor >= UMBRAL_CRITICO:
		prioridad = Prioridad.CRITICO
	elif calor >= UMBRAL_ALTO:
		prioridad = Prioridad.ALTO
	elif calor >= UMBRAL_PREVENTIVO:
		prioridad = Prioridad.PREVENTIVO

	var nombre := str(panel.get("nombre_sistema"))
	if nombre.is_empty():
		nombre = panel.name
	nombre = nombre.to_upper()
	var mensaje := "REVISA %s" % nombre
	if apagado:
		mensaje = "%s COLAPSADO — REINICIO URGENTE" % nombre
	elif prioridad == Prioridad.CRITICO and panel.name == "SoporteVital":
		mensaje = "SOPORTE VITAL EN RIESGO"
	elif prioridad == Prioridad.CRITICO:
		mensaje = "%s EN RIESGO DE COLAPSO" % nombre
	elif prioridad == Prioridad.ALTO:
		mensaje = "DIRÍGETE A %s" % nombre

	return {
		"panel": panel,
		"nombre": nombre,
		"prioridad": prioridad,
		"prioridad_texto": _texto_prioridad(prioridad),
		"temperatura": calor,
		"apagado": apagado,
		"distancia": jugador.global_position.distance_to(panel.global_position),
		"segundos_colapso": segundos_colapso,
		"eta_disponible": eta_disponible,
		"mensaje": mensaje
	}

func _texto_prioridad(prioridad: int) -> String:
	match prioridad:
		Prioridad.CRITICO:
			return "CRÍTICO"
		Prioridad.ALTO:
			return "ALTO"
		Prioridad.PREVENTIVO:
			return "PREVENTIVO"
	return "ESTABLE"

func _es_mas_urgente(a: Dictionary, b: Dictionary) -> bool:
	var prioridad_a := int(a["prioridad"])
	var prioridad_b := int(b["prioridad"])
	if prioridad_a != prioridad_b:
		return prioridad_a > prioridad_b

	var eta_a := float(a["segundos_colapso"])
	var eta_b := float(b["segundos_colapso"])
	if absf(eta_a - eta_b) > TOLERANCIA_ETA:
		return eta_a < eta_b

	var calor_a := float(a["temperatura"])
	var calor_b := float(b["temperatura"])
	if absf(calor_a - calor_b) > TOLERANCIA_TEMPERATURA:
		return calor_a > calor_b

	return float(a["distancia"]) < float(b["distancia"])

func _debe_cambiar_objetivo(actual: Dictionary, candidato: Dictionary) -> bool:
	if int(candidato["prioridad"]) != int(actual["prioridad"]):
		return int(candidato["prioridad"]) > int(actual["prioridad"])
	if _tiempo_objetivo_actual < TIEMPO_ESTABILIDAD_OBJETIVO:
		return false

	var eta_actual := float(actual["segundos_colapso"])
	var eta_candidato := float(candidato["segundos_colapso"])
	if eta_actual - eta_candidato > TOLERANCIA_ETA:
		return true
	if eta_candidato - eta_actual > TOLERANCIA_ETA:
		return false

	var calor_actual := float(actual["temperatura"])
	var calor_candidato := float(candidato["temperatura"])
	if calor_candidato - calor_actual > TOLERANCIA_TEMPERATURA:
		return true
	if calor_actual - calor_candidato > TOLERANCIA_TEMPERATURA:
		return false

	return float(actual["distancia"]) - float(candidato["distancia"]) > VENTAJA_DISTANCIA

func _buscar_estado_panel(candidatos: Array[Dictionary], panel_objetivo: Node3D) -> Dictionary:
	for candidato in candidatos:
		if candidato["panel"] == panel_objetivo:
			return candidato
	return {}

func _actualizar_objetivo(panel: Node3D, estado: Dictionary) -> void:
	if panel == null and _panel_actual == null and _estado_actual.is_empty():
		return
	_panel_actual = panel
	_estado_actual = estado
	_tiempo_objetivo_actual = 0.0
	objetivo_actualizado.emit(_estado_actual.duplicate())

func _on_panel_apagado(_panel: Node3D) -> void:
	_evaluar_prioridad()

func _on_panel_reiniciado(_panel: Node3D) -> void:
	_evaluar_prioridad()
