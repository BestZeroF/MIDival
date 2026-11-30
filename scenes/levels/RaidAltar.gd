class_name RaidAltar
extends StaticBody3D
## Altar místico de incursión (Rondas 2, 5 y 8): otorga arma de clase, hechizo aleatorio o sustento especial del Bárbaro.

@warning_ignore("unused_signal")
signal opciones_generadas(opciones: Array[Dictionary])
@warning_ignore("unused_signal")
signal recompensa_reclamada(opcion_aplicada: Dictionary)

@export var ronda_origen: int = 2
@export var auto_aplicar_sin_ui: bool = true
@export var indice_por_defecto_sin_ui: int = 0

@onready var colision_altar: CollisionShape3D = $CollisionShape3D
@onready var orbe_mistico: MeshInstance3D = $MysticOrb

var opciones_disponibles: Array[Dictionary] = []
var _reclamado: bool = false
var _jugador_ultimo: Node = null
var _tiempo_animacion: float = 0.0
var _altura_base_orbe: float = 1.62
var _estructura_visual_altar: Node3D = null
var _anillo_runico_pivot: Node3D = null
var _displays_orbitantes: Node3D = null
var _haz_guia_altar: MeshInstance3D = null
var _mat_haz_guia: StandardMaterial3D = null
var _particulas_altar: CPUParticles3D = null
var _etiqueta_altar_3d: Label3D = null


func _ready() -> void:
	if not is_in_group(SignalBus.GRUPO_INTERACTABLES):
		add_to_group(SignalBus.GRUPO_INTERACTABLES)
	if orbe_mistico != null:
		_altura_base_orbe = orbe_mistico.position.y
	_construir_visual_altar_mejorado()
	generar_opciones_recompensa()


func _process(delta: float) -> void:
	if _reclamado:
		return
	_tiempo_animacion += delta
	if orbe_mistico != null:
		orbe_mistico.position.y = _altura_base_orbe + sin(_tiempo_animacion * 2.6) * 0.08
		orbe_mistico.rotate_y(1.8 * delta)
	if _anillo_runico_pivot != null and is_instance_valid(_anillo_runico_pivot):
		_anillo_runico_pivot.rotate_y(1.35 * delta)
		_anillo_runico_pivot.rotation.x = sin(_tiempo_animacion * 1.4) * 0.14
	if _displays_orbitantes != null and is_instance_valid(_displays_orbitantes):
		_displays_orbitantes.rotate_y(-0.95 * delta)
		_displays_orbitantes.position.y = _altura_base_orbe + 0.06 + cos(_tiempo_animacion * 2.1) * 0.06
	if _mat_haz_guia != null:
		var pulso_a: float = 0.16 + 0.09 * (0.5 + 0.5 * sin(_tiempo_animacion * 2.4))
		_mat_haz_guia.albedo_color = Color(1.0, 0.85, 0.35, pulso_a)


