class_name MuseumPodium
extends StaticBody3D
## Podio 3D interactuable del Museo de Partidas: diferencia visualmente Victoria (oro, luz cálida y pose triunfal) y Derrota (grietas, luz sombría y estatua pétrea arrodillada) exhibiendo la clase y el arsenal final.

@warning_ignore("unused_signal")
signal proximidad_jugador_cambiada(podio: MuseumPodium, jugador_cerca: bool)

const COLOR_HAZ_VICTORIA: Color = Color(1.0, 0.85, 0.30, 0.22)
const COLOR_HAZ_DERROTA: Color = Color(0.35, 0.45, 0.85, 0.14)
const COLOR_PIEDRA_ESTATUA_DERROTA: Color = Color(0.48, 0.48, 0.52, 1.0)

const COLORES_CLASE_VIVOS: Dictionary = {
	"Caballero": Color(0.62, 0.74, 0.90, 1.0),
	"Barbaro": Color(0.82, 0.22, 0.18, 1.0),
	"Hechicero": Color(0.54, 0.24, 0.88, 1.0),
}

const COLORES_ELEMENTALES: Dictionary = {
	"fuego": Color(1.0, 0.42, 0.10, 0.42),
	"veneno": Color(0.28, 0.92, 0.32, 0.42),
	"electricidad": Color(0.30, 0.78, 1.0, 0.42),
	"sangrado": Color(0.88, 0.12, 0.18, 0.42),
}

@onready var area_proximidad: Area3D = $ProximityArea
@onready var visuales_podio: Node3D = $PodiumVisuals
@onready var malla_base_piedra: MeshInstance3D = $PodiumVisuals/StoneBaseMesh
@onready var adornos_oro_victoria: Node3D = $PodiumVisuals/VictoryGoldTrim
@onready var grietas_derrota: Node3D = $PodiumVisuals/DefeatCracksRoot
@onready var malla_haz_luz: MeshInstance3D = $PodiumVisuals/LightBeamMesh
@onready var pivote_maniqui: Node3D = $CharacterMannequinPivot
@onready var cuerpo_maniqui: Node3D = $CharacterMannequinPivot/MannequinBody
@onready var soporte_arma_principal: Node3D = $CharacterMannequinPivot/PrimaryWeaponMount
@onready var soporte_arma_secundaria: Node3D = $CharacterMannequinPivot/SecondaryWeaponMount
@onready var etiqueta_flotante: Label3D = $FloatingLabel3D

var datos_partida: Dictionary = {}
var es_victoria: bool = false
var jugador_en_proximidad: bool = false
var color_haz_actual: Color = COLOR_HAZ_DERROTA
var color_maniqui_actual: Color = COLOR_PIEDRA_ESTATUA_DERROTA
var elemento_predominante_principal: String = ""
var elemento_predominante_secundaria: String = ""

var _texto_resumen_base: String = ""
var _material_haz_instancia: StandardMaterial3D = null


func _ready() -> void:
	if not is_in_group(SignalBus.GRUPO_INTERACTABLES):
		add_to_group(SignalBus.GRUPO_INTERACTABLES)

	if area_proximidad != null:
		if not area_proximidad.body_entered.is_connected(_on_proximidad_body_entered):
			area_proximidad.body_entered.connect(_on_proximidad_body_entered)
		if not area_proximidad.body_exited.is_connected(_on_proximidad_body_exited):
			area_proximidad.body_exited.connect(_on_proximidad_body_exited)

	_asegurar_material_unico_haz()
	if not datos_partida.is_empty():
		_aplicar_estado_visual_completo()


func configurar_podio(datos: Dictionary) -> void:
	datos_partida = datos.duplicate(true)
	var resultado_texto: String = str(datos_partida.get("resultado", "DERROTA")).to_upper()
	es_victoria = (resultado_texto == "VICTORIA")

	if is_inside_tree() and cuerpo_maniqui != null:
		_aplicar_estado_visual_completo()


@warning_ignore("unused_parameter")
func interactuar(_jugador: Node = null) -> void:
	if datos_partida.is_empty():
		return
	AudioManager.reproducir_sfx_3d("sfx_museum_inspect", global_position)
	SignalBus.podio_museo_inspeccionado.emit(datos_partida.duplicate(true))


# ============================================================================
# CONSTRUCCIÓN VISUAL: DIFERENCIACIÓN VICTORIA / DERROTA, MANIQUÍ Y ARSENAL
# ============================================================================

