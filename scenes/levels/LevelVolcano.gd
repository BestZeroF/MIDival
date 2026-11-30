class_name LevelVolcano
extends Node3D
## Escenario Nivel 3: Volcán y lava low-poly (gl_compatibility) con mar de lava basal (15 dmg + rebote 8.5 / 80 DPS a enemigos no resistentes), 6 plataformas destructibles (reconstrucción 12 s), 4+ géiseres periódicos (30 dmg) y meteoritos volcánicos (30 dmg + extracción de MATERIAL_ARMA).

const POSICION_ALTAR_VOLCAN: Vector3 = Vector3(0.0, 0.0, 0.0)
const RUTA_NODO_MEJORA_ARMA: String = "res://scenes/levels/WeaponUpgradeNode.tscn"

const DANO_LAVA_JUGADOR: float = 12.0
const REBOTE_VERTICAL_LAVA_JUGADOR: float = 5.2
const COOLDOWN_CONTACTO_LAVA_JUGADOR_S: float = 0.45
const DPS_LAVA_ENEMIGO_NO_RESISTENTE: float = 80.0
const UMBRAL_ALTURA_CONTACTO_LAVA_Y: float = -0.18

const TIEMPO_RECONSTRUCCION_PLATAFORMA_S: float = 12.0

const INTERVALO_ERUPCION_GEISER_S: float = 7.0
const DURACION_AVISO_GEISER_S: float = 1.2
const DANO_GEISER_LAVA: float = 30.0
const RADIO_GEISER_M: float = 2.4
const IMPULSO_VERTICAL_GEISER_JUGADOR: float = 10.5
const IMPULSO_VERTICAL_GEISER_ENEMIGO: float = 9.5

const INTERVALO_CAIDA_METEORITO_S: float = 8.0
const DURACION_ALERTA_METEORITO_S: float = 1.5
const DANO_IMPACTO_METEORITO: float = 30.0
const RADIO_IMPACTO_METEORITO_M: float = 3.5
const MAX_NODOS_MATERIAL_ARMA_ACTIVOS: int = 3


class PlataformaRocaDestructible extends StaticBody3D:
	var destruida: bool = false
	var tiempo_reconstruccion_restante: float = 0.0
	var tiempo_aviso_rojo_restante: float = 0.0

	var _colision: CollisionShape3D = null
	var _malla: MeshInstance3D = null
	var _material_roca: StandardMaterial3D = null
	var _pos_base_malla: Vector3 = Vector3(0.0, -0.9, 0.0)
	var _inicializada: bool = false

	func _ready() -> void:
		inicializar_plataforma()

	func inicializar_plataforma() -> void:
		if not is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)

		if _inicializada:
			set_physics_process(true)
			return
		_inicializada = true

		_colision = get_node_or_null("CollisionShape3D") as CollisionShape3D
		if _colision == null:
			_colision = CollisionShape3D.new()
			_colision.name = "CollisionShape3D"
			var caja_col: BoxShape3D = BoxShape3D.new()
			caja_col.size = Vector3(9.0, 1.8, 9.0)
			_colision.shape = caja_col
			_colision.position = Vector3(0.0, -0.9, 0.0)
			add_child(_colision)

		_malla = get_node_or_null("MeshInstance3D") as MeshInstance3D
		if _malla == null:
			_malla = MeshInstance3D.new()
			_malla.name = "MeshInstance3D"
			var caja_malla: BoxMesh = BoxMesh.new()
			caja_malla.size = Vector3(9.0, 1.8, 9.0)
			_malla.mesh = caja_malla
			_malla.position = Vector3(0.0, -0.9, 0.0)
			add_child(_malla)

		_pos_base_malla = _malla.position
		_material_roca = StandardMaterial3D.new()
		_material_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_material_roca.albedo_color = Color(0.24, 0.19, 0.18, 1.0)
		_material_roca.roughness = 0.94
		_malla.material_override = _material_roca

		set_physics_process(true)

	func _physics_process(delta: float) -> void:
		if destruida:
			tiempo_reconstruccion_restante -= delta
			if tiempo_reconstruccion_restante <= 0.0:
				reconstruir_plataforma()
			return

		if tiempo_aviso_rojo_restante > 0.0:
			tiempo_aviso_rojo_restante -= delta
			if _material_roca != null:
				var pulso: float = 0.5 + 0.5 * sin(tiempo_aviso_rojo_restante * 22.0)
				_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_material_roca.albedo_color = Color(0.85 + 0.15 * pulso, 0.14 + 0.12 * pulso, 0.06, 1.0)
			if _malla != null:
				var sacudida_x: float = sin(tiempo_aviso_rojo_restante * 42.0) * 0.14
				var sacudida_z: float = cos(tiempo_aviso_rojo_restante * 37.0) * 0.14
				_malla.position = _pos_base_malla + Vector3(sacudida_x, 0.0, sacudida_z)

			if tiempo_aviso_rojo_restante <= 0.0:
				_restaurar_apariencia_roca()

	func esta_destruida() -> bool:
		return destruida

	func activar_aviso_temblor_rojo(duracion: float = 1.5) -> void:
		if destruida or duracion <= 0.0:
			return
		tiempo_aviso_rojo_restante = maxf(tiempo_aviso_rojo_restante, duracion)
		if _material_roca != null:
			_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_material_roca.albedo_color = Color(0.95, 0.18, 0.08, 1.0)
		AudioManager.reproducir_sfx_3d("env_volcano_platform_crack", global_position if is_inside_tree() else position)

	func destruir_plataforma() -> void:
		tiempo_reconstruccion_restante = TIEMPO_RECONSTRUCCION_PLATAFORMA_S
		tiempo_aviso_rojo_restante = 0.0
		if destruida:
			return

		destruida = true
		if _colision != null:
			_colision.disabled = true
			_colision.set_deferred("disabled", true)
		if _malla != null:
			_malla.position = _pos_base_malla
			_malla.visible = false
		AudioManager.reproducir_sfx_3d("env_volcano_platform_collapse", global_position if is_inside_tree() else position)

	func reconstruir_plataforma() -> void:
		destruida = false
		tiempo_reconstruccion_restante = 0.0
		tiempo_aviso_rojo_restante = 0.0
		if _colision != null:
			_colision.disabled = false
			_colision.set_deferred("disabled", false)
		if _malla != null:
			_malla.position = _pos_base_malla
			_malla.visible = true
		_restaurar_apariencia_roca()
		AudioManager.reproducir_sfx_3d("env_volcano_platform_rebuild", global_position if is_inside_tree() else position)

	@warning_ignore("unused_parameter")
	func recibir_dano(_cantidad: float, tipo_ataque: String = "normal", _atacante: Node = null) -> void:
		# Solo los colapsos explícitos del jefe destruyen la plataforma; ignora roces de armas del jugador
		if tipo_ataque == "colapso_jefe":
			destruir_plataforma()

	func _restaurar_apariencia_roca() -> void:
		tiempo_aviso_rojo_restante = 0.0
		if _malla != null:
			_malla.position = _pos_base_malla
		if _material_roca != null:
			_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			_material_roca.albedo_color = Color(0.24, 0.19, 0.18, 1.0)


