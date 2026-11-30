class_name LowPolyModelFactory
extends RefCounted
## Fábrica centralizada de modelos 3D low-poly articulados para héroes, armas detalladas (16 armas + 3 escudos)
## y armamento de enemigos del Bosque, calibrada para gl_compatibility (OpenGL 3.3) y TEXTURE_FILTER_NEAREST.

const ALTURA_BASE_RIG_HEROE: float = 1.78


static func _normalizar_clave_clase(nombre_clase: String) -> String:
	var limpio: String = nombre_clase.strip_edges().to_lower()
	match limpio:
		"caballero", "knight":
			return "Caballero"
		"barbaro", "bárbaro", "barbarian":
			return "Barbaro"
		"hechicero", "mago", "sorcerer", "wizard":
			return "Hechicero"
	return "Caballero"


static func _crear_mat(
	color: Color,
	roughness_val: float = 0.82,
	metallic_val: float = 0.0,
	unshaded: bool = false,
	color_emision: Color = Color(0.0, 0.0, 0.0, 0.0),
	cull_disabled: bool = false
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	if cull_disabled:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if color.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif color_emision.a > 0.01:
		mat.emission_enabled = true
		mat.emission = Color(color_emision.r, color_emision.g, color_emision.b, 1.0)
		mat.emission_energy_multiplier = 1.15
	return mat


static func _piv(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var n: Node3D = Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	return n


static func _box(
	padre: Node3D,
	nombre: String,
	tam: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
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


static func _cyl(
	padre: Node3D,
	nombre: String,
	r_top: float,
	r_bot: float,
	altura: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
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


static func _sph(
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


static func _prism(
	padre: Node3D,
	nombre: String,
	tam: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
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


static func _agregar_triangulo_flat(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	centro_ref: Vector3 = Vector3.ZERO
) -> void:
	var v1: Vector3 = a
	var v2: Vector3 = b
	var v3: Vector3 = c
	var normal: Vector3 = (v3 - v1).cross(v2 - v1)
	if normal.length_squared() < 0.00000001:
		return
	var centro_tri: Vector3 = (v1 + v2 + v3) / 3.0
	if normal.dot(centro_tri - centro_ref) < 0.0:
		var tmp: Vector3 = v2
		v2 = v3
		v3 = tmp
		normal = -normal
	normal = normal.normalized()
	st.set_normal(normal)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(v1)
	st.set_normal(normal)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(v2)
	st.set_normal(normal)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(v3)


static func _agregar_quad_flat(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	centro_ref: Vector3 = Vector3.ZERO
) -> void:
	_agregar_triangulo_flat(st, a, b, c, centro_ref)
	_agregar_triangulo_flat(st, a, c, d, centro_ref)


static func crear_prisma_trapezoidal(
	ancho_inf: float,
	prof_inf: float,
	ancho_sup: float,
	prof_sup: float,
	alto: float,
	desplazamiento_sup_z: float = 0.0
) -> ArrayMesh:
	var hw_i: float = maxf(0.002, ancho_inf * 0.5)
	var hd_i: float = maxf(0.002, prof_inf * 0.5)
	var hw_s: float = maxf(0.002, ancho_sup * 0.5)
	var hd_s: float = maxf(0.002, prof_sup * 0.5)
	var hh: float = maxf(0.002, alto * 0.5)

	var b_fl: Vector3 = Vector3(-hw_i, -hh, -hd_i)
	var b_fr: Vector3 = Vector3(hw_i, -hh, -hd_i)
	var b_br: Vector3 = Vector3(hw_i, -hh, hd_i)
	var b_bl: Vector3 = Vector3(-hw_i, -hh, hd_i)

	var t_fl: Vector3 = Vector3(-hw_s, hh, -hd_s + desplazamiento_sup_z)
	var t_fr: Vector3 = Vector3(hw_s, hh, -hd_s + desplazamiento_sup_z)
	var t_br: Vector3 = Vector3(hw_s, hh, hd_s + desplazamiento_sup_z)
	var t_bl: Vector3 = Vector3(-hw_s, hh, hd_s + desplazamiento_sup_z)

	var centro: Vector3 = Vector3(0.0, 0.0, desplazamiento_sup_z * 0.5)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Tapa superior e inferior
	_agregar_quad_flat(st, t_fl, t_fr, t_br, t_bl, centro)
	_agregar_quad_flat(st, b_bl, b_br, b_fr, b_fl, centro)
	# 4 caras laterales inclinadas (frente -Z, espalda +Z, derecha +X, izquierda -X)
	_agregar_quad_flat(st, t_fl, b_fl, b_fr, t_fr, centro)
	_agregar_quad_flat(st, t_br, b_br, b_bl, t_bl, centro)
	_agregar_quad_flat(st, t_fr, b_fr, b_br, t_br, centro)
	_agregar_quad_flat(st, t_bl, b_bl, b_fl, t_fl, centro)

	var malla: ArrayMesh = st.commit()
	return malla


static func crear_hoja_biselada(
	ancho_base: float,
	ancho_punta: float,
	grosor: float,
	largo: float,
	largo_punta: float
) -> ArrayMesh:
	var hb: float = maxf(0.004, ancho_base * 0.5)
	var hp: float = maxf(0.002, ancho_punta * 0.5)
	var hg_b: float = maxf(0.003, grosor * 0.5)
	var hg_p: float = maxf(0.002, grosor * 0.42)
	var y_mid: float = maxf(0.01, largo)
	var y_tip: float = y_mid + maxf(0.01, largo_punta)

	var b_l: Vector3 = Vector3(-hb, 0.0, 0.0)
	var b_r: Vector3 = Vector3(hb, 0.0, 0.0)
	var b_f: Vector3 = Vector3(0.0, 0.0, -hg_b)
	var b_k: Vector3 = Vector3(0.0, 0.0, hg_b)

	var m_l: Vector3 = Vector3(-hp, y_mid, 0.0)
	var m_r: Vector3 = Vector3(hp, y_mid, 0.0)
	var m_f: Vector3 = Vector3(0.0, y_mid, -hg_p)
	var m_k: Vector3 = Vector3(0.0, y_mid, hg_p)

	var punta: Vector3 = Vector3(0.0, y_tip, 0.0)
	var centro: Vector3 = Vector3(0.0, y_mid * 0.5, 0.0)

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 4 caras diagonales del cuerpo de la hoja (sección en diamante)
	_agregar_quad_flat(st, b_l, m_l, m_f, b_f, centro)
	_agregar_quad_flat(st, b_f, m_f, m_r, b_r, centro)
	_agregar_quad_flat(st, b_r, m_r, m_k, b_k, centro)
	_agregar_quad_flat(st, b_k, m_k, m_l, b_l, centro)

	# 4 facetas convergentes en la punta
	var centro_punta: Vector3 = Vector3(0.0, y_mid + (y_tip - y_mid) * 0.25, 0.0)
	_agregar_triangulo_flat(st, m_l, punta, m_f, centro_punta)
	_agregar_triangulo_flat(st, m_f, punta, m_r, centro_punta)
	_agregar_triangulo_flat(st, m_r, punta, m_k, centro_punta)
	_agregar_triangulo_flat(st, m_k, punta, m_l, centro_punta)

	# Cierre inferior de la base
	_agregar_triangulo_flat(st, b_l, b_f, b_r, centro)
	_agregar_triangulo_flat(st, b_l, b_r, b_k, centro)

	var malla: ArrayMesh = st.commit()
	return malla


static func agregar_malla_custom(
	padre: Node3D,
	nombre: String,
	malla: Mesh,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	if malla != null and malla.get_surface_count() > 0:
		if malla is ArrayMesh and (malla as ArrayMesh).surface_get_material(0) == null:
			(malla as ArrayMesh).surface_set_material(0, mat)
		mi.set_surface_override_material(0, mat)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


# ============================================================================
# 1. RIGS ARTICULADOS LOW-POLY PARA LOS 3 HÉROES
# ============================================================================

static func construir_rig_heroe(
	nombre_clase: String,
	altura_objetivo: float = ALTURA_BASE_RIG_HEROE,
	material_forzado: Material = null
) -> Node3D:
	var clave_clase: String = _normalizar_clave_clase(nombre_clase)
	var contenedor: Node3D = Node3D.new()
	contenedor.name = "CharacterRigModel_%s" % clave_clase

	var pelvis: Node3D = _piv(contenedor, "PelvisPivot", Vector3(0.0, 0.86, 0.0))
	var leg_l: Node3D = _piv(pelvis, "LegPivotL", Vector3(-0.15, 0.0, 0.0))
	var shin_l: Node3D = _piv(leg_l, "ShinPivotL", Vector3(0.0, -0.38, 0.0))
	var leg_r: Node3D = _piv(pelvis, "LegPivotR", Vector3(0.15, 0.0, 0.0))
	var shin_r: Node3D = _piv(leg_r, "ShinPivotR", Vector3(0.0, -0.38, 0.0))

	var torso: Node3D = _piv(pelvis, "TorsoPivot", Vector3(0.0, 0.06, 0.0))
	var cape: Node3D = _piv(torso, "CapePivot", Vector3(0.0, 0.50, 0.18))
	var head: Node3D = _piv(torso, "HeadPivot", Vector3(0.0, 0.60, 0.0))

	var arm_r: Node3D = _piv(torso, "ArmPivotR", Vector3(0.34, 0.50, 0.0))
	var forearm_r: Node3D = _piv(arm_r, "ForearmPivotR", Vector3(0.0, -0.28, 0.0))
	var hand_r: Node3D = _piv(forearm_r, "HandSocketR", Vector3(0.0, -0.26, -0.02))

	var arm_l: Node3D = _piv(torso, "ArmPivotL", Vector3(-0.34, 0.50, 0.0))
	var forearm_l: Node3D = _piv(arm_l, "ForearmPivotL", Vector3(0.0, -0.28, 0.0))
	var hand_l: Node3D = _piv(forearm_l, "HandSocketL", Vector3(0.0, -0.26, -0.02))

	var pivotes: Dictionary = {
		"pelvis": pelvis,
		"leg_l": leg_l,
		"shin_l": shin_l,
		"leg_r": leg_r,
		"shin_r": shin_r,
		"torso": torso,
		"cape": cape,
		"head": head,
		"arm_r": arm_r,
		"forearm_r": forearm_r,
		"hand_r": hand_r,
		"arm_l": arm_l,
		"forearm_l": forearm_l,
		"hand_l": hand_l,
	}

	match clave_clase:
		"Caballero":
			_poblar_rig_caballero(pivotes)
		"Barbaro":
			_poblar_rig_barbaro(pivotes)
		"Hechicero":
			_poblar_rig_hechicero(pivotes)

	# Normalización exacta a altura_objetivo (1.78 m por defecto) con suela en y = 0.0
	var estado_aabb: Dictionary = {"init": false, "aabb": AABB()}
	_calcular_aabb_recursivo(pelvis, pelvis.transform, estado_aabb)
	if bool(estado_aabb["init"]):
		var aabb_total: AABB = estado_aabb["aabb"] as AABB
		if aabb_total.size.y > 0.05:
			var escala_norm: float = altura_objetivo / aabb_total.size.y
			var min_y_local_pelvis: float = aabb_total.position.y - 0.86
			pelvis.scale = Vector3(escala_norm, escala_norm, escala_norm)
			pelvis.position.y = -min_y_local_pelvis * escala_norm

	if material_forzado != null:
		_aplicar_material_override_recursivo(contenedor, material_forzado)

	contenedor.set_meta("es_rig_articulado_heroe", true)
	contenedor.set_meta("rig_pivotes", pivotes)
	contenedor.set_meta("pelvis_base_y", pelvis.position.y)
	contenedor.set_meta("aabb_normalizado_size", Vector3(0.92, altura_objetivo, 0.52))
	contenedor.set_meta("clase_modelo", clave_clase)
	contenedor.set_meta("ultima_pose_rig", {})

	return contenedor


static func _poblar_rig_caballero(p: Dictionary) -> void:
	var mat_acero: StandardMaterial3D = _crear_mat(Color(0.56, 0.64, 0.74, 1.0), 0.34, 0.78)
	var mat_acero_osc: StandardMaterial3D = _crear_mat(Color(0.28, 0.33, 0.40, 1.0), 0.44, 0.72)
	var mat_oro: StandardMaterial3D = _crear_mat(Color(0.90, 0.72, 0.24, 1.0), 0.30, 0.82)
	var mat_cota: StandardMaterial3D = _crear_mat(Color(0.36, 0.39, 0.44, 1.0), 0.58, 0.55)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.34, 0.20, 0.11, 1.0), 0.86)
	var mat_carmesi: StandardMaterial3D = _crear_mat(Color(0.68, 0.11, 0.13, 1.0), 0.84, 0.0, false, Color(0.0, 0.0, 0.0, 0.0), true)
	var mat_visor: StandardMaterial3D = _crear_mat(Color(0.06, 0.06, 0.08, 1.0), 0.90)

	var pelvis: Node3D = p["pelvis"] as Node3D
	var torso: Node3D = p["torso"] as Node3D
	var head: Node3D = p["head"] as Node3D
	var cape: Node3D = p["cape"] as Node3D

	# Pelvis facetada y faldón en placas diagonales (tassets) + tabardo en cuña
	agregar_malla_custom(pelvis, "PelvisMailBlock", crear_prisma_trapezoidal(0.44, 0.28, 0.38, 0.24, 0.14), Vector3(0.0, 0.0, 0.0), Vector3.ZERO, mat_cota)
	agregar_malla_custom(pelvis, "FauldFront", crear_prisma_trapezoidal(0.36, 0.045, 0.28, 0.055, 0.22, 0.02), Vector3(0.0, -0.10, -0.145), Vector3(10.0, 0.0, 0.0), mat_acero_osc)
	agregar_malla_custom(pelvis, "FauldBack", crear_prisma_trapezoidal(0.38, 0.045, 0.30, 0.055, 0.20, -0.02), Vector3(0.0, -0.09, 0.145), Vector3(-10.0, 0.0, 0.0), mat_cota)
	agregar_malla_custom(pelvis, "FauldTabardStrip", crear_prisma_trapezoidal(0.18, 0.028, 0.12, 0.028, 0.26), Vector3(0.0, -0.12, -0.175), Vector3(10.0, 0.0, 0.0), mat_carmesi)
	agregar_malla_custom(pelvis, "TassetPlateL", crear_prisma_trapezoidal(0.05, 0.24, 0.06, 0.18, 0.22), Vector3(-0.22, -0.10, 0.0), Vector3(0.0, 0.0, 14.0), mat_acero)
	agregar_malla_custom(pelvis, "TassetPlateR", crear_prisma_trapezoidal(0.05, 0.24, 0.06, 0.18, 0.22), Vector3(0.22, -0.10, 0.0), Vector3(0.0, 0.0, -14.0), mat_acero)

	# Piernas: quijotes ahusados, rodilleras prismáticas, grebas en cuña y escarpes diagonales (suela en -0.48 bajo ShinPivot)
	for lado_clave: String in ["l", "r"]:
		var leg: Node3D = p["leg_" + lado_clave] as Node3D
		var shin: Node3D = p["shin_" + lado_clave] as Node3D
		agregar_malla_custom(leg, "ThighArmor", crear_prisma_trapezoidal(0.13, 0.14, 0.17, 0.18, 0.36), Vector3(0.0, -0.18, 0.0), Vector3.ZERO, mat_acero)
		_cyl(leg, "ThighStrap", 0.088, 0.084, 0.048, Vector3(0.0, -0.16, 0.0), mat_cuero, Vector3.ZERO, 6)
		_prism(shin, "KneeCop", Vector3(0.145, 0.12, 0.12), Vector3(0.0, -0.02, -0.075), mat_oro, Vector3(-90.0, 0.0, 0.0))
		agregar_malla_custom(shin, "GreaveArmor", crear_prisma_trapezoidal(0.115, 0.125, 0.155, 0.165, 0.34), Vector3(0.0, -0.19, 0.0), Vector3.ZERO, mat_acero)
		agregar_malla_custom(shin, "GreaveRidge", crear_prisma_trapezoidal(0.028, 0.035, 0.048, 0.045, 0.30, -0.015), Vector3(0.0, -0.19, -0.082), Vector3.ZERO, mat_oro)
		agregar_malla_custom(shin, "ArmoredBoot", crear_prisma_trapezoidal(0.155, 0.27, 0.13, 0.20, 0.13, 0.02), Vector3(0.0, -0.415, -0.04), Vector3.ZERO, mat_acero_osc)
		_prism(shin, "BootToeCap", Vector3(0.135, 0.11, 0.085), Vector3(0.0, -0.438, -0.195), mat_acero, Vector3(-90.0, 0.0, 0.0))

	# Torso: peto acorazado en V con pecho angulado saliente, ribete dorado, cinturón biselado y gorjal octogonal
	agregar_malla_custom(torso, "Breastplate", crear_prisma_trapezoidal(0.36, 0.24, 0.54, 0.33, 0.50, -0.025), Vector3(0.0, 0.28, 0.0), Vector3.ZERO, mat_acero)
	agregar_malla_custom(torso, "ChestKeelWedge", crear_prisma_trapezoidal(0.18, 0.06, 0.34, 0.10, 0.34, -0.03), Vector3(0.0, 0.33, -0.155), Vector3.ZERO, mat_acero)
	agregar_malla_custom(torso, "ChestGoldTrimTop", crear_prisma_trapezoidal(0.50, 0.31, 0.55, 0.35, 0.055, -0.015), Vector3(0.0, 0.515, -0.01), Vector3.ZERO, mat_oro)
	agregar_malla_custom(torso, "ChestEmblemV", crear_prisma_trapezoidal(0.05, 0.03, 0.075, 0.04, 0.24), Vector3(0.0, 0.33, -0.205), Vector3(-6.0, 0.0, 0.0), mat_oro)
	agregar_malla_custom(torso, "ChestEmblemH", crear_prisma_trapezoidal(0.18, 0.03, 0.21, 0.035, 0.06), Vector3(0.0, 0.36, -0.208), Vector3(-6.0, 0.0, 0.0), mat_oro)
	agregar_malla_custom(torso, "BackplateRidge", crear_prisma_trapezoidal(0.14, 0.06, 0.26, 0.09, 0.42, 0.02), Vector3(0.0, 0.30, 0.165), Vector3.ZERO, mat_acero_osc)
	agregar_malla_custom(torso, "KnightBelt", crear_prisma_trapezoidal(0.42, 0.27, 0.40, 0.26, 0.095), Vector3(0.0, 0.05, 0.0), Vector3.ZERO, mat_cuero)
	agregar_malla_custom(torso, "BeltBuckle", crear_prisma_trapezoidal(0.10, 0.045, 0.13, 0.05, 0.10), Vector3(0.0, 0.05, -0.145), Vector3.ZERO, mat_oro)
	_cyl(torso, "GorgetCollar", 0.15, 0.21, 0.11, Vector3(0.0, 0.56, 0.0), mat_acero_osc, Vector3.ZERO, 8)

	# Capa carmesí en cuña segmentada en 2 tramos en CapePivot
	agregar_malla_custom(cape, "CapeUpperSegment", crear_prisma_trapezoidal(0.48, 0.036, 0.36, 0.042, 0.38, -0.02), Vector3(0.0, -0.19, 0.03), Vector3(-9.0, 0.0, 0.0), mat_carmesi)
	agregar_malla_custom(cape, "CapeLowerSegment", crear_prisma_trapezoidal(0.58, 0.030, 0.48, 0.036, 0.42, -0.02), Vector3(0.0, -0.56, 0.09), Vector3(-13.0, 0.0, 0.0), mat_carmesi)
	_prism(cape, "CapeGoldClaspL", Vector3(0.08, 0.08, 0.05), Vector3(-0.19, -0.02, -0.01), mat_oro, Vector3(0.0, 0.0, 20.0))
	_prism(cape, "CapeGoldClaspR", Vector3(0.08, 0.08, 0.05), Vector3(0.19, -0.02, -0.01), mat_oro, Vector3(0.0, 0.0, -20.0))

	# Yelmo armet/sallet con visera en cuña frontal y cresta aerodinámica
	agregar_malla_custom(head, "GreatHelmBody", crear_prisma_trapezoidal(0.24, 0.26, 0.21, 0.25, 0.26, 0.02), Vector3(0.0, 0.13, 0.01), Vector3.ZERO, mat_acero)
	agregar_malla_custom(head, "HelmCrownRim", crear_prisma_trapezoidal(0.23, 0.26, 0.17, 0.22, 0.065, 0.02), Vector3(0.0, 0.265, 0.02), Vector3.ZERO, mat_oro)
	_prism(head, "HelmVisorWedge", Vector3(0.23, 0.12, 0.18), Vector3(0.0, 0.12, -0.145), mat_acero, Vector3(-90.0, 0.0, 0.0))
	agregar_malla_custom(head, "HelmVisorH", crear_prisma_trapezoidal(0.19, 0.03, 0.21, 0.03, 0.038), Vector3(0.0, 0.16, -0.155), Vector3(12.0, 0.0, 0.0), mat_visor)
	agregar_malla_custom(head, "HelmVisorV", crear_prisma_trapezoidal(0.032, 0.03, 0.044, 0.03, 0.14), Vector3(0.0, 0.105, -0.165), Vector3(-10.0, 0.0, 0.0), mat_visor)
	agregar_malla_custom(head, "HelmCrossGoldH", crear_prisma_trapezoidal(0.22, 0.025, 0.23, 0.025, 0.024), Vector3(0.0, 0.16, -0.162), Vector3(12.0, 0.0, 0.0), mat_oro)
	agregar_malla_custom(head, "HelmPlumeCrest", crear_prisma_trapezoidal(0.055, 0.28, 0.025, 0.19, 0.12, 0.06), Vector3(0.0, 0.305, 0.05), Vector3(10.0, 0.0, 0.0), mat_carmesi)

	# Brazos: hombreras en 2 niveles inclinados con reborde dorado, brazales ahusados y guanteletes
	for lado_clave: String in ["l", "r"]:
		var signo: float = -1.0 if lado_clave == "l" else 1.0
		var arm: Node3D = p["arm_" + lado_clave] as Node3D
		var forearm: Node3D = p["forearm_" + lado_clave] as Node3D
		agregar_malla_custom(arm, "PauldronTop", crear_prisma_trapezoidal(0.22, 0.25, 0.16, 0.19, 0.13), Vector3(signo * 0.035, 0.025, 0.0), Vector3(0.0, 0.0, -signo * 20.0), mat_acero)
		agregar_malla_custom(arm, "PauldronLower", crear_prisma_trapezoidal(0.20, 0.22, 0.17, 0.19, 0.085), Vector3(signo * 0.055, -0.07, 0.0), Vector3(0.0, 0.0, -signo * 26.0), mat_oro)
		_cyl(arm, "UpperArmMesh", 0.074, 0.060, 0.26, Vector3(0.0, -0.14, 0.0), mat_cota, Vector3.ZERO, 6)
		_prism(forearm, "ElbowGuard", Vector3(0.105, 0.095, 0.095), Vector3(0.0, -0.01, 0.045), mat_acero, Vector3(90.0, 0.0, 0.0))
		_cyl(forearm, "VambraceMesh", 0.070, 0.054, 0.22, Vector3(0.0, -0.12, 0.0), mat_acero, Vector3.ZERO, 6)
		agregar_malla_custom(forearm, "GauntletCuff", crear_prisma_trapezoidal(0.095, 0.095, 0.125, 0.125, 0.06), Vector3(0.0, -0.205, 0.0), Vector3.ZERO, mat_oro)
		agregar_malla_custom(forearm, "GauntletFist", crear_prisma_trapezoidal(0.088, 0.098, 0.102, 0.112, 0.11), Vector3(0.0, -0.26, -0.01), Vector3.ZERO, mat_acero_osc)


static func _poblar_rig_barbaro(p: Dictionary) -> void:
	var mat_piel: StandardMaterial3D = _crear_mat(Color(0.84, 0.62, 0.48, 1.0), 0.80)
	var mat_pintura: StandardMaterial3D = _crear_mat(Color(0.68, 0.14, 0.12, 1.0), 0.78)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.36, 0.21, 0.11, 1.0), 0.88)
	var mat_piel_lobo: StandardMaterial3D = _crear_mat(Color(0.46, 0.42, 0.38, 1.0), 0.94, 0.0, false, Color(0.0, 0.0, 0.0, 0.0), true)
	var mat_hierro: StandardMaterial3D = _crear_mat(Color(0.42, 0.45, 0.50, 1.0), 0.42, 0.75)
	var mat_barba: StandardMaterial3D = _crear_mat(Color(0.48, 0.21, 0.10, 1.0), 0.88)
	var mat_hueso: StandardMaterial3D = _crear_mat(Color(0.90, 0.86, 0.74, 1.0), 0.72)
	var mat_ojo: StandardMaterial3D = _crear_mat(Color(0.10, 0.08, 0.08, 1.0), 0.40)

	var pelvis: Node3D = p["pelvis"] as Node3D
	var torso: Node3D = p["torso"] as Node3D
	var head: Node3D = p["head"] as Node3D
	var cape: Node3D = p["cape"] as Node3D

	# Falda de piel/cuero en planos diagonales
	agregar_malla_custom(pelvis, "BarbarianWaist", crear_prisma_trapezoidal(0.46, 0.28, 0.40, 0.25, 0.15), Vector3(0.0, 0.0, 0.0), Vector3.ZERO, mat_cuero)
	agregar_malla_custom(pelvis, "FurKiltFront", crear_prisma_trapezoidal(0.42, 0.055, 0.32, 0.06, 0.25), Vector3(0.0, -0.11, -0.145), Vector3(11.0, 0.0, 0.0), mat_piel_lobo)
	agregar_malla_custom(pelvis, "FurKiltBack", crear_prisma_trapezoidal(0.44, 0.055, 0.34, 0.06, 0.25), Vector3(0.0, -0.11, 0.145), Vector3(-11.0, 0.0, 0.0), mat_piel_lobo)
	agregar_malla_custom(pelvis, "LeatherTassetL", crear_prisma_trapezoidal(0.06, 0.24, 0.07, 0.18, 0.24), Vector3(-0.225, -0.10, 0.0), Vector3(0.0, 0.0, 14.0), mat_cuero)
	agregar_malla_custom(pelvis, "LeatherTassetR", crear_prisma_trapezoidal(0.06, 0.24, 0.07, 0.18, 0.24), Vector3(0.225, -0.10, 0.0), Vector3(0.0, 0.0, -14.0), mat_cuero)

	# Piernas musculosas con rodilleras de piel y botas pesadas en cuña (suela en -0.48)
	for lado_clave: String in ["l", "r"]:
		var leg: Node3D = p["leg_" + lado_clave] as Node3D
		var shin: Node3D = p["shin_" + lado_clave] as Node3D
		_cyl(leg, "ThighMuscle", 0.100, 0.078, 0.36, Vector3(0.0, -0.18, 0.0), mat_piel, Vector3.ZERO, 7)
		_cyl(shin, "ShinMuscle", 0.082, 0.070, 0.16, Vector3(0.0, -0.08, 0.0), mat_piel, Vector3.ZERO, 7)
		agregar_malla_custom(shin, "FurKneeGuard", crear_prisma_trapezoidal(0.14, 0.06, 0.16, 0.07, 0.11), Vector3(0.0, -0.03, -0.075), Vector3(12.0, 0.0, 0.0), mat_piel_lobo)
		_cyl(shin, "FurBootCuff", 0.112, 0.092, 0.11, Vector3(0.0, -0.18, 0.0), mat_piel_lobo, Vector3.ZERO, 7)
		_cyl(shin, "LeatherBootWrap", 0.086, 0.078, 0.18, Vector3(0.0, -0.31, 0.0), mat_cuero, Vector3.ZERO, 7)
		agregar_malla_custom(shin, "HeavyBootFoot", crear_prisma_trapezoidal(0.168, 0.28, 0.135, 0.21, 0.13, 0.02), Vector3(0.0, -0.415, -0.04), Vector3.ZERO, mat_cuero)

	# Torso en V marcado: espalda ancha, cintura estrecha, pectorales y abdominales facetados
	agregar_malla_custom(torso, "MuscularChest", crear_prisma_trapezoidal(0.42, 0.27, 0.60, 0.35, 0.35, -0.02), Vector3(0.0, 0.365, 0.0), Vector3.ZERO, mat_piel)
	agregar_malla_custom(torso, "PecFacetL", crear_prisma_trapezoidal(0.17, 0.055, 0.22, 0.08, 0.15, -0.02), Vector3(-0.12, 0.40, -0.17), Vector3(0.0, 12.0, 0.0), mat_piel)
	agregar_malla_custom(torso, "PecFacetR", crear_prisma_trapezoidal(0.17, 0.055, 0.22, 0.08, 0.15, -0.02), Vector3(0.12, 0.40, -0.17), Vector3(0.0, -12.0, 0.0), mat_piel)
	agregar_malla_custom(torso, "MuscularAbs", crear_prisma_trapezoidal(0.37, 0.24, 0.44, 0.27, 0.22), Vector3(0.0, 0.14, 0.0), Vector3.ZERO, mat_piel)
	agregar_malla_custom(torso, "TribalWarPaint", crear_prisma_trapezoidal(0.08, 0.025, 0.16, 0.025, 0.19), Vector3(0.13, 0.39, -0.205), Vector3(0.0, -12.0, 20.0), mat_pintura)
	agregar_malla_custom(torso, "ChestStrapA", crear_prisma_trapezoidal(0.075, 0.35, 0.075, 0.37, 0.56), Vector3(0.0, 0.29, 0.0), Vector3(0.0, 0.0, 38.0), mat_cuero)
	agregar_malla_custom(torso, "ChestStrapB", crear_prisma_trapezoidal(0.075, 0.35, 0.075, 0.37, 0.56), Vector3(0.0, 0.29, 0.0), Vector3(0.0, 0.0, -38.0), mat_cuero)
	_cyl(torso, "ChestIronBoss", 0.085, 0.095, 0.05, Vector3(0.0, 0.31, -0.195), mat_hierro, Vector3(90.0, 0.0, 0.0), 8)
	agregar_malla_custom(torso, "BarbarianBelt", crear_prisma_trapezoidal(0.46, 0.29, 0.42, 0.27, 0.11), Vector3(0.0, 0.05, 0.0), Vector3.ZERO, mat_cuero)
	agregar_malla_custom(torso, "BeltIronBuckle", crear_prisma_trapezoidal(0.13, 0.05, 0.16, 0.055, 0.12), Vector3(0.0, 0.05, -0.165), Vector3.ZERO, mat_hierro)

	# Manto de piel de lobo trapezoidal en CapePivot
	agregar_malla_custom(cape, "WolfPeltShoulders", crear_prisma_trapezoidal(0.56, 0.22, 0.66, 0.26, 0.16), Vector3(0.0, 0.02, -0.05), Vector3.ZERO, mat_piel_lobo)
	agregar_malla_custom(cape, "WolfPeltUpper", crear_prisma_trapezoidal(0.46, 0.055, 0.56, 0.065, 0.38, -0.015), Vector3(0.0, -0.20, 0.025), Vector3(-8.0, 0.0, 0.0), mat_piel_lobo)
	agregar_malla_custom(cape, "WolfPeltTail", crear_prisma_trapezoidal(0.24, 0.042, 0.46, 0.052, 0.36, -0.015), Vector3(0.0, -0.52, 0.075), Vector3(-12.0, 0.0, 0.0), mat_piel_lobo)

	# Cabeza facetada, barba en cuña escalonada, casco con nasal y cuernos curvos en 2 segmentos
	agregar_malla_custom(head, "BarbarianHead", crear_prisma_trapezoidal(0.21, 0.22, 0.25, 0.24, 0.24), Vector3(0.0, 0.12, 0.0), Vector3.ZERO, mat_piel)
	agregar_malla_custom(head, "AngryBrow", crear_prisma_trapezoidal(0.23, 0.055, 0.20, 0.045, 0.045), Vector3(0.0, 0.165, -0.12), Vector3(8.0, 0.0, 0.0), mat_barba)
	_box(head, "EyeL", Vector3(0.045, 0.032, 0.028), Vector3(-0.058, 0.132, -0.122), mat_ojo, Vector3(0.0, 0.0, -10.0))
	_box(head, "EyeR", Vector3(0.045, 0.032, 0.028), Vector3(0.058, 0.132, -0.122), mat_ojo, Vector3(0.0, 0.0, 10.0))
	agregar_malla_custom(head, "BeardMain", crear_prisma_trapezoidal(0.16, 0.09, 0.24, 0.12, 0.14, 0.02), Vector3(0.0, 0.02, -0.115), Vector3(8.0, 0.0, 0.0), mat_barba)
	_prism(head, "BeardWedgeLower", Vector3(0.16, 0.16, 0.08), Vector3(0.0, -0.10, -0.125), mat_barba, Vector3(12.0, 0.0, 180.0))
	_cyl(head, "BeardBraidL", 0.040, 0.018, 0.18, Vector3(-0.065, -0.095, -0.125), mat_barba, Vector3(12.0, 0.0, 8.0), 6)
	_cyl(head, "BeardBraidR", 0.040, 0.018, 0.18, Vector3(0.065, -0.095, -0.125), mat_barba, Vector3(12.0, 0.0, -8.0), 6)
	_cyl(head, "VikingHelmCap", 0.115, 0.170, 0.14, Vector3(0.0, 0.23, 0.0), mat_hierro, Vector3.ZERO, 8)
	agregar_malla_custom(head, "VikingHelmNoseGuard", crear_prisma_trapezoidal(0.026, 0.03, 0.044, 0.035, 0.12), Vector3(0.0, 0.145, -0.142), Vector3(-6.0, 0.0, 0.0), mat_hierro)
	for s_c: float in [-1.0, 1.0]:
		var suf: String = "L" if s_c < 0.0 else "R"
		_cyl(head, "HelmHornBase_" + suf, 0.025, 0.044, 0.14, Vector3(s_c * 0.185, 0.24, 0.0), mat_hueso, Vector3(0.0, 0.0, -s_c * 66.0), 6)
		_cyl(head, "HelmHornTip_" + suf, 0.007, 0.025, 0.14, Vector3(s_c * 0.26, 0.315, -0.025), mat_hueso, Vector3(-14.0, 0.0, -s_c * 16.0), 6)

	# Hombrera izquierda de placas oblicuas con 3 púas cónicas + brazales cónicos
	var arm_l: Node3D = p["arm_l"] as Node3D
	agregar_malla_custom(arm_l, "SpikedPauldronL", crear_prisma_trapezoidal(0.24, 0.26, 0.17, 0.20, 0.14), Vector3(-0.045, 0.025, 0.0), Vector3(0.0, 0.0, 24.0), mat_hierro)
	agregar_malla_custom(arm_l, "SpikedPauldronRimL", crear_prisma_trapezoidal(0.22, 0.24, 0.19, 0.21, 0.06), Vector3(-0.065, -0.055, 0.0), Vector3(0.0, 0.0, 28.0), mat_cuero)
	_cyl(arm_l, "PauldronSpike1", 0.007, 0.030, 0.12, Vector3(-0.12, 0.105, -0.065), mat_hierro, Vector3(-10.0, 0.0, 34.0), 5)
	_cyl(arm_l, "PauldronSpike2", 0.007, 0.032, 0.135, Vector3(-0.13, 0.115, 0.0), mat_hierro, Vector3(0.0, 0.0, 38.0), 5)
	_cyl(arm_l, "PauldronSpike3", 0.007, 0.030, 0.12, Vector3(-0.12, 0.105, 0.065), mat_hierro, Vector3(10.0, 0.0, 34.0), 5)

	for lado_clave: String in ["l", "r"]:
		var arm: Node3D = p["arm_" + lado_clave] as Node3D
		var forearm: Node3D = p["forearm_" + lado_clave] as Node3D
		_cyl(arm, "UpperArmMuscle", 0.092, 0.072, 0.27, Vector3(0.0, -0.14, 0.0), mat_piel, Vector3.ZERO, 7)
		_cyl(forearm, "ForearmSkin", 0.076, 0.064, 0.10, Vector3(0.0, -0.05, 0.0), mat_piel, Vector3.ZERO, 7)
		_cyl(forearm, "IronBracer", 0.078, 0.064, 0.155, Vector3(0.0, -0.15, 0.0), mat_cuero, Vector3.ZERO, 7)
		_cyl(forearm, "BracerRivetBand", 0.082, 0.076, 0.04, Vector3(0.0, -0.15, 0.0), mat_hierro, Vector3.ZERO, 7)
		agregar_malla_custom(forearm, "BarbarianFist", crear_prisma_trapezoidal(0.092, 0.098, 0.108, 0.112, 0.11), Vector3(0.0, -0.26, -0.01), Vector3.ZERO, mat_piel)


static func _poblar_rig_hechicero(p: Dictionary) -> void:
	var mat_tunica: StandardMaterial3D = _crear_mat(Color(0.16, 0.22, 0.56, 1.0), 0.84)
	var mat_tunica_osc: StandardMaterial3D = _crear_mat(Color(0.10, 0.12, 0.36, 1.0), 0.88, 0.0, false, Color(0.0, 0.0, 0.0, 0.0), true)
	var mat_oro: StandardMaterial3D = _crear_mat(Color(0.92, 0.74, 0.24, 1.0), 0.32, 0.78)
	var mat_sombra: StandardMaterial3D = _crear_mat(Color(0.05, 0.05, 0.10, 1.0), 0.95)
	var mat_ojo_cian: StandardMaterial3D = _crear_mat(Color(0.32, 0.92, 1.0, 1.0), 0.15, 0.0, true)
	var mat_cristal: StandardMaterial3D = _crear_mat(Color(0.28, 0.84, 1.0, 1.0), 0.18, 0.0, true)
	var mat_barba: StandardMaterial3D = _crear_mat(Color(0.93, 0.94, 0.98, 1.0), 0.90)
	var mat_bota: StandardMaterial3D = _crear_mat(Color(0.18, 0.12, 0.10, 1.0), 0.88)

	var pelvis: Node3D = p["pelvis"] as Node3D
	var torso: Node3D = p["torso"] as Node3D
	var head: Node3D = p["head"] as Node3D
	var cape: Node3D = p["cape"] as Node3D

	# Faldón octogonal acampanado de túnica y estola rúnica trapezoidal
	_cyl(pelvis, "RobeHipSkirt", 0.20, 0.31, 0.30, Vector3(0.0, -0.09, 0.0), mat_tunica, Vector3.ZERO, 8)
	agregar_malla_custom(pelvis, "RunicSashLower", crear_prisma_trapezoidal(0.17, 0.035, 0.11, 0.04, 0.38), Vector3(0.0, -0.17, -0.245), Vector3(14.0, 0.0, 0.0), mat_oro)

	# Piernas revestidas en faldón octogonal y botas puntiagudas (suela en -0.48 bajo ShinPivot)
	for lado_clave: String in ["l", "r"]:
		var leg: Node3D = p["leg_" + lado_clave] as Node3D
		var shin: Node3D = p["shin_" + lado_clave] as Node3D
		_cyl(leg, "RobeLegUpper", 0.095, 0.115, 0.38, Vector3(0.0, -0.19, 0.0), mat_tunica, Vector3.ZERO, 8)
		_cyl(shin, "RobeLegLower", 0.110, 0.132, 0.34, Vector3(0.0, -0.17, 0.0), mat_tunica_osc, Vector3.ZERO, 8)
		agregar_malla_custom(shin, "SorcererBoot", crear_prisma_trapezoidal(0.125, 0.26, 0.105, 0.18, 0.12, 0.025), Vector3(0.0, -0.42, -0.04), Vector3.ZERO, mat_bota)

	# Torso: túnica facetada con solapas diagonales cruzadas en V y cuello alto en abanico
	_cyl(torso, "SorcererChestRobe", 0.24, 0.19, 0.52, Vector3(0.0, 0.28, 0.0), mat_tunica, Vector3.ZERO, 8)
	agregar_malla_custom(torso, "GoldLapelL", crear_prisma_trapezoidal(0.05, 0.035, 0.08, 0.04, 0.45), Vector3(-0.085, 0.31, -0.205), Vector3(0.0, 14.0, 16.0), mat_oro)
	agregar_malla_custom(torso, "GoldLapelR", crear_prisma_trapezoidal(0.05, 0.035, 0.08, 0.04, 0.45), Vector3(0.085, 0.31, -0.205), Vector3(0.0, -14.0, -16.0), mat_oro)
	_cyl(torso, "RunicBelt", 0.215, 0.225, 0.095, Vector3(0.0, 0.05, 0.0), mat_tunica_osc, Vector3.ZERO, 8)
	_prism(torso, "RunicCrystalBuckle", Vector3(0.11, 0.13, 0.07), Vector3(0.0, 0.05, -0.235), mat_cristal, Vector3(0.0, 0.0, 0.0))
	agregar_malla_custom(torso, "HighArcaneCollar", crear_prisma_trapezoidal(0.32, 0.22, 0.46, 0.24, 0.20, 0.07), Vector3(0.0, 0.57, 0.06), Vector3(-16.0, 0.0, 0.0), mat_tunica_osc)

	# Capa estrellada en punta trasera en CapePivot
	agregar_malla_custom(cape, "StarryCapeUpper", crear_prisma_trapezoidal(0.52, 0.034, 0.38, 0.038, 0.44, -0.015), Vector3(0.0, -0.22, 0.025), Vector3(-8.0, 0.0, 0.0), mat_tunica_osc)
	agregar_malla_custom(cape, "StarryCapeLower", crear_prisma_trapezoidal(0.24, 0.028, 0.52, 0.034, 0.46, -0.015), Vector3(0.0, -0.63, 0.085), Vector3(-11.0, 0.0, 0.0), mat_tunica_osc)
	_prism(cape, "CapeStar1", Vector3(0.06, 0.06, 0.016), Vector3(-0.10, -0.24, 0.05), mat_oro)
	_prism(cape, "CapeStar2", Vector3(0.06, 0.06, 0.016), Vector3(0.12, -0.44, 0.08), mat_oro)
	_prism(cape, "CapeStar3", Vector3(0.065, 0.065, 0.016), Vector3(0.0, -0.68, 0.11), mat_cristal)

	# Rostro sombreado, barba en cuña y sombrero de ala ancha irregular con copa doblada en 3 segmentos cónicos
	_sph(head, "ShadowHead", 0.13, 0.24, Vector3(0.0, 0.12, 0.0), mat_sombra, 7, 4)
	_box(head, "GlowingEyeL", Vector3(0.045, 0.026, 0.024), Vector3(-0.048, 0.14, -0.12), mat_ojo_cian, Vector3(0.0, 0.0, -8.0))
	_box(head, "GlowingEyeR", Vector3(0.045, 0.026, 0.024), Vector3(0.048, 0.14, -0.12), mat_ojo_cian, Vector3(0.0, 0.0, 8.0))
	_cyl(head, "TrimmedWhiteBeard", 0.095, 0.018, 0.20, Vector3(0.0, -0.02, -0.095), mat_barba, Vector3(12.0, 0.0, 0.0), 5)
	var ala: MeshInstance3D = _cyl(head, "WizardHatBrim", 0.34, 0.38, 0.032, Vector3(0.0, 0.20, 0.0), mat_tunica, Vector3(-6.0, 0.0, 4.0), 9)
	_cyl(ala, "WizardHatBand", 0.145, 0.165, 0.052, Vector3(0.0, 0.036, 0.0), mat_oro, Vector3.ZERO, 8)
	_prism(ala, "WizardHatBrooch", Vector3(0.06, 0.075, 0.036), Vector3(0.0, 0.04, -0.165), mat_cristal)
	_cyl(ala, "WizardHatConeLow", 0.098, 0.155, 0.125, Vector3(0.0, 0.105, 0.01), mat_tunica, Vector3(12.0, 0.0, 0.0), 8)
	_cyl(ala, "WizardHatConeMid", 0.050, 0.098, 0.115, Vector3(0.0, 0.185, 0.055), mat_tunica_osc, Vector3(32.0, 0.0, -6.0), 7)
	_cyl(ala, "WizardHatConeTip", 0.012, 0.050, 0.11, Vector3(-0.01, 0.225, 0.135), mat_tunica_osc, Vector3(68.0, 0.0, -10.0), 6)

	# Hombreras arcanas en pico hacia afuera y mangas acampanadas
	for lado_clave: String in ["l", "r"]:
		var signo: float = -1.0 if lado_clave == "l" else 1.0
		var arm: Node3D = p["arm_" + lado_clave] as Node3D
		var forearm: Node3D = p["forearm_" + lado_clave] as Node3D
		agregar_malla_custom(arm, "ArcaneShoulderTop", crear_prisma_trapezoidal(0.24, 0.23, 0.14, 0.16, 0.095), Vector3(signo * 0.055, 0.05, 0.0), Vector3(0.0, 0.0, -signo * 30.0), mat_tunica)
		agregar_malla_custom(arm, "ArcaneShoulderGold", crear_prisma_trapezoidal(0.22, 0.21, 0.15, 0.17, 0.048), Vector3(signo * 0.075, -0.015, 0.0), Vector3(0.0, 0.0, -signo * 32.0), mat_oro)
		_cyl(arm, "UpperSleeve", 0.070, 0.098, 0.26, Vector3(0.0, -0.14, 0.0), mat_tunica, Vector3.ZERO, 7)
		_cyl(forearm, "WideForearmSleeve", 0.095, 0.132, 0.22, Vector3(0.0, -0.12, 0.0), mat_tunica_osc, Vector3.ZERO, 7)
		_cyl(forearm, "SleeveGoldHem", 0.132, 0.136, 0.036, Vector3(0.0, -0.22, 0.0), mat_oro, Vector3.ZERO, 7)
		agregar_malla_custom(forearm, "SorcererHand", crear_prisma_trapezoidal(0.078, 0.088, 0.090, 0.096, 0.095), Vector3(0.0, -0.26, -0.01), Vector3.ZERO, mat_sombra)


static func _calcular_aabb_recursivo(nodo: Node, xform_actual: Transform3D, estado: Dictionary) -> void:
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		if mi.mesh != null:
			var aabb_loc: AABB = mi.get_aabb()
			if aabb_loc.size.length_squared() > 0.000001:
				var aabb_t: AABB = xform_actual * aabb_loc
				if not bool(estado["init"]):
					estado["aabb"] = aabb_t
					estado["init"] = true
				else:
					estado["aabb"] = (estado["aabb"] as AABB).merge(aabb_t)
	for hijo: Node in nodo.get_children():
		var xf_h: Transform3D = xform_actual
		if hijo is Node3D:
			xf_h = xform_actual * (hijo as Node3D).transform
		_calcular_aabb_recursivo(hijo, xf_h, estado)


static func _aplicar_material_override_recursivo(nodo: Node, mat_override: Material) -> void:
	if nodo is MeshInstance3D:
		(nodo as MeshInstance3D).material_override = mat_override
	for hijo: Node in nodo.get_children():
		_aplicar_material_override_recursivo(hijo, mat_override)


# ============================================================================
# 2. APLICACIÓN DE POSES SOBRE PIVOTES REALES Y LECTURA DE HAND SOCKETS
# ============================================================================

static func aplicar_pose_rig_heroe(contenedor: Node3D, datos_pose: Dictionary) -> void:
	if contenedor == null or not is_instance_valid(contenedor):
		return
	var piv_raw: Variant = contenedor.get_meta("rig_pivotes", null)
	if not (piv_raw is Dictionary):
		return
	var piv: Dictionary = piv_raw as Dictionary

	var walk_phase: float = float(datos_pose.get("walk_phase", 0.0))
	var walk_amount: float = clampf(float(datos_pose.get("walk_amount", 0.0)), 0.0, 1.5)
	var air_amount: float = clampf(float(datos_pose.get("air_amount", 0.0)), 0.0, 1.0)
	var slide_amount: float = clampf(float(datos_pose.get("slide_amount", 0.0)), 0.0, 1.0)
	var breathe_phase: float = float(datos_pose.get("breathe_phase", 0.0))
	var torso_twist: float = float(datos_pose.get("torso_twist", 0.0))
	var torso_pitch: float = float(datos_pose.get("torso_pitch", 0.0))
	var bloqueo_amount: float = clampf(float(datos_pose.get("bloqueo_amount", 0.0)), 0.0, 1.0)

	var es_dos_manos: bool = bool(datos_pose.get("es_dos_manos", false))
	var es_arco: bool = bool(datos_pose.get("es_arco", false))
	var tension_arco: float = clampf(float(datos_pose.get("tension_arco", 0.0)), 0.0, 1.0)
	var tipo_anim_ataque: String = str(datos_pose.get("tipo_anim_ataque", ""))
	var progreso_anim_ataque: float = clampf(float(datos_pose.get("progreso_anim_ataque", 0.0)), 0.0, 1.0)
	var mano_izq_ataque: bool = bool(datos_pose.get("mano_izq_ataque", false))
	var recoil_impacto: float = clampf(float(datos_pose.get("recoil_impacto", 0.0)), 0.0, 1.0)
	var carga_melee: float = clampf(float(datos_pose.get("carga_melee", 0.0)), 0.0, 1.0)

	var rot_der_var: Variant = datos_pose.get("right_arm_rot", Vector3(0.56, -0.25, -0.72))
	var rot_izq_var: Variant = datos_pose.get("left_arm_rot", Vector3(0.46, 0.28, 0.72))
	var rot_der: Vector3 = rot_der_var if rot_der_var is Vector3 else Vector3(0.56, -0.25, -0.72)
	var rot_izq: Vector3 = rot_izq_var if rot_izq_var is Vector3 else Vector3(0.46, 0.28, 0.72)

	var pelvis: Node3D = piv.get("pelvis", null) as Node3D
	var torso: Node3D = piv.get("torso", null) as Node3D
	var head: Node3D = piv.get("head", null) as Node3D
	var cape: Node3D = piv.get("cape", null) as Node3D
	var leg_l: Node3D = piv.get("leg_l", null) as Node3D
	var shin_l: Node3D = piv.get("shin_l", null) as Node3D
	var leg_r: Node3D = piv.get("leg_r", null) as Node3D
	var shin_r: Node3D = piv.get("shin_r", null) as Node3D
	var arm_r: Node3D = piv.get("arm_r", null) as Node3D
	var forearm_r: Node3D = piv.get("forearm_r", null) as Node3D
	var arm_l: Node3D = piv.get("arm_l", null) as Node3D
	var forearm_l: Node3D = piv.get("forearm_l", null) as Node3D

	var inv_slide: float = 1.0 - slide_amount
	var walk_eff: float = minf(1.2, walk_amount) * inv_slide
	var sin_paso: float = sin(walk_phase)
	var cos_paso: float = cos(walk_phase)

	# Pesos de curva de 3 fases para ataques 3P (wind-up 0.00..0.25, strike 0.25..0.62, follow-through 0.62..1.00)
	var tiene_anim_3f: bool = (not tipo_anim_ataque.is_empty()) and progreso_anim_ataque > 0.001 and slide_amount < 0.5
	var w_windup: float = 0.0
	var w_strike: float = 0.0
	var w_follow: float = 0.0
	if tiene_anim_3f:
		if progreso_anim_ataque < 0.25:
			w_windup = sin((progreso_anim_ataque / 0.25) * (PI * 0.5))
		elif progreso_anim_ataque < 0.62:
			var t_s: float = (progreso_anim_ataque - 0.25) / 0.37
			w_windup = 1.0 - t_s
			w_strike = sin(t_s * (PI * 0.5))
		else:
			var t_f: float = (progreso_anim_ataque - 0.62) / 0.38
			w_strike = cos(t_f * (PI * 0.5))
			w_follow = sin(t_f * PI) * 0.35

	var hip_twist_atq: float = 0.0
	var torso_twist_extra: float = 0.0
	var torso_pitch_extra: float = 0.0

	if tiene_anim_3f and not es_arco:
		match tipo_anim_ataque:
			"melee_swing", "swing":
				# Derecha (-Y) en preparación y barrido hacia la izquierda (+Y) al descargar, coherente con 1P
				if mano_izq_ataque:
					hip_twist_atq = 0.08 * w_windup - 0.22 * w_strike - 0.06 * w_follow
					torso_twist_extra = 0.16 * w_windup - 0.52 * w_strike - 0.12 * w_follow
				else:
					hip_twist_atq = -0.16 * w_windup + 0.26 * w_strike + 0.08 * w_follow
					torso_twist_extra = -0.36 * w_windup + 0.58 * w_strike + 0.14 * w_follow
				torso_pitch_extra = 0.10 * w_windup - 0.18 * w_strike
			"melee_heavy":
				hip_twist_atq = -0.22 * w_windup + 0.32 * w_strike + 0.10 * w_follow
				torso_twist_extra = -0.44 * w_windup + 0.64 * w_strike + 0.18 * w_follow
				torso_pitch_extra = 0.24 * w_windup - 0.34 * w_strike - 0.08 * w_follow
			"melee_thrust", "thrust":
				hip_twist_atq = -0.20 * w_windup + 0.28 * w_strike
				torso_twist_extra = -0.34 * w_windup + 0.48 * w_strike
				torso_pitch_extra = 0.06 * w_windup - 0.26 * w_strike
			"throw", "ranged_shoot":
				hip_twist_atq = -0.18 * w_windup + 0.24 * w_strike
				torso_twist_extra = -0.32 * w_windup + 0.42 * w_strike
				torso_pitch_extra = 0.14 * w_windup - 0.16 * w_strike
			"cast":
				torso_pitch_extra = 0.14 * w_windup - 0.10 * w_strike
				torso_twist_extra = -0.16 * w_windup + 0.20 * w_strike
			"parry":
				hip_twist_atq = -0.14 * w_windup + 0.22 * w_strike
				torso_twist_extra = -0.16 * w_windup + 0.38 * w_strike
				torso_pitch_extra = -0.06 * w_strike
			"block":
				torso_twist_extra = 0.16 * (w_windup + w_strike)

	# Pelvis: bob de carrera, descenso defensivo (-0.06 m en bloqueo) y postura atlética limpia de deslizamiento
	var pelvis_base_y: float = float(contenedor.get_meta("pelvis_base_y", 0.86))
	var bob_walk: float = absf(cos_paso) * 0.032 * minf(1.0, walk_eff)
	var drop_bloqueo: float = -0.06 * bloqueo_amount * inv_slide
	if pelvis != null:
		var pelvis_pos_base: Vector3 = Vector3(0.0, pelvis_base_y + bob_walk + drop_bloqueo, 0.0)
		var pelvis_rot_base: Vector3 = Vector3(
			-0.04 * bloqueo_amount + 0.06 * recoil_impacto,
			-sin_paso * 0.08 * minf(1.0, walk_eff) + hip_twist_atq,
			0.0
		)
		pelvis.position = pelvis_pos_base.lerp(Vector3(0.0, 0.40, 0.06), slide_amount)
		pelvis.rotation = pelvis_rot_base.lerp(Vector3(deg_to_rad(14.0), deg_to_rad(-16.0), deg_to_rad(-4.0)), slide_amount)

	# Piernas y rodillas: marcha, aire, postura defensiva y deslizamiento anatómico sin hundir botas bajo y = 0.0
	var leg_r_x_norm: float = sin_paso * 0.62 * walk_eff + air_amount * 0.32 * inv_slide - 0.14 * bloqueo_amount * inv_slide
	var leg_l_x_norm: float = -sin_paso * 0.62 * walk_eff - air_amount * 0.14 * inv_slide + 0.26 * bloqueo_amount * inv_slide
	var shin_r_x_norm: float = -maxf(0.0, cos_paso) * 0.85 * minf(1.0, walk_eff) - air_amount * 0.55 * inv_slide - 0.26 * bloqueo_amount * inv_slide
	var shin_l_x_norm: float = -maxf(0.0, -cos_paso) * 0.85 * minf(1.0, walk_eff) - air_amount * 0.35 * inv_slide - 0.36 * bloqueo_amount * inv_slide

	if leg_r != null:
		var leg_r_base: Vector3 = Vector3(leg_r_x_norm, 0.0, 0.06 * bloqueo_amount)
		leg_r.rotation = leg_r_base.lerp(Vector3(deg_to_rad(68.0), deg_to_rad(-6.0), deg_to_rad(4.0)), slide_amount)
	if shin_r != null:
		shin_r.rotation = Vector3(shin_r_x_norm, 0.0, 0.0).lerp(Vector3(deg_to_rad(-16.0), 0.0, 0.0), slide_amount)
	if leg_l != null:
		var leg_l_base: Vector3 = Vector3(leg_l_x_norm, 0.0, -0.06 * bloqueo_amount)
		leg_l.rotation = leg_l_base.lerp(Vector3(deg_to_rad(12.0), deg_to_rad(16.0), deg_to_rad(-14.0)), slide_amount)
	if shin_l != null:
		shin_l.rotation = Vector3(shin_l_x_norm, 0.0, 0.0).lerp(Vector3(deg_to_rad(-102.0), 0.0, 0.0), slide_amount)

	# Torso y cabeza: torsión de combate, arco lateral (-24°), carga melee hacia la derecha (-34°) y deslizamiento limpio
	var torso_pitch_base: float = torso_pitch + torso_pitch_extra - 0.08 * minf(1.0, walk_eff) - 0.08 * bloqueo_amount + 0.18 * recoil_impacto
	var torso_twist_base: float = torso_twist + torso_twist_extra + 0.16 * bloqueo_amount
	var factor_carga_melee: float = 0.0
	if es_arco and slide_amount < 0.5:
		torso_twist_base = lerpf(deg_to_rad(-18.0), deg_to_rad(-28.0), tension_arco)
		torso_pitch_base = -0.04 * minf(1.0, walk_eff) + 0.04 * tension_arco + 0.14 * recoil_impacto
	elif carga_melee > 0.001 and slide_amount < 0.5:
		factor_carga_melee = clampf(0.28 + 0.72 * carga_melee, 0.0, 1.0)
		torso_twist_base = lerpf(torso_twist_base, deg_to_rad(-34.0), factor_carga_melee)
		torso_pitch_base = lerpf(torso_pitch_base, deg_to_rad(8.0), factor_carga_melee)

	var torso_rot_base: Vector3 = Vector3(torso_pitch_base, torso_twist_base, -0.06 * recoil_impacto)
	var torso_rot_final: Vector3 = torso_rot_base.lerp(Vector3(deg_to_rad(16.0), deg_to_rad(14.0), deg_to_rad(4.0)), slide_amount)
	if torso != null:
		torso.position.y = 0.06 + sin(breathe_phase) * 0.008 * inv_slide
		torso.rotation = torso_rot_final

	if head != null:
		var head_yaw_base: float = clampf(-torso_twist_base * (0.90 if es_arco else 0.55), -0.60, 0.60)
		if factor_carga_melee > 0.001:
			head_yaw_base = deg_to_rad(28.0) * factor_carga_melee
		var head_rot_base: Vector3 = Vector3(-torso_pitch_base * 0.40, head_yaw_base, 0.0)
		head.rotation = head_rot_base.lerp(Vector3(deg_to_rad(-24.0), deg_to_rad(4.0), 0.0), slide_amount)

	# Capa ondeando hacia atrás con la velocidad o barrida durante el deslizamiento
	if cape != null:
		var onda_capa: float = sin(breathe_phase * 2.2 + walk_phase) * 0.08
		var ang_capa_norm: float = clampf(-0.06 - 0.42 * minf(1.2, walk_eff) - 0.65 * air_amount * inv_slide - 0.20 * w_strike + onda_capa, -1.15, 0.15)
		cape.rotation = Vector3(lerpf(ang_capa_norm, deg_to_rad(-56.0), slide_amount), 0.0, 0.0)

	# Brazos y codos articulados (hombro + antebrazo)
	var arm_r_norm: Vector3 = Vector3(
		clampf(rot_der.x * 0.85, -1.15, 2.35),
		clampf(rot_der.y * 0.72, -1.05, 1.05),
		clampf((rot_der.z + 0.72) * 0.65 + 0.08, -0.75, 0.75)
	)
	var es_triunfo: bool = rot_der.x > 1.85
	var forearm_r_x_norm: float = 0.24 if es_triunfo else clampf(0.46 + maxf(0.0, rot_der.x - 0.50) * 0.34, 0.20, 1.32)
	var forearm_r_norm: Vector3 = Vector3(forearm_r_x_norm, clampf(rot_der.y * 0.25, -0.45, 0.45), 0.0)

	var arm_l_norm: Vector3 = Vector3(
		clampf(rot_izq.x * 0.85, -1.15, 2.20),
		clampf(rot_izq.y * 0.85, -1.10, 1.10),
		clampf((rot_izq.z - 0.72) * 0.65 - 0.08, -0.75, 0.75)
	)
	var factor_bloq_ef: float = maxf(bloqueo_amount, clampf((rot_izq.x - 0.85) * 2.2, 0.0, 1.0))
	var forearm_l_norm: Vector3 = Vector3(
		clampf(0.44 + maxf(0.0, rot_izq.x - 0.42) * 0.42 + factor_bloq_ef * 0.44, 0.20, 1.56),
		clampf(factor_bloq_ef * 0.52 + maxf(0.0, rot_izq.y - 0.28) * 0.40, -0.60, 0.95),
		0.0
	)

	# Postura dedicada de Arco (brazo izquierdo firme hacia -Z, brazo derecho tensa cuerda hacia mentón/hombro)
	if es_arco and slide_amount < 0.5:
		arm_l_norm = Vector3(deg_to_rad(84.0), deg_to_rad(10.0), deg_to_rad(8.0))
		forearm_l_norm = Vector3(deg_to_rad(8.0), deg_to_rad(4.0), 0.0)
		var arm_r_reposo_arco: Vector3 = Vector3(deg_to_rad(72.0), deg_to_rad(28.0), deg_to_rad(-12.0))
		var arm_r_tenso_arco: Vector3 = Vector3(deg_to_rad(38.0), deg_to_rad(-44.0), deg_to_rad(-48.0))
		var fore_r_reposo_arco: Vector3 = Vector3(deg_to_rad(56.0), deg_to_rad(-24.0), 0.0)
		var fore_r_tenso_arco: Vector3 = Vector3(deg_to_rad(116.0), deg_to_rad(-34.0), 0.0)
		arm_r_norm = arm_r_reposo_arco.lerp(arm_r_tenso_arco, tension_arco)
		forearm_r_norm = fore_r_reposo_arco.lerp(fore_r_tenso_arco, tension_arco)
		if tiene_anim_3f and tipo_anim_ataque in ["ranged_shoot", "throw"]:
			arm_r_norm += Vector3(deg_to_rad(-14.0) * w_strike, deg_to_rad(-18.0) * w_strike, deg_to_rad(-12.0) * w_strike)

	# Postura dedicada a 2 manos (claymore, martillo_dos_manos, hacha_doble_filo): mano izquierda acompaña el mango
	elif es_dos_manos and slide_amount < 0.5 and not es_triunfo:
		var guardia_r_2h: Vector3 = Vector3(0.76, 0.34, -0.20)
		var guardia_fr_2h: Vector3 = Vector3(0.64, 0.28, 0.0)
		var guardia_l_2h: Vector3 = Vector3(0.68, -0.62, 0.42)
		var guardia_fl_2h: Vector3 = Vector3(0.68, -0.45, 0.0)
		var balanceo_2h: float = sin_paso * 0.14 * minf(1.0, walk_eff)
		arm_r_norm = guardia_r_2h + Vector3(balanceo_2h, 0.0, 0.0)
		forearm_r_norm = guardia_fr_2h
		arm_l_norm = guardia_l_2h + Vector3(balanceo_2h, 0.0, 0.0)
		forearm_l_norm = guardia_fl_2h

		if bloqueo_amount > 0.01:
			arm_r_norm = arm_r_norm.lerp(Vector3(1.12, 0.46, -0.32), bloqueo_amount)
			forearm_r_norm = forearm_r_norm.lerp(Vector3(0.84, 0.38, 0.0), bloqueo_amount)
			arm_l_norm = arm_l_norm.lerp(Vector3(1.04, -0.58, 0.48), bloqueo_amount)
			forearm_l_norm = forearm_l_norm.lerp(Vector3(0.86, -0.46, 0.0), bloqueo_amount)

	# Carga melee 3P alineada a la derecha (coherente con 1P): abre hombro derecho y acompaña 2H si aplica
	if factor_carga_melee > 0.001 and not es_arco and slide_amount < 0.5:
		arm_r_norm = arm_r_norm.lerp(Vector3(deg_to_rad(-24.0), deg_to_rad(-32.0), deg_to_rad(42.0)), factor_carga_melee)
		forearm_r_norm = forearm_r_norm.lerp(Vector3(deg_to_rad(46.0), 0.0, deg_to_rad(14.0)), factor_carga_melee)
		if es_dos_manos:
			arm_l_norm = arm_l_norm.lerp(Vector3(deg_to_rad(48.0), deg_to_rad(-52.0), deg_to_rad(26.0)), factor_carga_melee)
			forearm_l_norm = forearm_l_norm.lerp(Vector3(deg_to_rad(56.0), deg_to_rad(-32.0), 0.0), factor_carga_melee)

	# Aplicación de curvas de 3 fases sobre los brazos
	if tiene_anim_3f and not es_arco:
		match tipo_anim_ataque:
			"melee_swing", "swing":
				if mano_izq_ataque:
					arm_l_norm += Vector3(0.84 * w_windup + 0.52 * w_strike - 0.16 * w_follow, 0.08 * w_windup - 0.62 * w_strike, -0.14 * w_windup + 0.26 * w_strike)
					forearm_l_norm += Vector3(0.14 * w_windup - 0.24 * w_strike, 0.0, 0.0)
				else:
					arm_r_norm += Vector3(0.96 * w_windup + 0.42 * w_strike - 0.18 * w_follow, -0.32 * w_windup + 0.74 * w_strike, 0.30 * w_windup - 0.34 * w_strike)
					forearm_r_norm += Vector3(0.34 * w_windup - 0.24 * w_strike, 0.0, 0.0)
					if es_dos_manos:
						arm_l_norm += Vector3(0.86 * w_windup + 0.36 * w_strike - 0.14 * w_follow, -0.22 * w_windup + 0.58 * w_strike, 0.18 * w_windup - 0.18 * w_strike)
						forearm_l_norm += Vector3(0.28 * w_windup - 0.18 * w_strike, 0.0, 0.0)
			"melee_heavy":
				# Descarga barriendo de derecha (-Y/+Z) a izquierda (+Y/-Z) igual que 1P
				arm_r_norm += Vector3(1.38 * w_windup - 0.38 * w_strike - 0.22 * w_follow, -0.34 * w_windup + 0.64 * w_strike, 0.32 * w_windup - 0.30 * w_strike)
				forearm_r_norm += Vector3(0.42 * w_windup - 0.32 * w_strike, 0.0, 0.0)
				if es_dos_manos:
					arm_l_norm += Vector3(1.26 * w_windup - 0.32 * w_strike - 0.18 * w_follow, -0.24 * w_windup + 0.48 * w_strike, 0.20 * w_windup - 0.18 * w_strike)
					forearm_l_norm += Vector3(0.36 * w_windup - 0.24 * w_strike, 0.0, 0.0)
			"melee_thrust", "thrust":
				arm_r_norm += Vector3(0.25 * w_windup + 1.08 * w_strike - 0.10 * w_follow, -0.35 * w_windup + 0.18 * w_strike, 0.14 * w_windup - 0.14 * w_strike)
				forearm_r_norm += Vector3(0.55 * w_windup - 0.40 * w_strike, 0.0, 0.0)
			"throw", "ranged_shoot":
				arm_r_norm += Vector3(1.28 * w_windup + 0.22 * w_strike - 0.20 * w_follow, -0.28 * w_windup + 0.24 * w_strike, 0.22 * w_windup - 0.18 * w_strike)
				forearm_r_norm += Vector3(0.45 * w_windup - 0.36 * w_strike, 0.0, 0.0)
			"cast":
				arm_r_norm += Vector3(1.12 * w_windup + 0.68 * w_strike - 0.10 * w_follow, -0.10 * w_windup + 0.16 * w_strike, -0.14 * w_windup + 0.22 * w_strike)
				forearm_r_norm += Vector3(0.28 * w_windup - 0.30 * w_strike, 0.0, 0.0)
				arm_l_norm += Vector3(0.42 * w_windup + 0.32 * w_strike, 0.10 * w_strike, -0.12 * w_strike)
			"parry":
				arm_l_norm = arm_l_norm.lerp(Vector3(1.36, 0.22, 0.28), w_windup + w_strike)
				forearm_l_norm = forearm_l_norm.lerp(Vector3(1.06, 0.42, 0.0), w_windup + w_strike)
				arm_r_norm += Vector3(0.32 * w_strike, -0.20 * w_strike, 0.16 * w_strike)
			"block":
				arm_l_norm = arm_l_norm.lerp(Vector3(1.22, 0.48, 0.32), maxf(bloqueo_amount, w_windup + w_strike))
				forearm_l_norm = forearm_l_norm.lerp(Vector3(1.04, 0.56, 0.0), maxf(bloqueo_amount, w_windup + w_strike))

	# Elevación defensiva sólida del escudo/brazo izquierdo en bloqueo continuo (sin pisar pose de 2 manos o arco)
	if bloqueo_amount > 0.01 and not es_dos_manos and not es_arco and slide_amount < 0.5:
		arm_l_norm = arm_l_norm.lerp(Vector3(1.22, 0.46, 0.28), bloqueo_amount * 0.85)
		forearm_l_norm = forearm_l_norm.lerp(Vector3(1.04, 0.56, 0.0), bloqueo_amount * 0.85)

	# Absorción de impacto (bloqueo o golpe recibido)
	if recoil_impacto > 0.001 and slide_amount < 0.5:
		arm_l_norm.x -= 0.22 * recoil_impacto
		arm_r_norm.x -= 0.16 * recoil_impacto
		forearm_l_norm.x += 0.14 * recoil_impacto

	if arm_r != null:
		arm_r.rotation = arm_r_norm.lerp(Vector3(deg_to_rad(-28.0), deg_to_rad(-22.0), deg_to_rad(30.0)), slide_amount)
	if forearm_r != null:
		forearm_r.rotation = forearm_r_norm.lerp(Vector3(deg_to_rad(28.0), 0.0, 0.0), slide_amount)
	if arm_l != null:
		arm_l.rotation = arm_l_norm.lerp(Vector3(deg_to_rad(48.0), deg_to_rad(18.0), deg_to_rad(-14.0)), slide_amount)
	if forearm_l != null:
		forearm_l.rotation = forearm_l_norm.lerp(Vector3(deg_to_rad(34.0), 0.0, 0.0), slide_amount)

	contenedor.set_meta("ultima_pose_rig", datos_pose.duplicate())


static func obtener_transform_mano_rig(contenedor: Node3D, es_mano_derecha: bool) -> Transform3D:
	if contenedor == null or not is_instance_valid(contenedor):
		return Transform3D.IDENTITY
	var piv_raw: Variant = contenedor.get_meta("rig_pivotes", null)
	if not (piv_raw is Dictionary):
		return Transform3D.IDENTITY
	var piv: Dictionary = piv_raw as Dictionary
	var pelvis: Node3D = piv.get("pelvis", null) as Node3D
	var torso: Node3D = piv.get("torso", null) as Node3D
	var arm: Node3D = piv.get("arm_r" if es_mano_derecha else "arm_l", null) as Node3D
	var forearm: Node3D = piv.get("forearm_r" if es_mano_derecha else "forearm_l", null) as Node3D
	var hand: Node3D = piv.get("hand_r" if es_mano_derecha else "hand_l", null) as Node3D
	if pelvis == null or torso == null or arm == null or forearm == null or hand == null:
		return Transform3D.IDENTITY
	return pelvis.transform * torso.transform * arm.transform * forearm.transform * hand.transform


# ============================================================================
# 3. ARMAS DETALLADAS LOW-POLY (16 ARMAS JUGABLES + 3 ESCUDOS)
# ============================================================================

static func construir_escudo_detallado(escudo_o_id: Variant) -> Node3D:
	var id_escudo: String = "espada_escudo_inicial"
	if escudo_o_id is WeaponData:
		id_escudo = (escudo_o_id as WeaponData).id
	elif escudo_o_id is Dictionary:
		id_escudo = str((escudo_o_id as Dictionary).get("id", "espada_escudo_inicial"))
	elif escudo_o_id != null:
		id_escudo = str(escudo_o_id)

	var clave: String = id_escudo.to_lower()
	var raiz: Node3D = Node3D.new()
	raiz.name = "ProcShield_" + id_escudo

	var mat_acero: StandardMaterial3D = _crear_mat(Color(0.76, 0.80, 0.86, 1.0), 0.34, 0.80)
	var mat_acero_osc: StandardMaterial3D = _crear_mat(Color(0.32, 0.36, 0.42, 1.0), 0.45, 0.72)
	var mat_oro: StandardMaterial3D = _crear_mat(Color(0.92, 0.74, 0.24, 1.0), 0.30, 0.82)
	var mat_roble: StandardMaterial3D = _crear_mat(Color(0.46, 0.30, 0.16, 1.0), 0.88)
	var mat_roble_osc: StandardMaterial3D = _crear_mat(Color(0.34, 0.21, 0.11, 1.0), 0.90)
	var mat_azul: StandardMaterial3D = _crear_mat(Color(0.16, 0.30, 0.58, 1.0), 0.75)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.28, 0.16, 0.09, 1.0), 0.90)
	var mat_runa: StandardMaterial3D = _crear_mat(Color(0.32, 0.88, 1.0, 1.0), 0.18, 0.0, true)

	if clave.contains("escudo_magico") or clave.contains("magic") or clave.contains("mágic"):
		# Escudo rúnico octogonal con filigrana dorada, gema prismática cian y 4 runas brillantes
		_cyl(raiz, "RunicShieldOctagon", 0.29, 0.29, 0.055, Vector3.ZERO, mat_azul, Vector3(90.0, 0.0, 22.5), 8)
		_cyl(raiz, "RunicShieldGoldRim", 0.315, 0.315, 0.04, Vector3(0.0, 0.0, 0.008), mat_oro, Vector3(90.0, 0.0, 22.5), 8)
		_box(raiz, "FiligreeCrossH", Vector3(0.46, 0.045, 0.068), Vector3.ZERO, mat_oro)
		_box(raiz, "FiligreeCrossV", Vector3(0.045, 0.46, 0.068), Vector3.ZERO, mat_oro)
		_sph(raiz, "MagicCenterGem", 0.095, 0.19, Vector3(0.0, 0.0, -0.045), mat_runa, 6, 3)
		for pos_r: Vector3 in [Vector3(-0.14, 0.14, -0.036), Vector3(0.14, 0.14, -0.036), Vector3(-0.14, -0.14, -0.036), Vector3(0.14, -0.14, -0.036)]:
			_box(raiz, "SideRune", Vector3(0.045, 0.045, 0.02), pos_r, mat_runa, Vector3(0.0, 0.0, 45.0))
		_box(raiz, "RearGripStrap", Vector3(0.045, 0.22, 0.05), Vector3(0.0, 0.0, 0.048), mat_cuero)
	elif clave.contains("escudo_madera") or clave.contains("madera"):
		# Rodela circular de 3 tablones de roble, aro perimetral de hierro con 8 remaches y umbo abovedado
		_cyl(raiz, "WoodBucklerBase", 0.26, 0.26, 0.045, Vector3.ZERO, mat_roble, Vector3(90.0, 0.0, 0.0), 12)
		_box(raiz, "PlankSeamL", Vector3(0.018, 0.46, 0.052), Vector3(-0.09, 0.0, 0.0), mat_roble_osc)
		_box(raiz, "PlankSeamR", Vector3(0.018, 0.46, 0.052), Vector3(0.09, 0.0, 0.0), mat_roble_osc)
		_cyl(raiz, "IronPerimeterRim", 0.28, 0.28, 0.036, Vector3(0.0, 0.0, 0.004), mat_acero_osc, Vector3(90.0, 0.0, 0.0), 12)
		_sph(raiz, "ShieldBoss", 0.075, 0.11, Vector3(0.0, 0.0, -0.032), mat_acero, 8, 4)
		for idx_rem: int in range(8):
			var ang_rem: float = float(idx_rem) * (TAU / 8.0)
			_sph(raiz, "RimRivet_%d" % idx_rem, 0.018, 0.036, Vector3(cos(ang_rem) * 0.245, sin(ang_rem) * 0.245, -0.026), mat_acero, 5, 3)
		_box(raiz, "RearHandleWood", Vector3(0.045, 0.22, 0.05), Vector3(0.0, 0.0, 0.045), mat_cuero)
	else:
		# Escudo heráldico (heater shield) en capas con marco de acero remachado, cruz dorada y umbo
		_box(raiz, "HeaterTopPlate", Vector3(0.40, 0.30, 0.045), Vector3(0.0, 0.11, 0.0), mat_azul)
		_prism(raiz, "HeaterLowerTip", Vector3(0.40, 0.24, 0.045), Vector3(0.0, -0.16, 0.0), mat_azul, Vector3(0.0, 0.0, 180.0))
		_box(raiz, "SteelFrameTop", Vector3(0.44, 0.045, 0.06), Vector3(0.0, 0.255, 0.0), mat_acero)
		_box(raiz, "SteelFrameL", Vector3(0.045, 0.31, 0.06), Vector3(-0.20, 0.11, 0.0), mat_acero)
		_box(raiz, "SteelFrameR", Vector3(0.045, 0.31, 0.06), Vector3(0.20, 0.11, 0.0), mat_acero)
		_box(raiz, "HeraldicCrossV", Vector3(0.065, 0.44, 0.058), Vector3(0.0, 0.02, -0.005), mat_oro)
		_box(raiz, "HeraldicCrossH", Vector3(0.32, 0.065, 0.058), Vector3(0.0, 0.10, -0.005), mat_oro)
		_sph(raiz, "HeraldicBoss", 0.058, 0.095, Vector3(0.0, 0.10, -0.036), mat_acero, 7, 4)
		for pos_rv: Vector3 in [Vector3(-0.18, 0.23, -0.032), Vector3(0.18, 0.23, -0.032), Vector3(-0.18, -0.02, -0.032), Vector3(0.18, -0.02, -0.032)]:
			_sph(raiz, "ShieldRivet", 0.016, 0.032, pos_rv, mat_oro, 5, 3)
		_box(raiz, "RearStrapTop", Vector3(0.18, 0.045, 0.05), Vector3(0.0, 0.08, 0.042), mat_cuero)
		_box(raiz, "RearStrapBot", Vector3(0.18, 0.045, 0.05), Vector3(0.0, -0.08, 0.042), mat_cuero)

	return raiz


static func construir_arma_detallada(arma_o_id: Variant, nombre_fallback: String = "") -> Node3D:
	var id_arma: String = ""
	var nombre_arma: String = ""
	var efectos_elementales: Dictionary = {}

	if arma_o_id is WeaponData:
		var wd: WeaponData = arma_o_id as WeaponData
		id_arma = wd.id
		nombre_arma = wd.nombre
		efectos_elementales = wd.efectos_elementales
	elif arma_o_id is Dictionary:
		var dd: Dictionary = arma_o_id as Dictionary
		id_arma = str(dd.get("id", ""))
		nombre_arma = str(dd.get("nombre", ""))
		var eff_raw: Variant = dd.get("efectos_elementales", {})
		if eff_raw is Dictionary:
			efectos_elementales = eff_raw as Dictionary
	else:
		id_arma = str(arma_o_id)
		nombre_arma = nombre_fallback

	var clave: String = (id_arma + "_" + nombre_arma).to_lower()
	var raiz: Node3D = Node3D.new()
	raiz.name = "ProcWeapon_" + (id_arma if not id_arma.is_empty() else "Custom")

	var mat_acero: StandardMaterial3D = _crear_mat(Color(0.82, 0.86, 0.92, 1.0), 0.28, 0.85)
	var mat_acero_osc: StandardMaterial3D = _crear_mat(Color(0.36, 0.40, 0.46, 1.0), 0.42, 0.76)
	var mat_hierro: StandardMaterial3D = _crear_mat(Color(0.24, 0.26, 0.30, 1.0), 0.52, 0.70)
	var mat_oro: StandardMaterial3D = _crear_mat(Color(0.92, 0.74, 0.24, 1.0), 0.30, 0.82)
	var mat_bronce: StandardMaterial3D = _crear_mat(Color(0.76, 0.50, 0.22, 1.0), 0.38, 0.74)
	var mat_madera: StandardMaterial3D = _crear_mat(Color(0.46, 0.29, 0.15, 1.0), 0.88)
	var mat_ebano: StandardMaterial3D = _crear_mat(Color(0.18, 0.12, 0.10, 1.0), 0.78)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.30, 0.18, 0.10, 1.0), 0.90)
	var mat_hueso: StandardMaterial3D = _crear_mat(Color(0.90, 0.86, 0.75, 1.0), 0.72)
	var mat_pluma: StandardMaterial3D = _crear_mat(Color(0.86, 0.16, 0.16, 1.0), 0.85)
	var mat_cuerda: StandardMaterial3D = _crear_mat(Color(0.84, 0.78, 0.64, 1.0), 0.90)
	var mat_magia: StandardMaterial3D = _crear_mat(Color(0.30, 0.84, 1.0, 1.0), 0.16, 0.0, true)
	var mat_fuego: StandardMaterial3D = _crear_mat(Color(1.0, 0.45, 0.08, 1.0), 0.18, 0.0, true)
	var mat_morado: StandardMaterial3D = _crear_mat(Color(0.34, 0.12, 0.44, 1.0), 0.85)
	var mat_pergamino: StandardMaterial3D = _crear_mat(Color(0.92, 0.86, 0.70, 1.0), 0.92)

	if clave.contains("claymore"):
		# Empuñadura larga a dos manos, pomo pesado, guarda en V hacia la hoja, ricasso y hoja biselada en diamante
		_cyl(raiz, "PommelWeight", 0.048, 0.042, 0.07, Vector3(0.0, -0.22, 0.0), mat_oro, Vector3.ZERO, 8)
		_cyl(raiz, "TwoHandGrip", 0.026, 0.028, 0.28, Vector3(0.0, -0.05, 0.0), mat_cuero, Vector3.ZERO, 8)
		agregar_malla_custom(raiz, "GuardCenter", crear_prisma_trapezoidal(0.14, 0.07, 0.11, 0.06, 0.055), Vector3(0.0, 0.10, 0.0), Vector3.ZERO, mat_acero_osc)
		agregar_malla_custom(raiz, "GuardQuillonL", crear_prisma_trapezoidal(0.18, 0.05, 0.14, 0.04, 0.042), Vector3(-0.14, 0.14, 0.0), Vector3(0.0, 0.0, -24.0), mat_acero_osc)
		agregar_malla_custom(raiz, "GuardQuillonR", crear_prisma_trapezoidal(0.18, 0.05, 0.14, 0.04, 0.042), Vector3(0.14, 0.14, 0.0), Vector3(0.0, 0.0, 24.0), mat_acero_osc)
		_sph(raiz, "GuardTipL", 0.03, 0.06, Vector3(-0.23, 0.18, 0.0), mat_oro, 6, 3)
		_sph(raiz, "GuardTipR", 0.03, 0.06, Vector3(0.23, 0.18, 0.0), mat_oro, 6, 3)
		agregar_malla_custom(raiz, "RicassoWrap", crear_prisma_trapezoidal(0.095, 0.040, 0.088, 0.036, 0.14), Vector3(0.0, 0.19, 0.0), Vector3.ZERO, mat_cuero)
		agregar_malla_custom(raiz, "BladeMain", crear_hoja_biselada(0.125, 0.092, 0.038, 0.84, 0.20), Vector3(0.0, 0.24, 0.0), Vector3.ZERO, mat_acero)
		agregar_malla_custom(raiz, "BladeFuller", crear_prisma_trapezoidal(0.034, 0.042, 0.022, 0.034, 0.72), Vector3(0.0, 0.62, 0.0), Vector3.ZERO, mat_acero_osc)

	elif clave.contains("esgrima"):
		# Cazoleta dorada elaborada, empuñadura fina y hoja larga estrecha biselada en diamante
		_sph(raiz, "RapierPommel", 0.032, 0.064, Vector3(0.0, -0.15, 0.0), mat_oro, 7, 4)
		_cyl(raiz, "RapierGrip", 0.02, 0.022, 0.18, Vector3(0.0, -0.04, 0.0), mat_cuero, Vector3.ZERO, 8)
		_cyl(raiz, "CupHilt", 0.10, 0.035, 0.11, Vector3(0.0, 0.06, 0.0), mat_oro, Vector3.ZERO, 10)
		_box(raiz, "KnuckleBow", Vector3(0.02, 0.19, 0.02), Vector3(0.0, -0.04, -0.075), mat_oro)
		_box(raiz, "RapierCrossbar", Vector3(0.24, 0.022, 0.022), Vector3(0.0, 0.08, 0.0), mat_oro)
		agregar_malla_custom(raiz, "RapierBlade", crear_hoja_biselada(0.036, 0.018, 0.028, 0.88, 0.16), Vector3(0.0, 0.10, 0.0), Vector3.ZERO, mat_acero)
		agregar_malla_custom(raiz, "RapierFuller", crear_prisma_trapezoidal(0.014, 0.032, 0.008, 0.024, 0.68), Vector3(0.0, 0.48, 0.0), Vector3.ZERO, mat_acero_osc)

	elif clave.contains("espada") or clave.contains("escudo_magico") or clave.contains("escudo_madera") or clave.contains("escudo"):
		# Espada caballeresca: pomo facetado dorado, cuero, guarda en cruz con remates cónicos y hoja biselada en diamante
		_sph(raiz, "Pommel", 0.038, 0.072, Vector3(0.0, -0.16, 0.0), mat_oro, 6, 3)
		_cyl(raiz, "Hilt", 0.024, 0.026, 0.20, Vector3(0.0, -0.04, 0.0), mat_cuero, Vector3.ZERO, 8)
		_cyl(raiz, "HiltRing", 0.030, 0.030, 0.025, Vector3(0.0, -0.04, 0.0), mat_oro, Vector3.ZERO, 8)
		agregar_malla_custom(raiz, "GuardBar", crear_prisma_trapezoidal(0.27, 0.055, 0.24, 0.048, 0.042), Vector3(0.0, 0.06, 0.0), Vector3.ZERO, mat_oro)
		_cyl(raiz, "GuardFinialL", 0.012, 0.028, 0.06, Vector3(-0.15, 0.06, 0.0), mat_oro, Vector3(0.0, 0.0, 90.0), 6)
		_cyl(raiz, "GuardFinialR", 0.012, 0.028, 0.06, Vector3(0.15, 0.06, 0.0), mat_oro, Vector3(0.0, 0.0, -90.0), 6)
		agregar_malla_custom(raiz, "Blade", crear_hoja_biselada(0.080, 0.056, 0.032, 0.72, 0.17), Vector3(0.0, 0.08, 0.0), Vector3.ZERO, mat_acero)
		agregar_malla_custom(raiz, "BladeFuller", crear_prisma_trapezoidal(0.024, 0.034, 0.014, 0.026, 0.58), Vector3(0.0, 0.40, 0.0), Vector3.ZERO, mat_acero_osc)

	elif clave.contains("arco"):
		# Arco compuesto facetado con cuerda articulada en V (BowStringTop/BowStringBottom) y BowNockPivot + BowArrowMesh
		agregar_malla_custom(raiz, "BowRiser", crear_prisma_trapezoidal(0.052, 0.068, 0.052, 0.068, 0.22), Vector3(0.0, 0.0, 0.0), Vector3.ZERO, mat_cuero)
		agregar_malla_custom(raiz, "BowUpperLimb1", crear_prisma_trapezoidal(0.048, 0.058, 0.040, 0.048, 0.28, 0.06), Vector3(0.0, 0.23, 0.015), Vector3.ZERO, mat_madera)
		agregar_malla_custom(raiz, "BowUpperLimb2", crear_prisma_trapezoidal(0.040, 0.048, 0.028, 0.036, 0.24, 0.10), Vector3(0.0, 0.46, 0.075), Vector3.ZERO, mat_madera)
		agregar_malla_custom(raiz, "BowLowerLimb1", crear_prisma_trapezoidal(0.040, 0.048, 0.048, 0.058, 0.28, -0.06), Vector3(0.0, -0.23, 0.075), Vector3.ZERO, mat_madera)
		agregar_malla_custom(raiz, "BowLowerLimb2", crear_prisma_trapezoidal(0.028, 0.036, 0.040, 0.048, 0.24, -0.10), Vector3(0.0, -0.46, 0.175), Vector3.ZERO, mat_madera)

		var tip_top: Node3D = _piv(raiz, "BowTipTop", Vector3(0.0, 0.58, 0.16))
		_cyl(tip_top, "BowTipTopHorn", 0.012, 0.024, 0.07, Vector3(0.0, 0.02, 0.0), mat_hueso, Vector3(24.0, 0.0, 0.0), 6)
		var tip_bot: Node3D = _piv(raiz, "BowTipBottom", Vector3(0.0, -0.58, 0.16))
		_cyl(tip_bot, "BowTipBottomHorn", 0.024, 0.012, 0.07, Vector3(0.0, -0.02, 0.0), mat_hueso, Vector3(-24.0, 0.0, 0.0), 6)

		var bow_string: Node3D = _piv(raiz, "BowString", Vector3.ZERO)
		_cyl(bow_string, "BowStringTop", 0.007, 0.007, 1.0, Vector3(0.0, 0.29, 0.16), mat_cuerda, Vector3.ZERO, 5)
		_cyl(bow_string, "BowStringBottom", 0.007, 0.007, 1.0, Vector3(0.0, -0.29, 0.16), mat_cuerda, Vector3.ZERO, 5)

		var nock_pivot: Node3D = _piv(raiz, "BowNockPivot", Vector3(0.0, 0.0, 0.16))
		var arrow_root: Node3D = _piv(nock_pivot, "BowArrowMesh", Vector3.ZERO)
		_cyl(arrow_root, "LoadedArrowShaft", 0.011, 0.011, 0.76, Vector3(0.0, 0.0, -0.38), mat_madera, Vector3(90.0, 0.0, 0.0), 6)
		agregar_malla_custom(arrow_root, "LoadedArrowHead", crear_hoja_biselada(0.044, 0.026, 0.016, 0.05, 0.07), Vector3(0.0, 0.0, -0.75), Vector3(-90.0, 0.0, 0.0), mat_acero)
		_piv(arrow_root, "BowArrowTipAnchor", Vector3(0.0, 0.0, -0.79))
		for idx_pl: int in range(3):
			var ang_pl: float = float(idx_pl) * 120.0
			_prism(arrow_root, "ArrowFletch_%d" % idx_pl, Vector3(0.012, 0.11, 0.042), Vector3(0.0, 0.0, -0.07), mat_pluma, Vector3(90.0, 0.0, ang_pl))

		actualizar_tension_arco_visual(raiz, 0.0, true)

	elif clave.contains("ballesta"):
		# Cureña tallada con culata, arco metálico 3 tramos, estribo frontal, gatillo, cuerda y virote articulado
		_box(raiz, "StockMain", Vector3(0.09, 0.10, 0.62), Vector3(0.0, 0.10, -0.05), mat_madera)
		_box(raiz, "StockButt", Vector3(0.08, 0.15, 0.24), Vector3(0.0, 0.06, 0.30), mat_madera, Vector3(-12.0, 0.0, 0.0))
		_box(raiz, "TriggerNut", Vector3(0.045, 0.06, 0.08), Vector3(0.0, 0.06, 0.10), mat_acero_osc)
		_box(raiz, "ProdCenter", Vector3(0.24, 0.045, 0.07), Vector3(0.0, 0.12, -0.32), mat_acero_osc)
		_box(raiz, "ProdArmL", Vector3(0.26, 0.04, 0.055), Vector3(-0.22, 0.12, -0.26), mat_acero, Vector3(0.0, 22.0, 0.0))
		_box(raiz, "ProdArmR", Vector3(0.26, 0.04, 0.055), Vector3(0.22, 0.12, -0.26), mat_acero, Vector3(0.0, -22.0, 0.0))
		_box(raiz, "CrossbowString", Vector3(0.62, 0.014, 0.014), Vector3(0.0, 0.13, -0.18), mat_cuerda)
		_box(raiz, "FrontStirrup", Vector3(0.14, 0.03, 0.10), Vector3(0.0, 0.10, -0.40), mat_hierro)
		var bolt_root: Node3D = _piv(raiz, "CrossbowBoltMesh", Vector3(0.0, 0.165, -0.18))
		_cyl(bolt_root, "SteelBolt", 0.013, 0.013, 0.44, Vector3.ZERO, mat_acero, Vector3(90.0, 0.0, 0.0), 6)
		agregar_malla_custom(bolt_root, "CrossbowBoltHead", crear_hoja_biselada(0.042, 0.024, 0.016, 0.042, 0.065), Vector3(0.0, 0.0, -0.22), Vector3(-90.0, 0.0, 0.0), mat_acero)
		_prism(bolt_root, "CrossbowBoltFletchL", Vector3(0.012, 0.075, 0.035), Vector3(-0.016, 0.0, 0.17), mat_pluma, Vector3(90.0, 0.0, 90.0))
		_prism(bolt_root, "CrossbowBoltFletchR", Vector3(0.012, 0.075, 0.035), Vector3(0.016, 0.0, 0.17), mat_pluma, Vector3(90.0, 0.0, -90.0))
		_piv(bolt_root, "CrossbowBoltTipAnchor", Vector3(0.0, 0.0, -0.26))

	elif clave.contains("bomba"):
		# Esfera facetada de hierro fundido, banda remachada, cuello, mecha curva y chispa naranja emisiva
		_sph(raiz, "BombIronBody", 0.19, 0.38, Vector3(0.0, 0.18, 0.0), mat_hierro, 10, 5)
		_cyl(raiz, "BombEquatorialBand", 0.20, 0.20, 0.05, Vector3(0.0, 0.18, 0.0), mat_acero_osc, Vector3.ZERO, 10)
		for idx_b: int in range(6):
			var ab: float = float(idx_b) * (TAU / 6.0)
			_sph(raiz, "BombRivet_%d" % idx_b, 0.018, 0.036, Vector3(cos(ab) * 0.205, 0.18, sin(ab) * 0.205), mat_bronce, 5, 3)
		_cyl(raiz, "BombNeck", 0.058, 0.068, 0.08, Vector3(0.0, 0.38, 0.0), mat_acero_osc, Vector3.ZERO, 8)
		_cyl(raiz, "FuseLower", 0.018, 0.018, 0.11, Vector3(0.01, 0.45, 0.0), mat_cuerda, Vector3(0.0, 0.0, -18.0), 6)
		_cyl(raiz, "FuseTip", 0.016, 0.016, 0.10, Vector3(0.05, 0.52, 0.0), mat_cuerda, Vector3(0.0, 0.0, -52.0), 6)
		_sph(raiz, "FuseSpark", 0.048, 0.096, Vector3(0.10, 0.56, 0.0), mat_fuego, 6, 4)

	elif clave.contains("martillo"):
		# Mango reforzado con anillos metálicos, cabeza hexagonal/biselada de acero, cara plana, púa trasera y remaches
		_cyl(raiz, "Shaft", 0.036, 0.038, 1.02, Vector3(0.0, 0.46, 0.0), mat_madera, Vector3.ZERO, 8)
		_cyl(raiz, "LeatherGrip", 0.041, 0.041, 0.26, Vector3(0.0, 0.08, 0.0), mat_cuero, Vector3.ZERO, 8)
		_cyl(raiz, "Pommel", 0.050, 0.044, 0.065, Vector3(0.0, -0.06, 0.0), mat_bronce, Vector3.ZERO, 8)
		_cyl(raiz, "IronRing1", 0.043, 0.043, 0.035, Vector3(0.0, 0.32, 0.0), mat_bronce, Vector3.ZERO, 8)
		_cyl(raiz, "IronRing2", 0.043, 0.043, 0.035, Vector3(0.0, 0.64, 0.0), mat_bronce, Vector3.ZERO, 8)
		_cyl(raiz, "HeadCore", 0.13, 0.13, 0.36, Vector3(0.0, 0.86, 0.0), mat_acero_osc, Vector3(0.0, 0.0, 90.0), 6)
		agregar_malla_custom(raiz, "ImpactFaceFront", crear_prisma_trapezoidal(0.25, 0.25, 0.20, 0.20, 0.07), Vector3(0.205, 0.86, 0.0), Vector3(0.0, 0.0, -90.0), mat_acero)
		_prism(raiz, "ArmorBreakerSpike", Vector3(0.14, 0.22, 0.14), Vector3(-0.26, 0.86, 0.0), mat_acero, Vector3(0.0, 0.0, 90.0))
		_box(raiz, "BronzeBandA", Vector3(0.035, 0.25, 0.25), Vector3(0.10, 0.86, 0.0), mat_bronce)
		_box(raiz, "BronzeBandB", Vector3(0.035, 0.25, 0.25), Vector3(-0.10, 0.86, 0.0), mat_bronce)
		_prism(raiz, "TopCrownSpike", Vector3(0.07, 0.12, 0.07), Vector3(0.0, 1.02, 0.0), mat_acero)

	elif clave.contains("dos_hachas") or clave.contains("dos hachas") or clave.contains("hacha_ligera"):
		# Hacha vikinga barbada individual con mango curvado en 2 segmentos, correa y hoja biselada
		var es_izq: bool = clave.contains("izq")
		var dir_h: float = -1.0 if es_izq else 1.0
		_cyl(raiz, "ShaftLower", 0.028, 0.030, 0.32, Vector3(0.0, 0.12, 0.0), mat_madera, Vector3(0.0, 0.0, -dir_h * 4.0), 7)
		_cyl(raiz, "ShaftUpper", 0.030, 0.028, 0.30, Vector3(dir_h * 0.02, 0.40, 0.0), mat_madera, Vector3(0.0, 0.0, dir_h * 6.0), 7)
		_cyl(raiz, "GripWrap", 0.034, 0.034, 0.18, Vector3(0.0, 0.04, 0.0), mat_cuero, Vector3.ZERO, 7)
		_box(raiz, "PommelStrap", Vector3(0.03, 0.10, 0.02), Vector3(0.0, -0.08, 0.0), mat_cuero, Vector3(0.0, 0.0, 18.0))
		agregar_malla_custom(raiz, "AxeSocket", crear_prisma_trapezoidal(0.085, 0.075, 0.095, 0.080, 0.11), Vector3(dir_h * 0.01, 0.48, 0.0), Vector3.ZERO, mat_acero_osc)
		agregar_malla_custom(raiz, "BeardedBladeMain", crear_prisma_trapezoidal(0.11, 0.042, 0.24, 0.026, 0.19), Vector3(dir_h * 0.115, 0.46, 0.0), Vector3(0.0, 0.0, -dir_h * 90.0), mat_acero_osc)
		agregar_malla_custom(raiz, "BeardedBladeEdge", crear_hoja_biselada(0.28, 0.22, 0.024, 0.055, 0.045), Vector3(dir_h * 0.185, 0.45, 0.0), Vector3(0.0, 0.0, -dir_h * 90.0), mat_acero)
		_prism(raiz, "BackPoll", Vector3(0.06, 0.08, 0.05), Vector3(-dir_h * 0.065, 0.48, 0.0), mat_acero_osc, Vector3(0.0, 0.0, dir_h * 90.0))

	elif clave.contains("hacha"):
		# Hacha de doble filo: astil largo con vendas, collarín, 2 hojas en media luna biseladas y filos en diamante
		_cyl(raiz, "Shaft", 0.032, 0.034, 0.88, Vector3(0.0, 0.40, 0.0), mat_madera, Vector3.ZERO, 8)
		_cyl(raiz, "LeatherGrip", 0.037, 0.037, 0.24, Vector3(0.0, 0.08, 0.0), mat_cuero, Vector3.ZERO, 8)
		_cyl(raiz, "ButtCap", 0.044, 0.038, 0.07, Vector3(0.0, -0.06, 0.0), mat_acero_osc, Vector3.ZERO, 8)
		_cyl(raiz, "NeckCollar", 0.050, 0.044, 0.14, Vector3(0.0, 0.68, 0.0), mat_bronce, Vector3.ZERO, 8)
		for s_a: float in [-1.0, 1.0]:
			var tag: String = "L" if s_a < 0.0 else "R"
			agregar_malla_custom(raiz, "BladeBody_" + tag, crear_prisma_trapezoidal(0.14, 0.046, 0.28, 0.028, 0.19), Vector3(s_a * 0.125, 0.68, 0.0), Vector3(0.0, 0.0, -s_a * 90.0), mat_acero_osc)
			agregar_malla_custom(raiz, "BladeEdge_" + tag, crear_hoja_biselada(0.32, 0.24, 0.026, 0.06, 0.055), Vector3(s_a * 0.20, 0.68, 0.0), Vector3(0.0, 0.0, -s_a * 90.0), mat_acero)
		agregar_malla_custom(raiz, "TopSpike", crear_hoja_biselada(0.06, 0.03, 0.035, 0.06, 0.10), Vector3(0.0, 0.82, 0.0), Vector3.ZERO, mat_acero)

	elif clave.contains("tomahawk"):
		# Tomahawk táctico con encordado de cuero, filo frontal biselado, pico trasero y 5 eslabones en versión cadena
		_cyl(raiz, "Handle", 0.026, 0.028, 0.52, Vector3(0.0, 0.22, 0.0), mat_madera, Vector3.ZERO, 7)
		_cyl(raiz, "LeatherCord", 0.032, 0.032, 0.18, Vector3(0.0, 0.04, 0.0), mat_cuero, Vector3.ZERO, 7)
		agregar_malla_custom(raiz, "TomahawkSocket", crear_prisma_trapezoidal(0.075, 0.06, 0.082, 0.065, 0.095), Vector3(0.0, 0.42, 0.0), Vector3.ZERO, mat_acero_osc)
		agregar_malla_custom(raiz, "TacticalBlade", crear_prisma_trapezoidal(0.09, 0.036, 0.165, 0.024, 0.14), Vector3(0.09, 0.42, 0.0), Vector3(0.0, 0.0, -90.0), mat_acero_osc)
		agregar_malla_custom(raiz, "TacticalEdge", crear_hoja_biselada(0.18, 0.13, 0.022, 0.045, 0.04), Vector3(0.145, 0.42, 0.0), Vector3(0.0, 0.0, -90.0), mat_acero)
		agregar_malla_custom(raiz, "PiercingBackSpike", crear_hoja_biselada(0.048, 0.024, 0.03, 0.06, 0.08), Vector3(-0.04, 0.42, 0.0), Vector3(0.0, 0.0, 90.0), mat_acero)
		if clave.contains("cadena"):
			_cyl(raiz, "ChainRing", 0.036, 0.036, 0.03, Vector3(0.0, -0.05, 0.0), mat_acero_osc, Vector3(90.0, 0.0, 0.0), 8)
			for idx_lk: int in range(5):
				var alterna: bool = (idx_lk % 2 == 0)
				_box(
					raiz,
					"ChainLink_%d" % (idx_lk + 1),
					Vector3(0.038 if alterna else 0.022, 0.065, 0.022 if alterna else 0.038),
					Vector3(0.0, -0.11 - float(idx_lk) * 0.058, 0.0),
					mat_acero_osc
				)
			_sph(raiz, "ChainWeight", 0.040, 0.080, Vector3(0.0, -0.41, 0.0), mat_hierro, 6, 4)
		else:
			_sph(raiz, "Pommel", 0.034, 0.068, Vector3(0.0, -0.05, 0.0), mat_bronce, 6, 4)

	elif clave.contains("baston") or clave.contains("bastón"):
		# Báculo de madera retorcida en 3 segmentos con anillos dorados y horquilla rúnica con cristal prismático flotante
		_cyl(raiz, "StaffSegLow", 0.034, 0.038, 0.40, Vector3(0.0, 0.12, 0.0), mat_ebano, Vector3(0.0, 0.0, 4.0), 7)
		_cyl(raiz, "StaffSegMid", 0.032, 0.034, 0.40, Vector3(-0.02, 0.50, 0.01), mat_madera, Vector3(4.0, 0.0, -6.0), 7)
		_cyl(raiz, "StaffSegTop", 0.036, 0.032, 0.30, Vector3(0.0, 0.82, 0.0), mat_ebano, Vector3(-4.0, 0.0, 4.0), 7)
		_cyl(raiz, "GoldRingLow", 0.042, 0.042, 0.04, Vector3(0.0, 0.30, 0.0), mat_oro, Vector3.ZERO, 8)
		_cyl(raiz, "GoldRingHigh", 0.044, 0.044, 0.05, Vector3(0.0, 0.94, 0.0), mat_oro, Vector3.ZERO, 8)
		_box(raiz, "RunicCageProngL", Vector3(0.032, 0.24, 0.032), Vector3(-0.09, 1.08, 0.0), mat_oro, Vector3(0.0, 0.0, -20.0))
		_box(raiz, "RunicCageProngR", Vector3(0.032, 0.24, 0.032), Vector3(0.09, 1.08, 0.0), mat_oro, Vector3(0.0, 0.0, 20.0))
		_box(raiz, "RunicCageProngF", Vector3(0.032, 0.20, 0.032), Vector3(0.0, 1.06, -0.08), mat_oro, Vector3(-20.0, 0.0, 0.0))
		_prism(raiz, "CrystalTop", Vector3(0.11, 0.14, 0.11), Vector3(0.0, 1.15, 0.0), mat_magia)
		_prism(raiz, "CrystalBot", Vector3(0.11, 0.12, 0.11), Vector3(0.0, 1.02, 0.0), mat_magia, Vector3(180.0, 0.0, 0.0))

	elif clave.contains("varita"):
		# Vara de ébano con espiral dorada, empuñadura de terciopelo y gema estrellada luminosa
		_cyl(raiz, "VelvetGrip", 0.025, 0.028, 0.16, Vector3(0.0, 0.04, 0.0), mat_morado, Vector3.ZERO, 7)
		_cyl(raiz, "EbonyShaft", 0.015, 0.024, 0.44, Vector3(0.0, 0.34, 0.0), mat_ebano, Vector3.ZERO, 7)
		_cyl(raiz, "GoldSpiral1", 0.024, 0.024, 0.03, Vector3(0.0, 0.22, 0.0), mat_oro, Vector3(16.0, 0.0, 12.0), 7)
		_cyl(raiz, "GoldSpiral2", 0.021, 0.021, 0.03, Vector3(0.0, 0.34, 0.0), mat_oro, Vector3(-16.0, 0.0, -12.0), 7)
		_cyl(raiz, "GoldSpiral3", 0.019, 0.019, 0.03, Vector3(0.0, 0.46, 0.0), mat_oro, Vector3(16.0, 0.0, 12.0), 7)
		_box(raiz, "StarGemA", Vector3(0.085, 0.085, 0.085), Vector3(0.0, 0.59, 0.0), mat_magia, Vector3(45.0, 45.0, 0.0))
		_box(raiz, "StarGemB", Vector3(0.065, 0.065, 0.065), Vector3(0.0, 0.59, 0.0), mat_oro, Vector3(0.0, 0.0, 45.0))

	elif clave.contains("libro"):
		# Grimorio grueso de cuero morado, esquineras doradas, lomo nervado, páginas pergamino y runa central
		_box(raiz, "GrimoireCoverF", Vector3(0.28, 0.36, 0.028), Vector3(0.0, 0.20, -0.055), mat_morado)
		_box(raiz, "GrimoireCoverB", Vector3(0.28, 0.36, 0.028), Vector3(0.0, 0.20, 0.055), mat_morado)
		_box(raiz, "GrimoireSpine", Vector3(0.045, 0.37, 0.13), Vector3(-0.135, 0.20, 0.0), mat_morado)
		_box(raiz, "GrimoirePages", Vector3(0.24, 0.32, 0.095), Vector3(0.01, 0.20, 0.0), mat_pergamino)
		for pos_es: Vector3 in [Vector3(0.11, 0.35, -0.065), Vector3(0.11, 0.05, -0.065), Vector3(-0.11, 0.35, -0.065), Vector3(-0.11, 0.05, -0.065)]:
			_box(raiz, "GoldCorner", Vector3(0.06, 0.06, 0.022), pos_es, mat_oro)
		_box(raiz, "ClaspLatch", Vector3(0.035, 0.08, 0.12), Vector3(0.14, 0.20, 0.0), mat_oro)
		_box(raiz, "CoverCenterRune", Vector3(0.10, 0.10, 0.02), Vector3(0.01, 0.20, -0.072), mat_magia, Vector3(0.0, 0.0, 45.0))

	elif clave.contains("piro"):
		# Brazalete rúnico dorado con núcleo de brasas y anillos emisivos de fuego
		_cyl(raiz, "PyroRunicBracer", 0.085, 0.080, 0.14, Vector3(0.0, 0.02, 0.0), mat_oro, Vector3.ZERO, 8)
		_sph(raiz, "PyroCore", 0.13, 0.26, Vector3(0.0, 0.22, 0.0), mat_fuego, 8, 4)
		_box(raiz, "PyroRingA", Vector3(0.24, 0.035, 0.24), Vector3(0.0, 0.22, 0.0), mat_fuego, Vector3(24.0, 35.0, 18.0))
		_box(raiz, "PyroRingB", Vector3(0.22, 0.030, 0.22), Vector3(0.0, 0.22, 0.0), mat_oro, Vector3(-28.0, 15.0, -24.0))

	elif clave.contains("manos_agarre") or clave.contains("agarre") or clave.contains("guantelete"):
		# Guantelete pesado de placas de hierro sobre cuero con nudillera de 4 púas y protector de antebrazo
		_box(raiz, "ForearmGuard", Vector3(0.16, 0.22, 0.15), Vector3(0.0, 0.05, 0.0), mat_cuero)
		_box(raiz, "IronPlateOuter", Vector3(0.18, 0.18, 0.05), Vector3(0.0, 0.06, -0.075), mat_acero_osc)
		_box(raiz, "WristStrap", Vector3(0.185, 0.05, 0.17), Vector3(0.0, -0.02, 0.0), mat_bronce)
		_box(raiz, "GauntletHandGuard", Vector3(0.175, 0.14, 0.17), Vector3(0.0, 0.21, 0.0), mat_acero)
		_box(raiz, "KnucklePlate", Vector3(0.185, 0.055, 0.07), Vector3(0.0, 0.26, -0.065), mat_acero_osc)
		for idx_p: int in range(4):
			var px: float = -0.066 + float(idx_p) * 0.044
			_cyl(raiz, "KnuckleSpike_%d" % (idx_p + 1), 0.006, 0.022, 0.075, Vector3(px, 0.26, -0.115), mat_acero, Vector3(-90.0, 0.0, 0.0), 5)

	else:
		_box(raiz, "FallbackGauntlet", Vector3(0.20, 0.24, 0.20), Vector3(0.0, 0.14, 0.0), mat_acero_osc)

	_adjuntar_vfx_elemental_arma(raiz, id_arma, efectos_elementales)
	return raiz


