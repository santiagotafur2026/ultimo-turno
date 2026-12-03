class_name NivelProtocolo extends Node3D
# ==============================================================================
# NIVEL: PROTOCOLO DE CONTENCIÓN — «ÚLTIMO TURNO»
# ==============================================================================
# Diseño de Nivel Profesional: Instalación Subterránea Sellada y Continua.
# ARQUITECTURA HERMÉTICA: Todos los suelos, muros y techos se unen sin fisuras.
# Cero huecos al vacío exterior.
# ==============================================================================

# Paleta cromática oficial del nivel
const COL_CARBON := Color(0.05, 0.06, 0.075)       # #0D0F13 Negro carbón
const COL_ACERO := Color(0.24, 0.27, 0.30)         # #3D454D Gris acero
const COL_AZUL_TECH := Color(0.04, 0.48, 0.98)     # #087FFF Azul tecnológico
const COL_CIAN_FRIO := Color(0.0, 0.88, 1.0)       # #00E5FF Cian brillante
const COL_NARANJA_CORE := Color(1.0, 0.45, 0.0)     # #FF7A00 Naranja térmico
const COL_ROJO_EMERGENCIA := Color(1.0, 0.14, 0.14) # #FF2424 Rojo emergencia
const COL_AMARILLO_HAZARD := Color(1.0, 0.82, 0.2)  # #FFD133 Amarillo industrial
const COL_VERDE_OK := Color(0.2, 0.88, 0.45)       # #33E073 Verde operativo

# Referencias a sistemas
var manager: GameManager = null
var camara: Camera3D = null
var jugador: CharacterBody3D = null
var sistema_audio: SistemaAudio = null

# Elementos dinámicos del nivel
var nucleo_reactor: MeshInstance3D = null
var luz_reactor: OmniLight3D = null
var anillo_reactor_1: MeshInstance3D = null
var anillo_reactor_2: MeshInstance3D = null
var aspas_ventilador: MeshInstance3D = null
var chispas_subestacion: CPUParticles3D = null
var luz_chispa: OmniLight3D = null

# Colecciones para progresión visual en 5 minutos
var luces_emergencia_nivel: Array[OmniLight3D] = []
var luces_normales_nivel: Array[OmniLight3D] = []

var tiempo_nivel: float = 0.0
var _timer_chispa: float = 0.0
var _timer_sacudida: float = 0.0

# Materiales PBR
var mat_suelo_metal: StandardMaterial3D
var mat_rejilla: StandardMaterial3D
var mat_muro_industrial: StandardMaterial3D
var mat_muro_carbon: StandardMaterial3D
var mat_energia_carbon: StandardMaterial3D
var mat_energia_naranja: StandardMaterial3D
var mat_energia_cobre: StandardMaterial3D
var mat_energia_suelo: StandardMaterial3D
var mat_refrig_blanco: StandardMaterial3D
var mat_refrig_gris: StandardMaterial3D
var mat_refrig_mint: StandardMaterial3D
var mat_refrig_cian: StandardMaterial3D
var mat_refrig_suelo: StandardMaterial3D
var mat_comms_antracita: StandardMaterial3D
var mat_comms_purpura: StandardMaterial3D
var mat_comms_magenta: StandardMaterial3D
var mat_comms_suelo: StandardMaterial3D
var mat_soporte_beige: StandardMaterial3D
var mat_soporte_oliva: StandardMaterial3D
var mat_soporte_amarillo: StandardMaterial3D
var mat_soporte_suelo: StandardMaterial3D
var mat_columna: StandardMaterial3D
var mat_hazard: StandardMaterial3D
var mat_reactor_core: StandardMaterial3D
var mat_reactor_anillos: StandardMaterial3D
var mat_tubo_naranja: StandardMaterial3D
var mat_tubo_cian: StandardMaterial3D
var mat_acero_brillante: StandardMaterial3D
var mat_pantalla_monitor: StandardMaterial3D
var mat_hielo: StandardMaterial3D
var mat_foliage: StandardMaterial3D
var mat_maceta: StandardMaterial3D
var mat_cuadro_boceto: StandardMaterial3D
var mat_luz_calida: StandardMaterial3D

func _ready() -> void:
	_inicializar_materiales()
	_desactivar_geometria_antigua()
	_reposicionar_paneles_oficiales()
	_construir_envolvente_subterranea()
	_construir_centro_operaciones()
	_construir_camara_reactor()
	_construir_subestacion_electrica()
	_construir_complejo_refrigeracion()
	_construir_sala_seguridad()
	_construir_red_corredores()
	_construir_atajos_perimetrales()
	_instalar_puertas_acceso()
	_instalar_estaciones_de_purga()
	_instalar_decoracion_general()
	_conectar_sistemas()

func _conectar_sistemas() -> void:
	manager = get_tree().get_first_node_in_group("game_manager") as GameManager
	camara = get_viewport().get_camera_3d()
	jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D

	# Inicializar sistema de audio ambiental e interactivo
	sistema_audio = SistemaAudio.new()
	add_child(sistema_audio)
	sistema_audio.vincular_nivel_y_sistemas(self, manager, jugador)

func _inicializar_materiales() -> void:
	mat_suelo_metal = StandardMaterial3D.new()
	mat_suelo_metal.albedo_color = Color(0.98, 0.98, 0.98)
	mat_suelo_metal.metallic = 0.12
	mat_suelo_metal.roughness = 0.88

	mat_rejilla = StandardMaterial3D.new()
	mat_rejilla.albedo_color = Color(0.98, 0.98, 0.98)
	mat_rejilla.metallic = 0.12
	mat_rejilla.roughness = 0.88

	mat_muro_industrial = StandardMaterial3D.new()
	mat_muro_industrial.albedo_color = COL_ACERO
	mat_muro_industrial.metallic = 0.3
	mat_muro_industrial.roughness = 0.72

	mat_muro_carbon = StandardMaterial3D.new()
	mat_muro_carbon.albedo_color = Color(0.08, 0.095, 0.115)
	mat_muro_carbon.metallic = 0.22
	mat_muro_carbon.roughness = 0.75

	mat_energia_carbon = _crear_material_acabado(Color(0.17, 0.18, 0.19), 0.12, 0.72, 0.08)
	mat_energia_naranja = _crear_material_acabado(Color(0.47, 0.22, 0.11), 0.08, 0.72, 0.08)
	mat_energia_cobre = _crear_material_acabado(Color(0.48, 0.30, 0.21), 0.28, 0.62, 0.08)
	mat_energia_suelo = _crear_material_acabado(Color(0.98, 0.98, 0.98), 0.12, 0.88)

	mat_refrig_blanco = _crear_material_acabado(Color(0.76, 0.77, 0.71), 0.08, 0.76, 0.08)
	mat_refrig_gris = _crear_material_acabado(Color(0.45, 0.52, 0.54), 0.12, 0.72, 0.08)
	mat_refrig_mint = _crear_material_acabado(Color(0.28, 0.48, 0.38), 0.08, 0.74, 0.08)
	mat_refrig_cian = _crear_material_acabado(Color(0.20, 0.46, 0.54), 0.15, 0.62, 0.08)
	mat_refrig_suelo = _crear_material_acabado(Color(0.98, 0.98, 0.98), 0.12, 0.88)

	mat_comms_antracita = _crear_material_acabado(Color(0.16, 0.16, 0.19), 0.10, 0.72, 0.08)
	mat_comms_purpura = _crear_material_acabado(Color(0.34, 0.27, 0.43), 0.08, 0.72, 0.08)
	mat_comms_magenta = _crear_material_acabado(Color(0.48, 0.20, 0.38), 0.08, 0.66, 0.08)
	mat_comms_suelo = _crear_material_acabado(Color(0.98, 0.98, 0.98), 0.12, 0.88)

	mat_soporte_beige = _crear_material_acabado(Color(0.58, 0.51, 0.37), 0.08, 0.76, 0.08)
	mat_soporte_oliva = _crear_material_acabado(Color(0.34, 0.38, 0.22), 0.08, 0.74, 0.08)
	mat_soporte_amarillo = _crear_material_acabado(Color(0.52, 0.40, 0.16), 0.12, 0.68, 0.08)
	mat_soporte_suelo = _crear_material_acabado(Color(0.98, 0.98, 0.98), 0.12, 0.88)

	mat_columna = StandardMaterial3D.new()
	mat_columna.albedo_color = Color(0.2, 0.23, 0.26)
	mat_columna.metallic = 0.45
	mat_columna.roughness = 0.62

	mat_hazard = StandardMaterial3D.new()
	mat_hazard.albedo_color = COL_AMARILLO_HAZARD
	mat_hazard.roughness = 0.35
	mat_hazard.emission_enabled = true
	mat_hazard.emission = Color(0.4, 0.32, 0.05)
	mat_hazard.emission_energy_multiplier = 0.4

	mat_reactor_core = StandardMaterial3D.new()
	mat_reactor_core.albedo_color = Color(1.0, 0.4, 0.05)
	mat_reactor_core.emission_enabled = true
	mat_reactor_core.emission = Color(1.0, 0.35, 0.02)
	mat_reactor_core.emission_energy_multiplier = 2.2
	mat_reactor_core.roughness = 0.15

	mat_reactor_anillos = StandardMaterial3D.new()
	mat_reactor_anillos.albedo_color = Color(0.12, 0.13, 0.15)
	mat_reactor_anillos.metallic = 0.78
	mat_reactor_anillos.roughness = 0.4

	mat_tubo_naranja = StandardMaterial3D.new()
	mat_tubo_naranja.albedo_color = COL_NARANJA_CORE
	mat_tubo_naranja.metallic = 0.6
	mat_tubo_naranja.roughness = 0.4

	mat_tubo_cian = StandardMaterial3D.new()
	mat_tubo_cian.albedo_color = Color(0.08, 0.58, 0.72)
	mat_tubo_cian.metallic = 0.45
	mat_tubo_cian.roughness = 0.5
	mat_tubo_cian.emission_enabled = true
	mat_tubo_cian.emission = Color(0.02, 0.3, 0.4)
	mat_tubo_cian.emission_energy_multiplier = 0.45

	mat_acero_brillante = StandardMaterial3D.new()
	mat_acero_brillante.albedo_color = Color(0.38, 0.42, 0.46)
	mat_acero_brillante.metallic = 0.65
	mat_acero_brillante.roughness = 0.42

	mat_pantalla_monitor = StandardMaterial3D.new()
	mat_pantalla_monitor.albedo_color = Color(0.03, 0.14, 0.16)
	mat_pantalla_monitor.emission_enabled = true
	mat_pantalla_monitor.emission = Color(0.08, 0.5, 0.55)
	mat_pantalla_monitor.emission_energy_multiplier = 0.85
	mat_pantalla_monitor.roughness = 0.2

	mat_hielo = StandardMaterial3D.new()
	mat_hielo.albedo_color = Color(0.65, 0.88, 0.95, 0.85)
	mat_hielo.roughness = 0.08
	mat_hielo.metallic = 0.1
	mat_hielo.specular = 0.95

	# Materiales para decoración y vegetación hidropónica
	mat_foliage = StandardMaterial3D.new()
	mat_foliage.albedo_color = Color(0.18, 0.72, 0.32)
	mat_foliage.roughness = 0.6
	mat_foliage.emission_enabled = true
	mat_foliage.emission = Color(0.08, 0.35, 0.14)
	mat_foliage.emission_energy_multiplier = 0.35

	mat_maceta = StandardMaterial3D.new()
	mat_maceta.albedo_color = Color(0.12, 0.14, 0.16)
	mat_maceta.metallic = 0.7
	mat_maceta.roughness = 0.4

	mat_cuadro_boceto = StandardMaterial3D.new()
	mat_cuadro_boceto.albedo_color = Color(0.03, 0.16, 0.22)
	mat_cuadro_boceto.emission_enabled = true
	mat_cuadro_boceto.emission = Color(0.06, 0.42, 0.52)
	mat_cuadro_boceto.emission_energy_multiplier = 0.7

	mat_luz_calida = StandardMaterial3D.new()
	mat_luz_calida.albedo_color = Color(1.0, 0.92, 0.7)
	mat_luz_calida.emission_enabled = true
	mat_luz_calida.emission = Color(1.0, 0.92, 0.7)
	mat_luz_calida.emission_energy_multiplier = 1.2

