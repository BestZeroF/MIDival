class_name EnemyBase
extends CharacterBody3D
## Clase base de enemigos 3D con IA por estados, destello de parry (0.35 s), modificadores de daño/defensa y contrato duck-typing.

enum EstadoIA {
	PATRULLA,
	PERSECUCION,
	PREPARANDO_ATAQUE_PARRY,
	ATACANDO,
	ATURDIDO,
	AGARRADO,
	MUERTO,
}

const DURACION_DESTELLO_PARRY: float = 0.35
const DURACION_ESTADO_ATACANDO: float = 0.20
const DURACION_STUN_PARRY_PROPIO: float = 2.0
const DURACION_STUN_PARRY_COLATERAL: float = 1.5
const RADIO_STUN_PARRY_COLATERAL: float = 2.5
const RADIO_ALCANCE_PARRY_JUGADOR: float = 3.8
const DURACION_FLASH_DANO: float = 0.12

const RADIO_DETECCION_JUGADOR: float = 38.0
const RADIO_PATRULLA_M: float = 4.5
const DISTANCIA_ATAQUE_BASE: float = 2.0
const MARGEN_CONEXION_GOLPE: float = 0.85
const INTERVALO_ATAQUE_BASE: float = 1.35

const RADIO_SOPORTE_ALIADO_CERCANO: float = 8.0
const RESISTENCIA_SOPORTE_ALIADO: float = 0.20

const GRUPO_CAMPEONES: StringName = &"champion_enemies"
const RADIO_COMANDO_CAMPEON_M: float = 12.0

enum OrdenTacticaCampeon {
	NINGUNA,
	PROTEGER_CAMPEON,
	ATAQUE_EN_GRUPO,
	FLANQUEO_PINZA,
}

const COLORES_ORDEN_CAMPEON: Dictionary = {
	OrdenTacticaCampeon.NINGUNA: Color(1.0, 0.82, 0.22, 1.0),
	OrdenTacticaCampeon.PROTEGER_CAMPEON: Color(0.24, 0.72, 1.0, 1.0),
	OrdenTacticaCampeon.ATAQUE_EN_GRUPO: Color(0.98, 0.22, 0.18, 1.0),
	OrdenTacticaCampeon.FLANQUEO_PINZA: Color(0.84, 0.30, 0.98, 1.0),
}

const RADIO_ORDEN_CAMPEON_M: float = 16.0
const DURACION_MIEDO_MUERTE_CAMPEON: float = 4.0
const REDUCCION_STATS_MIEDO_PCT: float = 0.35

const GRUPO_ARBUSTOS_NO_BLOQUEANTES: StringName = &"non_blocking_bushes"

const DISTANCIA_SENSOR_FRONTAL: float = 2.4
const DISTANCIA_SENSOR_LATERAL: float = 2.0
const ANGULO_SENSOR_LATERAL_RAD: float = deg_to_rad(38.0)
const RADIO_SEPARACION_ALIADOS: float = 1.35
const PESO_SEPARACION_ALIADOS: float = 1.6
const UMBRAL_TIEMPO_ATASCO: float = 0.45
const DISTANCIA_MINIMA_AVANCE_ATASCO: float = 0.18
const DURACION_MANIOBRA_DESATASCO: float = 0.60

@export var enemy_id: String = "gnomos"
@export var stats: EnemyStats

@onready var colision_cuerpo: CollisionShape3D = $CollisionShape3D
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_cuerpo: MeshInstance3D = $VisualRoot/BodyMesh
@onready var vfx_destello_parry: MeshInstance3D = $VisualRoot/ParryFlashVFX
@onready var vfx_estrellas_stun: Node3D = $VisualRoot/StunStarsVFX
@onready var area_ataque: Area3D = $AttackArea

var _tiempo_flash_dano: float = 0.0
var _tiempo_reaccion_golpe: float = 0.0
var _dir_retroceso_golpe: Vector3 = Vector3.ZERO
var _escala_base_visual: Vector3 = Vector3.ONE
var escala_base_anatomica: Vector3 = Vector3.ONE
var _material_flash_dano: StandardMaterial3D = null
var _mallas_feedback_dano: Array[MeshInstance3D] = []
var _parry_star_core: Node3D = null
var _parry_timing_ring: MeshInstance3D = null

var estado_ia: EstadoIA = EstadoIA.PATRULLA
var salud_maxima: float = 30.0
var salud_actual: float = 30.0
var dano_actual: float = 18.0
var velocidad_base: float = 4.0

var en_ventana_parry: bool = false
var esta_muerto: bool = false

var reduccion_defensa_pct: float = 0.0
var tiempo_debuff_defensa: float = 0.0

var reduccion_dano_pct: float = 0.0
var tiempo_debuff_dano: float = 0.0

var bonus_buff_aliado_pct: float = 0.0
var tiempo_buff_aliado: float = 0.0

var vulnerabilidad_proximo_golpe: float = 0.0
var tiempo_stun_restante: float = 0.0
var tiempo_sin_rastro: float = 0.0

var cooldown_ataque_restante: float = 0.0
var _tiempo_estado_ataque: float = 0.0

var _origen_patrulla: Vector3 = Vector3.ZERO
var _objetivo_patrulla: Vector3 = Vector3.ZERO
var _espera_patrulla: float = 0.0
var _gravedad: float = 9.8
var _inicializado: bool = false
var _jefe_anunciado: bool = false

var _nodo_sensores_nav: Node3D = null
var _rayo_nav_centro: RayCast3D = null
var _rayo_nav_izq: RayCast3D = null
var _rayo_nav_der: RayCast3D = null
var _rayo_suelo_peligro: RayCast3D = null

# --- Sistema de Jefes Ascendidos (Fase 11) ---
var nivel_ascension_jefe: int = 1
var efecto_dano_jefe_actual: String = ""
var multiplicador_agresividad_jefe: float = 1.0

# --- Sistema de Enemigos Campeones (Fase 10 y 11) ---
var es_campeon: bool = false
var nivel_tactico_campeon: int = 1
var prob_parry_campeon: float = 0.25
var bonus_aura_campeon: float = 0.20
var postura_defensiva_campeon: bool = false
var postura_parry_campeon: bool = false
var _nodo_corona_campeon: Node3D = null
var _nodo_estandarte_campeon: Node3D = null
var _pivote_tela_estandarte: Node3D = null
var _material_tela_estandarte: StandardMaterial3D = null
var _material_emblema_estandarte: StandardMaterial3D = null
var _particulas_estandarte_campeon: CPUParticles3D = null
var _material_particulas_estandarte: StandardMaterial3D = null
var orden_actual_campeon: OrdenTacticaCampeon = OrdenTacticaCampeon.NINGUNA
var _temporizador_comando_escuadron: float = 0.0
var _cooldown_habilidad_campeon: float = 0.0
var _tiempo_postura_campeon: float = 0.0
var _lider_campeon_asignado: Node3D = null
var _offset_escolta_campeon: Vector3 = Vector3.ZERO
var orden_recibida_de_campeon: OrdenTacticaCampeon = OrdenTacticaCampeon.NINGUNA
var tiempo_orden_campeon_restante: float = 0.0
var indice_escuadron_campeon: int = 0
var total_escuadron_campeon: int = 1
var tiempo_miedo_restante: float = 0.0
var origen_miedo_mundo: Vector3 = Vector3.ZERO
var _vfx_estado_tactico_3d: Label3D = null

var _direccion_evasion_suavizada: Vector3 = Vector3.FORWARD
var _ultima_posicion_control_atasco: Vector3 = Vector3.ZERO
var _temporizador_chequeo_atasco: float = 0.0
var _tiempo_maniobra_desatasco: float = 0.0
var _direccion_desatasco: Vector3 = Vector3.ZERO
var _signo_giro_preferido: float = 1.0
var _temporizador_excepciones_colision: float = 0.0

var modo_inspeccion_ui: bool = false
var _pose_inspeccion_previa: String = ""
var _tiempo_inspeccion_previo: float = 0.0


func _ready() -> void:
	scale = Vector3.ONE
	if colision_cuerpo != null:
		colision_cuerpo.scale = Vector3.ONE
	if area_ataque != null:
		area_ataque.scale = Vector3.ONE

	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 0.45
	floor_stop_on_slope = true
	floor_constant_speed = true
	floor_block_on_wall = false
	safe_margin = 0.08

	_gravedad = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	if modo_inspeccion_ui:
		if is_in_group(SignalBus.GRUPO_ENEMIES):
			remove_from_group(SignalBus.GRUPO_ENEMIES)
		collision_layer = 0
		collision_mask = 0
		if colision_cuerpo != null:
			colision_cuerpo.disabled = true
		if area_ataque != null:
			area_ataque.monitoring = false
			area_ataque.monitorable = false
		set_physics_process(false)
	else:
		if not is_in_group(SignalBus.GRUPO_ENEMIES):
			add_to_group(SignalBus.GRUPO_ENEMIES)

	_origen_patrulla = global_position
	_objetivo_patrulla = global_position
	_ultima_posicion_control_atasco = global_position

	_construir_vfx_destello_parry_mejorado()
	if not modo_inspeccion_ui:
		_construir_sensores_navegacion()
		_registrar_excepciones_colision_entorno()

	if vfx_destello_parry != null:
		vfx_destello_parry.visible = false
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false

	if not _inicializado:
		var stats_iniciales: EnemyStats = stats if stats != null else CombatDatabase.crear_enemigo_stats(enemy_id)
		var mult_dif: float = 1.0 if modo_inspeccion_ui else CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual)
		inicializar_con_stats(stats_iniciales, mult_dif)
	else:
		_aplicar_apariencia_segun_stats()
		if not modo_inspeccion_ui and stats != null and stats.categoria == 4 and not _jefe_anunciado:
			_jefe_anunciado = true
			SignalBus.jefe_aparecido.emit(stats.nombre, salud_maxima)
			SignalBus.jefe_salud_cambiada.emit(salud_actual, salud_maxima)


func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:
	global_position = posicion_mundo
	_origen_patrulla = posicion_mundo
	_objetivo_patrulla = posicion_mundo


func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:
	_inicializado = true
	if nuevas_stats != null:
		stats = nuevas_stats.duplicate(true)
	elif stats == null:
		stats = CombatDatabase.crear_enemigo_stats(enemy_id)

	if not stats.id.is_empty():
		enemy_id = stats.id

	var mult: float = maxf(0.1, multiplicador_dificultad)
	salud_maxima = maxf(1.0, stats.vida_base * mult)
	salud_actual = salud_maxima
	dano_actual = maxf(1.0, stats.dano_base * mult)
	velocidad_base = maxf(0.5, stats.velocidad_movimiento)

	if is_inside_tree():
		_aplicar_apariencia_segun_stats()
		if not modo_inspeccion_ui and stats.categoria == 4 and not _jefe_anunciado:
			_jefe_anunciado = true
			SignalBus.jefe_aparecido.emit(stats.nombre, salud_maxima)
			SignalBus.jefe_salud_cambiada.emit(salud_actual, salud_maxima)


func _physics_process(delta: float) -> void:
	if modo_inspeccion_ui:
		return
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	_actualizar_temporizadores_estados(delta)

	if tiempo_miedo_restante > 0.0:
		_cancelar_ventana_parry()
		if estado_ia != EstadoIA.ATURDIDO and estado_ia != EstadoIA.AGARRADO:
			var jugador_ref: Node3D = _obtener_nodo_jugador()
			var foco_terror: Vector3 = jugador_ref.global_position if jugador_ref != null else origen_miedo_mundo
			var dir_huida: Vector3 = global_position - foco_terror
			dir_huida.y = 0.0
			dir_huida = dir_huida.normalized() if dir_huida.length_squared() > 0.001 else Vector3.BACK
			aplicar_movimiento_con_evasion(dir_huida, velocidad_base * 0.92, delta)
			if raiz_visual != null:
				raiz_visual.position.x = sin(float(Time.get_ticks_msec()) * 0.08) * 0.05
			if _usar_ia_terrestre_estandar() and not is_on_floor():
				velocity.y -= _gravedad * delta
			move_and_slide()
			return

	if es_campeon:
		_procesar_ia_campeon(delta)
		if _pivote_tela_estandarte != null and is_instance_valid(_pivote_tela_estandarte):
			var t_bandera: float = float(Time.get_ticks_msec()) * 0.008
			_pivote_tela_estandarte.rotation.x = deg_to_rad(10.0) + sin(t_bandera) * 0.14
			_pivote_tela_estandarte.rotation.z = cos(t_bandera * 0.75) * 0.08

	if estado_ia == EstadoIA.AGARRADO:
		velocity = Vector3.ZERO
		return

	if _usar_ia_terrestre_estandar():
		if not is_on_floor():
			velocity.y -= _gravedad * delta
		elif velocity.y < 0.0:
			velocity.y = 0.0

	_procesar_comportamiento_especial(delta)
	if esta_muerto or estado_ia == EstadoIA.MUERTO or estado_ia == EstadoIA.AGARRADO:
		return

	if not _usar_ia_terrestre_estandar():
		move_and_slide()
		return

	match estado_ia:
		EstadoIA.ATURDIDO:
			_procesar_estado_aturdido(delta)
		EstadoIA.PATRULLA:
			_procesar_estado_patrulla(delta)
		EstadoIA.PERSECUCION:
			_procesar_estado_persecucion(delta)
		EstadoIA.PREPARANDO_ATAQUE_PARRY:
			_procesar_estado_preparando_parry(delta)
		EstadoIA.ATACANDO:
			_procesar_estado_atacando(delta)

	if _usar_ia_terrestre_estandar() and is_on_floor():
		apply_floor_snap()

	move_and_slide()