static func actualizar_tension_arco_visual(nodo_arco: Node3D, factor_carga: float, mostrar_flecha: bool = true) -> void:
	if nodo_arco == null or not is_instance_valid(nodo_arco):
		return
	var f: float = clampf(factor_carga, 0.0, 1.0)
	var tip_top_node: Node3D = nodo_arco.find_child("BowTipTop", true, false) as Node3D
	var tip_bot_node: Node3D = nodo_arco.find_child("BowTipBottom", true, false) as Node3D
	var nock_pivot: Node3D = nodo_arco.find_child("BowNockPivot", true, false) as Node3D
	var str_top: Node3D = nodo_arco.find_child("BowStringTop", true, false) as Node3D
	var str_bot: Node3D = nodo_arco.find_child("BowStringBottom", true, false) as Node3D
	var arrow_node: Node3D = nodo_arco.find_child("BowArrowMesh", true, false) as Node3D

	var pos_top: Vector3 = tip_top_node.position if tip_top_node != null else Vector3(0.0, 0.58, 0.16)
	var pos_bot: Vector3 = tip_bot_node.position if tip_bot_node != null else Vector3(0.0, -0.58, 0.16)
	var pos_nock: Vector3 = Vector3(0.0, 0.0, lerpf(0.16, 0.56, f))

	if nock_pivot != null:
		nock_pivot.position = pos_nock

	if str_top != null:
		var vec_top: Vector3 = pos_nock - pos_top
		var len_top: float = maxf(0.05, vec_top.length())
		str_top.position = (pos_top + pos_nock) * 0.5
		str_top.scale = Vector3(1.0, len_top, 1.0)
		str_top.rotation = Vector3(atan2(vec_top.z, vec_top.y), 0.0, 0.0)

	if str_bot != null:
		var vec_bot: Vector3 = pos_nock - pos_bot
		var len_bot: float = maxf(0.05, vec_bot.length())
		str_bot.position = (pos_bot + pos_nock) * 0.5
		str_bot.scale = Vector3(1.0, len_bot, 1.0)
		str_bot.rotation = Vector3(atan2(vec_bot.z, vec_bot.y), 0.0, 0.0)

	if arrow_node != null:
		arrow_node.visible = mostrar_flecha


static func _adjuntar_vfx_elementales_arma(raiz: Node3D, efectos_elementales: Dictionary, id_arma: String = "") -> void:
	_adjuntar_vfx_elemental_arma(raiz, id_arma, efectos_elementales)


static func _adjuntar_vfx_elemental_arma(raiz_arma: Node3D, id_arma: String, efectos: Dictionary) -> void:
	if raiz_arma == null:
		return
	var tiene_elementos: bool = false
	for e: String in ["fuego", "electricidad", "veneno", "sangrado"]:
		if int(efectos.get(e, 0)) > 0:
			tiene_elementos = true
			break
	if not tiene_elementos:
		return

	var clave: String = (id_arma if not id_arma.is_empty() else raiz_arma.name).to_lower()
	var padre_vfx: Node3D = raiz_arma
	var pos_vfx: Vector3 = Vector3(0.0, 0.46, 0.0)
	var rot_vfx_deg: Vector3 = Vector3.ZERO
	var escala_vfx: Vector3 = Vector3.ONE
	var es_punta_proyectil: bool = false

	if clave.contains("arco"):
		var ancla_flecha: Node3D = raiz_arma.find_child("BowArrowTipAnchor", true, false) as Node3D
		if ancla_flecha != null:
			padre_vfx = ancla_flecha
			pos_vfx = Vector3.ZERO
		else:
			var flecha_nodo: Node3D = raiz_arma.find_child("BowArrowMesh", true, false) as Node3D
			if flecha_nodo != null:
				padre_vfx = flecha_nodo
				pos_vfx = Vector3(0.0, 0.0, -0.79)
		rot_vfx_deg = Vector3(-90.0, 0.0, 0.0)
		escala_vfx = Vector3.ONE * 0.55
		es_punta_proyectil = true
	elif clave.contains("ballesta"):
		var ancla_virote: Node3D = raiz_arma.find_child("CrossbowBoltTipAnchor", true, false) as Node3D
		if ancla_virote != null:
			padre_vfx = ancla_virote
			pos_vfx = Vector3.ZERO
		else:
			var virote_nodo: Node3D = raiz_arma.find_child("CrossbowBoltMesh", true, false) as Node3D
			if virote_nodo != null:
				padre_vfx = virote_nodo
				pos_vfx = Vector3(0.0, 0.0, -0.26)
		rot_vfx_deg = Vector3(-90.0, 0.0, 0.0)
		escala_vfx = Vector3.ONE * 0.55
		es_punta_proyectil = true
	elif clave.contains("claymore"):
		pos_vfx = Vector3(0.0, 0.74, 0.0)
		escala_vfx = Vector3(1.10, 1.38, 1.10)
	elif clave.contains("esgrima"):
		pos_vfx = Vector3(0.0, 0.62, 0.0)
		escala_vfx = Vector3(0.72, 1.25, 0.72)
	elif clave.contains("espada") or clave.contains("escudo"):
		pos_vfx = Vector3(0.0, 0.52, 0.0)
		escala_vfx = Vector3(0.92, 1.05, 0.92)
	elif clave.contains("martillo"):
		pos_vfx = Vector3(0.0, 0.86, 0.0)
		escala_vfx = Vector3(1.22, 0.80, 1.18)
	elif clave.contains("dos_hachas") or clave.contains("dos hachas") or clave.contains("hacha_ligera"):
		var dir_h: float = -1.0 if clave.contains("izq") else 1.0
		pos_vfx = Vector3(dir_h * 0.15, 0.46, 0.0)
		escala_vfx = Vector3(0.82, 0.74, 0.82)
	elif clave.contains("hacha"):
		pos_vfx = Vector3(0.0, 0.68, 0.0)
		escala_vfx = Vector3(1.28, 0.82, 0.92)
	elif clave.contains("tomahawk"):
		pos_vfx = Vector3(0.11, 0.42, 0.0)
		escala_vfx = Vector3(0.72, 0.65, 0.72)
	elif clave.contains("baston") or clave.contains("bastón"):
		pos_vfx = Vector3(0.0, 1.09, 0.0)
		escala_vfx = Vector3(0.84, 0.84, 0.84)
	elif clave.contains("varita"):
		pos_vfx = Vector3(0.0, 0.59, 0.0)
		escala_vfx = Vector3(0.62, 0.62, 0.62)
	elif clave.contains("libro"):
		pos_vfx = Vector3(0.01, 0.20, -0.08)
		escala_vfx = Vector3(0.70, 0.70, 0.70)
	elif clave.contains("bomba") or clave.contains("piro"):
		pos_vfx = Vector3(0.0, 0.22, 0.0)
		escala_vfx = Vector3(0.82, 0.82, 0.82)
	elif clave.contains("manos_agarre") or clave.contains("agarre") or clave.contains("guantelete"):
		pos_vfx = Vector3(0.0, 0.25, -0.07)
		escala_vfx = Vector3(0.72, 0.65, 0.72)

	var vfx_raiz: Node3D = Node3D.new()
	vfx_raiz.name = "WeaponElementalVFX"
	vfx_raiz.position = pos_vfx
	vfx_raiz.rotation_degrees = rot_vfx_deg
	vfx_raiz.scale = escala_vfx
	padre_vfx.add_child(vfx_raiz)

	var radio_emision: float = 0.08 if es_punta_proyectil else 0.14

	if int(efectos.get("fuego", 0)) > 0:
		var mat_llama_ext: StandardMaterial3D = _crear_mat(Color(1.0, 0.44, 0.06, 0.78), 0.2, 0.0, true, Color(0.0, 0.0, 0.0, 0.0), true)
		var mat_llama_int: StandardMaterial3D = _crear_mat(Color(1.0, 0.84, 0.22, 0.84), 0.2, 0.0, true, Color(0.0, 0.0, 0.0, 0.0), true)
		for idx_f: int in range(3):
			var ang_f: float = float(idx_f) * 120.0
			var rad_f: float = deg_to_rad(ang_f)
			var y_f: float = -0.10 + float(idx_f) * 0.11
			var lengua: ArrayMesh = crear_prisma_trapezoidal(0.085, 0.055, 0.012, 0.012, 0.24, 0.015)
			agregar_malla_custom(
				vfx_raiz,
				"FireTongue_%d" % idx_f,
				lengua,
				Vector3(cos(rad_f) * 0.045, y_f, sin(rad_f) * 0.045),
				Vector3(8.0, ang_f, -10.0),
				mat_llama_int if idx_f == 1 else mat_llama_ext
			)

		var part_fuego: CPUParticles3D = CPUParticles3D.new()
		part_fuego.name = "FireEmbersParticles"
		part_fuego.amount = 10
		part_fuego.lifetime = 0.38
		part_fuego.local_coords = true
		part_fuego.gravity = Vector3(0.0, 1.45, 0.0)
		part_fuego.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		part_fuego.emission_sphere_radius = radio_emision
		var box_f: BoxMesh = BoxMesh.new()
		box_f.size = Vector3(0.036, 0.036, 0.036)
		box_f.material = _crear_mat(Color(1.0, 0.72, 0.16, 0.92), 0.2, 0.0, true)
		part_fuego.mesh = box_f
		vfx_raiz.add_child(part_fuego)

	if int(efectos.get("veneno", 0)) > 0:
		var mat_veneno_c: StandardMaterial3D = _crear_mat(Color(0.24, 0.96, 0.30, 0.78), 0.2, 0.0, true, Color(0.0, 0.0, 0.0, 0.0), true)
		for idx_v: int in range(3):
			var ang_v: float = float(idx_v) * 120.0 + 30.0
			var rad_v: float = deg_to_rad(ang_v)
			var y_v: float = -0.09 + float(idx_v) * 0.10
			_prism(
				vfx_raiz,
				"PoisonCrystal_%d" % idx_v,
				Vector3(0.068, 0.16, 0.068),
				Vector3(cos(rad_v) * 0.048, y_v, sin(rad_v) * 0.048),
				mat_veneno_c,
				Vector3(14.0, ang_v, 18.0)
			)

		var part_veneno: CPUParticles3D = CPUParticles3D.new()
		part_veneno.name = "PoisonDripsParticles"
		part_veneno.amount = 8
		part_veneno.lifetime = 0.48
		part_veneno.local_coords = true
		part_veneno.gravity = Vector3(0.0, -0.78, 0.0)
		part_veneno.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		part_veneno.emission_sphere_radius = radio_emision
		var sph_v: SphereMesh = SphereMesh.new()
		sph_v.radial_segments = 6
		sph_v.rings = 3
		sph_v.radius = 0.022
		sph_v.height = 0.044
		sph_v.material = _crear_mat(Color(0.32, 1.0, 0.36, 0.88), 0.2, 0.0, true)
		part_veneno.mesh = sph_v
		vfx_raiz.add_child(part_veneno)

	if int(efectos.get("electricidad", 0)) > 0:
		var mat_rayo_cian: StandardMaterial3D = _crear_mat(Color(0.35, 0.94, 1.0, 0.92), 0.2, 0.0, true)
		var mat_rayo_blanco: StandardMaterial3D = _crear_mat(Color(0.88, 0.98, 1.0, 0.96), 0.2, 0.0, true)
		for idx_e: int in range(3):
			var signo_zig: float = -1.0 if (idx_e % 2 == 0) else 1.0
			var y_e: float = -0.14 + float(idx_e) * 0.14
			_box(
				vfx_raiz,
				"ElectricArc_%d" % idx_e,
				Vector3(0.026, 0.19, 0.026),
				Vector3(signo_zig * 0.052, y_e, -signo_zig * 0.028),
				mat_rayo_blanco if idx_e == 1 else mat_rayo_cian,
				Vector3(14.0 * signo_zig, float(idx_e) * 40.0, 32.0 * signo_zig)
			)

		var part_elec: CPUParticles3D = CPUParticles3D.new()
		part_elec.name = "ElectricSparksParticles"
		part_elec.amount = 10
		part_elec.lifetime = 0.22
		part_elec.local_coords = true
		part_elec.spread = 180.0
		part_elec.initial_velocity_min = 0.9
		part_elec.initial_velocity_max = 1.9
		part_elec.gravity = Vector3.ZERO
		part_elec.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		part_elec.emission_sphere_radius = radio_emision
		var box_e: BoxMesh = BoxMesh.new()
		box_e.size = Vector3(0.028, 0.028, 0.055)
		box_e.material = _crear_mat(Color(0.42, 0.96, 1.0, 0.96), 0.2, 0.0, true)
		part_elec.mesh = box_e
		vfx_raiz.add_child(part_elec)

	if int(efectos.get("sangrado", 0)) > 0:
		var mat_sangre_v: StandardMaterial3D = _crear_mat(Color(0.76, 0.04, 0.10, 0.88), 0.2, 0.0, true, Color(0.0, 0.0, 0.0, 0.0), true)
		for idx_s: int in range(3):
			var signo_s: float = -1.0 if (idx_s % 2 == 0) else 1.0
			var y_s: float = -0.12 + float(idx_s) * 0.13
			var veta: ArrayMesh = crear_prisma_trapezoidal(0.042, 0.026, 0.012, 0.012, 0.18, 0.01)
			agregar_malla_custom(
				vfx_raiz,
				"BleedVein_%d" % idx_s,
				veta,
				Vector3(signo_s * 0.046, y_s, 0.024 * signo_s),
				Vector3(0.0, float(idx_s) * 55.0, -signo_s * 18.0),
				mat_sangre_v
			)

		var part_sangre: CPUParticles3D = CPUParticles3D.new()
		part_sangre.name = "BleedDripsParticles"
		part_sangre.amount = 8
		part_sangre.lifetime = 0.45
		part_sangre.local_coords = true
		part_sangre.gravity = Vector3(0.0, -1.35, 0.0)
		part_sangre.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		part_sangre.emission_sphere_radius = radio_emision
		var sph_s: SphereMesh = SphereMesh.new()
		sph_s.radial_segments = 6
		sph_s.rings = 3
		sph_s.radius = 0.022
		sph_s.height = 0.048
		sph_s.material = _crear_mat(Color(0.88, 0.06, 0.12, 0.96), 0.2, 0.0, true)
		part_sangre.mesh = sph_s
		vfx_raiz.add_child(part_sangre)


# ============================================================================
# 4. ARMAS DETALLADAS PARA ENEMIGOS DEL BOSQUE
# ============================================================================

static func construir_arma_enemigo_bosque(tipo_arma: String) -> Node3D:
	var mat_madera: StandardMaterial3D = _crear_mat(Color(0.42, 0.26, 0.13, 1.0), 0.90)
	var mat_madera_osc: StandardMaterial3D = _crear_mat(Color(0.24, 0.15, 0.10, 1.0), 0.92)
	var mat_hierro: StandardMaterial3D = _crear_mat(Color(0.46, 0.49, 0.54, 1.0), 0.42, 0.72)
	var mat_acero: StandardMaterial3D = _crear_mat(Color(0.78, 0.82, 0.86, 1.0), 0.34, 0.78)
	var mat_cobre: StandardMaterial3D = _crear_mat(Color(0.82, 0.48, 0.22, 1.0), 0.38, 0.75)
	var mat_tela_roja: StandardMaterial3D = _crear_mat(Color(0.76, 0.18, 0.14, 1.0), 0.88)
	var mat_tela_ocre: StandardMaterial3D = _crear_mat(Color(0.72, 0.56, 0.28, 1.0), 0.90)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.32, 0.20, 0.11, 1.0), 0.90)
	var mat_gema_violeta: StandardMaterial3D = _crear_mat(Color(0.80, 0.28, 1.0, 1.0), 0.15, 0.0, true)
	var mat_capa_osc: StandardMaterial3D = _crear_mat(Color(0.16, 0.07, 0.26, 1.0), 0.90)
	var mat_pagina: StandardMaterial3D = _crear_mat(Color(0.92, 0.86, 0.70, 1.0), 0.90)

	match tipo_arma:
		"garrote_gnomo":
			# Pivote en el puño (y=0.0), garrote orientado a lo largo de +Y para acoplar en WeaponHandSocketR
			var raiz_g: Node3D = Node3D.new()
			raiz_g.name = "GnomeClubRoot"
			var club: MeshInstance3D = _cyl(raiz_g, "GnomeClubMesh", 0.095, 0.036, 0.74, Vector3(0.0, 0.25, 0.0), mat_madera, Vector3.ZERO, 7)
			_cyl(club, "ClubGripWrap", 0.044, 0.042, 0.18, Vector3(0.0, -0.25, 0.0), mat_cuero, Vector3.ZERO, 7)
			_cyl(club, "ClubIronRingLow", 0.080, 0.072, 0.055, Vector3(0.0, 0.06, 0.0), mat_hierro, Vector3.ZERO, 7)
			_cyl(club, "ClubIronRingHigh", 0.098, 0.092, 0.065, Vector3(0.0, 0.22, 0.0), mat_hierro, Vector3.ZERO, 7)
			for idx_cl: int in range(4):
				var ang_cl: float = float(idx_cl) * (TAU / 4.0)
				_cyl(
					club,
					"ClubNail_%d" % idx_cl,
					0.008,
					0.022,
					0.09,
					Vector3(cos(ang_cl) * 0.105, 0.22, sin(ang_cl) * 0.105),
					mat_acero,
					Vector3(sin(ang_cl) * 90.0, 0.0, -cos(ang_cl) * 90.0),
					5
				)
			return raiz_g

		"daga_goblin":
			# Pivote en el mango (y=0.0), hoja biselada en diamante hacia +Y
			var raiz_d: Node3D = Node3D.new()
			raiz_d.name = "GoblinKnifeRoot"
			_cyl(raiz_d, "KnifeHandle", 0.024, 0.026, 0.20, Vector3(0.0, 0.0, 0.0), mat_tela_ocre, Vector3.ZERO, 6)
			agregar_malla_custom(raiz_d, "KnifeCrudeGuard", crear_prisma_trapezoidal(0.125, 0.044, 0.105, 0.038, 0.032), Vector3(0.0, 0.10, 0.0), Vector3.ZERO, mat_hierro)
			agregar_malla_custom(raiz_d, "KnifeBlade", crear_hoja_biselada(0.076, 0.048, 0.028, 0.28, 0.14), Vector3(0.0, 0.115, 0.0), Vector3.ZERO, mat_acero)
			agregar_malla_custom(raiz_d, "KnifeSerratedSpine", crear_prisma_trapezoidal(0.026, 0.032, 0.014, 0.022, 0.20), Vector3(0.0, 0.24, 0.0), Vector3.ZERO, mat_hierro)
			return raiz_d

		"jabalina_goblin":
			# Pivote exactamente en el agarre del puño (y=0.0), asta larga en Y y punta biselada hacia +Y
			var raiz_j: Node3D = Node3D.new()
			raiz_j.name = "GoblinJavelinRoot"
			_cyl(raiz_j, "SpearShaftMesh", 0.024, 0.026, 1.56, Vector3(0.0, 0.18, 0.0), mat_madera, Vector3.ZERO, 6)
			_cyl(raiz_j, "SpearGripBinding", 0.032, 0.032, 0.18, Vector3(0.0, 0.0, 0.0), mat_cuero, Vector3.ZERO, 6)
			_cyl(raiz_j, "SpearLeatherBinding", 0.034, 0.032, 0.12, Vector3(0.0, 0.88, 0.0), mat_tela_roja, Vector3.ZERO, 6)
			_prism(raiz_j, "SpearFeatherA", Vector3(0.085, 0.18, 0.014), Vector3(0.0, -0.46, 0.0), mat_tela_ocre, Vector3(0.0, 0.0, 180.0))
			_prism(raiz_j, "SpearFeatherB", Vector3(0.085, 0.18, 0.014), Vector3(0.0, -0.46, 0.0), mat_tela_roja, Vector3(0.0, 90.0, 180.0))
			agregar_malla_custom(raiz_j, "SpearBladeMesh", crear_hoja_biselada(0.095, 0.058, 0.030, 0.14, 0.18), Vector3(0.0, 0.94, 0.0), Vector3.ZERO, mat_acero)
			return raiz_j

		"mazo_ingeniero":
			# Pivote en el puño (y=0.0), cabeza facetada de carpintero hacia +Y
			var raiz_m: Node3D = Node3D.new()
			raiz_m.name = "EngineerMalletRoot"
			var mazo: MeshInstance3D = _cyl(raiz_m, "EngineerMalletMesh", 0.032, 0.034, 0.72, Vector3(0.0, 0.24, 0.0), mat_madera, Vector3.ZERO, 6)
			_cyl(mazo, "MalletGrip", 0.038, 0.038, 0.18, Vector3(0.0, -0.24, 0.0), mat_cuero, Vector3.ZERO, 6)
			agregar_malla_custom(mazo, "MalletWoodBlock", crear_prisma_trapezoidal(0.20, 0.20, 0.17, 0.17, 0.30), Vector3(0.0, 0.34, 0.0), Vector3(0.0, 0.0, 90.0), mat_madera_osc)
			_cyl(mazo, "MalletCopperBandL", 0.11, 0.11, 0.045, Vector3(-0.11, 0.34, 0.0), mat_cobre, Vector3(0.0, 0.0, 90.0), 6)
			_cyl(mazo, "MalletCopperBandR", 0.11, 0.11, 0.045, Vector3(0.11, 0.34, 0.0), mat_cobre, Vector3(0.0, 0.0, 90.0), 6)
			_prism(mazo, "MalletIronBoltTop", Vector3(0.075, 0.05, 0.075), Vector3(0.0, 0.45, 0.0), mat_hierro)
			return raiz_m

		"baston_brujo":
			# Pivote en el puño (y=0.0), bastón erguido en Y con garras y orbe en y=0.94
			var raiz_b: Node3D = Node3D.new()
			raiz_b.name = "WarlockStaffRoot"
			var baston: MeshInstance3D = _cyl(raiz_b, "WarlockStaffMesh", 0.034, 0.044, 1.66, Vector3(0.0, 0.08, 0.0), mat_madera_osc, Vector3.ZERO, 6)
			_cyl(baston, "StaffMidBend", 0.038, 0.036, 0.34, Vector3(0.03, 0.56, 0.0), mat_madera_osc, Vector3(0.0, 0.0, -14.0), 6)
			agregar_malla_custom(baston, "StaffClawL", crear_prisma_trapezoidal(0.036, 0.036, 0.016, 0.016, 0.22), Vector3(-0.08, 0.85, 0.0), Vector3(0.0, 0.0, -26.0), mat_madera)
			agregar_malla_custom(baston, "StaffClawR", crear_prisma_trapezoidal(0.036, 0.036, 0.016, 0.016, 0.22), Vector3(0.08, 0.85, 0.0), Vector3(0.0, 0.0, 26.0), mat_madera)
			agregar_malla_custom(baston, "StaffClawF", crear_prisma_trapezoidal(0.036, 0.036, 0.016, 0.016, 0.18), Vector3(0.0, 0.84, -0.07), Vector3(-24.0, 0.0, 0.0), mat_madera)
			_sph(baston, "WarlockStaffOrbMesh", 0.13, 0.26, Vector3(0.0, 0.94, 0.0), mat_gema_violeta, 6, 3)
			return raiz_b

		"grimorio_brujo":
			var raiz_gr: Node3D = Node3D.new()
			raiz_gr.name = "WarlockGrimoireRoot"
			agregar_malla_custom(raiz_gr, "GrimoireCoverL", crear_prisma_trapezoidal(0.17, 0.028, 0.16, 0.024, 0.24), Vector3(-0.085, 0.0, 0.0), Vector3(-24.0, 24.0, 0.0), mat_capa_osc)
			agregar_malla_custom(raiz_gr, "GrimoireCoverR", crear_prisma_trapezoidal(0.17, 0.028, 0.16, 0.024, 0.24), Vector3(0.085, 0.0, 0.0), Vector3(-24.0, -24.0, 0.0), mat_capa_osc)
			_box(raiz_gr, "GrimoirePagesMesh", Vector3(0.26, 0.21, 0.028), Vector3(0.0, 0.01, -0.02), mat_pagina, Vector3(-24.0, 0.0, 0.0))
			_prism(raiz_gr, "GrimoireSealRune", Vector3(0.085, 0.085, 0.020), Vector3(0.0, 0.02, -0.045), mat_gema_violeta, Vector3(-24.0, 0.0, 0.0))
			return raiz_gr

		_:
			var fallback: Node3D = Node3D.new()
			fallback.name = "EnemyWeaponFallback"
			_box(fallback, "FallbackMesh", Vector3(0.10, 0.40, 0.10), Vector3.ZERO, mat_madera)
			return fallback


# ============================================================================
# ARMAS DETALLADAS DEL BESTIARIO DE MONTAÑAS (FASE 15.1, TEXTURE_FILTER_NEAREST)
# ============================================================================

static func construir_arma_enemigo_montana(tipo_arma: String) -> Node3D:
	var mat_madera_osc: StandardMaterial3D = _crear_mat(Color(0.26, 0.16, 0.09, 1.0), 0.90)
	var mat_roble: StandardMaterial3D = _crear_mat(Color(0.42, 0.27, 0.14, 1.0), 0.88)
	var mat_cuero: StandardMaterial3D = _crear_mat(Color(0.32, 0.19, 0.10, 1.0), 0.90)
	var mat_hierro: StandardMaterial3D = _crear_mat(Color(0.36, 0.40, 0.46, 1.0), 0.44, 0.72)
	var mat_acero: StandardMaterial3D = _crear_mat(Color(0.76, 0.82, 0.88, 1.0), 0.30, 0.82)
	var mat_laton: StandardMaterial3D = _crear_mat(Color(0.84, 0.64, 0.24, 1.0), 0.36, 0.78)
	var mat_cuerda: StandardMaterial3D = _crear_mat(Color(0.84, 0.80, 0.68, 1.0), 0.88)
	var mat_hueso: StandardMaterial3D = _crear_mat(Color(0.84, 0.86, 0.80, 1.0), 0.76)
	var mat_hueso_osc: StandardMaterial3D = _crear_mat(Color(0.56, 0.60, 0.58, 1.0), 0.84)
	var mat_cristal_hielo: StandardMaterial3D = _crear_mat(Color(0.30, 0.90, 1.0, 1.0), 0.12, 0.0, true)
	var mat_escarcha: StandardMaterial3D = _crear_mat(Color(0.68, 0.92, 1.0, 1.0), 0.22, 0.15)

	match tipo_arma:
		"hacha_enano":
			# Pivote en el puño (0,0,0); mango reforzado en +Y, hoja biselada plateada hacia -Z y pico trasero en +Z
			var raiz_h: Node3D = Node3D.new()
			raiz_h.name = "DwarfAxeRoot"
			_cyl(raiz_h, "AxeShaftMesh", 0.032, 0.036, 0.78, Vector3(0.0, 0.22, 0.0), mat_madera_osc, Vector3.ZERO, 7)
			_cyl(raiz_h, "AxeLeatherGrip", 0.042, 0.042, 0.20, Vector3(0.0, 0.0, 0.0), mat_cuero, Vector3.ZERO, 7)
			_cyl(raiz_h, "AxeBrassRingLow", 0.046, 0.046, 0.038, Vector3(0.0, -0.11, 0.0), mat_laton, Vector3.ZERO, 7)
			_cyl(raiz_h, "AxeBrassRingMid", 0.045, 0.045, 0.038, Vector3(0.0, 0.12, 0.0), mat_laton, Vector3.ZERO, 7)
			_cyl(raiz_h, "AxeBrassRingNeck", 0.044, 0.042, 0.042, Vector3(0.0, 0.36, 0.0), mat_laton, Vector3.ZERO, 7)
			agregar_malla_custom(
				raiz_h,
				"AxePommelMesh",
				crear_prisma_trapezoidal(0.085, 0.085, 0.062, 0.062, 0.075),
				Vector3(0.0, -0.19, 0.0),
				Vector3.ZERO,
				mat_laton
			)
			agregar_malla_custom(
				raiz_h,
				"AxeHeadSocketMesh",
				crear_prisma_trapezoidal(0.11, 0.15, 0.10, 0.14, 0.19),
				Vector3(0.0, 0.49, 0.0),
				Vector3.ZERO,
				mat_hierro
			)
			# Cuerpo grueso de hacha enana y filo biselado hacia -Z con muesca rúnica de latón
			agregar_malla_custom(
				raiz_h,
				"AxeBladeBeardBody",
				crear_prisma_trapezoidal(0.064, 0.24, 0.052, 0.18, 0.24, -0.04),
				Vector3(0.0, 0.47, -0.13),
				Vector3(8.0, 0.0, 0.0),
				mat_hierro
			)
			agregar_malla_custom(
				raiz_h,
				"AxeBeveledEdgeMain",
				crear_hoja_biselada(0.28, 0.34, 0.048, 0.13, 0.095),
				Vector3(0.0, 0.47, -0.14),
				Vector3(-90.0, 0.0, 90.0),
				mat_acero
			)
			agregar_malla_custom(
				raiz_h,
				"AxeRunicNotchPlate",
				crear_prisma_trapezoidal(0.074, 0.075, 0.074, 0.052, 0.11),
				Vector3(0.0, 0.48, -0.11),
				Vector3.ZERO,
				mat_laton
			)
			# Pico trasero perfora-armaduras hacia +Z y remate superior
			agregar_malla_custom(
				raiz_h,
				"AxeBackSpike",
				crear_hoja_biselada(0.062, 0.032, 0.046, 0.09, 0.11),
				Vector3(0.0, 0.50, 0.06),
				Vector3(96.0, 0.0, 0.0),
				mat_acero
			)
			agregar_malla_custom(
				raiz_h,
				"AxeTopFinial",
				crear_hoja_biselada(0.052, 0.024, 0.042, 0.045, 0.075),
				Vector3(0.0, 0.58, 0.0),
				Vector3.ZERO,
				mat_laton
			)
			return raiz_h

		"ballesta_enano":
			# Pivote en el agarre (0,0,0); cureña orientada hacia -Z con arco metálico en 2 palas, cuerda y virote biselado
			var raiz_c: Node3D = Node3D.new()
			raiz_c.name = "DwarfCrossbowRoot"
			agregar_malla_custom(
				raiz_c,
				"CrossbowGripMesh",
				crear_prisma_trapezoidal(0.072, 0.092, 0.064, 0.080, 0.16, -0.025),
				Vector3(0.0, -0.05, 0.01),
				Vector3(16.0, 0.0, 0.0),
				mat_madera_osc
			)
			agregar_malla_custom(
				raiz_c,
				"CrossbowStockMain",
				crear_prisma_trapezoidal(0.095, 0.11, 0.082, 0.095, 0.66),
				Vector3(0.0, 0.04, -0.22),
				Vector3(-90.0, 0.0, 0.0),
				mat_roble
			)
			agregar_malla_custom(
				raiz_c,
				"CrossbowButtStock",
				crear_prisma_trapezoidal(0.088, 0.125, 0.076, 0.095, 0.22),
				Vector3(0.0, 0.02, 0.18),
				Vector3(-82.0, 0.0, 0.0),
				mat_madera_osc
			)
			agregar_malla_custom(
				raiz_c,
				"CrossbowSteelRail",
				crear_prisma_trapezoidal(0.054, 0.032, 0.050, 0.028, 0.56),
				Vector3(0.0, 0.098, -0.26),
				Vector3(-90.0, 0.0, 0.0),
				mat_hierro
			)
			agregar_malla_custom(
				raiz_c,
				"CrossbowFrontBracket",
				crear_prisma_trapezoidal(0.14, 0.12, 0.12, 0.11, 0.12),
				Vector3(0.0, 0.05, -0.50),
				Vector3.ZERO,
				mat_laton
			)
			# Dos palas inclinadas de acero para el arco transversal
			agregar_malla_custom(
				raiz_c,
				"CrossbowLimbL",
				crear_prisma_trapezoidal(0.072, 0.044, 0.036, 0.026, 0.42),
				Vector3(-0.22, 0.06, -0.45),
				Vector3(0.0, -24.0, 90.0),
				mat_acero
			)
			agregar_malla_custom(
				raiz_c,
				"CrossbowLimbR",
				crear_prisma_trapezoidal(0.072, 0.044, 0.036, 0.026, 0.42),
				Vector3(0.22, 0.06, -0.45),
				Vector3(0.0, 24.0, -90.0),
				mat_acero
			)
			_box(raiz_c, "CrossbowLimbCapL", Vector3(0.045, 0.045, 0.045), Vector3(-0.41, 0.06, -0.37), mat_laton)
			_box(raiz_c, "CrossbowLimbCapR", Vector3(0.045, 0.045, 0.045), Vector3(0.41, 0.06, -0.37), mat_laton)
			# Cuerda tensa en V hasta el disparador
			_cyl(raiz_c, "CrossbowStringL", 0.008, 0.008, 0.48, Vector3(-0.205, 0.085, -0.23), mat_cuerda, Vector3(0.0, 34.0, 90.0), 5)
			_cyl(raiz_c, "CrossbowStringR", 0.008, 0.008, 0.48, Vector3(0.205, 0.085, -0.23), mat_cuerda, Vector3(0.0, -34.0, -90.0), 5)
			# Virote cargado con punta biselada
			_cyl(raiz_c, "CrossbowBoltShaft", 0.014, 0.014, 0.48, Vector3(0.0, 0.118, -0.34), mat_roble, Vector3(-90.0, 0.0, 0.0), 6)
			agregar_malla_custom(
				raiz_c,
				"CrossbowBoltTip",
				crear_hoja_biselada(0.056, 0.032, 0.024, 0.045, 0.11),
				Vector3(0.0, 0.118, -0.56),
				Vector3(-90.0, 0.0, 0.0),
				mat_acero
			)
			_prism(raiz_c, "CrossbowBoltFletch", Vector3(0.062, 0.08, 0.016), Vector3(0.0, 0.125, -0.14), mat_laton, Vector3(-90.0, 0.0, 0.0))
			return raiz_c

		"pico_ingeniero_enano":
			# Pivote en el puño (0,0,0); mango de roble en +Y, pico afilado hacia -Z y mazo rompepiedras hacia +Z
			var raiz_p: Node3D = Node3D.new()
			raiz_p.name = "DwarfPickaxeRoot"
			_cyl(raiz_p, "PickaxeShaftMesh", 0.030, 0.034, 0.84, Vector3(0.0, 0.24, 0.0), mat_roble, Vector3.ZERO, 7)
			_cyl(raiz_p, "PickaxeLeatherGrip", 0.040, 0.040, 0.20, Vector3(0.0, 0.0, 0.0), mat_cuero, Vector3.ZERO, 7)
			_cyl(raiz_p, "PickaxeBrassCollar", 0.044, 0.042, 0.065, Vector3(0.0, 0.44, 0.0), mat_laton, Vector3.ZERO, 7)
			agregar_malla_custom(
				raiz_p,
				"PickaxePommel",
				crear_prisma_trapezoidal(0.075, 0.075, 0.055, 0.055, 0.065),
				Vector3(0.0, -0.18, 0.0),
				Vector3.ZERO,
				mat_hierro
			)
			agregar_malla_custom(
				raiz_p,
				"PickaxeHeadHub",
				crear_prisma_trapezoidal(0.11, 0.16, 0.10, 0.14, 0.13),
				Vector3(0.0, 0.56, 0.0),
				Vector3.ZERO,
				mat_hierro
			)
			# Brazo frontal afilado de pico minero hacia -Z
			agregar_malla_custom(
				raiz_p,
				"PickaxeFrontSpike",
				crear_hoja_biselada(0.078, 0.042, 0.062, 0.16, 0.18),
				Vector3(0.0, 0.56, -0.06),
				Vector3(-104.0, 0.0, 0.0),
				mat_acero
			)
			# Brazo trasero mazo rompepiedras biselado hacia +Z
			agregar_malla_custom(
				raiz_p,
				"PickaxeBackHammer",
				crear_prisma_trapezoidal(0.115, 0.115, 0.088, 0.088, 0.20),
				Vector3(0.0, 0.55, 0.14),
				Vector3(96.0, 0.0, 0.0),
				mat_hierro
			)
			agregar_malla_custom(
				raiz_p,
				"PickaxeHammerFace",
				crear_prisma_trapezoidal(0.125, 0.125, 0.105, 0.105, 0.045),
				Vector3(0.0, 0.54, 0.24),
				Vector3(96.0, 0.0, 0.0),
				mat_acero
			)
			return raiz_p

		"baston_wendigo":
			# Pivote en el puño (0,0,0); vara retorcida de hueso congelado + 2 astas abrazando cristal de hielo azul emisivo
			var raiz_w: Node3D = Node3D.new()
			raiz_w.name = "WendigoStaffRoot"
			_cyl(raiz_w, "WendigoStaffLower", 0.032, 0.022, 0.86, Vector3(0.0, -0.34, 0.01), mat_hueso_osc, Vector3(3.0, 0.0, 2.0), 6)
			_cyl(raiz_w, "WendigoStaffMid", 0.036, 0.032, 0.56, Vector3(0.01, 0.34, -0.01), mat_hueso, Vector3(-5.0, 0.0, -6.0), 6)
			_cyl(raiz_w, "WendigoStaffUpper", 0.042, 0.036, 0.30, Vector3(-0.02, 0.72, -0.03), mat_hueso, Vector3(7.0, 0.0, 8.0), 6)
			_cyl(raiz_w, "WendigoStaffGripWrap", 0.040, 0.038, 0.22, Vector3(0.0, 0.0, 0.0), mat_cuero, Vector3.ZERO, 6)
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffFrostCollar",
				crear_prisma_trapezoidal(0.11, 0.11, 0.14, 0.14, 0.09),
				Vector3(-0.01, 0.84, -0.02),
				Vector3.ZERO,
				mat_escarcha
			)
			# 2 astas pequeñas abrazando el cristal superior
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffAntlerL",
				crear_prisma_trapezoidal(0.042, 0.042, 0.018, 0.018, 0.32),
				Vector3(-0.11, 0.99, -0.02),
				Vector3(0.0, 0.0, 28.0),
				mat_hueso
			)
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffAntlerTipL",
				crear_prisma_trapezoidal(0.024, 0.024, 0.010, 0.010, 0.16),
				Vector3(-0.14, 1.15, -0.04),
				Vector3(-12.0, 0.0, -14.0),
				mat_hueso
			)
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffAntlerR",
				crear_prisma_trapezoidal(0.042, 0.042, 0.018, 0.018, 0.32),
				Vector3(0.09, 0.99, -0.02),
				Vector3(0.0, 0.0, -28.0),
				mat_hueso
			)
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffAntlerTipR",
				crear_prisma_trapezoidal(0.024, 0.024, 0.010, 0.010, 0.16),
				Vector3(0.12, 1.15, -0.04),
				Vector3(-12.0, 0.0, 14.0),
				mat_hueso
			)
			# Cristal de hielo azul emisivo (SHADING_MODE_UNSHADED) facetado en bipirámide
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffCrystalTop",
				crear_hoja_biselada(0.12, 0.085, 0.11, 0.08, 0.15),
				Vector3(-0.01, 1.02, -0.02),
				Vector3.ZERO,
				mat_cristal_hielo
			)
			agregar_malla_custom(
				raiz_w,
				"WendigoStaffCrystalBottom",
				crear_hoja_biselada(0.12, 0.06, 0.11, 0.04, 0.11),
				Vector3(-0.01, 1.02, -0.02),
				Vector3(180.0, 0.0, 0.0),
				mat_cristal_hielo
			)
			return raiz_w

		_:
			var fallback_m: Node3D = Node3D.new()
			fallback_m.name = "MountainWeaponFallback"
			_box(fallback_m, "FallbackMesh", Vector3(0.10, 0.42, 0.10), Vector3.ZERO, mat_hierro)
			return fallback_m


# ============================================================================
# ARMAS DETALLADAS DEL BESTIARIO DEL VOLCÁN (FASE 16.1, TEXTURE_FILTER_NEAREST)
# ============================================================================

static func construir_arma_enemigo_volcan(tipo_arma: String) -> Node3D:
	var mat_hueso: StandardMaterial3D = _crear_mat(Color(0.88, 0.84, 0.74, 1.0), 0.84)
	var mat_hueso_osc: StandardMaterial3D = _crear_mat(Color(0.58, 0.53, 0.45, 1.0), 0.90)
	var mat_tela_calc: StandardMaterial3D = _crear_mat(Color(0.20, 0.14, 0.13, 1.0), 0.94)
	var mat_hierro_ox: StandardMaterial3D = _crear_mat(Color(0.34, 0.25, 0.22, 1.0), 0.56, 0.65)
	var mat_hierro_osc: StandardMaterial3D = _crear_mat(Color(0.16, 0.15, 0.19, 1.0), 0.48, 0.74)
	var mat_acero_osc: StandardMaterial3D = _crear_mat(Color(0.54, 0.56, 0.60, 1.0), 0.36, 0.78)
	var mat_ceniza_roja: StandardMaterial3D = _crear_mat(Color(0.74, 0.22, 0.12, 1.0), 0.62)
	var mat_brasa: StandardMaterial3D = _crear_mat(Color(1.0, 0.42, 0.08, 1.0), 0.15, 0.0, true)
	var mat_filo_espectral: StandardMaterial3D = _crear_mat(Color(1.0, 0.22, 0.34, 1.0), 0.12, 0.0, true)
	var mat_calavera_fuego: StandardMaterial3D = _crear_mat(Color(1.0, 0.54, 0.16, 1.0), 0.12, 0.0, true)

	match tipo_arma:
		"espada_esqueleto":
			# Pivote en el puño (0,0,0), hoja biselada mellada apuntando hacia +Y
			var raiz_esp: Node3D = Node3D.new()
			raiz_esp.name = "SkeletonSwordRoot"
			_cyl(raiz_esp, "SwordBoneGrip", 0.026, 0.028, 0.24, Vector3(0.0, 0.0, 0.0), mat_hueso_osc, Vector3.ZERO, 6)
			agregar_malla_custom(raiz_esp, "SwordClothWrap", crear_prisma_trapezoidal(0.068, 0.068, 0.064, 0.064, 0.16), Vector3(0.0, 0.0, 0.0), Vector3(0.0, 18.0, 0.0), mat_tela_calc)
			agregar_malla_custom(raiz_esp, "SwordBonePommel", crear_prisma_trapezoidal(0.082, 0.062, 0.056, 0.048, 0.065), Vector3(0.0, -0.15, 0.0), Vector3.ZERO, mat_hueso)
			agregar_malla_custom(raiz_esp, "SwordRustGuardL", crear_prisma_trapezoidal(0.14, 0.052, 0.09, 0.042, 0.055), Vector3(-0.075, 0.135, 0.0), Vector3(0.0, 0.0, 14.0), mat_hierro_ox)
			agregar_malla_custom(raiz_esp, "SwordRustGuardR", crear_prisma_trapezoidal(0.14, 0.052, 0.09, 0.042, 0.055), Vector3(0.075, 0.135, 0.0), Vector3(0.0, 0.0, -14.0), mat_hierro_ox)
			agregar_malla_custom(raiz_esp, "SwordNotchedBlade", crear_hoja_biselada(0.105, 0.072, 0.036, 0.56, 0.22), Vector3(0.0, 0.16, 0.0), Vector3.ZERO, mat_acero_osc)
			agregar_malla_custom(raiz_esp, "SwordAshVein", crear_prisma_trapezoidal(0.034, 0.040, 0.018, 0.030, 0.44), Vector3(0.0, 0.42, 0.0), Vector3.ZERO, mat_ceniza_roja)
			agregar_malla_custom(raiz_esp, "SwordNotchTooth", crear_prisma_trapezoidal(0.045, 0.030, 0.018, 0.022, 0.10), Vector3(0.042, 0.52, 0.0), Vector3(0.0, 0.0, -24.0), mat_hierro_ox)
			return raiz_esp

		"hueso_arrojadizo_esqueleto":
			# Fémur/jabalina ósea esculpida con epífisis facetadas y punta astillada hacia +Y
			var raiz_h: Node3D = Node3D.new()
			raiz_h.name = "SkeletonBoneRoot"
			agregar_malla_custom(raiz_h, "BoneJavelinShaft", crear_prisma_trapezoidal(0.062, 0.058, 0.054, 0.052, 0.72), Vector3(0.0, 0.16, 0.0), Vector3.ZERO, mat_hueso)
			agregar_malla_custom(raiz_h, "BoneGripWrap", crear_prisma_trapezoidal(0.076, 0.072, 0.074, 0.070, 0.18), Vector3(0.0, 0.0, 0.0), Vector3.ZERO, mat_tela_calc)
			# Epífisis inferior doble facetada
			agregar_malla_custom(raiz_h, "BoneEpiphysisLowL", crear_prisma_trapezoidal(0.078, 0.072, 0.056, 0.054, 0.11), Vector3(-0.045, -0.22, 0.0), Vector3(0.0, 0.0, 26.0), mat_hueso)
			agregar_malla_custom(raiz_h, "BoneEpiphysisLowR", crear_prisma_trapezoidal(0.078, 0.072, 0.056, 0.054, 0.11), Vector3(0.045, -0.22, 0.0), Vector3(0.0, 0.0, -26.0), mat_hueso)
			# Epífisis superior astillada + punta afilada
			agregar_malla_custom(raiz_h, "BoneEpiphysisTopL", crear_prisma_trapezoidal(0.068, 0.064, 0.048, 0.046, 0.10), Vector3(-0.042, 0.50, 0.0), Vector3(0.0, 0.0, -24.0), mat_hueso_osc)
			agregar_malla_custom(raiz_h, "BoneSplinterTip", crear_hoja_biselada(0.084, 0.046, 0.054, 0.14, 0.22), Vector3(0.0, 0.52, 0.0), Vector3.ZERO, mat_hueso)
			return raiz_h

		"cetro_ingeniero_esqueleto":
			# Asta de hierro oscuro rematada por jaula de costillas y cráneo con brasas naranja unshaded
			var raiz_c: Node3D = Node3D.new()
			raiz_c.name = "SkeletonStaffRoot"
			_cyl(raiz_c, "StaffDarkIronShaft", 0.028, 0.034, 1.38, Vector3(0.0, 0.22, 0.0), mat_hierro_osc, Vector3.ZERO, 6)
			_cyl(raiz_c, "StaffGripWrap", 0.040, 0.038, 0.22, Vector3(0.0, 0.0, 0.0), mat_tela_calc, Vector3.ZERO, 6)
			_cyl(raiz_c, "StaffCollarRing", 0.054, 0.046, 0.08, Vector3(0.0, 0.84, 0.0), mat_hierro_ox, Vector3.ZERO, 6)
			agregar_malla_custom(raiz_c, "StaffButtSpike", crear_hoja_biselada(0.052, 0.026, 0.052, 0.06, 0.14), Vector3(0.0, -0.47, 0.0), Vector3(180.0, 0.0, 0.0), mat_hierro_ox)
			# Jaula de 4 costillas diagonales rodeando el cráneo
			for idx_rib: int in range(4):
				var ang_rib: float = float(idx_rib) * (TAU / 4.0) + 0.40
				agregar_malla_custom(
					raiz_c,
					"StaffRibCage_%d" % idx_rib,
					crear_prisma_trapezoidal(0.046, 0.042, 0.028, 0.028, 0.30, -0.04),
					Vector3(cos(ang_rib) * 0.12, 0.99, sin(ang_rib) * 0.12),
					Vector3(sin(ang_rib) * -22.0, -rad_to_deg(ang_rib), cos(ang_rib) * 22.0),
					mat_hueso
				)
			# Cráneo superior con brasas naranja unshaded
			agregar_malla_custom(raiz_c, "StaffTopSkull", crear_prisma_trapezoidal(0.15, 0.16, 0.19, 0.20, 0.19), Vector3(0.0, 1.06, 0.0), Vector3.ZERO, mat_hueso)
			agregar_malla_custom(raiz_c, "StaffSkullEmberCore", crear_hoja_biselada(0.11, 0.08, 0.11, 0.08, 0.10), Vector3(0.0, 1.12, 0.0), Vector3.ZERO, mat_brasa)
			_box(raiz_c, "StaffSkullEyeL", Vector3(0.042, 0.036, 0.03), Vector3(-0.046, 1.07, -0.095), mat_brasa)
			_box(raiz_c, "StaffSkullEyeR", Vector3(0.042, 0.036, 0.03), Vector3(0.046, 1.07, -0.095), mat_brasa)
			return raiz_c

		"guadana_reaper":
			# Asta larga oscura curvada en 3 tramos con collarines metálicos + hoja gigante de guadaña en 2 planos biselados
			var raiz_g: Node3D = Node3D.new()
			raiz_g.name = "ReaperScytheRoot"
			_cyl(raiz_g, "ScytheShaftLow", 0.030, 0.024, 0.72, Vector3(0.0, -0.34, 0.02), mat_hierro_osc, Vector3(4.0, 0.0, -3.0), 6)
			_cyl(raiz_g, "ScytheShaftMid", 0.034, 0.030, 0.68, Vector3(0.01, 0.34, -0.02), mat_hierro_osc, Vector3(-5.0, 0.0, 4.0), 6)
			_cyl(raiz_g, "ScytheShaftTop", 0.038, 0.034, 0.56, Vector3(-0.02, 0.94, -0.06), mat_hierro_osc, Vector3(12.0, 0.0, -6.0), 6)
			_cyl(raiz_g, "ScytheGripWrap", 0.042, 0.040, 0.24, Vector3(0.0, 0.0, 0.0), mat_tela_calc, Vector3.ZERO, 6)
			_cyl(raiz_g, "ScytheCollarLow", 0.044, 0.044, 0.055, Vector3(0.0, -0.14, 0.0), mat_hierro_ox, Vector3.ZERO, 6)
			_cyl(raiz_g, "ScytheCollarMid", 0.046, 0.044, 0.06, Vector3(0.0, 0.66, -0.04), mat_hierro_ox, Vector3.ZERO, 6)
			agregar_malla_custom(raiz_g, "ScytheButtSpike", crear_hoja_biselada(0.055, 0.024, 0.055, 0.06, 0.18), Vector3(0.0, -0.72, 0.04), Vector3(180.0, 0.0, 0.0), mat_acero_osc)
			agregar_malla_custom(raiz_g, "ScytheHeadSocket", crear_prisma_trapezoidal(0.11, 0.14, 0.12, 0.16, 0.18), Vector3(-0.02, 1.20, -0.09), Vector3(14.0, 0.0, 0.0), mat_hierro_ox)
			agregar_malla_custom(raiz_g, "ScytheCrownSpike", crear_hoja_biselada(0.068, 0.032, 0.056, 0.09, 0.16), Vector3(-0.02, 1.32, -0.05), Vector3(18.0, 0.0, 0.0), mat_acero_osc)
			# Hoja gigante de guadaña en 2 planos biselados hacia -Z con filo espectral/magma emisivo
			agregar_malla_custom(
				raiz_g,
				"ReaperScytheBladeMesh",
				crear_hoja_biselada(0.24, 0.18, 0.048, 0.42, 0.28),
				Vector3(-0.02, 1.22, -0.14),
				Vector3(-104.0, 0.0, 90.0),
				mat_acero_osc
			)
			agregar_malla_custom(
				raiz_g,
				"ScytheBladeOuterHook",
				crear_hoja_biselada(0.19, 0.06, 0.040, 0.30, 0.34),
				Vector3(-0.02, 1.07, -0.58),
				Vector3(-134.0, 0.0, 90.0),
				mat_acero_osc
			)
			agregar_malla_custom(
				raiz_g,
				"ScytheSpectralEdgeInner",
				crear_hoja_biselada(0.09, 0.05, 0.028, 0.46, 0.30),
				Vector3(-0.02, 1.14, -0.22),
				Vector3(-116.0, 0.0, 90.0),
				mat_filo_espectral
			)
			return raiz_g

		"farol_reaper":
			# Farol octogonal de hierro con calavera ardiente interior unshaded
			var raiz_f: Node3D = Node3D.new()
			raiz_f.name = "ReaperLanternRoot"
			_cyl(raiz_f, "LanternChainLink", 0.014, 0.014, 0.18, Vector3(0.0, -0.08, 0.0), mat_hierro_ox, Vector3.ZERO, 6)
			agregar_malla_custom(raiz_f, "LanternTopCap", crear_prisma_trapezoidal(0.24, 0.24, 0.08, 0.08, 0.11), Vector3(0.0, -0.20, 0.0), Vector3.ZERO, mat_hierro_osc)
			agregar_malla_custom(raiz_f, "LanternBottomBase", crear_prisma_trapezoidal(0.12, 0.12, 0.22, 0.22, 0.09), Vector3(0.0, -0.51, 0.0), Vector3.ZERO, mat_hierro_osc)
			for idx_p: int in range(4):
				var ang_p: float = float(idx_p) * (TAU / 4.0) + 0.785
				agregar_malla_custom(
					raiz_f,
					"LanternCageBar_%d" % idx_p,
					crear_prisma_trapezoidal(0.028, 0.028, 0.028, 0.028, 0.24),
					Vector3(cos(ang_p) * 0.11, -0.36, sin(ang_p) * 0.11),
					Vector3.ZERO,
					mat_hierro_ox
				)
			agregar_malla_custom(raiz_f, "LanternBurningSkull", crear_prisma_trapezoidal(0.11, 0.12, 0.13, 0.14, 0.15), Vector3(0.0, -0.36, 0.0), Vector3.ZERO, mat_calavera_fuego)
			agregar_malla_custom(raiz_f, "LanternFlameWisp", crear_hoja_biselada(0.08, 0.04, 0.08, 0.05, 0.09), Vector3(0.0, -0.29, 0.0), Vector3.ZERO, mat_brasa)
			return raiz_f

		_:
			var fallback_v: Node3D = Node3D.new()
			fallback_v.name = "VolcanoWeaponFallback"
			_box(fallback_v, "FallbackMesh", Vector3(0.10, 0.42, 0.10), Vector3.ZERO, mat_hierro_osc)
			return fallback_v
