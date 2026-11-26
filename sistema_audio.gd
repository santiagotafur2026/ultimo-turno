class_name SistemaAudio extends Node
# ==============================================================================
# SISTEMA DE AUDIO Y MÚSICA AMBIENTAL INTEGRAL — «ÚLTIMO TURNO»
# ==============================================================================
# - Música de fondo ambiental continua de estilo tecnológico / sci-fi / sintetizadores
# - Ambientes 3D posicionales atenuados por zona (Reactor, Subestación, Criogenia, Ops, Búnker)
# - Sonidos en pasillos (ventilación, zumbidos eléctricos, maquinaria lejana)
# - Efectos de sonido interactivos para paneles, herramientas, skill check, extintor y golpes
# - Alertas y situaciones críticas: Colapso, sobrecalentamiento, parásito, victoria y derrota
# - Generación 100% nativa y procedural en memoria (AudioStreamWAV de 16-bit PCM)
# ==============================================================================

const SAMPLE_RATE := 22050

# Ajustes de volumen global accesibles
var volumen_musica_db: float = -12.0
var volumen_sfx_db: float = -6.0

# Nodos de audio
var player_musica: AudioStreamPlayer
var player_musica_tension: AudioStreamPlayer
var player_sfx_2d: AudioStreamPlayer
var player_alarma_global: AudioStreamPlayer

# Reproductores 3D posicionales para cada zona y pasillo
var emisores_3d: Dictionary = {}

# Streams en memoria cacheados
var sfx_streams: Dictionary = {}

# Referencias
var jugador: CharacterBody3D = null
var manager: GameManager = null
var nivel: Node3D = null

# Timers para sonidos aleatorios de ambiente en pasillos y salas
var _timer_pasillos: float = 0.0
var _intervalo_pasillos: float = 4.0
var _timer_beeps_control: float = 0.0

func _ready() -> void:
	name = "SistemaAudio"
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_configurar_buses()
	_generar_libreria_sonidos()
	_crear_reproductores_globales()
	_iniciar_musica_ambiental()

func _configurar_buses() -> void:
	# Verificamos si existen buses "Musica" y "SFX", si no, se usan directamente o se crean
	if AudioServer.get_bus_index("Musica") == -1:
		var idx_mus = AudioServer.bus_count
		AudioServer.add_bus(idx_mus)
		AudioServer.set_bus_name(idx_mus, "Musica")
		AudioServer.set_bus_volume_db(idx_mus, 0.0)
	
	if AudioServer.get_bus_index("SFX") == -1:
		var idx_sfx = AudioServer.bus_count
		AudioServer.add_bus(idx_sfx)
		AudioServer.set_bus_name(idx_sfx, "SFX")
		AudioServer.set_bus_volume_db(idx_sfx, 0.0)

func _crear_reproductores_globales() -> void:
	# Música ambiental base: Pad suave etéreo, arpegio sci-fi contemplativo
	player_musica = AudioStreamPlayer.new()
	player_musica.name = "MusicaAmbienteBase"
	player_musica.bus = "Musica"
	player_musica.volume_db = volumen_musica_db
	add_child(player_musica)
	
	# Música ambiental de tensión: Capa adicional con pulsaciones y sintetizador de alarma
	player_musica_tension = AudioStreamPlayer.new()
	player_musica_tension.name = "MusicaAmbienteTension"
	player_musica_tension.bus = "Musica"
	player_musica_tension.volume_db = -80.0
	add_child(player_musica_tension)
	
	# Reproductor SFX 2D para UI, alertas globales y mecánicas del jugador
	player_sfx_2d = AudioStreamPlayer.new()
	player_sfx_2d.name = "SFXGlobal2D"
	player_sfx_2d.bus = "SFX"
	player_sfx_2d.volume_db = volumen_sfx_db
	add_child(player_sfx_2d)
	
	player_alarma_global = AudioStreamPlayer.new()
	player_alarma_global.name = "AlarmaGlobalEmergencia"
	player_alarma_global.bus = "SFX"
	player_alarma_global.volume_db = -80.0
	add_child(player_alarma_global)