class LavaGeyserHazard extends Node3D:
	var intervalo_erupcion: float = INTERVALO_ERUPCION_GEISER_S
	var duracion_aviso: float = DURACION_AVISO_GEISER_S
	var dano_erupcion: float = DANO_GEISER_LAVA
	var radio_erupcion: float = RADIO_GEISER_M

	var temporizador_ciclo: float = INTERVALO_ERUPCION_GEISER_S
	var en_aviso_burbujeo: bool = false
	var tiempo_columna_visible: float = 0.0

	var _malla_crater: MeshInstance3D = null
	var _malla_burbujeo: MeshInstance3D = null
	var _malla_columna: MeshInstance3D = null

	func _ready() -> void:
		_malla_crater = MeshInstance3D.new()
		_malla_crater.name = "GeyserVentMesh"
		var cil_crater: CylinderMesh = CylinderMesh.new()
		cil_crater.top_radius = 1.05
		cil_crater.bottom_radius = 1.45
		cil_crater.height = 0.28
		cil_crater.radial_segments = 10
		var mat_crater: StandardMaterial3D = StandardMaterial3D.new()
		mat_crater.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_crater.albedo_color = Color(0.18, 0.12, 0.11, 1.0)
		mat_crater.roughness = 0.95
		cil_crater.material = mat_crater
		_malla_crater.mesh = cil_crater
		_malla_crater.position = Vector3(0.0, 0.12, 0.0)
		add_child(_malla_crater)

		_malla_burbujeo = MeshInstance3D.new()
		_malla_burbujeo.name = "GeyserBubbleWarningMesh"
		var disco_aviso: CylinderMesh = CylinderMesh.new()
		disco_aviso.top_radius = radio_erupcion
		disco_aviso.bottom_radius = radio_erupcion
		disco_aviso.height = 0.08
		disco_aviso.radial_segments = 14
		var mat_aviso: StandardMaterial3D = StandardMaterial3D.new()
		mat_aviso.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_aviso.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_aviso.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_aviso.albedo_color = Color(1.0, 0.48, 0.08, 0.68)
		disco_aviso.material = mat_aviso
		_malla_burbujeo.mesh = disco_aviso
		_malla_burbujeo.position = Vector3(0.0, 0.06, 0.0)
		_malla_burbujeo.visible = false
		add_child(_malla_burbujeo)

		_malla_columna = MeshInstance3D.new()
		_malla_columna.name = "GeyserLavaColumnMesh"
		var cil_col: CylinderMesh = CylinderMesh.new()
		cil_col.top_radius = 0.85
		cil_col.bottom_radius = 1.35
		cil_col.height = 6.2
		cil_col.radial_segments = 10
		var mat_col: StandardMaterial3D = StandardMaterial3D.new()
		mat_col.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_col.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_col.albedo_color = Color(1.0, 0.34, 0.05, 1.0)
		cil_col.material = mat_col
		_malla_columna.mesh = cil_col
		_malla_columna.position = Vector3(0.0, 3.1, 0.0)
		_malla_columna.visible = false
		add_child(_malla_columna)

	func _physics_process(delta: float) -> void:
		if tiempo_columna_visible > 0.0:
			tiempo_columna_visible -= delta
			if tiempo_columna_visible <= 0.0 and _malla_columna != null:
				_malla_columna.visible = false

		temporizador_ciclo -= delta
		if not en_aviso_burbujeo and temporizador_ciclo <= duracion_aviso:
			en_aviso_burbujeo = true
			if _malla_burbujeo != null:
				_malla_burbujeo.visible = true
			AudioManager.reproducir_sfx_3d("env_volcano_geyser_warn", global_position, 0.0, 0.05, 44.0)

		if en_aviso_burbujeo and _malla_burbujeo != null:
			var escala_pulso: float = 0.92 + 0.14 * sin(temporizador_ciclo * 20.0)
			_malla_burbujeo.scale = Vector3(escala_pulso, 1.0, escala_pulso)

		if temporizador_ciclo <= 0.0:
			temporizador_ciclo = intervalo_erupcion
			en_aviso_burbujeo = false
			if _malla_burbujeo != null:
				_malla_burbujeo.visible = false
			ejecutar_erupcion_geiser()

	func ejecutar_erupcion_geiser() -> int:
		tiempo_columna_visible = 0.65
		if _malla_columna != null:
			_malla_columna.visible = true
		AudioManager.reproducir_sfx_3d("env_volcano_geyser_erupt", global_position, 0.5, 0.05, 44.0)

		var arbol: SceneTree = get_tree()
		if arbol == null:
			return 0

		ElementalProcessor.instanciar_efecto_explosion_3d(arbol, global_position, 3.8, "fuego")

		var alcanzados: int = 0
		var radio_sq: float = radio_erupcion * radio_erupcion

		for jugador: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
			if jugador is Node3D and is_instance_valid(jugador) and not jugador.is_queued_for_deletion():
				var jugador_3d: Node3D = jugador
				var dx_j: float = jugador_3d.global_position.x - global_position.x
				var dz_j: float = jugador_3d.global_position.z - global_position.z
				if (dx_j * dx_j + dz_j * dz_j) <= radio_sq and absf(jugador_3d.global_position.y - global_position.y) <= 3.5:
					if jugador_3d.has_method("recibir_dano"):
						jugador_3d.call("recibir_dano", dano_erupcion, true, self)
					if jugador_3d is CharacterBody3D:
						var cuerpo_j: CharacterBody3D = jugador_3d
						cuerpo_j.velocity.y = maxf(cuerpo_j.velocity.y, IMPULSO_VERTICAL_GEISER_JUGADOR)
					alcanzados += 1

		for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
				continue
			if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
				continue
			if nodo.has_method("es_inmune_a_lava") and bool(nodo.call("es_inmune_a_lava")):
				continue

			var enemigo_3d: Node3D = nodo
			var dx_e: float = enemigo_3d.global_position.x - global_position.x
			var dz_e: float = enemigo_3d.global_position.z - global_position.z
			if (dx_e * dx_e + dz_e * dz_e) <= radio_sq and absf(enemigo_3d.global_position.y - global_position.y) <= 3.5:
				if enemigo_3d.has_method("recibir_dano"):
					enemigo_3d.call("recibir_dano", dano_erupcion, "geiser_lava", self)
				if enemigo_3d is CharacterBody3D:
					var cuerpo_e: CharacterBody3D = enemigo_3d
					cuerpo_e.velocity.y = maxf(cuerpo_e.velocity.y, IMPULSO_VERTICAL_GEISER_ENEMIGO)
				alcanzados += 1

		return alcanzados


