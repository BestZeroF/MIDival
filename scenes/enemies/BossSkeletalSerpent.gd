class_name BossSkeletalSerpent
extends EnemyBase
## Jefe de Ronda 10 del Volcán: Serpiente esquelética gigante (2200 HP, 65 dmg, inmune al agarre) con ráfagas de fuego, mordida con parry/esquiva sobre plataforma (6.0 s de stun y colapso) y nado bajo lava (7.0 s con aviso rojo de 1.5 s y destrucción desde abajo).

enum FaseSerpiente {
	EMERGIDA_DISPARANDO,
	EMBISTIENDO_MORDIDA,
	ATURDIDA_EN_PLATAFORMA,
	NADANDO_BAJO_LAVA,
}

const DURACION_FASE_DISPAROS_S: float = 4.2
const INTERVALO_BOLA_FUEGO_S: float = 1.15
const RAFAGA_BOLAS_POR_FASE: int = 3
const VELOCIDAD_BOLA_FUEGO: float = 21.0

const RADIO_IMPACTO_MORDIDA_M: float = 3.2
const RADIO_ALCANCE_PARRY_SERPIENTE_M: float = 5.2

const DURACION_ATURDIDA_PLATAFORMA_S: float = 6.0
const UMBRAL_DANO_ROTURA_ATURDIDA_PCT: float = 0.22

const DURACION_NADANDO_BAJO_LAVA_S: float = 7.0
const DURACION_AVISO_ROJO_PLATAFORMA_S: float = 1.5
const VELOCIDAD_NADO_SUBMARINO: float = 9.5
const RADIO_COLAPSO_PLATAFORMA_M: float = 5.2
const DANO_LAVA_COLAPSO_MINIMO: float = 260.0
const IMPULSO_ERUPCION_JUGADOR_Y: float = 9.0

const ALTURA_EMERGIDA_OFFSET_Y: float = 0.55
const ALTURA_ATURDIDA_OFFSET_Y: float = 0.15
const ALTURA_SUMERGIDA_LAVA_Y: float = -1.85
const DISTANCIA_AUDIO_JEFE: float = 64.0


class SerpentFireballProjectile extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = VELOCIDAD_BOLA_FUEGO
	var dano_impacto: float = 65.0
	var es_ataque_pesado: bool = true
	var emisor: Node3D = null
	var tiempo_vida: float = 4.5
	var _impactado: bool = false
	var _nucleo_visual: MeshInstance3D = null

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.48
		col.shape = esfera_col
		add_child(col)

		_nucleo_visual = MeshInstance3D.new()
		_nucleo_visual.name = "SerpentFireballMesh"
		var esfera_fuego: SphereMesh = SphereMesh.new()
		esfera_fuego.radius = 0.45
		esfera_fuego.height = 0.90
		esfera_fuego.radial_segments = 10
		esfera_fuego.rings = 5

		var mat_fuego: StandardMaterial3D = StandardMaterial3D.new()
		mat_fuego.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_fuego.albedo_color = Color(1.0, 0.36, 0.08, 1.0)
		esfera_fuego.material = mat_fuego
		_nucleo_visual.mesh = esfera_fuego
		add_child(_nucleo_visual)

		var halo_brasa: MeshInstance3D = MeshInstance3D.new()
		halo_brasa.name = "SerpentFireballCoreMesh"
		var esfera_int: SphereMesh = SphereMesh.new()
		esfera_int.radius = 0.26
		esfera_int.height = 0.52
		esfera_int.radial_segments = 8
		esfera_int.rings = 4
		var mat_int: StandardMaterial3D = StandardMaterial3D.new()
		mat_int.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_int.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_int.albedo_color = Color(1.0, 0.88, 0.32, 1.0)
		esfera_int.material = mat_int
		halo_brasa.mesh = esfera_int
		_nucleo_visual.add_child(halo_brasa)

		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return
		tiempo_vida -= delta
		if tiempo_vida <= 0.0:
			queue_free()
			return

		global_position += direccion_vuelo * velocidad_lineal * delta
		if _nucleo_visual != null:
			_nucleo_visual.rotate_z(9.0 * delta)
			_nucleo_visual.rotate_x(6.0 * delta)

	func _on_body_entered(cuerpo: Node3D) -> void:
		if _impactado or cuerpo == null or cuerpo == emisor:
			return
		if cuerpo.is_in_group(SignalBus.GRUPO_ENEMIES):
			return

		_impactado = true
		if cuerpo.is_in_group(SignalBus.GRUPO_PLAYER) and cuerpo.has_method("recibir_dano"):
			cuerpo.call("recibir_dano", dano_impacto, es_ataque_pesado, emisor)
			if cuerpo.has_method("aplicar_efecto_estado_jefe"):
				var ef: String = "fuego"
				var asc: int = 1
				if emisor != null:
					var ef_cand: Variant = emisor.get("efecto_dano_jefe_actual")
					if ef_cand is String and not str(ef_cand).is_empty():
						ef = str(ef_cand)
					asc = int(emisor.get("nivel_ascension_jefe"))
				cuerpo.call("aplicar_efecto_estado_jefe", ef, 3.0, 5.0 + float(asc) * 2.0)
		AudioManager.reproducir_sfx_3d("boss_serpent_fireball_hit", global_position, 0.5, 0.05, DISTANCIA_AUDIO_JEFE)
		queue_free()


var fase_actual: FaseSerpiente = FaseSerpiente.EMERGIDA_DISPARANDO
var es_resistente_al_calor: bool = true

var tiempo_fase_restante: float = DURACION_FASE_DISPAROS_S
var temporizador_rafaga_fuego: float = 0.65
var bolas_restantes_en_fase: int = RAFAGA_BOLAS_POR_FASE

var tiempo_ventana_mordida: float = 0.0
var punto_impacto_mordida: Vector3 = Vector3.ZERO
var plataforma_mordida_actual: Node3D = null
var dano_recibido_en_aturdimiento: float = 0.0

var plataforma_objetivo_submarina: Node3D = null
var aviso_rojo_submarino_emitido: bool = false