func _aplicar_estado_visual_completo() -> void:
	_asegurar_material_unico_haz()

	var dict_personaje: Dictionary = _extraer_diccionario(datos_partida, "personaje")
	var clase_jugada: String = str(dict_personaje.get("clase", "Caballero"))
	if not COLORES_CLASE_VIVOS.has(clase_jugada):
		clase_jugada = "Caballero"

	if es_victoria:
		if adornos_oro_victoria != null:
			adornos_oro_victoria.visible = true
		if grietas_derrota != null:
			grietas_derrota.visible = false
		color_haz_actual = COLOR_HAZ_VICTORIA
		color_maniqui_actual = COLORES_CLASE_VIVOS[clase_jugada]
	else:
		if adornos_oro_victoria != null:
			adornos_oro_victoria.visible = false
		if grietas_derrota != null:
			grietas_derrota.visible = true
		color_haz_actual = COLOR_HAZ_DERROTA
		color_maniqui_actual = COLOR_PIEDRA_ESTATUA_DERROTA

	if _material_haz_instancia != null:
		_material_haz_instancia.albedo_color = color_haz_actual

	_mejorar_estetica_podio_3d()
	_construir_silueta_clase_maniqui(clase_jugada, es_victoria)

	var dict_equipamiento: Dictionary = _extraer_diccionario(datos_partida, "equipamiento")
	_construir_modelos_armas_en_maniqui(dict_equipamiento, es_victoria)
	_actualizar_texto_etiqueta_flotante()


func _mejorar_estetica_podio_3d() -> void:
	if visuales_podio == null:
		return

	var anterior: Node = visuales_podio.get_node_or_null("PodiumOrnamentRoot")
	if anterior != null:
		visuales_podio.remove_child(anterior)
		anterior.queue_free()

	var orn_root: Node3D = Node3D.new()
	orn_root.name = "PodiumOrnamentRoot"
	visuales_podio.add_child(orn_root)

	var mat_piedra_orn: StandardMaterial3D = _crear_material_podio(
		Color(0.32, 0.31, 0.36, 1.0) if es_victoria else Color(0.20, 0.20, 0.24, 1.0),
		0.90,
		0.05,
		false
	)
	var mat_oro_orn: StandardMaterial3D = _crear_material_podio(Color(0.95, 0.78, 0.24, 1.0), 0.30, 0.72, false)
	var mat_carmesi: StandardMaterial3D = _crear_material_podio(Color(0.58, 0.11, 0.13, 1.0), 0.85, 0.0, false)
	var mat_hierro: StandardMaterial3D = _crear_material_podio(Color(0.16, 0.17, 0.20, 1.0), 0.55, 0.65, false)

	# Molduras escalonadas trapezoidales facetadas alrededor de la basa (sin TorusMesh)
	var malla_zocalo: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.96, 1.96, 2.24, 2.24, 0.16)
	LowPolyModelFactory.agregar_malla_custom(
		orn_root,
		"SteppedPlinthBaseOct",
		malla_zocalo,
		Vector3(0.0, 0.08, 0.0),
		Vector3(0.0, 45.0, 0.0),
		mat_piedra_orn
	)

	var malla_capitel: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.78, 1.78, 1.62, 1.62, 0.14)
	LowPolyModelFactory.agregar_malla_custom(
		orn_root,
		"SteppedCapitalTrim",
		malla_capitel,
		Vector3(0.0, 1.14, 0.0),
		Vector3(0.0, 45.0, 0.0),
		mat_oro_orn if es_victoria else mat_piedra_orn
	)

	if es_victoria:
		# 4 contrafuertes dorados biselados en las diagonales del plinto
		var malla_pilastra: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.14, 0.20, 0.22, 0.30, 0.88)
		for idx_p: int in range(4):
			var ang_p: float = deg_to_rad(45.0 + float(idx_p) * 90.0)
			var pos_p: Vector3 = Vector3(cos(ang_p) * 0.96, 0.58, sin(ang_p) * 0.96)
			LowPolyModelFactory.agregar_malla_custom(
				orn_root,
				"VictoryCornerTrim_%d" % idx_p,
				malla_pilastra,
				pos_p,
				Vector3(0.0, -rad_to_deg(ang_p) + 90.0, 0.0),
				mat_oro_orn
			)

		# Emblema frontal con corona en relieve dorado
		var placa_corona: Node3D = Node3D.new()
		placa_corona.name = "VictoryCrownPlaqueRoot"
		placa_corona.position = Vector3(0.0, 0.66, -0.98)
		orn_root.add_child(placa_corona)

		var malla_escudo_placa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.06, 0.32, 0.06, 0.34)
		LowPolyModelFactory.agregar_malla_custom(
			placa_corona,
			"VictoryPlaqueBacking",
			malla_escudo_placa,
			Vector3.ZERO,
			Vector3.ZERO,
			mat_hierro
		)
		for idx_c: int in range(3):
			var off_cx: float = -0.11 + float(idx_c) * 0.11
			var alto_c: float = 0.16 if idx_c == 1 else 0.12
			var malla_pico: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.06, 0.03, 0.025, alto_c * 0.5, alto_c * 0.5)
			LowPolyModelFactory.agregar_malla_custom(
				placa_corona,
				"VictoryCrownProng_%d" % idx_c,
				malla_pico,
				Vector3(off_cx, 0.02, -0.04),
				Vector3.ZERO,
				mat_oro_orn
			)

		# Estandarte ceremonial trasero de victoria
		var malla_pano_vic: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.48, 0.03, 0.36, 0.03, 0.72)
		LowPolyModelFactory.agregar_malla_custom(
			orn_root,
			"VictoryRearBanner",
			malla_pano_vic,
			Vector3(0.0, 0.64, 0.96),
			Vector3.ZERO,
			mat_carmesi
		)

		# Partículas ascendentes doradas unshaded (amount = 8)
		var part_vic: CPUParticles3D = CPUParticles3D.new()
		part_vic.name = "PodiumVictoryParticles"
		part_vic.amount = 8
		part_vic.lifetime = 2.2
		part_vic.local_coords = true
		part_vic.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		part_vic.emission_box_extents = Vector3(0.72, 0.12, 0.72)
		part_vic.gravity = Vector3(0.0, 0.52, 0.0)
		part_vic.initial_velocity_min = 0.20
		part_vic.initial_velocity_max = 0.55
		part_vic.direction = Vector3(0.0, 1.0, 0.0)
		part_vic.spread = 18.0
		var box_pv: BoxMesh = BoxMesh.new()
		box_pv.size = Vector3(0.05, 0.05, 0.05)
		box_pv.material = _crear_material_podio(Color(1.0, 0.86, 0.28, 1.0), 0.2, 0.0, true)
		part_vic.mesh = box_pv
		part_vic.position = Vector3(0.0, 1.25, 0.0)
		orn_root.add_child(part_vic)
	else:
		# Fragmentos de piedra rota alrededor de la base oscura en derrota
		var posiciones_escombros: Array[Vector3] = [
			Vector3(-1.12, 0.09, -0.52),
			Vector3(1.16, 0.11, -0.34),
			Vector3(-0.78, 0.08, 0.96),
			Vector3(0.86, 0.10, 0.88),
			Vector3(0.18, 0.07, -1.18),
		]
		var rotaciones_escombros: Array[Vector3] = [
			Vector3(12.0, 24.0, -16.0),
			Vector3(-10.0, 68.0, 18.0),
			Vector3(18.0, -40.0, 10.0),
			Vector3(-14.0, 125.0, -12.0),
			Vector3(8.0, 14.0, 20.0),
		]
		var malla_escombro: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.18, 0.16, 0.30, 0.26, 0.18)
		for idx_e: int in range(posiciones_escombros.size()):
			LowPolyModelFactory.agregar_malla_custom(
				orn_root,
				"DefeatStoneRubble_%d" % idx_e,
				malla_escombro,
				posiciones_escombros[idx_e],
				rotaciones_escombros[idx_e],
				mat_piedra_orn
			)

		# Bruma/ceniza tenue azul-violeta ascendente unshaded (amount = 6)
		var part_der: CPUParticles3D = CPUParticles3D.new()
		part_der.name = "PodiumDefeatParticles"
		part_der.amount = 6
		part_der.lifetime = 2.6
		part_der.local_coords = true
		part_der.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		part_der.emission_box_extents = Vector3(0.70, 0.10, 0.70)
		part_der.gravity = Vector3(0.0, 0.24, 0.0)
		part_der.initial_velocity_min = 0.12
		part_der.initial_velocity_max = 0.34
		part_der.direction = Vector3(0.0, 1.0, 0.0)
		part_der.spread = 24.0
		var box_pd: BoxMesh = BoxMesh.new()
		box_pd.size = Vector3(0.055, 0.055, 0.055)
		var mat_ceniza: StandardMaterial3D = _crear_material_podio(Color(0.50, 0.56, 0.88, 0.72), 0.5, 0.0, true)
		mat_ceniza.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		box_pd.material = mat_ceniza
		part_der.mesh = box_pd
		part_der.position = Vector3(0.0, 1.22, 0.0)
		orn_root.add_child(part_der)


