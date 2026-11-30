class_name VolcanoEnemies
extends EnemyBase
## Controlador especializado del Bestiario del Volcán: Cangrejo de magma, Esqueletos reanimados (con Ingeniero y Pila de Huesos de 160 HP), Wyrm de magma y The Reaper.

const GRUPO_PILAS_HUESOS: StringName = &"bone_piles"

const CANGREJO_ESCALA: Vector3 = Vector3(1.1, 0.7, 1.1)
const CANGREJO_RADIO_DETECCION_CALDERA: float = 85.0

const ESQUELETO_DISTANCIA_TIRO_MIN: float = 7.5
const ESQUELETO_DISTANCIA_TIRO_MAX: float = 11.5
const ESQUELETO_INTERVALO_TIRO_HUESO: float = 2.1
const ESQUELETO_VELOCIDAD_HUESO: float = 18.5
const ESQUELETO_INTERVALO_CHEQUEO_INGENIERO: float = 2.0
const ESQUELETO_RADIO_GRUPO_INGENIERO: float = 10.0
const ESQUELETO_MINIMO_PARA_INGENIERO: int = 5
const ESQUELETO_MAX_PILAS_ACTIVAS_MAPA: int = 2

const PILA_VIDA_BASE: float = 160.0
const PILA_RADIO_AURA_M: float = 12.0
const PILA_BONUS_AURA_PCT: float = 0.25
const PILA_DURACION_BUFF_S: float = 3.0
const PILA_INTERVALO_PULSO_AURA: float = 1.0
const PILA_INTERVALO_SPAWN_ESQUELETO: float = 11.0
const PILA_MAX_ENEMIGOS_VIVOS_ESCENA: int = 16
const RUTA_ESCENA_ENEMIGO_BASE_PILA: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_SCRIPT_VOLCANO_ENEMIES: String = "res://scenes/enemies/VolcanoEnemies.gd"

const WYRM_ALTURA_LEVITACION_M: float = 1.4
const WYRM_VELOCIDAD_AGIL: float = 5.8
const WYRM_INTERVALO_ESCUPIR_LAVA: float = 3.6
const WYRM_DURACION_ACOMETIDA_MELEE: float = 3.2
const WYRM_MULTIPLICADOR_ACOMETIDA: float = 1.30
const WYRM_RADIO_IMPACTO_BOLA_LAVA: float = 2.2
const WYRM_DURACION_CHARCO_ARDIENTE: float = 2.5
const WYRM_RADIO_CHARCO_ARDIENTE: float = 2.0
const WYRM_DPS_CHARCO_ARDIENTE: float = 18.0

const REAPER_INTERVALO_SOPORTE_OSCURO: float = 6.5
const REAPER_RADIO_SOPORTE_M: float = 9.0
const REAPER_BONUS_SOPORTE_PCT: float = 0.25
const REAPER_DURACION_SOPORTE_S: float = 4.5
const REAPER_DISTANCIA_MIN_CALAVERA: float = 5.5
const REAPER_INTERVALO_CALAVERA: float = 3.0
const REAPER_RADIO_EXPLOSION_CALAVERA: float = 3.0
const REAPER_VELOCIDAD_CALAVERA: float = 15.5
const REAPER_COOLDOWN_TELETRANSPORTE: float = 8.0
const REAPER_ALCANCE_TAJO_GUADANA: float = 3.8


class BoneProjectile extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = ESQUELETO_VELOCIDAD_HUESO
	var dano_impacto: float = 22.0
	var emisor: Node3D = null
	var tiempo_vida: float = 4.5
	var _impactado: bool = false
	var _malla_hueso: MeshInstance3D = null

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.22
		col.shape = esfera_col
		add_child(col)

		_malla_hueso = MeshInstance3D.new()
		_malla_hueso.name = "ThrownBoneMesh"
		var caja_hueso: BoxMesh = BoxMesh.new()
		caja_hueso.size = Vector3(0.12, 0.12, 0.56)
		var mat_hueso: StandardMaterial3D = StandardMaterial3D.new()
		mat_hueso.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_hueso.albedo_color = Color(0.90, 0.87, 0.78, 1.0)
		mat_hueso.roughness = 0.85
		caja_hueso.material = mat_hueso
		_malla_hueso.mesh = caja_hueso
		add_child(_malla_hueso)

		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return
		tiempo_vida -= delta
		if tiempo_vida <= 0.0:
			queue_free()
			return
		global_position += direccion_vuelo * velocidad_lineal * delta
		if _malla_hueso != null:
			_malla_hueso.rotate_x(12.0 * delta)

	func _on_body_entered(body: Node3D) -> void:
		if _impactado or body == null or body == emisor:
			return
		if body.is_in_group(SignalBus.GRUPO_ENEMIES):
			return
		if body.is_in_group(SignalBus.GRUPO_PLAYER):
			_impactado = true
			if body.has_method("recibir_dano"):
				body.call("recibir_dano", dano_impacto, false, emisor)
			queue_free()
			return
		if body is StaticBody3D:
			_impactado = true
			queue_free()


class LavaPoolHazard extends Area3D:
	var radio_charco: float = WYRM_RADIO_CHARCO_ARDIENTE
	var duracion_restante: float = WYRM_DURACION_CHARCO_ARDIENTE
	var dps_fuego: float = WYRM_DPS_CHARCO_ARDIENTE
	var emisor: Node3D = null
	var _acumulador_tick: float = 0.0

	func _ready() -> void:
		monitoring = false
		monitorable = false

		var malla: MeshInstance3D = MeshInstance3D.new()
		malla.name = "WyrmLavaPuddleMesh"
		var disco: CylinderMesh = CylinderMesh.new()
		disco.top_radius = radio_charco
		disco.bottom_radius = radio_charco
		disco.height = 0.06
		disco.radial_segments = 12
		disco.rings = 1
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.34, 0.06, 0.82)
		disco.material = mat
		malla.mesh = disco
		malla.position = Vector3(0.0, 0.04, 0.0)
		add_child(malla)

	func _physics_process(delta: float) -> void:
		duracion_restante -= delta
		if duracion_restante <= 0.0:
			queue_free()
			return

		_acumulador_tick += delta
		if _acumulador_tick >= 0.50:
			_acumulador_tick -= 0.50
			var arbol: SceneTree = get_tree()
			if arbol == null:
				return
			var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
			if jugador is Node3D and is_instance_valid(jugador):
				var j3d: Node3D = jugador
				var dist_xz_sq: float = Vector2(
					j3d.global_position.x - global_position.x,
					j3d.global_position.z - global_position.z
				).length_squared()
				if dist_xz_sq <= radio_charco * radio_charco and absf(j3d.global_position.y - global_position.y) <= 2.2:
					if j3d.has_method("recibir_dano"):
						j3d.call("recibir_dano", dps_fuego * 0.50, false, emisor)


class WyrmLavaBallProjectile extends Area3D:
	var posicion_origen: Vector3 = Vector3.ZERO
	var posicion_destino: Vector3 = Vector3.ZERO
	var dano_impacto: float = 45.0
	var es_ataque_pesado: bool = true
	var duracion_vuelo_total: float = 0.65
	var emisor: Node3D = null

	var _tiempo_vuelo: float = 0.0
	var _impactado: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.36
		col.shape = esfera_col
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		malla.name = "WyrmLavaBallMesh"
		var esfera_m: SphereMesh = SphereMesh.new()
		esfera_m.radius = 0.34
		esfera_m.height = 0.68
		esfera_m.radial_segments = 8
		esfera_m.rings = 4
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.42, 0.08, 1.0)
		esfera_m.material = mat
		malla.mesh = esfera_m
		add_child(malla)

		var dist_xz: float = Vector2(
			posicion_destino.x - posicion_origen.x,
			posicion_destino.z - posicion_origen.z
		).length()
		duracion_vuelo_total = clampf(dist_xz / 17.5, 0.25, 1.40)
		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return
		_tiempo_vuelo += delta
		var t: float = clampf(_tiempo_vuelo / maxf(0.1, duracion_vuelo_total), 0.0, 1.0)
		var pos_actual: Vector3 = posicion_origen.lerp(posicion_destino, t)
		pos_actual.y += sin(t * PI) * 1.6
		global_position = pos_actual
		if t >= 1.0:
			detonar_bola_lava()

	func _on_body_entered(body: Node3D) -> void:
		if _impactado or body == null or body == emisor:
			return
		if body.is_in_group(SignalBus.GRUPO_ENEMIES):
			return
		if body.is_in_group(SignalBus.GRUPO_PLAYER) or body is StaticBody3D:
			detonar_bola_lava()

	func detonar_bola_lava() -> LavaPoolHazard:
		if _impactado:
			return null
		_impactado = true

		var punto_suelo: Vector3 = Vector3(global_position.x, posicion_destino.y, global_position.z)
		var arbol: SceneTree = get_tree()
		if arbol != null:
			var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
			if jugador is Node3D and is_instance_valid(jugador):
				var j3d: Node3D = jugador
				if j3d.global_position.distance_squared_to(punto_suelo) <= WYRM_RADIO_IMPACTO_BOLA_LAVA * WYRM_RADIO_IMPACTO_BOLA_LAVA:
					if j3d.has_method("recibir_dano"):
						j3d.call("recibir_dano", dano_impacto, es_ataque_pesado, emisor)

		var padre_charco: Node = get_parent()
		if padre_charco == null and arbol != null:
			padre_charco = arbol.current_scene if arbol.current_scene != null else arbol.root

		var charco: LavaPoolHazard = null
		if padre_charco != null:
			charco = LavaPoolHazard.new()
			charco.name = "WyrmLavaPool_%d" % get_instance_id()
			charco.duracion_restante = WYRM_DURACION_CHARCO_ARDIENTE
			charco.radio_charco = WYRM_RADIO_CHARCO_ARDIENTE
			charco.emisor = emisor
			padre_charco.add_child(charco)
			charco.global_position = punto_suelo

		AudioManager.reproducir_sfx_3d("volcano_wyrm_lava_splash", punto_suelo)
		queue_free()
		return charco


class ExplosiveSkullProjectile extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = REAPER_VELOCIDAD_CALAVERA
	var dano_explosion: float = 50.0
	var radio_explosion: float = REAPER_RADIO_EXPLOSION_CALAVERA
	var es_ataque_pesado: bool = true
	var distancia_maxima: float = 16.0
	var emisor: Node3D = null

	var _distancia_recorrida: float = 0.0
	var _detonada: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.30
		col.shape = esfera_col
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		malla.name = "ExplosiveSkullMesh"
		var caja_calavera: BoxMesh = BoxMesh.new()
		caja_calavera.size = Vector3(0.36, 0.38, 0.42)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.92, 0.22, 0.36, 1.0)
		caja_calavera.material = mat
		malla.mesh = caja_calavera
		add_child(malla)

		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _detonada:
			return
		var paso: float = velocidad_lineal * delta
		global_position += direccion_vuelo * paso
		_distancia_recorrida += paso
		if _distancia_recorrida >= distancia_maxima:
			detonar_calavera()

	func _on_body_entered(body: Node3D) -> void:
		if _detonada or body == null or body == emisor:
			return
		if body.is_in_group(SignalBus.GRUPO_ENEMIES):
			return
		if body.is_in_group(SignalBus.GRUPO_PLAYER) or body is StaticBody3D:
			detonar_calavera()

	func detonar_calavera() -> bool:
		if _detonada:
			return false
		_detonada = true

		var impacto_jugador: bool = false
		var arbol: SceneTree = get_tree()
		if arbol != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(arbol, global_position, radio_explosion, "calavera")
			for jugador: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
				if jugador is Node3D and is_instance_valid(jugador) and not jugador.is_queued_for_deletion():
					var j3d: Node3D = jugador
					if j3d.global_position.distance_squared_to(global_position) <= radio_explosion * radio_explosion:
						impacto_jugador = true
						if j3d.has_method("recibir_dano"):
							j3d.call("recibir_dano", dano_explosion, es_ataque_pesado, emisor)

		AudioManager.reproducir_sfx_3d("volcano_reaper_skull_explode", global_position)
		queue_free()
		return impacto_jugador


class BlackSmokeVFX extends Node3D:
	var duracion_total: float = 0.55
	var _tiempo_restante: float = 0.55
	var _material_humo: StandardMaterial3D = null
	var _nubes: Array[MeshInstance3D] = []

	func _ready() -> void:
		_tiempo_restante = duracion_total
		_material_humo = StandardMaterial3D.new()
		_material_humo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_material_humo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material_humo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_humo.albedo_color = Color(0.07, 0.05, 0.09, 0.84)

		var offsets: Array[Vector3] = [
			Vector3(0.0, 0.65, 0.0),
			Vector3(-0.35, 1.05, 0.22),
			Vector3(0.35, 1.15, -0.22),
			Vector3(0.0, 1.55, 0.0),
		]
		for idx: int in range(offsets.size()):
			var nube: MeshInstance3D = MeshInstance3D.new()
			nube.name = "SmokePuff_%d" % (idx + 1)
			var esfera: SphereMesh = SphereMesh.new()
			esfera.radius = 0.48
			esfera.height = 0.96
			esfera.radial_segments = 8
			esfera.rings = 4
			esfera.material = _material_humo
			nube.mesh = esfera
			nube.position = offsets[idx]
			add_child(nube)
			_nubes.append(nube)

	func _process(delta: float) -> void:
		_tiempo_restante -= delta
		if _tiempo_restante <= 0.0:
			queue_free()
			return
		var progreso: float = 1.0 - clampf(_tiempo_restante / maxf(0.1, duracion_total), 0.0, 1.0)
		var escala_humo: float = 1.0 + progreso * 0.85
		for nube: MeshInstance3D in _nubes:
			if nube != null:
				nube.scale = Vector3(escala_humo, escala_humo, escala_humo)
		if _material_humo != null:
			var col_h: Color = _material_humo.albedo_color
			col_h.a = lerpf(0.84, 0.0, progreso)
			_material_humo.albedo_color = col_h


