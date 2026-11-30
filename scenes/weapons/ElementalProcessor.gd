class_name ElementalProcessor
extends Node
## Procesador modular de estados y cargas elementales acumulables (Veneno, Electricidad, Fuego, Sangrado).

const NOMBRE_RASTREADOR: String = "_ElementalStatusTracker"
const INTERVALO_TICK_DOT: float = 0.50

const VENENO_DPS_POR_CARGA: float = 4.0
const VENENO_DURACION: float = 5.0

const ELECTRICIDAD_RADIO_CADENA: float = 4.0
const ELECTRICIDAD_DANO_BASE_PCT: float = 0.30
const ELECTRICIDAD_DANO_EXTRA_POR_PAR: float = 0.10

const FUEGO_DPS_BASE: float = 8.0
const FUEGO_DURACION: float = 3.0
const FUEGO_REDUCCION_DEFENSA_POR_CARGA: float = 0.10

const SANGRADO_IMPACTOS_REQUERIDOS: int = 3
const SANGRADO_PCT_VIDA_MAX_BASE: float = 0.12
const SANGRADO_PCT_EXTRA_POR_CARGA: float = 0.04


class RastreadorElemental extends Node:
	var tiempo_veneno: float = 0.0
	var cargas_veneno: int = 0
	var acumulador_tick_veneno: float = 0.0

	var tiempo_fuego: float = 0.0
	var cargas_fuego: int = 0
	var acumulador_tick_fuego: float = 0.0

	var impactos_sangrado: int = 0
	var ultimo_atacante: Node = null

	var _raiz_vfx_estado: Node3D = null
	var _particulas_fuego: CPUParticles3D = null
	var _particulas_veneno: CPUParticles3D = null
	var _orbe_sangrado_1: MeshInstance3D = null
	var _orbe_sangrado_2: MeshInstance3D = null

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			if _raiz_vfx_estado != null and is_instance_valid(_raiz_vfx_estado):
				_raiz_vfx_estado.queue_free()

	func _inicializar_vfx_si_es_necesario(portador: Node) -> void:
		if _raiz_vfx_estado != null and is_instance_valid(_raiz_vfx_estado):
			return
		if not (portador is Node3D):
			return

		var portador_3d: Node3D = portador
		_raiz_vfx_estado = Node3D.new()
		_raiz_vfx_estado.name = "ElementalStatusVFXRoot"
		_raiz_vfx_estado.position = Vector3(0.0, 0.9, 0.0)
		portador_3d.add_child(_raiz_vfx_estado)

		# 1. Partículas de fuego
		_particulas_fuego = CPUParticles3D.new()
		_particulas_fuego.name = "FireStatusParticles"
		_particulas_fuego.amount = 12
		_particulas_fuego.lifetime = 0.45
		_particulas_fuego.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		_particulas_fuego.emission_sphere_radius = 0.32
		_particulas_fuego.gravity = Vector3(0.0, 4.5, 0.0)
		_particulas_fuego.emitting = false

		var malla_fuego: BoxMesh = BoxMesh.new()
		malla_fuego.size = Vector3(0.12, 0.12, 0.12)
		var mat_fuego: StandardMaterial3D = StandardMaterial3D.new()
		mat_fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_fuego.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_fuego.albedo_color = Color(1.0, 0.45, 0.08, 0.9)
		malla_fuego.material = mat_fuego
		_particulas_fuego.mesh = malla_fuego
		_raiz_vfx_estado.add_child(_particulas_fuego)

		# 2. Partículas de veneno
		_particulas_veneno = CPUParticles3D.new()
		_particulas_veneno.name = "PoisonStatusParticles"
		_particulas_veneno.amount = 10
		_particulas_veneno.lifetime = 0.60
		_particulas_veneno.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		_particulas_veneno.emission_sphere_radius = 0.30
		_particulas_veneno.gravity = Vector3(0.0, 2.2, 0.0)
		_particulas_veneno.emitting = false

		var malla_veneno: SphereMesh = SphereMesh.new()
		malla_veneno.radius = 0.06
		malla_veneno.height = 0.12
		var mat_veneno: StandardMaterial3D = StandardMaterial3D.new()
		mat_veneno.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_veneno.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_veneno.albedo_color = Color(0.25, 0.95, 0.30, 0.85)
		malla_veneno.material = mat_veneno
		_particulas_veneno.mesh = malla_veneno
		_raiz_vfx_estado.add_child(_particulas_veneno)

		# 3. Orbes de acumulación de sangrado
		var mat_sangre: StandardMaterial3D = StandardMaterial3D.new()
		mat_sangre.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_sangre.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_sangre.albedo_color = Color(0.88, 0.06, 0.12, 1.0)

		var malla_orbe: SphereMesh = SphereMesh.new()
		malla_orbe.radius = 0.06
		malla_orbe.height = 0.12
		malla_orbe.material = mat_sangre

		_orbe_sangrado_1 = MeshInstance3D.new()
		_orbe_sangrado_1.name = "BleedStackOrb_1"
		_orbe_sangrado_1.mesh = malla_orbe
		_orbe_sangrado_1.position = Vector3(0.48, 0.0, 0.0)
		_orbe_sangrado_1.visible = false
		_raiz_vfx_estado.add_child(_orbe_sangrado_1)

		_orbe_sangrado_2 = MeshInstance3D.new()
		_orbe_sangrado_2.name = "BleedStackOrb_2"
		_orbe_sangrado_2.mesh = malla_orbe
		_orbe_sangrado_2.position = Vector3(-0.48, 0.0, 0.0)
		_orbe_sangrado_2.visible = false
		_raiz_vfx_estado.add_child(_orbe_sangrado_2)

	func _process(delta: float) -> void:
		var portador: Node = get_parent()
		if portador == null or not is_instance_valid(portador):
			queue_free()
			return

		if ElementalProcessor._objetivo_esta_muerto(portador):
			queue_free()
			return

		_inicializar_vfx_si_es_necesario(portador)
		if _raiz_vfx_estado != null and is_instance_valid(_raiz_vfx_estado):
			if _particulas_fuego != null:
				_particulas_fuego.emitting = (tiempo_fuego > 0.0)
			if _particulas_veneno != null:
				_particulas_veneno.emitting = (tiempo_veneno > 0.0)
			if _orbe_sangrado_1 != null:
				_orbe_sangrado_1.visible = (impactos_sangrado >= 1)
			if _orbe_sangrado_2 != null:
				_orbe_sangrado_2.visible = (impactos_sangrado >= 2)
			_raiz_vfx_estado.rotate_y(3.5 * delta)

		if tiempo_veneno > 0.0:
			var paso_veneno: float = minf(delta, tiempo_veneno)
			tiempo_veneno -= paso_veneno
			acumulador_tick_veneno += paso_veneno
			if acumulador_tick_veneno >= INTERVALO_TICK_DOT or tiempo_veneno <= 0.0:
				var dano_veneno: float = (VENENO_DPS_POR_CARGA * float(maxi(1, cargas_veneno))) * acumulador_tick_veneno
				acumulador_tick_veneno = 0.0
				if dano_veneno > 0.0:
					ElementalProcessor.infligir_dano_contrato(portador, dano_veneno, "veneno", ultimo_atacante)
			if tiempo_veneno <= 0.0:
				cargas_veneno = 0
				acumulador_tick_veneno = 0.0

		if tiempo_fuego > 0.0:
			var paso_fuego: float = minf(delta, tiempo_fuego)
			tiempo_fuego -= paso_fuego
			acumulador_tick_fuego += paso_fuego
			if acumulador_tick_fuego >= INTERVALO_TICK_DOT or tiempo_fuego <= 0.0:
				var dano_fuego: float = FUEGO_DPS_BASE * acumulador_tick_fuego
				acumulador_tick_fuego = 0.0
				if dano_fuego > 0.0:
					ElementalProcessor.infligir_dano_contrato(portador, dano_fuego, "fuego", ultimo_atacante)
			if tiempo_fuego <= 0.0:
				cargas_fuego = 0
				acumulador_tick_fuego = 0.0