func _construir_silueta_clase_maniqui(clase_jugada: String, modo_triunfo: bool) -> void:
	if cuerpo_maniqui == null:
		return
	_limpiar_hijos(cuerpo_maniqui)

	var mat_principal: StandardMaterial3D = _crear_material_podio(
		color_maniqui_actual,
		0.45 if (modo_triunfo and clase_jugada == "Caballero") else 0.88,
		0.35 if (modo_triunfo and clase_jugada == "Caballero") else 0.0,
		false
	)

	var color_acento: Color = COLOR_PIEDRA_ESTATUA_DERROTA.darkened(0.14)
	if modo_triunfo:
		match clase_jugada:
			"Caballero":
				color_acento = Color(0.92, 0.78, 0.28, 1.0)
			"Barbaro":
				color_acento = Color(0.42, 0.26, 0.16, 1.0)
			"Hechicero":
				color_acento = Color(0.95, 0.80, 0.30, 1.0)
	var mat_acento: StandardMaterial3D = _crear_material_podio(color_acento, 0.75, 0.15 if modo_triunfo else 0.0, false)

	# Pose triunfal erguida vs pose arrodillada/abatida usando pivotes reales del rig
	if modo_triunfo:
		cuerpo_maniqui.position = Vector3.ZERO
		cuerpo_maniqui.rotation_degrees = Vector3.ZERO
	else:
		cuerpo_maniqui.position = Vector3(0.0, -0.24, 0.04)
		cuerpo_maniqui.rotation_degrees = Vector3.ZERO

	# Piernas
	for signo_x: float in [-1.0, 1.0]:
		var pierna: MeshInstance3D = MeshInstance3D.new()
		pierna.name = "LegMesh_%s" % ("L" if signo_x < 0.0 else "R")
		var caja_pierna: BoxMesh = BoxMesh.new()
		caja_pierna.size = Vector3(0.20, 0.62, 0.22)
		caja_pierna.material = mat_principal
		pierna.mesh = caja_pierna
		if modo_triunfo:
			pierna.position = Vector3(signo_x * 0.15, 0.31, 0.0)
		else:
			pierna.position = Vector3(signo_x * 0.16, 0.24, 0.12)
			pierna.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
		cuerpo_maniqui.add_child(pierna)

	# Torso según complexión de clase
	var torso: MeshInstance3D = MeshInstance3D.new()
	torso.name = "TorsoMesh"
	var caja_torso: BoxMesh = BoxMesh.new()
	if clase_jugada == "Barbaro":
		caja_torso.size = Vector3(0.62, 0.72, 0.36)
	elif clase_jugada == "Hechicero":
		caja_torso.size = Vector3(0.46, 0.74, 0.30)
	else:
		caja_torso.size = Vector3(0.54, 0.70, 0.32)
	caja_torso.material = mat_principal
	torso.mesh = caja_torso
	torso.position = Vector3(0.0, 0.96, 0.0)
	cuerpo_maniqui.add_child(torso)

	# Cabeza
	var cabeza: MeshInstance3D = MeshInstance3D.new()
	cabeza.name = "HeadMesh"
	var esfera_cab: SphereMesh = SphereMesh.new()
	esfera_cab.radius = 0.21
	esfera_cab.height = 0.42
	esfera_cab.radial_segments = 10
	esfera_cab.rings = 5
	esfera_cab.material = mat_principal
	cabeza.mesh = esfera_cab
	cabeza.position = Vector3(0.0, 1.52, 0.0)
	cuerpo_maniqui.add_child(cabeza)

	# Distintivo icónico de cada clase (Visera de yelmo / Cuernos bárbaros / Sombrero puntiagudo de mago)
	match clase_jugada:
		"Caballero":
			var visera: MeshInstance3D = MeshInstance3D.new()
			visera.name = "KnightVisorCrestMesh"
			var caja_visera: BoxMesh = BoxMesh.new()
			caja_visera.size = Vector3(0.32, 0.12, 0.26)
			caja_visera.material = mat_acento
			visera.mesh = caja_visera
			visera.position = Vector3(0.0, 1.54, -0.14)
			cuerpo_maniqui.add_child(visera)
		"Barbaro":
			for signo_c: float in [-1.0, 1.0]:
				var cuerno: MeshInstance3D = MeshInstance3D.new()
				cuerno.name = "BarbarianHorn_%s" % ("L" if signo_c < 0.0 else "R")
				var cono_c: CylinderMesh = CylinderMesh.new()
				cono_c.top_radius = 0.02
				cono_c.bottom_radius = 0.07
				cono_c.height = 0.30
				cono_c.radial_segments = 6
				cono_c.material = mat_acento
				cuerno.mesh = cono_c
				cuerno.position = Vector3(signo_c * 0.24, 1.66, -0.02)
				cuerno.rotation_degrees = Vector3(0.0, 0.0, signo_c * -35.0)
				cuerpo_maniqui.add_child(cuerno)
		"Hechicero":
			var sombrero: MeshInstance3D = MeshInstance3D.new()
			sombrero.name = "SorcererHatConeMesh"
			var cono_somb: CylinderMesh = CylinderMesh.new()
			cono_somb.top_radius = 0.02
			cono_somb.bottom_radius = 0.32
			cono_somb.height = 0.48
			cono_somb.radial_segments = 8
			cono_somb.material = mat_acento
			sombrero.mesh = cono_somb
			sombrero.position = Vector3(0.0, 1.88, 0.0)
			cuerpo_maniqui.add_child(sombrero)

	# Brazos: brazo derecho alzado en triunfo o caído en derrota
	var brazo_der: MeshInstance3D = MeshInstance3D.new()
	brazo_der.name = "RightArmMesh"
	var caja_brazo: BoxMesh = BoxMesh.new()
	caja_brazo.size = Vector3(0.16, 0.56, 0.16)
	caja_brazo.material = mat_principal
	brazo_der.mesh = caja_brazo
	if modo_triunfo:
		brazo_der.position = Vector3(0.38, 1.38, -0.10)
		brazo_der.rotation_degrees = Vector3(-145.0, 0.0, -14.0)
	else:
		brazo_der.position = Vector3(0.36, 0.92, -0.18)
		brazo_der.rotation_degrees = Vector3(-38.0, 0.0, -10.0)
	cuerpo_maniqui.add_child(brazo_der)

	var brazo_izq: MeshInstance3D = MeshInstance3D.new()
	brazo_izq.name = "LeftArmMesh"
	brazo_izq.mesh = caja_brazo
	brazo_izq.position = Vector3(-0.36, 1.00, 0.0)
	brazo_izq.rotation_degrees = Vector3(-18.0 if modo_triunfo else 24.0, 0.0, 12.0)
	cuerpo_maniqui.add_child(brazo_izq)

	var material_estatuaria: Material = null if modo_triunfo else _crear_material_podio(COLOR_PIEDRA_ESTATUA_DERROTA, 0.88, 0.0, false)
	var modelo_glb: Node3D = LowPolyModelFactory.construir_rig_heroe(clase_jugada, 1.72, material_estatuaria)
	if modelo_glb != null:
		for hijo: Node in cuerpo_maniqui.get_children():
			if hijo is Node3D:
				(hijo as Node3D).visible = false
		modelo_glb.name = "ClassGLBMannequin"
		var rot_der: Vector3 = Vector3(2.35, -0.15, -0.62) if modo_triunfo else Vector3(0.32, -0.12, -0.78)
		var rot_izq: Vector3 = Vector3(0.52, 0.30, 0.72) if modo_triunfo else Vector3(0.46, 0.14, 0.78)
		var pitch_torso: float = 0.06 if modo_triunfo else -0.34
		var twist_torso: float = -0.14 if modo_triunfo else 0.0
		LowPolyModelFactory.aplicar_pose_rig_heroe(modelo_glb, {
			"walk_phase": 0.0,
			"walk_amount": 0.0,
			"air_amount": 0.0,
			"slide_amount": 0.0,
			"breathe_phase": 0.0,
			"torso_twist": twist_torso,
			"torso_pitch": pitch_torso,
			"right_arm_rot": rot_der,
			"left_arm_rot": rot_izq,
			"bloqueo_amount": 0.0,
		})

		var piv_raw: Variant = modelo_glb.get_meta("rig_pivotes", null)
		if piv_raw is Dictionary:
			var piv: Dictionary = piv_raw as Dictionary
			var pelvis: Node3D = piv.get("pelvis", null) as Node3D
			var torso_piv: Node3D = piv.get("torso", null) as Node3D
			var head_piv: Node3D = piv.get("head", null) as Node3D
			var cape_piv: Node3D = piv.get("cape", null) as Node3D
			var leg_l_piv: Node3D = piv.get("leg_l", null) as Node3D
			var shin_l_piv: Node3D = piv.get("shin_l", null) as Node3D
			var leg_r_piv: Node3D = piv.get("leg_r", null) as Node3D
			var shin_r_piv: Node3D = piv.get("shin_r", null) as Node3D
			var arm_r_piv: Node3D = piv.get("arm_r", null) as Node3D
			var forearm_r_piv: Node3D = piv.get("forearm_r", null) as Node3D
			var arm_l_piv: Node3D = piv.get("arm_l", null) as Node3D
			var forearm_l_piv: Node3D = piv.get("forearm_l", null) as Node3D

			if modo_triunfo:
				if cape_piv != null:
					cape_piv.rotation = Vector3(-0.28, 0.0, 0.0)
				if leg_l_piv != null:
					leg_l_piv.rotation = Vector3(0.10, 0.0, -0.05)
				if leg_r_piv != null:
					leg_r_piv.rotation = Vector3(-0.10, 0.0, 0.05)
				if head_piv != null:
					head_piv.rotation = Vector3(0.05, 0.12, 0.0)
			else:
				# Postura arrodillada / abatida articulada en los pivotes reales del rig
				var pelvis_base_y: float = float(modelo_glb.get_meta("pelvis_base_y", 0.84))
				if pelvis != null:
					pelvis.position.y = pelvis_base_y * 0.70
					pelvis.rotation = Vector3(0.14, 0.0, 0.0)
				if leg_r_piv != null:
					leg_r_piv.rotation = Vector3(-0.35, 0.0, 0.05)
				if shin_r_piv != null:
					shin_r_piv.rotation = Vector3(-1.85, 0.0, 0.0)
				if leg_l_piv != null:
					leg_l_piv.rotation = Vector3(1.18, 0.0, -0.06)
				if shin_l_piv != null:
					shin_l_piv.rotation = Vector3(-1.35, 0.0, 0.0)
				if torso_piv != null:
					torso_piv.rotation = Vector3(-0.36, 0.0, 0.0)
				if head_piv != null:
					head_piv.rotation = Vector3(-0.55, 0.0, 0.0)
				if cape_piv != null:
					cape_piv.rotation = Vector3(0.18, 0.0, 0.0)
				if arm_r_piv != null:
					arm_r_piv.rotation = Vector3(0.26, -0.10, -0.18)
				if forearm_r_piv != null:
					forearm_r_piv.rotation = Vector3(0.32, 0.0, 0.0)
				if arm_l_piv != null:
					arm_l_piv.rotation = Vector3(0.42, 0.12, 0.16)
				if forearm_l_piv != null:
					forearm_l_piv.rotation = Vector3(0.45, 0.0, 0.0)

		modelo_glb.set_meta("maniqui_rot_der", rot_der)
		modelo_glb.set_meta("maniqui_rot_izq", rot_izq)
		modelo_glb.set_meta("maniqui_torso_pitch", pitch_torso)
		cuerpo_maniqui.add_child(modelo_glb)