class BonePileStructure extends StaticBody3D:
	var stats_pila: EnemyStats = null
	var salud_maxima: float = PILA_VIDA_BASE
	var salud_actual: float = PILA_VIDA_BASE
	var multiplicador_dificultad: float = 1.0

	var reduccion_defensa_pct: float = 0.0
	var tiempo_debuff_defensa: float = 0.0
	var vulnerabilidad_proximo_golpe: float = 0.0

	var _destruida: bool = false
	var _temporizador_aura: float = 0.10
	var _temporizador_spawn: float = PILA_INTERVALO_SPAWN_ESQUELETO
	var _malla_calavera_cima: MeshInstance3D = null
	var _raiz_visual_pila: Node3D = null
	var _mallas_pila: Array[MeshInstance3D] = []
	var _material_flash_pila: StandardMaterial3D = null
	var _tiempo_flash_pila: float = 0.0
	var _tiempo_sacudida_pila: float = 0.0
	var _particulas_aura_pila: CPUParticles3D = null

	func configurar_pila(mult_dificultad: float) -> void:
		multiplicador_dificultad = maxf(0.1, mult_dificultad)
		stats_pila = EnemyStats.new()
		stats_pila.id = "pila_huesos"
		stats_pila.nombre = "Pila de Huesos"
		stats_pila.bioma = "Volcan"
		stats_pila.categoria = 2
		stats_pila.vida_base = PILA_VIDA_BASE
		stats_pila.dano_base = 0.0
		stats_pila.velocidad_movimiento = 0.0
		stats_pila.xp_base = 45
		stats_pila.resistencia_parry = 1.0
		stats_pila.costo_agarre_energia = 0.0
		stats_pila.inmune_agarre = true
		stats_pila.ataque_es_pesado = false
		stats_pila.parametros_especiales = {
			"es_estructura": true,
			"otorga_resistencia_aliados": true,
		}
		salud_maxima = maxf(1.0, PILA_VIDA_BASE * multiplicador_dificultad)
		salud_actual = salud_maxima

	func _ready() -> void:
		collision_layer = 1 | 2
		if stats_pila == null:
			configurar_pila(CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual))

		if not is_in_group(SignalBus.GRUPO_ENEMIES):
			add_to_group(SignalBus.GRUPO_ENEMIES)
		if not is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if not is_in_group(GRUPO_PILAS_HUESOS):
			add_to_group(GRUPO_PILAS_HUESOS)

		_construir_geometria_pila()
		_emitir_aura_esqueletos_cercanos()

	func _physics_process(delta: float) -> void:
		if _destruida:
			return

		if tiempo_debuff_defensa > 0.0:
			tiempo_debuff_defensa = maxf(0.0, tiempo_debuff_defensa - delta)
			if tiempo_debuff_defensa <= 0.0:
				reduccion_defensa_pct = 0.0

		if _tiempo_flash_pila > 0.0:
			_tiempo_flash_pila = maxf(0.0, _tiempo_flash_pila - delta)
			if _tiempo_flash_pila <= 0.0:
				_aplicar_flash_pila(false)

		if _tiempo_sacudida_pila > 0.0:
			_tiempo_sacudida_pila = maxf(0.0, _tiempo_sacudida_pila - delta)
			if _raiz_visual_pila != null and is_instance_valid(_raiz_visual_pila):
				if _tiempo_sacudida_pila <= 0.0:
					_raiz_visual_pila.position = Vector3.ZERO
				else:
					var amp_sac: float = 0.085 * (_tiempo_sacudida_pila / 0.14)
					_raiz_visual_pila.position = Vector3(
						sin(_tiempo_sacudida_pila * 90.0) * amp_sac,
						0.0,
						cos(_tiempo_sacudida_pila * 74.0) * amp_sac
					)

		if _malla_calavera_cima != null:
			_malla_calavera_cima.rotate_y(1.6 * delta)

		_temporizador_aura -= delta
		if _temporizador_aura <= 0.0:
			_temporizador_aura = PILA_INTERVALO_PULSO_AURA
			_emitir_aura_esqueletos_cercanos()

		_temporizador_spawn -= delta
		if _temporizador_spawn <= 0.0:
			_temporizador_spawn = PILA_INTERVALO_SPAWN_ESQUELETO
			_intentar_generar_esqueleto_refuerzo()

	func es_inmune_a_lava() -> bool:
		return true

	func obtener_enemy_stats() -> EnemyStats:
		return stats_pila

	func obtener_salud_actual() -> float:
		return salud_actual

	func obtener_salud_maxima() -> float:
		return salud_maxima

	func esta_muerto_enemigo() -> bool:
		return _destruida

	func esta_en_ventana_parry() -> bool:
		return false

	@warning_ignore("unused_parameter")
	func recibir_dano(cantidad: float, _tipo_ataque: Variant = "normal", _atacante: Variant = null) -> void:
		if _destruida or cantidad <= 0.0:
			return

		var mult_defensa: float = 1.0 + clampf(reduccion_defensa_pct, 0.0, 0.90)
		var mult_vuln: float = 1.0 + vulnerabilidad_proximo_golpe
		vulnerabilidad_proximo_golpe = 0.0

		var dano_final: float = maxf(0.1, cantidad * mult_defensa * mult_vuln)
		salud_actual = maxf(0.0, salud_actual - dano_final)

		var str_tipo: String = str(_tipo_ataque)
		var es_critico: bool = (str_tipo == "parry_critico" or str_tipo == "parry")
		GameManager.registrar_dano_infligido()
		SignalBus.dano_infligido.emit(dano_final, es_critico, global_position)
		_tiempo_flash_pila = 0.10
		_tiempo_sacudida_pila = 0.14
		_aplicar_flash_pila(true)

		if salud_actual <= 0.0:
			_destruir_pila()
		else:
			AudioManager.reproducir_sfx_3d("volcano_bonepile_hit", global_position)

	@warning_ignore("unused_parameter")
	func aplicar_stun(_duracion: float) -> void:
		pass

	func aplicar_debuff_defensa(reduccion_pct: float, duracion: float) -> void:
		if duracion <= 0.0:
			return
		reduccion_defensa_pct = maxf(reduccion_defensa_pct, clampf(reduccion_pct, 0.0, 0.90))
		tiempo_debuff_defensa = maxf(tiempo_debuff_defensa, duracion)

	@warning_ignore("unused_parameter")
	func aplicar_debuff_dano(_reduccion_pct: float, _duracion: float) -> void:
		pass

	func aplicar_debilitar(reduccion_pct: float, duracion: float) -> void:
		aplicar_debuff_defensa(reduccion_pct, duracion)

	func aplicar_vulnerabilidad_proximo_golpe(bonus_pct: float) -> void:
		vulnerabilidad_proximo_golpe = maxf(vulnerabilidad_proximo_golpe, maxf(0.0, bonus_pct))

	@warning_ignore("unused_parameter")
	func aplicar_buff_aliado(_bonus_pct: float, _duracion: float) -> void:
		pass

	@warning_ignore("unused_parameter")
	func notificar_agarre(_agarrado: bool) -> void:
		pass

	@warning_ignore("unused_parameter")
	func perder_rastro_jugador(_duracion: float = 5.0) -> void:
		pass

	func _emitir_aura_esqueletos_cercanos() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return

		var radio_sq: float = PILA_RADIO_AURA_M * PILA_RADIO_AURA_M
		for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
				continue
			if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
				continue

			var aliado_3d: Node3D = nodo
			if global_position.distance_squared_to(aliado_3d.global_position) > radio_sq:
				continue

			var es_esqueleto: bool = false
			if aliado_3d.has_method("obtener_enemy_stats"):
				var st_raw: Variant = aliado_3d.call("obtener_enemy_stats")
				if st_raw is EnemyStats:
					var st: EnemyStats = st_raw
					es_esqueleto = (st.id == "esqueletos_reanimados")

			if es_esqueleto and aliado_3d.has_method("aplicar_buff_aliado"):
				aliado_3d.call("aplicar_buff_aliado", PILA_BONUS_AURA_PCT, PILA_DURACION_BUFF_S)

	func _intentar_generar_esqueleto_refuerzo() -> Node3D:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return null

		var vivos_totales: int = 0
		for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if nodo == null or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
				continue
			if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
				continue
			vivos_totales += 1

		if vivos_totales >= PILA_MAX_ENEMIGOS_VIVOS_ESCENA:
			return null

		if not ResourceLoader.exists(RUTA_ESCENA_ENEMIGO_BASE_PILA):
			return null
		var rec_escena: Resource = ResourceLoader.load(RUTA_ESCENA_ENEMIGO_BASE_PILA)
		if not (rec_escena is PackedScene):
			return null

		var escena_base: PackedScene = rec_escena
		var instancia: Node = escena_base.instantiate()
		if not (instancia is Node3D):
			instancia.queue_free()
			return null

		if ResourceLoader.exists(RUTA_SCRIPT_VOLCANO_ENEMIES):
			var rec_script: Resource = ResourceLoader.load(RUTA_SCRIPT_VOLCANO_ENEMIES)
			if rec_script is Script:
				instancia.set_script(rec_script)

		var nuevo_esqueleto: Node3D = instancia
		var stats_esq: EnemyStats = CombatDatabase.crear_enemigo_stats("esqueletos_reanimados")
		if nuevo_esqueleto.has_method("inicializar_con_stats"):
			nuevo_esqueleto.call("inicializar_con_stats", stats_esq, multiplicador_dificultad)

		var padre_destino: Node = get_parent()
		if padre_destino == null:
			padre_destino = arbol.current_scene if arbol.current_scene != null else arbol.root
		if padre_destino == null:
			nuevo_esqueleto.queue_free()
			return null

		padre_destino.add_child(nuevo_esqueleto)
		var ang_salida: float = randf() * TAU
		var pos_salida: Vector3 = global_position + Vector3(cos(ang_salida) * 1.6, 0.0, sin(ang_salida) * 1.6)
		if nuevo_esqueleto.has_method("establecer_posicion_spawn"):
			nuevo_esqueleto.call("establecer_posicion_spawn", pos_salida)
		else:
			nuevo_esqueleto.global_position = pos_salida

		var ancestro: Node = padre_destino
		while ancestro != null:
			if ancestro.has_method("registrar_enemigo_invocado"):
				ancestro.call("registrar_enemigo_invocado", nuevo_esqueleto)
				break
			ancestro = ancestro.get_parent()

		AudioManager.reproducir_sfx_3d("volcano_bonepile_spawn", pos_salida)
		return nuevo_esqueleto

	func _destruir_pila() -> void:
		if _destruida:
			return
		_destruida = true
		_tiempo_flash_pila = 0.0
		_aplicar_flash_pila(false)
		if get_tree() != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(get_tree(), global_position + Vector3(0.0, 0.8, 0.0), 2.8, "hueso")
			_emitir_estallido_astillas_oseas()
		GameManager.registrar_baja_enemiga(stats_pila, false)
		SignalBus.enemigo_eliminado.emit(stats_pila, false, global_position)
		AudioManager.reproducir_sfx_3d("volcano_bonepile_destroy", global_position)
		queue_free()

	func _aplicar_flash_pila(activo: bool) -> void:
		var mat_ov: Material = _material_flash_pila if activo else null
		for mi: MeshInstance3D in _mallas_pila:
			if mi != null and is_instance_valid(mi):
				mi.material_overlay = mat_ov

	func _emitir_estallido_astillas_oseas() -> void:
		var padre_fx: Node = get_parent()
		if padre_fx == null and get_tree() != null:
			padre_fx = get_tree().current_scene
		if padre_fx == null:
			return
		var burst: CPUParticles3D = CPUParticles3D.new()
		burst.name = "BonePileSplinterBurst"
		burst.one_shot = true
		burst.explosiveness = 0.92
		burst.amount = 14
		burst.lifetime = 0.55
		burst.direction = Vector3(0.0, 1.0, 0.0)
		burst.spread = 85.0
		burst.initial_velocity_min = 3.2
		burst.initial_velocity_max = 6.2
		burst.gravity = Vector3(0.0, -12.0, 0.0)
		var mat_ast: StandardMaterial3D = _crear_mat_pila(Color(0.90, 0.85, 0.74, 1.0), 0.80, 0.0, false)
		var malla_ast: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.10, 0.08, 0.05, 0.05, 0.34)
		malla_ast.surface_set_material(0, mat_ast)
		burst.mesh = malla_ast
		padre_fx.add_child(burst)
		burst.global_position = global_position + Vector3(0.0, 0.85, 0.0)
		burst.emitting = true
		burst.finished.connect(burst.queue_free)

	func _crear_mat_pila(color: Color, roughness_val: float = 0.88, metallic_val: float = 0.0, unshaded: bool = false) -> StandardMaterial3D:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = color
		mat.roughness = roughness_val
		mat.metallic = metallic_val
		if unshaded:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return mat

	func _registrar_malla_pila(mi: MeshInstance3D) -> MeshInstance3D:
		_mallas_pila.append(mi)
		return mi

	func _construir_geometria_pila() -> void:
		var col: CollisionShape3D = CollisionShape3D.new()
		var cil_col: CylinderShape3D = CylinderShape3D.new()
		cil_col.radius = 1.15
		cil_col.height = 1.9
		col.shape = cil_col
		col.position = Vector3(0.0, 0.95, 0.0)
		add_child(col)

		_mallas_pila.clear()
		_material_flash_pila = _crear_mat_pila(Color(1.0, 0.97, 0.92, 1.0), 0.15, 0.0, true)

		_raiz_visual_pila = Node3D.new()
		_raiz_visual_pila.name = "BonePileVisualRoot"
		add_child(_raiz_visual_pila)

		var mat_obsidiana: StandardMaterial3D = _crear_mat_pila(Color(0.15, 0.12, 0.16, 1.0), 0.86, 0.18)
		var mat_hueso: StandardMaterial3D = _crear_mat_pila(Color(0.88, 0.83, 0.72, 1.0), 0.86)
		var mat_hueso_osc: StandardMaterial3D = _crear_mat_pila(Color(0.58, 0.52, 0.44, 1.0), 0.90)
		var mat_brasa_base: StandardMaterial3D = _crear_mat_pila(Color(1.0, 0.34, 0.10, 1.0), 0.18, 0.0, true)
		var mat_ojo_ritual: StandardMaterial3D = _crear_mat_pila(Color(0.95, 0.24, 0.62, 1.0), 0.15, 0.0, true)

		# Montículo facetado de obsidiana y huesos (conservando nombre exacto BoneMoundMesh)
		var monticulo: MeshInstance3D = _registrar_malla_pila(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_pila,
				"BoneMoundMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(2.26, 2.20, 1.05, 1.02, 1.36, 0.03),
				Vector3(0.0, 0.68, 0.0),
				Vector3(0.0, 22.0, 0.0),
				mat_obsidiana
			)
		)
		_registrar_malla_pila(
			LowPolyModelFactory.agregar_malla_custom(
				monticulo,
				"BoneMoundUpperTier",
				LowPolyModelFactory.crear_prisma_trapezoidal(1.38, 1.32, 0.72, 0.68, 0.58),
				Vector3(0.0, 0.52, 0.0),
				Vector3(0.0, -24.0, 0.0),
				mat_hueso_osc
			)
		)

		# Brasas necróticas en la base
		for idx_br: int in range(4):
			var ang_br: float = float(idx_br) * (TAU / 4.0) + 0.45
			_registrar_malla_pila(
				LowPolyModelFactory.agregar_malla_custom(
					_raiz_visual_pila,
					"BoneBaseEmber_%d" % idx_br,
					LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.22, 0.28, 0.16, 0.16),
					Vector3(cos(ang_br) * 0.92, 0.12, sin(ang_br) * 0.92),
					Vector3(0.0, -rad_to_deg(ang_br), 0.0),
					mat_brasa_base
				)
			)

		# 4 arcos diagonales de costillas emergiendo del montículo (BoneRibArc_0..3)
		for idx_rib: int in range(4):
			var ang_rib: float = float(idx_rib) * (TAU / 4.0) + 0.25
			_registrar_malla_pila(
				LowPolyModelFactory.agregar_malla_custom(
					_raiz_visual_pila,
					"BoneRibArc_%d" % idx_rib,
					LowPolyModelFactory.crear_prisma_trapezoidal(0.18, 0.16, 0.10, 0.10, 1.18, -0.14),
					Vector3(cos(ang_rib) * 0.72, 0.74, sin(ang_rib) * 0.72),
					Vector3(sin(ang_rib) * -28.0, -rad_to_deg(ang_rib), cos(ang_rib) * 28.0),
					mat_hueso
				)
			)

		# 5 estacas/fémures cruzados en diagonal (BoneStake_0..4)
		for idx_st: int in range(5):
			var ang_st: float = float(idx_st) * (TAU / 5.0) + 0.62
			_registrar_malla_pila(
				LowPolyModelFactory.agregar_malla_custom(
					_raiz_visual_pila,
					"BoneStake_%d" % idx_st,
					LowPolyModelFactory.crear_hoja_biselada(0.14, 0.08, 0.12, 0.74, 0.28),
					Vector3(cos(ang_st) * 0.88, 0.44, sin(ang_st) * 0.88),
					Vector3(sin(ang_st) * 34.0, -rad_to_deg(ang_st), -cos(ang_st) * 34.0),
					mat_hueso if idx_st % 2 == 0 else mat_hueso_osc
				)
			)

		# Cráneo ritual facetado en la cima (conservando nombre exacto BonePileBeaconSkullMesh)
		_malla_calavera_cima = _registrar_malla_pila(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_pila,
				"BonePileBeaconSkullMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.42, 0.44, 0.56, 0.58, 0.48, -0.04),
				Vector3(0.0, 1.72, 0.0),
				Vector3.ZERO,
				mat_hueso
			)
		)
		_registrar_malla_pila(
			LowPolyModelFactory.agregar_malla_custom(
				_malla_calavera_cima,
				"BeaconSkullJaw",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.32, 0.34, 0.38, 0.38, 0.18),
				Vector3(0.0, -0.26, -0.06),
				Vector3.ZERO,
				mat_hueso_osc
			)
		)
		for sx_o: float in [-1.0, 1.0]:
			var s_lbl: String = "L" if sx_o < 0.0 else "R"
			_registrar_malla_pila(
				LowPolyModelFactory.agregar_malla_custom(
					_malla_calavera_cima,
					"BeaconSkullEye_%s" % s_lbl,
					LowPolyModelFactory.crear_prisma_trapezoidal(0.11, 0.06, 0.09, 0.06, 0.10),
					Vector3(sx_o * 0.14, 0.02, -0.28),
					Vector3.ZERO,
					mat_ojo_ritual if sx_o < 0.0 else mat_brasa_base
				)
			)
			_registrar_malla_pila(
				LowPolyModelFactory.agregar_malla_custom(
					_malla_calavera_cima,
					"BeaconSkullHorn_%s" % s_lbl,
					LowPolyModelFactory.crear_hoja_biselada(0.11, 0.05, 0.09, 0.14, 0.18),
					Vector3(sx_o * 0.24, 0.22, 0.08),
					Vector3(24.0, 0.0, sx_o * -32.0),
					mat_obsidiana
				)
			)

		# Partículas ascendentes ceniza-carmesí (BonePileAuraParticles)
		_particulas_aura_pila = CPUParticles3D.new()
		_particulas_aura_pila.name = "BonePileAuraParticles"
		_particulas_aura_pila.amount = 10
		_particulas_aura_pila.lifetime = 1.0
		_particulas_aura_pila.local_coords = true
		_particulas_aura_pila.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_particulas_aura_pila.emission_box_extents = Vector3(0.55, 0.25, 0.55)
		_particulas_aura_pila.direction = Vector3(0.0, 1.0, 0.0)
		_particulas_aura_pila.spread = 22.0
		_particulas_aura_pila.initial_velocity_min = 0.55
		_particulas_aura_pila.initial_velocity_max = 1.15
		_particulas_aura_pila.gravity = Vector3(0.0, 0.30, 0.0)
		var mat_chispa_pila: StandardMaterial3D = _crear_mat_pila(Color(0.98, 0.26, 0.22, 1.0), 0.15, 0.0, true)
		var mesh_pila_p: BoxMesh = BoxMesh.new()
		mesh_pila_p.size = Vector3(0.08, 0.11, 0.08)
		mesh_pila_p.material = mat_chispa_pila
		_particulas_aura_pila.mesh = mesh_pila_p
		_particulas_aura_pila.position = Vector3(0.0, 1.05, 0.0)
		_particulas_aura_pila.emitting = true
		_raiz_visual_pila.add_child(_particulas_aura_pila)


