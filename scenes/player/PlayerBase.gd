class_name PlayerBase
extends CharacterBody3D
## Controlador base del jugador 3D con cámara dual 1P/3P, estados de movimiento, parry/bloqueo, proyectiles y hechizos.

enum EstadoMovimiento {
	NORMAL,
	CORRIENDO,
	DASH,
	DESLIZAMIENTO,
}

const RUTA_PROYECTIL_ARMA: String = "res://scenes/weapons/WeaponProjectile.tscn"
const ESCENAS_POR_CLASE: Dictionary = {
	"Caballero": "res://scenes/player/KnightPlayer.tscn",
	"Barbaro": "res://scenes/player/BarbarianPlayer.tscn",
	"Hechicero": "res://scenes/player/SorcererPlayer.tscn",
}
const RUTAS_MODELOS_GLB_CLASE: Dictionary = {
	"Caballero": [
		"res://assets/models/caballero.glb",
		"res://assets/models/caballero_shaded.glb",
	],
	"Barbaro": [
		"res://assets/models/barbaro.glb",
		"res://assets/models/barbaro_shaded.glb",
	],
	"Hechicero": [
		"res://assets/models/mago.glb",
		"res://assets/models/mago_shaded.glb",
	],
}
const ALTURA_OBJETIVO_MODELO_CLASE: float = 1.78

static var _cache_escenas_glb_clase: Dictionary = {}
static var _shader_articulacion_glb: Shader = null

const FOV_PRIMERA_PERSONA: float = 90.0
const FOV_TERCERA_PERSONA: float = 75.0
const LIMITE_PITCH_RAD: float = deg_to_rad(80.0)

const VELOCIDAD_SALTO: float = 6.5
const ACELERACION_SUELO: float = 18.0
const ACELERACION_AIRE: float = 8.0
const FRICCION_SUELO: float = 20.0

const UMBRAL_PULSACION_CORTA: float = 0.20

const DISTANCIA_DASH: float = 4.0
const DURACION_DASH: float = 0.15
const VELOCIDAD_DASH: float = DISTANCIA_DASH / DURACION_DASH
const TIEMPO_RECARGA_DASH: float = 2.5

const MULTIPLICADOR_SALTO_DESLIZAMIENTO: float = 1.38
const MULTIPLICADOR_IMPULSO_HORIZONTAL_SLIDE_JUMP: float = 1.85
const FOV_BOOST_DASH: float = 12.0
const ROLL_CAMARA_DASH_RAD: float = deg_to_rad(4.8)

const MULTIPLICADOR_SPRINT: float = 1.40
const COSTO_ENERGIA_SPRINT_SEG: float = 8.0

const DURACION_DESLIZAMIENTO: float = 0.80
const MULTIPLICADOR_VEL_DESLIZAMIENTO: float = 2.15
const ALTURA_CAPSULA_PIE: float = 1.8
const POS_Y_CAPSULA_PIE: float = 0.9
const ALTURA_CAPSULA_SLIDE: float = 0.9
const POS_Y_CAPSULA_SLIDE: float = 0.45
const ALTURA_CABEZA_PIE: float = 1.6
const ALTURA_CABEZA_SLIDE: float = 0.8
const PITCH_MODELO_DESLIZAMIENTO_RAD: float = deg_to_rad(24.0)
const YAW_PERFIL_DESLIZAMIENTO_RAD: float = deg_to_rad(-22.0)
const ROLL_MODELO_DESLIZAMIENTO_RAD: float = deg_to_rad(-10.0)
const OFFSET_POS_MODELO_DESLIZAMIENTO: Vector3 = Vector3(0.0, -0.22, -0.14)
const FOV_BOOST_DESLIZAMIENTO: float = 6.5

const DURACION_VENTANA_PARRY: float = 0.20
const ENERGIA_GANADA_PARRY_EXITOSO: float = 30.0
const PENALIZACION_ENERGIA_PARRY_FALLIDO: float = 20.0
const COSTO_ENERGIA_BLOQUEO_SEG: float = 10.0
const COSTO_ENERGIA_IMPACTO_BLOQUEO: float = 12.0
const MITIGACION_GUARDIA_SIN_ESCUDO: float = 0.50

const MULTIPLICADOR_COSTO_BERSERKER: float = 1.25
const MULTIPLICADOR_DANO_BERSERKER: float = 1.50
const BONUS_DEFENSA_BERSERKER: float = 0.30

const DELAY_REGEN_ENERGIA: float = 1.0
const TASA_REGEN_ENERGIA_SEG: float = 18.0
const MANA_POR_GOLPE_BASICO: float = 4.0
const RABIA_POR_BAJA_ENEMIGA: float = 10.0

const COOLDOWN_CAMBIO_ARMA: float = 0.30
const DURACION_INVULNERABILIDAD_REVIVIR: float = 3.0

const UMBRAL_INICIO_CARGA_MELEE_S: float = 0.12
const TIEMPO_MAX_CARGA_MELEE_S: float = 0.85
const COOLDOWN_POST_TAJO_CARGADO_S: float = 0.08
const COSTO_ENERGIA_CARGA_MELEE_SEG: float = 16.0
const MULTIPLICADOR_MAX_GOLPE_CARGADO: float = 2.25
const RADIO_BASE_TAJO_CARGADO_M: float = 4.2
const RADIO_MAX_TAJO_CARGADO_M: float = 5.6
const EMPUJE_TAJO_CARGADO: float = 9.5

@export var sensibilidad_raton: float = 0.0022
@export var multiplicador_gravedad: float = 1.0

# --- Nodos de la jerarquía de PlayerBase.tscn ---
@onready var colision_pie: CollisionShape3D = $StandingCollision
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_cuerpo: MeshInstance3D = $VisualRoot/BodyMesh
@onready var vfx_escudo_parry: Node3D = $VisualRoot/ParryShieldVFX
@onready var pivote_cabeza: Node3D = $HeadPivot
@onready var camara_1p: Camera3D = $HeadPivot/FirstPersonCamera
@onready var rayo_interaccion: RayCast3D = $HeadPivot/InteractionRay
@onready var anclaje_arma_1p: Node3D = $HeadPivot/WeaponAttachment1P
@onready var hitbox_melee: Area3D = $HeadPivot/MeleeHitbox
@onready var brazo_camara_3p: SpringArm3D = $HeadPivot/SpringArm3D
@onready var camara_3p: Camera3D = $HeadPivot/SpringArm3D/ThirdPersonCamera

var anclaje_mano_izq_1p: Node3D = null
var anclaje_arma_3p: Node3D = null
var anclaje_mano_izq_3p: Node3D = null
var anclaje_reserva_3p: Node3D = null
var anclaje_secundaria_3p: Node3D = null
var _tween_anim_arma: Tween = null
var _modelo_clase_3d: Node3D = null
var _clase_modelo_3d_cargada: String = ""
var _fase_ciclo_paso_3p: float = 0.0
var _ultimo_seno_paso_sfx: float = 0.0
var _fase_respiracion_3p: float = 0.0
var _peso_locomocion_3p: float = 0.0
var _peso_bloqueo_3p: float = 0.0
var _peso_deslizamiento_3p: float = 0.0
var _en_postura_slide_visual: bool = false
var _particulas_deslizamiento_3d: CPUParticles3D = null
var _tipo_anim_arma_activa: String = ""
var _tiempo_anim_arma_restante: float = 0.0
var _duracion_anim_arma_actual: float = 0.22
var _mano_alternada_dual: bool = false
var _ultima_rot_brazo_der_3p: Vector3 = Vector3(0.54, -0.24, -0.72)
var _ultima_rot_brazo_izq_3p: Vector3 = Vector3(0.46, 0.28, 0.72)
var _recoil_impacto_3p: float = 0.0

# --- Componentes modulares de Fase 3 ---
var procesador_elemental: ElementalProcessor = null
var lanzador_hechizos: SpellCaster = null
var _escena_proyectil_cache: PackedScene = null

# --- Cámara ---
var es_primera_persona: bool = true
var _pitch_actual: float = 0.0
var _trauma_camara: float = 0.0

# --- Máquina de Estados de Movimiento ---
var estado_movimiento: EstadoMovimiento = EstadoMovimiento.NORMAL
var _estaba_en_suelo_prev: bool = true
var _vel_y_prev_aire: float = 0.0
var cargas_dash_max: int = 2
var cargas_dash_actuales: int = 2
var saltos_aire_max: int = 0
var saltos_aire_restantes: int = 0
var temporizador_recarga_dash: float = 0.0
var tiempo_restante_dash: float = 0.0
var direccion_dash: Vector3 = Vector3.FORWARD
var es_invulnerable_dash: bool = false

var tiempo_shift_presionado: float = 0.0
var shift_mantenido: bool = false

var tiempo_restante_deslizamiento: float = 0.0
var direccion_deslizamiento: Vector3 = Vector3.FORWARD
var _velocidad_aerea_slide_jump: float = 0.0
var _direccion_aerea_slide_jump: Vector3 = Vector3.ZERO
var _offset_fov_dash: float = 0.0
var _roll_camara_actual: float = 0.0
var _intervalo_fantasma_dash: float = 0.0
var _fantasmas_dash_emitidos: int = 0
var _capa_lineas_dash: CanvasLayer = null
var _rect_lineas_dash: ColorRect = null
var _mat_lineas_dash: ShaderMaterial = null
var _intensidad_lineas_dash: float = 0.0

# --- Estadísticas y Recursos ---
var clase_actual: String = "Caballero"
var salud_max: float = 100.0
var salud_actual: float = 100.0
var energia_max: float = 100.0
var energia_actual: float = 100.0
var tipo_recurso_especial: String = "Mana"
var recurso_especial_max: float = 100.0
var recurso_especial_actual: float = 100.0
var regen_mana_por_seg: float = 5.0
var velocidad_movimiento_base: float = 5.0
var defensa_base_clase: float = 0.25
var descuento_mana_hechizos: float = 0.0
var cargas_dash_base_clase: int = 2

const DELAY_REGEN_SALUD_TRAS_DANO: float = 4.0
var regen_salud_por_seg: float = 1.5
var temporizador_espera_regen_salud: float = 0.0

var temporizador_espera_regen_energia: float = 0.0
var tiempo_invulnerabilidad_revivir: float = 0.0
var esta_muerto: bool = false
var _mano_ataque_alternada: bool = false

# --- Estados de Clase y Buffs de Hechizos ---
var modo_berserker_activo: bool = false
var tiempo_restante_berserker: float = 0.0
var duracion_total_berserker_actual: float = 10.0
var tiempo_buff_velocidad_interminable: float = 0.0
var tiempo_buff_boost_dano: float = 0.0
var tiempo_buff_invisibilidad: float = 0.0
var tiempo_quemadura_jefe: float = 0.0
var dps_quemadura_jefe: float = 0.0
var _acum_tick_quemadura_jefe: float = 0.0
var tiempo_escarcha_jefe: float = 0.0
var factor_lentitud_escarcha: float = 0.0

# --- Combate, Armas, Parry y Bloqueo ---
var usando_arma_principal: bool = true
var arma_activa: WeaponData = null
var arma_secundaria_reserva: WeaponData = null
var cooldown_ataque_restante: float = 0.0
var cooldown_cambio_arma: float = 0.0
var _emitiendo_arma_cambiada_local: bool = false

var tiempo_clic_derecho: float = 0.0
var clic_derecho_mantenido: bool = false
var ventana_parry_activa: bool = false
var tiempo_restante_ventana_parry: float = 0.0
var parry_conectado_en_ventana: bool = false
var esta_bloqueando: bool = false
var tiempo_bloqueo_inhabilitado: float = 0.0

var cargando_golpe_melee: bool = false
var cargando_golpe_pesado_melee: bool = false
var tiempo_carga_melee_actual: float = 0.0
var _clic_izquierdo_melee_retenido: bool = false
var _tiempo_clic_izquierdo_melee: float = 0.0
var _multiplicador_golpe_cargado_activo: float = 1.0

# --- Hechizos ---
var indice_hechizo_seleccionado: int = 0


static func instanciar_jugador_segun_clase(clase: String) -> PlayerBase:
	var ruta: String = str(ESCENAS_POR_CLASE.get(clase, "res://scenes/player/PlayerBase.tscn"))
	if not ResourceLoader.exists(ruta):
		ruta = "res://scenes/player/PlayerBase.tscn"
	var recurso: Resource = ResourceLoader.load(ruta)
	if recurso is PackedScene:
		var escena: PackedScene = recurso
		var nodo: Node = escena.instantiate()
		if nodo is PlayerBase:
			var jugador: PlayerBase = nodo
			return jugador
	return PlayerBase.new()


static func _normalizar_clave_clase_glb(nombre_clase: String) -> String:
	if RUTAS_MODELOS_GLB_CLASE.has(nombre_clase):
		return nombre_clase
	var limpio: String = nombre_clase.strip_edges().to_lower()
	match limpio:
		"caballero", "knight":
			return "Caballero"
		"barbaro", "bárbaro", "barbarian":
			return "Barbaro"
		"hechicero", "mago", "sorcerer", "wizard":
			return "Hechicero"
	return ""


static func _obtener_shader_articulacion_glb() -> Shader:
	if _shader_articulacion_glb != null:
		return _shader_articulacion_glb
	var shader: Shader = Shader.new()
	shader.code = """shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform bool use_albedo_tex = false;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float roughness_val = 0.85;
uniform float metallic_val = 0.1;
uniform sampler2D orm_tex : hint_default_white, filter_nearest;
uniform bool use_orm_tex = false;
uniform sampler2D normal_tex : hint_normal, filter_nearest;
uniform bool use_normal_tex = false;

uniform vec3 model_min = vec3(-0.5, 0.0, -0.3);
uniform vec3 model_size = vec3(1.0, 1.78, 0.6);

uniform float walk_phase = 0.0;
uniform float walk_amount = 0.0;
uniform float air_amount = 0.0;
uniform float slide_amount = 0.0;
uniform float breathe_phase = 0.0;
uniform float torso_twist = 0.0;
uniform float torso_pitch = 0.0;

uniform vec3 right_arm_rot = vec3(0.54, -0.24, -0.72);
uniform vec3 left_arm_rot = vec3(0.46, 0.28, 0.72);

mat3 rot_x(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, -s), vec3(0.0, s, c));
}

mat3 rot_y(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(c, 0.0, s), vec3(0.0, 1.0, 0.0), vec3(-s, 0.0, c));
}

mat3 rot_z(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(c, -s, 0.0), vec3(s, c, 0.0), vec3(0.0, 0.0, 1.0));
}

void vertex() {
	vec3 sz = max(model_size, vec3(0.001));
	vec3 center = model_min + sz * 0.5;
	float h = clamp((VERTEX.y - model_min.y) / sz.y, 0.0, 1.0);
	float x_norm = (VERTEX.x - center.x) / (sz.x * 0.5);

	vec3 v = VERTEX;
	vec3 n = NORMAL;

	// 1. Articulación de piernas (h < 0.43) con transición suave central para túnicas y capas
	if (h < 0.43) {
		float peso_pierna = clamp((0.43 - h) / 0.43, 0.0, 1.0);
		float lado_suave = smoothstep(-0.08, 0.08, x_norm);
		float peso_sep_centro = smoothstep(0.0, 0.14, abs(x_norm));
		float fase_pierna = mix(walk_phase + 3.14159265, walk_phase, lado_suave);
		float onda_paso = sin(fase_pierna);
		float elevacion_paso = max(0.0, cos(fase_pierna));
		float inv_slide = (1.0 - slide_amount);
		float z_zancada = onda_paso * 0.36 * sz.z * walk_amount * inv_slide * peso_pierna * peso_sep_centro;
		float y_paso = elevacion_paso * 0.08 * sz.y * walk_amount * inv_slide * peso_pierna * peso_sep_centro;
		float y_aire = air_amount * 0.08 * sz.y * inv_slide * peso_pierna * mix(0.45, 1.0, smoothstep(-0.10, 0.10, x_norm));

		// Postura de deslizamiento táctico bajo: pierna delantera adelantada y trasera recogida sin desgarrar túnicas
		float z_slide = mix(0.24, -0.14, lado_suave) * sz.z * slide_amount * peso_pierna * peso_sep_centro;
		float y_slide = mix(0.03, 0.10, lado_suave) * sz.y * slide_amount * peso_pierna * mix(0.45, 1.0, peso_sep_centro);
		float x_slide = mix(-0.03, 0.08, lado_suave) * sz.x * slide_amount * peso_pierna * peso_sep_centro;

		v.x += x_slide;
		v.z += z_zancada + z_slide;
		v.y += y_paso + y_aire + y_slide;
	}

	// 1b. Suave ajuste aerodinámico anti-clipping para capa/túnica trasera en deslizamiento
	if (slide_amount > 0.001 && h < 0.56) {
		float mascara_capa_trasera = smoothstep(0.04 * sz.z, 0.22 * sz.z, center.z - VERTEX.z) * clamp((0.56 - h) / 0.56, 0.0, 1.0);
		float onda_viento_capa = sin(breathe_phase * 5.0 + x_norm * 4.5 + h * 6.0) * 0.02 * sz.y;
		v.y += (0.06 * sz.y + onda_viento_capa) * mascara_capa_trasera * slide_amount;
		v.z -= (0.08 * sz.z) * mascara_capa_trasera * slide_amount;
	}

	// 2. Articulación de brazos desde los hombros (protegiendo cadera/túnica)
	float xa = abs(x_norm);
	float arm_min_h = mix(0.51, 0.39, smoothstep(0.34, 0.72, xa));
	float mascara_altura_brazo = smoothstep(arm_min_h - 0.04, arm_min_h + 0.05, h) * (1.0 - smoothstep(0.75, 0.84, h));
	float mascara_lateral_brazo = smoothstep(0.30, 0.48, xa);
	float peso_brazo = mascara_altura_brazo * mascara_lateral_brazo;

	if (peso_brazo > 0.001) {
		bool es_lado_pos = (x_norm > 0.0);
		vec3 rot_objetivo = es_lado_pos ? left_arm_rot : right_arm_rot;
		vec3 pivote_hombro = vec3(
			center.x + (es_lado_pos ? 1.0 : -1.0) * (sz.x * 0.20),
			model_min.y + sz.y * 0.64,
			center.z
		);
		mat3 m_brazo = rot_y(rot_objetivo.y * peso_brazo) * rot_x(rot_objetivo.x * peso_brazo) * rot_z(rot_objetivo.z * peso_brazo);
		v = pivote_hombro + m_brazo * (v - pivote_hombro);
		n = normalize(m_brazo * n);
	}

	// 3. Torsión e inclinación de torso superior (h > 0.38) acoplada a brazos extendidos y flexión de rodilla en slide
	float peso_torso = mix(smoothstep(0.38, 0.68, h), 0.96, peso_brazo);
	if (peso_torso > 0.001) {
		vec3 pivote_cintura = vec3(center.x, model_min.y + sz.y * 0.42, center.z);
		mat3 m_torso = rot_y(torso_twist * peso_torso) * rot_x(torso_pitch * peso_torso);
		v = pivote_cintura + m_torso * (v - pivote_cintura);
		n = normalize(m_torso * n);
		v.y += sin(breathe_phase) * 0.009 * sz.y * peso_torso;
	}
	v.y -= 0.10 * sz.y * slide_amount * smoothstep(0.18, 0.55, h);

	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	vec4 base_col = albedo_color;
	if (use_albedo_tex) {
		vec4 tex_sample = texture(albedo_tex, UV);
		base_col.rgb *= tex_sample.rgb;
	}
	ALBEDO = base_col.rgb;
	float r_val = roughness_val;
	float m_val = metallic_val;
	if (use_orm_tex) {
		vec4 orm_sample = texture(orm_tex, UV);
		r_val *= orm_sample.g;
		m_val *= orm_sample.b;
	}
	ROUGHNESS = r_val;
	METALLIC = m_val;
	if (use_normal_tex) {
		NORMAL_MAP = texture(normal_tex, UV).xyz;
	}
}
"""
	_shader_articulacion_glb = shader
	return _shader_articulacion_glb


static func _crear_shader_material_articulado_glb(
	mat_origen: Material,
	aabb_ref: AABB,
	material_forzado: Material
) -> ShaderMaterial:
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = _obtener_shader_articulacion_glb()
	sm.set_shader_parameter("model_min", aabb_ref.position)
	sm.set_shader_parameter("model_size", aabb_ref.size)
	sm.set_shader_parameter("walk_phase", 0.0)
	sm.set_shader_parameter("walk_amount", 0.0)
	sm.set_shader_parameter("air_amount", 0.0)
	sm.set_shader_parameter("slide_amount", 0.0)
	sm.set_shader_parameter("breathe_phase", 0.0)
	sm.set_shader_parameter("torso_twist", 0.0)
	sm.set_shader_parameter("torso_pitch", 0.0)
	sm.set_shader_parameter("right_arm_rot", Vector3(0.56, -0.25, -0.72))
	sm.set_shader_parameter("left_arm_rot", Vector3(0.46, 0.28, 0.72))

	if material_forzado != null:
		sm.set_shader_parameter("use_albedo_tex", false)
		sm.set_shader_parameter("use_orm_tex", false)
		sm.set_shader_parameter("use_normal_tex", false)
		if material_forzado is BaseMaterial3D:
			var mf: BaseMaterial3D = material_forzado as BaseMaterial3D
			sm.set_shader_parameter("albedo_color", mf.albedo_color)
			sm.set_shader_parameter("roughness_val", mf.roughness)
			sm.set_shader_parameter("metallic_val", mf.metallic)
		else:
			sm.set_shader_parameter("albedo_color", Color(0.48, 0.48, 0.52, 1.0))
			sm.set_shader_parameter("roughness_val", 0.88)
			sm.set_shader_parameter("metallic_val", 0.0)
		return sm

	if mat_origen is BaseMaterial3D:
		var bm: BaseMaterial3D = mat_origen as BaseMaterial3D
		sm.set_shader_parameter("albedo_color", bm.albedo_color)
		sm.set_shader_parameter("roughness_val", bm.roughness)
		sm.set_shader_parameter("metallic_val", bm.metallic)
		if bm.albedo_texture != null:
			sm.set_shader_parameter("use_albedo_tex", true)
			sm.set_shader_parameter("albedo_tex", bm.albedo_texture)
		else:
			sm.set_shader_parameter("use_albedo_tex", false)
		if bm.roughness_texture != null and bm.metallic_texture == bm.roughness_texture:
			sm.set_shader_parameter("use_orm_tex", true)
			sm.set_shader_parameter("orm_tex", bm.roughness_texture)
		else:
			sm.set_shader_parameter("use_orm_tex", false)
		if bm.normal_texture != null:
			sm.set_shader_parameter("use_normal_tex", true)
			sm.set_shader_parameter("normal_tex", bm.normal_texture)
		else:
			sm.set_shader_parameter("use_normal_tex", false)
	else:
		sm.set_shader_parameter("use_albedo_tex", false)
		sm.set_shader_parameter("use_orm_tex", false)
		sm.set_shader_parameter("use_normal_tex", false)

	return sm


static func _recolectar_mallas_y_aabb_glb(
	nodo: Node,
	transform_local_glb: Transform3D,
	estado_aabb: Dictionary,
	lista_mallas: Array[MeshInstance3D]
) -> void:
	if nodo is MeshInstance3D:
		var mesh_inst: MeshInstance3D = nodo as MeshInstance3D
		lista_mallas.append(mesh_inst)
		if mesh_inst.mesh != null:
			var aabb_local: AABB = mesh_inst.get_aabb()
			if aabb_local.size.length_squared() > 0.000001:
				var aabb_en_glb: AABB = transform_local_glb * aabb_local
				if not bool(estado_aabb.get("inicializado", false)):
					estado_aabb["aabb"] = aabb_en_glb
					estado_aabb["inicializado"] = true
				else:
					var previo: AABB = estado_aabb["aabb"] as AABB
					estado_aabb["aabb"] = previo.merge(aabb_en_glb)

	for hijo: Node in nodo.get_children():
		var xform_hijo: Transform3D = transform_local_glb
		if hijo is Node3D:
			xform_hijo = transform_local_glb * (hijo as Node3D).transform
		_recolectar_mallas_y_aabb_glb(hijo, xform_hijo, estado_aabb, lista_mallas)


static func instanciar_modelo_personaje_clase(
	nombre_clase: String,
	altura_objetivo: float = ALTURA_OBJETIVO_MODELO_CLASE,
	material_forzado: Material = null
) -> Node3D:
	var clave_clase: String = _normalizar_clave_clase_glb(nombre_clase)
	if clave_clase.is_empty():
		return null
	return LowPolyModelFactory.construir_rig_heroe(clave_clase, altura_objetivo, material_forzado)


static func instanciar_modelo_glb_clase(
	nombre_clase: String,
	altura_objetivo: float = ALTURA_OBJETIVO_MODELO_CLASE,
	material_forzado: Material = null
) -> Node3D:
	return instanciar_modelo_personaje_clase(nombre_clase, altura_objetivo, material_forzado)


static func _rot_x_shader(a: float) -> Basis:
	var s: float = sin(a)
	var c: float = cos(a)
	return Basis(Vector3(1.0, 0.0, 0.0), Vector3(0.0, c, -s), Vector3(0.0, s, c))


