class_name BossDragon
extends EnemyBase
## Jefe de Ronda 10 del Bosque (Dragón): ciclo obligatorio de 20.0 s de vuelo / 8.0 s en tierra y fuego amigo unidireccional.

enum FaseDragon {
	VUELO,
	TIERRA,
}

const DURACION_FASE_VUELO: float = 20.0
const DURACION_FASE_TIERRA: float = 8.0
const ALTURA_VUELO_M: float = 6.5
const VELOCIDAD_VUELO_PASADA: float = 14.0
const VELOCIDAD_ASCENSO_Y: float = 11.0
const LONGITUD_SEMIPASADA_M: float = 20.0
const INTERVALO_FUEGO_PASADA: float = 0.45
const RADIO_ZONA_FUEGO_M: float = 3.2
const DURACION_ZONA_QUEMADA_S: float = 3.5
const INTERVALO_TICK_QUEMADURA_SUELO: float = 0.50
const RADIO_BARRIDO_FISICO_TIERRA: float = 3.6

const LIMITE_ARENA_DRAGON_XZ: float = 42.0
const ALTURA_MIN_DRAGON_Y: float = 0.0
const ALTURA_MAX_DRAGON_Y: float = 12.0
const DISTANCIA_MAX_AL_JUGADOR_M: float = 34.0
const DISTANCIA_AUDIO_DRAGON: float = 64.0


class ZonaFuegoDragon extends Area3D:
	var dano_base_fuego: float = 50.0
	var radio_zona: float = 3.2
	var duracion_restante: float = 3.5
	var dragon_emisor: Node3D = null
	var _acumulador_tick: float = 0.0

	func _ready() -> void:
		monitoring = false
		monitorable = false

		var malla: MeshInstance3D = MeshInstance3D.new()
		malla.name = "DragonScorchMesh"
		var disco: CylinderMesh = CylinderMesh.new()
		disco.top_radius = radio_zona
		disco.bottom_radius = radio_zona
		disco.height = 0.08
		disco.radial_segments = 12
		disco.rings = 1
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = Color(1.0, 0.36, 0.08, 0.72)
		disco.material = mat
		malla.mesh = disco
		malla.position = Vector3(0.0, 0.05, 0.0)
		add_child(malla)

		# Impacto inicial inmediato sobre terreno (jugador + fuego amigo unidireccional a otros enemigos)
		_aplicar_dano_en_radio(dano_base_fuego)

	func _physics_process(delta: float) -> void:
		duracion_restante -= delta
		if duracion_restante <= 0.0:
			queue_free()
			return

		_acumulador_tick += delta
		if _acumulador_tick >= INTERVALO_TICK_QUEMADURA_SUELO:
			_acumulador_tick -= INTERVALO_TICK_QUEMADURA_SUELO
			_aplicar_dano_en_radio(dano_base_fuego * 0.30)

	func _aplicar_dano_en_radio(cantidad_dano: float) -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null or cantidad_dano <= 0.0:
			return

		var radio_sq: float = radio_zona * radio_zona

		# 1. Daño pesado al jugador si pisa la estela ardiente
		var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
		if jugador is Node3D and is_instance_valid(jugador):
			var j3d: Node3D = jugador
			var dist_j_xz: float = Vector2(
				j3d.global_position.x - global_position.x,
				j3d.global_position.z - global_position.z
			).length_squared()
			if dist_j_xz <= radio_sq and absf(j3d.global_position.y - global_position.y) <= 2.6:
				if j3d.has_method("recibir_dano"):
					j3d.call("recibir_dano", cantidad_dano, true, dragon_emisor)
				if j3d.has_method("aplicar_efecto_estado_jefe"):
					var tipo_ef: String = "fuego"
					var asc: int = 1
					if dragon_emisor != null:
						var ef_cand: Variant = dragon_emisor.get("efecto_dano_jefe_actual")
						if ef_cand is String and not str(ef_cand).is_empty():
							tipo_ef = str(ef_cand)
						asc = int(dragon_emisor.get("nivel_ascension_jefe"))
					j3d.call("aplicar_efecto_estado_jefe", tipo_ef, 3.0, 5.0 + float(asc) * 2.0)

		# 2. Fuego amigo unidireccional: daña directamente a los demás enemigos del mapa sin alterar su aggro
		var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
		for nodo: Node in enemigos:
			if nodo == dragon_emisor or not (nodo is Node3D) or not is_instance_valid(nodo):
				continue
			if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
				continue
			var enemigo_3d: Node3D = nodo
			var dist_e_xz: float = Vector2(
				enemigo_3d.global_position.x - global_position.x,
				enemigo_3d.global_position.z - global_position.z
			).length_squared()
			if dist_e_xz <= radio_sq and absf(enemigo_3d.global_position.y - global_position.y) <= 2.6:
				if enemigo_3d.has_method("recibir_dano"):
					enemigo_3d.call("recibir_dano", cantidad_dano, "fuego_dragon", dragon_emisor)


@export var iniciar_en_vuelo: bool = true

var fase_actual: FaseDragon = FaseDragon.VUELO
var tiempo_restante_fase: float = DURACION_FASE_VUELO
var _altura_suelo_base: float = 0.0