var es_resistente_al_calor: bool = false
var rol_esqueleto: String = "MELEE_ESPADA"
var multiplicador_dificultad_aplicado: float = 1.0
var pila_huesos_asignada: BonePileStructure = null

var wyrm_en_acometida_melee: bool = false

var _rol_esqueleto_asignado: bool = false
var _temporizador_chequeo_ingeniero: float = ESQUELETO_INTERVALO_CHEQUEO_INGENIERO
var _cooldown_proyectil_volcan: float = 1.2
var _direccion_strafe: float = 1.0

var _altura_suelo_wyrm: float = 0.0
var _temporizador_modo_wyrm: float = WYRM_INTERVALO_ESCUPIR_LAVA
var _tiempo_ondulacion_wyrm: float = 0.0

var _temporizador_soporte_reaper: float = REAPER_INTERVALO_SOPORTE_OSCURO
var _cooldown_teletransporte_reaper: float = REAPER_COOLDOWN_TELETRANSPORTE
var _nodo_corona_ingeniero: MeshInstance3D = null
var _silueta_volcan_construida: bool = false

var _rig_volcan_root: Node3D = null
var _rig_cuerpo_pivot: Node3D = null
var _rig_cabeza_pivot: Node3D = null
var _rig_brazo_der_pivot: Node3D = null
var _rig_brazo_izq_pivot: Node3D = null
var _rig_pierna_der_pivot: Node3D = null
var _rig_pierna_izq_pivot: Node3D = null
var _rig_alas_wyrm_izq: Node3D = null
var _rig_alas_wyrm_der: Node3D = null
var _rig_cola_wyrm: Node3D = null
var _patas_cangrejo_izq: Array[Node3D] = []
var _patas_cangrejo_der: Array[Node3D] = []
var _socket_arma_der: Node3D = null
var _socket_arma_izq: Node3D = null
var _fase_anim_volcan: float = 0.0
var _altura_base_cuerpo_rig: float = 0.78
var _nodo_mochila_esqueleto: Node3D = null
var _nodo_carcaj_esqueleto: Node3D = null
var _nodo_escudo_esqueleto: Node3D = null
var _nodo_arma_esqueleto_wrapper: Node3D = null
var _nodo_cola_wyrm_seg1: Node3D = null
var _nodo_cola_wyrm_seg2: Node3D = null
var _nodo_mandibula_wyrm: Node3D = null
var _paneles_capa_reaper: Array[Node3D] = []


func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:
	multiplicador_dificultad_aplicado = maxf(0.1, multiplicador_dificultad)
	super.inicializar_con_stats(nuevas_stats, multiplicador_dificultad)
	_configurar_parametros_iniciales_volcan()


func _ready() -> void:
	super._ready()
	_altura_suelo_wyrm = global_position.y
	if (get_instance_id() % 2) == 0:
		_direccion_strafe = -1.0
	_configurar_parametros_iniciales_volcan()
	_construir_silueta_volcan()
	if enemy_id == "wyrm_magma":
		global_position.y = _altura_suelo_wyrm + WYRM_ALTURA_LEVITACION_M


func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:
	super.establecer_posicion_spawn(posicion_mundo)
	_altura_suelo_wyrm = posicion_mundo.y
	if enemy_id == "wyrm_magma":
		global_position.y = _altura_suelo_wyrm + WYRM_ALTURA_LEVITACION_M


func es_inmune_a_lava() -> bool:
	return es_resistente_al_calor


func obtener_velocidad_efectiva() -> float:
	var vel_efectiva: float = super.obtener_velocidad_efectiva()
	if enemy_id == "wyrm_magma" and wyrm_en_acometida_melee:
		return vel_efectiva * WYRM_MULTIPLICADOR_ACOMETIDA
	return vel_efectiva


func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:
	var vivo_antes: bool = not esta_muerto
	super.recibir_dano(cantidad, tipo_ataque, atacante)

	# Reacción táctica de The Reaper al recibir daño si su teletransporte está disponible
	if vivo_antes and not esta_muerto and enemy_id == "the_reaper" and cantidad > 0.0:
		if _cooldown_teletransporte_reaper <= 0.0 and estado_ia != EstadoIA.ATURDIDO and estado_ia != EstadoIA.AGARRADO:
			var jugador: Node3D = _obtener_jugador_detectable()
			if jugador != null:
				teletransportar_humo_negro_hacia_jugador(jugador)


func _obtener_sfx_ataque_enemigo() -> String:
	match enemy_id:
		"cangrejo_magma":
			return "volcano_crab_attack"
		"esqueletos_reanimados":
			return "volcano_skeleton_attack"
		"wyrm_magma":
			return "volcano_wyrm_attack"
		"the_reaper":
			return "volcano_reaper_scythe"
		_:
			return ""


func _obtener_sfx_muerte_enemigo() -> String:
	match enemy_id:
		"cangrejo_magma":
			return "volcano_crab_death"
		"esqueletos_reanimados":
			return "volcano_skeleton_death"
		"wyrm_magma":
			return "volcano_wyrm_death"
		"the_reaper":
			return "volcano_reaper_death"
		_:
			return ""