static func _rot_y_shader(a: float) -> Basis:
	var s: float = sin(a)
	var c: float = cos(a)
	return Basis(Vector3(c, 0.0, s), Vector3(0.0, 1.0, 0.0), Vector3(-s, 0.0, c))


static func _rot_z_shader(a: float) -> Basis:
	var s: float = sin(a)
	var c: float = cos(a)
	return Basis(Vector3(c, -s, 0.0), Vector3(s, c, 0.0), Vector3(0.0, 0.0, 1.0))


static func aplicar_pose_modelo_glb(contenedor: Node3D, uniforms: Dictionary) -> void:
	if contenedor == null or not is_instance_valid(contenedor):
		return
	if bool(contenedor.get_meta("es_rig_articulado_heroe", false)):
		LowPolyModelFactory.aplicar_pose_rig_heroe(contenedor, uniforms)
		return
	var mats_raw: Variant = contenedor.get_meta("shader_materials_articulados", [])
	if not (mats_raw is Array):
		return
	var mats: Array = mats_raw as Array
	for mat_var: Variant in mats:
		if mat_var is ShaderMaterial:
			var sm: ShaderMaterial = mat_var as ShaderMaterial
			for clave: Variant in uniforms.keys():
				sm.set_shader_parameter(str(clave), uniforms[clave])


static func obtener_transform_mano_rig(contenedor: Node3D, es_mano_derecha: bool) -> Transform3D:
	if contenedor == null or not is_instance_valid(contenedor):
		return Transform3D.IDENTITY
	if bool(contenedor.get_meta("es_rig_articulado_heroe", false)):
		return LowPolyModelFactory.obtener_transform_mano_rig(contenedor, es_mano_derecha)
	return Transform3D.IDENTITY


static func aplicar_pose_brazos_modelo_glb(
	contenedor: Node3D,
	rot_brazo_der: Vector3,
	rot_brazo_izq: Vector3,
	torso_twist: float = 0.0,
	torso_pitch: float = 0.0
) -> void:
	aplicar_pose_modelo_glb(contenedor, {
		"right_arm_rot": rot_brazo_der,
		"left_arm_rot": rot_brazo_izq,
		"torso_twist": torso_twist,
		"torso_pitch": torso_pitch,
	})


static func calcular_posicion_mano_modelo_glb(
	es_mano_derecha: bool,
	rot_brazo: Vector3,
	torso_twist: float,
	torso_pitch: float,
	tamano_modelo: Vector3 = Vector3(1.74, 1.78, 0.52),
	offset_hacia_antebrazo: float = 0.0
) -> Vector3:
	var sz: Vector3 = Vector3(
		maxf(0.5, tamano_modelo.x),
		maxf(0.5, tamano_modelo.y),
		maxf(0.2, tamano_modelo.z)
	)
	var signo_glb: float = -1.0 if es_mano_derecha else 1.0
	var pivote_hombro_glb: Vector3 = Vector3(signo_glb * sz.x * 0.20, sz.y * 0.64, 0.0)
	var alc_x: float = lerpf(0.440, 0.375, clampf(offset_hacia_antebrazo, 0.0, 1.0))
	var alc_y: float = lerpf(0.511, 0.560, clampf(offset_hacia_antebrazo, 0.0, 1.0))
	var mano_a_glb: Vector3 = Vector3(signo_glb * sz.x * alc_x, sz.y * alc_y, 0.03)
	var m_brazo: Basis = _rot_y_shader(rot_brazo.y) * _rot_x_shader(rot_brazo.x) * _rot_z_shader(rot_brazo.z)
	var pos_glb: Vector3 = pivote_hombro_glb + m_brazo * (mano_a_glb - pivote_hombro_glb)

	var pivote_cintura_glb: Vector3 = Vector3(0.0, sz.y * 0.42, 0.0)
	var peso_torso_brazo: float = 0.96
	var m_torso: Basis = _rot_y_shader(torso_twist * peso_torso_brazo) * _rot_x_shader(torso_pitch * peso_torso_brazo)
	pos_glb = pivote_cintura_glb + m_torso * (pos_glb - pivote_cintura_glb)

	return Vector3(-pos_glb.x, pos_glb.y, -pos_glb.z)


func _actualizar_modelo_personaje_clase() -> void:
	if raiz_visual == null:
		return

	var clase_objetivo: String = clase_actual
	if _modelo_clase_3d != null and is_instance_valid(_modelo_clase_3d) and _clase_modelo_3d_cargada == clase_objetivo:
		if _modelo_clase_3d.get_parent() == raiz_visual:
			_modelo_clase_3d.visible = not es_primera_persona
			if malla_cuerpo != null:
				malla_cuerpo.visible = false
			_actualizar_animacion_corporal_y_manos_3p(0.0)
			return

	if _modelo_clase_3d != null and is_instance_valid(_modelo_clase_3d):
		if _modelo_clase_3d.get_parent() != null:
			_modelo_clase_3d.get_parent().remove_child(_modelo_clase_3d)
		_modelo_clase_3d.queue_free()
		_modelo_clase_3d = null
		_clase_modelo_3d_cargada = ""

	var modelo_nuevo: Node3D = PlayerBase.instanciar_modelo_glb_clase(clase_objetivo, ALTURA_OBJETIVO_MODELO_CLASE)
	if modelo_nuevo != null:
		_modelo_clase_3d = modelo_nuevo
		_clase_modelo_3d_cargada = clase_objetivo
		_modelo_clase_3d.position = Vector3.ZERO
		_modelo_clase_3d.scale = Vector3.ONE
		_modelo_clase_3d.visible = not es_primera_persona
		raiz_visual.add_child(_modelo_clase_3d)
		if malla_cuerpo != null:
			malla_cuerpo.visible = false
		_actualizar_animacion_corporal_y_manos_3p(0.0)
	elif malla_cuerpo != null:
		malla_cuerpo.visible = not es_primera_persona


static func _obtener_rot_base_arma_3p_deg(id_arma: String) -> Vector3:
	match id_arma:
		"ballesta":
			return Vector3(-8.0, -6.0, 4.0)
		"manos_agarre", "manos_agarre_izq":
			return Vector3(-68.0, -4.0, 4.0)
		"arco_normal":
			return Vector3(-42.0, 14.0, 8.0)
		"libro_magico":
			return Vector3(-56.0, -14.0, 12.0)
		_:
			return Vector3(-68.0, -8.0, 6.0)


func _actualizar_animacion_corporal_y_manos_3p(delta: float) -> void:
	var en_estado_slide: bool = (estado_movimiento == EstadoMovimiento.DESLIZAMIENTO) or _en_postura_slide_visual
	var objetivo_slide: float = 1.0 if en_estado_slide else 0.0
	if delta > 0.0:
		_peso_deslizamiento_3p = move_toward(_peso_deslizamiento_3p, objetivo_slide, delta * 14.0)
	else:
		_peso_deslizamiento_3p = objetivo_slide

	if camara_1p != null:
		var factor_cam_slide: float = clampf(delta * 12.0, 0.0, 1.0) if delta > 0.0 else 1.0
		camara_1p.rotation.z = lerpf(camara_1p.rotation.z, deg_to_rad(-6.5) * _peso_deslizamiento_3p, factor_cam_slide)

	var reposo_1p: Dictionary = _obtener_transform_reposo_arma_1p()
	var pos_base_1p: Vector3 = reposo_1p.get("pos", Vector3(0.38, -0.34, -0.44)) as Vector3
	var rot_base_1p_deg: Vector3 = reposo_1p.get("rot_deg", Vector3(10.0, -18.0, 0.0)) as Vector3

	if anclaje_arma_1p != null and (arma_activa == null or arma_activa.id != "arco_normal") and not cargando_golpe_pesado_melee and not cargando_golpe_melee and (_tween_anim_arma == null or not _tween_anim_arma.is_running()):
		var factor_arma_slide: float = clampf(delta * 12.0, 0.0, 1.0) if delta > 0.0 else 1.0
		var y_arma_1p_objetivo: float = pos_base_1p.y - 0.06 * _peso_deslizamiento_3p
		anclaje_arma_1p.position.y = lerpf(anclaje_arma_1p.position.y, y_arma_1p_objetivo, factor_arma_slide)
		anclaje_arma_1p.rotation.z = lerpf(anclaje_arma_1p.rotation.z, deg_to_rad(rot_base_1p_deg.z - 8.0 * _peso_deslizamiento_3p), factor_arma_slide)

	if anclaje_mano_izq_1p != null and es_primera_persona:
		var factor_izq_slide: float = clampf(delta * 12.0, 0.0, 1.0) if delta > 0.0 else 1.0
		if arma_activa != null and arma_activa.id == "arco_normal":
			if _tween_anim_arma == null or not _tween_anim_arma.is_running():
				var pos_arco_1p: Vector3 = reposo_1p.get("pos_izq", Vector3(-0.26, -0.14, -0.50)) as Vector3
				var rot_arco_1p_deg: Vector3 = reposo_1p.get("rot_izq_deg", Vector3(0.0, 6.0, -14.0)) as Vector3
				anclaje_mano_izq_1p.position.y = lerpf(anclaje_mano_izq_1p.position.y, pos_arco_1p.y - 0.06 * _peso_deslizamiento_3p, factor_izq_slide)
				anclaje_mano_izq_1p.rotation.z = lerpf(anclaje_mano_izq_1p.rotation.z, deg_to_rad(rot_arco_1p_deg.z - 8.0 * _peso_deslizamiento_3p), factor_izq_slide)
		elif arma_activa != null and (arma_activa.id == "dos_hachas" or arma_activa.id == "manos_agarre"):
			var base_y_izq: float = -0.34 if arma_activa.id == "dos_hachas" else -0.32
			var base_z_deg_izq: float = 0.0 if arma_activa.id == "dos_hachas" else -8.0
			anclaje_mano_izq_1p.position.y = lerpf(anclaje_mano_izq_1p.position.y, base_y_izq - 0.06 * _peso_deslizamiento_3p, factor_izq_slide)
			anclaje_mano_izq_1p.rotation.z = lerpf(anclaje_mano_izq_1p.rotation.z, deg_to_rad(base_z_deg_izq - 8.0 * _peso_deslizamiento_3p), factor_izq_slide)
		elif delta <= 0.0:
			_actualizar_postura_escudo_1p(0.0)

	if _particulas_deslizamiento_3d != null and is_instance_valid(_particulas_deslizamiento_3d):
		_particulas_deslizamiento_3d.emitting = (en_estado_slide and is_on_floor())

	if _modelo_clase_3d == null or not is_instance_valid(_modelo_clase_3d):
		return

	_modelo_clase_3d.visible = not es_primera_persona

	if delta > 0.0:
		_fase_respiracion_3p = fmod(_fase_respiracion_3p + delta * 2.4, TAU)
		if _recoil_impacto_3p > 0.0:
			_recoil_impacto_3p = move_toward(_recoil_impacto_3p, 0.0, delta / 0.16)
		if _tiempo_anim_arma_restante > 0.0:
			_tiempo_anim_arma_restante = maxf(0.0, _tiempo_anim_arma_restante - delta)
			if _tiempo_anim_arma_restante <= 0.0:
				_tipo_anim_arma_activa = ""

	var vel_horiz: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var rapidez_horiz: float = vel_horiz.length()
	var en_suelo_o_reposo: bool = is_on_floor() or absf(velocity.y) <= 0.15
	var ratio_vel: float = clampf(rapidez_horiz / maxf(1.0, velocidad_movimiento_base), 0.0, 1.35)
	var objetivo_locomocion: float = ratio_vel if (en_suelo_o_reposo and not en_estado_slide) else 0.0

	if delta <= 0.0:
		_peso_locomocion_3p = objetivo_locomocion
	else:
		_peso_locomocion_3p = lerpf(_peso_locomocion_3p, objetivo_locomocion, minf(1.0, delta * 14.0))

	if delta > 0.0 and en_suelo_o_reposo and not en_estado_slide and rapidez_horiz > 0.2:
		_fase_ciclo_paso_3p = fmod(_fase_ciclo_paso_3p + delta * (4.8 + rapidez_horiz * 1.15), TAU)
		var seno_paso_actual: float = sin(_fase_ciclo_paso_3p)
		if rapidez_horiz > 0.35:
			var cruzo_semiciclo: bool = (_ultimo_seno_paso_sfx <= 0.0 and seno_paso_actual > 0.0) or (_ultimo_seno_paso_sfx >= 0.0 and seno_paso_actual < 0.0)
			if cruzo_semiciclo:
				AudioManager.reproducir_sfx("player_footstep", -4.0, 0.22)
		_ultimo_seno_paso_sfx = seno_paso_actual
	elif (en_suelo_o_reposo and rapidez_horiz <= 0.2 and _peso_locomocion_3p < 0.02) or _peso_deslizamiento_3p > 0.5:
		_fase_ciclo_paso_3p = 0.0
		_ultimo_seno_paso_sfx = 0.0

	var peso_caminar_efectivo: float = clampf(_peso_locomocion_3p, 0.0, 1.35) * (1.0 - _peso_deslizamiento_3p)
	var air_amount: float = 0.0 if (en_suelo_o_reposo or en_estado_slide) else clampf(absf(velocity.y) * 0.12 + 0.35, 0.0, 1.0)

	# Postura anatómica base (brazos relajados desde pose A hacia postura de combate)
	var rot_der: Vector3 = Vector3(0.56, -0.25, -0.72)
	var rot_izq: Vector3 = Vector3(0.46, 0.28, 0.72)
	var torso_twist: float = 0.0
	var torso_pitch: float = -0.10 * minf(1.0, peso_caminar_efectivo)

	var resp: float = sin(_fase_respiracion_3p) * 0.03
	rot_der.z -= resp * 0.5
	rot_izq.z += resp * 0.5

	var swing_caminar: float = sin(_fase_ciclo_paso_3p) * 0.42 * minf(1.0, peso_caminar_efectivo)
	rot_der.x += swing_caminar
	rot_izq.x -= swing_caminar

	if not en_suelo_o_reposo and _peso_deslizamiento_3p < 0.2:
		rot_der.z -= 0.18 * air_amount
		rot_izq.z += 0.18 * air_amount
		rot_der.x += 0.20 * air_amount
		rot_izq.x += 0.20 * air_amount

	if _peso_deslizamiento_3p > 0.001:
		rot_der = rot_der.lerp(Vector3(0.28, -0.45, -0.82), _peso_deslizamiento_3p)
		rot_izq = rot_izq.lerp(Vector3(0.88, 0.42, 0.58), _peso_deslizamiento_3p)
		torso_pitch = lerpf(torso_pitch, -0.26, _peso_deslizamiento_3p)
		torso_twist += 0.28 * _peso_deslizamiento_3p

	var defendiendo: bool = esta_bloqueando or ventana_parry_activa
	var objetivo_bloq: float = 1.0 if defendiendo else 0.0
	if delta <= 0.0:
		_peso_bloqueo_3p = objetivo_bloq
	else:
		_peso_bloqueo_3p = lerpf(_peso_bloqueo_3p, objetivo_bloq, minf(1.0, delta * 18.0))

	if _peso_bloqueo_3p > 0.001:
		var rot_izq_def: Vector3 = Vector3(1.32, 0.42, 0.52) if ventana_parry_activa else Vector3(1.15, 0.55, 0.58)
		rot_izq = rot_izq.lerp(rot_izq_def, _peso_bloqueo_3p)
		rot_der = rot_der.lerp(Vector3(0.92, -0.34, -0.66), _peso_bloqueo_3p * 0.85)
		torso_twist += 0.18 * _peso_bloqueo_3p

	var id_activa: String = arma_activa.id if arma_activa != null else ""
	var es_dos_manos: bool = es_arma_dos_manos(id_activa)
	var es_arco: bool = (id_activa == "arco_normal")
	var tension_arco: float = 0.0
	if es_arco and get("tensando_arco") == true:
		var carga_raw: float = float(get("tiempo_carga_arco"))
		tension_arco = clampf(carga_raw / 1.2, 0.0, 1.0)

	if es_dos_manos and _peso_bloqueo_3p < 0.25:
		rot_izq = rot_izq.lerp(Vector3(0.68, 0.46, 0.62), 0.7)

	var prog_carga_melee: float = obtener_progreso_carga_melee() if (cargando_golpe_pesado_melee or cargando_golpe_melee) else 0.0
	if cargando_golpe_pesado_melee or cargando_golpe_melee:
		var factor_c: float = 0.35 + 0.65 * prog_carga_melee
		rot_der = rot_der.lerp(Vector3(1.18, -0.52, -0.22), factor_c)
		if es_dos_manos:
			rot_izq = rot_izq.lerp(Vector3(1.10, -0.45, 0.72), factor_c)
		torso_twist -= 0.34 * factor_c
		torso_pitch += 0.10 * factor_c

	if get("tensando_arco") == true:
		rot_izq = Vector3(1.38, -0.15, 0.78)
		rot_der = Vector3(1.48, -0.68, -0.45)
		torso_twist += 0.25

	if get("canalizando_piroquinesis") == true:
		var pulso_fuego: float = sin(Time.get_ticks_msec() * 0.025) * 0.08
		rot_der = Vector3(1.32 + pulso_fuego, -0.18, -0.62)
		rot_izq = Vector3(1.28 - pulso_fuego, 0.18, 0.62)
		torso_pitch -= 0.08

	var rot_der_base_rig: Vector3 = rot_der
	var rot_izq_base_rig: Vector3 = rot_izq
	var torso_twist_base_rig: float = torso_twist
	var torso_pitch_base_rig: float = torso_pitch

	var progreso_anim_ataque: float = 0.0
	if _tiempo_anim_arma_restante > 0.0 and not _tipo_anim_arma_activa.is_empty():
		var dur: float = maxf(0.01, _duracion_anim_arma_actual)
		progreso_anim_ataque = 1.0 - clampf(_tiempo_anim_arma_restante / dur, 0.0, 1.0)
		var onda_atq: float = sin((0.14 + 0.86 * progreso_anim_ataque) * PI)
		match _tipo_anim_arma_activa:
			"melee_swing", "swing":
				if _mano_alternada_dual:
					rot_izq += Vector3(1.02 * onda_atq, -0.68 * onda_atq, -0.28 * onda_atq)
					torso_twist -= 0.36 * onda_atq
				else:
					rot_der += Vector3(1.05 * onda_atq, 0.72 * onda_atq, -0.30 * onda_atq)
					torso_twist += 0.38 * onda_atq
					if es_dos_manos:
						rot_izq += Vector3(0.65 * onda_atq, 0.45 * onda_atq, 0.25 * onda_atq)
				torso_pitch -= 0.14 * onda_atq
			"melee_heavy":
				rot_der += Vector3(1.48 * onda_atq, 0.56 * onda_atq, -0.36 * onda_atq)
				if es_dos_manos:
					rot_izq += Vector3(1.15 * onda_atq, 0.48 * onda_atq, 0.22 * onda_atq)
				torso_pitch -= 0.22 * onda_atq
				torso_twist += 0.36 * onda_atq
			"melee_thrust", "thrust":
				rot_der += Vector3(1.10 * onda_atq, 0.12 * onda_atq, -0.35 * onda_atq)
				torso_twist += 0.26 * onda_atq
				torso_pitch -= 0.18 * onda_atq
			"cast":
				rot_der += Vector3(1.25 * onda_atq, 0.15 * onda_atq, 0.45 * onda_atq)
				rot_izq += Vector3(0.48 * onda_atq, -0.12 * onda_atq, -0.18 * onda_atq)
				torso_pitch += 0.08 * onda_atq
			"throw", "ranged_shoot":
				rot_der += Vector3(1.30 * onda_atq, 0.28 * onda_atq, -0.22 * onda_atq)
				torso_twist += 0.28 * onda_atq
				torso_pitch -= 0.12 * onda_atq
			"bow_draw":
				rot_izq = Vector3(1.38, -0.15, 0.78)
				rot_der = Vector3(1.48, -0.68, -0.45)
				torso_twist += 0.22
			"parry":
				rot_izq = Vector3(1.32, 0.42, 0.52)
				torso_twist += 0.24 * onda_atq
			"block":
				rot_izq = Vector3(1.15, 0.55, 0.58)

	_ultima_rot_brazo_der_3p = rot_der
	_ultima_rot_brazo_izq_3p = rot_izq

	var yaw_deslizamiento_local: float = 0.0
	if _peso_deslizamiento_3p > 0.001 and direccion_deslizamiento.length_squared() > 0.001:
		var dir_local_slide: Vector3 = global_transform.basis.inverse() * direccion_deslizamiento
		yaw_deslizamiento_local = clampf(atan2(-dir_local_slide.x, -dir_local_slide.z), deg_to_rad(-40.0), deg_to_rad(40.0))

	var es_rig_articulado: bool = bool(_modelo_clase_3d.get_meta("es_rig_articulado_heroe", false))
	var bob_y_paso: float = absf(cos(_fase_ciclo_paso_3p)) * 0.035 * minf(1.0, peso_caminar_efectivo) if peso_caminar_efectivo > 0.01 else 0.0
	_modelo_clase_3d.scale = Vector3.ONE
	_modelo_clase_3d.visible = not es_primera_persona
	if es_rig_articulado:
		# Cero rotación X/Z sobre el contenedor raíz durante el deslizamiento; 100% de la postura en los pivotes del rig.
		_modelo_clase_3d.position = Vector3(0.0, bob_y_paso * (1.0 - _peso_deslizamiento_3p), 0.0)
		_modelo_clase_3d.rotation = Vector3(
			-0.06 * minf(1.0, peso_caminar_efectivo) * (1.0 - _peso_deslizamiento_3p),
			lerpf(0.0, yaw_deslizamiento_local, _peso_deslizamiento_3p),
			0.0
		)
	else:
		var pos_normal_modelo: Vector3 = Vector3(0.0, bob_y_paso, 0.0)
		var pos_slide_modelo: Vector3 = OFFSET_POS_MODELO_DESLIZAMIENTO.rotated(Vector3.UP, yaw_deslizamiento_local)
		_modelo_clase_3d.position = pos_normal_modelo.lerp(pos_slide_modelo, _peso_deslizamiento_3p)
		_modelo_clase_3d.rotation = Vector3(
			lerpf(-0.08 * minf(1.0, peso_caminar_efectivo), PITCH_MODELO_DESLIZAMIENTO_RAD, _peso_deslizamiento_3p),
			lerpf(0.0, yaw_deslizamiento_local + YAW_PERFIL_DESLIZAMIENTO_RAD, _peso_deslizamiento_3p),
			lerpf(0.0, ROLL_MODELO_DESLIZAMIENTO_RAD, _peso_deslizamiento_3p)
		)

	var usar_base_3f: bool = es_rig_articulado and progreso_anim_ataque > 0.001 and not _tipo_anim_arma_activa.is_empty()
	PlayerBase.aplicar_pose_modelo_glb(_modelo_clase_3d, {
		"walk_phase": _fase_ciclo_paso_3p,
		"walk_amount": peso_caminar_efectivo,
		"air_amount": air_amount,
		"slide_amount": _peso_deslizamiento_3p,
		"breathe_phase": _fase_respiracion_3p,
		"torso_twist": torso_twist_base_rig if usar_base_3f else torso_twist,
		"torso_pitch": torso_pitch_base_rig if usar_base_3f else torso_pitch,
		"right_arm_rot": rot_der_base_rig if usar_base_3f else rot_der,
		"left_arm_rot": rot_izq_base_rig if usar_base_3f else rot_izq,
		"bloqueo_amount": _peso_bloqueo_3p,
		"es_dos_manos": es_dos_manos,
		"es_arco": es_arco,
		"tension_arco": tension_arco,
		"tipo_anim_ataque": _tipo_anim_arma_activa,
		"progreso_anim_ataque": progreso_anim_ataque,
		"mano_izq_ataque": _mano_alternada_dual,
		"recoil_impacto": _recoil_impacto_3p,
		"carga_melee": prog_carga_melee,
	})

	var tamano_var: Variant = _modelo_clase_3d.get_meta("aabb_normalizado_size", Vector3(1.74, 1.78, 0.52))
	var tamano_glb: Vector3 = tamano_var if tamano_var is Vector3 else Vector3(1.74, 1.78, 0.52)
	var xform_modelo: Transform3D = _modelo_clase_3d.transform
	var basis_modelo: Basis = xform_modelo.basis.orthonormalized()
	var descenso_mano_slide_y: float = 0.0 if es_rig_articulado else (0.10 * tamano_glb.y * _peso_deslizamiento_3p)
	var es_arma_rango_o_baston: bool = id_activa in ["arco_normal", "ballesta", "baston_magico", "varita", "libro_magico", "manos_piroquinesis", "bombas"]

	if anclaje_arma_3p != null and is_instance_valid(anclaje_arma_3p):
		if es_rig_articulado:
			var xform_mano_der: Transform3D = PlayerBase.obtener_transform_mano_rig(_modelo_clase_3d, true)
			anclaje_arma_3p.position = (xform_modelo * xform_mano_der).origin
		else:
			var offset_antebrazo_der: float = 0.28 if id_activa == "manos_agarre" else 0.0
			var pos_mano_der: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
				true,
				rot_der,
				torso_twist,
				torso_pitch,
				tamano_glb,
				offset_antebrazo_der
			)
			pos_mano_der.y -= descenso_mano_slide_y
			anclaje_arma_3p.position = xform_modelo * pos_mano_der
		var rot_base_der: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_activa)
		var delta_hombro_der_deg: float = rad_to_deg(rot_der.x - 0.56) * 0.45
		var giro_cintura_deg: float = rad_to_deg(torso_twist) * 0.75
		var rot_local_der_rad: Vector3 = Vector3(
			deg_to_rad(clampf(rot_base_der.x - delta_hombro_der_deg, -112.0, -8.0 if id_activa == "ballesta" else -38.0)),
			deg_to_rad(rot_base_der.y + giro_cintura_deg + rad_to_deg(rot_der.y + 0.25) * 0.45),
			deg_to_rad(rot_base_der.z + rad_to_deg(rot_der.z + 0.72) * 0.35)
		)
		if prog_carga_melee > 0.001 and _peso_deslizamiento_3p <= 0.001:
			rot_local_der_rad += Vector3(
				deg_to_rad(24.0 * prog_carga_melee),
				deg_to_rad(-18.0 * prog_carga_melee),
				deg_to_rad(-20.0 * prog_carga_melee)
			)
		var rot_normal_der: Vector3 = (basis_modelo * Basis.from_euler(rot_local_der_rad)).get_euler()
		if _peso_deslizamiento_3p > 0.001:
			var rot_slide_local_der: Vector3 = (
				Vector3(deg_to_rad(-55.0), deg_to_rad(-10.0), deg_to_rad(8.0))
				if es_arma_rango_o_baston
				else Vector3(deg_to_rad(-108.0), deg_to_rad(-34.0), deg_to_rad(18.0))
			)
			var rot_slide_objetivo_der: Vector3 = rot_slide_local_der + Vector3(0.0, yaw_deslizamiento_local, 0.0)
			anclaje_arma_3p.rotation = rot_normal_der.lerp(rot_slide_objetivo_der, _peso_deslizamiento_3p)
		else:
			anclaje_arma_3p.rotation = rot_normal_der

	if anclaje_mano_izq_3p != null and is_instance_valid(anclaje_mano_izq_3p):
		var es_arma_dual_izq: bool = id_activa in ["dos_hachas", "manos_agarre"]
		if es_rig_articulado:
			var xform_mano_izq: Transform3D = PlayerBase.obtener_transform_mano_rig(_modelo_clase_3d, false)
			anclaje_mano_izq_3p.position = (xform_modelo * xform_mano_izq).origin
		else:
			var offset_antebrazo_izq: float = 0.0 if id_activa == "dos_hachas" else (0.28 if id_activa == "manos_agarre" else 0.48)
			var pos_mano_izq: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
				false,
				rot_izq,
				torso_twist,
				torso_pitch,
				tamano_glb,
				offset_antebrazo_izq
			)
			pos_mano_izq.y -= descenso_mano_slide_y
			anclaje_mano_izq_3p.position = xform_modelo * pos_mano_izq
		var rot_local_izq_rad: Vector3 = Vector3.ZERO
		if es_arco:
			rot_local_izq_rad = Vector3(0.0, 0.0, deg_to_rad(-12.0))
			var rot_normal_arco: Vector3 = (basis_modelo * Basis.from_euler(rot_local_izq_rad)).get_euler()
			if _peso_deslizamiento_3p > 0.001:
				var rot_slide_arco: Vector3 = Vector3(deg_to_rad(-10.0), deg_to_rad(14.0), deg_to_rad(-24.0))
				anclaje_mano_izq_3p.rotation = rot_normal_arco.lerp(rot_slide_arco, _peso_deslizamiento_3p)
			else:
				anclaje_mano_izq_3p.rotation = rot_normal_arco
		elif es_arma_dual_izq:
			var rot_base_izq: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_activa)
			rot_local_izq_rad = Vector3(
				deg_to_rad(clampf(rot_base_izq.x - rad_to_deg(rot_izq.x - 0.46) * 0.45, -112.0, -38.0)),
				deg_to_rad(-rot_base_izq.y + rad_to_deg(torso_twist) * 0.75),
				deg_to_rad(-rot_base_izq.z)
			)
			var rot_normal_izq: Vector3 = (basis_modelo * Basis.from_euler(rot_local_izq_rad)).get_euler()
			if _peso_deslizamiento_3p > 0.001:
				var rot_slide_objetivo_izq: Vector3 = Vector3(deg_to_rad(-88.0), deg_to_rad(28.0), deg_to_rad(-14.0))
				anclaje_mano_izq_3p.rotation = rot_normal_izq.lerp(rot_slide_objetivo_izq, _peso_deslizamiento_3p)
			else:
				anclaje_mano_izq_3p.rotation = rot_normal_izq
		else:
			var rot_escudo_reposo: Vector3 = Vector3(-8.0, 52.0, -8.0)
			var rot_escudo_def: Vector3 = Vector3(-4.0, 10.0, -4.0)
			var rot_escudo_deg: Vector3 = rot_escudo_reposo.lerp(rot_escudo_def, _peso_bloqueo_3p)
			rot_local_izq_rad = Vector3(deg_to_rad(rot_escudo_deg.x), deg_to_rad(rot_escudo_deg.y), deg_to_rad(rot_escudo_deg.z))
			var rot_normal_escudo: Vector3 = (basis_modelo * Basis.from_euler(rot_local_izq_rad)).get_euler()
			if _peso_deslizamiento_3p > 0.001:
				var rot_slide_escudo: Vector3 = Vector3(deg_to_rad(-6.0), deg_to_rad(22.0), deg_to_rad(-10.0))
				anclaje_mano_izq_3p.rotation = rot_normal_escudo.lerp(rot_slide_escudo, _peso_deslizamiento_3p)
			else:
				anclaje_mano_izq_3p.rotation = rot_normal_escudo