func _construir_modelos_armas_en_maniqui(equipamiento: Dictionary, modo_triunfo: bool) -> void:
	var modelo_glb: Node3D = cuerpo_maniqui.get_node_or_null("ClassGLBMannequin") as Node3D if cuerpo_maniqui != null else null
	var tiene_glb: bool = modelo_glb != null and is_instance_valid(modelo_glb)
	var es_rig_articulado: bool = tiene_glb and bool(modelo_glb.get_meta("es_rig_articulado_heroe", false))
	var rot_der: Vector3 = Vector3(2.35, -0.15, -0.62) if modo_triunfo else Vector3(0.42, -0.12, -0.74)
	var rot_izq: Vector3 = Vector3(0.46, 0.28, 0.72) if modo_triunfo else Vector3(0.42, 0.12, 0.74)
	var pitch_torso: float = 0.06 if modo_triunfo else -0.14
	var tamano_glb: Vector3 = Vector3(1.68, 1.72, 0.50)

	if tiene_glb:
		var r_d_var: Variant = modelo_glb.get_meta("maniqui_rot_der", rot_der)
		if r_d_var is Vector3:
			rot_der = r_d_var
		var r_i_var: Variant = modelo_glb.get_meta("maniqui_rot_izq", rot_izq)
		if r_i_var is Vector3:
			rot_izq = r_i_var
		pitch_torso = float(modelo_glb.get_meta("maniqui_torso_pitch", pitch_torso))
		var tam_var: Variant = modelo_glb.get_meta("aabb_normalizado_size", tamano_glb)
		if tam_var is Vector3:
			tamano_glb = tam_var

	if soporte_arma_principal != null:
		_limpiar_hijos(soporte_arma_principal)
		var dict_primaria: Dictionary = _extraer_diccionario(equipamiento, "arma_principal")
		var id_p: String = str(dict_primaria.get("id", "")).strip_edges().to_lower()
		var trans_cuerpo: Transform3D = cuerpo_maniqui.transform if cuerpo_maniqui != null else Transform3D.IDENTITY

		if tiene_glb:
			var pos_mano_local_der: Vector3 = (
				LowPolyModelFactory.obtener_transform_mano_rig(modelo_glb, true).origin
				if es_rig_articulado
				else PlayerBase.calcular_posicion_mano_modelo_glb(true, rot_der, 0.0, pitch_torso, tamano_glb, 0.28 if id_p == "manos_agarre" else 0.0)
			)
			soporte_arma_principal.position = trans_cuerpo * pos_mano_local_der
			soporte_arma_principal.scale = Vector3.ONE * 0.74
			if modo_triunfo:
				soporte_arma_principal.rotation_degrees = Vector3(-18.0, -10.0, -10.0)
			else:
				soporte_arma_principal.rotation_degrees = Vector3(48.0, -6.0, 10.0)
		elif modo_triunfo:
			soporte_arma_principal.position = Vector3(0.46, 1.66, -0.18)
			soporte_arma_principal.rotation_degrees = Vector3(-25.0, 0.0, -10.0)
			soporte_arma_principal.scale = Vector3.ONE
		else:
			soporte_arma_principal.position = Vector3(0.40, 0.44, -0.32)
			soporte_arma_principal.rotation_degrees = Vector3(68.0, 0.0, 12.0)
			soporte_arma_principal.scale = Vector3.ONE

		elemento_predominante_principal = _construir_modelo_individual_arma(
			soporte_arma_principal,
			dict_primaria,
			modo_triunfo
		)

	if soporte_arma_secundaria != null:
		_limpiar_hijos(soporte_arma_secundaria)
		var dict_secundaria: Dictionary = _extraer_diccionario(equipamiento, "arma_secundaria")
		var dict_primaria_ref: Dictionary = _extraer_diccionario(equipamiento, "arma_principal")
		var id_p_ref: String = str(dict_primaria_ref.get("id", "")).strip_edges().to_lower()
		var dict_personaje_ref: Dictionary = _extraer_diccionario(datos_partida, "personaje")
		var clase_ref: String = str(dict_personaje_ref.get("clase", "Caballero"))
		if dict_secundaria.is_empty() and clase_ref == "Caballero" and id_p_ref in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]:
			var id_esc_def: String = "escudo_madera" if id_p_ref == "escudo_madera" else ("escudo_magico" if id_p_ref == "escudo_magico" else "espada_escudo_inicial")
			dict_secundaria = {"id": id_esc_def, "nombre": "Escudo"}
		var id_s: String = str(dict_secundaria.get("id", "")).strip_edges().to_lower()
		var trans_cuerpo_s: Transform3D = cuerpo_maniqui.transform if cuerpo_maniqui != null else Transform3D.IDENTITY

		if tiene_glb:
			var es_escudo_s: bool = id_s.contains("escudo")
			var off_izq: float = 0.45 if es_escudo_s else (0.28 if id_s == "manos_agarre" else 0.0)
			var pos_mano_local_izq: Vector3 = (
				LowPolyModelFactory.obtener_transform_mano_rig(modelo_glb, false).origin
				if es_rig_articulado
				else PlayerBase.calcular_posicion_mano_modelo_glb(false, rot_izq, 0.0, pitch_torso, tamano_glb, off_izq)
			)
			soporte_arma_secundaria.position = trans_cuerpo_s * pos_mano_local_izq
			soporte_arma_secundaria.scale = Vector3.ONE * 0.74
			if es_escudo_s:
				soporte_arma_secundaria.rotation_degrees = Vector3(-8.0, 52.0, -8.0) if modo_triunfo else Vector3(24.0, 42.0, -8.0)
			else:
				soporte_arma_secundaria.rotation_degrees = Vector3(-56.0, 12.0, -8.0) if modo_triunfo else Vector3(36.0, 10.0, -10.0)
		elif modo_triunfo:
			soporte_arma_secundaria.position = Vector3(-0.44, 1.04, 0.16)
			soporte_arma_secundaria.rotation_degrees = Vector3(12.0, 20.0, 22.0)
			soporte_arma_secundaria.scale = Vector3.ONE
		else:
			soporte_arma_secundaria.position = Vector3(-0.42, 0.56, 0.18)
			soporte_arma_secundaria.rotation_degrees = Vector3(36.0, 15.0, 28.0)
			soporte_arma_secundaria.scale = Vector3.ONE

		elemento_predominante_secundaria = _construir_modelo_individual_arma(
			soporte_arma_secundaria,
			dict_secundaria,
			modo_triunfo
		)


