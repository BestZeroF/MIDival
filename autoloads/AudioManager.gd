extends Node
## Gestor ligero de audio con buses lógicos independientes y pool de voces para SFX 2D y 3D.

const BUS_MASTER: String = "Master"
const BUS_MUSICA: String = "Music"
const BUS_SFX: String = "SFX"
const TAMANO_POOL_SFX: int = 20
const CARPETA_SFX: String = "res://assets/audio/sfx/"
const CARPETA_MUSICA: String = "res://assets/audio/music/"
const UNIT_SIZE_SFX_3D: float = 6.5
const MAX_DISTANCE_SFX_3D: float = 36.0
const MAX_DB_SFX_3D: float = 3.0

var volumen_musica: float = 0.8:
	set(valor):
		volumen_musica = clampf(valor, 0.0, 1.0)
		_actualizar_volumenes_audio()

var volumen_sfx: float = 0.9:
	set(valor):
		volumen_sfx = clampf(valor, 0.0, 1.0)
		_actualizar_volumenes_audio()

var ultimo_sfx_reproducido: String = ""
var total_sfx_reproducidos: int = 0

var _bus_musica_activo: String = BUS_MASTER
var _bus_sfx_activo: String = BUS_MASTER
var _reproductor_musica: AudioStreamPlayer = null
var _pool_sfx: Array[AudioStreamPlayer] = []
var _pool_sfx_3d: Array[AudioStreamPlayer3D] = []
var _indice_sfx_2d: int = 0
var _indice_sfx_3d: int = 0
var _cache_streams: Dictionary = {}
var _ultimos_tiempos_sfx_ms: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_configurar_buses_logicos()
	_instanciar_reproductores()
	_actualizar_volumenes_audio()


func reproducir_musica(ruta: String) -> void:
	if _reproductor_musica == null:
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta, CARPETA_MUSICA)
	if ruta_valida.is_empty():
		return

	var stream_musica: AudioStream = _cargar_stream_cacheado(ruta_valida)
	if stream_musica == null:
		return

	if _reproductor_musica.stream == stream_musica and _reproductor_musica.playing:
		return

	_reproductor_musica.stream = stream_musica
	_reproductor_musica.volume_db = _calcular_db_jugador(volumen_musica, _bus_musica_activo)
	_reproductor_musica.play()


func detener_musica() -> void:
	if _reproductor_musica != null and _reproductor_musica.playing:
		_reproductor_musica.stop()


func reproducir_sfx(ruta_o_nombre: String, volumen_offset_db: float = 0.0, cooldown_minimo_s: float = 0.04) -> void:
	if _pool_sfx.is_empty():
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta_o_nombre, CARPETA_SFX)
	if ruta_valida.is_empty():
		return

	var clave_sfx: String = ruta_valida.get_file().get_basename()
	if _esta_en_cooldown_sfx(clave_sfx, cooldown_minimo_s):
		return

	var stream_sfx: AudioStream = _cargar_stream_cacheado(ruta_valida)
	if stream_sfx == null:
		return

	var reproductor: AudioStreamPlayer = _obtener_reproductor_sfx_disponible()
	reproductor.stream = stream_sfx
	reproductor.volume_db = _calcular_db_jugador(volumen_sfx, _bus_sfx_activo) + volumen_offset_db
	reproductor.pitch_scale = randf_range(0.96, 1.04)
	reproductor.play()

	_ultimos_tiempos_sfx_ms[clave_sfx] = Time.get_ticks_msec()
	ultimo_sfx_reproducido = clave_sfx
	total_sfx_reproducidos += 1


func reproducir_sfx_3d(
	ruta_o_nombre: String,
	posicion_global: Vector3,
	volumen_offset_db: float = 0.0,
	cooldown_minimo_s: float = 0.05,
	distancia_maxima: float = 36.0
) -> void:
	if _pool_sfx_3d.is_empty():
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta_o_nombre, CARPETA_SFX)
	if ruta_valida.is_empty():
		return

	var clave_sfx: String = ruta_valida.get_file().get_basename()
	if _esta_en_cooldown_sfx(clave_sfx, cooldown_minimo_s):
		return

	var stream_sfx: AudioStream = _cargar_stream_cacheado(ruta_valida)
	if stream_sfx == null:
		return

	var reproductor_3d: AudioStreamPlayer3D = _obtener_reproductor_sfx_3d_disponible()
	reproductor_3d.global_position = posicion_global
	reproductor_3d.max_distance = maxf(1.0, distancia_maxima)
	reproductor_3d.stream = stream_sfx
	reproductor_3d.volume_db = _calcular_db_jugador(volumen_sfx, _bus_sfx_activo) + volumen_offset_db
	reproductor_3d.pitch_scale = randf_range(0.95, 1.05)
	reproductor_3d.play()

	_ultimos_tiempos_sfx_ms[clave_sfx] = Time.get_ticks_msec()
	ultimo_sfx_reproducido = clave_sfx
	total_sfx_reproducidos += 1


func _configurar_buses_logicos() -> void:
	var idx_musica: int = AudioServer.get_bus_index(BUS_MUSICA)
	if idx_musica == -1:
		var nuevo_idx_musica: int = AudioServer.bus_count
		AudioServer.add_bus(nuevo_idx_musica)
		AudioServer.set_bus_name(nuevo_idx_musica, BUS_MUSICA)
		AudioServer.set_bus_send(nuevo_idx_musica, BUS_MASTER)
		idx_musica = AudioServer.get_bus_index(BUS_MUSICA)
	_bus_musica_activo = BUS_MUSICA if idx_musica != -1 else BUS_MASTER

	var idx_sfx: int = AudioServer.get_bus_index(BUS_SFX)
	if idx_sfx == -1:
		var nuevo_idx_sfx: int = AudioServer.bus_count
		AudioServer.add_bus(nuevo_idx_sfx)
		AudioServer.set_bus_name(nuevo_idx_sfx, BUS_SFX)
		AudioServer.set_bus_send(nuevo_idx_sfx, BUS_MASTER)
		idx_sfx = AudioServer.get_bus_index(BUS_SFX)
	_bus_sfx_activo = BUS_SFX if idx_sfx != -1 else BUS_MASTER