func _procesar_comportamiento_especial(delta: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	if enemy_id == "wyrm_magma":
		_mantener_levitacion_wyrm(delta)

	if estado_ia == EstadoIA.ATURDIDO:
		_animar_rig_volcan(delta)
		return

	match enemy_id:
		"cangrejo_magma":
			_procesar_persecucion_implacable_cangrejo()
		"esqueletos_reanimados":
			_procesar_especial_esqueleto(delta)
		"wyrm_magma":
			_procesar_especial_wyrm_magma(delta)
		"the_reaper":
			_procesar_especial_reaper(delta)

	_animar_rig_volcan(delta)


func _procesar_estado_persecucion(delta: float) -> void:
	if tiempo_orden_campeon_restante > 0.0:
		super._procesar_estado_persecucion(delta)
		return

	match enemy_id:
		"esqueletos_reanimados":
			if rol_esqueleto == "TIRADOR_HUESOS" or rol_esqueleto == "TIRADOR_HUESO":
				_procesar_posicionamiento_tirador_esqueleto(delta)
			elif rol_esqueleto == "INGENIERO":
				_procesar_posicionamiento_ingeniero_esqueleto(delta)
			else:
				super._procesar_estado_persecucion(delta)
		"wyrm_magma":
			_procesar_persecucion_wyrm_magma(delta)
		"the_reaper":
			_procesar_persecucion_reaper(delta)
		_:
			super._procesar_estado_persecucion(delta)


# ============================================================================
# CONFIGURACIÓN INICIAL POR ESPECIE VOLCÁNICA
# ============================================================================

func _configurar_parametros_iniciales_volcan() -> void:
	match enemy_id:
		"cangrejo_magma":
			es_resistente_al_calor = true
			fijar_escala_base_visual(CANGREJO_ESCALA)
		"esqueletos_reanimados":
			es_resistente_al_calor = false
			fijar_escala_base_visual(Vector3.ONE)
			if not _rol_esqueleto_asignado:
				_rol_esqueleto_asignado = true
				var variante_cfg: String = ""
				if stats != null:
					variante_cfg = str(stats.parametros_especiales.get("variante_rol", ""))
					if variante_cfg.is_empty():
						variante_cfg = stats.rol
				if variante_cfg == "melee":
					_asignar_rol_esqueleto("MELEE_ESPADA")
				elif variante_cfg == "tirador":
					_asignar_rol_esqueleto("TIRADOR_HUESOS")
				elif variante_cfg == "ingeniero":
					_asignar_rol_esqueleto("INGENIERO")
				else:
					var rol_azar: String = "MELEE_ESPADA" if randf() < 0.50 else "TIRADOR_HUESOS"
					_asignar_rol_esqueleto(rol_azar)
		"wyrm_magma":
			es_resistente_al_calor = true
			velocidad_base = WYRM_VELOCIDAD_AGIL
			fijar_escala_base_visual(Vector3(1.25, 1.15, 1.45))
		"the_reaper":
			es_resistente_al_calor = true
			fijar_escala_base_visual(Vector3(1.15, 1.40, 1.15))


func _asignar_rol_esqueleto(nuevo_rol: String) -> void:
	rol_esqueleto = "TIRADOR_HUESOS" if nuevo_rol == "TIRADOR_HUESO" else nuevo_rol
	if stats != null:
		match rol_esqueleto:
			"MELEE_ESPADA":
				stats.parametros_especiales["usa_proyectiles"] = false
				stats.parametros_especiales["variante_rol"] = "melee"
			"TIRADOR_HUESOS":
				stats.parametros_especiales["usa_proyectiles"] = true
				stats.parametros_especiales["variante_rol"] = "tirador"
			"INGENIERO":
				stats.parametros_especiales["usa_proyectiles"] = false
				stats.parametros_especiales["variante_rol"] = "ingeniero"
				stats.parametros_especiales["otorga_resistencia_aliados"] = true
	_actualizar_equipamiento_esqueleto_segun_rol()


# ============================================================================
# 1. CANGREJO DE MAGMA: ACORAZADO DE PERFIL BAJO E INMUNE AL CALOR
# ============================================================================

func _procesar_persecucion_implacable_cangrejo() -> void:
	if estado_ia != EstadoIA.PATRULLA or tiempo_sin_rastro > 0.0:
		return
	var jugador: Node3D = _obtener_nodo_jugador()
	if _jugador_es_visible(jugador):
		if global_position.distance_squared_to(jugador.global_position) <= CANGREJO_RADIO_DETECCION_CALDERA * CANGREJO_RADIO_DETECCION_CALDERA:
			estado_ia = EstadoIA.PERSECUCION


# ============================================================================
# 2. ESQUELETOS REANIMADOS: ESPADACHÍN / TIRADOR Y PILA DE HUESOS (160 HP)
# ============================================================================

func _procesar_especial_esqueleto(delta: float) -> void:
	if _cooldown_proyectil_volcan > 0.0:
		_cooldown_proyectil_volcan = maxf(0.0, _cooldown_proyectil_volcan - delta)

	# Evasión activa de lava y salto táctico a plataformas
	if detecta_peligro_lava_adelante():
		var plataforma_cercana: Node3D = _buscar_plataforma_lava_cercana(4.8)
		if plataforma_cercana != null and is_on_floor():
			var dir_plat: Vector3 = (plataforma_cercana.global_position - global_position)
			dir_plat.y = 0.0
			if dir_plat.length_squared() > 0.01:
				dir_plat = dir_plat.normalized()
				velocity.x = dir_plat.x * 5.2
				velocity.z = dir_plat.z * 5.2
				velocity.y = 6.4
		else:
			var dir_borde: Vector3 = -global_transform.basis.z.rotated(Vector3.UP, deg_to_rad(115.0 * _signo_giro_preferido))
			velocity.x = dir_borde.x * 3.6
			velocity.z = dir_borde.z * 3.6
			if _cooldown_proyectil_volcan <= 0.0:
				var jugador: Node3D = _obtener_jugador_detectable()
				if jugador != null:
					_lanzar_hueso_proyectil(jugador)
					_cooldown_proyectil_volcan = ESQUELETO_INTERVALO_TIRO_HUESO

	_temporizador_chequeo_ingeniero -= delta
	if _temporizador_chequeo_ingeniero <= 0.0:
		_temporizador_chequeo_ingeniero = ESQUELETO_INTERVALO_CHEQUEO_INGENIERO
		_verificar_transformacion_ingeniero_y_pila()


func _buscar_plataforma_lava_cercana(radio_max: float) -> Node3D:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	var radio_sq: float = radio_max * radio_max
	for grupo_plat: StringName in [&"lava_platforms", &"falling_platforms"]:
		for nodo: Node in arbol.get_nodes_in_group(grupo_plat):
			if nodo is Node3D and is_instance_valid(nodo):
				var n3d: Node3D = nodo as Node3D
				if global_position.distance_squared_to(n3d.global_position) <= radio_sq:
					return n3d
	return null


func _verificar_transformacion_ingeniero_y_pila() -> BonePileStructure:
	if rol_esqueleto == "INGENIERO" or esta_muerto:
		return null

	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var pilas_activas: int = 0
	for nodo_pila: Node in arbol.get_nodes_in_group(GRUPO_PILAS_HUESOS):
		if nodo_pila != null and is_instance_valid(nodo_pila) and not nodo_pila.is_queued_for_deletion():
			if not (nodo_pila.has_method("esta_muerto_enemigo") and bool(nodo_pila.call("esta_muerto_enemigo"))):
				pilas_activas += 1

	if pilas_activas >= ESQUELETO_MAX_PILAS_ACTIVAS_MAPA:
		return null

	var radio_sq: float = ESQUELETO_RADIO_GRUPO_INGENIERO * ESQUELETO_RADIO_GRUPO_INGENIERO
	var esqueletos_en_radio: Array[VolcanoEnemies] = []
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if not (nodo is VolcanoEnemies) or not is_instance_valid(nodo):
			continue
		var otro_esq: VolcanoEnemies = nodo
		if otro_esq.enemy_id != "esqueletos_reanimados" or otro_esq.esta_muerto:
			continue
		if global_position.distance_squared_to(otro_esq.global_position) <= radio_sq:
			if otro_esq.rol_esqueleto == "INGENIERO":
				return null
			esqueletos_en_radio.append(otro_esq)

	if esqueletos_en_radio.size() < ESQUELETO_MINIMO_PARA_INGENIERO:
		return null

	_asignar_rol_esqueleto("INGENIERO")
	return _construir_pila_huesos_destructible()


func _construir_pila_huesos_destructible() -> BonePileStructure:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var padre_destino: Node = get_parent()
	if padre_destino == null:
		padre_destino = arbol.current_scene if arbol.current_scene != null else arbol.root
	if padre_destino == null:
		return null

	var pila: BonePileStructure = BonePileStructure.new()
	pila.name = "BonePile_%d" % get_instance_id()
	pila.configurar_pila(multiplicador_dificultad_aplicado)
	padre_destino.add_child(pila)

	var frente: Vector3 = -global_transform.basis.z
	frente.y = 0.0
	if frente.length_squared() < 0.001:
		frente = Vector3.FORWARD
	else:
		frente = frente.normalized()

	var pos_pila: Vector3 = global_position + frente * 1.5
	pos_pila.x = clampf(pos_pila.x, -36.0, 36.0)
	pos_pila.z = clampf(pos_pila.z, -36.0, 36.0)
	pos_pila.y = global_position.y
	pila.global_position = pos_pila

	pila_huesos_asignada = pila
	AudioManager.reproducir_sfx_3d("volcano_skeleton_build_pile", pos_pila)
	return pila


func _procesar_posicionamiento_tirador_esqueleto(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()
		return

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_xz: float = hacia_jugador.length()
	if dist_xz <= 0.001:
		return

	var dir_xz: Vector3 = hacia_jugador / dist_xz
	_orientar_hacia_direccion(dir_xz, delta * 8.5)
	var vel_mov: float = obtener_velocidad_efectiva()

	if dist_xz < ESQUELETO_DISTANCIA_TIRO_MIN:
		aplicar_movimiento_con_evasion(-dir_xz, vel_mov * 0.90, delta)
	elif dist_xz > ESQUELETO_DISTANCIA_TIRO_MAX:
		aplicar_movimiento_con_evasion(dir_xz, vel_mov, delta)
	else:
		var tangente: Vector3 = Vector3(-dir_xz.z, 0.0, dir_xz.x) * _direccion_strafe
		aplicar_movimiento_con_evasion(tangente, vel_mov * 0.50, delta)

	if _cooldown_proyectil_volcan <= 0.0 and dist_xz <= ESQUELETO_DISTANCIA_TIRO_MAX + 3.0:
		_lanzar_hueso_proyectil(jugador)
		_cooldown_proyectil_volcan = ESQUELETO_INTERVALO_TIRO_HUESO


func _procesar_posicionamiento_ingeniero_esqueleto(delta: float) -> void:
	if pila_huesos_asignada != null and is_instance_valid(pila_huesos_asignada) and not pila_huesos_asignada.esta_muerto_enemigo():
		var jugador: Node3D = _obtener_jugador_detectable()
		if jugador != null and global_position.distance_squared_to(jugador.global_position) <= 16.0:
			super._procesar_estado_persecucion(delta)
			return

		var hacia_pila: Vector3 = pila_huesos_asignada.global_position - global_position
		hacia_pila.y = 0.0
		if hacia_pila.length() > 3.2:
			var dir_pila: Vector3 = hacia_pila.normalized()
			var vel_ing: float = obtener_velocidad_efectiva()
			aplicar_movimiento_con_evasion(dir_pila, vel_ing, delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		return

	super._procesar_estado_persecucion(delta)


func _lanzar_hueso_proyectil(jugador: Node3D) -> BoneProjectile:
	var contenedor: Node = _obtener_contenedor_proyectiles()
	if contenedor == null or jugador == null:
		return null

	var origen: Vector3 = global_position + Vector3(0.0, 1.25, 0.0)
	var destino: Vector3 = jugador.global_position + Vector3(0.0, 1.0, 0.0)
	var dir_tiro: Vector3 = (destino - origen).normalized()

	var hueso: BoneProjectile = BoneProjectile.new()
	hueso.direccion_vuelo = dir_tiro
	hueso.velocidad_lineal = ESQUELETO_VELOCIDAD_HUESO
	hueso.dano_impacto = obtener_dano_efectivo()
	hueso.emisor = self

	contenedor.add_child(hueso)
	hueso.global_position = origen + dir_tiro * 0.65
	AudioManager.reproducir_sfx_3d("volcano_skeleton_bone_throw", origen)
	return hueso


# ============================================================================
# 3. WYRM DE MAGMA: LEVITACIÓN A 1.4 m, BOLAS DE LAVA Y ACOMETIDAS PESADAS
# ============================================================================

func _mantener_levitacion_wyrm(delta: float) -> void:
	_tiempo_ondulacion_wyrm += delta * 5.0
	var altura_objetivo: float = _altura_suelo_wyrm + WYRM_ALTURA_LEVITACION_M
	var diff_y: float = altura_objetivo - global_position.y
	if absf(diff_y) > 0.04:
		velocity.y = clampf(diff_y * 9.0, -12.0, 12.0)
	else:
		global_position.y = altura_objetivo
		velocity.y = 0.0

	if raiz_visual != null:
		raiz_visual.position.y = sin(_tiempo_ondulacion_wyrm) * 0.10


func _procesar_especial_wyrm_magma(delta: float) -> void:
	if _cooldown_proyectil_volcan > 0.0:
		_cooldown_proyectil_volcan = maxf(0.0, _cooldown_proyectil_volcan - delta)

	_temporizador_modo_wyrm -= delta
	if _temporizador_modo_wyrm <= 0.0:
		wyrm_en_acometida_melee = not wyrm_en_acometida_melee
		_temporizador_modo_wyrm = WYRM_DURACION_ACOMETIDA_MELEE if wyrm_en_acometida_melee else WYRM_INTERVALO_ESCUPIR_LAVA


func _procesar_persecucion_wyrm_magma(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()
		return

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_xz: float = hacia_jugador.length()
	if dist_xz > 0.001:
		_orientar_hacia_direccion(hacia_jugador / dist_xz, delta * 9.0)

	if not wyrm_en_acometida_melee and dist_xz >= 4.2 and _cooldown_proyectil_volcan <= 0.0:
		escupir_bola_lava_wyrm(Vector3(jugador.global_position.x, _altura_suelo_wyrm, jugador.global_position.z))
		_cooldown_proyectil_volcan = WYRM_INTERVALO_ESCUPIR_LAVA
		wyrm_en_acometida_melee = true
		_temporizador_modo_wyrm = WYRM_DURACION_ACOMETIDA_MELEE
		return

	super._procesar_estado_persecucion(delta)


func escupir_bola_lava_wyrm(destino_suelo: Vector3) -> WyrmLavaBallProjectile:
	var contenedor: Node = _obtener_contenedor_proyectiles()
	if contenedor == null:
		return null

	var origen: Vector3 = global_position + Vector3(0.0, 0.65, 0.0)
	var bola: WyrmLavaBallProjectile = WyrmLavaBallProjectile.new()
	bola.name = "WyrmLavaBall_%d" % get_instance_id()
	bola.posicion_origen = origen
	bola.posicion_destino = destino_suelo
	bola.dano_impacto = obtener_dano_efectivo()
	bola.emisor = self

	contenedor.add_child(bola)
	bola.global_position = origen
	AudioManager.reproducir_sfx_3d("volcano_wyrm_spit", origen)
	return bola


# ============================================================================
# 4. THE REAPER: SOPORTE OSCURO, CALAVERAS EXPLOSIVAS Y HUMO NEGRO + GUADAÑA
# ============================================================================

func _procesar_especial_reaper(delta: float) -> void:
	# Levitación persistente sobre magma y suelo
	global_position.y = maxf(global_position.y, 0.38)

	if _cooldown_proyectil_volcan > 0.0:
		_cooldown_proyectil_volcan = maxf(0.0, _cooldown_proyectil_volcan - delta)

	if _cooldown_teletransporte_reaper > 0.0:
		_cooldown_teletransporte_reaper = maxf(0.0, _cooldown_teletransporte_reaper - delta)

	# Evasión de lava profunda: teletransporte directo a tierra firme junto al jugador
	if detecta_peligro_lava_adelante() and _cooldown_teletransporte_reaper <= 2.0:
		var jugador: Node3D = _obtener_jugador_detectable()
		if jugador != null:
			teletransportar_humo_negro_hacia_jugador(jugador)

	_temporizador_soporte_reaper -= delta
	if _temporizador_soporte_reaper <= 0.0:
		_temporizador_soporte_reaper = REAPER_INTERVALO_SOPORTE_OSCURO
		_emitir_soporte_oscuro_reaper()


func _procesar_persecucion_reaper(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()
		return

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_xz: float = hacia_jugador.length()
	if dist_xz > 0.001:
		_orientar_hacia_direccion(hacia_jugador / dist_xz, delta * 9.0)

	# Teletransporte en humo negro cada 8.0 s o cuando el jugador se acerca y el cooldown está listo
	if _cooldown_teletransporte_reaper <= 0.0:
		teletransportar_humo_negro_hacia_jugador(jugador)
		return

	# Calaveras explosivas a distancia (> 5.5 m)
	if dist_xz > REAPER_DISTANCIA_MIN_CALAVERA and _cooldown_proyectil_volcan <= 0.0:
		lanzar_calavera_explosiva_reaper(jugador.global_position)
		_cooldown_proyectil_volcan = REAPER_INTERVALO_CALAVERA
		return

	super._procesar_estado_persecucion(delta)


func _emitir_soporte_oscuro_reaper() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = REAPER_RADIO_SOPORTE_M * REAPER_RADIO_SOPORTE_M
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var aliado_3d: Node3D = nodo
		if global_position.distance_squared_to(aliado_3d.global_position) <= radio_sq:
			if aliado_3d.has_method("aplicar_buff_aliado"):
				aliado_3d.call("aplicar_buff_aliado", REAPER_BONUS_SOPORTE_PCT, REAPER_DURACION_SOPORTE_S)

	AudioManager.reproducir_sfx_3d("volcano_reaper_buff", global_position)


func lanzar_calavera_explosiva_reaper(objetivo_mundo: Vector3) -> ExplosiveSkullProjectile:
	var contenedor: Node = _obtener_contenedor_proyectiles()
	if contenedor == null:
		return null

	var origen: Vector3 = global_position + Vector3(0.0, 1.45, 0.0)
	var destino: Vector3 = objetivo_mundo + Vector3(0.0, 0.9, 0.0)
	var dir_vuelo: Vector3 = destino - origen
	if dir_vuelo.length_squared() < 0.001:
		dir_vuelo = -global_transform.basis.z
	dir_vuelo = dir_vuelo.normalized()

	var calavera: ExplosiveSkullProjectile = ExplosiveSkullProjectile.new()
	calavera.name = "ReaperExplosiveSkull_%d" % get_instance_id()
	calavera.direccion_vuelo = dir_vuelo
	calavera.velocidad_lineal = REAPER_VELOCIDAD_CALAVERA
	calavera.dano_explosion = obtener_dano_efectivo()
	calavera.radio_explosion = REAPER_RADIO_EXPLOSION_CALAVERA
	calavera.distancia_maxima = maxf(4.0, origen.distance_to(destino))
	calavera.emisor = self

	contenedor.add_child(calavera)
	calavera.global_position = origen + dir_vuelo * 0.70
	AudioManager.reproducir_sfx_3d("volcano_reaper_skull_throw", origen)
	return calavera


func teletransportar_humo_negro_hacia_jugador(jugador: Node3D) -> BlackSmokeVFX:
	if jugador == null or not is_instance_valid(jugador):
		return null

	_cooldown_teletransporte_reaper = REAPER_COOLDOWN_TELETRANSPORTE
	var humo_origen: BlackSmokeVFX = _crear_vfx_humo_negro(global_position)

	var frente_jugador: Vector3 = -jugador.global_transform.basis.z
	frente_jugador.y = 0.0
	if frente_jugador.length_squared() < 0.001:
		frente_jugador = Vector3.FORWARD
	else:
		frente_jugador = frente_jugador.normalized()

	var derecha_jugador: Vector3 = Vector3(-frente_jugador.z, 0.0, frente_jugador.x)
	var offset_detras_o_costado: Vector3 = (-frente_jugador * 1.9) + (derecha_jugador * _direccion_strafe * 1.1)
	var destino_tp: Vector3 = jugador.global_position + offset_detras_o_costado
	destino_tp.x = clampf(destino_tp.x, -35.0, 35.0)
	destino_tp.z = clampf(destino_tp.z, -35.0, 35.0)
	destino_tp.y = jugador.global_position.y

	global_position = destino_tp
	_crear_vfx_humo_negro(destino_tp)
	AudioManager.reproducir_sfx_3d("volcano_reaper_teleport", destino_tp)

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_post_tp: float = hacia_jugador.length()
	if dist_post_tp > 0.001:
		_orientar_hacia_direccion(hacia_jugador / dist_post_tp, 1.0)

	# Si tras teletransportarse está a corta distancia (< 3.8 m), ejecuta tajo pesado con ventana de parry (0.35 s)
	if dist_post_tp < REAPER_ALCANCE_TAJO_GUADANA:
		_iniciar_preparacion_ataque_parry()

	return humo_origen


func _crear_vfx_humo_negro(posicion_mundo: Vector3) -> BlackSmokeVFX:
	var contenedor: Node = _obtener_contenedor_proyectiles()
	if contenedor == null:
		return null
	var humo: BlackSmokeVFX = BlackSmokeVFX.new()
	humo.name = "ReaperBlackSmokeVFX"
	contenedor.add_child(humo)
	humo.global_position = posicion_mundo
	return humo


func _obtener_contenedor_proyectiles() -> Node:
	var arbol: SceneTree = get_tree()
	if arbol != null:
		if arbol.current_scene != null:
			return arbol.current_scene
		if arbol.root != null:
			return arbol.root
	return get_parent()


# ============================================================================
# RIGS FACETADOS ARTICULADOS DEL VOLCÁN (FASE 16.1, TEXTURE_FILTER_NEAREST)
# ============================================================================

func _crear_pivote_volcan(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var piv: Node3D = Node3D.new()
	piv.name = nombre
	piv.position = pos
	padre.add_child(piv)
	return piv


func _agregar_trap_volcan(
	padre: Node3D,
	nombre: String,
	w_inf: float,
	d_inf: float,
	w_sup: float,
	d_sup: float,
	alto: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material,
	offset_z_sup: float = 0.0
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(w_inf, d_inf, w_sup, d_sup, alto, offset_z_sup)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_hoja_volcan(
	padre: Node3D,
	nombre: String,
	w_base: float,
	w_punta: float,
	grosor: float,
	largo_cuerpo: float,
	largo_punta: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(w_base, w_punta, grosor, largo_cuerpo, largo_punta)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_box_volcan(
	padre: Node3D,
	nombre: String,
	tamano: Vector3,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tamano
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


func _construir_silueta_volcan() -> void:
	if _silueta_volcan_construida or raiz_visual == null:
		return
	_silueta_volcan_construida = true

	_patas_cangrejo_izq.clear()
	_patas_cangrejo_der.clear()
	_paneles_capa_reaper.clear()

	if malla_cuerpo != null:
		malla_cuerpo.visible = false

	_rig_volcan_root = Node3D.new()
	_rig_volcan_root.name = "VolcanoRigRoot"
	_rig_volcan_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_volcan_root)

	match enemy_id:
		"cangrejo_magma":
			_construir_rig_cangrejo_magma()
		"esqueletos_reanimados":
			_construir_rig_esqueleto_reanimado()
		"wyrm_magma":
			_construir_rig_wyrm_magma()
		"the_reaper":
			_construir_rig_the_reaper()
		_:
			_construir_rig_cangrejo_magma()

	registrar_mallas_feedback_dano(_rig_volcan_root)
	_animar_rig_volcan(0.0)


func _construir_rig_cangrejo_magma() -> void:
	fijar_escala_base_visual(CANGREJO_ESCALA)
	var mat_obsidiana: StandardMaterial3D = _crear_material_volcan(Color(0.16, 0.13, 0.15, 1.0), 0.72, false)
	var mat_basalto: StandardMaterial3D = _crear_material_volcan(Color(0.26, 0.20, 0.21, 1.0), 0.80, false)
	var mat_magma_fisura: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.42, 0.08, 1.0), 0.16, true)
	var mat_ambar_ojo: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.80, 0.16, 1.0), 0.14, true)
	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_obsidiana

	# Cuerpo / Caparazón acorazado hexagonal-trapezoidal (pies en y = 0.0)
	_altura_base_cuerpo_rig = 0.50
	_rig_cuerpo_pivot = _crear_pivote_volcan(_rig_volcan_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_volcan(_rig_cuerpo_pivot, "MagmaCrabUnderbelly", 0.92, 0.78, 1.12, 0.94, 0.24, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, mat_basalto)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "MagmaCrabCarapaceMesh", 1.24, 1.06, 0.86, 0.76, 0.46, Vector3(0.0, 0.34, 0.04), Vector3(6.0, 0.0, 0.0), mat_obsidiana, 0.04)
	# Placas dorsales diagonales y 3 fisuras incandescentes naranja-oro
	_agregar_trap_volcan(_rig_cuerpo_pivot, "CrabDorsalPlateL", 0.42, 0.64, 0.28, 0.46, 0.18, Vector3(-0.34, 0.56, 0.06), Vector3(10.0, 0.0, 22.0), mat_basalto)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "CrabDorsalPlateR", 0.42, 0.64, 0.28, 0.46, 0.18, Vector3(0.34, 0.56, 0.06), Vector3(10.0, 0.0, -22.0), mat_basalto)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "CrabMagmaFissureCenter", 0.14, 0.72, 0.08, 0.58, 0.10, Vector3(0.0, 0.58, 0.04), Vector3(6.0, 0.0, 0.0), mat_magma_fisura)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "CrabMagmaFissureL", 0.10, 0.56, 0.06, 0.42, 0.08, Vector3(-0.36, 0.48, 0.02), Vector3(8.0, 18.0, 26.0), mat_magma_fisura)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "CrabMagmaFissureR", 0.10, 0.56, 0.06, 0.42, 0.08, Vector3(0.36, 0.48, 0.02), Vector3(8.0, -18.0, -26.0), mat_magma_fisura)

	# Cabeza frontal con 2 ojos ámbar en pedúnculos cortos y quelíceros triangulares
	_rig_cabeza_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.20, -0.50))
	_agregar_trap_volcan(_rig_cabeza_pivot, "CrabFrontArmor", 0.64, 0.22, 0.54, 0.18, 0.22, Vector3(0.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0), mat_obsidiana)
	for sx_e: float in [-1.0, 1.0]:
		var s_l: String = "L" if sx_e < 0.0 else "R"
		_agregar_trap_volcan(_rig_cabeza_pivot, "CrabEyeStalk_%s" % s_l, 0.06, 0.06, 0.05, 0.05, 0.16, Vector3(sx_e * 0.20, 0.16, -0.06), Vector3(-16.0, 0.0, sx_e * -12.0), mat_basalto)
		_agregar_box_volcan(_rig_cabeza_pivot, "CrabEye_%s" % s_l, Vector3(0.095, 0.085, 0.085), Vector3(sx_e * 0.22, 0.24, -0.10), Vector3.ZERO, mat_ambar_ojo)
		_agregar_hoja_volcan(_rig_cabeza_pivot, "CrabMandible_%s" % s_l, 0.11, 0.04, 0.08, 0.10, 0.16, Vector3(sx_e * 0.12, -0.08, -0.12), Vector3(-108.0, sx_e * -18.0, 0.0), mat_magma_fisura)

	# Brazos con pinzas masivas asimétricas (conservando nombres MagmaCrabPincerL / MagmaCrabPincerR)
	_rig_brazo_izq_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.58, 0.12, -0.34))
	_rig_brazo_der_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.58, 0.12, -0.34))
	for piv_p: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var es_der: bool = (piv_p == _rig_brazo_der_pivot)
		var sx: float = 1.0 if es_der else -1.0
		var esc_pinza: float = 1.18 if es_der else 0.94
		var nombre_pinza: String = "MagmaCrabPincerR" if es_der else "MagmaCrabPincerL"
		_agregar_trap_volcan(piv_p, "CrabArmSeg_%s" % ("R" if es_der else "L"), 0.20, 0.22, 0.18, 0.20, 0.34, Vector3(sx * 0.08, -0.02, -0.18), Vector3(-84.0, sx * -20.0, 0.0), mat_basalto)
		var pinza_m: MeshInstance3D = _agregar_trap_volcan(
			piv_p,
			nombre_pinza,
			0.34 * esc_pinza,
			0.48 * esc_pinza,
			0.26 * esc_pinza,
			0.34 * esc_pinza,
			0.28 * esc_pinza,
			Vector3(sx * 0.04, 0.0, -0.52),
			Vector3(0.0, sx * 16.0, 0.0),
			mat_obsidiana
		)
		_agregar_hoja_volcan(pinza_m, "CrabClawUpperBlade", 0.18 * esc_pinza, 0.08 * esc_pinza, 0.14 * esc_pinza, 0.18 * esc_pinza, 0.24 * esc_pinza, Vector3(-sx * 0.04, 0.06, -0.22 * esc_pinza), Vector3(-92.0, sx * -14.0, 0.0), mat_basalto)
		_agregar_hoja_volcan(pinza_m, "CrabClawMagmaEdge", 0.12 * esc_pinza, 0.05 * esc_pinza, 0.09 * esc_pinza, 0.16 * esc_pinza, 0.18 * esc_pinza, Vector3(-sx * 0.08, -0.02, -0.20 * esc_pinza), Vector3(-94.0, sx * -22.0, 0.0), mat_magma_fisura)

	# 6 patas articuladas en ángulo hacia afuera con puntas de obsidiana tocando y = 0.0
	var z_patas: Array[float] = [-0.26, 0.04, 0.34]
	for idx_l: int in range(3):
		var z_p: float = z_patas[idx_l]
		for signo_l: float in [-1.0, 1.0]:
			var lado_s: String = "L" if signo_l < 0.0 else "R"
			var piv_leg: Node3D = _crear_pivote_volcan(_rig_cuerpo_pivot, "CrabLegPivot%s_%d" % [lado_s, idx_l], Vector3(signo_l * 0.56, 0.04, z_p))
			_agregar_trap_volcan(piv_leg, "CrabLegUpper", 0.14, 0.14, 0.10, 0.10, 0.42, Vector3(signo_l * 0.18, 0.06, 0.0), Vector3(0.0, 0.0, signo_l * -64.0), mat_basalto)
			_agregar_hoja_volcan(piv_leg, "CrabLegTip", 0.12, 0.04, 0.10, 0.28, 0.28, Vector3(signo_l * 0.36, -0.02, 0.0), Vector3(0.0, 0.0, signo_l * 164.0), mat_obsidiana)
			if signo_l < 0.0:
				_patas_cangrejo_izq.append(piv_leg)
			else:
				_patas_cangrejo_der.append(piv_leg)


