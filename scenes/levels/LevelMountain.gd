class_name LevelMountain
extends Node3D
## Escenario Nivel 2: Montañas y nieve low-poly (gl_compatibility) con laderas nevadas, ríos helados de baja fricción, rocas cristalinas, bayas heladas y mineral aleatorio por ronda.

const POSICION_ALTAR_MONTANA: Vector3 = Vector3(0.0, 0.0, 0.0)
const GRUPO_ARBUSTOS_NEVADOS: StringName = &"snow_bushes"
const RUTA_NODO_MEJORA_ARMA: String = "res://scenes/levels/WeaponUpgradeNode.tscn"
const FACTOR_CONSERVACION_HIELO_RIO: float = 0.88

const POSICIONES_MINERAL_ESPECIAL: Array[Vector3] = [
	Vector3(-12.5, 0.0, 6.5),
	Vector3(12.5, 0.0, 6.0),
	Vector3(-22.0, 0.0, -4.5),
	Vector3(22.0, 0.0, -5.0),
	Vector3(-9.5, 0.0, -18.5),
	Vector3(10.5, 0.0, -19.0),
	Vector3(-25.5, 0.0, 16.0),
	Vector3(25.0, 0.0, 15.5),
	Vector3(0.0, 0.0, -26.5),
	Vector3(0.0, 0.0, 24.5),
]

@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true
@export var iniciar_oleadas_en_ready: bool = true

@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_colinas_nieve: Node3D = $SnowHillsContainer
@onready var contenedor_rios_helados: Node3D = $FrozenRiversContainer
@onready var contenedor_rocas_hielo: Node3D = $IceRocksContainer
@onready var contenedor_interactuables: Node3D = $InteractiveNodesContainer
@onready var contenedor_spawns_enemigos: Node3D = $MountainSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager

var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null
var emisor_ventisca_nieve: CPUParticles3D = null
var ambiente_montana_activo: String = "Cumbre Cristalina"
var _escena_nodo_mejora: PackedScene = null
var _velocidad_previa_rio_xz: Vector3 = Vector3.ZERO


func obtener_ambiente_montana_activo() -> String:
	return ambiente_montana_activo


func _ready() -> void:
	if not GameManager.partida_en_curso:
		var clase_elegida: String = GameManager.clase_actual if not GameManager.clase_actual.is_empty() else "Caballero"
		GameManager.iniciar_nueva_incursion(clase_elegida, "Montanas", "Medio")

	if not GameManager.tiene_snapshot_instante_pendiente() and GameManager.semilla_mapa_actual == 0:
		randomize()
		GameManager.semilla_mapa_actual = abs(int(Time.get_ticks_usec()) ^ randi()) + 1

	_limpiar_geometria_estatica_heredada()
	_inicializar_mapa_procedural_montanas()
	_inicializar_atmosfera_ventisca_montana()
	if _map_builder != null:
		_aplicar_atmosfera_montana_segun_variante(_map_builder.obtener_ambiente_montana())
	if ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
		var rec_mejora: Resource = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)
		if rec_mejora is PackedScene:
			_escena_nodo_mejora = rec_mejora

	_asegurar_grupos_arbustos_nevados()
	_on_ronda_iniciada_montanas(GameManager.ronda_actual, 0)

	if not SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_montanas):
		SignalBus.ronda_iniciada.connect(_on_ronda_iniciada_montanas)

	if instanciar_interfaz_automaticamente:
		_instanciar_interfaz_fase7()

	if instanciar_jugador_automaticamente:
		_asegurar_jugador_en_escena()

	if GameManager.tiene_snapshot_instante_pendiente():
		var snap_jug_raw: Variant = GameManager.snapshot_instante_guardado.get("jugador", {})
		if snap_jug_raw is Dictionary and not (snap_jug_raw as Dictionary).is_empty() and jugador_instanciado != null:
			jugador_instanciado.restaurar_estado_exacto_jugador(snap_jug_raw as Dictionary)
		_restaurar_nodos_mapa_desde_snapshot()
		GameManager.snapshot_instante_guardado.erase("jugador")
		GameManager.snapshot_instante_guardado.erase("nodos_mapa")

	_configurar_y_arrancar_oleadas()
	AudioManager.reproducir_musica("bgm_mountain")


func _instanciar_interfaz_fase7() -> void:
	# Instancia HUD.tscn, TabStatusPanel.tscn, PauseMenu.tscn y DeathVictoryScreen.tscn (antes del jugador para recibir su estado inicial).
	UIKit.instanciar_interfaz_combate(self)