func _ready() -> void:
	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 0.45
	floor_stop_on_slope = true
	floor_constant_speed = true
	floor_block_on_wall = false
	safe_margin = 0.08

	if not is_in_group(SignalBus.GRUPO_PLAYER):
		add_to_group(SignalBus.GRUPO_PLAYER)

	if colision_pie != null and colision_pie.shape != null:
		colision_pie.shape = colision_pie.shape.duplicate()

	if hitbox_melee != null:
		var hit_shape_node: Node = hitbox_melee.get_node_or_null("HitboxShape")
		if hit_shape_node is CollisionShape3D:
			var col_hit: CollisionShape3D = hit_shape_node
			if col_hit.shape != null:
				col_hit.shape = col_hit.shape.duplicate()

	if brazo_camara_3p != null:
		brazo_camara_3p.add_excluded_object(get_rid())
		brazo_camara_3p.spring_length = 3.5
		brazo_camara_3p.position = Vector3(0.55, 0.25, 0.0)

	if rayo_interaccion != null:
		rayo_interaccion.target_position = Vector3(0.0, 0.0, -4.5)
		rayo_interaccion.collide_with_areas = true
		rayo_interaccion.collide_with_bodies = true

	# 1. Configuración de anclajes anatómicos 1P
	if anclaje_arma_1p != null:
		for c: Node in anclaje_arma_1p.get_children():
			c.queue_free()
		anclaje_arma_1p.position = Vector3(0.38, -0.34, -0.44)
		anclaje_arma_1p.rotation_degrees = Vector3(10.0, -18.0, 0.0)
		anclaje_arma_1p.scale = Vector3.ONE * 0.38

	if pivote_cabeza != null:
		anclaje_mano_izq_1p = pivote_cabeza.get_node_or_null("WeaponAttachmentLeft1P")
		if anclaje_mano_izq_1p == null:
			anclaje_mano_izq_1p = Node3D.new()
			anclaje_mano_izq_1p.name = "WeaponAttachmentLeft1P"
			pivote_cabeza.add_child(anclaje_mano_izq_1p)
		for c_izq: Node in anclaje_mano_izq_1p.get_children():
			c_izq.queue_free()
		anclaje_mano_izq_1p.position = Vector3(-0.38, -0.32, -0.44)
		anclaje_mano_izq_1p.rotation_degrees = Vector3(-12.0, 20.0, -8.0)
		anclaje_mano_izq_1p.scale = Vector3.ONE * 0.36

	# 2. Configuración de anclajes anatómicos 3P
	if raiz_visual != null:
		anclaje_arma_3p = raiz_visual.get_node_or_null("WeaponAttachment3P")
		if anclaje_arma_3p == null:
			anclaje_arma_3p = Node3D.new()
			anclaje_arma_3p.name = "WeaponAttachment3P"
			raiz_visual.add_child(anclaje_arma_3p)
		anclaje_arma_3p.position = Vector3(0.44, 0.78, -0.29)
		anclaje_arma_3p.rotation_degrees = Vector3(-68.0, -8.0, 6.0)
		anclaje_arma_3p.scale = Vector3.ONE * 0.74

		anclaje_mano_izq_3p = raiz_visual.get_node_or_null("WeaponAttachmentLeft3P")
		if anclaje_mano_izq_3p == null:
			anclaje_mano_izq_3p = Node3D.new()
			anclaje_mano_izq_3p.name = "WeaponAttachmentLeft3P"
			raiz_visual.add_child(anclaje_mano_izq_3p)
		anclaje_mano_izq_3p.position = Vector3(-0.44, 0.79, -0.23)
		anclaje_mano_izq_3p.rotation_degrees = Vector3(-10.0, 48.0, -6.0)
		anclaje_mano_izq_3p.scale = Vector3.ONE * 0.76

		anclaje_reserva_3p = raiz_visual.get_node_or_null("WeaponAttachmentSecondary3P")
		if anclaje_reserva_3p == null:
			anclaje_reserva_3p = Node3D.new()
			anclaje_reserva_3p.name = "WeaponAttachmentSecondary3P"
			raiz_visual.add_child(anclaje_reserva_3p)
		anclaje_reserva_3p.position = Vector3(-0.18, 0.94, -0.22)
		anclaje_reserva_3p.rotation_degrees = Vector3(145.0, 18.0, 42.0)
		anclaje_reserva_3p.scale = Vector3.ONE * 0.42
		anclaje_secundaria_3p = anclaje_reserva_3p

		_particulas_deslizamiento_3d = raiz_visual.get_node_or_null("SlideDustParticles") as CPUParticles3D
		if _particulas_deslizamiento_3d == null:
			_particulas_deslizamiento_3d = CPUParticles3D.new()
			_particulas_deslizamiento_3d.name = "SlideDustParticles"
			_particulas_deslizamiento_3d.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_particulas_deslizamiento_3d.emission_box_extents = Vector3(0.42, 0.05, 0.28)
			_particulas_deslizamiento_3d.position = Vector3(0.0, 0.06, 0.15)
			_particulas_deslizamiento_3d.emitting = false
			_particulas_deslizamiento_3d.amount = 32
			_particulas_deslizamiento_3d.lifetime = 0.42
			_particulas_deslizamiento_3d.explosiveness = 0.15
			_particulas_deslizamiento_3d.local_coords = false
			_particulas_deslizamiento_3d.direction = Vector3(0.0, 0.38, 1.0)
			_particulas_deslizamiento_3d.spread = 42.0
			_particulas_deslizamiento_3d.initial_velocity_min = 2.4
			_particulas_deslizamiento_3d.initial_velocity_max = 5.2
			_particulas_deslizamiento_3d.gravity = Vector3(0.0, -5.5, 0.0)
			_particulas_deslizamiento_3d.scale_amount_min = 0.35
			_particulas_deslizamiento_3d.scale_amount_max = 0.90
			var caja_polvo: BoxMesh = BoxMesh.new()
			caja_polvo.size = Vector3(0.11, 0.06, 0.11)
			var mat_polvo: StandardMaterial3D = StandardMaterial3D.new()
			mat_polvo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat_polvo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat_polvo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat_polvo.albedo_color = Color(0.76, 0.68, 0.52, 0.85)
			caja_polvo.material = mat_polvo
			_particulas_deslizamiento_3d.mesh = caja_polvo
			raiz_visual.add_child(_particulas_deslizamiento_3d)

	if vfx_escudo_parry != null:
		vfx_escudo_parry.visible = false
		var mi_vfx: MeshInstance3D = vfx_escudo_parry as MeshInstance3D
		if mi_vfx == null:
			mi_vfx = vfx_escudo_parry.find_child("*", true, false) as MeshInstance3D
		if mi_vfx != null:
			var mat_vfx: StandardMaterial3D = StandardMaterial3D.new()
			mat_vfx.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat_vfx.albedo_color = Color(0.9, 0.75, 0.2, 0.22)
			mat_vfx.emission_enabled = true
			mat_vfx.emission = Color(0.9, 0.7, 0.1) * 0.4
			mat_vfx.roughness = 0.2
			mat_vfx.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mi_vfx.material_override = mat_vfx

	_inicializar_componentes_armas_y_hechizos()

	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	call_deferred("_asegurar_captura_raton_inicial")

	if not SignalBus.enemigo_eliminado.is_connected(_on_enemigo_eliminado_global):
		SignalBus.enemigo_eliminado.connect(_on_enemigo_eliminado_global)
	if not SignalBus.arma_cambiada.is_connected(_on_arma_cambiada_externa):
		SignalBus.arma_cambiada.connect(_on_arma_cambiada_externa)
	if not SignalBus.nivel_subido.is_connected(_on_nivel_subido_restaurar_jugador):
		SignalBus.nivel_subido.connect(_on_nivel_subido_restaurar_jugador)

	sincronizar_desde_game_manager(true)
	_actualizar_modelo_personaje_clase()
	_actualizar_modelos_armas_3d()
	_aplicar_estado_camara(true)
	_actualizar_animacion_corporal_y_manos_3p(0.0)


func _inicializar_componentes_armas_y_hechizos() -> void:
	if procesador_elemental == null:
		procesador_elemental = ElementalProcessor.new()
		procesador_elemental.name = "ElementalProcessor"
		add_child(procesador_elemental)

	if lanzador_hechizos == null:
		lanzador_hechizos = SpellCaster.new()
		lanzador_hechizos.name = "SpellCaster"
		add_child(lanzador_hechizos)

	if _escena_proyectil_cache == null and ResourceLoader.exists(RUTA_PROYECTIL_ARMA):
		var rec: Resource = ResourceLoader.load(RUTA_PROYECTIL_ARMA)
		if rec is PackedScene:
			_escena_proyectil_cache = rec


func _asegurar_captura_raton_inicial() -> void:
	if is_inside_tree() and not esta_muerto and get_tree() != null and not get_tree().paused:
		UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func _ningun_modal_hud_abierto() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null or arbol.paused:
		return false
	for hud: Node in arbol.get_nodes_in_group(UIKit.GRUPO_HUD):
		if hud.has_method("tiene_interfaz_interactiva_abierta") and bool(hud.call("tiene_interfaz_interactiva_abierta")):
			return false
		if hud.has_method("hay_modal_abierto") and bool(hud.call("hay_modal_abierto")):
			return false
	for pausa: Node in arbol.get_nodes_in_group(UIKit.GRUPO_PAUSA):
		if pausa is CanvasItem and (pausa as CanvasItem).visible:
			return false
	for tab: Node in arbol.get_nodes_in_group(UIKit.GRUPO_TAB_PANEL):
		if tab is CanvasItem and (tab as CanvasItem).visible:
			return false
	return true


func _input(event: InputEvent) -> void:
	if esta_muerto or (get_tree() != null and get_tree().paused):
		return

	var hud_nodo: Node = get_tree().get_first_node_in_group(UIKit.GRUPO_HUD) if get_tree() != null else null
	if hud_nodo != null and hud_nodo.has_method("tiene_interfaz_interactiva_abierta") and bool(hud_nodo.call("tiene_interfaz_interactiva_abierta")):
		return
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			return
		var mov_raton: InputEventMouseMotion = event
		rotate_y(-mov_raton.relative.x * sensibilidad_raton)
		_pitch_actual = clampf(_pitch_actual - mov_raton.relative.y * sensibilidad_raton, -LIMITE_PITCH_RAD, LIMITE_PITCH_RAD)
		if pivote_cabeza != null:
			pivote_cabeza.rotation.x = _pitch_actual
	elif event.is_action_pressed("attack_primary"):
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED and _ningun_modal_hud_abierto():
			UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	if esta_muerto:
		return

	if event.is_action_pressed("toggle_camera"):
		alternar_camara()
	elif event.is_action_pressed("swap_weapon") and not event.is_echo():
		intentar_cambiar_arma()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cast_interact"):
		_procesar_interaccion_o_hechizo()
	elif event.is_action_pressed("spell_next"):
		_cambiar_indice_hechizo(1)
	elif event.is_action_pressed("spell_prev"):
		_cambiar_indice_hechizo(-1)
	else:
		_verificar_atajos_numericos_hechizos(event)


func _physics_process(delta: float) -> void:
	_actualizar_temporizadores_generales(delta)

	if esta_muerto:
		_aplicar_gravedad(delta)
		velocity.x = move_toward(velocity.x, 0.0, FRICCION_SUELO * delta)
		velocity.z = move_toward(velocity.z, 0.0, FRICCION_SUELO * delta)
		move_and_slide()
		return

	if GameManager.modo_debug_activo and GameManager.debug_vuelo_activo:
		_procesar_movimiento_vuelo_debug(delta)
		_procesar_combate_primario(delta)
		_procesar_accion_secundaria(delta)
		_actualizar_postura_escudo_1p(delta)
		_procesar_habilidad_clase(delta)
		_procesar_regeneracion_recursos(delta)
		_actualizar_efectos_camara_movimiento(delta)
		_actualizar_animacion_corporal_y_manos_3p(delta)
		return
	elif (collision_mask & 1) == 0 and estado_movimiento != EstadoMovimiento.DASH:
		collision_mask = 1 | 4

	var direccion_input: Vector3 = _obtener_direccion_movimiento_mundo()
	_procesar_detector_shift_y_estados(delta, direccion_input)
	_procesar_movimiento_fisico(delta, direccion_input)
	_procesar_combate_primario(delta)
	_procesar_accion_secundaria(delta)
	_actualizar_postura_escudo_1p(delta)
	_procesar_habilidad_clase(delta)
	_procesar_regeneracion_recursos(delta)
	_actualizar_efectos_camara_movimiento(delta)
	_actualizar_animacion_corporal_y_manos_3p(delta)

	if is_on_floor() and estado_movimiento != EstadoMovimiento.DASH and not Input.is_action_pressed("jump"):
		apply_floor_snap()

	move_and_slide()


func sincronizar_estado_debug() -> void:
	if GameManager.modo_debug_activo and GameManager.debug_vida_infinita:
		esta_muerto = false
		salud_actual = salud_max
		SignalBus.salud_cambiada.emit(salud_actual, salud_max)
	if GameManager.debe_ignorar_gasto_recursos_debug():
		energia_actual = energia_max
		SignalBus.energia_cambiada.emit(energia_actual, energia_max)
		if tipo_recurso_especial == "Mana":
			recurso_especial_actual = recurso_especial_max
			SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)


func _procesar_movimiento_vuelo_debug(_delta: float) -> void:
	collision_mask = 0
	var dir_xz: Vector3 = _obtener_direccion_movimiento_mundo()
	var vel_vuelo: float = velocidad_movimiento_base * (2.8 if Input.is_action_pressed("sprint_dash") else 1.75)
	var dir_y: float = 0.0
	if Input.is_action_pressed("jump"):
		dir_y += 1.0
	if Input.is_action_pressed("crouch_slide"):
		dir_y -= 1.0
	velocity.x = dir_xz.x * vel_vuelo
	velocity.z = dir_xz.z * vel_vuelo
	velocity.y = dir_y * vel_vuelo
	energia_actual = energia_max
	move_and_slide()


# ============================================================================
# 1. CÁMARA DUAL Y APUNTADO ESPACIAL
# ============================================================================

func alternar_camara() -> void:
	es_primera_persona = not es_primera_persona
	_aplicar_estado_camara(true)


func _aplicar_estado_camara(emitir_senal: bool) -> void:
	if camara_1p != null:
		camara_1p.fov = FOV_PRIMERA_PERSONA + _offset_fov_dash
		camara_1p.current = es_primera_persona
	if camara_3p != null:
		camara_3p.fov = FOV_TERCERA_PERSONA + _offset_fov_dash
		camara_3p.current = not es_primera_persona
	if brazo_camara_3p != null:
		brazo_camara_3p.spring_length = 3.5
		brazo_camara_3p.position = Vector3(0.55, 0.25, 0.0)
	if _modelo_clase_3d != null and is_instance_valid(_modelo_clase_3d):
		_modelo_clase_3d.visible = not es_primera_persona
		if malla_cuerpo != null:
			malla_cuerpo.visible = false
	elif malla_cuerpo != null:
		malla_cuerpo.visible = not es_primera_persona

	if anclaje_arma_1p != null:
		anclaje_arma_1p.visible = es_primera_persona
	if anclaje_arma_3p != null:
		anclaje_arma_3p.visible = not es_primera_persona
	if anclaje_reserva_3p != null:
		anclaje_reserva_3p.visible = false
	if anclaje_secundaria_3p != null:
		anclaje_secundaria_3p.visible = false

	_actualizar_modelos_armas_3d()
	_actualizar_animacion_corporal_y_manos_3p(0.0)

	if emitir_senal:
		SignalBus.camara_alternada.emit(es_primera_persona)


func obtener_camara_activa() -> Camera3D:
	if not es_primera_persona and camara_3p != null:
		return camara_3p
	return camara_1p


func obtener_direccion_apuntado_camara() -> Vector3:
	var cam: Camera3D = obtener_camara_activa()
	if cam != null:
		return (-cam.global_transform.basis.z).normalized()
	if pivote_cabeza != null:
		return (-pivote_cabeza.global_transform.basis.z).normalized()
	return (-global_transform.basis.z).normalized()


func obtener_origen_disparo() -> Vector3:
	if es_primera_persona and anclaje_arma_1p != null:
		return anclaje_arma_1p.global_position
	if pivote_cabeza != null:
		return pivote_cabeza.global_position + obtener_direccion_apuntado_camara() * 0.65
	return global_position + Vector3(0.0, 1.4, 0.0)


func obtener_punto_apuntado_mundo(distancia_max: float = 40.0) -> Vector3:
	var cam: Camera3D = obtener_camara_activa()
	var origen_rayo: Vector3 = cam.global_position if cam != null else obtener_origen_disparo()
	var dir_rayo: Vector3 = (-cam.global_transform.basis.z).normalized() if cam != null else obtener_direccion_apuntado_camara()
	var destino_rayo: Vector3 = origen_rayo + dir_rayo * distancia_max

	var mundo: World3D = get_world_3d()
	if mundo != null and mundo.direct_space_state != null:
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origen_rayo, destino_rayo)
		query.exclude = [get_rid()]
		var colision: Dictionary = mundo.direct_space_state.intersect_ray(query)
		if not colision.is_empty():
			var pos_hit: Variant = colision.get("position", destino_rayo)
			if pos_hit is Vector3:
				return pos_hit

	return destino_rayo


func instanciar_proyectil(
	modo_proyectil: WeaponProjectile.ModoProyectil,
	origen: Vector3,
	direccion: Vector3,
	dano: float,
	arma_ref: WeaponData = null,
	radio_area: float = 0.0
) -> WeaponProjectile:
	if _escena_proyectil_cache == null and ResourceLoader.exists(RUTA_PROYECTIL_ARMA):
		var rec: Resource = ResourceLoader.load(RUTA_PROYECTIL_ARMA)
		if rec is PackedScene:
			_escena_proyectil_cache = rec

	if _escena_proyectil_cache == null or get_tree() == null:
		return null

	var nodo: Node = _escena_proyectil_cache.instantiate()
	if not (nodo is WeaponProjectile):
		nodo.queue_free()
		return null

	var proyectil: WeaponProjectile = nodo
	var raiz_escena: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	raiz_escena.add_child(proyectil)
	proyectil.configurar_proyectil(modo_proyectil, origen, direccion, dano, self, arma_ref, radio_area)
	return proyectil


# ============================================================================
# 2. MOVIMIENTO, SALTO, SPRINT, DASH Y DESLIZAMIENTO
# ============================================================================

func esta_en_el_aire() -> bool:
	return not is_on_floor()


func es_invisible() -> bool:
	return tiempo_buff_invisibilidad > 0.0


func cancelar_invisibilidad() -> void:
	if tiempo_buff_invisibilidad > 0.0:
		tiempo_buff_invisibilidad = 0.0


func activar_buff_hechizo(tipo_buff: String, duracion: float) -> void:
	match tipo_buff:
		"velocidad_interminable":
			tiempo_buff_velocidad_interminable = maxf(tiempo_buff_velocidad_interminable, duracion)
		"boost_dano":
			tiempo_buff_boost_dano = maxf(tiempo_buff_boost_dano, duracion)
		"invisibilidad":
			tiempo_buff_invisibilidad = maxf(tiempo_buff_invisibilidad, duracion)