func _construir_rig_esqueleto_reanimado() -> void:
	fijar_escala_base_visual(Vector3.ONE)
	var mat_hueso: StandardMaterial3D = _crear_material_volcan(Color(0.88, 0.84, 0.74, 1.0), 0.86, false)
	var mat_hueso_osc: StandardMaterial3D = _crear_material_volcan(Color(0.60, 0.55, 0.47, 1.0), 0.90, false)
	var mat_hierro_ox: StandardMaterial3D = _crear_material_volcan(Color(0.34, 0.25, 0.22, 1.0), 0.56, false)
	var mat_hierro_osc: StandardMaterial3D = _crear_material_volcan(Color(0.18, 0.16, 0.20, 1.0), 0.50, false)
	var mat_tela_calc: StandardMaterial3D = _crear_material_volcan(Color(0.20, 0.13, 0.12, 1.0), 0.94, false)
	var mat_cuenca: StandardMaterial3D = _crear_material_volcan(Color(0.05, 0.04, 0.05, 1.0), 0.96, true)
	var mat_brasa_ojo: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.36, 0.08, 1.0), 0.15, true)
	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_hueso

	# Piernas óseas (pies en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_volcan(_rig_volcan_root, "LegPivotL", Vector3(-0.15, 0.78, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_volcan(_rig_volcan_root, "LegPivotR", Vector3(0.15, 0.78, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_trap_volcan(piv_p, "SkeletonFemur", 0.085, 0.085, 0.11, 0.11, 0.38, Vector3(0.0, -0.19, 0.0), Vector3.ZERO, mat_hueso)
		_agregar_trap_volcan(piv_p, "SkeletonPatella", 0.11, 0.10, 0.09, 0.09, 0.09, Vector3(0.0, -0.39, -0.02), Vector3.ZERO, mat_hueso_osc)
		_agregar_trap_volcan(piv_p, "SkeletonTibia", 0.075, 0.080, 0.095, 0.095, 0.34, Vector3(0.0, -0.58, 0.01), Vector3.ZERO, mat_hueso)
		_agregar_trap_volcan(piv_p, "SkeletonFoot", 0.14, 0.24, 0.10, 0.16, 0.08, Vector3(0.0, -0.74, -0.05), Vector3.ZERO, mat_hueso_osc)

	# Torso esquelético: pelvis, columna, 4 pares de costillas diagonales, núcleo brasa, hombreras y taparrabos
	_altura_base_cuerpo_rig = 0.78
	_rig_cuerpo_pivot = _crear_pivote_volcan(_rig_volcan_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonPelvis", 0.34, 0.24, 0.42, 0.28, 0.18, Vector3(0.0, 0.07, 0.0), Vector3.ZERO, mat_hueso_osc)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonLoinclothF", 0.24, 0.05, 0.30, 0.06, 0.40, Vector3(0.0, -0.14, -0.13), Vector3(-6.0, 0.0, 0.0), mat_tela_calc)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonLoinclothB", 0.26, 0.05, 0.32, 0.06, 0.38, Vector3(0.0, -0.12, 0.13), Vector3(8.0, 0.0, 0.0), mat_tela_calc)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonSpine", 0.12, 0.12, 0.14, 0.14, 0.62, Vector3(0.0, 0.42, 0.05), Vector3.ZERO, mat_hueso_osc)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonSternum", 0.11, 0.07, 0.14, 0.08, 0.38, Vector3(0.0, 0.50, -0.12), Vector3(-6.0, 0.0, 0.0), mat_hueso)
	_agregar_hoja_volcan(_rig_cuerpo_pivot, "SkeletonChestEmberCore", 0.14, 0.08, 0.12, 0.12, 0.14, Vector3(0.0, 0.48, -0.02), Vector3.ZERO, mat_brasa_ojo)
	for idx_r: int in range(4):
		var y_r: float = 0.34 + float(idx_r) * 0.115
		var w_r: float = 0.36 + float(idx_r) * 0.045
		for sx_r: float in [-1.0, 1.0]:
			_agregar_trap_volcan(
				_rig_cuerpo_pivot,
				"SkeletonRib_%d_%s" % [idx_r, "L" if sx_r < 0.0 else "R"],
				0.065, 0.075, 0.055, 0.065, w_r,
				Vector3(sx_r * (0.16 + float(idx_r) * 0.02), y_r, -0.02),
				Vector3(-12.0, sx_r * -18.0, sx_r * -78.0),
				mat_hueso
			)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonPauldronL", 0.24, 0.28, 0.16, 0.22, 0.16, Vector3(-0.32, 0.72, 0.0), Vector3(0.0, 0.0, 26.0), mat_hierro_ox)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "SkeletonPauldronR", 0.24, 0.28, 0.16, 0.22, 0.16, Vector3(0.32, 0.72, 0.0), Vector3(0.0, 0.0, -26.0), mat_hierro_ox)

	# Mochila de huesos atados para INGENIERO
	_nodo_mochila_esqueleto = _crear_pivote_volcan(_rig_cuerpo_pivot, "SkeletonEngineerBackpack", Vector3(0.0, 0.48, 0.22))
	_agregar_trap_volcan(_nodo_mochila_esqueleto, "BonePackWrap", 0.34, 0.18, 0.38, 0.20, 0.34, Vector3.ZERO, Vector3(-8.0, 0.0, 0.0), mat_tela_calc)
	for idx_bp: int in range(3):
		var bx: float = -0.10 + float(idx_bp) * 0.10
		_agregar_trap_volcan(_nodo_mochila_esqueleto, "PackBone_%d" % idx_bp, 0.065, 0.065, 0.055, 0.055, 0.62, Vector3(bx, 0.08, 0.06), Vector3(-10.0, 0.0, float(idx_bp - 1) * -12.0), mat_hueso)
	_nodo_mochila_esqueleto.visible = (rol_esqueleto == "INGENIERO")

	# Carcaj de huesos para TIRADOR_HUESOS
	_nodo_carcaj_esqueleto = _crear_pivote_volcan(_rig_cuerpo_pivot, "SkeletonBoneQuiver", Vector3(0.14, 0.52, 0.19))
	_agregar_trap_volcan(_nodo_carcaj_esqueleto, "QuiverBody", 0.16, 0.14, 0.20, 0.16, 0.44, Vector3.ZERO, Vector3(10.0, 0.0, -22.0), mat_tela_calc)
	_agregar_trap_volcan(_nodo_carcaj_esqueleto, "QuiverBoneA", 0.055, 0.055, 0.045, 0.045, 0.32, Vector3(0.05, 0.24, 0.02), Vector3(10.0, 0.0, -20.0), mat_hueso)
	_agregar_trap_volcan(_nodo_carcaj_esqueleto, "QuiverBoneB", 0.055, 0.055, 0.045, 0.045, 0.30, Vector3(-0.02, 0.22, -0.02), Vector3(14.0, 0.0, -28.0), mat_hueso_osc)
	_nodo_carcaj_esqueleto.visible = (rol_esqueleto == "TIRADOR_HUESOS" or rol_esqueleto == "TIRADOR_HUESO")

	# Cabeza: cráneo humanoide facetado (conservando nombre exacto SkeletonSkullMesh) + corona ingeniero
	_rig_cabeza_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.78, -0.02))
	_agregar_trap_volcan(_rig_cabeza_pivot, "SkeletonSkullMesh", 0.30, 0.32, 0.38, 0.40, 0.34, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, mat_hueso, -0.02)
	_agregar_trap_volcan(_rig_cabeza_pivot, "SkeletonJawMesh", 0.24, 0.26, 0.28, 0.30, 0.14, Vector3(0.0, 0.06, -0.04), Vector3(8.0, 0.0, 0.0), mat_hueso_osc)
	_agregar_trap_volcan(_rig_cabeza_pivot, "SkeletonTeethRow", 0.20, 0.06, 0.20, 0.06, 0.065, Vector3(0.0, 0.12, -0.17), Vector3.ZERO, mat_hueso)
	for sx_eye: float in [-1.0, 1.0]:
		var sl: String = "L" if sx_eye < 0.0 else "R"
		_agregar_box_volcan(_rig_cabeza_pivot, "SkeletonSocket_%s" % sl, Vector3(0.10, 0.09, 0.04), Vector3(sx_eye * 0.095, 0.24, -0.19), Vector3.ZERO, mat_cuenca)
		_agregar_box_volcan(_rig_cabeza_pivot, "SkeletonPupil_%s" % sl, Vector3(0.05, 0.045, 0.03), Vector3(sx_eye * 0.095, 0.24, -0.21), Vector3.ZERO, mat_brasa_ojo)

	_nodo_corona_ingeniero = _agregar_trap_volcan(
		_rig_cabeza_pivot,
		"SkeletonEngineerCrownMesh",
		0.40, 0.40, 0.46, 0.46, 0.14,
		Vector3(0.0, 0.42, 0.0),
		Vector3.ZERO,
		mat_brasa_ojo
	)
	_nodo_corona_ingeniero.visible = (rol_esqueleto == "INGENIERO")

	# Brazos óseos con sockets WeaponHandSocketL / WeaponHandSocketR
	_rig_brazo_izq_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.34, 0.68, 0.0))
	_rig_brazo_der_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.34, 0.68, 0.0))
	for piv_a: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var sx_a: float = -1.0 if piv_a == _rig_brazo_izq_pivot else 1.0
		_agregar_trap_volcan(piv_a, "SkeletonHumerus", 0.075, 0.075, 0.095, 0.095, 0.30, Vector3(sx_a * 0.02, -0.15, 0.0), Vector3.ZERO, mat_hueso)
		_agregar_trap_volcan(piv_a, "SkeletonForearm", 0.068, 0.072, 0.080, 0.080, 0.30, Vector3(sx_a * 0.03, -0.43, -0.05), Vector3(-16.0, 0.0, 0.0), mat_hueso_osc)
		_agregar_trap_volcan(piv_a, "SkeletonHand", 0.09, 0.11, 0.08, 0.09, 0.10, Vector3(sx_a * 0.03, -0.58, -0.10), Vector3.ZERO, mat_hueso)

	_socket_arma_izq = _crear_pivote_volcan(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(-0.04, -0.58, -0.11))
	_socket_arma_der = _crear_pivote_volcan(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.04, -0.58, -0.11))

	# Escudo roto de hierro oscuro en mano izquierda para MELEE_ESPADA
	_nodo_escudo_esqueleto = _crear_pivote_volcan(_socket_arma_izq, "SkeletonBrokenShieldRoot", Vector3(-0.08, 0.04, -0.08))
	_agregar_trap_volcan(_nodo_escudo_esqueleto, "BrokenShieldMain", 0.44, 0.07, 0.52, 0.08, 0.56, Vector3.ZERO, Vector3(0.0, 18.0, 6.0), mat_hierro_osc)
	_agregar_trap_volcan(_nodo_escudo_esqueleto, "BrokenShieldRim", 0.48, 0.08, 0.54, 0.09, 0.12, Vector3(0.0, 0.22, -0.02), Vector3(0.0, 18.0, 6.0), mat_hierro_ox)
	_nodo_escudo_esqueleto.visible = (rol_esqueleto == "MELEE_ESPADA")

	_actualizar_equipamiento_esqueleto_segun_rol()