func _exit_tree() -> void:
	if SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_montanas):
		SignalBus.ronda_iniciada.disconnect(_on_ronda_iniciada_montanas)


func _physics_process(delta: float) -> void:
	_procesar_baja_friccion_rios_helados(delta)
	_actualizar_seguimiento_ventisca()


func _inicializar_atmosfera_ventisca_montana() -> void:
	if emisor_ventisca_nieve != null and is_instance_valid(emisor_ventisca_nieve):
		return

	emisor_ventisca_nieve = CPUParticles3D.new()
	emisor_ventisca_nieve.name = "HighMountainSnowfallVFX"
	emisor_ventisca_nieve.amount = 140
	emisor_ventisca_nieve.lifetime = 3.5
	emisor_ventisca_nieve.preprocess = 1.5
	emisor_ventisca_nieve.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emisor_ventisca_nieve.emission_box_extents = Vector3(28.0, 12.0, 28.0)
	emisor_ventisca_nieve.direction = Vector3(-0.35, -1.0, 0.25).normalized()
	emisor_ventisca_nieve.spread = 22.0
	emisor_ventisca_nieve.gravity = Vector3(-1.4, -3.2, 0.8)
	emisor_ventisca_nieve.initial_velocity_min = 2.2
	emisor_ventisca_nieve.initial_velocity_max = 4.6

	var mat_copo: StandardMaterial3D = StandardMaterial3D.new()
	mat_copo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_copo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_copo.albedo_color = Color(0.95, 0.98, 1.0, 1.0)

	var malla_copo: BoxMesh = BoxMesh.new()
	malla_copo.size = Vector3(0.09, 0.09, 0.09)
	malla_copo.material = mat_copo
	emisor_ventisca_nieve.mesh = malla_copo
	emisor_ventisca_nieve.position = Vector3(0.0, 11.0, 0.0)
	emisor_ventisca_nieve.emitting = true
	add_child(emisor_ventisca_nieve)


func _aplicar_atmosfera_montana_segun_variante(nombre_ambiente: String) -> void:
	var perfil: Dictionary = ProceduralMapBuilder.obtener_perfil_ambiente_montana(nombre_ambiente)
	ambiente_montana_activo = str(perfil.get("nombre", "Cumbre Cristalina"))

	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null:
		var env_res: Environment = world_env.environment.duplicate() as Environment if world_env.environment != null else Environment.new()
		var cielo_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
		cielo_mat.sky_top_color = perfil.get("sky_top_color", Color(0.36, 0.64, 0.94, 1.0)) as Color
		cielo_mat.sky_horizon_color = perfil.get("sky_horizon_color", Color(0.76, 0.90, 1.0, 1.0)) as Color
		cielo_mat.ground_bottom_color = (perfil.get("roca_oscura", Color(0.21, 0.25, 0.34, 1.0)) as Color).darkened(0.25)
		cielo_mat.ground_horizon_color = perfil.get("fog_color", Color(0.74, 0.86, 0.98, 1.0)) as Color
		var cielo_res: Sky = Sky.new()
		cielo_res.sky_material = cielo_mat
		env_res.background_mode = Environment.BG_SKY
		env_res.sky = cielo_res
		env_res.background_color = perfil.get("bg_color", Color(0.56, 0.78, 0.96, 1.0)) as Color
		env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env_res.ambient_light_color = perfil.get("ambient_color", Color(0.70, 0.82, 0.96, 1.0)) as Color
		env_res.ambient_light_energy = float(perfil.get("ambient_energy", 0.76))
		env_res.fog_enabled = true
		env_res.fog_light_color = perfil.get("fog_color", Color(0.74, 0.86, 0.98, 1.0)) as Color
		env_res.fog_density = minf(0.008, float(perfil.get("fog_density", 0.0045)))
		world_env.environment = env_res

	var luz_dir: DirectionalLight3D = get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if luz_dir != null:
		luz_dir.light_color = perfil.get("light_color", Color(0.92, 0.97, 1.0, 1.0)) as Color
		luz_dir.light_energy = float(perfil.get("light_energy", 1.15))

	if emisor_ventisca_nieve != null and is_instance_valid(emisor_ventisca_nieve):
		emisor_ventisca_nieve.amount = int(perfil.get("snow_amount", 140))
		emisor_ventisca_nieve.gravity = perfil.get("snow_gravity", Vector3(-1.4, -3.2, 0.8)) as Vector3
		emisor_ventisca_nieve.initial_velocity_min = float(perfil.get("snow_vel_min", 2.2))
		emisor_ventisca_nieve.initial_velocity_max = float(perfil.get("snow_vel_max", 4.6))
		if emisor_ventisca_nieve.mesh is PrimitiveMesh:
			var pm_copo: PrimitiveMesh = emisor_ventisca_nieve.mesh as PrimitiveMesh
			if pm_copo.material is StandardMaterial3D:
				(pm_copo.material as StandardMaterial3D).albedo_color = perfil.get("snow_color", Color(0.95, 0.98, 1.0, 1.0)) as Color