static func aplicar_efectos_arma(objetivo: Node, arma: WeaponData, dano_base_impacto: float, arbol: SceneTree, atacante: Node = null) -> void:
	if objetivo == null or arma == null or arbol == null:
		return
	aplicar_diccionario_elemental(objetivo, arma.efectos_elementales, dano_base_impacto, arbol, atacante)


static func aplicar_diccionario_elemental(objetivo: Node, efectos: Dictionary, dano_base_impacto: float, arbol: SceneTree, atacante: Node = null) -> void:
	if objetivo == null or not is_instance_valid(objetivo) or efectos.is_empty() or arbol == null:
		return
	if _objetivo_esta_muerto(objetivo):
		return

	var stacks_veneno: int = int(efectos.get("veneno", 0))
	var stacks_electricidad: int = int(efectos.get("electricidad", 0))
	var stacks_fuego: int = int(efectos.get("fuego", 0))
	var stacks_sangrado: int = int(efectos.get("sangrado", 0))

	if stacks_veneno <= 0 and stacks_electricidad <= 0 and stacks_fuego <= 0 and stacks_sangrado <= 0:
		return

	var rastreador: RastreadorElemental = _obtener_o_crear_rastreador(objetivo)
	if atacante != null:
		rastreador.ultimo_atacante = atacante

	# 1. Veneno: 4.0 DPS * stacks durante 5.0 s
	if stacks_veneno > 0:
		rastreador.cargas_veneno = maxi(rastreador.cargas_veneno, stacks_veneno)
		rastreador.tiempo_veneno = VENENO_DURACION

	# 2. Fuego: 8.0 DPS durante 3.0 s y -10% defensa por carga mientras dure la quemadura
	if stacks_fuego > 0:
		rastreador.cargas_fuego = maxi(rastreador.cargas_fuego, stacks_fuego)
		rastreador.tiempo_fuego = FUEGO_DURACION
		var reduccion_defensa: float = clampf(FUEGO_REDUCCION_DEFENSA_POR_CARGA * float(stacks_fuego), 0.0, 0.90)
		if objetivo.has_method("aplicar_debuff_defensa"):
			objetivo.call("aplicar_debuff_defensa", reduccion_defensa, FUEGO_DURACION)

	# 3. Electricidad: cadena instantánea en 4.0 m (30% daño; cada 2 cargas +10% daño y +1 objetivo)
	if stacks_electricidad > 0 and dano_base_impacto > 0.0:
		_ejecutar_cadena_electrica(objetivo, stacks_electricidad, dano_base_impacto, arbol, atacante)

	# 4. Sangrado: cada 3 impactos inflige 12% vida máx (+4% por carga extra) y reinicia contador
	if stacks_sangrado > 0:
		rastreador.impactos_sangrado += 1
		if rastreador.impactos_sangrado >= SANGRADO_IMPACTOS_REQUERIDOS:
			rastreador.impactos_sangrado = 0
			_instanciar_estallido_sangrado_vfx(arbol, objetivo)
			var vida_max_enemigo: float = obtener_vida_maxima_enemigo(objetivo)
			var porcentaje_hemorragia: float = SANGRADO_PCT_VIDA_MAX_BASE + SANGRADO_PCT_EXTRA_POR_CARGA * float(maxi(0, stacks_sangrado - 1))
			var dano_hemorragia: float = vida_max_enemigo * porcentaje_hemorragia
			if dano_hemorragia > 0.0:
				infligir_dano_contrato(objetivo, dano_hemorragia, "sangrado", atacante)

	if objetivo.has_method("aplicar_efectos_elementales"):
		objetivo.call("aplicar_efectos_elementales", efectos)