func _actualizar_equipamiento_esqueleto_segun_rol() -> void:
	if _nodo_corona_ingeniero != null and is_instance_valid(_nodo_corona_ingeniero):
		_nodo_corona_ingeniero.visible = (rol_esqueleto == "INGENIERO")
	if _nodo_mochila_esqueleto != null and is_instance_valid(_nodo_mochila_esqueleto):
		_nodo_mochila_esqueleto.visible = (rol_esqueleto == "INGENIERO")
	var es_tirador: bool = (rol_esqueleto == "TIRADOR_HUESOS" or rol_esqueleto == "TIRADOR_HUESO")
	if _nodo_carcaj_esqueleto != null and is_instance_valid(_nodo_carcaj_esqueleto):
		_nodo_carcaj_esqueleto.visible = es_tirador
	if _nodo_escudo_esqueleto != null and is_instance_valid(_nodo_escudo_esqueleto):
		_nodo_escudo_esqueleto.visible = (rol_esqueleto == "MELEE_ESPADA")

	if _socket_arma_der == null or not is_instance_valid(_socket_arma_der):
		return

	if _nodo_arma_esqueleto_wrapper != null and is_instance_valid(_nodo_arma_esqueleto_wrapper):
		if _nodo_arma_esqueleto_wrapper.get_parent() == _socket_arma_der:
			_socket_arma_der.remove_child(_nodo_arma_esqueleto_wrapper)
		_nodo_arma_esqueleto_wrapper.free()
		_nodo_arma_esqueleto_wrapper = null

	_nodo_arma_esqueleto_wrapper = Node3D.new()
	_nodo_arma_esqueleto_wrapper.name = "SkeletonWeaponMesh"
	_nodo_arma_esqueleto_wrapper.position = Vector3.ZERO
	_socket_arma_der.add_child(_nodo_arma_esqueleto_wrapper)

	var tipo_arma: String = "espada_esqueleto"
	var rot_arma_deg: Vector3 = Vector3(-76.0, 0.0, 0.0)
	if es_tirador:
		tipo_arma = "hueso_arrojadizo_esqueleto"
		rot_arma_deg = Vector3(-68.0, 0.0, 0.0)
	elif rol_esqueleto == "INGENIERO":
		tipo_arma = "cetro_ingeniero_esqueleto"
		rot_arma_deg = Vector3(-22.0, 0.0, 0.0)

	var arma_det: Node3D = LowPolyModelFactory.construir_arma_enemigo_volcan(tipo_arma)
	arma_det.position = Vector3.ZERO
	arma_det.rotation_degrees = rot_arma_deg
	_nodo_arma_esqueleto_wrapper.add_child(arma_det)

	if _rig_volcan_root != null and is_instance_valid(_rig_volcan_root):
		registrar_mallas_feedback_dano(_rig_volcan_root)