func _actualizar_seguimiento_ventisca() -> void:
	if emisor_ventisca_nieve == null or not is_instance_valid(emisor_ventisca_nieve):
		return
	if jugador_instanciado != null and is_instance_valid(jugador_instanciado):
		emisor_ventisca_nieve.global_position = Vector3(
			jugador_instanciado.global_position.x,
			11.0,
			jugador_instanciado.global_position.z
		)


func _asegurar_jugador_en_escena() -> void:
	for cand: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if cand is PlayerBase and is_instance_valid(cand) and not cand.is_queued_for_deletion() and is_ancestor_of(cand):
			jugador_instanciado = cand as PlayerBase
			return

	jugador_instanciado = PlayerBase.instanciar_jugador_segun_clase(GameManager.clase_actual)
	if jugador_instanciado == null:
		return

	var restaurando_snapshot: bool = GameManager.tiene_snapshot_instante_pendiente() and GameManager.snapshot_instante_guardado.has("jugador")
	if not restaurando_snapshot:
		if punto_spawn_jugador != null:
			jugador_instanciado.transform = punto_spawn_jugador.transform
		else:
			jugador_instanciado.position = Vector3(0.0, 0.2, 8.0)

	add_child(jugador_instanciado)

	if not restaurando_snapshot:
		if punto_spawn_jugador != null:
			jugador_instanciado.global_transform = punto_spawn_jugador.global_transform
		else:
			jugador_instanciado.global_position = Vector3(0.0, 0.2, 8.0)
		jugador_instanciado.sincronizar_desde_game_manager(true)


func _restaurar_nodos_mapa_desde_snapshot() -> void:
	var nodos_raw: Variant = GameManager.snapshot_instante_guardado.get("nodos_mapa", [])
	if not (nodos_raw is Array) or contenedor_interactuables == null:
		return
	var arr_guardados: Array = nodos_raw as Array
	if arr_guardados.is_empty():
		return

	var candidatos: Array[WeaponUpgradeNode] = []
	for h: Node in contenedor_interactuables.get_children():
		if h is WeaponUpgradeNode and is_instance_valid(h) and not h.is_queued_for_deletion():
			candidatos.append(h as WeaponUpgradeNode)

	var usados: Dictionary = {}
	for item_raw: Variant in arr_guardados:
		if not (item_raw is Dictionary):
			continue
		var d_nodo: Dictionary = item_raw as Dictionary
		var tipo_buscado: String = str(d_nodo.get("tipo_nodo", ""))
		var nodo_match: WeaponUpgradeNode = null
		for idx_c: int in range(candidatos.size()):
			if usados.has(idx_c):
				continue
			if candidatos[idx_c].tipo_nodo == tipo_buscado:
				nodo_match = candidatos[idx_c]
				usados[idx_c] = true
				break
		if nodo_match == null:
			continue

		var pos_arr: Variant = d_nodo.get("pos", [])
		if pos_arr is Array and (pos_arr as Array).size() >= 3:
			var p: Array = pos_arr as Array
			nodo_match.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))

		var id_ped: String = str(d_nodo.get("id_arma_pedestal", ""))
		if not id_ped.is_empty():
			nodo_match.id_arma_pedestal = id_ped

		var estaba_recolectado: bool = bool(d_nodo.get("recolectado", false))
		var t_rest: float = maxf(0.0, float(d_nodo.get("tiempo_restante", 0.0)))
		if estaba_recolectado:
			nodo_match._recolectado = true
			nodo_match.tiempo_restante_reaparicion = t_rest
			if nodo_match.colision_nodo != null:
				nodo_match.colision_nodo.set_deferred("disabled", true)
			if nodo_match.raiz_visual != null:
				nodo_match.raiz_visual.visible = false
		else:
			nodo_match._recolectado = false
			nodo_match.tiempo_restante_reaparicion = 0.0
			if nodo_match.colision_nodo != null:
				nodo_match.colision_nodo.set_deferred("disabled", false)
			if nodo_match.raiz_visual != null:
				nodo_match.raiz_visual.visible = true