func vincular_nivel_y_sistemas(nivel_ref: Node3D, manager_ref: GameManager, jugador_ref: CharacterBody3D) -> void:
	nivel = nivel_ref
	manager = manager_ref
	jugador = jugador_ref
	
	_instalar_ambientes_posicionales_3d()
	_conectar_senales_de_juego()

# ==============================================================================
# SINTETIZADOR DE AUDIO PROCEDURAL (AudioStreamWAV 16-bit PCM en memoria)
# ==============================================================================
func _crear_wav_monocanal(muestras: PackedByteArray, en_bucle: bool = false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = muestras
	if en_bucle:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(muestras.size() / 2)
	return wav

func _generar_libreria_sonidos() -> void:
	# 1. Pista Musical Continua Base (12.0s en bucle perfecto, acordes drones en Dm9 / Fmaj7)
	sfx_streams["musica_base"] = _sintetizar_pad_ambiental(12.0)
	
	# 2. Pista Musical Tensión (6.0s en bucle, pulsación de bajo sintético y arpegio menor tenso)
	sfx_streams["musica_tension"] = _sintetizar_musica_tension(6.0)
	
	# 3. Loops Ambientales de Zonas (Posicionales 3D)
	sfx_streams["loop_reactor"] = _sintetizar_hum_reactor(4.0)
	sfx_streams["loop_subestacion"] = _sintetizar_hum_subestacion(3.0)
	sfx_streams["loop_refrigeracion"] = _sintetizar_viento_criogenico(4.0)
	sfx_streams["loop_ops"] = _sintetizar_clima_sala_ops(4.0)
	sfx_streams["loop_seguridad"] = _sintetizar_hum_seguridad(3.5)
	sfx_streams["loop_pasillo"] = _sintetizar_ventilacion_pasillo(4.0)
	
	# 4. Efectos Interactivos Diegéticos
	sfx_streams["beep_boton"] = _sintetizar_beep(0.08, 1200.0, 0.4)
	sfx_streams["beep_teclado"] = _sintetizar_beep(0.04, 850.0, 0.3)
	sfx_streams["reinicio_iniciar"] = _sintetizar_reinicio_progreso(false)
	sfx_streams["reinicio_exito"] = _sintetizar_reinicio_progreso(true)
	sfx_streams["enfriar_spray"] = _sintetizar_spray_enfriamiento(0.6)
	sfx_streams["extintor_disparo"] = _sintetizar_explosion_extintor(1.1)
	sfx_streams["critico_exito"] = _sintetizar_acorde_critico(true)
	sfx_streams["critico_fallo"] = _sintetizar_acorde_critico(false)
	sfx_streams["golpe_herramienta"] = _sintetizar_golpe_metalico(0.25)
	sfx_streams["equipar_herramienta"] = _sintetizar_clic_mecanico(0.12)
	sfx_streams["alerta_amenaza"] = _sintetizar_alerta_sirena(1.2, 580.0, 880.0)
	sfx_streams["sanguijuela_spawn"] = _sintetizar_gruñido_alien(0.8)
	sfx_streams["panel_apagado"] = _sintetizar_bajada_energia(1.4)
	sfx_streams["radio_chirp"] = _sintetizar_radio_chirp(0.35)

func _iniciar_musica_ambiental() -> void:
	if sfx_streams.has("musica_base"):
		player_musica.stream = sfx_streams["musica_base"]
		player_musica.play()
	
	if sfx_streams.has("musica_tension"):
		player_musica_tension.stream = sfx_streams["musica_tension"]
		player_musica_tension.play()

# ==============================================================================
# INSTALACIÓN DE AMBIENTES POSICIONALES 3D
# ==============================================================================
func _instalar_ambientes_posicionales_3d() -> void:
	# 1. Sector 2: Cámara del Reactor (0, 3.5, -24.0)
	_crear_emisor_loop_3d("AmbienteReactor", Vector3(0, 3.5, -24.0), "loop_reactor", -5.0, 26.0, 3.5)
	
	# 2. Sector 3: Subestación Eléctrica (23.0, 2.5, 0)
	_crear_emisor_loop_3d("AmbienteSubestacion", Vector3(23.0, 2.5, 0), "loop_subestacion", -8.0, 20.0, 2.5)
	
	# 3. Sector 4: Complejo de Refrigeración (-23.0, 2.5, 0)
	_crear_emisor_loop_3d("AmbienteRefrigeracion", Vector3(-23.0, 2.5, 0), "loop_refrigeracion", -7.0, 20.0, 2.5)
	
	# 4. Sector 1: Centro de Operaciones (0, 2.0, 0)
	_crear_emisor_loop_3d("AmbienteOps", Vector3(0, 2.0, 0), "loop_ops", -12.0, 16.0, 2.0)
	
	# 5. Sector 5: Sala de Seguridad y Comms (0, 2.0, 23.0)
	_crear_emisor_loop_3d("AmbienteSeguridad", Vector3(0, 2.0, 23.0), "loop_seguridad", -9.0, 18.0, 2.0)
	
	# 6. Pasillos Principales (Ventilación y zumbidos intermedios)
	_crear_emisor_loop_3d("AmbientePasilloNorte", Vector3(0, 2.5, -10.5), "loop_pasillo", -14.0, 10.0, 1.8)
	_crear_emisor_loop_3d("AmbientePasilloSur", Vector3(0, 2.5, 10.5), "loop_pasillo", -14.0, 10.0, 1.8)
	_crear_emisor_loop_3d("AmbientePasilloEste", Vector3(10.5, 2.5, 0), "loop_pasillo", -14.0, 10.0, 1.8)
	_crear_emisor_loop_3d("AmbientePasilloOeste", Vector3(-10.5, 2.5, 0), "loop_pasillo", -14.0, 10.0, 1.8)

func _crear_emisor_loop_3d(nom: String, pos: Vector3, clave_stream: String, vol_db: float, max_dist: float, unit_sz: float) -> AudioStreamPlayer3D:
	if not sfx_streams.has(clave_stream):
		return null
	var p3d := AudioStreamPlayer3D.new()
	p3d.name = nom
	p3d.position = pos
	p3d.bus = "SFX"
	p3d.stream = sfx_streams[clave_stream]
	p3d.volume_db = vol_db + volumen_sfx_db
	p3d.max_distance = max_dist
	p3d.unit_size = unit_sz
	p3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p3d.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_PHYSICS_STEP
	add_child(p3d)
	p3d.play()
	emisores_3d[nom] = p3d
	return p3d

# ==============================================================================
# CONEXIÓN DE SEÑALES INTERACTIVAS DEL GAMEPLAY
# ==============================================================================
func _conectar_senales_de_juego() -> void:
	# Interacciones del Jugador
	var interactuador = get_tree().get_first_node_in_group("interactuador")
	if interactuador != null:
		if interactuador.has_signal("reinicio_iniciado"):
			interactuador.reinicio_iniciado.connect(_on_reinicio_iniciado)
		if interactuador.has_signal("reinicio_exitoso"):
			interactuador.reinicio_exitoso.connect(_on_reinicio_exitoso)
		if interactuador.has_signal("skill_check_resultado"):
			interactuador.skill_check_resultado.connect(_on_skill_check_resultado)
		if interactuador.has_signal("extintor_disparado"):
			interactuador.extintor_disparado.connect(_on_extintor_disparado)
		if interactuador.has_signal("herramienta_cambiada"):
			interactuador.herramienta_cambiada.connect(_on_herramienta_cambiada)
		if interactuador.has_signal("golpe_parasito_ejecutado"):
			interactuador.golpe_parasito_ejecutado.connect(_on_golpe_parasito)
		if interactuador.has_signal("enfriando"):
			interactuador.enfriando.connect(_on_enfriando)

	# Eventos de Paneles
	var paneles = get_tree().get_nodes_in_group("paneles")
	for p in paneles:
		if p.has_signal("panel_apagado"):
			p.panel_apagado.connect(_on_panel_apagado)
		if p.has_signal("panel_reiniciado"):
			p.panel_reiniciado.connect(_on_panel_reiniciado)

	# Eventos del GameManager
	if manager != null:
		if manager.has_signal("amenaza_inminente"):
			manager.amenaza_inminente.connect(_on_amenaza_inminente)
		if manager.has_signal("sanguijuela_aparecida"):
			manager.sanguijuela_aparecida.connect(_on_sanguijuela_aparecida)
		if manager.has_signal("partida_terminada"):
			manager.partida_terminada.connect(_on_partida_terminada)

# ==============================================================================
# PROCESO DINÁMICO: TRANSICIONES Y VARIACIONES AMBIENTALES
# ==============================================================================
func _process(delta: float) -> void:
	if manager == null:
		return
	
	var tiempo_restante: float = manager.get("tiempo_restante") as float
	var transcurrido: float = clampf(300.0 - tiempo_restante, 0.0, 300.0)
	var factor_peligro: float = transcurrido / 300.0
	
	# Control dinámico del volumen de tensión musical según avance del turno y temperatura
	var panels_criticos: int = 0
	var paneles = get_tree().get_nodes_in_group("paneles")
	for p in paneles:
		if p.get("apagado") == true or (p.get("calor") != null and p.get("calor") >= 80.0):
			panels_criticos += 1
	
	var volumen_tension_objetivo: float = -80.0
	if factor_peligro > 0.4 or panels_criticos > 0:
		var intensidad = clampf((factor_peligro - 0.4) * 1.5 + float(panels_criticos) * 0.25, 0.0, 1.0)
		volumen_tension_objetivo = lerpf(-24.0, volumen_musica_db - 2.0, intensidad)
	
	player_musica_tension.volume_db = lerpf(player_musica_tension.volume_db, volumen_tension_objetivo, delta * 2.0)
	
	# Micro-beeps de sistemas informáticos en Centro de Operaciones
	_timer_beeps_control += delta
	if _timer_beeps_control >= 2.5:
		_timer_beeps_control = randf_range(0.0, 1.0)
		if jugador != null and jugador.global_position.distance_to(Vector3(0, 0, 0)) < 8.0:
			reproducir_sfx_posicional(Vector3(randf_range(-2.0, 2.0), 1.0, randf_range(-2.0, 2.0)), "beep_teclado", -18.0)
	
	# Sonidos de crujidos y ruidos lejanos en pasillos
	_timer_pasillos += delta
	if _timer_pasillos >= _intervalo_pasillos:
		_timer_pasillos = 0.0
		_intervalo_pasillos = randf_range(3.5, 7.0)
		if jugador != null:
			# Si el jugador está en corredores
			var pos_j = jugador.global_position
			if (abs(pos_j.x) > 4.5 and abs(pos_j.x) < 14.5) or (abs(pos_j.z) > 4.5 and abs(pos_j.z) < 14.5):
				var off := Vector3(randf_range(-4.0, 4.0), randf_range(1.0, 3.0), randf_range(-4.0, 4.0))
				reproducir_sfx_posicional(pos_j + off, "beep_boton", -22.0)

# ==============================================================================
# MÉTODOS DE REPRODUCCIÓN PÚBLICOS
# ==============================================================================
func reproducir_sfx_2d(clave: String, volumen_offset_db: float = 0.0) -> void:
	if not sfx_streams.has(clave):
		return
	player_sfx_2d.stream = sfx_streams[clave]
	player_sfx_2d.volume_db = volumen_sfx_db + volumen_offset_db
	player_sfx_2d.play()

func reproducir_sfx_posicional(pos: Vector3, clave: String, volumen_offset_db: float = 0.0, max_dist: float = 12.0) -> void:
	if not sfx_streams.has(clave):
		return
	var p := AudioStreamPlayer3D.new()
	p.bus = "SFX"
	p.position = pos
	p.stream = sfx_streams[clave]
	p.volume_db = volumen_sfx_db + volumen_offset_db
	p.max_distance = max_dist
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func ajustar_volumen_musica(db: float) -> void:
	volumen_musica_db = db
	player_musica.volume_db = db

func ajustar_volumen_sfx(db: float) -> void:
	volumen_sfx_db = db
	player_sfx_2d.volume_db = db
	for e in emisores_3d.values():
		if e is AudioStreamPlayer3D:
			e.volume_db = volumen_sfx_db

# ==============================================================================
# MANEJADORES DE EVENTOS DIEGÉTICOS
# ==============================================================================
var _timer_enfriar_sfx: float = 0.0
func _on_enfriando(panel: Node3D, delta: float) -> void:
	_timer_enfriar_sfx += delta
	if _timer_enfriar_sfx >= 0.35:
		_timer_enfriar_sfx = 0.0
		if panel != null:
			reproducir_sfx_posicional(panel.global_position, "enfriar_spray", -12.0, 8.0)

func _on_reinicio_iniciado(panel: Node3D) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "reinicio_iniciar", -4.0)