func _instanciar_reproductores() -> void:
	_reproductor_musica = AudioStreamPlayer.new()
	_reproductor_musica.name = "MusicPlayer"
	_reproductor_musica.bus = _bus_musica_activo
	add_child(_reproductor_musica)

	_pool_sfx.clear()
	_pool_sfx_3d.clear()

	for i: int in range(TAMANO_POOL_SFX):
		var player_2d: AudioStreamPlayer = AudioStreamPlayer.new()
		player_2d.name = "SFXPlayer2D_%02d" % i
		player_2d.bus = _bus_sfx_activo
		add_child(player_2d)
		_pool_sfx.append(player_2d)

		var player_3d: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		player_3d.name = "SFXPlayer3D_%02d" % i
		player_3d.bus = _bus_sfx_activo
		player_3d.unit_size = UNIT_SIZE_SFX_3D
		player_3d.max_distance = MAX_DISTANCE_SFX_3D
		player_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		player_3d.max_db = MAX_DB_SFX_3D
		add_child(player_3d)
		_pool_sfx_3d.append(player_3d)


func _actualizar_volumenes_audio() -> void:
	var idx_musica: int = AudioServer.get_bus_index(BUS_MUSICA)
	if idx_musica != -1:
		AudioServer.set_bus_volume_db(idx_musica, _lineal_a_db(volumen_musica))
	elif _reproductor_musica != null:
		_reproductor_musica.volume_db = _lineal_a_db(volumen_musica)

	var idx_sfx: int = AudioServer.get_bus_index(BUS_SFX)
	if idx_sfx != -1:
		AudioServer.set_bus_volume_db(idx_sfx, _lineal_a_db(volumen_sfx))


func _calcular_db_jugador(volumen_lineal: float, bus_asignado: String) -> float:
	if bus_asignado == BUS_MASTER:
		return _lineal_a_db(volumen_lineal)
	return 0.0


func _lineal_a_db(valor_lineal: float) -> float:
	if valor_lineal <= 0.0001:
		return -80.0
	return linear_to_db(clampf(valor_lineal, 0.0001, 1.0))


func _obtener_reproductor_sfx_disponible() -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _pool_sfx:
		if not player.playing:
			return player
	var seleccionado: AudioStreamPlayer = _pool_sfx[_indice_sfx_2d]
	_indice_sfx_2d = (_indice_sfx_2d + 1) % _pool_sfx.size()
	return seleccionado


func _obtener_reproductor_sfx_3d_disponible() -> AudioStreamPlayer3D:
	for player_3d: AudioStreamPlayer3D in _pool_sfx_3d:
		if not player_3d.playing:
			return player_3d
	var seleccionado_3d: AudioStreamPlayer3D = _pool_sfx_3d[_indice_sfx_3d]
	_indice_sfx_3d = (_indice_sfx_3d + 1) % _pool_sfx_3d.size()
	return seleccionado_3d


func _esta_en_cooldown_sfx(clave_sfx: String, cooldown_minimo_s: float) -> bool:
	if cooldown_minimo_s <= 0.0 or not _ultimos_tiempos_sfx_ms.has(clave_sfx):
		return false
	var ultimo_ms: int = int(_ultimos_tiempos_sfx_ms.get(clave_sfx, 0))
	var ahora_ms: int = Time.get_ticks_msec()
	var cooldown_ms: int = int(round(cooldown_minimo_s * 1000.0))
	return (ahora_ms - ultimo_ms) < cooldown_ms


func _cargar_stream_cacheado(ruta_valida: String) -> AudioStream:
	if ruta_valida.is_empty():
		return null

	if _cache_streams.has(ruta_valida):
		var en_cache: Variant = _cache_streams.get(ruta_valida, null)
		if en_cache is AudioStream:
			return en_cache as AudioStream

	if ResourceLoader.exists(ruta_valida):
		var recurso: Resource = ResourceLoader.load(ruta_valida)
		if recurso is AudioStream:
			var stream_recurso: AudioStream = recurso as AudioStream
			_cache_streams[ruta_valida] = stream_recurso
			return stream_recurso

	if ruta_valida.ends_with(".wav") and FileAccess.file_exists(ruta_valida):
		var ruta_global: String = ProjectSettings.globalize_path(ruta_valida)
		var stream_wav: AudioStreamWAV = AudioStreamWAV.load_from_file(ruta_global)
		if stream_wav != null:
			_cache_streams[ruta_valida] = stream_wav
			return stream_wav

	return null


func _resolver_ruta_audio(ruta_o_nombre: String, carpeta_por_defecto: String) -> String:
	var limpia: String = ruta_o_nombre.strip_edges()
	if limpia.is_empty():
		return ""

	if limpia.begins_with("res://"):
		return limpia if (ResourceLoader.exists(limpia) or FileAccess.file_exists(limpia)) else ""

	var base: String = carpeta_por_defecto + limpia
	if ResourceLoader.exists(base) or FileAccess.file_exists(base):
		return base

	var extensiones: Array[String] = [".wav", ".ogg", ".mp3"]
	for ext: String in extensiones:
		var candidata: String = base + ext
		if ResourceLoader.exists(candidata) or FileAccess.file_exists(candidata):
			return candidata

	return ""
