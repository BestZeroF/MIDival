class_name ForestEnemies
extends EnemyBase
## Controlador especializado del Bestiario del Bosque: Gnomos, Goblins, Árboles vivientes y Brujo/Bruja.

const GNOMO_DISTANCIA_SALTO_MIN: float = 2.5
const GNOMO_DISTANCIA_SALTO_MAX: float = 4.5
const GNOMO_IMPULSO_VERTICAL: float = 5.5
const GNOMO_MULTIPLICADOR_IMPULSO_XZ: float = 1.65
const GNOMO_COOLDOWN_SALTO: float = 3.2

const GOBLIN_RADIO_COORDINACION: float = 8.0
const GOBLIN_RADIO_RODEO: float = 2.1
const GOBLIN_DISTANCIA_LISTO_ATAQUE: float = 3.2
const GOBLIN_PACIENCIA_SOLITARIO_MAX: float = 2.2
const GOBLIN_INTERVALO_DISPARO_TIRADOR: float = 2.4
const GOBLIN_DISTANCIA_TIRADOR_MIN: float = 8.0
const GOBLIN_DISTANCIA_TIRADOR_MAX: float = 14.0
const GOBLIN_COOLDOWN_CONSTRUCCION_INGENIERO: float = 14.0
const CHOZA_GOBLIN_VIDA_BASE: float = 140.0
const CHOZA_GOBLIN_INTERVALO_SPAWN: float = 9.0
const CHOZA_GOBLIN_RADIO_BUFF: float = 8.0
const GRUPO_CHOZAS_GOBLIN: StringName = &"goblin_huts"

const ARBOL_ESCALA_VISUAL: Vector3 = Vector3(1.5, 1.8, 1.5)
const ARBOL_VELOCIDAD_PESADA: float = 2.4
const ARBOL_DURACION_TELEGRAFO_PESADO: float = 0.60
const ARBOL_INTERVALO_ATAQUE_PESADO: float = 2.1

const BRUJO_DISTANCIA_OPTIMA_MIN: float = 8.0
const BRUJO_DISTANCIA_OPTIMA_MAX: float = 12.0
const BRUJO_INTERVALO_DISPARO: float = 2.6
const BRUJO_VELOCIDAD_PROYECTIL: float = 14.5
const BRUJO_INTERVALO_PULSO_APOYO: float = 6.0
const BRUJO_RADIO_PULSO_APOYO: float = 8.0
const BRUJO_BONUS_APOYO_PCT: float = 0.25
const BRUJO_DURACION_APOYO_S: float = 5.0


class ProyectilJabalinaGoblin extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = 17.0
	var dano_impacto: float = 16.0
	var emisor: Node3D = null
	var tiempo_vida: float = 4.0
	var _impactado: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esf: SphereShape3D = SphereShape3D.new()
		esf.radius = 0.22
		col.shape = esf
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		var cil: CylinderMesh = CylinderMesh.new()
		cil.top_radius = 0.03
		cil.bottom_radius = 0.03
		cil.height = 0.95
		cil.radial_segments = 6
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = Color(0.52, 0.35, 0.20, 1.0)
		cil.material = mat
		malla.mesh = cil
		malla.rotation_degrees = Vector3(90.0, 0.0, 0.0)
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
				body.call("recibir_dano", dano_impacto, false, emisor)
			queue_free()
			return
		if body is StaticBody3D:
			_impactado = true
			queue_free()