func _crear_material_acabado(color: Color, metal: float, aspereza: float,
		emision: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = aspereza
	if emision > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emision
	return material

func _desactivar_geometria_antigua() -> void:
	var sala_vieja := get_parent().get_node_or_null("SalaControl")
	if sala_vieja != null:
		sala_vieja.queue_free()

	var detalles_viejos := get_parent().get_node_or_null("DetallesArquitectonicos")
	if detalles_viejos != null:
		detalles_viejos.queue_free()

func _reposicionar_paneles_oficiales() -> void:
	var p_energia := get_parent().get_node_or_null("Energia")
	if p_energia != null:
		p_energia.position = Vector3(0.0, 0.0, -30.5)
		p_energia.rotation_degrees = Vector3(0, 0, 0)

	var p_soporte := get_parent().get_node_or_null("SoporteVital")
	if p_soporte != null:
		p_soporte.position = Vector3(26.5, 0.0, -2.0)
		p_soporte.rotation_degrees = Vector3(0, -90, 0)

	var p_refrig := get_parent().get_node_or_null("Refrigeracion")
	if p_refrig != null:
		p_refrig.position = Vector3(-26.5, 0.0, -2.0)
		p_refrig.rotation_degrees = Vector3(0, 90, 0)

	var p_comms := get_parent().get_node_or_null("Comunicaciones")
	if p_comms != null:
		p_comms.position = Vector3(0.0, 0.0, 26.5)
		p_comms.rotation_degrees = Vector3(0, 180, 0)

	var p_jugador := get_parent().get_node_or_null("Personaje")
	if p_jugador != null:
		p_jugador.position = Vector3(0.0, 0.85, 0.0)

	var reloj := get_parent().get_node_or_null("RelojPared")
	if reloj != null:
		reloj.position = Vector3(0.0, 3.4, -6.8)
		reloj.rotation_degrees = Vector3(0, 0, 0)

	var pantalla := get_parent().get_node_or_null("PantallaPared")
	if pantalla != null:
		pantalla.position = Vector3(0.0, 2.05, -6.8)
		pantalla.rotation_degrees = Vector3(0, 0, 0)

# ==============================================================================
# ENVOLVENTE SUBTERRÁNEA TOTAL (Cascarón Exterior Hermético)
# ==============================================================================
func _construir_envolvente_subterranea() -> void:
	# Un gran manto exterior de roca/acero que garantiza oscuridad absoluta
	# y elimina cualquier posible fuga hacia el vacío.
	var env := Node3D.new()
	env.name = "EnvolventeSubterranea"
	add_child(env)

	# Suelo profundo continuo bajo todo el complejo (80m x 80m)
	_crear_bloque_con_colision(env, "SueloRocaProfunda", Vector3(0, -0.6, 0), Vector3(84.0, 0.8, 84.0), mat_suelo_metal)
	# Techo global que sella todo el nivel a Y = 8.5m
	_crear_bloque_con_colision(env, "TechoRocaExterior", Vector3(0, 8.8, 0), Vector3(84.0, 0.8, 84.0), mat_muro_carbon)

# ==============================================================================
# SECTOR 1: CENTRO DE OPERACIONES (Hub Central: 14m x 14m x 4.2m)
# ==============================================================================
func _construir_centro_operaciones() -> void:
	var sec := Node3D.new()
	sec.name = "Sector01_CentroOperaciones"
	add_child(sec)

	# Suelo y Techo del Hub (X: -7.0 a 7.0, Z: -7.0 a 7.0)
	_crear_bloque_con_colision(sec, "SueloHub", Vector3(0, -0.1, 0), Vector3(14.4, 0.2, 14.4), mat_suelo_metal)
	_crear_bloque_con_colision(sec, "TechoHub", Vector3(0, 4.3, 0), Vector3(14.4, 0.2, 14.4), mat_muro_carbon)

	# MURO NORTE (Z = -7.0): Abre vano de 4m de ancho (X: -2.0 a +2.0) hacia el Corredor Norte
	_crear_bloque_con_colision(sec, "MuroNorte_Izq", Vector3(-4.6, 2.1, -7.0), Vector3(5.2, 4.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroNorte_Der", Vector3(4.6, 2.1, -7.0), Vector3(5.2, 4.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "DintelNorte", Vector3(0, 3.75, -7.0), Vector3(4.0, 0.9, 0.6), mat_hazard)

	# MURO SUR (Z = +7.0): Abre vano de 4m (X: -2.0 a +2.0) hacia el Corredor Sur
	_crear_bloque_con_colision(sec, "MuroSur_Izq", Vector3(-4.6, 2.1, 7.0), Vector3(5.2, 4.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroSur_Der", Vector3(4.6, 2.1, 7.0), Vector3(5.2, 4.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "DintelSur", Vector3(0, 3.75, 7.0), Vector3(4.0, 0.9, 0.6), mat_hazard)

	# MURO OESTE (X = -7.0): Abre vano de 4m (Z: -2.0 a +2.0) hacia el Corredor Oeste
	_crear_bloque_con_colision(sec, "MuroOeste_Norte", Vector3(-7.0, 2.1, -4.6), Vector3(0.6, 4.2, 5.2), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroOeste_Sur", Vector3(-7.0, 2.1, 4.6), Vector3(0.6, 4.2, 5.2), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "DintelOeste", Vector3(-7.0, 3.75, 0), Vector3(0.6, 0.9, 4.0), mat_hazard)

	# MURO ESTE (X = +7.0): Abre vano de 4m (Z: -2.0 a +2.0) hacia el Corredor Este
	_crear_bloque_con_colision(sec, "MuroEste_Norte", Vector3(7.0, 2.1, -4.6), Vector3(0.6, 4.2, 5.2), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroEste_Sur", Vector3(7.0, 2.1, 4.6), Vector3(0.6, 4.2, 5.2), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "DintelEste", Vector3(7.0, 3.75, 0), Vector3(0.6, 0.9, 4.0), mat_hazard)

	# 4 Columnas estructurales principales (X: +-4.8, Z: +-4.8)
	for p in [Vector3(-4.8, 2.1, -4.8), Vector3(4.8, 2.1, -4.8), Vector3(-4.8, 2.1, 4.8), Vector3(4.8, 2.1, 4.8)]:
		_crear_bloque_con_colision(sec, "Columna", p, Vector3(1.0, 4.2, 1.0), mat_columna)
		_crear_bloque(sec, "BandaColumna", p + Vector3(0, -0.6, 0), Vector3(1.04, 0.4, 1.04), mat_hazard)

	# Consola Central de Mando
	_crear_bloque_con_colision(sec, "MesaMando", Vector3(0, 0.45, 0), Vector3(3.4, 0.9, 1.8), mat_acero_brillante)
	_crear_bloque(sec, "MonitorNorte", Vector3(0, 0.95, -0.4), Vector3(2.8, 0.2, 0.7), mat_pantalla_monitor)
	_crear_bloque(sec, "MonitorSur", Vector3(0, 0.95, 0.4), Vector3(2.8, 0.2, 0.7), mat_pantalla_monitor)

	# Iluminación de sala central
	var luz_cenital := _crear_luz_omni(sec, "LuzCenitalOps", Vector3(0, 3.8, 0), Color(0.88, 0.94, 1.0), 1.9, 12.0)
	luces_normales_nivel.append(luz_cenital)

	var luz_azul_ops := _crear_luz_omni(sec, "LuzAzulOps", Vector3(0, 2.2, 0), COL_AZUL_TECH, 1.4, 8.5)
	luces_normales_nivel.append(luz_azul_ops)

	# Señalización de orientación clara en paredes
	_crear_rotulo_3d(sec, "▲ SECTOR 02 // CÁMARA DEL REACTOR", Vector3(0, 3.0, -6.6), COL_NARANJA_CORE, 28)
	_crear_rotulo_3d(sec, "► SECTOR 03 // SUBESTACIÓN ELÉCTRICA", Vector3(6.6, 3.0, 0), COL_AZUL_TECH, 26, Vector3(0, -90, 0))
	_crear_rotulo_3d(sec, "◄ SECTOR 04 // COMPLEJO REFRIGERACIÓN", Vector3(-6.6, 3.0, 0), COL_CIAN_FRIO, 26, Vector3(0, 90, 0))
	_crear_rotulo_3d(sec, "▼ SECTOR 05 // SEGURIDAD Y COMUNICACIONES", Vector3(0, 3.0, 6.6), COL_AMARILLO_HAZARD, 26, Vector3(0, 180, 0))

	# Estación de Llave Inglesa
	var est_llave := get_parent().get_node_or_null("EstacionLlave")
	if est_llave != null:
		est_llave.position = Vector3(-4.25, 1.3, -4.8)
		est_llave.rotation_degrees = Vector3(0, 90, 0)

# ==============================================================================
# SECTOR 2: CÁMARA DEL REACTOR (24m x 20m x 7.2m, Z: -14.0 a -34.0)
# ==============================================================================
func _construir_camara_reactor() -> void:
	var sec := Node3D.new()
	sec.name = "Sector02_CamaraReactor"
	add_child(sec)

	# Suelo y Techo de gran altura
	_crear_bloque_con_colision(sec, "SueloReactor", Vector3(0, -0.1, -24.0), Vector3(24.4, 0.2, 20.4), mat_energia_suelo)
	_crear_bloque_con_colision(sec, "TechoReactor", Vector3(0, 7.3, -24.0), Vector3(24.4, 0.2, 20.4), mat_muro_carbon)

	# Núcleo Incandescente, asentado directamente sobre el suelo del sector.
	nucleo_reactor = MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 2.4
	sph.height = 4.8
	nucleo_reactor.mesh = sph
	nucleo_reactor.position = Vector3(0, 2.4, -24.0)
	nucleo_reactor.material_override = mat_reactor_core
	sec.add_child(nucleo_reactor)

	# Anillos de contención magnética
	anillo_reactor_1 = MeshInstance3D.new()
	var tor1 := TorusMesh.new()
	tor1.inner_radius = 3.2
	tor1.outer_radius = 3.5
	anillo_reactor_1.mesh = tor1
	anillo_reactor_1.position = Vector3(0, 2.4, -24.0)
	anillo_reactor_1.material_override = mat_reactor_anillos
	sec.add_child(anillo_reactor_1)

	anillo_reactor_2 = MeshInstance3D.new()
	var tor2 := TorusMesh.new()
	tor2.inner_radius = 3.7
	tor2.outer_radius = 4.0
	anillo_reactor_2.mesh = tor2
	anillo_reactor_2.position = Vector3(0, 2.4, -24.0)
	anillo_reactor_2.rotation_degrees = Vector3(35, 0, 0)
	anillo_reactor_2.material_override = mat_reactor_anillos
	sec.add_child(anillo_reactor_2)

	# Luz Volumétrica del Núcleo
	luz_reactor = _crear_luz_omni(sec, "LuzNucleoReactor", Vector3(0, 4.0, -24.0), COL_NARANJA_CORE, 3.6, 24.0)
	luz_reactor.shadow_enabled = true

	# Mantiene libre el interior; el perímetro solo queda abierto en accesos controlados.
	_construir_perimetro_reactor(sec)

	# Tuberías masivas
	_crear_tubo_industrial(sec, Vector3(-3.5, 4.5, -24.0), Vector3(0, 0, 90), 8.0, 0.45, mat_tubo_naranja)
	_crear_tubo_industrial(sec, Vector3(3.5, 4.5, -24.0), Vector3(0, 0, 90), 8.0, 0.45, mat_tubo_naranja)
	_crear_tubo_industrial(sec, Vector3(0, 6.4, -24.0), Vector3(90, 0, 0), 12.0, 0.6, mat_tubo_naranja)

	# Venteo de vapor y ascuas
	_crear_emisor_vapor(sec, Vector3(0, 0.2, -20.5), Vector3(0, 1, 0), 30, Color(0.95, 0.88, 0.82, 0.35))
	# Venteo de vapor suave lateral y ascuas
	_crear_emisor_vapor(sec, Vector3(-4.8, 0.4, -25.0), Vector3(0, 1, 0), 20, Color(0.95, 0.88, 0.82, 0.12))
	_crear_emisor_ascuas(sec, Vector3(0, 2.5, -24.0), 35)

	# Rótulo de cabecera
	_crear_rotulo_3d(sec, "01 // PANEL DE CONTENCIÓN ENERGÉTICA", Vector3(0, 3.2, -33.6), COL_NARANJA_CORE, 30)

func _construir_perimetro_reactor(padre: Node3D) -> void:
	# Límite norte con vano para el corredor principal.
	_crear_bloque_con_colision(padre, "MuroReactorNorteOeste", Vector3(-7.1, 3.6, -14.0), Vector3(10.2, 7.2, 0.6), mat_energia_carbon)
	_crear_bloque_con_colision(padre, "MuroReactorNorteEste", Vector3(7.1, 3.6, -14.0), Vector3(10.2, 7.2, 0.6), mat_energia_carbon)
	_crear_bloque_con_colision(padre, "DintelReactorNorte", Vector3(0, 5.15, -14.0), Vector3(4.0, 4.1, 0.6), mat_hazard)

	# Laterales con vanos para los dos atajos perimetrales.
	for lado in [-1, 1]:
		var x: float = 12.0 * float(lado)
		_crear_bloque_con_colision(padre, "MuroReactorLateralNorte_%d" % lado, Vector3(x, 3.6, -16.975), Vector3(0.6, 7.2, 5.95), mat_energia_cobre)
		_crear_bloque_con_colision(padre, "MuroReactorLateralSur_%d" % lado, Vector3(x, 3.6, -29.175), Vector3(0.6, 7.2, 10.25), mat_energia_naranja)
		_crear_bloque_con_colision(padre, "DintelReactorLateral_%d" % lado, Vector3(x, 5.15, -22.0), Vector3(0.6, 4.1, 4.1), mat_hazard)

	_crear_bloque_con_colision(padre, "MuroReactorSur", Vector3(0, 3.6, -34.0), Vector3(24.4, 7.2, 0.6), mat_energia_carbon)

func _instalar_puertas_acceso() -> void:
	_crear_puerta_acceso("reactor", "Cámara del Reactor", Vector3(0, 0, -14.0), 0.0, "secuencia", 1)
	_crear_puerta_acceso("subestacion", "Subestación Eléctrica", Vector3(14.0, 0, 0), -PI / 2.0, "colores", 1)
	_crear_puerta_acceso("refrigeracion", "Complejo de Refrigeración", Vector3(-14.0, 0, 0), PI / 2.0, "memoria", 1)
	_crear_puerta_acceso("seguridad", "Seguridad y Comunicaciones", Vector3(0, 0, 14.0), PI, "codigo", 2)
	_crear_puerta_acceso("atajo_reactor_criogenia", "Enlace Reactor–Criogenia", Vector3(-12.0, 0, -22.0), PI / 2.0, "circuitos", 2)
	_crear_puerta_acceso("atajo_reactor_subestacion", "Enlace Reactor–Subestación", Vector3(12.0, 0, -22.0), -PI / 2.0, "energia", 2)
	_crear_puerta_acceso("atajo_criogenia_seguridad", "Enlace Criogenia–Seguridad", Vector3(-10.0, 0, 20.0), PI / 2.0, "diagnostico", 3)
	_crear_puerta_acceso("atajo_subestacion_seguridad", "Enlace Subestación–Seguridad", Vector3(10.0, 0, 20.0), -PI / 2.0, "codigo", 3)

func _crear_puerta_acceso(id: String, nombre: String, posicion: Vector3,
		rotacion_y: float, tipo_puzzle: String, dificultad: int) -> void:
	var puerta := PuertaAcceso.new()
	puerta.configurar(id, nombre, posicion, rotacion_y, tipo_puzzle, dificultad)
	add_child(puerta)

# ==============================================================================
# SECTOR 3: SUBESTACIÓN ELÉCTRICA (18m x 18m x 4.5m, X: 14.0 a 32.0, Z: -9 a +9)
# ==============================================================================
func _construir_subestacion_electrica() -> void:
	var sec := Node3D.new()
	sec.name = "Sector03_SubestacionElectrica"
	add_child(sec)

	# Suelo y Techo
	_crear_bloque_con_colision(sec, "SueloSub", Vector3(23.0, -0.1, 0), Vector3(18.4, 0.2, 18.4), mat_soporte_suelo)
	_crear_bloque_con_colision(sec, "TechoSub", Vector3(23.0, 4.6, 0), Vector3(18.4, 0.2, 18.4), mat_muro_carbon)

	# Muro Este (fondo X = +32.0)
	_crear_bloque_con_colision(sec, "MuroSub_Este", Vector3(32.0, 2.3, 0), Vector3(0.6, 4.6, 18.4), mat_soporte_beige)

	# Muro Oeste (frontera X = +14.0): Abre vano de 4m para Corredor Este (Z: -2.0 a +2.0)
	_crear_bloque_con_colision(sec, "MuroSub_OesteNorte", Vector3(14.0, 2.3, -5.6), Vector3(0.6, 4.6, 7.2), mat_soporte_oliva)
	_crear_bloque_con_colision(sec, "MuroSub_OesteSur", Vector3(14.0, 2.3, 5.6), Vector3(0.6, 4.6, 7.2), mat_soporte_beige)
	_crear_bloque_con_colision(sec, "DintelSub_Oeste", Vector3(14.0, 3.85, 0), Vector3(0.6, 1.5, 4.0), mat_hazard)

	# Muro Norte (Z = -9.0): Abre vano de 4m para Atajo Noreste en X: 18.0 a 22.0
	_crear_bloque_con_colision(sec, "MuroSub_NorteOeste", Vector3(16.0, 2.3, -9.0), Vector3(4.4, 4.6, 0.6), mat_soporte_oliva)
	_crear_bloque_con_colision(sec, "MuroSub_NorteEste", Vector3(27.0, 2.3, -9.0), Vector3(10.4, 4.6, 0.6), mat_soporte_beige)
	_crear_bloque_con_colision(sec, "DintelSub_Norte", Vector3(20.0, 3.85, -9.0), Vector3(4.0, 1.5, 0.6), mat_hazard)

	# Muro Sur (Z = +9.0): Abre vano de 4m para Atajo Sureste en X: 18.0 a 22.0
	_crear_bloque_con_colision(sec, "MuroSub_SurOeste", Vector3(16.0, 2.3, 9.0), Vector3(4.4, 4.6, 0.6), mat_soporte_amarillo)
	_crear_bloque_con_colision(sec, "MuroSub_SurEste", Vector3(27.0, 2.3, 9.0), Vector3(10.4, 4.6, 0.6), mat_soporte_beige)
	_crear_bloque_con_colision(sec, "DintelSub_Sur", Vector3(20.0, 3.85, 9.0), Vector3(4.0, 1.5, 0.6), mat_hazard)

	# Racks de transformadores industriales
	for p in [Vector3(18.5, 1.8, -5.5), Vector3(25.5, 1.8, -5.5), Vector3(18.5, 1.8, 3.5), Vector3(25.5, 1.8, 3.5)]:
		_crear_bloque_con_colision(sec, "Transformador", p, Vector3(2.4, 3.6, 2.2), mat_columna)
		_crear_bloque(sec, "BandaTransf", p + Vector3(0, 1.2, 0), Vector3(2.44, 0.3, 2.24), mat_hazard)

	# Chispas eléctricas
	chispas_subestacion = _crear_emisor_chispas(sec, Vector3(22.0, 3.6, -2.0))
	luz_chispa = _crear_luz_omni(sec, "LuzChispaSub", Vector3(22.0, 3.4, -2.0), Color(0.4, 0.8, 1.0), 0.0, 7.0)

	# Iluminación técnica azul
	var l_sub := _crear_luz_omni(sec, "LuzAzulSub", Vector3(23.0, 3.8, 0), COL_AZUL_TECH, 1.8, 12.0)
	luces_normales_nivel.append(l_sub)

	# Nicho para Panel 02
	_crear_bloque(sec, "RespaldoSoporte", Vector3(31.6, 1.6, -2.0), Vector3(0.6, 3.2, 3.8), mat_columna)
	_crear_rotulo_3d(sec, "02 // CONTROL DE SOPORTE VITAL Y ENERGÍA", Vector3(31.2, 3.2, -2.0), COL_VERDE_OK, 24, Vector3(0, -90, 0))

# ==============================================================================
# SECTOR 4: COMPLEJO DE REFRIGERACIÓN (18m x 18m x 4.5m, X: -32.0 a -14.0, Z: -9 a +9)
# ==============================================================================
func _construir_complejo_refrigeracion() -> void:
	var sec := Node3D.new()
	sec.name = "Sector04_ComplejoRefrigeracion"
	add_child(sec)

	# Suelo y Techo
	_crear_bloque_con_colision(sec, "SueloRefrig", Vector3(-23.0, -0.1, 0), Vector3(18.4, 0.2, 18.4), mat_refrig_suelo)
	_crear_bloque_con_colision(sec, "TechoRefrig", Vector3(-23.0, 4.6, 0), Vector3(18.4, 0.2, 18.4), mat_muro_carbon)

	# Muro Oeste (fondo X = -32.0)
	_crear_bloque_con_colision(sec, "MuroRefrig_Oeste", Vector3(-32.0, 2.3, 0), Vector3(0.6, 4.6, 18.4), mat_refrig_blanco)

	# Muro Este (frontera X = -14.0): Abre vano de 4m para Corredor Oeste (Z: -2.0 a +2.0)
	_crear_bloque_con_colision(sec, "MuroRefrig_EsteNorte", Vector3(-14.0, 2.3, -5.6), Vector3(0.6, 4.6, 7.2), mat_refrig_gris)
	_crear_bloque_con_colision(sec, "MuroRefrig_EsteSur", Vector3(-14.0, 2.3, 5.6), Vector3(0.6, 4.6, 7.2), mat_refrig_gris)
	_crear_bloque_con_colision(sec, "DintelRefrig_Este", Vector3(-14.0, 3.85, 0), Vector3(0.6, 1.5, 4.0), mat_hazard)

	# Muro Norte (Z = -9.0): Abre vano de 4m para Atajo Noroeste en X: -22.0 a -18.0
	_crear_bloque_con_colision(sec, "MuroRefrig_NorteEste", Vector3(-16.0, 2.3, -9.0), Vector3(4.4, 4.6, 0.6), mat_refrig_mint)
	_crear_bloque_con_colision(sec, "MuroRefrig_NorteOeste", Vector3(-27.0, 2.3, -9.0), Vector3(10.4, 4.6, 0.6), mat_refrig_blanco)
	_crear_bloque_con_colision(sec, "DintelRefrig_Norte", Vector3(-20.0, 3.85, -9.0), Vector3(4.0, 1.5, 0.6), mat_hazard)

	# Muro Sur (Z = +9.0): Abre vano de 4m para Atajo Suroeste en X: -22.0 a -18.0
	_crear_bloque_con_colision(sec, "MuroRefrig_SurEste", Vector3(-16.0, 2.3, 9.0), Vector3(4.4, 4.6, 0.6), mat_refrig_cian)
	_crear_bloque_con_colision(sec, "MuroRefrig_SurOeste", Vector3(-27.0, 2.3, 9.0), Vector3(10.4, 4.6, 0.6), mat_refrig_blanco)
	_crear_bloque_con_colision(sec, "DintelRefrig_Sur", Vector3(-20.0, 3.85, 9.0), Vector3(4.0, 1.5, 0.6), mat_hazard)

	# Tuberías criogénicas masivas en techo y muros
	for z_pos in [-6.0, 4.0]:
		_crear_tubo_industrial(sec, Vector3(-23.0, 3.8, z_pos), Vector3(0, 0, 90), 16.0, 0.5, mat_tubo_cian)

	# Turbofán en el muro oeste
	var marco_vent := MeshInstance3D.new()
	var tor_vent := TorusMesh.new()
	tor_vent.inner_radius = 1.7
	tor_vent.outer_radius = 1.95
	marco_vent.mesh = tor_vent
	marco_vent.position = Vector3(-31.6, 2.4, -2.0)
	marco_vent.rotation_degrees = Vector3(0, 0, 90)
	marco_vent.material_override = mat_acero_brillante
	sec.add_child(marco_vent)

	aspas_ventilador = MeshInstance3D.new()
	var box_aspa := BoxMesh.new()
	box_aspa.size = Vector3(0.12, 3.3, 0.45)
	aspas_ventilador.mesh = box_aspa
	aspas_ventilador.position = Vector3(-31.5, 2.4, -2.0)
	aspas_ventilador.material_override = mat_columna
	sec.add_child(aspas_ventilador)

	# Charcos de hielo brillante en el suelo
	_crear_bloque(sec, "PlacaHielo", Vector3(-24.0, 0.02, -1.0), Vector3(6.0, 0.02, 5.0), mat_hielo)

	# Venteo de vapor criogénico blanco
	_crear_emisor_vapor(sec, Vector3(-28.0, 0.8, -5.0), Vector3(1, 0.2, 0), 45, Color(0.7, 0.95, 1.0, 0.4))

	# Iluminación cian helada
	var l_refrig := _crear_luz_omni(sec, "LuzCianRefrig", Vector3(-23.0, 3.8, 0), COL_CIAN_FRIO, 2.2, 13.0)
	luces_normales_nivel.append(l_refrig)

	# Nicho para Panel 03
	_crear_bloque(sec, "RespaldoRefrig", Vector3(-31.6, 1.6, -2.0), Vector3(0.6, 3.2, 3.8), mat_columna)
	_crear_rotulo_3d(sec, "03 // UNIDAD CRIOGÉNICA PRINCIPAL", Vector3(-31.2, 3.2, -2.0), COL_CIAN_FRIO, 24, Vector3(0, 90, 0))

# ==============================================================================
# SECTOR 5: SALA DE SEGURIDAD Y COMUNICACIONES (20m x 18m x 4.5m, Z: 14.0 a 32.0)
# ==============================================================================
func _construir_sala_seguridad() -> void:
	var sec := Node3D.new()
	sec.name = "Sector05_SalaSeguridad"
	add_child(sec)

	# Suelo y Techo
	_crear_bloque_con_colision(sec, "SueloSeg", Vector3(0, -0.1, 23.0), Vector3(20.4, 0.2, 18.4), mat_comms_suelo)
	_crear_bloque_con_colision(sec, "TechoSeg", Vector3(0, 4.6, 23.0), Vector3(20.4, 0.2, 18.4), mat_muro_carbon)

	# Muro Sur (fondo Z = +32.0)
	_crear_bloque_con_colision(sec, "MuroSeg_Sur", Vector3(0, 2.3, 32.0), Vector3(20.4, 4.6, 0.6), mat_comms_antracita)

	# Muro Norte (frontera Z = +14.0): Abre vano de 4m para Corredor Sur (X: -2.0 a +2.0)
	_crear_bloque_con_colision(sec, "MuroSeg_NorteIzq", Vector3(-6.1, 2.3, 14.0), Vector3(8.2, 4.6, 0.6), mat_comms_purpura)
	_crear_bloque_con_colision(sec, "MuroSeg_NorteDer", Vector3(6.1, 2.3, 14.0), Vector3(8.2, 4.6, 0.6), mat_comms_purpura)
	_crear_bloque_con_colision(sec, "DintelSeg_Norte", Vector3(0, 3.85, 14.0), Vector3(4.0, 1.5, 0.6), mat_hazard)

	# Muro Oeste (X = -10.0): Abre vano de 4m para Atajo Suroeste en Z: 18.0 a 22.0
	_crear_bloque_con_colision(sec, "MuroSeg_OesteNorte", Vector3(-10.0, 2.3, 15.9), Vector3(0.6, 4.6, 3.8), mat_comms_magenta)
	_crear_bloque_con_colision(sec, "MuroSeg_OesteSur", Vector3(-10.0, 2.3, 27.1), Vector3(0.6, 4.6, 10.2), mat_comms_antracita)
	_crear_bloque_con_colision(sec, "DintelSeg_Oeste", Vector3(-10.0, 3.85, 20.0), Vector3(0.6, 1.5, 4.4), mat_hazard)

	# Muro Este (X = +10.0): Abre vano de 4m para Atajo Sureste en Z: 18.0 a 22.0
	_crear_bloque_con_colision(sec, "MuroSeg_EsteNorte", Vector3(10.0, 2.3, 15.9), Vector3(0.6, 4.6, 3.8), mat_comms_magenta)
	_crear_bloque_con_colision(sec, "MuroSeg_EsteSur", Vector3(10.0, 2.3, 27.1), Vector3(0.6, 4.6, 10.2), mat_comms_antracita)
	_crear_bloque_con_colision(sec, "DintelSeg_Este", Vector3(10.0, 3.85, 20.0), Vector3(0.6, 1.5, 4.4), mat_hazard)

	# Monitores CRT y consolas de seguridad
	_crear_bloque_con_colision(sec, "MesaVigilancia", Vector3(-5.0, 0.5, 28.0), Vector3(5.0, 1.0, 1.6), mat_columna)
	for i in range(3):
		var x_mon := -6.4 + float(i) * 1.4
		_crear_bloque(sec, "MonitorCRT", Vector3(x_mon, 1.4, 27.6), Vector3(1.0, 0.8, 0.6), mat_pantalla_monitor)

	# Racks de telecomunicaciones
	_crear_bloque_con_colision(sec, "RackServidores", Vector3(6.0, 1.8, 27.5), Vector3(1.8, 3.6, 3.0), mat_columna)

	# Iluminación ámbar de búnker
	var l_seg := _crear_luz_omni(sec, "LuzAmberSeg", Vector3(0, 3.6, 23.0), COL_AMARILLO_HAZARD, 1.6, 12.0)
	luces_normales_nivel.append(l_seg)

	# Nicho para Panel 04
	_crear_bloque(sec, "RespaldoComms", Vector3(0, 1.6, 31.6), Vector3(3.8, 3.2, 0.6), mat_columna)
	_crear_rotulo_3d(sec, "04 // MATRIZ DE TELEMETRÍA Y COMUNICACIONES", Vector3(0, 3.2, 31.2), COL_AMARILLO_HAZARD, 24, Vector3(0, 180, 0))

# ==============================================================================
# 4 CORREDORES PRINCIPALES (Conectan Hub a los 4 Sectores sin fisuras)
# ==============================================================================
func _construir_red_corredores() -> void:
	var sec := Node3D.new()
	sec.name = "CorredoresPrincipales"
	add_child(sec)

	# 1. Corredor Norte (Hub Z = -7.0 a Reactor Z = -14.0 | Ancho 4.0m)
	_crear_bloque_con_colision(sec, "SueloPasNorte", Vector3(0, -0.1, -10.5), Vector3(4.0, 0.2, 7.0), mat_suelo_metal)
	_crear_bloque_con_colision(sec, "TechoPasNorte", Vector3(0, 3.75, -10.5), Vector3(4.0, 0.9, 7.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroPasNorte_Oeste", Vector3(-2.3, 1.6, -10.5), Vector3(0.6, 3.2, 7.0), mat_muro_industrial)
	_crear_bloque_con_colision(sec, "MuroPasNorte_Este", Vector3(2.3, 1.6, -10.5), Vector3(0.6, 3.2, 7.0), mat_muro_industrial)
	var l_pn := _crear_luz_omni(sec, "LuzPasNorte", Vector3(0, 2.9, -10.5), COL_NARANJA_CORE, 1.1, 8.0)
	luces_normales_nivel.append(l_pn)

	# 2. Corredor Sur (Hub Z = +7.0 a Seguridad Z = +14.0 | Ancho 4.0m)
	_crear_bloque_con_colision(sec, "SueloPasSur", Vector3(0, -0.1, 10.5), Vector3(4.0, 0.2, 7.0), mat_suelo_metal)
	_crear_bloque_con_colision(sec, "TechoPasSur", Vector3(0, 3.75, 10.5), Vector3(4.0, 0.9, 7.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroPasSur_Oeste", Vector3(-2.3, 1.6, 10.5), Vector3(0.6, 3.2, 7.0), mat_muro_industrial)
	_crear_bloque_con_colision(sec, "MuroPasSur_Este", Vector3(2.3, 1.6, 10.5), Vector3(0.6, 3.2, 7.0), mat_muro_industrial)
	var l_ps := _crear_luz_omni(sec, "LuzPasSur", Vector3(0, 2.9, 10.5), COL_AMARILLO_HAZARD, 1.1, 8.0)
	luces_normales_nivel.append(l_ps)

	# 3. Corredor Este (Hub X = +7.0 a Subestación X = +14.0 | Ancho 4.0m en Z)
	_crear_bloque_con_colision(sec, "SueloPasEste", Vector3(10.5, -0.1, 0), Vector3(7.0, 0.2, 4.0), mat_suelo_metal)
	_crear_bloque_con_colision(sec, "TechoPasEste", Vector3(10.5, 3.75, 0), Vector3(7.0, 0.9, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroPasEste_Norte", Vector3(10.5, 1.6, -2.3), Vector3(7.0, 3.2, 0.6), mat_muro_industrial)
	_crear_bloque_con_colision(sec, "MuroPasEste_Sur", Vector3(10.5, 1.6, 2.3), Vector3(7.0, 3.2, 0.6), mat_muro_industrial)
	var l_pe := _crear_luz_omni(sec, "LuzPasEste", Vector3(10.5, 2.9, 0), COL_AZUL_TECH, 1.1, 8.0)
	luces_normales_nivel.append(l_pe)

	# 4. Corredor Oeste (Hub X = -7.0 a Refrigeración X = -14.0 | Ancho 4.0m en Z)
	_crear_bloque_con_colision(sec, "SueloPasOeste", Vector3(-10.5, -0.1, 0), Vector3(7.0, 0.2, 4.0), mat_suelo_metal)
	_crear_bloque_con_colision(sec, "TechoPasOeste", Vector3(-10.5, 3.75, 0), Vector3(7.0, 0.9, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroPasOeste_Norte", Vector3(-10.5, 1.6, -2.3), Vector3(7.0, 3.2, 0.6), mat_muro_industrial)
	_crear_bloque_con_colision(sec, "MuroPasOeste_Sur", Vector3(-10.5, 1.6, 2.3), Vector3(7.0, 3.2, 0.6), mat_muro_industrial)
	var l_po := _crear_luz_omni(sec, "LuzPasOeste", Vector3(-10.5, 2.9, 0), COL_CIAN_FRIO, 1.1, 8.0)
	luces_normales_nivel.append(l_po)

	# Luces de emergencia rojas integradas en cada corredor
	for pos in [Vector3(0, 3.1, -10.5), Vector3(0, 3.1, 10.5), Vector3(-10.5, 3.1, 0), Vector3(10.5, 3.1, 0)]:
		var l_em := _crear_luz_omni(sec, "LuzEmergenciaCorredor", pos, COL_ROJO_EMERGENCIA, 0.05, 7.0)
		luces_emergencia_nivel.append(l_em)

# ==============================================================================
# 4 ATAJOS PERIMETRALES COMPLETAMENTE SELLADOS (Circulación en Anillo)
# ==============================================================================
func _construir_atajos_perimetrales() -> void:
	var sec := Node3D.new()
	sec.name = "AtajosPerimetrales"
	add_child(sec)

	# 1. ATAJO NOROESTE (Refrigeración Z = -9 a Reactor X = -12)
	# Tramo A: Hacia el norte desde Refrigeración (X: -20, Z: -9 a -22)
	_crear_bloque_con_colision(sec, "SueloAtajoNO_A", Vector3(-20.0, -0.1, -15.5), Vector3(4.0, 0.2, 13.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoNO_A", Vector3(-20.0, 3.5, -15.5), Vector3(4.0, 0.6, 13.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNO_ExtA", Vector3(-22.3, 1.6, -15.5), Vector3(0.6, 3.2, 13.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNO_IntA", Vector3(-17.7, 1.6, -14.5), Vector3(0.6, 3.2, 11.0), mat_muro_carbon)

	# Tramo B: Conexión hacia el este al muro oeste del Reactor (X: -20 a -12, Z: -22)
	_crear_bloque_con_colision(sec, "SueloAtajoNO_B", Vector3(-16.0, -0.1, -22.0), Vector3(8.0, 0.2, 4.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoNO_B", Vector3(-16.0, 3.5, -22.0), Vector3(8.0, 0.6, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNO_ExtB", Vector3(-16.0, 1.6, -24.3), Vector3(8.0, 3.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNO_IntB", Vector3(-15.0, 1.6, -19.7), Vector3(6.0, 3.2, 0.6), mat_muro_carbon)
	var l_ano := _crear_luz_omni(sec, "LuzAtajoNO", Vector3(-20.0, 2.8, -17.0), COL_CIAN_FRIO, 0.9, 7.0)
	luces_normales_nivel.append(l_ano)

	# 2. ATAJO NORESTE (Subestación Z = -9 a Reactor X = +12)
	# Tramo A: Hacia el norte desde Subestación (X: +20, Z: -9 a -22)
	_crear_bloque_con_colision(sec, "SueloAtajoNE_A", Vector3(20.0, -0.1, -15.5), Vector3(4.0, 0.2, 13.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoNE_A", Vector3(20.0, 3.5, -15.5), Vector3(4.0, 0.6, 13.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNE_ExtA", Vector3(22.3, 1.6, -15.5), Vector3(0.6, 3.2, 13.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNE_IntA", Vector3(17.7, 1.6, -14.5), Vector3(0.6, 3.2, 11.0), mat_muro_carbon)

	# Tramo B: Conexión hacia el oeste al muro este del Reactor (X: 12 a 20, Z: -22)
	_crear_bloque_con_colision(sec, "SueloAtajoNE_B", Vector3(16.0, -0.1, -22.0), Vector3(8.0, 0.2, 4.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoNE_B", Vector3(16.0, 3.5, -22.0), Vector3(8.0, 0.6, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNE_ExtB", Vector3(16.0, 1.6, -24.3), Vector3(8.0, 3.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoNE_IntB", Vector3(15.0, 1.6, -19.7), Vector3(6.0, 3.2, 0.6), mat_muro_carbon)
	var l_ane := _crear_luz_omni(sec, "LuzAtajoNE", Vector3(20.0, 2.8, -17.0), COL_AZUL_TECH, 0.9, 7.0)
	luces_normales_nivel.append(l_ane)

	# 3. ATAJO SUROESTE (Refrigeración Z = +9 a Seguridad X = -10)
	# Tramo A: Hacia el sur desde Refrigeración (X: -20, Z: 9 a 20)
	_crear_bloque_con_colision(sec, "SueloAtajoSO_A", Vector3(-20.0, -0.1, 14.5), Vector3(4.0, 0.2, 11.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoSO_A", Vector3(-20.0, 3.5, 14.5), Vector3(4.0, 0.6, 11.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSO_ExtA", Vector3(-22.3, 1.6, 14.5), Vector3(0.6, 3.2, 11.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSO_IntA", Vector3(-17.7, 1.6, 13.5), Vector3(0.6, 3.2, 9.0), mat_muro_carbon)

	# Tramo B: Hacia el este conectando a Seguridad (X: -20 a -10, Z: 20)
	_crear_bloque_con_colision(sec, "SueloAtajoSO_B", Vector3(-15.0, -0.1, 20.0), Vector3(10.0, 0.2, 4.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoSO_B", Vector3(-15.0, 3.5, 20.0), Vector3(10.0, 0.6, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSO_ExtB", Vector3(-15.0, 1.6, 22.3), Vector3(10.0, 3.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSO_IntB", Vector3(-14.0, 1.6, 17.7), Vector3(8.0, 3.2, 0.6), mat_muro_carbon)
	var l_aso := _crear_luz_omni(sec, "LuzAtajoSO", Vector3(-20.0, 2.8, 15.0), COL_CIAN_FRIO, 0.9, 7.0)
	luces_normales_nivel.append(l_aso)

	# 4. ATAJO SURESTE (Subestación Z = +9 a Seguridad X = +10)
	# Tramo A: Hacia el sur desde Subestación (X: +20, Z: 9 a 20)
	_crear_bloque_con_colision(sec, "SueloAtajoSE_A", Vector3(20.0, -0.1, 14.5), Vector3(4.0, 0.2, 11.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoSE_A", Vector3(20.0, 3.5, 14.5), Vector3(4.0, 0.6, 11.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSE_ExtA", Vector3(22.3, 1.6, 14.5), Vector3(0.6, 3.2, 11.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSE_IntA", Vector3(17.7, 1.6, 13.5), Vector3(0.6, 3.2, 9.0), mat_muro_carbon)

	# Tramo B: Hacia el oeste conectando a Seguridad (X: 10 a 20, Z: 20)
	_crear_bloque_con_colision(sec, "SueloAtajoSE_B", Vector3(15.0, -0.1, 20.0), Vector3(10.0, 0.2, 4.0), mat_rejilla)
	_crear_bloque_con_colision(sec, "TechoAtajoSE_B", Vector3(15.0, 3.5, 20.0), Vector3(10.0, 0.6, 4.0), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSE_ExtB", Vector3(15.0, 1.6, 22.3), Vector3(10.0, 3.2, 0.6), mat_muro_carbon)
	_crear_bloque_con_colision(sec, "MuroAtajoSE_IntB", Vector3(14.0, 1.6, 17.7), Vector3(8.0, 3.2, 0.6), mat_muro_carbon)
	var l_ase := _crear_luz_omni(sec, "LuzAtajoSE", Vector3(20.0, 2.8, 15.0), COL_AMARILLO_HAZARD, 0.9, 7.0)
	luces_normales_nivel.append(l_ase)

# ==============================================================================
# ESTACIÓN DE PURGA TÉRMICA (Reactor)
# ==============================================================================
func _instalar_estaciones_de_purga() -> void:
	# 1. Estación Purga A (Reactor): a nivel del suelo
	_crear_estacion_purga("EstacionPurga_Reactor", Vector3(-5.2, 0.25, -18.0), Vector3(0, 90, 0), "PURGA TÉRMICA A // REACTOR")

func _crear_estacion_purga(nom: String, pos: Vector3, rot: Vector3, label_txt: String) -> void:
	var est := EstacionHerramienta.new()
	est.name = nom
	est.position = pos
	est.rotation_degrees = rot
	est.tipo = EstacionHerramienta.TipoHerramienta.EXTINTOR
	est.nombre_item = "Extintor de CO₂"
	est.icono = "🧯"
	add_child(est)

	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(0.6, 0.8, 0.4)
	col.shape = box_col
	est.add_child(col)

	_crear_rotulo_3d(est, label_txt, Vector3(0, 0.65, 0), COL_NARANJA_CORE, 20)
	_crear_luz_omni(est, "LuzPurga", Vector3(0, 0.8, 0.3), COL_NARANJA_CORE, 0.8, 4.0)

# ==============================================================================
# DECORACIÓN AMBIENTAL INTEGRAL Y MOBILIARIO TEMÁTICO
# ==============================================================================
func _instalar_decoracion_general() -> void:
	var raiz_dec := Node3D.new()
	raiz_dec.name = "DecoracionAmbiental"
	add_child(raiz_dec)

	_decorar_pasillos_principales(raiz_dec)
	_decorar_atajos_perimetrales(raiz_dec)
	_decorar_sector01_ops(raiz_dec)
	_decorar_sector02_reactor(raiz_dec)
	_decorar_sector03_subestacion(raiz_dec)
	_decorar_sector04_refrigeracion(raiz_dec)
	_decorar_sector05_seguridad(raiz_dec)

# --- 1. PASILLOS PRINCIPALES ---
func _decorar_pasillos_principales(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Pasillos"
	padre.add_child(grupo)

	# Corredor Norte (Hub -> Reactor): Guías luminosas de suelo naranjas + friso LED techo + cuadros técnicos
	_crear_franja_guia_suelo(grupo, Vector3(-1.7, 0.01, -10.5), Vector3(0.08, 0.02, 6.8), COL_NARANJA_CORE)
	_crear_franja_guia_suelo(grupo, Vector3(1.7, 0.01, -10.5), Vector3(0.08, 0.02, 6.8), COL_NARANJA_CORE)
	_crear_bloque(grupo, "BandaLEDTecho_Norte", Vector3(0, 3.25, -10.5), Vector3(0.2, 0.05, 6.8), mat_tubo_naranja)
	# Maceteros hidropónicos en las esquinas de entrada al pasillo (fuera del camino de 3.4m)
	_crear_maceta_hidroponica(grupo, Vector3(-1.7, 0.0, -8.0), 0)
	_crear_maceta_hidroponica(grupo, Vector3(1.7, 0.0, -8.0), 0)
	# Paneles informativos en las paredes laterales del corredor
	_crear_cuadro_boceto(grupo, Vector3(-1.95, 2.0, -11.0), Vector3(0.06, 1.2, 1.8), "DIAGRAMA TÉRMICO // NÚCLEO A", Vector3(0, 90, 0))
	_crear_cuadro_boceto(grupo, Vector3(1.95, 2.0, -11.0), Vector3(0.06, 1.2, 1.8), "PROTOCOLO REACCIÓN ZONA N", Vector3(0, -90, 0))
	# Tuberías auxiliares en pared alta
	_crear_tubo_industrial(grupo, Vector3(-1.85, 2.8, -10.5), Vector3(90, 0, 0), 6.8, 0.08, mat_acero_brillante)
	_crear_tubo_industrial(grupo, Vector3(1.85, 2.8, -10.5), Vector3(90, 0, 0), 6.8, 0.08, mat_acero_brillante)

	# Corredor Sur (Hub -> Seguridad): Guías amarillas + cuadros de contingencia + maceteros
	_crear_franja_guia_suelo(grupo, Vector3(-1.7, 0.01, 10.5), Vector3(0.08, 0.02, 6.8), COL_AMARILLO_HAZARD)
	_crear_franja_guia_suelo(grupo, Vector3(1.7, 0.01, 10.5), Vector3(0.08, 0.02, 6.8), COL_AMARILLO_HAZARD)
	_crear_bloque(grupo, "BandaLEDTecho_Sur", Vector3(0, 3.25, 10.5), Vector3(0.2, 0.05, 6.8), mat_hazard)
	_crear_maceta_hidroponica(grupo, Vector3(-1.7, 0.0, 8.0), 0)
	_crear_maceta_hidroponica(grupo, Vector3(1.7, 0.0, 8.0), 0)
	_crear_cuadro_boceto(grupo, Vector3(-1.95, 2.0, 11.0), Vector3(0.06, 1.2, 1.8), "RED TELEMETRÍA // CIRCUITO 4", Vector3(0, 90, 0))
	_crear_cuadro_boceto(grupo, Vector3(1.95, 2.0, 11.0), Vector3(0.06, 1.2, 1.8), "ACCESO RESTRINGIDO // BÚNKER", Vector3(0, -90, 0))
	_crear_tubo_industrial(grupo, Vector3(-1.85, 2.8, 10.5), Vector3(90, 0, 0), 6.8, 0.08, mat_acero_brillante)
	_crear_tubo_industrial(grupo, Vector3(1.85, 2.8, 10.5), Vector3(90, 0, 0), 6.8, 0.08, mat_acero_brillante)

	# Corredor Este (Hub -> Subestación): Guías azules + cuadros de tensión eléctrica
	_crear_franja_guia_suelo(grupo, Vector3(10.5, 0.01, -1.7), Vector3(6.8, 0.02, 0.08), COL_AZUL_TECH)
	_crear_franja_guia_suelo(grupo, Vector3(10.5, 0.01, 1.7), Vector3(6.8, 0.02, 0.08), COL_AZUL_TECH)
	_crear_bloque(grupo, "BandaLEDTecho_Este", Vector3(10.5, 3.25, 0), Vector3(6.8, 0.05, 0.2), mat_pantalla_monitor)
	_crear_maceta_hidroponica(grupo, Vector3(8.0, 0.0, -1.7), 90)
	_crear_maceta_hidroponica(grupo, Vector3(8.0, 0.0, 1.7), 90)
	_crear_cuadro_boceto(grupo, Vector3(11.0, 2.0, -1.95), Vector3(1.8, 1.2, 0.06), "SUBESTACIÓN ALTA TENSIÓN", Vector3(0, 0, 0))
	_crear_cuadro_boceto(grupo, Vector3(11.0, 2.0, 1.95), Vector3(1.8, 1.2, 0.06), "MATRIZ TRANSFORMADORES", Vector3(0, 180, 0))
	_crear_tubo_industrial(grupo, Vector3(10.5, 2.8, -1.85), Vector3(0, 0, 90), 6.8, 0.08, mat_acero_brillante)
	_crear_tubo_industrial(grupo, Vector3(10.5, 2.8, 1.85), Vector3(0, 0, 90), 6.8, 0.08, mat_acero_brillante)

	# Corredor Oeste (Hub -> Refrigeración): Guías cian + cuadros criogénicos
	_crear_franja_guia_suelo(grupo, Vector3(-10.5, 0.01, -1.7), Vector3(6.8, 0.02, 0.08), COL_CIAN_FRIO)
	_crear_franja_guia_suelo(grupo, Vector3(-10.5, 0.01, 1.7), Vector3(6.8, 0.02, 0.08), COL_CIAN_FRIO)
	_crear_bloque(grupo, "BandaLEDTecho_Oeste", Vector3(-10.5, 3.25, 0), Vector3(6.8, 0.05, 0.2), mat_tubo_cian)
	_crear_maceta_hidroponica(grupo, Vector3(-8.0, 0.0, -1.7), 90)
	_crear_maceta_hidroponica(grupo, Vector3(-8.0, 0.0, 1.7), 90)
	_crear_cuadro_boceto(grupo, Vector3(-11.0, 2.0, -1.95), Vector3(1.8, 1.2, 0.06), "SISTEMA CRIOGÉNICO LIQ-N2", Vector3(0, 0, 0))
	_crear_cuadro_boceto(grupo, Vector3(-11.0, 2.0, 1.95), Vector3(1.8, 1.2, 0.06), "FLUJO DE REFRIGERACIÓN", Vector3(0, 180, 0))
	_crear_tubo_industrial(grupo, Vector3(-10.5, 2.8, -1.85), Vector3(0, 0, 90), 6.8, 0.08, mat_acero_brillante)
	_crear_tubo_industrial(grupo, Vector3(-10.5, 2.8, 1.85), Vector3(0, 0, 90), 6.8, 0.08, mat_acero_brillante)

# --- 2. ATAJOS PERIMETRALES ---
func _decorar_atajos_perimetrales(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Atajos"
	padre.add_child(grupo)

	# Atajo Noroeste (X: -20, Z: -9 a -22 y hacia Reactor X: -16)
	_crear_franja_guia_suelo(grupo, Vector3(-21.6, 0.01, -15.5), Vector3(0.08, 0.02, 12.0), COL_CIAN_FRIO)
	_crear_cuadro_boceto(grupo, Vector3(-21.9, 1.9, -15.0), Vector3(0.06, 1.0, 1.6), "RUTA DE SERVICIO NOROESTE", Vector3(0, 90, 0))
	_crear_tubo_industrial(grupo, Vector3(-21.8, 2.6, -15.5), Vector3(90, 0, 0), 12.0, 0.06, mat_acero_brillante)
	_crear_maceta_hidroponica(grupo, Vector3(-18.5, 0.0, -23.5), 45)

	# Atajo Noreste (X: +20, Z: -9 a -22 y hacia Reactor X: 16)
	_crear_franja_guia_suelo(grupo, Vector3(21.6, 0.01, -15.5), Vector3(0.08, 0.02, 12.0), COL_AZUL_TECH)
	_crear_cuadro_boceto(grupo, Vector3(21.9, 1.9, -15.0), Vector3(0.06, 1.0, 1.6), "RUTA DE SERVICIO NORESTE", Vector3(0, -90, 0))
	_crear_tubo_industrial(grupo, Vector3(21.8, 2.6, -15.5), Vector3(90, 0, 0), 12.0, 0.06, mat_acero_brillante)
	_crear_maceta_hidroponica(grupo, Vector3(18.5, 0.0, -23.5), -45)

	# Atajo Suroeste (X: -20, Z: 9 a 20 y hacia Seguridad)
	_crear_franja_guia_suelo(grupo, Vector3(-21.6, 0.01, 14.5), Vector3(0.08, 0.02, 10.0), COL_CIAN_FRIO)
	_crear_cuadro_boceto(grupo, Vector3(-21.9, 1.9, 14.5), Vector3(0.06, 1.0, 1.6), "RUTA DE SERVICIO SUROESTE", Vector3(0, 90, 0))
	_crear_tubo_industrial(grupo, Vector3(-21.8, 2.6, 14.5), Vector3(90, 0, 0), 10.0, 0.06, mat_acero_brillante)
	_crear_maceta_hidroponica(grupo, Vector3(-15.0, 0.0, 21.6), 0)

	# Atajo Sureste (X: +20, Z: 9 a 20 y hacia Seguridad)
	_crear_franja_guia_suelo(grupo, Vector3(21.6, 0.01, 14.5), Vector3(0.08, 0.02, 10.0), COL_AMARILLO_HAZARD)
	_crear_cuadro_boceto(grupo, Vector3(21.9, 1.9, 14.5), Vector3(0.06, 1.0, 1.6), "RUTA DE SERVICIO SURESTE", Vector3(0, -90, 0))
	_crear_tubo_industrial(grupo, Vector3(21.8, 2.6, 14.5), Vector3(90, 0, 0), 10.0, 0.06, mat_acero_brillante)
	_crear_maceta_hidroponica(grupo, Vector3(15.0, 0.0, 21.6), 0)

# --- 3. SECTOR 01: CENTRO DE OPERACIONES ---
func _decorar_sector01_ops(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Ops"
	padre.add_child(grupo)

	# 4 Macetas hidropónicas ornamentales en las esquinas de la sala central
	_crear_maceta_hidroponica(grupo, Vector3(-6.0, 0.0, -6.0), 45)
	_crear_maceta_hidroponica(grupo, Vector3(6.0, 0.0, -6.0), -45)
	_crear_maceta_hidroponica(grupo, Vector3(-6.0, 0.0, 6.0), 135)
	_crear_maceta_hidroponica(grupo, Vector3(6.0, 0.0, 6.0), -135)

	# Estanterías de equipamiento industrial contra los muros noroeste y noreste
	_crear_estanteria_industrial(grupo, Vector3(-6.4, 0.0, -4.5), Vector3(0.5, 2.4, 2.0), 90)
	_crear_estanteria_industrial(grupo, Vector3(6.4, 0.0, -4.5), Vector3(0.5, 2.4, 2.0), -90)

	# Armarios taquillas de emergencia contra muros sur
	_crear_armario_taquillas(grupo, Vector3(-6.4, 0.0, 4.5), 90)
	_crear_armario_taquillas(grupo, Vector3(6.4, 0.0, 4.5), -90)

	# Pantallas informativas de diagnóstico táctico en muros
	_crear_pantalla_informativa(grupo, Vector3(-4.6, 2.2, -6.65), 0, "STATUS NÚCLEO", "CONTENCIÓN: 88%")
	_crear_pantalla_informativa(grupo, Vector3(4.6, 2.2, -6.65), 0, "RED ELÉCTRICA", "ESTABILIDAD: OK")
	_crear_pantalla_informativa(grupo, Vector3(-4.6, 2.2, 6.65), 180, "SISTEMA SOPORTE", "O2: 100% // CO2: 0.02%")
	_crear_pantalla_informativa(grupo, Vector3(4.6, 2.2, 6.65), 180, "SENSORES INCENDIO", "MODO PASIVO")

	# Escritorio auxiliar de ingeniería con pantalla secundaria (esquina suroeste)
	_crear_bloque_con_colision(grupo, "MesaOpsAux", Vector3(-5.5, 0.4, 3.0), Vector3(1.4, 0.8, 0.8), mat_acero_brillante)
	_crear_bloque(grupo, "PantallaAux", Vector3(-5.5, 0.95, 3.0), Vector3(0.8, 0.45, 0.1), mat_pantalla_monitor)

	# Luces cálidas secundarias de ambiente en las esquinas
	var l_c1 := _crear_luz_omni(grupo, "LuzCalidaOps1", Vector3(-5.0, 2.8, -5.0), Color(1.0, 0.94, 0.82), 0.7, 6.5)
	var l_c2 := _crear_luz_omni(grupo, "LuzCalidaOps2", Vector3(5.0, 2.8, -5.0), Color(1.0, 0.94, 0.82), 0.7, 6.5)
	var l_c3 := _crear_luz_omni(grupo, "LuzCalidaOps3", Vector3(-5.0, 2.8, 5.0), Color(1.0, 0.94, 0.82), 0.7, 6.5)
	var l_c4 := _crear_luz_omni(grupo, "LuzCalidaOps4", Vector3(5.0, 2.8, 5.0), Color(1.0, 0.94, 0.82), 0.7, 6.5)
	luces_normales_nivel.append_array([l_c1, l_c2, l_c3, l_c4])

# --- 4. SECTOR 02: CÁMARA DEL REACTOR ---
func _decorar_sector02_reactor(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Reactor"
	padre.add_child(grupo)

	# Bancos de condensadores térmicos y tanques de refrigerante contra muros perimetrales
	_crear_tanque_cilindrico(grupo, Vector3(-10.5, 1.5, -28.0), 0.8, 3.0, mat_tubo_naranja)
	_crear_tanque_cilindrico(grupo, Vector3(-10.5, 1.5, -30.0), 0.8, 3.0, mat_tubo_naranja)
	_crear_tanque_cilindrico(grupo, Vector3(10.5, 1.5, -28.0), 0.8, 3.0, mat_tubo_naranja)
	_crear_tanque_cilindrico(grupo, Vector3(10.5, 1.5, -30.0), 0.8, 3.0, mat_tubo_naranja)

	# Estanterías de herramientas pesadas y piezas de recambio (paredes este y oeste)
	_crear_estanteria_industrial(grupo, Vector3(-11.4, 0.0, -18.0), Vector3(0.6, 2.5, 2.4), 90)
	_crear_estanteria_industrial(grupo, Vector3(11.4, 0.0, -18.0), Vector3(0.6, 2.5, 2.4), -90)

	# Armarios blindados de trajes de radiación
	_crear_armario_taquillas(grupo, Vector3(-11.4, 0.0, -32.0), 90)
	_crear_armario_taquillas(grupo, Vector3(11.4, 0.0, -32.0), -90)

	# Consolas de monitoreo de radiación montadas en columnas perimetrales
	_crear_pantalla_informativa(grupo, Vector3(-5.5, 2.2, -14.3), 0, "RADIACIÓN ALPHA", "NIVEL: 0.12 mSv/h")
	_crear_pantalla_informativa(grupo, Vector3(5.5, 2.2, -14.3), 0, "TEMPERATURA NÚCLEO", "412 °C [NOMINAL]")

	# Manifold de válvulas de presión sobre la pared de fondo (lejos del panel)
	_crear_tubo_industrial(grupo, Vector3(-6.0, 3.0, -33.6), Vector3(0, 0, 90), 4.0, 0.25, mat_tubo_naranja)
	_crear_tubo_industrial(grupo, Vector3(6.0, 3.0, -33.6), Vector3(0, 0, 90), 4.0, 0.25, mat_tubo_naranja)
	_crear_cuadro_boceto(grupo, Vector3(-6.0, 2.0, -33.6), Vector3(2.0, 1.0, 0.06), "MANIFOLD DE ALIVIO TÉRMICO")
	_crear_cuadro_boceto(grupo, Vector3(6.0, 2.0, -33.6), Vector3(2.0, 1.0, 0.06), "CIRCUITO PRIMARIO RECIRCULACIÓN")

	# Iluminación de acento lateral en zócalos
	var l_r1 := _crear_luz_omni(grupo, "LuzAcentoReactor1", Vector3(-10.0, 2.0, -24.0), COL_NARANJA_CORE, 0.8, 7.0)
	var l_r2 := _crear_luz_omni(grupo, "LuzAcentoReactor2", Vector3(10.0, 2.0, -24.0), COL_NARANJA_CORE, 0.8, 7.0)
	luces_normales_nivel.append_array([l_r1, l_r2])

# --- 5. SECTOR 03: SUBESTACIÓN ELÉCTRICA ---
func _decorar_sector03_subestacion(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Subestacion"
	padre.add_child(grupo)

	# Baterías de condensadores de alta tensión contra la pared este (lejos del panel 02)
	_crear_bloque_con_colision(grupo, "BancoCapacitores1", Vector3(31.2, 1.5, -6.5), Vector3(0.8, 3.0, 2.6), mat_columna)
	_crear_bloque_con_colision(grupo, "BancoCapacitores2", Vector3(31.2, 1.5, 6.5), Vector3(0.8, 3.0, 2.6), mat_columna)

	# Estanterías con repuestos eléctricos, fusibles y aisladores cerámicos
	_crear_estanteria_industrial(grupo, Vector3(24.0, 0.0, -8.4), Vector3(2.4, 2.4, 0.6), 0)
	_crear_estanteria_industrial(grupo, Vector3(24.0, 0.0, 8.4), Vector3(2.4, 2.4, 0.6), 180)

	# Armario de herramientas de electricista / pértigas aislantes
	_crear_armario_taquillas(grupo, Vector3(15.0, 0.0, -7.0), 90)
	_crear_armario_taquillas(grupo, Vector3(15.0, 0.0, 7.0), 90)

	# Planta hidropónica aislada decorativa en la entrada técnica
	_crear_maceta_hidroponica(grupo, Vector3(15.2, 0.0, -3.5), 90)
	_crear_maceta_hidroponica(grupo, Vector3(15.2, 0.0, 3.5), 90)

	# Pantallas informativas de carga eléctrica y osciloscopio
	_crear_pantalla_informativa(grupo, Vector3(17.5, 2.2, -8.65), 0, "FRECUENCIA RED", "59.98 Hz // 24.2 kV")
	_crear_pantalla_informativa(grupo, Vector3(17.5, 2.2, 8.65), 180, "CARGA DISTRIBUIDA", "LINEA A: 92% // LINEA B: 84%")

	# Bandejas de cables aéreos simuladas en el techo
	_crear_tubo_industrial(grupo, Vector3(22.0, 3.8, 0), Vector3(90, 0, 0), 12.0, 0.1, mat_muro_carbon)
	_crear_tubo_industrial(grupo, Vector3(25.0, 3.8, 0), Vector3(90, 0, 0), 12.0, 0.1, mat_muro_carbon)

	# Luces de acento azul profundo
	var l_s1 := _crear_luz_omni(grupo, "LuzAcentoSub1", Vector3(20.0, 2.5, -6.0), COL_AZUL_TECH, 0.9, 6.0)
	var l_s2 := _crear_luz_omni(grupo, "LuzAcentoSub2", Vector3(20.0, 2.5, 6.0), COL_AZUL_TECH, 0.9, 6.0)
	luces_normales_nivel.append_array([l_s1, l_s2])

# --- 6. SECTOR 04: COMPLEJO DE REFRIGERACIÓN ---
func _decorar_sector04_refrigeracion(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Refrig"
	padre.add_child(grupo)

	# Tanques criogénicos verticales contra paredes norte y sur
	_crear_tanque_cilindrico(grupo, Vector3(-24.0, 1.8, -8.2), 0.9, 3.6, mat_tubo_cian)
	_crear_tanque_cilindrico(grupo, Vector3(-27.0, 1.8, -8.2), 0.9, 3.6, mat_tubo_cian)
	_crear_tanque_cilindrico(grupo, Vector3(-24.0, 1.8, 8.2), 0.9, 3.6, mat_tubo_cian)
	_crear_tanque_cilindrico(grupo, Vector3(-27.0, 1.8, 8.2), 0.9, 3.6, mat_tubo_cian)

	# Estanterías de herramientas criogénicas
	_crear_estanteria_industrial(grupo, Vector3(-15.0, 0.0, -7.0), Vector3(0.6, 2.4, 2.2), -90)
	_crear_estanteria_industrial(grupo, Vector3(-15.0, 0.0, 7.0), Vector3(0.6, 2.4, 2.2), -90)

	# Armarios de trajes térmicos presurizados
	_crear_armario_taquillas(grupo, Vector3(-31.2, 0.0, -6.5), -90)
	_crear_armario_taquillas(grupo, Vector3(-31.2, 0.0, 6.5), -90)

	# Macetas de investigación botánica criogénica (terrarios de vidrio iluminados)
	_crear_maceta_hidroponica(grupo, Vector3(-15.2, 0.0, -3.5), -90)
	_crear_maceta_hidroponica(grupo, Vector3(-15.2, 0.0, 3.5), -90)

	# Pantallas informativas de presión y temperatura criogénica
	_crear_pantalla_informativa(grupo, Vector3(-17.5, 2.2, -8.65), 0, "TEMPERATURA N2", "-196.2 °C [ESTABLE]")
	_crear_pantalla_informativa(grupo, Vector3(-17.5, 2.2, 8.65), 180, "PRESIÓN CIRCUITO", "14.2 BAR // FLUJO: 220 L/m")

	# Placas de hielo adicionales en esquinas
	_crear_bloque(grupo, "HieloPared1", Vector3(-29.5, 0.02, -5.5), Vector3(3.0, 0.02, 3.0), mat_hielo)
	_crear_bloque(grupo, "HieloPared2", Vector3(-29.5, 0.02, 5.5), Vector3(3.0, 0.02, 3.0), mat_hielo)

	# Luces de acento cian brillante
	var l_rf1 := _crear_luz_omni(grupo, "LuzAcentoRefrig1", Vector3(-20.0, 2.5, -5.5), COL_CIAN_FRIO, 1.0, 6.5)
	var l_rf2 := _crear_luz_omni(grupo, "LuzAcentoRefrig2", Vector3(-20.0, 2.5, 5.5), COL_CIAN_FRIO, 1.0, 6.5)
	luces_normales_nivel.append_array([l_rf1, l_rf2])

# --- 7. SECTOR 05: SALA DE SEGURIDAD Y TELEMETRÍA ---
func _decorar_sector05_seguridad(padre: Node3D) -> void:
	var grupo := Node3D.new()
	grupo.name = "Deco_Seguridad"
	padre.add_child(grupo)

	# Racks adicionales de archivo y cintas magnéticas contra muro este
	_crear_bloque_con_colision(grupo, "RackArchivos", Vector3(8.5, 1.6, 25.0), Vector3(1.2, 3.2, 3.0), mat_columna)
	_crear_estanteria_industrial(grupo, Vector3(8.5, 0.0, 29.5), Vector3(1.0, 2.5, 2.5), -90)

	# Armario de seguridad con llaves maestras y botiquín
	_crear_armario_taquillas(grupo, Vector3(-8.8, 0.0, 24.0), 90)
	_crear_armario_taquillas(grupo, Vector3(-8.8, 0.0, 26.5), 90)

	# Macetas hidropónicas en la antesala de seguridad (esquinas Z = 15)
	_crear_maceta_hidroponica(grupo, Vector3(-5.2, 0.0, 15.0), 135)
	_crear_maceta_hidroponica(grupo, Vector3(5.2, 0.0, 15.0), -135)

	# Consola de videovigilancia CCTV secundaria con monitores legibles y enmarcados
	_crear_monitor_cctv(grupo, Vector3(-5.0, 2.4, 31.65), 180, "CAM-01 // REACTOR")
	_crear_monitor_cctv(grupo, Vector3(5.0, 2.4, 31.65), 180, "CAM-02 // CRIOGENIA")

	# Cuadros de esquemas del complejo y mapa de contingencia
	_crear_cuadro_boceto(grupo, Vector3(-9.65, 2.2, 28.5), Vector3(0.06, 1.4, 2.2), "PLANO GENERAL DE EVACUACIÓN", Vector3(0, 90, 0))
	_crear_cuadro_boceto(grupo, Vector3(9.65, 2.2, 22.0), Vector3(0.06, 1.4, 2.2), "CÓDIGOS DE COMUNICACIÓN", Vector3(0, -90, 0))

	# Luz cálida / ámbar secundaria de escritorio
	var l_sg1 := _crear_luz_omni(grupo, "LuzAcentoSeg1", Vector3(-5.0, 2.0, 27.5), Color(1.0, 0.85, 0.5), 0.8, 5.0)
	var l_sg2 := _crear_luz_omni(grupo, "LuzAcentoSeg2", Vector3(6.0, 2.2, 27.5), Color(0.9, 0.95, 1.0), 0.6, 5.0)
	luces_normales_nivel.append_array([l_sg1, l_sg2])

# ==============================================================================
# SUB-HELPERS DE MOBILIARIO Y DETALLES DECORATIVOS
# ==============================================================================
func _crear_maceta_hidroponica(padre: Node, pos: Vector3, rot_y: float) -> Node3D:
	var maceta := Node3D.new()
	maceta.position = pos
	maceta.rotation_degrees = Vector3(0, rot_y, 0)
	padre.add_child(maceta)

	# Base cilíndrica de composite oscuro
	var base := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.32
	cyl.height = 0.65
	base.mesh = cyl
	base.position = Vector3(0, 0.325, 0)
	base.material_override = mat_maceta
	maceta.add_child(base)

	# Borde metálico de soporte
	var anillo := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.35
	tor.outer_radius = 0.40
	anillo.mesh = tor
	anillo.position = Vector3(0, 0.64, 0)
	anillo.material_override = mat_hazard
	maceta.add_child(anillo)

	# Follaje hidropónico estilizado (2 esferas de follaje verde bioluminiscente suave)
	var fol1 := MeshInstance3D.new()
	var sph1 := SphereMesh.new()
	sph1.radius = 0.32
	sph1.height = 0.5
	fol1.mesh = sph1
	fol1.position = Vector3(0, 0.85, 0)
	fol1.material_override = mat_foliage
	maceta.add_child(fol1)

	var fol2 := MeshInstance3D.new()
	var sph2 := SphereMesh.new()
	sph2.radius = 0.22
	sph2.height = 0.38
	fol2.mesh = sph2
	fol2.position = Vector3(0.08, 1.05, -0.05)
	fol2.material_override = mat_foliage
	maceta.add_child(fol2)

	# Suave luz verde de crecimiento bioluminiscente
	var luz_planta := OmniLight3D.new()
	luz_planta.position = Vector3(0, 1.1, 0)
	luz_planta.light_color = Color(0.2, 0.9, 0.4)
	luz_planta.light_energy = 0.4
	luz_planta.omni_range = 2.4
	maceta.add_child(luz_planta)
	return maceta

func _crear_estanteria_industrial(padre: Node, pos: Vector3, tam: Vector3, rot_y: float) -> Node3D:
	var est := Node3D.new()
	est.position = pos
	est.rotation_degrees = Vector3(0, rot_y, 0)
	padre.add_child(est)

	# Estructura principal con colisión para evitar traspasarla
	var cuerpo := StaticBody3D.new()
	cuerpo.position = Vector3(0, tam.y * 0.5, 0)
	est.add_child(cuerpo)

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	mesh_inst.mesh = box
	mesh_inst.material_override = mat_columna
	cuerpo.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tam
	col.shape = shape
	cuerpo.add_child(col)

	# Baldas intermedias decorativas (franjas horizontales)
	for i in range(3):
		var y_rel := -tam.y * 0.3 + float(i) * (tam.y * 0.3)
		var balda := MeshInstance3D.new()
		var b_mesh := BoxMesh.new()
		b_mesh.size = Vector3(tam.x * 1.02, 0.05, tam.z * 1.02)
		balda.mesh = b_mesh
		balda.position = Vector3(0, y_rel, 0)
		balda.material_override = mat_hazard
		cuerpo.add_child(balda)

		# Cajas / suministros sobre las baldas
		var caja := MeshInstance3D.new()
		var c_mesh := BoxMesh.new()
		c_mesh.size = Vector3(tam.x * 0.6, 0.25, tam.z * 0.6)
		caja.mesh = c_mesh
		caja.position = Vector3(0, y_rel + 0.15, 0)
		caja.material_override = mat_acero_brillante
		cuerpo.add_child(caja)

	return est

func _crear_armario_taquillas(padre: Node, pos: Vector3, rot_y: float) -> Node3D:
	var arm := Node3D.new()
	arm.position = pos
	arm.rotation_degrees = Vector3(0, rot_y, 0)
	padre.add_child(arm)

	var tam := Vector3(0.7, 2.2, 1.8)
	var cuerpo := StaticBody3D.new()
	cuerpo.position = Vector3(0, tam.y * 0.5, 0)
	arm.add_child(cuerpo)

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	mesh_inst.mesh = box
	mesh_inst.material_override = mat_muro_industrial
	cuerpo.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tam
	col.shape = shape
	cuerpo.add_child(col)

	# Separadores frontales y manetas
	for i in range(3):
		var z_rel := -0.55 + float(i) * 0.55
		var linea := MeshInstance3D.new()
		var l_mesh := BoxMesh.new()
		l_mesh.size = Vector3(0.72, 2.0, 0.04)
		linea.mesh = l_mesh
		linea.position = Vector3(0, 0, z_rel)
		linea.material_override = mat_muro_carbon
		cuerpo.add_child(linea)

	# Franja amarilla de advertencia superior
	var franja := MeshInstance3D.new()
	var f_mesh := BoxMesh.new()
	f_mesh.size = Vector3(0.72, 0.12, 1.82)
	franja.mesh = f_mesh
	franja.position = Vector3(0, 0.95, 0)
	franja.material_override = mat_hazard
	cuerpo.add_child(franja)
	return arm

func _crear_monitor_cctv(padre: Node, pos: Vector3, rot_y: float, identificador: String) -> Node3D:
	var cont := Node3D.new()
	cont.position = pos
	cont.rotation_degrees = Vector3(0, rot_y, 0)
	padre.add_child(cont)

	var material_marco := StandardMaterial3D.new()
	material_marco.albedo_color = Color(0.075, 0.095, 0.11)
	material_marco.metallic = 0.68
	material_marco.roughness = 0.58
	var marco := MeshInstance3D.new()
	var malla_marco := BoxMesh.new()
	malla_marco.size = Vector3(1.8, 1.1, 0.12)
	marco.mesh = malla_marco
	marco.material_override = material_marco
	cont.add_child(marco)

	var material_pantalla := StandardMaterial3D.new()
	material_pantalla.albedo_color = Color(0.012, 0.045, 0.055)
	material_pantalla.emission_enabled = true
	material_pantalla.emission = Color(0.012, 0.095, 0.11)
	material_pantalla.emission_energy_multiplier = 0.32
	material_pantalla.roughness = 0.72
	var pantalla := MeshInstance3D.new()
	var malla_pantalla := BoxMesh.new()
	malla_pantalla.size = Vector3(1.62, 0.9, 0.025)
	pantalla.mesh = malla_pantalla
	pantalla.position.z = 0.075
	pantalla.material_override = material_pantalla
	cont.add_child(pantalla)

	var titulo := _crear_rotulo_3d(
		cont, identificador, Vector3(0, 0.16, 0.094), Color(0.52, 0.86, 0.9), 18)
	titulo.outline_size = 3
	var estado := _crear_rotulo_3d(
		cont, "ENLACE ACTIVO", Vector3(0, -0.2, 0.094), Color(0.38, 0.88, 0.62), 14)
	estado.outline_size = 2

	var material_led := StandardMaterial3D.new()
	material_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_led.albedo_color = Color(0.24, 0.95, 0.58)
	material_led.emission_enabled = true
	material_led.emission = Color(0.12, 0.8, 0.4)
	material_led.emission_energy_multiplier = 0.7
	var led := MeshInstance3D.new()
	var malla_led := SphereMesh.new()
	malla_led.radius = 0.025
	malla_led.height = 0.05
	led.mesh = malla_led
	led.position = Vector3(-0.72, -0.43, 0.094)
	led.material_override = material_led
	cont.add_child(led)
	return cont

func _crear_pantalla_informativa(padre: Node, pos: Vector3, rot_y: float, titulo: String, valor: String) -> Node3D:
	var cont := Node3D.new()
	cont.position = pos
	cont.rotation_degrees = Vector3(0, rot_y, 0)
	padre.add_child(cont)

	# Marco del panel
	var marco := MeshInstance3D.new()
	var m_mesh := BoxMesh.new()
	m_mesh.size = Vector3(1.6, 1.0, 0.1)
	marco.mesh = m_mesh
	marco.material_override = mat_columna
	cont.add_child(marco)

	# Pantalla interna emisiva
	var display := MeshInstance3D.new()
	var d_mesh := BoxMesh.new()
	d_mesh.size = Vector3(1.45, 0.85, 0.11)
	display.mesh = d_mesh
	display.material_override = mat_pantalla_monitor
	cont.add_child(display)

	# Textos informativos en alta resolución
	_crear_rotulo_3d(cont, titulo, Vector3(0, 0.22, 0.07), Color(0.3, 0.9, 1.0), 20)
	_crear_rotulo_3d(cont, valor, Vector3(0, -0.15, 0.07), Color(1.0, 0.9, 0.3), 18)
	return cont

func _crear_cuadro_boceto(padre: Node, pos: Vector3, tam: Vector3, texto: String, rot: Vector3 = Vector3.ZERO) -> Node3D:
	var cont := Node3D.new()
	cont.position = pos
	cont.rotation_degrees = rot
	padre.add_child(cont)

	var cuadro := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	cuadro.mesh = box
	cuadro.material_override = mat_cuadro_boceto
	cont.add_child(cuadro)

	var d_z: float = tam.z * 0.5 + 0.02 if tam.z < tam.x else tam.x * 0.5 + 0.02
	_crear_rotulo_3d(cont, texto, Vector3(0, 0, d_z), Color(0.5, 0.9, 1.0), 16)
	return cont

func _crear_franja_guia_suelo(padre: Node, pos: Vector3, tam: Vector3, col: Color) -> MeshInstance3D:
	var mat_guia := StandardMaterial3D.new()
	mat_guia.albedo_color = col
	mat_guia.emission_enabled = true
	mat_guia.emission = col
	mat_guia.emission_energy_multiplier = 0.9

	var franja := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	franja.mesh = box
	franja.position = pos
	franja.material_override = mat_guia
	padre.add_child(franja)
	return franja

func _crear_tanque_cilindrico(padre: Node, pos: Vector3, radio: float, alto: float, mat: Material) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.position = pos
	padre.add_child(cuerpo)

	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radio
	cyl.bottom_radius = radio
	cyl.height = alto
	mesh_inst.mesh = cyl
	mesh_inst.material_override = mat
	cuerpo.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radio
	shape.height = alto
	col.shape = shape
	cuerpo.add_child(col)

	# Bandas metálicas de contención
	for dy in [-alto * 0.3, alto * 0.3]:
		var aro := MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = radio * 0.98
		tor.outer_radius = radio * 1.08
		aro.mesh = tor
		aro.position = Vector3(0, dy, 0)
		aro.material_override = mat_hazard
		cuerpo.add_child(aro)

	return cuerpo

# ==============================================================================
# UTILIDADES DE CONSTRUCCIÓN PROCEDURAL ROBUSTA
# ==============================================================================
func _crear_bloque_con_colision(padre: Node, nom: String, pos: Vector3, tam: Vector3, mat: Material) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nom
	cuerpo.position = pos
	padre.add_child(cuerpo)

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	mesh_inst.mesh = box
	mesh_inst.material_override = mat
	cuerpo.add_child(mesh_inst)

	var col_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tam
	col_shape.shape = shape
	cuerpo.add_child(col_shape)
	return cuerpo

func _crear_bloque(padre: Node, nom: String, pos: Vector3, tam: Vector3, mat: Material) -> MeshInstance3D:
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = nom
	var box := BoxMesh.new()
	box.size = tam
	mesh_inst.mesh = box
	mesh_inst.position = pos
	mesh_inst.material_override = mat
	padre.add_child(mesh_inst)
	return mesh_inst

func _crear_tubo_industrial(padre: Node, pos: Vector3, rot: Vector3, largo: float, radio: float, mat: Material) -> MeshInstance3D:
	var tubo := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radio
	cyl.bottom_radius = radio
	cyl.height = largo
	tubo.mesh = cyl
	tubo.position = pos
	tubo.rotation_degrees = rot
	tubo.material_override = mat
	padre.add_child(tubo)
	return tubo

func _crear_luz_omni(padre: Node, nom: String, pos: Vector3, col: Color, ene: float, ran: float) -> OmniLight3D:
	var luz := OmniLight3D.new()
	luz.name = nom
	luz.position = pos
	luz.light_color = col
	luz.light_energy = ene
	luz.omni_range = ran
	padre.add_child(luz)
	return luz

func _crear_rotulo_3d(padre: Node, texto: String, pos: Vector3, col: Color, tam: int, rot: Vector3 = Vector3.ZERO) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = texto
	lbl.position = pos
	lbl.rotation_degrees = rot
	lbl.modulate = col
	lbl.font_size = tam
	lbl.outline_size = 5
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	padre.add_child(lbl)
	return lbl

func _crear_emisor_vapor(padre: Node, pos: Vector3, dir: Vector3, cantidad: int, col: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = cantidad
	p.lifetime = 1.6
	p.explosiveness = 0.05
	p.lifetime = 1.3
	p.explosiveness = 0.0
	p.direction = dir
	p.spread = 24.0
	p.initial_velocity_min = 2.4
	p.initial_velocity_max = 4.2
	p.spread = 18.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.2
	p.gravity = Vector3(0, 0.4, 0)
	p.scale_amount_min = 0.35
	p.scale_amount_max = 1.2
	p.color = col
	p.scale_amount_min = 0.08
	p.scale_amount_max = 0.28
	p.color = Color(col.r, col.g, col.b, 0.12)

	var malla := SphereMesh.new()
	malla.radius = 0.5
	malla.height = 1.0
	malla.radius = 0.2
	malla.height = 0.4
	var mat_vap := StandardMaterial3D.new()
	mat_vap.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_vap.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_vap.albedo_color = col
	mat_vap.albedo_color = Color(col.r, col.g, col.b, 0.12)
	malla.material = mat_vap
	p.mesh = malla
	padre.add_child(p)
	p.emitting = true
	return p

func _crear_emisor_ascuas(padre: Node, pos: Vector3, cantidad: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = cantidad
	p.lifetime = 2.4
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 2.8
	p.direction = Vector3(0, 1, 0)
	p.spread = 45.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.2
	p.gravity = Vector3(0, 0.6, 0)
	p.scale_amount_min = 0.04
	p.scale_amount_max = 0.12
	p.color = COL_NARANJA_CORE

	var malla := SphereMesh.new()
	malla.radius = 0.5
	malla.height = 1.0
	var mat_asc := StandardMaterial3D.new()
	mat_asc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_asc.emission_enabled = true
	mat_asc.emission = COL_NARANJA_CORE
	mat_asc.emission_energy_multiplier = 3.0
	malla.material = mat_asc
	p.mesh = malla
	padre.add_child(p)
	p.emitting = true
	return p

func _crear_emisor_chispas(padre: Node, pos: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = 24
	p.lifetime = 0.45
	p.explosiveness = 0.95
	p.direction = Vector3(0.2, -1, 0.2)
	p.spread = 65.0
	p.initial_velocity_min = 3.5
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -9.8, 0)
	p.scale_amount_min = 0.02
	p.scale_amount_max = 0.06
	p.color = Color(0.7, 0.9, 1.0)

	var malla := SphereMesh.new()
	malla.radius = 0.5
	malla.height = 1.0
	var mat_c := StandardMaterial3D.new()
	mat_c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_c.emission_enabled = true
	mat_c.emission = Color(0.7, 0.9, 1.0)
	mat_c.emission_energy_multiplier = 4.0
	malla.material = mat_c
	p.mesh = malla
	padre.add_child(p)
	p.emitting = true
	return p

# ==============================================================================
# PROGRESIÓN VISUAL CINEMATOGRÁFICA (5 MINUTOS)
# ==============================================================================
func _process(delta: float) -> void:
	tiempo_nivel += delta

	# Rotación cinemática de anillos del reactor
	if anillo_reactor_1 != null:
		anillo_reactor_1.rotate_y(delta * 0.45)
	if anillo_reactor_2 != null:
		anillo_reactor_2.rotate_x(delta * -0.6)

	# Rotación del turbofán criogénico
	if aspas_ventilador != null:
		aspas_ventilador.rotate_x(delta * 3.5)

	# Chispas en subestación
	_timer_chispa += delta
	if _timer_chispa >= 2.8:
		_timer_chispa = randf_range(0.0, 1.2)
		if chispas_subestacion != null:
			chispas_subestacion.restart()
		if luz_chispa != null:
			luz_chispa.light_energy = 2.4
	elif luz_chispa != null and luz_chispa.light_energy > 0.0:
		luz_chispa.light_energy = move_toward(luz_chispa.light_energy, 0.0, delta * 8.0)

	_actualizar_progresion_cinematica(delta)

func _actualizar_progresion_cinematica(delta: float) -> void:
	if manager == null:
		return

	var restante: float = manager.get("tiempo_restante") as float
	var transcurrido: float = clampf(300.0 - restante, 0.0, 300.0)
	var factor_peligro: float = transcurrido / 300.0

	# 1. Pulsación del Núcleo del Reactor
	if luz_reactor != null:
		var frec := 1.5 + factor_peligro * 4.0
		var pulso := (sin(tiempo_nivel * frec) + 1.0) * 0.5
		luz_reactor.light_energy = lerpf(3.2, 7.5, factor_peligro) + pulso * (1.0 + factor_peligro * 2.5)

	# 2. Transición Progresiva de Luces
	var factor_emergencia := smoothstep(0.4, 0.95, factor_peligro)
	for l_norm in luces_normales_nivel:
		if l_norm != null:
			l_norm.light_energy = lerpf(l_norm.light_energy, 0.4, factor_emergencia * delta * 2.0)

	for l_em in luces_emergencia_nivel:
		if l_em != null:
			if factor_peligro < 0.35:
				l_em.light_energy = 0.05
			elif factor_peligro < 0.75:
				l_em.light_energy = 0.45 + sin(tiempo_nivel * 2.5) * 0.25
			else:
				var parpadeo := int(tiempo_nivel * 5.0) % 2 == 0
				l_em.light_energy = 1.8 if parpadeo else 0.2

	# 3. Micro-sacudidas en los últimos 60 segundos
	if restante <= 60.0 and restante > 0.0:
		_timer_sacudida += delta
		if _timer_sacudida >= 4.5:
			_timer_sacudida = 0.0
			if camara != null and camara.has_method("sacudir"):
				camara.sacudir(0.045, 0.35)