class VolcanoFallingMeteor extends Node3D:
	const ALTURA_INICIAL_ROCA_M: float = 16.0

	var duracion_alerta_total: float = DURACION_ALERTA_METEORITO_S
	var tiempo_alerta_restante: float = DURACION_ALERTA_METEORITO_S
	var dano_impacto: float = DANO_IMPACTO_METEORITO
	var radio_impacto: float = RADIO_IMPACTO_METEORITO_M
	var escena_nodo_mejora: PackedScene = null
	var contenedor_destino_mejora: Node = null
	var reubicar_si_maximo_alcanzado: bool = false

	var _impactado: bool = false
	var _malla_sombra_alerta: MeshInstance3D = null
	var _malla_roca_ardiente: MeshInstance3D = null

	func _ready() -> void:
		_malla_sombra_alerta = MeshInstance3D.new()
		_malla_sombra_alerta.name = "MeteorAlertCircleMesh"
		var disco: CylinderMesh = CylinderMesh.new()
		disco.top_radius = radio_impacto
		disco.bottom_radius = radio_impacto
		disco.height = 0.06
		disco.radial_segments = 18
		var mat_alerta: StandardMaterial3D = StandardMaterial3D.new()
		mat_alerta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_alerta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_alerta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_alerta.albedo_color = Color(1.0, 0.22, 0.06, 0.56)
		disco.material = mat_alerta
		_malla_sombra_alerta.mesh = disco
		_malla_sombra_alerta.position = Vector3(0.0, 0.05, 0.0)
		add_child(_malla_sombra_alerta)

		_malla_roca_ardiente = MeshInstance3D.new()
		_malla_roca_ardiente.name = "FallingMagmaRockMesh"
		var esfera_roca: SphereMesh = SphereMesh.new()
		esfera_roca.radius = 0.85
		esfera_roca.height = 1.70
		esfera_roca.radial_segments = 8
		esfera_roca.rings = 4
		var mat_roca: StandardMaterial3D = StandardMaterial3D.new()
		mat_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_roca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_roca.albedo_color = Color(1.0, 0.42, 0.10, 1.0)
		esfera_roca.material = mat_roca
		_malla_roca_ardiente.mesh = esfera_roca
		_malla_roca_ardiente.position = Vector3(0.0, ALTURA_INICIAL_ROCA_M, 0.0)
		add_child(_malla_roca_ardiente)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return

		tiempo_alerta_restante -= delta
		var ratio_altura: float = clampf(tiempo_alerta_restante / maxf(0.05, duracion_alerta_total), 0.0, 1.0)
		if _malla_roca_ardiente != null:
			_malla_roca_ardiente.position.y = ALTURA_INICIAL_ROCA_M * ratio_altura
			_malla_roca_ardiente.rotate_x(6.0 * delta)
			_malla_roca_ardiente.rotate_z(4.5 * delta)

		if tiempo_alerta_restante <= 0.0:
			impactar_meteorito()

	func impactar_meteorito() -> WeaponUpgradeNode:
		if _impactado:
			return null
		_impactado = true

		var punto_impacto: Vector3 = global_position
		var arbol: SceneTree = get_tree()
		var radio_sq: float = radio_impacto * radio_impacto

		if arbol != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(arbol, punto_impacto, 4.0, "meteorito")
			for jugador: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
				if jugador is Node3D and is_instance_valid(jugador) and not jugador.is_queued_for_deletion():
					var jugador_3d: Node3D = jugador
					if jugador_3d.global_position.distance_squared_to(punto_impacto) <= radio_sq:
						if jugador_3d.has_method("recibir_dano"):
							jugador_3d.call("recibir_dano", dano_impacto, true, self)

			for nodo_e: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
				if not (nodo_e is Node3D) or not is_instance_valid(nodo_e) or nodo_e.is_queued_for_deletion():
					continue
				if nodo_e.has_method("esta_muerto_enemigo") and bool(nodo_e.call("esta_muerto_enemigo")):
					continue
				if nodo_e.has_method("es_inmune_a_lava") and bool(nodo_e.call("es_inmune_a_lava")):
					continue
				var enemigo_3d: Node3D = nodo_e
				if enemigo_3d.global_position.distance_squared_to(punto_impacto) <= radio_sq:
					if enemigo_3d.has_method("recibir_dano"):
						enemigo_3d.call("recibir_dano", dano_impacto, "meteorito_volcan", self)

		var nodo_mejora_creado: WeaponUpgradeNode = null
		if _contar_nodos_material_arma_activos(arbol) < MAX_NODOS_MATERIAL_ARMA_ACTIVOS:
			var packed_mejora: PackedScene = escena_nodo_mejora
			if packed_mejora == null and ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
				var rec: Resource = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)
				if rec is PackedScene:
					packed_mejora = rec

			if packed_mejora != null:
				var inst_raw: Node = packed_mejora.instantiate()
				if inst_raw is WeaponUpgradeNode:
					var nodo_mat: WeaponUpgradeNode = inst_raw
					nodo_mat.tipo_nodo = "MATERIAL_ARMA"
					nodo_mat.bioma_visual = "Volcan"
					nodo_mat.reaparecer_habilitado = true
					nodo_mat.reaparecer_al_iniciar_ronda = true
					var padre_destino: Node = contenedor_destino_mejora
					if padre_destino == null or not is_instance_valid(padre_destino):
						padre_destino = get_parent()
					if padre_destino != null:
						padre_destino.add_child(nodo_mat)
						nodo_mat.global_position = punto_impacto
						nodo_mejora_creado = nodo_mat
		elif reubicar_si_maximo_alcanzado and arbol != null:
			for nodo_i: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
				if nodo_i is WeaponUpgradeNode and is_instance_valid(nodo_i) and not nodo_i.is_queued_for_deletion():
					var upg_existente: WeaponUpgradeNode = nodo_i as WeaponUpgradeNode
					if upg_existente.tipo_nodo == "MATERIAL_ARMA":
						upg_existente.global_position = punto_impacto
						if not upg_existente.esta_disponible():
							upg_existente.reaparecer_ahora()
							upg_existente.global_position = punto_impacto
						nodo_mejora_creado = upg_existente
						break

		AudioManager.reproducir_sfx_3d("env_volcano_meteor_impact", punto_impacto, 0.5, 0.05, 48.0)
		queue_free()
		return nodo_mejora_creado

	func _contar_nodos_material_arma_activos(arbol: SceneTree) -> int:
		if contenedor_destino_mejora != null and is_instance_valid(contenedor_destino_mejora):
			var activos_locales: int = 0
			for hijo: Node in contenedor_destino_mejora.get_children():
				if not is_instance_valid(hijo) or hijo.is_queued_for_deletion():
					continue
				if hijo is WeaponUpgradeNode:
					var upg_local: WeaponUpgradeNode = hijo as WeaponUpgradeNode
					if upg_local.tipo_nodo == "MATERIAL_ARMA" and not upg_local._recolectado:
						activos_locales += 1
			return activos_locales
		if arbol == null:
			return 0
		var activos: int = 0
		for nodo_i: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
			if not is_instance_valid(nodo_i) or nodo_i.is_queued_for_deletion():
				continue
			if nodo_i is WeaponUpgradeNode:
				var upg: WeaponUpgradeNode = nodo_i
				if upg.tipo_nodo == "MATERIAL_ARMA" and upg.bioma_visual == "Volcan" and not upg._recolectado:
					activos += 1
		return activos