class GoblinHutStructure extends StaticBody3D:
	var stats_choza: EnemyStats = null
	var salud_maxima: float = CHOZA_GOBLIN_VIDA_BASE
	var salud_actual: float = CHOZA_GOBLIN_VIDA_BASE
	var multiplicador_dificultad: float = 1.0
	var _destruida: bool = false
	var _temporizador_spawn: float = CHOZA_GOBLIN_INTERVALO_SPAWN
	var _temporizador_buff: float = 1.0
	var _tiempo_flash_choza: float = 0.0
	var _mallas_choza: Array[MeshInstance3D] = []
	var _material_flash_choza: StandardMaterial3D = null
	var _raiz_visual_choza: Node3D = null

	func configurar_choza(mult_dif: float) -> void:
		multiplicador_dificultad = maxf(0.1, mult_dif)
		stats_choza = EnemyStats.new()
		stats_choza.id = "choza_goblins"
		stats_choza.nombre = "Choza de Goblins"
		stats_choza.bioma = "Bosque"
		stats_choza.categoria = 2
		stats_choza.vida_base = CHOZA_GOBLIN_VIDA_BASE
		stats_choza.dano_base = 0.0
		stats_choza.velocidad_movimiento = 0.0
		stats_choza.xp_base = 35
		stats_choza.resistencia_parry = 1.0
		stats_choza.inmune_agarre = true
		salud_maxima = maxf(1.0, CHOZA_GOBLIN_VIDA_BASE * multiplicador_dificultad)
		salud_actual = salud_maxima

	func _ready() -> void:
		collision_layer = 1 | 2
		if stats_choza == null:
			configurar_choza(1.0)
		if not is_in_group(SignalBus.GRUPO_ENEMIES):
			add_to_group(SignalBus.GRUPO_ENEMIES)
		if not is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if not is_in_group(GRUPO_CHOZAS_GOBLIN):
			add_to_group(GRUPO_CHOZAS_GOBLIN)
		_construir_geometria()

	func _physics_process(delta: float) -> void:
		if _destruida:
			return

		if _tiempo_flash_choza > 0.0:
			_tiempo_flash_choza = maxf(0.0, _tiempo_flash_choza - delta)
			var ratio_sacudida: float = _tiempo_flash_choza / 0.10
			if _raiz_visual_choza != null and is_instance_valid(_raiz_visual_choza):
				if _tiempo_flash_choza > 0.0:
					var fase_sac: float = float(Time.get_ticks_msec()) * 0.09
					_raiz_visual_choza.position = Vector3(
						sin(fase_sac * 1.9) * 0.09 * ratio_sacudida,
						0.0,
						cos(fase_sac * 2.3) * 0.09 * ratio_sacudida
					)
				else:
					_raiz_visual_choza.position = Vector3.ZERO
			if _tiempo_flash_choza <= 0.0:
				_aplicar_flash_choza(false)

		_temporizador_buff -= delta
		if _temporizador_buff <= 0.0:
			_temporizador_buff = 2.0
			_emitir_buff_aliados()

		_temporizador_spawn -= delta
		if _temporizador_spawn <= 0.0:
			_temporizador_spawn = CHOZA_GOBLIN_INTERVALO_SPAWN
			_invocar_goblin()

	func _aplicar_flash_choza(activo: bool) -> void:
		var mat_ov: Material = _material_flash_choza if activo else null
		for mi: MeshInstance3D in _mallas_choza:
			if mi != null and is_instance_valid(mi):
				mi.material_overlay = mat_ov

	func _instanciar_astillas_destruccion() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return
		var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
		if escena_destino == null:
			return
		var astillas: CPUParticles3D = CPUParticles3D.new()
		astillas.name = "GoblinHutBreakVFX"
		astillas.one_shot = true
		astillas.explosiveness = 0.92
		astillas.amount = 16
		astillas.lifetime = 0.65
		astillas.direction = Vector3(0.0, 1.0, 0.0)
		astillas.spread = 85.0
		astillas.initial_velocity_min = 3.5
		astillas.initial_velocity_max = 7.2
		astillas.gravity = Vector3(0.0, -14.0, 0.0)
		astillas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		astillas.emission_box_extents = Vector3(0.75, 0.65, 0.75)

		var bm_astilla: BoxMesh = BoxMesh.new()
		bm_astilla.size = Vector3(0.18, 0.06, 0.08)
		var mat_astilla: StandardMaterial3D = StandardMaterial3D.new()
		mat_astilla.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_astilla.albedo_color = Color(0.46, 0.30, 0.16, 1.0)
		mat_astilla.roughness = 0.92
		bm_astilla.material = mat_astilla
		astillas.mesh = bm_astilla

		escena_destino.add_child(astillas)
		astillas.global_position = global_position + Vector3(0.0, 1.05, 0.0)
		astillas.emitting = true

		var tw_break: Tween = astillas.create_tween()
		if tw_break != null:
			tw_break.tween_interval(0.70)
			tw_break.tween_callback(astillas.queue_free)
		else:
			astillas.queue_free()

	func _emitir_buff_aliados() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return
		var radio_sq: float = CHOZA_GOBLIN_RADIO_BUFF * CHOZA_GOBLIN_RADIO_BUFF
		for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if nodo == self or not (nodo is Node3D):
				continue
			var n3d: Node3D = nodo
			if global_position.distance_squared_to(n3d.global_position) <= radio_sq:
				if n3d.has_method("aplicar_buff_aliado"):
					n3d.call("aplicar_buff_aliado", 0.20, 2.5)

	func _invocar_goblin() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null:
			return
		var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
		if escena_destino == null:
			return
		var escena_enemigo: PackedScene = load("res://scenes/enemies/EnemyBase.tscn") as PackedScene
		var script_bosque: Script = load("res://scenes/enemies/ForestEnemies.gd") as Script
		if escena_enemigo == null or script_bosque == null:
			return
		var nuevo_enemigo: Node = escena_enemigo.instantiate()
		nuevo_enemigo.set_script(script_bosque)
		if nuevo_enemigo is ForestEnemies:
			var fe: ForestEnemies = nuevo_enemigo as ForestEnemies
			var st: EnemyStats = CombatDatabase.crear_enemigo_stats("goblins")
			st.rol = "melee" if (randf() > 0.4) else "tirador"
			st.parametros_especiales["variante_rol"] = st.rol
			st.parametros_especiales["rol"] = st.rol
			fe.inicializar_con_stats(st, multiplicador_dificultad)
			fe.position = global_position + Vector3(randf_range(-1.2, 1.2), 0.1, randf_range(-1.2, 1.2))
			escena_destino.add_child(fe)
			AudioManager.reproducir_sfx_3d("forest_goblin_hut_spawn", global_position)

			for wm: Node in arbol.get_nodes_in_group(&"wave_managers"):
				if wm.has_method("registrar_enemigo_invocado"):
					wm.call("registrar_enemigo_invocado", fe)
		else:
			nuevo_enemigo.free()

	func recibir_dano(cantidad: float, _tipo_ataque: Variant = "normal", atacante: Variant = null) -> void:
		if _destruida or cantidad <= 0.0:
			return
		salud_actual = maxf(0.0, salud_actual - cantidad)
		var es_critico: bool = (str(_tipo_ataque) == "parry_critico" or str(_tipo_ataque) == "parry")
		GameManager.registrar_dano_infligido()
		SignalBus.dano_infligido.emit(cantidad, es_critico, global_position + Vector3(0.0, 1.0, 0.0))
		if salud_actual <= 0.0:
			_destruida = true
			_tiempo_flash_choza = 0.0
			_aplicar_flash_choza(false)
			_instanciar_astillas_destruccion()
			if get_tree() != null:
				ElementalProcessor.instanciar_efecto_explosion_3d(get_tree(), global_position + Vector3(0.0, 0.8, 0.0), 3.0, "fuego")
			if atacante != null and atacante is Node and (atacante as Node).has_method("registrar_eliminacion_enemigo"):
				(atacante as Node).call("registrar_eliminacion_enemigo", stats_choza, global_position)
			else:
				GameManager.registrar_baja_enemiga(stats_choza, false)
				SignalBus.enemigo_eliminado.emit(stats_choza, false, global_position)
			AudioManager.reproducir_sfx_3d("forest_goblin_hut_destroy", global_position)
			queue_free()
		else:
			_tiempo_flash_choza = 0.10
			_aplicar_flash_choza(true)
			if _raiz_visual_choza != null and is_instance_valid(_raiz_visual_choza):
				_raiz_visual_choza.position = Vector3(0.07, 0.0, -0.05)
			AudioManager.reproducir_sfx_3d("forest_goblin_hut_hit", global_position)

	func obtener_salud_actual() -> float:
		return salud_actual

	func obtener_salud_maxima() -> float:
		return salud_maxima

	func obtener_enemy_stats() -> EnemyStats:
		return stats_choza

	func esta_muerto_enemigo() -> bool:
		return _destruida or salud_actual <= 0.0

	func _crear_mat_choza(color: Color, roughness_val: float = 0.90, metallic_val: float = 0.0, unshaded: bool = false, emision: Color = Color(0.0, 0.0, 0.0, 0.0)) -> StandardMaterial3D:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = color
		mat.roughness = roughness_val
		mat.metallic = metallic_val
		if unshaded:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		elif emision.a > 0.01:
			mat.emission_enabled = true
			mat.emission = Color(emision.r, emision.g, emision.b, 1.0)
			mat.emission_energy_multiplier = 1.35
		return mat

	func _registrar_malla(mi: MeshInstance3D) -> MeshInstance3D:
		_mallas_choza.append(mi)
		return mi

	func _construir_geometria() -> void:
		var col: CollisionShape3D = CollisionShape3D.new()
		col.name = "HutCollision"
		var caja_col: BoxShape3D = BoxShape3D.new()
		caja_col.size = Vector3(2.2, 2.2, 2.2)
		col.shape = caja_col
		col.position = Vector3(0.0, 1.1, 0.0)
		add_child(col)

		_mallas_choza.clear()
		_material_flash_choza = _crear_mat_choza(Color(1.0, 0.97, 0.92, 1.0), 0.2, 0.0, true)

		var visual_root: Node3D = Node3D.new()
		visual_root.name = "HutVisualRoot"
		add_child(visual_root)
		_raiz_visual_choza = visual_root

		var mat_piedra: StandardMaterial3D = _crear_mat_choza(Color(0.34, 0.36, 0.32, 1.0), 0.94)
		var mat_piedra_musgo: StandardMaterial3D = _crear_mat_choza(Color(0.24, 0.34, 0.22, 1.0), 0.95)
		var mat_barro: StandardMaterial3D = _crear_mat_choza(Color(0.32, 0.22, 0.14, 1.0), 0.94)
		var mat_tronco: StandardMaterial3D = _crear_mat_choza(Color(0.26, 0.16, 0.09, 1.0), 0.90)
		var mat_cuerda: StandardMaterial3D = _crear_mat_choza(Color(0.58, 0.45, 0.24, 1.0), 0.92)
		var mat_cuero: StandardMaterial3D = _crear_mat_choza(Color(0.42, 0.24, 0.12, 1.0), 0.88)
		var mat_paja_osc: StandardMaterial3D = _crear_mat_choza(Color(0.56, 0.46, 0.20, 1.0), 0.96)
		var mat_paja_clara: StandardMaterial3D = _crear_mat_choza(Color(0.72, 0.60, 0.28, 1.0), 0.95)
		var mat_oscuro_puerta: StandardMaterial3D = _crear_mat_choza(Color(0.04, 0.03, 0.04, 1.0), 1.0, 0.0, true)
		var mat_hueso: StandardMaterial3D = _crear_mat_choza(Color(0.88, 0.84, 0.72, 1.0), 0.78)
		var mat_pluma_roja: StandardMaterial3D = _crear_mat_choza(Color(0.78, 0.18, 0.12, 1.0), 0.84)
		var mat_pluma_ocre: StandardMaterial3D = _crear_mat_choza(Color(0.88, 0.62, 0.16, 1.0), 0.84)
		var mat_hierro: StandardMaterial3D = _crear_mat_choza(Color(0.32, 0.35, 0.39, 1.0), 0.55, 0.72)
		var mat_brasa: StandardMaterial3D = _crear_mat_choza(Color(1.0, 0.42, 0.08, 1.0), 0.2, 0.0, true)
		var mat_pintura_goblin: StandardMaterial3D = _crear_mat_choza(Color(0.76, 0.16, 0.10, 1.0), 0.82)

		# 1. Cimiento de piedras octogonal + 5 rocas periféricas musgosas (y = 0.0 .. 0.24 m)
		var cimiento_root: Node3D = Node3D.new()
		cimiento_root.name = "HutStoneFoundation"
		visual_root.add_child(cimiento_root)

		var base_piedra: MeshInstance3D = MeshInstance3D.new()
		base_piedra.name = "FoundationOctagonBase"
		var cyl_base: CylinderMesh = CylinderMesh.new()
		cyl_base.radial_segments = 8
		cyl_base.top_radius = 1.24
		cyl_base.bottom_radius = 1.38
		cyl_base.height = 0.24
		cyl_base.material = mat_piedra
		base_piedra.mesh = cyl_base
		base_piedra.position = Vector3(0.0, 0.12, 0.0)
		cimiento_root.add_child(_registrar_malla(base_piedra))

		var angulos_rocas: Array[float] = [0.45, 1.55, 2.75, 4.05, 5.25]
		for idx_r: int in range(5):
			var ang_r: float = angulos_rocas[idx_r]
			var radio_r: float = 1.28 + (0.08 if (idx_r % 2 == 0) else -0.04)
			var roca_mesh: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
				0.42 + float(idx_r % 2) * 0.10,
				0.36,
				0.26,
				0.24,
				0.24 + float(idx_r % 3) * 0.05,
				0.04
			)
			var mi_roca: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
				cimiento_root,
				"HutFoundationRock_%d" % idx_r,
				roca_mesh,
				Vector3(cos(ang_r) * radio_r, 0.13, sin(ang_r) * radio_r),
				Vector3(float((idx_r % 3) - 1) * 6.0, rad_to_deg(ang_r) + 22.0, float((idx_r % 2) * 2 - 1) * 5.0),
				mat_piedra_musgo if (idx_r % 2 == 0) else mat_piedra
			)
			_registrar_malla(mi_roca)

		# 2. Muros inclinados trapezoidales + 6 postes diagonales cruzados + 2 bandas de cuerda
		var muro_malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.88, 1.84, 1.36, 1.34, 1.48, 0.03)
		var muro_body: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			visual_root,
			"HutWallBody",
			muro_malla,
			Vector3(0.0, 0.96, 0.0),
			Vector3(0.0, 12.0, 0.0),
			mat_barro
		)
		_registrar_malla(muro_body)

		for idx_p: int in range(6):
			var ang_p: float = float(idx_p) * (TAU / 6.0) + 0.25
			var pos_base_p: Vector3 = Vector3(cos(ang_p) * 1.12, 0.10, sin(ang_p) * 1.12)
			var pos_top_p: Vector3 = Vector3(cos(ang_p + 0.45) * 0.26, 2.74, sin(ang_p + 0.45) * 0.26)
			var centro_p: Vector3 = (pos_base_p + pos_top_p) * 0.5
			var vec_p: Vector3 = pos_top_p - pos_base_p
			var largo_p: float = vec_p.length()
			var dir_p: Vector3 = vec_p.normalized()

			var mi_poste: MeshInstance3D = MeshInstance3D.new()
			mi_poste.name = "HutTimberPost_%d" % idx_p
			var cyl_p: CylinderMesh = CylinderMesh.new()
			cyl_p.radial_segments = 6
			cyl_p.top_radius = 0.055
			cyl_p.bottom_radius = 0.095
			cyl_p.height = largo_p
			cyl_p.material = mat_tronco
			mi_poste.mesh = cyl_p
			mi_poste.position = centro_p
			var eje_x: Vector3 = dir_p.cross(Vector3.FORWARD).normalized()
			if eje_x.length_squared() < 0.01:
				eje_x = Vector3.RIGHT
			var eje_z: Vector3 = eje_x.cross(dir_p).normalized()
			mi_poste.basis = Basis(eje_x, dir_p, eje_z)
			visual_root.add_child(_registrar_malla(mi_poste))

		for idx_c: int in range(2):
			var y_cuerda: float = 0.86 if idx_c == 0 else 1.48
			var rad_cuerda: float = 1.04 if idx_c == 0 else 0.88
			var mi_banda: MeshInstance3D = MeshInstance3D.new()
			mi_banda.name = "HutRopeBand_%d" % idx_c
			var cyl_b: CylinderMesh = CylinderMesh.new()
			cyl_b.radial_segments = 8
			cyl_b.top_radius = rad_cuerda
			cyl_b.bottom_radius = rad_cuerda + 0.02
			cyl_b.height = 0.085
			cyl_b.material = mat_cuerda
			mi_banda.mesh = cyl_b
			mi_banda.position = Vector3(0.0, y_cuerda, 0.0)
			mi_banda.rotation_degrees = Vector3(1.8 if idx_c == 0 else -2.2, 18.0 * float(idx_c), -1.5)
			visual_root.add_child(_registrar_malla(mi_banda))

		# 3. Entrada tribal en -Z: marco de troncos, interior oscuro unshaded y cortina de cuero
		var marco_puerta: Node3D = Node3D.new()
		marco_puerta.name = "HutDoorwayFrame"
		marco_puerta.position = Vector3(0.0, 0.22, -0.88)
		visual_root.add_child(marco_puerta)

		for lado_j: float in [-1.0, 1.0]:
			var jamba: MeshInstance3D = MeshInstance3D.new()
			jamba.name = "DoorJamb_%s" % ("L" if lado_j < 0.0 else "R")
			var cyl_j: CylinderMesh = CylinderMesh.new()
			cyl_j.radial_segments = 6
			cyl_j.top_radius = 0.068
			cyl_j.bottom_radius = 0.085
			cyl_j.height = 1.12
			cyl_j.material = mat_tronco
			jamba.mesh = cyl_j
			jamba.position = Vector3(lado_j * 0.42, 0.54, 0.0)
			jamba.rotation_degrees = Vector3(6.0, 0.0, lado_j * 7.0)
			marco_puerta.add_child(_registrar_malla(jamba))

		var dintel: MeshInstance3D = MeshInstance3D.new()
		dintel.name = "DoorLintel"
		var cyl_d: CylinderMesh = CylinderMesh.new()
		cyl_d.radial_segments = 6
		cyl_d.top_radius = 0.072
		cyl_d.bottom_radius = 0.078
		cyl_d.height = 1.08
		cyl_d.material = mat_tronco
		dintel.mesh = cyl_d
		dintel.position = Vector3(0.0, 1.08, 0.04)
		dintel.rotation_degrees = Vector3(0.0, 0.0, 86.0)
		marco_puerta.add_child(_registrar_malla(dintel))

		var puerta_oscura: MeshInstance3D = MeshInstance3D.new()
		puerta_oscura.name = "HutDoorwayDark"
		var bm_puerta: BoxMesh = BoxMesh.new()
		bm_puerta.size = Vector3(0.74, 1.02, 0.16)
		bm_puerta.material = mat_oscuro_puerta
		puerta_oscura.mesh = bm_puerta
		puerta_oscura.position = Vector3(0.0, 0.72, -0.84)
		visual_root.add_child(puerta_oscura)

		var cortina_malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.04, 0.56, 0.04, 0.94, -0.05)
		var cortina_cuero: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			visual_root,
			"HutHideCurtain",
			cortina_malla,
			Vector3(-0.18, 0.80, -0.94),
			Vector3(-7.0, 8.0, 11.0),
			mat_cuero
		)
		_registrar_malla(cortina_cuero)

		# 4. Tejado cónico asimétrico en 2 capas de paja (radial_segments = 7) + 6 listones diagonales
		var techo_inf: MeshInstance3D = MeshInstance3D.new()
		techo_inf.name = "HutRoofLower"
		var cyl_t1: CylinderMesh = CylinderMesh.new()
		cyl_t1.radial_segments = 7
		cyl_t1.top_radius = 0.42
		cyl_t1.bottom_radius = 1.62
		cyl_t1.height = 0.84
		cyl_t1.material = mat_paja_osc
		techo_inf.mesh = cyl_t1
		techo_inf.position = Vector3(0.04, 1.78, -0.03)
		techo_inf.rotation_degrees = Vector3(3.5, 14.0, -4.5)
		visual_root.add_child(_registrar_malla(techo_inf))

		var techo_sup: MeshInstance3D = MeshInstance3D.new()
		techo_sup.name = "HutRoofUpper"
		var cyl_t2: CylinderMesh = CylinderMesh.new()
		cyl_t2.radial_segments = 7
		cyl_t2.top_radius = 0.07
		cyl_t2.bottom_radius = 1.06
		cyl_t2.height = 0.78
		cyl_t2.material = mat_paja_clara
		techo_sup.mesh = cyl_t2
		techo_sup.position = Vector3(-0.03, 2.32, 0.02)
		techo_sup.rotation_degrees = Vector3(-3.0, 40.0, 3.5)
		visual_root.add_child(_registrar_malla(techo_sup))

		for idx_rib: int in range(6):
			var ang_rib: float = float(idx_rib) * (TAU / 6.0) + 0.52
			var p_rib_bot: Vector3 = Vector3(cos(ang_rib) * 1.54, 1.40, sin(ang_rib) * 1.54)
			var p_rib_top: Vector3 = Vector3(cos(ang_rib) * 0.14, 2.66, sin(ang_rib) * 0.14)
			var vec_rib: Vector3 = p_rib_top - p_rib_bot
			var dir_rib: Vector3 = vec_rib.normalized()
			var mi_rib: MeshInstance3D = MeshInstance3D.new()
			mi_rib.name = "HutThatchRib_%d" % idx_rib
			var bm_rib: BoxMesh = BoxMesh.new()
			bm_rib.size = Vector3(0.07, vec_rib.length(), 0.07)
			bm_rib.material = mat_tronco
			mi_rib.mesh = bm_rib
			mi_rib.position = (p_rib_bot + p_rib_top) * 0.5
			var rx: Vector3 = dir_rib.cross(Vector3.UP).normalized()
			if rx.length_squared() < 0.01:
				rx = Vector3.RIGHT
			var rz: Vector3 = rx.cross(dir_rib).normalized()
			mi_rib.basis = Basis(rx, dir_rib, rz)
			visual_root.add_child(_registrar_malla(mi_rib))

		# 5. Detalles tribales: tótem de calavera y plumas en cúspide, escudo lateral clavado y brasas
		var totem_root: Node3D = Node3D.new()
		totem_root.name = "HutSkullTotem"
		totem_root.position = Vector3(0.0, 2.82, -0.04)
		visual_root.add_child(totem_root)

		var cranium: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			totem_root,
			"TotemSkullCranium",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.26, 0.30, 0.28, 0.26, -0.02),
			Vector3(0.0, 0.08, 0.0),
			Vector3(-6.0, 0.0, 0.0),
			mat_hueso
		)
		_registrar_malla(cranium)
		var jaw: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			totem_root,
			"TotemSkullJaw",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.16, 0.18, 0.20, 0.20, 0.11, -0.02),
			Vector3(0.0, -0.08, -0.03),
			Vector3.ZERO,
			mat_hueso
		)
		_registrar_malla(jaw)
		for lado_ojo: float in [-1.0, 1.0]:
			var ojo: MeshInstance3D = MeshInstance3D.new()
			ojo.name = "TotemSkullEye_%s" % ("L" if lado_ojo < 0.0 else "R")
			var bm_ojo: BoxMesh = BoxMesh.new()
			bm_ojo.size = Vector3(0.065, 0.06, 0.05)
			bm_ojo.material = mat_oscuro_puerta
			ojo.mesh = bm_ojo
			ojo.position = Vector3(lado_ojo * 0.075, 0.07, -0.145)
			totem_root.add_child(ojo)

		for idx_pl: int in range(2):
			var signo_pl: float = -1.0 if idx_pl == 0 else 1.0
			var pluma: MeshInstance3D = MeshInstance3D.new()
			pluma.name = "HutTotemFeather_%d" % idx_pl
			var pm_pl: PrismMesh = PrismMesh.new()
			pm_pl.size = Vector3(0.11, 0.42, 0.04)
			pm_pl.material = mat_pluma_roja if idx_pl == 0 else mat_pluma_ocre
			pluma.mesh = pm_pl
			pluma.position = Vector3(signo_pl * 0.20, 0.24, 0.04)
			pluma.rotation_degrees = Vector3(-12.0, signo_pl * 16.0, -signo_pl * 32.0)
			totem_root.add_child(_registrar_malla(pluma))

		var escudo_root: Node3D = Node3D.new()
		escudo_root.name = "HutSideShield"
		escudo_root.position = Vector3(0.92, 1.08, -0.18)
		escudo_root.rotation_degrees = Vector3(4.0, 82.0, -10.0)
		visual_root.add_child(escudo_root)

		var tablas_esc: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			escudo_root,
			"ShieldPlanks",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.06, 0.56, 0.06, 0.62),
			Vector3.ZERO,
			Vector3.ZERO,
			mat_cuero
		)
		_registrar_malla(tablas_esc)
		var franja_esc: MeshInstance3D = MeshInstance3D.new()
		franja_esc.name = "ShieldWarpaint"
		var bm_fr: BoxMesh = BoxMesh.new()
		bm_fr.size = Vector3(0.48, 0.12, 0.075)
		bm_fr.material = mat_pintura_goblin
		franja_esc.mesh = bm_fr
		franja_esc.rotation_degrees = Vector3(0.0, 0.0, 14.0)
		escudo_root.add_child(_registrar_malla(franja_esc))
		var umbo_esc: MeshInstance3D = MeshInstance3D.new()
		umbo_esc.name = "ShieldBoss"
		var sph_um: SphereMesh = SphereMesh.new()
		sph_um.radial_segments = 6
		sph_um.rings = 3
		sph_um.radius = 0.09
		sph_um.height = 0.14
		sph_um.material = mat_hierro
		umbo_esc.mesh = sph_um
		umbo_esc.position = Vector3(0.0, 0.0, -0.04)
		escudo_root.add_child(_registrar_malla(umbo_esc))

		var brasas_root: Node3D = Node3D.new()
		brasas_root.name = "HutCampEmbers"
		brasas_root.position = Vector3(0.86, 0.02, -1.06)
		visual_root.add_child(brasas_root)

		for idx_br: int in range(5):
			var ang_br: float = float(idx_br) * (TAU / 5.0)
			var piedra_br: MeshInstance3D = MeshInstance3D.new()
			piedra_br.name = "EmberRingStone_%d" % idx_br
			var sph_pb: SphereMesh = SphereMesh.new()
			sph_pb.radial_segments = 6
			sph_pb.rings = 3
			sph_pb.radius = 0.11
			sph_pb.height = 0.12
			sph_pb.material = mat_piedra
			piedra_br.mesh = sph_pb
			piedra_br.position = Vector3(cos(ang_br) * 0.28, 0.05, sin(ang_br) * 0.28)
			brasas_root.add_child(_registrar_malla(piedra_br))

		for idx_l: int in range(2):
			var leno: MeshInstance3D = MeshInstance3D.new()
			leno.name = "EmberLog_%d" % idx_l
			var cyl_l: CylinderMesh = CylinderMesh.new()
			cyl_l.radial_segments = 5
			cyl_l.top_radius = 0.045
			cyl_l.bottom_radius = 0.052
			cyl_l.height = 0.44
			cyl_l.material = mat_tronco
			leno.mesh = cyl_l
			leno.position = Vector3(0.0, 0.06, 0.0)
			leno.rotation_degrees = Vector3(84.0, 35.0 + float(idx_l) * 85.0, 0.0)
			brasas_root.add_child(_registrar_malla(leno))

		var nucleo_brasa: MeshInstance3D = MeshInstance3D.new()
		nucleo_brasa.name = "EmberGlowCore"
		var pm_br: PrismMesh = PrismMesh.new()
		pm_br.size = Vector3(0.24, 0.18, 0.24)
		pm_br.material = mat_brasa
		nucleo_brasa.mesh = pm_br
		nucleo_brasa.position = Vector3(0.0, 0.11, 0.0)
		brasas_root.add_child(_registrar_malla(nucleo_brasa))