func _construir_modelo_individual_arma(montura: Node3D, datos_arma: Dictionary, modo_triunfo: bool) -> String:
	var nombre_arma: String = str(datos_arma.get("nombre", "")).strip_edges()
	var id_arma: String = str(datos_arma.get("id", "")).strip_edges()
	if id_arma.is_empty() and not nombre_arma.is_empty():
		id_arma = CombatDatabase.buscar_id_arma_por_nombre(nombre_arma)
	if nombre_arma.is_empty() and id_arma.is_empty():
		return ""

	var clave: String = (id_arma if not id_arma.is_empty() else nombre_arma).to_lower()
	var raiz_arma: Node3D = Node3D.new()
	raiz_arma.name = "WeaponModel_%s" % (id_arma if not id_arma.is_empty() else "Custom")
	montura.add_child(raiz_arma)

	var modelo_det: Node3D = null
	if clave.contains("escudo") and not clave.contains("espada"):
		modelo_det = LowPolyModelFactory.construir_escudo_detallado(id_arma if not id_arma.is_empty() else nombre_arma)
	else:
		modelo_det = LowPolyModelFactory.construir_arma_detallada(id_arma if not id_arma.is_empty() else nombre_arma, nombre_arma)

	if not modo_triunfo and modelo_det != null:
		var mat_piedra: StandardMaterial3D = _crear_material_podio(COLOR_PIEDRA_ESTATUA_DERROTA, 0.90, 0.0, false)
		LowPolyModelFactory._aplicar_material_override_recursivo(modelo_det, mat_piedra)

	if modelo_det != null:
		raiz_arma.add_child(modelo_det)

	# Sutil brillo del elemento predominante si el arma acumuló cargas elementales
	var elem_dominante: String = _obtener_elemento_predominante(datos_arma)
	if not elem_dominante.is_empty() and COLORES_ELEMENTALES.has(elem_dominante):
		var aura_elem: MeshInstance3D = MeshInstance3D.new()
		aura_elem.name = "ElementalAuraMesh"
		var esfera_aura: SphereMesh = SphereMesh.new()
		esfera_aura.radius = 0.26
		esfera_aura.height = 0.52
		esfera_aura.radial_segments = 8
		esfera_aura.rings = 4
		var mat_aura: StandardMaterial3D = StandardMaterial3D.new()
		mat_aura.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_aura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_aura.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_aura.albedo_color = COLORES_ELEMENTALES[elem_dominante]
		esfera_aura.material = mat_aura
		aura_elem.mesh = esfera_aura
		aura_elem.position = Vector3(0.0, 0.45, 0.0)
		raiz_arma.add_child(aura_elem)

	return elem_dominante