var _destino_pasada_xz: Vector3 = Vector3.ZERO
var _direccion_pasada_xz: Vector3 = Vector3.FORWARD
var _direccion_pasada: Vector3 = Vector3.FORWARD
var _pasada_activa: bool = false
var _temporizador_fuego_vuelo: float = 0.0
var _tiempo_aleteo: float = 0.0
var _ultimo_ciclo_aleteo_sfx: int = 0

var _ala_izquierda: Node3D = null
var _ala_derecha: Node3D = null
var _rig_dragon_root: Node3D = null
var _rig_cuerpo_dragon: Node3D = null
var _rig_cuello_dragon: Node3D = null
var _rig_cabeza_dragon: Node3D = null
var _rig_mandibula_dragon: Node3D = null
var _rig_cola_pivots: Array[Node3D] = []
var _rig_patas_delanteras: Array[Node3D] = []
var _rig_patas_traseras: Array[Node3D] = []
var _tiempo_aliento_boca: float = 0.0
var _tiempo_ataque_tierra: float = 0.0
var _modelo_dragon_construido: bool = false


func _ready() -> void:
	enemy_id = "dragon"
	super._ready()
	_altura_suelo_base = global_position.y
	_construir_silueta_dragon()

	if iniciar_en_vuelo:
		entrar_fase_vuelo()
	else:
		entrar_fase_tierra()
		AudioManager.reproducir_sfx_3d("boss_dragon_roar", global_position, 1.5, 0.25, DISTANCIA_AUDIO_DRAGON)


func _obtener_sfx_muerte_enemigo() -> String:
	return "boss_dragon_death"


func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:
	super.establecer_posicion_spawn(posicion_mundo)
	_altura_suelo_base = posicion_mundo.y
	if fase_actual == FaseDragon.VUELO:
		global_position.y = _altura_suelo_base + ALTURA_VUELO_M


func _usar_ia_terrestre_estandar() -> bool:
	return fase_actual == FaseDragon.TIERRA


func notificar_agarre(_agarrado: bool) -> void:
	# Categoría 4: estrictamente inmune al agarre del Bárbaro
	return


func entrar_fase_vuelo() -> void:
	_cancelar_ventana_parry()
	fase_actual = FaseDragon.VUELO
	tiempo_restante_fase = DURACION_FASE_VUELO
	_pasada_activa = false
	_temporizador_fuego_vuelo = 0.25
	_ultimo_ciclo_aleteo_sfx = int(floor(_tiempo_aleteo / TAU))
	velocity = Vector3.ZERO
	AudioManager.reproducir_sfx_3d("boss_dragon_roar", global_position, 1.5, 0.25, DISTANCIA_AUDIO_DRAGON)


func entrar_fase_tierra() -> void:
	_cancelar_ventana_parry()
	fase_actual = FaseDragon.TIERRA
	tiempo_restante_fase = maxf(4.0, DURACION_FASE_TIERRA / multiplicador_agresividad_jefe)
	_pasada_activa = false
	global_position.y = _altura_suelo_base
	velocity = Vector3.ZERO
	estado_ia = EstadoIA.PERSECUCION
	if _ala_izquierda != null:
		_ala_izquierda.rotation.z = 0.25
	if _ala_derecha != null:
		_ala_derecha.rotation.z = -0.25
	AudioManager.reproducir_sfx_3d("boss_dragon_land", global_position, 1.0, 0.10, DISTANCIA_AUDIO_DRAGON)

	if nivel_ascension_jefe >= 2:
		var arbol: SceneTree = get_tree()
		if arbol != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(arbol, global_position, 6.0, "fuego")
			var jug: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
			if jug is Node3D and is_instance_valid(jug):
				var j3d: Node3D = jug
				if global_position.distance_to(j3d.global_position) <= 6.0:
					if j3d.has_method("recibir_dano"):
						j3d.call("recibir_dano", obtener_dano_efectivo() * 0.75, true, self)
					if j3d.has_method("aplicar_efecto_estado_jefe"):
						j3d.call("aplicar_efecto_estado_jefe", efecto_dano_jefe_actual if not efecto_dano_jefe_actual.is_empty() else "fuego", 3.0, 5.0 + float(nivel_ascension_jefe) * 2.0)


func _al_configurar_ascension_jefe(_ciclo: int) -> void:
	efecto_dano_jefe_actual = "fuego"
	if nivel_ascension_jefe >= 2:
		fijar_escala_base_visual(Vector3.ONE * (1.0 + 0.10 * float(mini(nivel_ascension_jefe - 1, 3))))


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not esta_muerto and estado_ia != EstadoIA.MUERTO:
		_aplicar_confinamiento_arena_dragon(delta)