class ProyectilHostilBrujo extends Area3D:
	var direccion_vuelo: Vector3 = Vector3.FORWARD
	var velocidad_lineal: float = 14.5
	var dano_impacto: float = 20.0
	var emisor: Node3D = null
	var tiempo_vida: float = 4.5
	var _impactado: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.28
		col.shape = esfera_col
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		var esfera_mesh: SphereMesh = SphereMesh.new()
		esfera_mesh.radius = 0.24
		esfera_mesh.height = 0.48
		esfera_mesh.radial_segments = 8
		esfera_mesh.rings = 4
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = Color(0.72, 0.22, 0.98, 1.0)
		esfera_mesh.material = mat
		malla.mesh = esfera_mesh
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
				# Los proyectiles mágicos del Brujo cuentan como Ataque Pesado contra escudos
				body.call("recibir_dano", dano_impacto, true, emisor)
			queue_free()
			return

		if body is StaticBody3D:
			_impactado = true
			queue_free()


var rol_goblin: String = "melee"
var _cooldown_tiro_goblin: float = 1.5
var _cooldown_construir_choza: float = 6.0
var _temporizador_chequeo_ingeniero_goblin: float = 2.5
var _accesorios_goblin_root: Node3D = null

var _cooldown_salto_gnomo: float = 0.8
var _en_salto_gnomo: bool = false
var _impulso_horizontal_salto: Vector3 = Vector3.ZERO

var _tiempo_espera_solitario_goblin: float = 0.0
var _direccion_strafe_brujo: float = 1.0
var _cooldown_disparo_brujo: float = 1.4
var _temporizador_pulso_apoyo: float = BRUJO_INTERVALO_PULSO_APOYO
var _tiempo_vfx_pulso: float = 0.0
var _vfx_aura_apoyo: MeshInstance3D = null
var _silueta_construida: bool = false
var multiplicador_dificultad: float = 1.0

var _rig_bosque_root: Node3D = null
var _rig_cuerpo_pivot: Node3D = null
var _rig_cabeza_pivot: Node3D = null
var _rig_brazo_der_pivot: Node3D = null
var _rig_brazo_izq_pivot: Node3D = null
var _rig_socket_mano_der: Node3D = null
var _rig_socket_mano_izq: Node3D = null
var _rig_pierna_der_pivot: Node3D = null
var _rig_pierna_izq_pivot: Node3D = null
var _rig_orbe_brujo: MeshInstance3D = null
var _fase_anim_bosque: float = 0.0
var _tiempo_anim_ataque_bosque: float = 0.0
var _altura_base_cuerpo_rig: float = 0.45
var _nodos_accesorios_goblin: Array[Node] = []


func inicializar_con_stats(nuevas_stats: EnemyStats, mult_dif: float) -> void:
	multiplicador_dificultad = mult_dif
	super.inicializar_con_stats(nuevas_stats, mult_dif)
	if enemy_id == "goblins":
		if nuevas_stats != null:
			var rol_leido: String = str(nuevas_stats.parametros_especiales.get("variante_rol", nuevas_stats.rol)).strip_edges()
			if rol_leido.is_empty():
				rol_leido = "melee"
			rol_goblin = rol_leido
	if enemy_id == "arboles_vivientes":
		velocidad_base = ARBOL_VELOCIDAD_PESADA


func _ready() -> void:
	super._ready()
	if enemy_id == "arboles_vivientes":
		velocidad_base = ARBOL_VELOCIDAD_PESADA
	if (get_instance_id() % 2) == 0:
		_direccion_strafe_brujo = -1.0
	_construir_silueta_bosque()


func _procesar_comportamiento_especial(delta: float) -> void:
	if estado_ia == EstadoIA.MUERTO:
		_en_salto_gnomo = false
		if raiz_visual != null and enemy_id == "arboles_vivientes":
			raiz_visual.rotation.x = 0.0
		return

	if estado_ia == EstadoIA.ATURDIDO:
		_en_salto_gnomo = false
		if raiz_visual != null and enemy_id == "arboles_vivientes":
			raiz_visual.rotation.x = 0.0
		_animar_rig_bosque(delta)
		return

	match enemy_id:
		"gnomos":
			_procesar_especial_gnomo(delta)
		"goblins":
			if rol_goblin == "ingeniero":
				_procesar_especial_goblin_ingeniero(delta)
			else:
				_procesar_chequeo_promocion_ingeniero(delta)
		"arboles_vivientes":
			_procesar_especial_arbol_viviente(delta)
		"brujo":
			_procesar_especial_brujo(delta)

	_animar_rig_bosque(delta)


func _procesar_estado_persecucion(delta: float) -> void:
	if tiempo_orden_campeon_restante > 0.0:
		super._procesar_estado_persecucion(delta)
		return

	match enemy_id:
		"goblins":
			match rol_goblin:
				"tirador":
					_procesar_posicionamiento_goblin_tirador(delta)
				"ingeniero":
					_procesar_tactica_goblin_ingeniero(delta)
				_:
					_procesar_persecucion_tactica_goblin(delta)
		"brujo":
			_procesar_posicionamiento_brujo(delta)
		_:
			if enemy_id == "gnomos" and _en_salto_gnomo and not is_on_floor():
				velocity.x = _impulso_horizontal_salto.x
				velocity.z = _impulso_horizontal_salto.z
				return
			super._procesar_estado_persecucion(delta)


func _obtener_duracion_destello_parry() -> float:
	if enemy_id == "arboles_vivientes":
		return ARBOL_DURACION_TELEGRAFO_PESADO
	return super._obtener_duracion_destello_parry()


func _obtener_intervalo_ataque() -> float:
	if enemy_id == "arboles_vivientes":
		return ARBOL_INTERVALO_ATAQUE_PESADO
	return super._obtener_intervalo_ataque()


func _obtener_sfx_ataque_enemigo() -> String:
	match enemy_id:
		"gnomos":
			return "forest_gnome_attack"
		"goblins":
			return "forest_goblin_attack"
		"arboles_vivientes":
			return "forest_treant_slam"
		"brujo":
			return "forest_warlock_cast"
		_:
			return ""


func _obtener_sfx_muerte_enemigo() -> String:
	match enemy_id:
		"gnomos":
			return "forest_gnome_death"
		"goblins":
			return "forest_goblin_death"
		"arboles_vivientes":
			return "forest_treant_death"
		"brujo":
			return "forest_warlock_death"
		_:
			return ""


func _iniciar_preparacion_ataque_parry() -> void:
	super._iniciar_preparacion_ataque_parry()
	if enemy_id == "arboles_vivientes":
		AudioManager.reproducir_sfx_3d("forest_treant_windup", global_position)


# ============================================================================
# 1. GNOMOS: ENJAMBRE VELOZ CON SALTO ABALANZADO (2.5 m - 4.5 m)
# ============================================================================

func _procesar_especial_gnomo(delta: float) -> void:
	if _cooldown_salto_gnomo > 0.0:
		_cooldown_salto_gnomo = maxf(0.0, _cooldown_salto_gnomo - delta)

	if _en_salto_gnomo and is_on_floor() and velocity.y <= 0.05:
		_en_salto_gnomo = false

	if estado_ia != EstadoIA.PERSECUCION or not is_on_floor() or _cooldown_salto_gnomo > 0.0:
		return

	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		return

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_xz: float = hacia_jugador.length()

	if dist_xz >= GNOMO_DISTANCIA_SALTO_MIN and dist_xz <= GNOMO_DISTANCIA_SALTO_MAX:
		var dir_salto: Vector3 = hacia_jugador / dist_xz
		_orientar_hacia_direccion(dir_salto, 1.0)
		var rapidez_salto: float = maxf(7.5, obtener_velocidad_efectiva() * GNOMO_MULTIPLICADOR_IMPULSO_XZ)
		_impulso_horizontal_salto = dir_salto * rapidez_salto
		velocity.x = _impulso_horizontal_salto.x
		velocity.z = _impulso_horizontal_salto.z
		velocity.y = GNOMO_IMPULSO_VERTICAL
		_en_salto_gnomo = true
		_cooldown_salto_gnomo = GNOMO_COOLDOWN_SALTO
		AudioManager.reproducir_sfx_3d("forest_gnome_leap", global_position)


# ============================================================================
# 2. GOBLINS: FLANQUEO EN ÁNGULOS, TIRADORES DE LANZAS E INGENIEROS DE CHOZAS
# ============================================================================

func _procesar_posicionamiento_goblin_tirador(delta: float) -> void:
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

	var dir_frente: Vector3 = hacia_jugador / dist_xz
	_orientar_hacia_direccion(dir_frente, delta * 8.0)

	var vel_tirador: float = obtener_velocidad_efectiva()
	if dist_xz < GOBLIN_DISTANCIA_TIRADOR_MIN:
		aplicar_movimiento_con_evasion(-dir_frente, vel_tirador, delta)
	elif dist_xz > GOBLIN_DISTANCIA_TIRADOR_MAX:
		aplicar_movimiento_con_evasion(dir_frente, vel_tirador, delta)
	else:
		var dir_lateral: Vector3 = Vector3(-dir_frente.z, 0.0, dir_frente.x) * _direccion_strafe_brujo
		aplicar_movimiento_con_evasion(dir_lateral, vel_tirador * 0.70, delta)

	if _cooldown_tiro_goblin > 0.0:
		_cooldown_tiro_goblin = maxf(0.0, _cooldown_tiro_goblin - delta)

	if _cooldown_tiro_goblin <= 0.0 and dist_xz <= GOBLIN_DISTANCIA_TIRADOR_MAX:
		_cooldown_tiro_goblin = GOBLIN_INTERVALO_DISPARO_TIRADOR
		_lanzar_jabalina_tirador(jugador)