static func propagar_explosion_elemental(posicion: Vector3, radio: float, arma: WeaponData, arbol: SceneTree, atacante: Node = null) -> void:
	if arma == null or arbol == null or radio <= 0.0:
		return

	instanciar_efecto_explosion_3d(arbol, posicion, radio, "explosion")

	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	var radio_cuadrado: float = radio * radio
	var dano_referencia: float = arma.obtener_dano_actual()

	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or _objetivo_esta_muerto(nodo):
			continue
		var enemigo_3d: Node3D = nodo
		if enemigo_3d.global_position.distance_squared_to(posicion) <= radio_cuadrado:
			aplicar_diccionario_elemental(enemigo_3d, arma.efectos_elementales, dano_referencia, arbol, atacante)
			# Si tiene sangrado, la explosión propaga hemorragia inmediata garantizando los 3 impactos
			var stacks_sangrado: int = int(arma.efectos_elementales.get("sangrado", 0))
			if stacks_sangrado > 0 and is_instance_valid(enemigo_3d) and not _objetivo_esta_muerto(enemigo_3d):
				aplicar_diccionario_elemental(enemigo_3d, {"sangrado": stacks_sangrado}, 0.0, arbol, atacante)
				aplicar_diccionario_elemental(enemigo_3d, {"sangrado": stacks_sangrado}, 0.0, arbol, atacante)