var _altura_plataforma_referencia: float = 0.0
var _pivote_mandibula_craneo: Node3D = null
var _pivote_columna_costillas: Node3D = null
var _rig_serpiente_root: Node3D = null
var _pivote_mandibula_inferior: Node3D = null
var _segmentos_serpiente: Array[Node3D] = []
var _fase_anim_serpiente: float = 0.0
var _silueta_serpiente_construida: bool = false


func _ready() -> void:
	enemy_id = "serpiente_esqueletica_gigante"
	es_resistente_al_calor = true
	super._ready()
	_altura_plataforma_referencia = maxf(0.0, global_position.y)
	_construir_silueta_serpiente_esqueletica()
	entrar_emergida_disparando()


func _obtener_sfx_muerte_enemigo() -> String:
	return "boss_serpent_death"


func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:
	super.establecer_posicion_spawn(posicion_mundo)
	_altura_plataforma_referencia = maxf(0.0, posicion_mundo.y)
	if fase_actual == FaseSerpiente.EMERGIDA_DISPARANDO:
		global_position.y = _altura_plataforma_referencia + ALTURA_EMERGIDA_OFFSET_Y


func es_inmune_a_lava() -> bool:
	return true


func _usar_ia_terrestre_estandar() -> bool:
	return false


func _obtener_duracion_destello_parry() -> float:
	return DURACION_DESTELLO_PARRY


@warning_ignore("unused_parameter")
func notificar_agarre(_agarrado: bool) -> void:
	# Jefe Categoría 4: estrictamente inmune al agarre del Bárbaro
	return


func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO or cantidad <= 0.0:
		return

	var salud_previa: float = salud_actual
	var estaba_en_mordida: bool = (fase_actual == FaseSerpiente.EMBISTIENDO_MORDIDA)
	var estaba_aturdida_plat: bool = (fase_actual == FaseSerpiente.ATURDIDA_EN_PLATAFORMA)

	super.recibir_dano(cantidad, tipo_ataque, atacante)
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	# Si recibió un contraataque crítico de parry mientras ejecutaba la mordida, pasa de inmediato a ATURDIDA_EN_PLATAFORMA (6.0 s)
	if estaba_en_mordida and (tipo_ataque == "parry_critico" or tipo_ataque == "parry"):
		entrar_aturdida_en_plataforma(plataforma_mordida_actual)
		return

	# Si ya estaba aturdida sobre la plataforma y recibe un umbral alto de daño (>= 22% HP máx), rompe la plataforma anticipadamente
	if estaba_aturdida_plat and fase_actual == FaseSerpiente.ATURDIDA_EN_PLATAFORMA:
		var dano_efectivo_aplicado: float = maxf(0.0, salud_previa - salud_actual)
		dano_recibido_en_aturdimiento += dano_efectivo_aplicado
		if dano_recibido_en_aturdimiento >= salud_maxima * UMBRAL_DANO_ROTURA_ATURDIDA_PCT:
			_romper_plataforma_bajo_serpiente_y_sumergirse()