func _lanzar_jabalina_tirador(jugador: Node3D) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_destino == null:
		return
	var origen: Vector3 = global_position + Vector3(0.0, 1.1, 0.0) + (-global_transform.basis.z * 0.5)
	var destino: Vector3 = jugador.global_position + Vector3(0.0, 1.0, 0.0)
	var dir: Vector3 = (destino - origen).normalized()

	var jabalina: ProyectilJabalinaGoblin = ProyectilJabalinaGoblin.new()
	jabalina.direccion_vuelo = dir
	jabalina.dano_impacto = obtener_dano_efectivo() * 0.90
	jabalina.emisor = self
	escena_destino.add_child(jabalina)
	jabalina.global_position = origen
	_tiempo_anim_ataque_bosque = 0.42
	AudioManager.reproducir_sfx_3d("forest_goblin_javelin_throw", global_position)


func _procesar_especial_goblin_ingeniero(delta: float) -> void:
	if _cooldown_construir_choza > 0.0:
		_cooldown_construir_choza = maxf(0.0, _cooldown_construir_choza - delta)

	if _cooldown_construir_choza <= 0.0 and estado_ia == EstadoIA.PERSECUCION:
		var arbol: SceneTree = get_tree()
		if arbol != null:
			var chozas: Array[Node] = arbol.get_nodes_in_group(GRUPO_CHOZAS_GOBLIN)
			if chozas.size() < 2:
				_cooldown_construir_choza = GOBLIN_COOLDOWN_CONSTRUCCION_INGENIERO
				_construir_choza_in_situ()


func _construir_choza_in_situ() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_destino == null:
		return
	var choza: GoblinHutStructure = GoblinHutStructure.new()
	choza.configurar_choza(multiplicador_dificultad)
	choza.position = global_position + Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
	escena_destino.add_child(choza)
	_tiempo_anim_ataque_bosque = 0.65
	AudioManager.reproducir_sfx_3d("forest_goblin_build_hut", global_position)


func _procesar_chequeo_promocion_ingeniero(delta: float) -> void:
	if esta_muerto:
		return
	_temporizador_chequeo_ingeniero_goblin -= delta
	if _temporizador_chequeo_ingeniero_goblin <= 0.0:
		_temporizador_chequeo_ingeniero_goblin = 2.5
		_verificar_transformacion_goblin_ingeniero()


func _verificar_transformacion_goblin_ingeniero() -> void:
	if esta_muerto or rol_goblin == "ingeniero":
		return
	var goblins_cercanos: Array[Node3D] = _obtener_goblins_cercanos_ordenados(12.0)
	if goblins_cercanos.size() < 4:
		return

	for gob: Node3D in goblins_cercanos:
		if gob is ForestEnemies and (gob as ForestEnemies).rol_goblin == "ingeniero":
			return

	if goblins_cercanos[0] == self:
		transformar_en_goblin_ingeniero()


func transformar_en_goblin_ingeniero() -> void:
	if rol_goblin == "ingeniero":
		return
	rol_goblin = "ingeniero"
	var st: EnemyStats = obtener_enemy_stats()
	if st != null:
		st.rol = "ingeniero"
		st.parametros_especiales["variante_rol"] = "ingeniero"
		st.parametros_especiales["rol"] = "ingeniero"
		st.parametros_especiales["otorga_resistencia_aliados"] = true
	_cooldown_construir_choza = 4.0
	_reconstruir_silueta_goblin()
	AudioManager.reproducir_sfx_3d("forest_goblin_group_cry", global_position)


func _procesar_tactica_goblin_ingeniero(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		super._procesar_estado_persecucion(delta)
		return

	var dist: float = global_position.distance_to(jugador.global_position)
	if dist > 4.5:
		super._procesar_estado_persecucion(delta)
	else:
		_procesar_persecucion_tactica_goblin(delta)


func _procesar_persecucion_tactica_goblin(delta: float) -> void:
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		estado_ia = EstadoIA.PATRULLA
		_origen_patrulla = global_position
		_elegir_nuevo_punto_patrulla()
		return

	var grupo_goblins: Array[Node3D] = _obtener_goblins_cercanos_ordenados(GOBLIN_RADIO_COORDINACION)
	var total_grupo: int = grupo_goblins.size()
	var mi_indice: int = grupo_goblins.find(self)
	if mi_indice < 0:
		mi_indice = 0

	var hacia_jugador: Vector3 = jugador.global_position - global_position
	hacia_jugador.y = 0.0
	var dist_jugador: float = hacia_jugador.length()
	if dist_jugador > 0.001:
		_orientar_hacia_direccion(hacia_jugador / dist_jugador, delta * 9.0)

	if total_grupo >= 2:
		_tiempo_espera_solitario_goblin = 0.0
		# Distribución angular uniforme alrededor del jugador para rodearlo
		var primer_goblin: Node3D = grupo_goblins[0]
		var vec_ref: Vector3 = primer_goblin.global_position - jugador.global_position
		var angulo_base: float = atan2(vec_ref.z, vec_ref.x)
		var angulo_objetivo: float = angulo_base + (TAU * float(mi_indice)) / float(total_grupo)
		var punto_flanqueo: Vector3 = jugador.global_position + Vector3(
			cos(angulo_objetivo) * GOBLIN_RADIO_RODEO,
			0.0,
			sin(angulo_objetivo) * GOBLIN_RADIO_RODEO
		)

		var hacia_slot: Vector3 = punto_flanqueo - global_position
		hacia_slot.y = 0.0
		if hacia_slot.length() > 0.45:
			var dir_slot: Vector3 = hacia_slot.normalized()
			var vel_flanqueo: float = obtener_velocidad_efectiva()
			aplicar_movimiento_con_evasion(dir_slot, vel_flanqueo, delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)

		# Sincronización grupal: cuando 2 o más goblins rodean al jugador, atacan coordinados
		var goblins_rodeando: int = 0
		for miembro: Node3D in grupo_goblins:
			var d_xz: float = Vector2(
				miembro.global_position.x - jugador.global_position.x,
				miembro.global_position.z - jugador.global_position.z
			).length()
			if d_xz <= GOBLIN_DISTANCIA_LISTO_ATAQUE:
				goblins_rodeando += 1

		if goblins_rodeando >= 2 and dist_jugador <= _obtener_distancia_ataque() + 0.55 and cooldown_ataque_restante <= 0.0:
			_iniciar_preparacion_ataque_parry()
			for companero: Node3D in grupo_goblins:
				if companero != self and companero.has_method("recibir_orden_ataque_sincronizado"):
					companero.call("recibir_orden_ataque_sincronizado")
			AudioManager.reproducir_sfx_3d("forest_goblin_group_cry", global_position, 0.0, 0.40)
	else:
		# Si queda un único goblin aislado, rodea brevemente y ataca tras agotar su paciencia táctica
		_tiempo_espera_solitario_goblin += delta
		if dist_jugador <= _obtener_distancia_ataque() and _tiempo_espera_solitario_goblin >= GOBLIN_PACIENCIA_SOLITARIO_MAX and cooldown_ataque_restante <= 0.0:
			_tiempo_espera_solitario_goblin = 0.0
			_iniciar_preparacion_ataque_parry()
		else:
			super._procesar_estado_persecucion(delta)


func recibir_orden_ataque_sincronizado() -> void:
	if esta_muerto or estado_ia != EstadoIA.PERSECUCION or cooldown_ataque_restante > 0.0:
		return
	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		return
	var dist_xz: float = Vector2(
		jugador.global_position.x - global_position.x,
		jugador.global_position.z - global_position.z
	).length()
	if dist_xz <= GOBLIN_DISTANCIA_LISTO_ATAQUE:
		_iniciar_preparacion_ataque_parry()


func _obtener_goblins_cercanos_ordenados(radio: float) -> Array[Node3D]:
	var lista: Array[Node3D] = []
	var arbol: SceneTree = get_tree()
	if arbol == null:
		lista.append(self)
		return lista

	var radio_sq: float = radio * radio
	var nodos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for n: Node in nodos:
		if not (n is Node3D) or not is_instance_valid(n):
			continue
		if n.has_method("esta_muerto_enemigo") and bool(n.call("esta_muerto_enemigo")):
			continue
		var n3d: Node3D = n
		if global_position.distance_squared_to(n3d.global_position) > radio_sq:
			continue
		if n3d.has_method("obtener_enemy_stats"):
			var st_raw: Variant = n3d.call("obtener_enemy_stats")
			if st_raw is EnemyStats:
				var st: EnemyStats = st_raw
				if st.id == "goblins":
					lista.append(n3d)

	if not lista.has(self):
		lista.append(self)

	lista.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.get_instance_id() < b.get_instance_id()
	)
	return lista


# ============================================================================
# 3. ÁRBOLES VIVIENTES: TANQUE PESADO CON TELÉGRAFO CLARO
# ============================================================================

func _procesar_especial_arbol_viviente(delta: float) -> void:
	if raiz_visual == null:
		return
	if estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
		raiz_visual.rotation.x = move_toward(raiz_visual.rotation.x, -0.24, 1.2 * delta)
	else:
		raiz_visual.rotation.x = move_toward(raiz_visual.rotation.x, 0.0, 2.0 * delta)


# ============================================================================
# 4. BRUJO / BRUJA: DISTANCIA 8-12 m, PROYECTIL PESADO Y PULSO DE APOYO (6.0 s)
# ============================================================================

func _procesar_especial_brujo(delta: float) -> void:
	if _tiempo_vfx_pulso > 0.0:
		_tiempo_vfx_pulso = maxf(0.0, _tiempo_vfx_pulso - delta)
		if _vfx_aura_apoyo != null:
			_vfx_aura_apoyo.visible = _tiempo_vfx_pulso > 0.0

	_temporizador_pulso_apoyo -= delta
	if _temporizador_pulso_apoyo <= 0.0:
		_temporizador_pulso_apoyo = BRUJO_INTERVALO_PULSO_APOYO
		_emitir_pulso_apoyo_brujo()

	if _cooldown_disparo_brujo > 0.0:
		_cooldown_disparo_brujo = maxf(0.0, _cooldown_disparo_brujo - delta)

	if estado_ia == EstadoIA.PERSECUCION and _cooldown_disparo_brujo <= 0.0:
		var jugador: Node3D = _obtener_jugador_detectable()
		if jugador != null:
			var dist_sq: float = global_position.distance_squared_to(jugador.global_position)
			if dist_sq <= (BRUJO_DISTANCIA_OPTIMA_MAX + 6.0) * (BRUJO_DISTANCIA_OPTIMA_MAX + 6.0):
				_disparar_proyectil_pesado_brujo(jugador)
				_cooldown_disparo_brujo = BRUJO_INTERVALO_DISPARO


func _procesar_posicionamiento_brujo(delta: float) -> void:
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

	var dir_frente: Vector3 = hacia_jugador / dist_xz
	_orientar_hacia_direccion(dir_frente, delta * 8.0)

	var vel_brujo: float = obtener_velocidad_efectiva()
	if dist_xz < BRUJO_DISTANCIA_OPTIMA_MIN:
		# Se aleja manteniendo la mirada sobre el jugador
		aplicar_movimiento_con_evasion(-dir_frente, vel_brujo, delta)
	elif dist_xz > BRUJO_DISTANCIA_OPTIMA_MAX:
		# Se aproxima hasta entrar en la banda óptima (8-12 m)
		aplicar_movimiento_con_evasion(dir_frente, vel_brujo, delta)
	else:
		# Desplazamiento lateral táctico dentro del rango óptimo
		var dir_lateral: Vector3 = Vector3(-dir_frente.z, 0.0, dir_frente.x) * _direccion_strafe_brujo
		aplicar_movimiento_con_evasion(dir_lateral, vel_brujo * 0.65, delta)


func _disparar_proyectil_pesado_brujo(jugador: Node3D) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var escena_destino: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_destino == null:
		return

	var origen: Vector3 = global_position + Vector3(0.0, 1.35, 0.0) + (-global_transform.basis.z * 0.65)
	var destino: Vector3 = jugador.global_position + Vector3(0.0, 1.0, 0.0)
	var direccion: Vector3 = (destino - origen).normalized()

	var proyectil: ProyectilHostilBrujo = ProyectilHostilBrujo.new()
	proyectil.direccion_vuelo = direccion
	proyectil.velocidad_lineal = BRUJO_VELOCIDAD_PROYECTIL
	proyectil.dano_impacto = obtener_dano_efectivo()
	proyectil.emisor = self

	escena_destino.add_child(proyectil)
	proyectil.global_position = origen
	_tiempo_anim_ataque_bosque = 0.45
	AudioManager.reproducir_sfx_3d("forest_warlock_cast", global_position)


func _emitir_pulso_apoyo_brujo() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = BRUJO_RADIO_PULSO_APOYO * BRUJO_RADIO_PULSO_APOYO
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var aliado_3d: Node3D = nodo
		if global_position.distance_squared_to(aliado_3d.global_position) <= radio_sq:
			if aliado_3d.has_method("aplicar_buff_aliado"):
				aliado_3d.call("aplicar_buff_aliado", BRUJO_BONUS_APOYO_PCT, BRUJO_DURACION_APOYO_S)

	_tiempo_vfx_pulso = 0.55
	_tiempo_anim_ataque_bosque = 0.65
	if _vfx_aura_apoyo != null:
		_vfx_aura_apoyo.visible = true
	AudioManager.reproducir_sfx_3d("forest_warlock_buff_pulse", global_position)


# ============================================================================
# CONSTRUCCIÓN DE FIGURAS 3D ARTICULADAS LOW-POLY (FASE 12, GL_COMPATIBILITY)
# ============================================================================