func _on_reinicio_exitoso(panel: Node3D) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "reinicio_exito", 0.0)

func _on_skill_check_resultado(exito: bool, panel: Node3D) -> void:
	var clave = "critico_exito" if exito else "critico_fallo"
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, clave, 2.0)
	else:
		reproducir_sfx_2d(clave, 0.0)

func _on_extintor_disparado(_cargas: int, panel: Node3D) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "extintor_disparo", 2.0, 16.0)
	else:
		reproducir_sfx_2d("extintor_disparo", 0.0)

func _on_herramienta_cambiada(_tipo: int) -> void:
	reproducir_sfx_2d("equipar_herramienta", -4.0)

func _on_golpe_parasito(panel: Node3D, _exito: bool) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "golpe_herramienta", 2.0)

func _on_panel_apagado(panel: Node3D) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "panel_apagado", 3.0, 22.0)
	reproducir_sfx_2d("alerta_amenaza", -4.0)

func _on_panel_reiniciado(panel: Node3D) -> void:
	if panel != null:
		reproducir_sfx_posicional(panel.global_position, "reinicio_exito", 1.0)

func _on_amenaza_inminente(segundos: float) -> void:
	if segundos <= 3.0 and int(segundos * 2.0) % 2 == 0:
		reproducir_sfx_2d("beep_boton", -4.0)