static func infligir_dano_contrato(objetivo: Node, cantidad: float, tipo_ataque: String, atacante: Node = null) -> void:
	if objetivo == null or not is_instance_valid(objetivo) or cantidad <= 0.0:
		return

	if objetivo.has_method("recibir_dano"):
		objetivo.call("recibir_dano", cantidad, tipo_ataque, atacante)
		return

	if objetivo.has_method("aplicar_dano"):
		objetivo.call("aplicar_dano", cantidad)

	var pos_objetivo: Vector3 = Vector3.ZERO
	if objetivo is Node3D:
		var nodo_3d: Node3D = objetivo
		pos_objetivo = nodo_3d.global_position

	var es_critico_parry: bool = (tipo_ataque == "parry_critico" or tipo_ataque == "parry")
	GameManager.registrar_dano_infligido()
	SignalBus.dano_infligido.emit(cantidad, es_critico_parry, pos_objetivo)


static func obtener_vida_maxima_enemigo(objetivo: Node) -> float:
	if objetivo == null or not is_instance_valid(objetivo):
		return 100.0
	if objetivo.has_method("obtener_salud_maxima"):
		return maxf(1.0, float(objetivo.call("obtener_salud_maxima")))
	var prop_vida_max: Variant = objetivo.get("vida_max")
	if prop_vida_max != null:
		return maxf(1.0, float(prop_vida_max))
	var prop_salud_max: Variant = objetivo.get("salud_max")
	if prop_salud_max != null:
		return maxf(1.0, float(prop_salud_max))
	if objetivo.has_method("obtener_enemy_stats"):
		var stats_obj: Variant = objetivo.call("obtener_enemy_stats")
		if stats_obj is EnemyStats:
			var stats_tipado: EnemyStats = stats_obj
			var escalado: float = CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual)
			return maxf(1.0, stats_tipado.vida_base * escalado)
	var prop_stats: Variant = objetivo.get("stats")
	if prop_stats is EnemyStats:
		var enemy_stats: EnemyStats = prop_stats
		var escalado_dif: float = CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual)
		return maxf(1.0, enemy_stats.vida_base * escalado_dif)
	return 100.0


static func obtener_vida_actual_enemigo(objetivo: Node) -> float:
	if objetivo == null or not is_instance_valid(objetivo):
		return 0.0
	if objetivo.has_method("obtener_salud_actual"):
		return maxf(0.0, float(objetivo.call("obtener_salud_actual")))
	var prop_vida: Variant = objetivo.get("vida_actual")
	if prop_vida != null:
		return maxf(0.0, float(prop_vida))
	var prop_salud: Variant = objetivo.get("salud_actual")
	if prop_salud != null:
		return maxf(0.0, float(prop_salud))
	return obtener_vida_maxima_enemigo(objetivo)