# ============================================================================
# PROXIMIDAD (< 2.6 m), ETIQUETA FLOTANTE Y UTILIDADES INTERNAS
# ============================================================================

func _on_proximidad_body_entered(cuerpo: Node3D) -> void:
	if cuerpo != null and cuerpo.is_in_group(SignalBus.GRUPO_PLAYER):
		jugador_en_proximidad = true
		_actualizar_texto_etiqueta_flotante()
		proximidad_jugador_cambiada.emit(self, true)


func _on_proximidad_body_exited(cuerpo: Node3D) -> void:
	if cuerpo != null and cuerpo.is_in_group(SignalBus.GRUPO_PLAYER):
		jugador_en_proximidad = false
		_actualizar_texto_etiqueta_flotante()
		proximidad_jugador_cambiada.emit(self, false)


func _actualizar_texto_etiqueta_flotante() -> void:
	if etiqueta_flotante == null:
		return

	var id_texto: String = str(datos_partida.get("id_partida", "run_000"))
	var estado_texto: String = "VICTORIA" if es_victoria else "DERROTA"
	var ronda_num: int = maxi(1, int(datos_partida.get("ronda_alcanzada", 1)))
	var xp_num: int = extraer_xp_partida(datos_partida)

	_texto_resumen_base = "#%s | %s | Ronda %d | %d XP" % [id_texto, estado_texto, ronda_num, xp_num]
	if jugador_en_proximidad:
		etiqueta_flotante.text = "%s\n[E] Inspeccionar incursion" % _texto_resumen_base
	else:
		etiqueta_flotante.text = _texto_resumen_base

	etiqueta_flotante.modulate = Color(1.0, 0.90, 0.48, 1.0) if es_victoria else Color(0.78, 0.82, 0.92, 1.0)