func _configurar_y_arrancar_oleadas() -> void:
	if wave_manager == null:
		return

	var puntos_montana: Array[Node3D] = []
	if contenedor_spawns_enemigos != null:
		for hijo: Node in contenedor_spawns_enemigos.get_children():
			if hijo is Node3D:
				var marcador_3d: Node3D = hijo
				puntos_montana.append(marcador_3d)

	wave_manager.bioma_nivel = "Montanas"
	wave_manager.posicion_altar = POSICION_ALTAR_MONTANA
	if not puntos_montana.is_empty():
		wave_manager.puntos_spawn = puntos_montana

	if iniciar_oleadas_en_ready:
		var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
		if GameManager.tiene_snapshot_instante_pendiente() and snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
			wave_manager.restaurar_estado_oleada_exacto((snap_oleada_raw as Dictionary).duplicate(true))
		elif not wave_manager.iniciar_automaticamente:
			var ronda_objetivo: int = clampi(GameManager.ronda_actual, 1, WaveManager.TOTAL_RONDAS_INCURSION)
			wave_manager.call_deferred("iniciar_ronda", ronda_objetivo)


# ============================================================================
# APARICIÓN ALEATORIA POR RONDA DE PIEDRAS CON MINERAL ESPECIAL (MÍNIMO 5 NODOS)
# ============================================================================

func _on_ronda_iniciada(numero_ronda: int, _total_enemigos: int) -> void:
	_on_ronda_iniciada_montanas(numero_ronda, _total_enemigos)


func obtener_punto_aleatorio_mineral_montana(distancia_min_centro: float = 8.5, separacion_entre_minerales: float = 8.5) -> Vector3:
	for _intento: int in range(24):
		var cand: Vector3 = (
			_map_builder.obtener_punto_aleatorio_transitable(distancia_min_centro)
			if _map_builder != null
			else Vector3(randf_range(-34.0, 34.0), 0.0, randf_range(-34.0, 34.0))
		)
		if Vector2(cand.x, cand.z).length() < distancia_min_centro:
			continue
		if not _hay_mineral_activo_cerca(cand, separacion_entre_minerales):
			return cand

	# Fallback determinista fuera de la plaza central y espaciado
	for idx_fb: int in range(POSICIONES_MINERAL_ESPECIAL.size()):
		var p_fb: Vector3 = POSICIONES_MINERAL_ESPECIAL[idx_fb]
		if Vector2(p_fb.x, p_fb.z).length() >= distancia_min_centro and not _hay_mineral_activo_cerca(p_fb, separacion_entre_minerales):
			return p_fb

	var ang_res: float = randf() * TAU
	return Vector3(cos(ang_res) * maxf(16.0, distancia_min_centro + 6.0), 0.0, sin(ang_res) * maxf(16.0, distancia_min_centro + 6.0))


func _on_ronda_iniciada_montanas(numero_ronda: int, _total: int) -> void:
	if contenedor_interactuables == null:
		return

	var rec_escena: Resource = _escena_nodo_mejora
	if rec_escena == null and ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
		rec_escena = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)
		if rec_escena is PackedScene:
			_escena_nodo_mejora = rec_escena

	var minerales_activos: int = 0
	var posiciones_validadas: Array[Vector3] = []
	for hijo: Node in contenedor_interactuables.get_children():
		if hijo is WeaponUpgradeNode and is_instance_valid(hijo) and not hijo.is_queued_for_deletion():
			var w_node: WeaponUpgradeNode = hijo as WeaponUpgradeNode
			if w_node.tipo_nodo == "MATERIAL_ARMA":
				w_node.bioma_visual = "Montanas"
				w_node.reaparecer_habilitado = true
				w_node.reaparecer_al_iniciar_ronda = true
				w_node.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_mineral_montana")
				if not w_node.esta_disponible() and numero_ronda > 1:
					w_node.reaparecer_ahora()
				var necesita_reubicar: bool = Vector2(w_node.position.x, w_node.position.z).length() < 8.5
				if not necesita_reubicar:
					for p_prev: Vector3 in posiciones_validadas:
						if Vector2(w_node.position.x - p_prev.x, w_node.position.z - p_prev.z).length() < 8.5:
							necesita_reubicar = true
							break
				if necesita_reubicar:
					w_node.position = obtener_punto_aleatorio_mineral_montana(8.5, 8.5)
				posiciones_validadas.append(w_node.position)
				w_node._actualizar_apariencia_segun_tipo()
				if w_node.esta_disponible():
					minerales_activos += 1

	while minerales_activos < 5:
		minerales_activos += 1
		var pos_mineral: Vector3 = obtener_punto_aleatorio_mineral_montana(8.5, 8.5)
		var piedra_mineral: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		piedra_mineral.name = "IceMineralStone_R%d_%d" % [numero_ronda, minerales_activos]
		piedra_mineral.tipo_nodo = "MATERIAL_ARMA"
		piedra_mineral.bioma_visual = "Montanas"
		piedra_mineral.reaparecer_habilitado = true
		piedra_mineral.reaparecer_al_iniciar_ronda = true
		piedra_mineral.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_mineral_montana")
		piedra_mineral.position = pos_mineral
		contenedor_interactuables.add_child(piedra_mineral)
		piedra_mineral.position = pos_mineral
		piedra_mineral._actualizar_apariencia_segun_tipo()