func aplicar_efecto_estado_jefe(tipo_efecto: String, duracion: float, potencia: float = 6.0) -> void:
	if es_invulnerable_dash or tiempo_invulnerabilidad_revivir > 0.0 or (GameManager.modo_debug_activo and GameManager.debug_vida_infinita):
		return
	match tipo_efecto:
		"fuego", "magma":
			tiempo_quemadura_jefe = maxf(tiempo_quemadura_jefe, duracion)
			dps_quemadura_jefe = maxf(dps_quemadura_jefe, potencia)
		"hielo", "escarcha":
			tiempo_escarcha_jefe = maxf(tiempo_escarcha_jefe, duracion)
			factor_lentitud_escarcha = clampf(potencia if potencia <= 1.0 else (potencia * 0.035 + 0.15), 0.15, 0.45)
		"rayo", "drenaje":
			modificar_energia(-potencia)
			if tipo_recurso_especial == "Mana":
				modificar_recurso_especial(-potencia)
		"veneno", "corrosivo":
			tiempo_quemadura_jefe = maxf(tiempo_quemadura_jefe, duracion)
			dps_quemadura_jefe = maxf(dps_quemadura_jefe, potencia)


func obtener_velocidad_movimiento_actual() -> float:
	var vel: float = velocidad_movimiento_base
	if _tiene_arma_equipada_o_activa("espada_esgrima") and arma_activa != null and arma_activa.id == "espada_esgrima":
		vel *= 1.10

	if tiempo_buff_velocidad_interminable > 0.0:
		vel *= 1.50
	elif estado_movimiento == EstadoMovimiento.CORRIENDO:
		vel *= MULTIPLICADOR_SPRINT

	if tiempo_escarcha_jefe > 0.0:
		vel *= (1.0 - factor_lentitud_escarcha)

	return vel


func _obtener_direccion_movimiento_mundo() -> Vector3:
	var vector_2d: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if vector_2d.length_squared() <= 0.0001:
		return Vector3.ZERO
	var direccion_local: Vector3 = Vector3(vector_2d.x, 0.0, vector_2d.y)
	var direccion_mundo: Vector3 = (global_transform.basis * direccion_local)
	direccion_mundo.y = 0.0
	return direccion_mundo.normalized()


func _procesar_detector_shift_y_estados(delta: float, direccion_input: Vector3) -> void:
	if estado_movimiento == EstadoMovimiento.DASH:
		tiempo_restante_dash -= delta
		_intervalo_fantasma_dash -= delta
		if _intervalo_fantasma_dash <= 0.0 and _fantasmas_dash_emitidos < 3:
			_intervalo_fantasma_dash = 0.045
			_fantasmas_dash_emitidos += 1
			_instanciar_fantasma_dash()
		if tiempo_restante_dash <= 0.0:
			_finalizar_dash(direccion_input)
		else:
			return

	if estado_movimiento == EstadoMovimiento.DESLIZAMIENTO:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			_ejecutar_salto_grande_deslizamiento(direccion_input)
			return

		tiempo_restante_deslizamiento -= delta
		if tiempo_restante_deslizamiento <= 0.0:
			_finalizar_deslizamiento()
		else:
			return

	if Input.is_action_just_pressed("sprint_dash"):
		shift_mantenido = true
		tiempo_shift_presionado = 0.0

	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()

	if shift_mantenido and Input.is_action_pressed("sprint_dash"):
		tiempo_shift_presionado += delta
		if tiempo_shift_presionado >= UMBRAL_PULSACION_CORTA:
			var tiene_movimiento: bool = direccion_input.length_squared() > 0.001
			var puede_correr_energia: bool = energia_actual > 0.0 or tiempo_buff_velocidad_interminable > 0.0 or ignorar_gasto_debug
			if tiene_movimiento and puede_correr_energia:
				estado_movimiento = EstadoMovimiento.CORRIENDO
			elif estado_movimiento == EstadoMovimiento.CORRIENDO:
				estado_movimiento = EstadoMovimiento.NORMAL
	elif shift_mantenido:
		var duracion_toque: float = tiempo_shift_presionado
		shift_mantenido = false
		tiempo_shift_presionado = 0.0
		if duracion_toque < UMBRAL_PULSACION_CORTA:
			_intentar_iniciar_dash(direccion_input)
		elif estado_movimiento == EstadoMovimiento.CORRIENDO:
			estado_movimiento = EstadoMovimiento.NORMAL

	if estado_movimiento == EstadoMovimiento.CORRIENDO:
		if direccion_input.length_squared() <= 0.001:
			estado_movimiento = EstadoMovimiento.NORMAL
		elif tiempo_buff_velocidad_interminable <= 0.0 and not ignorar_gasto_debug:
			var costo_sprint: float = _obtener_costo_energia_ajustado(COSTO_ENERGIA_SPRINT_SEG) * delta
			modificar_energia(-costo_sprint)
			temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
			if energia_actual <= 0.0:
				estado_movimiento = EstadoMovimiento.NORMAL

	if (estado_movimiento == EstadoMovimiento.CORRIENDO or (Input.is_action_pressed("sprint_dash") and direccion_input.length_squared() > 0.001)) and is_on_floor():
		if Input.is_action_just_pressed("crouch_slide") or (Input.is_action_pressed("crouch_slide") and estado_movimiento != EstadoMovimiento.DESLIZAMIENTO):
			_iniciar_deslizamiento(direccion_input)


func _finalizar_dash(direccion_input: Vector3) -> void:
	tiempo_restante_dash = 0.0
	es_invulnerable_dash = false
	if shift_mantenido and Input.is_action_pressed("sprint_dash") and direccion_input.length_squared() > 0.001 and (energia_actual > 0.0 or tiempo_buff_velocidad_interminable > 0.0 or GameManager.debe_ignorar_gasto_recursos_debug()):
		estado_movimiento = EstadoMovimiento.CORRIENDO
	else:
		estado_movimiento = EstadoMovimiento.NORMAL

	# Recorte inmediato de la velocidad de 26.67 m/s a la velocidad de control normal para evitar resbalones
	var vel_salida: float = obtener_velocidad_movimiento_actual()
	if direccion_input.length_squared() > 0.001:
		velocity.x = direccion_input.x * vel_salida
		velocity.z = direccion_input.z * vel_salida
	else:
		velocity.x = direccion_dash.x * (velocidad_movimiento_base * 0.20)
		velocity.z = direccion_dash.z * (velocidad_movimiento_base * 0.20)


func _intentar_iniciar_dash(direccion_input: Vector3) -> void:
	if cargas_dash_actuales <= 0 or estado_movimiento == EstadoMovimiento.DASH:
		return

	if estado_movimiento == EstadoMovimiento.DESLIZAMIENTO:
		_finalizar_deslizamiento()

	if not GameManager.debe_ignorar_gasto_recursos_debug():
		cargas_dash_actuales -= 1
		temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
	estado_movimiento = EstadoMovimiento.DASH
	tiempo_restante_dash = DURACION_DASH
	es_invulnerable_dash = true
	_velocidad_aerea_slide_jump = 0.0
	_intervalo_fantasma_dash = 0.045
	_fantasmas_dash_emitidos = 1

	if direccion_input.length_squared() > 0.001:
		direccion_dash = direccion_input
	else:
		var adelante: Vector3 = -global_transform.basis.z
		adelante.y = 0.0
		direccion_dash = adelante.normalized() if adelante.length_squared() > 0.001 else Vector3.FORWARD

	_instanciar_vfx_dash_impulso()
	_instanciar_fantasma_dash()

	AudioManager.reproducir_sfx("player_dash")
	SignalBus.cargas_dash_cambiadas.emit(cargas_dash_actuales, cargas_dash_max)


func _iniciar_deslizamiento(direccion_input: Vector3) -> void:
	estado_movimiento = EstadoMovimiento.DESLIZAMIENTO
	tiempo_restante_deslizamiento = DURACION_DESLIZAMIENTO
	temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA

	if direccion_input.length_squared() > 0.001:
		direccion_deslizamiento = direccion_input
	else:
		var adelante: Vector3 = -global_transform.basis.z
		adelante.y = 0.0
		direccion_deslizamiento = adelante.normalized()

	_ajustar_postura_colision(true)
	AudioManager.reproducir_sfx("player_slide")


func _ejecutar_salto_grande_deslizamiento(direccion_input: Vector3) -> void:
	var dir_salto: Vector3 = direccion_deslizamiento
	if direccion_input.length_squared() > 0.001:
		dir_salto = (direccion_deslizamiento * 0.65 + direccion_input.normalized() * 0.35).normalized()
	if dir_salto.length_squared() <= 0.001:
		var adelante: Vector3 = -global_transform.basis.z
		adelante.y = 0.0
		dir_salto = adelante.normalized() if adelante.length_squared() > 0.001 else Vector3.FORWARD

	_finalizar_deslizamiento()

	var vel_impulso_horiz: float = maxf(
		obtener_velocidad_movimiento_actual() * 1.35,
		velocidad_movimiento_base * MULTIPLICADOR_IMPULSO_HORIZONTAL_SLIDE_JUMP
	)
	_velocidad_aerea_slide_jump = vel_impulso_horiz
	_direccion_aerea_slide_jump = dir_salto

	velocity.x = dir_salto.x * vel_impulso_horiz
	velocity.z = dir_salto.z * vel_impulso_horiz
	velocity.y = VELOCIDAD_SALTO * MULTIPLICADOR_SALTO_DESLIZAMIENTO

	temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
	AudioManager.reproducir_sfx("player_slide_jump")
	_instanciar_vfx_impulso_suelo(global_position, Color(0.95, 0.88, 0.55, 0.75))


func ejecutar_salto_en_aire(direccion_input: Vector3 = Vector3.ZERO) -> bool:
	if is_on_floor() or saltos_aire_restantes <= 0:
		return false
	saltos_aire_restantes -= 1
	velocity.y = VELOCIDAD_SALTO * 0.96
	if direccion_input.length_squared() > 0.001:
		var vel_horiz_actual: float = Vector2(velocity.x, velocity.z).length()
		var vel_impulso: float = maxf(vel_horiz_actual, obtener_velocidad_movimiento_actual())
		velocity.x = direccion_input.x * vel_impulso
		velocity.z = direccion_input.z * vel_impulso
	AudioManager.reproducir_sfx("player_air_jump")
	_instanciar_vfx_impulso_suelo(global_position, Color(0.55, 0.92, 1.0, 0.78))
	return true


func _finalizar_deslizamiento() -> void:
	tiempo_restante_deslizamiento = 0.0
	if shift_mantenido and Input.is_action_pressed("sprint_dash") and (energia_actual > 0.0 or tiempo_buff_velocidad_interminable > 0.0):
		estado_movimiento = EstadoMovimiento.CORRIENDO
	else:
		estado_movimiento = EstadoMovimiento.NORMAL
	_ajustar_postura_colision(false)


func _ajustar_postura_colision(en_slide: bool) -> void:
	if colision_pie != null:
		var forma: Shape3D = colision_pie.shape
		if forma is CapsuleShape3D:
			var capsula: CapsuleShape3D = forma
			capsula.height = ALTURA_CAPSULA_SLIDE if en_slide else ALTURA_CAPSULA_PIE
		colision_pie.position.y = POS_Y_CAPSULA_SLIDE if en_slide else POS_Y_CAPSULA_PIE

	if pivote_cabeza != null:
		pivote_cabeza.position.y = ALTURA_CABEZA_SLIDE if en_slide else ALTURA_CABEZA_PIE

	_en_postura_slide_visual = en_slide
	_peso_deslizamiento_3p = 1.0 if en_slide else 0.0
	if _modelo_clase_3d != null and is_instance_valid(_modelo_clase_3d):
		_modelo_clase_3d.scale = Vector3.ONE
		_modelo_clase_3d.visible = not es_primera_persona

	if malla_cuerpo != null:
		malla_cuerpo.scale.y = 0.5 if en_slide else 1.0
		malla_cuerpo.position.y = POS_Y_CAPSULA_SLIDE if en_slide else POS_Y_CAPSULA_PIE

	if _particulas_deslizamiento_3d != null and is_instance_valid(_particulas_deslizamiento_3d):
		_particulas_deslizamiento_3d.emitting = en_slide and is_on_floor()

	_actualizar_animacion_corporal_y_manos_3p(0.0)


func _procesar_movimiento_fisico(delta: float, direccion_input: Vector3) -> void:
	if estado_movimiento == EstadoMovimiento.DASH:
		var progreso_dash: float = clampf(1.0 - (tiempo_restante_dash / DURACION_DASH), 0.0, 1.0)
		var curva_dash: float = lerpf(1.22, 0.68, pow(progreso_dash, 1.4))
		var vel_inst_dash: float = VELOCIDAD_DASH * curva_dash
		velocity.x = direccion_dash.x * vel_inst_dash
		velocity.z = direccion_dash.z * vel_inst_dash
		velocity.y = 0.0
		return

	_aplicar_gravedad(delta)

	var en_suelo_actual: bool = is_on_floor()
	if en_suelo_actual and not _estaba_en_suelo_prev and _vel_y_prev_aire < -3.5:
		_instanciar_vfx_impulso_suelo(global_position, Color(0.76, 0.68, 0.52, 0.78))
		aplicar_sacudida_camara(0.08)
	_estaba_en_suelo_prev = en_suelo_actual
	_vel_y_prev_aire = velocity.y if not en_suelo_actual else 0.0

	if en_suelo_actual and velocity.y <= 0.0:
		_velocidad_aerea_slide_jump = 0.0
		saltos_aire_restantes = saltos_aire_max

	if Input.is_action_just_pressed("jump") and estado_movimiento != EstadoMovimiento.DESLIZAMIENTO:
		if is_on_floor():
			velocity.y = VELOCIDAD_SALTO
			AudioManager.reproducir_sfx("player_jump")
		elif saltos_aire_restantes > 0:
			ejecutar_salto_en_aire(direccion_input)

	if estado_movimiento == EstadoMovimiento.DESLIZAMIENTO:
		var progreso_slide: float = clampf(tiempo_restante_deslizamiento / DURACION_DESLIZAMIENTO, 0.0, 1.0)
		var factor_slide: float = lerpf(0.75, 1.0, pow(progreso_slide, 0.55))
		var vel_base_sprint: float = obtener_velocidad_movimiento_actual()
		var vel_slide: float = maxf(velocidad_movimiento_base * MULTIPLICADOR_VEL_DESLIZAMIENTO, vel_base_sprint * 1.45) * factor_slide
		velocity.x = direccion_deslizamiento.x * vel_slide
		velocity.z = direccion_deslizamiento.z * vel_slide
		return

	if not is_on_floor() and _velocidad_aerea_slide_jump > 0.0:
		_velocidad_aerea_slide_jump = move_toward(_velocidad_aerea_slide_jump, obtener_velocidad_movimiento_actual(), 3.2 * delta)
		var dir_aire: Vector3 = _direccion_aerea_slide_jump
		if direccion_input.length_squared() > 0.001:
			dir_aire = (_direccion_aerea_slide_jump * 0.70 + direccion_input.normalized() * 0.30).normalized()
			_direccion_aerea_slide_jump = dir_aire
		velocity.x = move_toward(velocity.x, dir_aire.x * _velocidad_aerea_slide_jump, ACELERACION_AIRE * 1.5 * delta)
		velocity.z = move_toward(velocity.z, dir_aire.z * _velocidad_aerea_slide_jump, ACELERACION_AIRE * 1.5 * delta)
		return

	var velocidad_objetivo: float = obtener_velocidad_movimiento_actual()
	var aceleracion: float = ACELERACION_SUELO if is_on_floor() else ACELERACION_AIRE

	if direccion_input.length_squared() > 0.001:
		velocity.x = move_toward(velocity.x, direccion_input.x * velocidad_objetivo, aceleracion * delta)
		velocity.z = move_toward(velocity.z, direccion_input.z * velocidad_objetivo, aceleracion * delta)
	else:
		var frenado: float = FRICCION_SUELO if is_on_floor() else ACELERACION_AIRE
		velocity.x = move_toward(velocity.x, 0.0, frenado * delta)
		velocity.z = move_toward(velocity.z, 0.0, frenado * delta)


func aplicar_sacudida_camara(intensidad: float) -> void:
	_trauma_camara = clampf(maxf(_trauma_camara, intensidad), 0.0, 0.35)


func _actualizar_efectos_camara_movimiento(delta: float) -> void:
	if _trauma_camara > 0.0:
		_trauma_camara = move_toward(_trauma_camara, 0.0, maxf(0.0, delta) * 2.2)

	if estado_movimiento == EstadoMovimiento.DASH:
		_offset_fov_dash = move_toward(_offset_fov_dash, FOV_BOOST_DASH, 26.0 * delta)
		var dot_lateral: float = direccion_dash.dot(global_transform.basis.x)
		_roll_camara_actual = move_toward(_roll_camara_actual, -dot_lateral * ROLL_CAMARA_DASH_RAD, 18.0 * delta)
		_intensidad_lineas_dash = move_toward(_intensidad_lineas_dash, 0.68, maxf(0.0, delta) * 9.5)
		if raiz_visual != null:
			var dot_adelante: float = direccion_dash.dot(global_transform.basis.z)
			raiz_visual.rotation.x = move_toward(raiz_visual.rotation.x, dot_adelante * 0.24, 3.5 * delta)
			raiz_visual.rotation.z = move_toward(raiz_visual.rotation.z, -dot_lateral * 0.24, 3.5 * delta)
	else:
		var objetivo_fov: float = FOV_BOOST_DESLIZAMIENTO if estado_movimiento == EstadoMovimiento.DESLIZAMIENTO else 0.0
		var vel_fov: float = 20.0 if objetivo_fov > _offset_fov_dash else 14.0
		_offset_fov_dash = move_toward(_offset_fov_dash, objetivo_fov, vel_fov * delta)
		_roll_camara_actual = move_toward(_roll_camara_actual, 0.0, 14.0 * delta)
		_intensidad_lineas_dash = move_toward(_intensidad_lineas_dash, 0.0, maxf(0.0, delta) * 5.2)
		if raiz_visual != null:
			raiz_visual.rotation.x = move_toward(raiz_visual.rotation.x, 0.0, 4.0 * delta)
			raiz_visual.rotation.z = move_toward(raiz_visual.rotation.z, 0.0, 4.0 * delta)

	if _intensidad_lineas_dash > 0.005:
		_asegurar_overlay_lineas_dash()
		if _rect_lineas_dash != null and _mat_lineas_dash != null:
			_rect_lineas_dash.visible = true
			_mat_lineas_dash.set_shader_parameter("intensity", _intensidad_lineas_dash)
			_mat_lineas_dash.set_shader_parameter("tint_color", _obtener_color_vfx_dash_clase())
	elif _rect_lineas_dash != null and is_instance_valid(_rect_lineas_dash):
		_rect_lineas_dash.visible = false

	var amp_shake: float = _trauma_camara * _trauma_camara * 0.32
	var t_shake: float = float(Time.get_ticks_msec()) * 0.065
	var off_h_shake: float = sin(t_shake * 1.7) * amp_shake if _trauma_camara > 0.001 else 0.0
	var off_v_shake: float = cos(t_shake * 2.3) * amp_shake * 0.8 if _trauma_camara > 0.001 else 0.0

	if camara_1p != null:
		camara_1p.fov = FOV_PRIMERA_PERSONA + _offset_fov_dash
		camara_1p.h_offset = off_h_shake
		camara_1p.v_offset = off_v_shake
	if camara_3p != null:
		camara_3p.fov = FOV_TERCERA_PERSONA + _offset_fov_dash
		camara_3p.h_offset = off_h_shake * 0.85
		camara_3p.v_offset = off_v_shake * 0.85
	if pivote_cabeza != null:
		pivote_cabeza.rotation.z = _roll_camara_actual
	if brazo_camara_3p != null:
		var factor_cam_3p: float = clampf(delta * 12.0, 0.0, 1.0) if delta > 0.0 else 1.0
		brazo_camara_3p.position.y = lerpf(brazo_camara_3p.position.y, 0.25 + 0.34 * _peso_deslizamiento_3p, factor_cam_3p)


func instanciar_vfx_chispas_combate(
	posicion_mundo: Vector3,
	color_chispas: Color,
	cantidad: int = 10,
	con_onda: bool = false
) -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null or arbol.current_scene == null:
		return

	var nodo_vfx: Node3D = Node3D.new()
	nodo_vfx.name = "CombatSparksVFX"
	arbol.current_scene.add_child(nodo_vfx)
	nodo_vfx.global_position = posicion_mundo

	var part: CPUParticles3D = CPUParticles3D.new()
	part.name = "CombatSparkParticles"
	part.amount = maxi(4, cantidad)
	part.lifetime = 0.28
	part.one_shot = true
	part.explosiveness = 0.92
	part.local_coords = false
	part.spread = 180.0
	part.initial_velocity_min = 3.0
	part.initial_velocity_max = 6.5
	part.gravity = Vector3(0.0, -9.8, 0.0)
	var malla_p: BoxMesh = BoxMesh.new()
	malla_p.size = Vector3(0.045, 0.045, 0.045)
	var mat_p: StandardMaterial3D = StandardMaterial3D.new()
	mat_p.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_p.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_p.albedo_color = color_chispas
	if color_chispas.a < 0.99:
		mat_p.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	malla_p.material = mat_p
	part.mesh = malla_p
	part.emitting = true
	nodo_vfx.add_child(part)

	var tween: Tween = nodo_vfx.create_tween()
	if con_onda:
		var onda: MeshInstance3D = MeshInstance3D.new()
		onda.name = "CombatShockwaveRing"
		var cyl_onda: CylinderMesh = CylinderMesh.new()
		cyl_onda.top_radius = 0.35
		cyl_onda.bottom_radius = 0.35
		cyl_onda.height = 0.05
		cyl_onda.radial_segments = 12
		var mat_onda: StandardMaterial3D = StandardMaterial3D.new()
		mat_onda.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_onda.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_onda.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_onda.albedo_color = Color(color_chispas.r, color_chispas.g, color_chispas.b, 0.85)
		onda.mesh = cyl_onda
		onda.material_override = mat_onda
		nodo_vfx.add_child(onda)
		if tween != null:
			tween.set_parallel(true)
			tween.tween_property(onda, "scale", Vector3(3.0, 1.0, 3.0), 0.26)
			tween.tween_property(mat_onda, "albedo_color:a", 0.0, 0.26)
			tween.set_parallel(false)

	if tween != null:
		tween.tween_interval(0.35)
		tween.tween_callback(nodo_vfx.queue_free)
	else:
		nodo_vfx.queue_free()


func _instanciar_vfx_impulso_suelo(pos: Vector3, color_impulso: Color) -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null or arbol.current_scene == null:
		return
	var nodo_vfx: Node3D = Node3D.new()
	nodo_vfx.name = "GroundImpulseVFX"
	arbol.current_scene.add_child(nodo_vfx)
	nodo_vfx.global_position = pos + Vector3(0.0, 0.05, 0.0)

	var anillo: MeshInstance3D = MeshInstance3D.new()
	anillo.name = "ImpulseRing"
	var malla_cilindro: CylinderMesh = CylinderMesh.new()
	malla_cilindro.top_radius = 0.6
	malla_cilindro.bottom_radius = 0.6
	malla_cilindro.height = 0.04
	malla_cilindro.radial_segments = 10
	var mat_ring: StandardMaterial3D = StandardMaterial3D.new()
	mat_ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_ring.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_ring.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_ring.albedo_color = color_impulso
	anillo.mesh = malla_cilindro
	anillo.material_override = mat_ring
	nodo_vfx.add_child(anillo)

	var tween: Tween = nodo_vfx.create_tween()
	if tween != null:
		tween.set_parallel(true)
		tween.tween_property(anillo, "scale", Vector3(2.5, 1.0, 2.5), 0.25)
		tween.tween_property(mat_ring, "albedo_color:a", 0.0, 0.25)
		tween.set_parallel(false)
		tween.tween_callback(nodo_vfx.queue_free)
	else:
		nodo_vfx.queue_free()


func _obtener_color_vfx_dash_clase() -> Color:
	match clase_actual:
		"Caballero":
			return Color(0.42, 0.86, 1.0, 0.92)
		"Barbaro":
			return Color(1.0, 0.48, 0.14, 0.92)
		"Hechicero":
			return Color(0.68, 0.38, 1.0, 0.92)
	return Color(0.42, 0.86, 1.0, 0.92)


func _obtener_color_secundario_dash_clase() -> Color:
	match clase_actual:
		"Caballero":
			return Color(1.0, 0.84, 0.30, 0.85)
		"Barbaro":
			return Color(1.0, 0.24, 0.08, 0.85)
		"Hechicero":
			return Color(0.36, 0.92, 1.0, 0.85)
	return Color(1.0, 0.84, 0.30, 0.85)


