class_name MountainEnemies
extends EnemyBase
## Controlador especializado del Bestiario de Montañas: Golemitas de hielo, Enanos (con Ingeniero y Mini Mina de 150 HP), Yeti y Wendigo.

const GRUPO_MINAS_ENANOS: StringName = &"dwarf_mines"
const GRUPO_ARBUSTOS_NEVADOS: StringName = &"snow_bushes"

const GOLEMITA_ESCALA: Vector3 = Vector3(0.75, 0.75, 0.75)
const GOLEMITA_RADIO_ALERTA_GRUPO: float = 6.5

const ENANO_DISTANCIA_BALLESTA_MIN: float = 7.0
const ENANO_DISTANCIA_BALLESTA_MAX: float = 11.0
const ENANO_INTERVALO_BALLESTA: float = 2.2
const ENANO_VELOCIDAD_VIROTE: float = 19.0
const ENANO_INTERVALO_CHEQUEO_INGENIERO: float = 2.0
const ENANO_RADIO_GRUPO_INGENIERO: float = 9.0
const ENANO_MINIMO_PARA_INGENIERO: int = 4
const ENANO_MAX_MINAS_ACTIVAS_MAPA: int = 2

const MINA_VIDA_BASE: float = 150.0
const MINA_RADIO_AURA_M: float = 12.0
const MINA_BONUS_AURA_PCT: float = 0.25
const MINA_DURACION_BUFF_S: float = 3.0
const MINA_INTERVALO_PULSO_AURA: float = 1.0
const MINA_INTERVALO_SPAWN_ENANO: float = 12.0
const MINA_MAX_ENEMIGOS_VIVOS_ESCENA: int = 16
const RUTA_ESCENA_ENEMIGO_BASE_MINA: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_SCRIPT_MOUNTAIN_ENEMIES: String = "res://scenes/enemies/MountainEnemies.gd"

const YETI_ESCALA: Vector3 = Vector3(1.6, 1.85, 1.6)
const YETI_DURACION_FRENESI: float = 6.0
const YETI_DURACION_EXHAUSTO: float = 4.0
const YETI_BONUS_VELOCIDAD_FRENESI: float = 0.45
const YETI_BONUS_CADENCIA_FRENESI: float = 0.50
const YETI_DISTANCIA_JUGADOR_LEJOS: float = 12.0
const YETI_RADIO_HOSTILIDAD_COLATERAL: float = 6.0

const WENDIGO_DISTANCIA_OPTIMA_MIN: float = 6.5
const WENDIGO_DISTANCIA_OPTIMA_MAX: float = 11.5
const WENDIGO_INTERVALO_DISPARO_MAGICO: float = 2.4
const WENDIGO_VELOCIDAD_PROYECTIL: float = 16.5
const WENDIGO_INTERVALO_SOPORTE: float = 7.0
const WENDIGO_RADIO_SOPORTE_M: float = 9.0
const WENDIGO_BONUS_SOPORTE_PCT: float = 0.25
const WENDIGO_DURACION_SOPORTE_S: float = 4.0
const WENDIGO_RADIO_ARBUSTO_CAMUFLAJE: float = 3.0
const WENDIGO_DISTANCIA_MIN_JUGADOR_CAMUFLAJE: float = 5.0
const WENDIGO_ALFA_CAMUFLADO: float = 0.18


class ProyectilHostilMontana extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = 18.0
	var dano_impacto: float = 18.0
	var es_ataque_pesado: bool = false
	var es_magico: bool = false
	var emisor: Node3D = null
	var tiempo_vida: float = 4.5
	var _impactado: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.26 if es_magico else 0.18
		col.shape = esfera_col
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

		if es_magico:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(0.32, 0.88, 0.98, 1.0)
			var esfera_mesh: SphereMesh = SphereMesh.new()
			esfera_mesh.radius = 0.24
			esfera_mesh.height = 0.48
			esfera_mesh.radial_segments = 8
			esfera_mesh.rings = 4
			esfera_mesh.material = mat
			malla.mesh = esfera_mesh
		else:
			mat.albedo_color = Color(0.55, 0.38, 0.22, 1.0)
			mat.roughness = 0.80
			var caja_virote: BoxMesh = BoxMesh.new()
			caja_virote.size = Vector3(0.08, 0.08, 0.52)
			caja_virote.material = mat
			malla.mesh = caja_virote
			if direccion_vuelo.length_squared() > 0.001:
				var angulo_yaw: float = atan2(-direccion_vuelo.x, -direccion_vuelo.z)
				malla.rotation.y = angulo_yaw

		add_child(malla)
		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return
		tiempo_vida -= delta
		if tiempo_vida <= 0.0:
			queue_free()
			return
		global_position += direccion_vuelo * velocidad_lineal * delta

	func _on_body_entered(body: Node3D) -> void:
		if _impactado or body == null or body == emisor:
			return
		if body.is_in_group(SignalBus.GRUPO_ENEMIES):
			return

		if body.is_in_group(SignalBus.GRUPO_PLAYER):
			_impactado = true
			if body.has_method("recibir_dano"):
				body.call("recibir_dano", dano_impacto, es_ataque_pesado, emisor)
			queue_free()
			return

		if body is StaticBody3D:
			_impactado = true
			queue_free()