@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true
@export var iniciar_oleadas_en_ready: bool = true

@onready var area_rio_lava: Area3D = $LavaRiverArea
@onready var plataforma_central: StaticBody3D = $CentralCorePlatform
@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_rocas_gigantes: Node3D = $GiantVolcanoRocksContainer
@onready var contenedor_plataformas_destructibles: Node3D = $DestructiblePlatformsContainer
@onready var contenedor_geiseres_lava: Node3D = $LavaGeysersContainer
@onready var contenedor_interactuables: Node3D = $InteractiveNodesContainer
@onready var contenedor_spawns_enemigos: Node3D = $VolcanoSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager

var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null
var emisor_ceniza_volcanica: CPUParticles3D = null
var ambiente_volcan_activo: String = "Caldera Incandescente"
var plataformas_destructibles: Array[PlataformaRocaDestructible] = []
var geiseres_activos: Array[LavaGeyserHazard] = []

var temporizador_meteoritos: float = INTERVALO_CAIDA_METEORITO_S
var _temporizador_oleada_geiseres: float = 5.5
var _cooldown_lava_jugador: float = 0.0
var _escena_nodo_mejora: PackedScene = null


func obtener_ambiente_volcan_activo() -> String:
	return ambiente_volcan_activo


func _ready() -> void:
	if not GameManager.partida_en_curso:
		var clase_elegida: String = GameManager.clase_actual if not GameManager.clase_actual.is_empty() else "Caballero"
		GameManager.iniciar_nueva_incursion(clase_elegida, "Volcan", "Extremo")

	if not GameManager.tiene_snapshot_instante_pendiente() and GameManager.semilla_mapa_actual == 0:
		randomize()
		GameManager.semilla_mapa_actual = abs(int(Time.get_ticks_usec()) ^ randi()) + 1

	_limpiar_geometria_estatica_heredada()
	_inicializar_mapa_procedural_volcan()
	_inicializar_atmosfera_ignea_volcan()
	if _map_builder != null:
		_aplicar_atmosfera_volcan_segun_variante(_map_builder.obtener_ambiente_volcan())
	if ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
		var rec_mejora: Resource = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)
		if rec_mejora is PackedScene:
			_escena_nodo_mejora = rec_mejora

	_inicializar_plataformas_destructibles()
	_inicializar_geiseres_lava()
	_configurar_nodos_recursos_y_pedestales_volcan()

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
	AudioManager.reproducir_musica("bgm_volcano")


func _instanciar_interfaz_fase7() -> void:
	# Instancia HUD.tscn, TabStatusPanel.tscn, PauseMenu.tscn y DeathVictoryScreen.tscn (antes del jugador para recibir su estado inicial).
	UIKit.instanciar_interfaz_combate(self)


func _physics_process(delta: float) -> void:
	if _cooldown_lava_jugador > 0.0:
		_cooldown_lava_jugador = maxf(0.0, _cooldown_lava_jugador - delta)

	_procesar_mar_de_lava(delta)
	_procesar_erupciones_geiseres_cercanos(delta)
	_procesar_lluvia_meteoritos_volcanicos(delta)
	_actualizar_seguimiento_ceniza_volcanica()


func _inicializar_atmosfera_ignea_volcan() -> void:
	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		for h: Node in get_children():
			if h is WorldEnvironment:
				world_env = h as WorldEnvironment
				break
	if world_env != null:
		var env: Environment = world_env.environment
		if env == null:
			env = Environment.new()
			world_env.environment = env
		env.ambient_light_color = Color(0.95, 0.38, 0.18, 1.0)
		env.ambient_light_energy = 0.85
		env.fog_enabled = true
		env.fog_light_color = Color(0.28, 0.08, 0.05, 1.0)
		env.fog_density = 0.0085

	if emisor_ceniza_volcanica != null and is_instance_valid(emisor_ceniza_volcanica):
		return

	emisor_ceniza_volcanica = CPUParticles3D.new()
	emisor_ceniza_volcanica.name = "VolcanoEmbersAshVFX"
	emisor_ceniza_volcanica.amount = 120
	emisor_ceniza_volcanica.lifetime = 3.2
	emisor_ceniza_volcanica.preprocess = 1.2
	emisor_ceniza_volcanica.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emisor_ceniza_volcanica.emission_box_extents = Vector3(28.0, 6.0, 28.0)
	emisor_ceniza_volcanica.direction = Vector3(0.0, 1.0, 0.0)
	emisor_ceniza_volcanica.spread = 32.0
	emisor_ceniza_volcanica.gravity = Vector3(0.4, 2.2, -0.3)
	emisor_ceniza_volcanica.initial_velocity_min = 0.8
	emisor_ceniza_volcanica.initial_velocity_max = 2.4

	var mat_chispa: StandardMaterial3D = StandardMaterial3D.new()
	mat_chispa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_chispa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_chispa.albedo_color = Color(1.0, 0.45, 0.08, 1.0)

	var malla_chispa: BoxMesh = BoxMesh.new()
	malla_chispa.size = Vector3(0.08, 0.08, 0.08)
	malla_chispa.material = mat_chispa
	emisor_ceniza_volcanica.mesh = malla_chispa
	emisor_ceniza_volcanica.position = Vector3(0.0, 2.5, 0.0)
	emisor_ceniza_volcanica.emitting = true
	add_child(emisor_ceniza_volcanica)