func _construir_visual_altar_mejorado() -> void:
	if _estructura_visual_altar != null and is_instance_valid(_estructura_visual_altar):
		return

	var base_antigua: Node3D = get_node_or_null("PedestalBase") as Node3D
	if base_antigua != null:
		base_antigua.visible = false
	var col_antigua: Node3D = get_node_or_null("PedestalColumn") as Node3D
	if col_antigua != null:
		col_antigua.visible = false

	_estructura_visual_altar = Node3D.new()
	_estructura_visual_altar.name = "AltarVisualStructure"
	add_child(_estructura_visual_altar)

	var mat_piedra: StandardMaterial3D = StandardMaterial3D.new()
	mat_piedra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_piedra.albedo_color = Color(0.36, 0.35, 0.42, 1.0)
	mat_piedra.roughness = 0.88

	var mat_piedra_osc: StandardMaterial3D = StandardMaterial3D.new()
	mat_piedra_osc.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_piedra_osc.albedo_color = Color(0.22, 0.21, 0.28, 1.0)
	mat_piedra_osc.roughness = 0.90

	var mat_bronce: StandardMaterial3D = StandardMaterial3D.new()
	mat_bronce.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_bronce.albedo_color = Color(0.88, 0.70, 0.24, 1.0)
	mat_bronce.roughness = 0.32
	mat_bronce.metallic = 0.78

	var mat_brasero: StandardMaterial3D = StandardMaterial3D.new()
	mat_brasero.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_brasero.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_brasero.albedo_color = Color(1.0, 0.66, 0.18, 1.0)

	var mat_runa: StandardMaterial3D = StandardMaterial3D.new()
	mat_runa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_runa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_runa.albedo_color = Color(1.0, 0.86, 0.32, 1.0)

	# 1. Basamento octogonal escalonado con molduras de bronce/oro
	var step_base: MeshInstance3D = MeshInstance3D.new()
	step_base.name = "AltarStepBase"
	var cyl_base: CylinderMesh = CylinderMesh.new()
	cyl_base.radial_segments = 8
	cyl_base.top_radius = 1.48
	cyl_base.bottom_radius = 1.66
	cyl_base.height = 0.22
	cyl_base.material = mat_piedra_osc
	step_base.mesh = cyl_base
	step_base.position = Vector3(0.0, 0.11, 0.0)
	_estructura_visual_altar.add_child(step_base)

	var trim_base: MeshInstance3D = MeshInstance3D.new()
	trim_base.name = "AltarStepBaseTrim"
	var cyl_tb: CylinderMesh = CylinderMesh.new()
	cyl_tb.radial_segments = 8
	cyl_tb.top_radius = 1.50
	cyl_tb.bottom_radius = 1.54
	cyl_tb.height = 0.045
	cyl_tb.material = mat_bronce
	trim_base.mesh = cyl_tb
	trim_base.position = Vector3(0.0, 0.22, 0.0)
	_estructura_visual_altar.add_child(trim_base)

	var step_mid: MeshInstance3D = MeshInstance3D.new()
	step_mid.name = "AltarStepMid"
	var cyl_mid: CylinderMesh = CylinderMesh.new()
	cyl_mid.radial_segments = 8
	cyl_mid.top_radius = 1.08
	cyl_mid.bottom_radius = 1.24
	cyl_mid.height = 0.22
	cyl_mid.material = mat_piedra
	step_mid.mesh = cyl_mid
	step_mid.position = Vector3(0.0, 0.33, 0.0)
	_estructura_visual_altar.add_child(step_mid)

	var trim_mid: MeshInstance3D = MeshInstance3D.new()
	trim_mid.name = "AltarStepMidTrim"
	var cyl_tm: CylinderMesh = CylinderMesh.new()
	cyl_tm.radial_segments = 8
	cyl_tm.top_radius = 1.10
	cyl_tm.bottom_radius = 1.14
	cyl_tm.height = 0.045
	cyl_tm.material = mat_bronce
	trim_mid.mesh = cyl_tm
	trim_mid.position = Vector3(0.0, 0.44, 0.0)
	_estructura_visual_altar.add_child(trim_mid)

	# 2. 4 Pilares rúnicos con braseros en las esquinas
	var malla_pilar: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.28, 0.28, 0.20, 0.20, 1.06)
	var malla_capitel: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.22, 0.22, 0.32, 0.32, 0.14)
	for i_p: int in range(4):
		var ang_p: float = deg_to_rad(45.0 + float(i_p) * 90.0)
		var pilar_root: Node3D = Node3D.new()
		pilar_root.name = "AltarPillar_%d" % i_p
		pilar_root.position = Vector3(cos(ang_p) * 1.18, 0.22, sin(ang_p) * 1.18)
		pilar_root.rotation.y = -ang_p
		_estructura_visual_altar.add_child(pilar_root)

		LowPolyModelFactory.agregar_malla_custom(pilar_root, "PillarShaft", malla_pilar, Vector3(0.0, 0.53, 0.0), Vector3.ZERO, mat_piedra)
		LowPolyModelFactory.agregar_malla_custom(pilar_root, "PillarCapital", malla_capitel, Vector3(0.0, 1.12, 0.0), Vector3.ZERO, mat_bronce)

		var brasero: MeshInstance3D = MeshInstance3D.new()
		brasero.name = "BrazierBowl"
		var cyl_br: CylinderMesh = CylinderMesh.new()
		cyl_br.radial_segments = 6
		cyl_br.top_radius = 0.16
		cyl_br.bottom_radius = 0.10
		cyl_br.height = 0.10
		cyl_br.material = mat_piedra_osc
		brasero.mesh = cyl_br
		brasero.position = Vector3(0.0, 1.24, 0.0)
		pilar_root.add_child(brasero)

		var llama: MeshInstance3D = MeshInstance3D.new()
		llama.name = "AltarBrazierFlame_%d" % i_p
		var pm_llama: PrismMesh = PrismMesh.new()
		pm_llama.size = Vector3(0.18, 0.28, 0.18)
		pm_llama.material = mat_brasero
		llama.mesh = pm_llama
		llama.position = Vector3(0.0, 1.38, 0.0)
		pilar_root.add_child(llama)

	# 3. Mesa sacra trapezoidal y arco posterior en 2 columnas inclinadas
	var malla_mesa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.84, 0.72, 1.04, 0.86, 0.74)
	LowPolyModelFactory.agregar_malla_custom(_estructura_visual_altar, "AltarStoneTable", malla_mesa, Vector3(0.0, 0.81, 0.0), Vector3.ZERO, mat_piedra)
	var malla_tapa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.08, 0.90, 1.00, 0.82, 0.08)
	LowPolyModelFactory.agregar_malla_custom(_estructura_visual_altar, "AltarTableTrim", malla_tapa, Vector3(0.0, 1.20, 0.0), Vector3.ZERO, mat_bronce)

	var arco_root: Node3D = Node3D.new()
	arco_root.name = "AltarRuneArch"
	arco_root.position = Vector3(0.0, 0.44, -0.58)
	_estructura_visual_altar.add_child(arco_root)

	var malla_col_arco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.28, 0.28, 0.18, 0.22, 1.88)
	LowPolyModelFactory.agregar_malla_custom(arco_root, "ArchColumnL", malla_col_arco, Vector3(-0.74, 0.94, 0.0), Vector3(0.0, 0.0, -14.0), mat_piedra_osc)
	LowPolyModelFactory.agregar_malla_custom(arco_root, "ArchColumnR", malla_col_arco, Vector3(0.74, 0.94, 0.0), Vector3(0.0, 0.0, 14.0), mat_piedra_osc)
	var malla_clave: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.32, 0.26, 0.48, 0.30, 0.34)
	LowPolyModelFactory.agregar_malla_custom(arco_root, "ArchKeystone", malla_clave, Vector3(0.0, 1.96, 0.0), Vector3.ZERO, mat_bronce)

	# 4. Anillo rúnico facetado en rotación (8 segmentos prismáticos, sin TorusMesh)
	_anillo_runico_pivot = Node3D.new()
	_anillo_runico_pivot.name = "AltarRuneRingPivot"
	_anillo_runico_pivot.position = Vector3(0.0, _altura_base_orbe, 0.0)
	_estructura_visual_altar.add_child(_anillo_runico_pivot)

	for i_r: int in range(8):
		var ang_r: float = float(i_r) * (TAU / 8.0)
		var seg: MeshInstance3D = MeshInstance3D.new()
		seg.name = "AltarRuneSeg_%d" % i_r
		var pm_r: PrismMesh = PrismMesh.new()
		pm_r.size = Vector3(0.22, 0.08, 0.07)
		pm_r.material = mat_runa if (i_r % 2 == 0) else mat_bronce
		seg.mesh = pm_r
		seg.position = Vector3(cos(ang_r) * 0.64, 0.0, sin(ang_r) * 0.64)
		seg.rotation = Vector3(0.0, -ang_r + PI * 0.5, 0.0)
		_anillo_runico_pivot.add_child(seg)

	# 5. Representación diegética de Arma + Grimorio arcano orbitando
	_displays_orbitantes = Node3D.new()
	_displays_orbitantes.name = "AltarOrbitingDisplays"
	_displays_orbitantes.position = Vector3(0.0, _altura_base_orbe + 0.06, 0.0)
	_estructura_visual_altar.add_child(_displays_orbitantes)

	var icono_arma_pivot: Node3D = Node3D.new()
	icono_arma_pivot.name = "AltarFloatingWeaponIcon"
	icono_arma_pivot.position = Vector3(-0.78, 0.0, 0.0)
	icono_arma_pivot.rotation_degrees = Vector3(0.0, 0.0, -24.0)
	_displays_orbitantes.add_child(icono_arma_pivot)
	var arma_mini: Node3D = LowPolyModelFactory.construir_arma_detallada("espada_escudo_inicial")
	arma_mini.scale = Vector3.ONE * 0.45
	arma_mini.position = Vector3(0.0, -0.20, 0.0)
	icono_arma_pivot.add_child(arma_mini)

	var icono_hechizo_pivot: Node3D = Node3D.new()
	icono_hechizo_pivot.name = "AltarFloatingSpellIcon"
	icono_hechizo_pivot.position = Vector3(0.78, 0.0, 0.0)
	icono_hechizo_pivot.rotation_degrees = Vector3(12.0, -22.0, 14.0)
	_displays_orbitantes.add_child(icono_hechizo_pivot)
	var grimorio_mini: Node3D = LowPolyModelFactory.construir_arma_detallada("libro_magico")
	grimorio_mini.scale = Vector3.ONE * 0.48
	grimorio_mini.position = Vector3(0.0, -0.10, 0.0)
	icono_hechizo_pivot.add_child(grimorio_mini)

	# 6. Haz guía vertical visible desde cualquier celda del mapa 108x108 m
	_haz_guia_altar = MeshInstance3D.new()
	_haz_guia_altar.name = "AltarBeaconBeam"
	_haz_guia_altar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cyl_haz: CylinderMesh = CylinderMesh.new()
	cyl_haz.radial_segments = 10
	cyl_haz.top_radius = 0.42
	cyl_haz.bottom_radius = 0.48
	cyl_haz.height = 14.0
	_mat_haz_guia = StandardMaterial3D.new()
	_mat_haz_guia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_mat_haz_guia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_haz_guia.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_haz_guia.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_haz_guia.albedo_color = Color(1.0, 0.85, 0.35, 0.20)
	cyl_haz.material = _mat_haz_guia
	_haz_guia_altar.mesh = cyl_haz
	_haz_guia_altar.position = Vector3(0.0, 7.2, 0.0)
	_estructura_visual_altar.add_child(_haz_guia_altar)

	# 7. Partículas ascendentes doradas/cian
	_particulas_altar = CPUParticles3D.new()
	_particulas_altar.name = "AltarAscendParticles"
	_particulas_altar.amount = 14
	_particulas_altar.lifetime = 1.4
	_particulas_altar.local_coords = true
	_particulas_altar.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_particulas_altar.emission_ring_radius = 0.92
	_particulas_altar.emission_ring_inner_radius = 0.32
	_particulas_altar.emission_ring_height = 0.20
	_particulas_altar.direction = Vector3(0.0, 1.0, 0.0)
	_particulas_altar.spread = 16.0
	_particulas_altar.initial_velocity_min = 0.90
	_particulas_altar.initial_velocity_max = 1.65
	_particulas_altar.gravity = Vector3(0.0, 0.40, 0.0)
	var mesh_chispa: BoxMesh = BoxMesh.new()
	mesh_chispa.size = Vector3(0.075, 0.075, 0.075)
	var mat_chispa: StandardMaterial3D = StandardMaterial3D.new()
	mat_chispa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_chispa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_chispa.albedo_color = Color(0.88, 0.94, 1.0, 1.0)
	mesh_chispa.material = mat_chispa
	_particulas_altar.mesh = mesh_chispa
	_particulas_altar.position = Vector3(0.0, 0.65, 0.0)
	_particulas_altar.emitting = true
	_estructura_visual_altar.add_child(_particulas_altar)

	# 8. Etiqueta 3D del altar
	_etiqueta_altar_3d = Label3D.new()
	_etiqueta_altar_3d.name = "AltarPromptLabel3D"
	_etiqueta_altar_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_etiqueta_altar_3d.no_depth_test = true
	_etiqueta_altar_3d.font_size = 26
	_etiqueta_altar_3d.outline_size = 8
	_etiqueta_altar_3d.outline_modulate = Color.BLACK
	_etiqueta_altar_3d.text = "[E] ALTAR DE INCURSIÓN\nElige Arma o Hechizo"
	_etiqueta_altar_3d.modulate = UIKit.COLOR_ORO
	_etiqueta_altar_3d.position = Vector3(0.0, 2.65, 0.0)
	_estructura_visual_altar.add_child(_etiqueta_altar_3d)