func _procesar_comportamiento_especial(delta: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	tiempo_restante_fase -= delta

	if fase_actual == FaseDragon.VUELO:
		_animar_aleteo(delta)
		if tiempo_restante_fase <= 0.0:
			entrar_fase_tierra()
			_aplicar_confinamiento_arena_dragon(delta)
			return
		_procesar_vuelo_y_aliento(delta)
	else:
		# Fase de Tierra (8.0 s de descanso obligatorio al alcance cuerpo a cuerpo)
		_animar_aleteo(delta)
		if tiempo_restante_fase <= 0.0 and estado_ia != EstadoIA.PREPARANDO_ATAQUE_PARRY:
			entrar_fase_vuelo()

	_aplicar_confinamiento_arena_dragon(delta)


func _aplicar_confinamiento_arena_dragon(delta: float = 0.016) -> void:
	var jugador: Node3D = _obtener_nodo_jugador()
	var fuera_xz: bool = absf(global_position.x) > LIMITE_ARENA_DRAGON_XZ or absf(global_position.z) > LIMITE_ARENA_DRAGON_XZ
	var fuera_y: bool = global_position.y < ALTURA_MIN_DRAGON_Y or global_position.y > ALTURA_MAX_DRAGON_Y
	var lejos_jugador: bool = false

	if jugador != null and is_instance_valid(jugador):
		var vec_desde_jugador: Vector2 = Vector2(
			global_position.x - jugador.global_position.x,
			global_position.z - jugador.global_position.z
		)
		if vec_desde_jugador.length() > DISTANCIA_MAX_AL_JUGADOR_M:
			lejos_jugador = true
			var dir_desde_j: Vector2 = vec_desde_jugador.normalized()
			global_position.x = jugador.global_position.x + dir_desde_j.x * DISTANCIA_MAX_AL_JUGADOR_M
			global_position.z = jugador.global_position.z + dir_desde_j.y * DISTANCIA_MAX_AL_JUGADOR_M

	global_position.x = clampf(global_position.x, -LIMITE_ARENA_DRAGON_XZ, LIMITE_ARENA_DRAGON_XZ)
	global_position.z = clampf(global_position.z, -LIMITE_ARENA_DRAGON_XZ, LIMITE_ARENA_DRAGON_XZ)
	global_position.y = clampf(global_position.y, ALTURA_MIN_DRAGON_Y, ALTURA_MAX_DRAGON_Y)

	if fuera_xz or fuera_y or lejos_jugador:
		var punto_retorno: Vector3 = Vector3.ZERO
		if jugador != null and is_instance_valid(jugador):
			punto_retorno = Vector3(
				clampf(jugador.global_position.x, -30.0, 30.0),
				_altura_suelo_base,
				clampf(jugador.global_position.z, -30.0, 30.0)
			)
		var hacia_centro: Vector3 = punto_retorno - global_position
		hacia_centro.y = 0.0
		if hacia_centro.length_squared() < 0.01:
			hacia_centro = -global_position
			hacia_centro.y = 0.0
		if hacia_centro.length_squared() > 0.001:
			_direccion_pasada_xz = hacia_centro.normalized()
		else:
			_direccion_pasada_xz = Vector3.FORWARD
		_direccion_pasada = _direccion_pasada_xz
		_destino_pasada_xz = punto_retorno + _direccion_pasada_xz * 12.0
		_destino_pasada_xz.x = clampf(_destino_pasada_xz.x, -32.0, 32.0)
		_destino_pasada_xz.z = clampf(_destino_pasada_xz.z, -32.0, 32.0)
		_pasada_activa = true
		if fase_actual == FaseDragon.VUELO:
			velocity.x = _direccion_pasada_xz.x * VELOCIDAD_VUELO_PASADA
			velocity.z = _direccion_pasada_xz.z * VELOCIDAD_VUELO_PASADA
		_orientar_hacia_direccion(_direccion_pasada_xz, clampf(delta * 12.0, 0.2, 1.0))


func _procesar_vuelo_y_aliento(delta: float) -> void:
	var altura_objetivo: float = _altura_suelo_base + ALTURA_VUELO_M
	var diff_y: float = altura_objetivo - global_position.y
	if absf(diff_y) > 0.08:
		velocity.y = clampf(diff_y * 6.0, -VELOCIDAD_ASCENSO_Y, VELOCIDAD_ASCENSO_Y)
	else:
		global_position.y = altura_objetivo
		velocity.y = 0.0

	if estado_ia == EstadoIA.ATURDIDO:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		tiempo_stun_restante = maxf(0.0, tiempo_stun_restante - delta)
		if tiempo_stun_restante <= 0.0:
			if vfx_estrellas_stun != null:
				vfx_estrellas_stun.visible = false
			estado_ia = EstadoIA.PERSECUCION
		return

	if not _pasada_activa:
		_preparar_siguiente_pasada_recta()

	var hacia_meta: Vector3 = _destino_pasada_xz - global_position
	hacia_meta.y = 0.0
	if hacia_meta.length() <= 1.5:
		_pasada_activa = false
		return

	_orientar_hacia_direccion(_direccion_pasada_xz, delta * 7.0)
	velocity.x = _direccion_pasada_xz.x * VELOCIDAD_VUELO_PASADA
	velocity.z = _direccion_pasada_xz.z * VELOCIDAD_VUELO_PASADA

	# Aliento ígneo continuo hacia el suelo a lo largo de la trayectoria de pasada
	_temporizador_fuego_vuelo -= delta
	if _temporizador_fuego_vuelo <= 0.0:
		var intervalo_fuego: float = INTERVALO_FUEGO_PASADA
		if nivel_ascension_jefe >= 2:
			intervalo_fuego = maxf(0.22, INTERVALO_FUEGO_PASADA / multiplicador_agresividad_jefe)
		_temporizador_fuego_vuelo = intervalo_fuego
		_crear_zona_fuego_bajo_trayectoria()
		if nivel_ascension_jefe >= 2:
			call_deferred("_crear_zona_fuego_adicional_offset", 2.2)


func _preparar_siguiente_pasada_recta() -> void:
	var pivote_arena: Vector3 = Vector3(0.0, _altura_suelo_base, 0.0)
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador != null:
		pivote_arena = Vector3(jugador.global_position.x, _altura_suelo_base, jugador.global_position.z)

	var hacia_pivote: Vector3 = pivote_arena - global_position
	hacia_pivote.y = 0.0
	if hacia_pivote.length_squared() < 1.0:
		var ang_azar: float = randf() * TAU
		_direccion_pasada_xz = Vector3(cos(ang_azar), 0.0, sin(ang_azar))
	else:
		_direccion_pasada_xz = hacia_pivote.normalized()

	_destino_pasada_xz = pivote_arena + _direccion_pasada_xz * LONGITUD_SEMIPASADA_M
	_destino_pasada_xz.x = clampf(_destino_pasada_xz.x, -34.0, 34.0)
	_destino_pasada_xz.z = clampf(_destino_pasada_xz.z, -34.0, 34.0)
	_pasada_activa = true


func _crear_zona_fuego_bajo_trayectoria() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_destino == null:
		return

	var zona: ZonaFuegoDragon = ZonaFuegoDragon.new()
	zona.dano_base_fuego = obtener_dano_efectivo()
	zona.radio_zona = RADIO_ZONA_FUEGO_M
	zona.duracion_restante = DURACION_ZONA_QUEMADA_S
	zona.dragon_emisor = self

	escena_destino.add_child(zona)
	zona.global_position = Vector3(global_position.x, _altura_suelo_base, global_position.z)
	_tiempo_aliento_boca = 0.45
	AudioManager.reproducir_sfx_3d("boss_dragon_fire_breath", zona.global_position, 0.0, 0.35, DISTANCIA_AUDIO_DRAGON)


func _crear_zona_fuego_adicional_offset(offset_dist: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null or esta_muerto:
		return
	var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_destino == null:
		return
	var zona: ZonaFuegoDragon = ZonaFuegoDragon.new()
	zona.dano_base_fuego = obtener_dano_efectivo() * 0.85
	zona.radio_zona = RADIO_ZONA_FUEGO_M
	zona.duracion_restante = DURACION_ZONA_QUEMADA_S
	zona.dragon_emisor = self
	escena_destino.add_child(zona)
	var pos_off: Vector3 = global_position + _direccion_pasada_xz * offset_dist
	zona.global_position = Vector3(pos_off.x, _altura_suelo_base, pos_off.z)


func _ejecutar_ataque_especial() -> void:
	# Regla de Fuego Amigo Unidireccional en Tierra: si otros enemigos se interponen en el golpe físico, reciben el daño
	_tiempo_ataque_tierra = 0.45
	AudioManager.reproducir_sfx_3d("boss_dragon_tail_sweep", global_position, 0.5, 0.15, DISTANCIA_AUDIO_DRAGON)
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var dano_golpe: float = obtener_dano_efectivo()
	var frente_dragon: Vector3 = -global_transform.basis.z
	frente_dragon.y = 0.0
	if frente_dragon.length_squared() > 0.001:
		frente_dragon = frente_dragon.normalized()

	var centro_barrido: Vector3 = global_position + frente_dragon * 1.8
	var radio_sq: float = RADIO_BARRIDO_FISICO_TIERRA * RADIO_BARRIDO_FISICO_TIERRA

	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador != null and is_instance_valid(jugador):
		if centro_barrido.distance_squared_to(jugador.global_position) <= radio_sq:
			if jugador.has_method("recibir_dano"):
				jugador.call("recibir_dano", dano_golpe, true, self)
			if jugador.has_method("aplicar_efecto_estado_jefe"):
				jugador.call("aplicar_efecto_estado_jefe", efecto_dano_jefe_actual if not efecto_dano_jefe_actual.is_empty() else "fuego", 3.0, 5.0 + float(nivel_ascension_jefe) * 2.0)

	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var otro_3d: Node3D = nodo
		if centro_barrido.distance_squared_to(otro_3d.global_position) <= radio_sq:
			if otro_3d.has_method("recibir_dano"):
				otro_3d.call("recibir_dano", dano_golpe, "fuego_dragon", self)


func _animar_aleteo(delta: float) -> void:
	var dt: float = maxf(0.0, delta)
	_tiempo_aleteo += dt * (7.2 if fase_actual == FaseDragon.VUELO else 3.8)
	if fase_actual == FaseDragon.VUELO and estado_ia != EstadoIA.ATURDIDO and dt > 0.0:
		var ciclo_aleteo_actual: int = int(floor(_tiempo_aleteo / TAU))
		if ciclo_aleteo_actual > _ultimo_ciclo_aleteo_sfx:
			_ultimo_ciclo_aleteo_sfx = ciclo_aleteo_actual
			AudioManager.reproducir_sfx_3d("boss_dragon_wing_flap", global_position, 0.0, 0.45, DISTANCIA_AUDIO_DRAGON)
	if _tiempo_aliento_boca > 0.0:
		_tiempo_aliento_boca = maxf(0.0, _tiempo_aliento_boca - dt)
	if _tiempo_ataque_tierra > 0.0:
		_tiempo_ataque_tierra = maxf(0.0, _tiempo_ataque_tierra - dt)

	var seno: float = sin(_tiempo_aleteo)
	var coseno: float = cos(_tiempo_aleteo)

	if estado_ia == EstadoIA.ATURDIDO:
		if _rig_cuello_dragon != null:
			_rig_cuello_dragon.rotation = Vector3(-0.42, sin(_tiempo_aleteo * 0.6) * 0.24, 0.0)
		if _rig_cabeza_dragon != null:
			_rig_cabeza_dragon.rotation = Vector3(-0.22, cos(_tiempo_aleteo * 0.6) * 0.20, sin(_tiempo_aleteo * 0.6) * 0.16)
		if _rig_mandibula_dragon != null:
			_rig_mandibula_dragon.rotation.x = -0.20
		if _ala_izquierda != null:
			_ala_izquierda.rotation = Vector3(0.0, 0.35, -0.35)
		if _ala_derecha != null:
			_ala_derecha.rotation = Vector3(0.0, -0.35, 0.35)
		return

	if fase_actual == FaseDragon.VUELO:
		# Vuelo: aleteo amplio, cuerpo ligeramente cabeceando, patas recogidas, cuello al frente y cola ondulante
		var angulo_ala: float = seno * 0.64
		if _ala_izquierda != null:
			_ala_izquierda.rotation = Vector3(-0.12, 0.08, angulo_ala)
		if _ala_derecha != null:
			_ala_derecha.rotation = Vector3(-0.12, -0.08, -angulo_ala)
		if _rig_cuerpo_dragon != null:
			_rig_cuerpo_dragon.position.y = 0.92 + coseno * 0.10
			_rig_cuerpo_dragon.rotation = Vector3(-0.10 + coseno * 0.05, 0.0, 0.0)
		if _rig_cuello_dragon != null:
			_rig_cuello_dragon.rotation = Vector3(-0.18 + coseno * 0.06, 0.0, 0.0)
		if _rig_cabeza_dragon != null:
			_rig_cabeza_dragon.rotation = Vector3(0.14 if _tiempo_aliento_boca > 0.0 else 0.06, 0.0, 0.0)
		if _rig_mandibula_dragon != null:
			_rig_mandibula_dragon.rotation.x = -0.52 if _tiempo_aliento_boca > 0.0 else (-0.12 - absf(seno) * 0.10)
		for p_del: Node3D in _rig_patas_delanteras:
			p_del.rotation = Vector3(-0.82, 0.0, 0.0)
		for p_tras: Node3D in _rig_patas_traseras:
			p_tras.rotation = Vector3(-0.95, 0.0, 0.0)
	else:
		# Tierra: alas plegadas sobre el lomo, marcha cuadrúpeda pesada y rugido/mordida en ataque/parry
		var vel_xz: float = Vector2(velocity.x, velocity.z).length()
		var peso_paso: float = clampf(vel_xz / maxf(1.0, velocidad_base), 0.0, 1.2)
		if _ala_izquierda != null:
			_ala_izquierda.rotation = Vector3(0.18, 0.68, 0.42 + seno * 0.05)
		if _ala_derecha != null:
			_ala_derecha.rotation = Vector3(0.18, -0.68, -0.42 - seno * 0.05)
		if _rig_cuerpo_dragon != null:
			_rig_cuerpo_dragon.position.y = 0.86 + absf(coseno) * (0.04 * peso_paso + 0.015)
			_rig_cuerpo_dragon.rotation = Vector3(0.04 * seno, 0.0, seno * 0.05 * peso_paso)

		var paso_amp: float = 0.42 * peso_paso + 0.06
		if _rig_patas_delanteras.size() >= 2:
			_rig_patas_delanteras[0].rotation = Vector3(seno * paso_amp, 0.0, 0.0)
			_rig_patas_delanteras[1].rotation = Vector3(-seno * paso_amp, 0.0, 0.0)
		if _rig_patas_traseras.size() >= 2:
			_rig_patas_traseras[0].rotation = Vector3(-seno * paso_amp, 0.0, 0.0)
			_rig_patas_traseras[1].rotation = Vector3(seno * paso_amp, 0.0, 0.0)

		if estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
			if _rig_cuello_dragon != null:
				_rig_cuello_dragon.rotation = Vector3(0.45, 0.0, 0.0)
			if _rig_cabeza_dragon != null:
				_rig_cabeza_dragon.rotation = Vector3(0.20, 0.0, 0.0)
			if _rig_mandibula_dragon != null:
				_rig_mandibula_dragon.rotation.x = -0.62
		elif estado_ia == EstadoIA.ATACANDO or _tiempo_ataque_tierra > 0.0:
			if _rig_cuello_dragon != null:
				_rig_cuello_dragon.rotation = Vector3(-0.36, 0.0, 0.0)
			if _rig_cabeza_dragon != null:
				_rig_cabeza_dragon.rotation = Vector3(-0.12, 0.0, 0.0)
			if _rig_mandibula_dragon != null:
				_rig_mandibula_dragon.rotation.x = -0.45
		else:
			if _rig_cuello_dragon != null:
				_rig_cuello_dragon.rotation = Vector3(0.16 + coseno * 0.06, seno * 0.08, 0.0)
			if _rig_cabeza_dragon != null:
				_rig_cabeza_dragon.rotation = Vector3(-0.10, -seno * 0.06, 0.0)
			if _rig_mandibula_dragon != null:
				_rig_mandibula_dragon.rotation.x = -0.08 - absf(seno) * 0.08

	# Cola articulada ondulante con desfase por segmento
	for i_cola: int in range(_rig_cola_pivots.size()):
		var seg_cola: Node3D = _rig_cola_pivots[i_cola]
		if seg_cola != null and is_instance_valid(seg_cola):
			var desfase: float = float(i_cola) * 0.65
			seg_cola.rotation = Vector3(
				cos(_tiempo_aleteo - desfase) * (0.10 if fase_actual == FaseDragon.VUELO else 0.05),
				sin(_tiempo_aleteo - desfase) * (0.20 if fase_actual == FaseDragon.VUELO else 0.14),
				0.0
			)


func _crear_mat_dragon(color: Color, roughness_val: float = 0.70, metallic_val: float = 0.0, unshaded: bool = false, cull_disabled: bool = false) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if cull_disabled:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat


func _construir_silueta_dragon() -> void:
	if _modelo_dragon_construido or raiz_visual == null:
		return
	_modelo_dragon_construido = true

	fijar_escala_base_visual(Vector3(1.85, 1.85, 1.85))
	if malla_cuerpo != null:
		malla_cuerpo.visible = false
	if vfx_destello_parry != null:
		vfx_destello_parry.scale = Vector3(1.6, 1.6, 1.6)

	var mat_escamas: StandardMaterial3D = _crear_mat_dragon(Color(0.68, 0.11, 0.10, 1.0), 0.65, 0.12)
	var mat_escamas_osc: StandardMaterial3D = _crear_mat_dragon(Color(0.42, 0.06, 0.07, 1.0), 0.72, 0.10)
	var mat_vientre: StandardMaterial3D = _crear_mat_dragon(Color(0.88, 0.74, 0.44, 1.0), 0.78)
	var mat_membrana: StandardMaterial3D = _crear_mat_dragon(Color(0.86, 0.28, 0.09, 1.0), 0.76, 0.0, false, true)
	var mat_hueso: StandardMaterial3D = _crear_mat_dragon(Color(0.90, 0.85, 0.72, 1.0), 0.68)
	var mat_fuego_ojo: StandardMaterial3D = _crear_mat_dragon(Color(1.0, 0.74, 0.14, 1.0), 0.15, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_escamas

	_rig_dragon_root = Node3D.new()
	_rig_dragon_root.name = "DragonRigRoot"
	_rig_dragon_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_dragon_root)

	# 1. Torso acorazado con vientre escamado y 5 crestas dorsales triangulares
	_rig_cuerpo_dragon = LowPolyModelFactory._piv(_rig_dragon_root, "DragonBodyPivot", Vector3(0.0, 0.86, 0.0))
	LowPolyModelFactory._box(_rig_cuerpo_dragon, "DragonChestMesh", Vector3(0.86, 0.66, 0.96), Vector3(0.0, 0.14, -0.24), mat_escamas)
	LowPolyModelFactory._box(_rig_cuerpo_dragon, "DragonAbdomenMesh", Vector3(0.68, 0.54, 0.84), Vector3(0.0, 0.08, 0.48), mat_escamas_osc)
	for idx_v: int in range(4):
		var vz: float = -0.52 + float(idx_v) * 0.36
		LowPolyModelFactory._box(_rig_cuerpo_dragon, "BellyPlate_%d" % idx_v, Vector3(0.62 - float(idx_v) * 0.05, 0.11, 0.28), Vector3(0.0, -0.18, vz), mat_vientre)
	for idx_esp: int in range(5):
		var ez: float = -0.54 + float(idx_esp) * 0.34
		LowPolyModelFactory._prism(_rig_cuerpo_dragon, "DorsalSpine_%d" % idx_esp, Vector3(0.11, 0.24 - float(idx_esp) * 0.015, 0.18), Vector3(0.0, 0.52 - float(idx_esp) * 0.02, ez), mat_hueso)

	# 2. Cuello segmentado (2 tramos) -> Cabeza esculpida con cuernos, ojos incandescentes y mandíbula móvil
	_rig_cuello_dragon = LowPolyModelFactory._piv(_rig_cuerpo_dragon, "DragonNeckPivot", Vector3(0.0, 0.28, -0.68))
	LowPolyModelFactory._box(_rig_cuello_dragon, "DragonNeckSeg1", Vector3(0.42, 0.40, 0.54), Vector3(0.0, 0.14, -0.22), mat_escamas, Vector3(18.0, 0.0, 0.0))
	LowPolyModelFactory._box(_rig_cuello_dragon, "DragonNeckBelly1", Vector3(0.32, 0.09, 0.48), Vector3(0.0, -0.03, -0.20), mat_vientre, Vector3(18.0, 0.0, 0.0))
	LowPolyModelFactory._box(_rig_cuello_dragon, "DragonNeckSeg2", Vector3(0.36, 0.34, 0.52), Vector3(0.0, 0.34, -0.62), mat_escamas_osc, Vector3(24.0, 0.0, 0.0))
	LowPolyModelFactory._prism(_rig_cuello_dragon, "NeckCrest1", Vector3(0.08, 0.18, 0.14), Vector3(0.0, 0.42, -0.26), mat_hueso)
	LowPolyModelFactory._prism(_rig_cuello_dragon, "NeckCrest2", Vector3(0.07, 0.16, 0.14), Vector3(0.0, 0.58, -0.62), mat_hueso)

	_rig_cabeza_dragon = LowPolyModelFactory._piv(_rig_cuello_dragon, "DragonHeadPivot", Vector3(0.0, 0.46, -0.84))
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonSkullMesh", Vector3(0.48, 0.34, 0.46), Vector3(0.0, 0.08, -0.14), mat_escamas)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonSnoutMesh", Vector3(0.34, 0.22, 0.56), Vector3(0.0, 0.02, -0.56), mat_escamas)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonNostrilL", Vector3(0.07, 0.06, 0.08), Vector3(-0.11, 0.12, -0.76), mat_escamas_osc)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonNostrilR", Vector3(0.07, 0.06, 0.08), Vector3(0.11, 0.12, -0.76), mat_escamas_osc)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonEyeL", Vector3(0.06, 0.07, 0.11), Vector3(-0.23, 0.13, -0.26), mat_fuego_ojo)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonEyeR", Vector3(0.06, 0.07, 0.11), Vector3(0.23, 0.13, -0.26), mat_fuego_ojo)
	LowPolyModelFactory._box(_rig_cabeza_dragon, "DragonMawGlow", Vector3(0.24, 0.10, 0.32), Vector3(0.0, -0.05, -0.44), mat_fuego_ojo)
	# 2 cuernos largos curvados hacia atrás
	for s_h: float in [-1.0, 1.0]:
		var tag_h: String = "L" if s_h < 0.0 else "R"
		LowPolyModelFactory._cyl(_rig_cabeza_dragon, "DragonHornBase_" + tag_h, 0.042, 0.072, 0.44, Vector3(s_h * 0.18, 0.26, 0.14), mat_hueso, Vector3(52.0, s_h * -16.0, s_h * -14.0), 6)
		LowPolyModelFactory._cyl(_rig_cabeza_dragon, "DragonHornTip_" + tag_h, 0.012, 0.042, 0.36, Vector3(s_h * 0.26, 0.40, 0.44), mat_hueso, Vector3(68.0, s_h * -18.0, s_h * -12.0), 6)
	# Mandíbula inferior móvil con colmillos blancos
	_rig_mandibula_dragon = LowPolyModelFactory._piv(_rig_cabeza_dragon, "DragonJawPivot", Vector3(0.0, -0.08, -0.18))
	LowPolyModelFactory._box(_rig_mandibula_dragon, "DragonLowerJawMesh", Vector3(0.30, 0.11, 0.56), Vector3(0.0, -0.04, -0.30), mat_escamas_osc)
	LowPolyModelFactory._cyl(_rig_mandibula_dragon, "DragonFangL", 0.008, 0.025, 0.11, Vector3(-0.10, 0.04, -0.50), mat_hueso, Vector3.ZERO, 5)
	LowPolyModelFactory._cyl(_rig_mandibula_dragon, "DragonFangR", 0.008, 0.025, 0.11, Vector3(0.10, 0.04, -0.50), mat_hueso, Vector3.ZERO, 5)

	# 3. Alas membranosas con brazo alar, antebrazo, 3 falanges óseas y 2 paneles de membrana
	_ala_izquierda = LowPolyModelFactory._piv(_rig_cuerpo_dragon, "LeftWingPivot", Vector3(-0.42, 0.40, -0.22))
	_ala_derecha = LowPolyModelFactory._piv(_rig_cuerpo_dragon, "RightWingPivot", Vector3(0.42, 0.40, -0.22))
	for es_izq_ala: bool in [true, false]:
		var piv_ala: Node3D = _ala_izquierda if es_izq_ala else _ala_derecha
		var sg: float = -1.0 if es_izq_ala else 1.0
		var nom_malla_ala: String = "LeftWingMesh" if es_izq_ala else "RightWingMesh"
		LowPolyModelFactory._cyl(piv_ala, "WingArm", 0.055, 0.070, 0.88, Vector3(sg * 0.42, 0.12, -0.06), mat_escamas_osc, Vector3(0.0, 0.0, sg * -76.0), 6)
		LowPolyModelFactory._cyl(piv_ala, "WingForearm", 0.042, 0.055, 1.05, Vector3(sg * 1.26, 0.16, -0.14), mat_escamas, Vector3(0.0, 0.0, sg * -96.0), 6)
		LowPolyModelFactory._cyl(piv_ala, "WingThumbClaw", 0.010, 0.032, 0.18, Vector3(sg * 0.84, 0.26, -0.16), mat_hueso, Vector3(-40.0, 0.0, sg * -12.0), 5)
		for idx_f: int in range(3):
			var rot_y_f: float = sg * (18.0 + float(idx_f) * 24.0)
			LowPolyModelFactory._cyl(piv_ala, "WingPhalanx_%d" % idx_f, 0.014, 0.028, 1.15 - float(idx_f) * 0.14, Vector3(sg * (1.20 + float(idx_f) * 0.12), 0.10, 0.34 + float(idx_f) * 0.10), mat_hueso, Vector3(84.0, rot_y_f, 0.0), 5)
		LowPolyModelFactory._box(piv_ala, nom_malla_ala, Vector3(0.95, 0.04, 0.92), Vector3(sg * 0.56, 0.08, 0.34), mat_membrana, Vector3(0.0, sg * -6.0, 0.0))
		LowPolyModelFactory._box(piv_ala, nom_malla_ala + "_Outer", Vector3(1.02, 0.035, 1.04), Vector3(sg * 1.42, 0.08, 0.36), mat_membrana, Vector3(0.0, sg * 10.0, 0.0))

	# 4. 4 patas cuadrúpedas articuladas con zarpas de 3 garras (suela exacta en y = 0.0)
	_rig_patas_delanteras.clear()
	_rig_patas_traseras.clear()
	var defs_patas: Array[Dictionary] = [
		{"nombre": "LegFrontLeftPivot", "pos": Vector3(-0.44, -0.06, -0.44), "del": true},
		{"nombre": "LegFrontRightPivot", "pos": Vector3(0.44, -0.06, -0.44), "del": true},
		{"nombre": "LegBackLeftPivot", "pos": Vector3(-0.40, -0.06, 0.52), "del": false},
		{"nombre": "LegBackRightPivot", "pos": Vector3(0.40, -0.06, 0.52), "del": false},
	]
	for d_pata: Dictionary in defs_patas:
		var piv_p: Node3D = LowPolyModelFactory._piv(_rig_cuerpo_dragon, str(d_pata["nombre"]), d_pata["pos"] as Vector3)
		LowPolyModelFactory._box(piv_p, "LegThigh", Vector3(0.24, 0.42, 0.28), Vector3(0.0, -0.20, 0.0), mat_escamas, Vector3(-12.0, 0.0, 0.0))
		LowPolyModelFactory._box(piv_p, "LegShin", Vector3(0.19, 0.40, 0.22), Vector3(0.0, -0.54, 0.04), mat_escamas_osc, Vector3(10.0, 0.0, 0.0))
		LowPolyModelFactory._box(piv_p, "LegPaw", Vector3(0.24, 0.12, 0.30), Vector3(0.0, -0.74, -0.06), mat_escamas)
		for g_idx: int in range(3):
			var gx: float = -0.08 + float(g_idx) * 0.08
			LowPolyModelFactory._cyl(piv_p, "PawClaw_%d" % g_idx, 0.008, 0.026, 0.16, Vector3(gx, -0.76, -0.24), mat_hueso, Vector3(-82.0, 0.0, 0.0), 5)
		if bool(d_pata["del"]):
			_rig_patas_delanteras.append(piv_p)
		else:
			_rig_patas_traseras.append(piv_p)

	# 5. Cola articulada multi-segmento (4 tramos decrecientes + punta ósea de flecha)
	_rig_cola_pivots.clear()
	var piv_cola_1: Node3D = LowPolyModelFactory._piv(_rig_cuerpo_dragon, "DragonTailPivot", Vector3(0.0, 0.06, 0.88))
	LowPolyModelFactory._cyl(piv_cola_1, "DragonTailMesh", 0.19, 0.26, 0.62, Vector3(0.0, -0.06, 0.30), mat_escamas, Vector3(82.0, 0.0, 0.0), 7)
	_rig_cola_pivots.append(piv_cola_1)

	var piv_cola_2: Node3D = LowPolyModelFactory._piv(piv_cola_1, "DragonTailSeg2Pivot", Vector3(0.0, -0.10, 0.58))
	LowPolyModelFactory._cyl(piv_cola_2, "DragonTailSeg2", 0.13, 0.19, 0.56, Vector3(0.0, -0.04, 0.27), mat_escamas_osc, Vector3(85.0, 0.0, 0.0), 7)
	_rig_cola_pivots.append(piv_cola_2)

	var piv_cola_3: Node3D = LowPolyModelFactory._piv(piv_cola_2, "DragonTailSeg3Pivot", Vector3(0.0, -0.06, 0.54))
	LowPolyModelFactory._cyl(piv_cola_3, "DragonTailSeg3", 0.08, 0.13, 0.52, Vector3(0.0, -0.02, 0.25), mat_escamas, Vector3(88.0, 0.0, 0.0), 6)
	_rig_cola_pivots.append(piv_cola_3)

	var piv_cola_4: Node3D = LowPolyModelFactory._piv(piv_cola_3, "DragonTailSeg4Pivot", Vector3(0.0, -0.02, 0.50))
	LowPolyModelFactory._cyl(piv_cola_4, "DragonTailSeg4", 0.04, 0.08, 0.44, Vector3(0.0, 0.0, 0.22), mat_escamas_osc, Vector3(90.0, 0.0, 0.0), 6)
	LowPolyModelFactory._prism(piv_cola_4, "DragonTailArrowTip", Vector3(0.28, 0.38, 0.08), Vector3(0.0, 0.0, 0.58), mat_hueso, Vector3(90.0, 0.0, 0.0))
	_rig_cola_pivots.append(piv_cola_4)

	registrar_mallas_feedback_dano(_rig_dragon_root)