func _aplicar_atmosfera_volcan_segun_variante(nombre_ambiente: String) -> void:
	var perfil: Dictionary = ProceduralMapBuilder.obtener_perfil_ambiente_volcan(nombre_ambiente)
	ambiente_volcan_activo = str(perfil.get("nombre", "Caldera Incandescente"))

	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		for h: Node in get_children():
			if h is WorldEnvironment:
				world_env = h as WorldEnvironment
				break
	if world_env != null:
		var env_res: Environment = world_env.environment.duplicate() as Environment if world_env.environment != null else Environment.new()
		var cielo_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
		cielo_mat.sky_top_color = perfil.get("sky_top_color", Color(0.16, 0.05, 0.05, 1.0)) as Color
		cielo_mat.sky_horizon_color = perfil.get("sky_horizon_color", Color(0.68, 0.24, 0.08, 1.0)) as Color
		cielo_mat.ground_bottom_color = (perfil.get("roca_oscura", Color(0.11, 0.09, 0.10, 1.0)) as Color).darkened(0.25)
		cielo_mat.ground_horizon_color = perfil.get("fog_color", Color(0.36, 0.13, 0.07, 1.0)) as Color
		var cielo_res: Sky = Sky.new()
		cielo_res.sky_material = cielo_mat
		env_res.background_mode = Environment.BG_SKY
		env_res.sky = cielo_res
		env_res.background_color = perfil.get("bg_color", Color(0.28, 0.09, 0.06, 1.0)) as Color
		env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env_res.ambient_light_color = perfil.get("ambient_color", Color(0.92, 0.44, 0.22, 1.0)) as Color
		env_res.ambient_light_energy = float(perfil.get("ambient_energy", 0.78))
		env_res.fog_enabled = true
		env_res.fog_light_color = perfil.get("fog_color", Color(0.36, 0.13, 0.07, 1.0)) as Color
		env_res.fog_density = minf(0.009, float(perfil.get("fog_density", 0.0055)))
		world_env.environment = env_res

	var luz_dir: DirectionalLight3D = get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if luz_dir == null:
		for h_l: Node in get_children():
			if h_l is DirectionalLight3D:
				luz_dir = h_l as DirectionalLight3D
				break
	if luz_dir != null:
		luz_dir.light_color = perfil.get("light_color", Color(1.0, 0.78, 0.56, 1.0)) as Color
		luz_dir.light_energy = float(perfil.get("light_energy", 1.12))

	if emisor_ceniza_volcanica != null and is_instance_valid(emisor_ceniza_volcanica):
		var grav_v: Vector3 = perfil.get("ash_gravity", Vector3(0.45, 2.2, -0.35)) as Vector3
		emisor_ceniza_volcanica.amount = int(perfil.get("ash_amount", 150))
		emisor_ceniza_volcanica.gravity = grav_v
		emisor_ceniza_volcanica.direction = Vector3(-0.25, -1.0, 0.15).normalized() if grav_v.y < 0.0 else Vector3(0.0, 1.0, 0.0)
		emisor_ceniza_volcanica.initial_velocity_min = float(perfil.get("ash_vel_min", 0.9))
		emisor_ceniza_volcanica.initial_velocity_max = float(perfil.get("ash_vel_max", 2.6))
		if emisor_ceniza_volcanica.mesh is PrimitiveMesh:
			var pm_ash: PrimitiveMesh = emisor_ceniza_volcanica.mesh as PrimitiveMesh
			if pm_ash.material is StandardMaterial3D:
				var mat_ash: StandardMaterial3D = pm_ash.material as StandardMaterial3D
				mat_ash.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				mat_ash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat_ash.albedo_color = perfil.get("ash_color", Color(1.0, 0.54, 0.12, 1.0)) as Color
		emisor_ceniza_volcanica.emitting = true


func _actualizar_seguimiento_ceniza_volcanica() -> void:
	if emisor_ceniza_volcanica == null or not is_instance_valid(emisor_ceniza_volcanica):
		return
	if jugador_instanciado != null and is_instance_valid(jugador_instanciado):
		emisor_ceniza_volcanica.global_position = Vector3(
			jugador_instanciado.global_position.x,
			2.5,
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
			jugador_instanciado.position = Vector3(0.0, 0.2, 6.5)

	add_child(jugador_instanciado)

	if not restaurando_snapshot:
		if punto_spawn_jugador != null:
			jugador_instanciado.global_transform = punto_spawn_jugador.global_transform
		else:
			jugador_instanciado.global_position = Vector3(0.0, 0.2, 6.5)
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
		if nodo_match == null and tipo_buscado == "MATERIAL_ARMA":
			var rec_escena: Resource = _escena_nodo_mejora
			if rec_escena == null and ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
				rec_escena = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)
			var nuevo_m: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
			nuevo_m.tipo_nodo = "MATERIAL_ARMA"
			nuevo_m.bioma_visual = "Volcan"
			nuevo_m.reaparecer_habilitado = true
			nuevo_m.reaparecer_al_iniciar_ronda = true
			contenedor_interactuables.add_child(nuevo_m)
			nodo_match = nuevo_m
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

	var puntos_volcan: Array[Node3D] = []
	if contenedor_spawns_enemigos != null:
		for hijo: Node in contenedor_spawns_enemigos.get_children():
			if hijo is Node3D:
				var marcador_3d: Node3D = hijo
				puntos_volcan.append(marcador_3d)

	wave_manager.bioma_nivel = "Volcan"
	wave_manager.posicion_altar = POSICION_ALTAR_VOLCAN
	if not puntos_volcan.is_empty():
		wave_manager.puntos_spawn = puntos_volcan

	if iniciar_oleadas_en_ready:
		var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
		if GameManager.tiene_snapshot_instante_pendiente() and snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
			wave_manager.restaurar_estado_oleada_exacto((snap_oleada_raw as Dictionary).duplicate(true))
		elif not wave_manager.iniciar_automaticamente:
			var ronda_objetivo: int = clampi(GameManager.ronda_actual, 1, WaveManager.TOTAL_RONDAS_INCURSION)
			wave_manager.call_deferred("iniciar_ronda", ronda_objetivo)