static func extraer_xp_partida(datos: Dictionary) -> int:
	var pers_raw: Variant = datos.get("personaje", {})
	if pers_raw is Dictionary:
		var pers: Dictionary = pers_raw
		if pers.has("xp_total"):
			return int(pers.get("xp_total", 0))
		if pers.has("xp_total_acumulada"):
			return int(pers.get("xp_total_acumulada", 0))
	return int(datos.get("xp_total_acumulada", 0))


func _obtener_elemento_predominante(datos_arma: Dictionary) -> String:
	var efectos_raw: Variant = datos_arma.get("efectos_elementales", {})
	if not (efectos_raw is Dictionary):
		return ""
	var efectos: Dictionary = efectos_raw
	var mejor_elem: String = ""
	var max_cargas: int = 0

	for clave_elem: String in ["veneno", "electricidad", "fuego", "sangrado"]:
		var cargas: int = int(efectos.get(clave_elem, 0))
		if cargas > max_cargas:
			max_cargas = cargas
			mejor_elem = clave_elem

	return mejor_elem


func _asegurar_material_unico_haz() -> void:
	if malla_haz_luz == null or _material_haz_instancia != null:
		return
	_material_haz_instancia = StandardMaterial3D.new()
	_material_haz_instancia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_material_haz_instancia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_haz_instancia.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material_haz_instancia.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_haz_instancia.albedo_color = color_haz_actual
	malla_haz_luz.material_override = _material_haz_instancia