func _crear_mat_bosque(
	color: Color,
	roughness_val: float = 0.85,
	metallic_val: float = 0.0,
	unshaded: bool = false,
	color_emision: Color = Color(0.0, 0.0, 0.0, 0.0)
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif color_emision.a > 0.01:
		mat.emission_enabled = true
		mat.emission = Color(color_emision.r, color_emision.g, color_emision.b, 1.0)
		mat.emission_energy_multiplier = 1.2
	return mat


func _agregar_box_rig(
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


func _agregar_cilindro_rig(
	padre: Node3D,
	nombre: String,
	r_top: float,
	r_bot: float,
	altura: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material,
	segs: int = 8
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


func _agregar_esfera_rig(
	padre: Node3D,
	nombre: String,
	radio: float,
	altura: float,
	pos: Vector3,
	mat: Material,
	segs: int = 8,
	rings: int = 4
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = radio
	sm.height = altura
	sm.radial_segments = segs
	sm.rings = rings
	sm.material = mat
	mi.mesh = sm
	mi.position = pos
	padre.add_child(mi)
	return mi


func _crear_pivote_rig(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var p: Node3D = Node3D.new()
	p.name = nombre
	p.position = pos
	padre.add_child(p)
	return p


func _agregar_prisma_trap_rig(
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
	desplazamiento_sup_z: float = 0.0
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		ancho_inf,
		prof_inf,
		ancho_sup,
		prof_sup,
		alto,
		desplazamiento_sup_z
	)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_prisma_rig(
	padre: Node3D,
	nombre: String,
	tam: Vector3,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var pm: PrismMesh = PrismMesh.new()
	pm.size = tam
	pm.material = mat
	mi.mesh = pm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


func _construir_silueta_bosque() -> void:
	if _silueta_construida or raiz_visual == null:
		return
	_silueta_construida = true

	if malla_cuerpo != null:
		malla_cuerpo.visible = false

	_rig_bosque_root = Node3D.new()
	_rig_bosque_root.name = "ForestRigRoot"
	_rig_bosque_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_bosque_root)

	match enemy_id:
		"gnomos":
			_construir_rig_gnomo()
		"goblins":
			_construir_rig_goblin()
		"arboles_vivientes":
			_construir_rig_arbol_viviente()
		"brujo":
			_construir_rig_brujo()
		_:
			_construir_rig_gnomo()

	registrar_mallas_feedback_dano(_rig_bosque_root)


func _construir_rig_gnomo() -> void:
	fijar_escala_base_visual(Vector3(0.75, 0.72, 0.75))
	var mat_tunica: StandardMaterial3D = _crear_mat_bosque(Color(0.20, 0.44, 0.82, 1.0), 0.85)
	var mat_pantalon: StandardMaterial3D = _crear_mat_bosque(Color(0.16, 0.17, 0.22, 1.0), 0.90)
	var mat_cuero: StandardMaterial3D = _crear_mat_bosque(Color(0.38, 0.22, 0.11, 1.0), 0.85)
	var mat_oro: StandardMaterial3D = _crear_mat_bosque(Color(0.92, 0.74, 0.22, 1.0), 0.35, 0.75)
	var mat_piel: StandardMaterial3D = _crear_mat_bosque(Color(0.94, 0.76, 0.62, 1.0), 0.82)
	var mat_barba: StandardMaterial3D = _crear_mat_bosque(Color(0.94, 0.94, 0.96, 1.0), 0.92)
	var mat_ojo: StandardMaterial3D = _crear_mat_bosque(Color(0.08, 0.08, 0.10, 1.0), 0.40)
	var mat_gorro: StandardMaterial3D = _crear_mat_bosque(Color(0.86, 0.16, 0.16, 1.0), 0.85)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_tunica

	# Piernas cortas con pantalones ahusados y botas en cuña punteadas (base en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotL", Vector3(-0.14, 0.40, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotR", Vector3(0.14, 0.40, 0.0))
	for piv_pierna: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_cilindro_rig(piv_pierna, "TrouserMesh", 0.098, 0.078, 0.24, Vector3(0.0, -0.12, 0.0), Vector3.ZERO, mat_pantalon, 7)
		_agregar_prisma_trap_rig(piv_pierna, "BootBaseMesh", 0.155, 0.23, 0.125, 0.17, 0.14, Vector3(0.0, -0.33, -0.02), Vector3.ZERO, mat_cuero, 0.02)
		_agregar_cilindro_rig(piv_pierna, "BootTipMesh", 0.014, 0.064, 0.15, Vector3(0.0, -0.35, -0.17), Vector3(-90.0, 0.0, 0.0), mat_cuero, 6)

	# Torso: túnica cónica facetada con cintura marcada, faldón acampanado y hebilla dorada
	_altura_base_cuerpo_rig = 0.40
	_rig_cuerpo_pivot = _crear_pivote_rig(_rig_bosque_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_cilindro_rig(_rig_cuerpo_pivot, "GnomeTunicSkirtMesh", 0.30, 0.44, 0.28, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, mat_tunica, 8)
	_agregar_cilindro_rig(_rig_cuerpo_pivot, "GnomeTunicMesh", 0.23, 0.32, 0.48, Vector3(0.0, 0.48, 0.0), Vector3.ZERO, mat_tunica, 8)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GnomeRoundBackMesh", 0.34, 0.16, 0.26, 0.12, 0.42, Vector3(0.0, 0.46, 0.16), Vector3(-12.0, 0.0, 0.0), mat_tunica)
	_agregar_cilindro_rig(_rig_cuerpo_pivot, "GnomeBeltMesh", 0.31, 0.34, 0.10, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, mat_cuero, 8)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GnomeBeltBuckleMesh", 0.12, 0.06, 0.14, 0.055, 0.11, Vector3(0.0, 0.24, -0.33), Vector3.ZERO, mat_oro)

	# Cabeza: rostro esculpido con mejillas, nariz prominente, barba piramidal en 2 planos y gorro curvado en 2 tramos
	_rig_cabeza_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.72, -0.02))
	_agregar_esfera_rig(_rig_cabeza_pivot, "GnomeFaceMesh", 0.23, 0.42, Vector3(0.0, 0.20, 0.0), mat_piel, 7, 4)
	_agregar_esfera_rig(_rig_cabeza_pivot, "GnomeCheekL", 0.075, 0.11, Vector3(-0.12, 0.15, -0.17), mat_piel, 6, 3)
	_agregar_esfera_rig(_rig_cabeza_pivot, "GnomeCheekR", 0.075, 0.11, Vector3(0.12, 0.15, -0.17), mat_piel, 6, 3)
	_agregar_esfera_rig(_rig_cabeza_pivot, "GnomeNoseMesh", 0.082, 0.14, Vector3(0.0, 0.17, -0.24), mat_piel, 6, 4)
	_agregar_box_rig(_rig_cabeza_pivot, "GnomeEyeL", Vector3(0.052, 0.048, 0.036), Vector3(-0.082, 0.24, -0.20), Vector3(0.0, 0.0, -8.0), mat_ojo)
	_agregar_box_rig(_rig_cabeza_pivot, "GnomeEyeR", Vector3(0.052, 0.048, 0.036), Vector3(0.082, 0.24, -0.20), Vector3(0.0, 0.0, 8.0), mat_ojo)
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GnomeBrowL", 0.11, 0.055, 0.09, 0.045, 0.045, Vector3(-0.088, 0.295, -0.21), Vector3(0.0, 0.0, 14.0), mat_barba)
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GnomeBrowR", 0.11, 0.055, 0.09, 0.045, 0.045, Vector3(0.088, 0.295, -0.21), Vector3(0.0, 0.0, -14.0), mat_barba)
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GnomeBeardUpperMesh", 0.28, 0.13, 0.34, 0.14, 0.15, Vector3(0.0, 0.08, -0.20), Vector3(12.0, 0.0, 0.0), mat_barba)
	_agregar_prisma_rig(_rig_cabeza_pivot, "GnomeBeardLowerMesh", Vector3(0.28, 0.42, 0.14), Vector3(0.0, -0.14, -0.22), Vector3(14.0, 0.0, 180.0), mat_barba)
	var gorro: MeshInstance3D = _agregar_cilindro_rig(_rig_cabeza_pivot, "GnomeCapMesh", 0.14, 0.30, 0.38, Vector3(0.0, 0.48, 0.02), Vector3(12.0, 0.0, -6.0), mat_gorro, 8)
	var gorro_punta: MeshInstance3D = _agregar_cilindro_rig(gorro, "GnomeCapTipMesh", 0.02, 0.14, 0.34, Vector3(0.01, 0.30, 0.08), Vector3(28.0, 0.0, -10.0), mat_gorro, 7)
	_agregar_esfera_rig(gorro_punta, "GnomeCapPomMesh", 0.082, 0.16, Vector3(0.0, 0.19, 0.0), mat_barba, 6, 4)

	# Brazos con mangas ahusadas, guantes y WeaponHandSocketR sosteniendo garrote hacia -Z
	_rig_brazo_izq_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.30, 0.60, 0.0))
	_rig_brazo_der_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.30, 0.60, 0.0))
	for piv_brazo: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		_agregar_cilindro_rig(piv_brazo, "SleeveMesh", 0.088, 0.068, 0.36, Vector3(0.0, -0.17, 0.0), Vector3.ZERO, mat_tunica, 7)
		_agregar_esfera_rig(piv_brazo, "GloveMesh", 0.08, 0.14, Vector3(0.0, -0.38, -0.02), mat_cuero, 6, 4)

	_rig_socket_mano_der = _crear_pivote_rig(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.0, -0.38, -0.02))
	var garrote_root: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("garrote_gnomo")
	garrote_root.position = Vector3.ZERO
	garrote_root.rotation_degrees = Vector3(-76.0, 0.0, 0.0)
	_rig_socket_mano_der.add_child(garrote_root)


func _construir_rig_goblin() -> void:
	fijar_escala_base_visual(Vector3(0.92, 0.92, 0.92))
	var mat_piel: StandardMaterial3D = _crear_mat_bosque(Color(0.34, 0.60, 0.22, 1.0), 0.85)
	var mat_piel_oscura: StandardMaterial3D = _crear_mat_bosque(Color(0.24, 0.45, 0.16, 1.0), 0.88)
	var mat_cuero: StandardMaterial3D = _crear_mat_bosque(Color(0.34, 0.21, 0.12, 1.0), 0.88)
	var mat_tela: StandardMaterial3D = _crear_mat_bosque(Color(0.40, 0.30, 0.18, 1.0), 0.92)
	var mat_ojo: StandardMaterial3D = _crear_mat_bosque(Color(1.0, 0.90, 0.15, 1.0), 0.2, 0.0, true)
	var mat_colmillo: StandardMaterial3D = _crear_mat_bosque(Color(0.95, 0.94, 0.88, 1.0), 0.65)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_piel

	# Piernas dobladas en rodilla estilo criatura ágil con pies huesudos en cuña (base en y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotL", Vector3(-0.15, 0.62, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotR", Vector3(0.15, 0.62, 0.0))
	for piv_pierna: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_cilindro_rig(piv_pierna, "ThighMesh", 0.078, 0.056, 0.31, Vector3(0.0, -0.14, -0.04), Vector3(-22.0, 0.0, 0.0), mat_piel, 6)
		_agregar_cilindro_rig(piv_pierna, "ShinMesh", 0.056, 0.042, 0.31, Vector3(0.0, -0.42, 0.03), Vector3(18.0, 0.0, 0.0), mat_piel_oscura, 6)
		_agregar_cilindro_rig(piv_pierna, "AnkleWrapMesh", 0.056, 0.054, 0.12, Vector3(0.0, -0.50, 0.0), Vector3.ZERO, mat_cuero, 6)
		_agregar_prisma_trap_rig(piv_pierna, "BonyFootMesh", 0.115, 0.24, 0.085, 0.16, 0.075, Vector3(0.0, -0.585, -0.06), Vector3.ZERO, mat_piel, 0.02)

	# Torso encorvado trapezoidal con hombros marcados, costillas, taparrabos en cuña y hombrera diagonal
	_altura_base_cuerpo_rig = 0.62
	_rig_cuerpo_pivot = _crear_pivote_rig(_rig_bosque_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinTorsoMesh", 0.30, 0.21, 0.44, 0.27, 0.50, Vector3(0.0, 0.28, -0.02), Vector3(-14.0, 0.0, 0.0), mat_piel, -0.04)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinChestPlateMesh", 0.26, 0.07, 0.36, 0.09, 0.18, Vector3(0.0, 0.39, -0.15), Vector3(-14.0, 0.0, 0.0), mat_piel_oscura)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinRibsMesh", 0.24, 0.06, 0.30, 0.07, 0.14, Vector3(0.0, 0.22, -0.115), Vector3(-14.0, 0.0, 0.0), mat_piel_oscura)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinLoinclothFront", 0.20, 0.04, 0.26, 0.05, 0.28, Vector3(0.0, -0.02, -0.13), Vector3(10.0, 0.0, 0.0), mat_tela)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinLoinclothBack", 0.22, 0.04, 0.28, 0.05, 0.26, Vector3(0.0, -0.02, 0.12), Vector3(-10.0, 0.0, 0.0), mat_tela)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinBeltMesh", 0.36, 0.25, 0.34, 0.24, 0.09, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, mat_cuero)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinSidePouchMesh", 0.12, 0.13, 0.09, 0.10, 0.15, Vector3(-0.22, 0.06, -0.02), Vector3.ZERO, mat_cuero)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "GoblinShoulderPadMesh", 0.20, 0.23, 0.14, 0.17, 0.12, Vector3(-0.26, 0.52, -0.05), Vector3(0.0, 0.0, 22.0), mat_cuero)

	# Cabeza facetada en cuña con hocico/nariz puntiaguda, mandíbula, colmillos y orejas largas inclinadas
	_rig_cabeza_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 0.58, -0.10))
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GoblinSkullMesh", 0.28, 0.30, 0.34, 0.33, 0.28, Vector3(0.0, 0.18, -0.02), Vector3(8.0, 0.0, 0.0), mat_piel, -0.02)
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GoblinJawMesh", 0.20, 0.22, 0.27, 0.25, 0.10, Vector3(0.0, 0.04, -0.08), Vector3.ZERO, mat_piel_oscura, -0.03)
	_agregar_cilindro_rig(_rig_cabeza_pivot, "GoblinNoseMesh", 0.012, 0.056, 0.24, Vector3(0.0, 0.15, -0.26), Vector3(-78.0, 0.0, 0.0), mat_piel, 5)
	_agregar_box_rig(_rig_cabeza_pivot, "GoblinEyeL", Vector3(0.072, 0.046, 0.03), Vector3(-0.085, 0.21, -0.185), Vector3(0.0, 0.0, -16.0), mat_ojo)
	_agregar_box_rig(_rig_cabeza_pivot, "GoblinEyeR", Vector3(0.072, 0.046, 0.03), Vector3(0.085, 0.21, -0.185), Vector3(0.0, 0.0, 16.0), mat_ojo)
	_agregar_prisma_trap_rig(_rig_cabeza_pivot, "GoblinBrowRidgeMesh", 0.31, 0.08, 0.28, 0.06, 0.05, Vector3(0.0, 0.26, -0.185), Vector3(14.0, 0.0, 0.0), mat_piel_oscura)
	_agregar_cilindro_rig(_rig_cabeza_pivot, "GoblinFangL", 0.006, 0.02, 0.068, Vector3(-0.065, 0.095, -0.185), Vector3(-8.0, 0.0, 0.0), mat_colmillo, 4)
	_agregar_cilindro_rig(_rig_cabeza_pivot, "GoblinFangR", 0.006, 0.02, 0.068, Vector3(0.065, 0.095, -0.185), Vector3(-8.0, 0.0, 0.0), mat_colmillo, 4)
	_agregar_orejas_goblin(_rig_cabeza_pivot, mat_piel)

	# Brazos pivoteados en los hombros con WeaponHandSocketR en el extremo distal de ArmPivotR (0.0, -0.44, -0.05)
	_rig_brazo_izq_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.27, 0.50, -0.05))
	_rig_brazo_der_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.27, 0.50, -0.05))
	for piv_brazo: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		_agregar_cilindro_rig(piv_brazo, "UpperArmMesh", 0.056, 0.046, 0.24, Vector3(0.0, -0.12, 0.0), Vector3.ZERO, mat_piel, 6)
		_agregar_cilindro_rig(piv_brazo, "ForearmMesh", 0.046, 0.038, 0.23, Vector3(0.0, -0.33, -0.03), Vector3(-16.0, 0.0, 0.0), mat_piel_oscura, 6)
		_agregar_prisma_trap_rig(piv_brazo, "GoblinHandMesh", 0.082, 0.096, 0.074, 0.086, 0.088, Vector3(0.0, -0.44, -0.05), Vector3.ZERO, mat_piel)

	_rig_socket_mano_der = _crear_pivote_rig(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.0, -0.44, -0.05))
	_construir_accesorios_goblin(mat_piel)