# ============================================================================
# 1. RÍO / MAR DE LAVA BASAL (15 DMG + REBOTE 8.5 AL JUGADOR / 80 DPS ENEMIGOS)
# ============================================================================

func _procesar_mar_de_lava(delta: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var cuerpos_en_area: Array[Node3D] = []
	if area_rio_lava != null and is_instance_valid(area_rio_lava) and area_rio_lava.monitoring:
		cuerpos_en_area.append_array(area_rio_lava.get_overlapping_bodies())

	for grupo_lava: StringName in [&"lava_hazards", &"lava_hazard"]:
		for nodo_lava: Node in arbol.get_nodes_in_group(grupo_lava):
			if nodo_lava is Area3D and is_instance_valid(nodo_lava) and not nodo_lava.is_queued_for_deletion():
				var area_l: Area3D = nodo_lava as Area3D
				if area_l.monitoring:
					for b: Node3D in area_l.get_overlapping_bodies():
						if not cuerpos_en_area.has(b):
							cuerpos_en_area.append(b)

	var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if jugador is Node3D and is_instance_valid(jugador):
		var jugador_3d: Node3D = jugador
		var toca_lava_jugador: bool = cuerpos_en_area.has(jugador_3d) or jugador_3d.global_position.y <= UMBRAL_ALTURA_CONTACTO_LAVA_Y
		if toca_lava_jugador and _cooldown_lava_jugador <= 0.0:
			aplicar_contacto_lava_entidad(jugador_3d, delta)

	for nodo_e: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if not (nodo_e is Node3D) or not is_instance_valid(nodo_e) or nodo_e.is_queued_for_deletion():
			continue
		var enemigo_3d: Node3D = nodo_e
		var toca_lava_enemigo: bool = cuerpos_en_area.has(enemigo_3d) or enemigo_3d.global_position.y <= UMBRAL_ALTURA_CONTACTO_LAVA_Y
		if toca_lava_enemigo:
			aplicar_contacto_lava_entidad(enemigo_3d, delta)


func aplicar_contacto_lava_entidad(entidad: Node3D, delta: float = 0.016) -> bool:
	if entidad == null or not is_instance_valid(entidad):
		return false

	if entidad.is_in_group(SignalBus.GRUPO_PLAYER):
		_cooldown_lava_jugador = COOLDOWN_CONTACTO_LAVA_JUGADOR_S
		if entidad.has_method("recibir_dano"):
			entidad.call("recibir_dano", DANO_LAVA_JUGADOR, false, self)
		if entidad is CharacterBody3D:
			var cuerpo_jugador: CharacterBody3D = entidad
			cuerpo_jugador.velocity.y = maxf(cuerpo_jugador.velocity.y, REBOTE_VERTICAL_LAVA_JUGADOR)
			if _map_builder != null and is_instance_valid(_map_builder):
				var punto_isla: Vector3 = _map_builder.obtener_punto_en_isla_volcan_mas_cercana(entidad.global_position)
				var dir_rescate_xz: Vector2 = Vector2(
					punto_isla.x - entidad.global_position.x,
					punto_isla.z - entidad.global_position.z
				)
				if dir_rescate_xz.length_squared() > 0.25:
					var dir_norm: Vector2 = dir_rescate_xz.normalized()
					cuerpo_jugador.velocity.x = dir_norm.x * 4.5
					cuerpo_jugador.velocity.z = dir_norm.y * 4.5
		AudioManager.reproducir_sfx_3d("env_volcano_lava_sizzle", entidad.global_position, 0.0, 0.40)
		return true

	if entidad.is_in_group(SignalBus.GRUPO_ENEMIES):
		if entidad.has_method("esta_muerto_enemigo") and bool(entidad.call("esta_muerto_enemigo")):
			return false
		if entidad.has_method("es_inmune_a_lava") and bool(entidad.call("es_inmune_a_lava")):
			return false
		var id_enemigo: String = str(entidad.get("enemy_id"))
		if entidad.has_method("recibir_dano"):
			entidad.call("recibir_dano", DPS_LAVA_ENEMIGO_NO_RESISTENTE * maxf(0.001, delta), "lava_ambiental", self if is_inside_tree() else null)
		if id_enemigo == "esqueletos_reanimados" and entidad is CharacterBody3D and entidad.global_position.y < -0.15:
			var cb_esq: CharacterBody3D = entidad as CharacterBody3D
			cb_esq.velocity.y = maxf(cb_esq.velocity.y, 6.4)
		AudioManager.reproducir_sfx_3d("env_volcano_lava_sizzle", entidad.global_position, -2.0, 0.40)
		return true

	return false


# ============================================================================
# 2. PLATAFORMAS DE ROCA DESTRUCTIBLES Y 10 GÉISERES DE LAVA EN LA CUADRÍCULA 3x3
# ============================================================================

func _inicializar_plataformas_destructibles() -> void:
	plataformas_destructibles.clear()
	if contenedor_plataformas_destructibles == null:
		return

	for hijo: Node in contenedor_plataformas_destructibles.get_children():
		if hijo is StaticBody3D:
			if not (hijo is PlataformaRocaDestructible):
				hijo.set_script(PlataformaRocaDestructible)
			if hijo is PlataformaRocaDestructible:
				var plat: PlataformaRocaDestructible = hijo
				plat.inicializar_plataforma()
				plataformas_destructibles.append(plat)


func _inicializar_geiseres_lava() -> void:
	geiseres_activos.clear()
	if contenedor_geiseres_lava == null:
		contenedor_geiseres_lava = Node3D.new()
		contenedor_geiseres_lava.name = "LavaGeysersContainer"
		add_child(contenedor_geiseres_lava)

	var indice: int = 0
	for marcador: Node in contenedor_geiseres_lava.get_children():
		if marcador is LavaGeyserHazard:
			var existente: LavaGeyserHazard = marcador
			geiseres_activos.append(existente)
			indice += 1
			continue
		if marcador is Node3D:
			var punto_3d: Node3D = marcador
			var geiser: LavaGeyserHazard = LavaGeyserHazard.new()
			geiser.name = "ActiveGeyserHazard_%02d" % (indice + 1)
			geiser.temporizador_ciclo = INTERVALO_ERUPCION_GEISER_S - float(indice % 4) * 1.15
			punto_3d.add_child(geiser)
			geiseres_activos.append(geiser)
			indice += 1

	# Registrar bocas de géiser repartidas en la cuadrícula 3x3 generadas por ProceduralMapBuilder (10 bocas)
	if _map_builder != null:
		var coords_proc: Array[Vector3] = _map_builder.obtener_puntos_geiseres_volcan()
		for pos_g: Vector3 in coords_proc:
			if geiseres_activos.size() >= 10:
				break
			var nodo_boca: Node3D = Node3D.new()
			nodo_boca.name = "GridGeyserPoint_%02d" % (geiseres_activos.size() + 1)
			nodo_boca.position = pos_g
			contenedor_geiseres_lava.add_child(nodo_boca)

			var geiser_proc: LavaGeyserHazard = LavaGeyserHazard.new()
			geiser_proc.name = "ActiveGeyserHazard_%02d" % (geiseres_activos.size() + 1)
			geiser_proc.intervalo_erupcion = randf_range(4.5, 7.0)
			geiser_proc.duracion_aviso = DURACION_AVISO_GEISER_S
			geiser_proc.dano_erupcion = DANO_GEISER_LAVA
			geiser_proc.radio_erupcion = 3.8
			geiser_proc.temporizador_ciclo = randf_range(4.5, 7.0)
			nodo_boca.add_child(geiser_proc)
			geiseres_activos.append(geiser_proc)


func _procesar_erupciones_geiseres_cercanos(delta: float) -> void:
	if geiseres_activos.is_empty():
		return

	_temporizador_oleada_geiseres -= delta
	if _temporizador_oleada_geiseres > 0.0:
		return

	_temporizador_oleada_geiseres = randf_range(4.5, 7.0)
	var pos_ref: Vector3 = Vector3.ZERO
	var arbol: SceneTree = get_tree()
	if arbol != null:
		var jug: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
		if jug is Node3D and is_instance_valid(jug):
			pos_ref = (jug as Node3D).global_position

	var ordenados: Array[LavaGeyserHazard] = []
	for g: LavaGeyserHazard in geiseres_activos:
		if g != null and is_instance_valid(g) and not g.is_queued_for_deletion():
			ordenados.append(g)

	ordenados.sort_custom(func(a: LavaGeyserHazard, b: LavaGeyserHazard) -> bool:
		return a.global_position.distance_squared_to(pos_ref) < b.global_position.distance_squared_to(pos_ref)
	)

	var cantidad_activar: int = mini(randi_range(2, 3), ordenados.size())
	for i: int in range(cantidad_activar):
		var geiser_cercano: LavaGeyserHazard = ordenados[i]
		if geiser_cercano.temporizador_ciclo > DURACION_AVISO_GEISER_S:
			geiser_cercano.temporizador_ciclo = DURACION_AVISO_GEISER_S


# ============================================================================
# 3. CAÍDA CONSTANTE DE METEORITOS / MAGMA (6.5 S - 9.5 S, 30 DMG + MATERIAL_ARMA)
# ============================================================================

func _procesar_lluvia_meteoritos_volcanicos(delta: float) -> void:
	if wave_manager != null and not wave_manager.esta_ronda_en_progreso():
		return

	temporizador_meteoritos -= delta
	if temporizador_meteoritos <= 0.0:
		temporizador_meteoritos = randf_range(6.5, 9.5)
		generar_meteorito_volcanico()


func generar_meteorito_volcanico(posicion_forzada: Vector3 = Vector3.INF) -> VolcanoFallingMeteor:
	var es_forzado: bool = posicion_forzada.is_finite()
	var destino_caida: Vector3 = posicion_forzada
	if not es_forzado:
		destino_caida = _elegir_punto_aleatorio_en_plataformas()

	var meteorito: VolcanoFallingMeteor = VolcanoFallingMeteor.new()
	meteorito.duracion_alerta_total = DURACION_ALERTA_METEORITO_S if es_forzado else 1.3
	meteorito.tiempo_alerta_restante = meteorito.duracion_alerta_total
	meteorito.dano_impacto = DANO_IMPACTO_METEORITO
	meteorito.radio_impacto = RADIO_IMPACTO_METEORITO_M if es_forzado else 3.6
	meteorito.reubicar_si_maximo_alcanzado = not es_forzado
	meteorito.escena_nodo_mejora = _escena_nodo_mejora
	meteorito.contenedor_destino_mejora = contenedor_interactuables if contenedor_interactuables != null else self

	add_child(meteorito)
	meteorito.global_position = destino_caida
	return meteorito


func contar_materiales_arma_activos() -> int:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return 0

	var cantidad: int = 0
	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
		if not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo is WeaponUpgradeNode:
			var upg: WeaponUpgradeNode = nodo
			if upg.tipo_nodo == "MATERIAL_ARMA" and not upg._recolectado:
				cantidad += 1
	return cantidad


func _elegir_punto_aleatorio_en_plataformas() -> Vector3:
	var pos_base: Vector3 = Vector3.ZERO
	var arbol: SceneTree = get_tree()
	if arbol != null:
		var jug: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
		if jug is Node3D and is_instance_valid(jug):
			pos_base = (jug as Node3D).global_position

	if _map_builder != null and is_instance_valid(_map_builder):
		for _intento_m: int in range(28):
			var ang_m: float = randf() * TAU
			var dist_m: float = randf_range(6.0, 22.0)
			var mx: float = clampf(pos_base.x + cos(ang_m) * dist_m, -46.0, 46.0)
			var mz: float = clampf(pos_base.z + sin(ang_m) * dist_m, -46.0, 46.0)
			if _map_builder.es_punto_en_roca_seca_volcan(Vector2(mx, mz), 1.4):
				return Vector3(mx, 0.0, mz)
		var punto_cercano: Vector3 = _map_builder.obtener_punto_spawn_en_isla_cercana(pos_base, 6.0, 24.0)
		return Vector3(punto_cercano.x, 0.0, punto_cercano.z)

	var angulo: float = randf() * TAU
	var distancia: float = randf_range(6.0, 22.0)
	var px: float = clampf(pos_base.x + cos(angulo) * distancia, -46.0, 46.0)
	var pz: float = clampf(pos_base.z + sin(angulo) * distancia, -46.0, 46.0)
	return Vector3(px, 0.0, pz)


# ============================================================================
# 4. INICIALIZACIÓN PROCEDURAL 3x3 DEL VOLCÁN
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
		if hijo.name == "DestructiblePlatformsContainer" or hijo.name == "LavaGeysersContainer" or hijo.name == "LavaRiverArea":
			if hijo.name == "LavaRiverArea":
				var malla_lava_legado: Node = hijo.get_node_or_null("LavaSurfaceMesh")
				if malla_lava_legado is Node3D:
					(malla_lava_legado as Node3D).visible = false
			continue
		var nom: String = hijo.name.to_lower()
		if nom.contains("terrain") or nom.contains("ground") or nom.contains("suelo") \
			or nom.contains("hills") or nom.contains("ruins") or nom.contains("trees") \
			or nom.contains("volcano") or nom.contains("caldera") or nom.contains("crater") \
			or nom.contains("wall") or nom.contains("muro") or nom.contains("lava_floor") \
			or nom.contains("geometry") or nom.contains("estatico") or nom.contains("decoracion") \
			or hijo is StaticBody3D or hijo is CSGShape3D:
			if hijo is PlataformaRocaDestructible or hijo is LavaGeyserHazard:
				continue
			nodos_a_eliminar.append(hijo)

	for n: Node in nodos_a_eliminar:
		if n is Node3D:
			(n as Node3D).visible = false
		for c: Node in n.find_children("*", "CollisionShape3D", true, false):
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = true
		n.queue_free()


func _inicializar_mapa_procedural_volcan() -> void:
	if map_builder == null:
		map_builder = ProceduralMapBuilder.new()
		map_builder.name = "ProceduralMapBuilder"
		add_child(map_builder)
	_map_builder = map_builder
	_map_builder.generar_mapa_procedural("Volcan", GameManager.semilla_mapa_actual)

	# Sincronizar marcadores de spawn de enemigos con coordenadas secas sobre basalto
	if contenedor_spawns_enemigos != null:
		var spawns_secos: Array[Vector3] = _map_builder.obtener_puntos_spawn_enemigos()
		if not spawns_secos.is_empty():
			var idx_sp: int = 0
			for h_sp: Node in contenedor_spawns_enemigos.get_children():
				if h_sp is Node3D:
					(h_sp as Node3D).position = spawns_secos[idx_sp % spawns_secos.size()]
					idx_sp += 1


func obtener_punto_aleatorio_recurso_mapa() -> Vector3:
	if _map_builder != null:
		return _map_builder.obtener_punto_aleatorio_transitable(9.0)
	return Vector3(randf_range(-24.0, 24.0), 0.0, randf_range(-24.0, 24.0))


func _configurar_nodos_recursos_y_pedestales_volcan() -> void:
	if contenedor_interactuables == null:
		contenedor_interactuables = Node3D.new()
		contenedor_interactuables.name = "InteractiveNodesContainer"
		add_child(contenedor_interactuables)

	var bayas_existentes: int = 0
	var materiales_existentes: int = 0
	var pedestales_existentes: int = 0

	for hijo: Node in contenedor_interactuables.get_children():
		if hijo is WeaponUpgradeNode:
			var w_node: WeaponUpgradeNode = hijo as WeaponUpgradeNode
			w_node.bioma_visual = "Volcan"
			w_node.reaparecer_habilitado = true
			w_node.reaparecer_al_iniciar_ronda = true
			w_node.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")
			match w_node.tipo_nodo:
				"BAYA_CURATIVA":
					bayas_existentes += 1
					if _map_builder != null and not _map_builder.es_punto_en_roca_seca_volcan(Vector2(w_node.position.x, w_node.position.z), 1.0):
						w_node.position = obtener_punto_aleatorio_recurso_mapa()
					if not w_node.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
						w_node.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)
				"MATERIAL_ARMA":
					materiales_existentes += 1
					if _map_builder != null and not _map_builder.es_punto_en_roca_seca_volcan(Vector2(w_node.position.x, w_node.position.z), 1.0):
						w_node.position = obtener_punto_aleatorio_recurso_mapa()
				"PEDESTAL_ARMA":
					if pedestales_existentes == 0:
						pedestales_existentes += 1
						w_node.proveedor_posicion_aleatoria = Callable()
						w_node.position = Vector3(0.0, 0.0, -7.5)
					else:
						w_node.queue_free()
			if is_instance_valid(w_node) and not w_node.is_queued_for_deletion():
				w_node._actualizar_apariencia_segun_tipo()

	var rec_escena: Resource = _escena_nodo_mejora
	if rec_escena == null and ResourceLoader.exists(RUTA_NODO_MEJORA_ARMA):
		rec_escena = ResourceLoader.load(RUTA_NODO_MEJORA_ARMA)

	# Completar hasta 8 bayas
	while bayas_existentes < 8:
		bayas_existentes += 1
		var nb: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		nb.name = "HealthBerry_Volcano_%02d" % bayas_existentes
		nb.tipo_nodo = "BAYA_CURATIVA"
		nb.bioma_visual = "Volcan"
		nb.reaparecer_habilitado = true
		nb.reaparecer_al_iniciar_ronda = true
		nb.proveedor_posicion_aleatoria = Callable(self, "obtener_punto_aleatorio_recurso_mapa")
		contenedor_interactuables.add_child(nb)
		nb.position = obtener_punto_aleatorio_recurso_mapa()
		if not nb.is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
			nb.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)

	# En Volcán los materiales de arma son generados por impacto de meteoritos periódicos (hasta MAX_NODOS_MATERIAL_ARMA_ACTIVOS)
	# 1 único pedestal fijo en la plaza central
	while pedestales_existentes < 1:
		pedestales_existentes += 1
		var np: WeaponUpgradeNode = (rec_escena as PackedScene).instantiate() if rec_escena is PackedScene else WeaponUpgradeNode.new()
		np.name = "WeaponPedestal_Volcano_%02d" % pedestales_existentes
		np.tipo_nodo = "PEDESTAL_ARMA"
		np.bioma_visual = "Volcan"
		np.reaparecer_habilitado = true
		np.reaparecer_al_iniciar_ronda = true
		np.proveedor_posicion_aleatoria = Callable()
		contenedor_interactuables.add_child(np)
		np.position = Vector3(0.0, 0.0, -7.5)
		np._actualizar_apariencia_segun_tipo()
		np._asegurar_arma_pedestal()