class DwarfMineStructure extends StaticBody3D:
	var stats_mina: EnemyStats = null
	var salud_maxima: float = MINA_VIDA_BASE
	var salud_actual: float = MINA_VIDA_BASE
	var multiplicador_dificultad: float = 1.0

	var reduccion_defensa_pct: float = 0.0
	var tiempo_debuff_defensa: float = 0.0
	var vulnerabilidad_proximo_golpe: float = 0.0

	var _destruida: bool = false
	var _temporizador_aura: float = 0.10
	var _temporizador_spawn: float = MINA_INTERVALO_SPAWN_ENANO
	var _malla_cristal: MeshInstance3D = null
	var _raiz_visual_mina: Node3D = null
	var _mallas_mina: Array[MeshInstance3D] = []
	var _material_flash_mina: StandardMaterial3D = null
	var _tiempo_flash_mina: float = 0.0

	func configurar_mina(mult_dificultad: float) -> void:
		multiplicador_dificultad = maxf(0.1, mult_dificultad)
		stats_mina = EnemyStats.new()
		stats_mina.id = "mina_enanos"
		stats_mina.nombre = "Mini Mina de Enanos"
		stats_mina.bioma = "Montanas"
		stats_mina.categoria = 2
		stats_mina.vida_base = MINA_VIDA_BASE
		stats_mina.dano_base = 0.0
		stats_mina.velocidad_movimiento = 0.0
		stats_mina.xp_base = 40
		stats_mina.resistencia_parry = 1.0
		stats_mina.costo_agarre_energia = 0.0
		stats_mina.inmune_agarre = true
		stats_mina.ataque_es_pesado = false
		stats_mina.parametros_especiales = {
			"es_estructura": true,
			"otorga_resistencia_aliados": true,
		}
		salud_maxima = maxf(1.0, MINA_VIDA_BASE * multiplicador_dificultad)
		salud_actual = salud_maxima

	func _ready() -> void:
		collision_layer = 1 | 2
		if stats_mina == null:
			configurar_mina(CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual))

		if not is_in_group(SignalBus.GRUPO_ENEMIES):
			add_to_group(SignalBus.GRUPO_ENEMIES)
		if not is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if not is_in_group(GRUPO_MINAS_ENANOS):
			add_to_group(GRUPO_MINAS_ENANOS)

		_construir_geometria_mina()
		_emitir_aura_enanos_cercanos()

	func _physics_process(delta: float) -> void:
		if _destruida:
			return

		if _tiempo_flash_mina > 0.0:
			_tiempo_flash_mina = maxf(0.0, _tiempo_flash_mina - delta)
			var ratio_sac: float = _tiempo_flash_mina / 0.10
			if _raiz_visual_mina != null and is_instance_valid(_raiz_visual_mina):
				if _tiempo_flash_mina > 0.0:
					var fase_sac: float = float(Time.get_ticks_msec()) * 0.09
					_raiz_visual_mina.position = Vector3(
						sin(fase_sac * 1.9) * 0.085 * ratio_sac,
						0.0,
						cos(fase_sac * 2.3) * 0.085 * ratio_sac
					)
				else:
					_raiz_visual_mina.position = Vector3.ZERO
			if _tiempo_flash_mina <= 0.0:
				_aplicar_flash_mina(false)

		if tiempo_debuff_defensa > 0.0:
			tiempo_debuff_defensa = maxf(0.0, tiempo_debuff_defensa - delta)
			if tiempo_debuff_defensa <= 0.0:
				reduccion_defensa_pct = 0.0

		if _malla_cristal != null:
			_malla_cristal.rotate_y(1.8 * delta)

		_temporizador_aura -= delta
		if _temporizador_aura <= 0.0:
			_temporizador_aura = MINA_INTERVALO_PULSO_AURA
			_emitir_aura_enanos_cercanos()

		_temporizador_spawn -= delta
		if _temporizador_spawn <= 0.0:
			_temporizador_spawn = MINA_INTERVALO_SPAWN_ENANO
			_intentar_generar_enano_refuerzo()

	func _aplicar_flash_mina(activo: bool) -> void:
		var mat_ov: Material = _material_flash_mina if activo else null
		for mi: MeshInstance3D in _mallas_mina:
			if mi != null and is_instance_valid(mi):
				mi.material_overlay = mat_ov

	func obtener_enemy_stats() -> EnemyStats:
		return stats_mina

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

		if salud_actual <= 0.0:
			_destruir_mina()
		else:
			AudioManager.reproducir_sfx_3d("mountain_mine_hit", global_position)
			_tiempo_flash_mina = 0.10
			_aplicar_flash_mina(true)
			if _raiz_visual_mina != null and is_instance_valid(_raiz_visual_mina):
				_raiz_visual_mina.position = Vector3(0.075, 0.0, -0.055)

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

	func _emitir_aura_enanos_cercanos() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return

		var radio_sq: float = MINA_RADIO_AURA_M * MINA_RADIO_AURA_M
		var nodos_enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
		for nodo: Node in nodos_enemigos:
			if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
				continue
			if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
				continue

			var aliado_3d: Node3D = nodo
			if global_position.distance_squared_to(aliado_3d.global_position) > radio_sq:
				continue

			var es_enano: bool = false
			if aliado_3d.has_method("obtener_enemy_stats"):
				var st_raw: Variant = aliado_3d.call("obtener_enemy_stats")
				if st_raw is EnemyStats:
					var st: EnemyStats = st_raw
					es_enano = (st.id == "enanos")

			if es_enano and aliado_3d.has_method("aplicar_buff_aliado"):
				aliado_3d.call("aplicar_buff_aliado", MINA_BONUS_AURA_PCT, MINA_DURACION_BUFF_S)

	func _intentar_generar_enano_refuerzo() -> Node3D:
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

		if vivos_totales >= MINA_MAX_ENEMIGOS_VIVOS_ESCENA:
			return null

		if not ResourceLoader.exists(RUTA_ESCENA_ENEMIGO_BASE_MINA):
			return null
		var rec_escena: Resource = ResourceLoader.load(RUTA_ESCENA_ENEMIGO_BASE_MINA)
		if not (rec_escena is PackedScene):
			return null

		var escena_base: PackedScene = rec_escena
		var instancia: Node = escena_base.instantiate()
		if not (instancia is Node3D):
			instancia.queue_free()
			return null

		if ResourceLoader.exists(RUTA_SCRIPT_MOUNTAIN_ENEMIES):
			var rec_script: Resource = ResourceLoader.load(RUTA_SCRIPT_MOUNTAIN_ENEMIES)
			if rec_script is Script:
				instancia.set_script(rec_script)

		var nuevo_enano: Node3D = instancia
		var stats_enano: EnemyStats = CombatDatabase.crear_enemigo_stats("enanos")
		if nuevo_enano.has_method("inicializar_con_stats"):
			nuevo_enano.call("inicializar_con_stats", stats_enano, multiplicador_dificultad)

		var padre_destino: Node = get_parent()
		if padre_destino == null:
			padre_destino = arbol.current_scene if arbol.current_scene != null else arbol.root
		if padre_destino == null:
			nuevo_enano.queue_free()
			return null

		padre_destino.add_child(nuevo_enano)
		var ang_salida: float = randf() * TAU
		var pos_salida: Vector3 = global_position + Vector3(cos(ang_salida) * 1.8, 0.0, sin(ang_salida) * 1.8)
		if nuevo_enano.has_method("establecer_posicion_spawn"):
			nuevo_enano.call("establecer_posicion_spawn", pos_salida)
		else:
			nuevo_enano.global_position = pos_salida

		# Registrar en WaveManager si el contenedor pertenece a un gestor activo
		var ancestro: Node = padre_destino
		while ancestro != null:
			if ancestro.has_method("registrar_enemigo_invocado"):
				ancestro.call("registrar_enemigo_invocado", nuevo_enano)
				break
			ancestro = ancestro.get_parent()

		AudioManager.reproducir_sfx_3d("mountain_mine_spawn", pos_salida)
		return nuevo_enano

	func _destruir_mina() -> void:
		if _destruida:
			return
		_destruida = true
		_tiempo_flash_mina = 0.0
		_aplicar_flash_mina(false)
		if get_tree() != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(get_tree(), global_position + Vector3(0.0, 0.8, 0.0), 3.2, "fuego")
		GameManager.registrar_baja_enemiga(stats_mina, false)
		SignalBus.enemigo_eliminado.emit(stats_mina, false, global_position)
		AudioManager.reproducir_sfx_3d("mountain_mine_destroy", global_position)
		queue_free()

	func _crear_mat_mina(color: Color, roughness_val: float = 0.90, metallic_val: float = 0.0, unshaded: bool = false) -> StandardMaterial3D:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = color
		mat.roughness = roughness_val
		mat.metallic = metallic_val
		if unshaded:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return mat

	func _registrar_malla_mina(mi: MeshInstance3D) -> MeshInstance3D:
		_mallas_mina.append(mi)
		return mi

	func _construir_geometria_mina() -> void:
		var col: CollisionShape3D = CollisionShape3D.new()
		var caja_col: BoxShape3D = BoxShape3D.new()
		caja_col.size = Vector3(2.2, 2.0, 2.2)
		col.shape = caja_col
		col.position = Vector3(0.0, 1.0, 0.0)
		add_child(col)

		_mallas_mina.clear()
		_material_flash_mina = _crear_mat_mina(Color(1.0, 0.97, 0.92, 1.0), 0.15, 0.0, true)

		_raiz_visual_mina = Node3D.new()
		_raiz_visual_mina.name = "MineVisualRoot"
		add_child(_raiz_visual_mina)

		var mat_piedra: StandardMaterial3D = _crear_mat_mina(Color(0.36, 0.41, 0.48, 1.0), 0.92)
		var mat_piedra_osc: StandardMaterial3D = _crear_mat_mina(Color(0.24, 0.28, 0.35, 1.0), 0.95)
		var mat_nieve: StandardMaterial3D = _crear_mat_mina(Color(0.88, 0.94, 0.99, 1.0), 0.88)
		var mat_tunel: StandardMaterial3D = _crear_mat_mina(Color(0.05, 0.06, 0.09, 1.0), 0.98, 0.0, true)
		var mat_madera: StandardMaterial3D = _crear_mat_mina(Color(0.45, 0.28, 0.14, 1.0), 0.88)
		var mat_madera_osc: StandardMaterial3D = _crear_mat_mina(Color(0.30, 0.18, 0.09, 1.0), 0.90)
		var mat_hierro: StandardMaterial3D = _crear_mat_mina(Color(0.42, 0.46, 0.52, 1.0), 0.42, 0.72)
		var mat_mineral: StandardMaterial3D = _crear_mat_mina(Color(0.30, 0.92, 1.0, 1.0), 0.15, 0.0, true)
		var mat_mineral_sec: StandardMaterial3D = _crear_mat_mina(Color(0.46, 0.86, 1.0, 1.0), 0.20, 0.10)

		# Montículo de roca facetada principal (conservando nombre exacto MineRockBaseMesh)
		var base_roca: MeshInstance3D = _registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_mina,
				"MineRockBaseMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(2.38, 2.26, 1.62, 1.54, 1.56, 0.06),
				Vector3(0.0, 0.78, 0.04),
				Vector3.ZERO,
				mat_piedra
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				base_roca,
				"MineRockOutcropL",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.92, 1.15, 0.56, 0.72, 1.12),
				Vector3(-1.05, -0.22, 0.16),
				Vector3(0.0, 18.0, 14.0),
				mat_piedra_osc
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				base_roca,
				"MineRockOutcropR",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.90, 1.12, 0.58, 0.68, 1.18),
				Vector3(1.04, -0.19, 0.12),
				Vector3(0.0, -22.0, -14.0),
				mat_piedra_osc
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				base_roca,
				"MineRockBackRidge",
				LowPolyModelFactory.crear_prisma_trapezoidal(1.55, 0.84, 1.02, 0.52, 1.32),
				Vector3(0.0, -0.10, 0.92),
				Vector3(-12.0, 0.0, 0.0),
				mat_piedra_osc
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_mina,
				"MineSnowCapMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(1.74, 1.66, 1.38, 1.32, 0.18),
				Vector3(0.0, 1.60, 0.06),
				Vector3.ZERO,
				mat_nieve
			)
		)

		# Boca oscura del túnel enmarcada por vigas diagonales (conservando MineTimberFrameMesh)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_mina,
				"MineTunnelOpeningMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(1.06, 0.18, 0.86, 0.18, 1.16),
				Vector3(0.0, 0.58, -0.96),
				Vector3.ZERO,
				mat_tunel
			)
		)
		var viga_sup: MeshInstance3D = _registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_mina,
				"MineTimberFrameMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(1.56, 0.28, 1.64, 0.30, 0.22),
				Vector3(0.0, 1.24, -1.04),
				Vector3.ZERO,
				mat_madera
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				viga_sup,
				"MineTimberPostL",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.20, 0.22, 0.18, 0.20, 1.22),
				Vector3(-0.62, -0.64, 0.0),
				Vector3(0.0, 0.0, -7.0),
				mat_madera_osc
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				viga_sup,
				"MineTimberPostR",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.20, 0.22, 0.18, 0.20, 1.22),
				Vector3(0.62, -0.64, 0.0),
				Vector3(0.0, 0.0, 7.0),
				mat_madera_osc
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				viga_sup,
				"MineTimberBraceL",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.12, 0.14, 0.12, 0.14, 0.44),
				Vector3(-0.44, -0.22, -0.02),
				Vector3(0.0, 0.0, 42.0),
				mat_madera
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				viga_sup,
				"MineTimberBraceR",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.12, 0.14, 0.12, 0.14, 0.44),
				Vector3(0.44, -0.22, -0.02),
				Vector3(0.0, 0.0, -42.0),
				mat_madera
			)
		)

		# Rieles cortos y mini vagoneta cargada con mineral cian
		for signo_r: float in [-1.0, 1.0]:
			var riel: MeshInstance3D = MeshInstance3D.new()
			riel.name = "MineRailL" if signo_r < 0.0 else "MineRailR"
			var bm_riel: BoxMesh = BoxMesh.new()
			bm_riel.size = Vector3(0.07, 0.05, 1.22)
			bm_riel.material = mat_hierro
			riel.mesh = bm_riel
			riel.position = Vector3(0.28 * signo_r, 0.04, -1.42)
			_raiz_visual_mina.add_child(riel)
			_registrar_malla_mina(riel)

		for idx_tr: int in range(4):
			var traviesa: MeshInstance3D = MeshInstance3D.new()
			traviesa.name = "MineRailSleeper_%d" % idx_tr
			var bm_tr: BoxMesh = BoxMesh.new()
			bm_tr.size = Vector3(0.76, 0.04, 0.10)
			bm_tr.material = mat_madera_osc
			traviesa.mesh = bm_tr
			traviesa.position = Vector3(0.0, 0.02, -1.04 - float(idx_tr) * 0.28)
			_raiz_visual_mina.add_child(traviesa)
			_registrar_malla_mina(traviesa)

		var vagoneta_root: Node3D = Node3D.new()
		vagoneta_root.name = "MineCartRoot"
		vagoneta_root.position = Vector3(0.0, 0.24, -1.52)
		_raiz_visual_mina.add_child(vagoneta_root)

		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				vagoneta_root,
				"MineCartBodyMesh",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.62, 0.62, 0.78, 0.34),
				Vector3(0.0, 0.14, 0.0),
				Vector3.ZERO,
				mat_madera
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				vagoneta_root,
				"MineCartIronRim",
				LowPolyModelFactory.crear_prisma_trapezoidal(0.64, 0.80, 0.64, 0.80, 0.06),
				Vector3(0.0, 0.31, 0.0),
				Vector3.ZERO,
				mat_hierro
			)
		)
		for wx: float in [-0.26, 0.26]:
			for wz: float in [-0.22, 0.22]:
				var rueda: MeshInstance3D = MeshInstance3D.new()
				rueda.name = "MineCartWheel_%d_%d" % [int(signf(wx)), int(signf(wz))]
				var cil_r: CylinderMesh = CylinderMesh.new()
				cil_r.top_radius = 0.11
				cil_r.bottom_radius = 0.11
				cil_r.height = 0.06
				cil_r.radial_segments = 6
				cil_r.material = mat_hierro
				rueda.mesh = cil_r
				rueda.position = Vector3(wx, -0.09, wz)
				rueda.rotation_degrees = Vector3(0.0, 0.0, 90.0)
				vagoneta_root.add_child(rueda)
				_registrar_malla_mina(rueda)

		var offsets_ore: Array[Vector3] = [
			Vector3(-0.11, 0.34, -0.10),
			Vector3(0.12, 0.36, 0.06),
			Vector3(0.0, 0.39, -0.02),
		]
		for idx_ore: int in range(offsets_ore.size()):
			_registrar_malla_mina(
				LowPolyModelFactory.agregar_malla_custom(
					vagoneta_root,
					"MineCartOre_%d" % idx_ore,
					LowPolyModelFactory.crear_hoja_biselada(0.16, 0.09, 0.15, 0.09, 0.12),
					offsets_ore[idx_ore],
					Vector3(float(idx_ore - 1) * 18.0, float(idx_ore) * 42.0, float(idx_ore - 1) * 14.0),
					mat_mineral
				)
			)

		# Cristal faro principal (conservando nombre exacto MineCrystalBeaconMesh) + 3 cristales adicionales
		_malla_cristal = _registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_raiz_visual_mina,
				"MineCrystalBeaconMesh",
				LowPolyModelFactory.crear_hoja_biselada(0.46, 0.28, 0.44, 0.30, 0.46),
				Vector3(0.0, 1.88, 0.02),
				Vector3.ZERO,
				mat_mineral
			)
		)
		_registrar_malla_mina(
			LowPolyModelFactory.agregar_malla_custom(
				_malla_cristal,
				"MineCrystalBeaconBase",
				LowPolyModelFactory.crear_hoja_biselada(0.46, 0.22, 0.44, 0.14, 0.24),
				Vector3.ZERO,
				Vector3(180.0, 0.0, 0.0),
				mat_mineral
			)
		)

		var configs_cristales: Array[Dictionary] = [
			{"pos": Vector3(-0.68, 1.54, -0.22), "rot": Vector3(-16.0, 20.0, 28.0), "tam": 0.48},
			{"pos": Vector3(0.70, 1.52, -0.18), "rot": Vector3(-12.0, -24.0, -30.0), "tam": 0.44},
			{"pos": Vector3(0.12, 1.56, 0.66), "rot": Vector3(26.0, 15.0, -10.0), "tam": 0.52},
		]
		for idx_cr: int in range(configs_cristales.size()):
			var cfg_cr: Dictionary = configs_cristales[idx_cr]
			var esc_cr: float = float(cfg_cr["tam"])
			_registrar_malla_mina(
				LowPolyModelFactory.agregar_malla_custom(
					_raiz_visual_mina,
					"MineCrystalShard_%d" % idx_cr,
					LowPolyModelFactory.crear_hoja_biselada(0.32 * esc_cr, 0.18 * esc_cr, 0.28 * esc_cr, 0.36 * esc_cr, 0.48 * esc_cr),
					cfg_cr["pos"] as Vector3,
					cfg_cr["rot"] as Vector3,
					mat_mineral_sec
				)
			)

		# Partículas ascendentes de aura minera (CPUParticles3D unshaded TEXTURE_FILTER_NEAREST)
		var aura_particulas: CPUParticles3D = CPUParticles3D.new()
		aura_particulas.name = "MineAuraParticles"
		aura_particulas.amount = 14
		aura_particulas.lifetime = 1.45
		aura_particulas.emitting = true
		aura_particulas.direction = Vector3(0.0, 1.0, 0.0)
		aura_particulas.spread = 22.0
		aura_particulas.initial_velocity_min = 0.55
		aura_particulas.initial_velocity_max = 1.25
		aura_particulas.gravity = Vector3(0.0, 0.25, 0.0)
		aura_particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		aura_particulas.emission_box_extents = Vector3(0.95, 0.28, 0.95)
		var bm_aura: BoxMesh = BoxMesh.new()
		bm_aura.size = Vector3(0.10, 0.10, 0.10)
		bm_aura.material = mat_mineral
		aura_particulas.mesh = bm_aura
		aura_particulas.position = Vector3(0.0, 0.95, 0.0)
		_raiz_visual_mina.add_child(aura_particulas)


var rol_enano: String = "MELEE_HACHA"
var multiplicador_dificultad_aplicado: float = 1.0
var mina_asignada: DwarfMineStructure = null

var en_frenesi_yeti: bool = true
var exhausto_yeti: bool = false
var tiempo_ciclo_yeti: float = YETI_DURACION_FRENESI
var ha_recibido_dano_previo: bool = false

var esta_camuflado: bool = false

var _rol_enano_asignado: bool = false
var _temporizador_chequeo_ingeniero: float = ENANO_INTERVALO_CHEQUEO_INGENIERO
var _cooldown_disparo_distancia: float = 1.1
var _direccion_strafe: float = 1.0

var _temporizador_soporte_wendigo: float = WENDIGO_INTERVALO_SOPORTE
var _tiempo_revelado_post_ataque: float = 0.0
var _materiales_silueta: Array[StandardMaterial3D] = []
var _nodo_arma_enano: Node3D = null
var _nodo_casco_ingeniero: MeshInstance3D = null
var _silueta_montana_construida: bool = false

var _rig_montana_root: Node3D = null
var _rig_cuerpo_pivot: Node3D = null
var _rig_cabeza_pivot: Node3D = null
var _rig_brazo_der_pivot: Node3D = null
var _rig_brazo_izq_pivot: Node3D = null
var _rig_pierna_der_pivot: Node3D = null
var _rig_pierna_izq_pivot: Node3D = null
var _socket_arma_der: Node3D = null
var _socket_arma_izq: Node3D = null
var _materiales_ojos_yeti: Array[StandardMaterial3D] = []
var _fase_anim_montana: float = 0.0
var _altura_base_cuerpo_rig: float = 0.55
var _tiempo_anim_ataque_montana: float = 0.0
var _nodo_mochila_ingeniero: Node3D = null
var _nodo_escudo_enano: Node3D = null
var _nodo_casco_estandar_enano: Node3D = null


func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:
	multiplicador_dificultad_aplicado = maxf(0.1, multiplicador_dificultad)
	super.inicializar_con_stats(nuevas_stats, multiplicador_dificultad)
	_configurar_parametros_iniciales_por_especie()


func _ready() -> void:
	super._ready()
	if (get_instance_id() % 2) == 0:
		_direccion_strafe = -1.0
	_configurar_parametros_iniciales_por_especie()
	_construir_silueta_montana()


func obtener_velocidad_efectiva() -> float:
	var vel_base_calculada: float = super.obtener_velocidad_efectiva()
	if enemy_id == "yeti":
		if exhausto_yeti:
			return 0.0
		if en_frenesi_yeti:
			return vel_base_calculada * (1.0 + YETI_BONUS_VELOCIDAD_FRENESI)
	return vel_base_calculada


func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:
	if cantidad > 0.0 and not esta_muerto:
		ha_recibido_dano_previo = true
		if enemy_id == "wendigo" and esta_camuflado:
			_establecer_estado_camuflaje(false)
	super.recibir_dano(cantidad, tipo_ataque, atacante)


func _obtener_intervalo_ataque() -> float:
	if enemy_id == "yeti" and en_frenesi_yeti:
		return INTERVALO_ATAQUE_BASE / (1.0 + YETI_BONUS_CADENCIA_FRENESI)
	return super._obtener_intervalo_ataque()


func _obtener_sfx_ataque_enemigo() -> String:
	match enemy_id:
		"golemitas_hielo":
			return "mountain_golemite_attack"
		"enanos":
			return "mountain_dwarf_axe_attack"
		"yeti":
			return "mountain_yeti_slam"
		"wendigo":
			return "mountain_wendigo_cast"
		_:
			return ""


func _obtener_sfx_muerte_enemigo() -> String:
	match enemy_id:
		"golemitas_hielo":
			return "mountain_golemite_death"
		"enanos":
			return "mountain_dwarf_death"
		"yeti":
			return "mountain_yeti_death"
		"wendigo":
			return "mountain_wendigo_death"
		_:
			return ""


func _procesar_comportamiento_especial(delta: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	if estado_ia == EstadoIA.ATURDIDO:
		if enemy_id == "wendigo" and esta_camuflado:
			_establecer_estado_camuflaje(false)
		_animar_rig_montana(delta)
		return

	match enemy_id:
		"golemitas_hielo":
			_procesar_especial_golemita()
		"enanos":
			_procesar_especial_enano(delta)
		"yeti":
			_procesar_especial_yeti(delta)
		"wendigo":
			_procesar_especial_wendigo(delta)

	_animar_rig_montana(delta)


func _procesar_estado_patrulla(delta: float) -> void:
	if enemy_id == "yeti" and exhausto_yeti:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	super._procesar_estado_patrulla(delta)


func _procesar_estado_persecucion(delta: float) -> void:
	if tiempo_orden_campeon_restante > 0.0:
		super._procesar_estado_persecucion(delta)
		return

	match enemy_id:
		"enanos":
			if rol_enano == "TIRADOR_BALLESTA":
				_procesar_posicionamiento_ballestero_enano(delta)
			elif rol_enano == "INGENIERO":
				_procesar_posicionamiento_ingeniero_enano(delta)
			else:
				super._procesar_estado_persecucion(delta)
		"yeti":
			if exhausto_yeti:
				velocity.x = 0.0
				velocity.z = 0.0
				return
			if _intentar_procesar_hostilidad_colateral_yeti(delta):
				return
			super._procesar_estado_persecucion(delta)
		"wendigo":
			_procesar_posicionamiento_wendigo(delta)
		_:
			super._procesar_estado_persecucion(delta)


func _ejecutar_ataque_especial() -> void:
	_tiempo_anim_ataque_montana = 0.38
	if enemy_id == "wendigo":
		_tiempo_revelado_post_ataque = 1.2
		_establecer_estado_camuflaje(false)


# ============================================================================
# CONFIGURACIÓN INICIAL POR ESPECIE DE MONTAÑA
# ============================================================================

func _configurar_parametros_iniciales_por_especie() -> void:
	match enemy_id:
		"golemitas_hielo":
			fijar_escala_base_visual(GOLEMITA_ESCALA)
		"enanos":
			fijar_escala_base_visual(Vector3(0.92, 0.85, 0.92))
			if not _rol_enano_asignado:
				_rol_enano_asignado = true
				var variante_config: String = ""
				if stats != null:
					variante_config = str(stats.parametros_especiales.get("variante_rol", ""))
				if variante_config == "melee":
					_asignar_rol_enano("MELEE_HACHA")
				elif variante_config == "tirador":
					_asignar_rol_enano("TIRADOR_BALLESTA")
				elif variante_config == "ingeniero":
					_asignar_rol_enano("INGENIERO")
				else:
					var rol_sorteado: String = "MELEE_HACHA" if randf() < 0.50 else "TIRADOR_BALLESTA"
					_asignar_rol_enano(rol_sorteado)
		"yeti":
			fijar_escala_base_visual(YETI_ESCALA)
		"wendigo":
			fijar_escala_base_visual(Vector3(1.05, 1.25, 1.05))
			if stats != null:
				stats.parametros_especiales["usa_proyectiles"] = true
				stats.parametros_especiales["proyectil_es_pesado"] = true


func _asignar_rol_enano(nuevo_rol: String) -> void:
	rol_enano = nuevo_rol
	if stats != null:
		match rol_enano:
			"MELEE_HACHA":
				stats.parametros_especiales["usa_proyectiles"] = false
				stats.parametros_especiales["variante_rol"] = "melee"
			"TIRADOR_BALLESTA":
				stats.parametros_especiales["usa_proyectiles"] = true
				stats.parametros_especiales["variante_rol"] = "tirador"
			"INGENIERO":
				stats.parametros_especiales["usa_proyectiles"] = false
				stats.parametros_especiales["variante_rol"] = "ingeniero"
				stats.parametros_especiales["otorga_resistencia_aliados"] = true
	if _silueta_montana_construida and enemy_id == "enanos":
		_actualizar_equipo_visual_enano()
	elif _nodo_casco_ingeniero != null:
		_nodo_casco_ingeniero.visible = (rol_enano == "INGENIERO")


# ============================================================================
# 1. GOLEMITAS DE HIELO: ENJAMBRE CRISTALINO EN GRUPO (SCALE 0.75)
# ============================================================================

func _procesar_especial_golemita() -> void:
	if estado_ia != EstadoIA.PATRULLA:
		return

	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = GOLEMITA_RADIO_ALERTA_GRUPO * GOLEMITA_RADIO_ALERTA_GRUPO
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is EnemyBase) or not is_instance_valid(nodo):
			continue
		var companero: EnemyBase = nodo
		if companero.enemy_id != "golemitas_hielo" or companero.esta_muerto:
			continue
		if companero.estado_ia == EstadoIA.PERSECUCION and global_position.distance_squared_to(companero.global_position) <= radio_sq:
			if _obtener_jugador_detectable() != null:
				estado_ia = EstadoIA.PERSECUCION
			break


# ============================================================================
# 2. ENANOS: HACHERO / BALLESTERO Y TRANSFORMACIÓN EN INGENIERO + MINA (150 HP)
# ============================================================================

func _procesar_especial_enano(delta: float) -> void:
	if _cooldown_disparo_distancia > 0.0:
		_cooldown_disparo_distancia = maxf(0.0, _cooldown_disparo_distancia - delta)

	_temporizador_chequeo_ingeniero -= delta
	if _temporizador_chequeo_ingeniero <= 0.0:
		_temporizador_chequeo_ingeniero = ENANO_INTERVALO_CHEQUEO_INGENIERO
		_verificar_transformacion_ingeniero_y_mina()


func _verificar_transformacion_ingeniero_y_mina() -> DwarfMineStructure:
	if rol_enano == "INGENIERO" or esta_muerto:
		return null

	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var minas_activas: int = 0
	for nodo_mina: Node in arbol.get_nodes_in_group(GRUPO_MINAS_ENANOS):
		if nodo_mina != null and is_instance_valid(nodo_mina) and not nodo_mina.is_queued_for_deletion():
			if not (nodo_mina.has_method("esta_muerto_enemigo") and bool(nodo_mina.call("esta_muerto_enemigo"))):
				minas_activas += 1

	if minas_activas >= ENANO_MAX_MINAS_ACTIVAS_MAPA:
		return null

	var radio_sq: float = ENANO_RADIO_GRUPO_INGENIERO * ENANO_RADIO_GRUPO_INGENIERO
	var enanos_en_radio: Array[MountainEnemies] = []
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if not (nodo is MountainEnemies) or not is_instance_valid(nodo):
			continue
		var otro_enano: MountainEnemies = nodo
		if otro_enano.enemy_id != "enanos" or otro_enano.esta_muerto:
			continue
		if global_position.distance_squared_to(otro_enano.global_position) <= radio_sq:
			if otro_enano.rol_enano == "INGENIERO":
				return null
			enanos_en_radio.append(otro_enano)

	if enanos_en_radio.size() < ENANO_MINIMO_PARA_INGENIERO:
		return null

	_asignar_rol_enano("INGENIERO")
	return _construir_mini_mina_destructible()


func _construir_mini_mina_destructible() -> DwarfMineStructure:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var padre_destino: Node = get_parent()
	if padre_destino == null:
		padre_destino = arbol.current_scene if arbol.current_scene != null else arbol.root
	if padre_destino == null:
		return null

	var mina: DwarfMineStructure = DwarfMineStructure.new()
	mina.name = "DwarfMine_%d" % get_instance_id()
	mina.configurar_mina(multiplicador_dificultad_aplicado)
	padre_destino.add_child(mina)

	var frente: Vector3 = -global_transform.basis.z
	frente.y = 0.0
	if frente.length_squared() < 0.001:
		frente = Vector3.FORWARD
	else:
		frente = frente.normalized()

	var pos_mina: Vector3 = global_position + frente * 1.6
	pos_mina.x = clampf(pos_mina.x, -36.0, 36.0)
	pos_mina.z = clampf(pos_mina.z, -36.0, 36.0)
	pos_mina.y = global_position.y
	mina.global_position = pos_mina

	mina_asignada = mina
	_tiempo_anim_ataque_montana = 0.45
	AudioManager.reproducir_sfx_3d("mountain_dwarf_build_mine", pos_mina)
	return mina


func _procesar_posicionamiento_ballestero_enano(delta: float) -> void:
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

	if dist_xz < ENANO_DISTANCIA_BALLESTA_MIN:
		aplicar_movimiento_con_evasion(-dir_xz, vel_mov * 0.90, delta)
	elif dist_xz > ENANO_DISTANCIA_BALLESTA_MAX:
		aplicar_movimiento_con_evasion(dir_xz, vel_mov, delta)
	else:
		var tangente: Vector3 = Vector3(-dir_xz.z, 0.0, dir_xz.x) * _direccion_strafe
		aplicar_movimiento_con_evasion(tangente, vel_mov * 0.50, delta)

	if _cooldown_disparo_distancia <= 0.0 and dist_xz <= ENANO_DISTANCIA_BALLESTA_MAX + 3.0:
		_disparar_proyectil_montana(jugador, ENANO_VELOCIDAD_VIROTE, false, false)
		_cooldown_disparo_distancia = ENANO_INTERVALO_BALLESTA


func _procesar_posicionamiento_ingeniero_enano(delta: float) -> void:
	if mina_asignada != null and is_instance_valid(mina_asignada) and not mina_asignada.esta_muerto_enemigo():
		var jugador: Node3D = _obtener_jugador_detectable()
		if jugador != null and global_position.distance_squared_to(jugador.global_position) <= 16.0:
			super._procesar_estado_persecucion(delta)
			return

		var hacia_mina: Vector3 = mina_asignada.global_position - global_position
		hacia_mina.y = 0.0
		if hacia_mina.length() > 3.2:
			var dir_mina: Vector3 = hacia_mina.normalized()
			var vel_ing: float = obtener_velocidad_efectiva()
			aplicar_movimiento_con_evasion(dir_mina, vel_ing, delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		return

	super._procesar_estado_persecucion(delta)


# ============================================================================
# 3. YETI: CICLO FRENESÍ (6.0 s) / EXHAUSTO (4.0 s) Y HOSTILIDAD COLATERAL
# ============================================================================

func _procesar_especial_yeti(delta: float) -> void:
	tiempo_ciclo_yeti -= delta
	if tiempo_ciclo_yeti <= 0.0:
		if en_frenesi_yeti:
			en_frenesi_yeti = false
			exhausto_yeti = true
			tiempo_ciclo_yeti = YETI_DURACION_EXHAUSTO
			_cancelar_ventana_parry()
			if estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY or estado_ia == EstadoIA.ATACANDO:
				estado_ia = EstadoIA.PERSECUCION
			velocity.x = 0.0
			velocity.z = 0.0
			_actualizar_color_ojos_yeti()
			AudioManager.reproducir_sfx_3d("mountain_yeti_exhausted", global_position)
		else:
			en_frenesi_yeti = true
			exhausto_yeti = false
			tiempo_ciclo_yeti = YETI_DURACION_FRENESI
			_actualizar_color_ojos_yeti()
			AudioManager.reproducir_sfx_3d("mountain_yeti_frenzy_roar", global_position)

	if exhausto_yeti:
		velocity.x = 0.0
		velocity.z = 0.0
		return

	# Si el jugador está lejos (> 12.0 m) o invisible mientras está molesto/en frenesí, golpea enemigos cercanos
	_intentar_procesar_hostilidad_colateral_yeti(delta)


func _intentar_procesar_hostilidad_colateral_yeti(delta: float) -> bool:
	if exhausto_yeti or (not en_frenesi_yeti and not ha_recibido_dano_previo):
		return false

	var jugador: Node3D = _obtener_nodo_jugador()
	var jugador_lejos_o_invisible: bool = true
	if jugador != null and _jugador_es_visible(jugador):
		var dist_jugador: float = global_position.distance_to(jugador.global_position)
		jugador_lejos_o_invisible = (dist_jugador > YETI_DISTANCIA_JUGADOR_LEJOS)

	if not jugador_lejos_o_invisible:
		return false

	var victima_cercana: Node3D = _buscar_enemigo_colateral_mas_cercano(YETI_RADIO_HOSTILIDAD_COLATERAL)
	if victima_cercana == null:
		return false

	var hacia_victima: Vector3 = victima_cercana.global_position - global_position
	hacia_victima.y = 0.0
	var dist_victima: float = hacia_victima.length()
	if dist_victima > 0.001:
		var dir_victima: Vector3 = hacia_victima / dist_victima
		_orientar_hacia_direccion(dir_victima, delta * 9.0)
		if dist_victima > _obtener_distancia_ataque():
			var vel_carga: float = obtener_velocidad_efectiva()
			aplicar_movimiento_con_evasion(dir_victima, vel_carga, delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)

	if cooldown_ataque_restante <= 0.0:
		cooldown_ataque_restante = _obtener_intervalo_ataque()
		_tiempo_anim_ataque_montana = 0.36
		if victima_cercana.has_method("recibir_dano"):
			victima_cercana.call("recibir_dano", obtener_dano_efectivo(), "furia_yeti", self)
		AudioManager.reproducir_sfx_3d("mountain_yeti_slam", victima_cercana.global_position)

	return true


func _buscar_enemigo_colateral_mas_cercano(radio_max: float) -> Node3D:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var mejor_objetivo: Node3D = null
	var mejor_dist_sq: float = radio_max * radio_max
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var candidato_3d: Node3D = nodo
		var d_sq: float = global_position.distance_squared_to(candidato_3d.global_position)
		if d_sq <= mejor_dist_sq:
			mejor_dist_sq = d_sq
			mejor_objetivo = candidato_3d

	return mejor_objetivo


# ============================================================================
# 4. WENDIGO: MAGIA PESADA, SOPORTE ALIADO (7.0 s) Y CAMUFLAJE EN ARBUSTOS
# ============================================================================

func _procesar_especial_wendigo(delta: float) -> void:
	if _cooldown_disparo_distancia > 0.0:
		_cooldown_disparo_distancia = maxf(0.0, _cooldown_disparo_distancia - delta)

	if _tiempo_revelado_post_ataque > 0.0:
		_tiempo_revelado_post_ataque = maxf(0.0, _tiempo_revelado_post_ataque - delta)

	_temporizador_soporte_wendigo -= delta
	if _temporizador_soporte_wendigo <= 0.0:
		_temporizador_soporte_wendigo = WENDIGO_INTERVALO_SOPORTE
		_emitir_soporte_wendigo()

	_actualizar_camuflaje_wendigo()


func _procesar_posicionamiento_wendigo(delta: float) -> void:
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
	_orientar_hacia_direccion(dir_xz, delta * 8.0)
	var vel_w: float = obtener_velocidad_efectiva()

	if dist_xz < WENDIGO_DISTANCIA_OPTIMA_MIN:
		aplicar_movimiento_con_evasion(-dir_xz, vel_w * 0.92, delta)
	elif dist_xz > WENDIGO_DISTANCIA_OPTIMA_MAX:
		aplicar_movimiento_con_evasion(dir_xz, vel_w, delta)
	else:
		var tangente: Vector3 = Vector3(-dir_xz.z, 0.0, dir_xz.x) * _direccion_strafe
		aplicar_movimiento_con_evasion(tangente, vel_w * 0.55, delta)

	if _cooldown_disparo_distancia <= 0.0 and dist_xz <= WENDIGO_DISTANCIA_OPTIMA_MAX + 4.0:
		_tiempo_revelado_post_ataque = 1.2
		_establecer_estado_camuflaje(false)
		_disparar_proyectil_montana(jugador, WENDIGO_VELOCIDAD_PROYECTIL, true, true)
		_cooldown_disparo_distancia = WENDIGO_INTERVALO_DISPARO_MAGICO


func _emitir_soporte_wendigo() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = WENDIGO_RADIO_SOPORTE_M * WENDIGO_RADIO_SOPORTE_M
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var aliado_3d: Node3D = nodo
		if global_position.distance_squared_to(aliado_3d.global_position) <= radio_sq:
			if aliado_3d.has_method("aplicar_buff_aliado"):
				aliado_3d.call("aplicar_buff_aliado", WENDIGO_BONUS_SOPORTE_PCT, WENDIGO_DURACION_SOPORTE_S)

	_tiempo_anim_ataque_montana = 0.42
	AudioManager.reproducir_sfx_3d("mountain_wendigo_buff", global_position)


func _actualizar_camuflaje_wendigo() -> void:
	var atacando_ahora: bool = (
		estado_ia == EstadoIA.ATACANDO
		or estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY
		or _tiempo_revelado_post_ataque > 0.0
	)
	if atacando_ahora:
		_establecer_estado_camuflaje(false)
		return

	var jugador: Node3D = _obtener_nodo_jugador()
	if jugador != null and _jugador_es_visible(jugador):
		if global_position.distance_to(jugador.global_position) <= WENDIGO_DISTANCIA_MIN_JUGADOR_CAMUFLAJE:
			_establecer_estado_camuflaje(false)
			return

	var cerca_arbusto: bool = _esta_cerca_arbusto_nevado(WENDIGO_RADIO_ARBUSTO_CAMUFLAJE)
	_establecer_estado_camuflaje(cerca_arbusto)


func _esta_cerca_arbusto_nevado(radio_m: float) -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false

	var radio_sq: float = radio_m * radio_m
	for nodo_arbusto: Node in arbol.get_nodes_in_group(GRUPO_ARBUSTOS_NEVADOS):
		if not (nodo_arbusto is Node3D) or not is_instance_valid(nodo_arbusto):
			continue
		var prop_rec: Variant = nodo_arbusto.get("_recolectado")
		if prop_rec is bool and bool(prop_rec):
			continue
		var arbusto_3d: Node3D = nodo_arbusto
		if global_position.distance_squared_to(arbusto_3d.global_position) < radio_sq:
			return true

	for interactuable: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
		if not (interactuable is WeaponUpgradeNode) or not is_instance_valid(interactuable):
			continue
		var nodo_baya: WeaponUpgradeNode = interactuable
		if nodo_baya._recolectado or nodo_baya.tipo_nodo != "BAYA_CURATIVA":
			continue
		if global_position.distance_squared_to(nodo_baya.global_position) < radio_sq:
			return true

	return false


func _establecer_estado_camuflaje(activo: bool) -> void:
	if esta_camuflado == activo:
		return
	esta_camuflado = activo

	var alfa_objetivo: float = WENDIGO_ALFA_CAMUFLADO if activo else 1.0
	var modo_transparencia: BaseMaterial3D.Transparency = (
		BaseMaterial3D.TRANSPARENCY_ALPHA if activo else BaseMaterial3D.TRANSPARENCY_DISABLED
	)

	if malla_cuerpo != null and malla_cuerpo.material_override is StandardMaterial3D:
		var mat_cuerpo: StandardMaterial3D = malla_cuerpo.material_override as StandardMaterial3D
		mat_cuerpo.transparency = modo_transparencia
		var col_c: Color = mat_cuerpo.albedo_color
		col_c.a = alfa_objetivo
		mat_cuerpo.albedo_color = col_c

	for mat_extra: StandardMaterial3D in _materiales_silueta:
		if mat_extra != null:
			mat_extra.transparency = modo_transparencia
			var col_e: Color = mat_extra.albedo_color
			col_e.a = alfa_objetivo
			mat_extra.albedo_color = col_e

	if is_inside_tree():
		AudioManager.reproducir_sfx_3d("mountain_wendigo_cloak", global_position)


func _disparar_proyectil_montana(
	jugador: Node3D,
	velocidad_proy: float,
	pesado: bool,
	magico: bool
) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null or jugador == null:
		return

	var padre_proyectil: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if padre_proyectil == null:
		padre_proyectil = get_parent()
	if padre_proyectil == null:
		return

	var origen: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
	var destino: Vector3 = jugador.global_position + Vector3(0.0, 1.0, 0.0)
	var dir_tiro: Vector3 = destino - origen
	if dir_tiro.length_squared() <= 0.001:
		dir_tiro = -global_transform.basis.z
	dir_tiro = dir_tiro.normalized()

	var proyectil: ProyectilHostilMontana = ProyectilHostilMontana.new()
	proyectil.direccion_vuelo = dir_tiro
	proyectil.velocidad_lineal = velocidad_proy
	proyectil.dano_impacto = obtener_dano_efectivo()
	proyectil.es_ataque_pesado = pesado
	proyectil.es_magico = magico
	proyectil.emisor = self

	padre_proyectil.add_child(proyectil)
	proyectil.global_position = origen + dir_tiro * 0.65
	_tiempo_anim_ataque_montana = 0.36
	AudioManager.reproducir_sfx_3d("mountain_wendigo_cast" if magico else "mountain_dwarf_crossbow_shoot", origen)


# ============================================================================
# RIGS 3D FACETADOS ARTICULADOS DE MONTAÑAS (FASE 15.1, TEXTURE_FILTER_NEAREST)
# ============================================================================

func _crear_material_montana(
	color: Color,
	rugosidad: float = 0.85,
	metalico: float = 0.0,
	unshaded: bool = false
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	mat.metallic = metalico
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiales_silueta.append(mat)
	return mat


func _crear_pivote_montana(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var piv: Node3D = Node3D.new()
	piv.name = nombre
	piv.position = pos
	padre.add_child(piv)
	return piv


func _agregar_trap_montana(
	padre: Node3D,
	nombre: String,
	ancho_inf: float,
	prof_inf: float,
	ancho_sup: float,
	prof_sup: float,
	alto: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material,
	desp_z: float = 0.0
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		ancho_inf,
		prof_inf,
		ancho_sup,
		prof_sup,
		alto,
		desp_z
	)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_hoja_montana(
	padre: Node3D,
	nombre: String,
	ancho_base: float,
	ancho_punta: float,
	grosor: float,
	largo: float,
	largo_punta: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(
		ancho_base,
		ancho_punta,
		grosor,
		largo,
		largo_punta
	)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_cil_montana(
	padre: Node3D,
	nombre: String,
	r_top: float,
	r_bot: float,
	altura: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material,
	segs: int = 7
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = altura
	cm.radial_segments = segs
	cm.rings = 1
	cm.material = mat
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


func _agregar_box_montana(
	padre: Node3D,
	nombre: String,
	tam: Vector3,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tam
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


func _recolectar_materiales_silueta_recursivo(nodo: Node) -> void:
	if nodo == null or not is_instance_valid(nodo):
		return
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		if mi.material_override is StandardMaterial3D:
			var mat_ov: StandardMaterial3D = mi.material_override as StandardMaterial3D
			if not _materiales_silueta.has(mat_ov):
				_materiales_silueta.append(mat_ov)
		if mi.mesh != null:
			if mi.mesh is PrimitiveMesh:
				var pm: PrimitiveMesh = mi.mesh as PrimitiveMesh
				if pm.material is StandardMaterial3D:
					var mat_pm: StandardMaterial3D = pm.material as StandardMaterial3D
					if not _materiales_silueta.has(mat_pm):
						_materiales_silueta.append(mat_pm)
			var num_sup: int = mi.mesh.get_surface_count()
			for idx_s: int in range(num_sup):
				var mat_s: Material = mi.get_surface_override_material(idx_s)
				if mat_s == null:
					mat_s = mi.mesh.surface_get_material(idx_s)
				if mat_s is StandardMaterial3D:
					var mat_std: StandardMaterial3D = mat_s as StandardMaterial3D
					if not _materiales_silueta.has(mat_std):
						_materiales_silueta.append(mat_std)
	for hijo: Node in nodo.get_children():
		_recolectar_materiales_silueta_recursivo(hijo)


func _construir_silueta_montana() -> void:
	if _silueta_montana_construida or raiz_visual == null:
		return
	_silueta_montana_construida = true
	_materiales_silueta.clear()
	_materiales_ojos_yeti.clear()

	if malla_cuerpo != null:
		malla_cuerpo.visible = false

	_rig_montana_root = Node3D.new()
	_rig_montana_root.name = "MountainRigRoot"
	_rig_montana_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_montana_root)

	match enemy_id:
		"golemitas_hielo":
			_construir_rig_golemita()
		"enanos":
			_construir_rig_enano()
		"yeti":
			_construir_rig_yeti()
		"wendigo":
			_construir_rig_wendigo()
		_:
			_construir_rig_golemita()

	_recolectar_materiales_silueta_recursivo(_rig_montana_root)
	registrar_mallas_feedback_dano(_rig_montana_root)
	_animar_rig_montana(0.0)


func _construir_rig_golemita() -> void:
	fijar_escala_base_visual(GOLEMITA_ESCALA)
	var mat_hielo_acero: StandardMaterial3D = _crear_material_montana(Color(0.38, 0.64, 0.84, 1.0), 0.30, 0.22)
	var mat_cristal: StandardMaterial3D = _crear_material_montana(Color(0.58, 0.90, 1.0, 1.0), 0.22, 0.16)
	var mat_roca_fria: StandardMaterial3D = _crear_material_montana(Color(0.24, 0.34, 0.46, 1.0), 0.72, 0.12)
	var mat_runa_cian: StandardMaterial3D = _crear_material_montana(Color(0.24, 0.96, 1.0, 1.0), 0.12, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_cristal

	# Piernas prismáticas angulosas de hielo azul-acero (pies en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotL", Vector3(-0.20, 0.56, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotR", Vector3(0.20, 0.56, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_trap_montana(piv_p, "IceThighMesh", 0.16, 0.18, 0.22, 0.22, 0.28, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, mat_hielo_acero)
		_agregar_trap_montana(piv_p, "IceShinMesh", 0.21, 0.23, 0.15, 0.17, 0.28, Vector3(0.0, -0.42, -0.02), Vector3.ZERO, mat_roca_fria, -0.02)
		_agregar_trap_montana(piv_p, "IceFootShard", 0.24, 0.30, 0.18, 0.20, 0.10, Vector3(0.0, -0.51, -0.04), Vector3.ZERO, mat_cristal)

	# Torso en diamante/octágono irregular con núcleo rúnico cian y fragmentos cristalinos (IceGolemiteShardMesh)
	_altura_base_cuerpo_rig = 0.56
	_rig_cuerpo_pivot = _crear_pivote_montana(_rig_montana_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_montana(_rig_cuerpo_pivot, "GolemiteWaistMesh", 0.34, 0.28, 0.54, 0.42, 0.30, Vector3(0.0, 0.15, 0.0), Vector3.ZERO, mat_roca_fria)
	_agregar_trap_montana(_rig_cuerpo_pivot, "GolemiteChestMesh", 0.58, 0.44, 0.72, 0.48, 0.52, Vector3(0.0, 0.52, 0.0), Vector3.ZERO, mat_hielo_acero, -0.04)
	_agregar_trap_montana(_rig_cuerpo_pivot, "GolemiteChestBevelFront", 0.36, 0.14, 0.50, 0.16, 0.36, Vector3(0.0, 0.52, -0.22), Vector3(-10.0, 0.0, 0.0), mat_cristal)
	_agregar_hoja_montana(_rig_cuerpo_pivot, "GolemiteCoreRuneTop", 0.18, 0.12, 0.10, 0.08, 0.14, Vector3(0.0, 0.52, -0.30), Vector3.ZERO, mat_runa_cian)
	_agregar_hoja_montana(_rig_cuerpo_pivot, "GolemiteCoreRuneBot", 0.18, 0.10, 0.10, 0.06, 0.12, Vector3(0.0, 0.52, -0.30), Vector3(180.0, 0.0, 0.0), mat_runa_cian)

	# Fragmento cristalino principal en espalda/hombro superior (conservando nombre exacto IceGolemiteShardMesh)
	_agregar_hoja_montana(
		_rig_cuerpo_pivot,
		"IceGolemiteShardMesh",
		0.34,
		0.18,
		0.28,
		0.28,
		0.44,
		Vector3(0.0, 0.78, 0.16),
		Vector3(24.0, 0.0, 0.0),
		mat_cristal
	)
	_agregar_hoja_montana(_rig_cuerpo_pivot, "GolemiteShoulderShardL", 0.22, 0.12, 0.18, 0.20, 0.30, Vector3(-0.34, 0.74, 0.08), Vector3(16.0, 0.0, 28.0), mat_cristal)
	_agregar_hoja_montana(_rig_cuerpo_pivot, "GolemiteShoulderShardR", 0.22, 0.12, 0.18, 0.20, 0.30, Vector3(0.34, 0.74, 0.08), Vector3(16.0, 0.0, -28.0), mat_cristal)

	# Cabeza poliédrica angular con visera de escarcha y 2 ojos cian emisivos
	_rig_cabeza_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.80, -0.04))
	_agregar_trap_montana(_rig_cabeza_pivot, "GolemiteHeadMesh", 0.34, 0.34, 0.26, 0.28, 0.34, Vector3(0.0, 0.17, 0.0), Vector3.ZERO, mat_hielo_acero, -0.02)
	_agregar_trap_montana(_rig_cabeza_pivot, "GolemiteFrostVisor", 0.38, 0.12, 0.32, 0.14, 0.11, Vector3(0.0, 0.25, -0.15), Vector3(12.0, 0.0, 0.0), mat_cristal)
	_agregar_box_montana(_rig_cabeza_pivot, "GolemiteEyeL", Vector3(0.082, 0.048, 0.04), Vector3(-0.085, 0.18, -0.18), Vector3(0.0, 0.0, -14.0), mat_runa_cian)
	_agregar_box_montana(_rig_cabeza_pivot, "GolemiteEyeR", Vector3(0.082, 0.048, 0.04), Vector3(0.085, 0.18, -0.18), Vector3(0.0, 0.0, 14.0), mat_runa_cian)

	# Antebrazos pesados terminados en puños de cristal facetado
	_rig_brazo_izq_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.44, 0.68, 0.0))
	_rig_brazo_der_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.44, 0.68, 0.0))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var s_b: float = -1.0 if piv_b == _rig_brazo_izq_pivot else 1.0
		_agregar_trap_montana(piv_b, "GolemiteUpperArm", 0.17, 0.18, 0.22, 0.22, 0.28, Vector3(s_b * 0.04, -0.13, 0.0), Vector3(0.0, 0.0, s_b * -10.0), mat_roca_fria)
		_agregar_trap_montana(piv_b, "GolemiteForearm", 0.26, 0.28, 0.19, 0.20, 0.36, Vector3(s_b * 0.06, -0.44, -0.04), Vector3(-10.0, 0.0, 0.0), mat_hielo_acero)
		_agregar_trap_montana(piv_b, "GolemiteCrystalFist", 0.30, 0.32, 0.24, 0.26, 0.24, Vector3(s_b * 0.06, -0.66, -0.08), Vector3.ZERO, mat_cristal)
		_agregar_hoja_montana(piv_b, "GolemiteKnuckleSpike", 0.10, 0.04, 0.09, 0.08, 0.12, Vector3(s_b * 0.06, -0.76, -0.16), Vector3(-115.0, 0.0, 0.0), mat_runa_cian)

	_socket_arma_izq = _crear_pivote_montana(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(-0.06, -0.66, -0.08))
	_socket_arma_der = _crear_pivote_montana(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.06, -0.66, -0.08))


func _construir_rig_enano() -> void:
	fijar_escala_base_visual(Vector3(0.92, 0.85, 0.92))
	var mat_cota: StandardMaterial3D = _crear_material_montana(Color(0.42, 0.47, 0.54, 1.0), 0.48, 0.64)
	var mat_acero: StandardMaterial3D = _crear_material_montana(Color(0.68, 0.74, 0.80, 1.0), 0.34, 0.78)
	var mat_bronce: StandardMaterial3D = _crear_material_montana(Color(0.78, 0.54, 0.22, 1.0), 0.38, 0.74)
	var mat_oro_casco: StandardMaterial3D = _crear_material_montana(Color(0.95, 0.76, 0.20, 1.0), 0.32, 0.80)
	var mat_cuero: StandardMaterial3D = _crear_material_montana(Color(0.32, 0.20, 0.11, 1.0), 0.88)
	var mat_roble: StandardMaterial3D = _crear_material_montana(Color(0.46, 0.29, 0.14, 1.0), 0.90)
	var mat_piel: StandardMaterial3D = _crear_material_montana(Color(0.92, 0.73, 0.58, 1.0), 0.82)
	var mat_barba: StandardMaterial3D = _crear_material_montana(Color(0.76, 0.36, 0.14, 1.0), 0.90)
	var mat_ojo: StandardMaterial3D = _crear_material_montana(Color(0.09, 0.08, 0.10, 1.0), 0.40)
	var mat_lampara: StandardMaterial3D = _crear_material_montana(Color(1.0, 0.88, 0.34, 1.0), 0.12, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_cota

	# Piernas cortas y anchas con botas acorazadas de hierro (base en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotL", Vector3(-0.19, 0.46, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotR", Vector3(0.19, 0.46, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_trap_montana(piv_p, "DwarfGreaveMesh", 0.19, 0.21, 0.22, 0.23, 0.28, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, mat_cota)
		_agregar_trap_montana(piv_p, "DwarfIronBootMesh", 0.24, 0.33, 0.19, 0.24, 0.18, Vector3(0.0, -0.37, -0.04), Vector3.ZERO, mat_acero, 0.02)
		_agregar_trap_montana(piv_p, "DwarfBootTrim", 0.25, 0.10, 0.22, 0.09, 0.08, Vector3(0.0, -0.40, -0.17), Vector3.ZERO, mat_bronce)

	# Torso ancho en barril facetado con cota de malla, peto con ribetes de bronce, cinturón y hombreras angulares
	_altura_base_cuerpo_rig = 0.46
	_rig_cuerpo_pivot = _crear_pivote_montana(_rig_montana_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfBarrelTorsoMesh", 0.56, 0.42, 0.68, 0.48, 0.64, Vector3(0.0, 0.34, 0.0), Vector3.ZERO, mat_cota)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfBreastplateMesh", 0.46, 0.14, 0.58, 0.16, 0.44, Vector3(0.0, 0.40, -0.22), Vector3(-6.0, 0.0, 0.0), mat_acero)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfBronzeTrimTop", 0.56, 0.18, 0.60, 0.18, 0.075, Vector3(0.0, 0.60, -0.22), Vector3.ZERO, mat_bronce)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfWideBeltMesh", 0.60, 0.46, 0.58, 0.45, 0.14, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, mat_cuero)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfRunicBuckle", 0.18, 0.08, 0.20, 0.08, 0.15, Vector3(0.0, 0.10, -0.24), Vector3.ZERO, mat_bronce)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfPauldronL", 0.26, 0.34, 0.18, 0.24, 0.18, Vector3(-0.42, 0.62, 0.0), Vector3(0.0, 0.0, 26.0), mat_acero)
	_agregar_trap_montana(_rig_cuerpo_pivot, "DwarfPauldronR", 0.26, 0.34, 0.18, 0.24, 0.18, Vector3(0.42, 0.62, 0.0), Vector3(0.0, 0.0, -26.0), mat_acero)

	# Mochila minera de Ingeniero (tablones, picos de repuesto y linterna cálida)
	_nodo_mochila_ingeniero = _crear_pivote_montana(_rig_cuerpo_pivot, "DwarfEngineerBackpack", Vector3(0.0, 0.40, 0.30))
	_agregar_trap_montana(_nodo_mochila_ingeniero, "MinerPackBody", 0.46, 0.24, 0.52, 0.28, 0.52, Vector3(0.0, 0.0, 0.0), Vector3(-6.0, 0.0, 0.0), mat_cuero)
	for idx_tab: int in range(3):
		var tx: float = -0.14 + float(idx_tab) * 0.14
		_agregar_trap_montana(_nodo_mochila_ingeniero, "MinerPackPlank_%d" % idx_tab, 0.10, 0.06, 0.10, 0.06, 0.66, Vector3(tx, 0.12, 0.13), Vector3(-8.0, 0.0, float(idx_tab - 1) * -5.0), mat_roble)
	_agregar_cil_montana(_nodo_mochila_ingeniero, "MinerSparePickHandle", 0.024, 0.026, 0.62, Vector3(-0.18, 0.16, 0.15), Vector3(0.0, 0.0, 32.0), mat_roble, 6)
	_agregar_hoja_montana(_nodo_mochila_ingeniero, "MinerSparePickTip", 0.06, 0.03, 0.045, 0.10, 0.12, Vector3(-0.30, 0.42, 0.15), Vector3(0.0, 0.0, 118.0), mat_acero)
	_agregar_trap_montana(_nodo_mochila_ingeniero, "MinerLanternFrame", 0.13, 0.13, 0.11, 0.11, 0.18, Vector3(0.24, 0.24, 0.14), Vector3.ZERO, mat_bronce)
	_agregar_box_montana(_nodo_mochila_ingeniero, "MinerLanternGlow", Vector3(0.095, 0.11, 0.095), Vector3(0.24, 0.24, 0.14), Vector3.ZERO, mat_lampara)
	_nodo_mochila_ingeniero.visible = (rol_enano == "INGENIERO")

	# Cabeza: rostro robusto, nariz marcada, cejas espesas, barba trenzada en 3 planos (DwarfBeardMesh) y cascos
	_rig_cabeza_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.68, -0.02))
	_agregar_trap_montana(_rig_cabeza_pivot, "DwarfHeadMesh", 0.34, 0.34, 0.38, 0.36, 0.36, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, mat_piel)
	_agregar_trap_montana(_rig_cabeza_pivot, "DwarfNoseMesh", 0.11, 0.12, 0.08, 0.09, 0.11, Vector3(0.0, 0.16, -0.21), Vector3(-16.0, 0.0, 0.0), mat_piel)
	_agregar_trap_montana(_rig_cabeza_pivot, "DwarfBrowL", 0.14, 0.07, 0.13, 0.06, 0.05, Vector3(-0.10, 0.25, -0.19), Vector3(0.0, 0.0, 12.0), mat_barba)
	_agregar_trap_montana(_rig_cabeza_pivot, "DwarfBrowR", 0.14, 0.07, 0.13, 0.06, 0.05, Vector3(0.10, 0.25, -0.19), Vector3(0.0, 0.0, -12.0), mat_barba)
	_agregar_box_montana(_rig_cabeza_pivot, "DwarfEyeL", Vector3(0.055, 0.040, 0.03), Vector3(-0.09, 0.20, -0.185), Vector3.ZERO, mat_ojo)
	_agregar_box_montana(_rig_cabeza_pivot, "DwarfEyeR", Vector3(0.055, 0.040, 0.03), Vector3(0.09, 0.20, -0.185), Vector3.ZERO, mat_ojo)

	# Barba trenzada angular en 3 planos diagonales (conservando nombre exacto DwarfBeardMesh)
	var barba_centro: MeshInstance3D = _agregar_trap_montana(
		_rig_cabeza_pivot,
		"DwarfBeardMesh",
		0.22,
		0.11,
		0.36,
		0.15,
		0.48,
		Vector3(0.0, -0.10, -0.21),
		Vector3(14.0, 0.0, 0.0),
		mat_barba,
		-0.02
	)
	_agregar_trap_montana(barba_centro, "DwarfBeardBraidL", 0.12, 0.10, 0.16, 0.12, 0.36, Vector3(-0.15, 0.03, 0.04), Vector3(6.0, 22.0, -14.0), mat_barba)
	_agregar_trap_montana(barba_centro, "DwarfBeardBraidR", 0.12, 0.10, 0.16, 0.12, 0.36, Vector3(0.15, 0.03, 0.04), Vector3(6.0, -22.0, 14.0), mat_barba)
	_agregar_trap_montana(barba_centro, "DwarfBeardClasp", 0.16, 0.13, 0.16, 0.13, 0.065, Vector3(0.0, -0.12, -0.02), Vector3.ZERO, mat_bronce)

	# Casco metálico estándar con placas laterales (visible cuando no es INGENIERO)
	_nodo_casco_estandar_enano = _crear_pivote_montana(_rig_cabeza_pivot, "DwarfStandardHelmetRoot", Vector3(0.0, 0.32, 0.0))
	_agregar_trap_montana(_nodo_casco_estandar_enano, "DwarfHelmetDome", 0.44, 0.44, 0.32, 0.34, 0.24, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, mat_acero)
	_agregar_trap_montana(_nodo_casco_estandar_enano, "DwarfHelmetRim", 0.48, 0.48, 0.45, 0.45, 0.06, Vector3(0.0, -0.02, 0.0), Vector3.ZERO, mat_bronce)
	_agregar_trap_montana(_nodo_casco_estandar_enano, "DwarfHelmetCheekL", 0.06, 0.18, 0.07, 0.22, 0.22, Vector3(-0.21, -0.11, -0.04), Vector3(0.0, 0.0, 8.0), mat_acero)
	_agregar_trap_montana(_nodo_casco_estandar_enano, "DwarfHelmetCheekR", 0.06, 0.18, 0.07, 0.22, 0.22, Vector3(0.21, -0.11, -0.04), Vector3(0.0, 0.0, -8.0), mat_acero)
	_nodo_casco_estandar_enano.visible = (rol_enano != "INGENIERO")

	# Casco dorado de Ingeniero con visor y lámpara emisiva (conservando nombre exacto DwarfEngineerHelmetMesh)
	_nodo_casco_ingeniero = _agregar_trap_montana(
		_rig_cabeza_pivot,
		"DwarfEngineerHelmetMesh",
		0.46,
		0.46,
		0.34,
		0.36,
		0.26,
		Vector3(0.0, 0.40, 0.0),
		Vector3.ZERO,
		mat_oro_casco
	)
	_agregar_trap_montana(_nodo_casco_ingeniero, "EngineerHelmetVisor", 0.44, 0.14, 0.48, 0.16, 0.06, Vector3(0.0, -0.09, -0.22), Vector3(14.0, 0.0, 0.0), mat_bronce)
	_agregar_cil_montana(_nodo_casco_ingeniero, "EngineerHelmetLampHousing", 0.085, 0.085, 0.08, Vector3(0.0, 0.02, -0.22), Vector3(90.0, 0.0, 0.0), mat_acero, 7)
	_agregar_cil_montana(_nodo_casco_ingeniero, "EngineerHelmetLampGlow", 0.062, 0.062, 0.04, Vector3(0.0, 0.02, -0.26), Vector3(90.0, 0.0, 0.0), mat_lampara, 7)
	_nodo_casco_ingeniero.visible = (rol_enano == "INGENIERO")

	# Brazos robustos con WeaponHandSocketR -> DwarfWeaponRoot y WeaponHandSocketL -> Escudo enano
	_rig_brazo_izq_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.42, 0.56, -0.02))
	_rig_brazo_der_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.42, 0.56, -0.02))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		_agregar_trap_montana(piv_b, "DwarfUpperArm", 0.16, 0.17, 0.19, 0.20, 0.24, Vector3(0.0, -0.12, 0.0), Vector3.ZERO, mat_cota)
		_agregar_trap_montana(piv_b, "DwarfForearm", 0.18, 0.19, 0.15, 0.16, 0.24, Vector3(0.0, -0.34, -0.03), Vector3(-12.0, 0.0, 0.0), mat_acero)
		_agregar_trap_montana(piv_b, "DwarfGauntletHand", 0.15, 0.16, 0.14, 0.15, 0.12, Vector3(0.0, -0.46, -0.06), Vector3.ZERO, mat_cuero)

	_socket_arma_der = _crear_pivote_montana(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.0, -0.46, -0.06))
	_nodo_arma_enano = _crear_pivote_montana(_socket_arma_der, "DwarfWeaponRoot", Vector3.ZERO)

	_socket_arma_izq = _crear_pivote_montana(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(0.0, -0.46, -0.06))
	_nodo_escudo_enano = _crear_pivote_montana(_socket_arma_izq, "DwarfShieldRoot", Vector3(-0.08, 0.02, -0.08))
	_agregar_cil_montana(_nodo_escudo_enano, "DwarfShieldWoodFace", 0.28, 0.28, 0.055, Vector3.ZERO, Vector3(0.0, 0.0, 90.0), mat_roble, 8)
	_agregar_cil_montana(_nodo_escudo_enano, "DwarfShieldIronRim", 0.31, 0.31, 0.035, Vector3(0.01, 0.0, 0.0), Vector3(0.0, 0.0, 90.0), mat_acero, 8)
	_agregar_trap_montana(_nodo_escudo_enano, "DwarfShieldBoss", 0.13, 0.13, 0.06, 0.06, 0.09, Vector3(-0.05, 0.0, 0.0), Vector3(0.0, 0.0, 90.0), mat_bronce)

	_actualizar_equipo_visual_enano()


func _actualizar_equipo_visual_enano() -> void:
	if _nodo_casco_ingeniero != null and is_instance_valid(_nodo_casco_ingeniero):
		_nodo_casco_ingeniero.visible = (rol_enano == "INGENIERO")
	if _nodo_casco_estandar_enano != null and is_instance_valid(_nodo_casco_estandar_enano):
		_nodo_casco_estandar_enano.visible = (rol_enano != "INGENIERO")
	if _nodo_mochila_ingeniero != null and is_instance_valid(_nodo_mochila_ingeniero):
		_nodo_mochila_ingeniero.visible = (rol_enano == "INGENIERO")
	if _nodo_escudo_enano != null and is_instance_valid(_nodo_escudo_enano):
		_nodo_escudo_enano.visible = (rol_enano == "MELEE_HACHA")

	if _nodo_arma_enano != null and is_instance_valid(_nodo_arma_enano):
		for hijo: Node in _nodo_arma_enano.get_children():
			_nodo_arma_enano.remove_child(hijo)
			hijo.queue_free()

		var clave_arma: String = "hacha_enano"
		var rot_arma_deg: Vector3 = Vector3(-76.0, 0.0, 0.0)
		if rol_enano == "TIRADOR_BALLESTA":
			clave_arma = "ballesta_enano"
			rot_arma_deg = Vector3(-28.0, 0.0, 0.0)
		elif rol_enano == "INGENIERO":
			clave_arma = "pico_ingeniero_enano"
			rot_arma_deg = Vector3(-74.0, 0.0, 0.0)

		var arma_inst: Node3D = LowPolyModelFactory.construir_arma_enemigo_montana(clave_arma)
		arma_inst.position = Vector3.ZERO
		arma_inst.rotation_degrees = Vector3.ZERO
		_nodo_arma_enano.position = Vector3.ZERO
		_nodo_arma_enano.rotation_degrees = rot_arma_deg
		_nodo_arma_enano.add_child(arma_inst)

	if _rig_montana_root != null and is_instance_valid(_rig_montana_root):
		_recolectar_materiales_silueta_recursivo(_rig_montana_root)
		registrar_mallas_feedback_dano(_rig_montana_root)


func _construir_rig_wendigo() -> void:
	fijar_escala_base_visual(Vector3(1.05, 1.25, 1.05))
	var mat_cuerpo: StandardMaterial3D = _crear_material_montana(Color(0.22, 0.30, 0.40, 1.0), 0.90)
	var mat_pelaje_helado: StandardMaterial3D = _crear_material_montana(Color(0.56, 0.64, 0.72, 1.0), 0.94)
	var mat_hueso: StandardMaterial3D = _crear_material_montana(Color(0.86, 0.88, 0.82, 1.0), 0.76)
	var mat_cuenca: StandardMaterial3D = _crear_material_montana(Color(0.05, 0.07, 0.11, 1.0), 0.95)
	var mat_pezuna: StandardMaterial3D = _crear_material_montana(Color(0.10, 0.12, 0.15, 1.0), 0.65)
	var mat_ojo_espectral: StandardMaterial3D = _crear_material_montana(Color(0.28, 0.92, 1.0, 1.0), 0.12, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_cuerpo

	# Piernas largas, delgadas y digitígradas con pezuñas oscuras (y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotL", Vector3(-0.17, 0.86, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotR", Vector3(0.17, 0.86, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_trap_montana(piv_p, "WendigoThigh", 0.10, 0.12, 0.13, 0.14, 0.36, Vector3(0.0, -0.16, -0.06), Vector3(-24.0, 0.0, 0.0), mat_cuerpo)
		_agregar_trap_montana(piv_p, "WendigoShin", 0.075, 0.085, 0.10, 0.11, 0.34, Vector3(0.0, -0.46, 0.02), Vector3(26.0, 0.0, 0.0), mat_cuerpo)
		_agregar_trap_montana(piv_p, "WendigoMetatarsus", 0.065, 0.075, 0.075, 0.085, 0.24, Vector3(0.0, -0.71, -0.01), Vector3(-16.0, 0.0, 0.0), mat_pelaje_helado)
		_agregar_trap_montana(piv_p, "WendigoHoof", 0.10, 0.16, 0.075, 0.11, 0.09, Vector3(0.0, -0.815, -0.06), Vector3.ZERO, mat_pezuna)

	# Torso delgado encorvado con caja torácica ósea visible y jirones de pelaje gris helado
	_altura_base_cuerpo_rig = 0.86
	_rig_cuerpo_pivot = _crear_pivote_montana(_rig_montana_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoWaistMesh", 0.24, 0.18, 0.30, 0.22, 0.30, Vector3(0.0, 0.15, 0.0), Vector3(-12.0, 0.0, 0.0), mat_cuerpo)
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoChestMesh", 0.30, 0.22, 0.46, 0.28, 0.44, Vector3(0.0, 0.48, -0.06), Vector3(-18.0, 0.0, 0.0), mat_cuerpo, -0.04)
	for idx_cost: int in range(3):
		var cy: float = 0.34 + float(idx_cost) * 0.11
		var ancho_c: float = 0.28 + float(idx_cost) * 0.05
		_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoRib_%d" % idx_cost, ancho_c, 0.055, ancho_c * 0.94, 0.055, 0.045, Vector3(0.0, cy, -0.17 - float(idx_cost) * 0.015), Vector3(-18.0, 0.0, 0.0), mat_hueso)
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoSpineRidge", 0.14, 0.12, 0.10, 0.10, 0.62, Vector3(0.0, 0.44, 0.13), Vector3(-16.0, 0.0, 0.0), mat_hueso)
	# Jirones de pelaje helado sobre hombros y espalda
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoFurMantleBack", 0.46, 0.12, 0.54, 0.16, 0.48, Vector3(0.0, 0.48, 0.18), Vector3(-14.0, 0.0, 0.0), mat_pelaje_helado)
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoFurShoulderL", 0.26, 0.28, 0.14, 0.20, 0.18, Vector3(-0.30, 0.68, -0.06), Vector3(0.0, 0.0, 26.0), mat_pelaje_helado)
	_agregar_trap_montana(_rig_cuerpo_pivot, "WendigoFurShoulderR", 0.26, 0.28, 0.14, 0.20, 0.18, Vector3(0.30, 0.68, -0.06), Vector3(0.0, 0.0, -26.0), mat_pelaje_helado)

	# Cráneo alargado de ciervo/alce facetado con cuencas profundas, ojos espectrales y cornamenta ramificada de 3 puntas por lado
	_rig_cabeza_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.72, -0.16))
	var craneo: MeshInstance3D = _agregar_trap_montana(
		_rig_cabeza_pivot,
		"WendigoSkullMesh",
		0.28,
		0.38,
		0.24,
		0.32,
		0.30,
		Vector3(0.0, 0.16, -0.04),
		Vector3(10.0, 0.0, 0.0),
		mat_hueso,
		-0.04
	)
	_agregar_trap_montana(craneo, "WendigoSnoutMesh", 0.14, 0.34, 0.18, 0.24, 0.15, Vector3(0.0, -0.04, -0.26), Vector3(12.0, 0.0, 0.0), mat_hueso)
	_agregar_trap_montana(craneo, "WendigoLowerJaw", 0.12, 0.26, 0.15, 0.22, 0.075, Vector3(0.0, -0.14, -0.20), Vector3(-6.0, 0.0, 0.0), mat_hueso)
	_agregar_box_montana(craneo, "WendigoEyeSocketL", Vector3(0.085, 0.075, 0.05), Vector3(-0.105, 0.03, -0.18), Vector3(0.0, 18.0, 0.0), mat_cuenca)
	_agregar_box_montana(craneo, "WendigoEyeSocketR", Vector3(0.085, 0.075, 0.05), Vector3(0.105, 0.03, -0.18), Vector3(0.0, -18.0, 0.0), mat_cuenca)
	_agregar_box_montana(craneo, "WendigoEyeL", Vector3(0.052, 0.038, 0.04), Vector3(-0.105, 0.03, -0.20), Vector3(0.0, 18.0, -10.0), mat_ojo_espectral)
	_agregar_box_montana(craneo, "WendigoEyeR", Vector3(0.052, 0.038, 0.04), Vector3(0.105, 0.03, -0.20), Vector3(0.0, -18.0, 10.0), mat_ojo_espectral)

	for signo_a: float in [-1.0, 1.0]:
		var sufijo_a: String = "L" if signo_a < 0.0 else "R"
		var asta: MeshInstance3D = _agregar_trap_montana(
			_rig_cabeza_pivot,
			"WendigoAntler" + sufijo_a,
			0.058,
			0.058,
			0.034,
			0.034,
			0.44,
			Vector3(signo_a * 0.18, 0.44, -0.02),
			Vector3(12.0, 0.0, -signo_a * 32.0),
			mat_hueso
		)
		_agregar_trap_montana(asta, "AntlerTineFront_" + sufijo_a, 0.036, 0.036, 0.014, 0.014, 0.24, Vector3(signo_a * 0.02, 0.06, -0.09), Vector3(-42.0, 0.0, -signo_a * 8.0), mat_hueso)
		_agregar_trap_montana(asta, "AntlerTineMid_" + sufijo_a, 0.034, 0.034, 0.012, 0.012, 0.28, Vector3(signo_a * 0.09, 0.20, -0.03), Vector3(-16.0, 0.0, -signo_a * 36.0), mat_hueso)
		_agregar_trap_montana(asta, "AntlerTineTop_" + sufijo_a, 0.032, 0.032, 0.010, 0.010, 0.30, Vector3(-signo_a * 0.02, 0.32, 0.03), Vector3(14.0, 0.0, signo_a * 12.0), mat_hueso)

	# Brazos largos huesudos con garras afiladas y WeaponHandSocketR portando "baston_wendigo"
	_rig_brazo_izq_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.30, 0.62, -0.08))
	_rig_brazo_der_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.30, 0.62, -0.08))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		_agregar_trap_montana(piv_b, "WendigoUpperArm", 0.075, 0.080, 0.095, 0.100, 0.38, Vector3(0.0, -0.18, 0.0), Vector3.ZERO, mat_cuerpo)
		_agregar_trap_montana(piv_b, "WendigoForearm", 0.068, 0.072, 0.080, 0.084, 0.40, Vector3(0.0, -0.52, -0.06), Vector3(-18.0, 0.0, 0.0), mat_pelaje_helado)
		_agregar_trap_montana(piv_b, "WendigoClawedHand", 0.09, 0.10, 0.08, 0.09, 0.11, Vector3(0.0, -0.73, -0.12), Vector3.ZERO, mat_hueso)
		for idx_g: int in range(3):
			var off_g: float = float(idx_g - 1) * 0.034
			_agregar_hoja_montana(piv_b, "WendigoClaw_%d" % idx_g, 0.022, 0.008, 0.020, 0.05, 0.08, Vector3(off_g, -0.79, -0.15), Vector3(-148.0, 0.0, 0.0), mat_pezuna)

	_socket_arma_izq = _crear_pivote_montana(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(0.0, -0.73, -0.12))
	_socket_arma_der = _crear_pivote_montana(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.0, -0.73, -0.12))
	var baston_w: Node3D = LowPolyModelFactory.construir_arma_enemigo_montana("baston_wendigo")
	baston_w.position = Vector3.ZERO
	baston_w.rotation_degrees = Vector3(-16.0, 0.0, 0.0)
	_socket_arma_der.add_child(baston_w)


func _construir_rig_yeti() -> void:
	fijar_escala_base_visual(YETI_ESCALA)
	var mat_pelaje: StandardMaterial3D = _crear_material_montana(Color(0.88, 0.93, 0.98, 1.0), 0.92)
	var mat_pelaje_sombra: StandardMaterial3D = _crear_material_montana(Color(0.68, 0.76, 0.86, 1.0), 0.94)
	var mat_piel_fria: StandardMaterial3D = _crear_material_montana(Color(0.46, 0.56, 0.68, 1.0), 0.84)
	var mat_hielo_placa: StandardMaterial3D = _crear_material_montana(Color(0.44, 0.78, 0.96, 1.0), 0.24, 0.18)
	var mat_cuerno: StandardMaterial3D = _crear_material_montana(Color(0.28, 0.44, 0.60, 1.0), 0.55)
	var mat_colmillo: StandardMaterial3D = _crear_material_montana(Color(0.95, 0.94, 0.88, 1.0), 0.55)
	var mat_garra: StandardMaterial3D = _crear_material_montana(Color(0.26, 0.54, 0.76, 1.0), 0.35, 0.25)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_pelaje

	# Muslos y patas masivas con zarpas azuladas (pies en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotL", Vector3(-0.26, 0.58, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_montana(_rig_montana_root, "LegPivotR", Vector3(0.26, 0.58, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_trap_montana(piv_p, "YetiThighMesh", 0.24, 0.26, 0.32, 0.32, 0.32, Vector3(0.0, -0.15, 0.0), Vector3.ZERO, mat_pelaje)
		_agregar_trap_montana(piv_p, "YetiLowerLegMesh", 0.26, 0.28, 0.22, 0.24, 0.28, Vector3(0.0, -0.42, -0.02), Vector3.ZERO, mat_pelaje_sombra)
		_agregar_trap_montana(piv_p, "YetiPawMesh", 0.30, 0.38, 0.24, 0.28, 0.11, Vector3(0.0, -0.525, -0.06), Vector3.ZERO, mat_piel_fria)
		for idx_z: int in range(3):
			_agregar_hoja_montana(piv_p, "YetiFootClaw_%d" % idx_z, 0.045, 0.018, 0.04, 0.05, 0.08, Vector3(float(idx_z - 1) * 0.085, -0.54, -0.24), Vector3(-86.0, 0.0, 0.0), mat_garra)

	# Pecho gigantesco en V con joroba dorsal erizada y placas de hielo en los hombros
	_altura_base_cuerpo_rig = 0.58
	_rig_cuerpo_pivot = _crear_pivote_montana(_rig_montana_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_trap_montana(_rig_cuerpo_pivot, "YetiWaistMesh", 0.54, 0.44, 0.72, 0.52, 0.34, Vector3(0.0, 0.17, 0.0), Vector3.ZERO, mat_pelaje_sombra)
	_agregar_trap_montana(_rig_cuerpo_pivot, "YetiChestVMesh", 0.72, 0.52, 1.02, 0.64, 0.64, Vector3(0.0, 0.62, -0.04), Vector3(-8.0, 0.0, 0.0), mat_pelaje, -0.06)
	_agregar_trap_montana(_rig_cuerpo_pivot, "YetiDorsalHumpMesh", 0.68, 0.34, 0.46, 0.22, 0.52, Vector3(0.0, 0.82, 0.22), Vector3(-24.0, 0.0, 0.0), mat_pelaje_sombra)
	_agregar_hoja_montana(_rig_cuerpo_pivot, "YetiBackIceCrest", 0.24, 0.12, 0.18, 0.16, 0.24, Vector3(0.0, 0.96, 0.26), Vector3(32.0, 0.0, 0.0), mat_hielo_placa)

	for signo_x: float in [-1.0, 1.0]:
		var suf_x: String = "L" if signo_x < 0.0 else "R"
		var hombro_y: MeshInstance3D = _agregar_trap_montana(
			_rig_cuerpo_pivot,
			"YetiShoulder" + suf_x,
			0.34,
			0.40,
			0.24,
			0.28,
			0.28,
			Vector3(signo_x * 0.54, 0.88, -0.02),
			Vector3(0.0, 0.0, -signo_x * 22.0),
			mat_pelaje
		)
		_agregar_hoja_montana(hombro_y, "YetiIcePlate_" + suf_x, 0.20, 0.10, 0.16, 0.16, 0.24, Vector3(signo_x * 0.06, 0.14, 0.02), Vector3(10.0, 0.0, -signo_x * 30.0), mat_hielo_placa)

	# Cabeza feroz semihundida, mandíbula prominente con 2 colmillos, cuernos curvos y ojos dinámicos
	_rig_cabeza_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.88, -0.22))
	_agregar_trap_montana(_rig_cabeza_pivot, "YetiSkullMesh", 0.40, 0.38, 0.34, 0.34, 0.36, Vector3(0.0, 0.16, -0.04), Vector3(8.0, 0.0, 0.0), mat_pelaje)
	_agregar_trap_montana(_rig_cabeza_pivot, "YetiFaceMask", 0.30, 0.14, 0.28, 0.12, 0.22, Vector3(0.0, 0.14, -0.20), Vector3.ZERO, mat_piel_fria)
	_agregar_trap_montana(_rig_cabeza_pivot, "YetiJawMesh", 0.34, 0.24, 0.28, 0.20, 0.14, Vector3(0.0, -0.02, -0.18), Vector3(8.0, 0.0, 0.0), mat_piel_fria, -0.04)
	_agregar_hoja_montana(_rig_cabeza_pivot, "YetiFangL", 0.042, 0.016, 0.04, 0.04, 0.08, Vector3(-0.095, 0.04, -0.28), Vector3(-12.0, 0.0, 10.0), mat_colmillo)
	_agregar_hoja_montana(_rig_cabeza_pivot, "YetiFangR", 0.042, 0.016, 0.04, 0.04, 0.08, Vector3(0.095, 0.04, -0.28), Vector3(-12.0, 0.0, -10.0), mat_colmillo)
	for signo_c: float in [-1.0, 1.0]:
		var suf_c: String = "L" if signo_c < 0.0 else "R"
		var cuerno_base: MeshInstance3D = _agregar_trap_montana(_rig_cabeza_pivot, "YetiHornBase_" + suf_c, 0.11, 0.11, 0.06, 0.06, 0.22, Vector3(signo_c * 0.22, 0.32, -0.06), Vector3(-12.0, 0.0, -signo_c * 42.0), mat_cuerno)
		_agregar_hoja_montana(cuerno_base, "YetiHornTip_" + suf_c, 0.06, 0.02, 0.06, 0.08, 0.14, Vector3(0.0, 0.11, -0.02), Vector3(-24.0, 0.0, signo_c * 22.0), mat_cuerno)

	var mat_ojo_l: StandardMaterial3D = _crear_material_montana(Color(1.0, 0.28, 0.06, 1.0), 0.12, 0.0, true)
	var mat_ojo_r: StandardMaterial3D = _crear_material_montana(Color(1.0, 0.28, 0.06, 1.0), 0.12, 0.0, true)
	_materiales_ojos_yeti.append(mat_ojo_l)
	_materiales_ojos_yeti.append(mat_ojo_r)
	_agregar_box_montana(_rig_cabeza_pivot, "YetiEyeL", Vector3(0.082, 0.046, 0.04), Vector3(-0.095, 0.20, -0.26), Vector3(0.0, 0.0, -16.0), mat_ojo_l)
	_agregar_box_montana(_rig_cabeza_pivot, "YetiEyeR", Vector3(0.082, 0.046, 0.04), Vector3(0.095, 0.20, -0.26), Vector3(0.0, 0.0, 16.0), mat_ojo_r)
	_actualizar_color_ojos_yeti()

	# Brazos enormes alargados con puños pesados y garras de hielo
	_rig_brazo_izq_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.56, 0.78, -0.04))
	_rig_brazo_der_pivot = _crear_pivote_montana(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.56, 0.78, -0.04))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var s_y: float = -1.0 if piv_b == _rig_brazo_izq_pivot else 1.0
		_agregar_trap_montana(piv_b, "YetiUpperArm", 0.24, 0.25, 0.29, 0.30, 0.42, Vector3(s_y * 0.04, -0.20, 0.0), Vector3(0.0, 0.0, s_y * -8.0), mat_pelaje)
		_agregar_trap_montana(piv_b, "YetiForearm", 0.30, 0.32, 0.23, 0.24, 0.46, Vector3(s_y * 0.06, -0.60, -0.06), Vector3(-14.0, 0.0, 0.0), mat_pelaje_sombra)
		_agregar_trap_montana(piv_b, "YetiFistMesh", 0.32, 0.34, 0.26, 0.28, 0.24, Vector3(s_y * 0.06, -0.88, -0.12), Vector3.ZERO, mat_piel_fria)
		for idx_cl: int in range(3):
			_agregar_hoja_montana(piv_b, "YetiIceClaw_%d" % idx_cl, 0.045, 0.016, 0.042, 0.07, 0.12, Vector3(s_y * 0.06 + float(idx_cl - 1) * 0.085, -0.98, -0.20), Vector3(-145.0, 0.0, 0.0), mat_hielo_placa)

	_socket_arma_izq = _crear_pivote_montana(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(-0.06, -0.88, -0.12))
	_socket_arma_der = _crear_pivote_montana(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.06, -0.88, -0.12))


func _actualizar_color_ojos_yeti() -> void:
	if _materiales_ojos_yeti.is_empty():
		return
	var color_objetivo: Color = Color(0.42, 0.68, 0.86, 1.0) if exhausto_yeti else Color(1.0, 0.28, 0.06, 1.0)
	for mat_ojo: StandardMaterial3D in _materiales_ojos_yeti:
		if mat_ojo != null:
			mat_ojo.albedo_color = color_objetivo


# ============================================================================
# ANIMACIONES PROCEDURALES EN TIEMPO REAL DEL BESTIARIO DE MONTAÑAS (FASE 15.1)
# ============================================================================

func _animar_rig_montana(delta: float) -> void:
	if _rig_montana_root == null or not is_instance_valid(_rig_montana_root):
		return

	var dt: float = maxf(0.0, delta)
	if _tiempo_anim_ataque_montana > 0.0:
		_tiempo_anim_ataque_montana = maxf(0.0, _tiempo_anim_ataque_montana - dt)

	if enemy_id == "yeti":
		_actualizar_color_ojos_yeti()

	var vel_xz: float = Vector2(velocity.x, velocity.z).length()
	var en_mov: bool = vel_xz > 0.15
	var peso_mov: float = clampf(vel_xz / maxf(1.0, velocidad_base), 0.0, 1.45) if en_mov else 0.0

	var tasa_fase: float = 3.2
	match enemy_id:
		"golemitas_hielo":
			tasa_fase = 10.5 if en_mov else 3.6
		"enanos":
			tasa_fase = 8.5 if en_mov else 3.2
		"wendigo":
			tasa_fase = 7.8 if en_mov else 2.8
		"yeti":
			if exhausto_yeti:
				tasa_fase = 3.0
			else:
				tasa_fase = 9.5 if en_mov else 4.6

	_fase_anim_montana = fmod(_fase_anim_montana + dt * tasa_fase, TAU)
	var seno: float = sin(_fase_anim_montana)
	var coseno: float = cos(_fase_anim_montana)

	var cuerpo_rot: Vector3 = Vector3.ZERO
	var cuerpo_pos_y: float = _altura_base_cuerpo_rig
	var cabeza_rot: Vector3 = Vector3.ZERO
	var brazo_der_rot: Vector3 = Vector3.ZERO
	var brazo_izq_rot: Vector3 = Vector3.ZERO
	var pierna_der_rot: Vector3 = Vector3.ZERO
	var pierna_izq_rot: Vector3 = Vector3.ZERO

	if estado_ia == EstadoIA.ATURDIDO:
		cuerpo_rot = Vector3(-0.14, 0.0, sin(_fase_anim_montana * 0.8) * 0.20)
		cabeza_rot = Vector3(-0.46, sin(_fase_anim_montana * 1.2) * 0.22, cos(_fase_anim_montana * 0.8) * 0.16)
		brazo_der_rot = Vector3(-0.18, 0.0, -0.28)
		brazo_izq_rot = Vector3(-0.18, 0.0, 0.28)
	elif estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
		match enemy_id:
			"yeti":
				cuerpo_rot = Vector3(0.24, 0.0, 0.0)
				cabeza_rot = Vector3(0.18, 0.0, 0.0)
				brazo_der_rot = Vector3(2.25, 0.0, -0.24)
				brazo_izq_rot = Vector3(2.25, 0.0, 0.24)
			"wendigo":
				cuerpo_rot = Vector3(0.14, -0.22, 0.0)
				cabeza_rot = Vector3(0.16, 0.14, 0.12)
				brazo_der_rot = Vector3(2.10, 0.0, -0.18)
				brazo_izq_rot = Vector3(1.15, 0.24, 0.22)
			"enanos":
				if rol_enano == "TIRADOR_BALLESTA":
					cuerpo_rot = Vector3(-0.06, -0.24, 0.0)
					cabeza_rot = Vector3(0.0, 0.22, 0.0)
					brazo_der_rot = Vector3(0.68, -0.12, -0.06)
					brazo_izq_rot = Vector3(0.84, 0.56, 0.22)
				else:
					cuerpo_rot = Vector3(0.20, -0.34, 0.0)
					cabeza_rot = Vector3(-0.06, 0.24, 0.0)
					brazo_der_rot = Vector3(2.08, 0.0, -0.22)
					brazo_izq_rot = Vector3(0.75, 0.35, 0.18)
			_:
				cuerpo_rot = Vector3(0.20, -0.28, 0.0)
				cabeza_rot = Vector3(-0.06, 0.18, 0.0)
				brazo_der_rot = Vector3(2.05, 0.0, -0.22)
				brazo_izq_rot = Vector3(1.35, 0.0, 0.22)
	elif estado_ia == EstadoIA.ATACANDO or _tiempo_anim_ataque_montana > 0.0:
		match enemy_id:
			"yeti":
				cuerpo_rot = Vector3(-0.32, 0.0, 0.0)
				cabeza_rot = Vector3(0.10, 0.0, 0.0)
				brazo_der_rot = Vector3(-0.35, 0.0, -0.14)
				brazo_izq_rot = Vector3(-0.35, 0.0, 0.14)
			"wendigo":
				cuerpo_pos_y = _altura_base_cuerpo_rig + 0.06 + absf(seno) * 0.04
				cuerpo_rot = Vector3(0.10, -0.14, 0.0)
				cabeza_rot = Vector3(0.18, 0.0, seno * 0.14)
				brazo_der_rot = Vector3(2.05, 0.0, -0.15)
				brazo_izq_rot = Vector3(1.10, 0.28, 0.22)
			"enanos":
				if rol_enano == "TIRADOR_BALLESTA":
					cuerpo_rot = Vector3(0.08, -0.22, 0.0)
					cabeza_rot = Vector3(0.0, 0.20, 0.0)
					brazo_der_rot = Vector3(0.82, -0.10, -0.06)
					brazo_izq_rot = Vector3(0.92, 0.56, 0.20)
				elif rol_enano == "INGENIERO":
					var golpe_pico: float = sin(_tiempo_anim_ataque_montana * 24.0)
					cuerpo_rot = Vector3(-0.22 + golpe_pico * 0.12, 0.18, 0.0)
					brazo_der_rot = Vector3(0.75 + golpe_pico * 1.10, 0.0, -0.12)
					brazo_izq_rot = Vector3(0.45, 0.18, 0.16)
				else:
					cuerpo_rot = Vector3(-0.24, 0.36, 0.0)
					brazo_der_rot = Vector3(0.15, 0.16, -0.14)
					brazo_izq_rot = Vector3(0.68, 0.42, 0.16)
			_:
				cuerpo_rot = Vector3(-0.24, 0.30, 0.0)
				brazo_der_rot = Vector3(0.12, 0.0, -0.14)
				brazo_izq_rot = Vector3(-0.28, 0.0, 0.16)
	else:
		match enemy_id:
			"golemitas_hielo":
				var amp_g: float = 0.64 * peso_mov + 0.08
				cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.045 * peso_mov + 0.01)
				cuerpo_rot = Vector3(-0.10 * peso_mov, seno * 0.10 * peso_mov, seno * 0.06)
				cabeza_rot = Vector3(coseno * 0.04, -seno * 0.08, 0.0)
				pierna_izq_rot = Vector3(seno * amp_g, 0.0, 0.0)
				pierna_der_rot = Vector3(-seno * amp_g, 0.0, 0.0)
				brazo_izq_rot = Vector3(-seno * amp_g * 1.10 + 0.18, 0.0, 0.12)
				brazo_der_rot = Vector3(seno * amp_g * 1.10 + 0.18, 0.0, -0.12)
			"enanos":
				var amp_e: float = 0.56 * peso_mov + 0.06
				cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.04 * peso_mov + 0.01)
				pierna_izq_rot = Vector3(seno * amp_e, 0.0, 0.0)
				pierna_der_rot = Vector3(-seno * amp_e, 0.0, 0.0)
				if rol_enano == "TIRADOR_BALLESTA":
					cuerpo_rot = Vector3(-0.06 * peso_mov, -0.22, seno * 0.04 * peso_mov)
					cabeza_rot = Vector3(coseno * 0.04, 0.22, 0.0)
					brazo_der_rot = Vector3(0.56 + coseno * 0.04, -0.12, -0.06)
					brazo_izq_rot = Vector3(0.76 + coseno * 0.04, 0.54, 0.22)
				elif rol_enano == "MELEE_HACHA":
					cuerpo_rot = Vector3(-0.08 * peso_mov, seno * 0.10 * peso_mov, seno * 0.05)
					cabeza_rot = Vector3(coseno * 0.05, seno * 0.06, 0.0)
					brazo_izq_rot = Vector3(0.55 - seno * 0.18 * peso_mov, 0.34, 0.14)
					brazo_der_rot = Vector3(seno * amp_e * 1.05 + 0.32, 0.0, -0.12)
				else:
					cuerpo_rot = Vector3(-0.10 * peso_mov, seno * 0.08 * peso_mov, seno * 0.05)
					cabeza_rot = Vector3(coseno * 0.05, seno * 0.08, 0.0)
					brazo_izq_rot = Vector3(-seno * amp_e + 0.16, 0.0, 0.12)
					brazo_der_rot = Vector3(seno * amp_e * 0.95 + 0.36, 0.0, -0.12)
			"wendigo":
				var amp_w: float = 0.54 * peso_mov + 0.07
				cuerpo_pos_y = _altura_base_cuerpo_rig - 0.04 + absf(coseno) * (0.04 * peso_mov + 0.015)
				cuerpo_rot = Vector3(-0.22 - 0.08 * peso_mov, seno * 0.10 * peso_mov, seno * 0.06)
				cabeza_rot = Vector3(0.18 + coseno * 0.06, seno * 0.16, cos(_fase_anim_montana * 0.7) * 0.18)
				pierna_izq_rot = Vector3(seno * amp_w, 0.0, 0.0)
				pierna_der_rot = Vector3(-seno * amp_w, 0.0, 0.0)
				brazo_izq_rot = Vector3(-seno * amp_w * 0.85 + 0.36, 0.0, 0.14)
				brazo_der_rot = Vector3(0.46 + coseno * 0.14, 0.0, -0.14)
			"yeti":
				if exhausto_yeti:
					var jadeo: float = sin(_fase_anim_montana)
					cuerpo_pos_y = _altura_base_cuerpo_rig - 0.06 + absf(jadeo) * 0.045
					cuerpo_rot = Vector3(-deg_to_rad(24.0) - absf(jadeo) * 0.06, 0.0, jadeo * 0.05)
					cabeza_rot = Vector3(-0.34 - jadeo * 0.08, 0.0, jadeo * 0.06)
					brazo_izq_rot = Vector3(0.32 + jadeo * 0.06, 0.0, 0.12)
					brazo_der_rot = Vector3(0.32 - jadeo * 0.06, 0.0, -0.12)
					pierna_izq_rot = Vector3(0.06, 0.0, 0.0)
					pierna_der_rot = Vector3(-0.06, 0.0, 0.0)
				else:
					var amp_y: float = 0.62 * peso_mov + 0.14
					cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.06 * peso_mov + 0.02)
					cuerpo_rot = Vector3(-0.14 - 0.10 * peso_mov, seno * 0.16 * maxf(0.35, peso_mov), seno * 0.09)
					cabeza_rot = Vector3(0.10 + coseno * 0.08, -seno * 0.12, 0.0)
					pierna_izq_rot = Vector3(seno * amp_y, 0.0, 0.0)
					pierna_der_rot = Vector3(-seno * amp_y, 0.0, 0.0)
					brazo_izq_rot = Vector3(-seno * amp_y * 1.25 + 0.45, 0.0, 0.18)
					brazo_der_rot = Vector3(seno * amp_y * 1.25 + 0.45, 0.0, -0.18)

	if _rig_cuerpo_pivot != null and is_instance_valid(_rig_cuerpo_pivot):
		_rig_cuerpo_pivot.position.y = cuerpo_pos_y
		_rig_cuerpo_pivot.rotation = cuerpo_rot
	if _rig_cabeza_pivot != null and is_instance_valid(_rig_cabeza_pivot):
		_rig_cabeza_pivot.rotation = cabeza_rot
	if _rig_brazo_der_pivot != null and is_instance_valid(_rig_brazo_der_pivot):
		_rig_brazo_der_pivot.rotation = brazo_der_rot
	if _rig_brazo_izq_pivot != null and is_instance_valid(_rig_brazo_izq_pivot):
		_rig_brazo_izq_pivot.rotation = brazo_izq_rot
	if _rig_pierna_der_pivot != null and is_instance_valid(_rig_pierna_der_pivot):
		_rig_pierna_der_pivot.rotation = pierna_der_rot
	if _rig_pierna_izq_pivot != null and is_instance_valid(_rig_pierna_izq_pivot):
		_rig_pierna_izq_pivot.rotation = pierna_izq_rot