func _construir_rig_arbol_viviente() -> void:
	fijar_escala_base_visual(ARBOL_ESCALA_VISUAL)
	var mat_corteza: StandardMaterial3D = _crear_mat_bosque(Color(0.32, 0.21, 0.12, 1.0), 0.94)
	var mat_corteza_osc: StandardMaterial3D = _crear_mat_bosque(Color(0.20, 0.13, 0.08, 1.0), 0.96)
	var mat_musgo: StandardMaterial3D = _crear_mat_bosque(Color(0.22, 0.48, 0.16, 1.0), 0.90)
	var mat_hojas: StandardMaterial3D = _crear_mat_bosque(Color(0.14, 0.42, 0.15, 1.0), 0.88)
	var mat_hojas_claras: StandardMaterial3D = _crear_mat_bosque(Color(0.22, 0.54, 0.20, 1.0), 0.88)
	var mat_ojo_ambar: StandardMaterial3D = _crear_mat_bosque(Color(1.0, 0.68, 0.10, 1.0), 0.2, 0.0, true)
	var mat_seta_tallo: StandardMaterial3D = _crear_mat_bosque(Color(0.88, 0.84, 0.72, 1.0), 0.85)
	var mat_seta_copa: StandardMaterial3D = _crear_mat_bosque(Color(0.76, 0.22, 0.16, 1.0), 0.80)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_corteza
	if vfx_destello_parry != null:
		vfx_destello_parry.scale = Vector3(1.4, 1.4, 1.4)

	# 2 troncos-raíz facetados con raíces divergentes en diagonal (y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotL", Vector3(-0.26, 0.58, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotR", Vector3(0.26, 0.58, 0.0))
	for piv_pierna: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		var s_raiz: float = -1.0 if piv_pierna == _rig_pierna_izq_pivot else 1.0
		_agregar_cilindro_rig(piv_pierna, "RootTrunkMesh", 0.15, 0.23, 0.58, Vector3(0.0, -0.29, 0.0), Vector3.ZERO, mat_corteza, 6)
		_agregar_prisma_trap_rig(piv_pierna, "RootToeFront", 0.16, 0.36, 0.09, 0.22, 0.11, Vector3(0.0, -0.525, -0.15), Vector3(12.0, 0.0, 0.0), mat_corteza_osc)
		_agregar_prisma_trap_rig(piv_pierna, "RootToeSide", 0.26, 0.16, 0.14, 0.10, 0.10, Vector3(s_raiz * 0.12, -0.53, 0.04), Vector3(0.0, 0.0, -s_raiz * 14.0), mat_corteza_osc)
		_agregar_prisma_trap_rig(piv_pierna, "RootToeBack", 0.14, 0.24, 0.08, 0.14, 0.10, Vector3(0.0, -0.53, 0.14), Vector3(-14.0, 0.0, 0.0), mat_corteza_osc)

	# Tronco principal irregular de 7 lados, hombros musculosos de corteza inclinada y cavidad facial
	_altura_base_cuerpo_rig = 0.58
	_rig_cuerpo_pivot = _crear_pivote_rig(_rig_bosque_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_cilindro_rig(_rig_cuerpo_pivot, "MainTrunkMesh", 0.36, 0.45, 1.12, Vector3(0.0, 0.56, 0.0), Vector3.ZERO, mat_corteza, 7)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "BarkPlateFrontL", 0.20, 0.13, 0.14, 0.10, 0.94, Vector3(-0.24, 0.56, -0.32), Vector3(0.0, 24.0, 6.0), mat_corteza_osc)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "BarkPlateFrontR", 0.20, 0.13, 0.14, 0.10, 0.94, Vector3(0.24, 0.56, -0.32), Vector3(0.0, -24.0, -6.0), mat_corteza_osc)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "BarkShoulderL", 0.28, 0.34, 0.20, 0.24, 0.26, Vector3(-0.38, 0.98, 0.0), Vector3(0.0, 0.0, 24.0), mat_corteza)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "BarkShoulderR", 0.28, 0.34, 0.20, 0.24, 0.26, Vector3(0.38, 0.98, 0.0), Vector3(0.0, 0.0, -24.0), mat_corteza)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "FaceHollowMesh", 0.34, 0.10, 0.40, 0.10, 0.34, Vector3(0.0, 0.72, -0.35), Vector3.ZERO, mat_corteza_osc)
	_agregar_box_rig(_rig_cuerpo_pivot, "TreeEyeL", Vector3(0.09, 0.062, 0.05), Vector3(-0.11, 0.78, -0.40), Vector3(0.0, 0.0, -12.0), mat_ojo_ambar)
	_agregar_box_rig(_rig_cuerpo_pivot, "TreeEyeR", Vector3(0.09, 0.062, 0.05), Vector3(0.11, 0.78, -0.40), Vector3(0.0, 0.0, 12.0), mat_ojo_ambar)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "TreeJawMesh", 0.24, 0.10, 0.34, 0.13, 0.11, Vector3(0.0, 0.54, -0.38), Vector3(14.0, 0.0, 0.0), mat_corteza)
	_agregar_prisma_rig(_rig_cuerpo_pivot, "MossShoulderL", Vector3(0.32, 0.16, 0.28), Vector3(-0.36, 1.12, 0.0), Vector3(0.0, 0.0, 22.0), mat_musgo)
	_agregar_prisma_rig(_rig_cuerpo_pivot, "MossShoulderR", Vector3(0.32, 0.16, 0.28), Vector3(0.36, 1.12, 0.0), Vector3(0.0, 0.0, -22.0), mat_musgo)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "BackBarkRidge", 0.32, 0.16, 0.20, 0.12, 0.88, Vector3(0.0, 0.58, 0.38), Vector3(-8.0, 0.0, 0.0), mat_corteza_osc)
	for idx_seta: int in range(3):
		var sx: float = -0.14 + float(idx_seta) * 0.14
		var sy: float = 0.42 + float(idx_seta % 2) * 0.22
		_agregar_cilindro_rig(_rig_cuerpo_pivot, "BackMushroomStem_%d" % idx_seta, 0.022, 0.028, 0.11, Vector3(sx, sy, 0.46), Vector3(72.0, 0.0, 0.0), mat_seta_tallo, 5)
		_agregar_cilindro_rig(_rig_cuerpo_pivot, "BackMushroomCap_%d" % idx_seta, 0.015, 0.075, 0.06, Vector3(sx, sy + 0.02, 0.52), Vector3(72.0, 0.0, 0.0), mat_seta_copa, 6)

	# Corona superior facetada con TreeCrownMesh y prismas de follaje
	_rig_cabeza_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 1.08, 0.0))
	_agregar_cilindro_rig(_rig_cabeza_pivot, "CrownBaseTrunk", 0.28, 0.36, 0.28, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, mat_corteza, 6)
	var copa: MeshInstance3D = _agregar_esfera_rig(_rig_cabeza_pivot, "TreeCrownMesh", 0.56, 0.86, Vector3(0.0, 0.46, 0.0), mat_hojas, 6, 3)
	_agregar_esfera_rig(copa, "FoliageClusterL", 0.42, 0.64, Vector3(-0.42, -0.06, 0.06), mat_hojas_claras, 6, 3)
	_agregar_esfera_rig(copa, "FoliageClusterR", 0.42, 0.64, Vector3(0.42, -0.04, -0.05), mat_hojas_claras, 6, 3)
	_agregar_prisma_rig(copa, "FoliageClusterTop", Vector3(0.76, 0.48, 0.72), Vector3(0.0, 0.40, 0.0), Vector3(0.0, 28.0, 0.0), mat_hojas)
	_agregar_cilindro_rig(_rig_cabeza_pivot, "ShoulderBranchL", 0.045, 0.10, 0.58, Vector3(-0.48, 0.12, 0.0), Vector3(0.0, 0.0, 56.0), mat_corteza, 6)
	_agregar_cilindro_rig(_rig_cabeza_pivot, "ShoulderBranchR", 0.045, 0.10, 0.58, Vector3(0.48, 0.12, 0.0), Vector3(0.0, 0.0, -56.0), mat_corteza, 6)

	# Antebrazos-rama ahusados con 3 garras divergentes
	_rig_brazo_izq_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.46, 0.94, 0.0))
	_rig_brazo_der_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.46, 0.94, 0.0))
	for piv_brazo: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var lado_signo: float = -1.0 if piv_brazo == _rig_brazo_izq_pivot else 1.0
		_agregar_cilindro_rig(piv_brazo, "BranchUpperArm", 0.15, 0.11, 0.56, Vector3(lado_signo * 0.06, -0.26, 0.0), Vector3(0.0, 0.0, lado_signo * -10.0), mat_corteza, 6)
		_agregar_cilindro_rig(piv_brazo, "BranchForearm", 0.12, 0.16, 0.62, Vector3(lado_signo * 0.10, -0.78, -0.06), Vector3(-14.0, 0.0, 0.0), mat_corteza_osc, 6)
		for dedo_idx: int in range(3):
			var spread_d: float = float(dedo_idx - 1)
			var off_x: float = spread_d * 0.09 + lado_signo * 0.10
			_agregar_cilindro_rig(piv_brazo, "WoodClaw_%d" % dedo_idx, 0.012, 0.042, 0.26, Vector3(off_x, -1.16, -0.14), Vector3(-22.0, 0.0, -spread_d * 18.0), mat_corteza, 5)