func _crear_material_podio(color: Color, rugosidad: float, metalico: float, sin_sombreado: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	mat.metallic = metalico
	if sin_sombreado:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func _agregar_caja(padre: Node3D, nombre: String, tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var inst: MeshInstance3D = MeshInstance3D.new()
	inst.name = nombre
	var caja: BoxMesh = BoxMesh.new()
	caja.size = tamano
	caja.material = mat
	inst.mesh = caja
	inst.position = pos
	padre.add_child(inst)
	return inst


func _agregar_esfera(padre: Node3D, nombre: String, radio: float, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var inst: MeshInstance3D = MeshInstance3D.new()
	inst.name = nombre
	var esfera: SphereMesh = SphereMesh.new()
	esfera.radius = radio
	esfera.height = radio * 2.0
	esfera.radial_segments = 8
	esfera.rings = 4
	esfera.material = mat
	inst.mesh = esfera
	inst.position = pos
	padre.add_child(inst)
	return inst


func _agregar_cilindro(
	padre: Node3D,
	nombre: String,
	r_sup: float,
	r_inf: float,
	alto: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: StandardMaterial3D
) -> MeshInstance3D:
	var inst: MeshInstance3D = MeshInstance3D.new()
	inst.name = nombre
	var cil: CylinderMesh = CylinderMesh.new()
	cil.top_radius = r_sup
	cil.bottom_radius = r_inf
	cil.height = alto
	cil.radial_segments = 8
	cil.material = mat
	inst.mesh = cil
	inst.position = pos
	inst.rotation_degrees = rot_deg
	padre.add_child(inst)
	return inst


func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:
	var valor_raw: Variant = contenedor.get(llave, {})
	if valor_raw is Dictionary:
		var d: Dictionary = valor_raw
		return d
	return {}


func _limpiar_hijos(nodo: Node) -> void:
	for hijo: Node in nodo.get_children():
		nodo.remove_child(hijo)
		hijo.queue_free()