func _procesar_comportamiento_especial(delta: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	match fase_actual:
		FaseSerpiente.EMERGIDA_DISPARANDO:
			_procesar_fase_emergida_disparando(delta)
		FaseSerpiente.EMBISTIENDO_MORDIDA:
			_procesar_fase_embistiendo_mordida(delta)
		FaseSerpiente.ATURDIDA_EN_PLATAFORMA:
			_procesar_fase_aturdida_en_plataforma(delta)
		FaseSerpiente.NADANDO_BAJO_LAVA:
			_procesar_fase_nadando_bajo_lava(delta)
	_animar_rig_serpiente(delta)


# ============================================================================
# 1. FASE EMERGIDA DISPARANDO RÁFAGAS DE BOLAS DE FUEGO PESADAS (65 DMG ESCALADO)
# ============================================================================

func entrar_emergida_disparando(reproducir_sfx_emergencia: bool = true) -> void:
	_cancelar_ventana_parry()
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false

	fase_actual = FaseSerpiente.EMERGIDA_DISPARANDO
	estado_ia = EstadoIA.PERSECUCION
	tiempo_fase_restante = DURACION_FASE_DISPAROS_S
	temporizador_rafaga_fuego = 0.55
	bolas_restantes_en_fase = RAFAGA_BOLAS_POR_FASE
	velocity = Vector3.ZERO
	global_position.y = _altura_plataforma_referencia + ALTURA_EMERGIDA_OFFSET_Y
	if raiz_visual != null:
		raiz_visual.position.y = 0.0
		raiz_visual.rotation.x = 0.0
	if reproducir_sfx_emergencia:
		AudioManager.reproducir_sfx_3d("boss_serpent_emerge", global_position, 1.5, 0.20, DISTANCIA_AUDIO_JEFE)


func _procesar_fase_emergida_disparando(delta: float) -> void:
	velocity = Vector3.ZERO
	global_position.y = move_toward(global_position.y, _altura_plataforma_referencia + ALTURA_EMERGIDA_OFFSET_Y, 6.0 * delta)

	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador != null:
		var dir_xz: Vector3 = jugador.global_position - global_position
		dir_xz.y = 0.0
		if dir_xz.length_squared() > 0.001:
			_orientar_hacia_direccion(dir_xz.normalized(), delta * 6.5)

	if bolas_restantes_en_fase > 0:
		temporizador_rafaga_fuego -= delta
		if temporizador_rafaga_fuego <= 0.0:
			temporizador_rafaga_fuego = maxf(0.55, INTERVALO_BOLA_FUEGO_S / multiplicador_agresividad_jefe)
			bolas_restantes_en_fase -= 1
			var objetivo_fuego: Vector3 = global_position + (-global_transform.basis.z * 12.0)
			if jugador != null:
				objetivo_fuego = jugador.global_position + Vector3(0.0, 0.9, 0.0)
			if nivel_ascension_jefe >= 2:
				var origen_boca_calc: Vector3 = global_position + Vector3(0.0, 2.1, 0.0) + (-global_transform.basis.z * 1.4)
				var vec_dir: Vector3 = (objetivo_fuego - origen_boca_calc).normalized()
				var f_izq: Vector3 = vec_dir.rotated(Vector3.UP, deg_to_rad(18.0))
				var f_der: Vector3 = vec_dir.rotated(Vector3.UP, deg_to_rad(-18.0))
				disparar_bola_fuego_serpiente(objetivo_fuego)
				disparar_bola_fuego_serpiente(origen_boca_calc + f_izq * 16.0)
				disparar_bola_fuego_serpiente(origen_boca_calc + f_der * 16.0)
			else:
				disparar_bola_fuego_serpiente(objetivo_fuego)

	tiempo_fase_restante -= delta
	if tiempo_fase_restante <= 0.0:
		var plat_jugador: Node3D = _buscar_plataforma_destructible_objetivo(jugador)
		iniciar_embestida_mordida(plat_jugador)


func disparar_bola_fuego_serpiente(destino: Vector3) -> SerpentFireballProjectile:
	var origen_boca: Vector3 = global_position + Vector3(0.0, 2.1, 0.0) + (-global_transform.basis.z * 1.4)
	var vector_tiro: Vector3 = destino - origen_boca
	var dir_tiro: Vector3 = vector_tiro.normalized() if vector_tiro.length_squared() > 0.0001 else (-global_transform.basis.z)

	var bola: SerpentFireballProjectile = SerpentFireballProjectile.new()
	bola.direccion_vuelo = dir_tiro
	bola.velocidad_lineal = VELOCIDAD_BOLA_FUEGO
	bola.dano_impacto = obtener_dano_efectivo()
	bola.es_ataque_pesado = true
	bola.emisor = self

	var contenedor: Node = _obtener_contenedor_efectos_mundo()
	contenedor.add_child(bola)
	bola.global_position = origen_boca
	AudioManager.reproducir_sfx_3d("boss_serpent_fireball_shoot", origen_boca, 0.5, 0.05, DISTANCIA_AUDIO_JEFE)
	return bola


# ============================================================================
# 2. FASE EMBISTIENDO MORDIDA (PARRY 0.35 S) -> ATURDIDA EN PLATAFORMA (6.0 S)
# ============================================================================

func iniciar_embestida_mordida(plataforma_objetivo: Node3D = null, punto_mordida_forzado: Vector3 = Vector3.INF) -> void:
	var jugador: Node3D = _obtener_nodo_jugador()
	if plataforma_objetivo != null and is_instance_valid(plataforma_objetivo):
		plataforma_mordida_actual = plataforma_objetivo
	else:
		plataforma_mordida_actual = _buscar_plataforma_destructible_objetivo(jugador)

	if punto_mordida_forzado.is_finite():
		punto_impacto_mordida = punto_mordida_forzado
	elif jugador != null and is_instance_valid(jugador):
		punto_impacto_mordida = Vector3(jugador.global_position.x, _altura_plataforma_referencia, jugador.global_position.z)
	elif plataforma_mordida_actual != null and is_instance_valid(plataforma_mordida_actual):
		punto_impacto_mordida = Vector3(
			plataforma_mordida_actual.global_position.x,
			_altura_plataforma_referencia,
			plataforma_mordida_actual.global_position.z
		)
	else:
		punto_impacto_mordida = Vector3(global_position.x, _altura_plataforma_referencia, global_position.z)

	# Posicionar la cabeza/torso lanzándose sobre el borde de la zona de mordida en la plataforma
	var desde_actual: Vector3 = punto_impacto_mordida - global_position
	desde_actual.y = 0.0
	var dir_salto: Vector3 = desde_actual.normalized() if desde_actual.length_squared() > 0.001 else Vector3.FORWARD
	global_position = punto_impacto_mordida - dir_salto * 1.4
	global_position.y = _altura_plataforma_referencia + ALTURA_EMERGIDA_OFFSET_Y
	_orientar_hacia_direccion(dir_salto, 1.0)

	fase_actual = FaseSerpiente.EMBISTIENDO_MORDIDA
	estado_ia = EstadoIA.PREPARANDO_ATAQUE_PARRY
	tiempo_ventana_mordida = _obtener_duracion_destello_parry()
	en_ventana_parry = true
	velocity = Vector3.ZERO

	if vfx_destello_parry != null:
		vfx_destello_parry.visible = true
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false
	AudioManager.reproducir_sfx_3d("boss_serpent_bite_lunge", global_position, 0.5, 0.10, DISTANCIA_AUDIO_JEFE)


func _procesar_fase_embistiendo_mordida(delta: float) -> void:
	velocity = Vector3.ZERO
	var jugador: Node3D = _obtener_nodo_jugador()

	if _intentar_parry_contra_mordida(jugador):
		return

	tiempo_ventana_mordida -= delta
	if tiempo_ventana_mordida <= 0.0:
		if _intentar_parry_contra_mordida(jugador):
			return
		resolver_mordida_en_plataforma(false)


func _intentar_parry_contra_mordida(jugador: Node3D) -> bool:
	if not en_ventana_parry or jugador == null or not is_instance_valid(jugador):
		return false

	var dist_sq: float = global_position.distance_squared_to(jugador.global_position)
	var dist_mordida_sq: float = punto_impacto_mordida.distance_squared_to(jugador.global_position)
	var alcance_parry_sq: float = RADIO_ALCANCE_PARRY_SERPIENTE_M * RADIO_ALCANCE_PARRY_SERPIENTE_M
	if dist_sq > alcance_parry_sq and dist_mordida_sq > alcance_parry_sq:
		return false

	var parry_activo_raw: Variant = jugador.get("ventana_parry_activa")
	var en_parry_jugador: bool = bool(parry_activo_raw) if parry_activo_raw is bool else false
	if not en_parry_jugador or not jugador.has_method("intentar_resolver_parry_contra_ataque"):
		return false

	var resistencia: float = stats.resistencia_parry if stats != null else 0.50
	var exito: bool = bool(jugador.call("intentar_resolver_parry_contra_ataque", self, obtener_dano_efectivo(), resistencia))
	if not exito:
		return false

	_cancelar_ventana_parry()
	_aturdir_aliados_melee_cercanos(RADIO_STUN_PARRY_COLATERAL, DURACION_STUN_PARRY_COLATERAL)
	if not esta_muerto and estado_ia != EstadoIA.MUERTO and fase_actual != FaseSerpiente.ATURDIDA_EN_PLATAFORMA:
		entrar_aturdida_en_plataforma(plataforma_mordida_actual)
	return true


func resolver_mordida_en_plataforma(fallo_forzado: bool = false) -> bool:
	_cancelar_ventana_parry()
	var jugador: Node3D = _obtener_nodo_jugador()

	var mordida_fallada: bool = fallo_forzado
	if not mordida_fallada:
		if jugador == null or not is_instance_valid(jugador) or not _jugador_es_visible(jugador):
			mordida_fallada = true
		else:
			var invuln_dash_raw: Variant = jugador.get("es_invulnerable_dash")
			var esquivo_con_dash: bool = bool(invuln_dash_raw) if invuln_dash_raw is bool else false
			var dist_xz_mordida: float = Vector2(
				jugador.global_position.x - punto_impacto_mordida.x,
				jugador.global_position.z - punto_impacto_mordida.z
			).length()
			if esquivo_con_dash or dist_xz_mordida > RADIO_IMPACTO_MORDIDA_M:
				mordida_fallada = true

	if mordida_fallada:
		entrar_aturdida_en_plataforma(plataforma_mordida_actual)
		return false

	# Si el jugador permaneció dentro del área sin parry ni dash, la mordida pesada conecta y la serpiente se sumerge
	if jugador != null and jugador.has_method("recibir_dano"):
		jugador.call("recibir_dano", obtener_dano_efectivo(), true, self)
		if jugador.has_method("aplicar_efecto_estado_jefe"):
			jugador.call("aplicar_efecto_estado_jefe", efecto_dano_jefe_actual if not efecto_dano_jefe_actual.is_empty() else "fuego", 3.0, 5.0 + float(nivel_ascension_jefe) * 2.0)
	AudioManager.reproducir_sfx_3d("boss_serpent_bite_lunge", punto_impacto_mordida, 0.5, 0.10, DISTANCIA_AUDIO_JEFE)
	entrar_nadando_bajo_lava()
	return true


func entrar_aturdida_en_plataforma(plataforma: Node3D = null) -> void:
	_cancelar_ventana_parry()
	if plataforma != null and is_instance_valid(plataforma):
		plataforma_mordida_actual = plataforma

	fase_actual = FaseSerpiente.ATURDIDA_EN_PLATAFORMA
	estado_ia = EstadoIA.ATURDIDO
	var dur_aturdida: float = maxf(1.8, DURACION_ATURDIDA_PLATAFORMA_S / multiplicador_agresividad_jefe)
	tiempo_fase_restante = dur_aturdida
	tiempo_stun_restante = dur_aturdida
	dano_recibido_en_aturdimiento = 0.0
	velocity = Vector3.ZERO

	if plataforma_mordida_actual != null and is_instance_valid(plataforma_mordida_actual):
		global_position = Vector3(
			plataforma_mordida_actual.global_position.x,
			_altura_plataforma_referencia + ALTURA_ATURDIDA_OFFSET_Y,
			plataforma_mordida_actual.global_position.z
		)
	else:
		global_position.y = _altura_plataforma_referencia + ALTURA_ATURDIDA_OFFSET_Y

	if raiz_visual != null:
		raiz_visual.rotation.x = deg_to_rad(18.0)
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = true
	AudioManager.reproducir_sfx_3d("boss_serpent_platform_stun", global_position, 0.5, 0.10, DISTANCIA_AUDIO_JEFE)


func _al_configurar_ascension_jefe(_ciclo: int) -> void:
	efecto_dano_jefe_actual = "fuego"
	if nivel_ascension_jefe >= 2:
		fijar_escala_base_visual(Vector3.ONE * (1.0 + 0.10 * float(mini(nivel_ascension_jefe - 1, 3))))


func _procesar_fase_aturdida_en_plataforma(delta: float) -> void:
	velocity = Vector3.ZERO
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.rotate_y(5.5 * delta)

	tiempo_fase_restante -= delta
	tiempo_stun_restante = maxf(0.0, tiempo_fase_restante)
	if tiempo_fase_restante <= 0.0:
		_romper_plataforma_bajo_serpiente_y_sumergirse()


func _romper_plataforma_bajo_serpiente_y_sumergirse() -> void:
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false
	if raiz_visual != null:
		raiz_visual.rotation.x = 0.0

	if plataforma_mordida_actual != null and is_instance_valid(plataforma_mordida_actual):
		var centro_plat: Vector3 = plataforma_mordida_actual.global_position
		if plataforma_mordida_actual.has_method("destruir_plataforma"):
			plataforma_mordida_actual.call("destruir_plataforma")
		_hundir_enemigos_no_resistentes_sobre_plataforma(centro_plat, RADIO_COLAPSO_PLATAFORMA_M)

	plataforma_mordida_actual = null
	entrar_nadando_bajo_lava()


# ============================================================================
# 3. FASE NADANDO BAJO LAVA (7.0 S, AVISO ROJO 1.5 S Y DESTRUCCIÓN DESDE ABAJO)
# ============================================================================

func entrar_nadando_bajo_lava() -> void:
	_cancelar_ventana_parry()
	if vfx_estrellas_stun != null:
		vfx_estrellas_stun.visible = false
	if raiz_visual != null:
		raiz_visual.rotation.x = 0.0

	fase_actual = FaseSerpiente.NADANDO_BAJO_LAVA
	estado_ia = EstadoIA.PERSECUCION
	tiempo_fase_restante = DURACION_NADANDO_BAJO_LAVA_S
	aviso_rojo_submarino_emitido = false
	plataforma_objetivo_submarina = _buscar_plataforma_destructible_objetivo(_obtener_nodo_jugador())
	velocity = Vector3.ZERO
	global_position.y = ALTURA_SUMERGIDA_LAVA_Y
	AudioManager.reproducir_sfx_3d("boss_serpent_submerge", global_position, 0.5, 0.10, DISTANCIA_AUDIO_JEFE)


func _procesar_fase_nadando_bajo_lava(delta: float) -> void:
	global_position.y = move_toward(global_position.y, ALTURA_SUMERGIDA_LAVA_Y, 8.0 * delta)
	var jugador: Node3D = _obtener_nodo_jugador()

	# Mientras aún no haya iniciado el aviso final de 1.5 s, rastrea la plataforma destructible donde esté el jugador
	if not aviso_rojo_submarino_emitido:
		var candidata: Node3D = _buscar_plataforma_destructible_objetivo(jugador)
		if candidata != null:
			plataforma_objetivo_submarina = candidata

	if plataforma_objetivo_submarina != null and is_instance_valid(plataforma_objetivo_submarina):
		var hacia_plat: Vector3 = plataforma_objetivo_submarina.global_position - global_position
		hacia_plat.y = 0.0
		if hacia_plat.length_squared() > 0.20:
			var dir_nado: Vector3 = hacia_plat.normalized()
			_orientar_hacia_direccion(dir_nado, delta * 6.0)
			var vel_nado: float = VELOCIDAD_NADO_SUBMARINO * (1.30 if nivel_ascension_jefe >= 2 else 1.0)
			velocity.x = dir_nado.x * vel_nado
			velocity.z = dir_nado.z * vel_nado
		else:
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	tiempo_fase_restante -= delta

	# Durante los últimos 1.5 s hace temblar y brillar en rojo la plataforma objetivo
	if not aviso_rojo_submarino_emitido and tiempo_fase_restante <= DURACION_AVISO_ROJO_PLATAFORMA_S:
		aviso_rojo_submarino_emitido = true
		if plataforma_objetivo_submarina == null or not is_instance_valid(plataforma_objetivo_submarina):
			plataforma_objetivo_submarina = _buscar_plataforma_destructible_objetivo(jugador)
		if plataforma_objetivo_submarina != null and is_instance_valid(plataforma_objetivo_submarina):
			if plataforma_objetivo_submarina.has_method("activar_aviso_temblor_rojo"):
				plataforma_objetivo_submarina.call("activar_aviso_temblor_rojo", DURACION_AVISO_ROJO_PLATAFORMA_S)

	if tiempo_fase_restante <= 0.0:
		emerger_destruyendo_plataforma(plataforma_objetivo_submarina)


func emerger_destruyendo_plataforma(plataforma: Node3D) -> int:
	var centro_erupcion: Vector3 = Vector3(global_position.x, _altura_plataforma_referencia, global_position.z)
	var enemigos_hundidos: int = 0

	if plataforma != null and is_instance_valid(plataforma):
		centro_erupcion = Vector3(
			plataforma.global_position.x,
			_altura_plataforma_referencia,
			plataforma.global_position.z
		)
		if plataforma.has_method("destruir_plataforma"):
			plataforma.call("destruir_plataforma")

	global_position = Vector3(
		centro_erupcion.x,
		_altura_plataforma_referencia + ALTURA_EMERGIDA_OFFSET_Y,
		centro_erupcion.z
	)

	# Daño pesado e impulso si el jugador seguía sobre la plataforma al emerger desde abajo
	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador != null and is_instance_valid(jugador):
		var dist_jugador_xz: float = Vector2(
			jugador.global_position.x - centro_erupcion.x,
			jugador.global_position.z - centro_erupcion.z
		).length()
		if dist_jugador_xz <= RADIO_COLAPSO_PLATAFORMA_M and absf(jugador.global_position.y - centro_erupcion.y) <= 2.5:
			if jugador.has_method("recibir_dano"):
				jugador.call("recibir_dano", obtener_dano_efectivo(), true, self)
			if jugador is CharacterBody3D:
				var cuerpo_jugador: CharacterBody3D = jugador
				cuerpo_jugador.velocity.y = maxf(cuerpo_jugador.velocity.y, IMPULSO_ERUPCION_JUGADOR_Y)

	# Daño colateral masivo/letal por caída a la lava a enemigos no resistentes sobre la plataforma destruida
	enemigos_hundidos = _hundir_enemigos_no_resistentes_sobre_plataforma(centro_erupcion, RADIO_COLAPSO_PLATAFORMA_M)

	plataforma_objetivo_submarina = null
	aviso_rojo_submarino_emitido = false
	entrar_emergida_disparando(false)
	AudioManager.reproducir_sfx_3d("boss_serpent_platform_erupt", centro_erupcion, 1.5, 0.15, DISTANCIA_AUDIO_JEFE)
	return enemigos_hundidos


func _hundir_enemigos_no_resistentes_sobre_plataforma(centro_plataforma: Vector3, radio_plataforma: float) -> int:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return 0

	var afectados: int = 0
	var radio_sq: float = radio_plataforma * radio_plataforma
	var dano_lava_letal: float = maxf(DANO_LAVA_COLAPSO_MINIMO, obtener_dano_efectivo() * 4.0)

	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		if nodo.has_method("es_inmune_a_lava") and bool(nodo.call("es_inmune_a_lava")):
			continue

		var enemigo_3d: Node3D = nodo
		var dx: float = enemigo_3d.global_position.x - centro_plataforma.x
		var dz: float = enemigo_3d.global_position.z - centro_plataforma.z
		if (dx * dx + dz * dz) > radio_sq:
			continue

		enemigo_3d.global_position.y = -1.6
		if enemigo_3d.has_method("recibir_dano"):
			enemigo_3d.call("recibir_dano", dano_lava_letal, "lava_colapso_plataforma", self)
			afectados += 1

	return afectados


func _buscar_plataforma_destructible_objetivo(jugador: Node3D) -> Node3D:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var referencia_pos: Vector3 = jugador.global_position if (jugador != null and is_instance_valid(jugador)) else global_position
	var mejor_plataforma: Node3D = null
	var mejor_dist_sq: float = INF

	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_destruida") and bool(nodo.call("esta_destruida")):
			continue

		var plat_3d: Node3D = nodo
		var dx: float = plat_3d.global_position.x - referencia_pos.x
		var dz: float = plat_3d.global_position.z - referencia_pos.z
		var dist_sq: float = dx * dx + dz * dz
		if dist_sq < mejor_dist_sq:
			mejor_dist_sq = dist_sq
			mejor_plataforma = plat_3d

	return mejor_plataforma


func _obtener_contenedor_efectos_mundo() -> Node:
	var arbol: SceneTree = get_tree()
	if arbol != null:
		if arbol.current_scene != null:
			return arbol.current_scene
		if arbol.root != null:
			return arbol.root
	return get_parent() if get_parent() != null else self


# ============================================================================
# SILUETA ÓSEA GIGANTE ARTICULADA (FASE 16.1, GL_COMPATIBILITY + NEAREST)
# ============================================================================

func _construir_silueta_serpiente_esqueletica() -> void:
	if _silueta_serpiente_construida or raiz_visual == null:
		return
	_silueta_serpiente_construida = true
	_segmentos_serpiente.clear()

	fijar_escala_base_visual(Vector3(2.05, 2.15, 2.05))

	var mat_hueso: StandardMaterial3D = _crear_material_serpiente(Color(0.90, 0.85, 0.75, 1.0), 0.82, 0.05, false)
	var mat_hueso_oscuro: StandardMaterial3D = _crear_material_serpiente(Color(0.56, 0.50, 0.43, 1.0), 0.88, 0.08, false)
	var mat_cuerno_osc: StandardMaterial3D = _crear_material_serpiente(Color(0.28, 0.24, 0.22, 1.0), 0.78, 0.14, false)
	var mat_nucleo_magma: StandardMaterial3D = _crear_material_serpiente(Color(1.0, 0.34, 0.08, 1.0), 0.25, 0.0, true)
	var mat_ojo_magma: StandardMaterial3D = _crear_material_serpiente(Color(1.0, 0.72, 0.14, 1.0), 0.15, 0.0, true)
	var mat_fosa: StandardMaterial3D = _crear_material_serpiente(Color(0.06, 0.04, 0.05, 1.0), 0.96, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_hueso_oscuro
		malla_cuerpo.visible = false

	_rig_serpiente_root = Node3D.new()
	_rig_serpiente_root.name = "SerpentRigRoot"
	_rig_serpiente_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_serpiente_root)

	# 1. CRÁNEO COLOSAL ARTICULADO (SerpentSkullJawRoot)
	_pivote_mandibula_craneo = Node3D.new()
	_pivote_mandibula_craneo.name = "SerpentSkullJawRoot"
	_pivote_mandibula_craneo.position = Vector3(0.0, 1.82, -0.32)
	_rig_serpiente_root.add_child(_pivote_mandibula_craneo)

	# Cráneo superior facetado en cuña agresiva (SkullUpperMesh)
	var malla_craneo_sup: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.02, 1.44, 0.72, 1.12, 0.52, -0.14)
	LowPolyModelFactory.agregar_malla_custom(
		_pivote_mandibula_craneo,
		"SkullUpperMesh",
		malla_craneo_sup,
		Vector3(0.0, 0.16, -0.18),
		Vector3(6.0, 0.0, 0.0),
		mat_hueso
	)
	var malla_hocico: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.68, 0.72, 0.36, 0.52, 0.34, -0.12)
	LowPolyModelFactory.agregar_malla_custom(
		_pivote_mandibula_craneo,
		"SkullSnoutRidge",
		malla_hocico,
		Vector3(0.0, 0.12, -0.76),
		Vector3(10.0, 0.0, 0.0),
		mat_hueso
	)

	# Crestas orbitales, fosas nasales, ojos incandescentes y 4 cuernos óseos hacia atrás
	for signo_x: float in [-1.0, 1.0]:
		var sufijo: String = "L" if signo_x < 0.0 else "R"

		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentBrowRidge_%s" % sufijo,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.56, 0.14, 0.42, 0.16),
			Vector3(signo_x * 0.40, 0.36, -0.22),
			Vector3(8.0, signo_x * -10.0, signo_x * -18.0),
			mat_hueso_oscuro
		)
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentNasalCavity_%s" % sufijo,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.10, 0.18, 0.07, 0.14, 0.10),
			Vector3(signo_x * 0.14, 0.14, -0.94),
			Vector3(12.0, 0.0, 0.0),
			mat_fosa
		)

		var ojo: MeshInstance3D = MeshInstance3D.new()
		ojo.name = "SerpentEye%s" % sufijo
		var m_ojo: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.18, 0.11, 0.14, 0.08, 0.12)
		m_ojo.surface_set_material(0, mat_ojo_magma)
		ojo.mesh = m_ojo
		ojo.set_surface_override_material(0, mat_ojo_magma)
		ojo.position = Vector3(signo_x * 0.37, 0.22, -0.44)
		ojo.rotation_degrees = Vector3(90.0, signo_x * 16.0, 0.0)
		_pivote_mandibula_craneo.add_child(ojo)

		# 2 cuernos óseos principales + 2 secundarios inclinados hacia atrás
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentHornMain_%s" % sufijo,
			LowPolyModelFactory.crear_hoja_biselada(0.22, 0.10, 0.18, 0.42, 0.48),
			Vector3(signo_x * 0.44, 0.34, 0.26),
			Vector3(64.0, signo_x * 18.0, signo_x * -24.0),
			mat_cuerno_osc
		)
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentHornSub_%s" % sufijo,
			LowPolyModelFactory.crear_hoja_biselada(0.14, 0.06, 0.12, 0.26, 0.30),
			Vector3(signo_x * 0.36, 0.16, 0.34),
			Vector3(78.0, signo_x * 26.0, signo_x * -32.0),
			mat_hueso_oscuro
		)

		# Colmillos principales biselados (conservando nombres SerpentFang_L / SerpentFang_R)
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentFang_%s" % sufijo,
			LowPolyModelFactory.crear_hoja_biselada(0.16, 0.08, 0.14, 0.20, 0.34),
			Vector3(signo_x * 0.28, -0.02, -0.82),
			Vector3(172.0, 0.0, signo_x * 6.0),
			mat_hueso
		)
		# 2 pares de colmillos secundarios
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentSubFangFront_%s" % sufijo,
			LowPolyModelFactory.crear_hoja_biselada(0.10, 0.05, 0.09, 0.12, 0.18),
			Vector3(signo_x * 0.15, -0.02, -0.96),
			Vector3(175.0, 0.0, 0.0),
			mat_cuerno_osc
		)
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_craneo,
			"SerpentSubFangMid_%s" % sufijo,
			LowPolyModelFactory.crear_hoja_biselada(0.11, 0.05, 0.10, 0.13, 0.20),
			Vector3(signo_x * 0.34, -0.02, -0.54),
			Vector3(172.0, 0.0, signo_x * 10.0),
			mat_hueso_oscuro
		)

	# Mandíbula inferior articulada (SerpentLowerJawPivot -> SkullLowerJawMesh + dientes + fauces de magma)
	_pivote_mandibula_inferior = Node3D.new()
	_pivote_mandibula_inferior.name = "SerpentLowerJawPivot"
	_pivote_mandibula_inferior.position = Vector3(0.0, -0.08, 0.18)
	_pivote_mandibula_craneo.add_child(_pivote_mandibula_inferior)

	LowPolyModelFactory.agregar_malla_custom(
		_pivote_mandibula_inferior,
		"SkullLowerJawMesh",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.62, 1.18, 0.80, 1.30, 0.24, -0.08),
		Vector3(0.0, -0.14, -0.52),
		Vector3.ZERO,
		mat_hueso_oscuro
	)
	LowPolyModelFactory.agregar_malla_custom(
		_pivote_mandibula_inferior,
		"SerpentMagmaGullet",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.86, 0.34, 0.72, 0.14),
		Vector3(0.0, -0.02, -0.46),
		Vector3.ZERO,
		mat_nucleo_magma
	)
	for idx_dt: int in range(4):
		var sx_dt: float = -1.0 if idx_dt % 2 == 0 else 1.0
		var z_dt: float = -0.78 if idx_dt < 2 else -0.46
		LowPolyModelFactory.agregar_malla_custom(
			_pivote_mandibula_inferior,
			"SerpentLowerTooth_%d" % idx_dt,
			LowPolyModelFactory.crear_hoja_biselada(0.08, 0.04, 0.07, 0.09, 0.14),
			Vector3(sx_dt * 0.24, -0.02, z_dt),
			Vector3(8.0, 0.0, 0.0),
			mat_hueso
		)

	# 2. COLUMNA Y CAJA TORÁCICA ARTICULADA (8 segmentos SerpentSegment_0..7)
	_pivote_columna_costillas = Node3D.new()
	_pivote_columna_costillas.name = "SerpentSpineRoot"
	_pivote_columna_costillas.position = Vector3.ZERO
	_rig_serpiente_root.add_child(_pivote_columna_costillas)

	for idx_seg: int in range(8):
		var t_seg: float = float(idx_seg) / 7.0
		var escala_seg: float = lerpf(1.06, 0.42, t_seg)
		var seg_node: Node3D = Node3D.new()
		seg_node.name = "SerpentSegment_%d" % idx_seg
		var y_base_seg: float = lerpf(1.48, 0.24, t_seg)
		var z_base_seg: float = 0.24 + float(idx_seg) * 0.56
		seg_node.position = Vector3(0.0, y_base_seg, z_base_seg)
		_pivote_columna_costillas.add_child(seg_node)
		_segmentos_serpiente.append(seg_node)

		# Vértebra hexagonal/trapezoidal facetada
		LowPolyModelFactory.agregar_malla_custom(
			seg_node,
			"SpineVertebra_%02d" % idx_seg,
			LowPolyModelFactory.crear_prisma_trapezoidal(
				0.54 * escala_seg, 0.54 * escala_seg,
				0.44 * escala_seg, 0.46 * escala_seg,
				0.44 * escala_seg
			),
			Vector3.ZERO,
			Vector3.ZERO,
			mat_hueso
		)

		# Núcleo interno de brasas emisivas entre vértebras
		LowPolyModelFactory.agregar_malla_custom(
			seg_node,
			"SegmentEmberCore_%02d" % idx_seg,
			LowPolyModelFactory.crear_prisma_trapezoidal(
				0.30 * escala_seg, 0.34 * escala_seg,
				0.26 * escala_seg, 0.30 * escala_seg,
				0.28 * escala_seg
			),
			Vector3(0.0, -0.08 * escala_seg, 0.0),
			Vector3.ZERO,
			mat_nucleo_magma
		)

		# Espina dorsal afilada biselada
		LowPolyModelFactory.agregar_malla_custom(
			seg_node,
			"DorsalBoneFin_%02d" % idx_seg,
			LowPolyModelFactory.crear_hoja_biselada(
				0.18 * escala_seg, 0.08 * escala_seg,
				0.32 * escala_seg, 0.32 * escala_seg, 0.38 * escala_seg
			),
			Vector3(0.0, 0.22 * escala_seg, 0.04 * escala_seg),
			Vector3(20.0, 0.0, 0.0),
			mat_nucleo_magma if idx_seg % 2 == 0 else mat_hueso_oscuro
		)

		# Pares de costillas curvadas en 2 tramos diagonales en segmentos 0..5
		if idx_seg <= 5:
			for signo_cost: float in [-1.0, 1.0]:
				var lado_cost: String = "L" if signo_cost < 0.0 else "R"
				LowPolyModelFactory.agregar_malla_custom(
					seg_node,
					"Rib%s" % lado_cost,
					LowPolyModelFactory.crear_prisma_trapezoidal(
						0.15 * escala_seg, 0.16 * escala_seg,
						0.11 * escala_seg, 0.13 * escala_seg,
						0.58 * escala_seg
					),
					Vector3(signo_cost * 0.42 * escala_seg, -0.02 * escala_seg, 0.0),
					Vector3(6.0, 0.0, signo_cost * -56.0),
					mat_hueso_oscuro
				)
				LowPolyModelFactory.agregar_malla_custom(
					seg_node,
					"Rib%s_Lower" % lado_cost,
					LowPolyModelFactory.crear_prisma_trapezoidal(
						0.12 * escala_seg, 0.13 * escala_seg,
						0.06 * escala_seg, 0.08 * escala_seg,
						0.48 * escala_seg
					),
					Vector3(signo_cost * 0.56 * escala_seg, -0.34 * escala_seg, -0.06 * escala_seg),
					Vector3(-12.0, 0.0, signo_cost * 146.0),
					mat_hueso
				)
		elif idx_seg == 7:
			# Aguijón óseo de cola en el segmento final
			LowPolyModelFactory.agregar_malla_custom(
				seg_node,
				"SerpentTailStinger",
				LowPolyModelFactory.crear_hoja_biselada(0.22, 0.08, 0.20, 0.38, 0.48),
				Vector3(0.0, 0.04, 0.24),
				Vector3(82.0, 0.0, 0.0),
				mat_cuerno_osc
			)

	registrar_mallas_feedback_dano(_rig_serpiente_root)
	_animar_rig_serpiente(0.0)