# ============================================================================
# CONTRATO DUCK-TYPING OBLIGATORIO (COMPATIBLE CON FASE 3 Y FASE 5)
# ============================================================================

func obtener_enemy_stats() -> EnemyStats:
	return stats


func obtener_salud_actual() -> float:
	return salud_actual


func obtener_salud_maxima() -> float:
	return salud_maxima


func esta_muerto_enemigo() -> bool:
	return esta_muerto


func esta_en_ventana_parry() -> bool:
	return en_ventana_parry


func obtener_dano_efectivo() -> float:
	var multiplicador: float = maxf(0.10, 1.0 - reduccion_dano_pct + bonus_buff_aliado_pct)
	return dano_actual * multiplicador


func obtener_velocidad_efectiva() -> float:
	return velocidad_base * (1.0 + bonus_buff_aliado_pct)


func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO or cantidad <= 0.0:
		return

	# Parry táctico del Campeón contra ataques melee del jugador
	if es_campeon and (postura_parry_campeon or randf() < prob_parry_campeon) and tipo_ataque in ["normal", "melee"]:
		AudioManager.reproducir_sfx_3d("player_parry_success", global_position)
		if atacante != null:
			if atacante.has_method("drenar_energia"):
				atacante.call("drenar_energia", 15.0)
			elif atacante.get("energia_actual") != null:
				var en_act: float = float(atacante.get("energia_actual"))
				atacante.set("energia_actual", maxf(0.0, en_act - 15.0))
			if atacante is CharacterBody3D:
				var dir_empuje: Vector3 = (atacante.global_position - global_position).normalized()
				dir_empuje.y = 0.2
				(atacante as CharacterBody3D).velocity += dir_empuje * 8.5
		_mostrar_feedback_visual_dano(0.0, "parry", true)
		postura_parry_campeon = false
		_tiempo_postura_campeon = 0.0
		if cooldown_ataque_restante <= 0.0:
			_iniciar_preparacion_ataque_parry()
		return

	var cantidad_efectiva: float = cantidad
	if es_campeon and postura_defensiva_campeon:
		cantidad_efectiva *= 0.45

	var resistencia_soporte: float = _obtener_resistencia_soporte_aliado()
	var defensa_neta: float = clampf(resistencia_soporte - reduccion_defensa_pct, -0.90, 0.75)
	var mult_defensa: float = 1.0 - defensa_neta

	var mult_vulnerabilidad: float = 1.0 + vulnerabilidad_proximo_golpe
	vulnerabilidad_proximo_golpe = 0.0

	var dano_final: float = maxf(0.1, cantidad_efectiva * mult_defensa * mult_vulnerabilidad)
	salud_actual = maxf(0.0, salud_actual - dano_final)

	var es_critico_parry: bool = (tipo_ataque == "parry_critico" or tipo_ataque == "parry")
	_mostrar_feedback_visual_dano(dano_final, tipo_ataque, es_critico_parry)

	# Reacción corporal al impacto: leve empuje horizontal (no jefes) y tambaleo visual sin alterar escala
	_tiempo_reaccion_golpe = 0.16
	var dir_retroceso: Vector3 = global_transform.basis.z
	if atacante is Node3D and is_instance_valid(atacante):
		var delta_atk: Vector3 = global_position - (atacante as Node3D).global_position
		delta_atk.y = 0.0
		if delta_atk.length_squared() > 0.0001:
			dir_retroceso = delta_atk.normalized()
	dir_retroceso.y = 0.0
	_dir_retroceso_golpe = dir_retroceso.normalized() if dir_retroceso.length_squared() > 0.0001 else Vector3.BACK
	if stats == null or stats.categoria < 4:
		velocity += _dir_retroceso_golpe * (3.2 if es_critico_parry else 2.2)

	GameManager.registrar_dano_infligido()
	SignalBus.dano_infligido.emit(dano_final, es_critico_parry, global_position)
	AudioManager.reproducir_sfx_3d("enemy_hit", global_position)

	if stats != null and stats.categoria == 4:
		SignalBus.jefe_salud_cambiada.emit(salud_actual, salud_maxima)

	if salud_actual <= 0.0:
		_morir(atacante)


func fijar_escala_base_visual(nueva_escala: Vector3) -> void:
	escala_base_anatomica = nueva_escala
	_escala_base_visual = nueva_escala
	# CRÍTICO PARA JOLT PHYSICS: El CharacterBody3D raíz, su CollisionShape3D y su AttackArea
	# SIEMPRE deben mantener scale = Vector3.ONE. Solo VisualRoot recibe escala no uniforme.
	scale = Vector3.ONE
	if colision_cuerpo != null:
		colision_cuerpo.scale = Vector3.ONE
		_ajustar_dimensiones_shape_fisico(nueva_escala)
	if area_ataque != null:
		area_ataque.scale = Vector3.ONE
	if raiz_visual != null:
		raiz_visual.scale = nueva_escala


func _ajustar_dimensiones_shape_fisico(escala_ref: Vector3) -> void:
	if colision_cuerpo == null or colision_cuerpo.shape == null:
		return
	var factor_radial: float = clampf((absf(escala_ref.x) + absf(escala_ref.z)) * 0.5, 0.4, 3.0)
	var factor_altura: float = clampf(absf(escala_ref.y), 0.4, 3.0)
	if colision_cuerpo.shape is CapsuleShape3D:
		var cap_nueva: CapsuleShape3D = CapsuleShape3D.new()
		cap_nueva.radius = 0.40 * factor_radial
		cap_nueva.height = maxf(cap_nueva.radius * 2.0 + 0.1, 1.60 * factor_altura)
		colision_cuerpo.shape = cap_nueva
		colision_cuerpo.position = Vector3(0.0, cap_nueva.height * 0.5, 0.0)
	elif colision_cuerpo.shape is BoxShape3D:
		var caja_nueva: BoxShape3D = BoxShape3D.new()
		caja_nueva.size = Vector3(0.80 * absf(escala_ref.x), 1.60 * factor_altura, 0.80 * absf(escala_ref.z))
		colision_cuerpo.shape = caja_nueva
		colision_cuerpo.position = Vector3(0.0, caja_nueva.size.y * 0.5, 0.0)


func registrar_mallas_feedback_dano(raiz_rig: Node3D) -> void:
	_mallas_feedback_dano.clear()
	if raiz_rig == null or not is_instance_valid(raiz_rig):
		return
	_recolectar_mallas_feedback_recursivo(raiz_rig)


func _recolectar_mallas_feedback_recursivo(nodo: Node) -> void:
	if nodo == null or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
		return
	var nombre_nodo: String = String(nodo.name)
	if nombre_nodo in ["ParryFlashVFX", "StunStarsVFX", "ChampionCrown3D"]:
		return
	if nodo is MeshInstance3D:
		var malla: MeshInstance3D = nodo as MeshInstance3D
		if malla.visible:
			_mallas_feedback_dano.append(malla)
	for hijo: Node in nodo.get_children():
		_recolectar_mallas_feedback_recursivo(hijo)


func _mostrar_feedback_visual_dano(dano_final: float, tipo_ataque: String, es_critico: bool) -> void:
	_tiempo_flash_dano = DURACION_FLASH_DANO

	if raiz_visual != null:
		raiz_visual.scale = _escala_base_visual

	if _material_flash_dano == null:
		_material_flash_dano = StandardMaterial3D.new()
		_material_flash_dano.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_flash_dano.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var color_feedback: Color = Color(1.0, 0.92, 0.88, 1.0)
	match tipo_ataque:
		"parry_critico", "parry":
			color_feedback = Color(1.0, 0.88, 0.20, 1.0)
		"fuego":
			color_feedback = Color(1.0, 0.45, 0.10, 1.0)
		"veneno":
			color_feedback = Color(0.25, 0.95, 0.30, 1.0)
		"electricidad", "rayo":
			color_feedback = Color(0.35, 0.92, 1.0, 1.0)
		"sangrado":
			color_feedback = Color(0.88, 0.06, 0.12, 1.0)
		_:
			color_feedback = Color(1.0, 0.92, 0.88, 1.0)

	_material_flash_dano.albedo_color = color_feedback
	if malla_cuerpo != null:
		malla_cuerpo.material_overlay = _material_flash_dano
	for malla_rig: MeshInstance3D in _mallas_feedback_dano:
		if malla_rig != null and is_instance_valid(malla_rig):
			malla_rig.material_overlay = _material_flash_dano

	_instanciar_texto_dano_flotante(dano_final, color_feedback, es_critico)


func _instanciar_texto_dano_flotante(dano: float, color_tipo: Color, es_critico: bool) -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var escena_padre: Node = arbol.current_scene
	if escena_padre == null:
		escena_padre = get_parent()
	if escena_padre == null:
		return

	var etiqueta: Label3D = Label3D.new()
	etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta.no_depth_test = true
	etiqueta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	etiqueta.font_size = 42 if es_critico else 28
	etiqueta.outline_size = 8
	etiqueta.outline_modulate = Color(0.05, 0.05, 0.05, 0.95)
	etiqueta.modulate = color_tipo
	etiqueta.text = ("¡%d!" if es_critico else "%d") % maxi(1, roundi(dano))

	var offset_random: Vector3 = Vector3(randf_range(-0.35, 0.35), 1.65, randf_range(-0.25, 0.25))
	var pos_inicio: Vector3 = global_position + offset_random
	escena_padre.add_child(etiqueta)
	etiqueta.global_position = pos_inicio

	var tween: Tween = etiqueta.create_tween()
	var pos_final: Vector3 = etiqueta.global_position + Vector3(0.0, 0.85, 0.0)
	tween.set_parallel(true)
	tween.tween_property(etiqueta, "global_position", pos_final, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void:
		if is_instance_valid(etiqueta):
			etiqueta.queue_free()
	)