func _construir_rig_wyrm_magma() -> void:
	fijar_escala_base_visual(Vector3(1.25, 1.15, 1.45))
	var mat_escamas_neg: StandardMaterial3D = _crear_material_volcan(Color(0.14, 0.11, 0.13, 1.0), 0.64, false)
	var mat_escamas_roj: StandardMaterial3D = _crear_material_volcan(Color(0.62, 0.14, 0.08, 1.0), 0.52, false)
	var mat_vientre_magma: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.44, 0.08, 1.0), 0.18, true)
	var mat_ojo_amarillo: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.90, 0.20, 1.0), 0.14, true)
	var mat_membrana: StandardMaterial3D = _crear_material_volcan(Color(0.88, 0.24, 0.08, 1.0), 0.45, false)
	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_escamas_roj

	# Torso dracónico estilizado en 2 segmentos acorazados + placas ventrales incandescentes + 4 espinas dorsales
	_altura_base_cuerpo_rig = 0.66
	_rig_cuerpo_pivot = _crear_pivote_volcan(_rig_volcan_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_volcan(_rig_cuerpo_pivot, "WyrmChestSegment", 0.56, 0.72, 0.46, 0.62, 0.52, Vector3(0.0, 0.06, -0.22), Vector3(-12.0, 0.0, 0.0), mat_escamas_neg)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "WyrmAbdomenSegment", 0.48, 0.64, 0.36, 0.52, 0.44, Vector3(0.0, -0.02, 0.32), Vector3(10.0, 0.0, 0.0), mat_escamas_roj)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "WyrmBellyPlatesFront", 0.36, 0.56, 0.28, 0.46, 0.14, Vector3(0.0, -0.18, -0.20), Vector3(-12.0, 0.0, 0.0), mat_vientre_magma)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "WyrmBellyPlatesBack", 0.28, 0.48, 0.22, 0.40, 0.12, Vector3(0.0, -0.20, 0.30), Vector3(8.0, 0.0, 0.0), mat_vientre_magma)
	for idx_sp: int in range(4):
		var z_sp: float = -0.44 + float(idx_sp) * 0.30
		_agregar_hoja_volcan(_rig_cuerpo_pivot, "WyrmDorsalSpine_%d" % idx_sp, 0.10, 0.04, 0.18, 0.14, 0.22, Vector3(0.0, 0.34 - float(idx_sp) * 0.03, z_sp), Vector3(24.0, 0.0, 0.0), mat_vientre_magma if idx_sp % 2 == 0 else mat_escamas_neg)

	# Cabeza reptiliana alargada con 2 cuernos hacia atrás, ojos amarillos y mandíbula articulada
	_rig_cabeza_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.18, -0.62))
	_agregar_trap_volcan(_rig_cabeza_pivot, "WyrmHeadUpper", 0.44, 0.66, 0.28, 0.50, 0.26, Vector3(0.0, 0.08, -0.22), Vector3(6.0, 0.0, 0.0), mat_escamas_neg, -0.08)
	for sx_h: float in [-1.0, 1.0]:
		var sl: String = "L" if sx_h < 0.0 else "R"
		_agregar_hoja_volcan(_rig_cabeza_pivot, "WyrmHorn_%s" % sl, 0.10, 0.04, 0.09, 0.22, 0.26, Vector3(sx_h * 0.18, 0.22, 0.04), Vector3(62.0, sx_h * 16.0, sx_h * -18.0), mat_escamas_roj)
		_agregar_box_volcan(_rig_cabeza_pivot, "WyrmEye_%s" % sl, Vector3(0.085, 0.065, 0.085), Vector3(sx_h * 0.18, 0.10, -0.28), Vector3.ZERO, mat_ojo_amarillo)
	_nodo_mandibula_wyrm = _crear_pivote_volcan(_rig_cabeza_pivot, "WyrmLowerJawPivot", Vector3(0.0, -0.03, 0.02))
	_agregar_trap_volcan(_nodo_mandibula_wyrm, "WyrmLowerJaw", 0.32, 0.52, 0.24, 0.44, 0.13, Vector3(0.0, -0.07, -0.24), Vector3.ZERO, mat_escamas_roj)
	_agregar_trap_volcan(_nodo_mandibula_wyrm, "WyrmFieryGullet", 0.20, 0.36, 0.16, 0.30, 0.08, Vector3(0.0, 0.0, -0.22), Vector3.ZERO, mat_vientre_magma)

	# Alas dracónicas jóvenes (WyrmWingPivotL / WyrmWingPivotR)
	_rig_alas_wyrm_izq = _crear_pivote_volcan(_rig_cuerpo_pivot, "WyrmWingPivotL", Vector3(-0.26, 0.22, -0.18))
	_rig_alas_wyrm_der = _crear_pivote_volcan(_rig_cuerpo_pivot, "WyrmWingPivotR", Vector3(0.26, 0.22, -0.18))
	for piv_w: Node3D in [_rig_alas_wyrm_izq, _rig_alas_wyrm_der]:
		var sx_w: float = -1.0 if piv_w == _rig_alas_wyrm_izq else 1.0
		_agregar_trap_volcan(piv_w, "WyrmWingBoneMain", 0.10, 0.10, 0.06, 0.06, 0.92, Vector3(sx_w * 0.42, 0.14, -0.06), Vector3(-12.0, 0.0, sx_w * -76.0), mat_escamas_neg)
		_agregar_hoja_volcan(piv_w, "WyrmWingBoneOuter", 0.08, 0.03, 0.06, 0.42, 0.34, Vector3(sx_w * 0.86, 0.22, 0.08), Vector3(14.0, 0.0, sx_w * -102.0), mat_escamas_neg)
		_agregar_trap_volcan(piv_w, "WyrmWingMembraneInner", 0.72, 0.56, 0.48, 0.38, 0.045, Vector3(sx_w * 0.46, 0.04, 0.20), Vector3(8.0, sx_w * -14.0, sx_w * 12.0), mat_membrana)
		_agregar_hoja_volcan(piv_w, "WyrmWingMembraneOuter", 0.46, 0.14, 0.04, 0.48, 0.32, Vector3(sx_w * 0.86, 0.06, 0.24), Vector3(10.0, sx_w * -18.0, sx_w * -98.0), mat_vientre_magma)

	# Cola articulada en 3 segmentos decrecientes (conservando nombre MagmaWyrmTailMesh) + punta de flecha candente
	_rig_cola_wyrm = _crear_pivote_volcan(_rig_cuerpo_pivot, "WyrmTailPivot", Vector3(0.0, -0.02, 0.58))
	_agregar_trap_volcan(_rig_cola_wyrm, "MagmaWyrmTailMesh", 0.36, 0.46, 0.26, 0.38, 0.54, Vector3(0.0, -0.02, 0.24), Vector3(84.0, 0.0, 0.0), mat_escamas_neg)
	_nodo_cola_wyrm_seg1 = _crear_pivote_volcan(_rig_cola_wyrm, "WyrmTailSeg1", Vector3(0.0, -0.04, 0.50))
	_agregar_trap_volcan(_nodo_cola_wyrm_seg1, "WyrmTailSeg1Mesh", 0.25, 0.32, 0.16, 0.24, 0.48, Vector3(0.0, 0.0, 0.22), Vector3(88.0, 0.0, 0.0), mat_escamas_roj)
	_nodo_cola_wyrm_seg2 = _crear_pivote_volcan(_nodo_cola_wyrm_seg1, "WyrmTailSeg2", Vector3(0.0, 0.0, 0.46))
	_agregar_trap_volcan(_nodo_cola_wyrm_seg2, "WyrmTailSeg2Mesh", 0.16, 0.20, 0.08, 0.12, 0.40, Vector3(0.0, 0.0, 0.18), Vector3(90.0, 0.0, 0.0), mat_escamas_neg)
	_agregar_hoja_volcan(_nodo_cola_wyrm_seg2, "WyrmTailMoltenArrowTip", 0.26, 0.08, 0.08, 0.18, 0.32, Vector3(0.0, 0.0, 0.38), Vector3(90.0, 0.0, 0.0), mat_vientre_magma)