func interactuar(jugador: Node) -> void:
	if _reclamado:
		return

	_jugador_ultimo = jugador
	if opciones_disponibles.is_empty():
		generar_opciones_recompensa()

	AudioManager.reproducir_sfx_3d("sfx_altar_open", global_position)
	opciones_generadas.emit(opciones_disponibles)

	# Si aún no hay un selector de HUD suscrito a opciones_generadas, resuelve de inmediato
	if auto_aplicar_sin_ui and opciones_generadas.get_connections().is_empty():
		aplicar_recompensa_seleccionada(indice_por_defecto_sin_ui, jugador)


func generar_opciones_recompensa() -> Array[Dictionary]:
	opciones_disponibles.clear()
	var clase: String = GameManager.clase_actual

	var id_principal: String = GameManager.arma_principal_equipada.id if GameManager.arma_principal_equipada != null else ""
	var id_secundaria: String = GameManager.arma_secundaria_equipada.id if GameManager.arma_secundaria_equipada != null else ""

	# 1. Opción de desbloquear/equipar un arma obtenible de la clase actual aún no equipada
	var catalogo_clase: Array[String] = CombatDatabase.obtener_armas_por_clase(clase)
	var armas_no_equipadas: Array[String] = []
	for id_arma: String in catalogo_clase:
		if clase == "Hechicero":
			if id_arma != id_principal:
				armas_no_equipadas.append(id_arma)
		else:
			if id_arma != id_principal and id_arma != id_secundaria:
				armas_no_equipadas.append(id_arma)

	if not armas_no_equipadas.is_empty():
		var idx_arma: int = GameManager.rng_progresion.randi() % armas_no_equipadas.size()
		var id_arma_elegida: String = armas_no_equipadas[idx_arma]
		var vista_arma: WeaponData = CombatDatabase.crear_arma(id_arma_elegida)
		var slot_arma: String = "Principal" if clase == "Hechicero" else vista_arma.slot
		opciones_disponibles.append({
			"tipo": "arma",
			"id": id_arma_elegida,
			"slot": slot_arma,
			"titulo": "Equipar arma: %s" % vista_arma.nombre,
			"descripcion": "Equipa %s (Daño base %.0f, Slot %s)." % [vista_arma.nombre, vista_arma.dano_base, slot_arma],
		})
	elif clase == "Barbaro":
		opciones_disponibles.append(_crear_opcion_sustento_barbaro())

	# 2. Segunda opción: nuevo hechizo aleatorio (Caballero/Hechicero) o sustento + mejora directa (Bárbaro)
	if clase == "Barbaro":
		opciones_disponibles.append(_crear_opcion_sustento_barbaro())
	else:
		var todos_hechizos: Array[String] = CombatDatabase.obtener_todos_ids_hechizos()
		var hechizos_pendientes: Array[String] = []
		for id_h: String in todos_hechizos:
			if not GameManager.hechizos_obtenidos.has(id_h):
				hechizos_pendientes.append(id_h)

		if not hechizos_pendientes.is_empty():
			var idx_h: int = GameManager.rng_progresion.randi() % hechizos_pendientes.size()
			var id_hechizo_elegido: String = hechizos_pendientes[idx_h]
			var datos_hechizo: SpellData = CombatDatabase.obtener_hechizo(id_hechizo_elegido)
			opciones_disponibles.append({
				"tipo": "hechizo",
				"id": id_hechizo_elegido,
				"titulo": "Aprender hechizo: %s" % datos_hechizo.nombre,
				"descripcion": datos_hechizo.descripcion,
			})
		else:
			opciones_disponibles.append({
				"tipo": "sustento_magico",
				"mejora": "mana",
				"titulo": "Bendición arcana (+100% Salud y +25 Maná máx.)",
				"descripcion": "Restaura el 100% de la salud y aumenta el Maná máximo en +25.",
			})

	return opciones_disponibles