func aplicar_stun(duracion: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO or duracion <= 0.0:
		return

	_cancelar_ventana_parry()
	tiempo_stun_restante = maxf(tiempo_stun_restante, duracion)
	if estado_ia != EstadoIA.AGARRADO:
		estado_ia = EstadoIA.ATURDIDO
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = true
	AudioManager.reproducir_sfx_3d("enemy_stun", global_position)


func aplicar_debuff_defensa(reduccion_pct: float, duracion: float) -> void:
	if duracion <= 0.0:
		return
	reduccion_defensa_pct = maxf(reduccion_defensa_pct, clampf(reduccion_pct, 0.0, 0.90))
	tiempo_debuff_defensa = maxf(tiempo_debuff_defensa, duracion)


func aplicar_debuff_dano(reduccion_pct: float, duracion: float) -> void:
	if duracion <= 0.0:
		return
	reduccion_dano_pct = maxf(reduccion_dano_pct, clampf(reduccion_pct, 0.0, 0.90))
	tiempo_debuff_dano = maxf(tiempo_debuff_dano, duracion)


func aplicar_debilitar(reduccion_pct: float, duracion: float) -> void:
	aplicar_debuff_dano(reduccion_pct, duracion)
	aplicar_debuff_defensa(reduccion_pct, duracion)


func aplicar_vulnerabilidad_proximo_golpe(bonus_pct: float) -> void:
	vulnerabilidad_proximo_golpe = maxf(vulnerabilidad_proximo_golpe, maxf(0.0, bonus_pct))


func aplicar_buff_aliado(bonus_pct: float, duracion: float) -> void:
	if duracion <= 0.0:
		return
	bonus_buff_aliado_pct = maxf(bonus_buff_aliado_pct, maxf(0.0, bonus_pct))
	tiempo_buff_aliado = maxf(tiempo_buff_aliado, duracion)


func notificar_agarre(agarrado: bool) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	_cancelar_ventana_parry()
	if agarrado:
		estado_ia = EstadoIA.AGARRADO
		velocity = Vector3.ZERO
		if colision_cuerpo != null:
			colision_cuerpo.set_deferred("disabled", true)
	else:
		if colision_cuerpo != null:
			colision_cuerpo.set_deferred("disabled", false)
		estado_ia = EstadoIA.ATURDIDO if tiempo_stun_restante > 0.0 else EstadoIA.PERSECUCION


func perder_rastro_jugador(duracion: float = 5.0) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	_cancelar_ventana_parry()
	tiempo_sin_rastro = maxf(tiempo_sin_rastro, duracion)
	if estado_ia != EstadoIA.ATURDIDO and estado_ia != EstadoIA.AGARRADO:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()


# ============================================================================
# MÁQUINA DE ESTADOS DE IA Y RESOLUCIÓN DE PARRY / ATAQUE
# ============================================================================

func _procesar_estado_aturdido(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.rotate_y(5.0 * delta)

	tiempo_stun_restante -= delta
	if tiempo_stun_restante <= 0.0:
		tiempo_stun_restante = 0.0
		if vfx_estrellas_stun != null:
			vfx_estrellas_stun.visible = false
		var jugador: Node3D = _obtener_jugador_detectable()
		estado_ia = EstadoIA.PERSECUCION if jugador != null else EstadoIA.PATRULLA


func _procesar_estado_patrulla(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador != null:
		estado_ia = EstadoIA.PERSECUCION
		return

	var hacia_punto: Vector3 = _objetivo_patrulla - global_position
	hacia_punto.y = 0.0
	if hacia_punto.length_squared() <= 0.35:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		_espera_patrulla -= delta
		if _espera_patrulla <= 0.0:
			_elegir_nuevo_punto_patrulla()
	else:
		var dir_patrulla: Vector3 = hacia_punto.normalized()
		var vel_patrulla: float = obtener_velocidad_efectiva() * 0.55
		aplicar_movimiento_con_evasion(dir_patrulla, vel_patrulla, delta)


func _procesar_estado_persecucion(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()
		return

	var punto_destino: Vector3 = obtener_posicion_tactica_objetivo(jugador)
	var vector_hacia_destino: Vector3 = punto_destino - global_position
	vector_hacia_destino.y = 0.0
	var distancia_destino_xz: float = vector_hacia_destino.length()

	var vector_hacia_jugador: Vector3 = jugador.global_position - global_position
	vector_hacia_jugador.y = 0.0
	var distancia_xz: float = vector_hacia_jugador.length()

	if distancia_xz > 0.001:
		_orientar_hacia_direccion(vector_hacia_jugador / distancia_xz, delta * 8.0)

	var alcance_ataque: float = _obtener_distancia_ataque()
	if distancia_xz <= alcance_ataque:
		velocity.x = move_toward(velocity.x, 0.0, 16.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 16.0 * delta)
		if cooldown_ataque_restante <= 0.0:
			_iniciar_preparacion_ataque_parry()
	else:
		var dir_avance: Vector3 = (vector_hacia_destino / distancia_destino_xz) if distancia_destino_xz > 0.001 else vector_hacia_jugador.normalized()
		var vel_avance: float = obtener_velocidad_efectiva()
		if tiempo_orden_campeon_restante > 0.0 and orden_recibida_de_campeon == OrdenTacticaCampeon.ATAQUE_EN_GRUPO:
			vel_avance *= 1.20
		aplicar_movimiento_con_evasion(dir_avance, vel_avance, delta)


func _iniciar_preparacion_ataque_parry() -> void:
	estado_ia = EstadoIA.PREPARANDO_ATAQUE_PARRY
	_tiempo_estado_ataque = _obtener_duracion_destello_parry()
	en_ventana_parry = true
	velocity.x = 0.0
	velocity.z = 0.0
	if vfx_destello_parry != null:
		vfx_destello_parry.visible = true
		vfx_destello_parry.rotation = Vector3.ZERO
		if _parry_star_core != null:
			_parry_star_core.scale = Vector3(1.25, 1.25, 1.25)
		if _parry_timing_ring != null:
			_parry_timing_ring.scale = Vector3(1.8, 1.8, 1.8)
	AudioManager.reproducir_sfx_3d("enemy_parry_telegraph", global_position)


func _procesar_estado_preparando_parry(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0

	if vfx_destello_parry != null and vfx_destello_parry.visible:
		vfx_destello_parry.rotate_z(14.0 * delta)
		if _parry_timing_ring != null:
			var dur_total: float = maxf(0.05, _obtener_duracion_destello_parry())
			var razon_restante: float = clampf(_tiempo_estado_ataque / dur_total, 0.0, 1.0)
			var escala_anillo: float = lerpf(0.35, 1.8, razon_restante)
			_parry_timing_ring.scale = Vector3(escala_anillo, 1.0, escala_anillo)

	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador != null and _jugador_es_visible(jugador):
		var hacia_jugador: Vector3 = jugador.global_position - global_position
		hacia_jugador.y = 0.0
		if hacia_jugador.length_squared() > 0.001:
			_orientar_hacia_direccion(hacia_jugador.normalized(), delta * 10.0)

	if _intentar_consumir_parry_jugador(jugador):
		return

	_tiempo_estado_ataque -= delta
	if _tiempo_estado_ataque <= 0.0:
		if _intentar_consumir_parry_jugador(jugador):
			return

		_cancelar_ventana_parry()
		estado_ia = EstadoIA.ATACANDO
		_tiempo_estado_ataque = DURACION_ESTADO_ATACANDO
		cooldown_ataque_restante = _obtener_intervalo_ataque()
		_conectar_golpe_contra_jugador(jugador)
		_ejecutar_ataque_especial()


func _procesar_estado_atacando(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_tiempo_estado_ataque -= delta
	if _tiempo_estado_ataque <= 0.0:
		estado_ia = EstadoIA.PERSECUCION


func _intentar_consumir_parry_jugador(jugador: Node3D) -> bool:
	if not en_ventana_parry or jugador == null or not is_instance_valid(jugador):
		return false

	var dist_sq: float = global_position.distance_squared_to(jugador.global_position)
	if dist_sq > RADIO_ALCANCE_PARRY_JUGADOR * RADIO_ALCANCE_PARRY_JUGADOR:
		return false

	var parry_activo_raw: Variant = jugador.get("ventana_parry_activa")
	var en_parry_jugador: bool = bool(parry_activo_raw) if parry_activo_raw is bool else false
	if not en_parry_jugador or not jugador.has_method("intentar_resolver_parry_contra_ataque"):
		return false

	var resistencia: float = stats.resistencia_parry if stats != null else 0.0
	var exito: bool = bool(jugador.call("intentar_resolver_parry_contra_ataque", self, obtener_dano_efectivo(), resistencia))
	if not exito:
		return false

	_cancelar_ventana_parry()
	cooldown_ataque_restante = INTERVALO_ATAQUE_BASE
	_aturdir_aliados_melee_cercanos(RADIO_STUN_PARRY_COLATERAL, DURACION_STUN_PARRY_COLATERAL)

	if not esta_muerto and estado_ia != EstadoIA.MUERTO:
		aplicar_stun(DURACION_STUN_PARRY_PROPIO)

	return true


func _conectar_golpe_contra_jugador(jugador: Node3D = null) -> void:
	if GameManager.modo_debug_activo and GameManager.debug_enemigos_pacificos:
		return
	var sfx_ataque: String = _obtener_sfx_ataque_enemigo()
	if not sfx_ataque.is_empty():
		AudioManager.reproducir_sfx_3d(sfx_ataque, global_position)
	if jugador == null:
		jugador = _obtener_nodo_jugador()
	if jugador == null or not is_instance_valid(jugador) or not _jugador_es_visible(jugador):
		return
	if not jugador.has_method("recibir_dano"):
		return

	var en_area: bool = false
	if area_ataque != null and area_ataque.monitoring:
		var cuerpos: Array[Node3D] = area_ataque.get_overlapping_bodies()
		if cuerpos.has(jugador):
			en_area = true

	var alcance_max: float = _obtener_distancia_ataque() + MARGEN_CONEXION_GOLPE
	var dist_xz: float = Vector2(
		jugador.global_position.x - global_position.x,
		jugador.global_position.z - global_position.z
	).length()

	if en_area or dist_xz <= alcance_max:
		var es_pesado: bool = stats.ataque_es_pesado if stats != null else false
		jugador.call("recibir_dano", obtener_dano_efectivo(), es_pesado, self)
		if stats != null and stats.categoria == 4 and not efecto_dano_jefe_actual.is_empty() and jugador.has_method("aplicar_efecto_estado_jefe"):
			jugador.call("aplicar_efecto_estado_jefe", efecto_dano_jefe_actual, 3.0, 5.0 + float(nivel_ascension_jefe) * 2.0)


func _aturdir_aliados_melee_cercanos(radio: float, duracion: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = radio * radio
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		var aliado_3d: Node3D = nodo
		if global_position.distance_squared_to(aliado_3d.global_position) > radio_sq:
			continue

		var es_a_distancia: bool = false
		if aliado_3d.has_method("obtener_enemy_stats"):
			var st_raw: Variant = aliado_3d.call("obtener_enemy_stats")
			if st_raw is EnemyStats:
				var st_aliado: EnemyStats = st_raw
				es_a_distancia = bool(st_aliado.parametros_especiales.get("usa_proyectiles", false))

		if not es_a_distancia and aliado_3d.has_method("aplicar_stun"):
			aliado_3d.call("aplicar_stun", duracion)


# ============================================================================
# MUERTE, HOOKS VIRTUALES PARA FASE 5 Y UTILIDADES INTERNAS
# ============================================================================

@warning_ignore("unused_parameter")
func _morir(_atacante: Node = null) -> void:
	if esta_muerto:
		return

	esta_muerto = true
	estado_ia = EstadoIA.MUERTO
	_cancelar_ventana_parry()
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false

	var en_aire: bool = false
	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador != null and jugador.has_method("esta_en_el_aire"):
		en_aire = bool(jugador.call("esta_en_el_aire"))

	var stats_baja: EnemyStats = (stats.duplicate(true) if stats != null else CombatDatabase.crear_enemigo_stats(enemy_id))
	if es_campeon:
		if stats != null:
			stats_baja.xp_base = stats.xp_base
		else:
			stats_baja.xp_base = int(round(float(stats_baja.xp_base) * 3.5))
		GameManager.puntos_mejora_disponibles += 1
		SignalBus.nivel_subido.emit(GameManager.nivel_actual, GameManager.puntos_mejora_disponibles)
		var hud: Node = get_tree().get_first_node_in_group(UIKit.GRUPO_HUD) if get_tree() != null else null
		if hud != null and hud.has_method("_mostrar_aviso"):
			hud.call("_mostrar_aviso", "★ ¡CAMPEÓN DERROTADO! +1 PUNTO DE MEJORA ★", UIKit.COLOR_ORO)

		if get_tree() != null:
			for nodo_aliado: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
				if nodo_aliado == self or not (nodo_aliado is Node3D) or not is_instance_valid(nodo_aliado):
					continue
				var aliado_3d: Node3D = nodo_aliado as Node3D
				if global_position.distance_to(aliado_3d.global_position) <= RADIO_ORDEN_CAMPEON_M:
					if aliado_3d.has_method("aplicar_miedo_por_muerte_campeon"):
						aliado_3d.call("aplicar_miedo_por_muerte_campeon", global_position, DURACION_MIEDO_MUERTE_CAMPEON)
	GameManager.registrar_baja_enemiga(stats_baja, en_aire)
	SignalBus.enemigo_eliminado.emit(stats_baja, en_aire, global_position)
	var sfx_muerte: String = _obtener_sfx_muerte_enemigo()
	if not sfx_muerte.is_empty():
		var dist_max_muerte: float = 64.0 if (stats != null and stats.categoria == 4) else 36.0
		AudioManager.reproducir_sfx_3d(sfx_muerte, global_position, 0.0, 0.05, dist_max_muerte)
	queue_free()


func _obtener_sfx_ataque_enemigo() -> String:
	return ""


func _obtener_sfx_muerte_enemigo() -> String:
	return ""


@warning_ignore("unused_parameter")
func _procesar_comportamiento_especial(delta: float) -> void:
	pass


func _ejecutar_ataque_especial() -> void:
	pass


func _usar_ia_terrestre_estandar() -> bool:
	return true


func _obtener_duracion_destello_parry() -> float:
	return DURACION_DESTELLO_PARRY


func _obtener_intervalo_ataque() -> float:
	return INTERVALO_ATAQUE_BASE


func _cancelar_ventana_parry() -> void:
	en_ventana_parry = false
	if vfx_destello_parry != null:
		vfx_destello_parry.visible = false


func _obtener_resistencia_soporte_aliado() -> float:
	var resistencia: float = 0.0
	if bonus_buff_aliado_pct > 0.0:
		resistencia += minf(0.20, bonus_buff_aliado_pct * 0.50)

	var arbol: SceneTree = get_tree()
	if arbol == null:
		return resistencia

	var radio_sq: float = RADIO_SOPORTE_ALIADO_CERCANO * RADIO_SOPORTE_ALIADO_CERCANO
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue

		var aliado_3d: Node3D = nodo
		if global_position.distance_squared_to(aliado_3d.global_position) > radio_sq:
			continue

		if aliado_3d.has_method("obtener_enemy_stats"):
			var st_raw: Variant = aliado_3d.call("obtener_enemy_stats")
			if st_raw is EnemyStats:
				var st: EnemyStats = st_raw
				var rol_soporte: bool = (
					st.id == "brujo"
					or bool(st.parametros_especiales.get("otorga_resistencia_aliados", false))
					or str(st.parametros_especiales.get("variante_rol", "")) == "ingeniero"
				)
				if rol_soporte:
					resistencia += RESISTENCIA_SOPORTE_ALIADO
					break

	return clampf(resistencia, 0.0, 0.50)


func _obtener_nodo_jugador() -> Node3D:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	var primero: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if primero is Node3D and is_instance_valid(primero):
		var jugador_3d: Node3D = primero
		return jugador_3d
	return null


func _jugador_es_visible(jugador: Node3D) -> bool:
	if GameManager.modo_debug_activo and GameManager.debug_enemigos_pacificos:
		return false
	if jugador == null or not is_instance_valid(jugador):
		return false
	var muerto_prop: Variant = jugador.get("esta_muerto")
	if muerto_prop is bool and bool(muerto_prop):
		return false
	if jugador.has_method("es_invisible") and bool(jugador.call("es_invisible")):
		return false
	return true


func _obtener_jugador_detectable() -> Node3D:
	if GameManager.modo_debug_activo and GameManager.debug_enemigos_pacificos:
		return null
	var jugador: Node3D = _obtener_nodo_jugador()
	if not _jugador_es_visible(jugador):
		return null
	if global_position.distance_squared_to(jugador.global_position) > RADIO_DETECCION_JUGADOR * RADIO_DETECCION_JUGADOR:
		return null
	return jugador


func _obtener_distancia_ataque() -> float:
	if stats == null:
		return DISTANCIA_ATAQUE_BASE
	if stats.categoria == 4:
		return DISTANCIA_ATAQUE_BASE + 1.1
	if stats.categoria == 3:
		return DISTANCIA_ATAQUE_BASE + 0.5
	return DISTANCIA_ATAQUE_BASE


func _orientar_hacia_direccion(dir_xz: Vector3, peso: float) -> void:
	if dir_xz.length_squared() <= 0.0001:
		return
	var angulo_objetivo: float = atan2(-dir_xz.x, -dir_xz.z)
	rotation.y = lerp_angle(rotation.y, angulo_objetivo, clampf(peso, 0.0, 1.0))


func _elegir_nuevo_punto_patrulla() -> void:
	var angulo: float = randf() * TAU
	var radio: float = randf_range(1.5, RADIO_PATRULLA_M)
	_objetivo_patrulla = _origen_patrulla + Vector3(cos(angulo) * radio, 0.0, sin(angulo) * radio)
	_espera_patrulla = randf_range(0.8, 1.8)


func _actualizar_temporizadores_estados(delta: float) -> void:
	if cooldown_ataque_restante > 0.0:
		cooldown_ataque_restante = maxf(0.0, cooldown_ataque_restante - delta)

	if _tiempo_flash_dano > 0.0:
		_tiempo_flash_dano = maxf(0.0, _tiempo_flash_dano - delta)
		if raiz_visual != null:
			raiz_visual.scale = _escala_base_visual
		if _tiempo_flash_dano <= 0.0:
			if malla_cuerpo != null:
				malla_cuerpo.material_overlay = null
			for malla_rig: MeshInstance3D in _mallas_feedback_dano:
				if malla_rig != null and is_instance_valid(malla_rig):
					malla_rig.material_overlay = null
			if raiz_visual != null:
				raiz_visual.scale = _escala_base_visual

	if _tiempo_reaccion_golpe > 0.0:
		_tiempo_reaccion_golpe = maxf(0.0, _tiempo_reaccion_golpe - delta)
		if raiz_visual != null:
			var factor_tambaleo: float = sin((_tiempo_reaccion_golpe / 0.16) * PI) if _tiempo_reaccion_golpe > 0.0 else 0.0
			raiz_visual.rotation.x = -0.22 * factor_tambaleo
			raiz_visual.scale = _escala_base_visual
	elif raiz_visual != null and absf(raiz_visual.rotation.x) > 0.0001:
		raiz_visual.rotation.x = move_toward(raiz_visual.rotation.x, 0.0, delta * 8.0)

	if tiempo_debuff_defensa > 0.0:
		tiempo_debuff_defensa = maxf(0.0, tiempo_debuff_defensa - delta)
		if tiempo_debuff_defensa <= 0.0:
			reduccion_defensa_pct = 0.0

	if tiempo_debuff_dano > 0.0:
		tiempo_debuff_dano = maxf(0.0, tiempo_debuff_dano - delta)
		if tiempo_debuff_dano <= 0.0:
			reduccion_dano_pct = 0.0

	if tiempo_buff_aliado > 0.0:
		tiempo_buff_aliado = maxf(0.0, tiempo_buff_aliado - delta)
		if tiempo_buff_aliado <= 0.0:
			bonus_buff_aliado_pct = 0.0

	if tiempo_orden_campeon_restante > 0.0:
		tiempo_orden_campeon_restante = maxf(0.0, tiempo_orden_campeon_restante - delta)
		if tiempo_orden_campeon_restante <= 0.0:
			orden_recibida_de_campeon = OrdenTacticaCampeon.NINGUNA

	if tiempo_miedo_restante > 0.0:
		tiempo_miedo_restante = maxf(0.0, tiempo_miedo_restante - delta)
		if tiempo_miedo_restante <= 0.0 and raiz_visual != null:
			raiz_visual.position.x = 0.0

	if tiempo_sin_rastro > 0.0:
		tiempo_sin_rastro = maxf(0.0, tiempo_sin_rastro - delta)

	_temporizador_excepciones_colision -= delta
	if _temporizador_excepciones_colision <= 0.0:
		_temporizador_excepciones_colision = 1.0
		_registrar_excepciones_colision_entorno()


func _aplicar_apariencia_segun_stats() -> void:
	if stats == null or malla_cuerpo == null:
		return

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = 0.85

	match stats.bioma:
		"Bosque":
			mat.albedo_color = Color(0.28, 0.62, 0.25, 1.0)
		"Montanas":
			mat.albedo_color = Color(0.45, 0.72, 0.92, 1.0)
		"Volcan":
			mat.albedo_color = Color(0.82, 0.28, 0.16, 1.0)
		_:
			mat.albedo_color = Color(0.65, 0.32, 0.32, 1.0)

	if stats.categoria == 3:
		mat.albedo_color = mat.albedo_color.darkened(0.22)
		fijar_escala_base_visual(Vector3(1.25, 1.25, 1.25))
	elif stats.categoria == 4:
		mat.albedo_color = mat.albedo_color.lightened(0.15)
		mat.metallic = 0.30
		fijar_escala_base_visual(Vector3(1.75, 1.75, 1.75))
	else:
		fijar_escala_base_visual(Vector3.ONE)

	if _material_flash_dano == null:
		_material_flash_dano = StandardMaterial3D.new()
		_material_flash_dano.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_flash_dano.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_material_flash_dano.albedo_color = Color(1.0, 0.92, 0.88, 1.0)

	malla_cuerpo.material_override = mat


func _construir_vfx_destello_parry_mejorado() -> void:
	if vfx_destello_parry == null:
		return

	vfx_destello_parry.mesh = null
	vfx_destello_parry.position = Vector3(0.0, 1.35, -0.55)

	for hijo: Node in vfx_destello_parry.get_children():
		hijo.queue_free()

	_parry_star_core = Node3D.new()
	_parry_star_core.name = "ParryStarCore"
	vfx_destello_parry.add_child(_parry_star_core)

	var mat_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_oro.albedo_color = Color(1.0, 0.92, 0.25, 0.95)

	var mat_rubi: StandardMaterial3D = StandardMaterial3D.new()
	mat_rubi.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_rubi.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_rubi.albedo_color = Color(1.0, 0.22, 0.18, 1.0)

	var barra_h: MeshInstance3D = MeshInstance3D.new()
	var malla_h: BoxMesh = BoxMesh.new()
	malla_h.size = Vector3(0.95, 0.10, 0.04)
	malla_h.material = mat_oro
	barra_h.mesh = malla_h
	_parry_star_core.add_child(barra_h)

	var barra_v: MeshInstance3D = MeshInstance3D.new()
	var malla_v: BoxMesh = BoxMesh.new()
	malla_v.size = Vector3(0.10, 0.95, 0.04)
	malla_v.material = mat_oro
	barra_v.mesh = malla_v
	_parry_star_core.add_child(barra_v)

	var diag_1: MeshInstance3D = MeshInstance3D.new()
	var malla_d1: BoxMesh = BoxMesh.new()
	malla_d1.size = Vector3(0.60, 0.07, 0.04)
	malla_d1.material = mat_oro
	diag_1.mesh = malla_d1
	diag_1.rotation_degrees = Vector3(0.0, 0.0, 45.0)
	_parry_star_core.add_child(diag_1)

	var diag_2: MeshInstance3D = MeshInstance3D.new()
	var malla_d2: BoxMesh = BoxMesh.new()
	malla_d2.size = Vector3(0.60, 0.07, 0.04)
	malla_d2.material = mat_oro
	diag_2.mesh = malla_d2
	diag_2.rotation_degrees = Vector3(0.0, 0.0, -45.0)
	_parry_star_core.add_child(diag_2)

	var centro_rubi: MeshInstance3D = MeshInstance3D.new()
	var malla_centro: BoxMesh = BoxMesh.new()
	malla_centro.size = Vector3(0.18, 0.18, 0.06)
	malla_centro.material = mat_rubi
	centro_rubi.mesh = malla_centro
	_parry_star_core.add_child(centro_rubi)

	_parry_timing_ring = MeshInstance3D.new()
	_parry_timing_ring.name = "ParryTimingRing"
	var malla_anillo: CylinderMesh = CylinderMesh.new()
	malla_anillo.top_radius = 0.65
	malla_anillo.bottom_radius = 0.65
	malla_anillo.height = 0.04
	var mat_anillo: StandardMaterial3D = StandardMaterial3D.new()
	mat_anillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_anillo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_anillo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_anillo.albedo_color = Color(1.0, 0.55, 0.12, 0.75)
	malla_anillo.material = mat_anillo
	_parry_timing_ring.mesh = malla_anillo
	_parry_timing_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	vfx_destello_parry.add_child(_parry_timing_ring)


# ============================================================================
# FASE 8.4: SENSORES DE NAVEGACIÓN, EVASIÓN LOCAL (STEERING) Y DESATASCO
# ============================================================================

func _construir_sensores_navegacion() -> void:
	if _nodo_sensores_nav != null and is_instance_valid(_nodo_sensores_nav):
		return

	_nodo_sensores_nav = Node3D.new()
	_nodo_sensores_nav.name = "NavigationSensors"
	_nodo_sensores_nav.position = Vector3(0.0, 0.5, 0.0)
	add_child(_nodo_sensores_nav)

	_rayo_nav_centro = RayCast3D.new()
	_rayo_nav_centro.name = "RayFront"
	_rayo_nav_centro.target_position = Vector3(0.0, 0.0, -DISTANCIA_SENSOR_FRONTAL)
	_rayo_nav_centro.enabled = true
	_rayo_nav_centro.collide_with_areas = false
	_rayo_nav_centro.collide_with_bodies = true
	_rayo_nav_centro.collision_mask = 1
	_rayo_nav_centro.add_exception(self)
	_nodo_sensores_nav.add_child(_rayo_nav_centro)

	_rayo_nav_izq = RayCast3D.new()
	_rayo_nav_izq.name = "RayLeft"
	_rayo_nav_izq.target_position = Vector3(
		-sin(ANGULO_SENSOR_LATERAL_RAD) * DISTANCIA_SENSOR_LATERAL,
		0.0,
		-cos(ANGULO_SENSOR_LATERAL_RAD) * DISTANCIA_SENSOR_LATERAL
	)
	_rayo_nav_izq.enabled = true
	_rayo_nav_izq.collide_with_areas = false
	_rayo_nav_izq.collide_with_bodies = true
	_rayo_nav_izq.collision_mask = 1
	_rayo_nav_izq.add_exception(self)
	_nodo_sensores_nav.add_child(_rayo_nav_izq)

	_rayo_nav_der = RayCast3D.new()
	_rayo_nav_der.name = "RayRight"
	_rayo_nav_der.target_position = Vector3(
		sin(ANGULO_SENSOR_LATERAL_RAD) * DISTANCIA_SENSOR_LATERAL,
		0.0,
		-cos(ANGULO_SENSOR_LATERAL_RAD) * DISTANCIA_SENSOR_LATERAL
	)
	_rayo_nav_der.enabled = true
	_rayo_nav_der.collide_with_areas = false
	_rayo_nav_der.collide_with_bodies = true
	_rayo_nav_der.collision_mask = 1
	_rayo_nav_der.add_exception(self)
	_nodo_sensores_nav.add_child(_rayo_nav_der)

	_rayo_suelo_peligro = RayCast3D.new()
	_rayo_suelo_peligro.name = "RayFloorHazard"
	_rayo_suelo_peligro.position = Vector3(0.0, 0.6, -0.4)
	_rayo_suelo_peligro.target_position = Vector3(0.0, -1.6, -2.2)
	_rayo_suelo_peligro.enabled = true
	_rayo_suelo_peligro.collide_with_areas = true
	_rayo_suelo_peligro.collide_with_bodies = true
	_rayo_suelo_peligro.collision_mask = 1 | 2 | 4
	_rayo_suelo_peligro.add_exception(self)
	_nodo_sensores_nav.add_child(_rayo_suelo_peligro)


func debe_evitar_lava() -> bool:
	return enemy_id in ["esqueletos_reanimados", "the_reaper"]


func _hay_lava_o_vacio_en_direccion(dir_deseada_xz: Vector3) -> bool:
	if not debe_evitar_lava():
		return false
	if detecta_peligro_lava_adelante():
		return true
	var pos_2m: Vector3 = global_position + Vector3(dir_deseada_xz.x, 0.0, dir_deseada_xz.z).normalized() * 2.0
	var arbol: SceneTree = get_tree()
	if arbol != null:
		for n_lava: Node in arbol.get_nodes_in_group(&"lava_hazards"):
			if n_lava is Node3D and is_instance_valid(n_lava):
				var n3d: Node3D = n_lava as Node3D
				if Vector2(pos_2m.x - n3d.global_position.x, pos_2m.z - n3d.global_position.z).length() < 2.5:
					return true
	return false


func detecta_peligro_lava_adelante() -> bool:
	if not debe_evitar_lava():
		return false
	if _rayo_suelo_peligro == null or not is_instance_valid(_rayo_suelo_peligro):
		return false
	if _rayo_suelo_peligro.is_inside_tree():
		_rayo_suelo_peligro.force_raycast_update()
	if not _rayo_suelo_peligro.is_colliding():
		return true
	var col_point: Vector3 = _rayo_suelo_peligro.get_collision_point()
	if col_point.y < -0.10:
		return true
	var col: Object = _rayo_suelo_peligro.get_collider()
	if col is Node:
		var n: Node = col as Node
		if n.is_in_group(&"lava_hazards") or "lava" in n.name.to_lower():
			return true
	return false


func _registrar_excepciones_colision_entorno() -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var lista_grupos: Array[StringName] = [
		GRUPO_ARBUSTOS_NO_BLOQUEANTES,
		&"snow_bushes",
		SignalBus.GRUPO_INTERACTABLES,
	]
	for grupo: StringName in lista_grupos:
		var nodos: Array[Node] = arbol.get_nodes_in_group(grupo)
		for nodo: Node in nodos:
			if nodo is CollisionObject3D and nodo != self and is_instance_valid(nodo):
				var col_obj: CollisionObject3D = nodo as CollisionObject3D
				add_collision_exception_with(col_obj)


func _rayo_detecta_obstaculo_solido(rayo: RayCast3D) -> bool:
	if rayo == null or not is_instance_valid(rayo):
		return false
	if rayo.is_inside_tree():
		rayo.force_raycast_update()
	if not rayo.is_colliding():
		return false
	var col: Object = rayo.get_collider()
	if col == null or col == self:
		return false
	if col is Node:
		var n: Node = col as Node
		if n.is_in_group(SignalBus.GRUPO_PLAYER):
			return false
		if n.is_in_group(SignalBus.GRUPO_ENEMIES):
			return false
		if n.is_in_group(GRUPO_ARBUSTOS_NO_BLOQUEANTES) or n.is_in_group(&"snow_bushes"):
			return false
	return true


func _calcular_vector_separacion_aliados() -> Vector3:
	if not is_inside_tree():
		return Vector3.ZERO
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return Vector3.ZERO

	var sep: Vector3 = Vector3.ZERO
	var aliados: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in aliados:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var aliado_3d: Node3D = nodo as Node3D
		var delta_pos: Vector3 = global_position - aliado_3d.global_position
		delta_pos.y = 0.0
		var dist: float = delta_pos.length()
		if dist > 0.001 and dist < RADIO_SEPARACION_ALIADOS:
			var factor: float = (RADIO_SEPARACION_ALIADOS - dist) / RADIO_SEPARACION_ALIADOS
			sep += (delta_pos / dist) * factor

	return sep * PESO_SEPARACION_ALIADOS


func calcular_direccion_con_evasion(dir_deseada_xz: Vector3, delta: float) -> Vector3:
	var dir_limpia: Vector3 = Vector3(dir_deseada_xz.x, 0.0, dir_deseada_xz.z)
	if dir_limpia.length_squared() < 0.0001:
		return Vector3.ZERO
	dir_limpia = dir_limpia.normalized()

	var detecta_lava: bool = debe_evitar_lava() and _hay_lava_o_vacio_en_direccion(dir_limpia)
	if detecta_lava:
		if enemy_id == "esqueletos_reanimados":
			var arbol: SceneTree = get_tree()
			if arbol != null:
				for plat_node: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
					if plat_node is Node3D and is_instance_valid(plat_node):
						var p3d: Node3D = plat_node as Node3D
						var vec_plat: Vector3 = p3d.global_position - global_position
						vec_plat.y = 0.0
						var d_plat: float = vec_plat.length()
						if d_plat > 0.5 and d_plat < 4.8 and dir_limpia.dot(vec_plat.normalized()) > 0.4:
							if is_on_floor():
								velocity.y = 6.4
								velocity.x = vec_plat.normalized().x * (velocidad_base * 1.35)
								velocity.z = vec_plat.normalized().z * (velocidad_base * 1.35)
							return vec_plat.normalized()
		elif enemy_id == "the_reaper":
			global_position.y = maxf(global_position.y, 0.38)
			if has_method("teletransportar_humo_negro_hacia_jugador"):
				var jug: Node3D = _obtener_nodo_jugador()
				if jug != null and get("_cooldown_teletransporte_reaper") != null and float(get("_cooldown_teletransporte_reaper")) <= 0.0:
					call("teletransportar_humo_negro_hacia_jugador", jug)

	var front: bool = _rayo_detecta_obstaculo_solido(_rayo_nav_centro) or detecta_peligro_lava_adelante() or detecta_lava
	var left: bool = _rayo_detecta_obstaculo_solido(_rayo_nav_izq)
	var right: bool = _rayo_detecta_obstaculo_solido(_rayo_nav_der)

	var dir_evadida: Vector3 = dir_limpia

	if front:
		if not left and right:
			dir_evadida = dir_limpia.rotated(Vector3.UP, deg_to_rad(65.0))
			_signo_giro_preferido = -1.0
		elif not right and left:
			dir_evadida = dir_limpia.rotated(Vector3.UP, -deg_to_rad(65.0))
			_signo_giro_preferido = 1.0
		elif not left and not right:
			dir_evadida = dir_limpia.rotated(Vector3.UP, _signo_giro_preferido * deg_to_rad(65.0))
		else:
			# Atrapado frontal y lateralmente: deslizar por la tangente de la normal
			if _rayo_nav_centro != null and _rayo_nav_centro.is_colliding():
				var normal: Vector3 = _rayo_nav_centro.get_collision_normal()
				normal.y = 0.0
				if normal.length_squared() > 0.01:
					normal = normal.normalized()
					var tangente: Vector3 = Vector3(-normal.z, 0.0, normal.x)
					if tangente.dot(dir_limpia) < 0.0:
						tangente = -tangente
					dir_evadida = tangente
				else:
					dir_evadida = dir_limpia.rotated(Vector3.UP, deg_to_rad(90.0))
			else:
				dir_evadida = dir_limpia.rotated(Vector3.UP, deg_to_rad(90.0))
	else:
		if left and not right:
			dir_evadida = dir_limpia.rotated(Vector3.UP, -deg_to_rad(28.0))
			_signo_giro_preferido = 1.0
		elif right and not left:
			dir_evadida = dir_limpia.rotated(Vector3.UP, deg_to_rad(28.0))
			_signo_giro_preferido = -1.0

	var separacion: Vector3 = _calcular_vector_separacion_aliados()
	var combinada: Vector3 = dir_evadida + separacion
	if combinada.length_squared() > 0.001:
		combinada = combinada.normalized()
	else:
		combinada = dir_evadida

	if _direccion_evasion_suavizada.length_squared() < 0.01:
		_direccion_evasion_suavizada = combinada
	else:
		_direccion_evasion_suavizada = _direccion_evasion_suavizada.lerp(combinada, clampf(delta * 8.0, 0.0, 1.0)).normalized()

	return _direccion_evasion_suavizada


func _verificar_y_corregir_atasco(dir_deseada: Vector3, velocidad: float, delta: float) -> Vector3:
	if _tiempo_maniobra_desatasco > 0.0:
		_tiempo_maniobra_desatasco -= delta
		return _direccion_desatasco

	_temporizador_chequeo_atasco += delta
	if _temporizador_chequeo_atasco >= UMBRAL_TIEMPO_ATASCO:
		_temporizador_chequeo_atasco = 0.0
		var dist_avanzada: float = Vector2(
			global_position.x - _ultima_posicion_control_atasco.x,
			global_position.z - _ultima_posicion_control_atasco.z
		).length()
		_ultima_posicion_control_atasco = global_position
		if velocidad > 0.5 and dist_avanzada < DISTANCIA_MINIMA_AVANCE_ATASCO:
			_tiempo_maniobra_desatasco = DURACION_MANIOBRA_DESATASCO
			if is_on_floor():
				velocity.y = 3.6
			var ang_giro: float = _signo_giro_preferido * deg_to_rad(95.0)
			_signo_giro_preferido = -_signo_giro_preferido
			_direccion_desatasco = dir_deseada.rotated(Vector3.UP, ang_giro).normalized()
			return _direccion_desatasco

	return dir_deseada


func aplicar_movimiento_con_evasion(dir_deseada: Vector3, velocidad: float, delta: float) -> void:
	var dir_limpia: Vector3 = Vector3(dir_deseada.x, 0.0, dir_deseada.z)
	if dir_limpia.length_squared() < 0.0001 or velocidad <= 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
		return

	dir_limpia = dir_limpia.normalized()
	var dir_con_atasco: Vector3 = _verificar_y_corregir_atasco(dir_limpia, velocidad, delta)
	var dir_final: Vector3 = calcular_direccion_con_evasion(dir_con_atasco, delta)
	if dir_final.length_squared() > 0.001:
		_orientar_hacia_direccion(dir_final, delta * 8.0)
		velocity.x = dir_final.x * velocidad
		velocity.z = dir_final.z * velocidad
	else:
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)


# ============================================================================
# FASE 10: SISTEMA DE ENEMIGOS CAMPEONES, CORONA 3D Y COMANDO TÁCTICO
# ============================================================================

func promover_a_campeon(dificultad: String = "") -> void:
	if stats != null and stats.categoria >= 4:
		return
	if es_campeon:
		return

	var dif_clave: String = dificultad if not dificultad.is_empty() else GameManager.dificultad_actual
	if not CombatDatabase.CONFIG_CAMPEONES_DIFICULTAD.has(dif_clave):
		dif_clave = "Medio"

	var conf: Dictionary = CombatDatabase.CONFIG_CAMPEONES_DIFICULTAD[dif_clave]
	var mult_hp: float = float(conf.get("mult_vida", 2.0))
	var mult_dano: float = float(conf.get("mult_dano", 1.4))
	var mult_vel: float = float(conf.get("mult_velocidad", 1.15))
	prob_parry_campeon = float(conf.get("prob_parry_melee", 0.25))
	bonus_aura_campeon = float(conf.get("bonus_aura_aliados", 0.25))
	nivel_tactico_campeon = int(conf.get("nivel_tactico", 2))

	salud_maxima = roundf(salud_maxima * mult_hp)
	salud_actual = salud_maxima
	dano_actual = roundf(dano_actual * mult_dano)
	velocidad_base = velocidad_base * mult_vel

	es_campeon = true
	add_to_group(GRUPO_CAMPEONES)

	if stats != null:
		stats.xp_base = int(round(float(stats.xp_base) * float(conf.get("mult_xp_recompensa", 3.5))))

	fijar_escala_base_visual(escala_base_anatomica * 1.18)
	_construir_corona_3d_campeon()
	_construir_estandarte_campeon_3d()


func _construir_estandarte_campeon_3d() -> void:
	if _nodo_estandarte_campeon != null or raiz_visual == null:
		return

	_nodo_estandarte_campeon = Node3D.new()
	_nodo_estandarte_campeon.name = "ChampionBanner3D"
	_nodo_estandarte_campeon.position = Vector3(0.0, 1.05, 0.36)
	raiz_visual.add_child(_nodo_estandarte_campeon)

	var mat_asta: StandardMaterial3D = StandardMaterial3D.new()
	mat_asta.albedo_color = Color(0.32, 0.35, 0.42, 1.0)
	mat_asta.roughness = 0.38
	mat_asta.metallic = 0.78
	mat_asta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var mat_oro_asta: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro_asta.albedo_color = Color(0.95, 0.78, 0.22, 1.0)
	mat_oro_asta.roughness = 0.28
	mat_oro_asta.metallic = 0.85
	mat_oro_asta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var asta: MeshInstance3D = MeshInstance3D.new()
	asta.name = "BannerPoleMesh"
	var cyl_asta: CylinderMesh = CylinderMesh.new()
	cyl_asta.top_radius = 0.022
	cyl_asta.bottom_radius = 0.026
	cyl_asta.height = 1.35
	cyl_asta.radial_segments = 6
	cyl_asta.material = mat_asta
	asta.mesh = cyl_asta
	asta.position = Vector3(0.0, 0.45, 0.0)
	_nodo_estandarte_campeon.add_child(asta)

	var malla_punta: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.085, 0.045, 0.028, 0.10, 0.14)
	LowPolyModelFactory.agregar_malla_custom(
		_nodo_estandarte_campeon,
		"BannerFinialMesh",
		malla_punta,
		Vector3(0.0, 1.12, 0.0),
		Vector3.ZERO,
		mat_oro_asta
	)

	var travesano: MeshInstance3D = MeshInstance3D.new()
	travesano.name = "BannerCrossbarMesh"
	var cyl_trav: CylinderMesh = CylinderMesh.new()
	cyl_trav.top_radius = 0.020
	cyl_trav.bottom_radius = 0.020
	cyl_trav.height = 0.56
	cyl_trav.radial_segments = 6
	cyl_trav.material = mat_oro_asta
	travesano.mesh = cyl_trav
	travesano.position = Vector3(0.0, 0.96, 0.0)
	travesano.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	_nodo_estandarte_campeon.add_child(travesano)

	var color_ini: Color = COLORES_ORDEN_CAMPEON[OrdenTacticaCampeon.NINGUNA] as Color
	_material_tela_estandarte = StandardMaterial3D.new()
	_material_tela_estandarte.albedo_color = color_ini
	_material_tela_estandarte.roughness = 0.72
	_material_tela_estandarte.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_tela_estandarte.emission_enabled = true
	_material_tela_estandarte.emission = color_ini
	_material_tela_estandarte.emission_energy_multiplier = 0.75
	_material_tela_estandarte.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	_material_emblema_estandarte = StandardMaterial3D.new()
	_material_emblema_estandarte.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_emblema_estandarte.albedo_color = color_ini.lightened(0.38)
	_material_emblema_estandarte.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	_pivote_tela_estandarte = Node3D.new()
	_pivote_tela_estandarte.name = "BannerClothPivot"
	_pivote_tela_estandarte.position = Vector3(0.0, 0.95, 0.03)
	_nodo_estandarte_campeon.add_child(_pivote_tela_estandarte)

	var malla_pano: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.34, 0.018, 0.48, 0.022, 0.64, 0.0)
	LowPolyModelFactory.agregar_malla_custom(
		_pivote_tela_estandarte,
		"BannerClothMesh",
		malla_pano,
		Vector3(0.0, -0.32, 0.0),
		Vector3.ZERO,
		_material_tela_estandarte
	)

	for s_cola: float in [-1.0, 1.0]:
		var punta_cola: MeshInstance3D = MeshInstance3D.new()
		punta_cola.name = "BannerTailL" if s_cola < 0.0 else "BannerTailR"
		var pm_cola: PrismMesh = PrismMesh.new()
		pm_cola.size = Vector3(0.16, 0.22, 0.018)
		pm_cola.material = _material_tela_estandarte
		punta_cola.mesh = pm_cola
		punta_cola.position = Vector3(s_cola * 0.085, -0.74, 0.0)
		punta_cola.rotation_degrees = Vector3(0.0, 0.0, 180.0)
		_pivote_tela_estandarte.add_child(punta_cola)

	var emblema: MeshInstance3D = MeshInstance3D.new()
	emblema.name = "BannerEmblemMesh"
	var pm_emb: PrismMesh = PrismMesh.new()
	pm_emb.size = Vector3(0.18, 0.22, 0.034)
	pm_emb.material = _material_emblema_estandarte
	emblema.mesh = pm_emb
	emblema.position = Vector3(0.0, -0.28, 0.012)
	_pivote_tela_estandarte.add_child(emblema)

	_material_particulas_estandarte = StandardMaterial3D.new()
	_material_particulas_estandarte.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_particulas_estandarte.albedo_color = color_ini
	_material_particulas_estandarte.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	_particulas_estandarte_campeon = CPUParticles3D.new()
	_particulas_estandarte_campeon.name = "BannerOrderParticles"
	_particulas_estandarte_campeon.amount = 12
	_particulas_estandarte_campeon.lifetime = 0.7
	_particulas_estandarte_campeon.local_coords = false
	_particulas_estandarte_campeon.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_particulas_estandarte_campeon.emission_box_extents = Vector3(0.24, 0.34, 0.08)
	_particulas_estandarte_campeon.gravity = Vector3(0.0, 0.9, 0.0)
	_particulas_estandarte_campeon.initial_velocity_min = 0.3
	_particulas_estandarte_campeon.initial_velocity_max = 0.9
	var box_part_est: BoxMesh = BoxMesh.new()
	box_part_est.size = Vector3(0.045, 0.045, 0.045)
	box_part_est.material = _material_particulas_estandarte
	_particulas_estandarte_campeon.mesh = box_part_est
	_particulas_estandarte_campeon.position = Vector3(0.0, 0.72, 0.06)
	_nodo_estandarte_campeon.add_child(_particulas_estandarte_campeon)

	actualizar_visual_estandarte_campeon(OrdenTacticaCampeon.NINGUNA, false)


func actualizar_visual_estandarte_campeon(orden: OrdenTacticaCampeon, emitir_pulso: bool = false) -> void:
	orden_actual_campeon = orden
	var color_orden: Color = COLORES_ORDEN_CAMPEON.get(orden, Color(1.0, 0.82, 0.22, 1.0)) as Color

	if _vfx_estado_tactico_3d != null and is_instance_valid(_vfx_estado_tactico_3d):
		_vfx_estado_tactico_3d.visible = false

	if _material_tela_estandarte != null:
		_material_tela_estandarte.albedo_color = color_orden
		_material_tela_estandarte.emission = color_orden
		_material_tela_estandarte.emission_energy_multiplier = 1.45 if orden != OrdenTacticaCampeon.NINGUNA else 0.75
	if _material_emblema_estandarte != null:
		_material_emblema_estandarte.albedo_color = color_orden.lightened(0.38)
	if _material_particulas_estandarte != null:
		_material_particulas_estandarte.albedo_color = color_orden

	if emitir_pulso and is_inside_tree():
		var arbol: SceneTree = get_tree()
		if arbol != null and arbol.current_scene != null:
			var onda_root: Node3D = Node3D.new()
			onda_root.name = "ChampionOrderWaveVFX"
			arbol.current_scene.add_child(onda_root)
			onda_root.global_position = global_position + Vector3(0.0, 0.15, 0.0)

			var anillo: MeshInstance3D = MeshInstance3D.new()
			anillo.name = "OrderWaveRingMesh"
			var cyl_w: CylinderMesh = CylinderMesh.new()
			cyl_w.top_radius = 0.75
			cyl_w.bottom_radius = 0.75
			cyl_w.height = 0.06
			cyl_w.radial_segments = 12
			var mat_w: StandardMaterial3D = StandardMaterial3D.new()
			mat_w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat_w.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat_w.albedo_color = Color(color_orden.r, color_orden.g, color_orden.b, 0.85)
			anillo.mesh = cyl_w
			anillo.material_override = mat_w
			onda_root.add_child(anillo)

			var burst: CPUParticles3D = CPUParticles3D.new()
			burst.name = "ChampionBannerParticles"
			burst.amount = 16
			burst.lifetime = 0.55
			burst.one_shot = true
			burst.explosiveness = 0.90
			burst.local_coords = false
			burst.spread = 180.0
			burst.initial_velocity_min = 2.2
			burst.initial_velocity_max = 4.6
			burst.gravity = Vector3(0.0, 1.2, 0.0)
			burst.position = Vector3(0.0, 1.55, 0.0)
			var bm_b: BoxMesh = BoxMesh.new()
			bm_b.size = Vector3(0.06, 0.06, 0.06)
			var mat_b: StandardMaterial3D = StandardMaterial3D.new()
			mat_b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat_b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat_b.albedo_color = color_orden
			bm_b.material = mat_b
			burst.mesh = bm_b
			burst.emitting = true
			onda_root.add_child(burst)

			var tw_onda: Tween = onda_root.create_tween()
			if tw_onda != null:
				tw_onda.set_parallel(true)
				tw_onda.tween_property(anillo, "scale", Vector3(4.2, 1.0, 4.2), 0.45)
				tw_onda.tween_property(mat_w, "albedo_color:a", 0.0, 0.45)
				tw_onda.set_parallel(false)
				tw_onda.tween_interval(0.15)
				tw_onda.tween_callback(onda_root.queue_free)
			else:
				onda_root.queue_free()


func _instanciar_particulas_terror_campeon() -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null or arbol.current_scene == null:
		return
	var nodo_terror: Node3D = Node3D.new()
	nodo_terror.name = "ChampionFearVFX"
	arbol.current_scene.add_child(nodo_terror)
	nodo_terror.global_position = global_position + Vector3(0.0, 1.45, 0.0)

	var part_t: CPUParticles3D = CPUParticles3D.new()
	part_t.name = "ChampionFearParticles"
	part_t.amount = 14
	part_t.lifetime = 0.65
	part_t.one_shot = true
	part_t.explosiveness = 0.85
	part_t.local_coords = false
	part_t.spread = 180.0
	part_t.initial_velocity_min = 1.2
	part_t.initial_velocity_max = 3.2
	part_t.gravity = Vector3(0.0, 1.4, 0.0)
	var bm_t: BoxMesh = BoxMesh.new()
	bm_t.size = Vector3(0.065, 0.065, 0.065)
	var mat_t: StandardMaterial3D = StandardMaterial3D.new()
	mat_t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_t.albedo_color = Color(0.42, 0.10, 0.68, 0.92)
	bm_t.material = mat_t
	part_t.mesh = bm_t
	part_t.emitting = true
	nodo_terror.add_child(part_t)

	var tw_t: Tween = nodo_terror.create_tween()
	if tw_t != null:
		tw_t.tween_interval(0.75)
		tw_t.tween_callback(nodo_terror.queue_free)
	else:
		nodo_terror.queue_free()


func _construir_corona_campeon_3d() -> void:
	_construir_corona_3d_campeon()


func _construir_corona_3d_campeon() -> void:
	if _nodo_corona_campeon != null:
		return
	if raiz_visual == null:
		return

	_nodo_corona_campeon = Node3D.new()
	_nodo_corona_campeon.name = "ChampionCrown3D"
	raiz_visual.add_child(_nodo_corona_campeon)
	_nodo_corona_campeon.position = Vector3(0.0, 2.05, 0.0)

	var aro: MeshInstance3D = MeshInstance3D.new()
	var malla_aro: CylinderMesh = CylinderMesh.new()
	malla_aro.top_radius = 0.28
	malla_aro.bottom_radius = 0.25
	malla_aro.height = 0.14
	malla_aro.radial_segments = 8
	aro.mesh = malla_aro
	var mat_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_oro.albedo_color = Color(1.0, 0.84, 0.12)
	mat_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	aro.material_override = mat_oro
	_nodo_corona_campeon.add_child(aro)

	for i: int in range(5):
		var angulo: float = float(i) * TAU / 5.0
		var pos_pico: Vector3 = Vector3(cos(angulo) * 0.25, 0.14, sin(angulo) * 0.25)
		var pico: MeshInstance3D = MeshInstance3D.new()
		pico.name = "CrownPeak_%d" % i
		var malla_pico: CylinderMesh = CylinderMesh.new()
		malla_pico.top_radius = 0.01
		malla_pico.bottom_radius = 0.06
		malla_pico.height = 0.18
		malla_pico.radial_segments = 6
		pico.mesh = malla_pico
		pico.material_override = mat_oro
		pico.position = pos_pico
		_nodo_corona_campeon.add_child(pico)

		var gema: MeshInstance3D = MeshInstance3D.new()
		gema.name = "CrownGem_%d" % i
		var malla_gema: SphereMesh = SphereMesh.new()
		malla_gema.radius = 0.035
		malla_gema.height = 0.07
		malla_gema.radial_segments = 6
		malla_gema.rings = 4
		gema.mesh = malla_gema
		var mat_gema: StandardMaterial3D = StandardMaterial3D.new()
		var color_gema: Color = Color(1.0, 0.15, 0.20) if i % 2 == 0 else Color(0.18, 0.92, 0.45)
		mat_gema.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_gema.albedo_color = color_gema
		mat_gema.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		gema.material_override = mat_gema
		gema.position = pos_pico + Vector3(0.0, 0.10, 0.0)
		_nodo_corona_campeon.add_child(gema)

	var anillo_mando: MeshInstance3D = MeshInstance3D.new()
	anillo_mando.name = "ChampionCommandRing3D"
	var cyl_anillo: CylinderMesh = CylinderMesh.new()
	cyl_anillo.top_radius = 1.6
	cyl_anillo.bottom_radius = 1.6
	cyl_anillo.height = 0.02
	cyl_anillo.radial_segments = 12
	anillo_mando.mesh = cyl_anillo
	var mat_anillo: StandardMaterial3D = StandardMaterial3D.new()
	mat_anillo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_anillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_anillo.albedo_color = Color(1.0, 0.84, 0.12, 0.35)
	mat_anillo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	anillo_mando.material_override = mat_anillo
	anillo_mando.position = Vector3(0.0, 0.05, 0.0)
	raiz_visual.add_child(anillo_mando)


func _procesar_ia_campeon(delta: float) -> void:
	if _tiempo_postura_campeon > 0.0:
		_tiempo_postura_campeon -= delta
		if _tiempo_postura_campeon <= 0.0:
			postura_defensiva_campeon = false
			postura_parry_campeon = false

	if _cooldown_habilidad_campeon > 0.0:
		_cooldown_habilidad_campeon = maxf(0.0, _cooldown_habilidad_campeon - delta)

	_temporizador_comando_escuadron -= delta
	if _temporizador_comando_escuadron <= 0.0:
		_temporizador_comando_escuadron = 1.5
		_ejecutar_pulso_comando_campeon()

	if _cooldown_habilidad_campeon <= 0.0:
		_evaluar_habilidad_tactica_campeon()


func _ejecutar_pulso_comando_campeon() -> void:
	if esta_muerto or not is_inside_tree() or not es_campeon:
		return
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var jugador: Node3D = _obtener_nodo_jugador()
	var pos_jug: Vector3 = jugador.global_position if jugador != null else global_position
	var dist_a_jugador: float = global_position.distance_to(pos_jug)

	var orden_elegida: OrdenTacticaCampeon = OrdenTacticaCampeon.FLANQUEO_PINZA
	if salud_actual < salud_maxima * 0.55:
		orden_elegida = OrdenTacticaCampeon.PROTEGER_CAMPEON
	elif dist_a_jugador <= 7.5:
		orden_elegida = OrdenTacticaCampeon.ATAQUE_EN_GRUPO

	var lista_subordinados: Array[Node3D] = []
	var subordinados_fallback: Array[Node3D] = []
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)

	for nodo: Node in enemigos:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		var aliado: Node3D = nodo as Node3D
		var esta_vivo: bool = true
		if aliado.has_method("esta_muerto_enemigo"):
			esta_vivo = not bool(aliado.call("esta_muerto_enemigo"))
		elif "esta_muerto" in aliado:
			esta_vivo = not bool(aliado.get("esta_muerto"))
		if not esta_vivo:
			continue

		var es_camp: bool = bool(aliado.get("es_campeon")) if ("es_campeon" in aliado) else false
		var cat: int = 1
		if aliado.has_method("obtener_enemy_stats"):
			var st: Variant = aliado.call("obtener_enemy_stats")
			if st is EnemyStats:
				cat = (st as EnemyStats).categoria
		if es_camp or cat >= 4:
			continue

		if global_position.distance_to(aliado.global_position) <= RADIO_ORDEN_CAMPEON_M:
			var id_aliado: String = str(aliado.get("enemy_id")) if ("enemy_id" in aliado) else ""
			if id_aliado == enemy_id:
				lista_subordinados.append(aliado)
			else:
				subordinados_fallback.append(aliado)

	if lista_subordinados.is_empty():
		lista_subordinados = subordinados_fallback

	if _vfx_estado_tactico_3d != null and is_instance_valid(_vfx_estado_tactico_3d):
		_vfx_estado_tactico_3d.visible = false

	if not lista_subordinados.is_empty():
		actualizar_visual_estandarte_campeon(orden_elegida, true)
		AudioManager.reproducir_sfx_3d("enemy_champion_command", global_position, 0.0, 0.05, 44.0)
		var total_sub: int = lista_subordinados.size()
		for idx: int in range(total_sub):
			var sub: Node3D = lista_subordinados[idx]
			if is_instance_valid(sub) and sub.has_method("recibir_orden_de_campeon"):
				sub.call("recibir_orden_de_campeon", self, orden_elegida, idx, total_sub, bonus_aura_campeon, 2.2)


func recibir_orden_de_campeon(campeon: Node3D, orden: OrdenTacticaCampeon, indice: int, total: int, bonus_aura: float, duracion: float) -> void:
	if es_campeon or tiempo_miedo_restante > 0.0:
		return
	_lider_campeon_asignado = campeon
	orden_recibida_de_campeon = orden
	tiempo_orden_campeon_restante = duracion
	indice_escuadron_campeon = indice
	total_escuadron_campeon = maxi(1, total)

	aplicar_buff_aliado(bonus_aura, duracion)
	if orden == OrdenTacticaCampeon.PROTEGER_CAMPEON:
		reduccion_defensa_pct = minf(reduccion_defensa_pct, -0.25)
	elif orden == OrdenTacticaCampeon.ATAQUE_EN_GRUPO and cooldown_ataque_restante > 0.35:
		cooldown_ataque_restante = 0.25


func obtener_posicion_tactica_objetivo(jugador: Node3D) -> Vector3:
	if tiempo_orden_campeon_restante > 0.0 and _lider_campeon_asignado != null and is_instance_valid(_lider_campeon_asignado):
		var lider_vivo: bool = true
		if _lider_campeon_asignado.has_method("esta_muerto_enemigo"):
			lider_vivo = not bool(_lider_campeon_asignado.call("esta_muerto_enemigo"))
		elif "esta_muerto" in _lider_campeon_asignado:
			lider_vivo = not bool(_lider_campeon_asignado.get("esta_muerto"))

		if lider_vivo and jugador != null:
			var pos_campeon: Vector3 = _lider_campeon_asignado.global_position
			var pos_jug: Vector3 = jugador.global_position
			var dir_camp_a_jug: Vector3 = (pos_jug - pos_campeon)
			dir_camp_a_jug.y = 0.0
			dir_camp_a_jug = dir_camp_a_jug.normalized() if dir_camp_a_jug.length_squared() > 0.001 else Vector3.FORWARD
			var derecha: Vector3 = Vector3(-dir_camp_a_jug.z, 0.0, dir_camp_a_jug.x)

			match orden_recibida_de_campeon:
				OrdenTacticaCampeon.PROTEGER_CAMPEON:
					var offset_idx: float = (float(indice_escuadron_campeon) - float(total_escuadron_campeon - 1) * 0.5) * 1.45
					var pos_intercepcion: Vector3 = pos_campeon + dir_camp_a_jug * 2.2 + derecha * offset_idx
					if global_position.distance_to(pos_jug) > 2.6:
						return pos_intercepcion
					return pos_jug
				OrdenTacticaCampeon.FLANQUEO_PINZA:
					if global_position.distance_to(pos_jug) > (_obtener_distancia_ataque() + 0.8):
						var ang_base: float = atan2(dir_camp_a_jug.z, dir_camp_a_jug.x)
						var signo: float = 1.0 if (indice_escuadron_campeon % 2 == 0) else -1.0
						var ang_offset: float = ((float(indice_escuadron_campeon) + 1.0) / float(total_escuadron_campeon + 1)) * PI * signo
						var ang_final: float = ang_base + ang_offset
						return pos_jug + Vector3(cos(ang_final), 0.0, sin(ang_final)) * 2.6
					return pos_jug
				OrdenTacticaCampeon.ATAQUE_EN_GRUPO:
					return pos_jug

	if jugador != null:
		return jugador.global_position
	return global_position


func _mostrar_etiqueta_estado_tactico(texto: String, color: Color, duracion: float) -> void:
	if not is_inside_tree():
		return
	if _vfx_estado_tactico_3d == null:
		_vfx_estado_tactico_3d = Label3D.new()
		_vfx_estado_tactico_3d.name = "TacticalStateLabel3D"
		_vfx_estado_tactico_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_vfx_estado_tactico_3d.no_depth_test = true
		_vfx_estado_tactico_3d.font_size = 32
		_vfx_estado_tactico_3d.outline_size = 8
		_vfx_estado_tactico_3d.outline_modulate = Color.BLACK
		_vfx_estado_tactico_3d.position = Vector3(0.0, 2.4, 0.0)
		add_child(_vfx_estado_tactico_3d)

	_vfx_estado_tactico_3d.text = texto
	_vfx_estado_tactico_3d.modulate = color
	_vfx_estado_tactico_3d.visible = true
	var tw: Tween = create_tween()
	if tw != null:
		tw.tween_interval(duracion * 0.7)
		tw.tween_property(_vfx_estado_tactico_3d, "modulate:a", 0.0, duracion * 0.3)
		tw.tween_callback(func() -> void:
			if is_instance_valid(_vfx_estado_tactico_3d):
				_vfx_estado_tactico_3d.visible = false
		)


func aplicar_miedo_por_muerte_campeon(pos_caida_campeon: Vector3, duracion: float = 4.0) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO or es_campeon:
		return
	if stats != null and stats.categoria >= 4:
		return

	_cancelar_ventana_parry()
	_lider_campeon_asignado = null
	orden_recibida_de_campeon = OrdenTacticaCampeon.NINGUNA
	tiempo_orden_campeon_restante = 0.0
	bonus_buff_aliado_pct = 0.0
	tiempo_buff_aliado = 0.0

	tiempo_miedo_restante = maxf(tiempo_miedo_restante, duracion)
	origen_miedo_mundo = pos_caida_campeon
	aplicar_debilitar(REDUCCION_STATS_MIEDO_PCT, duracion)
	if _vfx_estado_tactico_3d != null and is_instance_valid(_vfx_estado_tactico_3d):
		_vfx_estado_tactico_3d.visible = false
	_instanciar_particulas_terror_campeon()
	AudioManager.reproducir_sfx_3d("enemy_fear_panic", global_position)


func esta_en_estado_miedo() -> bool:
	return tiempo_miedo_restante > 0.0


func configurar_ascension_jefe(ciclo: int) -> void:
	nivel_ascension_jefe = maxi(1, ciclo)
	var ciclos_extra: int = nivel_ascension_jefe - 1
	if ciclos_extra > 0:
		var mult_vida_asc: float = 1.0 + 0.55 * float(ciclos_extra)
		var mult_dano_asc: float = 1.0 + 0.30 * float(ciclos_extra)
		salud_maxima *= mult_vida_asc
		salud_actual = salud_maxima
		dano_actual *= mult_dano_asc
		velocidad_base *= (1.0 + 0.12 * float(mini(ciclos_extra, 4)))
		multiplicador_agresividad_jefe = 1.0 + 0.22 * float(mini(ciclos_extra, 5))
	var efectos_ciclo: Array[String] = ["fuego", "hielo", "rayo", "veneno"]
	efecto_dano_jefe_actual = efectos_ciclo[(nivel_ascension_jefe - 1) % efectos_ciclo.size()]
	if stats != null and nivel_ascension_jefe > 1:
		SignalBus.jefe_aparecido.emit("%s [ASCENSIÓN %d]" % [stats.nombre, nivel_ascension_jefe], salud_maxima)
		SignalBus.jefe_salud_cambiada.emit(salud_actual, salud_maxima)
	_al_configurar_ascension_jefe(nivel_ascension_jefe)


func _al_configurar_ascension_jefe(_ciclo: int) -> void:
	pass


func _intentar_salto_tactico_campeon() -> bool:
	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador == null:
		return false
	var dist: float = global_position.distance_to(jugador.global_position)
	if dist >= 4.5 and dist <= 9.5 and _cooldown_habilidad_campeon <= 0.0 and is_on_floor():
		var dir: Vector3 = (jugador.global_position - global_position)
		dir.y = 0.0
		if not dir.is_zero_approx():
			dir = dir.normalized()
			velocity.x = dir.x * (velocidad_base * 1.65)
			velocity.z = dir.z * (velocidad_base * 1.65)
			velocity.y = 6.8
			_cooldown_habilidad_campeon = randf_range(4.0, 5.5)
			AudioManager.reproducir_sfx_3d("player_jump", global_position)
			return true
	return false


func _evaluar_habilidad_tactica_campeon() -> void:
	if _intentar_salto_tactico_campeon():
		return
	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador == null:
		return
	var dist: float = global_position.distance_to(jugador.global_position)
	if dist < 3.6:
		if randf() < prob_parry_campeon:
			postura_parry_campeon = true
			postura_defensiva_campeon = false
			_tiempo_postura_campeon = 0.75
		else:
			postura_defensiva_campeon = true
			postura_parry_campeon = false
			_tiempo_postura_campeon = 0.85
		_cooldown_habilidad_campeon = randf_range(3.5, 4.5)


# ============================================================================
# FASE 13.4: MODO DE VISTA PREVIA PASIVO PARA EL INSPECTOR 3D DEL MENÚ
# ============================================================================

func actualizar_pose_inspeccion_ui(pose_nombre: String, tiempo_s: float) -> void:
	if not modo_inspeccion_ui:
		return

	var dt: float = 0.032
	if _pose_inspeccion_previa == pose_nombre and tiempo_s >= _tiempo_inspeccion_previo:
		dt = clampf(tiempo_s - _tiempo_inspeccion_previo, 0.0, 0.1)
	_pose_inspeccion_previa = pose_nombre
	_tiempo_inspeccion_previo = tiempo_s

	if vfx_destello_parry != null:
		vfx_destello_parry.visible = false
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false

	var es_pose_campeon: bool = (pose_nombre == "Campeón")
	var es_jefe: bool = (stats != null and stats.categoria >= 4)
	var anillo_mando: Node3D = raiz_visual.get_node_or_null("ChampionCommandRing3D") as Node3D if raiz_visual != null else null

	if not es_pose_campeon:
		if _nodo_corona_campeon != null:
			_nodo_corona_campeon.visible = false
		if _nodo_estandarte_campeon != null:
			_nodo_estandarte_campeon.visible = false
		if anillo_mando != null:
			anillo_mando.visible = false

	var es_bosque_rig: bool = has_method("_animar_rig_bosque")
	var es_montana_rig: bool = has_method("_animar_rig_montana")
	var es_golem_hielo_rig: bool = has_method("_animar_rig_golem_hielo")
	var es_volcan_rig: bool = has_method("_animar_rig_volcan")
	var es_serpiente_rig: bool = has_method("_animar_rig_serpiente")
	var es_rig_articulado: bool = (es_bosque_rig or es_montana_rig or es_golem_hielo_rig or es_volcan_rig or es_serpiente_rig)
	var es_dragon: bool = (enemy_id == "dragon" and has_method("_animar_aleteo"))
	var metodo_anim_rig: String = ""
	if es_bosque_rig:
		metodo_anim_rig = "_animar_rig_bosque"
	elif es_montana_rig:
		metodo_anim_rig = "_animar_rig_montana"
	elif es_golem_hielo_rig:
		metodo_anim_rig = "_animar_rig_golem_hielo"
	elif es_volcan_rig:
		metodo_anim_rig = "_animar_rig_volcan"
	elif es_serpiente_rig:
		metodo_anim_rig = "_animar_rig_serpiente"

	match pose_nombre:
		"Caminar":
			estado_ia = EstadoIA.PERSECUCION
			velocity = Vector3(0.0, 0.0, -maxf(2.5, velocidad_base))
			if es_serpiente_rig:
				set("fase_actual", 3)
			if es_rig_articulado:
				call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3.ZERO
					raiz_visual.rotation = Vector3.ZERO
			elif es_dragon:
				set("fase_actual", 0)
				call("_animar_aleteo", maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, 0.45 + sin(tiempo_s * 3.8) * 0.12, 0.0)
					raiz_visual.rotation = Vector3(0.0, 0.0, sin(tiempo_s * 2.6) * 0.05)
			elif raiz_visual != null:
				raiz_visual.position = Vector3(0.0, absf(sin(tiempo_s * 6.5)) * 0.09, 0.0)
				raiz_visual.rotation = Vector3(-0.08, sin(tiempo_s * 3.25) * 0.06, sin(tiempo_s * 6.5) * 0.06)

		"Vuelo":
			estado_ia = EstadoIA.PERSECUCION
			velocity = Vector3(0.0, 0.0, -maxf(3.0, velocidad_base))
			if es_dragon:
				set("fase_actual", 0)
				call("_animar_aleteo", maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, 0.55 + sin(tiempo_s * 3.6) * 0.14, 0.0)
					raiz_visual.rotation = Vector3(sin(tiempo_s * 2.0) * 0.05, 0.0, 0.0)
			elif raiz_visual != null:
				raiz_visual.position = Vector3(0.0, 0.35 + sin(tiempo_s * 3.2) * 0.10, 0.0)
				raiz_visual.rotation = Vector3.ZERO

		"Ataque / Parry":
			estado_ia = EstadoIA.PREPARANDO_ATAQUE_PARRY
			velocity = Vector3.ZERO
			if es_serpiente_rig:
				set("fase_actual", 1)
			if vfx_destello_parry != null:
				vfx_destello_parry.visible = true
			if _parry_star_core != null:
				_parry_star_core.rotation.z = tiempo_s * 6.0
				var pulso_star: float = 0.92 + sin(tiempo_s * 12.0) * 0.18
				_parry_star_core.scale = Vector3(pulso_star, pulso_star, pulso_star)
			if _parry_timing_ring != null:
				var pulso_ring: float = 1.15 - fmod(tiempo_s * 1.4, 0.65)
				_parry_timing_ring.scale = Vector3(pulso_ring, 1.0, pulso_ring)
			if es_rig_articulado:
				call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3.ZERO
					raiz_visual.rotation = Vector3.ZERO
			elif es_dragon:
				set("fase_actual", 1)
				call("_animar_aleteo", maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3.ZERO
					raiz_visual.rotation = Vector3(0.06, 0.0, 0.0)
			elif raiz_visual != null:
				var fase_atq: float = sin(tiempo_s * 4.5)
				var impulso_atq: float = maxf(0.0, fase_atq)
				raiz_visual.position = Vector3(0.0, 0.04 * impulso_atq, -0.10 * impulso_atq)
				raiz_visual.rotation = Vector3(0.18 - 0.30 * impulso_atq, -0.15 * fase_atq, 0.0)

		"Aturdido":
			estado_ia = EstadoIA.ATURDIDO
			velocity = Vector3.ZERO
			if es_serpiente_rig:
				set("fase_actual", 2)
			if vfx_estrellas_stun != null:
				vfx_estrellas_stun.visible = true
				vfx_estrellas_stun.rotation.y = tiempo_s * 4.5
			if es_rig_articulado:
				call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3.ZERO
					raiz_visual.rotation = Vector3.ZERO
			elif es_dragon:
				set("fase_actual", 1)
				call("_animar_aleteo", maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3.ZERO
					raiz_visual.rotation = Vector3(0.0, 0.0, sin(tiempo_s * 3.0) * 0.08)
			elif raiz_visual != null:
				raiz_visual.position = Vector3(sin(tiempo_s * 4.0) * 0.05, 0.0, 0.0)
				raiz_visual.rotation = Vector3(-0.10, sin(tiempo_s * 2.5) * 0.14, cos(tiempo_s * 4.0) * 0.16)

		"Campeón":
			estado_ia = EstadoIA.PATRULLA
			velocity = Vector3.ZERO
			if es_serpiente_rig:
				set("fase_actual", 0)
			if not es_jefe:
				_construir_corona_3d_campeon()
				_construir_estandarte_campeon_3d()
				if _nodo_corona_campeon != null:
					_nodo_corona_campeon.visible = true
				if _nodo_estandarte_campeon != null:
					_nodo_estandarte_campeon.visible = true
				anillo_mando = raiz_visual.get_node_or_null("ChampionCommandRing3D") as Node3D if raiz_visual != null else null
				if anillo_mando != null:
					anillo_mando.visible = true
				var ordenes_vis: Array[OrdenTacticaCampeon] = [
					OrdenTacticaCampeon.ATAQUE_EN_GRUPO,
					OrdenTacticaCampeon.PROTEGER_CAMPEON,
					OrdenTacticaCampeon.FLANQUEO_PINZA,
				]
				var idx_orden: int = int(floor(tiempo_s / 2.2)) % ordenes_vis.size()
				actualizar_visual_estandarte_campeon(ordenes_vis[idx_orden], false)
				if _pivote_tela_estandarte != null and is_instance_valid(_pivote_tela_estandarte):
					_pivote_tela_estandarte.rotation.x = deg_to_rad(10.0) + sin(tiempo_s * 5.0) * 0.16
					_pivote_tela_estandarte.rotation.z = cos(tiempo_s * 3.8) * 0.10
				if es_rig_articulado:
					call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, sin(tiempo_s * 2.2) * 0.025, 0.0)
					raiz_visual.rotation = Vector3(0.04, 0.0, 0.0)
			else:
				if es_dragon:
					set("fase_actual", 1)
					call("_animar_aleteo", maxf(0.016, dt))
				elif es_rig_articulado:
					call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, 0.04 + sin(tiempo_s * 2.0) * 0.03, 0.0)
					raiz_visual.rotation = Vector3(0.06, sin(tiempo_s * 1.4) * 0.05, 0.0)

		_:
			# "Reposo" o "Tierra"
			estado_ia = EstadoIA.PATRULLA
			velocity = Vector3.ZERO
			if es_serpiente_rig:
				set("fase_actual", 0)
			if es_rig_articulado:
				call(metodo_anim_rig, maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, sin(tiempo_s * 2.4) * 0.02, 0.0)
					raiz_visual.rotation = Vector3.ZERO
			elif es_dragon:
				set("fase_actual", 1)
				call("_animar_aleteo", maxf(0.016, dt))
				if raiz_visual != null:
					raiz_visual.position = Vector3(0.0, sin(tiempo_s * 2.2) * 0.025, 0.0)
					raiz_visual.rotation = Vector3.ZERO
			elif raiz_visual != null:
				raiz_visual.position = Vector3(0.0, sin(tiempo_s * 2.4) * 0.03, 0.0)
				raiz_visual.rotation = Vector3.ZERO