func _hay_mineral_activo_cerca(coord_local: Vector3, radio_min: float) -> bool:
	if contenedor_interactuables == null:
		return false

	var radio_sq: float = radio_min * radio_min
	for hijo: Node in contenedor_interactuables.get_children():
		if not (hijo is WeaponUpgradeNode) or not is_instance_valid(hijo) or hijo.is_queued_for_deletion():
			continue
		var nodo_up: WeaponUpgradeNode = hijo
		if nodo_up._recolectado or nodo_up.tipo_nodo != "MATERIAL_ARMA":
			continue
		var dist_xz_sq: float = Vector2(nodo_up.position.x - coord_local.x, nodo_up.position.z - coord_local.z).length_squared()
		if dist_xz_sq < radio_sq:
			return true
	return false


# ============================================================================
# DESLIZAMIENTO LIGERO EN SUPERFICIES DE HIELO (&"ice_surfaces")
# ============================================================================

func _procesar_baja_friccion_rios_helados(delta: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var jugador_raw: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if not (jugador_raw is CharacterBody3D) or not is_instance_valid(jugador_raw):
		return

	var cuerpo_jugador: CharacterBody3D = jugador_raw
	var sobre_rio_helado: bool = _jugador_sobre_superficie_hielo(cuerpo_jugador, arbol)

	var vel_actual_xz: Vector3 = Vector3(cuerpo_jugador.velocity.x, 0.0, cuerpo_jugador.velocity.z)
	if sobre_rio_helado and cuerpo_jugador.is_on_floor():
		if _velocidad_previa_rio_xz.length_squared() > 0.25:
			var inercia_hielo: Vector3 = _velocidad_previa_rio_xz * exp(-1.35 * maxf(0.016, delta))
			var vel_deslizada: Vector3 = vel_actual_xz.lerp(inercia_hielo, FACTOR_CONSERVACION_HIELO_RIO)
			cuerpo_jugador.velocity.x = vel_deslizada.x
			cuerpo_jugador.velocity.z = vel_deslizada.z
			_velocidad_previa_rio_xz = vel_deslizada
		else:
			_velocidad_previa_rio_xz = vel_actual_xz
		if _velocidad_previa_rio_xz.length() > 1.5:
			AudioManager.reproducir_sfx_3d("env_mountain_ice_slide", cuerpo_jugador.global_position, -5.0, 0.55)
	else:
		_velocidad_previa_rio_xz = vel_actual_xz


func _jugador_sobre_superficie_hielo(cuerpo_jugador: CharacterBody3D, arbol: SceneTree) -> bool:
	for nodo_hielo: Node in arbol.get_nodes_in_group(&"ice_surfaces"):
		if not is_instance_valid(nodo_hielo) or nodo_hielo.is_queued_for_deletion():
			continue
		if nodo_hielo is Area3D:
			var area_h: Area3D = nodo_hielo as Area3D
			if area_h.monitoring and area_h.get_overlapping_bodies().has(cuerpo_jugador):
				return true
		elif nodo_hielo is StaticBody3D:
			var body_h: StaticBody3D = nodo_hielo as StaticBody3D
			var dist_xz: float = Vector2(cuerpo_jugador.global_position.x - body_h.global_position.x, cuerpo_jugador.global_position.z - body_h.global_position.z).length()
			if dist_xz <= 5.2 and absf(cuerpo_jugador.global_position.y - body_h.global_position.y) <= 1.2:
				return true

	if contenedor_rios_helados != null and is_instance_valid(contenedor_rios_helados):
		for hijo_rio: Node in contenedor_rios_helados.get_children():
			if hijo_rio is Area3D:
				var zona_rio: Area3D = hijo_rio
				if zona_rio.monitoring and zona_rio.get_overlapping_bodies().has(cuerpo_jugador):
					return true
	return false


# ============================================================================
# DECORACIÓN LOW-POLY DE ALTA MONTAÑA (GL_COMPATIBILITY + NEAREST)
# ============================================================================

func _limpiar_geometria_estatica_heredada() -> void:
	var nodos_a_eliminar: Array[Node] = []
	for hijo: Node in get_children():
		if hijo is WorldEnvironment or hijo is DirectionalLight3D or hijo is Camera3D:
			continue
		if hijo is WeaponUpgradeNode or hijo is WaveManager:
			continue
		if hijo is PlayerBase or hijo.is_in_group(SignalBus.GRUPO_PLAYER):
			continue
		if hijo is CanvasLayer or hijo.name == "ProceduralMapBuilder":
			continue
		if hijo.name == "PlayerSpawnPoint" or hijo.is_in_group("spawn_points") or hijo.name == "InteractiveNodesContainer":
			continue
		var nom: String = hijo.name.to_lower()
		if nom.contains("terrain") or nom.contains("ground") or nom.contains("suelo") \
			or nom.contains("hills") or nom.contains("ruins") or nom.contains("trees") \
			or nom.contains("mountain") or nom.contains("glacier") or nom.contains("rock") \
			or nom.contains("river") or nom.contains("frozen") \
			or nom.contains("wall") or nom.contains("muro") or nom.contains("cliff") \
			or nom.contains("geometry") or nom.contains("estatico") or nom.contains("decoracion") \
			or hijo is StaticBody3D or hijo is CSGShape3D:
			nodos_a_eliminar.append(hijo)

	for n: Node in nodos_a_eliminar:
		if n is Node3D:
			(n as Node3D).visible = false
		for c: Node in n.find_children("*", "CollisionShape3D", true, false):
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = true
		n.queue_free()


func _inicializar_mapa_procedural_montanas() -> void:
	if map_builder == null:
		map_builder = ProceduralMapBuilder.new()
		map_builder.name = "ProceduralMapBuilder"
		add_child(map_builder)
	_map_builder = map_builder
	_map_builder.generar_mapa_procedural("Montanas", GameManager.semilla_mapa_actual)


func obtener_punto_aleatorio_recurso_mapa() -> Vector3:
	if _map_builder != null:
		return _map_builder.obtener_punto_aleatorio_transitable(9.0)
	return Vector3(randf_range(-24.0, 24.0), 0.0, randf_range(-24.0, 24.0))


func _asegurar_grupos_arbustos_nevados() -> void:
	if contenedor_interactuables == null:
		contenedor_interactuables = Node3D.new()
		contenedor_interactuables.name = "InteractiveNodesContainer"
		add_child(contenedor_interactuables)

	var mat_arbusto_nieve: StandardMaterial3D = _crear_material_nearest(Color(0.76, 0.88, 0.96, 1.0), 0.90)
	var bayas_existentes: int = 0
	var materiales_existentes: int = 0
	var pedestales_existentes: int = 0

	for hijo: Node in contenedor_interactuables.get_children():
		if hijo is WeaponUpgradeNode:
			var nodo_up: WeaponUpgradeNode = hijo
			nodo_up.bioma_visual = "Montanas"
			nodo_up.reaparecer_habilitado = true
			nodo_up.reaparecer_al_iniciar_ronda = true
			nodo_up.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")

			match nodo_up.tipo_nodo:
				"BAYA_CURATIVA":
					bayas_existentes += 1
					if not nodo_up.is_in_group(GRUPO_ARBUSTOS_NEVADOS):
						nodo_up.add_to_group(GRUPO_ARBUSTOS_NEVADOS)
					if not nodo_up.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
						nodo_up.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)

					if nodo_up.get_node_or_null("SnowBushFoliageMesh") == null:
						var malla_fol: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.38, 1.30, 0.72, 0.66, 0.88, 0.08)
						LowPolyModelFactory.agregar_malla_custom(
							nodo_up,
							"SnowBushFoliageMesh",
							malla_fol,
							Vector3(0.0, 0.44, 0.0),
							Vector3(6.0, 18.0, -4.0),
							mat_arbusto_nieve
						)
				"MATERIAL_ARMA":
					materiales_existentes += 1
					nodo_up.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_mineral_montana")
				"PEDESTAL_ARMA":
					if pedestales_existentes == 0:
						pedestales_existentes += 1
						nodo_up.proveedor_posicion_aleatoria = Callable()
						nodo_up.position = Vector3(0.0, 0.0, -7.5)
					else:
						nodo_up.queue_free()

	var rec_escena: Resource = _escena_nodo_mejora
	if rec_escena == null and ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
		rec_escena = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)

	# Completar hasta 8 bayas heladas de Montaña en &"snow_bushes" y GRUPO_ARBUSTOS_NO_BLOQUEANTES
	while bayas_existentes < 8:
		bayas_existentes += 1
		var nb: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		nb.name = "HealthBerry_Mountain_%02d" % bayas_existentes
		nb.tipo_nodo = "BAYA_CURATIVA"
		nb.bioma_visual = "Montanas"
		nb.reaparecer_habilitado = true
		nb.reaparecer_al_iniciar_ronda = true
		nb.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")
		contenedor_interactuables.add_child(nb)
		nb.position = obtener_punto_aleatorio_recurso_mapa()
		if not nb.is_in_group(GRUPO_ARBUSTOS_NEVADOS):
			nb.add_to_group(GRUPO_ARBUSTOS_NEVADOS)
		if not nb.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
			nb.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)
		nb._actualizar_apariencia_segun_tipo()

	# En Montañas los materiales de arma son generados por ronda en _on_ronda_iniciada (1-2 piedras minerales)
	# 1 único pedestal fijo en la plaza central
	while pedestales_existentes < 1:
		pedestales_existentes += 1
		var np: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		np.name = "WeaponPedestal_Mountain_%02d" % pedestales_existentes
		np.tipo_nodo = "PEDESTAL_ARMA"
		np.bioma_visual = "Montanas"
		np.reaparecer_habilitado = true
		np.reaparecer_al_iniciar_ronda = true
		np.proveedor_posicion_aleatoria = Callable()
		contenedor_interactuables.add_child(np)
		np.position = Vector3(0.0, 0.0, -7.5)
		np._actualizar_apariencia_segun_tipo()
		np._asegurar_arma_pedestal()


func _poblar_decoracion_montana_low_poly() -> void:
	var mat_nieve_ladera: StandardMaterial3D = _crear_material_nearest(Color(0.84, 0.90, 0.97, 1.0), 0.92)
	var mat_tronco_pino: StandardMaterial3D = _crear_material_nearest(Color(0.30, 0.20, 0.14, 1.0), 0.90)
	var mat_pino_escarcha: StandardMaterial3D = _crear_material_nearest(Color(0.58, 0.78, 0.84, 1.0), 0.85)
	var mat_cristal_hielo: StandardMaterial3D = _crear_material_nearest(Color(0.46, 0.82, 0.98, 1.0), 0.22)

	# 1. Laderas inclinadas transitables y pinos escarchados perimetrales
	if contenedor_colinas_nieve != null:
		var rampas_ladera: Array[Dictionary] = [
			{"pos": Vector3(-28.0, 0.65, -8.0), "tam": Vector3(9.0, 1.5, 14.0), "rot_z": -10.0},
			{"pos": Vector3(28.0, 0.65, 8.0), "tam": Vector3(9.0, 1.5, 14.0), "rot_z": 10.0},
		]
		for idx_r: int in range(rampas_ladera.size()):
			var datos_r: Dictionary = rampas_ladera[idx_r]
			var pos_r: Vector3 = datos_r["pos"]
			var tam_r: Vector3 = datos_r["tam"]
			var rot_z: float = float(datos_r["rot_z"])
			_crear_ladera_inclinada(
				contenedor_colinas_nieve,
				"SnowSlope_%02d" % (idx_r + 1),
				pos_r,
				tam_r,
				rot_z,
				mat_nieve_ladera
			)

		var posiciones_pinos: Array[Vector3] = [
			Vector3(-32.0, 0.0, -30.0),
			Vector3(-18.0, 0.0, -33.0),
			Vector3(16.0, 0.0, -33.0),
			Vector3(32.0, 0.0, -28.0),
			Vector3(33.0, 0.0, 26.0),
			Vector3(14.0, 0.0, 32.0),
			Vector3(-14.0, 0.0, 32.0),
			Vector3(-33.0, 0.0, 24.0),
		]
		for idx_p: int in range(posiciones_pinos.size()):
			_crear_pino_nevado(
				contenedor_colinas_nieve,
				"FrostedPine_%02d" % (idx_p + 1),
				posiciones_pinos[idx_p],
				1.1 + float(idx_p % 3) * 0.18,
				mat_tronco_pino,
				mat_pino_escarcha
			)

	# 2. Formaciones cristalinas adicionales de hielo para cobertura táctica
	if contenedor_rocas_hielo != null:
		var rocas_extra: Array[Vector3] = [
			Vector3(-8.5, 0.0, -9.0),
			Vector3(9.0, 0.0, 12.5),
			Vector3(-19.5, 0.0, 9.0),
			Vector3(20.0, 0.0, -13.5),
		]
		for idx_c: int in range(rocas_extra.size()):
			_crear_formacion_cristal_hielo(
				contenedor_rocas_hielo,
				"CrystalCluster_%02d" % (idx_c + 1),
				rocas_extra[idx_c],
				1.0 + float(idx_c % 2) * 0.25,
				mat_cristal_hielo
			)


func _crear_material_nearest(color: Color, rugosidad: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	return mat


func _crear_ladera_inclinada(
	padre: Node3D,
	nombre: String,
	pos: Vector3,
	tamano: Vector3,
	inclinacion_z_grados: float,
	material: StandardMaterial3D
) -> void:
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = pos
	cuerpo.rotation_degrees.z = inclinacion_z_grados
	padre.add_child(cuerpo)

	var col: CollisionShape3D = CollisionShape3D.new()
	var caja_col: BoxShape3D = BoxShape3D.new()
	caja_col.size = tamano
	col.shape = caja_col
	cuerpo.add_child(col)

	var malla: MeshInstance3D = MeshInstance3D.new()
	var caja_m: BoxMesh = BoxMesh.new()
	caja_m.size = tamano
	caja_m.material = material
	malla.mesh = caja_m
	cuerpo.add_child(malla)


func _crear_pino_nevado(
	padre: Node3D,
	nombre: String,
	pos: Vector3,
	escala: float,
	mat_tronco: StandardMaterial3D,
	mat_copa: StandardMaterial3D
) -> void:
	var pino: StaticBody3D = StaticBody3D.new()
	pino.name = nombre
	pino.position = pos
	padre.add_child(pino)

	var col: CollisionShape3D = CollisionShape3D.new()
	var cil_col: CylinderShape3D = CylinderShape3D.new()
	cil_col.radius = 0.45 * escala
	cil_col.height = 3.4 * escala
	col.shape = cil_col
	col.position = Vector3(0.0, 1.7 * escala, 0.0)
	pino.add_child(col)

	var tronco: MeshInstance3D = MeshInstance3D.new()
	var malla_t: CylinderMesh = CylinderMesh.new()
	malla_t.top_radius = 0.30 * escala
	malla_t.bottom_radius = 0.45 * escala
	malla_t.height = 2.6 * escala
	malla_t.radial_segments = 8
	malla_t.material = mat_tronco
	tronco.mesh = malla_t
	tronco.position = Vector3(0.0, 1.3 * escala, 0.0)
	pino.add_child(tronco)

	var copa: MeshInstance3D = MeshInstance3D.new()
	var malla_c: CylinderMesh = CylinderMesh.new()
	malla_c.top_radius = 0.06 * escala
	malla_c.bottom_radius = 1.75 * escala
	malla_c.height = 4.2 * escala
	malla_c.radial_segments = 8
	malla_c.material = mat_copa
	copa.mesh = malla_c
	copa.position = Vector3(0.0, 3.8 * escala, 0.0)
	pino.add_child(copa)


func _crear_formacion_cristal_hielo(
	padre: Node3D,
	nombre: String,
	pos: Vector3,
	escala: float,
	material: StandardMaterial3D
) -> void:
	var roca: StaticBody3D = StaticBody3D.new()
	roca.name = nombre
	roca.position = pos
	padre.add_child(roca)

	var col: CollisionShape3D = CollisionShape3D.new()
	var caja_col: BoxShape3D = BoxShape3D.new()
	caja_col.size = Vector3(2.2 * escala, 3.2 * escala, 2.2 * escala)
	col.shape = caja_col
	col.position = Vector3(0.0, 1.6 * escala, 0.0)
	roca.add_child(col)

	var aguja_central: MeshInstance3D = MeshInstance3D.new()
	var prisma_central: PrismMesh = PrismMesh.new()
	prisma_central.size = Vector3(2.2 * escala, 3.6 * escala, 2.0 * escala)
	prisma_central.material = material
	aguja_central.mesh = prisma_central
	aguja_central.position = Vector3(0.0, 1.8 * escala, 0.0)
	roca.add_child(aguja_central)