func _asegurar_overlay_lineas_dash() -> void:
	if _capa_lineas_dash != null and is_instance_valid(_capa_lineas_dash):
		return
	if not is_inside_tree():
		return
	_capa_lineas_dash = CanvasLayer.new()
	_capa_lineas_dash.name = "DashSpeedLinesOverlay"
	_capa_lineas_dash.layer = 6
	add_child(_capa_lineas_dash)

	_rect_lineas_dash = ColorRect.new()
	_rect_lineas_dash.name = "DashSpeedLinesRect"
	_rect_lineas_dash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect_lineas_dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect_lineas_dash.color = Color(1.0, 1.0, 1.0, 1.0)
	_rect_lineas_dash.visible = false

	var sh: Shader = Shader.new()
	sh.code = """shader_type canvas_item;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(0.42, 0.86, 1.0, 1.0);
void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 2.0;
	float angle = atan(centered.y, centered.x);
	float ray_a = pow(max(0.0, sin(angle * 28.0 + TIME * 16.0) * 0.5 + 0.5), 10.0);
	float ray_b = pow(max(0.0, cos(angle * 19.0 - TIME * 11.0) * 0.5 + 0.5), 12.0);
	float edge_mask = smoothstep(0.56, 1.12, dist);
	float alpha = clamp((ray_a * 0.7 + ray_b * 0.5) * edge_mask * intensity * 0.52, 0.0, 0.52);
	COLOR = vec4(tint_color.rgb, alpha);
}
"""
	_mat_lineas_dash = ShaderMaterial.new()
	_mat_lineas_dash.shader = sh
	_rect_lineas_dash.material = _mat_lineas_dash
	_capa_lineas_dash.add_child(_rect_lineas_dash)


func _crear_aro_octogonal_facetado(nombre: String, radio: float, ancho_banda: float, grosor_z: float, color: Color) -> MeshInstance3D:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 8
	var r_in: float = maxf(0.08, radio - ancho_banda)
	var r_out: float = radio
	var hz: float = grosor_z * 0.5

	for idx_s: int in range(segs):
		var a0: float = float(idx_s) * (TAU / float(segs))
		var a1: float = float(idx_s + 1) * (TAU / float(segs))
		var i0f: Vector3 = Vector3(cos(a0) * r_in, sin(a0) * r_in, -hz)
		var o0f: Vector3 = Vector3(cos(a0) * r_out, sin(a0) * r_out, -hz)
		var o1f: Vector3 = Vector3(cos(a1) * r_out, sin(a1) * r_out, -hz)
		var i1f: Vector3 = Vector3(cos(a1) * r_in, sin(a1) * r_in, -hz)
		var i0b: Vector3 = Vector3(i0f.x, i0f.y, hz)
		var o0b: Vector3 = Vector3(o0f.x, o0f.y, hz)
		var o1b: Vector3 = Vector3(o1f.x, o1f.y, hz)
		var i1b: Vector3 = Vector3(i1f.x, i1f.y, hz)

		# Cara frontal (-Z)
		st.add_vertex(i0f); st.add_vertex(o0f); st.add_vertex(o1f)
		st.add_vertex(i0f); st.add_vertex(o1f); st.add_vertex(i1f)
		# Cara trasera (+Z)
		st.add_vertex(i0b); st.add_vertex(o1b); st.add_vertex(o0b)
		st.add_vertex(i0b); st.add_vertex(i1b); st.add_vertex(o1b)
		# Borde exterior facetado
		st.add_vertex(o0f); st.add_vertex(o0b); st.add_vertex(o1b)
		st.add_vertex(o0f); st.add_vertex(o1b); st.add_vertex(o1f)

	st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = st.commit()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mi.material_override = mat
	return mi


func _instanciar_vfx_dash_impulso() -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var padre_vfx: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if padre_vfx == null:
		return

	var color_primario: Color = _obtener_color_vfx_dash_clase()
	var color_secundario: Color = _obtener_color_secundario_dash_clase()
	var dir_ef: Vector3 = direccion_dash
	dir_ef.y = 0.0
	if dir_ef.length_squared() <= 0.0001:
		dir_ef = -global_transform.basis.z
		dir_ef.y = 0.0
	dir_ef = dir_ef.normalized() if dir_ef.length_squared() > 0.0001 else Vector3.FORWARD

	var nodo_vfx: Node3D = Node3D.new()
	nodo_vfx.name = "DashBurstVFX"
	padre_vfx.add_child(nodo_vfx)
	nodo_vfx.global_position = global_position + Vector3(0.0, 0.88, 0.0)
	if nodo_vfx.is_inside_tree() and absf(dir_ef.dot(Vector3.UP)) < 0.98:
		nodo_vfx.look_at(nodo_vfx.global_position + dir_ef, Vector3.UP)

	# 1. Doble onda direccional octogonal facetada perpendicular a direccion_dash (cero TorusMesh)
	var anillo_int: MeshInstance3D = _crear_aro_octogonal_facetado("WindRing", 0.48, 0.11, 0.06, color_primario)
	anillo_int.position = Vector3(0.0, 0.0, 0.06)
	nodo_vfx.add_child(anillo_int)

	var anillo_ext: MeshInstance3D = _crear_aro_octogonal_facetado("WindRingOuter", 0.62, 0.09, 0.05, color_secundario)
	anillo_ext.position = Vector3(0.0, 0.0, 0.34)
	anillo_ext.rotation_degrees = Vector3(0.0, 0.0, 22.5)
	nodo_vfx.add_child(anillo_ext)

	# 2. 4 trazos prismáticos delgados paralelos a direccion_dash que se estiran atrás
	var streaks_root: Node3D = Node3D.new()
	streaks_root.name = "DashStreakLines"
	nodo_vfx.add_child(streaks_root)
	var mat_streak: StandardMaterial3D = StandardMaterial3D.new()
	mat_streak.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_streak.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_streak.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_streak.albedo_color = Color(color_primario.r, color_primario.g, color_primario.b, 0.86)
	var offsets_streak: Array[Vector3] = [
		Vector3(-0.42, 0.28, 0.26),
		Vector3(0.42, 0.28, 0.26),
		Vector3(-0.36, -0.24, 0.34),
		Vector3(0.36, -0.24, 0.34),
	]
	for idx_st: int in range(offsets_streak.size()):
		var trazo: MeshInstance3D = MeshInstance3D.new()
		trazo.name = "DashStreak_%d" % idx_st
		var bm_st: BoxMesh = BoxMesh.new()
		bm_st.size = Vector3(0.032, 0.032, 0.62)
		bm_st.material = mat_streak
		trazo.mesh = bm_st
		trazo.position = offsets_streak[idx_st]
		streaks_root.add_child(trazo)

	# 3. Ráfaga de estelas cinéticas CPUParticles3D opuesta a direccion_dash
	var particulas: CPUParticles3D = CPUParticles3D.new()
	particulas.name = "DashParticles"
	particulas.one_shot = true
	particulas.explosiveness = 0.85
	particulas.amount = 18
	particulas.lifetime = 0.24
	particulas.direction = Vector3(0.0, 0.0, 1.0)
	particulas.spread = 24.0
	particulas.initial_velocity_min = 5.5
	particulas.initial_velocity_max = 10.5
	particulas.gravity = Vector3.ZERO
	particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particulas.emission_sphere_radius = 0.34

	var caja_part: BoxMesh = BoxMesh.new()
	caja_part.size = Vector3(0.048, 0.048, 0.34)
	var mat_part: StandardMaterial3D = StandardMaterial3D.new()
	mat_part.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_part.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_part.albedo_color = color_primario
	mat_part.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	caja_part.material = mat_part
	particulas.mesh = caja_part
	nodo_vfx.add_child(particulas)
	particulas.emitting = true

	# 4. Pulso en el suelo al despegar si estaba apoyado
	if is_on_floor():
		_instanciar_vfx_impulso_suelo(global_position, color_primario)

	var mat_ring_int: StandardMaterial3D = anillo_int.material_override as StandardMaterial3D
	var mat_ring_ext: StandardMaterial3D = anillo_ext.material_override as StandardMaterial3D
	var tween: Tween = nodo_vfx.create_tween()
	if tween != null:
		tween.set_parallel(true)
		tween.tween_property(anillo_int, "scale", Vector3(2.55, 2.55, 1.0), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(anillo_ext, "scale", Vector3(3.10, 3.10, 1.0), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(anillo_ext, "position:z", 0.72, 0.26)
		tween.tween_property(streaks_root, "scale", Vector3(1.15, 1.15, 2.45), 0.24)
		tween.tween_property(streaks_root, "position:z", 0.85, 0.24)
		if mat_ring_int != null:
			tween.tween_property(mat_ring_int, "albedo_color:a", 0.0, 0.26)
		if mat_ring_ext != null:
			tween.tween_property(mat_ring_ext, "albedo_color:a", 0.0, 0.26)
		tween.tween_property(mat_streak, "albedo_color:a", 0.0, 0.24)
		tween.set_parallel(false)
		tween.tween_interval(0.05)
		tween.tween_callback(nodo_vfx.queue_free)
	else:
		nodo_vfx.queue_free()


func _instanciar_fantasma_dash() -> void:
	if not is_inside_tree():
		return
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var padre_vfx: Node = arbol.current_scene if arbol.current_scene != null else arbol.root
	if padre_vfx == null:
		return

	var color_base: Color = _obtener_color_vfx_dash_clase()
	var mat_fantasma: StandardMaterial3D = StandardMaterial3D.new()
	mat_fantasma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_fantasma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_fantasma.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_fantasma.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_fantasma.albedo_color = Color(color_base.r, color_base.g, color_base.b, 0.48)

	var fantasma: Node3D = Node3D.new()
	fantasma.name = "DashAfterimageGhost"

	# Silueta articulada low-poly del héroe (torso trapezoidal, hombreras, yelmo/sombrero, piernas y capa barrida)
	LowPolyModelFactory.agregar_malla_custom(
		fantasma,
		"GhostTorso",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.36, 0.24, 0.52, 0.30, 0.52, -0.02),
		Vector3(0.0, 1.12, 0.0),
		Vector3(-8.0, 0.0, 0.0),
		mat_fantasma
	)
	for signo_p: float in [-1.0, 1.0]:
		var tag_p: String = "L" if signo_p < 0.0 else "R"
		LowPolyModelFactory.agregar_malla_custom(
			fantasma,
			"GhostPauldron_" + tag_p,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.22, 0.24, 0.16, 0.18, 0.14),
			Vector3(signo_p * 0.34, 1.34, 0.0),
			Vector3(0.0, 0.0, -signo_p * 22.0),
			mat_fantasma
		)
		LowPolyModelFactory.agregar_malla_custom(
			fantasma,
			"GhostLeg_" + tag_p,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.14, 0.15, 0.17, 0.18, 0.72),
			Vector3(signo_p * 0.14, 0.44, -0.08 if signo_p > 0.0 else 0.10),
			Vector3(16.0 if signo_p > 0.0 else -18.0, 0.0, 0.0),
			mat_fantasma
		)

	if clase_actual == "Hechicero":
		var sombrero: MeshInstance3D = MeshInstance3D.new()
		sombrero.name = "GhostHead"
		var cyl_h: CylinderMesh = CylinderMesh.new()
		cyl_h.radial_segments = 7
		cyl_h.top_radius = 0.03
		cyl_h.bottom_radius = 0.28
		cyl_h.height = 0.42
		cyl_h.material = mat_fantasma
		sombrero.mesh = cyl_h
		sombrero.position = Vector3(0.0, 1.66, 0.02)
		sombrero.rotation_degrees = Vector3(-14.0, 0.0, 0.0)
		fantasma.add_child(sombrero)
	else:
		LowPolyModelFactory.agregar_malla_custom(
			fantasma,
			"GhostHead",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.24, 0.20, 0.22, 0.28),
			Vector3(0.0, 1.56, -0.02),
			Vector3(-6.0, 0.0, 0.0),
			mat_fantasma
		)

	LowPolyModelFactory.agregar_malla_custom(
		fantasma,
		"GhostCape",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.56, 0.03, 0.36, 0.03, 0.76, -0.04),
		Vector3(0.0, 1.04, 0.30),
		Vector3(-42.0, 0.0, 0.0),
		mat_fantasma
	)

	padre_vfx.add_child(fantasma)
	fantasma.global_position = global_position
	fantasma.global_rotation = global_rotation

	var tween: Tween = fantasma.create_tween()
	if tween != null:
		tween.set_parallel(true)
		tween.tween_property(mat_fantasma, "albedo_color:a", 0.0, 0.24)
		tween.tween_property(fantasma, "scale", Vector3(0.88, 0.94, 1.08), 0.24)
		tween.set_parallel(false)
		tween.tween_callback(fantasma.queue_free)
	else:
		fantasma.queue_free()


func _aplicar_gravedad(delta: float) -> void:
	if not is_on_floor():
		var gravedad_entorno: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
		velocity.y -= gravedad_entorno * multiplicador_gravedad * delta


# ============================================================================
# 3. CLIC DERECHO: PARRY (< 0.20 s) Y BLOQUEO (>= 0.20 s) / ACCIÓN HECHICERO
# ============================================================================

func _procesar_accion_secundaria(delta: float) -> void:
	if clase_actual == "Hechicero":
		if Input.is_action_pressed("action_secondary"):
			_ejecutar_accion_secundaria_clase(delta)
		return

	if ventana_parry_activa:
		tiempo_restante_ventana_parry -= delta
		if tiempo_restante_ventana_parry <= 0.0:
			ventana_parry_activa = false
			if not esta_bloqueando and vfx_escudo_parry != null:
				vfx_escudo_parry.visible = false
			if not parry_conectado_en_ventana:
				if not GameManager.debe_ignorar_gasto_recursos_debug():
					var penalizacion: float = _obtener_costo_energia_ajustado(PENALIZACION_ENERGIA_PARRY_FALLIDO)
					modificar_energia(-penalizacion)
					temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
				AudioManager.reproducir_sfx("player_parry_fail")
				SignalBus.parry_ejecutado.emit(false)

	if tiempo_bloqueo_inhabilitado > 0.0:
		esta_bloqueando = false
		clic_derecho_mantenido = false
		tiempo_clic_derecho = 0.0
		if not ventana_parry_activa and vfx_escudo_parry != null:
			vfx_escudo_parry.visible = false
		return

	if Input.is_action_just_pressed("action_secondary"):
		clic_derecho_mantenido = true
		tiempo_clic_derecho = 0.0

	if clic_derecho_mantenido and Input.is_action_pressed("action_secondary"):
		tiempo_clic_derecho += delta
		var sin_gasto_bloqueo: bool = GameManager.debe_ignorar_gasto_recursos_debug()
		if tiempo_clic_derecho >= UMBRAL_PULSACION_CORTA:
			if _puede_bloquear_continuo() and (energia_actual > 0.0 or sin_gasto_bloqueo):
				if not esta_bloqueando:
					reproducir_animacion_arma("block", 0.18)
				esta_bloqueando = true
				if vfx_escudo_parry != null:
					vfx_escudo_parry.visible = true
				if not sin_gasto_bloqueo:
					var costo_continuo: float = _obtener_costo_bloqueo_continuo() * delta
					if costo_continuo > 0.0:
						modificar_energia(-costo_continuo)
						temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
					if energia_actual <= 0.0:
						esta_bloqueando = false
						reproducir_animacion_arma("reset", 0.12)
						if not ventana_parry_activa and vfx_escudo_parry != null:
							vfx_escudo_parry.visible = false
			else:
				if esta_bloqueando:
					reproducir_animacion_arma("reset", 0.12)
				esta_bloqueando = false
				if not ventana_parry_activa and vfx_escudo_parry != null:
					vfx_escudo_parry.visible = false
	elif clic_derecho_mantenido:
		var duracion_clic: float = tiempo_clic_derecho
		clic_derecho_mantenido = false
		tiempo_clic_derecho = 0.0

		if esta_bloqueando:
			esta_bloqueando = false
			reproducir_animacion_arma("reset", 0.12)
			if not ventana_parry_activa and vfx_escudo_parry != null:
				vfx_escudo_parry.visible = false
		elif duracion_clic < UMBRAL_PULSACION_CORTA:
			_activar_ventana_parry()


func _activar_ventana_parry() -> void:
	if ventana_parry_activa or tiempo_bloqueo_inhabilitado > 0.0:
		return
	if estado_movimiento == EstadoMovimiento.DASH:
		return

	ventana_parry_activa = true
	tiempo_restante_ventana_parry = DURACION_VENTANA_PARRY
	parry_conectado_en_ventana = false
	if vfx_escudo_parry != null:
		vfx_escudo_parry.visible = true
	reproducir_animacion_arma("parry", 0.20)
	AudioManager.reproducir_sfx("player_parry_attempt")


@warning_ignore("unused_parameter")
func intentar_resolver_parry_contra_ataque(enemigo: Node, dano_enemigo: float, resistencia_enemigo: float) -> bool:
	if not ventana_parry_activa:
		return false

	if enemigo != null and enemigo.has_method("esta_en_ventana_parry"):
		var en_ventana_enemiga: bool = bool(enemigo.call("esta_en_ventana_parry"))
		if not en_ventana_enemiga:
			return false

	parry_conectado_en_ventana = true
	ventana_parry_activa = false
	tiempo_restante_ventana_parry = 0.0
	if not esta_bloqueando and vfx_escudo_parry != null:
		vfx_escudo_parry.visible = false

	modificar_energia(ENERGIA_GANADA_PARRY_EXITOSO)
	AudioManager.reproducir_sfx("player_parry_success")
	SignalBus.parry_ejecutado.emit(true)
	var pos_parry: Vector3 = global_position + (-global_transform.basis.z * 1.1) + Vector3(0.0, 1.15, 0.0)
	if enemigo is Node3D and is_instance_valid(enemigo):
		pos_parry = global_position.lerp((enemigo as Node3D).global_position, 0.55) + Vector3(0.0, 1.15, 0.0)
	instanciar_vfx_chispas_combate(pos_parry, Color(1.0, 0.86, 0.22, 1.0), 14, true)
	aplicar_sacudida_camara(0.20)

	var dano_contraataque: float = CombatDatabase.calcular_dano_parry(obtener_dano_arma_activa(), resistencia_enemigo)
	if enemigo != null:
		_aplicar_dano_a_objetivo(enemigo, dano_contraataque, true)
	else:
		var pos_frente: Vector3 = global_position + (-global_transform.basis.z * 1.2)
		GameManager.registrar_dano_infligido()
		SignalBus.dano_infligido.emit(dano_contraataque, true, pos_frente)

	return true


func _puede_bloquear_continuo() -> bool:
	if tiempo_bloqueo_inhabilitado > 0.0 or estado_movimiento == EstadoMovimiento.DASH:
		return false
	if arma_activa != null:
		var deshabilita: bool = bool(arma_activa.parametros_especiales.get("deshabilita_escudo", false))
		if deshabilita or arma_activa.id == "claymore":
			return false
	return true


func _obtener_arma_defensiva_bloqueo() -> WeaponData:
	return arma_activa


func _obtener_costo_bloqueo_continuo() -> float:
	var defensiva: WeaponData = _obtener_arma_defensiva_bloqueo()
	if defensiva != null and defensiva.id == "escudo_madera":
		return 0.0
	return _obtener_costo_energia_ajustado(COSTO_ENERGIA_BLOQUEO_SEG)


# ============================================================================
# 4. ATAQUE PRINCIPAL Y CAMBIO DE ARMA (TECLA Q)
# ============================================================================

func obtener_multiplicador_dano_global() -> float:
	var mult_jugador: float = float(GameManager.estadisticas_jugador.get("multiplicador_dano", 1.0))
	var mult_hechizo: float = 1.40 if tiempo_buff_boost_dano > 0.0 else 1.0
	var mult_berserker: float = MULTIPLICADOR_DANO_BERSERKER if modo_berserker_activo else 1.0
	return mult_jugador * mult_hechizo * mult_berserker


func obtener_dano_arma_activa() -> float:
	var dano_arma: float = arma_activa.obtener_dano_actual() if arma_activa != null else 20.0
	return dano_arma * obtener_multiplicador_dano_global() * _multiplicador_golpe_cargado_activo


func es_arma_dos_manos(id_arma: String) -> bool:
	return id_arma in ["claymore", "martillo_dos_manos", "hacha_doble_filo"]


func es_arma_melee_cargable() -> bool:
	if arma_activa == null:
		return false
	if arma_activa.id in [
		"espada_escudo_inicial",
		"claymore",
		"espada_esgrima",
		"escudo_magico",
		"escudo_madera",
		"hacha_doble_filo",
		"martillo_dos_manos",
		"dos_hachas",
	]:
		return true
	if arma_activa.id == "manos_agarre":
		var sujetado: Variant = get("enemigo_sujetado")
		return sujetado == null or not is_instance_valid(sujetado)
	return false


func obtener_progreso_carga_melee() -> float:
	if not cargando_golpe_pesado_melee and not cargando_golpe_melee and tiempo_carga_melee_actual <= 0.0:
		return 0.0
	return clampf(tiempo_carga_melee_actual / TIEMPO_MAX_CARGA_MELEE_S, 0.0, 1.0)


func calcular_multiplicador_carga_melee(progreso: float = -1.0) -> float:
	var p: float = obtener_progreso_carga_melee() if progreso < 0.0 else progreso
	return lerpf(1.0, MULTIPLICADOR_MAX_GOLPE_CARGADO, clampf(p, 0.0, 1.0))


func _actualizar_pose_arma_carga_melee(progreso: float) -> void:
	if not es_primera_persona:
		_actualizar_animacion_corporal_y_manos_3p(0.0)
		return
	var p: float = clampf(progreso, 0.0, 1.0)
	var nodo_anim: Node3D = anclaje_arma_1p
	if nodo_anim == null:
		return
	var reposo_1p: Dictionary = _obtener_transform_reposo_arma_1p()
	var pos_original: Vector3 = reposo_1p.get("pos", Vector3(0.38, -0.34, -0.44)) as Vector3
	var rot_deg_orig: Vector3 = reposo_1p.get("rot_deg", Vector3(10.0, -18.0, 0.0)) as Vector3
	var rot_original: Vector3 = Vector3(deg_to_rad(rot_deg_orig.x), deg_to_rad(rot_deg_orig.y), deg_to_rad(rot_deg_orig.z))
	var temblor: float = sin(Time.get_ticks_msec() * 0.045) * 0.012 * p
	nodo_anim.position = pos_original + Vector3(0.06 * p + temblor, 0.18 * p, 0.12 * p)
	nodo_anim.rotation = rot_original + Vector3(deg_to_rad(38.0 * p), deg_to_rad(-12.0 * p), deg_to_rad(-18.0 * p))


func _cancelar_carga_melee() -> void:
	var estaba_cargando: bool = cargando_golpe_pesado_melee or cargando_golpe_melee
	cargando_golpe_pesado_melee = false
	cargando_golpe_melee = false
	tiempo_carga_melee_actual = 0.0
	_clic_izquierdo_melee_retenido = false
	_tiempo_clic_izquierdo_melee = 0.0
	_multiplicador_golpe_cargado_activo = 1.0
	if estaba_cargando:
		reproducir_animacion_arma("reset", 0.1)


func _soltar_golpe_melee_cargado() -> void:
	if tiempo_carga_melee_actual <= 0.0 and energia_actual > 0.0:
		var drenaje_min: float = minf(energia_actual, _obtener_costo_energia_ajustado(COSTO_ENERGIA_CARGA_MELEE_SEG) * 0.12)
		modificar_energia(-drenaje_min)
		tiempo_carga_melee_actual = 0.12
	var progreso: float = clampf(tiempo_carga_melee_actual / TIEMPO_MAX_CARGA_MELEE_S, 0.15, 1.0)
	var mult_cargado: float = lerpf(1.35, 2.40, progreso)
	cargando_golpe_pesado_melee = false
	cargando_golpe_melee = false
	tiempo_carga_melee_actual = 0.0
	_clic_izquierdo_melee_retenido = false
	_tiempo_clic_izquierdo_melee = 0.0

	_multiplicador_golpe_cargado_activo = mult_cargado
	_ejecutar_tajo_cargado_en_area(progreso, mult_cargado)
	reproducir_animacion_arma("melee_heavy", 0.22)
	cooldown_ataque_restante = COOLDOWN_POST_TAJO_CARGADO_S
	_multiplicador_golpe_cargado_activo = 1.0


func _ejecutar_tajo_cargado_en_area(progreso: float, mult_cargado: float) -> int:
	cancelar_invisibilidad()
	cooldown_ataque_restante = COOLDOWN_POST_TAJO_CARGADO_S
	temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA

	var dano_base_arma: float = (arma_activa.obtener_dano_actual() if arma_activa != null else 20.0) * obtener_multiplicador_dano_global()
	var dano_total: float = dano_base_arma * mult_cargado

	var dir_mirada_3d: Vector3 = -global_transform.basis.z
	var dir_mirada_xz: Vector3 = Vector3(dir_mirada_3d.x, 0.0, dir_mirada_3d.z)
	if dir_mirada_xz.length_squared() < 0.0001:
		dir_mirada_xz = Vector3.FORWARD
	else:
		dir_mirada_xz = dir_mirada_xz.normalized()

	var radio_alcance: float = lerpf(RADIO_BASE_TAJO_CARGADO_M, RADIO_MAX_TAJO_CARGADO_M, clampf(progreso, 0.0, 1.0))
	var candidatos: Array[Node] = []
	var arbol: SceneTree = get_tree()
	if arbol != null:
		for n_enem: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if n_enem != null and is_instance_valid(n_enem) and not candidatos.has(n_enem):
				candidatos.append(n_enem)
		for n_plat: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			if n_plat != null and is_instance_valid(n_plat) and not candidatos.has(n_plat):
				candidatos.append(n_plat)
	for n_hb: Node in _obtener_objetivos_en_hitbox_melee():
		if n_hb != null and is_instance_valid(n_hb) and not candidatos.has(n_hb):
			candidatos.append(n_hb)

	var impactados: int = 0
	var acerto_enemigo: bool = false
	for objetivo: Node in candidatos:
		if objetivo == self or not (objetivo is Node3D) or not is_instance_valid(objetivo):
			continue
		if ElementalProcessor._objetivo_esta_muerto(objetivo):
			continue
		var es_enemigo: bool = objetivo.is_in_group(SignalBus.GRUPO_ENEMIES)
		var es_plataforma: bool = objetivo.is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if not es_enemigo and not es_plataforma:
			continue

		var obj_3d: Node3D = objetivo as Node3D
		var offset_xz: Vector3 = Vector3(obj_3d.global_position.x - global_position.x, 0.0, obj_3d.global_position.z - global_position.z)
		var dist_xz: float = offset_xz.length()
		if dist_xz > radio_alcance:
			continue

		var dot_frente: float = 1.0 if dist_xz < 0.001 else (offset_xz / dist_xz).dot(dir_mirada_xz)
		if dist_xz <= 2.6 or dot_frente >= -0.25:
			_aplicar_dano_a_objetivo(objetivo, dano_total, false)
			impactados += 1
			if es_enemigo:
				acerto_enemigo = true
				_al_acertar_golpe_melee(objetivo, dano_total)
				if objetivo is CharacterBody3D:
					var dir_empuje: Vector3 = (offset_xz / dist_xz) if dist_xz >= 0.001 else dir_mirada_xz
					(objetivo as CharacterBody3D).velocity += dir_empuje * EMPUJE_TAJO_CARGADO

	if acerto_enemigo and usando_arma_principal and tipo_recurso_especial == "Mana":
		modificar_recurso_especial(MANA_POR_GOLPE_BASICO)

	_instanciar_vfx_tajo_cargado_area(progreso)
	AudioManager.reproducir_sfx("player_melee_charged_slash")
	return impactados


func _instanciar_vfx_tajo_cargado_area(progreso: float) -> Node3D:
	var vfx_raiz: Node3D = Node3D.new()
	vfx_raiz.name = "ChargedSweepSlashVFX"

	var contenedor_escena: Node = null
	var arbol: SceneTree = get_tree()
	if arbol != null and arbol.current_scene != null:
		contenedor_escena = arbol.current_scene
	elif get_parent() != null:
		contenedor_escena = get_parent()
	else:
		contenedor_escena = self
	var previo_vfx: Node = contenedor_escena.get_node_or_null("ChargedSweepSlashVFX")
	if previo_vfx != null:
		previo_vfx.name = "ChargedSweepSlashVFX_Prev"
	contenedor_escena.add_child(vfx_raiz)

	vfx_raiz.global_position = global_position + Vector3(0.0, 1.05, 0.0)
	vfx_raiz.rotation = Vector3(0.0, rotation.y, 0.0)

	var color_onda: Color = Color(1.0, 0.92, 0.45, 0.88)
	if arma_activa != null:
		if int(arma_activa.efectos_elementales.get("fuego", 0)) > 0:
			color_onda = Color(1.0, 0.48, 0.14, 0.90)
		elif int(arma_activa.efectos_elementales.get("electricidad", 0)) > 0:
			color_onda = Color(0.35, 0.88, 1.0, 0.90)
		elif int(arma_activa.efectos_elementales.get("veneno", 0)) > 0:
			color_onda = Color(0.38, 0.96, 0.35, 0.90)
		elif int(arma_activa.efectos_elementales.get("sangrado", 0)) > 0:
			color_onda = Color(0.96, 0.22, 0.26, 0.90)

	var mat_onda: StandardMaterial3D = StandardMaterial3D.new()
	mat_onda.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_onda.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_onda.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_onda.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_onda.albedo_color = color_onda

	for idx_arco: int in range(3):
		var arco_mesh: MeshInstance3D = MeshInstance3D.new()
		arco_mesh.name = "SweepArc_%d" % (idx_arco + 1)
		var cil_arco: CylinderMesh = CylinderMesh.new()
		var radio_arco: float = 2.4 - float(idx_arco) * 0.35
		cil_arco.top_radius = radio_arco
		cil_arco.bottom_radius = radio_arco
		cil_arco.height = 0.08
		cil_arco.radial_segments = 14
		cil_arco.material = mat_onda
		arco_mesh.mesh = cil_arco
		arco_mesh.position = Vector3(0.0, float(idx_arco - 1) * 0.06, -0.55 - float(idx_arco) * 0.35)
		arco_mesh.scale = Vector3(1.15 + progreso * 0.25, 1.0, 0.48)
		vfx_raiz.add_child(arco_mesh)

	var chispas: CPUParticles3D = CPUParticles3D.new()
	chispas.name = "SweepSparksParticles"
	chispas.amount = 24
	chispas.lifetime = 0.26
	chispas.one_shot = true
	chispas.explosiveness = 0.92
	chispas.direction = Vector3(0.0, 0.15, -1.0)
	chispas.spread = 72.0
	chispas.initial_velocity_min = 6.0
	chispas.initial_velocity_max = 12.5
	chispas.gravity = Vector3(0.0, -4.0, 0.0)
	var malla_chispa: BoxMesh = BoxMesh.new()
	malla_chispa.size = Vector3(0.09, 0.09, 0.09)
	malla_chispa.material = mat_onda
	chispas.mesh = malla_chispa
	chispas.emitting = true
	vfx_raiz.add_child(chispas)

	var dir_mirada_3d: Vector3 = -global_transform.basis.z
	var dir_mirada_xz: Vector3 = Vector3(dir_mirada_3d.x, 0.0, dir_mirada_3d.z)
	if dir_mirada_xz.length_squared() < 0.0001:
		dir_mirada_xz = Vector3.FORWARD
	else:
		dir_mirada_xz = dir_mirada_xz.normalized()

	var destino_onda: Vector3 = vfx_raiz.global_position + dir_mirada_xz * 3.2
	var tween: Tween = vfx_raiz.create_tween()
	tween.set_parallel(true)
	tween.tween_property(vfx_raiz, "global_position", destino_onda, 0.26)
	tween.tween_property(vfx_raiz, "scale", Vector3(1.55, 1.0, 1.55), 0.26)
	tween.tween_property(mat_onda, "albedo_color:a", 0.0, 0.26)
	tween.set_parallel(false)
	tween.tween_callback(vfx_raiz.queue_free)

	return vfx_raiz


func _procesar_combate_primario(delta: float = 0.016) -> void:
	if esta_bloqueando or ventana_parry_activa:
		if cargando_golpe_pesado_melee or _clic_izquierdo_melee_retenido:
			_cancelar_carga_melee()
		return

	if not es_arma_melee_cargable():
		if cargando_golpe_pesado_melee or _clic_izquierdo_melee_retenido:
			_cancelar_carga_melee()
		if Input.is_action_pressed("attack_primary") and cooldown_ataque_restante <= 0.0:
			_ejecutar_ataque_primario()
		return

	if Input.is_action_pressed("attack_primary"):
		var sin_gasto_carga: bool = GameManager.debe_ignorar_gasto_recursos_debug()
		if not _clic_izquierdo_melee_retenido:
			if cooldown_ataque_restante <= 0.0:
				if energia_actual > 0.0 or sin_gasto_carga:
					_clic_izquierdo_melee_retenido = true
					_tiempo_clic_izquierdo_melee = 0.0
					cargando_golpe_pesado_melee = false
					cargando_golpe_melee = false
					tiempo_carga_melee_actual = 0.0
				else:
					_ejecutar_ataque_primario()
		else:
			_tiempo_clic_izquierdo_melee += delta
			if _tiempo_clic_izquierdo_melee >= UMBRAL_INICIO_CARGA_MELEE_S:
				if energia_actual > 0.0 or cargando_golpe_pesado_melee or sin_gasto_carga:
					var acaba_de_iniciar_carga: bool = not cargando_golpe_pesado_melee
					cargando_golpe_pesado_melee = true
					cargando_golpe_melee = true
					if acaba_de_iniciar_carga:
						AudioManager.reproducir_sfx("player_melee_charge")
						if is_on_floor():
							_instanciar_vfx_impulso_suelo(global_position, Color(0.84, 0.74, 0.54, 0.78))
					tiempo_carga_melee_actual = minf(TIEMPO_MAX_CARGA_MELEE_S, tiempo_carga_melee_actual + delta)
					if not sin_gasto_carga:
						var drenaje: float = _obtener_costo_energia_ajustado(COSTO_ENERGIA_CARGA_MELEE_SEG) * delta
						modificar_energia(-drenaje)
						temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
					_actualizar_pose_arma_carga_melee(obtener_progreso_carga_melee())
					if not sin_gasto_carga and energia_actual <= 0.0:
						_soltar_golpe_melee_cargado()
				else:
					_clic_izquierdo_melee_retenido = false
					_ejecutar_ataque_primario()
	elif _clic_izquierdo_melee_retenido:
		if cargando_golpe_pesado_melee:
			_soltar_golpe_melee_cargado()
		else:
			_clic_izquierdo_melee_retenido = false
			_tiempo_clic_izquierdo_melee = 0.0
			if cooldown_ataque_restante <= 0.0:
				_ejecutar_ataque_primario()


func _ejecutar_ataque_primario() -> void:
	if arma_activa == null or cooldown_ataque_restante > 0.0:
		return

	cancelar_invisibilidad()

	var ya_pago_carga_melee: bool = (_multiplicador_golpe_cargado_activo > 1.05)
	if not ya_pago_carga_melee:
		if not _consumir_recurso_arma(arma_activa):
			return

	var velocidad_atq: float = maxf(0.1, _obtener_velocidad_ataque_efectiva())
	cooldown_ataque_restante = 1.0 / velocidad_atq

	if arma_activa.tipo_recurso == "Energia" or arma_activa.tipo_recurso == "Ninguno":
		temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA

	if arma_activa.id == "espada_esgrima":
		reproducir_animacion_arma("melee_thrust", 0.16)
	elif es_arma_dos_manos(arma_activa.id):
		reproducir_animacion_arma("melee_heavy", 0.28)
	else:
		reproducir_animacion_arma("melee_swing", 0.20)

	AudioManager.reproducir_sfx(_obtener_sfx_ataque_melee_actual())

	var objetivos: Array[Node] = _obtener_objetivos_en_hitbox_melee()
	var dano_total: float = obtener_dano_arma_activa()
	var acerto_enemigo: bool = false

	for objetivo: Node in objetivos:
		var es_enemigo: bool = objetivo.is_in_group(SignalBus.GRUPO_ENEMIES)
		var es_plataforma: bool = objetivo.is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if not es_enemigo and not es_plataforma:
			continue

		_aplicar_dano_a_objetivo(objetivo, dano_total, false)

		if es_enemigo:
			acerto_enemigo = true
			_al_acertar_golpe_melee(objetivo, dano_total)

	if acerto_enemigo and usando_arma_principal and tipo_recurso_especial == "Mana":
		modificar_recurso_especial(MANA_POR_GOLPE_BASICO)


func _obtener_sfx_ataque_melee_actual() -> String:
	if arma_activa == null:
		return "knight_sword_swing"
	match arma_activa.id:
		"espada_esgrima":
			return "knight_rapier_thrust"
		"claymore":
			return "knight_claymore_swing"
		"hacha_doble_filo":
			return "barbarian_axe_swing"
		"martillo_dos_manos":
			return "barbarian_hammer_slam"
		"dos_hachas":
			return "barbarian_dual_axe_swing"
		_:
			return "knight_sword_swing"


func _obtener_velocidad_ataque_efectiva() -> float:
	if arma_activa == null:
		return 1.0
	return arma_activa.obtener_velocidad_actual()


func intentar_cambiar_arma() -> bool:
	if cooldown_cambio_arma > 0.0 or esta_bloqueando or ventana_parry_activa:
		return false
	if clase_actual == "Hechicero":
		return false

	# Sincroniza referencias contra GameManager si ambas existen y son distintas
	var principal_gm: WeaponData = GameManager.arma_principal_equipada
	var secundaria_gm: WeaponData = GameManager.arma_secundaria_equipada

	if arma_secundaria_reserva == null and secundaria_gm == null:
		return false

	usando_arma_principal = not usando_arma_principal

	if principal_gm != null and secundaria_gm != null and principal_gm != secundaria_gm:
		if usando_arma_principal:
			arma_activa = principal_gm
			arma_secundaria_reserva = secundaria_gm
		else:
			arma_activa = secundaria_gm
			arma_secundaria_reserva = principal_gm
	else:
		var anterior_activa: WeaponData = arma_activa
		arma_activa = arma_secundaria_reserva
		arma_secundaria_reserva = anterior_activa

	cooldown_cambio_arma = COOLDOWN_CAMBIO_ARMA
	_recalcular_cargas_dash_maximas()
	_al_cambiar_arma_activa()
	_actualizar_modelos_armas_3d()

	AudioManager.reproducir_sfx("player_swap_weapon")
	_emitiendo_arma_cambiada_local = true
	SignalBus.arma_cambiada.emit(arma_activa, arma_secundaria_reserva)
	_emitiendo_arma_cambiada_local = false
	return true


func _consumir_recurso_arma(arma: WeaponData) -> bool:
	var costo: float = arma.costo_recurso
	if costo <= 0.0 or arma.tipo_recurso == "Ninguno":
		return true

	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()

	match arma.tipo_recurso:
		"Energia":
			if ignorar_gasto_debug:
				return true
			var costo_ajustado: float = _obtener_costo_energia_ajustado(costo)
			if energia_actual < costo_ajustado:
				return false
			modificar_energia(-costo_ajustado)
			temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
			return true
		"Mana":
			if tipo_recurso_especial != "Mana":
				return false
			if ignorar_gasto_debug:
				return true
			if recurso_especial_actual < costo:
				return false
			modificar_recurso_especial(-costo)
			return true
		"PesoEnemigo":
			if ignorar_gasto_debug:
				return true
			var costo_peso: float = _obtener_costo_energia_ajustado(costo)
			if energia_actual < costo_peso:
				return false
			modificar_energia(-costo_peso)
			temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
			return true
		_:
			return true


func _obtener_objetivos_en_hitbox_melee() -> Array[Node]:
	var lista: Array[Node] = []
	if hitbox_melee == null:
		return lista

	var cuerpos: Array[Node3D] = hitbox_melee.get_overlapping_bodies()
	for cuerpo: Node3D in cuerpos:
		if cuerpo != self and not lista.has(cuerpo):
			lista.append(cuerpo)

	var areas: Array[Area3D] = hitbox_melee.get_overlapping_areas()
	for area: Area3D in areas:
		var candidato: Node = area
		if not candidato.is_in_group(SignalBus.GRUPO_ENEMIES) and candidato.get_parent() != null and candidato.get_parent().is_in_group(SignalBus.GRUPO_ENEMIES):
			candidato = candidato.get_parent()
		if candidato != self and not lista.has(candidato):
			lista.append(candidato)

	return lista


func _aplicar_dano_a_objetivo(objetivo: Node, cantidad: float, es_critico_parry: bool) -> void:
	var tipo_ataque: String = "parry_critico" if es_critico_parry else "melee"
	ElementalProcessor.infligir_dano_contrato(objetivo, cantidad, tipo_ataque, self)

	if arma_activa != null and objetivo.is_in_group(SignalBus.GRUPO_ENEMIES) and get_tree() != null:
		ElementalProcessor.aplicar_efectos_arma(objetivo, arma_activa, cantidad, get_tree(), self)

	if objetivo is Node3D and is_instance_valid(objetivo) and objetivo.is_in_group(SignalBus.GRUPO_ENEMIES):
		var obj_3d: Node3D = objetivo as Node3D
		var es_golpe_pesado_2h: bool = (arma_activa != null and es_arma_dos_manos(arma_activa.id)) or _multiplicador_golpe_cargado_activo > 1.05
		var color_chispa: Color = Color(1.0, 0.86, 0.24, 1.0) if es_critico_parry else Color(1.0, 0.72, 0.34, 1.0)
		instanciar_vfx_chispas_combate(obj_3d.global_position + Vector3(0.0, 1.0, 0.0), color_chispa, 12 if es_golpe_pesado_2h else 8, es_critico_parry)
		aplicar_sacudida_camara(0.14 if (es_golpe_pesado_2h or es_critico_parry) else 0.08)
		if objetivo is CharacterBody3D:
			var es_jefe_obj: bool = false
			if objetivo.has_method("obtener_enemy_stats"):
				var st_obj: Variant = objetivo.call("obtener_enemy_stats")
				if st_obj is EnemyStats and (st_obj as EnemyStats).categoria >= 4:
					es_jefe_obj = true
			if not es_jefe_obj:
				var dir_emp: Vector3 = Vector3(obj_3d.global_position.x - global_position.x, 0.0, obj_3d.global_position.z - global_position.z)
				if dir_emp.length_squared() > 0.0001:
					var fuerza_emp: float = 2.4 if es_golpe_pesado_2h else 1.4
					(objetivo as CharacterBody3D).velocity += dir_emp.normalized() * fuerza_emp


# ============================================================================
# 5. RECURSOS, REGENERACIÓN, DAÑO RECIBIDO Y RESURRECCIÓN
# ============================================================================

func modificar_salud(delta_salud: float) -> void:
	salud_actual = clampf(salud_actual + delta_salud, 0.0, salud_max)
	SignalBus.salud_cambiada.emit(salud_actual, salud_max)


func modificar_energia(delta_energia: float) -> void:
	if delta_energia < 0.0 and GameManager.debe_ignorar_gasto_recursos_debug():
		return
	energia_actual = clampf(energia_actual + delta_energia, 0.0, energia_max)
	SignalBus.energia_cambiada.emit(energia_actual, energia_max)


func modificar_recurso_especial(delta_recurso: float) -> void:
	if delta_recurso < 0.0 and tipo_recurso_especial == "Mana" and GameManager.debe_ignorar_gasto_recursos_debug():
		return
	recurso_especial_actual = clampf(recurso_especial_actual + delta_recurso, 0.0, recurso_especial_max)
	SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)


func _procesar_regeneracion_recursos(delta: float) -> void:
	if cargas_dash_actuales < cargas_dash_max:
		temporizador_recarga_dash += delta
		if temporizador_recarga_dash >= TIEMPO_RECARGA_DASH:
			temporizador_recarga_dash -= TIEMPO_RECARGA_DASH
			cargas_dash_actuales = mini(cargas_dash_actuales + 1, cargas_dash_max)
			SignalBus.cargas_dash_cambiadas.emit(cargas_dash_actuales, cargas_dash_max)
	else:
		temporizador_recarga_dash = 0.0

	var realizando_esfuerzo: bool = (
		estado_movimiento == EstadoMovimiento.CORRIENDO
		or estado_movimiento == EstadoMovimiento.DASH
		or esta_bloqueando
		or cargando_golpe_pesado_melee
	)
	if not realizando_esfuerzo:
		if temporizador_espera_regen_energia > 0.0:
			temporizador_espera_regen_energia = maxf(0.0, temporizador_espera_regen_energia - delta)
		elif energia_actual < energia_max:
			modificar_energia(TASA_REGEN_ENERGIA_SEG * delta)

	if tipo_recurso_especial == "Mana" and regen_mana_por_seg > 0.0 and recurso_especial_actual < recurso_especial_max:
		modificar_recurso_especial(regen_mana_por_seg * delta)

	if temporizador_espera_regen_salud > 0.0:
		temporizador_espera_regen_salud = maxf(0.0, temporizador_espera_regen_salud - delta)
	elif salud_actual > 0.0 and salud_actual < salud_max and regen_salud_por_seg > 0.0:
		modificar_salud(regen_salud_por_seg * delta)


func recibir_dano(cantidad: float, es_ataque_pesado: bool = false, atacante: Node = null) -> void:
	if esta_muerto or cantidad <= 0.0:
		return

	if es_invulnerable_dash or tiempo_invulnerabilidad_revivir > 0.0:
		return

	var resistencia_parry_atacante: float = _extraer_resistencia_parry_atacante(atacante)
	if ventana_parry_activa:
		var parry_resuelto: bool = intentar_resolver_parry_contra_ataque(atacante, cantidad, resistencia_parry_atacante)
		if parry_resuelto:
			return

	if GameManager.modo_debug_activo and GameManager.debug_vida_infinita:
		salud_actual = salud_max
		return

	var dano_restante: float = cantidad
	var impacto_bloqueado: bool = false
	var escudo_roto_en_golpe: bool = false

	if esta_bloqueando:
		var arma_defensiva: WeaponData = _obtener_arma_defensiva_bloqueo()
		var soporta_pesado: bool = false
		if arma_defensiva != null:
			soporta_pesado = bool(arma_defensiva.parametros_especiales.get("soporta_ataques_pesados", false)) or arma_defensiva.id == "escudo_magico"

		if es_ataque_pesado and not soporta_pesado:
			escudo_roto_en_golpe = true
			esta_bloqueando = false
			clic_derecho_mantenido = false
			if vfx_escudo_parry != null:
				vfx_escudo_parry.visible = false
			var enfriamiento: float = arma_defensiva.enfriamiento_rotura_escudo if (arma_defensiva != null and arma_defensiva.enfriamiento_rotura_escudo > 0.0) else 4.0
			tiempo_bloqueo_inhabilitado = enfriamiento
			AudioManager.reproducir_sfx("player_shield_break")
			SignalBus.escudo_inhabilitado.emit(enfriamiento)
		else:
			impacto_bloqueado = true
			var mitigacion_guardia: float = MITIGACION_GUARDIA_SIN_ESCUDO
			if arma_defensiva != null and arma_defensiva.usa_escudo:
				mitigacion_guardia = clampf(arma_defensiva.mitigacion_bloqueo, 0.0, 1.0)
			dano_restante *= (1.0 - mitigacion_guardia)

			var es_escudo_madera_normal: bool = (arma_defensiva != null and arma_defensiva.id == "escudo_madera" and not es_ataque_pesado)
			if not es_escudo_madera_normal:
				var costo_impacto: float = _obtener_costo_energia_ajustado(COSTO_ENERGIA_IMPACTO_BLOQUEO)
				modificar_energia(-costo_impacto)
				temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
				if energia_actual <= 0.0:
					esta_bloqueando = false
					if vfx_escudo_parry != null:
						vfx_escudo_parry.visible = false

			var sfx_bloqueo: String = "knight_wood_shield_block" if (arma_defensiva != null and arma_defensiva.id == "escudo_madera") else "player_block_hit"
			AudioManager.reproducir_sfx(sfx_bloqueo)
			_al_bloquear_impacto(es_ataque_pesado, atacante)
			_recoil_impacto_3p = 1.0
			aplicar_sacudida_camara(0.12)
			var pos_bloq: Vector3 = global_position + (-global_transform.basis.z * 0.95) + Vector3(0.0, 1.15, 0.0)
			if atacante is Node3D and is_instance_valid(atacante):
				pos_bloq = global_position.lerp((atacante as Node3D).global_position, 0.45) + Vector3(0.0, 1.15, 0.0)
			instanciar_vfx_chispas_combate(pos_bloq, Color(0.55, 0.92, 1.0, 1.0), 10, false)

	var defensa_total: float = defensa_base_clase
	if modo_berserker_activo:
		defensa_total += BONUS_DEFENSA_BERSERKER
	defensa_total = clampf(defensa_total, 0.0, 0.90)

	var dano_final: float = maxf(0.0, dano_restante * (1.0 - defensa_total))
	if dano_final > 0.0:
		temporizador_espera_regen_salud = DELAY_REGEN_SALUD_TRAS_DANO
		modificar_salud(-dano_final)
		if not esta_bloqueando:
			_recoil_impacto_3p = maxf(_recoil_impacto_3p, 0.75)
			aplicar_sacudida_camara(0.16 if es_ataque_pesado else 0.10)
		if not impacto_bloqueado and not escudo_roto_en_golpe and salud_actual > 0.0:
			AudioManager.reproducir_sfx("player_hurt")

	if salud_actual <= 0.0:
		esta_muerto = true
		esta_bloqueando = false
		ventana_parry_activa = false
		if vfx_escudo_parry != null:
			vfx_escudo_parry.visible = false
		AudioManager.reproducir_sfx("player_death")
		SignalBus.jugador_sin_salud.emit(GameManager.tiene_vida_extra_disponible())


func revivir_con_vida_extra() -> void:
	# El token de Vida extra ya fue descontado por GameManager.consumir_vida_extra() (DeathVictoryScreen);
	# aquí solo se restaura el 100% de salud y se activan los 3.0 s de invulnerabilidad.
	esta_muerto = false
	salud_actual = salud_max
	tiempo_invulnerabilidad_revivir = DURACION_INVULNERABILIDAD_REVIVIR
	AudioManager.reproducir_sfx("player_revive")
	SignalBus.salud_cambiada.emit(salud_actual, salud_max)
	SignalBus.jugador_revivido.emit()


func _on_nivel_subido_restaurar_jugador(_nuevo_nivel: int, _puntos_disponibles: int) -> void:
	if esta_muerto:
		return
	salud_actual = salud_max
	energia_actual = energia_max
	AudioManager.reproducir_sfx("player_level_up")
	SignalBus.salud_cambiada.emit(salud_actual, salud_max)
	SignalBus.energia_cambiada.emit(energia_actual, energia_max)


# ============================================================================
# 6. INTERACCIÓN (TECLA E) Y SISTEMA DE HECHIZOS (SPELLCASTER)
# ============================================================================

func _procesar_interaccion_o_hechizo() -> void:
	if rayo_interaccion != null:
		rayo_interaccion.force_raycast_update()
		if rayo_interaccion.is_colliding():
			var objeto_colision: Object = rayo_interaccion.get_collider()
			var nodo_interactuable: Node = _buscar_nodo_interactuable(objeto_colision)
			if nodo_interactuable != null and is_instance_valid(nodo_interactuable) and not nodo_interactuable.is_queued_for_deletion():
				if nodo_interactuable.has_method("interactuar"):
					nodo_interactuable.call("interactuar", self)
					return

	var cercano: Node = _buscar_interactuable_cercano(2.8)
	if cercano != null and is_instance_valid(cercano) and not cercano.is_queued_for_deletion():
		if cercano.has_method("interactuar"):
			cercano.call("interactuar", self)
			return

	_procesar_accion_tecla_e_sin_interactuable()


func _buscar_interactuable_cercano(radio_max: float = 2.8) -> Node:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	var nodos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES)
	var mas_cercano: Node = null
	var dist_min_sq: float = radio_max * radio_max
	var dir_mirada: Vector3 = obtener_direccion_apuntado_camara()
	var dir_mirada_2d: Vector2 = Vector2(dir_mirada.x, dir_mirada.z).normalized()

	for n: Node in nodos:
		if not (n is Node3D) or not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		var n3d: Node3D = n
		var recolectado: Variant = n3d.get("_recolectado")
		if recolectado is bool and bool(recolectado):
			continue

		var vec_al_nodo: Vector3 = n3d.global_position - global_position
		var dist_total: float = vec_al_nodo.length()
		if dist_total > radio_max:
			continue

		var vec_2d: Vector2 = Vector2(vec_al_nodo.x, vec_al_nodo.z)
		var dist_2d: float = vec_2d.length()
		var producto_punto: float = dir_mirada_2d.dot(vec_2d.normalized()) if dist_2d > 0.001 else 1.0

		if dist_total <= 1.8 or producto_punto > 0.0:
			var dist_sq: float = dist_total * dist_total
			if dist_sq < dist_min_sq:
				dist_min_sq = dist_sq
				mas_cercano = n
	return mas_cercano


func _procesar_accion_tecla_e_sin_interactuable() -> void:
	if clase_actual != "Barbaro":
		_lanzar_hechizo_activo()


func _buscar_nodo_interactuable(colisionador: Object) -> Node:
	if not (colisionador is Node):
		return null
	var nodo: Node = colisionador
	if nodo.is_in_group(SignalBus.GRUPO_INTERACTABLES) or nodo.has_method("interactuar"):
		return nodo
	var padre: Node = nodo.get_parent()
	if padre != null and (padre.is_in_group(SignalBus.GRUPO_INTERACTABLES) or padre.has_method("interactuar")):
		return padre
	if nodo.owner != null and (nodo.owner.is_in_group(SignalBus.GRUPO_INTERACTABLES) or nodo.owner.has_method("interactuar")):
		return nodo.owner
	return null


func _lanzar_hechizo_activo() -> void:
	if clase_actual == "Barbaro" or lanzador_hechizos == null:
		return
	reproducir_animacion_arma("cast", 0.25)
	lanzador_hechizos.intentar_lanzar_hechizo(self, indice_hechizo_seleccionado)


func _cambiar_indice_hechizo(desplazamiento: int) -> void:
	var total: int = GameManager.hechizos_obtenidos.size()
	if total <= 0:
		return
	indice_hechizo_seleccionado = posmod(indice_hechizo_seleccionado + desplazamiento, total)
	var hechizo: SpellData = CombatDatabase.obtener_hechizo(GameManager.hechizos_obtenidos[indice_hechizo_seleccionado])
	SignalBus.hechizo_seleccionado.emit(hechizo, indice_hechizo_seleccionado)


func _verificar_atajos_numericos_hechizos(event: InputEvent) -> void:
	for num: int in range(1, 10):
		var nombre_accion: String = "spell_%d" % num
		if event.is_action_pressed(nombre_accion):
			var idx_objetivo: int = num - 1
			if idx_objetivo < GameManager.hechizos_obtenidos.size():
				indice_hechizo_seleccionado = idx_objetivo
				var hechizo: SpellData = CombatDatabase.obtener_hechizo(GameManager.hechizos_obtenidos[indice_hechizo_seleccionado])
				SignalBus.hechizo_seleccionado.emit(hechizo, indice_hechizo_seleccionado)
			return


# ============================================================================
# 7. MÉTODOS VIRTUALES PROTEGIDOS PARA SUBCLASES (FASE 3)
# ============================================================================

@warning_ignore("unused_parameter")
func _procesar_habilidad_clase(delta: float) -> void:
	pass


@warning_ignore("unused_parameter")
func _ejecutar_accion_secundaria_clase(delta: float) -> void:
	pass


@warning_ignore("unused_parameter")
func _al_matar_enemigo(stats: EnemyStats) -> void:
	if tipo_recurso_especial == "Rabia" and not modo_berserker_activo:
		modificar_recurso_especial(RABIA_POR_BAJA_ENEMIGA)


@warning_ignore("unused_parameter")
func _al_bloquear_impacto(es_ataque_pesado: bool, atacante: Node) -> void:
	pass


@warning_ignore("unused_parameter")
func _al_acertar_golpe_melee(objetivo: Node, dano_infligido: float) -> void:
	pass


func _al_cambiar_arma_activa() -> void:
	_cancelar_carga_melee()
	_actualizar_modelos_armas_3d()


func _obtener_transform_reposo_arma_1p() -> Dictionary:
	var id_activa: String = arma_activa.id if arma_activa != null else ""
	var pos_der: Vector3 = Vector3(0.38, -0.34, -0.44)
	var rot_der_deg: Vector3 = Vector3(10.0, -18.0, 0.0)
	var esc_der: Vector3 = Vector3.ONE * 0.38
	var pos_izq: Vector3 = Vector3(-0.38, -0.32, -0.44)
	var rot_izq_deg: Vector3 = Vector3(-12.0, 20.0, -8.0)
	var esc_izq: Vector3 = Vector3.ONE * 0.36

	if es_arma_dos_manos(id_activa):
		pos_der = Vector3(0.10, -0.34, -0.52)
		rot_der_deg = Vector3(-22.0, -24.0, -34.0)
		esc_der = Vector3.ONE * 0.44
	elif id_activa == "arco_normal":
		pos_izq = Vector3(-0.26, -0.14, -0.50)
		rot_izq_deg = Vector3(0.0, 6.0, -14.0)
		esc_izq = Vector3.ONE * 0.56
	elif id_activa == "dos_hachas":
		pos_izq = Vector3(-0.38, -0.34, -0.44)
		rot_izq_deg = Vector3(10.0, 18.0, 0.0)
		esc_izq = Vector3.ONE * 0.38

	return {
		"pos": pos_der,
		"rot_deg": rot_der_deg,
		"scale": esc_der,
		"pos_izq": pos_izq,
		"rot_izq_deg": rot_izq_deg,
		"scale_izq": esc_izq,
	}


func _aplicar_transform_reposo_arma_1p() -> void:
	var reposo: Dictionary = _obtener_transform_reposo_arma_1p()
	if anclaje_arma_1p != null:
		anclaje_arma_1p.position = reposo["pos"] as Vector3
		anclaje_arma_1p.rotation_degrees = reposo["rot_deg"] as Vector3
		anclaje_arma_1p.scale = reposo["scale"] as Vector3
	if anclaje_mano_izq_1p != null:
		anclaje_mano_izq_1p.position = reposo["pos_izq"] as Vector3
		anclaje_mano_izq_1p.rotation_degrees = reposo["rot_izq_deg"] as Vector3
		anclaje_mano_izq_1p.scale = reposo["scale_izq"] as Vector3


func _actualizar_postura_escudo_1p(delta: float) -> void:
	if anclaje_mano_izq_1p == null or not es_primera_persona:
		return
	if arma_activa != null and (arma_activa.id == "dos_hachas" or arma_activa.id == "manos_agarre" or arma_activa.id == "arco_normal"):
		return
	var esta_defendiendo: bool = esta_bloqueando or ventana_parry_activa
	var pos_target: Vector3 = Vector3(-0.16, -0.26, -0.38) if esta_defendiendo else Vector3(-0.38, -0.32, -0.44)
	var rot_target: Vector3 = Vector3(-4.0, 10.0, 0.0) if esta_defendiendo else Vector3(-12.0, 20.0, -8.0)
	pos_target.y -= 0.06 * _peso_deslizamiento_3p
	rot_target.z += -8.0 * _peso_deslizamiento_3p
	var factor: float = clampf(delta * 14.0, 0.0, 1.0) if delta > 0.0 else 1.0
	anclaje_mano_izq_1p.position = anclaje_mano_izq_1p.position.lerp(pos_target, factor)
	anclaje_mano_izq_1p.rotation_degrees = anclaje_mano_izq_1p.rotation_degrees.lerp(rot_target, factor)


func _actualizar_modelos_armas_3d() -> void:
	# 1. Limpieza inmediata de todos los anclajes (remove_child + queue_free para coherencia en el mismo frame)
	for nodo_limpiar: Node3D in [anclaje_arma_1p, anclaje_mano_izq_1p, anclaje_arma_3p, anclaje_mano_izq_3p]:
		if nodo_limpiar != null:
			var hijos_limpiar: Array[Node] = nodo_limpiar.get_children()
			for c: Node in hijos_limpiar:
				nodo_limpiar.remove_child(c)
				c.queue_free()

	# 2. Anclaje de reserva en espalda 3P: siempre vacío y oculto
	if anclaje_reserva_3p != null:
		for c: Node in anclaje_reserva_3p.get_children():
			anclaje_reserva_3p.remove_child(c)
			c.queue_free()
		anclaje_reserva_3p.visible = false
	if anclaje_secundaria_3p != null and anclaje_secundaria_3p != anclaje_reserva_3p:
		for c: Node in anclaje_secundaria_3p.get_children():
			anclaje_secundaria_3p.remove_child(c)
			c.queue_free()
		anclaje_secundaria_3p.visible = false

	if arma_activa == null:
		if anclaje_arma_1p != null: anclaje_arma_1p.visible = false
		if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
		if anclaje_arma_3p != null: anclaje_arma_3p.visible = false
		if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
		return

	var id_activa: String = arma_activa.id

	# Caso dedicado: Arco en mano izquierda (1P y 3P), mano derecha libre para tensar cuerda
	if id_activa == "arco_normal":
		if anclaje_arma_1p != null:
			anclaje_arma_1p.visible = false
		if anclaje_arma_3p != null:
			anclaje_arma_3p.visible = false
		if anclaje_mano_izq_1p != null:
			anclaje_mano_izq_1p.visible = es_primera_persona
			anclaje_mano_izq_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_mano_izq_3p != null:
			anclaje_mano_izq_3p.scale = Vector3.ONE * 0.78
			anclaje_mano_izq_3p.rotation_degrees = Vector3(0.0, 0.0, -12.0)
			anclaje_mano_izq_3p.visible = not es_primera_persona
			anclaje_mano_izq_3p.add_child(_crear_malla_arma_procedural(arma_activa))
		_aplicar_transform_reposo_arma_1p()
		_actualizar_animacion_corporal_y_manos_3p(0.0)
		return

	if anclaje_arma_1p != null:
		anclaje_arma_1p.visible = es_primera_persona
	if anclaje_arma_3p != null:
		anclaje_arma_3p.visible = not es_primera_persona

	if clase_actual == "Caballero":
		var es_arma_con_escudo: bool = arma_activa.usa_escudo or id_activa in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]
		if es_arma_dos_manos(id_activa) or bool(arma_activa.parametros_especiales.get("deshabilita_escudo", false)):
			es_arma_con_escudo = false

		# Mano derecha: únicamente la espada / arma
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.scale = Vector3.ONE * 0.78 if es_arma_dos_manos(id_activa) else Vector3.ONE * 0.74
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))

		if es_arma_con_escudo:
			var escudo: WeaponData = _obtener_escudo_para_mano_izquierda()
			if escudo != null:
				if anclaje_mano_izq_1p != null:
					anclaje_mano_izq_1p.visible = es_primera_persona
					anclaje_mano_izq_1p.add_child(_crear_malla_escudo_procedural(escudo))
				if anclaje_mano_izq_3p != null:
					anclaje_mano_izq_3p.scale = Vector3.ONE * 0.76
					anclaje_mano_izq_3p.visible = not es_primera_persona
					anclaje_mano_izq_3p.add_child(_crear_malla_escudo_procedural(escudo))
			else:
				if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
				if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
		else:
			if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
			if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false

	elif clase_actual == "Barbaro":
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.scale = Vector3.ONE * 0.64 if id_activa == "manos_agarre" else (Vector3.ONE * 0.78 if es_arma_dos_manos(id_activa) else Vector3.ONE * 0.74)
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))

		if id_activa == "dos_hachas":
			var datos_izq_hacha: Dictionary = {
				"id": "dos_hachas_izq",
				"nombre": "Hacha Izquierda",
				"efectos_elementales": arma_activa.efectos_elementales,
			}
			if anclaje_mano_izq_1p != null:
				anclaje_mano_izq_1p.visible = es_primera_persona
				anclaje_mano_izq_1p.add_child(_crear_malla_arma_procedural(datos_izq_hacha, "Hacha Izquierda"))
			if anclaje_mano_izq_3p != null:
				anclaje_mano_izq_3p.position = Vector3(-0.44, 0.78, -0.29)
				anclaje_mano_izq_3p.rotation_degrees = Vector3(-68.0, 8.0, -6.0)
				anclaje_mano_izq_3p.scale = Vector3.ONE * 0.72
				anclaje_mano_izq_3p.visible = not es_primera_persona
				anclaje_mano_izq_3p.add_child(_crear_malla_arma_procedural(datos_izq_hacha, "Hacha Izquierda"))
		elif id_activa == "manos_agarre":
			var datos_izq_guante: Dictionary = {
				"id": "manos_agarre_izq",
				"nombre": "Guantelete Izquierdo",
				"efectos_elementales": arma_activa.efectos_elementales,
			}
			if anclaje_mano_izq_1p != null:
				anclaje_mano_izq_1p.visible = es_primera_persona
				anclaje_mano_izq_1p.add_child(_crear_malla_arma_procedural(datos_izq_guante, "Guantelete Izquierdo"))
			if anclaje_mano_izq_3p != null:
				anclaje_mano_izq_3p.position = Vector3(-0.42, 0.80, -0.26)
				anclaje_mano_izq_3p.rotation_degrees = Vector3(-68.0, 4.0, -4.0)
				anclaje_mano_izq_3p.scale = Vector3.ONE * 0.64
				anclaje_mano_izq_3p.visible = not es_primera_persona
				anclaje_mano_izq_3p.add_child(_crear_malla_arma_procedural(datos_izq_guante, "Guantelete Izquierdo"))
		else:
			if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
			if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
	else:
		# Hechicero u otros
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.scale = Vector3.ONE * 0.74
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
		if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false

	_aplicar_transform_reposo_arma_1p()
	_actualizar_animacion_corporal_y_manos_3p(0.0)


func _obtener_escudo_para_mano_izquierda() -> WeaponData:
	if clase_actual != "Caballero" or arma_activa == null:
		return null
	if arma_activa.id == "claymore" or bool(arma_activa.parametros_especiales.get("deshabilita_escudo", false)):
		return null
	if arma_activa.usa_escudo or arma_activa.id in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]:
		return arma_activa
	return null


func _crear_malla_escudo_procedural(escudo: WeaponData) -> Node3D:
	return PlayerBase.crear_malla_escudo_procedural(escudo)


static func crear_malla_escudo_procedural(escudo: WeaponData) -> Node3D:
	return LowPolyModelFactory.construir_escudo_detallado(escudo)


func _crear_malla_arma_procedural(arma_o_id: Variant, nombre_arma_fallback: String = "") -> Node3D:
	return PlayerBase.crear_malla_arma_procedural(arma_o_id, nombre_arma_fallback)


static func crear_malla_arma_procedural(arma_o_id: Variant, nombre_arma_fallback: String = "") -> Node3D:
	return LowPolyModelFactory.construir_arma_detallada(arma_o_id, nombre_arma_fallback)


static func _agregar_proc_caja(padre: Node3D, n: String, tam: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = n
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tam
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	padre.add_child(mi)
	return mi


static func _agregar_proc_cilindro(padre: Node3D, n: String, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = n
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 10
	cm.rings = 2
	cm.material = mat
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	padre.add_child(mi)
	return mi


static func _agregar_proc_esfera(padre: Node3D, n: String, r: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = n
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 10
	sm.rings = 5
	sm.material = mat
	mi.mesh = sm
	mi.position = pos
	padre.add_child(mi)
	return mi


func reproducir_animacion_arma(tipo_anim: String, duracion: float = 0.22) -> void:
	if _tween_anim_arma != null and _tween_anim_arma.is_valid():
		_tween_anim_arma.kill()

	var es_dos_hachas: bool = (arma_activa != null and arma_activa.id == "dos_hachas")
	var animar_mano_izq: bool = false
	if es_dos_hachas and (tipo_anim.begins_with("melee") or tipo_anim == "swing"):
		_mano_ataque_alternada = not _mano_ataque_alternada
		animar_mano_izq = _mano_ataque_alternada

	if tipo_anim == "reset" or tipo_anim.is_empty():
		_tipo_anim_arma_activa = ""
		_tiempo_anim_arma_restante = 0.0
		_mano_alternada_dual = false
	else:
		_tipo_anim_arma_activa = tipo_anim
		_duracion_anim_arma_actual = maxf(0.05, duracion)
		_tiempo_anim_arma_restante = _duracion_anim_arma_actual
		_mano_alternada_dual = animar_mano_izq

	if not es_primera_persona:
		var nodo_vfx_3p: Node3D = anclaje_mano_izq_3p if (es_dos_hachas and animar_mano_izq) else anclaje_arma_3p
		if nodo_vfx_3p != null and (tipo_anim.begins_with("melee") or tipo_anim == "swing"):
			_mostrar_slash_arc_vfx(nodo_vfx_3p, tipo_anim)
		if arma_activa != null and arma_activa.id == "ballesta" and anclaje_arma_3p != null:
			var virote_3p: Node3D = anclaje_arma_3p.find_child("CrossbowBoltMesh", true, false) as Node3D
			if virote_3p != null:
				if tipo_anim == "ranged_shoot":
					virote_3p.visible = false
					_tween_anim_arma = create_tween()
					if _tween_anim_arma != null:
						_tween_anim_arma.tween_interval(maxf(0.08, duracion))
						_tween_anim_arma.tween_callback(func() -> void:
							if is_instance_valid(virote_3p):
								virote_3p.visible = true
						)
				elif tipo_anim == "reset" or tipo_anim.is_empty():
					virote_3p.visible = true
		_actualizar_animacion_corporal_y_manos_3p(0.0)
		return

	var nodo_anim: Node3D = anclaje_arma_1p
	var nodo_izq: Node3D = anclaje_mano_izq_1p
	if nodo_anim == null:
		return

	var id_activa_anim: String = arma_activa.id if arma_activa != null else ""
	var es_arco_anim: bool = (id_activa_anim == "arco_normal")
	var reposo_1p: Dictionary = _obtener_transform_reposo_arma_1p()
	var pos_original: Vector3 = reposo_1p["pos"] as Vector3
	var rot_orig_deg: Vector3 = reposo_1p["rot_deg"] as Vector3
	var rot_original: Vector3 = Vector3(deg_to_rad(rot_orig_deg.x), deg_to_rad(rot_orig_deg.y), deg_to_rad(rot_orig_deg.z))
	var pos_izq_original: Vector3 = reposo_1p["pos_izq"] as Vector3
	var rot_izq_deg: Vector3 = reposo_1p["rot_izq_deg"] as Vector3
	var rot_izq_original: Vector3 = Vector3(deg_to_rad(rot_izq_deg.x), deg_to_rad(rot_izq_deg.y), deg_to_rad(rot_izq_deg.z))

	if es_arco_anim:
		nodo_anim = nodo_izq
		pos_original = pos_izq_original
		rot_original = rot_izq_original
	elif es_dos_hachas:
		if animar_mano_izq:
			if nodo_anim != null:
				nodo_anim.position = pos_original
				nodo_anim.rotation = rot_original
			nodo_anim = nodo_izq
			pos_original = pos_izq_original
			rot_original = rot_izq_original
		else:
			if nodo_izq != null:
				nodo_izq.position = pos_izq_original
				nodo_izq.rotation = rot_izq_original

	if nodo_anim == null:
		return

	if tipo_anim.begins_with("melee") or tipo_anim == "swing":
		_mostrar_slash_arc_vfx(nodo_anim, tipo_anim)

	_actualizar_animacion_corporal_y_manos_3p(0.0)

	_tween_anim_arma = create_tween().set_parallel(false)
	var t: Tween = _tween_anim_arma

	match tipo_anim:
		"melee_swing", "swing":
			var d_golpe: float = duracion * 0.45
			var d_recup: float = duracion * 0.55
			var signo_izq: float = -1.0 if animar_mano_izq else 1.0
			t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(-55.0), 0.0)
			t.parallel().tween_property(nodo_anim, "rotation:z", rot_original.z + deg_to_rad(-20.0 * signo_izq), 0.0)
			t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(35.0), d_golpe).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:z", rot_original.z + deg_to_rad(15.0 * signo_izq), d_golpe)
			t.parallel().tween_property(nodo_anim, "position:z", pos_original.z - 0.22, d_golpe)
			t.tween_property(nodo_anim, "rotation", rot_original, d_recup).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t.parallel().tween_property(nodo_anim, "position", pos_original, d_recup)
		"melee_heavy":
			var d_prep: float = duracion * 0.30
			var d_impacto: float = duracion * 0.28
			var d_recup: float = duracion * 0.42
			t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(36.0), d_prep).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:z", rot_original.z + deg_to_rad(-18.0), d_prep)
			t.parallel().tween_property(nodo_anim, "position:y", pos_original.y + 0.16, d_prep)
			t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(-72.0), d_impacto).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:z", rot_original.z + deg_to_rad(46.0), d_impacto)
			t.parallel().tween_property(nodo_anim, "position:y", pos_original.y - 0.14, d_impacto)
			t.parallel().tween_property(nodo_anim, "position:z", pos_original.z - 0.22, d_impacto)
			t.tween_property(nodo_anim, "rotation", rot_original, d_recup).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(nodo_anim, "position", pos_original, d_recup)
		"melee_thrust", "thrust":
			var d_estocada: float = duracion * 0.38
			var d_rec: float = duracion * 0.62
			t.tween_property(nodo_anim, "position:z", pos_original.z - 0.40, d_estocada).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:x", deg_to_rad(5.0), d_estocada)
			t.tween_property(nodo_anim, "position:z", pos_original.z, d_rec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:x", rot_original.x, d_rec)
		"bow_draw":
			# Acerca suavemente el arco hacia la mira sin deformar el cuerpo ni desplazar el nodo padre de la cuerda
			t.tween_property(nodo_anim, "position", pos_original + Vector3(0.05, 0.02, 0.04), duracion).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(nodo_anim, "rotation", rot_original + Vector3(0.0, deg_to_rad(-4.0), deg_to_rad(-4.0)), duracion)
		"ranged_shoot":
			var virote_1p: Node3D = nodo_anim.find_child("CrossbowBoltMesh", true, false) as Node3D if id_activa_anim == "ballesta" else null
			if virote_1p != null:
				virote_1p.visible = false
			t.tween_property(nodo_anim, "position:z", pos_original.z + 0.09, duracion * 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(7.0), duracion * 0.28)
			t.tween_property(nodo_anim, "position", pos_original, duracion * 0.72).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(nodo_anim, "rotation", rot_original, duracion * 0.72)
			if virote_1p != null:
				t.tween_callback(func() -> void:
					if is_instance_valid(virote_1p):
						virote_1p.visible = true
				)
		"throw":
			if es_arco_anim:
				t.tween_property(nodo_anim, "position:z", pos_original.z + 0.09, duracion * 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(7.0), duracion * 0.30)
				t.tween_property(nodo_anim, "position", pos_original, duracion * 0.70).set_trans(Tween.TRANS_SINE)
				t.parallel().tween_property(nodo_anim, "rotation", rot_original, duracion * 0.70)
			else:
				t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(-45.0), duracion * 0.35)
				t.parallel().tween_property(nodo_anim, "position:y", pos_original.y + 0.10, duracion * 0.35)
				t.tween_property(nodo_anim, "rotation:x", rot_original.x + deg_to_rad(65.0), duracion * 0.35).set_trans(Tween.TRANS_QUAD)
				t.parallel().tween_property(nodo_anim, "position:z", pos_original.z - 0.20, duracion * 0.35)
				t.tween_property(nodo_anim, "rotation", rot_original, duracion * 0.30)
				t.parallel().tween_property(nodo_anim, "position", pos_original, duracion * 0.30)
		"cast":
			t.tween_property(nodo_anim, "position:y", pos_original.y + 0.15, duracion * 0.40).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(nodo_anim, "position:z", pos_original.z - 0.15, duracion * 0.40)
			t.parallel().tween_property(nodo_anim, "rotation:x", deg_to_rad(-30.0), duracion * 0.40)
			t.tween_property(nodo_anim, "position", pos_original, duracion * 0.60)
			t.parallel().tween_property(nodo_anim, "rotation", rot_original, duracion * 0.60)
		"block":
			t.tween_property(nodo_anim, "position", Vector3(0.06, pos_original.y + 0.08, pos_original.z + 0.08), duracion * 0.5)
			t.parallel().tween_property(nodo_anim, "rotation:y", deg_to_rad(35.0), duracion * 0.5)
			t.parallel().tween_property(nodo_anim, "rotation:z", deg_to_rad(-15.0), duracion * 0.5)
		"parry":
			t.tween_property(nodo_anim, "position:z", pos_original.z - 0.28, duracion * 0.35).set_trans(Tween.TRANS_EXPO)
			t.parallel().tween_property(nodo_anim, "position:x", 0.0, duracion * 0.35)
			t.parallel().tween_property(nodo_anim, "rotation:y", deg_to_rad(-40.0), duracion * 0.35)
			t.parallel().tween_property(nodo_anim, "rotation:z", deg_to_rad(20.0), duracion * 0.35)
			t.tween_property(nodo_anim, "position", pos_original, duracion * 0.65)
			t.parallel().tween_property(nodo_anim, "rotation", rot_original, duracion * 0.65)
		"reset", _:
			nodo_anim.position = pos_original
			nodo_anim.rotation = rot_original
			if nodo_izq != null and es_dos_hachas:
				nodo_izq.position = pos_izq_original
				nodo_izq.rotation = rot_izq_original
			if es_arco_anim:
				LowPolyModelFactory.actualizar_tension_arco_visual(nodo_anim, 0.0, true)
			elif id_activa_anim == "ballesta":
				var virote_reset: Node3D = nodo_anim.find_child("CrossbowBoltMesh", true, false) as Node3D
				if virote_reset != null:
					virote_reset.visible = true


func _mostrar_slash_arc_vfx(nodo_anclaje: Node3D, tipo_anim: String) -> void:
	if nodo_anclaje == null:
		return

	var color_arco: Color = Color(0.92, 0.95, 1.0, 0.70)
	if arma_activa != null and not arma_activa.efectos_elementales.is_empty():
		for elem: String in ["fuego", "electricidad", "veneno", "sangrado"]:
			if int(arma_activa.efectos_elementales.get(elem, 0)) > 0 and MuseumPodium.COLORES_ELEMENTALES.has(elem):
				color_arco = MuseumPodium.COLORES_ELEMENTALES[elem]
				color_arco.a = 0.85
				break

	var slash_arc: MeshInstance3D = MeshInstance3D.new()
	slash_arc.name = "SlashArcVFX"
	var malla_arco: BoxMesh = BoxMesh.new()
	if tipo_anim.contains("thrust"):
		malla_arco.size = Vector3(0.08, 0.08, 0.65)
		slash_arc.position = Vector3(0.0, 0.35, -0.40)
	else:
		malla_arco.size = Vector3(0.75, 0.04, 0.45)
		slash_arc.position = Vector3(0.0, 0.45, -0.25)
		slash_arc.rotation_degrees = Vector3(-15.0, 25.0, -10.0)

	var mat_slash: StandardMaterial3D = StandardMaterial3D.new()
	mat_slash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_slash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_slash.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_slash.albedo_color = color_arco
	malla_arco.material = mat_slash
	slash_arc.mesh = malla_arco
	nodo_anclaje.add_child(slash_arc)

	var t_slash: Tween = slash_arc.create_tween()
	t_slash.set_parallel(true)
	t_slash.tween_property(mat_slash, "albedo_color:a", 0.0, 0.14)
	t_slash.tween_property(slash_arc, "scale", Vector3(1.3, 1.3, 1.3), 0.14)
	t_slash.set_parallel(false)
	t_slash.tween_callback(func() -> void:
		if is_instance_valid(slash_arc):
			slash_arc.queue_free()
	)


func obtener_alcance_efectivo_arma_actual() -> float:
	if arma_activa == null:
		return 3.0

	match arma_activa.id:
		"claymore":
			return 3.8
		"martillo_dos_manos":
			return 3.4
		"espada_escudo_inicial", "espada_esgrima", "hacha_doble_filo", "dos_hachas", "escudo_magico", "escudo_madera":
			return 3.2
		"manos_agarre":
			return 3.5
		"manos_piroquinesis":
			return 5.0
		"bombas":
			return 20.0
		"libro_magico", "tomahawk_arrojadizo", "tomahawk_cadena":
			return 35.0
		"arco_normal", "ballesta", "baston_magico", "varita":
			return 45.0
		_:
			return 3.0


func _extraer_enemigo_vivo_desde_colisionador(col_obj: Variant) -> Node3D:
	if col_obj == null or not is_instance_valid(col_obj):
		return null

	var nodo_actual: Node = col_obj as Node
	while nodo_actual != null and nodo_actual != get_tree().root:
		if nodo_actual.is_in_group(SignalBus.GRUPO_ENEMIES):
			if nodo_actual is Node3D and not ElementalProcessor._objetivo_esta_muerto(nodo_actual):
				return nodo_actual as Node3D
		nodo_actual = nodo_actual.get_parent()

	return null


func evaluar_objetivo_en_crosshair() -> Dictionary:
	var resultado: Dictionary = {
		"en_rango": false,
		"en_ventana_parry": false,
		"distancia": INF,
	}
	if esta_muerto:
		return resultado
	var alcance_max: float = obtener_alcance_efectivo_arma_actual()
	var cam: Camera3D = obtener_camara_activa()
	if is_inside_tree():
		force_update_transform()
	if cam != null and cam.is_inside_tree():
		cam.force_update_transform()
	var origen: Vector3 = cam.global_position if (cam != null and cam.is_inside_tree()) else (global_position + Vector3(0.0, 1.4, 0.0))
	var dir: Vector3 = obtener_direccion_apuntado_camara()
	var extra_camara_3p: float = 0.0
	if not es_primera_persona and cam != null and cam.is_inside_tree():
		extra_camara_3p = cam.global_position.distance_to(global_position + Vector3(0.0, 1.2, 0.0))
	var alcance_rayo: float = alcance_max + extra_camara_3p

	var dist_obstaculo_rayo: float = alcance_rayo
	var enemigo_detectado: Node3D = null
	var dist_ataque_detectada: float = INF

	var mundo: World3D = get_world_3d()
	if mundo != null and mundo.direct_space_state != null:
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origen, origen + dir * alcance_rayo)
		query.exclude = [get_rid()]
		query.collide_with_bodies = true
		query.collide_with_areas = false
		var hit: Dictionary = mundo.direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			var col_obj: Variant = hit.get("collider", null)
			var pos_impacto: Vector3 = hit.get("position", origen + dir * alcance_rayo)
			var enemigo_rayo: Node3D = _extraer_enemigo_vivo_desde_colisionador(col_obj)
			if enemigo_rayo != null:
				enemigo_detectado = enemigo_rayo
				dist_ataque_detectada = global_position.distance_to(Vector3(pos_impacto.x, global_position.y, pos_impacto.z))
			else:
				dist_obstaculo_rayo = origen.distance_to(pos_impacto)

	# Verificación geométrica estricta sobre el rayo central exclusivamente para enemigos vivos
	# (cubre lecturas en el mismo frame antes del tick de broadphase de Jolt sin activar jamás en árboles/muros)
	if enemigo_detectado == null and is_inside_tree():
		var arbol: SceneTree = get_tree()
		if arbol != null:
			var mejor_t: float = dist_obstaculo_rayo
			for nodo_e: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
				if not (nodo_e is Node3D) or not is_instance_valid(nodo_e):
					continue
				if ElementalProcessor._objetivo_esta_muerto(nodo_e):
					continue
				var enemigo_cand: Node3D = nodo_e as Node3D
				var pos_e: Vector3 = enemigo_cand.global_position
				var centro_e: Vector3 = pos_e + Vector3(0.0, 1.0, 0.0)
				var a_enemigo: Vector3 = centro_e - origen
				var t_proy: float = a_enemigo.dot(dir)
				if t_proy <= 0.0 or t_proy > mejor_t:
					continue
				var punto_rayo: Vector3 = origen + dir * t_proy
				var dist_xz_rayo: float = Vector2(punto_rayo.x - pos_e.x, punto_rayo.z - pos_e.z).length()
				var dentro_altura: bool = punto_rayo.y >= (pos_e.y - 0.25) and punto_rayo.y <= (pos_e.y + 2.35)
				if dist_xz_rayo <= 0.65 and dentro_altura:
					var dist_ataque_cand: float = Vector2(global_position.x - pos_e.x, global_position.z - pos_e.z).length()
					if dist_ataque_cand <= alcance_max:
						mejor_t = t_proy
						enemigo_detectado = enemigo_cand
						dist_ataque_detectada = dist_ataque_cand

	if enemigo_detectado == null:
		return resultado

	resultado["distancia"] = dist_ataque_detectada
	if dist_ataque_detectada <= alcance_max and not esta_bloqueando:
		resultado["en_rango"] = true
		if enemigo_detectado.has_method("esta_en_ventana_parry"):
			resultado["en_ventana_parry"] = bool(enemigo_detectado.call("esta_en_ventana_parry"))
		elif "en_ventana_parry" in enemigo_detectado:
			resultado["en_ventana_parry"] = bool(enemigo_detectado.get("en_ventana_parry"))
	return resultado


# ============================================================================
# 8. SINCRONIZACIÓN DE ESTADO Y UTILIDADES INTERNAS
# ============================================================================

func exportar_estado_exacto_jugador() -> Dictionary:
	var cd_hechizos: Dictionary = {}
	if lanzador_hechizos != null:
		cd_hechizos = lanzador_hechizos.cooldowns_activos.duplicate(true)
	return {
		"pos": [global_position.x, global_position.y, global_position.z],
		"vel": [velocity.x, velocity.y, velocity.z],
		"rot_y": rotation.y,
		"pitch": _pitch_actual,
		"salud_actual": salud_actual,
		"energia_actual": energia_actual,
		"recurso_especial_actual": recurso_especial_actual,
		"cargas_dash_actuales": cargas_dash_actuales,
		"temporizador_recarga_dash": temporizador_recarga_dash,
		"saltos_aire_restantes": saltos_aire_restantes,
		"usando_arma_principal": usando_arma_principal,
		"es_primera_persona": es_primera_persona,
		"indice_hechizo_seleccionado": indice_hechizo_seleccionado,
		"cooldowns_hechizos": cd_hechizos,
		"modo_berserker_activo": modo_berserker_activo,
		"tiempo_restante_berserker": tiempo_restante_berserker,
		"duracion_total_berserker_actual": duracion_total_berserker_actual,
		"tiempo_buff_velocidad_interminable": tiempo_buff_velocidad_interminable,
		"tiempo_buff_boost_dano": tiempo_buff_boost_dano,
		"tiempo_buff_invisibilidad": tiempo_buff_invisibilidad,
		"temporizador_espera_regen_salud": temporizador_espera_regen_salud,
	}


func restaurar_estado_exacto_jugador(estado: Dictionary) -> void:
	sincronizar_desde_game_manager(false)
	_aplicar_diccionario_estado_exacto(estado)


func _aplicar_diccionario_estado_exacto(estado: Dictionary) -> void:
	if estado.is_empty():
		return

	var pos_raw: Variant = estado.get("pos", [])
	if pos_raw is Array and (pos_raw as Array).size() >= 3:
		var arr_pos: Array = pos_raw
		global_position = Vector3(float(arr_pos[0]), float(arr_pos[1]), float(arr_pos[2]))

	var vel_raw: Variant = estado.get("vel", [])
	if vel_raw is Array and (vel_raw as Array).size() >= 3:
		var arr_vel: Array = vel_raw
		velocity = Vector3(float(arr_vel[0]), float(arr_vel[1]), float(arr_vel[2]))
	else:
		velocity = Vector3.ZERO

	rotation.y = float(estado.get("rot_y", rotation.y))
	_pitch_actual = float(estado.get("pitch", 0.0))
	if pivote_cabeza != null:
		pivote_cabeza.rotation.x = _pitch_actual

	usando_arma_principal = bool(estado.get("usando_arma_principal", true))
	if clase_actual == "Hechicero" or GameManager.arma_secundaria_equipada == null:
		usando_arma_principal = true
		arma_activa = GameManager.arma_principal_equipada
		arma_secundaria_reserva = null
	elif usando_arma_principal:
		arma_activa = GameManager.arma_principal_equipada
		arma_secundaria_reserva = GameManager.arma_secundaria_equipada
	else:
		arma_activa = GameManager.arma_secundaria_equipada
		arma_secundaria_reserva = GameManager.arma_principal_equipada

	_recalcular_cargas_dash_maximas()
	recalcular_saltos_aire_maximos()

	salud_actual = clampf(float(estado.get("salud_actual", salud_max)), 1.0, salud_max)
	energia_actual = clampf(float(estado.get("energia_actual", energia_max)), 0.0, energia_max)
	recurso_especial_actual = clampf(float(estado.get("recurso_especial_actual", recurso_especial_actual)), 0.0, recurso_especial_max)

	cargas_dash_actuales = clampi(int(estado.get("cargas_dash_actuales", cargas_dash_max)), 0, cargas_dash_max)
	temporizador_recarga_dash = maxf(0.0, float(estado.get("temporizador_recarga_dash", 0.0)))
	saltos_aire_restantes = clampi(int(estado.get("saltos_aire_restantes", saltos_aire_max)), 0, saltos_aire_max)

	es_primera_persona = bool(estado.get("es_primera_persona", true))
	indice_hechizo_seleccionado = maxi(0, int(estado.get("indice_hechizo_seleccionado", 0)))

	modo_berserker_activo = bool(estado.get("modo_berserker_activo", false))
	tiempo_restante_berserker = maxf(0.0, float(estado.get("tiempo_restante_berserker", 0.0)))
	duracion_total_berserker_actual = maxf(1.0, float(estado.get("duracion_total_berserker_actual", 10.0)))
	tiempo_buff_velocidad_interminable = maxf(0.0, float(estado.get("tiempo_buff_velocidad_interminable", 0.0)))
	tiempo_buff_boost_dano = maxf(0.0, float(estado.get("tiempo_buff_boost_dano", 0.0)))
	tiempo_buff_invisibilidad = maxf(0.0, float(estado.get("tiempo_buff_invisibilidad", 0.0)))
	temporizador_espera_regen_salud = maxf(float(estado.get("temporizador_espera_regen_salud", 0.0)), 0.5)
	temporizador_espera_regen_energia = maxf(temporizador_espera_regen_energia, 0.5)

	var cd_raw: Variant = estado.get("cooldowns_hechizos", {})
	if lanzador_hechizos != null and cd_raw is Dictionary:
		lanzador_hechizos.cooldowns_activos = (cd_raw as Dictionary).duplicate(true)

	_aplicar_estado_camara(true)
	_actualizar_modelos_armas_3d()

	SignalBus.salud_cambiada.emit(salud_actual, salud_max)
	SignalBus.energia_cambiada.emit(energia_actual, energia_max)
	SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)
	SignalBus.cargas_dash_cambiadas.emit(cargas_dash_actuales, cargas_dash_max)
	_emitiendo_arma_cambiada_local = true
	SignalBus.arma_cambiada.emit(arma_activa, arma_secundaria_reserva)
	_emitiendo_arma_cambiada_local = false


func sincronizar_desde_game_manager(restaurar_recursos_al_maximo: bool = false) -> void:
	clase_actual = GameManager.clase_actual
	var stats_clase: Dictionary = CombatDatabase.obtener_stats_clase(clase_actual)

	salud_max = float(GameManager.estadisticas_jugador.get("vida_max", stats_clase.get("vida", 100.0)))
	energia_max = float(GameManager.estadisticas_jugador.get("energia_max", stats_clase.get("energia", 100.0)))
	regen_salud_por_seg = float(GameManager.estadisticas_jugador.get("regen_salud_seg", stats_clase.get("regen_salud", 1.5)))
	tipo_recurso_especial = str(stats_clase.get("tipo_recurso", "Mana"))

	if tipo_recurso_especial == "Mana":
		recurso_especial_max = float(GameManager.estadisticas_jugador.get("mana_max", stats_clase.get("recurso_especial", 100.0)))
	else:
		recurso_especial_max = float(stats_clase.get("max_recurso_especial", 100.0))

	regen_mana_por_seg = float(stats_clase.get("regen_mana", 0.0))
	velocidad_movimiento_base = float(stats_clase.get("velocidad", 5.0))
	defensa_base_clase = float(stats_clase.get("defensa", 0.25))
	descuento_mana_hechizos = float(stats_clase.get("descuento_mana_hechizos", 0.0))
	cargas_dash_base_clase = int(stats_clase.get("cargas_dash", 2))

	usando_arma_principal = true
	arma_activa = GameManager.arma_principal_equipada
	arma_secundaria_reserva = GameManager.arma_secundaria_equipada
	_recalcular_cargas_dash_maximas()
	recalcular_saltos_aire_maximos()
	_al_cambiar_arma_activa()
	_actualizar_modelo_personaje_clase()

	if restaurar_recursos_al_maximo:
		salud_actual = salud_max
		energia_actual = energia_max
		recurso_especial_actual = recurso_especial_max if tipo_recurso_especial == "Mana" else float(stats_clase.get("recurso_especial", 0.0))
		cargas_dash_actuales = cargas_dash_max
		saltos_aire_restantes = saltos_aire_max

		if GameManager.tiene_snapshot_instante_pendiente() and GameManager.snapshot_instante_guardado.has("jugador"):
			var snap_raw: Variant = GameManager.snapshot_instante_guardado.get("jugador", {})
			if snap_raw is Dictionary and not (snap_raw as Dictionary).is_empty():
				_aplicar_diccionario_estado_exacto(snap_raw as Dictionary)
				return

	SignalBus.salud_cambiada.emit(salud_actual, salud_max)
	SignalBus.energia_cambiada.emit(energia_actual, energia_max)
	SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)
	SignalBus.cargas_dash_cambiadas.emit(cargas_dash_actuales, cargas_dash_max)

	_actualizar_modelos_armas_3d()
	_emitiendo_arma_cambiada_local = true
	SignalBus.arma_cambiada.emit(arma_activa, arma_secundaria_reserva)
	_emitiendo_arma_cambiada_local = false


func registrar_eliminacion_enemigo(stats: EnemyStats, posicion_enemigo: Vector3 = Vector3.ZERO) -> void:
	if stats == null:
		return
	var en_aire: bool = esta_en_el_aire()
	GameManager.registrar_baja_enemiga(stats, en_aire)
	SignalBus.enemigo_eliminado.emit(stats, en_aire, posicion_enemigo)


func _on_enemigo_eliminado_global(enemy_stats: EnemyStats, _en_aire: bool, _posicion: Vector3) -> void:
	if esta_muerto:
		return
	_al_matar_enemigo(enemy_stats)


func _on_arma_cambiada_externa(nueva_principal: WeaponData, nueva_secundaria: WeaponData) -> void:
	if _emitiendo_arma_cambiada_local:
		return

	var principal_gm: WeaponData = GameManager.arma_principal_equipada if GameManager.arma_principal_equipada != null else nueva_principal
	var secundaria_gm: WeaponData = GameManager.arma_secundaria_equipada if GameManager.arma_secundaria_equipada != null else nueva_secundaria

	if clase_actual == "Hechicero" or secundaria_gm == null:
		usando_arma_principal = true
		arma_activa = principal_gm
		arma_secundaria_reserva = null
	else:
		if usando_arma_principal:
			arma_activa = principal_gm
			arma_secundaria_reserva = secundaria_gm
		else:
			arma_activa = secundaria_gm
			arma_secundaria_reserva = principal_gm

	_recalcular_cargas_dash_maximas()
	_al_cambiar_arma_activa()
	_actualizar_modelos_armas_3d()


func _recalcular_cargas_dash_maximas() -> void:
	var bonus_arma: int = 0
	if arma_activa != null and arma_activa.id == "espada_esgrima":
		bonus_arma = 1
	var bonus_mejora_dash: int = int(GameManager.estadisticas_jugador.get("cargas_dash_extra", 0))
	var previo_max: int = cargas_dash_max
	cargas_dash_max = cargas_dash_base_clase + bonus_arma + bonus_mejora_dash
	if cargas_dash_max > previo_max:
		cargas_dash_actuales += (cargas_dash_max - previo_max)
	cargas_dash_actuales = clampi(cargas_dash_actuales, 0, cargas_dash_max)
	SignalBus.cargas_dash_cambiadas.emit(cargas_dash_actuales, cargas_dash_max)


func recalcular_saltos_aire_maximos() -> void:
	var nuevo_max: int = maxi(0, int(GameManager.estadisticas_jugador.get("saltos_aire_extra", 0)))
	var diferencia: int = nuevo_max - saltos_aire_max
	saltos_aire_max = nuevo_max
	if diferencia > 0:
		saltos_aire_restantes += diferencia
	saltos_aire_restantes = clampi(saltos_aire_restantes, 0, saltos_aire_max)


func _tiene_arma_equipada_o_activa(id_buscado: String) -> bool:
	if arma_activa != null and arma_activa.id == id_buscado:
		return true
	if arma_secundaria_reserva != null and arma_secundaria_reserva.id == id_buscado:
		return true
	return false


func _obtener_costo_energia_ajustado(costo_base: float) -> float:
	if modo_berserker_activo:
		return costo_base * MULTIPLICADOR_COSTO_BERSERKER
	return costo_base


func _extraer_resistencia_parry_atacante(atacante: Node) -> float:
	if atacante == null:
		return 0.0
	if atacante.has_method("obtener_enemy_stats"):
		var stats_metodo: Variant = atacante.call("obtener_enemy_stats")
		if stats_metodo is EnemyStats:
			var es_tipado: EnemyStats = stats_metodo
			return es_tipado.resistencia_parry
	if atacante.has_method("obtener_resistencia_parry"):
		return float(atacante.call("obtener_resistencia_parry"))
	var propiedad_stats: Variant = atacante.get("stats")
	if propiedad_stats is EnemyStats:
		var enemy_stats: EnemyStats = propiedad_stats
		return enemy_stats.resistencia_parry
	return 0.0


func _actualizar_temporizadores_generales(delta: float) -> void:
	if cooldown_ataque_restante > 0.0:
		cooldown_ataque_restante = maxf(0.0, cooldown_ataque_restante - delta)
	if cooldown_cambio_arma > 0.0:
		cooldown_cambio_arma = maxf(0.0, cooldown_cambio_arma - delta)
	if tiempo_bloqueo_inhabilitado > 0.0:
		tiempo_bloqueo_inhabilitado = maxf(0.0, tiempo_bloqueo_inhabilitado - delta)
	if tiempo_invulnerabilidad_revivir > 0.0:
		tiempo_invulnerabilidad_revivir = maxf(0.0, tiempo_invulnerabilidad_revivir - delta)

	if tiempo_buff_velocidad_interminable > 0.0:
		tiempo_buff_velocidad_interminable = maxf(0.0, tiempo_buff_velocidad_interminable - delta)
	if tiempo_buff_boost_dano > 0.0:
		tiempo_buff_boost_dano = maxf(0.0, tiempo_buff_boost_dano - delta)
	if tiempo_buff_invisibilidad > 0.0:
		tiempo_buff_invisibilidad = maxf(0.0, tiempo_buff_invisibilidad - delta)

	if tiempo_quemadura_jefe > 0.0:
		tiempo_quemadura_jefe = maxf(0.0, tiempo_quemadura_jefe - delta)
		_acum_tick_quemadura_jefe += delta
		if _acum_tick_quemadura_jefe >= 0.5:
			_acum_tick_quemadura_jefe -= 0.5
			modificar_salud(-dps_quemadura_jefe * 0.5)
			if salud_actual <= 0.0 and not esta_muerto:
				esta_muerto = true
				esta_bloqueando = false
				ventana_parry_activa = false
				if vfx_escudo_parry != null:
					vfx_escudo_parry.visible = false
				SignalBus.jugador_sin_salud.emit(GameManager.tiene_vida_extra_disponible())

	if tiempo_escarcha_jefe > 0.0:
		tiempo_escarcha_jefe = maxf(0.0, tiempo_escarcha_jefe - delta)
		if tiempo_escarcha_jefe <= 0.0:
			factor_lentitud_escarcha = 0.0

	if modo_berserker_activo and tiempo_restante_berserker > 0.0:
		tiempo_restante_berserker = maxf(0.0, tiempo_restante_berserker - delta)
		if duracion_total_berserker_actual > 0.0 and tipo_recurso_especial == "Rabia":
			recurso_especial_actual = clampf(100.0 * (tiempo_restante_berserker / duracion_total_berserker_actual), 0.0, recurso_especial_max)
			SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)
		if tiempo_restante_berserker <= 0.0:
			modo_berserker_activo = false
			if tipo_recurso_especial == "Rabia":
				recurso_especial_actual = 0.0
				SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)
			SignalBus.modo_berserker_estado.emit(false, 0.0)