func _construir_rig_brujo() -> void:
	fijar_escala_base_visual(Vector3(1.0, 1.05, 1.0))
	var mat_tunica: StandardMaterial3D = _crear_mat_bosque(Color(0.24, 0.10, 0.38, 1.0), 0.85)
	var mat_capa: StandardMaterial3D = _crear_mat_bosque(Color(0.16, 0.07, 0.26, 1.0), 0.90)
	var mat_faja: StandardMaterial3D = _crear_mat_bosque(Color(0.56, 0.22, 0.82, 1.0), 0.65)
	var mat_sombra: StandardMaterial3D = _crear_mat_bosque(Color(0.05, 0.03, 0.08, 1.0), 0.95)
	var mat_ojo_violeta: StandardMaterial3D = _crear_mat_bosque(Color(0.84, 0.34, 1.0, 1.0), 0.2, 0.0, true)
	var mat_gema: StandardMaterial3D = _crear_mat_bosque(Color(0.78, 0.28, 1.0, 1.0), 0.15, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_tunica

	# Botas puntiagudas oscuras bajo la túnica (y = 0.0)
	_rig_pierna_izq_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotL", Vector3(-0.13, 0.38, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_rig(_rig_bosque_root, "LegPivotR", Vector3(0.13, 0.38, 0.0))
	for piv_pierna: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		_agregar_cilindro_rig(piv_pierna, "WarlockBootShaft", 0.07, 0.06, 0.26, Vector3(0.0, -0.15, 0.0), Vector3.ZERO, mat_sombra, 6)
		_agregar_prisma_trap_rig(piv_pierna, "WarlockBootFoot", 0.115, 0.22, 0.09, 0.15, 0.09, Vector3(0.0, -0.335, -0.04), Vector3.ZERO, mat_sombra, 0.02)

	# Túnica octogonal fluida con cuello alto diagonal, capa en punta y hombreras inclinadas
	_altura_base_cuerpo_rig = 0.38
	_rig_cuerpo_pivot = _crear_pivote_rig(_rig_bosque_root, "BodyPivot", Vector3(0.0, _altura_base_cuerpo_rig, 0.0))
	_agregar_cilindro_rig(_rig_cuerpo_pivot, "WarlockRobeMesh", 0.22, 0.46, 1.12, Vector3(0.0, 0.52, 0.0), Vector3.ZERO, mat_tunica, 8)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "WarlockCapeBack", 0.36, 0.06, 0.58, 0.07, 1.04, Vector3(0.0, 0.56, 0.27), Vector3(-12.0, 0.0, 0.0), mat_capa)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "WarlockRunicSash", 0.22, 0.05, 0.13, 0.05, 0.92, Vector3(0.0, 0.46, -0.30), Vector3(-12.0, 0.0, 0.0), mat_faja)
	_agregar_prisma_rig(_rig_cuerpo_pivot, "WarlockBroochMesh", Vector3(0.13, 0.16, 0.08), Vector3(0.0, 0.92, -0.245), Vector3.ZERO, mat_gema)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "WarlockHighCollar", 0.36, 0.26, 0.50, 0.28, 0.24, Vector3(0.0, 1.08, 0.07), Vector3(-16.0, 0.0, 0.0), mat_capa, 0.07)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "WarlockPauldronL", 0.28, 0.25, 0.16, 0.18, 0.12, Vector3(-0.36, 1.03, 0.0), Vector3(0.0, 0.0, 32.0), mat_faja)
	_agregar_prisma_trap_rig(_rig_cuerpo_pivot, "WarlockPauldronR", 0.28, 0.25, 0.16, 0.18, 0.12, Vector3(0.36, 1.03, 0.0), Vector3(0.0, 0.0, -32.0), mat_faja)

	# Rostro sombreado y sombrero en 3 segmentos inclinados
	_rig_cabeza_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "HeadPivot", Vector3(0.0, 1.12, 0.0))
	_agregar_esfera_rig(_rig_cabeza_pivot, "WarlockShadowFace", 0.19, 0.36, Vector3(0.0, 0.16, 0.0), mat_sombra, 7, 4)
	_agregar_box_rig(_rig_cabeza_pivot, "WarlockEyeL", Vector3(0.065, 0.036, 0.028), Vector3(-0.07, 0.18, -0.17), Vector3(0.0, 0.0, -10.0), mat_ojo_violeta)
	_agregar_box_rig(_rig_cabeza_pivot, "WarlockEyeR", Vector3(0.065, 0.036, 0.028), Vector3(0.07, 0.18, -0.17), Vector3(0.0, 0.0, 10.0), mat_ojo_violeta)
	var sombrero: MeshInstance3D = _agregar_cilindro_rig(_rig_cabeza_pivot, "WarlockHatMesh", 0.52, 0.58, 0.045, Vector3(0.0, 0.30, 0.0), Vector3(-8.0, 0.0, 4.0), mat_capa, 9)
	_agregar_cilindro_rig(sombrero, "WarlockHatBand", 0.25, 0.28, 0.085, Vector3(0.0, 0.065, 0.0), Vector3.ZERO, mat_faja, 8)
	_agregar_cilindro_rig(sombrero, "WarlockHatConeBase", 0.16, 0.26, 0.26, Vector3(0.0, 0.21, 0.01), Vector3(10.0, 0.0, 0.0), mat_tunica, 8)
	_agregar_cilindro_rig(sombrero, "WarlockHatConeMid", 0.08, 0.16, 0.24, Vector3(0.0, 0.40, 0.07), Vector3(26.0, 0.0, -6.0), mat_tunica, 7)
	_agregar_cilindro_rig(sombrero, "WarlockHatConeTip", 0.015, 0.08, 0.22, Vector3(-0.02, 0.54, 0.19), Vector3(52.0, 0.0, -10.0), mat_capa, 6)

	# Brazos con WeaponHandSocketR (bastón retorcido en puño) y WeaponHandSocketL (grimorio flotante sobre palma)
	_rig_brazo_izq_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotL", Vector3(-0.34, 0.96, 0.0))
	_rig_brazo_der_pivot = _crear_pivote_rig(_rig_cuerpo_pivot, "ArmPivotR", Vector3(0.34, 0.96, 0.0))
	for piv_brazo: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		_agregar_cilindro_rig(piv_brazo, "WarlockSleeveMesh", 0.09, 0.175, 0.52, Vector3(0.0, -0.24, -0.06), Vector3(-22.0, 0.0, 0.0), mat_tunica, 7)
		_agregar_esfera_rig(piv_brazo, "WarlockHandMesh", 0.06, 0.12, Vector3(0.0, -0.50, -0.16), mat_sombra, 6, 4)

	_rig_socket_mano_der = _crear_pivote_rig(_rig_brazo_der_pivot, "WeaponHandSocketR", Vector3(0.0, -0.50, -0.16))
	var baston_root: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("baston_brujo")
	baston_root.position = Vector3.ZERO
	baston_root.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	_rig_socket_mano_der.add_child(baston_root)
	_rig_orbe_brujo = baston_root.find_child("WarlockStaffOrbMesh", true, false) as MeshInstance3D

	_rig_socket_mano_izq = _crear_pivote_rig(_rig_brazo_izq_pivot, "WeaponHandSocketL", Vector3(0.0, -0.50, -0.16))
	var grimorio: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("grimorio_brujo")
	grimorio.position = Vector3(0.0, 0.14, -0.08)
	_rig_socket_mano_izq.add_child(grimorio)

	_vfx_aura_apoyo = MeshInstance3D.new()
	_vfx_aura_apoyo.name = "SupportAuraVFX"
	var disco_aura: CylinderMesh = CylinderMesh.new()
	disco_aura.top_radius = 2.4
	disco_aura.bottom_radius = 2.4
	disco_aura.height = 0.06
	disco_aura.radial_segments = 12
	var mat_aura: StandardMaterial3D = StandardMaterial3D.new()
	mat_aura.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_aura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_aura.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_aura.albedo_color = Color(0.68, 0.25, 1.0, 0.45)
	disco_aura.material = mat_aura
	_vfx_aura_apoyo.mesh = disco_aura
	_vfx_aura_apoyo.position = Vector3(0.0, 0.08, 0.0)
	_vfx_aura_apoyo.visible = false
	raiz_visual.add_child(_vfx_aura_apoyo)


func _agregar_lanza_modelo(padre: Node3D) -> void:
	var mat_madera: StandardMaterial3D = _crear_mat_bosque(Color(0.46, 0.30, 0.16, 1.0), 0.88)
	var mat_metal: StandardMaterial3D = _crear_mat_bosque(Color(0.76, 0.78, 0.82, 1.0), 0.40, 0.65)
	_agregar_cilindro_rig(padre, "SpearShaftMesh", 0.028, 0.028, 1.55, Vector3(0.0, 0.0, -0.25), Vector3(82.0, 0.0, 0.0), mat_madera, 6)
	_agregar_box_rig(padre, "SpearBladeMesh", Vector3(0.07, 0.26, 0.04), Vector3(0.0, 0.11, -1.06), Vector3(82.0, 0.0, 0.0), mat_metal)


func _agregar_cuchillo_modelo(padre: Node3D) -> void:
	var mat_madera: StandardMaterial3D = _crear_mat_bosque(Color(0.40, 0.25, 0.12, 1.0), 0.88)
	var mat_metal: StandardMaterial3D = _crear_mat_bosque(Color(0.80, 0.82, 0.85, 1.0), 0.35, 0.65)
	_agregar_cilindro_rig(padre, "KnifeHandle", 0.024, 0.024, 0.20, Vector3.ZERO, Vector3(78.0, 0.0, 0.0), mat_madera, 6)
	_agregar_box_rig(padre, "KnifeGuard", Vector3(0.11, 0.03, 0.04), Vector3(0.0, 0.02, -0.09), Vector3(78.0, 0.0, 0.0), mat_metal)
	_agregar_box_rig(padre, "KnifeBlade", Vector3(0.028, 0.36, 0.075), Vector3(0.0, 0.08, -0.26), Vector3(72.0, 0.0, 0.0), mat_metal)


func _agregar_orejas_goblin(padre: Node3D, mat_cuerpo: StandardMaterial3D) -> void:
	_agregar_cilindro_rig(padre, "GoblinLeftEar", 0.01, 0.07, 0.34, Vector3(-0.27, 0.22, 0.02), Vector3(0.0, 0.0, 72.0), mat_cuerpo, 5)
	_agregar_cilindro_rig(padre, "GoblinRightEar", 0.01, 0.07, 0.34, Vector3(0.27, 0.22, 0.02), Vector3(0.0, 0.0, -72.0), mat_cuerpo, 5)


func _reconstruir_silueta_goblin() -> void:
	if raiz_visual == null:
		return
	var mat_cuerpo: StandardMaterial3D = _crear_mat_bosque(Color(0.34, 0.60, 0.22, 1.0), 0.85)
	_construir_accesorios_goblin(mat_cuerpo)
	if _rig_bosque_root != null and is_instance_valid(_rig_bosque_root):
		registrar_mallas_feedback_dano(_rig_bosque_root)


func _construir_accesorios_goblin(_mat_cuerpo: StandardMaterial3D) -> void:
	if raiz_visual == null:
		return
	if _accesorios_goblin_root != null and is_instance_valid(_accesorios_goblin_root):
		if _accesorios_goblin_root.get_parent() != null:
			_accesorios_goblin_root.get_parent().remove_child(_accesorios_goblin_root)
		_accesorios_goblin_root.queue_free()
		_accesorios_goblin_root = null
	for nodo_acc: Node in _nodos_accesorios_goblin:
		if nodo_acc != null and is_instance_valid(nodo_acc):
			if nodo_acc.get_parent() != null:
				nodo_acc.get_parent().remove_child(nodo_acc)
			nodo_acc.queue_free()
	_nodos_accesorios_goblin.clear()

	var padre_acc: Node3D = _rig_cuerpo_pivot if _rig_cuerpo_pivot != null else raiz_visual
	var padre_cabeza: Node3D = _rig_cabeza_pivot if _rig_cabeza_pivot != null else padre_acc
	var padre_mano_der: Node3D = _rig_socket_mano_der if _rig_socket_mano_der != null else (_rig_brazo_der_pivot if _rig_brazo_der_pivot != null else padre_acc)

	_accesorios_goblin_root = Node3D.new()
	_accesorios_goblin_root.name = "GoblinAccessories"
	padre_acc.add_child(_accesorios_goblin_root)

	match rol_goblin:
		"tirador":
			var mat_pluma_amarilla: StandardMaterial3D = _crear_mat_bosque(Color(0.96, 0.78, 0.14, 1.0), 0.85)
			var mat_pluma_verde: StandardMaterial3D = _crear_mat_bosque(Color(0.36, 0.84, 0.24, 1.0), 0.85)
			var mat_cuero: StandardMaterial3D = _crear_mat_bosque(Color(0.32, 0.20, 0.12, 1.0), 0.88)
			var mat_madera: StandardMaterial3D = _crear_mat_bosque(Color(0.46, 0.30, 0.16, 1.0), 0.88)

			var penacho: MeshInstance3D = _agregar_prisma_trap_rig(padre_cabeza, "PlumeMesh", 0.35, 0.34, 0.32, 0.31, 0.08, Vector3(0.0, 0.32, -0.02), Vector3.ZERO, mat_cuero)
			_agregar_prisma_rig(penacho, "PlumeFeatherCenter", Vector3(0.06, 0.32, 0.12), Vector3(0.0, 0.18, 0.02), Vector3(14.0, 0.0, 0.0), mat_pluma_amarilla)
			_agregar_prisma_rig(penacho, "PlumeFeatherL", Vector3(0.055, 0.26, 0.10), Vector3(-0.09, 0.15, 0.04), Vector3(14.0, 0.0, 22.0), mat_pluma_verde)
			_agregar_prisma_rig(penacho, "PlumeFeatherR", Vector3(0.055, 0.26, 0.10), Vector3(0.09, 0.15, 0.04), Vector3(14.0, 0.0, -22.0), mat_pluma_verde)
			_nodos_accesorios_goblin.append(penacho)

			var carcaj: MeshInstance3D = _agregar_cilindro_rig(_accesorios_goblin_root, "QuiverMesh", 0.11, 0.085, 0.56, Vector3(0.04, 0.34, 0.19), Vector3(14.0, 0.0, 22.0), mat_cuero, 6)
			for idx_asta: int in range(3):
				var off_a: float = -0.04 + float(idx_asta) * 0.04
				_agregar_cilindro_rig(carcaj, "QuiverShaft_%d" % idx_asta, 0.016, 0.016, 0.38, Vector3(off_a, 0.30, 0.0), Vector3.ZERO, mat_madera, 5)

			var lanza_t: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("jabalina_goblin")
			lanza_t.position = Vector3.ZERO
			lanza_t.rotation_degrees = Vector3(-82.0, 0.0, 0.0)
			padre_mano_der.add_child(lanza_t)
			_nodos_accesorios_goblin.append(lanza_t)

		"ingeniero":
			var mat_cobre: StandardMaterial3D = _crear_mat_bosque(Color(0.82, 0.48, 0.22, 1.0), 0.40, 0.72)
			var mat_lente_cian: StandardMaterial3D = _crear_mat_bosque(Color(0.28, 0.90, 1.0, 1.0), 0.15, 0.10, true)
			var mat_madera_m: StandardMaterial3D = _crear_mat_bosque(Color(0.46, 0.30, 0.17, 1.0), 0.88)
			var mat_cuero: StandardMaterial3D = _crear_mat_bosque(Color(0.32, 0.20, 0.12, 1.0), 0.88)

			var gafas: MeshInstance3D = _agregar_cilindro_rig(padre_cabeza, "EngineerGogglesMesh", 0.19, 0.23, 0.16, Vector3(0.0, 0.34, -0.02), Vector3.ZERO, mat_cobre, 8)
			_agregar_cilindro_rig(gafas, "EngineerLensL", 0.058, 0.058, 0.05, Vector3(-0.085, -0.04, -0.20), Vector3(90.0, 0.0, 0.0), mat_lente_cian, 7)
			_agregar_cilindro_rig(gafas, "EngineerLensR", 0.058, 0.058, 0.05, Vector3(0.085, -0.04, -0.20), Vector3(90.0, 0.0, 0.0), mat_lente_cian, 7)
			_nodos_accesorios_goblin.append(gafas)

			var mochila: MeshInstance3D = _agregar_prisma_trap_rig(_accesorios_goblin_root, "EngineerLogPackMesh", 0.38, 0.20, 0.44, 0.23, 0.44, Vector3(0.0, 0.32, 0.22), Vector3(-12.0, 0.0, 0.0), mat_cuero)
			for idx_tronco: int in range(3):
				var lx: float = -0.11 + float(idx_tronco) * 0.11
				_agregar_cilindro_rig(mochila, "LogPlank_%d" % idx_tronco, 0.050, 0.050, 0.66, Vector3(lx, 0.10, 0.02), Vector3(0.0, 0.0, float(idx_tronco - 1) * -6.0), mat_madera_m, 6)

			var mazo_root: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("mazo_ingeniero")
			mazo_root.position = Vector3.ZERO
			mazo_root.rotation_degrees = Vector3(-74.0, 0.0, 0.0)
			padre_mano_der.add_child(mazo_root)
			_nodos_accesorios_goblin.append(mazo_root)

		_:
			var mat_bandana: StandardMaterial3D = _crear_mat_bosque(Color(0.86, 0.16, 0.16, 1.0), 0.85)
			var mat_cuero: StandardMaterial3D = _crear_mat_bosque(Color(0.32, 0.20, 0.12, 1.0), 0.88)

			var bandana: MeshInstance3D = _agregar_prisma_trap_rig(padre_cabeza, "MeleeBandanaMesh", 0.36, 0.35, 0.34, 0.33, 0.085, Vector3(0.0, 0.29, -0.02), Vector3.ZERO, mat_bandana)
			_agregar_prisma_trap_rig(bandana, "BandanaRibbonL", 0.035, 0.025, 0.055, 0.03, 0.24, Vector3(-0.06, -0.10, 0.19), Vector3(24.0, 0.0, 12.0), mat_bandana)
			_agregar_prisma_trap_rig(bandana, "BandanaRibbonR", 0.035, 0.025, 0.055, 0.03, 0.22, Vector3(0.06, -0.09, 0.19), Vector3(28.0, 0.0, -14.0), mat_bandana)
			_nodos_accesorios_goblin.append(bandana)

			_agregar_prisma_trap_rig(_accesorios_goblin_root, "MeleeBeltScabbardMesh", 0.055, 0.06, 0.085, 0.085, 0.28, Vector3(-0.22, 0.08, 0.06), Vector3(24.0, 0.0, 14.0), mat_cuero)

			var cuchillo_root: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque("daga_goblin")
			cuchillo_root.position = Vector3.ZERO
			cuchillo_root.rotation_degrees = Vector3(-72.0, 0.0, 0.0)
			padre_mano_der.add_child(cuchillo_root)
			_nodos_accesorios_goblin.append(cuchillo_root)