func _construir_rig_the_reaper() -> void:
	fijar_escala_base_visual(Vector3(1.15, 1.40, 1.15))
	var mat_tunica: StandardMaterial3D = _crear_material_volcan(Color(0.10, 0.08, 0.14, 1.0), 0.94, false)
	var mat_tunica_borde: StandardMaterial3D = _crear_material_volcan(Color(0.20, 0.13, 0.26, 1.0), 0.90, false)
	var mat_vacio: StandardMaterial3D = _crear_material_volcan(Color(0.02, 0.01, 0.03, 1.0), 0.98, true)
	var mat_hierro_ox: StandardMaterial3D = _crear_material_volcan(Color(0.32, 0.24, 0.26, 1.0), 0.52, false)
	var mat_hueso_mascara: StandardMaterial3D = _crear_material_volcan(Color(0.86, 0.82, 0.74, 1.0), 0.82, false)
	var mat_ojo_carmesi: StandardMaterial3D = _crear_material_volcan(Color(1.0, 0.18, 0.46, 1.0), 0.12, true)
	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_tunica

	# Silueta espectral flotante alta y estilizada con túnica rasgada en 4 paneles diagonales
	_altura_base_cuerpo_rig = 0.86
	_rig_cuerpo_pivot = _crear_pivote_volcan(_rig_volcan_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_volcan(_rig_cuerpo_pivot, "ReaperTorsoCore", 0.38, 0.32, 0.56, 0.40, 0.78, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, mat_tunica)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "ReaperChainSash", 0.44, 0.38, 0.46, 0.38, 0.12, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, mat_hierro_ox)
	_agregar_trap_volcan(_rig_cuerpo_pivot, "ReaperGhostVoidCore", 0.24, 0.24, 0.32, 0.32, 0.58, Vector3(0.0, -0.30, 0.0), Vector3.ZERO, mat_vacio)

	# 4 paneles trapezoidales rasgados de túnica/capa
	var paneles_cfg: Array[Dictionary] = [
		{"pos": Vector3(0.0, -0.02, -0.20), "rot": Vector3(-8.0, 0.0, 0.0), "w": 0.42},
		{"pos": Vector3(0.0, -0.02, 0.22), "rot": Vector3(12.0, 0.0, 0.0), "w": 0.54},
		{"pos": Vector3(-0.24, -0.02, 0.02), "rot": Vector3(0.0, 0.0, 12.0), "w": 0.36},
		{"pos": Vector3(0.24, -0.02, 0.02), "rot": Vector3(0.0, 0.0, -12.0), "w": 0.36},
	]
	for idx_p: int in range(paneles_cfg.size()):
		var pc: Dictionary = paneles_cfg[idx_p]
		var piv_pan: Node3D = _crear_pivote_volcan(_rig_cuerpo_pivot, "ReaperRobePivot_%d" % idx_p, pc["pos"] as Vector3)
		var wp: float = float(pc["w"])
		_agregar_trap_volcan(piv_pan, "ReaperRobePanel_%d" % idx_p, wp * 1.18, 0.07, wp * 0.76, 0.07, 0.80, Vector3(0.0, -0.38, 0.0), pc["rot"] as Vector3, mat_tunica if idx_p % 2 == 0 else mat_tunica_borde)
		_paneles_capa_reaper.append(piv_pan)

	# Hombreras góticas en punta
	for sx_p: float in [-1.0, 1.0]:
		var sl: String = "L" if sx_p < 0.0 else "R"
		_agregar_hoja_volcan(_rig_cuerpo_pivot, "ReaperGothicPauldron_%s" % sl, 0.24, 0.12, 0.22, 0.22, 0.26, Vector3(sx_p * 0.34, 0.74, 0.0), Vector3(0.0, 0.0, sx_p * -56.0), mat_hierro_ox)

	# Capucha profunda en cuña (conservando nombre ReaperHoodMesh) + vacío negro + ojos carmesí + media máscara ósea
	_rig_cabeza_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.82, -0.04))
	_agregar_trap_volcan(_rig_cabeza_pivot, "ReaperHoodMesh", 0.48, 0.52, 0.22, 0.34, 0.54, Vector3(0.0, 0.24, 0.04), Vector3(-14.0, 0.0, 0.0), mat_tunica, 0.10)
	_agregar_trap_volcan(_rig_cabeza_pivot, "ReaperHoodTrim", 0.44, 0.12, 0.26, 0.12, 0.44, Vector3(0.0, 0.20, -0.18), Vector3(-12.0, 0.0, 0.0), mat_tunica_borde)
	_agregar_trap_volcan(_rig_cabeza_pivot, "ReaperFaceVoid", 0.28, 0.24, 0.24, 0.22, 0.32, Vector3(0.0, 0.18, -0.10), Vector3.ZERO, mat_vacio)
	_agregar_trap_volcan(_rig_cabeza_pivot, "ReaperBoneHalfMask", 0.24, 0.12, 0.28, 0.14, 0.15, Vector3(0.0, 0.10, -0.18), Vector3(8.0, 0.0, 0.0), mat_hueso_mascara)
	_agregar_box_volcan(_rig_cabeza_pivot, "ReaperEyeL", Vector3(0.08, 0.045, 0.03), Vector3(-0.085, 0.24, -0.22), Vector3(0.0, 0.0, -14.0), mat_ojo_carmesi)
	_agregar_box_volcan(_rig_cabeza_pivot, "ReaperEyeR", Vector3(0.08, 0.045, 0.03), Vector3(0.085, 0.24, -0.22), Vector3(0.0, 0.0, 14.0), mat_ojo_carmesi)

	# Brazos espectrales + sockets para Guadaña (der) y Farol (izq)
	_rig_brazo_izq_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.36, 0.68, -0.02))
	_rig_brazo_der_pivot = _crear_pivote_volcan(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.36, 0.68, -0.02))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var sx_b: float = -1.0 if piv_b == _rig_brazo_izq_pivot else 1.0
		_agregar_trap_volcan(piv_b, "ReaperSleeveUpper", 0.16, 0.18, 0.14, 0.16, 0.34, Vector3(sx_b * 0.04, -0.17, 0.0), Vector3.ZERO, mat_tunica)
		_agregar_trap_volcan(piv_b, "ReaperSleeveTatter", 0.24, 0.26, 0.14, 0.16, 0.34, Vector3(sx_b * 0.05, -0.44, -0.08), Vector3(-20.0, 0.0, 0.0), mat_tunica_borde)
		_agregar_trap_volcan(piv_b, "ReaperSkeletalHand", 0.09, 0.11, 0.08, 0.09, 0.11, Vector3(sx_b * 0.05, -0.58, -0.16), Vector3.ZERO, mat_hueso_mascara)

	_socket_arma_der = _crear_pivote_volcan(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.06, -0.58, -0.18))
	_socket_arma_izq = _crear_pivote_volcan(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(-0.06, -0.58, -0.18))

	var guadana: Node3D = LowPolyModelFactory.construir_arma_enemigo_volcan("guadana_reaper")
	guadana.position = Vector3.ZERO
	guadana.rotation_degrees = Vector3(-18.0, 0.0, -14.0)
	_socket_arma_der.add_child(guadana)

	var farol: Node3D = LowPolyModelFactory.construir_arma_enemigo_volcan("farol_reaper")
	farol.position = Vector3.ZERO
	farol.rotation_degrees = Vector3(14.0, 0.0, 0.0)
	_socket_arma_izq.add_child(farol)


func _animar_rig_volcan(delta: float) -> void:
	if _rig_volcan_root == null or not is_instance_valid(_rig_volcan_root):
		return

	var vel_xz: float = Vector2(velocity.x, velocity.z).length()
	var en_parry: bool = (estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY)
	var en_ataque: bool = (estado_ia == EstadoIA.ATACANDO or en_parry)
	var en_stun: bool = (estado_ia == EstadoIA.ATURDIDO)

	match enemy_id:
		"cangrejo_magma":
			var vel_fase_c: float = 12.0 if vel_xz > 0.3 else 3.2
			_fase_anim_volcan += maxf(0.0, delta) * vel_fase_c
			if _rig_cuerpo_pivot != null:
				if en_stun:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig - 0.06
					_rig_cuerpo_pivot.rotation = Vector3(sin(_fase_anim_volcan * 0.9) * 0.14, 0.0, cos(_fase_anim_volcan) * 0.20)
				else:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig + absf(sin(_fase_anim_volcan)) * (0.04 if vel_xz > 0.3 else 0.015)
					_rig_cuerpo_pivot.rotation = Vector3(-0.08 if en_ataque else 0.0, 0.0, sin(_fase_anim_volcan) * 0.06)
			for idx_cl: int in range(_patas_cangrejo_izq.size()):
				var p_l: Node3D = _patas_cangrejo_izq[idx_cl]
				var p_r: Node3D = _patas_cangrejo_der[idx_cl] if idx_cl < _patas_cangrejo_der.size() else null
				var fase_p: float = _fase_anim_volcan + float(idx_cl) * 2.1
				var amp_p: float = 0.42 if vel_xz > 0.3 else 0.06
				if p_l != null:
					p_l.rotation = Vector3(sin(fase_p) * amp_p, cos(fase_p) * amp_p * 0.5, maxf(0.0, sin(fase_p)) * 0.25)
				if p_r != null:
					p_r.rotation = Vector3(sin(fase_p + PI) * amp_p, cos(fase_p + PI) * amp_p * 0.5, -maxf(0.0, sin(fase_p + PI)) * 0.25)
			if _rig_brazo_izq_pivot != null and _rig_brazo_der_pivot != null:
				if en_ataque:
					var chasq: float = sin(_fase_anim_volcan * 2.4)
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(36.0) + chasq * 0.22, deg_to_rad(18.0) - chasq * 0.25, 0.0)
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(28.0) - chasq * 0.20, deg_to_rad(-18.0) + chasq * 0.25, 0.0)
				elif en_stun:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(-24.0), deg_to_rad(-20.0), 0.0)
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(-24.0), deg_to_rad(20.0), 0.0)
				else:
					_rig_brazo_der_pivot.rotation = Vector3(sin(_fase_anim_volcan * 0.5) * 0.14, deg_to_rad(8.0), 0.0)
					_rig_brazo_izq_pivot.rotation = Vector3(cos(_fase_anim_volcan * 0.5) * 0.14, deg_to_rad(-8.0), 0.0)

		"esqueletos_reanimados":
			var vel_fase_e: float = 9.0 if vel_xz > 0.3 else 2.6
			_fase_anim_volcan += maxf(0.0, delta) * vel_fase_e
			var ciclo_e: float = sin(_fase_anim_volcan)
			var paso_e: float = 0.56 if vel_xz > 0.3 else 0.04
			if _rig_pierna_izq_pivot != null:
				_rig_pierna_izq_pivot.rotation.x = ciclo_e * paso_e if not en_stun else -0.10
			if _rig_pierna_der_pivot != null:
				_rig_pierna_der_pivot.rotation.x = -ciclo_e * paso_e if not en_stun else 0.10
			if _rig_cuerpo_pivot != null:
				if en_stun:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig - 0.08
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(20.0), sin(_fase_anim_volcan * 1.1) * 0.18, cos(_fase_anim_volcan) * 0.16)
				else:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig + absf(ciclo_e) * (0.05 if vel_xz > 0.3 else 0.015)
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(8.0) if vel_xz > 0.3 else 0.0, ciclo_e * 0.08, 0.0)
			if _rig_cabeza_pivot != null:
				_rig_cabeza_pivot.rotation = Vector3(deg_to_rad(14.0) if en_stun else sin(_fase_anim_volcan * 0.7) * 0.06, sin(_fase_anim_volcan * 0.5) * (0.25 if en_stun else 0.08), cos(_fase_anim_volcan) * (0.20 if en_stun else 0.04))
			var es_tirador: bool = (rol_esqueleto == "TIRADOR_HUESOS" or rol_esqueleto == "TIRADOR_HUESO")
			if _rig_brazo_der_pivot != null and _rig_brazo_izq_pivot != null:
				if en_stun:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(-18.0), 0.0, deg_to_rad(-16.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(-18.0), 0.0, deg_to_rad(16.0))
				elif en_ataque:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(118.0) + sin(_fase_anim_volcan * 2.5) * 0.20, 0.0, deg_to_rad(-10.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(42.0), deg_to_rad(-18.0), 0.0)
				elif es_tirador:
					# Postura de lanzamiento echando atrás ArmPivotR
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(132.0) + sin(_fase_anim_volcan * 0.8) * 0.18, deg_to_rad(-14.0), deg_to_rad(-12.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(52.0), deg_to_rad(16.0), 0.0)
				elif rol_esqueleto == "INGENIERO":
					# Levantamiento ritual del cetro
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(86.0) + sin(_fase_anim_volcan * 0.9) * 0.14, 0.0, deg_to_rad(-8.0))
					_rig_brazo_izq_pivot.rotation = Vector3(-ciclo_e * paso_e * 0.55, 0.0, 0.0)
				else:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(22.0) - ciclo_e * paso_e * 0.72, 0.0, 0.0)
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(36.0) + ciclo_e * paso_e * 0.45, deg_to_rad(-14.0), 0.0)

		"wyrm_magma":
			_fase_anim_volcan += maxf(0.0, delta) * 9.5
			var aleteo: float = sin(_fase_anim_volcan)
			if _rig_cuerpo_pivot != null:
				if en_stun:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig - 0.12
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(18.0), sin(_fase_anim_volcan * 0.4) * 0.20, cos(_fase_anim_volcan * 0.6) * 0.34)
				elif wyrm_en_acometida_melee or en_ataque:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig + aleteo * 0.08
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(-22.0), 0.0, sin(_fase_anim_volcan * 0.5) * 0.08)
				else:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig + aleteo * 0.10
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(-6.0) + cos(_fase_anim_volcan) * 0.05, 0.0, sin(_fase_anim_volcan * 0.5) * 0.06)
			if _rig_alas_wyrm_izq != null and _rig_alas_wyrm_der != null:
				var ang_ala: float = (aleteo * 0.72) if not en_stun else (-0.45 + aleteo * 0.12)
				_rig_alas_wyrm_izq.rotation = Vector3(0.0, 0.0, ang_ala)
				_rig_alas_wyrm_der.rotation = Vector3(0.0, 0.0, -ang_ala)
			if _rig_cola_wyrm != null:
				_rig_cola_wyrm.rotation = Vector3(cos(_fase_anim_volcan * 0.7) * 0.12, sin(_fase_anim_volcan * 0.8) * 0.32, 0.0)
			if _nodo_cola_wyrm_seg1 != null:
				_nodo_cola_wyrm_seg1.rotation.y = sin(_fase_anim_volcan * 0.8 - 0.9) * 0.38
			if _nodo_cola_wyrm_seg2 != null:
				_nodo_cola_wyrm_seg2.rotation.y = sin(_fase_anim_volcan * 0.8 - 1.8) * 0.44
			if _nodo_mandibula_wyrm != null:
				_nodo_mandibula_wyrm.rotation.x = deg_to_rad(34.0) if (en_ataque or wyrm_en_acometida_melee) else deg_to_rad(8.0 + maxf(0.0, aleteo) * 10.0)

		"the_reaper":
			_fase_anim_volcan += maxf(0.0, delta) * 4.4
			var flota: float = sin(_fase_anim_volcan)
			if _rig_cuerpo_pivot != null:
				if en_stun:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig - 0.10
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(-16.0), sin(_fase_anim_volcan * 1.3) * 0.22, cos(_fase_anim_volcan * 1.1) * 0.20)
				else:
					_rig_cuerpo_pivot.position.y = _altura_base_cuerpo_rig + flota * 0.11
					_rig_cuerpo_pivot.rotation = Vector3(deg_to_rad(-10.0) if vel_xz > 0.3 else 0.0, sin(_fase_anim_volcan * 0.6) * 0.08, cos(_fase_anim_volcan * 0.8) * 0.05)
			for idx_rp: int in range(_paneles_capa_reaper.size()):
				var p_capa: Node3D = _paneles_capa_reaper[idx_rp]
				if p_capa != null:
					p_capa.rotation.x = sin(_fase_anim_volcan * 1.4 + float(idx_rp) * 1.1) * 0.14
			if _rig_brazo_der_pivot != null and _rig_brazo_izq_pivot != null:
				if en_stun:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(-22.0), 0.0, deg_to_rad(-20.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(-18.0), 0.0, deg_to_rad(18.0))
				elif en_ataque:
					var barrido: float = sin(_fase_anim_volcan * 2.8)
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(96.0) + barrido * 0.28, deg_to_rad(-34.0) + barrido * 0.45, deg_to_rad(-24.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(82.0), deg_to_rad(16.0), deg_to_rad(12.0))
				else:
					_rig_brazo_der_pivot.rotation = Vector3(deg_to_rad(32.0) + flota * 0.12, deg_to_rad(-10.0), deg_to_rad(-8.0))
					_rig_brazo_izq_pivot.rotation = Vector3(deg_to_rad(56.0) - flota * 0.14, deg_to_rad(10.0), deg_to_rad(8.0))


func _crear_material_volcan(color: Color, rugosidad: float, sin_sombreado: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	if sin_sombreado:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat
