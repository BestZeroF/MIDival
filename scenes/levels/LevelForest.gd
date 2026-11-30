class_name LevelForest
extends Node3D
## Escenario Nivel 1: Bosque medieval low-poly (gl_compatibility) con ruinas, cueva accesible, laguitos, aldea de gnomos, moras y savia.

const POSICION_ALTAR_BOSQUE: Vector3 = Vector3.ZERO

@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true

@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_arboles: Node3D = $TreesContainer
@onready var contenedor_colinas: Node3D = $HillsContainer
@onready var contenedor_ruinas: Node3D = $RuinsContainer
@onready var estructura_cueva: Node3D = $CaveStructure
@onready var aldea_gnomos: Node3D = $GnomeVillage
@onready var contenedor_spawns_enemigos: Node3D = $ForestSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager

var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null


func _ready() -> void:
	if not GameManager.partida_en_curso:
		var clase_elegida: String = GameManager.clase_actual if not GameManager.clase_actual.is_empty() else "Caballero"
		GameManager.iniciar_nueva_incursion(clase_elegida, "Bosque", "Facil")

	if not GameManager.tiene_snapshot_instante_pendiente() and GameManager.semilla_mapa_actual == 0:
		randomize()
		GameManager.semilla_mapa_actual = abs(int(Time.get_ticks_usec()) ^ randi()) + 1

	_limpiar_geometria_estatica_heredada()
	_inicializar_mapa_procedural_bosque()
	_configurar_nodos_recursos_y_pedestales_bosque()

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
	AudioManager.reproducir_musica("bgm_forest")


func _instanciar_interfaz_fase7() -> void:
	# Instancia HUD.tscn, TabStatusPanel.tscn, PauseMenu.tscn y DeathVictoryScreen.tscn (antes del jugador para recibir su estado inicial).
	UIKit.instanciar_interfaz_combate(self)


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
	if not (nodos_raw is Array):
		return
	var arr_guardados: Array = nodos_raw as Array
	if arr_guardados.is_empty():
		return

	var contenedor_interact: Node3D = get_node_or_null("InteractiveNodesContainer") as Node3D
	var candidatos: Array[WeaponUpgradeNode] = []
	if contenedor_interact != null:
		for h: Node in contenedor_interact.get_children():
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

	var puntos_bosque: Array[Node3D] = []
	if contenedor_spawns_enemigos != null:
		for hijo: Node in contenedor_spawns_enemigos.get_children():
			if hijo is Node3D:
				var marcador_3d: Node3D = hijo
				puntos_bosque.append(marcador_3d)

	wave_manager.bioma_nivel = "Bosque"
	wave_manager.posicion_altar = POSICION_ALTAR_BOSQUE
	if not puntos_bosque.is_empty():
		wave_manager.puntos_spawn = puntos_bosque

	var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
	if GameManager.tiene_snapshot_instante_pendiente() and snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
		wave_manager.restaurar_estado_oleada_exacto((snap_oleada_raw as Dictionary).duplicate(true))
	elif not wave_manager.iniciar_automaticamente:
		var ronda_objetivo: int = clampi(GameManager.ronda_actual, 1, WaveManager.TOTAL_RONDAS_INCURSION)
		wave_manager.call_deferred("iniciar_ronda", ronda_objetivo)


# ============================================================================
# GENERACIÓN DE ARQUITECTURA LOW-POLY COMPLEMENTARIA (GL_COMPATIBILITY)
# ============================================================================

func _poblar_decoracion_bosque_low_poly() -> void:
	var mat_tronco: StandardMaterial3D = _crear_material_nearest(Color(0.38, 0.25, 0.14, 1.0))
	var mat_copa: StandardMaterial3D = _crear_material_nearest(Color(0.16, 0.48, 0.20, 1.0))
	var mat_copa_savia: StandardMaterial3D = _crear_material_nearest(Color(0.68, 0.62, 0.16, 1.0))
	var mat_piedra_ruina: StandardMaterial3D = _crear_material_nearest(Color(0.48, 0.49, 0.46, 1.0))
	var mat_muro_choza: StandardMaterial3D = _crear_material_nearest(Color(0.76, 0.68, 0.52, 1.0))
	var mat_techo_gnomo: StandardMaterial3D = _crear_material_nearest(Color(0.78, 0.20, 0.16, 1.0))

	# 1. Árboles especiales de savia dorada junto a los 3 nodos MATERIAL_ARMA + arboleda perimetral
	if contenedor_arboles != null:
		var posiciones_arboles_savia: Array[Vector3] = [
			Vector3(-13.8, 0.0, 7.2),
			Vector3(14.8, 0.0, -5.8),
			Vector3(-3.2, 0.0, -23.8),
		]
		for idx_s: int in range(posiciones_arboles_savia.size()):
			_crear_arbol_estatico(
				contenedor_arboles,
				"GoldenSapTree_%02d" % (idx_s + 1),
				posiciones_arboles_savia[idx_s],
				1.35,
				mat_tronco,
				mat_copa_savia
			)

		var posiciones_bosque: Array[Vector3] = [
			Vector3(-28.0, 0.0, -28.0),
			Vector3(-30.0, 0.0, -8.0),
			Vector3(-26.0, 0.0, 14.0),
			Vector3(-22.0, 0.0, 28.0),
			Vector3(-6.0, 0.0, 30.0),
			Vector3(12.0, 0.0, 30.0),
			Vector3(30.0, 0.0, 26.0),
			Vector3(32.0, 0.0, 4.0),
			Vector3(28.0, 0.0, -26.0),
			Vector3(10.0, 0.0, -31.0),
			Vector3(-12.0, 0.0, -32.0),
			Vector3(24.0, 0.0, -4.0),
		]
		for idx_t: int in range(posiciones_bosque.size()):
			var escala_t: float = 0.95 + float(idx_t % 3) * 0.20
			_crear_arbol_estatico(
				contenedor_arboles,
				"ForestTree_%02d" % (idx_t + 1),
				posiciones_bosque[idx_t],
				escala_t,
				mat_tronco,
				mat_copa
			)

	# 2. Ruinas medievales de piedra (columnas y muros bajos con colisión)
	if contenedor_ruinas != null:
		var pilares_ruinas: Array[Vector3] = [
			Vector3(15.0, 0.0, -14.0),
			Vector3(21.0, 0.0, -14.0),
			Vector3(15.0, 0.0, -20.0),
			Vector3(21.0, 0.0, -20.0),
		]
		for idx_p: int in range(pilares_ruinas.size()):
			var altura_pilar: float = 3.6 if (idx_p < 2) else 2.2
			_crear_bloque_estatico(
				contenedor_ruinas,
				"RuinPillar_%02d" % (idx_p + 1),
				pilares_ruinas[idx_p] + Vector3(0.0, altura_pilar * 0.5, 0.0),
				Vector3(0.95, altura_pilar, 0.95),
				mat_piedra_ruina
			)
		# Dintel superior del arco de ruinas
		_crear_bloque_estatico(
			contenedor_ruinas,
			"RuinArchLintel",
			Vector3(18.0, 3.9, -14.0),
			Vector3(7.2, 0.65, 1.1),
			mat_piedra_ruina
		)

	# 3. Aldea de gnomos (chozas cilíndricas con tejado cónico)
	if aldea_gnomos != null:
		var posiciones_chozas: Array[Vector3] = [
			Vector3(18.0, 0.0, 14.0),
			Vector3(24.0, 0.0, 16.5),
			Vector3(19.5, 0.0, 21.5),
			Vector3(25.5, 0.0, 22.0),
		]
		for idx_c: int in range(posiciones_chozas.size()):
			_crear_choza_gnomo(
				aldea_gnomos,
				"GnomeHut_%02d" % (idx_c + 1),
				posiciones_chozas[idx_c],
				mat_muro_choza,
				mat_techo_gnomo
			)


func _crear_material_nearest(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = 0.90
	return mat


func _crear_arbol_estatico(
	padre: Node3D,
	nombre: String,
	pos: Vector3,
	escala: float,
	mat_tronco: StandardMaterial3D,
	mat_copa: StandardMaterial3D
) -> void:
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = pos
	padre.add_child(cuerpo)

	var col: CollisionShape3D = CollisionShape3D.new()
	var forma_cil: CylinderShape3D = CylinderShape3D.new()
	forma_cil.radius = 0.45 * escala
	forma_cil.height = 3.2 * escala
	col.shape = forma_cil
	col.position = Vector3(0.0, 1.6 * escala, 0.0)
	cuerpo.add_child(col)

	var tronco: MeshInstance3D = MeshInstance3D.new()
	tronco.name = "TrunkMesh"
	var malla_tronco: CylinderMesh = CylinderMesh.new()
	malla_tronco.top_radius = 0.35 * escala
	malla_tronco.bottom_radius = 0.50 * escala
	malla_tronco.height = 3.2 * escala
	malla_tronco.radial_segments = 8
	malla_tronco.material = mat_tronco
	tronco.mesh = malla_tronco
	tronco.position = Vector3(0.0, 1.6 * escala, 0.0)
	cuerpo.add_child(tronco)

	var copa: MeshInstance3D = MeshInstance3D.new()
	copa.name = "FoliageMesh"
	var malla_copa: CylinderMesh = CylinderMesh.new()
	malla_copa.top_radius = 0.1 * escala
	malla_copa.bottom_radius = 1.9 * escala
	malla_copa.height = 3.6 * escala
	malla_copa.radial_segments = 8
	malla_copa.material = mat_copa
	copa.mesh = malla_copa
	copa.position = Vector3(0.0, 4.2 * escala, 0.0)
	cuerpo.add_child(copa)


func _crear_bloque_estatico(
	padre: Node3D,
	nombre: String,
	pos_centro: Vector3,
	tamano: Vector3,
	material: StandardMaterial3D
) -> void:
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = pos_centro
	padre.add_child(cuerpo)

	var col: CollisionShape3D = CollisionShape3D.new()
	var caja_col: BoxShape3D = BoxShape3D.new()
	caja_col.size = tamano
	col.shape = caja_col
	cuerpo.add_child(col)

	var malla: MeshInstance3D = MeshInstance3D.new()
	malla.name = "Mesh"
	var caja_mesh: BoxMesh = BoxMesh.new()
	caja_mesh.size = tamano
	caja_mesh.material = material
	malla.mesh = caja_mesh
	cuerpo.add_child(malla)


func _crear_choza_gnomo(
	padre: Node3D,
	nombre: String,
	pos: Vector3,
	mat_muro: StandardMaterial3D,
	mat_techo: StandardMaterial3D
) -> void:
	var choza: StaticBody3D = StaticBody3D.new()
	choza.name = nombre
	choza.position = pos
	padre.add_child(choza)

	var col: CollisionShape3D = CollisionShape3D.new()
	var cil_col: CylinderShape3D = CylinderShape3D.new()
	cil_col.radius = 1.45
	cil_col.height = 2.6
	col.shape = cil_col
	col.position = Vector3(0.0, 1.3, 0.0)
	choza.add_child(col)

	var muro: MeshInstance3D = MeshInstance3D.new()
	muro.name = "HutWallMesh"
	var cil_muro: CylinderMesh = CylinderMesh.new()
	cil_muro.top_radius = 1.35
	cil_muro.bottom_radius = 1.45
	cil_muro.height = 1.8
	cil_muro.radial_segments = 10
	cil_muro.material = mat_muro
	muro.mesh = cil_muro
	muro.position = Vector3(0.0, 0.9, 0.0)
	choza.add_child(muro)

	var techo: MeshInstance3D = MeshInstance3D.new()
	techo.name = "HutRoofMesh"
	var cono_techo: CylinderMesh = CylinderMesh.new()
	cono_techo.top_radius = 0.06
	cono_techo.bottom_radius = 1.85
	cono_techo.height = 1.45
	cono_techo.radial_segments = 10
	cono_techo.material = mat_techo
	techo.mesh = cono_techo
	techo.position = Vector3(0.0, 2.45, 0.0)
	choza.add_child(techo)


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
		if hijo.name == "PlayerSpawnPoint" or hijo.is_in_group("spawn_points"):
			continue
		var nom: String = hijo.name.to_lower()
		if nom.contains("terrain") or nom.contains("ground") or nom.contains("suelo") \
			or nom.contains("hills") or nom.contains("ruins") or nom.contains("trees") \
			or nom.contains("arbol") or nom.contains("cave") or nom.contains("village") \
			or nom.contains("wall") or nom.contains("muro") or nom.contains("pond") \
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


func _inicializar_mapa_procedural_bosque() -> void:
	if map_builder == null:
		map_builder = ProceduralMapBuilder.new()
		map_builder.name = "ProceduralMapBuilder"
		add_child(map_builder)
	_map_builder = map_builder
	_map_builder.generar_mapa_procedural("Bosque", GameManager.semilla_mapa_actual)
	_aplicar_atmosfera_bosque_segun_variante(_map_builder.obtener_ambiente_bosque())


func _aplicar_atmosfera_bosque_segun_variante(nombre_ambiente: String) -> void:
	var perfil: Dictionary = ProceduralMapBuilder.obtener_perfil_ambiente_bosque(nombre_ambiente)

	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null:
		var env_res: Environment = world_env.environment.duplicate() as Environment if world_env.environment != null else Environment.new()
		env_res.background_mode = Environment.BG_COLOR
		env_res.background_color = perfil.get("bg_color", Color(0.46, 0.70, 0.88, 1.0)) as Color
		env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env_res.ambient_light_color = perfil.get("ambient_color", Color(0.58, 0.70, 0.56, 1.0)) as Color
		env_res.ambient_light_energy = float(perfil.get("ambient_energy", 0.72))
		env_res.fog_enabled = true
		env_res.fog_light_color = perfil.get("fog_color", Color(0.62, 0.75, 0.62, 1.0)) as Color
		env_res.fog_density = float(perfil.get("fog_density", 0.0055))
		world_env.environment = env_res

	var luz_dir: DirectionalLight3D = get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if luz_dir != null:
		luz_dir.light_color = perfil.get("light_color", Color(1.0, 0.96, 0.84, 1.0)) as Color
		luz_dir.light_energy = float(perfil.get("light_energy", 1.18))


func obtener_punto_aleatorio_recurso_mapa() -> Vector3:
	if map_builder != null:
		return map_builder.obtener_punto_aleatorio_transitable(6.0)
	return Vector3(randf_range(-24.0, 24.0), 0.0, randf_range(-24.0, 24.0))


func obtener_punto_aleatorio_savia_bosque() -> Vector3:
	var posiciones_savia: Array[Vector3] = []
	var contenedor_interact: Node3D = get_node_or_null("InteractiveNodesContainer") as Node3D
	if contenedor_interact != null:
		for hijo: Node in contenedor_interact.get_children():
			if hijo is WeaponUpgradeNode:
				var wn: WeaponUpgradeNode = hijo as WeaponUpgradeNode
				if wn.tipo_nodo == "MATERIAL_ARMA":
					posiciones_savia.append(wn.position)
	return _elegir_posicion_savia_separada(posiciones_savia)


func _elegir_posicion_savia_separada(posiciones_previas: Array[Vector3]) -> Vector3:
	const DIST_MIN_SAVIA: float = 8.5
	for _intento: int in range(30):
		var cand: Vector3 = map_builder.obtener_punto_aleatorio_transitable(DIST_MIN_SAVIA) if map_builder != null else Vector3(randf_range(-34.0, 34.0), 0.0, randf_range(-34.0, 34.0))
		if Vector2(cand.x, cand.z).length() < DIST_MIN_SAVIA:
			continue
		var separado: bool = true
		for prev: Vector3 in posiciones_previas:
			if Vector2(cand.x - prev.x, cand.z - prev.z).length() < DIST_MIN_SAVIA:
				separado = false
				break
		if separado:
			return cand
	var ang_fb: float = float(posiciones_previas.size()) * (TAU / 5.0) + 0.5
	return Vector3(cos(ang_fb) * 18.0, 0.0, sin(ang_fb) * 18.0)


func _configurar_nodos_recursos_y_pedestales_bosque() -> void:
	var contenedor_interact: Node3D = get_node_or_null("InteractiveNodesContainer") as Node3D
	if contenedor_interact == null:
		contenedor_interact = Node3D.new()
		contenedor_interact.name = "InteractiveNodesContainer"
		add_child(contenedor_interact)

	var bayas_existentes: int = 0
	var materiales_existentes: int = 0
	var pedestales_existentes: int = 0
	var posiciones_savia: Array[Vector3] = []

	for hijo: Node in contenedor_interact.get_children():
		if hijo is WeaponUpgradeNode:
			var w_node: WeaponUpgradeNode = hijo as WeaponUpgradeNode
			w_node.bioma_visual = "Bosque"
			w_node.reaparecer_habilitado = true
			w_node.reaparecer_al_iniciar_ronda = true
			w_node.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")
			match w_node.tipo_nodo:
				"BAYA_CURATIVA":
					bayas_existentes += 1
					if not w_node.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
						w_node.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)
				"MATERIAL_ARMA":
					materiales_existentes += 1
					w_node.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_savia_bosque")
					var muy_cerca: bool = Vector2(w_node.position.x, w_node.position.z).length() < 8.5
					if not muy_cerca:
						for p_prev: Vector3 in posiciones_savia:
							if Vector2(w_node.position.x - p_prev.x, w_node.position.z - p_prev.z).length() < 8.5:
								muy_cerca = true
								break
					if muy_cerca:
						w_node.position = _elegir_posicion_savia_separada(posiciones_savia)
					posiciones_savia.append(w_node.position)
					w_node._actualizar_apariencia_segun_tipo()
				"PEDESTAL_ARMA":
					if pedestales_existentes == 0:
						pedestales_existentes += 1
						w_node.proveedor_posicion_aleatoria = Callable()
						w_node.position = Vector3(0.0, 0.0, -7.5)
					else:
						w_node.queue_free()

	var rec_escena: Resource = ResourceLoader.load("res://scenes/levels/WeaponUpgradeNode.tscn")

	# Completar hasta 8 bayas
	while bayas_existentes < 8:
		bayas_existentes += 1
		var nb: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		nb.name = "HealthBerry_Forest_%02d" % bayas_existentes
		nb.tipo_nodo = "BAYA_CURATIVA"
		nb.bioma_visual = "Bosque"
		nb.reaparecer_habilitado = true
		nb.reaparecer_al_iniciar_ronda = true
		nb.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")
		contenedor_interact.add_child(nb)
		nb.position = obtener_punto_aleatorio_recurso_mapa()
		if not nb.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
			nb.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)

	# Completar hasta 5 árboles de savia dorada (MATERIAL_ARMA) con separación >= 8.5 m
	while materiales_existentes < 5:
		materiales_existentes += 1
		var nm: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		nm.name = "WeaponMaterial_Forest_%02d" % materiales_existentes
		nm.tipo_nodo = "MATERIAL_ARMA"
		nm.bioma_visual = "Bosque"
		nm.reaparecer_habilitado = true
		nm.reaparecer_al_iniciar_ronda = true
		nm.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_savia_bosque")
		contenedor_interact.add_child(nm)
		var pos_savia: Vector3 = _elegir_posicion_savia_separada(posiciones_savia)
		nm.position = pos_savia
		posiciones_savia.append(pos_savia)
		nm._actualizar_apariencia_segun_tipo()

	# 1 único pedestal fijo en la plaza central
	while pedestales_existentes < 1:
		pedestales_existentes += 1
		var np: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		np.name = "WeaponPedestal_Forest_%02d" % pedestales_existentes
		np.tipo_nodo = "PEDESTAL_ARMA"
		np.bioma_visual = "Bosque"
		np.reaparecer_habilitado = true
		np.reaparecer_al_iniciar_ronda = true
		np.proveedor_posicion_aleatoria = Callable()
		contenedor_interact.add_child(np)
		np.position = Vector3(0.0, 0.0, -7.5)
		np._actualizar_apariencia_segun_tipo()
		np._asegurar_arma_pedestal()