# ============================================================================
# ANIMACIÓN PROCEDURAL EN TIEMPO REAL DE LOS RIGS DEL BOSQUE (FASE 12)
# ============================================================================

func _animar_rig_bosque(delta: float) -> void:
	if _rig_bosque_root == null or not is_instance_valid(_rig_bosque_root):
		return

	var dt: float = maxf(0.0, delta)
	if _tiempo_anim_ataque_bosque > 0.0:
		_tiempo_anim_ataque_bosque = maxf(0.0, _tiempo_anim_ataque_bosque - dt)

	var vel_xz: float = Vector2(velocity.x, velocity.z).length()
	var en_mov: bool = vel_xz > 0.15
	var peso_mov: float = clampf(vel_xz / maxf(1.0, velocidad_base), 0.0, 1.35) if en_mov else 0.0

	var tasa_fase: float = 3.2
	match enemy_id:
		"gnomos":
			tasa_fase = 13.0 if en_mov else 4.2
		"goblins":
			tasa_fase = 10.5 if en_mov else 3.6
		"arboles_vivientes":
			tasa_fase = 4.2 if en_mov else 2.2
		"brujo":
			tasa_fase = 3.8

	_fase_anim_bosque = fmod(_fase_anim_bosque + dt * tasa_fase, TAU)

	var seno: float = sin(_fase_anim_bosque)
	var coseno: float = cos(_fase_anim_bosque)
	var cuerpo_rot: Vector3 = Vector3.ZERO
	var cuerpo_pos_y: float = _altura_base_cuerpo_rig
	var cabeza_rot: Vector3 = Vector3.ZERO
	var brazo_der_rot: Vector3 = Vector3.ZERO
	var brazo_izq_rot: Vector3 = Vector3.ZERO
	var pierna_der_rot: Vector3 = Vector3.ZERO
	var pierna_izq_rot: Vector3 = Vector3.ZERO

	if estado_ia == EstadoIA.ATURDIDO:
		cuerpo_rot = Vector3(-0.12, 0.0, sin(_fase_anim_bosque * 0.8) * 0.18)
		cabeza_rot = Vector3(-0.48, sin(_fase_anim_bosque * 1.2) * 0.22, cos(_fase_anim_bosque * 0.8) * 0.16)
		brazo_der_rot = Vector3(-0.20, 0.0, -0.25)
		brazo_izq_rot = Vector3(-0.20, 0.0, 0.25)
	elif estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
		if enemy_id == "arboles_vivientes":
			cuerpo_rot = Vector3(0.24, 0.0, 0.0)
			cabeza_rot = Vector3(0.14, 0.0, 0.0)
			brazo_der_rot = Vector3(2.15, 0.0, -0.18)
			brazo_izq_rot = Vector3(2.15, 0.0, 0.18)
		else:
			cuerpo_rot = Vector3(0.18, -0.34, 0.0)
			cabeza_rot = Vector3(-0.08, 0.24, 0.0)
			brazo_der_rot = Vector3(2.05, 0.0, -0.24)
			brazo_izq_rot = Vector3(0.45, 0.0, 0.20)
	elif estado_ia == EstadoIA.ATACANDO or _tiempo_anim_ataque_bosque > 0.0:
		match enemy_id:
			"brujo":
				cuerpo_pos_y = _altura_base_cuerpo_rig + 0.14 + seno * 0.06
				cuerpo_rot = Vector3(0.12, 0.0, 0.0)
				brazo_der_rot = Vector3(1.95, 0.0, -0.18)
				brazo_izq_rot = Vector3(1.05, 0.25, 0.22)
			"arboles_vivientes":
				cuerpo_rot = Vector3(-0.28, 0.0, 0.0)
				brazo_der_rot = Vector3(-1.25, 0.0, -0.12)
				brazo_izq_rot = Vector3(-1.25, 0.0, 0.12)
			"goblins":
				if rol_goblin == "ingeniero":
					var golpe_martillo: float = sin(_tiempo_anim_ataque_bosque * 26.0)
					cuerpo_rot = Vector3(-0.22 + golpe_martillo * 0.12, 0.18, 0.0)
					brazo_der_rot = Vector3(0.60 + golpe_martillo * 1.15, 0.0, -0.10)
					brazo_izq_rot = Vector3(0.35, 0.0, 0.15)
				elif rol_goblin == "tirador":
					var f_tiro: float = clampf(_tiempo_anim_ataque_bosque / 0.42, 0.0, 1.0)
					cuerpo_rot = Vector3(-0.20, lerpf(0.42, -0.22, f_tiro), 0.0)
					brazo_der_rot = Vector3(lerpf(-0.95, 1.45, f_tiro), -0.16, -0.18)
					brazo_izq_rot = Vector3(0.65, 0.30, 0.25)
				else:
					cuerpo_rot = Vector3(-0.24, 0.38, 0.0)
					brazo_der_rot = Vector3(-1.20, 0.0, -0.18)
					brazo_izq_rot = Vector3(0.40, 0.0, 0.22)
			_:
				cuerpo_rot = Vector3(-0.22, 0.36, 0.0)
				brazo_der_rot = Vector3(-1.22, 0.0, -0.16)
				brazo_izq_rot = Vector3(0.42, 0.0, 0.20)
	else:
		match enemy_id:
			"gnomos":
				if _en_salto_gnomo:
					cuerpo_rot = Vector3(-0.46, 0.0, 0.0)
					cabeza_rot = Vector3(0.28, 0.0, 0.0)
					brazo_der_rot = Vector3(1.52, 0.0, -0.18)
					brazo_izq_rot = Vector3(1.52, 0.0, 0.18)
					pierna_der_rot = Vector3(-0.62, 0.0, 0.0)
					pierna_izq_rot = Vector3(-0.62, 0.0, 0.0)
				else:
					var amp_gnomo: float = 0.68 * peso_mov + 0.10
					cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.06 * peso_mov + 0.015)
					cuerpo_rot = Vector3(-0.10 * peso_mov, seno * 0.12 * peso_mov, seno * 0.08)
					cabeza_rot = Vector3(coseno * 0.08, seno * 0.12, seno * 0.12)
					pierna_izq_rot = Vector3(seno * amp_gnomo, 0.0, 0.0)
					pierna_der_rot = Vector3(-seno * amp_gnomo, 0.0, 0.0)
					brazo_izq_rot = Vector3(-seno * amp_gnomo * 1.15, 0.0, 0.14)
					brazo_der_rot = Vector3(seno * amp_gnomo * 1.15 + 0.25, 0.0, -0.14)
			"goblins":
				var amp_gob: float = 0.60 * peso_mov + 0.08
				cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.045 * peso_mov + 0.012)
				cuerpo_rot = Vector3(-0.18 - 0.08 * peso_mov, seno * 0.10 * peso_mov, 0.0)
				cabeza_rot = Vector3(0.14 + coseno * 0.08, seno * 0.10, 0.0)
				pierna_izq_rot = Vector3(seno * amp_gob, 0.0, 0.0)
				pierna_der_rot = Vector3(-seno * amp_gob, 0.0, 0.0)
				brazo_izq_rot = Vector3(-seno * amp_gob + 0.22, 0.0, 0.12)
				if rol_goblin == "tirador" and estado_ia == EstadoIA.PERSECUCION and _cooldown_tiro_goblin < 0.45:
					var t_prep: float = clampf((0.45 - _cooldown_tiro_goblin) / 0.45, 0.0, 1.0)
					brazo_der_rot = Vector3(lerpf(0.45, 2.25, t_prep), -0.32 * t_prep, -0.24)
					cuerpo_rot.y = -0.38 * t_prep
				else:
					brazo_der_rot = Vector3(seno * amp_gob + 0.30, 0.0, -0.12)
			"arboles_vivientes":
				var amp_arb: float = 0.40 * peso_mov + 0.07
				cuerpo_pos_y = _altura_base_cuerpo_rig + absf(coseno) * (0.04 * peso_mov + 0.01)
				cuerpo_rot = Vector3(-0.06 * peso_mov, 0.0, seno * (0.07 + 0.08 * peso_mov))
				cabeza_rot = Vector3(coseno * 0.04, 0.0, -seno * 0.05)
				pierna_izq_rot = Vector3(seno * amp_arb, 0.0, 0.0)
				pierna_der_rot = Vector3(-seno * amp_arb, 0.0, 0.0)
				brazo_izq_rot = Vector3(-seno * amp_arb * 0.90, 0.0, 0.10)
				brazo_der_rot = Vector3(seno * amp_arb * 0.90, 0.0, -0.10)
			"brujo":
				cuerpo_pos_y = _altura_base_cuerpo_rig + 0.08 + seno * 0.07
				cuerpo_rot = Vector3(-0.08 * peso_mov, coseno * 0.06, seno * 0.05)
				cabeza_rot = Vector3(coseno * 0.05, seno * 0.08, 0.0)
				pierna_izq_rot = Vector3(-0.18 + seno * 0.08, 0.0, 0.0)
				pierna_der_rot = Vector3(-0.18 - seno * 0.08, 0.0, 0.0)
				brazo_izq_rot = Vector3(0.45 + seno * 0.14, 0.15, 0.16)
				brazo_der_rot = Vector3(0.35 + coseno * 0.14, 0.0, -0.14)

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

	if _rig_orbe_brujo != null and is_instance_valid(_rig_orbe_brujo):
		var vel_giro_orbe: float = 6.0 if _tiempo_anim_ataque_bosque > 0.0 else 2.8
		_rig_orbe_brujo.rotation.y = fmod(_rig_orbe_brujo.rotation.y + dt * vel_giro_orbe, TAU)
		_rig_orbe_brujo.rotation.x = fmod(_rig_orbe_brujo.rotation.x + dt * (vel_giro_orbe * 0.5), TAU)
		_rig_orbe_brujo.position.y = 0.94 + sin(_fase_anim_bosque * 1.5) * 0.045