static func _ejecutar_cadena_electrica(origen: Node, stacks: int, dano_impacto: float, arbol: SceneTree, atacante: Node) -> void:
	if not (origen is Node3D):
		return
	var origen_3d: Node3D = origen
	var pos_origen: Vector3 = origen_3d.global_position

	var pares_cargas: int = int(float(stacks) / 2.0)
	var max_objetivos: int = 1 + pares_cargas
	var pct_dano: float = ELECTRICIDAD_DANO_BASE_PCT + ELECTRICIDAD_DANO_EXTRA_POR_PAR * float(pares_cargas)
	var dano_cadena: float = dano_impacto * pct_dano
	if dano_cadena <= 0.0:
		return

	var candidatos: Array[Dictionary] = []
	var radio_sq: float = ELECTRICIDAD_RADIO_CADENA * ELECTRICIDAD_RADIO_CADENA
	var todos_enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)

	for nodo: Node in todos_enemigos:
		if nodo == origen or not (nodo is Node3D) or not is_instance_valid(nodo) or _objetivo_esta_muerto(nodo):
			continue
		var candidato_3d: Node3D = nodo
		var dist_sq: float = pos_origen.distance_squared_to(candidato_3d.global_position)
		if dist_sq <= radio_sq:
			candidatos.append({
				"nodo": candidato_3d,
				"dist_sq": dist_sq,
			})

	candidatos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("dist_sq", 0.0)) < float(b.get("dist_sq", 0.0))
	)

	var alcanzados: int = mini(max_objetivos, candidatos.size())
	for i: int in range(alcanzados):
		var entrada: Dictionary = candidatos[i]
		var objetivo_cadena_raw: Variant = entrada.get("nodo", null)
		if objetivo_cadena_raw is Node:
			var objetivo_cadena: Node = objetivo_cadena_raw
			if objetivo_cadena is Node3D:
				var pos_dest: Vector3 = (objetivo_cadena as Node3D).global_position
				_instanciar_arco_electrico_vfx(arbol, pos_origen, pos_dest)
			infligir_dano_contrato(objetivo_cadena, dano_cadena, "electricidad", atacante)