func aplicar_recompensa_seleccionada(indice_opcion: int, jugador: Node = null) -> void:
	if _reclamado:
		return
	if opciones_disponibles.is_empty():
		generar_opciones_recompensa()
	if opciones_disponibles.is_empty():
		return

	_reclamado = true
	var nodo_jugador: Node = jugador if jugador != null else _jugador_ultimo
	if nodo_jugador == null and get_tree() != null:
		nodo_jugador = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER)

	var idx: int = clampi(indice_opcion, 0, opciones_disponibles.size() - 1)
	var opcion: Dictionary = opciones_disponibles[idx]
	var tipo_recompensa: String = str(opcion.get("tipo", ""))

	match tipo_recompensa:
		"arma":
			var id_arma: String = str(opcion.get("id", ""))
			if not id_arma.is_empty():
				var nueva_arma: WeaponData = CombatDatabase.crear_arma(id_arma)
				if GameManager.clase_actual == "Hechicero":
					nueva_arma.slot = "Principal"
					var arma_previa: WeaponData = GameManager.arma_principal_equipada
					if arma_previa != null:
						nueva_arma.nivel = maxi(nueva_arma.nivel, arma_previa.nivel)
						nueva_arma.bonus_dano_pct = maxi(nueva_arma.bonus_dano_pct, arma_previa.bonus_dano_pct)
						nueva_arma.bonus_velocidad_pct = maxi(nueva_arma.bonus_velocidad_pct, arma_previa.bonus_velocidad_pct)
						for elemento: String in arma_previa.efectos_elementales.keys():
							var stacks_previos: int = int(arma_previa.efectos_elementales[elemento])
							var stacks_nuevos: int = int(nueva_arma.efectos_elementales.get(elemento, 0))
							nueva_arma.efectos_elementales[elemento] = maxi(stacks_nuevos, stacks_previos)
				GameManager.equipar_arma_nueva(nueva_arma)
		"hechizo":
			var id_hechizo: String = str(opcion.get("id", ""))
			if not id_hechizo.is_empty():
				GameManager.aprender_hechizo(id_hechizo)
		"barbaro_sustento":
			_aplicar_sustento_barbaro(str(opcion.get("mejora", "vida")), nodo_jugador)
		"sustento_magico":
			_aplicar_sustento_magico(nodo_jugador)

	if colision_altar != null:
		colision_altar.set_deferred("disabled", true)
	if _particulas_altar != null and is_instance_valid(_particulas_altar):
		_particulas_altar.emitting = false
	if _haz_guia_altar != null and is_instance_valid(_haz_guia_altar):
		_haz_guia_altar.visible = false
	if _etiqueta_altar_3d != null and is_instance_valid(_etiqueta_altar_3d):
		_etiqueta_altar_3d.visible = false

	AudioManager.reproducir_sfx_3d("sfx_altar_reward", global_position)
	recompensa_reclamada.emit(opcion)
	queue_free()