func _on_sanguijuela_aparecida(_nombre_panel: String) -> void:
	reproducir_sfx_2d("sanguijuela_spawn", 4.0)
	reproducir_sfx_2d("alerta_amenaza", 0.0)

func _on_partida_terminada(victoria: bool, _motivo: String, _puntaje: int) -> void:
	if victoria:
		reproducir_sfx_2d("reinicio_exito", 4.0)
	else:
		reproducir_sfx_2d("panel_apagado", 6.0)

# ==============================================================================
# ALGORITMOS DE SÍNTESIS DE AUDIO (Generación 16-bit PCM en Bytes)
# ==============================================================================
func _sintetizar_pad_ambiental(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	# Progresión Dm9 -> Bbmaj7 -> C9 -> Fmaj7
	var acordes := [
		[146.83, 174.61, 220.0, 261.63, 329.63], # Dm9
		[116.54, 174.61, 233.08, 293.66, 349.23], # Bbmaj7
		[130.81, 196.0, 246.94, 293.66, 392.0],  # C9
		[174.61, 220.0, 261.63, 329.63, 440.0]  # Fmaj7
	]
	
	var paso_acorde := float(total_muestras) / float(acordes.size())
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var idx_a := int(float(i) / paso_acorde) % acordes.size()
		var notas: Array = acordes[idx_a]
		
		var muestra_sum: float = 0.0
		for frec in notas:
			# Onda seno pura + ligera distorsión armónica suave + vibrato lento (chorus cálido)
			var f: float = frec as float
			var lfo := sin(t * 0.45 * TAU) * 0.4
			var s := sin((f + lfo) * t * TAU)
			var sub := sin((f * 0.5) * t * TAU) * 0.35
			var s2 := sin((f * 2.0) * t * TAU) * 0.12
			muestra_sum += s + sub + s2
		
		muestra_sum /= float(notas.size()) * 1.5
		
		# Envolvente envolvente para bucle 100% perfecto sin clics
		var fade := 1.0
		if i < 4000:
			fade = float(i) / 4000.0
		elif i > (total_muestras - 4000):
			fade = float(total_muestras - i) / 4000.0
		
		var amp := int(clampf(muestra_sum * fade * 0.65, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_musica_tension(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Pulsación rítmica de bajo sintético a 120 BPM (2 Hz)
		var tempo := 2.0
		var pulso := fmod(t * tempo, 1.0)
		var env_pulso := exp(-pulso * 6.0)
		
		# Tono bajo D (73.42 Hz) con diente de sierra suave filtrado
		var f_bajo := 73.42
		var bajo := (fmod(t * f_bajo, 1.0) * 2.0 - 1.0) * env_pulso * 0.6
		
		# Arpegio tenso rápido en 16ths
		var notas_arp := [220.0, 261.63, 311.13, 392.0] # Dm tríada con tritono
		var step_arp := int(t * 8.0) % notas_arp.size()
		var f_arp: float = notas_arp[step_arp]
		var env_arp := exp(-fmod(t * 8.0, 1.0) * 8.0)
		var arp := sin(t * f_arp * TAU) * env_arp * 0.25
		
		var mezcla := (bajo + arp) * 0.6
		
		var fade := 1.0
		if i < 2000:
			fade = float(i) / 2000.0
		elif i > (total_muestras - 2000):
			fade = float(total_muestras - i) / 2000.0
			
		var amp := int(clampf(mezcla * fade, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
		
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_hum_reactor(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Sub-bajo pesado (48 Hz) con pulsación térmica lenta (0.7 Hz)
		var sub := sin(t * 48.0 * TAU) * 0.55
		var sub2 := sin(t * 96.0 * TAU) * 0.25
		var pulso := (sin(t * 0.7 * TAU) + 1.0) * 0.5
		var vibracion := (sub + sub2) * (0.7 + pulso * 0.5)
		# Ruido marrón suave de maquinaria lejana
		var ruido := (randf() * 2.0 - 1.0) * 0.12
		
		var muestra := (vibracion + ruido) * 0.7
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_hum_subestacion(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Zumbido eléctrico a 60 Hz y armónicos a 120 Hz, 180 Hz y 240 Hz
		var h60 := sin(t * 60.0 * TAU) * 0.4
		var h120 := sin(t * 120.0 * TAU) * 0.35
		var h180 := sin(t * 180.0 * TAU) * 0.15
		var h240 := sin(t * 240.0 * TAU) * 0.08
		# Pequeño crepitar estático intermitente
		var stat := (randf() * 2.0 - 1.0) * 0.05
		var muestra := (h60 + h120 + h180 + h240 + stat) * 0.6
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_viento_criogenico(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	var filtro: float = 0.0
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Ruido blanco filtrado paso bajo / paso banda modulado simulando flujo de gas N2 frío
		var blanco := randf() * 2.0 - 1.0
		filtro = lerpf(filtro, blanco, 0.15)
		var silbido := sin(t * 420.0 * TAU) * 0.12 * (sin(t * 1.2) * 0.5 + 0.5)
		var muestra := (filtro * 0.6 + silbido) * 0.5
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_clima_sala_ops(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	var f_aire: float = 0.0
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Flujo de ventilación climatizada suave + zumbido ligero de transformador de cómputo
		var r := randf() * 2.0 - 1.0
		f_aire = lerpf(f_aire, r, 0.08)
		var hum := sin(t * 110.0 * TAU) * 0.12
		var muestra := (f_aire * 0.4 + hum) * 0.4
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_hum_seguridad(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		# Tono alto de tubo CRT (15 kHz atenuado / simulación en 7.8 kHz) + transformador seco
		var crt := sin(t * 7800.0 * TAU) * 0.03
		var hum := sin(t * 100.0 * TAU) * 0.3
		var fan := (randf() * 2.0 - 1.0) * 0.08
		var muestra := (crt + hum + fan) * 0.5
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_ventilacion_pasillo(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	var f_v: float = 0.0
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var r := randf() * 2.0 - 1.0
		f_v = lerpf(f_v, r, 0.05) # Paso bajo profundo
		var mod_v := (sin(t * 0.5 * TAU) + 1.0) * 0.5
		var muestra := f_v * (0.6 + mod_v * 0.4) * 0.45
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, true)

func _sintetizar_beep(duracion: float, frec: float, vol: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 22.0)
		var muestra := sin(t * frec * TAU) * env * vol
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_reinicio_progreso(exito: bool) -> AudioStreamWAV:
	var duracion := 0.6 if exito else 0.35
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var f := lerpf(400.0, 1100.0, t / duracion) if exito else lerpf(350.0, 600.0, t / duracion)
		var env := 1.0 if not exito else (1.0 - t / duracion)
		var muestra := sin(t * f * TAU) * env * 0.45
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_spray_enfriamiento(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	var f: float = 0.0
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 4.0)
		var r := randf() * 2.0 - 1.0
		f = lerpf(f, r, 0.3)
		var muestra := f * env * 0.4
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_explosion_extintor(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	var lp: float = 0.0
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 3.0)
		var r := randf() * 2.0 - 1.0
		lp = lerpf(lp, r, 0.22)
		var boom := sin(t * 55.0 * TAU) * exp(-t * 6.0) * 0.6
		var muestra := (lp * 0.7 + boom) * env * 0.65
		var amp := int(clampf(muestra, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_acorde_critico(exito: bool) -> AudioStreamWAV:
	var duracion := 0.45
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	var notas = [523.25, 659.25, 783.99, 1046.5] if exito else [220.0, 207.65, 196.0]
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 7.0)
		var suma := 0.0
		for n in notas:
			suma += sin(t * float(n) * TAU)
		suma = (suma / float(notas.size())) * env * 0.55
		var amp := int(clampf(suma, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_golpe_metalico(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 18.0)
		var m1 := sin(t * 880.0 * TAU)
		var m2 := sin(t * 1320.0 * TAU) * 0.6
		var clank := (m1 + m2) * env * 0.55
		var amp := int(clampf(clank, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_clic_mecanico(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 40.0)
		var m := (randf() * 2.0 - 1.0) * env * 0.4
		var amp := int(clampf(m, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_alerta_sirena(duracion: float, f_ini: float, f_fin: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var f := lerpf(f_ini, f_fin, sin(t * 3.0 * TAU) * 0.5 + 0.5)
		var m := sin(t * f * TAU) * 0.55
		var amp := int(clampf(m, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_gruñido_alien(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := sin(t / duracion * PI)
		var mod_freq := sin(t * 35.0 * TAU) * 60.0
		var sub := sin((110.0 + mod_freq) * t * TAU)
		var rasp := (randf() * 2.0 - 1.0) * 0.25
		var m := (sub + rasp) * env * 0.6
		var amp := int(clampf(m, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_bajada_energia(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / duracion
		var f := lerpf(650.0, 45.0, prog * prog)
		var env := 1.0 - prog
		var m := sin(t * f * TAU) * env * 0.6
		var amp := int(clampf(m, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)

func _sintetizar_radio_chirp(duracion: float) -> AudioStreamWAV:
	var total_muestras := int(duracion * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(total_muestras * 2)
	
	for i in range(total_muestras):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 12.0)
		var chirp := sin(t * 1800.0 * TAU) * env * 0.35
		var stat := (randf() * 2.0 - 1.0) * env * 0.15
		var m := chirp + stat
		var amp := int(clampf(m, -0.99, 0.99) * 32767.0)
		bytes.encode_s16(i * 2, amp)
	return _crear_wav_monocanal(bytes, false)