static func _instanciar_arco_electrico_vfx(arbol: SceneTree, inicio: Vector3, fin: Vector3) -> void:
	if arbol == null:
		return
	var escena_padre: Node = arbol.current_scene
	if escena_padre == null:
		return

	var raiz_arco: Node3D = Node3D.new()
	raiz_arco.name = "ChainLightningArcVFX"
	escena_padre.add_child(raiz_arco)

	var p0: Vector3 = inicio + Vector3(0.0, 1.0, 0.0)
	var p3: Vector3 = fin + Vector3(0.0, 1.0, 0.0)
	var vector_total: Vector3 = p3 - p0
	var longitud: float = vector_total.length()
	if longitud <= 0.01:
		raiz_arco.queue_free()
		return

	var dir: Vector3 = vector_total.normalized()
	var perpendicular: Vector3 = dir.cross(Vector3.UP).normalized()
	if perpendicular.length_squared() < 0.01:
		perpendicular = dir.cross(Vector3.RIGHT).normalized()

	var p1: Vector3 = p0 + dir * (longitud * 0.33) + perpendicular * randf_range(-0.35, 0.35) + Vector3(0.0, randf_range(-0.25, 0.25), 0.0)
	var p2: Vector3 = p0 + dir * (longitud * 0.66) - perpendicular * randf_range(-0.35, 0.35) + Vector3(0.0, randf_range(-0.25, 0.25), 0.0)

	var puntos: Array[Vector3] = [p0, p1, p2, p3]

	var mat_rayo: StandardMaterial3D = StandardMaterial3D.new()
	mat_rayo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_rayo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_rayo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_rayo.albedo_color = Color(0.35, 0.92, 1.0, 0.95)

	for i: int in range(puntos.size() - 1):
		var seg_ini: Vector3 = puntos[i]
		var seg_fin: Vector3 = puntos[i + 1]
		var seg_vec: Vector3 = seg_fin - seg_ini
		var seg_len: float = seg_vec.length()
		if seg_len <= 0.001:
			continue

		var mesh_seg: MeshInstance3D = MeshInstance3D.new()
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(0.06, 0.06, seg_len)
		box.material = mat_rayo
		mesh_seg.mesh = box
		mesh_seg.position = (seg_ini + seg_fin) * 0.5
		raiz_arco.add_child(mesh_seg)
		var dir_up: Vector3 = Vector3.UP if absf(seg_vec.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
		mesh_seg.look_at(seg_fin, dir_up)

	var tween: Tween = raiz_arco.create_tween()
	tween.tween_interval(0.12)
	tween.tween_property(mat_rayo, "albedo_color:a", 0.0, 0.06)
	tween.tween_callback(func() -> void:
		if is_instance_valid(raiz_arco):
			raiz_arco.queue_free()
	)


static func _instanciar_estallido_sangrado_vfx(arbol: SceneTree, objetivo: Node) -> void:
	if arbol == null or objetivo == null or not (objetivo is Node3D) or not (objetivo as Node3D).is_inside_tree():
		return
	var escena_padre: Node = arbol.current_scene
	if escena_padre == null:
		return

	var objetivo_3d: Node3D = objetivo
	if not objetivo_3d.is_inside_tree():
		return
	var pos_centro: Vector3 = objetivo_3d.global_position + Vector3(0.0, 1.1, 0.0)

	var raiz_burst: Node3D = Node3D.new()
	raiz_burst.name = "BleedBurstVFX"
	escena_padre.add_child(raiz_burst)
	raiz_burst.global_position = pos_centro

	var particulas: CPUParticles3D = CPUParticles3D.new()
	particulas.emitting = true
	particulas.one_shot = true
	particulas.explosiveness = 0.95
	particulas.amount = 14
	particulas.lifetime = 0.35
	particulas.direction = Vector3.UP
	particulas.spread = 180.0
	particulas.initial_velocity_min = 2.5
	particulas.initial_velocity_max = 5.0
	particulas.gravity = Vector3(0.0, -8.0, 0.0)

	var malla_p: SphereMesh = SphereMesh.new()
	malla_p.radius = 0.05
	malla_p.height = 0.10
	var mat_sangre: StandardMaterial3D = StandardMaterial3D.new()
	mat_sangre.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_sangre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_sangre.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_sangre.albedo_color = Color(0.88, 0.06, 0.12, 1.0)
	malla_p.material = mat_sangre
	particulas.mesh = malla_p
	raiz_burst.add_child(particulas)

	var anillo_mesh: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.25
	cyl.bottom_radius = 0.25
	cyl.height = 0.03
	cyl.material = mat_sangre
	anillo_mesh.mesh = cyl
	raiz_burst.add_child(anillo_mesh)

	var tween: Tween = raiz_burst.create_tween()
	tween.set_parallel(true)
	tween.tween_property(anillo_mesh, "scale", Vector3(3.2, 1.0, 3.2), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(mat_sangre, "albedo_color:a", 0.0, 0.22)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void:
		if is_instance_valid(raiz_burst):
			raiz_burst.queue_free()
	)


static func _obtener_o_crear_rastreador(objetivo: Node) -> RastreadorElemental:
	var existente: Node = objetivo.get_node_or_null(NOMBRE_RASTREADOR)
	if existente is RastreadorElemental:
		var rastreador_actual: RastreadorElemental = existente
		return rastreador_actual

	var nuevo: RastreadorElemental = RastreadorElemental.new()
	nuevo.name = NOMBRE_RASTREADOR
	objetivo.add_child(nuevo)
	return nuevo


static func _objetivo_esta_muerto(objetivo: Node) -> bool:
	if objetivo == null or not is_instance_valid(objetivo) or objetivo.is_queued_for_deletion():
		return true
	if objetivo.has_method("esta_muerto_enemigo"):
		return bool(objetivo.call("esta_muerto_enemigo"))
	var prop_muerto: Variant = objetivo.get("esta_muerto")
	if prop_muerto is bool:
		return bool(prop_muerto)
	return false


static func instanciar_efecto_explosion_3d(
	arbol: SceneTree,
	posicion: Vector3,
	radio: float = 3.5,
	tipo: String = "fuego"
) -> Node3D:
	if arbol == null:
		return null
	var escena_padre: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if escena_padre == null:
		return null

	var radio_seguro: float = maxf(0.8, radio)
	var tipo_norm: String = tipo.to_lower()
	var color_nucleo: Color = Color(1.0, 0.56, 0.14, 0.88)
	var color_anillo: Color = Color(1.0, 0.34, 0.08, 0.82)

	if tipo_norm.contains("magia") or tipo_norm.contains("arcano") or tipo_norm.contains("electric"):
		color_nucleo = Color(0.56, 0.38, 1.0, 0.88)
		color_anillo = Color(0.32, 0.86, 1.0, 0.82)
	elif tipo_norm.contains("sangr") or tipo_norm.contains("agarre") or tipo_norm.contains("calavera") or tipo_norm.contains("hueso"):
		color_nucleo = Color(0.92, 0.16, 0.22, 0.88)
		color_anillo = Color(0.75, 0.08, 0.14, 0.82)
	elif tipo_norm.contains("veneno"):
		color_nucleo = Color(0.36, 0.92, 0.24, 0.86)
		color_anillo = Color(0.22, 0.76, 0.18, 0.80)

	var raiz_vfx: Node3D = Node3D.new()
	raiz_vfx.name = "ExplosionVFX3D"
	escena_padre.add_child(raiz_vfx)
	raiz_vfx.global_position = posicion

	# 1. Bola de fuego / núcleo expansivo
	var esfera_nucleo: MeshInstance3D = MeshInstance3D.new()
	esfera_nucleo.name = "ExplosionCoreSphere"
	var malla_esfera: SphereMesh = SphereMesh.new()
	malla_esfera.radius = 0.55
	malla_esfera.height = 1.10
	malla_esfera.radial_segments = 10
	malla_esfera.rings = 6
	var mat_nucleo: StandardMaterial3D = StandardMaterial3D.new()
	mat_nucleo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_nucleo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_nucleo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_nucleo.albedo_color = color_nucleo
	malla_esfera.material = mat_nucleo
	esfera_nucleo.mesh = malla_esfera
	esfera_nucleo.position = Vector3(0.0, 0.45, 0.0)
	raiz_vfx.add_child(esfera_nucleo)

	# 2. Onda de choque anular
	var anillo_onda: MeshInstance3D = MeshInstance3D.new()
	anillo_onda.name = "ExplosionShockwaveRing"
	var malla_anillo: CylinderMesh = CylinderMesh.new()
	malla_anillo.top_radius = 1.0
	malla_anillo.bottom_radius = 1.0
	malla_anillo.height = 0.08
	malla_anillo.radial_segments = 14
	var mat_anillo: StandardMaterial3D = StandardMaterial3D.new()
	mat_anillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_anillo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_anillo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_anillo.albedo_color = color_anillo
	malla_anillo.material = mat_anillo
	anillo_onda.mesh = malla_anillo
	anillo_onda.position = Vector3(0.0, 0.12, 0.0)
	anillo_onda.scale = Vector3(0.25, 1.0, 0.25)
	raiz_vfx.add_child(anillo_onda)

	# 3. Fragmentos y chispas 3D
	var chispas: CPUParticles3D = CPUParticles3D.new()
	chispas.name = "ExplosionSparksParticles"
	chispas.one_shot = true
	chispas.explosiveness = 0.95
	chispas.amount = 18
	chispas.lifetime = 0.42
	chispas.direction = Vector3.UP
	chispas.spread = 180.0
	chispas.initial_velocity_min = 5.0
	chispas.initial_velocity_max = 12.0
	chispas.gravity = Vector3(0.0, -14.0, 0.0)
	var malla_chispa: BoxMesh = BoxMesh.new()
	malla_chispa.size = Vector3(0.14, 0.14, 0.14)
	var mat_chispa: StandardMaterial3D = StandardMaterial3D.new()
	mat_chispa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_chispa.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_chispa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_chispa.albedo_color = color_nucleo.lightened(0.20)
	malla_chispa.material = mat_chispa
	chispas.mesh = malla_chispa
	chispas.position = Vector3(0.0, 0.45, 0.0)
	chispas.emitting = true
	raiz_vfx.add_child(chispas)

	var tween: Tween = raiz_vfx.create_tween()
	if tween != null:
		tween.set_parallel(true)
		tween.tween_property(esfera_nucleo, "scale", Vector3.ONE * (radio_seguro * 0.85), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(anillo_onda, "scale", Vector3(radio_seguro, 1.0, radio_seguro), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(mat_nucleo, "albedo_color:a", 0.0, 0.38)
		tween.tween_property(mat_anillo, "albedo_color:a", 0.0, 0.38)
		tween.set_parallel(false)
		tween.tween_callback(func() -> void:
			if is_instance_valid(raiz_vfx):
				raiz_vfx.queue_free()
		)

	return raiz_vfx