func _crear_opcion_sustento_barbaro() -> Dictionary:
	var posibles: Array[Dictionary] = [
		{
			"mejora": "vida",
			"titulo": "Furia Vital: 100% Vida +20 HP máx.",
			"descripcion": "Restaura el 100% de la salud y otorga +20 de Vida máxima.",
		},
		{
			"mejora": "energia",
			"titulo": "Vigor Salvaje: 100% Vida +20 Energía máx.",
			"descripcion": "Restaura el 100% de la salud y otorga +20 de Energía máxima.",
		},
		{
			"mejora": "duracion_berserker",
			"titulo": "Sangre Hirviente: 100% Vida +2.5 s Berserker",
			"descripcion": "Restaura el 100% de la salud y extiende +2.5 s el Modo Berserker.",
		},
	]
	var elegida: Dictionary = posibles[GameManager.rng_progresion.randi() % posibles.size()]
	return {
		"tipo": "barbaro_sustento",
		"mejora": str(elegida.get("mejora", "vida")),
		"titulo": str(elegida.get("titulo", "")),
		"descripcion": str(elegida.get("descripcion", "")),
	}


func _aplicar_sustento_barbaro(tipo_mejora: String, nodo_jugador: Node) -> void:
	match tipo_mejora:
		"vida":
			var nueva_vida_max: float = float(GameManager.estadisticas_jugador.get("vida_max", 150.0)) + 20.0
			GameManager.estadisticas_jugador["vida_max"] = nueva_vida_max
			if nodo_jugador != null:
				nodo_jugador.set("salud_max", nueva_vida_max)
		"energia":
			var nueva_energia_max: float = float(GameManager.estadisticas_jugador.get("energia_max", 100.0)) + 20.0
			GameManager.estadisticas_jugador["energia_max"] = nueva_energia_max
			if nodo_jugador != null:
				nodo_jugador.set("energia_max", nueva_energia_max)
				if nodo_jugador.has_method("modificar_energia"):
					nodo_jugador.call("modificar_energia", 20.0)
		"duracion_berserker":
			var extra_actual: float = float(GameManager.estadisticas_jugador.get("duracion_berserker_extra", 0.0))
			GameManager.estadisticas_jugador["duracion_berserker_extra"] = extra_actual + 2.5

	if nodo_jugador != null and nodo_jugador.has_method("modificar_salud"):
		var max_hp_actual: float = float(GameManager.estadisticas_jugador.get("vida_max", 150.0))
		nodo_jugador.call("modificar_salud", max_hp_actual)


func _aplicar_sustento_magico(nodo_jugador: Node) -> void:
	var nuevo_mana_max: float = float(GameManager.estadisticas_jugador.get("mana_max", 100.0)) + 25.0
	GameManager.estadisticas_jugador["mana_max"] = nuevo_mana_max
	if nodo_jugador != null:
		nodo_jugador.set("recurso_especial_max", nuevo_mana_max)
		if nodo_jugador.has_method("modificar_recurso_especial"):
			nodo_jugador.call("modificar_recurso_especial", 25.0)
		if nodo_jugador.has_method("modificar_salud"):
			var max_hp: float = float(GameManager.estadisticas_jugador.get("vida_max", 100.0))
			nodo_jugador.call("modificar_salud", max_hp)