func _animar_rig_serpiente(delta: float) -> void:
	if _rig_serpiente_root == null or not is_instance_valid(_rig_serpiente_root):
		return

	_fase_anim_serpiente += maxf(0.0, delta) * 4.2
	var en_parry_o_mordida: bool = (
		fase_actual == FaseSerpiente.EMBISTIENDO_MORDIDA
		or estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY
	)
	var en_aturdida: bool = (
		fase_actual == FaseSerpiente.ATURDIDA_EN_PLATAFORMA
		or estado_ia == EstadoIA.ATURDIDO
	)
	var en_nado: bool = (fase_actual == FaseSerpiente.NADANDO_BAJO_LAVA)

	if _pivote_mandibula_craneo != null and is_instance_valid(_pivote_mandibula_craneo):
		if en_aturdida:
			_pivote_mandibula_craneo.position = Vector3(sin(_fase_anim_serpiente * 0.7) * 0.14, 1.12, -0.52)
			_pivote_mandibula_craneo.rotation = Vector3(
				deg_to_rad(28.0) + sin(_fase_anim_serpiente * 1.1) * 0.08,
				sin(_fase_anim_serpiente * 0.65) * 0.22,
				cos(_fase_anim_serpiente * 0.85) * 0.18
			)
		elif en_parry_o_mordida:
			var pulso_emb: float = sin(_fase_anim_serpiente * 2.2)
			_pivote_mandibula_craneo.position = Vector3(0.0, 1.94 + pulso_emb * 0.08, -0.62 + pulso_emb * 0.14)
			_pivote_mandibula_craneo.rotation = Vector3(deg_to_rad(-10.0) + pulso_emb * 0.10, 0.0, 0.0)
		elif en_nado:
			_pivote_mandibula_craneo.position = Vector3(sin(_fase_anim_serpiente * 1.6) * 0.28, 0.86, -0.35)
			_pivote_mandibula_craneo.rotation = Vector3(deg_to_rad(6.0), cos(_fase_anim_serpiente * 1.6) * 0.28, sin(_fase_anim_serpiente * 1.6) * 0.12)
		else:
			# EMERGIDA_DISPARANDO: torso erguido en S majestuoso
			_pivote_mandibula_craneo.position = Vector3(
				sin(_fase_anim_serpiente * 0.9) * 0.16,
				1.86 + sin(_fase_anim_serpiente * 1.4) * 0.09,
				-0.32 + cos(_fase_anim_serpiente * 0.9) * 0.08
			)
			_pivote_mandibula_craneo.rotation = Vector3(
				sin(_fase_anim_serpiente * 1.4) * 0.08,
				cos(_fase_anim_serpiente * 0.9) * 0.16,
				sin(_fase_anim_serpiente * 0.9) * 0.08
			)

	if _pivote_mandibula_inferior != null and is_instance_valid(_pivote_mandibula_inferior):
		if en_parry_o_mordida:
			_pivote_mandibula_inferior.rotation.x = deg_to_rad(42.0) + sin(_fase_anim_serpiente * 3.0) * 0.06
		elif en_aturdida:
			_pivote_mandibula_inferior.rotation.x = deg_to_rad(18.0) + sin(_fase_anim_serpiente * 1.2) * 0.08
		elif en_nado:
			_pivote_mandibula_inferior.rotation.x = deg_to_rad(10.0)
		else:
			# Apertura rítmica al escupir bolas de fuego
			var ciclo_boca: float = 0.5 + 0.5 * sin(_fase_anim_serpiente * 1.9)
			_pivote_mandibula_inferior.rotation.x = deg_to_rad(lerpf(8.0, 28.0, ciclo_boca))

	# Propagación sinusoidal por los 8 segmentos vertebrales
	var total_segs: int = _segmentos_serpiente.size()
	for idx_s: int in range(total_segs):
		var seg: Node3D = _segmentos_serpiente[idx_s]
		if seg == null or not is_instance_valid(seg):
			continue
		var t_s: float = float(idx_s) / maxf(1.0, float(total_segs - 1))
		var fase_s: float = _fase_anim_serpiente * (1.7 if en_nado else 1.15) - float(idx_s) * 0.62
		var z_base: float = 0.24 + float(idx_s) * 0.56
		if en_nado:
			var x_nado: float = sin(fase_s) * (0.34 + t_s * 0.36)
			var y_nado: float = 0.62 + cos(fase_s * 1.2) * 0.14 - t_s * 0.22
			seg.position = Vector3(x_nado, y_nado, z_base)
			seg.rotation = Vector3(0.0, cos(fase_s) * 0.34, sin(fase_s) * 0.16)
		elif en_aturdida:
			var x_st: float = sin(fase_s * 0.6) * (0.12 + t_s * 0.16)
			var y_st: float = lerpf(0.95, 0.22, t_s)
			seg.position = Vector3(x_st, y_st, z_base)
			seg.rotation = Vector3(deg_to_rad(14.0 * (1.0 - t_s)), cos(fase_s * 0.6) * 0.16, sin(fase_s * 0.6) * 0.18)
		elif en_parry_o_mordida:
			var arco_emb: float = sin(t_s * PI) * 0.28
			var x_emb: float = sin(fase_s * 1.4) * 0.12
			var y_emb: float = lerpf(1.62, 0.28, t_s) + arco_emb
			seg.position = Vector3(x_emb, y_emb, z_base - (1.0 - t_s) * 0.18)
			seg.rotation = Vector3(deg_to_rad(-14.0 * (1.0 - t_s)), cos(fase_s * 1.4) * 0.14, 0.0)
		else:
			var x_onda: float = sin(fase_s) * (0.16 + t_s * 0.24)
			var y_s_curva: float = lerpf(1.52, 0.24, t_s) + sin(t_s * PI * 1.5 + _fase_anim_serpiente * 0.5) * 0.18
			seg.position = Vector3(x_onda, y_s_curva, z_base)
			seg.rotation = Vector3(cos(t_s * PI) * 0.14, cos(fase_s) * 0.22, sin(fase_s) * 0.10)


func _crear_material_serpiente(color: Color, rugosidad: float, metalico: float, sin_sombreado: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	mat.metallic = metalico
	if sin_sombreado:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat
