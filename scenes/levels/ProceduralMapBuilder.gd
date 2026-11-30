class_name ProceduralMapBuilder
extends Node3D
## Generador procedural de mapas 3x3 (108 m x 108 m) por cuadrícula de presets modulares
## con plaza central fija (0,0), rotación aleatoria de cuadrantes, conexiones de 6 m,
## colinas naturales transitables en 360° mediante ConvexPolygonShape3D y murallas perimetrales densas.

const TAMANO_TOTAL_MAPA: float = 108.0
const TAMANO_CELDA: float = 36.0
const CANTIDAD_FILAS: int = 3
const CANTIDAD_COLUMNAS: int = 3
const ANCHO_CAMINO_CONEXION: float = 6.0
const LIMITE_MURO_PERIMETRAL: float = 54.0
const ALTURA_MURO_PERIMETRAL: float = 6.0

const PRESETS_PARED_BORDE: Dictionary = {
	"Bosque": [
		"cascada_bosque_acantilado",
		"cueva_acantilado_bosque",
		"mina_excavada_bosque",
		"mirador_abismo_bosque",
	],
	"Montanas": [
		"cascada_hielo_acantilado",
		"cueva_acantilado_montana",
		"mina_abandonada",
		"mirador_abismo_montana",
	],
	"Volcan": [
		"cascada_lava_acantilado",
		"cueva_acantilado_volcan",
		"mina_magmatica_volcan",
		"mirador_abismo_volcan",
	],
}

const PRESETS_INTERIORES: Dictionary = {
	"Bosque": [
		"bosque_denso_arboles",
		"pantano_agua_lenta",
		"ruinas_antiguas",
		"claros_arbustos",
		"campamento_goblin",
		"laberinto_setos",
		"colina_vigia",
		"cementerio_olvidado",
		"arboleda_savia_dorada",
		"circulo_druida_monolitos",
		"barranco_troncos_caidos",
		"santuario_hongos_gigantes",
	],
	"Montanas": [
		"glaciar_resbaladizo",
		"desfiladero_rocoso",
		"cantera_enanos",
		"cumbre_nevada",
		"caverna_cristales",
		"puente_hielo",
		"fortaleza_montanesa",
		"meseta_ventisca",
		"bastion_runas_heladas",
		"grieta_estalagmitas",
		"campamento_minero_norte",
		"forja_abandonada",
	],
	"Volcan": [
		"rio_lava_activo",
		"campo_geiseres",
		"altar_obsidiana",
		"ruinas_calcinadas",
		"crater_magmatico",
		"laberinto_basalto",
		"foso_cenizas",
		"puente_roca_fundida",
		"forja_demonio_antiguo",
		"pilares_piiroclasticos",
		"caldera_azufre",
		"cripta_reaper_huesos",
	],
}

const PRESETS_BOSQUE: Array[String] = [
	"cascada_bosque_acantilado",
	"cueva_acantilado_bosque",
	"mina_excavada_bosque",
	"mirador_abismo_bosque",
	"bosque_denso_arboles",
	"pantano_agua_lenta",
	"ruinas_antiguas",
	"claros_arbustos",
	"campamento_goblin",
	"laberinto_setos",
	"colina_vigia",
	"cementerio_olvidado",
	"arboleda_savia_dorada",
	"circulo_druida_monolitos",
	"barranco_troncos_caidos",
	"santuario_hongos_gigantes",
]

const PRESETS_MONTANAS: Array[String] = [
	"cascada_hielo_acantilado",
	"cueva_acantilado_montana",
	"mina_abandonada",
	"mirador_abismo_montana",
	"glaciar_resbaladizo",
	"desfiladero_rocoso",
	"cantera_enanos",
	"cumbre_nevada",
	"caverna_cristales",
	"puente_hielo",
	"fortaleza_montanesa",
	"meseta_ventisca",
	"bastion_runas_heladas",
	"grieta_estalagmitas",
	"campamento_minero_norte",
	"forja_abandonada",
]

const PRESETS_VOLCAN: Array[String] = [
	"cascada_lava_acantilado",
	"cueva_acantilado_volcan",
	"mina_magmatica_volcan",
	"mirador_abismo_volcan",
	"rio_lava_activo",
	"campo_geiseres",
	"altar_obsidiana",
	"ruinas_calcinadas",
	"crater_magmatico",
	"laberinto_basalto",
	"foso_cenizas",
	"puente_roca_fundida",
	"forja_demonio_antiguo",
	"pilares_piiroclasticos",
	"caldera_azufre",
	"cripta_reaper_huesos",
]

const PRESETS_POR_BIOMA: Dictionary = {
	"Bosque": PRESETS_BOSQUE,
	"Montanas": PRESETS_MONTANAS,
	"Volcan": PRESETS_VOLCAN,
}

const AMBIENTES_BOSQUE: Array[Dictionary] = [
	{
		"nombre": "Claro Solar",
		"suelo": Color(0.18, 0.38, 0.16, 1.0),
		"camino": Color(0.49, 0.41, 0.30, 1.0),
		"roca": Color(0.42, 0.44, 0.41, 1.0),
		"roca_oscura": Color(0.28, 0.31, 0.29, 1.0),
		"musgo": Color(0.14, 0.31, 0.13, 1.0),
		"madera": Color(0.38, 0.24, 0.13, 1.0),
		"hojas": [
			Color(0.15, 0.45, 0.18, 1.0),
			Color(0.22, 0.54, 0.21, 1.0),
			Color(0.11, 0.34, 0.15, 1.0),
		],
		"agua": Color(0.18, 0.58, 0.82, 0.82),
		"flor": Color(0.98, 0.85, 0.26, 1.0),
		"seta_brillo": Color(0.22, 0.88, 0.74, 1.0),
		"bg_color": Color(0.46, 0.70, 0.88, 1.0),
		"ambient_color": Color(0.58, 0.70, 0.56, 1.0),
		"ambient_energy": 0.72,
		"fog_color": Color(0.62, 0.75, 0.62, 1.0),
		"fog_density": 0.0055,
		"light_color": Color(1.0, 0.96, 0.84, 1.0),
		"light_energy": 1.18,
	},
	{
		"nombre": "Bosque Otoñal",
		"suelo": Color(0.27, 0.33, 0.14, 1.0),
		"camino": Color(0.46, 0.35, 0.23, 1.0),
		"roca": Color(0.43, 0.40, 0.37, 1.0),
		"roca_oscura": Color(0.30, 0.27, 0.24, 1.0),
		"musgo": Color(0.26, 0.30, 0.12, 1.0),
		"madera": Color(0.35, 0.21, 0.12, 1.0),
		"hojas": [
			Color(0.76, 0.46, 0.14, 1.0),
			Color(0.86, 0.58, 0.16, 1.0),
			Color(0.68, 0.24, 0.14, 1.0),
		],
		"agua": Color(0.20, 0.48, 0.62, 0.84),
		"flor": Color(1.0, 0.68, 0.20, 1.0),
		"seta_brillo": Color(0.95, 0.74, 0.24, 1.0),
		"bg_color": Color(0.76, 0.62, 0.46, 1.0),
		"ambient_color": Color(0.72, 0.58, 0.42, 1.0),
		"ambient_energy": 0.70,
		"fog_color": Color(0.74, 0.60, 0.42, 1.0),
		"fog_density": 0.0062,
		"light_color": Color(1.0, 0.85, 0.64, 1.0),
		"light_energy": 1.14,
	},
	{
		"nombre": "Arboleda Crepuscular",
		"suelo": Color(0.12, 0.26, 0.17, 1.0),
		"camino": Color(0.34, 0.32, 0.31, 1.0),
		"roca": Color(0.34, 0.37, 0.44, 1.0),
		"roca_oscura": Color(0.22, 0.24, 0.31, 1.0),
		"musgo": Color(0.11, 0.25, 0.20, 1.0),
		"madera": Color(0.27, 0.19, 0.14, 1.0),
		"hojas": [
			Color(0.10, 0.31, 0.22, 1.0),
			Color(0.14, 0.36, 0.32, 1.0),
			Color(0.08, 0.24, 0.20, 1.0),
		],
		"agua": Color(0.14, 0.44, 0.68, 0.84),
		"flor": Color(1.0, 0.80, 0.34, 1.0),
		"seta_brillo": Color(0.26, 0.94, 1.0, 1.0),
		"bg_color": Color(0.24, 0.28, 0.46, 1.0),
		"ambient_color": Color(0.42, 0.48, 0.66, 1.0),
		"ambient_energy": 0.74,
		"fog_color": Color(0.32, 0.36, 0.54, 1.0),
		"fog_density": 0.0068,
		"light_color": Color(0.84, 0.86, 1.0, 1.0),
		"light_energy": 1.06,
	},
]

const AMBIENTES_MONTANA: Array[Dictionary] = [
	{
		"nombre": "Cumbre Cristalina",
		"suelo": Color(0.84, 0.91, 0.98, 1.0),
		"camino": Color(0.46, 0.53, 0.62, 1.0),
		"roca": Color(0.32, 0.37, 0.46, 1.0),
		"roca_oscura": Color(0.21, 0.25, 0.34, 1.0),
		"copa_nieve": Color(0.92, 0.96, 1.0, 1.0),
		"hielo_glaciar": Color(0.36, 0.78, 0.98, 0.90),
		"cristal_mineral": Color(0.28, 0.94, 1.0, 1.0),
		"runa_azul": Color(0.24, 0.88, 1.0, 1.0),
		"pino_frio": Color(0.15, 0.36, 0.34, 1.0),
		"madera": Color(0.38, 0.26, 0.16, 1.0),
		"bg_color": Color(0.56, 0.78, 0.96, 1.0),
		"sky_top_color": Color(0.36, 0.64, 0.94, 1.0),
		"sky_horizon_color": Color(0.76, 0.90, 1.0, 1.0),
		"ambient_color": Color(0.70, 0.82, 0.96, 1.0),
		"ambient_energy": 0.76,
		"fog_color": Color(0.74, 0.86, 0.98, 1.0),
		"fog_density": 0.0045,
		"light_color": Color(0.92, 0.97, 1.0, 1.0),
		"light_energy": 1.15,
		"snow_amount": 140,
		"snow_gravity": Vector3(-1.4, -3.2, 0.8),
		"snow_vel_min": 2.2,
		"snow_vel_max": 4.6,
		"snow_color": Color(0.95, 0.98, 1.0, 1.0),
	},
	{
		"nombre": "Aurora Boreal",
		"suelo": Color(0.72, 0.82, 0.94, 1.0),
		"camino": Color(0.35, 0.43, 0.56, 1.0),
		"roca": Color(0.22, 0.28, 0.42, 1.0),
		"roca_oscura": Color(0.14, 0.19, 0.32, 1.0),
		"copa_nieve": Color(0.82, 0.90, 0.98, 1.0),
		"hielo_glaciar": Color(0.28, 0.84, 0.82, 0.90),
		"cristal_mineral": Color(0.20, 0.98, 0.74, 1.0),
		"runa_azul": Color(0.22, 0.96, 0.76, 1.0),
		"pino_frio": Color(0.10, 0.26, 0.28, 1.0),
		"madera": Color(0.29, 0.21, 0.16, 1.0),
		"bg_color": Color(0.16, 0.26, 0.46, 1.0),
		"sky_top_color": Color(0.10, 0.14, 0.34, 1.0),
		"sky_horizon_color": Color(0.18, 0.72, 0.64, 1.0),
		"ambient_color": Color(0.36, 0.68, 0.72, 1.0),
		"ambient_energy": 0.74,
		"fog_color": Color(0.22, 0.44, 0.58, 1.0),
		"fog_density": 0.0055,
		"light_color": Color(0.68, 0.92, 0.98, 1.0),
		"light_energy": 0.92,
		"snow_amount": 110,
		"snow_gravity": Vector3(-0.8, -2.5, 0.5),
		"snow_vel_min": 1.6,
		"snow_vel_max": 3.4,
		"snow_color": Color(0.82, 0.98, 0.96, 1.0),
	},
	{
		"nombre": "Ventisca Crepuscular",
		"suelo": Color(0.82, 0.80, 0.86, 1.0),
		"camino": Color(0.42, 0.41, 0.49, 1.0),
		"roca": Color(0.27, 0.26, 0.34, 1.0),
		"roca_oscura": Color(0.18, 0.17, 0.24, 1.0),
		"copa_nieve": Color(0.90, 0.86, 0.92, 1.0),
		"hielo_glaciar": Color(0.40, 0.62, 0.82, 0.90),
		"cristal_mineral": Color(0.46, 0.86, 1.0, 1.0),
		"runa_azul": Color(0.56, 0.84, 1.0, 1.0),
		"pino_frio": Color(0.14, 0.24, 0.28, 1.0),
		"madera": Color(0.31, 0.21, 0.15, 1.0),
		"bg_color": Color(0.48, 0.42, 0.56, 1.0),
		"sky_top_color": Color(0.32, 0.28, 0.46, 1.0),
		"sky_horizon_color": Color(0.74, 0.56, 0.58, 1.0),
		"ambient_color": Color(0.68, 0.58, 0.66, 1.0),
		"ambient_energy": 0.72,
		"fog_color": Color(0.56, 0.52, 0.62, 1.0),
		"fog_density": 0.0075,
		"light_color": Color(0.98, 0.82, 0.74, 1.0),
		"light_energy": 1.02,
		"snow_amount": 210,
		"snow_gravity": Vector3(-3.8, -3.6, 2.1),
		"snow_vel_min": 3.6,
		"snow_vel_max": 6.8,
		"snow_color": Color(0.96, 0.90, 0.96, 1.0),
	},
]

const AMBIENTES_VOLCAN: Array[Dictionary] = [
	{
		"nombre": "Caldera Incandescente",
		"suelo": Color(0.14, 0.12, 0.13, 1.0),
		"camino": Color(0.22, 0.15, 0.13, 1.0),
		"roca": Color(0.24, 0.16, 0.14, 1.0),
		"roca_oscura": Color(0.11, 0.09, 0.10, 1.0),
		"obsidiana": Color(0.09, 0.08, 0.11, 1.0),
		"lava": Color(1.0, 0.44, 0.06, 1.0),
		"veta_lava": Color(1.0, 0.84, 0.18, 1.0),
		"lava_costra": Color(0.15, 0.06, 0.04, 1.0),
		"escala_costra": 0.46,
		"hueso_volcan": Color(0.84, 0.78, 0.68, 1.0),
		"bg_color": Color(0.28, 0.09, 0.06, 1.0),
		"sky_top_color": Color(0.16, 0.05, 0.05, 1.0),
		"sky_horizon_color": Color(0.68, 0.24, 0.08, 1.0),
		"ambient_color": Color(0.92, 0.44, 0.22, 1.0),
		"ambient_energy": 0.78,
		"fog_color": Color(0.36, 0.13, 0.07, 1.0),
		"fog_density": 0.0055,
		"light_color": Color(1.0, 0.78, 0.56, 1.0),
		"light_energy": 1.12,
		"ash_amount": 150,
		"ash_gravity": Vector3(0.45, 2.2, -0.35),
		"ash_vel_min": 0.9,
		"ash_vel_max": 2.6,
		"ash_color": Color(1.0, 0.54, 0.12, 1.0),
	},
	{
		"nombre": "Ceniza y Tormenta",
		"suelo": Color(0.20, 0.19, 0.19, 1.0),
		"camino": Color(0.28, 0.24, 0.22, 1.0),
		"roca": Color(0.29, 0.25, 0.23, 1.0),
		"roca_oscura": Color(0.15, 0.14, 0.14, 1.0),
		"obsidiana": Color(0.13, 0.12, 0.14, 1.0),
		"lava": Color(0.86, 0.15, 0.04, 1.0),
		"veta_lava": Color(1.0, 0.46, 0.08, 1.0),
		"lava_costra": Color(0.09, 0.07, 0.07, 1.0),
		"escala_costra": 0.56,
		"hueso_volcan": Color(0.76, 0.72, 0.66, 1.0),
		"bg_color": Color(0.24, 0.20, 0.18, 1.0),
		"sky_top_color": Color(0.15, 0.14, 0.14, 1.0),
		"sky_horizon_color": Color(0.44, 0.34, 0.26, 1.0),
		"ambient_color": Color(0.68, 0.54, 0.44, 1.0),
		"ambient_energy": 0.72,
		"fog_color": Color(0.34, 0.28, 0.24, 1.0),
		"fog_density": 0.0080,
		"light_color": Color(0.96, 0.80, 0.66, 1.0),
		"light_energy": 0.96,
		"ash_amount": 230,
		"ash_gravity": Vector3(-2.4, -2.6, 1.2),
		"ash_vel_min": 1.8,
		"ash_vel_max": 4.2,
		"ash_color": Color(0.74, 0.68, 0.62, 1.0),
	},
	{
		"nombre": "Obsidiana Abisal",
		"suelo": Color(0.10, 0.10, 0.16, 1.0),
		"camino": Color(0.16, 0.13, 0.22, 1.0),
		"roca": Color(0.18, 0.15, 0.25, 1.0),
		"roca_oscura": Color(0.08, 0.08, 0.13, 1.0),
		"obsidiana": Color(0.07, 0.06, 0.14, 1.0),
		"lava": Color(0.92, 0.16, 0.36, 1.0),
		"veta_lava": Color(1.0, 0.62, 0.26, 1.0),
		"lava_costra": Color(0.07, 0.05, 0.14, 1.0),
		"escala_costra": 0.48,
		"hueso_volcan": Color(0.78, 0.74, 0.80, 1.0),
		"bg_color": Color(0.14, 0.08, 0.20, 1.0),
		"sky_top_color": Color(0.08, 0.05, 0.16, 1.0),
		"sky_horizon_color": Color(0.46, 0.16, 0.32, 1.0),
		"ambient_color": Color(0.62, 0.38, 0.66, 1.0),
		"ambient_energy": 0.74,
		"fog_color": Color(0.20, 0.11, 0.24, 1.0),
		"fog_density": 0.0065,
		"light_color": Color(0.94, 0.74, 0.90, 1.0),
		"light_energy": 1.00,
		"ash_amount": 170,
		"ash_gravity": Vector3(0.35, 1.8, 0.55),
		"ash_vel_min": 1.0,
		"ash_vel_max": 2.9,
		"ash_color": Color(0.96, 0.44, 0.76, 1.0),
	},
]

@export_enum("Bosque", "Montanas", "Volcan") var bioma_mapa: String = "Bosque"
@export var semilla_mapa: int = 0

var presets_activos: Array[String] = []
var puntos_spawn_enemigos: Array[Vector3] = []
var puntos_geiseres_volcan: Array[Vector3] = []
var datos_celdas: Array[Dictionary] = []
var _zonas_ocupadas: Array[Dictionary] = []

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


class PlataformaDestructibleVolcanProc extends StaticBody3D:
	const SALUD_MAX_PLATAFORMA: float = 120.0
	const TIEMPO_TEMBLOR_ANTES_CAER_S: float = 1.10
	const TIEMPO_RECONSTRUCCION_S: float = 5.5
	const ALTURA_REPOSO_Y: float = 0.28
	const ALTURA_HUNDIDA_Y: float = -1.65

	var salud_maxima: float = SALUD_MAX_PLATAFORMA
	var salud_actual: float = SALUD_MAX_PLATAFORMA
	var destruida: bool = false
	var tiempo_reconstruccion_restante: float = 0.0
	var tiempo_aviso_rojo_restante: float = 0.0

	var _colapsando_por_pisada: bool = false
	var _tiempo_para_caer: float = 0.0
	var _posicion_base_xz: Vector2 = Vector2.ZERO

	var _colision: CollisionShape3D = null
	var _malla: MeshInstance3D = null
	var _malla_veta: MeshInstance3D = null
	var _malla_grieta_1: MeshInstance3D = null
	var _malla_grieta_2: MeshInstance3D = null
	var _material_roca: StandardMaterial3D = null
	var _material_grietas: StandardMaterial3D = null
	var _pos_base_malla: Vector3 = Vector3(0.0, 0.0, 0.0)

	func _init() -> void:
		add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)

	func _ready() -> void:
		if not is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
			add_to_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
		if _posicion_base_xz == Vector2.ZERO:
			_posicion_base_xz = Vector2(position.x, position.z)
		position.y = ALTURA_REPOSO_Y
		if not SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_reconstruir):
			SignalBus.ronda_iniciada.connect(_on_ronda_iniciada_reconstruir)
		set_physics_process(true)

	func _exit_tree() -> void:
		if SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_reconstruir):
			SignalBus.ronda_iniciada.disconnect(_on_ronda_iniciada_reconstruir)

	func configurar_geometria(radio: float = 1.95, altura: float = 0.65, mat_base: Material = null, mat_veta: Material = null) -> void:
		collision_layer = 1 | 2
		collision_mask = 0
		if _posicion_base_xz == Vector2.ZERO:
			_posicion_base_xz = Vector2(position.x, position.z)
		position.y = ALTURA_REPOSO_Y

		_material_roca = StandardMaterial3D.new()
		_material_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		if mat_base is StandardMaterial3D:
			_material_roca.albedo_color = (mat_base as StandardMaterial3D).albedo_color
		else:
			_material_roca.albedo_color = Color(0.18, 0.14, 0.15, 1.0)
		_material_roca.roughness = 0.90

		_material_grietas = StandardMaterial3D.new()
		_material_grietas.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_grietas.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_material_grietas.albedo_color = Color(1.0, 0.42, 0.06, 1.0)

		_pos_base_malla = Vector3(0.0, 0.0, 0.0)

		_malla = MeshInstance3D.new()
		_malla.name = "PlatformRockMesh"
		var cil: CylinderMesh = CylinderMesh.new()
		cil.radial_segments = 10
		cil.top_radius = 1.95 if is_equal_approx(radio, 1.95) else radio
		cil.bottom_radius = 1.35 if is_equal_approx(radio, 1.95) else radio * 0.70
		cil.height = altura
		cil.material = _material_roca
		_malla.mesh = cil
		_malla.position = _pos_base_malla
		add_child(_malla)

		_malla_veta = MeshInstance3D.new()
		_malla_veta.name = "PlatformMagmaRim"
		var cil_v: CylinderMesh = CylinderMesh.new()
		cil_v.radial_segments = 10
		cil_v.top_radius = cil.top_radius * 1.02
		cil_v.bottom_radius = cil.bottom_radius * 1.02
		cil_v.height = altura * 0.30
		cil_v.material = mat_veta
		_malla_veta.mesh = cil_v
		_malla_veta.position = Vector3(0.0, -altura * 0.22, 0.0)
		add_child(_malla_veta)

		# Vetas cruzadas de magma naranja sobre la superficie superior (CrackMagmaMesh)
		_malla_grieta_1 = MeshInstance3D.new()
		_malla_grieta_1.name = "CrackMagmaMesh"
		var box_g1: BoxMesh = BoxMesh.new()
		box_g1.size = Vector3(cil.top_radius * 1.55, 0.03, 0.16)
		box_g1.material = _material_grietas
		_malla_grieta_1.mesh = box_g1
		_malla_grieta_1.position = Vector3(0.0, altura * 0.5 + 0.015, 0.0)
		_malla_grieta_1.rotation.y = 0.52
		add_child(_malla_grieta_1)

		_malla_grieta_2 = MeshInstance3D.new()
		_malla_grieta_2.name = "CrackMagmaCrossMesh"
		var box_g2: BoxMesh = BoxMesh.new()
		box_g2.size = Vector3(cil.top_radius * 1.45, 0.03, 0.14)
		box_g2.material = _material_grietas
		_malla_grieta_2.mesh = box_g2
		_malla_grieta_2.position = Vector3(0.0, altura * 0.5 + 0.015, 0.0)
		_malla_grieta_2.rotation.y = -0.88
		add_child(_malla_grieta_2)

		_colision = CollisionShape3D.new()
		_colision.name = "CollisionShape3D"
		var cyl_col: CylinderShape3D = CylinderShape3D.new()
		cyl_col.radius = cil.top_radius
		cyl_col.height = altura
		_colision.shape = cyl_col
		_colision.position = _pos_base_malla
		add_child(_colision)

	func _physics_process(delta: float) -> void:
		if destruida:
			tiempo_reconstruccion_restante -= delta
			if tiempo_reconstruccion_restante <= 0.0:
				reconstruir_plataforma()
			return

		var arbol: SceneTree = get_tree()
		if arbol != null:
			for jugador: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
				if jugador is Node3D and is_instance_valid(jugador) and not jugador.is_queued_for_deletion():
					var jug_3d: Node3D = jugador as Node3D
					var dist_xz: float = Vector2(jug_3d.global_position.x - global_position.x, jug_3d.global_position.z - global_position.z).length()
					if dist_xz <= 2.35 and absf(jug_3d.global_position.y - global_position.y) <= 1.25:
						if not _colapsando_por_pisada:
							_colapsando_por_pisada = true
							_tiempo_para_caer = TIEMPO_TEMBLOR_ANTES_CAER_S
						break

		if _colapsando_por_pisada:
			_tiempo_para_caer -= delta
			position.x = _posicion_base_xz.x + sin(Time.get_ticks_msec() * 0.06) * 0.09
			position.z = _posicion_base_xz.y + cos(Time.get_ticks_msec() * 0.06) * 0.09
			if _material_grietas != null:
				_material_grietas.albedo_color = Color(1.0, 0.95, 0.40, 1.0)
			if _tiempo_para_caer <= 0.0:
				_colapsar_y_caer_en_lava()
				return

		if tiempo_aviso_rojo_restante > 0.0:
			tiempo_aviso_rojo_restante -= delta
			if _material_roca != null:
				var pulso: float = 0.5 + 0.5 * sin(tiempo_aviso_rojo_restante * 22.0)
				_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_material_roca.albedo_color = Color(0.85 + 0.15 * pulso, 0.18 + 0.14 * pulso, 0.06, 1.0)
			if _malla != null:
				var sacudida_x: float = sin(tiempo_aviso_rojo_restante * 42.0) * 0.12
				var sacudida_z: float = cos(tiempo_aviso_rojo_restante * 37.0) * 0.12
				_malla.position = _pos_base_malla + Vector3(sacudida_x, 0.0, sacudida_z)
			if tiempo_aviso_rojo_restante <= 0.0:
				_restaurar_apariencia_roca()

	func esta_destruida() -> bool:
		return destruida

	func obtener_salud_actual() -> float:
		return salud_actual

	func obtener_salud_maxima() -> float:
		return salud_maxima

	func activar_aviso_temblor_rojo(duracion: float = 1.5) -> void:
		if destruida or duracion <= 0.0:
			return
		tiempo_aviso_rojo_restante = maxf(tiempo_aviso_rojo_restante, duracion)
		if _material_roca != null:
			_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_material_roca.albedo_color = Color(0.95, 0.18, 0.08, 1.0)
		AudioManager.reproducir_sfx_3d("env_volcano_platform_crack", global_position if is_inside_tree() else position)

	func recibir_dano(cantidad: float, _tipo: Variant = "normal", _atacante: Variant = null) -> void:
		if destruida:
			return
		if str(_tipo) == "colapso_jefe":
			salud_actual = 0.0
			_colapsar_y_caer_en_lava()
			return
		if cantidad <= 0.0:
			return
		salud_actual = maxf(0.0, salud_actual - cantidad)
		var ratio_dano: float = 1.0 - clampf(salud_actual / maxf(1.0, salud_maxima), 0.0, 1.0)
		if _material_grietas != null:
			_material_grietas.albedo_color = Color(1.0, lerpf(0.42, 0.85, ratio_dano), lerpf(0.06, 0.25, ratio_dano), 1.0)
		if _malla_grieta_1 != null:
			_malla_grieta_1.scale = Vector3(1.0 + ratio_dano * 0.2, 1.0, 1.0 + ratio_dano * 1.4)
		if _malla_grieta_2 != null:
			_malla_grieta_2.scale = Vector3(1.0 + ratio_dano * 0.2, 1.0, 1.0 + ratio_dano * 1.4)
		activar_aviso_temblor_rojo(0.45)
		if salud_actual <= 0.0:
			_colapsar_y_caer_en_lava()

	func _colapsar_y_caer_en_lava() -> void:
		destruir_plataforma()

	func destruir_plataforma() -> void:
		tiempo_reconstruccion_restante = TIEMPO_RECONSTRUCCION_S
		tiempo_aviso_rojo_restante = 0.0
		_colapsando_por_pisada = false
		if destruida:
			return
		destruida = true
		salud_actual = 0.0
		position.y = ALTURA_HUNDIDA_Y
		if _colision != null:
			_colision.disabled = true
			_colision.set_deferred("disabled", true)
		if _malla != null:
			_malla.position = _pos_base_malla
			_malla.visible = false
		if _malla_veta != null:
			_malla_veta.visible = false
		if _malla_grieta_1 != null:
			_malla_grieta_1.visible = false
		if _malla_grieta_2 != null:
			_malla_grieta_2.visible = false
		if is_inside_tree() and get_tree() != null:
			ElementalProcessor.instanciar_efecto_explosion_3d(get_tree(), global_position, 3.6, "fuego")
		AudioManager.reproducir_sfx_3d("env_volcano_platform_collapse", global_position if is_inside_tree() else position)

	func reconstruir_plataforma() -> void:
		destruida = false
		salud_actual = salud_maxima
		tiempo_reconstruccion_restante = 0.0
		tiempo_aviso_rojo_restante = 0.0
		_colapsando_por_pisada = false
		_tiempo_para_caer = 0.0
		if _posicion_base_xz != Vector2.ZERO:
			position.x = _posicion_base_xz.x
			position.z = _posicion_base_xz.y
		position.y = ALTURA_REPOSO_Y
		if _colision != null:
			_colision.disabled = false
			_colision.set_deferred("disabled", false)
		if _malla != null:
			_malla.position = _pos_base_malla
			_malla.visible = true
		if _malla_veta != null:
			_malla_veta.visible = true
		if _malla_grieta_1 != null:
			_malla_grieta_1.visible = true
			_malla_grieta_1.scale = Vector3.ONE
		if _malla_grieta_2 != null:
			_malla_grieta_2.visible = true
			_malla_grieta_2.scale = Vector3.ONE
		_restaurar_apariencia_roca()
		AudioManager.reproducir_sfx_3d("env_volcano_platform_rebuild", global_position if is_inside_tree() else position)

	func _on_ronda_iniciada_reconstruir(_ronda: int, _total: int) -> void:
		if destruida or salud_actual < salud_maxima:
			reconstruir_plataforma()

	func _restaurar_apariencia_roca() -> void:
		tiempo_aviso_rojo_restante = 0.0
		if _malla != null:
			_malla.position = _pos_base_malla
		if _material_roca != null:
			_material_roca.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			_material_roca.albedo_color = Color(0.18, 0.14, 0.15, 1.0)
		if _material_grietas != null:
			_material_grietas.albedo_color = Color(1.0, 0.42, 0.06, 1.0)

var _contenedor_terreno: Node3D = null
var _contenedor_muros: Node3D = null
var _contenedor_obstaculos: Node3D = null
var _contenedor_caminos: Node3D = null
var _materiales_bioma: Dictionary = {}
var _variante_plaza_central: int = 0
var _ambiente_bosque_actual: String = "Claro Solar"
var _datos_ambiente_bosque: Dictionary = {}
var _ambiente_montana_actual: String = "Cumbre Cristalina"
var _datos_ambiente_montana: Dictionary = {}
var _ambiente_volcan_actual: String = "Caldera Incandescente"
var _datos_ambiente_volcan: Dictionary = {}
var _islas_volcan_transitables: Array[Dictionary] = []


func obtener_variante_plaza_central() -> int:
	return _variante_plaza_central


func obtener_ambiente_bosque() -> String:
	return _ambiente_bosque_actual


static func obtener_perfil_ambiente_bosque(nombre_ambiente: String) -> Dictionary:
	for perfil: Dictionary in AMBIENTES_BOSQUE:
		if str(perfil.get("nombre", "")) == nombre_ambiente:
			return perfil
	return AMBIENTES_BOSQUE[0]


func obtener_ambiente_montana() -> String:
	return _ambiente_montana_actual


static func obtener_perfil_ambiente_montana(nombre_ambiente: String) -> Dictionary:
	for perfil: Dictionary in AMBIENTES_MONTANA:
		if str(perfil.get("nombre", "")) == nombre_ambiente:
			return perfil
	return AMBIENTES_MONTANA[0]


func obtener_ambiente_volcan() -> String:
	return _ambiente_volcan_actual


static func obtener_perfil_ambiente_volcan(nombre_ambiente: String = "Caldera Incandescente") -> Dictionary:
	for perfil: Dictionary in AMBIENTES_VOLCAN:
		if str(perfil.get("nombre", "")) == nombre_ambiente:
			return perfil
	return AMBIENTES_VOLCAN[0]


func obtener_islas_volcan_transitables() -> Array[Dictionary]:
	return _islas_volcan_transitables


func _ready() -> void:
	if get_child_count() == 0:
		generar_mapa_procedural(bioma_mapa, semilla_mapa)


func generar_mapa_procedural(bioma: String, semilla: int = 0) -> Dictionary:
	bioma_mapa = bioma
	semilla_mapa = semilla
	if semilla == 0:
		_rng.randomize()
		randomize()
	else:
		_rng.seed = semilla
		seed(semilla)

	_variante_plaza_central = _rng.randi() % 4
	if bioma == "Bosque":
		var idx_amb: int = _rng.randi_range(0, AMBIENTES_BOSQUE.size() - 1) if semilla == 0 else (absi(hash("bosque_amb_%d" % semilla)) % AMBIENTES_BOSQUE.size())
		_datos_ambiente_bosque = AMBIENTES_BOSQUE[idx_amb]
		_ambiente_bosque_actual = str(_datos_ambiente_bosque.get("nombre", "Claro Solar"))
		_datos_ambiente_montana = AMBIENTES_MONTANA[0]
		_ambiente_montana_actual = "Cumbre Cristalina"
		_datos_ambiente_volcan = AMBIENTES_VOLCAN[0]
		_ambiente_volcan_actual = "Caldera Incandescente"
	elif bioma == "Montanas":
		var idx_amb_m: int = _rng.randi_range(0, AMBIENTES_MONTANA.size() - 1)
		_datos_ambiente_montana = AMBIENTES_MONTANA[idx_amb_m]
		_ambiente_montana_actual = str(_datos_ambiente_montana.get("nombre", "Cumbre Cristalina"))
		_datos_ambiente_bosque = AMBIENTES_BOSQUE[0]
		_ambiente_bosque_actual = "Claro Solar"
		_datos_ambiente_volcan = AMBIENTES_VOLCAN[0]
		_ambiente_volcan_actual = "Caldera Incandescente"
	elif bioma == "Volcan":
		var idx_amb_v: int = _rng.randi_range(0, AMBIENTES_VOLCAN.size() - 1)
		_datos_ambiente_volcan = AMBIENTES_VOLCAN[idx_amb_v]
		_ambiente_volcan_actual = str(_datos_ambiente_volcan.get("nombre", "Caldera Incandescente"))
		_datos_ambiente_bosque = AMBIENTES_BOSQUE[0]
		_ambiente_bosque_actual = "Claro Solar"
		_datos_ambiente_montana = AMBIENTES_MONTANA[0]
		_ambiente_montana_actual = "Cumbre Cristalina"
	else:
		_datos_ambiente_bosque = AMBIENTES_BOSQUE[0]
		_ambiente_bosque_actual = "Claro Solar"
		_datos_ambiente_montana = AMBIENTES_MONTANA[0]
		_ambiente_montana_actual = "Cumbre Cristalina"
		_datos_ambiente_volcan = AMBIENTES_VOLCAN[0]
		_ambiente_volcan_actual = "Caldera Incandescente"

	_limpiar_mapa_existente()
	_crear_materiales_bioma(bioma)

	_contenedor_terreno = Node3D.new()
	_contenedor_terreno.name = "TerrainContainer"
	add_child(_contenedor_terreno)

	_contenedor_caminos = Node3D.new()
	_contenedor_caminos.name = "RoadsContainer"
	add_child(_contenedor_caminos)

	_contenedor_obstaculos = Node3D.new()
	_contenedor_obstaculos.name = "ObstaclesContainer"
	add_child(_contenedor_obstaculos)

	_contenedor_muros = Node3D.new()
	_contenedor_muros.name = "PerimeterWallsContainer"
	add_child(_contenedor_muros)

	_seleccionar_presets_bioma(bioma)
	_construir_suelo_y_caminos()
	_construir_muros_perimetrales()
	_construir_celdas_y_obstaculos()
	if bioma == "Volcan":
		_construir_puentes_entre_islas_volcan()
	_poblar_muralla_perimetral_natural()
	_generar_puntos_spawn_enemigos()
	if bioma == "Bosque":
		_poblar_pasto_bosque_multimesh()
	elif bioma == "Montanas":
		_poblar_detalle_suelo_montana_multimesh()
	elif bioma == "Volcan":
		_poblar_detalle_suelo_volcan_multimesh()

	return {
		"bioma": bioma_mapa,
		"semilla": semilla_mapa,
		"celdas": datos_celdas,
		"presets": presets_activos,
		"spawns": puntos_spawn_enemigos,
		"variante_plaza": _variante_plaza_central,
		"ambiente_bosque": _ambiente_bosque_actual,
		"ambiente_montana": _ambiente_montana_actual,
		"ambiente_volcan": _ambiente_volcan_actual,
	}


func _registrar_isla_volcan_transitable(centro_xz: Vector2, radio_o_ext: Vector2, es_rect: bool = false, rot_y: float = 0.0) -> void:
	_islas_volcan_transitables.append({
		"centro": centro_xz,
		"radio_o_ext": radio_o_ext,
		"es_rect": es_rect,
		"rot_y": rot_y,
	})


func es_punto_en_roca_seca_volcan(pos_xz: Vector2, margen_borde: float = 0.6) -> bool:
	if _islas_volcan_transitables.is_empty():
		return true
	for zona: Dictionary in _islas_volcan_transitables:
		var centro: Vector2 = zona.get("centro", Vector2.ZERO) as Vector2
		var ext: Vector2 = zona.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
		var es_rect: bool = bool(zona.get("es_rect", false))
		var rx: float = ext.x - margen_borde
		var rz: float = ext.y - margen_borde
		if rx <= 0.15 or rz <= 0.15:
			continue
		var delta: Vector2 = pos_xz - centro
		if es_rect:
			var rot_y: float = float(zona.get("rot_y", 0.0))
			var cos_r: float = cos(rot_y)
			var sin_r: float = sin(rot_y)
			var lx: float = delta.x * cos_r - delta.y * sin_r
			var lz: float = delta.x * sin_r + delta.y * cos_r
			if absf(lx) <= rx and absf(lz) <= rz:
				return true
		else:
			var nx: float = delta.x / rx
			var nz: float = delta.y / rz
			if (nx * nx + nz * nz) <= 1.0:
				return true
	return false


func obtener_punto_en_isla_volcan_mas_cercana(pos_mundo: Vector3) -> Vector3:
	if _islas_volcan_transitables.is_empty():
		return Vector3.ZERO
	var p_xz: Vector2 = Vector2(pos_mundo.x, pos_mundo.z)
	var mejor_punto: Vector2 = Vector2.ZERO
	var mejor_dist_sq: float = INF

	for zona: Dictionary in _islas_volcan_transitables:
		var centro: Vector2 = zona.get("centro", Vector2.ZERO) as Vector2
		var ext: Vector2 = zona.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
		var es_rect: bool = bool(zona.get("es_rect", false))
		var margen_int: float = minf(1.2, minf(ext.x, ext.y) * 0.35)
		var rx: float = maxf(0.4, ext.x - margen_int)
		var rz: float = maxf(0.4, ext.y - margen_int)
		var candidato: Vector2 = centro

		if es_rect:
			var rot_y: float = float(zona.get("rot_y", 0.0))
			var cos_r: float = cos(rot_y)
			var sin_r: float = sin(rot_y)
			var delta: Vector2 = p_xz - centro
			var lx: float = clampf(delta.x * cos_r - delta.y * sin_r, -rx, rx)
			var lz: float = clampf(delta.x * sin_r + delta.y * cos_r, -rz, rz)
			candidato = centro + Vector2(lx * cos_r + lz * sin_r, -lx * sin_r + lz * cos_r)
		else:
			var delta_c: Vector2 = p_xz - centro
			var r_eff: float = minf(rx, rz)
			var len_c: float = delta_c.length()
			if len_c <= r_eff:
				candidato = p_xz
			else:
				candidato = centro + (delta_c / len_c) * r_eff

		var d_sq: float = p_xz.distance_squared_to(candidato)
		if d_sq < mejor_dist_sq:
			mejor_dist_sq = d_sq
			mejor_punto = candidato

	return Vector3(mejor_punto.x, 0.0, mejor_punto.y)


func _muestrear_punto_en_zona_volcan(zona: Dictionary, margen_borde: float) -> Vector2:
	var centro: Vector2 = zona.get("centro", Vector2.ZERO) as Vector2
	var ext: Vector2 = zona.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
	var es_rect: bool = bool(zona.get("es_rect", false))
	var rx: float = maxf(0.25, ext.x - margen_borde)
	var rz: float = maxf(0.25, ext.y - margen_borde)
	if es_rect:
		var lx: float = _rng.randf_range(-rx, rx)
		var lz: float = _rng.randf_range(-rz, rz)
		var rot_y: float = float(zona.get("rot_y", 0.0))
		var cos_r: float = cos(rot_y)
		var sin_r: float = sin(rot_y)
		return centro + Vector2(lx * cos_r + lz * sin_r, -lx * sin_r + lz * cos_r)
	var ang: float = _rng.randf_range(0.0, TAU)
	var rad_f: float = sqrt(_rng.randf())
	return centro + Vector2(cos(ang) * rx * rad_f, sin(ang) * rz * rad_f)


func obtener_punto_spawn_en_isla_cercana(pos_referencia: Vector3, dist_min: float = 14.0, dist_max: float = 28.0) -> Vector3:
	if _islas_volcan_transitables.is_empty():
		var ang_fb: float = _rng.randf_range(0.0, TAU)
		var dist_fb: float = _rng.randf_range(dist_min, dist_max)
		return Vector3(
			clampf(pos_referencia.x + cos(ang_fb) * dist_fb, -46.0, 46.0),
			0.2,
			clampf(pos_referencia.z + sin(ang_fb) * dist_fb, -46.0, 46.0)
		)

	var ref_xz: Vector2 = Vector2(pos_referencia.x, pos_referencia.z)
	var limite_max: float = 48.0

	# Paso 1: buscar sobre islas registradas dentro del anillo [dist_min, dist_max] evitando zonas ocupadas
	for intento: int in range(120):
		var zona: Dictionary = _islas_volcan_transitables[_rng.randi_range(0, _islas_volcan_transitables.size() - 1)]
		var ext: Vector2 = zona.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
		if ext.x <= 1.8 or ext.y <= 1.8:
			continue
		var cand_xz: Vector2 = _muestrear_punto_en_zona_volcan(zona, 1.3)
		if absf(cand_xz.x) > limite_max or absf(cand_xz.y) > limite_max:
			continue
		var dist_ref: float = cand_xz.distance_to(ref_xz)
		if dist_ref < dist_min or dist_ref > dist_max:
			continue
		if not es_punto_en_roca_seca_volcan(cand_xz, 1.1):
			continue
		if intento < 80 and not _punto_libre_en_mapa(cand_xz, 1.0):
			continue
		return Vector3(cand_xz.x, 0.2, cand_xz.y)

	# Paso 2: elegir el punto seco más próximo fuera de 8.0 m del jugador
	var mejor_xz: Vector2 = Vector2.ZERO
	var mejor_dist: float = INF
	for zona_fb: Dictionary in _islas_volcan_transitables:
		var centro_fb: Vector2 = zona_fb.get("centro", Vector2.ZERO) as Vector2
		var ext_fb: Vector2 = zona_fb.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
		if ext_fb.x <= 1.8 or ext_fb.y <= 1.8:
			continue
		var muestras_z: Array[Vector2] = [centro_fb]
		for _m: int in range(4):
			muestras_z.append(_muestrear_punto_en_zona_volcan(zona_fb, 1.2))
		for p_m: Vector2 in muestras_z:
			if absf(p_m.x) > limite_max or absf(p_m.y) > limite_max:
				continue
			var d_m: float = p_m.distance_to(ref_xz)
			if d_m < 8.0:
				continue
			if not es_punto_en_roca_seca_volcan(p_m, 0.9):
				continue
			if d_m < mejor_dist:
				mejor_dist = d_m
				mejor_xz = p_m

	if mejor_dist < INF:
		return Vector3(mejor_xz.x, 0.2, mejor_xz.y)

	var punto_isla: Vector3 = obtener_punto_en_isla_volcan_mas_cercana(pos_referencia + Vector3(16.0, 0.0, 0.0))
	return Vector3(punto_isla.x, 0.2, punto_isla.z)


func obtener_punto_aleatorio_transitable(distancia_minima_centro: float = 7.5) -> Vector3:
	var margen_seguridad: float = 6.0
	var limite_max: float = (TAMANO_TOTAL_MAPA * 0.5) - margen_seguridad

	if bioma_mapa == "Volcan" and not _islas_volcan_transitables.is_empty():
		for intento_v: int in range(140):
			var zona_v: Dictionary = _islas_volcan_transitables[_rng.randi_range(0, _islas_volcan_transitables.size() - 1)]
			var ext_v: Vector2 = zona_v.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
			if ext_v.x <= 2.2 or ext_v.y <= 2.2:
				continue
			var cand_v: Vector2 = _muestrear_punto_en_zona_volcan(zona_v, 1.5)
			if absf(cand_v.x) > limite_max or absf(cand_v.y) > limite_max:
				continue
			if cand_v.length() < distancia_minima_centro:
				continue
			if not es_punto_en_roca_seca_volcan(cand_v, 1.4):
				continue
			if intento_v < 90 and not _punto_libre_en_mapa(cand_v, 1.0):
				continue
			return Vector3(cand_v.x, 0.0, cand_v.y)

		# Respaldo determinista sobre centro de isla exterior seca
		for zona_res: Dictionary in _islas_volcan_transitables:
			var c_res: Vector2 = zona_res.get("centro", Vector2.ZERO) as Vector2
			if c_res.length() >= distancia_minima_centro and es_punto_en_roca_seca_volcan(c_res, 1.4):
				return Vector3(c_res.x, 0.0, c_res.y)
		return Vector3(0.0, 0.0, minf(10.0, maxf(distancia_minima_centro, 8.0)))

	for _intento: int in range(25):
		var px: float = _rng.randf_range(-limite_max, limite_max)
		var pz: float = _rng.randf_range(-limite_max, limite_max)
		var dist_centro: float = Vector2(px, pz).length()

		if dist_centro < distancia_minima_centro:
			var dir: Vector2 = Vector2(px, pz).normalized()
			if dir == Vector2.ZERO:
				dir = Vector2.UP.rotated(_rng.randf() * TAU)
			px = dir.x * (distancia_minima_centro + _rng.randf_range(1.0, 4.0))
			pz = dir.y * (distancia_minima_centro + _rng.randf_range(1.0, 4.0))

		px = clampf(px, -limite_max, limite_max)
		pz = clampf(pz, -limite_max, limite_max)
		return Vector3(px, 0.0, pz)

	return Vector3(_rng.randf_range(-20.0, 20.0), 0.0, _rng.randf_range(-20.0, 20.0))


func obtener_puntos_spawn_enemigos() -> Array[Vector3]:
	return puntos_spawn_enemigos


func obtener_puntos_geiseres_volcan() -> Array[Vector3]:
	return puntos_geiseres_volcan


func obtener_presets_activos() -> Array[String]:
	return presets_activos


func get_presets_activos() -> Array[String]:
	return presets_activos


func _limpiar_mapa_existente() -> void:
	presets_activos.clear()
	puntos_spawn_enemigos.clear()
	puntos_geiseres_volcan.clear()
	datos_celdas.clear()
	_zonas_ocupadas.clear()
	_islas_volcan_transitables.clear()

	for hijo: Node in get_children():
		remove_child(hijo)
		hijo.queue_free()


func obtener_zonas_ocupadas() -> Array[Dictionary]:
	return _zonas_ocupadas


func _registrar_zona_ocupada(pos_global_xz: Vector2, radio: float, tipo: String = "estructura") -> void:
	_zonas_ocupadas.append({
		"x": pos_global_xz.x,
		"z": pos_global_xz.y,
		"radio": radio,
		"tipo": tipo,
	})


func _registrar_corredor_ocupado(inicio_xz: Vector2, fin_xz: Vector2, ancho_medio: float, tipo: String = "corredor") -> void:
	_zonas_ocupadas.append({
		"x1": inicio_xz.x,
		"z1": inicio_xz.y,
		"x2": fin_xz.x,
		"z2": fin_xz.y,
		"ancho": ancho_medio,
		"tipo": tipo,
	})


func _punto_libre_en_mapa(pos_global_xz: Vector2, radio_prop: float, margen_extra: float = 0.5) -> bool:
	for zona: Dictionary in _zonas_ocupadas:
		if zona.has("x1") and zona.has("z1") and zona.has("x2") and zona.has("z2"):
			var p: Vector2 = pos_global_xz
			var a: Vector2 = Vector2(float(zona["x1"]), float(zona["z1"]))
			var b: Vector2 = Vector2(float(zona["x2"]), float(zona["z2"]))
			var ab: Vector2 = b - a
			var ab_len_sq: float = ab.length_squared()
			var dist: float = 0.0
			if ab_len_sq <= 0.0001:
				dist = p.distance_to(a)
			else:
				var t: float = clampf((p - a).dot(ab) / ab_len_sq, 0.0, 1.0)
				var proj: Vector2 = a + ab * t
				dist = p.distance_to(proj)
			var ancho_z: float = float(zona.get("ancho", 2.0))
			if dist < (ancho_z + radio_prop + margen_extra):
				return false
		elif zona.has("x") and zona.has("z"):
			var z_pos: Vector2 = Vector2(float(zona["x"]), float(zona["z"]))
			var dist_centro: float = pos_global_xz.distance_to(z_pos)
			var radio_z: float = float(zona.get("radio", 2.0))
			if dist_centro < (radio_z + radio_prop + margen_extra):
				return false
	return true


func _crear_materiales_bioma(bioma: String) -> void:
	_materiales_bioma.clear()

	var mat_suelo: StandardMaterial3D = StandardMaterial3D.new()
	mat_suelo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_suelo.roughness = 0.90

	var mat_camino: StandardMaterial3D = StandardMaterial3D.new()
	mat_camino.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_camino.roughness = 0.85

	var mat_roca: StandardMaterial3D = StandardMaterial3D.new()
	mat_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_roca.roughness = 0.88

	var mat_roca_oscura: StandardMaterial3D = StandardMaterial3D.new()
	mat_roca_oscura.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_roca_oscura.roughness = 0.92

	var mat_musgo: StandardMaterial3D = StandardMaterial3D.new()
	mat_musgo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_musgo.roughness = 0.92
	mat_musgo.albedo_color = Color(0.13, 0.27, 0.12, 1.0)

	var mat_tierra: StandardMaterial3D = StandardMaterial3D.new()
	mat_tierra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_tierra.roughness = 0.95
	mat_tierra.albedo_color = Color(0.28, 0.21, 0.14, 1.0)

	var mat_madera: StandardMaterial3D = StandardMaterial3D.new()
	mat_madera.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_madera.roughness = 0.86
	mat_madera.albedo_color = Color(0.36, 0.23, 0.13, 1.0)

	var mats_hojas: Array[Material] = []
	var mat_savia: StandardMaterial3D = StandardMaterial3D.new()
	mat_savia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_savia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_savia.albedo_color = Color(0.96, 0.72, 0.16, 1.0)

	var mat_hongo_rojo: StandardMaterial3D = StandardMaterial3D.new()
	mat_hongo_rojo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_hongo_rojo.albedo_color = Color(0.82, 0.18, 0.16, 1.0)

	var mat_hongo_blanco: StandardMaterial3D = StandardMaterial3D.new()
	mat_hongo_blanco.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_hongo_blanco.albedo_color = Color(0.95, 0.95, 0.92, 1.0)

	var mat_agua: StandardMaterial3D = StandardMaterial3D.new()
	mat_agua.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_agua.albedo_color = Color(0.18, 0.58, 0.82, 0.82)
	mat_agua.roughness = 0.25

	var mat_luz_calida: StandardMaterial3D = StandardMaterial3D.new()
	mat_luz_calida.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_luz_calida.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_luz_calida.albedo_color = Color(1.0, 0.88, 0.32, 1.0)

	var mat_fuego: StandardMaterial3D = StandardMaterial3D.new()
	mat_fuego.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_fuego.albedo_color = Color(1.0, 0.46, 0.12, 1.0)

	var mat_runa_azul: StandardMaterial3D = StandardMaterial3D.new()
	mat_runa_azul.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_runa_azul.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_runa_azul.albedo_color = Color(0.25, 0.82, 1.0, 1.0)

	var mat_seta_brillo: StandardMaterial3D = StandardMaterial3D.new()
	mat_seta_brillo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_seta_brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_seta_brillo.albedo_color = Color(0.20, 0.88, 0.72, 1.0)

	var mat_flor: StandardMaterial3D = StandardMaterial3D.new()
	mat_flor.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_flor.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flor.albedo_color = Color(0.95, 0.82, 0.25, 1.0)

	var mat_hielo_glaciar: StandardMaterial3D = StandardMaterial3D.new()
	mat_hielo_glaciar.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_hielo_glaciar.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_hielo_glaciar.albedo_color = Color(0.45, 0.78, 0.96, 0.92)
	mat_hielo_glaciar.roughness = 0.15

	var mat_cristal_mineral: StandardMaterial3D = StandardMaterial3D.new()
	mat_cristal_mineral.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_cristal_mineral.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_cristal_mineral.albedo_color = Color(0.32, 0.96, 0.88, 1.0)

	var mat_pino_frio: StandardMaterial3D = StandardMaterial3D.new()
	mat_pino_frio.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_pino_frio.albedo_color = Color(0.16, 0.34, 0.32, 1.0)
	mat_pino_frio.roughness = 0.88

	var mat_copa_nieve: StandardMaterial3D = StandardMaterial3D.new()
	mat_copa_nieve.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_copa_nieve.albedo_color = Color(0.88, 0.93, 0.98, 1.0)
	mat_copa_nieve.roughness = 0.90

	var mat_obsidiana: StandardMaterial3D = StandardMaterial3D.new()
	mat_obsidiana.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_obsidiana.albedo_color = Color(0.10, 0.08, 0.13, 1.0)
	mat_obsidiana.roughness = 0.25
	mat_obsidiana.metallic = 0.35

	var mat_lava: StandardMaterial3D = StandardMaterial3D.new()
	mat_lava.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_lava.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_lava.albedo_color = Color(1.0, 0.34, 0.05, 1.0)

	var mat_veta_lava: StandardMaterial3D = StandardMaterial3D.new()
	mat_veta_lava.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_veta_lava.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_veta_lava.albedo_color = Color(1.0, 0.72, 0.14, 1.0)

	var mat_hueso_volcan: StandardMaterial3D = StandardMaterial3D.new()
	mat_hueso_volcan.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_hueso_volcan.albedo_color = Color(0.82, 0.78, 0.70, 1.0)
	mat_hueso_volcan.roughness = 0.85

	match bioma:
		"Montanas":
			var perfil_m: Dictionary = _datos_ambiente_montana if not _datos_ambiente_montana.is_empty() else AMBIENTES_MONTANA[0]
			mat_suelo.albedo_color = perfil_m.get("suelo", Color(0.84, 0.91, 0.98, 1.0)) as Color
			mat_camino.albedo_color = perfil_m.get("camino", Color(0.46, 0.53, 0.62, 1.0)) as Color
			mat_roca.albedo_color = perfil_m.get("roca", Color(0.32, 0.37, 0.46, 1.0)) as Color
			mat_roca_oscura.albedo_color = perfil_m.get("roca_oscura", Color(0.21, 0.25, 0.34, 1.0)) as Color
			mat_copa_nieve.albedo_color = perfil_m.get("copa_nieve", Color(0.92, 0.96, 1.0, 1.0)) as Color
			mat_musgo.albedo_color = mat_copa_nieve.albedo_color
			mat_tierra.albedo_color = mat_roca.albedo_color
			mat_madera.albedo_color = perfil_m.get("madera", Color(0.38, 0.26, 0.16, 1.0)) as Color
			mat_pino_frio.albedo_color = perfil_m.get("pino_frio", Color(0.15, 0.36, 0.34, 1.0)) as Color
			mat_hielo_glaciar.albedo_color = perfil_m.get("hielo_glaciar", Color(0.36, 0.78, 0.98, 0.90)) as Color
			mat_cristal_mineral.albedo_color = perfil_m.get("cristal_mineral", Color(0.28, 0.94, 1.0, 1.0)) as Color
			mat_runa_azul.albedo_color = perfil_m.get("runa_azul", Color(0.24, 0.88, 1.0, 1.0)) as Color
			mat_agua = mat_hielo_glaciar
			var col_pino_base: Color = mat_pino_frio.albedo_color
			var tonos_m: Array[Color] = [
				col_pino_base,
				col_pino_base.lightened(0.08),
				mat_copa_nieve.albedo_color,
			]
			for c: Color in tonos_m:
				var mh: StandardMaterial3D = StandardMaterial3D.new()
				mh.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				mh.albedo_color = c
				mh.roughness = 0.90
				mats_hojas.append(mh)
		"Volcan":
			var perfil_v: Dictionary = _datos_ambiente_volcan if not _datos_ambiente_volcan.is_empty() else AMBIENTES_VOLCAN[0]
			mat_suelo.albedo_color = perfil_v.get("suelo", Color(0.14, 0.12, 0.13, 1.0)) as Color
			mat_camino.albedo_color = perfil_v.get("camino", Color(0.22, 0.15, 0.13, 1.0)) as Color
			mat_roca.albedo_color = perfil_v.get("roca", Color(0.24, 0.16, 0.14, 1.0)) as Color
			mat_roca_oscura.albedo_color = perfil_v.get("roca_oscura", Color(0.11, 0.09, 0.10, 1.0)) as Color
			mat_obsidiana.albedo_color = perfil_v.get("obsidiana", Color(0.09, 0.08, 0.11, 1.0)) as Color
			mat_lava.albedo_color = perfil_v.get("lava", Color(1.0, 0.44, 0.06, 1.0)) as Color
			mat_veta_lava.albedo_color = perfil_v.get("veta_lava", Color(1.0, 0.84, 0.18, 1.0)) as Color
			mat_hueso_volcan.albedo_color = perfil_v.get("hueso_volcan", Color(0.84, 0.78, 0.68, 1.0)) as Color
			mat_musgo.albedo_color = mat_roca.albedo_color
			mat_tierra.albedo_color = mat_roca_oscura.albedo_color
			mat_agua = mat_lava
			var tonos_v: Array[Color] = [
				mat_suelo.albedo_color,
				mat_roca.albedo_color,
				mat_obsidiana.albedo_color,
			]
			for c: Color in tonos_v:
				var mh: StandardMaterial3D = StandardMaterial3D.new()
				mh.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				mh.albedo_color = c
				mh.roughness = 0.90
				mats_hojas.append(mh)
		_:
			# Bosque con perfil cromático/atmosférico determinista (AMBIENTES_BOSQUE)
			var perfil_b: Dictionary = _datos_ambiente_bosque if not _datos_ambiente_bosque.is_empty() else AMBIENTES_BOSQUE[0]
			mat_suelo.albedo_color = perfil_b.get("suelo", Color(0.18, 0.38, 0.16, 1.0)) as Color
			mat_camino.albedo_color = perfil_b.get("camino", Color(0.49, 0.41, 0.30, 1.0)) as Color
			mat_roca.albedo_color = perfil_b.get("roca", Color(0.42, 0.44, 0.41, 1.0)) as Color
			mat_roca_oscura.albedo_color = perfil_b.get("roca_oscura", Color(0.28, 0.31, 0.29, 1.0)) as Color
			mat_musgo.albedo_color = perfil_b.get("musgo", Color(0.14, 0.31, 0.13, 1.0)) as Color
			mat_madera.albedo_color = perfil_b.get("madera", Color(0.38, 0.24, 0.13, 1.0)) as Color
			mat_agua.albedo_color = perfil_b.get("agua", Color(0.18, 0.58, 0.82, 0.82)) as Color
			mat_flor.albedo_color = perfil_b.get("flor", Color(0.98, 0.85, 0.26, 1.0)) as Color
			mat_seta_brillo.albedo_color = perfil_b.get("seta_brillo", Color(0.22, 0.88, 0.74, 1.0)) as Color
			var tonos_raw: Variant = perfil_b.get("hojas", [])
			var tonos_b: Array = tonos_raw as Array if tonos_raw is Array else []
			if tonos_b.is_empty():
				tonos_b = [Color(0.15, 0.42, 0.17, 1.0), Color(0.20, 0.50, 0.20, 1.0), Color(0.11, 0.32, 0.14, 1.0)]
			for c_var: Variant in tonos_b:
				var mh: StandardMaterial3D = StandardMaterial3D.new()
				mh.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				mh.albedo_color = c_var as Color
				mh.roughness = 0.90
				mats_hojas.append(mh)

	var mat_pantano: StandardMaterial3D = StandardMaterial3D.new()
	mat_pantano.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_pantano.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_pantano.albedo_color = Color(0.14, 0.36, 0.24, 0.86)
	mat_pantano.roughness = 0.35

	var mat_nenufar: StandardMaterial3D = StandardMaterial3D.new()
	mat_nenufar.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_nenufar.albedo_color = Color(0.18, 0.49, 0.21, 1.0)
	mat_nenufar.roughness = 0.85

	var mat_cuero_tienda: StandardMaterial3D = StandardMaterial3D.new()
	mat_cuero_tienda.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_cuero_tienda.albedo_color = Color(0.54, 0.34, 0.20, 1.0)
	mat_cuero_tienda.roughness = 0.92

	var mat_espuma: StandardMaterial3D = StandardMaterial3D.new()
	mat_espuma.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_espuma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_espuma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_espuma.albedo_color = Color(0.88, 0.96, 1.0, 0.86)

	var mat_bronce_enano: StandardMaterial3D = StandardMaterial3D.new()
	mat_bronce_enano.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_bronce_enano.albedo_color = Color(0.76, 0.56, 0.24, 1.0)
	mat_bronce_enano.roughness = 0.38
	mat_bronce_enano.metallic = 0.72

	var mat_hierro_enano: StandardMaterial3D = StandardMaterial3D.new()
	mat_hierro_enano.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_hierro_enano.albedo_color = Color(0.30, 0.34, 0.40, 1.0)
	mat_hierro_enano.roughness = 0.45
	mat_hierro_enano.metallic = 0.68

	_materiales_bioma["suelo"] = mat_suelo
	_materiales_bioma["camino"] = mat_camino
	_materiales_bioma["roca"] = mat_roca
	_materiales_bioma["roca_oscura"] = mat_roca_oscura
	_materiales_bioma["musgo"] = mat_musgo
	_materiales_bioma["tierra"] = mat_tierra
	_materiales_bioma["madera"] = mat_madera
	_materiales_bioma["mats_hojas"] = mats_hojas
	_materiales_bioma["savia"] = mat_savia
	_materiales_bioma["hongo_rojo"] = mat_hongo_rojo
	_materiales_bioma["hongo_blanco"] = mat_hongo_blanco
	_materiales_bioma["agua"] = mat_agua
	_materiales_bioma["pantano"] = mat_pantano
	_materiales_bioma["nenufar"] = mat_nenufar
	_materiales_bioma["cuero_tienda"] = mat_cuero_tienda
	_materiales_bioma["espuma"] = mat_espuma
	_materiales_bioma["bronce_enano"] = mat_bronce_enano
	_materiales_bioma["hierro_enano"] = mat_hierro_enano
	_materiales_bioma["luz_calida"] = mat_luz_calida
	_materiales_bioma["fuego"] = mat_fuego
	_materiales_bioma["runa_azul"] = mat_runa_azul
	_materiales_bioma["seta_brillo"] = mat_seta_brillo
	_materiales_bioma["flor"] = mat_flor
	_materiales_bioma["hielo_glaciar"] = mat_hielo_glaciar
	_materiales_bioma["cristal_mineral"] = mat_cristal_mineral
	_materiales_bioma["pino_frio"] = mat_pino_frio
	_materiales_bioma["copa_nieve"] = mat_copa_nieve
	_materiales_bioma["obsidiana"] = mat_obsidiana
	_materiales_bioma["lava"] = mat_lava
	_materiales_bioma["veta_lava"] = mat_veta_lava
	_materiales_bioma["hueso_volcan"] = mat_hueso_volcan


func es_preset_dependiente_de_pared(preset_id: String) -> bool:
	for bioma_k: String in PRESETS_PARED_BORDE.keys():
		var lista: Array = PRESETS_PARED_BORDE[bioma_k]
		if preset_id in lista:
			return true
	return false


func _seleccionar_presets_bioma(bioma: String) -> void:
	var lista_paredes: Array = PRESETS_PARED_BORDE.get(bioma, PRESETS_PARED_BORDE["Bosque"]).duplicate()
	var lista_interiores: Array = PRESETS_INTERIORES.get(bioma, PRESETS_INTERIORES["Bosque"]).duplicate()

	# Barajado determinista usando _rng
	for i: int in range(lista_paredes.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp_p: String = lista_paredes[i]
		lista_paredes[i] = lista_paredes[j]
		lista_paredes[j] = tmp_p

	for i: int in range(lista_interiores.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp_i: String = lista_interiores[i]
		lista_interiores[i] = lista_interiores[j]
		lista_interiores[j] = tmp_i

	presets_activos.clear()
	# Seleccionar hasta 2 de pared
	var cant_pared: int = mini(2, lista_paredes.size())
	for idx_p: int in range(cant_pared):
		presets_activos.append(lista_paredes[idx_p])

	# Y completar con interiores hasta tener 8 presets para las 8 celdas exteriores
	var cant_interiores: int = mini(8 - presets_activos.size(), lista_interiores.size())
	for idx_in: int in range(cant_interiores):
		presets_activos.append(lista_interiores[idx_in])


func _calcular_rotacion_logica_celda(col: int, fila: int, es_preset_pared: bool) -> float:
	if es_preset_pared:
		if fila == -1:
			return 0.0
		elif fila == 1:
			return PI
		elif col == -1:
			return PI * 0.5
		elif col == 1:
			return -PI * 0.5
		return 0.0
	else:
		var rotaciones_posibles: Array[float] = [0.0, deg_to_rad(90.0), deg_to_rad(180.0), deg_to_rad(270.0)]
		return rotaciones_posibles[_rng.randi() % rotaciones_posibles.size()]


func _construir_suelo_y_caminos() -> void:
	if bioma_mapa == "Volcan":
		_construir_suelo_y_lava_volcan()
	else:
		_construir_suelo_y_caminos_estandar()


func _construir_suelo_y_caminos_estandar() -> void:
	var estatico_suelo: StaticBody3D = StaticBody3D.new()
	estatico_suelo.name = "FloorStaticBody"
	estatico_suelo.collision_layer = 1
	estatico_suelo.collision_mask = 0
	_contenedor_terreno.add_child(estatico_suelo)

	var col_suelo: CollisionShape3D = CollisionShape3D.new()
	col_suelo.name = "FloorCollision"
	var caja_col: BoxShape3D = BoxShape3D.new()
	caja_col.size = Vector3(TAMANO_TOTAL_MAPA, 1.0, TAMANO_TOTAL_MAPA)
	col_suelo.shape = caja_col
	col_suelo.position = Vector3(0.0, -0.5, 0.0)
	estatico_suelo.add_child(col_suelo)

	var mat_suelo: Material = _materiales_bioma["suelo"]
	var malla_suelo: MeshInstance3D = MeshInstance3D.new()
	malla_suelo.name = "FloorMesh"
	var caja_malla: BoxMesh = BoxMesh.new()
	caja_malla.size = Vector3(TAMANO_TOTAL_MAPA, 1.0, TAMANO_TOTAL_MAPA)
	caja_malla.material = mat_suelo
	malla_suelo.mesh = caja_malla
	malla_suelo.position = Vector3(0.0, -0.5, 0.0)
	estatico_suelo.add_child(malla_suelo)

	var mat_camino: Material = _materiales_bioma["camino"]
	var plaza_centro: MeshInstance3D = MeshInstance3D.new()
	plaza_centro.name = "CentralPlazaPaving"
	var caja_plaza: BoxMesh = BoxMesh.new()
	caja_plaza.size = Vector3(14.0, 0.03, 14.0)
	var mat_plaza: StandardMaterial3D = StandardMaterial3D.new()
	mat_plaza.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_plaza.roughness = 0.70
	mat_plaza.albedo_color = (mat_camino as StandardMaterial3D).albedo_color.lightened(0.12)
	caja_plaza.material = mat_plaza
	plaza_centro.mesh = caja_plaza
	plaza_centro.position = Vector3(0.0, 0.015, 0.0)
	_contenedor_caminos.add_child(plaza_centro)
	_registrar_zona_ocupada(Vector2.ZERO, 14.5, "plaza_central")


func _crear_material_mar_lava_volcan() -> ShaderMaterial:
	var perfil_v: Dictionary = _datos_ambiente_volcan if not _datos_ambiente_volcan.is_empty() else AMBIENTES_VOLCAN[0]
	var col_lava: Color = perfil_v.get("lava", Color(1.0, 0.44, 0.06, 1.0)) as Color
	var col_veta: Color = perfil_v.get("veta_lava", Color(1.0, 0.84, 0.18, 1.0)) as Color
	var col_costra: Color = perfil_v.get("lava_costra", Color(0.15, 0.06, 0.04, 1.0)) as Color
	var escala_c: float = float(perfil_v.get("escala_costra", 0.46))

	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;

uniform vec3 color_lava_brillo = vec3(1.0, 0.44, 0.06);
uniform vec3 color_veta_caliente = vec3(1.0, 0.84, 0.18);
uniform vec3 color_costra_oscura = vec3(0.15, 0.06, 0.04);
uniform float umbral_costra = 0.46;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float onda_magma(vec2 p, float t) {
	float a = sin(p.x * 0.24 + t * 0.55) * cos(p.y * 0.22 - t * 0.42);
	float b = sin((p.x * 0.16 - p.y * 0.19) + t * 0.35);
	float c = cos((p.x * 0.38 + p.y * 0.31) - t * 0.68);
	return (a * 0.45 + b * 0.35 + c * 0.20);
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float t = TIME * 0.85;
	vec2 flujo = p + vec2(sin(p.y * 0.11 + t * 0.45) * 2.1, cos(p.x * 0.11 - t * 0.40) * 2.1);

	float m1 = onda_magma(flujo, t);
	float m2 = onda_magma(flujo * 1.85 + vec2(3.7, -2.4), -t * 0.72);
	float celda = sin(flujo.x * 0.46 + m1 * 2.2) * cos(flujo.y * 0.46 + m2 * 2.2);

	float mascara_costra = smoothstep(umbral_costra - 0.16, umbral_costra + 0.14, celda * 0.5 + 0.5 + m1 * 0.22);
	float grieta_caliente = smoothstep(0.62, 0.92, abs(m1 - m2) + (1.0 - mascara_costra) * 0.45);
	float pulso = 0.90 + 0.10 * sin(t * 2.2 + m1 * 4.0);

	vec3 col_magma = mix(color_lava_brillo, color_veta_caliente, grieta_caliente) * pulso;
	vec3 col_final = mix(col_magma, color_costra_oscura, mascara_costra * 0.84);
	ALBEDO = clamp(col_final, vec3(0.0), vec3(1.0));
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("color_lava_brillo", Vector3(col_lava.r, col_lava.g, col_lava.b))
	mat.set_shader_parameter("color_veta_caliente", Vector3(col_veta.r, col_veta.g, col_veta.b))
	mat.set_shader_parameter("color_costra_oscura", Vector3(col_costra.r, col_costra.g, col_costra.b))
	mat.set_shader_parameter("umbral_costra", escala_c)
	return mat


func _construir_suelo_y_lava_volcan() -> void:
	# 1. Mar continuo de lava incandescente ocupando toda la caldera (136 m x 136 m en y = -0.45 m)
	# Shader spatial OpenGL 3.3 (render_mode unshaded, sin hint_depth_texture). SIN FloorStaticBody en y = 0.0.
	var mar_lava: MeshInstance3D = MeshInstance3D.new()
	mar_lava.name = "VolcanoUndergroundLavaSea"
	mar_lava.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mar_lava.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var plano_lava: PlaneMesh = PlaneMesh.new()
	plano_lava.size = Vector2(136.0, 136.0)
	plano_lava.subdivide_width = 1
	plano_lava.subdivide_depth = 1
	var mat_shader_lava: ShaderMaterial = _crear_material_mar_lava_volcan()
	plano_lava.material = mat_shader_lava
	mar_lava.mesh = plano_lava
	mar_lava.material_override = mat_shader_lava
	mar_lava.position = Vector3(0.0, -0.45, 0.0)
	_contenedor_terreno.add_child(mar_lava)

	# Corrientes magmáticas complementarias sobre el mar de lava (conserva VolcanoLavaVeinsGrid)
	var vetas_grid: Node3D = Node3D.new()
	vetas_grid.name = "VolcanoLavaVeinsGrid"
	_contenedor_terreno.add_child(vetas_grid)

	var mat_veta_mar: Material = _materiales_bioma["veta_lava"]
	var mat_lava_mar: Material = _materiales_bioma["lava"]
	for idx_v: int in range(12):
		var ang_v: float = float(idx_v) * (TAU / 12.0) + 0.25
		var rad_v: float = 19.5 + float(idx_v % 3) * 11.0
		var veta_m: MeshInstance3D = MeshInstance3D.new()
		veta_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cyl_v: CylinderMesh = CylinderMesh.new()
		cyl_v.radial_segments = 8
		cyl_v.top_radius = 2.6 + float(idx_v % 3) * 0.9
		cyl_v.bottom_radius = cyl_v.top_radius * 1.04
		cyl_v.height = 0.02
		cyl_v.material = mat_veta_mar if (idx_v % 2 == 0) else mat_lava_mar
		veta_m.mesh = cyl_v
		veta_m.position = Vector3(cos(ang_v) * rad_v, -0.435, sin(ang_v) * rad_v)
		vetas_grid.add_child(veta_m)

	# 2. Piso físico invisible de seguridad en y = -0.48 m (superficie superior en -0.48 m, grupos lava_hazard / lava_hazards)
	var estatico_lava: StaticBody3D = StaticBody3D.new()
	estatico_lava.name = "VolcanoLavaHazardFloor"
	estatico_lava.add_to_group(&"lava_hazards")
	estatico_lava.add_to_group(&"lava_hazard")
	estatico_lava.collision_layer = 1
	estatico_lava.collision_mask = 0
	var col_lava: CollisionShape3D = CollisionShape3D.new()
	var caja_col_l: BoxShape3D = BoxShape3D.new()
	caja_col_l.size = Vector3(136.0, 0.30, 136.0)
	col_lava.shape = caja_col_l
	col_lava.position = Vector3(0.0, -0.63, 0.0)
	estatico_lava.add_child(col_lava)
	_contenedor_terreno.add_child(estatico_lava)

	# 4 sensores Area3D sobre los cuadrantes abiertos de lava para contacto y detección de lava_hazards
	var pos_cuadrantes_lava: Array[Vector3] = [
		Vector3(-18.5, -0.50, -18.5),
		Vector3(18.5, -0.50, -18.5),
		Vector3(-18.5, -0.50, 18.5),
		Vector3(18.5, -0.50, 18.5),
	]
	for idx_q: int in range(pos_cuadrantes_lava.size()):
		var area_q: Area3D = Area3D.new()
		area_q.name = "VolcanoOpenLavaZone_%d" % idx_q
		area_q.collision_layer = 0
		area_q.collision_mask = 2
		area_q.monitoring = true
		area_q.monitorable = false
		area_q.position = pos_cuadrantes_lava[idx_q]
		area_q.add_to_group(&"lava_hazards")
		area_q.add_to_group(&"lava_hazard")
		var col_q: CollisionShape3D = CollisionShape3D.new()
		var box_q: BoxShape3D = BoxShape3D.new()
		box_q.size = Vector3(14.0, 0.60, 14.0)
		col_q.shape = box_q
		area_q.add_child(col_q)
		_contenedor_terreno.add_child(area_q)

	# 3. Isla Central de Caldera (0, 0): plataforma dodecagonal facetada (radio = 13.5 m, tope y = 0.0 m, falda hasta y = -1.4 m)
	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var radio_central: float = 13.5

	var cuerpo_isla_centro: StaticBody3D = StaticBody3D.new()
	cuerpo_isla_centro.name = "CentralVolcanoBasaltIsland"
	cuerpo_isla_centro.collision_layer = 1
	cuerpo_isla_centro.collision_mask = 0
	_contenedor_terreno.add_child(cuerpo_isla_centro)

	var col_isla_c: CollisionShape3D = CollisionShape3D.new()
	var cyl_shape_c: CylinderShape3D = CylinderShape3D.new()
	cyl_shape_c.radius = radio_central
	cyl_shape_c.height = 1.4
	col_isla_c.shape = cyl_shape_c
	col_isla_c.position = Vector3(0.0, -0.70, 0.0)
	cuerpo_isla_centro.add_child(col_isla_c)

	# Tapa superior plana exacta en y = 0.0 m con falda biselada cayendo hasta y = -1.4 m
	var malla_isla_c: MeshInstance3D = MeshInstance3D.new()
	malla_isla_c.name = "CentralIslandTopDeck"
	var cyl_mesh_c: CylinderMesh = CylinderMesh.new()
	cyl_mesh_c.radial_segments = 12
	cyl_mesh_c.top_radius = radio_central
	cyl_mesh_c.bottom_radius = radio_central + 1.55
	cyl_mesh_c.height = 1.4
	cyl_mesh_c.material = mat_basalto
	malla_isla_c.mesh = cyl_mesh_c
	malla_isla_c.position = Vector3(0.0, -0.70, 0.0)
	cuerpo_isla_centro.add_child(malla_isla_c)

	# Contrafuertes biselados de basalto y vetas magmáticas en el borde del acantilado central (bajo y = -0.04 m)
	var malla_contrafuerte_c: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(4.2, 2.2, 2.9, 1.4, 1.32, -0.35)
	var malla_grieta_borde: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.42, 0.35, 0.22, 0.24, 1.05, -0.10)
	for idx_cf: int in range(12):
		var ang_cf: float = float(idx_cf) * (TAU / 12.0) + 0.12
		var pos_cf: Vector3 = Vector3(cos(ang_cf) * (radio_central + 0.35), -0.72, sin(ang_cf) * (radio_central + 0.35))
		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_isla_centro,
			"CentralCliffButtress_%d" % idx_cf,
			malla_contrafuerte_c,
			pos_cf,
			Vector3(0.0, -rad_to_deg(ang_cf) + 90.0, 0.0),
			mat_roca_osc if (idx_cf % 2 == 0) else mat_obsidiana
		)
		if idx_cf % 2 == 0:
			var pos_gr: Vector3 = Vector3(cos(ang_cf) * (radio_central + 0.85), -0.62, sin(ang_cf) * (radio_central + 0.85))
			LowPolyModelFactory.agregar_malla_custom(
				cuerpo_isla_centro,
				"CentralCliffMagmaVein_%d" % idx_cf,
				malla_grieta_borde,
				pos_gr,
				Vector3(0.0, -rad_to_deg(ang_cf) + 90.0, 0.0),
				mat_veta_mar if (idx_cf % 4 == 0) else mat_lava_mar
			)

	_registrar_isla_volcan_transitable(Vector2.ZERO, Vector2(radio_central, radio_central), false, 0.0)
	_registrar_zona_ocupada(Vector2.ZERO, 9.6, "plaza_central_volcan")


func _construir_sendero_celda(padre_celda: Node3D, tipo: int, _preset_id: String) -> void:
	if bioma_mapa == "Volcan":
		return
	var mat_camino: Material = _materiales_bioma["camino"]
	match tipo:
		0:
			# Anillo orgánico de 10 losas de piedra planas (sin TorusMesh)
			var cont_anillo: Node3D = Node3D.new()
			cont_anillo.name = "CellPath_Ring"
			padre_celda.add_child(cont_anillo)
			for idx_r: int in range(10):
				var ang: float = float(idx_r) * (TAU / 10.0)
				var pos_losa: Vector3 = Vector3(cos(ang) * 7.4, 0.008, sin(ang) * 7.4)
				var losa: MeshInstance3D = MeshInstance3D.new()
				var cyl_r: CylinderMesh = CylinderMesh.new()
				cyl_r.radial_segments = 8
				cyl_r.top_radius = 1.35
				cyl_r.bottom_radius = 1.45
				cyl_r.height = 0.016
				cyl_r.material = mat_camino
				losa.mesh = cyl_r
				losa.position = pos_losa
				cont_anillo.add_child(losa)
				var pos_g: Vector3 = padre_celda.to_global(pos_losa)
				_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 1.6, "sendero_anillo")
				if bioma_mapa == "Bosque":
					_decorar_losa_y_borde_bosque(cont_anillo, pos_losa, 1.35, idx_r)
				elif bioma_mapa == "Montanas":
					_decorar_losa_y_borde_montana(cont_anillo, pos_losa, 1.35, idx_r)
		1:
			for s: int in range(6):
				var prog: float = float(s) / 5.0
				var px: float = lerpf(-10.5, 10.5, prog)
				var pz: float = sin(prog * PI * 2.0) * 5.2
				var losa: MeshInstance3D = MeshInstance3D.new()
				losa.name = "CellPath_S_%d" % s
				var cyl_l: CylinderMesh = CylinderMesh.new()
				cyl_l.radial_segments = 8
				cyl_l.top_radius = 1.85
				cyl_l.bottom_radius = 1.95
				cyl_l.height = 0.016
				cyl_l.material = mat_camino
				losa.mesh = cyl_l
				losa.position = Vector3(px, 0.008, pz)
				padre_celda.add_child(losa)
				var pos_g: Vector3 = padre_celda.to_global(losa.position)
				_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 2.1, "sendero_s")
				if bioma_mapa == "Bosque":
					_decorar_losa_y_borde_bosque(padre_celda, losa.position, 1.75, s)
				elif bioma_mapa == "Montanas":
					_decorar_losa_y_borde_montana(padre_celda, losa.position, 1.75, s)
		2:
			# Pequeña explanada empedrada orgánica con 7 discos de piedra planos semienterrados
			var cont_plaza: Node3D = Node3D.new()
			cont_plaza.name = "CellPath_Plaza"
			padre_celda.add_child(cont_plaza)
			var offsets_plaza: Array[Vector3] = [
				Vector3.ZERO,
				Vector3(-3.8, 0.0, -2.5),
				Vector3(3.8, 0.0, -2.5),
				Vector3(-4.0, 0.0, 2.5),
				Vector3(4.0, 0.0, 2.5),
				Vector3(0.0, 0.0, -4.2),
				Vector3(0.0, 0.0, 4.2),
			]
			for idx_op: int in range(offsets_plaza.size()):
				var off: Vector3 = offsets_plaza[idx_op]
				var losa_p: MeshInstance3D = MeshInstance3D.new()
				var cyl_p: CylinderMesh = CylinderMesh.new()
				cyl_p.radial_segments = 8
				cyl_p.top_radius = 2.45
				cyl_p.bottom_radius = 2.65
				cyl_p.height = 0.016
				cyl_p.material = mat_camino
				losa_p.mesh = cyl_p
				losa_p.position = off + Vector3(0.0, 0.008, 0.0)
				cont_plaza.add_child(losa_p)
				if bioma_mapa == "Bosque":
					_decorar_losa_y_borde_bosque(cont_plaza, losa_p.position, 2.25, idx_op)
				elif bioma_mapa == "Montanas":
					_decorar_losa_y_borde_montana(cont_plaza, losa_p.position, 2.25, idx_op)
			var pos_plaza_g: Vector3 = padre_celda.to_global(Vector3.ZERO)
			_registrar_zona_ocupada(Vector2(pos_plaza_g.x, pos_plaza_g.z), 7.0, "sendero_plaza")
		3:
			# Bifurcación con senderos de adoquines planos semienterrados
			var cont_fork: Node3D = Node3D.new()
			cont_fork.name = "CellPath_Fork"
			padre_celda.add_child(cont_fork)
			for offset_lado: float in [-6.5, 6.5]:
				for step_f: int in range(5):
					var pz_f: float = lerpf(-5.0, 5.0, float(step_f) / 4.0)
					var losa_f: MeshInstance3D = MeshInstance3D.new()
					var cyl_f: CylinderMesh = CylinderMesh.new()
					cyl_f.radial_segments = 8
					cyl_f.top_radius = 1.45
					cyl_f.bottom_radius = 1.60
					cyl_f.height = 0.016
					cyl_f.material = mat_camino
					losa_f.mesh = cyl_f
					losa_f.position = Vector3(offset_lado, 0.008, pz_f)
					cont_fork.add_child(losa_f)
					var pos_g: Vector3 = padre_celda.to_global(losa_f.position)
					_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 1.8, "sendero_fork")
					if bioma_mapa == "Bosque":
						_decorar_losa_y_borde_bosque(cont_fork, losa_f.position, 1.40, step_f)
					elif bioma_mapa == "Montanas":
						_decorar_losa_y_borde_montana(cont_fork, losa_f.position, 1.40, step_f)


func _decorar_losa_y_borde_bosque(padre: Node3D, centro: Vector3, radio: float, idx: int) -> void:
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_musgo: Material = _materiales_bioma["musgo"]
	var malla_losa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		radio * 0.72, radio * 0.56, radio * 0.62, radio * 0.46, 0.036
	)
	LowPolyModelFactory.agregar_malla_custom(
		padre,
		"PathFlagstone_%d" % idx,
		malla_losa,
		Vector3(centro.x + _rng.randf_range(-0.22, 0.22), 0.024, centro.z + _rng.randf_range(-0.22, 0.22)),
		Vector3(0.0, float(idx) * 37.0 + _rng.randf_range(-18.0, 18.0), 0.0),
		mat_roca
	)
	if idx % 2 == 0:
		var ang_borde: float = float(idx) * 1.45 + 0.4
		var piedra_b: MeshInstance3D = MeshInstance3D.new()
		piedra_b.name = "PathEdgeStone_%d" % idx
		var sph_b: SphereMesh = SphereMesh.new()
		sph_b.radial_segments = 6
		sph_b.rings = 3
		sph_b.radius = 0.28
		sph_b.height = 0.20
		sph_b.material = mat_musgo if (idx % 4 == 0) else mat_roca
		piedra_b.mesh = sph_b
		piedra_b.position = Vector3(centro.x + cos(ang_borde) * (radio + 0.28), 0.08, centro.z + sin(ang_borde) * (radio + 0.28))
		padre.add_child(piedra_b)


func _decorar_losa_y_borde_montana(padre: Node3D, centro: Vector3, radio: float, idx: int) -> void:
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var malla_losa_m: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		radio * 0.76, radio * 0.58, radio * 0.64, radio * 0.46, 0.038
	)
	LowPolyModelFactory.agregar_malla_custom(
		padre,
		"MountainPathSlab_%d" % idx,
		malla_losa_m,
		Vector3(centro.x + _rng.randf_range(-0.20, 0.20), 0.030, centro.z + _rng.randf_range(-0.20, 0.20)),
		Vector3(0.0, float(idx) * 33.0 + _rng.randf_range(-16.0, 16.0), 0.0),
		mat_roca
	)
	if idx % 2 == 0:
		var ang_b: float = float(idx) * 1.55 + 0.55
		var pos_b: Vector3 = Vector3(centro.x + cos(ang_b) * (radio + 0.34), 0.12, centro.z + sin(ang_b) * (radio + 0.34))
		var malla_hito: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.42, 0.28, 0.24, 0.24)
		LowPolyModelFactory.agregar_malla_custom(
			padre,
			"MountainPathEdgeStone_%d" % idx,
			malla_hito,
			pos_b,
			Vector3(0.0, float(idx) * 42.0, _rng.randf_range(-8.0, 8.0)),
			mat_hielo if (idx % 4 == 0) else mat_roca
		)
		var malla_cap_n: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.32, 0.28, 0.18, 0.16, 0.07)
		LowPolyModelFactory.agregar_malla_custom(
			padre,
			"MountainPathSnowCap_%d" % idx,
			malla_cap_n,
			pos_b + Vector3(0.0, 0.14, 0.0),
			Vector3(0.0, float(idx) * 42.0, 0.0),
			mat_nieve
		)


func _construir_muros_perimetrales() -> void:
	var mat_muro: Material = _materiales_bioma["roca_oscura"]
	var grosor_muro: float = 2.0
	var offset_dist: float = LIMITE_MURO_PERIMETRAL + (grosor_muro * 0.5)

	# Muro Norte (Z = -54 m)
	_crear_segmento_muro(
		Vector3(0.0, ALTURA_MURO_PERIMETRAL * 0.5, -offset_dist),
		Vector3(TAMANO_TOTAL_MAPA + (grosor_muro * 2.0), ALTURA_MURO_PERIMETRAL, grosor_muro),
		mat_muro,
		"PerimeterWall_North"
	)
	# Muro Sur (Z = +54 m)
	_crear_segmento_muro(
		Vector3(0.0, ALTURA_MURO_PERIMETRAL * 0.5, offset_dist),
		Vector3(TAMANO_TOTAL_MAPA + (grosor_muro * 2.0), ALTURA_MURO_PERIMETRAL, grosor_muro),
		mat_muro,
		"PerimeterWall_South"
	)
	# Muro Oeste (X = -54 m)
	_crear_segmento_muro(
		Vector3(-offset_dist, ALTURA_MURO_PERIMETRAL * 0.5, 0.0),
		Vector3(grosor_muro, ALTURA_MURO_PERIMETRAL, TAMANO_TOTAL_MAPA),
		mat_muro,
		"PerimeterWall_West"
	)
	# Muro Este (X = +54 m)
	_crear_segmento_muro(
		Vector3(offset_dist, ALTURA_MURO_PERIMETRAL * 0.5, 0.0),
		Vector3(grosor_muro, ALTURA_MURO_PERIMETRAL, TAMANO_TOTAL_MAPA),
		mat_muro,
		"PerimeterWall_East"
	)


func _crear_segmento_muro(pos: Vector3, tam: Vector3, mat: Material, nom: String) -> void:
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = nom
	cuerpo.collision_layer = 1
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	_contenedor_muros.add_child(cuerpo)

	var col: CollisionShape3D = CollisionShape3D.new()
	var caja_col: BoxShape3D = BoxShape3D.new()
	caja_col.size = tam
	col.shape = caja_col
	cuerpo.add_child(col)

	# En Bosque, Montañas y Volcán se oculta la caja rectangular gris perimetral: la contención visual la cubren los farallones facetados
	if bioma_mapa != "Bosque" and bioma_mapa != "Montanas" and bioma_mapa != "Volcan":
		var malla: MeshInstance3D = MeshInstance3D.new()
		var caja_mesh: BoxMesh = BoxMesh.new()
		caja_mesh.size = tam
		caja_mesh.material = mat
		malla.mesh = caja_mesh
		cuerpo.add_child(malla)


func _transformar_celda_a_mapa(padre_celda: Node3D, pos_local: Vector3) -> Vector3:
	return padre_celda.transform * pos_local


func _construir_celdas_y_obstaculos() -> void:
	var indice_preset: int = 0

	for fila: int in range(-1, 2):
		for col: int in range(-1, 2):
			var centro_celda: Vector3 = Vector3(float(col) * TAMANO_CELDA, 0.0, float(fila) * TAMANO_CELDA)
			var nodo_celda: Node3D = Node3D.new()
			nodo_celda.position = centro_celda
			_contenedor_obstaculos.add_child(nodo_celda)

			var es_centro: bool = (col == 0 and fila == 0)
			var id_preset: String = "plaza_altar_central" if es_centro else presets_activos[indice_preset % presets_activos.size()]
			var es_pared: bool = es_preset_dependiente_de_pared(id_preset)
			var angulo_rotacion: float = 0.0 if es_centro else _calcular_rotacion_logica_celda(col, fila, es_pared)
			var sub_variante: int = 0 if es_centro else _rng.randi_range(0, 2)
			var tipo_sendero: int = 0 if es_centro else _rng.randi_range(0, 3)

			if not es_centro:
				indice_preset += 1

			nodo_celda.rotation.y = angulo_rotacion
			nodo_celda.name = "Cell_%d_%d_%s" % [col + 1, fila + 1, id_preset]

			var datos: Dictionary = {
				"col": col,
				"fila": fila,
				"centro": centro_celda,
				"preset": id_preset,
				"rotacion": angulo_rotacion,
				"sub_variante": sub_variante,
				"tipo_sendero": tipo_sendero,
				"nodo": nodo_celda,
			}
			datos_celdas.append(datos)

			# Islas de roca para el volcán en celdas exteriores
			if bioma_mapa == "Volcan" and not es_centro:
				_construir_islas_roca_volcan(nodo_celda, col, fila)

			# Parches orgánicos de suelo en cada celda
			_generar_parches_suelo_celda(nodo_celda, es_centro)

			if es_centro:
				_poblar_celda_central(nodo_celda)
			else:
				_construir_sendero_celda(nodo_celda, tipo_sendero, id_preset)
				_poblar_geometria_preset(nodo_celda, id_preset, sub_variante)

			# Vegetación / detalles densos de suelo sin colisión (40 a 50 por celda)
			var cant_veg: int = 40 if es_centro else _rng.randi_range(40, 50)
			_poblar_vegetacion_suelo_celda(nodo_celda, cant_veg, es_centro)


func _construir_islas_roca_volcan(padre_celda: Node3D, col: int, fila: int) -> void:
	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]

	# Isla exterior principal: plataforma octogonal/decagonal facetada (radio 11.5 m a 13.0 m, tope y = 0.0 m, falda hasta y = -1.4 m)
	var radio_principal: float = _rng.randf_range(11.6, 13.0)
	var cuerpo_main: StaticBody3D = StaticBody3D.new()
	cuerpo_main.name = "VolcanoBasaltMainIsland"
	cuerpo_main.collision_layer = 1
	cuerpo_main.collision_mask = 0
	padre_celda.add_child(cuerpo_main)

	var col_main: CollisionShape3D = CollisionShape3D.new()
	var shape_main: CylinderShape3D = CylinderShape3D.new()
	shape_main.radius = radio_principal
	shape_main.height = 1.4
	col_main.shape = shape_main
	col_main.position = Vector3(0.0, -0.70, 0.0)
	cuerpo_main.add_child(col_main)

	var malla_main: MeshInstance3D = MeshInstance3D.new()
	malla_main.name = "BasaltIslandTopDeck"
	var cyl_main: CylinderMesh = CylinderMesh.new()
	cyl_main.radial_segments = 10
	cyl_main.top_radius = radio_principal
	cyl_main.bottom_radius = radio_principal + 1.45
	cyl_main.height = 1.4
	cyl_main.material = mat_basalto
	malla_main.mesh = cyl_main
	malla_main.position = Vector3(0.0, -0.70, 0.0)
	cuerpo_main.add_child(malla_main)

	# Contrafuertes de acantilado basáltico y fisuras ardientes cayendo bajo la lava
	var malla_acantilado: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(3.8, 2.0, 2.5, 1.3, 1.32, -0.32)
	var malla_fisura_ac: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.36, 0.30, 0.18, 0.22, 0.96, -0.08)
	for idx_ac: int in range(8):
		var ang_ac: float = float(idx_ac) * (TAU / 8.0) + _rng.randf_range(-0.08, 0.08)
		var pos_ac: Vector3 = Vector3(cos(ang_ac) * (radio_principal + 0.30), -0.72, sin(ang_ac) * (radio_principal + 0.30))
		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_main,
			"BasaltCliffEdge_%d" % idx_ac,
			malla_acantilado,
			pos_ac,
			Vector3(0.0, -rad_to_deg(ang_ac) + 90.0, 0.0),
			mat_roca_osc if (idx_ac % 2 == 0) else mat_obsidiana
		)
		if idx_ac % 3 == 0:
			var pos_fa: Vector3 = Vector3(cos(ang_ac) * (radio_principal + 0.78), -0.64, sin(ang_ac) * (radio_principal + 0.78))
			LowPolyModelFactory.agregar_malla_custom(
				cuerpo_main,
				"BasaltCliffLavaCrack_%d" % idx_ac,
				malla_fisura_ac,
				pos_fa,
				Vector3(0.0, -rad_to_deg(ang_ac) + 90.0, 0.0),
				mat_veta if (idx_ac % 2 == 0) else mat_lava
			)

	var centro_mundo_main: Vector3 = _transformar_celda_a_mapa(padre_celda, Vector3.ZERO)
	_registrar_isla_volcan_transitable(Vector2(centro_mundo_main.x, centro_mundo_main.z), Vector2(radio_principal, radio_principal), false, 0.0)

	# 2 salientes / sub-islas satélite (VolcanoBasaltSubIsland_0 y _1) orientadas hacia las conexiones vecinas
	var dirs_mundo_sub: Array[Vector2] = []
	if col == 0:
		dirs_mundo_sub.append(Vector2(-1.0, 0.0))
		dirs_mundo_sub.append(Vector2(1.0, 0.0))
	elif fila == 0:
		dirs_mundo_sub.append(Vector2(0.0, -1.0))
		dirs_mundo_sub.append(Vector2(0.0, 1.0))
	else:
		dirs_mundo_sub.append(Vector2(-float(col), 0.0))
		dirs_mundo_sub.append(Vector2(0.0, -float(fila)))

	var inv_rot: float = -padre_celda.rotation.y
	var cos_i: float = cos(inv_rot)
	var sin_i: float = sin(inv_rot)

	for idx_s: int in range(dirs_mundo_sub.size()):
		var dir_w: Vector2 = dirs_mundo_sub[idx_s].normalized()
		var dist_saliente: float = radio_principal * 0.64
		var off_w: Vector2 = dir_w * dist_saliente
		var off_local: Vector3 = Vector3(
			off_w.x * cos_i + off_w.y * sin_i,
			0.0,
			-off_w.x * sin_i + off_w.y * cos_i
		)
		var rad_sub: float = _rng.randf_range(4.8, 5.6)

		var cuerpo_sub: StaticBody3D = StaticBody3D.new()
		cuerpo_sub.name = "VolcanoBasaltSubIsland_%d" % idx_s
		cuerpo_sub.collision_layer = 1
		cuerpo_sub.collision_mask = 0
		cuerpo_sub.position = off_local
		padre_celda.add_child(cuerpo_sub)

		var col_sub: CollisionShape3D = CollisionShape3D.new()
		var shape_sub: CylinderShape3D = CylinderShape3D.new()
		shape_sub.radius = rad_sub
		shape_sub.height = 1.35
		col_sub.shape = shape_sub
		col_sub.position = Vector3(0.0, -0.675, 0.0)
		cuerpo_sub.add_child(col_sub)

		var malla_sub: MeshInstance3D = MeshInstance3D.new()
		malla_sub.name = "SubIslandDeck_%d" % idx_s
		var cyl_sub: CylinderMesh = CylinderMesh.new()
		cyl_sub.radial_segments = 8
		cyl_sub.top_radius = rad_sub
		cyl_sub.bottom_radius = rad_sub + 1.05
		cyl_sub.height = 1.35
		cyl_sub.material = mat_basalto
		malla_sub.mesh = cyl_sub
		malla_sub.position = Vector3(0.0, -0.675, 0.0)
		cuerpo_sub.add_child(malla_sub)

		var pos_mundo_sub: Vector3 = _transformar_celda_a_mapa(padre_celda, off_local)
		_registrar_isla_volcan_transitable(Vector2(pos_mundo_sub.x, pos_mundo_sub.z), Vector2(rad_sub, rad_sub), false, 0.0)


func _construir_puente_obsidiana_volcan(padre: Node3D, centro: Vector3, ancho: float, largo: float, rot_y: float, con_arco: bool, nombre_puente: String) -> StaticBody3D:
	var puente: StaticBody3D = StaticBody3D.new()
	puente.name = nombre_puente
	puente.collision_layer = 1
	puente.collision_mask = 0
	puente.position = centro
	puente.rotation.y = rot_y
	padre.add_child(puente)

	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]

	# Tablero transitable exacto en y = 0.0 m con grosor sólido hacia la lava
	var grosor: float = 0.60
	var col_deck: CollisionShape3D = CollisionShape3D.new()
	var box_col: BoxShape3D = BoxShape3D.new()
	box_col.size = Vector3(ancho, grosor, largo)
	col_deck.shape = box_col
	col_deck.position = Vector3(0.0, -grosor * 0.5, 0.0)
	puente.add_child(col_deck)

	LowPolyModelFactory.agregar_malla_custom(
		puente,
		"ObsidianBridgeDeck",
		LowPolyModelFactory.crear_prisma_trapezoidal(ancho + 0.55, largo, ancho, largo, grosor),
		Vector3(0.0, -grosor * 0.5, 0.0),
		Vector3.ZERO,
		mat_basalto
	)

	# Losas centrales facetadas y pilotes sumergidos en el mar de lava
	var cant_pilotes: int = 3
	for idx_p: int in range(cant_pilotes):
		var tz: float = lerpf(-largo * 0.34, largo * 0.34, float(idx_p) / float(cant_pilotes - 1))
		for lado_x: float in [-1.0, 1.0]:
			LowPolyModelFactory.agregar_malla_custom(
				puente,
				"BridgePier_%d_%d" % [idx_p, 0 if lado_x < 0.0 else 1],
				LowPolyModelFactory.crear_prisma_trapezoidal(1.15, 1.35, 0.82, 0.96, 1.45),
				Vector3(lado_x * (ancho * 0.44), -0.82, tz),
				Vector3.ZERO,
				mat_obsidiana
			)
			# Barandal bajo roto a lo largo de los costados
			if (idx_p + (0 if lado_x < 0.0 else 1)) % 2 == 0:
				LowPolyModelFactory.agregar_malla_custom(
					puente,
					"BrokenParapet_%d_%d" % [idx_p, 0 if lado_x < 0.0 else 1],
					LowPolyModelFactory.crear_prisma_trapezoidal(0.42, 2.35, 0.28, 1.85, 0.72),
					Vector3(lado_x * (ancho * 0.48), 0.36, tz),
					Vector3(0.0, 0.0, lado_x * -5.0),
					mat_roca
				)

	# Vetas incandescentes sutiles empotradas en los bordes del tablero
	for lado_v: float in [-1.0, 1.0]:
		LowPolyModelFactory.agregar_malla_custom(
			puente,
			"BridgeEmberEdge_%d" % (0 if lado_v < 0.0 else 1),
			LowPolyModelFactory.crear_prisma_trapezoidal(0.16, largo * 0.84, 0.10, largo * 0.80, 0.04),
			Vector3(lado_v * (ancho * 0.41), 0.02, 0.0),
			Vector3.ZERO,
			mat_veta if lado_v > 0.0 else mat_lava
		)

	# Arco monumental de obsidiana en el centro de las calzadas cardinales (paso libre >= 5.0 m)
	if con_arco:
		var sep_pilar: float = ancho * 0.50 + 0.35
		for lado_a: float in [-1.0, 1.0]:
			LowPolyModelFactory.agregar_malla_custom(
				puente,
				"BridgeArchPillar_%d" % (0 if lado_a < 0.0 else 1),
				LowPolyModelFactory.crear_prisma_trapezoidal(1.15, 1.25, 0.82, 0.92, 4.45),
				Vector3(lado_a * sep_pilar, 2.22, 0.0),
				Vector3(0.0, 0.0, lado_a * 6.0),
				mat_obsidiana
			)
			LowPolyModelFactory.agregar_malla_custom(
				puente,
				"BridgeArchBrazier_%d" % (0 if lado_a < 0.0 else 1),
				LowPolyModelFactory.crear_hoja_biselada(0.42, 0.14, 0.38, 0.28, 0.56),
				Vector3(lado_a * (sep_pilar - 0.15), 4.42, 0.0),
				Vector3.ZERO,
				mat_veta
			)
		LowPolyModelFactory.agregar_malla_custom(
			puente,
			"BridgeArchLintel",
			LowPolyModelFactory.crear_prisma_trapezoidal(ancho + 2.2, 1.25, ancho + 1.5, 0.95, 0.92),
			Vector3(0.0, 4.55, 0.0),
			Vector3.ZERO,
			mat_roca
		)

	_registrar_isla_volcan_transitable(Vector2(centro.x, centro.z), Vector2(ancho * 0.5, largo * 0.5), true, rot_y)
	return puente


func _construir_puentes_entre_islas_volcan() -> void:
	if _contenedor_caminos == null:
		return
	var cont_puentes: Node3D = Node3D.new()
	cont_puentes.name = "VolcanoIslandBridgeNetwork"
	_contenedor_caminos.add_child(cont_puentes)

	# 1. 4 Calzadas cardinales de basalto con arcos y barandales rotos (Isla Central <-> 4 Islas Cardinales)
	var calzadas_card: Array[Dictionary] = [
		{"nombre": "VolcanoCardinalCauseway_North", "pos": Vector3(0.0, 0.0, -18.8), "rot": 0.0},
		{"nombre": "VolcanoCardinalCauseway_South", "pos": Vector3(0.0, 0.0, 18.8), "rot": 0.0},
		{"nombre": "VolcanoCardinalCauseway_West", "pos": Vector3(-18.8, 0.0, 0.0), "rot": PI * 0.5},
		{"nombre": "VolcanoCardinalCauseway_East", "pos": Vector3(18.8, 0.0, 0.0), "rot": PI * 0.5},
	]
	for cc: Dictionary in calzadas_card:
		_construir_puente_obsidiana_volcan(
			cont_puentes,
			cc["pos"] as Vector3,
			5.4,
			12.6,
			float(cc["rot"]),
			true,
			str(cc["nombre"])
		)

	# 2. Anillo perimetral de las 8 islas exteriores: alternando puentes de obsidiana estables y pasarelas de 3 plataformas destructibles
	var enlaces_perimetro: Array[Dictionary] = [
		{"pos": Vector3(-18.0, 0.0, -36.0), "rot": PI * 0.5, "dir": Vector3(1.0, 0.0, 0.0)},
		{"pos": Vector3(18.0, 0.0, -36.0), "rot": PI * 0.5, "dir": Vector3(1.0, 0.0, 0.0)},
		{"pos": Vector3(36.0, 0.0, -18.0), "rot": 0.0, "dir": Vector3(0.0, 0.0, 1.0)},
		{"pos": Vector3(36.0, 0.0, 18.0), "rot": 0.0, "dir": Vector3(0.0, 0.0, 1.0)},
		{"pos": Vector3(18.0, 0.0, 36.0), "rot": PI * 0.5, "dir": Vector3(-1.0, 0.0, 0.0)},
		{"pos": Vector3(-18.0, 0.0, 36.0), "rot": PI * 0.5, "dir": Vector3(-1.0, 0.0, 0.0)},
		{"pos": Vector3(-36.0, 0.0, 18.0), "rot": 0.0, "dir": Vector3(0.0, 0.0, -1.0)},
		{"pos": Vector3(-36.0, 0.0, -18.0), "rot": 0.0, "dir": Vector3(0.0, 0.0, -1.0)},
	]
	var paridad_puente: int = _rng.randi() % 2
	for idx_e: int in range(enlaces_perimetro.size()):
		var enl: Dictionary = enlaces_perimetro[idx_e]
		var pos_e: Vector3 = enl["pos"] as Vector3
		if (idx_e + paridad_puente) % 2 == 0:
			_construir_puente_obsidiana_volcan(
				cont_puentes,
				pos_e,
				4.8,
				14.4,
				float(enl["rot"]),
				false,
				"VolcanoPerimeterBridge_%d" % idx_e
			)
		else:
			var dir_e: Vector3 = enl["dir"] as Vector3
			for paso_p: int in [-1, 0, 1]:
				var pos_plat_p: Vector3 = pos_e + dir_e * (float(paso_p) * 4.2)
				_construir_plataforma_destructible_volcan(cont_puentes, Vector3(pos_plat_p.x, 0.28, pos_plat_p.z), 2.3 / 1.8)

	# 3. 4 Pasarelas diagonales de plataformas destructibles cruzando los canales centrales hacia las islas esquina (20 plataformas)
	var dirs_diag: Array[Vector2] = [
		Vector2(-1.0, -1.0).normalized(),
		Vector2(1.0, -1.0).normalized(),
		Vector2(-1.0, 1.0).normalized(),
		Vector2(1.0, 1.0).normalized(),
	]
	for dir_d: Vector2 in dirs_diag:
		for step_d: int in range(5):
			var dist_d: float = 15.8 + float(step_d) * 4.25
			var pos_pd: Vector3 = Vector3(dir_d.x * dist_d, 0.28, dir_d.y * dist_d)
			_construir_plataforma_destructible_volcan(cont_puentes, pos_pd, 2.3 / 1.8)

	# 4. Islas satélite destructibles junto a los canales de lava centrales para combates contra la Serpiente esquelética (8 plataformas)
	var satelites_serpiente: Array[Vector3] = [
		Vector3(-9.2, 0.28, -18.8),
		Vector3(9.2, 0.28, -18.8),
		Vector3(-9.2, 0.28, 18.8),
		Vector3(9.2, 0.28, 18.8),
		Vector3(-18.8, 0.28, -9.2),
		Vector3(-18.8, 0.28, 9.2),
		Vector3(18.8, 0.28, -9.2),
		Vector3(18.8, 0.28, 9.2),
	]
	for pos_sat: Vector3 in satelites_serpiente:
		_construir_plataforma_destructible_volcan(cont_puentes, pos_sat, 2.3 / 1.8)


func _generar_parches_suelo_celda(padre_celda: Node3D, es_centro: bool) -> void:
	var mat_musgo: Material = _materiales_bioma["musgo"]
	var mat_tierra: Material = _materiales_bioma["tierra"]
	var mat_roca: Material = _materiales_bioma["roca"]

	var cantidad_parches: int = 4 if es_centro else _rng.randi_range(6, 9)
	for i: int in range(cantidad_parches):
		var px: float = _rng.randf_range(-14.0, 14.0)
		var pz: float = _rng.randf_range(-14.0, 14.0)

		if es_centro and Vector2(px, pz).length() < 7.5:
			continue

		var radio_p: float = _rng.randf_range(1.5, 3.8)
		if bioma_mapa == "Volcan":
			var pos_glob_p: Vector3 = _transformar_celda_a_mapa(padre_celda, Vector3(px, 0.0, pz))
			if not es_punto_en_roca_seca_volcan(Vector2(pos_glob_p.x, pos_glob_p.z), radio_p + 0.5):
				continue

		var parche: MeshInstance3D = MeshInstance3D.new()
		var cyl: CylinderMesh = CylinderMesh.new()
		cyl.radial_segments = 8
		cyl.bottom_radius = radio_p
		cyl.top_radius = radio_p * 0.95
		cyl.height = 0.015

		var tipo_p: int = i % 3
		if tipo_p == 0:
			cyl.material = mat_musgo
		elif tipo_p == 1:
			cyl.material = mat_tierra
		else:
			cyl.material = mat_roca

		parche.mesh = cyl
		parche.position = Vector3(px, 0.008, pz)
		parche.scale = Vector3(1.0, 1.0, _rng.randf_range(0.7, 1.3))
		padre_celda.add_child(parche)


# ============================================================================
# COLINAS NATURALES TRANSITABLES 360° (CONVEX POLYGON SHAPE 3D)
# ============================================================================

func _construir_colina_natural_transitable(padre: Node, centro: Vector3, radio_base: float, altura: float, mat_suelo: Material, mat_roca: Material) -> StaticBody3D:
	var colina: StaticBody3D = StaticBody3D.new()
	colina.name = "NaturalWalkableHill"
	colina.collision_layer = 1
	colina.collision_mask = 0
	colina.position = centro
	padre.add_child(colina)

	# Pendiente constante suave entre 15° y 18° calculada por trigonometría
	var slope_tan: float = tan(deg_to_rad(17.0)) # ~0.3057

	# Nivel 1: Falda de la colina (Base amplia troncocónica)
	var h1: float = altura * 0.38
	var run1: float = h1 / slope_tan
	var r_b1: float = radio_base
	var r_t1: float = maxf(r_b1 - run1, radio_base * 0.62)
	var y1: float = h1 * 0.5

	var mesh1: CylinderMesh = CylinderMesh.new()
	mesh1.radial_segments = 14
	mesh1.bottom_radius = r_b1
	mesh1.top_radius = r_t1
	mesh1.height = h1
	mesh1.material = mat_suelo

	var mi1: MeshInstance3D = MeshInstance3D.new()
	mi1.name = "HillTier1"
	mi1.mesh = mesh1
	mi1.position = Vector3(0.0, y1, 0.0)
	colina.add_child(mi1)

	var col1: CollisionShape3D = CollisionShape3D.new()
	col1.name = "HillCol1"
	col1.shape = mesh1.create_convex_shape()
	col1.position = mi1.position
	colina.add_child(col1)

	# Nivel 2: Cuerpo medio troncocónico continuo
	var h2: float = altura * 0.36
	var run2: float = h2 / slope_tan
	var r_b2: float = r_t1
	var r_t2: float = maxf(r_b2 - run2, radio_base * 0.32)
	var y2: float = h1 + (h2 * 0.5)

	var mesh2: CylinderMesh = CylinderMesh.new()
	mesh2.radial_segments = 14
	mesh2.bottom_radius = r_b2
	mesh2.top_radius = r_t2
	mesh2.height = h2
	mesh2.material = mat_suelo

	var mi2: MeshInstance3D = MeshInstance3D.new()
	mi2.name = "HillTier2"
	mi2.mesh = mesh2
	mi2.position = Vector3(0.0, y2, 0.0)
	colina.add_child(mi2)

	var col2: CollisionShape3D = CollisionShape3D.new()
	col2.name = "HillCol2"
	col2.shape = mesh2.create_convex_shape()
	col2.position = mi2.position
	colina.add_child(col2)

	# Nivel 3: Meseta superior suave con cumbre plana transitable
	var h3: float = altura * 0.26
	var run3: float = h3 / slope_tan
	var r_b3: float = r_t2
	var r_t3: float = maxf(r_b3 - run3, radio_base * 0.16)
	var y3: float = h1 + h2 + (h3 * 0.5)

	var mesh3: CylinderMesh = CylinderMesh.new()
	mesh3.radial_segments = 14
	mesh3.bottom_radius = r_b3
	mesh3.top_radius = r_t3
	mesh3.height = h3
	mesh3.material = mat_suelo

	var mi3: MeshInstance3D = MeshInstance3D.new()
	mi3.name = "HillTier3"
	mi3.mesh = mesh3
	mi3.position = Vector3(0.0, y3, 0.0)
	colina.add_child(mi3)

	var col3: CollisionShape3D = CollisionShape3D.new()
	col3.name = "HillCol3"
	col3.shape = mesh3.create_convex_shape()
	col3.position = mi3.position
	colina.add_child(col3)

	# Rocas facetadas decorativas en la base (sin entorpecer el ascenso)
	for i: int in range(3):
		var ang_r: float = float(i) * (TAU / 3.0) + 0.4
		var roca: MeshInstance3D = MeshInstance3D.new()
		var sph: SphereMesh = SphereMesh.new()
		sph.radius = radio_base * 0.12
		sph.height = radio_base * 0.10
		sph.radial_segments = 6
		sph.rings = 3
		sph.material = mat_roca
		roca.mesh = sph
		roca.position = Vector3(cos(ang_r) * (r_b1 * 0.94), 0.06, sin(ang_r) * (r_b1 * 0.94))
		colina.add_child(roca)

	var pos_glob: Vector3 = (padre as Node3D).to_global(centro) if padre is Node3D else centro
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), radio_base, "colina")

	return colina


func _construir_colina_organica(padre: Node, centro: Vector3, radio_base: float, altura: float, mat_suelo: Material, mat_roca: Material) -> StaticBody3D:
	return _construir_colina_natural_transitable(padre, centro, radio_base, altura, mat_suelo, mat_roca)


# ============================================================================
# CONSTRUCTORES MODULARES DE PROPS DETALLADOS
# ============================================================================

func _construir_pino_multicapa(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:
	var arbol: StaticBody3D = StaticBody3D.new()
	arbol.position = pos
	arbol.collision_layer = 1
	arbol.collision_mask = 0
	padre.add_child(arbol)

	var incl_x: float = _rng.randf_range(-4.5, 4.5)
	var incl_z: float = _rng.randf_range(-4.5, 4.5)
	var yaw_arb: float = _rng.randf() * 360.0

	# Tronco orgánico ligeramente inclinado con 3 raíces prismáticas diagonales
	var tronco_malla: MeshInstance3D = MeshInstance3D.new()
	var tronco_cyl: CylinderMesh = CylinderMesh.new()
	tronco_cyl.radial_segments = 7
	tronco_cyl.top_radius = 0.19 * escala
	tronco_cyl.bottom_radius = 0.36 * escala
	tronco_cyl.height = 3.0 * escala
	tronco_cyl.material = mat_tronco
	tronco_malla.mesh = tronco_cyl
	tronco_malla.position = Vector3(0.0, 1.5 * escala, 0.0)
	tronco_malla.rotation_degrees = Vector3(incl_x, yaw_arb, incl_z)
	arbol.add_child(tronco_malla)

	var malla_raiz_p: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.24 * escala, 0.42 * escala, 0.12 * escala, 0.20 * escala, 0.56 * escala, -0.06 * escala
	)
	for idx_rp: int in range(3):
		var ang_rp: float = deg_to_rad(yaw_arb) + float(idx_rp) * (TAU / 3.0)
		LowPolyModelFactory.agregar_malla_custom(
			arbol,
			"PineRoot_%d" % idx_rp,
			malla_raiz_p,
			Vector3(cos(ang_rp) * 0.38 * escala, 0.22 * escala, sin(ang_rp) * 0.38 * escala),
			Vector3(0.0, -rad_to_deg(ang_rp), 32.0),
			mat_tronco
		)

	var tronco_col: CollisionShape3D = CollisionShape3D.new()
	var tronco_shape: CylinderShape3D = CylinderShape3D.new()
	tronco_shape.radius = 0.32 * escala
	tronco_shape.height = 2.8 * escala
	tronco_col.shape = tronco_shape
	tronco_col.position = Vector3(0.0, 1.4 * escala, 0.0)
	arbol.add_child(tronco_col)

	# 4 capas cónicas facetadas asimétricas (6-7 lados) con variación tonal
	var alturas: Array[float] = [2.15 * escala, 3.05 * escala, 3.85 * escala, 4.55 * escala]
	var radios: Array[float] = [1.85 * escala, 1.48 * escala, 1.10 * escala, 0.68 * escala]
	var altos: Array[float] = [1.45 * escala, 1.28 * escala, 1.12 * escala, 0.96 * escala]
	var tono_offset: int = _rng.randi_range(0, maxi(0, mats_hojas.size() - 1))

	for i: int in range(4):
		var copa: MeshInstance3D = MeshInstance3D.new()
		var cono: CylinderMesh = CylinderMesh.new()
		cono.radial_segments = 6 if (i % 2 == 0) else 7
		cono.top_radius = 0.04 * escala
		cono.bottom_radius = radios[i] * _rng.randf_range(0.92, 1.08)
		cono.height = altos[i] * _rng.randf_range(0.94, 1.08)
		cono.material = mats_hojas[(i + tono_offset) % mats_hojas.size()]
		copa.mesh = cono
		copa.position = Vector3(
			_rng.randf_range(-0.14, 0.14) * escala,
			alturas[i],
			_rng.randf_range(-0.14, 0.14) * escala
		)
		copa.rotation_degrees = Vector3(
			incl_x + _rng.randf_range(-5.0, 5.0),
			yaw_arb + float(i) * 32.0,
			incl_z + _rng.randf_range(-5.0, 5.0)
		)
		arbol.add_child(copa)

	return arbol


func _construir_roble_antiguo(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:
	var arbol: StaticBody3D = StaticBody3D.new()
	arbol.position = pos
	arbol.collision_layer = 1
	arbol.collision_mask = 0
	padre.add_child(arbol)

	var yaw_r: float = _rng.randf() * 360.0
	var lean_x: float = _rng.randf_range(-5.0, 5.0)
	var lean_z: float = _rng.randf_range(-5.0, 5.0)

	# Tronco nudoso trapezoidal con 3 raíces diagonales y 2 ramas salientes
	var malla_tronco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.12 * escala, 1.06 * escala, 0.72 * escala, 0.70 * escala, 2.75 * escala, -0.10 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		arbol,
		"OakTrunkMesh",
		malla_tronco,
		Vector3(0.0, 1.38 * escala, 0.0),
		Vector3(lean_x, yaw_r, lean_z),
		mat_tronco
	)

	var malla_raiz_r: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.36 * escala, 0.58 * escala, 0.18 * escala, 0.30 * escala, 0.78 * escala, -0.10 * escala
	)
	for idx_rr: int in range(3):
		var ang_rr: float = deg_to_rad(yaw_r) + float(idx_rr) * (TAU / 3.0) + 0.35
		LowPolyModelFactory.agregar_malla_custom(
			arbol,
			"OakRoot_%d" % idx_rr,
			malla_raiz_r,
			Vector3(cos(ang_rr) * 0.62 * escala, 0.30 * escala, sin(ang_rr) * 0.62 * escala),
			Vector3(0.0, -rad_to_deg(ang_rr), 35.0),
			mat_tronco
		)

	var malla_rama_r: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.32 * escala, 0.30 * escala, 0.14 * escala, 0.14 * escala, 1.45 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		arbol, "OakBranch_0", malla_rama_r, Vector3(-0.62 * escala, 2.35 * escala, -0.16 * escala), Vector3(12.0, yaw_r, 38.0), mat_tronco
	)
	LowPolyModelFactory.agregar_malla_custom(
		arbol, "OakBranch_1", malla_rama_r, Vector3(0.64 * escala, 2.45 * escala, 0.18 * escala), Vector3(-14.0, yaw_r, -36.0), mat_tronco
	)

	var tronco_col: CollisionShape3D = CollisionShape3D.new()
	var tronco_shape: CylinderShape3D = CylinderShape3D.new()
	tronco_shape.radius = 0.55 * escala
	tronco_shape.height = 2.6 * escala
	tronco_col.shape = tronco_shape
	tronco_col.position = Vector3(0.0, 1.3 * escala, 0.0)
	arbol.add_child(tronco_col)

	# 5 volúmenes facetados asimétricos de copa (6 lados)
	var offsets_copa: Array[Vector3] = [
		Vector3(0.0, 3.45 * escala, 0.0),
		Vector3(-0.98 * escala, 2.95 * escala, -0.58 * escala),
		Vector3(0.94 * escala, 2.88 * escala, -0.45 * escala),
		Vector3(-0.46 * escala, 3.05 * escala, 0.88 * escala),
		Vector3(0.66 * escala, 3.15 * escala, 0.64 * escala),
	]
	var radios_copa: Array[float] = [1.52 * escala, 1.18 * escala, 1.24 * escala, 1.12 * escala, 1.16 * escala]
	var tono_r: int = _rng.randi_range(0, maxi(0, mats_hojas.size() - 1))

	for i: int in range(offsets_copa.size()):
		var copa: MeshInstance3D = MeshInstance3D.new()
		var sph: SphereMesh = SphereMesh.new()
		sph.radial_segments = 6
		sph.rings = 4
		sph.radius = radios_copa[i] * _rng.randf_range(0.92, 1.08)
		sph.height = radios_copa[i] * _rng.randf_range(1.50, 1.85)
		sph.material = mats_hojas[(i + tono_r) % mats_hojas.size()]
		copa.mesh = sph
		copa.position = offsets_copa[i]
		copa.rotation_degrees = Vector3(_rng.randf_range(-10.0, 10.0), float(i) * 44.0 + yaw_r, _rng.randf_range(-10.0, 10.0))
		arbol.add_child(copa)

	return arbol


func _construir_arbol_frondoso(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:
	return _construir_pino_multicapa(padre, pos, escala, mat_tronco, mats_hojas)


func _construir_arbol_savia(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mat_savia: Material, mats_hojas: Array[Material]) -> StaticBody3D:
	var arbol: StaticBody3D = StaticBody3D.new()
	arbol.position = pos
	arbol.collision_layer = 1
	arbol.collision_mask = 0
	padre.add_child(arbol)

	var yaw_s: float = _rng.randf() * 360.0
	var malla_tronco_s: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.06 * escala, 1.00 * escala, 0.68 * escala, 0.66 * escala, 2.95 * escala, -0.08 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		arbol, "SapDecorTrunk", malla_tronco_s, Vector3(0.0, 1.48 * escala, 0.0), Vector3(3.0, yaw_s, -2.5), mat_tronco
	)

	var malla_raiz_s: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.32 * escala, 0.52 * escala, 0.16 * escala, 0.26 * escala, 0.70 * escala, -0.08 * escala
	)
	for idx_rs: int in range(3):
		var ang_rs: float = deg_to_rad(yaw_s) + float(idx_rs) * (TAU / 3.0)
		LowPolyModelFactory.agregar_malla_custom(
			arbol,
			"SapDecorRoot_%d" % idx_rs,
			malla_raiz_s,
			Vector3(cos(ang_rs) * 0.56 * escala, 0.26 * escala, sin(ang_rs) * 0.56 * escala),
			Vector3(0.0, -rad_to_deg(ang_rs), 34.0),
			mat_tronco
		)

	var tronco_col: CollisionShape3D = CollisionShape3D.new()
	var tronco_shape: CylinderShape3D = CylinderShape3D.new()
	tronco_shape.radius = 0.54 * escala
	tronco_shape.height = 2.8 * escala
	tronco_col.shape = tronco_shape
	tronco_col.position = Vector3(0.0, 1.4 * escala, 0.0)
	arbol.add_child(tronco_col)

	# 2 vetas luminosas de savia ámbar descendiendo por el tronco hasta un charco dorado decorativo
	var malla_veta_s: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.24 * escala, 0.10 * escala, 0.14 * escala, 0.08 * escala, 1.55 * escala)
	LowPolyModelFactory.agregar_malla_custom(
		arbol, "SapDecorVein_0", malla_veta_s, Vector3(0.0, 0.96 * escala, -0.45 * escala), Vector3(11.0, yaw_s, 0.0), mat_savia
	)
	LowPolyModelFactory.agregar_malla_custom(
		arbol, "SapDecorVein_1", malla_veta_s, Vector3(0.32 * escala, 0.88 * escala, 0.32 * escala), Vector3(-10.0, yaw_s + 135.0, 0.0), mat_savia
	)

	var charco_s: MeshInstance3D = MeshInstance3D.new()
	charco_s.name = "SapDecorPool"
	var cyl_ch: CylinderMesh = CylinderMesh.new()
	cyl_ch.radial_segments = 7
	cyl_ch.top_radius = 0.85 * escala
	cyl_ch.bottom_radius = 0.95 * escala
	cyl_ch.height = 0.04
	cyl_ch.material = mat_savia
	charco_s.mesh = cyl_ch
	charco_s.position = Vector3(0.0, 0.03, -0.42 * escala)
	arbol.add_child(charco_s)

	# Copa asimétrica en 3 volúmenes facetados
	var offs_sc: Array[Vector3] = [
		Vector3(0.0, 3.45 * escala, 0.0),
		Vector3(-0.85 * escala, 3.05 * escala, -0.35 * escala),
		Vector3(0.82 * escala, 3.10 * escala, 0.35 * escala),
	]
	for idx_sc: int in range(offs_sc.size()):
		var copa: MeshInstance3D = MeshInstance3D.new()
		var esf_copa: SphereMesh = SphereMesh.new()
		esf_copa.radial_segments = 6
		esf_copa.rings = 4
		esf_copa.radius = (1.75 if idx_sc == 0 else 1.25) * escala
		esf_copa.height = (1.95 if idx_sc == 0 else 1.35) * escala
		esf_copa.material = mats_hojas[idx_sc % mats_hojas.size()]
		copa.mesh = esf_copa
		copa.position = offs_sc[idx_sc]
		arbol.add_child(copa)

	return arbol


func _construir_aldea_gnomos(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_rojo: Material, mat_hongo_blanco: Material, sub_variante: int = 0) -> Node3D:
	var aldea: Node3D = Node3D.new()
	aldea.position = pos
	padre.add_child(aldea)
	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 8.5 * escala, "aldea_gnomos")

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_luz_calida: Material = _materiales_bioma["luz_calida"]
	var mat_fuego: Material = _materiales_bioma["fuego"]

	match sub_variante:
		1: # Feria de Faroles Dorados
			for i: int in range(4):
				var ang_c: float = float(i) * (TAU / 4.0) + 0.2
				var p_puesto: Vector3 = Vector3(cos(ang_c) * 4.5, 0.0, sin(ang_c) * 4.5)
				_construir_farol_runico(aldea, p_puesto, mat_roca, mat_luz_calida)
				_construir_valla_madera(aldea, p_puesto + Vector3(0.8, 0.0, 0.0), escala, mat_madera)
			_construir_fogata(aldea, Vector3.ZERO, escala, mat_roca, mat_fuego)
		2: # Granero y Pozo de Piedra
			var cuerpo_granero: StaticBody3D = StaticBody3D.new()
			cuerpo_granero.collision_layer = 1
			cuerpo_granero.collision_mask = 0
			aldea.add_child(cuerpo_granero)

			var granero: MeshInstance3D = MeshInstance3D.new()
			var box_g: BoxMesh = BoxMesh.new()
			box_g.size = Vector3(5.5 * escala, 3.2 * escala, 4.0 * escala)
			box_g.material = mat_madera
			granero.mesh = box_g
			granero.position = Vector3(3.5, 1.6 * escala, 0.0)
			cuerpo_granero.add_child(granero)

			var col_g: CollisionShape3D = CollisionShape3D.new()
			var c_box: BoxShape3D = BoxShape3D.new()
			c_box.size = box_g.size
			col_g.shape = c_box
			col_g.position = granero.position
			cuerpo_granero.add_child(col_g)

			_construir_fogata(aldea, Vector3(-2.5, 0.0, 0.0), escala, mat_roca, mat_fuego)
		_: # Casas hongo rojas con fogata central
			var num_casas: int = _rng.randi_range(3, 4)
			for i: int in range(num_casas):
				var ang_c: float = float(i) * (TAU / float(num_casas)) + 0.3
				var offset_casa: Vector3 = Vector3(cos(ang_c) * 4.2, 0.0, sin(ang_c) * 4.2)
				_construir_casa_gnomo_individual(aldea, offset_casa, escala, mat_madera, mat_hongo_rojo, mat_hongo_blanco, mat_roca, mat_luz_calida)
			_construir_fogata(aldea, Vector3.ZERO, escala, mat_roca, mat_fuego)

	_construir_valla_madera(aldea, Vector3(-3.2 * escala, 0.0, 2.8 * escala), escala, mat_madera)
	_construir_valla_madera(aldea, Vector3(3.2 * escala, 0.0, -2.8 * escala), escala, mat_madera)

	return aldea


func _construir_casa_gnomo_individual(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_rojo: Material, mat_hongo_blanco: Material, mat_roca: Material, mat_luz_calida: Material) -> StaticBody3D:
	var casa: StaticBody3D = StaticBody3D.new()
	casa.position = pos
	casa.collision_layer = 1
	casa.collision_mask = 0
	padre.add_child(casa)

	# Base cilíndrica de madera
	var base_malla: MeshInstance3D = MeshInstance3D.new()
	var base_cyl: CylinderMesh = CylinderMesh.new()
	base_cyl.radial_segments = 8
	base_cyl.top_radius = 1.0 * escala
	base_cyl.bottom_radius = 1.15 * escala
	base_cyl.height = 1.4 * escala
	base_cyl.material = mat_madera
	base_malla.mesh = base_cyl
	base_malla.position = Vector3(0.0, 0.7 * escala, 0.0)
	casa.add_child(base_malla)

	var col_base: CollisionShape3D = CollisionShape3D.new()
	var shape_base: CylinderShape3D = CylinderShape3D.new()
	shape_base.radius = 1.1 * escala
	shape_base.height = 1.4 * escala
	col_base.shape = shape_base
	col_base.position = Vector3(0.0, 0.7 * escala, 0.0)
	casa.add_child(col_base)

	# Ventanas cálidas luminosas (frontal y lateral)
	var quad_v: QuadMesh = QuadMesh.new()
	quad_v.size = Vector2(0.45 * escala, 0.45 * escala)
	quad_v.material = mat_luz_calida
	var ventana: MeshInstance3D = MeshInstance3D.new()
	ventana.mesh = quad_v
	ventana.position = Vector3(0.0, 0.82 * escala, 1.04 * escala)
	casa.add_child(ventana)

	var ventana_lat: MeshInstance3D = MeshInstance3D.new()
	ventana_lat.mesh = quad_v
	ventana_lat.position = Vector3(1.04 * escala, 0.82 * escala, 0.0)
	ventana_lat.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	casa.add_child(ventana_lat)

	# Techo de hongo rojo ligeramente inclinado
	var techo_malla: MeshInstance3D = MeshInstance3D.new()
	var techo_sph: SphereMesh = SphereMesh.new()
	techo_sph.radial_segments = 8
	techo_sph.rings = 4
	techo_sph.radius = 1.65 * escala
	techo_sph.height = 1.35 * escala
	techo_sph.material = mat_hongo_rojo
	techo_malla.mesh = techo_sph
	techo_malla.scale = Vector3(1.0, 0.8, 1.0)
	techo_malla.position = Vector3(0.0, 1.8 * escala, 0.0)
	techo_malla.rotation_degrees = Vector3(4.0, 0.0, -4.0)
	casa.add_child(techo_malla)

	# 5 motas blancas decorativas sobre el hongo
	for m: int in range(5):
		var ang_mota: float = float(m) * (TAU / 5.0) + 0.3
		var mota: MeshInstance3D = MeshInstance3D.new()
		var mota_mesh: SphereMesh = SphereMesh.new()
		mota_mesh.radius = 0.22 * escala
		mota_mesh.height = 0.12 * escala
		mota_mesh.material = mat_hongo_blanco
		mota.mesh = mota_mesh
		mota.position = Vector3(cos(ang_mota) * 1.15 * escala, 2.15 * escala, sin(ang_mota) * 1.15 * escala)
		casa.add_child(mota)

	# Chimenea de piedra ligeramente inclinada
	var chimenea: MeshInstance3D = MeshInstance3D.new()
	var chim_cyl: CylinderMesh = CylinderMesh.new()
	chim_cyl.radial_segments = 6
	chim_cyl.top_radius = 0.18 * escala
	chim_cyl.bottom_radius = 0.24 * escala
	chim_cyl.height = 0.90 * escala
	chim_cyl.material = mat_roca
	chimenea.mesh = chim_cyl
	chimenea.position = Vector3(0.7 * escala, 2.4 * escala, -0.4 * escala)
	chimenea.rotation_degrees = Vector3(-6.0, 0.0, 8.0)
	casa.add_child(chimenea)

	return casa


func _construir_fogata(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material, mat_fuego: Material) -> void:
	var fogata: Node3D = Node3D.new()
	fogata.position = pos
	padre.add_child(fogata)

	# Círculo de 5 piedras
	for i: int in range(5):
		var ang: float = float(i) * (TAU / 5.0)
		var roca: MeshInstance3D = MeshInstance3D.new()
		var sph: SphereMesh = SphereMesh.new()
		sph.radius = 0.25 * escala
		sph.height = 0.20 * escala
		sph.radial_segments = 6
		sph.rings = 3
		sph.material = mat_roca
		roca.mesh = sph
		roca.position = Vector3(cos(ang) * 0.7 * escala, 0.08 * escala, sin(ang) * 0.7 * escala)
		fogata.add_child(roca)

	# Fuego unshaded
	var llama: MeshInstance3D = MeshInstance3D.new()
	var pyr: CylinderMesh = CylinderMesh.new()
	pyr.radial_segments = 6
	pyr.top_radius = 0.02 * escala
	pyr.bottom_radius = 0.35 * escala
	pyr.height = 0.55 * escala
	pyr.material = mat_fuego
	llama.mesh = pyr
	llama.position = Vector3(0.0, 0.28 * escala, 0.0)
	fogata.add_child(llama)


func _construir_valla_madera(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material) -> StaticBody3D:
	var valla: StaticBody3D = StaticBody3D.new()
	valla.position = pos
	valla.collision_layer = 1
	valla.collision_mask = 0
	padre.add_child(valla)

	var tam_valla: Vector3 = Vector3(2.4 * escala, 0.72 * escala, 0.22 * escala)
	var malla_poste: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.18 * escala, 0.18 * escala, 0.08 * escala, 0.08 * escala, 0.82 * escala
	)
	for idx_p: int in range(4):
		var px: float = lerpf(-1.05, 1.05, float(idx_p) / 3.0) * escala
		var tilt_z: float = -8.0 if (idx_p % 2 == 0) else 8.0
		LowPolyModelFactory.agregar_malla_custom(
			valla, "FenceStake_%d" % idx_p, malla_poste, Vector3(px, 0.41 * escala, 0.0), Vector3(0.0, 0.0, tilt_z), mat_madera
		)
	var malla_rail: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		2.42 * escala, 0.14 * escala, 2.36 * escala, 0.12 * escala, 0.12 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(valla, "FenceRail", malla_rail, Vector3(0.0, 0.44 * escala, 0.0), Vector3(0.0, 0.0, 3.0), mat_madera)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = tam_valla
	col.shape = box_s
	col.position = Vector3(0.0, tam_valla.y * 0.5, 0.0)
	valla.add_child(col)

	return valla


func _construir_ruinas_ancestrales(padre: Node3D, pos: Vector3, escala: float, mat_piedra: Material) -> StaticBody3D:
	var ruinas: StaticBody3D = StaticBody3D.new()
	ruinas.name = "AncestralRuinsTemple"
	ruinas.position = pos
	ruinas.collision_layer = 1
	ruinas.collision_mask = 0
	padre.add_child(ruinas)

	var mat_musgo: Material = _materiales_bioma.get("musgo", mat_piedra)
	var mat_runa: Material = _materiales_bioma.get("runa_azul", mat_piedra)

	# Plinto / basamento octogonal bajo integrado en el terreno
	var plinto_m: MeshInstance3D = MeshInstance3D.new()
	var cyl_plinto: CylinderMesh = CylinderMesh.new()
	cyl_plinto.radial_segments = 8
	cyl_plinto.top_radius = 5.2 * escala
	cyl_plinto.bottom_radius = 5.5 * escala
	cyl_plinto.height = 0.16 * escala
	cyl_plinto.material = mat_piedra
	plinto_m.mesh = cyl_plinto
	plinto_m.position = Vector3(0.0, 0.08 * escala, 0.0)
	ruinas.add_child(plinto_m)

	# 6 Columnas cilíndricas en disposición hexagonal
	var r_cols: float = 3.8 * escala
	var alturas: Array[float] = [3.4 * escala, 1.8 * escala, 3.4 * escala, 2.2 * escala, 3.4 * escala, 1.6 * escala]
	for i: int in range(6):
		var ang: float = float(i) * (TAU / 6.0)
		var px: float = cos(ang) * r_cols
		var pz: float = sin(ang) * r_cols
		var h_col: float = alturas[i]

		var col_malla: MeshInstance3D = MeshInstance3D.new()
		var cyl_col: CylinderMesh = CylinderMesh.new()
		cyl_col.radial_segments = 8
		cyl_col.top_radius = 0.42 * escala
		cyl_col.bottom_radius = 0.48 * escala
		cyl_col.height = h_col
		cyl_col.material = mat_piedra
		col_malla.mesh = cyl_col
		col_malla.position = Vector3(px, h_col * 0.5, pz)
		ruinas.add_child(col_malla)

		var col_shape: CollisionShape3D = CollisionShape3D.new()
		var shape_cyl: CylinderShape3D = CylinderShape3D.new()
		shape_cyl.radius = 0.48 * escala
		shape_cyl.height = h_col
		col_shape.shape = shape_cyl
		col_shape.position = col_malla.position
		ruinas.add_child(col_shape)

	# Dintel biselado sobre las columnas más altas + muros caídos diagonales
	var malla_dintel_r: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.0 * escala, 0.78 * escala, 3.6 * escala, 0.66 * escala, 0.48 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		ruinas, "RuinsBeveledLintel", malla_dintel_r, Vector3(0.0, 3.58 * escala, -r_cols), Vector3.ZERO, mat_piedra
	)
	var malla_muro_caido: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		2.2 * escala, 0.54 * escala, 1.65 * escala, 0.42 * escala, 1.15 * escala, 0.10 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		ruinas, "RuinsBrokenWallL", malla_muro_caido, Vector3(-3.0 * escala, 0.55 * escala, 2.4 * escala), Vector3(0.0, 36.0, -10.0), mat_piedra
	)
	LowPolyModelFactory.agregar_malla_custom(
		ruinas, "RuinsBrokenWallR", malla_muro_caido, Vector3(3.1 * escala, 0.50 * escala, 2.2 * escala), Vector3(0.0, -42.0, 12.0), mat_piedra
	)

	# Bloques caídos y enredaderas musgosas dispersos en el suelo
	for i_b: int in range(4):
		var ang_b: float = float(i_b) * (TAU / 4.0) + 0.35
		var malla_bl: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			0.96 * escala, 0.74 * escala, 0.74 * escala, 0.56 * escala, 0.44 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			ruinas,
			"RuinsMossBlock_%d" % i_b,
			malla_bl,
			Vector3(cos(ang_b) * 2.3 * escala, 0.22 * escala, sin(ang_b) * 2.3 * escala),
			Vector3(6.0, rad_to_deg(ang_b), -8.0),
			mat_musgo
		)

	# Altar central rúnico con gema
	var altar_m: MeshInstance3D = MeshInstance3D.new()
	var cyl_altar: CylinderMesh = CylinderMesh.new()
	cyl_altar.radial_segments = 6
	cyl_altar.top_radius = 0.65 * escala
	cyl_altar.bottom_radius = 0.75 * escala
	cyl_altar.height = 0.85 * escala
	cyl_altar.material = mat_piedra
	altar_m.mesh = cyl_altar
	altar_m.position = Vector3(0.0, 0.42 * escala, 0.0)
	ruinas.add_child(altar_m)

	var obelisco: MeshInstance3D = MeshInstance3D.new()
	var box_ob: BoxMesh = BoxMesh.new()
	box_ob.size = Vector3(0.38 * escala, 1.8 * escala, 0.38 * escala)
	box_ob.material = mat_runa
	obelisco.mesh = box_ob
	obelisco.position = Vector3(0.0, 1.65 * escala, 0.0)
	ruinas.add_child(obelisco)

	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 5.8 * escala, "ruinas")

	return ruinas


func _construir_roca_musgosa(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material, mat_musgo: Material) -> StaticBody3D:
	var roca_nodo: StaticBody3D = StaticBody3D.new()
	roca_nodo.position = pos
	roca_nodo.collision_layer = 1
	roca_nodo.collision_mask = 0
	padre.add_child(roca_nodo)

	var radio_r: float = 1.3 * escala
	var alt_r: float = 1.8 * escala

	var roca_malla: MeshInstance3D = MeshInstance3D.new()
	var cyl_r: CylinderMesh = CylinderMesh.new()
	cyl_r.radial_segments = 7
	cyl_r.bottom_radius = radio_r
	cyl_r.top_radius = radio_r * 0.70
	cyl_r.height = alt_r
	cyl_r.material = mat_roca
	roca_malla.mesh = cyl_r
	roca_malla.position = Vector3(0.0, alt_r * 0.5, 0.0)
	roca_nodo.add_child(roca_malla)

	var col_r: CollisionShape3D = CollisionShape3D.new()
	var shape_r: CylinderShape3D = CylinderShape3D.new()
	shape_r.radius = radio_r * 0.90
	shape_r.height = alt_r
	col_r.shape = shape_r
	col_r.position = roca_malla.position
	roca_nodo.add_child(col_r)

	# Capa de musgo en la parte superior
	var musgo_cap: MeshInstance3D = MeshInstance3D.new()
	var cap_mesh: SphereMesh = SphereMesh.new()
	cap_mesh.radius = radio_r * 0.75
	cap_mesh.height = 0.35 * escala
	cap_mesh.radial_segments = 7
	cap_mesh.rings = 3
	cap_mesh.material = mat_musgo
	musgo_cap.mesh = cap_mesh
	musgo_cap.position = Vector3(0.0, alt_r * 0.98, 0.0)
	roca_nodo.add_child(musgo_cap)

	return roca_nodo


func _construir_tronco_caido(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_blanco: Material) -> StaticBody3D:
	var tronco: StaticBody3D = StaticBody3D.new()
	tronco.position = pos
	tronco.collision_layer = 1
	tronco.collision_mask = 0
	padre.add_child(tronco)

	var largo: float = 3.6 * escala
	var radio: float = 0.38 * escala

	var malla: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.radial_segments = 8
	cyl.bottom_radius = radio
	cyl.top_radius = radio * 0.85
	cyl.height = largo
	cyl.material = mat_madera
	malla.mesh = cyl
	malla.rotation.z = deg_to_rad(90.0)
	malla.position = Vector3(0.0, radio, 0.0)
	tronco.add_child(malla)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = Vector3(largo, radio * 2.0, radio * 2.0)
	col.shape = box_s
	col.position = malla.position
	tronco.add_child(col)

	# 2 hongos de repisa adheridos al tronco
	for h: int in range(2):
		var hongo: MeshInstance3D = MeshInstance3D.new()
		var sph: SphereMesh = SphereMesh.new()
		sph.radius = 0.22 * escala
		sph.height = 0.08 * escala
		sph.material = mat_hongo_blanco
		hongo.mesh = sph
		hongo.position = Vector3((float(h) - 0.5) * 1.4 * escala, radio * 1.5, radio * 0.8)
		tronco.add_child(hongo)

	return tronco


func _construir_laguito_con_puente(padre: Node3D, pos: Vector3, radio: float, mat_agua: Material, mat_madera: Material, mat_roca: Material) -> Node3D:
	var lago_nodo: Node3D = Node3D.new()
	lago_nodo.position = pos
	padre.add_child(lago_nodo)

	# Espejo de agua azul/turquesa a ras de suelo (sin TorusMesh, disco plano a ras de suelo)
	var agua_malla: MeshInstance3D = MeshInstance3D.new()
	var agua_cyl: CylinderMesh = CylinderMesh.new()
	agua_cyl.radial_segments = 20
	agua_cyl.top_radius = radio
	agua_cyl.bottom_radius = radio
	agua_cyl.height = 0.03
	agua_cyl.material = mat_agua
	agua_malla.mesh = agua_cyl
	agua_malla.position = Vector3(0.0, 0.015, 0.0)
	lago_nodo.add_child(agua_malla)

	# 10 a 14 rocas individuales discretas en la orilla
	var cant_rocas: int = _rng.randi_range(10, 14)
	for i: int in range(cant_rocas):
		var ang: float = float(i) * (TAU / float(cant_rocas)) + _rng.randf_range(-0.12, 0.12)
		var roca: MeshInstance3D = MeshInstance3D.new()
		var sph: SphereMesh = SphereMesh.new()
		sph.radius = _rng.randf_range(0.40, 0.58)
		sph.height = _rng.randf_range(0.32, 0.44)
		sph.radial_segments = 6
		sph.rings = 3
		sph.material = mat_roca
		roca.mesh = sph
		roca.position = Vector3(cos(ang) * radio * 1.02, 0.10, sin(ang) * radio * 1.02)
		lago_nodo.add_child(roca)

	# Puente de madera cruzando el agua de orilla a orilla
	var largo_p: float = radio * 2.2
	var ancho_p: float = 3.2
	var puente: StaticBody3D = StaticBody3D.new()
	puente.name = "WoodenPondBridge"
	puente.position = Vector3(0.0, 0.16, 0.0)
	puente.collision_layer = 1
	puente.collision_mask = 0
	lago_nodo.add_child(puente)

	var puente_malla: MeshInstance3D = MeshInstance3D.new()
	var p_box: BoxMesh = BoxMesh.new()
	p_box.size = Vector3(ancho_p, 0.20, largo_p)
	p_box.material = mat_madera
	puente_malla.mesh = p_box
	puente.add_child(puente_malla)

	var puente_col: CollisionShape3D = CollisionShape3D.new()
	var shape_p: BoxShape3D = BoxShape3D.new()
	shape_p.size = Vector3(ancho_p, 0.20, largo_p)
	puente_col.shape = shape_p
	puente.add_child(puente_col)

	# Rampas suaves en los extremos para acceso fluido
	for offset_ext: float in [-largo_p * 0.5, largo_p * 0.5]:
		var rampa_m: MeshInstance3D = MeshInstance3D.new()
		var r_box: BoxMesh = BoxMesh.new()
		r_box.size = Vector3(ancho_p, 0.14, 1.4)
		r_box.material = mat_madera
		rampa_m.mesh = r_box
		rampa_m.position = Vector3(0.0, -0.06, offset_ext + (-0.5 if offset_ext < 0.0 else 0.5))
		puente.add_child(rampa_m)

	# En Bosque: nenúfares flotantes, flores de loto y 2 faroles de orilla junto al puente
	if bioma_mapa == "Bosque":
		var mat_nen: Material = _materiales_bioma.get("nenufar", _materiales_bioma["musgo"])
		var mat_fl: Material = _materiales_bioma.get("flor", _materiales_bioma["luz_calida"])
		var mat_luz: Material = _materiales_bioma.get("luz_calida", mat_roca)
		for idx_n: int in range(6):
			var ang_n: float = float(idx_n) * (TAU / 6.0) + 0.45
			var dist_n: float = radio * _rng.randf_range(0.35, 0.76)
			var pos_n: Vector3 = Vector3(cos(ang_n) * dist_n, 0.036, sin(ang_n) * dist_n)
			if absf(pos_n.x) < 1.9:
				pos_n.x = 2.3 if pos_n.x >= 0.0 else -2.3
			var nen: MeshInstance3D = MeshInstance3D.new()
			nen.name = "PondLilyPad_%d" % idx_n
			var cyl_n: CylinderMesh = CylinderMesh.new()
			cyl_n.radial_segments = 7
			cyl_n.top_radius = _rng.randf_range(0.34, 0.52)
			cyl_n.bottom_radius = cyl_n.top_radius * 0.92
			cyl_n.height = 0.025
			cyl_n.material = mat_nen
			nen.mesh = cyl_n
			nen.position = pos_n
			lago_nodo.add_child(nen)
			if idx_n % 2 == 0:
				var flor_l: MeshInstance3D = MeshInstance3D.new()
				var pm_fl: PrismMesh = PrismMesh.new()
				pm_fl.size = Vector3(0.20, 0.16, 0.20)
				pm_fl.material = mat_fl
				flor_l.mesh = pm_fl
				flor_l.position = pos_n + Vector3(0.0, 0.09, 0.0)
				lago_nodo.add_child(flor_l)
		_construir_farol_runico(lago_nodo, Vector3(2.2, 0.0, -radio - 0.8), mat_roca, mat_luz)
		_construir_farol_runico(lago_nodo, Vector3(-2.2, 0.0, radio + 0.8), mat_roca, mat_luz)

	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), radio + 1.2, "laguito")
	_registrar_corredor_ocupado(
		Vector2(pos_glob.x, pos_glob.z - largo_p * 0.5),
		Vector2(pos_glob.x, pos_glob.z + largo_p * 0.5),
		ancho_p * 0.5 + 0.5,
		"puente_laguito"
	)

	return lago_nodo


func _construir_cueva_organica_acantilado(padre: Node3D, pos: Vector3, escala: float = 1.0, bioma: String = "") -> StaticBody3D:
	var cueva: StaticBody3D = StaticBody3D.new()
	cueva.name = "OrganicCliffCave"
	cueva.position = pos
	cueva.collision_layer = 1
	cueva.collision_mask = 0
	padre.add_child(cueva)

	var mat_roca: Material = _materiales_bioma.get("roca", null)
	if mat_roca == null:
		var st_mat: StandardMaterial3D = StandardMaterial3D.new()
		st_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		st_mat.albedo_color = Color(0.25, 0.24, 0.26, 1.0)
		mat_roca = st_mat

	# Hemisferio negro unshaded al fondo para profundidad abismal (SphereMesh, sin BoxMesh)
	var mat_fondo: StandardMaterial3D = StandardMaterial3D.new()
	mat_fondo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_fondo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_fondo.albedo_color = Color(0.02, 0.02, 0.03, 1.0)

	var fondo_malla: MeshInstance3D = MeshInstance3D.new()
	fondo_malla.name = "AbyssalDepthHemisphere"
	var sph_f: SphereMesh = SphereMesh.new()
	sph_f.radial_segments = 12
	sph_f.rings = 6
	sph_f.radius = 4.2 * escala
	sph_f.height = 4.2 * escala
	sph_f.material = mat_fondo
	fondo_malla.mesh = sph_f
	fondo_malla.position = Vector3(0.0, 2.0 * escala, -2.5 * escala)
	cueva.add_child(fondo_malla)

	# 16 peñascos poligonales formando el arco abovedado (SphereMesh + CylinderMesh)
	for i_b: int in range(16):
		var prog: float = float(i_b) / 15.0
		var ang_arco: float = lerpf(0.0, PI, prog)
		var rad_arco: float = 3.6 * escala
		var px: float = -cos(ang_arco) * rad_arco
		var py: float = maxf(0.6 * escala, sin(ang_arco) * (rad_arco * 1.15))
		var pz: float = sin(prog * PI * 2.0) * (0.6 * escala)

		var pos_b: Vector3 = Vector3(px, py, pz)
		var radio_b: float = (1.2 + sin(prog * PI) * 0.45) * escala
		var es_cilindro: bool = (i_b % 3 == 0)

		var m_b: MeshInstance3D = MeshInstance3D.new()
		m_b.name = "VaultBoulder_%d" % i_b
		if es_cilindro:
			var cil: CylinderMesh = CylinderMesh.new()
			cil.radial_segments = 7
			cil.top_radius = radio_b * 0.95
			cil.bottom_radius = radio_b * 1.05
			cil.height = radio_b * 1.4
			cil.material = mat_roca
			m_b.mesh = cil
		else:
			var sph: SphereMesh = SphereMesh.new()
			sph.radial_segments = 7
			sph.rings = 4
			sph.radius = radio_b
			sph.height = radio_b * 1.6
			sph.material = mat_roca
			m_b.mesh = sph

		m_b.position = pos_b
		cueva.add_child(m_b)

		var col_b: CollisionShape3D = CollisionShape3D.new()
		var s_sph: SphereShape3D = SphereShape3D.new()
		s_sph.radius = radio_b * 0.92
		col_b.shape = s_sph
		col_b.position = pos_b
		cueva.add_child(col_b)

	# 5 estalactitas colgando del borde superior (CylinderMesh conico inverso)
	for idx_eta: int in range(5):
		var prog_e: float = float(idx_eta + 1) / 6.0
		var ang_e: float = lerpf(0.35, PI - 0.35, prog_e)
		var pos_eta: Vector3 = Vector3(-cos(ang_e) * 3.1 * escala, 3.8 * escala, -0.4 * escala)
		var m_eta: MeshInstance3D = MeshInstance3D.new()
		m_eta.name = "Stalactite_%d" % idx_eta
		var c_eta: CylinderMesh = CylinderMesh.new()
		c_eta.radial_segments = 6
		c_eta.top_radius = 0.28 * escala
		c_eta.bottom_radius = 0.04 * escala
		c_eta.height = 1.35 * escala
		c_eta.material = mat_roca
		m_eta.mesh = c_eta
		m_eta.position = pos_eta
		cueva.add_child(m_eta)

	# 4 estalagmitas emergiendo en los laterales (CylinderMesh conico)
	var x_estalag: Array[float] = [-2.8 * escala, -2.1 * escala, 2.1 * escala, 2.8 * escala]
	for idx_agm: int in range(x_estalag.size()):
		var pos_agm: Vector3 = Vector3(x_estalag[idx_agm], 0.7 * escala, 0.2 * escala)
		var m_agm: MeshInstance3D = MeshInstance3D.new()
		m_agm.name = "Stalagmite_%d" % idx_agm
		var c_agm: CylinderMesh = CylinderMesh.new()
		c_agm.radial_segments = 6
		c_agm.top_radius = 0.04 * escala
		c_agm.bottom_radius = 0.32 * escala
		c_agm.height = 1.4 * escala
		c_agm.material = mat_roca
		m_agm.mesh = c_agm
		m_agm.position = pos_agm
		cueva.add_child(m_agm)

	# Color de cristales según bioma (ámbar en Bosque, cian hielo en Montañas, naranja magma en Volcán)
	var col_cristal: Color = Color(0.95, 0.65, 0.15, 1.0)
	var b_act: String = bioma if not bioma.is_empty() else bioma_mapa
	if b_act == "Montanas":
		col_cristal = Color(0.20, 0.85, 1.0, 1.0)
	elif b_act == "Volcan":
		col_cristal = Color(1.0, 0.40, 0.05, 1.0)

	var mat_cristal: StandardMaterial3D = StandardMaterial3D.new()
	mat_cristal.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_cristal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_cristal.albedo_color = col_cristal

	# 6 racimos de cristales internos (CylinderMesh)
	var pos_cristales: Array[Vector3] = [
		Vector3(-1.8 * escala, 0.6 * escala, -1.2 * escala),
		Vector3(-1.1 * escala, 0.5 * escala, -1.6 * escala),
		Vector3(-0.4 * escala, 0.4 * escala, -1.8 * escala),
		Vector3(0.4 * escala, 0.4 * escala, -1.8 * escala),
		Vector3(1.1 * escala, 0.5 * escala, -1.6 * escala),
		Vector3(1.8 * escala, 0.6 * escala, -1.2 * escala),
	]
	for idx_cr: int in range(pos_cristales.size()):
		var p_cr: Vector3 = pos_cristales[idx_cr]
		var m_cr: MeshInstance3D = MeshInstance3D.new()
		m_cr.name = "CrystalCluster_%d" % idx_cr
		var cil_cr: CylinderMesh = CylinderMesh.new()
		cil_cr.radial_segments = 6
		cil_cr.top_radius = 0.08 * escala
		cil_cr.bottom_radius = 0.22 * escala
		cil_cr.height = 1.1 * escala
		cil_cr.material = mat_cristal
		m_cr.mesh = cil_cr
		m_cr.position = p_cr
		m_cr.rotation.z = (p_cr.x * 0.12)
		cueva.add_child(m_cr)

	# OmniLight3D interna sin sombras
	var luz: OmniLight3D = OmniLight3D.new()
	luz.name = "CaveCrystalOmniLight"
	luz.shadow_enabled = false
	luz.omni_range = 8.5 * escala
	luz.light_color = col_cristal
	luz.light_energy = 1.35
	luz.position = Vector3(0.0, 1.8 * escala, -1.2 * escala)
	cueva.add_child(luz)

	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 5.6 * escala, "cueva")
	return cueva


func _construir_cueva_rocosa(padre: Node3D, pos: Vector3, escala: float, _mat_roca: Material) -> StaticBody3D:
	return _construir_cueva_organica_acantilado(padre, pos, escala, bioma_mapa)


# ============================================================================
# CONSTRUCTORES ESPECÍFICOS DE MONTAÑAS Y NIEVE (NIVEL 2)
# ============================================================================

func _construir_tramo_rio_helado(padre: Node3D, pos: Vector3, escala: float = 1.0, con_puente: bool = true) -> Node3D:
	var rio_raiz: Node3D = Node3D.new()
	rio_raiz.name = "FrozenRiverSegment"
	rio_raiz.position = pos
	padre.add_child(rio_raiz)
	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 5.8 * escala, "rio_helado")

	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]

	var cuerpo_hielo: StaticBody3D = StaticBody3D.new()
	cuerpo_hielo.name = "IceSurfaceBody"
	cuerpo_hielo.collision_layer = 1
	cuerpo_hielo.collision_mask = 0
	cuerpo_hielo.position = Vector3(0.0, 0.01, 0.0)
	cuerpo_hielo.add_to_group(&"ice_surfaces")
	rio_raiz.add_child(cuerpo_hielo)

	var radio_lago: float = 5.4 * escala
	var malla_hielo: MeshInstance3D = MeshInstance3D.new()
	var cyl_hielo: CylinderMesh = CylinderMesh.new()
	cyl_hielo.radial_segments = 12
	cyl_hielo.top_radius = radio_lago
	cyl_hielo.bottom_radius = radio_lago * 1.04
	cyl_hielo.height = 0.08
	cyl_hielo.material = mat_hielo
	malla_hielo.mesh = cyl_hielo
	cuerpo_hielo.add_child(malla_hielo)

	# Grietas glaciares brillantes sobre la placa de hielo
	for idx_g: int in range(3):
		var ang_g: float = float(idx_g) * 1.15 + 0.35
		var malla_gr: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			radio_lago * 1.15, 0.14 * escala, radio_lago * 0.95, 0.08 * escala, 0.018
		)
		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_hielo,
			"IceCrack_%d" % idx_g,
			malla_gr,
			Vector3(cos(ang_g) * radio_lago * 0.18, 0.048, sin(ang_g) * radio_lago * 0.18),
			Vector3(0.0, rad_to_deg(ang_g), 0.0),
			mat_cristal
		)

	var col_hielo: CollisionShape3D = CollisionShape3D.new()
	var shape_hielo: CylinderShape3D = CylinderShape3D.new()
	shape_hielo.radius = radio_lago
	shape_hielo.height = 0.10
	col_hielo.shape = shape_hielo
	cuerpo_hielo.add_child(col_hielo)

	# Area3D detectora para deslizamiento continuo sobre hielo
	var area_hielo: Area3D = Area3D.new()
	area_hielo.name = "IceSurfaceZone"
	area_hielo.collision_layer = 0
	area_hielo.collision_mask = 2
	area_hielo.monitoring = true
	area_hielo.monitorable = false
	area_hielo.position = Vector3(0.0, 0.15, 0.0)
	area_hielo.add_to_group(&"ice_surfaces")
	rio_raiz.add_child(area_hielo)

	var col_area: CollisionShape3D = CollisionShape3D.new()
	var shape_area: CylinderShape3D = CylinderShape3D.new()
	shape_area.radius = radio_lago
	shape_area.height = 1.0
	col_area.shape = shape_area
	area_hielo.add_child(col_area)

	# Rocas facetadas nevadas en las orillas del río/lago helado
	for i: int in range(6):
		var ang_o: float = float(i) * (TAU / 6.0) + 0.35
		var pos_orilla: Vector3 = Vector3(cos(ang_o) * (radio_lago * 0.96), 0.24 * escala, sin(ang_o) * (radio_lago * 0.96))
		var malla_ro: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			1.05 * escala, 0.88 * escala, 0.62 * escala, 0.50 * escala, 0.54 * escala, 0.08 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			rio_raiz,
			"IceShoreRock_%d" % i,
			malla_ro,
			pos_orilla,
			Vector3(0.0, rad_to_deg(ang_o) + 25.0, 8.0 if (i % 2 == 0) else -8.0),
			mat_roca if (i % 2 == 0) else mat_roca_osc
		)
		var malla_cap: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			0.72 * escala, 0.60 * escala, 0.44 * escala, 0.36 * escala, 0.16 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			rio_raiz,
			"IceShoreSnow_%d" % i,
			malla_cap,
			pos_orilla + Vector3(0.0, 0.28 * escala, 0.0),
			Vector3(0.0, rad_to_deg(ang_o) + 25.0, 0.0),
			mat_nieve
		)

	# Puente bajo de piedra enana opcional sobre el hielo
	if con_puente:
		var puente_enano: StaticBody3D = StaticBody3D.new()
		puente_enano.name = "DwarvenStoneBridge"
		puente_enano.collision_layer = 1
		puente_enano.collision_mask = 0
		rio_raiz.add_child(puente_enano)

		var tam_puente: Vector3 = Vector3(2.8, 0.26, radio_lago * 2.05)
		var malla_p_trap: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			tam_puente.x * 1.06, tam_puente.z, tam_puente.x, tam_puente.z * 0.98, tam_puente.y
		)
		LowPolyModelFactory.agregar_malla_custom(
			puente_enano, "DwarvenBridgeDeck", malla_p_trap, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, mat_roca
		)
		for lado_b: float in [-1.0, 1.0]:
			var malla_bord: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
				0.28, tam_puente.z * 0.94, 0.20, tam_puente.z * 0.90, 0.30
			)
			LowPolyModelFactory.agregar_malla_custom(
				puente_enano,
				"DwarvenBridgeCurb_%s" % ("L" if lado_b < 0.0 else "R"),
				malla_bord,
				Vector3(lado_b * (tam_puente.x * 0.46), 0.34, 0.0),
				Vector3.ZERO,
				mat_roca_osc
			)

		var col_p: CollisionShape3D = CollisionShape3D.new()
		var shape_p: BoxShape3D = BoxShape3D.new()
		shape_p.size = tam_puente
		col_p.shape = shape_p
		col_p.position = Vector3(0.0, 0.14, 0.0)
		puente_enano.add_child(col_p)

	return rio_raiz


func _construir_pino_helado(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var pino: StaticBody3D = StaticBody3D.new()
	pino.name = "FrostedPine"
	pino.collision_layer = 1
	pino.collision_mask = 0
	pino.position = pos
	padre.add_child(pino)

	var mat_tronco: Material = _materiales_bioma["madera"]
	var mat_pino: Material = _materiales_bioma["pino_frio"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]

	var h_tronco: float = 2.7 * escala
	var r_tronco: float = 0.42 * escala
	var incl_x: float = _rng.randf_range(-4.5, 4.5)
	var incl_z: float = _rng.randf_range(-4.5, 4.5)
	var yaw_pino: float = _rng.randf_range(0.0, 360.0)

	# Tronco facetado ligeramente inclinado + 3 raíces prismáticas diagonales
	var malla_tronco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		r_tronco * 2.15, r_tronco * 2.15, r_tronco * 1.40, r_tronco * 1.40, h_tronco, 0.08 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		pino, "PineTrunkMesh", malla_tronco, Vector3(0.0, h_tronco * 0.48, 0.0), Vector3(incl_x, yaw_pino, incl_z), mat_tronco
	)

	var malla_raiz: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.36 * escala, 0.85 * escala, 0.18 * escala, 0.34 * escala, 0.52 * escala, -0.22 * escala
	)
	for idx_r: int in range(3):
		var ang_r: float = deg_to_rad(yaw_pino + float(idx_r) * 120.0)
		LowPolyModelFactory.agregar_malla_custom(
			pino,
			"PineRoot_%d" % idx_r,
			malla_raiz,
			Vector3(cos(ang_r) * 0.48 * escala, 0.24 * escala, sin(ang_r) * 0.48 * escala),
			Vector3(0.0, -rad_to_deg(ang_r) + 90.0, 0.0),
			mat_tronco
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape_c: CylinderShape3D = CylinderShape3D.new()
	shape_c.radius = r_tronco * 1.05
	shape_c.height = h_tronco + 1.8 * escala
	col.shape = shape_c
	col.position = Vector3(0.0, (h_tronco + 1.8 * escala) * 0.5, 0.0)
	pino.add_child(col)

	# 4 niveles piramidales asimétricos facetados con manto diagonal de nieve sobre cada capa
	var alturas_niv: Array[float] = [2.35, 3.55, 4.65, 5.65]
	var anchos_niv: Array[float] = [3.65, 2.95, 2.20, 1.42]
	var largos_niv: Array[float] = [1.95, 1.75, 1.50, 1.25]

	for i: int in range(4):
		var a_inf: float = anchos_niv[i] * escala
		var a_sup: float = (0.34 if i < 3 else 0.12) * escala
		var h_niv: float = largos_niv[i] * escala
		var yaw_n: float = yaw_pino + float(i) * 32.0
		var tilt_n: float = (5.0 if i % 2 == 0 else -5.0)
		var off_x: float = sin(float(i) * 1.6) * 0.12 * escala
		var off_z: float = cos(float(i) * 1.3) * 0.10 * escala
		var y_niv: float = alturas_niv[i] * escala

		var malla_copa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			a_inf, a_inf * 0.92, a_sup, a_sup * 0.92, h_niv, 0.14 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			pino,
			"PineFoliageTier_%d" % i,
			malla_copa,
			Vector3(off_x, y_niv, off_z),
			Vector3(incl_x + tilt_n * 0.5, yaw_n, incl_z + tilt_n),
			mat_pino
		)

		var malla_manto: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			a_inf * 0.88, a_inf * 0.82, a_sup * 0.85, a_sup * 0.80, h_niv * 0.44, 0.16 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			pino,
			"PineSnowMantle_%d" % i,
			malla_manto,
			Vector3(off_x + 0.04 * escala, y_niv + h_niv * 0.30, off_z),
			Vector3(incl_x + tilt_n * 0.6, yaw_n + 14.0, incl_z + tilt_n * 1.2),
			mat_nieve
		)

	return pino


func _construir_arbusto_nevado_camuflaje(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var arbusto: StaticBody3D = StaticBody3D.new()
	arbusto.name = "SnowCamouflageBush"
	# Sin colisión bloqueante para el jugador ni para el Wendigo
	arbusto.collision_layer = 0
	arbusto.collision_mask = 0
	arbusto.position = pos
	arbusto.add_to_group(&"snow_bushes")
	arbusto.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)
	padre.add_child(arbusto)

	var mat_pino: Material = _materiales_bioma["pino_frio"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]

	# Clúster orgánico de 4 volúmenes facetados de follaje oscuro cubiertos por placas diagonales de nieve + 4 bayas cian
	var configs_lobulos: Array[Dictionary] = [
		{"pos": Vector3(0.0, 0.52, 0.0), "w": 1.48, "h": 0.96, "rot": Vector3(6.0, 14.0, -5.0)},
		{"pos": Vector3(0.56, 0.40, 0.34), "w": 1.12, "h": 0.78, "rot": Vector3(-8.0, 48.0, 12.0)},
		{"pos": Vector3(-0.52, 0.42, 0.30), "w": 1.08, "h": 0.80, "rot": Vector3(10.0, -34.0, -10.0)},
		{"pos": Vector3(0.06, 0.38, -0.54), "w": 1.04, "h": 0.74, "rot": Vector3(-12.0, 76.0, 6.0)},
	]
	for i: int in range(configs_lobulos.size()):
		var cfg: Dictionary = configs_lobulos[i]
		var w_lob: float = float(cfg["w"]) * escala
		var h_lob: float = float(cfg["h"]) * escala
		var p_lob: Vector3 = (cfg["pos"] as Vector3) * escala
		var r_lob: Vector3 = cfg["rot"] as Vector3

		var malla_f: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			w_lob, w_lob * 0.90, w_lob * 0.56, w_lob * 0.52, h_lob, 0.08 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			arbusto, "SnowBushFoliage_%d" % i, malla_f, p_lob, r_lob, mat_pino
		)

		var malla_n: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			w_lob * 0.76, w_lob * 0.70, w_lob * 0.36, w_lob * 0.32, h_lob * 0.32, 0.10 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			arbusto,
			"SnowBushCap_%d" % i,
			malla_n,
			p_lob + Vector3(0.0, h_lob * 0.40, 0.0),
			r_lob + Vector3(4.0, 18.0, 0.0),
			mat_nieve
		)

		var ang_baya: float = float(i) * (TAU / 4.0) + 0.55
		var pos_baya: Vector3 = Vector3(cos(ang_baya) * 0.62 * escala, (0.62 + float(i % 2) * 0.14) * escala, sin(ang_baya) * 0.62 * escala)
		var malla_baya: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			0.14 * escala, 0.14 * escala, 0.07 * escala, 0.07 * escala, 0.16 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			arbusto, "SnowBushFrostBerry_%d" % i, malla_baya, pos_baya, Vector3(12.0, rad_to_deg(ang_baya), 0.0), mat_cristal
		)

	return arbusto


func _construir_estructura_enana_nieve(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:
	var campamento: Node3D = Node3D.new()
	campamento.name = "DwarvenSnowStructure"
	campamento.position = pos
	padre.add_child(campamento)
	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 8.5 * escala, "estructura_enana")

	var mat_piedra: Material = _materiales_bioma["roca"]
	var mat_piedra_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_luz: Material = _materiales_bioma["luz_calida"]
	var mat_fuego: Material = _materiales_bioma["fuego"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]
	var mat_runa: Material = _materiales_bioma["runa_azul"]
	var mat_bronce: Material = _materiales_bioma.get("bronce_enano", mat_madera)
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", mat_piedra_osc)

	# 1. Portada rúnica enana con columnas biseladas, dintel inclinado, escudo/runas y techo nevado
	var cuerpo_muro: StaticBody3D = StaticBody3D.new()
	cuerpo_muro.name = "DwarvenMineGate"
	cuerpo_muro.collision_layer = 1
	cuerpo_muro.collision_mask = 0
	campamento.add_child(cuerpo_muro)

	var malla_pilar: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.45 * escala, 1.65 * escala, 1.02 * escala, 1.25 * escala, 3.35 * escala, 0.10 * escala
	)
	var malla_capitel: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.25 * escala, 1.45 * escala, 1.52 * escala, 1.65 * escala, 0.36 * escala
	)
	for lado_p: float in [-1.0, 1.0]:
		var p_pil: Vector3 = Vector3(lado_p * 2.6 * escala, 1.68 * escala, -2.0 * escala)
		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_muro,
			"GatePillar_%s" % ("L" if lado_p < 0.0 else "R"),
			malla_pilar,
			p_pil,
			Vector3(0.0, 0.0, -lado_p * 5.0),
			mat_piedra
		)
		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_muro,
			"GateCapital_%s" % ("L" if lado_p < 0.0 else "R"),
			malla_capitel,
			Vector3(lado_p * 2.52 * escala, 3.38 * escala, -2.0 * escala),
			Vector3.ZERO,
			mat_piedra_osc
		)
		var col_pil: CollisionShape3D = CollisionShape3D.new()
		var shape_pil: BoxShape3D = BoxShape3D.new()
		shape_pil.size = Vector3(1.35, 3.4, 1.55) * escala
		col_pil.shape = shape_pil
		col_pil.position = p_pil
		cuerpo_muro.add_child(col_pil)

	# Dintel trapezoidal inclinado, gablete nevado y escudo rúnico enano grabado
	var malla_dintel: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		7.0 * escala, 1.80 * escala, 6.2 * escala, 1.55 * escala, 0.78 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_muro, "GateBeveledLintel", malla_dintel, Vector3(0.0, 3.72 * escala, -2.0 * escala), Vector3.ZERO, mat_madera
	)
	var malla_gablete: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.6 * escala, 1.75 * escala, 2.6 * escala, 1.15 * escala, 1.05 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_muro, "GateGableStone", malla_gablete, Vector3(0.0, 4.46 * escala, -2.0 * escala), Vector3.ZERO, mat_piedra_osc
	)
	var malla_techo_n: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.9 * escala, 1.92 * escala, 2.5 * escala, 1.25 * escala, 0.34 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_muro, "GateSnowCap", malla_techo_n, Vector3(0.0, 5.06 * escala, -1.96 * escala), Vector3(6.0, 0.0, 0.0), mat_nieve
	)
	# Escudo rúnico enano en el frente del dintel
	var malla_escudo: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.72 * escala, 0.22 * escala, 1.15 * escala, 0.26 * escala, 1.10 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_muro, "GateDwarfShield", malla_escudo, Vector3(0.0, 3.85 * escala, -1.06 * escala), Vector3(-6.0, 0.0, 0.0), mat_bronce
	)
	var malla_runa: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(
		0.26 * escala, 0.14 * escala, 0.12 * escala, 0.32 * escala, 0.28 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_muro, "GateRuneEmblem", malla_runa, Vector3(0.0, 3.62 * escala, -0.92 * escala), Vector3.ZERO, mat_runa
	)

	# 2. Yunque enano facetado sobre pedestal de piedra
	var yunque: StaticBody3D = StaticBody3D.new()
	yunque.name = "DwarvenAnvil"
	yunque.collision_layer = 1
	yunque.collision_mask = 0
	yunque.position = Vector3(-1.8 * escala, 0.0, 1.8 * escala)
	campamento.add_child(yunque)

	LowPolyModelFactory.agregar_malla_custom(
		yunque, "AnvilStoneBase", LowPolyModelFactory.crear_prisma_trapezoidal(1.12 * escala, 0.86 * escala, 0.86 * escala, 0.68 * escala, 0.36 * escala),
		Vector3(0.0, 0.18 * escala, 0.0), Vector3.ZERO, mat_piedra
	)
	LowPolyModelFactory.agregar_malla_custom(
		yunque, "AnvilIronWaist", LowPolyModelFactory.crear_prisma_trapezoidal(0.68 * escala, 0.44 * escala, 0.54 * escala, 0.36 * escala, 0.32 * escala),
		Vector3(0.0, 0.50 * escala, 0.0), Vector3.ZERO, mat_hierro
	)
	LowPolyModelFactory.agregar_malla_custom(
		yunque, "AnvilIronTop", LowPolyModelFactory.crear_prisma_trapezoidal(0.84 * escala, 0.46 * escala, 1.24 * escala, 0.56 * escala, 0.28 * escala),
		Vector3(0.0, 0.78 * escala, 0.0), Vector3.ZERO, mat_hierro
	)
	LowPolyModelFactory.agregar_malla_custom(
		yunque, "AnvilHorn", LowPolyModelFactory.crear_hoja_biselada(0.26 * escala, 0.06 * escala, 0.22 * escala, 0.20 * escala, 0.28 * escala),
		Vector3(0.56 * escala, 0.80 * escala, 0.0), Vector3(0.0, 0.0, -90.0), mat_bronce
	)

	var col_y: CollisionShape3D = CollisionShape3D.new()
	var shape_y: BoxShape3D = BoxShape3D.new()
	shape_y.size = Vector3(1.15, 0.95, 0.76) * escala
	col_y.shape = shape_y
	col_y.position = Vector3(0.0, 0.47 * escala, 0.0)
	yunque.add_child(col_y)

	# 3. Brasero enano facetado con llama unshaded (sin OmniLight3D extra)
	var brasero: StaticBody3D = StaticBody3D.new()
	brasero.name = "DwarvenBrazier"
	brasero.collision_layer = 1
	brasero.collision_mask = 0
	brasero.position = Vector3(2.0 * escala, 0.0, 1.8 * escala)
	campamento.add_child(brasero)

	LowPolyModelFactory.agregar_malla_custom(
		brasero, "BrazierPedestal", LowPolyModelFactory.crear_prisma_trapezoidal(0.92 * escala, 0.92 * escala, 0.64 * escala, 0.64 * escala, 0.76 * escala),
		Vector3(0.0, 0.38 * escala, 0.0), Vector3.ZERO, mat_piedra_osc
	)
	LowPolyModelFactory.agregar_malla_custom(
		brasero, "BrazierIronBowl", LowPolyModelFactory.crear_prisma_trapezoidal(0.68 * escala, 0.68 * escala, 1.06 * escala, 1.06 * escala, 0.38 * escala),
		Vector3(0.0, 0.92 * escala, 0.0), Vector3.ZERO, mat_hierro
	)
	LowPolyModelFactory.agregar_malla_custom(
		brasero, "BrazierFlameOuter", LowPolyModelFactory.crear_hoja_biselada(0.46 * escala, 0.14 * escala, 0.42 * escala, 0.32 * escala, 0.56 * escala),
		Vector3(0.0, 1.08 * escala, 0.0), Vector3(0.0, 20.0, 0.0), mat_fuego
	)
	LowPolyModelFactory.agregar_malla_custom(
		brasero, "BrazierFlameCore", LowPolyModelFactory.crear_hoja_biselada(0.28 * escala, 0.08 * escala, 0.26 * escala, 0.24 * escala, 0.42 * escala),
		Vector3(0.0, 1.12 * escala, 0.0), Vector3(0.0, 65.0, 0.0), mat_luz
	)

	var col_b: CollisionShape3D = CollisionShape3D.new()
	var shape_b: CylinderShape3D = CylinderShape3D.new()
	shape_b.radius = 0.54 * escala
	shape_b.height = 1.15 * escala
	col_b.shape = shape_b
	col_b.position = Vector3(0.0, 0.58 * escala, 0.0)
	brasero.add_child(col_b)

	# 4. Racimo cristalino luminiscente junto a la mina
	LowPolyModelFactory.agregar_malla_custom(
		campamento, "GateCrystalMain", LowPolyModelFactory.crear_hoja_biselada(0.42 * escala, 0.18 * escala, 0.36 * escala, 0.55 * escala, 0.72 * escala),
		Vector3(3.45 * escala, 0.10 * escala, -1.15 * escala), Vector3(8.0, 24.0, -18.0), mat_cristal
	)
	LowPolyModelFactory.agregar_malla_custom(
		campamento, "GateCrystalSub", LowPolyModelFactory.crear_hoja_biselada(0.28 * escala, 0.12 * escala, 0.24 * escala, 0.34 * escala, 0.48 * escala),
		Vector3(3.75 * escala, 0.08 * escala, -0.78 * escala), Vector3(-14.0, -18.0, -32.0), mat_runa
	)

	return campamento


func _construir_aguja_hielo_glaciar(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var aguja: StaticBody3D = StaticBody3D.new()
	aguja.name = "GlacierIceSpire"
	aguja.collision_layer = 1
	aguja.collision_mask = 0
	aguja.position = pos
	padre.add_child(aguja)

	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]

	# Base rocosa facetada con borde nevado
	var yaw_a: float = _rng.randf_range(0.0, 360.0)
	LowPolyModelFactory.agregar_malla_custom(
		aguja, "SpireRockBase", LowPolyModelFactory.crear_prisma_trapezoidal(2.55 * escala, 2.35 * escala, 1.72 * escala, 1.56 * escala, 1.05 * escala, 0.14 * escala),
		Vector3(0.0, 0.52 * escala, 0.0), Vector3(0.0, yaw_a, 0.0), mat_roca_osc
	)
	LowPolyModelFactory.agregar_malla_custom(
		aguja, "SpireRockShoulder", LowPolyModelFactory.crear_prisma_trapezoidal(1.95 * escala, 1.80 * escala, 1.35 * escala, 1.20 * escala, 0.52 * escala),
		Vector3(0.18 * escala, 0.98 * escala, -0.10 * escala), Vector3(0.0, yaw_a + 32.0, 6.0), mat_roca
	)
	LowPolyModelFactory.agregar_malla_custom(
		aguja, "SpireSnowRim", LowPolyModelFactory.crear_prisma_trapezoidal(1.75 * escala, 1.62 * escala, 1.25 * escala, 1.15 * escala, 0.22 * escala),
		Vector3(-0.10 * escala, 1.12 * escala, 0.08 * escala), Vector3(5.0, yaw_a, -5.0), mat_nieve
	)

	# Racimo de 3 prismas trapezoidales inclinados en ángulos divergentes
	var datos_agujas: Array[Dictionary] = [
		{"pos": Vector3(0.0, 2.45, 0.0), "w_inf": 1.18, "w_sup": 0.14, "h": 3.85, "rot": Vector3(6.0, yaw_a, -8.0)},
		{"pos": Vector3(-0.68, 1.88, 0.34), "w_inf": 0.88, "w_sup": 0.12, "h": 2.75, "rot": Vector3(14.0, yaw_a + 48.0, 24.0)},
		{"pos": Vector3(0.66, 1.72, -0.32), "w_inf": 0.82, "w_sup": 0.10, "h": 2.45, "rot": Vector3(-16.0, yaw_a - 36.0, -26.0)},
	]
	for idx_s: int in range(datos_agujas.size()):
		var ds: Dictionary = datos_agujas[idx_s]
		var wi: float = float(ds["w_inf"]) * escala
		var ws: float = float(ds["w_sup"]) * escala
		var hs: float = float(ds["h"]) * escala
		var malla_sp: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(wi, wi * 0.86, ws, ws * 0.86, hs, 0.16 * escala)
		LowPolyModelFactory.agregar_malla_custom(
			aguja, "IceSpirePrism_%d" % idx_s, malla_sp, (ds["pos"] as Vector3) * escala, ds["rot"] as Vector3, mat_hielo
		)

	# Cristal interior brillante (SHADING_MODE_UNSHADED) entre los 3 prismas
	LowPolyModelFactory.agregar_malla_custom(
		aguja, "IceSpireGlowCore", LowPolyModelFactory.crear_hoja_biselada(0.52 * escala, 0.22 * escala, 0.48 * escala, 0.95 * escala, 1.15 * escala),
		Vector3(0.08 * escala, 0.95 * escala, 0.12 * escala), Vector3(-6.0, yaw_a + 22.0, 10.0), mat_cristal
	)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape_c: CylinderShape3D = CylinderShape3D.new()
	shape_c.radius = 1.20 * escala
	shape_c.height = 4.0 * escala
	col.shape = shape_c
	col.position = Vector3(0.0, 2.0 * escala, 0.0)
	aguja.add_child(col)

	return aguja


func _construir_cascada_congelada(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:
	var cascada_raiz: Node3D = Node3D.new()
	cascada_raiz.name = "FrozenWaterfallMonument"
	cascada_raiz.position = pos
	padre.add_child(cascada_raiz)
	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 6.5 * escala, "cascada")

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_espuma: Material = _materiales_bioma.get("espuma", mat_nieve)
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]

	# Paredón rocoso facetado en 3 bloques diagonales de 8.5 m de altura
	var risco: StaticBody3D = StaticBody3D.new()
	risco.name = "FrozenWaterfallCliff"
	risco.collision_layer = 1
	risco.collision_mask = 0
	cascada_raiz.add_child(risco)

	var h_risco: float = 8.5 * escala
	var malla_pared_c: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.2 * escala, 3.4 * escala, 4.6 * escala, 2.4 * escala, h_risco, -0.45 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		risco, "WaterfallRockCenter", malla_pared_c, Vector3(0.0, h_risco * 0.5, -1.7 * escala), Vector3.ZERO, mat_roca_osc
	)
	for lado_w: float in [-1.0, 1.0]:
		var malla_ala: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
			2.6 * escala, 2.8 * escala, 1.6 * escala, 1.8 * escala, h_risco * 0.84, 0.25 * escala
		)
		LowPolyModelFactory.agregar_malla_custom(
			risco,
			"WaterfallRockFlank_%s" % ("L" if lado_w < 0.0 else "R"),
			malla_ala,
			Vector3(lado_w * 3.0 * escala, h_risco * 0.42, -1.25 * escala),
			Vector3(0.0, lado_w * -16.0, lado_w * 7.0),
			mat_roca
		)

	var col_r: CollisionShape3D = CollisionShape3D.new()
	var shape_r: BoxShape3D = BoxShape3D.new()
	shape_r.size = Vector3(6.0 * escala, h_risco, 3.0 * escala)
	col_r.shape = shape_r
	col_r.position = Vector3(0.0, h_risco * 0.5, -1.6 * escala)
	risco.add_child(col_r)

	# 3 cascadas escalonadas de hielo azul + carámbanos colgantes + base de espuma cristalina
	var malla_casc_main: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		2.8 * escala, 0.88 * escala, 2.1 * escala, 0.52 * escala, h_risco * 0.94, 0.35 * escala
	)
	var cortina: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
		cascada_raiz, "FrozenWaterCurtain", malla_casc_main, Vector3(0.0, h_risco * 0.47, -0.05 * escala), Vector3(5.0, 0.0, 0.0), mat_hielo
	)
	cortina.name = "FrozenWaterCurtain"

	var malla_casc_izq: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.35 * escala, 0.65 * escala, 0.95 * escala, 0.40 * escala, h_risco * 0.76, 0.28 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cascada_raiz, "FrozenCascadeStepL", malla_casc_izq, Vector3(-1.45 * escala, h_risco * 0.38, 0.15 * escala), Vector3(7.0, -8.0, 4.0), mat_hielo
	)
	var malla_casc_der: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.25 * escala, 0.62 * escala, 0.88 * escala, 0.38 * escala, h_risco * 0.64, 0.24 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cascada_raiz, "FrozenCascadeStepR", malla_casc_der, Vector3(1.50 * escala, h_risco * 0.32, 0.20 * escala), Vector3(8.0, 8.0, -4.0), mat_hielo
	)

	var malla_corona_n: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		5.4 * escala, 2.8 * escala, 4.2 * escala, 2.2 * escala, 0.62 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		cascada_raiz, "WaterfallSnowCrown", malla_corona_n, Vector3(0.0, h_risco + 0.18 * escala, -1.65 * escala), Vector3(5.0, 0.0, 0.0), mat_nieve
	)

	for i: int in range(7):
		var largo_ic: float = (1.35 + float((i + 1) % 3) * 0.55) * escala
		var malla_ic: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(
			0.30 * escala, 0.06 * escala, 0.26 * escala, largo_ic * 0.45, largo_ic * 0.55
		)
		LowPolyModelFactory.agregar_malla_custom(
			cascada_raiz,
			"WaterfallIcicle_%d" % i,
			malla_ic,
			Vector3((float(i) - 3.0) * 0.64 * escala, h_risco - 0.15 * escala, 0.34 * escala),
			Vector3(180.0, float(i) * 18.0, 0.0),
			mat_cristal if (i % 3 == 1) else mat_hielo
		)

	# Montículos de espuma/nieve cristalina en la base de la cascada
	for idx_e: int in range(4):
		var ex: float = (float(idx_e) - 1.5) * 1.15 * escala
		LowPolyModelFactory.agregar_malla_custom(
			cascada_raiz,
			"WaterfallFoamBase_%d" % idx_e,
			LowPolyModelFactory.crear_prisma_trapezoidal(1.35 * escala, 1.15 * escala, 0.72 * escala, 0.60 * escala, 0.46 * escala),
			Vector3(ex, 0.22 * escala, 0.55 * escala),
			Vector3(0.0, float(idx_e) * 28.0, 0.0),
			mat_espuma
		)

	# Poza helada resbaladiza en la base (&"ice_surfaces")
	_construir_tramo_rio_helado(cascada_raiz, Vector3(0.0, 0.0, 2.4 * escala), 0.72 * escala, false)
	return cascada_raiz


func _construir_puente_alpino(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:
	var puente_raiz: Node3D = Node3D.new()
	puente_raiz.name = "AlpineSuspensionBridge"
	puente_raiz.position = pos
	padre.add_child(puente_raiz)

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]

	# Cañón helado inferior
	_construir_tramo_rio_helado(puente_raiz, Vector3.ZERO, 1.05 * escala, false)

	var cuerpo_p: StaticBody3D = StaticBody3D.new()
	cuerpo_p.name = "AlpineBridgeBody"
	cuerpo_p.collision_layer = 1
	cuerpo_p.collision_mask = 0
	puente_raiz.add_child(cuerpo_p)

	var largo_p: float = 11.4 * escala
	var ancho_p: float = 3.2 * escala
	LowPolyModelFactory.agregar_malla_custom(
		cuerpo_p,
		"AlpineBridgeDeck",
		LowPolyModelFactory.crear_prisma_trapezoidal(ancho_p * 1.04, largo_p, ancho_p, largo_p * 0.98, 0.28),
		Vector3(0.0, 0.24, 0.0),
		Vector3.ZERO,
		mat_madera
	)

	var col_t: CollisionShape3D = CollisionShape3D.new()
	var shape_t: BoxShape3D = BoxShape3D.new()
	shape_t.size = Vector3(ancho_p, 0.28, largo_p)
	col_t.shape = shape_t
	col_t.position = Vector3(0.0, 0.24, 0.0)
	cuerpo_p.add_child(col_t)

	# 4 pilares trapezoidales de piedra y barandillas escarchadas
	var malla_pil_p: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.72 * escala, 0.72 * escala, 0.48 * escala, 0.48 * escala, 1.95 * escala
	)
	for lado_x: float in [-1.0, 1.0]:
		for lado_z: float in [-1.0, 1.0]:
			LowPolyModelFactory.agregar_malla_custom(
				cuerpo_p,
				"AlpineBridgePost",
				malla_pil_p,
				Vector3(lado_x * (ancho_p * 0.48), 0.96 * escala, lado_z * (largo_p * 0.44)),
				Vector3(0.0, 0.0, -lado_x * 4.0),
				mat_roca
			)

		LowPolyModelFactory.agregar_malla_custom(
			cuerpo_p,
			"AlpineBridgeRail",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.22 * escala, largo_p * 0.92, 0.16 * escala, largo_p * 0.90, 0.22 * escala),
			Vector3(lado_x * (ancho_p * 0.48), 1.30 * escala, 0.0),
			Vector3.ZERO,
			mat_nieve
		)

	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_corredor_ocupado(
		Vector2(pos_glob.x, pos_glob.z - largo_p * 0.5),
		Vector2(pos_glob.x, pos_glob.z + largo_p * 0.5),
		ancho_p * 0.5 + 0.6,
		"puente_alpino"
	)

	return puente_raiz


func _construir_puente_entre_cumbres(padre: Node3D, pos: Vector3, largo: float = 13.0, ancho: float = 2.8) -> Node3D:
	var puente_raiz: Node3D = Node3D.new()
	puente_raiz.name = "TwinHillsSummitBridge"
	puente_raiz.position = pos
	padre.add_child(puente_raiz)

	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_roca: Material = _materiales_bioma["roca"]

	var cuerpo_p: StaticBody3D = StaticBody3D.new()
	cuerpo_p.name = "SummitBridgeBody"
	cuerpo_p.collision_layer = 1
	cuerpo_p.collision_mask = 0
	puente_raiz.add_child(cuerpo_p)

	# Tablero principal de madera
	var tablon: MeshInstance3D = MeshInstance3D.new()
	var box_t: BoxMesh = BoxMesh.new()
	box_t.size = Vector3(largo, 0.22, ancho)
	box_t.material = mat_madera
	tablon.mesh = box_t
	tablon.position = Vector3(0.0, 0.0, 0.0)
	cuerpo_p.add_child(tablon)

	var col_t: CollisionShape3D = CollisionShape3D.new()
	var shape_t: BoxShape3D = BoxShape3D.new()
	shape_t.size = box_t.size
	col_t.shape = shape_t
	col_t.position = tablon.position
	cuerpo_p.add_child(col_t)

	# Barandillas laterales
	for z_lado: float in [-ancho * 0.48, ancho * 0.48]:
		var barandilla: MeshInstance3D = MeshInstance3D.new()
		var box_bar: BoxMesh = BoxMesh.new()
		box_bar.size = Vector3(largo, 0.65, 0.12)
		box_bar.material = mat_madera
		barandilla.mesh = box_bar
		barandilla.position = Vector3(0.0, 0.35, z_lado)
		cuerpo_p.add_child(barandilla)

	# 2 Columnas de soporte de piedra bajo el puente
	for x_pil: float in [-largo * 0.28, largo * 0.28]:
		var pilar_m: MeshInstance3D = MeshInstance3D.new()
		var cyl_pil: CylinderMesh = CylinderMesh.new()
		cyl_pil.radial_segments = 8
		cyl_pil.top_radius = 0.45
		cyl_pil.bottom_radius = 0.55
		cyl_pil.height = maxf(pos.y, 1.2)
		cyl_pil.material = mat_roca
		pilar_m.mesh = cyl_pil
		pilar_m.position = Vector3(x_pil, -pos.y * 0.5, 0.0)
		puente_raiz.add_child(pilar_m)

	var pos_glob_c: Vector3 = padre.to_global(pos)
	_registrar_corredor_ocupado(
		Vector2(pos_glob_c.x - largo * 0.5, pos_glob_c.z),
		Vector2(pos_glob_c.x + largo * 0.5, pos_glob_c.z),
		ancho * 0.5 + 0.6,
		"puente_cumbres"
	)

	return puente_raiz


func _construir_atalaya_montana(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var atalaya: StaticBody3D = StaticBody3D.new()
	atalaya.name = "HighMountainWatchtower"
	atalaya.position = pos
	atalaya.collision_layer = 1
	atalaya.collision_mask = 0
	padre.add_child(atalaya)
	var pos_glob: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 4.5 * escala, "atalaya")

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_luz: Material = _materiales_bioma["luz_calida"]
	var mat_fuego: Material = _materiales_bioma["fuego"]

	var h_torre: float = 7.6 * escala
	# Base trapezoidal de piedra con 4 contrafuertes diagonales
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerStoneShaft", LowPolyModelFactory.crear_prisma_trapezoidal(4.0 * escala, 4.0 * escala, 2.85 * escala, 2.85 * escala, h_torre * 0.64),
		Vector3(0.0, h_torre * 0.32, 0.0), Vector3.ZERO, mat_roca
	)
	var malla_contrafuerte: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		0.88 * escala, 1.35 * escala, 0.48 * escala, 0.64 * escala, h_torre * 0.42, -0.35 * escala
	)
	for idx_cf: int in range(4):
		var ang_cf: float = float(idx_cf) * (TAU / 4.0) + PI * 0.25
		LowPolyModelFactory.agregar_malla_custom(
			atalaya,
			"TowerButtress_%d" % idx_cf,
			malla_contrafuerte,
			Vector3(cos(ang_cf) * 1.95 * escala, h_torre * 0.21, sin(ang_cf) * 1.95 * escala),
			Vector3(0.0, -rad_to_deg(ang_cf) + 90.0, 0.0),
			mat_roca_osc
		)

	# Galería superior ensanchada de madera con vigas diagonales
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerTimberDeck", LowPolyModelFactory.crear_prisma_trapezoidal(3.0 * escala, 3.0 * escala, 3.9 * escala, 3.9 * escala, h_torre * 0.34),
		Vector3(0.0, h_torre * 0.80, 0.0), Vector3.ZERO, mat_madera
	)
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerParapetRim", LowPolyModelFactory.crear_prisma_trapezoidal(4.15 * escala, 4.15 * escala, 4.05 * escala, 4.05 * escala, 0.45 * escala),
		Vector3(0.0, h_torre * 0.98, 0.0), Vector3.ZERO, mat_roca_osc
	)

	# Tejado piramidal agudo cubierto de nieve
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerSnowRoof", LowPolyModelFactory.crear_prisma_trapezoidal(4.65 * escala, 4.65 * escala, 0.24 * escala, 0.24 * escala, 2.75 * escala),
		Vector3(0.0, h_torre + 1.48 * escala, 0.0), Vector3.ZERO, mat_nieve
	)
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerRoofFinial", LowPolyModelFactory.crear_hoja_biselada(0.24 * escala, 0.06 * escala, 0.24 * escala, 0.32 * escala, 0.48 * escala),
		Vector3(0.0, h_torre + 2.82 * escala, 0.0), Vector3.ZERO, mat_roca_osc
	)

	# Faro de señal enano facetado (unshaded, sin OmniLight3D)
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerBeaconFlame", LowPolyModelFactory.crear_hoja_biselada(0.56 * escala, 0.14 * escala, 0.50 * escala, 0.38 * escala, 0.65 * escala),
		Vector3(0.0, h_torre * 0.78, 2.08 * escala), Vector3.ZERO, mat_fuego
	)
	LowPolyModelFactory.agregar_malla_custom(
		atalaya, "TowerBeaconCore", LowPolyModelFactory.crear_hoja_biselada(0.32 * escala, 0.08 * escala, 0.30 * escala, 0.26 * escala, 0.42 * escala),
		Vector3(0.0, h_torre * 0.80, 2.10 * escala), Vector3(0.0, 45.0, 0.0), mat_luz
	)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape_c: CylinderShape3D = CylinderShape3D.new()
	shape_c.radius = 2.05 * escala
	shape_c.height = h_torre
	col.shape = shape_c
	col.position = Vector3(0.0, h_torre * 0.5, 0.0)
	atalaya.add_child(col)

	return atalaya


func _construir_arco_glaciar(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var arco: StaticBody3D = StaticBody3D.new()
	arco.name = "GlacierNaturalArch"
	arco.position = pos
	arco.collision_layer = 1
	arco.collision_mask = 0
	padre.add_child(arco)

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]

	# 2 contrafuertes rocosos trapezoidales inclinados hacia adentro (silueta de arco angular)
	var malla_base_arco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		2.35 * escala, 2.65 * escala, 1.50 * escala, 1.95 * escala, 4.9 * escala, 0.16 * escala
	)
	for lado: float in [-1.0, 1.0]:
		LowPolyModelFactory.agregar_malla_custom(
			arco,
			"ArchButtress_%s" % ("L" if lado < 0.0 else "R"),
			malla_base_arco,
			Vector3(lado * 3.35 * escala, 2.40 * escala, 0.0),
			Vector3(0.0, 0.0, lado * 11.0),
			mat_roca if lado < 0.0 else mat_roca_osc
		)
		var col_p: CollisionShape3D = CollisionShape3D.new()
		var shape_p: BoxShape3D = BoxShape3D.new()
		shape_p.size = Vector3(1.85 * escala, 4.8 * escala, 2.2 * escala)
		col_p.shape = shape_p
		col_p.position = Vector3(lado * 3.25 * escala, 2.4 * escala, 0.0)
		arco.add_child(col_p)

	# 2 dovelas diagonales de hielo + clave central elevada + cresta nevada angular
	var malla_dovela: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		3.6 * escala, 2.35 * escala, 2.9 * escala, 1.95 * escala, 1.35 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		arco, "ArchIceSpanL", malla_dovela, Vector3(-1.75 * escala, 5.15 * escala, 0.0), Vector3(0.0, 0.0, 17.0), mat_hielo
	)
	LowPolyModelFactory.agregar_malla_custom(
		arco, "ArchIceSpanR", malla_dovela, Vector3(1.75 * escala, 5.15 * escala, 0.0), Vector3(0.0, 0.0, -17.0), mat_hielo
	)
	LowPolyModelFactory.agregar_malla_custom(
		arco, "ArchIceKeystone", LowPolyModelFactory.crear_prisma_trapezoidal(2.6 * escala, 2.45 * escala, 1.9 * escala, 2.0 * escala, 1.50 * escala),
		Vector3(0.0, 5.65 * escala, 0.0), Vector3.ZERO, mat_hielo
	)
	LowPolyModelFactory.agregar_malla_custom(
		arco, "ArchSnowRidgeL", LowPolyModelFactory.crear_prisma_trapezoidal(3.8 * escala, 2.40 * escala, 2.8 * escala, 1.90 * escala, 0.44 * escala),
		Vector3(-1.75 * escala, 5.95 * escala, 0.0), Vector3(0.0, 0.0, 17.0), mat_nieve
	)
	LowPolyModelFactory.agregar_malla_custom(
		arco, "ArchSnowRidgeR", LowPolyModelFactory.crear_prisma_trapezoidal(3.8 * escala, 2.40 * escala, 2.8 * escala, 1.90 * escala, 0.44 * escala),
		Vector3(1.75 * escala, 5.95 * escala, 0.0), Vector3(0.0, 0.0, -17.0), mat_nieve
	)

	# 3 carámbanos colgantes bajo la clave
	for idx_ai: int in range(3):
		LowPolyModelFactory.agregar_malla_custom(
			arco,
			"ArchIcicle_%d" % idx_ai,
			LowPolyModelFactory.crear_hoja_biselada(0.24 * escala, 0.05 * escala, 0.22 * escala, 0.45 * escala, 0.65 * escala),
			Vector3((float(idx_ai) - 1.0) * 1.15 * escala, 4.82 * escala, 0.0),
			Vector3(180.0, 0.0, 0.0),
			mat_hielo
		)

	return arco


func _construir_riel_y_vagoneta_enana(padre: Node3D, pos: Vector3, rot_y_deg: float = 0.0, escala: float = 1.0) -> Node3D:
	var raiz_r: Node3D = Node3D.new()
	raiz_r.name = "DwarvenMineCartTrack"
	raiz_r.position = pos
	raiz_r.rotation_degrees.y = rot_y_deg
	padre.add_child(raiz_r)

	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", _materiales_bioma["roca_oscura"])
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]

	# Rieles y traviesas bajas (sin colisión bloqueante)
	for lado_r: float in [-0.46, 0.46]:
		var riel: MeshInstance3D = MeshInstance3D.new()
		var bm_r: BoxMesh = BoxMesh.new()
		bm_r.size = Vector3(0.09 * escala, 0.06 * escala, 5.6 * escala)
		bm_r.material = mat_hierro
		riel.mesh = bm_r
		riel.position = Vector3(lado_r * escala, 0.05 * escala, 0.0)
		raiz_r.add_child(riel)

	for idx_t: int in range(8):
		var tr: MeshInstance3D = MeshInstance3D.new()
		var bm_t: BoxMesh = BoxMesh.new()
		bm_t.size = Vector3(1.26 * escala, 0.05 * escala, 0.16 * escala)
		bm_t.material = mat_madera
		tr.mesh = bm_t
		tr.position = Vector3(0.0, 0.025 * escala, (-2.45 + float(idx_t) * 0.70) * escala)
		raiz_r.add_child(tr)

	# Vagoneta facetada con carga de mineral brillante
	var cart_body: StaticBody3D = StaticBody3D.new()
	cart_body.name = "DwarvenOreCart"
	cart_body.collision_layer = 1
	cart_body.collision_mask = 0
	cart_body.position = Vector3(0.0, 0.24 * escala, 0.4 * escala)
	raiz_r.add_child(cart_body)

	LowPolyModelFactory.agregar_malla_custom(
		cart_body, "CartHull", LowPolyModelFactory.crear_prisma_trapezoidal(0.88 * escala, 1.35 * escala, 1.15 * escala, 1.65 * escala, 0.68 * escala),
		Vector3(0.0, 0.34 * escala, 0.0), Vector3.ZERO, mat_madera
	)
	LowPolyModelFactory.agregar_malla_custom(
		cart_body, "CartIronBand", LowPolyModelFactory.crear_prisma_trapezoidal(1.18 * escala, 1.68 * escala, 1.18 * escala, 1.68 * escala, 0.12 * escala),
		Vector3(0.0, 0.66 * escala, 0.0), Vector3.ZERO, mat_hierro
	)
	for idx_o: int in range(3):
		LowPolyModelFactory.agregar_malla_custom(
			cart_body,
			"CartMineral_%d" % idx_o,
			LowPolyModelFactory.crear_hoja_biselada(0.32 * escala, 0.12 * escala, 0.28 * escala, 0.22 * escala, 0.32 * escala),
			Vector3((float(idx_o) - 1.0) * 0.24 * escala, 0.74 * escala, (float(idx_o % 2) - 0.5) * 0.32 * escala),
			Vector3(float(idx_o - 1) * 14.0, float(idx_o) * 44.0, float(idx_o - 1) * 12.0),
			mat_cristal
		)

	var col_c: CollisionShape3D = CollisionShape3D.new()
	var box_c: BoxShape3D = BoxShape3D.new()
	box_c.size = Vector3(1.20 * escala, 0.95 * escala, 1.70 * escala)
	col_c.shape = box_c
	col_c.position = Vector3(0.0, 0.45 * escala, 0.0)
	cart_body.add_child(col_c)

	return raiz_r


func _construir_empalizada_enana(padre: Node3D, pos: Vector3, rot_y_deg: float = 0.0, escala: float = 1.0) -> StaticBody3D:
	var emp: StaticBody3D = StaticBody3D.new()
	emp.name = "DwarvenPalisade"
	emp.collision_layer = 1
	emp.collision_mask = 0
	emp.position = pos
	emp.rotation_degrees.y = rot_y_deg
	padre.add_child(emp)

	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", _materiales_bioma["roca_oscura"])
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]

	for idx_st: int in range(5):
		var sx: float = (float(idx_st) - 2.0) * 0.62 * escala
		var h_st: float = (1.95 + float(idx_st % 2) * 0.30) * escala
		LowPolyModelFactory.agregar_malla_custom(
			emp,
			"PalisadeStake_%d" % idx_st,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.46 * escala, 0.44 * escala, 0.14 * escala, 0.14 * escala, h_st),
			Vector3(sx, h_st * 0.5, 0.0),
			Vector3(-12.0, 0.0, float(idx_st - 2) * 2.5),
			mat_madera
		)

	LowPolyModelFactory.agregar_malla_custom(
		emp, "PalisadeCrossbar", LowPolyModelFactory.crear_prisma_trapezoidal(3.25 * escala, 0.36 * escala, 3.15 * escala, 0.32 * escala, 0.28 * escala),
		Vector3(0.0, 0.92 * escala, -0.08 * escala), Vector3.ZERO, mat_hierro
	)
	LowPolyModelFactory.agregar_malla_custom(
		emp, "PalisadeSnowDrift", LowPolyModelFactory.crear_prisma_trapezoidal(3.30 * escala, 0.90 * escala, 2.40 * escala, 0.50 * escala, 0.42 * escala),
		Vector3(0.0, 0.21 * escala, 0.12 * escala), Vector3.ZERO, mat_nieve
	)

	var col_e: CollisionShape3D = CollisionShape3D.new()
	var box_e: BoxShape3D = BoxShape3D.new()
	box_e.size = Vector3(3.2 * escala, 2.0 * escala, 0.72 * escala)
	col_e.shape = box_e
	col_e.position = Vector3(0.0, 1.0 * escala, 0.0)
	emp.add_child(col_e)

	return emp


# ============================================================================
# CONSTRUCTORES ESPECÍFICOS DE VOLCÁN Y LAVA (NIVEL 3)
# ============================================================================

func _construir_plataforma_destructible_volcan(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var plat: PlataformaDestructibleVolcanProc = PlataformaDestructibleVolcanProc.new()
	plat.name = "VolcanoDestructiblePlatform"
	plat.position = Vector3(pos.x, maxf(0.32, pos.y), pos.z)
	plat.configurar_geometria(1.8 * escala, 0.48, _materiales_bioma["roca"], _materiales_bioma["veta_lava"])
	padre.add_child(plat)
	return plat


func _construir_canal_lava_con_plataformas(padre: Node3D, pos: Vector3, ancho: float = 5.4, largo: float = 10.5, rot_y: float = 0.0, cant_plataformas: int = 2) -> Node3D:
	var canal_raiz: Node3D = Node3D.new()
	canal_raiz.name = "LavaRiverChannel"
	canal_raiz.position = pos
	canal_raiz.rotation.y = rot_y
	padre.add_child(canal_raiz)
	var pos_glob: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), largo * 0.45, "canal_lava")

	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var mat_roca: Material = _materiales_bioma["roca_oscura"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]

	var cuerpo_lava: StaticBody3D = StaticBody3D.new()
	cuerpo_lava.name = "LavaChannelSurface"
	cuerpo_lava.collision_layer = 1
	cuerpo_lava.collision_mask = 0
	cuerpo_lava.position = Vector3(0.0, 0.05, 0.0)
	cuerpo_lava.add_to_group(&"lava_hazards")
	cuerpo_lava.add_to_group(&"lava_hazard")
	canal_raiz.add_child(cuerpo_lava)

	var m_lava: MeshInstance3D = MeshInstance3D.new()
	var box_l: BoxMesh = BoxMesh.new()
	box_l.size = Vector3(ancho, 0.08, largo)
	box_l.material = mat_lava
	m_lava.mesh = box_l
	cuerpo_lava.add_child(m_lava)

	var col_l: CollisionShape3D = CollisionShape3D.new()
	var shape_l: BoxShape3D = BoxShape3D.new()
	shape_l.size = box_l.size
	col_l.shape = shape_l
	cuerpo_lava.add_child(col_l)

	var area_l: Area3D = Area3D.new()
	area_l.name = "LavaChannelArea"
	area_l.collision_layer = 0
	area_l.collision_mask = 2
	area_l.monitoring = true
	area_l.monitorable = false
	area_l.position = Vector3(0.0, 0.18, 0.0)
	area_l.add_to_group(&"lava_hazards")
	area_l.add_to_group(&"lava_hazard")
	canal_raiz.add_child(area_l)

	var col_al: CollisionShape3D = CollisionShape3D.new()
	var shape_al: BoxShape3D = BoxShape3D.new()
	shape_al.size = Vector3(ancho * 0.90, 0.85, largo * 0.90)
	col_al.shape = shape_al
	area_l.add_child(col_al)

	# Bordes biselados trapezoidales de escoria negra y vetas amarillas/naranjas brillantes
	var malla_borde_c: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.75, largo, 0.42, largo * 0.96, 0.24)
	for lado: float in [-1.0, 1.0]:
		LowPolyModelFactory.agregar_malla_custom(
			canal_raiz,
			"LavaChannelBank_%d" % (0 if lado < 0.0 else 1),
			malla_borde_c,
			Vector3(lado * (ancho * 0.5 + 0.24), 0.12, 0.0),
			Vector3.ZERO,
			mat_roca if lado < 0.0 else mat_obs
		)

	for v: int in range(2):
		LowPolyModelFactory.agregar_malla_custom(
			canal_raiz,
			"LavaChannelVein_%d" % v,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.42, largo * 0.86, 0.24, largo * 0.82, 0.03),
			Vector3((float(v) - 0.5) * (ancho * 0.36), 0.11, 0.0),
			Vector3.ZERO,
			mat_veta
		)

	for p_idx: int in range(cant_plataformas):
		var t_z: float = 0.0 if cant_plataformas <= 1 else lerpf(-largo * 0.28, largo * 0.28, float(p_idx) / float(cant_plataformas - 1))
		_construir_plataforma_destructible_volcan(canal_raiz, Vector3(0.0, 0.28, t_z), 1.0)

	return canal_raiz


func _construir_fosa_lava_y_puentes(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:
	var fosa_raiz: Node3D = Node3D.new()
	fosa_raiz.name = "LavaPitAndBridges"
	fosa_raiz.position = pos
	padre.add_child(fosa_raiz)
	var pos_glob: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_glob.x, pos_glob.z), 7.4 * escala, "fosa_lava")

	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var mat_roca: Material = _materiales_bioma["roca"]

	var radio_fosa: float = 5.4 * escala

	# Cuerpo y área de peligro de lava elevada a y = 0.06 m en grupo &"lava_hazards"
	var cuerpo_lava: StaticBody3D = StaticBody3D.new()
	cuerpo_lava.name = "LavaHazardSurface"
	cuerpo_lava.collision_layer = 1
	cuerpo_lava.collision_mask = 0
	cuerpo_lava.position = Vector3(0.0, 0.06, 0.0)
	cuerpo_lava.add_to_group(&"lava_hazards")
	cuerpo_lava.add_to_group(&"lava_hazard")
	fosa_raiz.add_child(cuerpo_lava)

	var malla_lava: MeshInstance3D = MeshInstance3D.new()
	var cyl_lava: CylinderMesh = CylinderMesh.new()
	cyl_lava.radial_segments = 10
	cyl_lava.top_radius = radio_fosa
	cyl_lava.bottom_radius = radio_fosa * 1.04
	cyl_lava.height = 0.08
	cyl_lava.material = mat_lava
	malla_lava.mesh = cyl_lava
	cuerpo_lava.add_child(malla_lava)

	var col_lava: CollisionShape3D = CollisionShape3D.new()
	var shape_lava: CylinderShape3D = CylinderShape3D.new()
	shape_lava.radius = radio_fosa
	shape_lava.height = 0.08
	col_lava.shape = shape_lava
	cuerpo_lava.add_child(col_lava)

	var area_lava: Area3D = Area3D.new()
	area_lava.name = "LavaHazardArea"
	area_lava.collision_layer = 0
	area_lava.collision_mask = 2
	area_lava.monitoring = true
	area_lava.monitorable = false
	area_lava.position = Vector3(0.0, 0.15, 0.0)
	area_lava.add_to_group(&"lava_hazards")
	area_lava.add_to_group(&"lava_hazard")
	fosa_raiz.add_child(area_lava)

	var col_area_l: CollisionShape3D = CollisionShape3D.new()
	var shape_area_l: CylinderShape3D = CylinderShape3D.new()
	shape_area_l.radius = radio_fosa * 0.92
	shape_area_l.height = 0.90
	col_area_l.shape = shape_area_l
	area_lava.add_child(col_area_l)

	# Anillo exterior de bloques facetados de basalto rodeando la fosa (sin TorusMesh)
	var malla_borde_f: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.9 * escala, 0.85 * escala, 1.3 * escala, 0.52 * escala, 0.44 * escala)
	for idx_bf: int in range(8):
		var ang_bf: float = float(idx_bf) * (TAU / 8.0) + 0.20
		LowPolyModelFactory.agregar_malla_custom(
			fosa_raiz,
			"LavaPitRimBlock_%d" % idx_bf,
			malla_borde_f,
			Vector3(cos(ang_bf) * (radio_fosa + 0.25), 0.20 * escala, sin(ang_bf) * (radio_fosa + 0.25)),
			Vector3(0.0, -rad_to_deg(ang_bf) + 90.0, 0.0),
			mat_roca if (idx_bf % 2 == 0) else mat_obsidiana
		)

	# Vetas incandescentes sobre la poza de lava
	for v: int in range(3):
		LowPolyModelFactory.agregar_malla_custom(
			fosa_raiz,
			"LavaPitVein_%d" % v,
			LowPolyModelFactory.crear_prisma_trapezoidal(radio_fosa * 1.35, 0.34, radio_fosa * 1.15, 0.20, 0.03),
			Vector3(0.0, 0.105, (float(v) - 1.0) * 1.45 * escala),
			Vector3(0.0, float(v) * 48.0, 0.0),
			mat_veta
		)

	# Isla central facetada de obsidiana
	var puentes_body: StaticBody3D = StaticBody3D.new()
	puentes_body.name = "RockObsidianBridges"
	puentes_body.collision_layer = 1
	puentes_body.collision_mask = 0
	fosa_raiz.add_child(puentes_body)

	var isla_m: MeshInstance3D = MeshInstance3D.new()
	var cyl_isla: CylinderMesh = CylinderMesh.new()
	cyl_isla.radial_segments = 8
	cyl_isla.top_radius = 1.9 * escala
	cyl_isla.bottom_radius = 2.3 * escala
	cyl_isla.height = 0.34
	cyl_isla.material = mat_obsidiana
	isla_m.mesh = cyl_isla
	isla_m.position = Vector3(0.0, 0.17, 0.0)
	puentes_body.add_child(isla_m)

	var col_isla: CollisionShape3D = CollisionShape3D.new()
	var shape_isla: CylinderShape3D = CylinderShape3D.new()
	shape_isla.radius = 2.0 * escala
	shape_isla.height = 0.34
	col_isla.shape = shape_isla
	col_isla.position = isla_m.position
	puentes_body.add_child(col_isla)

	# Plataformas destructibles cardinales y diagonales para cruce orgánico
	_construir_plataforma_destructible_volcan(fosa_raiz, Vector3(0.0, 0.28, -radio_fosa * 0.58), 0.92)
	_construir_plataforma_destructible_volcan(fosa_raiz, Vector3(0.0, 0.28, radio_fosa * 0.58), 0.92)
	_construir_plataforma_destructible_volcan(fosa_raiz, Vector3(-radio_fosa * 0.58, 0.28, 0.0), 0.92)
	_construir_plataforma_destructible_volcan(fosa_raiz, Vector3(radio_fosa * 0.58, 0.28, 0.0), 0.92)

	return fosa_raiz


func _construir_columnas_basalto(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var cluster: StaticBody3D = StaticBody3D.new()
	cluster.name = "HexagonalBasaltColumns"
	cluster.collision_layer = 1
	cluster.collision_mask = 0
	cluster.position = pos
	padre.add_child(cluster)

	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var mat_lava: Material = _materiales_bioma["lava"]

	var offsets_hex: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(0.95, 0.0, 0.55),
		Vector3(-0.95, 0.0, 0.55),
		Vector3(0.0, 0.0, -1.05),
		Vector3(0.85, 0.0, -0.65),
	]
	var alturas_hex: Array[float] = [3.8, 2.6, 3.0, 2.2, 1.7]
	var inclinaciones_z: Array[float] = [0.0, -7.0, 8.0, 5.0, -10.0]

	for i: int in range(offsets_hex.size()):
		var h_col: float = alturas_hex[i] * escala
		var w_inf: float = (1.18 if i == 0 else 0.96) * escala
		var w_sup: float = (0.86 if i == 0 else 0.72) * escala
		var malla_col: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(w_inf, w_inf * 0.92, w_sup, w_sup * 0.88, h_col, 0.10 * escala)
		LowPolyModelFactory.agregar_malla_custom(
			cluster,
			"BasaltFacetedPillar_%d" % i,
			malla_col,
			offsets_hex[i] * escala + Vector3(0.0, h_col * 0.5, 0.0),
			Vector3(float(i % 2) * 4.0, float(i) * 36.0, inclinaciones_z[i]),
			mat_obsidiana if (i == 0) else (mat_basalto if (i % 2 == 1) else mat_roca)
		)

	# Espina diagonal biselada de obsidiana con veta incandescente
	LowPolyModelFactory.agregar_malla_custom(
		cluster,
		"BasaltObsidianShard",
		LowPolyModelFactory.crear_hoja_biselada(0.68 * escala, 0.22 * escala, 0.52 * escala, 1.65 * escala, 1.35 * escala),
		Vector3(-0.62 * escala, 1.15 * escala, -0.38 * escala),
		Vector3(-8.0, 28.0, 18.0),
		mat_obsidiana
	)
	LowPolyModelFactory.agregar_malla_custom(
		cluster,
		"BasaltMagmaCrown",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.88 * escala, 0.82 * escala, 0.68 * escala, 0.64 * escala, 0.12 * escala),
		Vector3(0.0, alturas_hex[0] * escala + 0.04, 0.0),
		Vector3(0.0, 18.0, 0.0),
		mat_veta
	)
	LowPolyModelFactory.agregar_malla_custom(
		cluster,
		"BasaltMagmaCrack",
		LowPolyModelFactory.crear_prisma_trapezoidal(0.18 * escala, 0.14 * escala, 0.10 * escala, 0.12 * escala, alturas_hex[0] * 0.72 * escala),
		Vector3(0.0, alturas_hex[0] * 0.42 * escala, -0.46 * escala),
		Vector3.ZERO,
		mat_lava
	)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape_c: CylinderShape3D = CylinderShape3D.new()
	shape_c.radius = 1.65 * escala
	shape_c.height = 3.8 * escala
	col.shape = shape_c
	col.position = Vector3(0.0, 1.9 * escala, 0.0)
	cluster.add_child(col)

	var pos_g_col: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_g_col.x, pos_g_col.z), 1.75 * escala, "columnas_basalto")

	return cluster


func _construir_osario_gigante_volcan(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var osario: StaticBody3D = StaticBody3D.new()
	osario.name = "GiantVolcanicOssuary"
	osario.collision_layer = 1
	osario.collision_mask = 0
	osario.position = pos
	padre.add_child(osario)

	var mat_hueso: Material = _materiales_bioma["hueso_volcan"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]

	# Base facetada trapezoidal de escoria volcánica
	LowPolyModelFactory.agregar_malla_custom(
		osario,
		"OssuarySlagBase",
		LowPolyModelFactory.crear_prisma_trapezoidal(4.6 * escala, 4.8 * escala, 3.6 * escala, 3.8 * escala, 0.52 * escala),
		Vector3(0.0, 0.26 * escala, 0.0),
		Vector3(0.0, 14.0, 0.0),
		mat_roca
	)
	LowPolyModelFactory.agregar_malla_custom(
		osario,
		"OssuaryEmberCore",
		LowPolyModelFactory.crear_prisma_trapezoidal(2.2 * escala, 2.6 * escala, 1.7 * escala, 2.1 * escala, 0.08 * escala),
		Vector3(0.0, 0.54 * escala, 0.0),
		Vector3.ZERO,
		mat_lava
	)

	# 4 pares de costillas gigantes facetadas en 2 tramos diagonales
	var malla_cost_inf: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.42 * escala, 0.34 * escala, 0.26 * escala, 0.24 * escala, 1.85 * escala, 0.16 * escala)
	var malla_cost_sup: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.28 * escala, 0.18 * escala, 0.24 * escala, 0.65 * escala, 0.85 * escala)
	for i: int in range(4):
		var z_off: float = (float(i) - 1.5) * 1.05 * escala
		for lado_x: float in [-1.0, 1.0]:
			LowPolyModelFactory.agregar_malla_custom(
				osario,
				"OssuaryRibLow_%d_%d" % [i, 0 if lado_x < 0.0 else 1],
				malla_cost_inf,
				Vector3(lado_x * 1.48 * escala, 1.25 * escala, z_off),
				Vector3(0.0, 0.0, -lado_x * 26.0),
				mat_hueso
			)
			LowPolyModelFactory.agregar_malla_custom(
				osario,
				"OssuaryRibTip_%d_%d" % [i, 0 if lado_x < 0.0 else 1],
				malla_cost_sup,
				Vector3(lado_x * 1.05 * escala, 2.32 * escala, z_off),
				Vector3(0.0, 0.0, lado_x * 42.0),
				mat_hueso
			)

	# Cráneo gigante facetado calcinado con cuernos y cuencas ígneas
	LowPolyModelFactory.agregar_malla_custom(
		osario,
		"OssuaryGiantSkull",
		LowPolyModelFactory.crear_prisma_trapezoidal(1.55 * escala, 1.85 * escala, 1.22 * escala, 1.42 * escala, 1.38 * escala, 0.18 * escala),
		Vector3(0.0, 1.24 * escala, 0.0),
		Vector3(-6.0, 0.0, 0.0),
		mat_hueso
	)
	for ojo_x: float in [-0.34, 0.34]:
		LowPolyModelFactory.agregar_malla_custom(
			osario,
			"OssuarySkullEye_%d" % (0 if ojo_x < 0.0 else 1),
			LowPolyModelFactory.crear_prisma_trapezoidal(0.26 * escala, 0.22 * escala, 0.18 * escala, 0.18 * escala, 0.24 * escala),
			Vector3(ojo_x * escala, 1.34 * escala, 0.88 * escala),
			Vector3.ZERO,
			mat_veta
		)
		LowPolyModelFactory.agregar_malla_custom(
			osario,
			"OssuarySkullHorn_%d" % (0 if ojo_x < 0.0 else 1),
			LowPolyModelFactory.crear_hoja_biselada(0.26 * escala, 0.16 * escala, 0.22 * escala, 0.55 * escala, 0.72 * escala),
			Vector3(ojo_x * 1.85 * escala, 1.85 * escala, -0.25 * escala),
			Vector3(-28.0, 0.0, -ojo_x * 65.0),
			mat_obs
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape_o: CylinderShape3D = CylinderShape3D.new()
	shape_o.radius = 2.1 * escala
	shape_o.height = 2.6 * escala
	col.shape = shape_o
	col.position = Vector3(0.0, 1.3 * escala, 0.0)
	osario.add_child(col)

	var pos_g_os: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_g_os.x, pos_g_os.z), 2.35 * escala, "osario_volcan")

	return osario


func _construir_forja_volcanica_facetada(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var forja: StaticBody3D = StaticBody3D.new()
	forja.name = "VolcanicDemonForge"
	forja.collision_layer = 1
	forja.collision_mask = 0
	forja.position = pos
	padre.add_child(forja)

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", mat_obs)
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]

	LowPolyModelFactory.agregar_malla_custom(
		forja, "ForgePlinth", LowPolyModelFactory.crear_prisma_trapezoidal(4.6 * escala, 4.2 * escala, 3.8 * escala, 3.4 * escala, 0.65 * escala),
		Vector3(0.0, 0.32 * escala, 0.0), Vector3.ZERO, mat_roca
	)
	LowPolyModelFactory.agregar_malla_custom(
		forja, "ForgeCrucible", LowPolyModelFactory.crear_prisma_trapezoidal(2.2 * escala, 2.0 * escala, 2.8 * escala, 2.4 * escala, 1.15 * escala),
		Vector3(0.0, 1.15 * escala, -0.4 * escala), Vector3.ZERO, mat_obs
	)
	LowPolyModelFactory.agregar_malla_custom(
		forja, "ForgeMoltenPool", LowPolyModelFactory.crear_prisma_trapezoidal(1.9 * escala, 1.6 * escala, 2.1 * escala, 1.8 * escala, 0.14 * escala),
		Vector3(0.0, 1.72 * escala, -0.4 * escala), Vector3.ZERO, mat_veta
	)
	LowPolyModelFactory.agregar_malla_custom(
		forja, "ForgeChimney", LowPolyModelFactory.crear_prisma_trapezoidal(2.1 * escala, 1.5 * escala, 1.25 * escala, 0.95 * escala, 3.9 * escala, -0.22 * escala),
		Vector3(0.0, 2.65 * escala, -1.45 * escala), Vector3.ZERO, mat_obs
	)
	LowPolyModelFactory.agregar_malla_custom(
		forja, "ForgeAnvil", LowPolyModelFactory.crear_prisma_trapezoidal(1.05 * escala, 0.65 * escala, 1.55 * escala, 0.78 * escala, 0.62 * escala),
		Vector3(0.0, 0.96 * escala, 1.25 * escala), Vector3.ZERO, mat_hierro
	)
	for lado_f: float in [-1.0, 1.0]:
		LowPolyModelFactory.agregar_malla_custom(
			forja, "ForgeHornPillar_%d" % (0 if lado_f < 0.0 else 1),
			LowPolyModelFactory.crear_hoja_biselada(0.62 * escala, 0.24 * escala, 0.56 * escala, 1.8 * escala, 1.4 * escala),
			Vector3(lado_f * 1.95 * escala, 1.45 * escala, -0.65 * escala),
			Vector3(-12.0, 0.0, lado_f * -18.0), mat_obs
		)
		LowPolyModelFactory.agregar_malla_custom(
			forja, "ForgeLavaSpout_%d" % (0 if lado_f < 0.0 else 1),
			LowPolyModelFactory.crear_prisma_trapezoidal(0.32 * escala, 0.24 * escala, 0.18 * escala, 0.18 * escala, 1.35 * escala),
			Vector3(lado_f * 1.15 * escala, 1.15 * escala, 0.45 * escala), Vector3.ZERO, mat_lava
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_f: BoxShape3D = BoxShape3D.new()
	box_f.size = Vector3(4.2 * escala, 3.6 * escala, 3.8 * escala)
	col.shape = box_f
	col.position = Vector3(0.0, 1.8 * escala, -0.2 * escala)
	forja.add_child(col)

	var pos_g: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 3.6 * escala, "forja_volcan")
	return forja


func _construir_altar_obsidiana_volcan(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:
	var altar: StaticBody3D = StaticBody3D.new()
	altar.name = "VolcanicObsidianShrine"
	altar.collision_layer = 1
	altar.collision_mask = 0
	altar.position = pos
	padre.add_child(altar)

	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var mat_lava: Material = _materiales_bioma["lava"]

	LowPolyModelFactory.agregar_malla_custom(
		altar, "ShrineBaseStep1", LowPolyModelFactory.crear_prisma_trapezoidal(4.4 * escala, 4.4 * escala, 3.5 * escala, 3.5 * escala, 0.48 * escala),
		Vector3(0.0, 0.24 * escala, 0.0), Vector3(0.0, 22.5, 0.0), mat_roca
	)
	LowPolyModelFactory.agregar_malla_custom(
		altar, "ShrineBaseStep2", LowPolyModelFactory.crear_prisma_trapezoidal(3.0 * escala, 3.0 * escala, 2.2 * escala, 2.2 * escala, 0.56 * escala),
		Vector3(0.0, 0.72 * escala, 0.0), Vector3(0.0, 22.5, 0.0), mat_obs
	)
	LowPolyModelFactory.agregar_malla_custom(
		altar, "ShrineCentralSpire", LowPolyModelFactory.crear_hoja_biselada(1.05 * escala, 0.44 * escala, 0.88 * escala, 2.2 * escala, 1.85 * escala),
		Vector3(0.0, 1.85 * escala, 0.0), Vector3(0.0, 15.0, 0.0), mat_obs
	)
	LowPolyModelFactory.agregar_malla_custom(
		altar, "ShrineCoreRune", LowPolyModelFactory.crear_hoja_biselada(0.46 * escala, 0.20 * escala, 0.40 * escala, 0.95 * escala, 0.95 * escala),
		Vector3(0.0, 2.25 * escala, 0.0), Vector3(0.0, 45.0, 0.0), mat_veta
	)
	for idx_sp: int in range(4):
		var ang_sp: float = float(idx_sp) * (TAU / 4.0) + PI * 0.25
		LowPolyModelFactory.agregar_malla_custom(
			altar, "ShrineCornerObelisk_%d" % idx_sp,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.72 * escala, 0.72 * escala, 0.34 * escala, 0.34 * escala, 2.6 * escala, 0.14 * escala),
			Vector3(cos(ang_sp) * 1.95 * escala, 1.45 * escala, sin(ang_sp) * 1.95 * escala),
			Vector3(sin(ang_sp) * 12.0, -rad_to_deg(ang_sp), -cos(ang_sp) * 12.0),
			mat_obs
		)
		LowPolyModelFactory.agregar_malla_custom(
			altar, "ShrineCornerEmber_%d" % idx_sp,
			LowPolyModelFactory.crear_prisma_trapezoidal(0.28 * escala, 0.28 * escala, 0.18 * escala, 0.18 * escala, 0.42 * escala),
			Vector3(cos(ang_sp) * 2.02 * escala, 2.80 * escala, sin(ang_sp) * 2.02 * escala),
			Vector3.ZERO, mat_lava
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var cyl_s: CylinderShape3D = CylinderShape3D.new()
	cyl_s.radius = 2.25 * escala
	cyl_s.height = 3.8 * escala
	col.shape = cyl_s
	col.position = Vector3(0.0, 1.9 * escala, 0.0)
	altar.add_child(col)

	var pos_g: Vector3 = _transformar_celda_a_mapa(padre, pos)
	_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 3.2 * escala, "altar_obsidiana")
	return altar


func _registrar_boca_geiser_volcan(padre_celda: Node3D, pos_local: Vector3) -> void:
	var pos_global_geiser: Vector3 = _transformar_celda_a_mapa(padre_celda, pos_local)
	puntos_geiseres_volcan.append(pos_global_geiser)
	_registrar_zona_ocupada(Vector2(pos_global_geiser.x, pos_global_geiser.z), 1.65, "geiser_volcan")

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]

	var crater_g: MeshInstance3D = MeshInstance3D.new()
	crater_g.name = "LavaGeyserVent"
	var cyl_g: CylinderMesh = CylinderMesh.new()
	cyl_g.radial_segments = 8
	cyl_g.bottom_radius = 1.25
	cyl_g.top_radius = 0.78
	cyl_g.height = 0.34
	cyl_g.material = mat_roca
	crater_g.mesh = cyl_g
	crater_g.position = pos_local + Vector3(0.0, 0.17, 0.0)
	padre_celda.add_child(crater_g)

	# 4 colmillos facetados de basalto alrededor de la boca del géiser
	var malla_diente_g: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.32, 0.16, 0.16, 0.44, -0.08)
	for idx_dg: int in range(4):
		var ang_dg: float = float(idx_dg) * (TAU / 4.0) + 0.40
		LowPolyModelFactory.agregar_malla_custom(
			crater_g,
			"GeyserRimShard_%d" % idx_dg,
			malla_diente_g,
			Vector3(cos(ang_dg) * 0.88, 0.12, sin(ang_dg) * 0.88),
			Vector3(0.0, -rad_to_deg(ang_dg) + 90.0, 14.0),
			mat_obs
		)

	var nucleo_g: MeshInstance3D = MeshInstance3D.new()
	var cyl_n: CylinderMesh = CylinderMesh.new()
	cyl_n.radial_segments = 8
	cyl_n.bottom_radius = 0.58
	cyl_n.top_radius = 0.58
	cyl_n.height = 0.06
	cyl_n.material = mat_lava
	nucleo_g.mesh = cyl_n
	nucleo_g.position = Vector3(0.0, 0.18, 0.0)
	crater_g.add_child(nucleo_g)

	var centro_v: MeshInstance3D = MeshInstance3D.new()
	var cyl_cv: CylinderMesh = CylinderMesh.new()
	cyl_cv.radial_segments = 6
	cyl_cv.bottom_radius = 0.30
	cyl_cv.top_radius = 0.30
	cyl_cv.height = 0.04
	cyl_cv.material = mat_veta
	centro_v.mesh = cyl_cv
	centro_v.position = Vector3(0.0, 0.21, 0.0)
	crater_g.add_child(centro_v)


# ============================================================================
# POBLACIÓN DENSA DE CELDAS Y ELEMENTOS DE SUELO SIN COLISIÓN
# ============================================================================

func _poblar_vegetacion_suelo_celda(padre_celda: Node3D, cantidad: int, es_centro: bool) -> void:
	var mats_hojas: Array = _materiales_bioma["mats_hojas"]
	var mat_flor: Material = _materiales_bioma["flor"]
	var mat_seta: Material = _materiales_bioma["seta_brillo"]
	var mat_roca: Material = _materiales_bioma["roca"]

	for i: int in range(cantidad):
		var px: float = _rng.randf_range(-15.5, 15.5)
		var pz: float = _rng.randf_range(-15.5, 15.5)

		# Evitar altar central en la celda del medio
		if es_centro and Vector2(px, pz).length() < (10.0 if bioma_mapa == "Volcan" else 7.8):
			continue

		var pos_global_v: Vector3 = _transformar_celda_a_mapa(padre_celda, Vector3(px, 0.0, pz))
		var pos_v_xz: Vector2 = Vector2(pos_global_v.x, pos_global_v.z)
		if bioma_mapa == "Volcan" and not es_punto_en_roca_seca_volcan(pos_v_xz, 1.0):
			continue
		if not _punto_libre_en_mapa(pos_v_xz, 0.4):
			continue

		var tipo_v: int = i % 4
		var veg: MeshInstance3D = MeshInstance3D.new()

		if bioma_mapa == "Montanas":
			var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
			var mat_nieve: Material = _materiales_bioma["copa_nieve"]
			var mat_cristal: Material = _materiales_bioma["cristal_mineral"]
			if tipo_v == 0:
				# Carámbano bajo / aguja de escarcha
				var carambano: CylinderMesh = CylinderMesh.new()
				carambano.radial_segments = 5
				carambano.top_radius = 0.02
				carambano.bottom_radius = _rng.randf_range(0.18, 0.34)
				carambano.height = _rng.randf_range(0.45, 0.85)
				carambano.material = mat_hielo
				veg.mesh = carambano
				veg.position = Vector3(px, carambano.height * 0.5, pz)
			elif tipo_v == 1:
				# Mata escarchada
				var sph_m: SphereMesh = SphereMesh.new()
				sph_m.radial_segments = 6
				sph_m.rings = 3
				sph_m.radius = _rng.randf_range(0.32, 0.55)
				sph_m.height = _rng.randf_range(0.28, 0.48)
				sph_m.material = mats_hojas[i % mats_hojas.size()]
				veg.mesh = sph_m
				veg.position = Vector3(px, 0.16, pz)
			elif tipo_v == 2:
				# Piedra nevada
				var sph_p: SphereMesh = SphereMesh.new()
				sph_p.radial_segments = 6
				sph_p.rings = 3
				sph_p.radius = _rng.randf_range(0.28, 0.52)
				sph_p.height = _rng.randf_range(0.25, 0.42)
				sph_p.material = mat_nieve if (i % 2 == 0) else mat_roca
				veg.mesh = sph_p
				veg.position = Vector3(px, 0.14, pz)
			else:
				# Esquirla de cristal luminiscente
				var cono_cr: CylinderMesh = CylinderMesh.new()
				cono_cr.radial_segments = 5
				cono_cr.top_radius = 0.02
				cono_cr.bottom_radius = _rng.randf_range(0.12, 0.22)
				cono_cr.height = _rng.randf_range(0.30, 0.55)
				cono_cr.material = mat_cristal
				veg.mesh = cono_cr
				veg.position = Vector3(px, cono_cr.height * 0.5, pz)
		elif bioma_mapa == "Volcan":
			var mat_lava: Material = _materiales_bioma["lava"]
			var mat_veta: Material = _materiales_bioma["veta_lava"]
			var mat_obs: Material = _materiales_bioma["obsidiana"]
			var mat_hueso: Material = _materiales_bioma["hueso_volcan"]
			if tipo_v == 0:
				# Grieta de magma luminiscente
				var box_gr: BoxMesh = BoxMesh.new()
				box_gr.size = Vector3(_rng.randf_range(0.9, 1.8), 0.02, _rng.randf_range(0.14, 0.28))
				box_gr.material = mat_veta if (i % 2 == 0) else mat_lava
				veg.mesh = box_gr
				veg.position = Vector3(px, 0.015, pz)
				veg.rotation.y = _rng.randf() * TAU
			elif tipo_v == 1:
				# Fumarola / cono de escoria humeante
				var cono_f: CylinderMesh = CylinderMesh.new()
				cono_f.radial_segments = 6
				cono_f.top_radius = _rng.randf_range(0.10, 0.18)
				cono_f.bottom_radius = _rng.randf_range(0.28, 0.45)
				cono_f.height = _rng.randf_range(0.35, 0.65)
				cono_f.material = mat_roca
				veg.mesh = cono_f
				veg.position = Vector3(px, cono_f.height * 0.5, pz)
			elif tipo_v == 2:
				# Piedra ardiente / esquirla de obsidiana
				var cono_ob: CylinderMesh = CylinderMesh.new()
				cono_ob.radial_segments = 5
				cono_ob.top_radius = 0.03
				cono_ob.bottom_radius = _rng.randf_range(0.18, 0.35)
				cono_ob.height = _rng.randf_range(0.40, 0.75)
				cono_ob.material = mat_obs
				veg.mesh = cono_ob
				veg.position = Vector3(px, cono_ob.height * 0.5, pz)
			else:
				# Huesos calcinados
				var box_h: BoxMesh = BoxMesh.new()
				box_h.size = Vector3(_rng.randf_range(0.45, 0.85), 0.14, 0.16)
				box_h.material = mat_hueso
				veg.mesh = box_h
				veg.position = Vector3(px, 0.08, pz)
				veg.rotation.y = _rng.randf() * TAU
		else:
			var tipo_bosque: int = i % 5
			var mat_mad_s: Material = _materiales_bioma["madera"]
			var mat_mus_s: Material = _materiales_bioma["musgo"]
			if tipo_bosque == 0:
				# Helecho en cruz sin colisión (2 frondas inclinadas cruzadas)
				var fronda_a: BoxMesh = BoxMesh.new()
				fronda_a.size = Vector3(_rng.randf_range(0.55, 0.85), _rng.randf_range(0.32, 0.52), 0.06)
				fronda_a.material = mats_hojas[i % mats_hojas.size()]
				veg.name = "FernCross_%d" % i
				veg.mesh = fronda_a
				veg.position = Vector3(px, fronda_a.size.y * 0.45, pz)
				veg.rotation_degrees = Vector3(12.0, _rng.randf() * 180.0, 0.0)
				var fronda_b_inst: MeshInstance3D = MeshInstance3D.new()
				fronda_b_inst.mesh = fronda_a
				fronda_b_inst.rotation_degrees = Vector3(-12.0, 90.0, 0.0)
				veg.add_child(fronda_b_inst)
			elif tipo_bosque == 1:
				# Mata de pasto facetada
				var cono_pasto: CylinderMesh = CylinderMesh.new()
				cono_pasto.radial_segments = 5
				cono_pasto.top_radius = 0.02
				cono_pasto.bottom_radius = _rng.randf_range(0.24, 0.42)
				cono_pasto.height = _rng.randf_range(0.36, 0.68)
				cono_pasto.material = mats_hojas[i % mats_hojas.size()]
				veg.mesh = cono_pasto
				veg.position = Vector3(px, cono_pasto.height * 0.5, pz)
				veg.rotation.y = _rng.randf() * TAU
			elif tipo_bosque == 2:
				# Flor silvestre o seta luminiscente (más intensa en Arboleda Crepuscular)
				var usar_seta: bool = (i % 2 == 0) or (_ambiente_bosque_actual == "Arboleda Crepuscular")
				var pm_fl: PrismMesh = PrismMesh.new()
				pm_fl.size = Vector3(0.24, 0.28, 0.24) if usar_seta else Vector3(0.20, 0.24, 0.20)
				pm_fl.material = mat_seta if usar_seta else mat_flor
				veg.mesh = pm_fl
				veg.position = Vector3(px, 0.14, pz)
				veg.rotation.y = _rng.randf() * TAU
			elif tipo_bosque == 3:
				# Piedrita plana musgosa
				var cyl_pd: CylinderMesh = CylinderMesh.new()
				cyl_pd.radial_segments = 6
				cyl_pd.top_radius = _rng.randf_range(0.24, 0.40)
				cyl_pd.bottom_radius = cyl_pd.top_radius * 1.15
				cyl_pd.height = 0.11
				cyl_pd.material = mat_roca if (i % 2 == 0) else mat_mus_s
				veg.mesh = cyl_pd
				veg.position = Vector3(px, 0.055, pz)
				veg.rotation.y = _rng.randf() * TAU
			else:
				# Tocón pequeño musgoso sin colisión
				var cyl_tc: CylinderMesh = CylinderMesh.new()
				cyl_tc.radial_segments = 6
				cyl_tc.top_radius = 0.22
				cyl_tc.bottom_radius = 0.30
				cyl_tc.height = 0.34
				cyl_tc.material = mat_mad_s
				veg.mesh = cyl_tc
				veg.position = Vector3(px, 0.17, pz)
				veg.rotation.y = _rng.randf() * TAU

		padre_celda.add_child(veg)


func _poblar_celda_central(padre_celda: Node3D) -> void:
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_luz_calida: Material = _materiales_bioma["luz_calida"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mats_hojas: Array = _materiales_bioma["mats_hojas"]
	var mat_musgo: Material = _materiales_bioma["musgo"]

	# --- 4 VARIANTES ARQUITECTÓNICAS DE PLAZA CENTRAL (Fase 9.3 / 13.3 / 15.2 / 16.2) ---
	# Mantiene despejado el centro (radio >= 9.5 m libre de obstáculos para spawn y RaidAltar)
	if bioma_mapa == "Montanas":
		_poblar_plaza_central_montanas(padre_celda)
	elif bioma_mapa == "Volcan":
		_poblar_plaza_central_volcan(padre_celda)
	else:
		_poblar_plaza_central_estandar(padre_celda, mat_roca, mat_luz_calida, mat_madera, mat_musgo)

	# Estructuras en las esquinas exteriores de la celda central (en Volcán solo sobre la Isla Central seca, r <= 12.2 m)
	if bioma_mapa == "Volcan":
		var offsets_borde_isla: Array[Vector3] = [
			Vector3(-8.4, 0.0, -8.4),
			Vector3(8.4, 0.0, -8.4),
			Vector3(-8.4, 0.0, 8.4),
			Vector3(8.4, 0.0, 8.4),
		]
		for idx_bv: int in range(offsets_borde_isla.size()):
			var pos_bv: Vector3 = offsets_borde_isla[idx_bv]
			var esc_bv: float = _rng.randf_range(0.78, 0.96)
			if idx_bv % 2 == 0:
				_construir_columnas_basalto(padre_celda, pos_bv, esc_bv)
			else:
				_construir_osario_gigante_volcan(padre_celda, pos_bv, esc_bv * 0.72)

		# 2 bocas de géiser sobre los bordes secos de la Isla Central (2 + 8 exteriores = 10 géiseres)
		_registrar_boca_geiser_volcan(padre_celda, Vector3(6.8, 0.0, -9.2))
		_registrar_boca_geiser_volcan(padre_celda, Vector3(-6.8, 0.0, 9.2))
		return

	var offsets_esquinas: Array[Vector3] = [
		Vector3(-13.0, 0.0, -13.0), Vector3(-10.5, 0.0, -13.5), Vector3(-13.5, 0.0, -10.5),
		Vector3(13.0, 0.0, -13.0), Vector3(10.5, 0.0, -13.5), Vector3(13.5, 0.0, -10.5),
		Vector3(-13.0, 0.0, 13.0), Vector3(-10.5, 0.0, 13.5), Vector3(-13.5, 0.0, 10.5),
		Vector3(13.0, 0.0, 13.0), Vector3(10.5, 0.0, 13.5), Vector3(13.5, 0.0, 10.5),
	]
	for idx_esq: int in range(offsets_esquinas.size()):
		var pos_arb: Vector3 = offsets_esquinas[idx_esq]
		var esc: float = _rng.randf_range(0.9, 1.2)
		if bioma_mapa == "Montanas":
			if idx_esq % 3 == 0:
				_construir_aguja_hielo_glaciar(padre_celda, pos_arb, esc)
			else:
				_construir_pino_helado(padre_celda, pos_arb, esc)
		else:
			if _rng.randf() < 0.5:
				_construir_pino_multicapa(padre_celda, pos_arb, esc, mat_madera, mats_hojas)
			else:
				_construir_roble_antiguo(padre_celda, pos_arb, esc, mat_madera, mats_hojas)

	# Elementos específicos por bioma en la corona externa de la celda central
	if bioma_mapa == "Montanas":
		var pos_arbustos_c: Array[Vector3] = [
			Vector3(-10.2, 0.0, -10.2),
			Vector3(10.2, 0.0, -10.2),
			Vector3(-10.2, 0.0, 10.2),
			Vector3(10.2, 0.0, 10.2),
		]
		for p_ab: Vector3 in pos_arbustos_c:
			_construir_arbusto_nevado_camuflaje(padre_celda, p_ab, _rng.randf_range(0.95, 1.15))
		_construir_atalaya_montana(padre_celda, Vector3(-14.6, 0.0, 0.0), 0.90)
		_construir_arco_glaciar(padre_celda, Vector3(14.6, 0.0, 0.0), 0.88)
		_construir_cascada_congelada(padre_celda, Vector3(0.0, 0.0, -15.2), 0.84)
		_construir_puente_alpino(padre_celda, Vector3(0.0, 0.0, 15.0), 0.76)
		for i: int in range(4):
			var ang_r: float = float(i) * (TAU / 4.0) + 0.35
			var pos_r: Vector3 = Vector3(cos(ang_r) * 12.8, 0.0, sin(ang_r) * 12.8)
			_construir_roca_musgosa(padre_celda, pos_r, _rng.randf_range(0.8, 1.1), mat_roca, mat_musgo)
	else:
		for i: int in range(8):
			var ang_r: float = float(i) * (TAU / 8.0) + 0.2
			var rad_r: float = 12.5
			var pos_r: Vector3 = Vector3(cos(ang_r) * rad_r, 0.0, sin(ang_r) * rad_r)
			_construir_roca_musgosa(padre_celda, pos_r, _rng.randf_range(0.7, 1.1), mat_roca, mat_musgo)


func _poblar_plaza_central_volcan(padre_celda: Node3D) -> void:
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var mat_hueso: Material = _materiales_bioma["hueso_volcan"]
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", mat_roca_osc)

	# Losas basálticas guía hacia las 4 salidas de los puentes cardinales (y = 0.025, sin colisiones)
	var malla_losa_card: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(2.6, 1.25, 2.35, 1.05, 0.036)
	for dir_c: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		var rot_c: float = 0.0 if absf(dir_c.z) > 0.5 else 90.0
		for step_c: int in range(2):
			var pos_lc: Vector3 = dir_c * (9.2 + float(step_c) * 2.15)
			LowPolyModelFactory.agregar_malla_custom(
				padre_celda,
				"VolcanoCausewayEntrySlab",
				malla_losa_card,
				Vector3(pos_lc.x, 0.025, pos_lc.z),
				Vector3(0.0, rot_c, 0.0),
				mat_obs
			)

	match _variante_plaza_central:
		0:
			# Variante 0: Círculo ceremonial de losas de obsidiana grabadas, 4 pilares con braseros de magma y 4 portales/arcos en las salidas de los puentes
			var malla_losa_v: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.95, 1.35, 1.72, 1.12, 0.04)
			for i_lv: int in range(12):
				var ang_lv: float = float(i_lv) * (TAU / 12.0)
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda,
					"CentralVolcanoSlab_%d" % i_lv,
					malla_losa_v,
					Vector3(cos(ang_lv) * 7.8, 0.024, sin(ang_lv) * 7.8),
					Vector3(0.0, -rad_to_deg(ang_lv), 0.0),
					mat_obs if (i_lv % 2 == 0) else mat_roca_osc
				)
				if i_lv % 3 == 0:
					LowPolyModelFactory.agregar_malla_custom(
						padre_celda,
						"CentralVolcanoSlabRune_%d" % i_lv,
						LowPolyModelFactory.crear_prisma_trapezoidal(0.85, 0.24, 0.72, 0.18, 0.025),
						Vector3(cos(ang_lv) * 7.8, 0.048, sin(ang_lv) * 7.8),
						Vector3(0.0, -rad_to_deg(ang_lv), 0.0),
						mat_veta
					)

			for idx_b: int in range(4):
				var ang_b: float = float(idx_b) * (TAU / 4.0) + PI * 0.25
				var pos_b: Vector3 = Vector3(cos(ang_b) * 10.4, 0.0, sin(ang_b) * 10.4)
				var pilar_b: StaticBody3D = StaticBody3D.new()
				pilar_b.name = "CentralVolcanoBrazier_%d" % idx_b
				pilar_b.collision_layer = 1
				pilar_b.collision_mask = 0
				pilar_b.position = pos_b
				padre_celda.add_child(pilar_b)

				LowPolyModelFactory.agregar_malla_custom(
					pilar_b, "BrazierShaft", LowPolyModelFactory.crear_prisma_trapezoidal(1.30, 1.30, 0.92, 0.92, 2.10),
					Vector3(0.0, 1.05, 0.0), Vector3(0.0, 45.0, 0.0), mat_obs
				)
				LowPolyModelFactory.agregar_malla_custom(
					pilar_b, "BrazierBowl", LowPolyModelFactory.crear_prisma_trapezoidal(0.96, 0.96, 1.44, 1.44, 0.48),
					Vector3(0.0, 2.28, 0.0), Vector3.ZERO, mat_hierro
				)
				LowPolyModelFactory.agregar_malla_custom(
					pilar_b, "BrazierMagmaFlame", LowPolyModelFactory.crear_hoja_biselada(0.56, 0.20, 0.48, 0.36, 0.68),
					Vector3(0.0, 2.58, 0.0), Vector3(0.0, float(idx_b) * 40.0, 0.0), mat_veta
				)
				var col_pb: CollisionShape3D = CollisionShape3D.new()
				var cyl_pb: CylinderShape3D = CylinderShape3D.new()
				cyl_pb.radius = 0.72
				cyl_pb.height = 2.6
				col_pb.shape = cyl_pb
				col_pb.position = Vector3(0.0, 1.3, 0.0)
				pilar_b.add_child(col_pb)

				# Portal / arco ceremonial en las 4 salidas de los puentes cardinales (r = 12.1 m, luz libre 5.8 m)
				var ang_port: float = float(idx_b) * (TAU / 4.0)
				var portal_n: Node3D = Node3D.new()
				portal_n.name = "CentralVolcanoPortal_%d" % idx_b
				portal_n.position = Vector3(cos(ang_port) * 12.1, 0.0, sin(ang_port) * 12.1)
				portal_n.rotation.y = -ang_port + PI * 0.5
				padre_celda.add_child(portal_n)
				for lado_p: float in [-1.0, 1.0]:
					LowPolyModelFactory.agregar_malla_custom(
						portal_n, "PortalJamb_%d" % (0 if lado_p < 0.0 else 1),
						LowPolyModelFactory.crear_prisma_trapezoidal(1.10, 1.15, 0.78, 0.85, 4.35),
						Vector3(lado_p * 3.15, 2.18, 0.0), Vector3(0.0, 0.0, lado_p * 5.0), mat_roca
					)
				LowPolyModelFactory.agregar_malla_custom(
					portal_n, "PortalLintel", LowPolyModelFactory.crear_prisma_trapezoidal(7.2, 1.25, 6.4, 0.92, 0.88),
					Vector3(0.0, 4.48, 0.0), Vector3.ZERO, mat_obs
				)

		1:
			# Variante 1: Corona de 6 monolitos hexagonales de basalto inclinados hacia afuera con grietas incandescentes y cadenas de hierro forjado
			var malla_mono_v: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.55, 1.45, 0.82, 0.76, 4.75, -0.35)
			var malla_eslabon: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.20, 0.42, 0.18, 0.24)
			for i_mv: int in range(6):
				var ang_mv: float = float(i_mv) * (TAU / 6.0) + deg_to_rad(30.0)
				var pos_mv: Vector3 = Vector3(cos(ang_mv) * 10.6, 0.0, sin(ang_mv) * 10.6)
				var mono: StaticBody3D = StaticBody3D.new()
				mono.name = "CentralBasaltMonolith_%d" % i_mv
				mono.collision_layer = 1
				mono.collision_mask = 0
				mono.position = pos_mv
				mono.rotation.y = -ang_mv + PI * 0.5
				padre_celda.add_child(mono)

				LowPolyModelFactory.agregar_malla_custom(mono, "MonolithShaft", malla_mono_v, Vector3(0.0, 2.35, 0.0), Vector3(-11.0, 0.0, 0.0), mat_obs if (i_mv % 2 == 0) else mat_roca_osc)
				LowPolyModelFactory.agregar_malla_custom(
					mono, "MonolithCrackGlow", LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.14, 0.12, 0.12, 3.35),
					Vector3(0.0, 2.25, -0.58), Vector3(-11.0, 0.0, 0.0), mat_veta if (i_mv % 2 == 0) else mat_lava
				)
				# Collarín y cadena colgante forjada con eslabones facetados (cero TorusMesh)
				LowPolyModelFactory.agregar_malla_custom(
					mono, "MonolithIronCollar", LowPolyModelFactory.crear_prisma_trapezoidal(1.36, 1.28, 1.28, 1.22, 0.30),
					Vector3(0.0, 2.55, -0.10), Vector3(-11.0, 0.0, 0.0), mat_hierro
				)
				for idx_esl: int in range(3):
					LowPolyModelFactory.agregar_malla_custom(
						mono, "MonolithChainLink_%d" % idx_esl, malla_eslabon,
						Vector3(0.66 + float(idx_esl) * 0.36, 2.28 - float(idx_esl) * 0.34, -0.12),
						Vector3(0.0, 28.0 if (idx_esl % 2 == 0) else -28.0, -34.0),
						mat_hierro
					)

				var col_mv: CollisionShape3D = CollisionShape3D.new()
				var box_mv: BoxShape3D = BoxShape3D.new()
				box_mv.size = Vector3(1.5, 4.8, 1.4)
				col_mv.shape = box_mv
				col_mv.position = Vector3(0.0, 2.4, 0.0)
				mono.add_child(col_mv)

		2:
			# Variante 2: Plaza de forja volcánica con fosos laterales de magma enrejados, 4 yunques de basalto y columnas humeantes en los bordes
			for idx_fg: int in range(4):
				var ang_fg: float = float(idx_fg) * (TAU / 4.0) + PI * 0.25
				# Foso de magma enrejado al ras del piso (transitable, r = 8.4 m)
				var pos_foso: Vector3 = Vector3(cos(ang_fg) * 8.4, 0.0, sin(ang_fg) * 8.4)
				var foso_n: Node3D = Node3D.new()
				foso_n.name = "CentralForgeGratePit_%d" % idx_fg
				foso_n.position = pos_foso
				foso_n.rotation.y = -ang_fg + PI * 0.5
				padre_celda.add_child(foso_n)
				LowPolyModelFactory.agregar_malla_custom(
					foso_n, "ForgePitMagmaGlow", LowPolyModelFactory.crear_prisma_trapezoidal(2.6, 1.5, 2.4, 1.35, 0.03),
					Vector3(0.0, 0.018, 0.0), Vector3.ZERO, mat_lava
				)
				for idx_bar: int in range(4):
					var bx: float = lerpf(-0.95, 0.95, float(idx_bar) / 3.0)
					LowPolyModelFactory.agregar_malla_custom(
						foso_n, "ForgeGrateBar_%d" % idx_bar, LowPolyModelFactory.crear_prisma_trapezoidal(0.14, 1.55, 0.12, 1.50, 0.05),
						Vector3(bx, 0.036, 0.0), Vector3.ZERO, mat_hierro
					)

				# Yunque de basalto y columna humeante en el borde (r = 10.6 m / 11.6 m)
				var pos_col: Vector3 = Vector3(cos(ang_fg) * 11.2, 0.0, sin(ang_fg) * 11.2)
				var col_fg: StaticBody3D = StaticBody3D.new()
				col_fg.name = "CentralForgePillar_%d" % idx_fg
				col_fg.collision_layer = 1
				col_fg.collision_mask = 0
				col_fg.position = pos_col
				col_fg.rotation.y = -ang_fg + PI * 0.5
				padre_celda.add_child(col_fg)

				LowPolyModelFactory.agregar_malla_custom(
					col_fg, "ForgeStackBase", LowPolyModelFactory.crear_prisma_trapezoidal(1.65, 1.65, 1.15, 1.15, 3.85),
					Vector3(0.0, 1.92, 0.0), Vector3.ZERO, mat_roca_osc
				)
				LowPolyModelFactory.agregar_malla_custom(
					col_fg, "ForgeStackEmberMouth", LowPolyModelFactory.crear_prisma_trapezoidal(0.95, 0.95, 0.80, 0.80, 0.16),
					Vector3(0.0, 3.88, 0.0), Vector3.ZERO, mat_veta
				)
				LowPolyModelFactory.agregar_malla_custom(
					col_fg, "CentralForgeAnvil_%d" % idx_fg, LowPolyModelFactory.crear_prisma_trapezoidal(0.86, 0.58, 1.28, 0.66, 0.68),
					Vector3(0.0, 0.34, -1.35), Vector3.ZERO, mat_hierro
				)
				var col_fp: CollisionShape3D = CollisionShape3D.new()
				var box_fp: BoxShape3D = BoxShape3D.new()
				box_fp.size = Vector3(1.65, 3.9, 1.85)
				col_fp.shape = box_fp
				col_fp.position = Vector3(0.0, 1.95, -0.25)
				col_fg.add_child(col_fp)

		3, _:
			# Variante 3: Ruinas del santuario de la caldera con 4 arcos partidos diagonales, cráneos monumentales y fisuras luminosas en el piso
			for idx_r: int in range(4):
				var ang_r: float = float(idx_r) * (TAU / 4.0) + PI * 0.25
				var pos_r: Vector3 = Vector3(cos(ang_r) * 10.8, 0.0, sin(ang_r) * 10.8)
				var ruina_v: StaticBody3D = StaticBody3D.new()
				ruina_v.name = "CentralRuinsPillar_%d" % idx_r
				ruina_v.collision_layer = 1
				ruina_v.collision_mask = 0
				ruina_v.position = pos_r
				ruina_v.rotation.y = -ang_r + PI * 0.5
				padre_celda.add_child(ruina_v)

				LowPolyModelFactory.agregar_malla_custom(
					ruina_v, "BrokenCalderaArchColumn", LowPolyModelFactory.crear_prisma_trapezoidal(1.48, 1.42, 0.96, 0.92, 4.15, 0.18),
					Vector3(0.0, 2.08, 0.0), Vector3(7.0, 0.0, -9.0), mat_roca
				)
				LowPolyModelFactory.agregar_malla_custom(
					ruina_v, "BrokenCalderaArchSpan", LowPolyModelFactory.crear_prisma_trapezoidal(2.85, 0.92, 2.15, 0.72, 0.85),
					Vector3(1.35, 3.65, 0.0), Vector3(0.0, 0.0, -18.0), mat_obs
				)
				# Cráneo monumental coronando el pilar de entrada
				LowPolyModelFactory.agregar_malla_custom(
					ruina_v, "SanctuaryMonumentSkull", LowPolyModelFactory.crear_prisma_trapezoidal(0.95, 1.05, 0.76, 0.84, 0.88, 0.10),
					Vector3(0.0, 4.48, -0.10), Vector3(6.0, 0.0, 0.0), mat_hueso
				)
				for ex_s: float in [-0.20, 0.20]:
					LowPolyModelFactory.agregar_malla_custom(
						ruina_v, "SanctuarySkullEye_%d" % (0 if ex_s < 0.0 else 1),
						LowPolyModelFactory.crear_prisma_trapezoidal(0.16, 0.14, 0.12, 0.12, 0.14),
						Vector3(ex_s, 4.52, -0.58), Vector3.ZERO, mat_veta
					)

				var col_rv: CollisionShape3D = CollisionShape3D.new()
				var box_rv: BoxShape3D = BoxShape3D.new()
				box_rv.size = Vector3(1.55, 4.5, 1.45)
				col_rv.shape = box_rv
				col_rv.position = Vector3(0.0, 2.25, 0.0)
				ruina_v.add_child(col_rv)

				# Fisura luminosa radial en el piso (sin colisión)
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda,
					"CentralCalderaFloorFissure_%d" % idx_r,
					LowPolyModelFactory.crear_prisma_trapezoidal(0.32, 3.6, 0.16, 3.2, 0.03),
					Vector3(cos(ang_r) * 8.2, 0.018, sin(ang_r) * 8.2),
					Vector3(0.0, -rad_to_deg(ang_r) + 90.0, 0.0),
					mat_lava if (idx_r % 2 == 0) else mat_veta
				)


func _poblar_plaza_central_estandar(
	padre_celda: Node3D,
	mat_roca: Material,
	mat_luz_calida: Material,
	mat_madera: Material,
	mat_musgo: Material
) -> void:
	match _variante_plaza_central:
		0: # Variante 0: Plaza circular de losas antiguas con 4 faroles rúnicos y arcos cardinales
			if bioma_mapa == "Bosque":
				var malla_losa_c: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.85, 1.25, 1.65, 1.05, 0.04)
				for i_l: int in range(14):
					var ang_l: float = float(i_l) * (TAU / 14.0)
					LowPolyModelFactory.agregar_malla_custom(
						padre_celda,
						"CentralPlazaSlab_%d" % i_l,
						malla_losa_c,
						Vector3(cos(ang_l) * 7.6, 0.02, sin(ang_l) * 7.6),
						Vector3(0.0, -rad_to_deg(ang_l), 0.0),
						mat_roca
					)
				for i_card: int in range(4):
					var ang_c: float = float(i_card) * (TAU / 4.0)
					var pos_arc: Vector3 = Vector3(cos(ang_c) * 10.6, 0.0, sin(ang_c) * 10.6)
					var arco_c: StaticBody3D = _construir_arco_ancestral_central(padre_celda, pos_arc, mat_roca)
					arco_c.rotation.y = -ang_c + PI * 0.5
					var pos_farol_c: Vector3 = Vector3(cos(ang_c + PI * 0.25) * 9.6, 0.0, sin(ang_c + PI * 0.25) * 9.6)
					_construir_farol_runico(padre_celda, pos_farol_c, mat_roca, mat_luz_calida)
			else:
				for i_arc: int in range(6):
					var ang_a: float = float(i_arc) * (TAU / 6.0)
					var pos_a: Vector3 = Vector3(cos(ang_a) * 10.5, 0.0, sin(ang_a) * 10.5)
					_construir_arco_ancestral_central(padre_celda, pos_a, mat_roca)
					var pos_farol_0: Vector3 = Vector3(cos(ang_a + PI / 6.0) * 9.2, 0.0, sin(ang_a + PI / 6.0) * 9.2)
					_construir_farol_runico(padre_celda, pos_farol_0, mat_roca, mat_luz_calida)
		1: # Variante 1: Plaza rodeada de agua/estanques con puentes de madera y nenúfares (conserva CentralMoatDisc + CentralIslandDisc)
			var mat_foso: Material = _materiales_bioma["agua"] if bioma_mapa == "Bosque" else (_materiales_bioma["hielo_glaciar"] if bioma_mapa == "Montanas" else _materiales_bioma["lava"])
			var foso_malla: MeshInstance3D = MeshInstance3D.new()
			foso_malla.name = "CentralMoatDisc"
			var cyl_foso: CylinderMesh = CylinderMesh.new()
			cyl_foso.radial_segments = 24
			cyl_foso.top_radius = 13.8
			cyl_foso.bottom_radius = 13.8
			cyl_foso.height = 0.03
			cyl_foso.material = mat_foso
			foso_malla.mesh = cyl_foso
			foso_malla.position = Vector3(0.0, 0.015, 0.0)
			padre_celda.add_child(foso_malla)

			# Isla interior elevada en y = 0.04 m (radio libre 9.0 m para spawn y RaidAltar)
			var isla_malla: MeshInstance3D = MeshInstance3D.new()
			isla_malla.name = "CentralIslandDisc"
			var cyl_isla: CylinderMesh = CylinderMesh.new()
			cyl_isla.radial_segments = 24
			cyl_isla.top_radius = 9.0
			cyl_isla.bottom_radius = 9.2
			cyl_isla.height = 0.08
			cyl_isla.material = _materiales_bioma["suelo"]
			isla_malla.mesh = cyl_isla
			isla_malla.position = Vector3(0.0, 0.04, 0.0)
			padre_celda.add_child(isla_malla)

			# 12 rocas individuales bajas en la orilla exterior del foso
			for i_rf: int in range(12):
				var ang_rf: float = float(i_rf) * (TAU / 12.0)
				var pos_rf: Vector3 = Vector3(cos(ang_rf) * 14.1, 0.12, sin(ang_rf) * 14.1)
				var roca_f: MeshInstance3D = MeshInstance3D.new()
				var sph_rf: SphereMesh = SphereMesh.new()
				sph_rf.radius = 0.50
				sph_rf.height = 0.38
				sph_rf.radial_segments = 6
				sph_rf.rings = 3
				sph_rf.material = mat_roca
				roca_f.mesh = sph_rf
				roca_f.position = pos_rf
				padre_celda.add_child(roca_f)

			if bioma_mapa == "Bosque":
				var mat_nen_c: Material = _materiales_bioma.get("nenufar", mat_musgo)
				var mat_fl_c: Material = _materiales_bioma.get("flor", mat_luz_calida)
				for i_nl: int in range(12):
					var ang_nl: float = float(i_nl) * (TAU / 12.0) + 0.28
					var pos_nl: Vector3 = Vector3(cos(ang_nl) * 11.4, 0.038, sin(ang_nl) * 11.4)
					if absf(pos_nl.x) < 2.3 or absf(pos_nl.z) < 2.3:
						continue
					var pad_c: MeshInstance3D = MeshInstance3D.new()
					pad_c.name = "CentralLilyPad_%d" % i_nl
					var cyl_nl: CylinderMesh = CylinderMesh.new()
					cyl_nl.radial_segments = 7
					cyl_nl.top_radius = 0.48
					cyl_nl.bottom_radius = 0.44
					cyl_nl.height = 0.025
					cyl_nl.material = mat_nen_c
					pad_c.mesh = cyl_nl
					pad_c.position = pos_nl
					padre_celda.add_child(pad_c)
					if i_nl % 2 == 0:
						var fl_nl: MeshInstance3D = MeshInstance3D.new()
						var pm_nl: PrismMesh = PrismMesh.new()
						pm_nl.size = Vector3(0.22, 0.16, 0.22)
						pm_nl.material = mat_fl_c
						fl_nl.mesh = pm_nl
						fl_nl.position = pos_nl + Vector3(0.0, 0.09, 0.0)
						padre_celda.add_child(fl_nl)
				for i_fc: int in range(4):
					var ang_fc: float = deg_to_rad(45.0 + float(i_fc) * 90.0)
					_construir_farol_runico(padre_celda, Vector3(cos(ang_fc) * 14.3, 0.0, sin(ang_fc) * 14.3), mat_roca, mat_luz_calida)

			var dirs_puente: Array[Vector3] = [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
			for dir_p: Vector3 in dirs_puente:
				var puente_nodo: StaticBody3D = StaticBody3D.new()
				puente_nodo.name = "CentralMoatBridge"
				puente_nodo.collision_layer = 1
				puente_nodo.collision_mask = 0
				puente_nodo.position = dir_p * 11.4
				padre_celda.add_child(puente_nodo)

				var largo_pt: float = 6.2
				var ancho_pt: float = 3.4
				var tam_puente: Vector3 = Vector3(ancho_pt, 0.24, largo_pt) if (dir_p.z != 0.0) else Vector3(largo_pt, 0.24, ancho_pt)
				var box_pt: BoxMesh = BoxMesh.new()
				box_pt.size = tam_puente
				box_pt.material = mat_madera if bioma_mapa == "Bosque" else mat_roca
				var mi_pt: MeshInstance3D = MeshInstance3D.new()
				mi_pt.mesh = box_pt
				mi_pt.position = Vector3(0.0, 0.08, 0.0)
				puente_nodo.add_child(mi_pt)

				var col_pt: CollisionShape3D = CollisionShape3D.new()
				var box_c_pt: BoxShape3D = BoxShape3D.new()
				box_c_pt.size = tam_puente
				col_pt.shape = box_c_pt
				col_pt.position = mi_pt.position
				puente_nodo.add_child(col_pt)

				_registrar_corredor_ocupado(Vector2.ZERO, Vector2(dir_p.x * 14.2, dir_p.z * 14.2), 2.2, "puente_foso")
			_registrar_zona_ocupada(Vector2.ZERO, 14.5, "foso_central")
		2: # Variante 2: Claro ceremonial con 6 monolitos musgosos facetados en semicírculo, braseros y senderos de piedra
			if bioma_mapa == "Bosque":
				var malla_mono_b: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.32, 0.96, 0.72, 0.54, 4.8, 0.14)
				var mat_fuego_c: Material = _materiales_bioma["fuego"]
				for i_m: int in range(6):
					var ang_m: float = lerpf(-PI * 0.78, PI * 0.78, float(i_m) / 5.0) - PI * 0.5
					var pos_mono: Vector3 = Vector3(cos(ang_m) * 10.4, 0.0, sin(ang_m) * 10.4)
					var cuerpo_mono: StaticBody3D = StaticBody3D.new()
					cuerpo_mono.name = "CentralMonolith_%d" % i_m
					cuerpo_mono.collision_layer = 1
					cuerpo_mono.collision_mask = 0
					cuerpo_mono.position = pos_mono
					cuerpo_mono.rotation.y = -ang_m
					cuerpo_mono.rotation.z = 0.09
					padre_celda.add_child(cuerpo_mono)

					LowPolyModelFactory.agregar_malla_custom(cuerpo_mono, "MonolithStone", malla_mono_b, Vector3(0.0, 2.4, 0.0), Vector3.ZERO, mat_roca)
					var malla_musgo_top: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.84, 0.64, 0.54, 0.42, 0.28)
					LowPolyModelFactory.agregar_malla_custom(cuerpo_mono, "MonolithMossCap", malla_musgo_top, Vector3(0.0, 4.72, 0.12), Vector3.ZERO, mat_musgo)

					var col_m: CollisionShape3D = CollisionShape3D.new()
					var box_c_m: BoxShape3D = BoxShape3D.new()
					box_c_m.size = Vector3(1.25, 4.8, 0.92)
					col_m.shape = box_c_m
					col_m.position = Vector3(0.0, 2.4, 0.0)
					cuerpo_mono.add_child(col_m)

					if i_m % 2 == 0:
						_construir_fogata(padre_celda, Vector3(cos(ang_m) * 9.1, 0.0, sin(ang_m) * 9.1), 0.75, mat_roca, mat_fuego_c)

				# Senderos radiales de losas planas
				var malla_paso: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.5, 1.1, 1.35, 0.95, 0.036)
				for dir_s: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
					for paso_k: int in range(3):
						var p_losa: Vector3 = dir_s * (6.2 + float(paso_k) * 2.2)
						LowPolyModelFactory.agregar_malla_custom(padre_celda, "CeremonialSlab", malla_paso, Vector3(p_losa.x, 0.02, p_losa.z), Vector3.ZERO, mat_roca)
			else:
				for i_m: int in range(8):
					var ang_m: float = float(i_m) * (TAU / 8.0)
					var pos_mono: Vector3 = Vector3(cos(ang_m) * 9.8, 0.0, sin(ang_m) * 9.8)
					var cuerpo_mono: StaticBody3D = StaticBody3D.new()
					cuerpo_mono.name = "CentralMonolith_%d" % i_m
					cuerpo_mono.collision_layer = 1
					cuerpo_mono.collision_mask = 0
					cuerpo_mono.position = pos_mono
					cuerpo_mono.rotation.y = ang_m
					cuerpo_mono.rotation.z = 0.12
					padre_celda.add_child(cuerpo_mono)

					var malla_mono: MeshInstance3D = MeshInstance3D.new()
					var box_m: BoxMesh = BoxMesh.new()
					box_m.size = Vector3(1.1, 6.5, 0.85)
					box_m.material = mat_roca
					malla_mono.mesh = box_m
					malla_mono.position = Vector3(0.0, 3.25, 0.0)
					cuerpo_mono.add_child(malla_mono)

					var col_m: CollisionShape3D = CollisionShape3D.new()
					var box_c_m: BoxShape3D = BoxShape3D.new()
					box_c_m.size = box_m.size
					col_m.shape = box_c_m
					col_m.position = malla_mono.position
					cuerpo_mono.add_child(col_m)
		3, _: # Variante 3: Patio de ruinas derrumbadas con columnas partidas inclinadas, enredaderas y linternas
			if bioma_mapa == "Bosque":
				var esquinas_ruina: Array[Vector3] = [
					Vector3(-7.4, 0.0, -7.4),
					Vector3(7.4, 0.0, -7.4),
					Vector3(-7.4, 0.0, 7.4),
					Vector3(7.4, 0.0, 7.4),
				]
				var malla_col_rota: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.15, 1.15, 0.78, 0.78, 3.6, 0.12)
				var malla_muro_r: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(2.8, 0.65, 2.2, 0.50, 1.35)
				for idx_er: int in range(esquinas_ruina.size()):
					var p_er: Vector3 = esquinas_ruina[idx_er].normalized() * 10.4
					var ruina_c: StaticBody3D = StaticBody3D.new()
					ruina_c.name = "CentralRuinsPillar_%d" % idx_er
					ruina_c.collision_layer = 1
					ruina_c.collision_mask = 0
					ruina_c.position = p_er
					ruina_c.rotation.y = atan2(p_er.x, p_er.z)
					padre_celda.add_child(ruina_c)

					LowPolyModelFactory.agregar_malla_custom(ruina_c, "BrokenColumn", malla_col_rota, Vector3(0.0, 1.8, 0.0), Vector3(8.0, 0.0, -10.0), mat_roca)
					LowPolyModelFactory.agregar_malla_custom(ruina_c, "RuinsLowWall", malla_muro_r, Vector3(1.6, 0.67, 0.0), Vector3(0.0, 22.0, 0.0), mat_roca)
					# Enredadera verde trepando la columna
					var malla_enr: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.42, 0.18, 0.24, 0.14, 2.4)
					LowPolyModelFactory.agregar_malla_custom(ruina_c, "RuinsVine_%d" % idx_er, malla_enr, Vector3(0.0, 1.4, -0.52), Vector3(8.0, 0.0, 12.0), mat_musgo)

					var col_r: CollisionShape3D = CollisionShape3D.new()
					var box_c_r: BoxShape3D = BoxShape3D.new()
					box_c_r.size = Vector3(1.3, 3.6, 1.3)
					col_r.shape = box_c_r
					col_r.position = Vector3(0.0, 1.8, 0.0)
					ruina_c.add_child(col_r)

					var dir_lint: Vector3 = Vector3(-p_er.z, 0.0, p_er.x).normalized()
					_construir_farol_runico(padre_celda, p_er + dir_lint * 2.4, mat_roca, mat_luz_calida)
			else:
				var esquinas_torre: Array[Vector3] = [
					Vector3(-9.8, 0.0, -9.8),
					Vector3(9.8, 0.0, -9.8),
					Vector3(-9.8, 0.0, 9.8),
					Vector3(9.8, 0.0, 9.8)
				]
				for p_t: Vector3 in esquinas_torre:
					var torre_cuerpo: StaticBody3D = StaticBody3D.new()
					torre_cuerpo.name = "CentralBastionTower"
					torre_cuerpo.collision_layer = 1
					torre_cuerpo.collision_mask = 0
					torre_cuerpo.position = p_t
					padre_celda.add_child(torre_cuerpo)

					var malla_t: MeshInstance3D = MeshInstance3D.new()
					var box_t: BoxMesh = BoxMesh.new()
					box_t.size = Vector3(2.6, 4.2, 2.6)
					box_t.material = mat_roca
					malla_t.mesh = box_t
					malla_t.position = Vector3(0.0, 2.1, 0.0)
					torre_cuerpo.add_child(malla_t)

					var col_t: CollisionShape3D = CollisionShape3D.new()
					var box_c_t: BoxShape3D = BoxShape3D.new()
					box_c_t.size = box_t.size
					col_t.shape = box_c_t
					col_t.position = malla_t.position
					torre_cuerpo.add_child(col_t)


func _poblar_plaza_central_montanas(padre_celda: Node3D) -> void:
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_runa: Material = _materiales_bioma["runa_azul"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]
	var mat_fuego: Material = _materiales_bioma["fuego"]
	var mat_luz: Material = _materiales_bioma["luz_calida"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_hierro: Material = _materiales_bioma.get("hierro_enano", mat_roca_osc)
	var mat_bronce: Material = _materiales_bioma.get("bronce_enano", mat_madera)

	# Losas escarchadas de aproximación sobre los 4 ejes cardinales (y = 0.03, sin colisiones)
	var malla_losa_eje: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(2.2, 1.15, 1.95, 0.98, 0.036)
	for dir_eje: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		var rot_eje: float = 0.0 if absf(dir_eje.z) > 0.5 else 90.0
		for paso_e: int in range(3):
			var p_eje: Vector3 = dir_eje * (7.2 + float(paso_e) * 2.1)
			LowPolyModelFactory.agregar_malla_custom(
				padre_celda,
				"MountainApproachSlab",
				malla_losa_eje,
				Vector3(p_eje.x, 0.030, p_eje.z),
				Vector3(0.0, rot_eje, 0.0),
				mat_roca
			)

	match _variante_plaza_central:
		0:
			# Variante 0: Plaza circular de losas rúnicas de granito con 4 braseros enanos y arcos de piedra cardinales
			var malla_losa_g: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.90, 1.28, 1.68, 1.08, 0.04)
			for i_l: int in range(14):
				var ang_l: float = float(i_l) * (TAU / 14.0)
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda,
					"CentralPlazaSlab_%d" % i_l,
					malla_losa_g,
					Vector3(cos(ang_l) * 7.8, 0.025, sin(ang_l) * 7.8),
					Vector3(0.0, -rad_to_deg(ang_l), 0.0),
					mat_roca if (i_l % 2 == 0) else mat_roca_osc
				)
			for i_card: int in range(4):
				var ang_c: float = float(i_card) * (TAU / 4.0)
				var pos_arc: Vector3 = Vector3(cos(ang_c) * 10.2, 0.0, sin(ang_c) * 10.2)
				var arco_c: StaticBody3D = _construir_arco_ancestral_central(padre_celda, pos_arc, mat_roca)
				arco_c.rotation.y = -ang_c + PI * 0.5

				var ang_br: float = ang_c + PI * 0.25
				var pos_br: Vector3 = Vector3(cos(ang_br) * 9.8, 0.0, sin(ang_br) * 9.8)
				var brasero_p: StaticBody3D = StaticBody3D.new()
				brasero_p.name = "DwarvenBrazier"
				brasero_p.collision_layer = 1
				brasero_p.collision_mask = 0
				brasero_p.position = pos_br
				padre_celda.add_child(brasero_p)
				LowPolyModelFactory.agregar_malla_custom(
					brasero_p, "PlazaBrazierBase", LowPolyModelFactory.crear_prisma_trapezoidal(1.05, 1.05, 0.72, 0.72, 0.90),
					Vector3(0.0, 0.45, 0.0), Vector3.ZERO, mat_roca_osc
				)
				LowPolyModelFactory.agregar_malla_custom(
					brasero_p, "PlazaBrazierBowl", LowPolyModelFactory.crear_prisma_trapezoidal(0.78, 0.78, 1.18, 1.18, 0.42),
					Vector3(0.0, 1.06, 0.0), Vector3.ZERO, mat_hierro
				)
				LowPolyModelFactory.agregar_malla_custom(
					brasero_p, "PlazaBrazierFlame", LowPolyModelFactory.crear_hoja_biselada(0.48, 0.14, 0.44, 0.34, 0.58),
					Vector3(0.0, 1.26, 0.0), Vector3(0.0, float(i_card) * 35.0, 0.0), mat_fuego
				)
				LowPolyModelFactory.agregar_malla_custom(
					brasero_p, "PlazaBrazierCore", LowPolyModelFactory.crear_hoja_biselada(0.28, 0.08, 0.26, 0.24, 0.42),
					Vector3(0.0, 1.30, 0.0), Vector3(0.0, float(i_card) * 35.0 + 45.0, 0.0), mat_luz
				)
				var col_br: CollisionShape3D = CollisionShape3D.new()
				var cyl_br: CylinderShape3D = CylinderShape3D.new()
				cyl_br.radius = 0.58
				cyl_br.height = 1.30
				col_br.shape = cyl_br
				col_br.position = Vector3(0.0, 0.65, 0.0)
				brasero_p.add_child(col_br)

		1:
			# Variante 1: Círculo ceremonial de 6 obeliscos de cristal glaciar facetados con runas brillantes y estandartes escarchados
			var malla_ob_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.48, 1.48, 1.12, 1.12, 0.85)
			var malla_ob_cuerpo: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.04, 0.94, 0.42, 0.38, 4.15, 0.10)
			var malla_ob_punta: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.46, 0.08, 0.42, 0.35, 0.65)
			for i_ob: int in range(6):
				var ang_o: float = float(i_ob) * (TAU / 6.0) + deg_to_rad(30.0)
				var pos_ob: Vector3 = Vector3(cos(ang_o) * 10.4, 0.0, sin(ang_o) * 10.4)
				var obelisco: StaticBody3D = StaticBody3D.new()
				obelisco.name = "CentralIceObelisk_%d" % i_ob
				obelisco.collision_layer = 1
				obelisco.collision_mask = 0
				obelisco.position = pos_ob
				obelisco.rotation.y = -ang_o + PI * 0.5
				padre_celda.add_child(obelisco)

				LowPolyModelFactory.agregar_malla_custom(obelisco, "ObeliskPlinth", malla_ob_base, Vector3(0.0, 0.425, 0.0), Vector3.ZERO, mat_roca_osc)
				LowPolyModelFactory.agregar_malla_custom(obelisco, "ObeliskCrystalShaft", malla_ob_cuerpo, Vector3(0.0, 2.85, 0.0), Vector3(0.0, 0.0, 4.0), mat_hielo)
				LowPolyModelFactory.agregar_malla_custom(obelisco, "ObeliskTip", malla_ob_punta, Vector3(0.0, 4.92, 0.06), Vector3.ZERO, mat_cristal)
				LowPolyModelFactory.agregar_malla_custom(
					obelisco, "ObeliskRuneStrip", LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.08, 0.16, 0.08, 2.40),
					Vector3(0.0, 2.65, -0.44), Vector3.ZERO, mat_runa
				)
				var col_ob: CollisionShape3D = CollisionShape3D.new()
				var box_ob: BoxShape3D = BoxShape3D.new()
				box_ob.size = Vector3(1.35, 5.2, 1.35)
				col_ob.shape = box_ob
				col_ob.position = Vector3(0.0, 2.6, 0.0)
				obelisco.add_child(col_ob)

				# Estandarte escarchado inclinado junto a cada obelisco (radio > 11.0 m)
				var ang_est: float = ang_o + deg_to_rad(18.0)
				var est_root: Node3D = Node3D.new()
				est_root.name = "CentralFrostBanner_%d" % i_ob
				est_root.position = Vector3(cos(ang_est) * 11.2, 0.0, sin(ang_est) * 11.2)
				est_root.rotation.y = -ang_est + PI * 0.5
				padre_celda.add_child(est_root)
				LowPolyModelFactory.agregar_malla_custom(
					est_root, "BannerPole", LowPolyModelFactory.crear_prisma_trapezoidal(0.14, 0.14, 0.10, 0.10, 3.65),
					Vector3(0.0, 1.82, 0.0), Vector3(0.0, 0.0, 6.0), mat_madera
				)
				LowPolyModelFactory.agregar_malla_custom(
					est_root, "BannerCloth", LowPolyModelFactory.crear_prisma_trapezoidal(0.92, 0.08, 0.64, 0.06, 1.75),
					Vector3(0.16, 2.55, -0.22), Vector3(-12.0, 0.0, 6.0), mat_nieve
				)
				LowPolyModelFactory.agregar_malla_custom(
					est_root, "BannerRune", LowPolyModelFactory.crear_prisma_trapezoidal(0.32, 0.10, 0.22, 0.10, 0.85),
					Vector3(0.16, 2.58, -0.26), Vector3(-12.0, 0.0, 6.0), mat_runa
				)

		2:
			# Variante 2: Anillo de hielo exterior con 4 puentes de piedra enana en los ejes cardinales y plataforma central seca
			var foso_hielo: MeshInstance3D = MeshInstance3D.new()
			foso_hielo.name = "CentralMoatDisc"
			var cyl_foso: CylinderMesh = CylinderMesh.new()
			cyl_foso.radial_segments = 24
			cyl_foso.top_radius = 13.8
			cyl_foso.bottom_radius = 13.8
			cyl_foso.height = 0.03
			cyl_foso.material = mat_hielo
			foso_hielo.mesh = cyl_foso
			foso_hielo.position = Vector3(0.0, 0.015, 0.0)
			padre_celda.add_child(foso_hielo)

			var isla_seca: MeshInstance3D = MeshInstance3D.new()
			isla_seca.name = "CentralIslandDisc"
			var cyl_isla: CylinderMesh = CylinderMesh.new()
			cyl_isla.radial_segments = 24
			cyl_isla.top_radius = 9.0
			cyl_isla.bottom_radius = 9.2
			cyl_isla.height = 0.08
			cyl_isla.material = _materiales_bioma["suelo"]
			isla_seca.mesh = cyl_isla
			isla_seca.position = Vector3(0.0, 0.04, 0.0)
			padre_celda.add_child(isla_seca)

			# 12 rocas facetadas bajas con nieve en la orilla exterior del anillo helado
			for i_rf: int in range(12):
				var ang_rf: float = float(i_rf) * (TAU / 12.0) + 0.14
				var pos_rf: Vector3 = Vector3(cos(ang_rf) * 14.1, 0.20, sin(ang_rf) * 14.1)
				if absf(pos_rf.x) < 2.4 or absf(pos_rf.z) < 2.4:
					continue
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda,
					"CentralIceBorderRock_%d" % i_rf,
					LowPolyModelFactory.crear_prisma_trapezoidal(0.95, 0.85, 0.56, 0.48, 0.42),
					pos_rf,
					Vector3(0.0, rad_to_deg(ang_rf), 0.0),
					mat_roca if (i_rf % 2 == 0) else mat_nieve
				)

			var dirs_puente: Array[Vector3] = [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
			for dir_p: Vector3 in dirs_puente:
				var puente_nodo: StaticBody3D = StaticBody3D.new()
				puente_nodo.name = "CentralMoatBridge"
				puente_nodo.collision_layer = 1
				puente_nodo.collision_mask = 0
				puente_nodo.position = dir_p * 11.4
				padre_celda.add_child(puente_nodo)

				var largo_pt: float = 6.2
				var ancho_pt: float = 3.6
				var es_z: bool = (dir_p.z != 0.0)
				var tam_puente: Vector3 = Vector3(ancho_pt, 0.24, largo_pt) if es_z else Vector3(largo_pt, 0.24, ancho_pt)
				LowPolyModelFactory.agregar_malla_custom(
					puente_nodo,
					"DwarvenMoatBridgeDeck",
					LowPolyModelFactory.crear_prisma_trapezoidal(tam_puente.x * 1.04, tam_puente.z * 1.02, tam_puente.x, tam_puente.z, tam_puente.y),
					Vector3(0.0, 0.08, 0.0),
					Vector3.ZERO,
					mat_roca
				)
				for signo_cb: float in [-1.0, 1.0]:
					var pos_cb: Vector3 = Vector3(signo_cb * (ancho_pt * 0.46), 0.28, 0.0) if es_z else Vector3(0.0, 0.28, signo_cb * (ancho_pt * 0.46))
					var tam_cb_x: float = 0.26 if es_z else largo_pt * 0.92
					var tam_cb_z: float = largo_pt * 0.92 if es_z else 0.26
					LowPolyModelFactory.agregar_malla_custom(
						puente_nodo,
						"DwarvenMoatBridgeCurb",
						LowPolyModelFactory.crear_prisma_trapezoidal(tam_cb_x, tam_cb_z, tam_cb_x * 0.88, tam_cb_z * 0.88, 0.28),
						pos_cb,
						Vector3.ZERO,
						mat_roca_osc
					)

				var col_pt: CollisionShape3D = CollisionShape3D.new()
				var box_c_pt: BoxShape3D = BoxShape3D.new()
				box_c_pt.size = tam_puente
				col_pt.shape = box_c_pt
				col_pt.position = Vector3(0.0, 0.08, 0.0)
				puente_nodo.add_child(col_pt)

				_registrar_corredor_ocupado(Vector2.ZERO, Vector2(dir_p.x * 14.2, dir_p.z * 14.2), 2.2, "puente_foso")
			_registrar_zona_ocupada(Vector2.ZERO, 14.5, "foso_central")

		3, _:
			# Variante 3: Ruinas de bastión enano con 4 pilares partidos diagonales, yunques antiguos y linternas azules
			var esquinas_bastion: Array[Vector3] = [
				Vector3(-7.5, 0.0, -7.5),
				Vector3(7.5, 0.0, -7.5),
				Vector3(-7.5, 0.0, 7.5),
				Vector3(7.5, 0.0, 7.5),
			]
			var malla_col_enana: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.38, 1.38, 0.88, 0.88, 3.8, 0.14)
			var malla_muro_enano: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(2.9, 0.72, 2.2, 0.56, 1.42)
			for idx_er: int in range(esquinas_bastion.size()):
				var p_er: Vector3 = esquinas_bastion[idx_er].normalized() * 10.6
				var ruina_m: StaticBody3D = StaticBody3D.new()
				ruina_m.name = "CentralRuinsPillar_%d" % idx_er
				ruina_m.collision_layer = 1
				ruina_m.collision_mask = 0
				ruina_m.position = p_er
				ruina_m.rotation.y = atan2(p_er.x, p_er.z)
				padre_celda.add_child(ruina_m)

				LowPolyModelFactory.agregar_malla_custom(ruina_m, "BrokenDwarfPillar", malla_col_enana, Vector3(0.0, 1.9, 0.0), Vector3(9.0, 0.0, -11.0), mat_roca)
				LowPolyModelFactory.agregar_malla_custom(ruina_m, "BrokenDwarfWall", malla_muro_enano, Vector3(1.65, 0.71, 0.0), Vector3(0.0, 20.0, 0.0), mat_roca_osc)
				LowPolyModelFactory.agregar_malla_custom(
					ruina_m, "PillarSnowCap", LowPolyModelFactory.crear_prisma_trapezoidal(1.02, 1.02, 0.62, 0.62, 0.24),
					Vector3(0.18, 3.76, 0.26), Vector3(9.0, 0.0, -11.0), mat_nieve
				)
				LowPolyModelFactory.agregar_malla_custom(
					ruina_m, "PillarRuneBand", LowPolyModelFactory.crear_prisma_trapezoidal(1.18, 1.18, 1.14, 1.14, 0.24),
					Vector3(0.0, 1.55, 0.0), Vector3(9.0, 0.0, -11.0), mat_bronce
				)

				var col_rm: CollisionShape3D = CollisionShape3D.new()
				var box_c_rm: BoxShape3D = BoxShape3D.new()
				box_c_rm.size = Vector3(1.42, 3.8, 1.42)
				col_rm.shape = box_c_rm
				col_rm.position = Vector3(0.0, 1.9, 0.0)
				ruina_m.add_child(col_rm)

				var dir_l: Vector3 = Vector3(-p_er.z, 0.0, p_er.x).normalized()
				_construir_farol_runico(padre_celda, p_er + dir_l * 2.3, mat_roca_osc, mat_runa)

			# 2 yunques antiguos enanos en los flancos exteriores de la plaza
			for sx_y: float in [-9.8, 9.8]:
				var y_ruina: StaticBody3D = StaticBody3D.new()
				y_ruina.name = "DwarvenAnvil"
				y_ruina.collision_layer = 1
				y_ruina.collision_mask = 0
				y_ruina.position = Vector3(sx_y, 0.0, -2.6 if sx_y < 0.0 else 2.6)
				padre_celda.add_child(y_ruina)
				LowPolyModelFactory.agregar_malla_custom(
					y_ruina, "AncientAnvilBase", LowPolyModelFactory.crear_prisma_trapezoidal(1.10, 0.84, 0.82, 0.64, 0.42),
					Vector3(0.0, 0.21, 0.0), Vector3.ZERO, mat_roca_osc
				)
				LowPolyModelFactory.agregar_malla_custom(
					y_ruina, "AncientAnvilTop", LowPolyModelFactory.crear_prisma_trapezoidal(0.76, 0.48, 1.24, 0.56, 0.44),
					Vector3(0.0, 0.64, 0.0), Vector3.ZERO, mat_hierro
				)
				var col_yr: CollisionShape3D = CollisionShape3D.new()
				var box_yr: BoxShape3D = BoxShape3D.new()
				box_yr.size = Vector3(1.2, 0.9, 0.8)
				col_yr.shape = box_yr
				col_yr.position = Vector3(0.0, 0.45, 0.0)
				y_ruina.add_child(col_yr)


func _construir_arco_ancestral_central(padre: Node3D, pos: Vector3, mat_piedra: Material) -> StaticBody3D:
	var arco: StaticBody3D = StaticBody3D.new()
	arco.position = pos
	arco.collision_layer = 1
	arco.collision_mask = 0
	padre.add_child(arco)

	# 2 Columnas biseladas ligeramente inclinadas + dintel trapezoidal con clave
	var malla_col_a: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.86, 0.86, 0.64, 0.64, 2.85)
	for col_x: float in [-1.45, 1.45]:
		LowPolyModelFactory.agregar_malla_custom(
			arco,
			"ArchPillar_%s" % ("L" if col_x < 0.0 else "R"),
			malla_col_a,
			Vector3(col_x, 1.42, 0.0),
			Vector3(0.0, 0.0, -4.0 if col_x < 0.0 else 4.0),
			mat_piedra
		)

		var col_shape: CollisionShape3D = CollisionShape3D.new()
		var shape_c: CylinderShape3D = CylinderShape3D.new()
		shape_c.radius = 0.42
		shape_c.height = 2.85
		col_shape.shape = shape_c
		col_shape.position = Vector3(col_x, 1.42, 0.0)
		arco.add_child(col_shape)

	var malla_dintel_a: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(3.5, 0.84, 3.1, 0.72, 0.52)
	LowPolyModelFactory.agregar_malla_custom(arco, "ArchBeveledLintel", malla_dintel_a, Vector3(0.0, 3.04, 0.0), Vector3.ZERO, mat_piedra)
	var malla_clave_a: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.44, 0.90, 0.62, 0.94, 0.62)
	LowPolyModelFactory.agregar_malla_custom(arco, "ArchKeystone", malla_clave_a, Vector3(0.0, 3.08, 0.0), Vector3.ZERO, _materiales_bioma.get("musgo", mat_piedra))

	return arco


func _construir_farol_runico(padre: Node3D, pos: Vector3, mat_piedra: Material, mat_luz: Material) -> StaticBody3D:
	var farol: StaticBody3D = StaticBody3D.new()
	farol.position = pos
	farol.collision_layer = 1
	farol.collision_mask = 0
	padre.add_child(farol)

	var poste: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.radial_segments = 6
	cyl.top_radius = 0.15
	cyl.bottom_radius = 0.22
	cyl.height = 2.2
	cyl.material = mat_piedra
	poste.mesh = cyl
	poste.position = Vector3(0.0, 1.1, 0.0)
	farol.add_child(poste)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.22
	shape.height = 2.2
	col.shape = shape
	col.position = poste.position
	farol.add_child(col)

	var fuego_luz: MeshInstance3D = MeshInstance3D.new()
	var sph: SphereMesh = SphereMesh.new()
	sph.radius = 0.20
	sph.height = 0.35
	sph.material = mat_luz
	fuego_luz.mesh = sph
	fuego_luz.position = Vector3(0.0, 2.35, 0.0)
	farol.add_child(fuego_luz)

	return farol


func _poblar_geometria_preset(padre_celda: Node3D, preset_id: String, sub_variante: int = 0) -> void:
	var mat_suelo: Material = _materiales_bioma["suelo"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mats_hojas: Array = _materiales_bioma["mats_hojas"]
	var mat_savia: Material = _materiales_bioma["savia"]
	var mat_hongo_rojo: Material = _materiales_bioma["hongo_rojo"]
	var mat_hongo_blanco: Material = _materiales_bioma["hongo_blanco"]
	var mat_agua: Material = _materiales_bioma["agua"]
	var mat_musgo: Material = _materiales_bioma["musgo"]

	var escala_preset: float = _rng.randf_range(0.92, 1.18)

	if bioma_mapa == "Bosque":
		if preset_id in ["cueva_acantilado_bosque", "mina_excavada_bosque"]:
			_construir_cueva_organica_acantilado(padre_celda, Vector3(0.0, 0.0, -8.0), escala_preset, bioma_mapa)
			_construir_pino_multicapa(padre_celda, Vector3(-8.5, 0.0, 7.5), escala_preset, mat_madera, mats_hojas)
		elif preset_id == "cascada_bosque_acantilado":
			_construir_cascada_bosque_facetada(padre_celda, Vector3(0.0, 0.0, -8.2), escala_preset)
			_construir_laguito_con_puente(padre_celda, Vector3(0.0, 0.0, 4.2), 5.2 * escala_preset, mat_agua, mat_madera, mat_roca)
		elif preset_id == "arboleda_savia_dorada":
			# Arboleda sagrada con árboles de corteza ámbar y charcos dorados decorativos
			for idx_as: int in range(4):
				var ang_as: float = float(idx_as) * (TAU / 4.0) + 0.45
				var pos_as: Vector3 = Vector3(cos(ang_as) * 6.2, 0.0, sin(ang_as) * 6.2)
				_construir_arbol_savia(padre_celda, pos_as, escala_preset * (1.15 if idx_as % 2 == 0 else 0.92), mat_madera, mat_savia, mats_hojas)
			var charco_central: MeshInstance3D = MeshInstance3D.new()
			charco_central.name = "GoldenGroveAmbientPool"
			var cyl_gc: CylinderMesh = CylinderMesh.new()
			cyl_gc.radial_segments = 8
			cyl_gc.top_radius = 2.6
			cyl_gc.bottom_radius = 2.8
			cyl_gc.height = 0.035
			cyl_gc.material = mat_savia
			charco_central.mesh = cyl_gc
			charco_central.position = Vector3(0.0, 0.02, 0.0)
			padre_celda.add_child(charco_central)
			_construir_roca_musgosa(padre_celda, Vector3(0.0, 0.0, -9.2), escala_preset, mat_roca, mat_musgo)
		elif preset_id == "campamento_goblin":
			_construir_campamento_goblin_bosque(padre_celda, Vector3.ZERO, escala_preset, sub_variante)
		elif preset_id == "cementerio_olvidado":
			_construir_cementerio_bosque(padre_celda, Vector3.ZERO, escala_preset)
		elif preset_id == "pantano_agua_lenta":
			_construir_pantano_bosque(padre_celda, Vector3.ZERO, escala_preset, sub_variante)
		elif preset_id == "claros_arbustos":
			match sub_variante:
				1: # Aldea de gnomos enriquecida con casas-hongo y cercas inclinadas
					_construir_aldea_gnomos(padre_celda, Vector3.ZERO, escala_preset, mat_madera, mat_hongo_rojo, mat_hongo_blanco, 0)
				2: # Túmulo de piedras rúnicas
					_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, 9.6, 2.6, mat_suelo, mat_roca)
					for i_dol: int in range(5):
						var ang_d: float = float(i_dol) * (TAU / 5.0)
						var pos_d: Vector3 = Vector3(cos(ang_d) * 4.2, 1.5, sin(ang_d) * 4.2)
						_construir_farol_runico(padre_celda, pos_d, mat_roca, _materiales_bioma["runa_azul"])
				_: # Claro de gnomos con feria de faroles y fogata
					_construir_aldea_gnomos(padre_celda, Vector3.ZERO, escala_preset, mat_madera, mat_hongo_rojo, mat_hongo_blanco, 1)
		elif preset_id in ["colina_vigia", "mirador_abismo_bosque"]:
			match sub_variante:
				1: # Colina de la Atalaya de piedra
					var r_c: float = 9.2
					_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, r_c, 3.2, mat_suelo, mat_roca)
					_construir_atalaya_montana(padre_celda, Vector3(0.0, 2.0, 0.0), 0.95)
				2: # Túmulo de piedras rúnicas
					_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, 9.8, 2.8, mat_suelo, mat_roca)
					for i_dol: int in range(5):
						var ang_d: float = float(i_dol) * (TAU / 5.0)
						var pos_d: Vector3 = Vector3(cos(ang_d) * 4.2, 1.6, sin(ang_d) * 4.2)
						_construir_farol_runico(padre_celda, pos_d, mat_roca, _materiales_bioma["runa_azul"])
				_: # Colinas Gemelas con Puente Cumbre Elevado
					_construir_colina_natural_transitable(padre_celda, Vector3(-9.5, 0.0, 0.0), 6.8, 1.85, mat_suelo, mat_roca)
					_construir_colina_natural_transitable(padre_celda, Vector3(9.5, 0.0, 0.0), 6.8, 1.85, mat_suelo, mat_roca)
					_construir_puente_entre_cumbres(padre_celda, Vector3(0.0, 1.82, 0.0), 13.0, 2.8)
		elif preset_id == "ruinas_antiguas":
			match sub_variante:
				1: # Templo circular solar
					_construir_arco_ancestral_central(padre_celda, Vector3(0.0, 0.0, -4.5), mat_roca)
					_construir_arco_ancestral_central(padre_celda, Vector3(0.0, 0.0, 4.5), mat_roca)
					_construir_ruinas_ancestrales(padre_celda, Vector3.ZERO, escala_preset, mat_roca)
				2: # Cripta de estatuas de caballeros
					_construir_ruinas_ancestrales(padre_celda, Vector3.ZERO, escala_preset * 1.15, mat_roca)
					for i_est: int in [-3.5, 3.5]:
						_construir_farol_runico(padre_celda, Vector3(i_est, 0.0, -3.0), mat_roca, _materiales_bioma["luz_calida"])
				_: # Catedral gótica derruida
					_construir_ruinas_ancestrales(padre_celda, Vector3.ZERO, escala_preset, mat_roca)
					_construir_pino_multicapa(padre_celda, Vector3(-8.5, 0.0, 7.5), escala_preset, mat_madera, mats_hojas)
		elif preset_id == "circulo_druida_monolitos":
			var malla_dr: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.15, 0.85, 0.65, 0.50, 4.4, 0.12)
			for idx_dr: int in range(6):
				var ang_dr: float = float(idx_dr) * (TAU / 6.0)
				var pos_dr: Vector3 = Vector3(cos(ang_dr) * 6.8, 0.0, sin(ang_dr) * 6.8)
				var mono_dr: StaticBody3D = StaticBody3D.new()
				mono_dr.name = "DruidMonolith_%d" % idx_dr
				mono_dr.collision_layer = 1
				mono_dr.collision_mask = 0
				mono_dr.position = pos_dr
				mono_dr.rotation.y = -ang_dr
				padre_celda.add_child(mono_dr)
				LowPolyModelFactory.agregar_malla_custom(mono_dr, "StoneBody", malla_dr, Vector3(0.0, 2.2, 0.0), Vector3(0.0, 0.0, 6.0), mat_roca)
				var col_dr: CollisionShape3D = CollisionShape3D.new()
				var box_dr: BoxShape3D = BoxShape3D.new()
				box_dr.size = Vector3(1.1, 4.4, 0.85)
				col_dr.shape = box_dr
				col_dr.position = Vector3(0.0, 2.2, 0.0)
				mono_dr.add_child(col_dr)
			_construir_fogata(padre_celda, Vector3.ZERO, escala_preset, mat_roca, _materiales_bioma["runa_azul"])
			var pos_g_dr: Vector3 = padre_celda.to_global(Vector3.ZERO)
			_registrar_zona_ocupada(Vector2(pos_g_dr.x, pos_g_dr.z), 7.5, "circulo_druida")
		elif preset_id == "santuario_hongos_gigantes":
			for i_seta: int in range(5):
				var ang_s: float = float(i_seta) * (TAU / 5.0)
				var pos_s: Vector3 = Vector3(cos(ang_s) * 5.4, 0.0, sin(ang_s) * 5.4)
				_construir_casa_gnomo_individual(padre_celda, pos_s, escala_preset * 0.92, mat_madera, _materiales_bioma["seta_brillo"], mat_hongo_blanco, mat_roca, _materiales_bioma["luz_calida"])
			_construir_farol_runico(padre_celda, Vector3.ZERO, mat_roca, _materiales_bioma["seta_brillo"])
			var pos_g_hg: Vector3 = padre_celda.to_global(Vector3.ZERO)
			_registrar_zona_ocupada(Vector2(pos_g_hg.x, pos_g_hg.z), 7.2, "hongos_gigantes")
		elif preset_id == "barranco_troncos_caidos":
			_construir_tronco_caido(padre_celda, Vector3(-3.8, 0.0, -2.5), escala_preset * 1.35, mat_madera, mat_hongo_blanco)
			var t2: StaticBody3D = _construir_tronco_caido(padre_celda, Vector3(3.8, 0.0, 2.8), escala_preset * 1.25, mat_madera, mat_hongo_blanco)
			t2.rotation.y = deg_to_rad(52.0)
			_construir_roca_musgosa(padre_celda, Vector3(0.0, 0.0, -7.2), escala_preset * 1.1, mat_roca, mat_musgo)
			_construir_roble_antiguo(padre_celda, Vector3(-7.6, 0.0, 6.4), escala_preset * 1.15, mat_madera, mats_hojas)
		elif preset_id == "laberinto_setos":
			var malla_seto: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(4.6, 1.35, 3.9, 1.05, 1.95)
			var pos_setos: Array[Dictionary] = [
				{"pos": Vector3(-5.2, 0.0, -4.5), "rot": 0.0},
				{"pos": Vector3(5.2, 0.0, -4.5), "rot": 90.0},
				{"pos": Vector3(-5.2, 0.0, 4.5), "rot": 90.0},
				{"pos": Vector3(5.2, 0.0, 4.5), "rot": 0.0},
			]
			for idx_st: int in range(pos_setos.size()):
				var ds: Dictionary = pos_setos[idx_st]
				var seto: StaticBody3D = StaticBody3D.new()
				seto.name = "ForestHedgeWall_%d" % idx_st
				seto.collision_layer = 1
				seto.collision_mask = 0
				seto.position = ds["pos"] as Vector3
				seto.rotation_degrees.y = float(ds["rot"])
				padre_celda.add_child(seto)
				LowPolyModelFactory.agregar_malla_custom(seto, "HedgeMesh", malla_seto, Vector3(0.0, 0.98, 0.0), Vector3.ZERO, mats_hojas[idx_st % mats_hojas.size()])
				var col_st: CollisionShape3D = CollisionShape3D.new()
				var box_st: BoxShape3D = BoxShape3D.new()
				box_st.size = Vector3(4.5, 1.95, 1.30)
				col_st.shape = box_st
				col_st.position = Vector3(0.0, 0.98, 0.0)
				seto.add_child(col_st)
			_construir_farol_runico(padre_celda, Vector3.ZERO, mat_roca, _materiales_bioma["luz_calida"])
		elif preset_id == "bosque_denso_arboles":
			match sub_variante:
				1: # Bosque Otoñal Dorado-Carmesí
					var mat_hoja_ambar: StandardMaterial3D = StandardMaterial3D.new()
					mat_hoja_ambar.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					mat_hoja_ambar.albedo_color = Color(0.88, 0.54, 0.16, 1.0)
					var mat_hoja_rojo: StandardMaterial3D = StandardMaterial3D.new()
					mat_hoja_rojo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					mat_hoja_rojo.albedo_color = Color(0.78, 0.24, 0.32, 1.0)
					var hojas_otono: Array[Material] = [mat_hoja_ambar, mat_hoja_rojo]
					_construir_roble_antiguo(padre_celda, Vector3(-4.5, 0.0, -4.5), escala_preset * 1.2, mat_madera, hojas_otono)
					_construir_roble_antiguo(padre_celda, Vector3(4.5, 0.0, 4.5), escala_preset * 1.2, mat_madera, hojas_otono)
				2: # Círculo de Setas Gigantes Luminiscentes
					for i_seta: int in range(5):
						var ang_s: float = float(i_seta) * (TAU / 5.0)
						var pos_s: Vector3 = Vector3(cos(ang_s) * 4.8, 0.0, sin(ang_s) * 4.8)
						_construir_casa_gnomo_individual(padre_celda, pos_s, escala_preset * 0.9, mat_madera, _materiales_bioma["seta_brillo"], mat_hongo_blanco, mat_roca, _materiales_bioma["luz_calida"])
				_: # Árbol Madre Colosal de 12 m
					_construir_roble_antiguo(padre_celda, Vector3.ZERO, escala_preset * 1.8, mat_madera, mats_hojas)
					_construir_arbol_savia(padre_celda, Vector3(6.5, 0.0, -6.5), escala_preset, mat_madera, mat_savia, mats_hojas)
		else:
			if _rng.randf() < 0.5:
				_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, 9.2, 3.0, mat_suelo, mat_roca)
			else:
				_construir_cueva_rocosa(padre_celda, Vector3.ZERO, escala_preset, mat_roca)
			_construir_pino_multicapa(padre_celda, Vector3(-8.5, 0.0, 8.5), escala_preset, mat_madera, mats_hojas)
	elif bioma_mapa == "Montanas":
		var mat_runa_m: Material = _materiales_bioma["runa_azul"]
		var mat_hielo_m: Material = _materiales_bioma["hielo_glaciar"]
		var mat_roca_osc_m: Material = _materiales_bioma["roca_oscura"]
		match preset_id:
			"cascada_hielo_acantilado":
				_construir_cascada_congelada(padre_celda, Vector3(0.0, 0.0, -8.2), 1.25)
				_construir_puente_alpino(padre_celda, Vector3(0.0, 0.0, 5.4), 0.86)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(-8.4, 0.0, -6.4), 0.95)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(8.4, 0.0, -6.4), 0.95)
			"cueva_acantilado_montana":
				_construir_cueva_organica_acantilado(padre_celda, Vector3(0.0, 0.0, -8.0), escala_preset, bioma_mapa)
				_construir_atalaya_montana(padre_celda, Vector3(-8.2, 0.0, 7.6), 0.90)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(8.2, 0.0, 6.2), 1.05)
			"mina_abandonada":
				_construir_cueva_organica_acantilado(padre_celda, Vector3(0.0, 0.0, -8.4), escala_preset * 0.96, bioma_mapa)
				_construir_estructura_enana_nieve(padre_celda, Vector3(0.0, 0.0, 2.2), escala_preset * 0.92)
				_construir_riel_y_vagoneta_enana(padre_celda, Vector3(5.6, 0.0, 6.4), 24.0, 0.95)
			"mirador_abismo_montana":
				_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, -4.5), 8.8, 2.5, mat_suelo, mat_roca)
				_construir_atalaya_montana(padre_celda, Vector3(-7.6, 0.0, 6.8), 0.94)
				_construir_arco_glaciar(padre_celda, Vector3(6.8, 0.0, 6.5), 0.88)
				_construir_farol_runico(padre_celda, Vector3(0.0, 2.45, -4.5), mat_roca_osc_m, mat_runa_m)
			"glaciar_resbaladizo":
				_construir_tramo_rio_helado(padre_celda, Vector3(0.0, 0.0, 0.0), escala_preset * 1.12, true)
				_construir_tramo_rio_helado(padre_celda, Vector3(-7.6, 0.0, -6.8), 0.68, false)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(7.8, 0.0, -7.2), 1.12)
				_construir_colina_natural_transitable(padre_celda, Vector3(8.0, 0.0, 7.8), 6.2, 1.9, mat_suelo, mat_roca)
			"desfiladero_rocoso":
				_construir_colina_natural_transitable(padre_celda, Vector3(-9.2, 0.0, 0.0), 6.6, 2.1, mat_suelo, mat_roca)
				_construir_colina_natural_transitable(padre_celda, Vector3(9.2, 0.0, 0.0), 6.6, 2.1, mat_suelo, mat_roca)
				_construir_arco_glaciar(padre_celda, Vector3(0.0, 0.0, -1.2), 1.02)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(-6.2, 0.0, -8.8), 0.95)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(6.2, 0.0, 8.8), 0.95)
			"cantera_enanos":
				_construir_estructura_enana_nieve(padre_celda, Vector3(0.0, 0.0, -1.5), escala_preset)
				_construir_riel_y_vagoneta_enana(padre_celda, Vector3(-6.2, 0.0, 5.8), -18.0, 1.0)
				_construir_empalizada_enana(padre_celda, Vector3(7.4, 0.0, 5.2), -28.0, 1.0)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(7.8, 0.0, -7.2), 1.0)
			"cumbre_nevada":
				match sub_variante:
					1:
						_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, 0.0), 9.4, 2.7, mat_suelo, mat_roca)
						_construir_arco_glaciar(padre_celda, Vector3(0.0, 0.0, -8.8), 0.92)
						for i_rn: int in range(4):
							var ang_rn: float = float(i_rn) * (TAU / 4.0) + 0.4
							_construir_farol_runico(padre_celda, Vector3(cos(ang_rn) * 4.4, 1.4, sin(ang_rn) * 4.4), mat_roca_osc_m, mat_runa_m)
					2:
						_construir_colina_natural_transitable(padre_celda, Vector3(-8.4, 0.0, 4.2), 6.5, 2.0, mat_suelo, mat_roca)
						_construir_cascada_congelada(padre_celda, Vector3(0.0, 0.0, -6.5), 1.15)
						_construir_puente_alpino(padre_celda, Vector3(0.0, 0.0, 5.8), 0.85)
					_:
						_construir_colina_natural_transitable(padre_celda, Vector3(-9.5, 0.0, 0.0), 6.8, 2.0, mat_suelo, mat_roca)
						_construir_colina_natural_transitable(padre_celda, Vector3(9.5, 0.0, 0.0), 6.8, 2.0, mat_suelo, mat_roca)
						_construir_puente_entre_cumbres(padre_celda, Vector3(0.0, 1.95, 0.0), 13.0, 2.8)
			"caverna_cristales":
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(0.0, 0.0, 0.0), escala_preset * 1.38)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(-5.8, 0.0, -4.8), escala_preset * 1.05)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(5.8, 0.0, -4.8), escala_preset * 1.05)
				_construir_tramo_rio_helado(padre_celda, Vector3(0.0, 0.0, 6.2), 0.75, false)
				_construir_colina_natural_transitable(padre_celda, Vector3(-8.4, 0.0, 7.6), 5.8, 1.85, mat_suelo, mat_roca)
				for idx_obc: int in range(4):
					var ang_obc: float = float(idx_obc) * (TAU / 4.0) + PI * 0.25
					_construir_farol_runico(padre_celda, Vector3(cos(ang_obc) * 4.2, 0.0, sin(ang_obc) * 4.2), mat_hielo_m, mat_runa_m)
			"puente_hielo":
				_construir_puente_alpino(padre_celda, Vector3.ZERO, escala_preset)
				_construir_colina_natural_transitable(padre_celda, Vector3(-8.4, 0.0, 7.8), 6.2, 2.1, mat_suelo, mat_roca)
				_construir_cascada_congelada(padre_celda, Vector3(8.4, 0.0, -8.0), 0.85)
				_construir_arco_glaciar(padre_celda, Vector3(8.0, 0.0, 7.2), 0.84)
			"fortaleza_montanesa":
				_construir_estructura_enana_nieve(padre_celda, Vector3.ZERO, escala_preset)
				_construir_atalaya_montana(padre_celda, Vector3(-8.2, 0.0, -7.8), 0.95)
				_construir_empalizada_enana(padre_celda, Vector3(7.6, 0.0, -6.4), -35.0, 1.05)
				_construir_empalizada_enana(padre_celda, Vector3(-7.4, 0.0, 6.8), 35.0, 1.05)
				_construir_tramo_rio_helado(padre_celda, Vector3(7.4, 0.0, 7.2), 0.65, false)
			"meseta_ventisca":
				_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, 0.0), 9.6, 2.2, mat_suelo, mat_roca)
				_construir_arco_glaciar(padre_celda, Vector3(-7.8, 0.0, -7.4), 0.92)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(8.2, 0.0, -7.2), 1.15)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(7.8, 0.0, 7.6), 0.95)
				_construir_farol_runico(padre_celda, Vector3(-5.0, 0.0, 8.2), mat_roca_osc_m, mat_runa_m)
			"bastion_runas_heladas":
				_construir_ruinas_ancestrales(padre_celda, Vector3.ZERO, escala_preset, mat_roca)
				_construir_aguja_hielo_glaciar(padre_celda, Vector3(0.0, 0.0, 0.0), escala_preset * 1.15)
				_construir_arco_glaciar(padre_celda, Vector3(-8.2, 0.0, 7.6), 0.92)
				_construir_colina_natural_transitable(padre_celda, Vector3(8.2, 0.0, -7.8), 6.0, 2.0, mat_suelo, mat_roca)
				for idx_brh: int in range(4):
					var ang_brh: float = float(idx_brh) * (TAU / 4.0)
					_construir_farol_runico(padre_celda, Vector3(cos(ang_brh) * 6.2, 0.0, sin(ang_brh) * 6.2), mat_roca_osc_m, mat_runa_m)
			"grieta_estalagmitas":
				_construir_tramo_rio_helado(padre_celda, Vector3.ZERO, escala_preset * 0.92, false)
				for idx_st: int in range(5):
					var ang_st: float = float(idx_st) * (TAU / 5.0) + 0.3
					_construir_aguja_hielo_glaciar(padre_celda, Vector3(cos(ang_st) * 7.2, 0.0, sin(ang_st) * 7.2), _rng.randf_range(0.88, 1.24))
				_construir_colina_natural_transitable(padre_celda, Vector3(-8.4, 0.0, -8.2), 5.6, 1.8, mat_suelo, mat_roca)
			"campamento_minero_norte":
				_construir_estructura_enana_nieve(padre_celda, Vector3(0.0, 0.0, -2.0), escala_preset * 0.96)
				_construir_riel_y_vagoneta_enana(padre_celda, Vector3(6.4, 0.0, 4.6), 32.0, 1.0)
				_construir_empalizada_enana(padre_celda, Vector3(-7.0, 0.0, 5.2), 26.0, 1.0)
				_construir_empalizada_enana(padre_celda, Vector3(-7.4, 0.0, -6.2), -22.0, 0.95)
				_construir_colina_natural_transitable(padre_celda, Vector3(8.4, 0.0, -7.8), 5.6, 1.8, mat_suelo, mat_roca)
			"forja_abandonada":
				_construir_estructura_enana_nieve(padre_celda, Vector3(0.0, 0.0, 0.0), escala_preset * 1.06)
				_construir_riel_y_vagoneta_enana(padre_celda, Vector3(-6.8, 0.0, -5.4), -36.0, 0.95)
				_construir_empalizada_enana(padre_celda, Vector3(7.4, 0.0, -6.0), -42.0, 0.95)
				_construir_tramo_rio_helado(padre_celda, Vector3(7.2, 0.0, 7.2), 0.68, false)
				_construir_farol_runico(padre_celda, Vector3(-6.2, 0.0, 6.2), mat_roca_osc_m, _materiales_bioma["fuego"])
			_:
				_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, 8.6, 2.6, mat_suelo, mat_roca)
				_construir_atalaya_montana(padre_celda, Vector3(-7.4, 0.0, -7.2), 0.90)
				_construir_puente_alpino(padre_celda, Vector3(7.2, 0.0, 7.0), 0.72)

		# Al menos 4 arbustos nevados de camuflaje por celda para el Wendigo
		var pos_arbustos_wendigo: Array[Vector3] = [
			Vector3(-11.2, 0.0, -6.5),
			Vector3(11.0, 0.0, -5.8),
			Vector3(-6.2, 0.0, 11.4),
			Vector3(6.8, 0.0, 11.0),
		]
		for p_aw: Vector3 in pos_arbustos_wendigo:
			_construir_arbusto_nevado_camuflaje(padre_celda, p_aw, _rng.randf_range(0.90, 1.20))
	else:
		# Volcán: 16 presets facetados con diagonales estrictamente sobre la isla de basalto seca de la celda
		var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
		var mat_roca_osc_v: Material = _materiales_bioma["roca_oscura"]
		var mat_lava_v: Material = _materiales_bioma["lava"]
		var mat_veta_v: Material = _materiales_bioma["veta_lava"]
		var mat_hueso_v: Material = _materiales_bioma["hueso_volcan"]

		match preset_id:
			"cascada_lava_acantilado":
				# Acantilado de basalto con caída de magma y canal con plataformas destructibles
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda, "VolcanoLavaFallCliff",
					LowPolyModelFactory.crear_prisma_trapezoidal(7.8, 3.6, 5.4, 2.2, 6.2, -0.45),
					Vector3(0.0, 3.1, -6.2), Vector3.ZERO, mat_roca_osc_v
				)
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda, "VolcanoLavaFallStream",
					LowPolyModelFactory.crear_prisma_trapezoidal(2.2, 0.85, 1.45, 0.55, 6.0),
					Vector3(0.0, 3.0, -4.4), Vector3.ZERO, mat_lava_v
				)
				LowPolyModelFactory.agregar_malla_custom(
					padre_celda, "VolcanoLavaFallCore",
					LowPolyModelFactory.crear_prisma_trapezoidal(0.95, 0.92, 0.62, 0.62, 6.05),
					Vector3(0.0, 3.0, -4.32), Vector3.ZERO, mat_veta_v
				)
				_construir_canal_lava_con_plataformas(padre_celda, Vector3(0.0, 0.0, 2.2), 4.6, 9.2, 0.0, 2)
				_construir_columnas_basalto(padre_celda, Vector3(-6.8, 0.0, -3.4), escala_preset * 0.92)
				_construir_columnas_basalto(padre_celda, Vector3(6.8, 0.0, -3.4), escala_preset * 0.92)
			"cueva_acantilado_volcan":
				_construir_cueva_organica_acantilado(padre_celda, Vector3(0.0, 0.0, -4.8), escala_preset * 0.85, bioma_mapa)
				_construir_columnas_basalto(padre_celda, Vector3(-6.4, 0.0, 5.2), escala_preset * 0.95)
				_construir_osario_gigante_volcan(padre_celda, Vector3(6.2, 0.0, 5.2), escala_preset * 0.80)
			"mina_magmatica_volcan":
				_construir_cueva_organica_acantilado(padre_celda, Vector3(0.0, 0.0, -5.2), escala_preset * 0.82, bioma_mapa)
				_construir_forja_volcanica_facetada(padre_celda, Vector3(0.0, 0.0, 3.4), escala_preset * 0.86)
				_construir_columnas_basalto(padre_celda, Vector3(-6.6, 0.0, 4.6), escala_preset * 0.88)
			"mirador_abismo_volcan":
				_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, -2.2), 6.8, 2.4, mat_suelo, mat_roca)
				_construir_osario_gigante_volcan(padre_celda, Vector3(6.2, 0.0, 5.8), escala_preset * 0.82)
				_construir_columnas_basalto(padre_celda, Vector3(-6.4, 0.0, 5.6), escala_preset * 0.95)
			"rio_lava_activo":
				_construir_canal_lava_con_plataformas(padre_celda, Vector3(0.0, 0.0, 0.0), 4.8, 10.2, 0.35, 3)
				_construir_columnas_basalto(padre_celda, Vector3(-6.6, 0.0, -4.6), escala_preset * 0.92)
				_construir_columnas_basalto(padre_celda, Vector3(6.6, 0.0, 4.6), escala_preset * 0.92)
			"campo_geiseres":
				_construir_colina_natural_transitable(padre_celda, Vector3(-4.2, 0.0, -4.0), 5.6, 1.9, mat_suelo, mat_roca)
				_construir_canal_lava_con_plataformas(padre_celda, Vector3(3.8, 0.0, 3.4), 4.4, 8.6, -0.52, 2)
				_construir_columnas_basalto(padre_celda, Vector3(5.8, 0.0, -5.4), escala_preset * 0.86)
			"altar_obsidiana":
				_construir_altar_obsidiana_volcan(padre_celda, Vector3.ZERO, escala_preset)
				_construir_colina_natural_transitable(padre_celda, Vector3(-5.8, 0.0, -5.2), 5.2, 1.7, mat_suelo, mat_roca)
				for idx_ao: int in range(4):
					var ang_ao: float = float(idx_ao) * (TAU / 4.0) + 0.35
					_construir_farol_runico(padre_celda, Vector3(cos(ang_ao) * 6.4, 0.0, sin(ang_ao) * 6.4), mat_obsidiana, mat_veta_v)
			"ruinas_calcinadas":
				_construir_ruinas_ancestrales(padre_celda, Vector3.ZERO, escala_preset * 0.86, mat_obsidiana)
				_construir_osario_gigante_volcan(padre_celda, Vector3(6.2, 0.0, -5.4), escala_preset * 0.78)
				_construir_columnas_basalto(padre_celda, Vector3(-6.2, 0.0, 5.6), escala_preset * 0.92)
			"crater_magmatico":
				_construir_fosa_lava_y_puentes(padre_celda, Vector3.ZERO, 0.84)
				_construir_colina_natural_transitable(padre_celda, Vector3(-6.0, 0.0, -5.8), 5.0, 1.85, mat_suelo, mat_roca)
				_construir_columnas_basalto(padre_celda, Vector3(6.4, 0.0, -5.8), escala_preset * 0.90)
			"laberinto_basalto":
				_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, 0.0), 5.8, 1.8, mat_suelo, mat_roca)
				var pos_muros_b: Array[Vector3] = [
					Vector3(-5.8, 0.0, -4.4),
					Vector3(5.8, 0.0, -4.4),
					Vector3(-5.8, 0.0, 4.4),
					Vector3(5.8, 0.0, 4.4),
				]
				for idx_mb: int in range(pos_muros_b.size()):
					_construir_columnas_basalto(padre_celda, pos_muros_b[idx_mb], escala_preset * (1.05 if idx_mb % 2 == 0 else 0.88))
			"foso_cenizas":
				_construir_fosa_lava_y_puentes(padre_celda, Vector3.ZERO, 0.82)
				_construir_colina_natural_transitable(padre_celda, Vector3(6.2, 0.0, 5.6), 5.0, 1.75, mat_suelo, mat_roca)
				_construir_osario_gigante_volcan(padre_celda, Vector3(-6.2, 0.0, 5.8), escala_preset * 0.76)
			"puente_roca_fundida":
				_construir_canal_lava_con_plataformas(padre_celda, Vector3(0.0, 0.0, 0.0), 4.8, 10.4, 0.0, 3)
				_construir_altar_obsidiana_volcan(padre_celda, Vector3(-6.2, 0.0, 0.0), 0.78)
				_construir_columnas_basalto(padre_celda, Vector3(6.2, 0.0, -4.8), escala_preset * 0.92)
			"forja_demonio_antiguo":
				_construir_forja_volcanica_facetada(padre_celda, Vector3(0.0, 0.0, -1.2), escala_preset * 1.05)
				_construir_colina_natural_transitable(padre_celda, Vector3(-6.2, 0.0, 5.4), 5.0, 1.75, mat_suelo, mat_roca)
				_construir_columnas_basalto(padre_celda, Vector3(6.2, 0.0, 5.2), escala_preset * 0.92)
				for sx_fd: float in [-5.8, 5.8]:
					_construir_farol_runico(padre_celda, Vector3(sx_fd, 0.0, -5.2), mat_obsidiana, mat_lava_v)
			"pilares_piiroclasticos":
				_construir_colina_natural_transitable(padre_celda, Vector3(0.0, 0.0, 0.0), 6.2, 2.0, mat_suelo, mat_roca)
				for idx_pp: int in range(5):
					var ang_pp: float = float(idx_pp) * (TAU / 5.0) + 0.22
					_construir_columnas_basalto(padre_celda, Vector3(cos(ang_pp) * 6.8, 0.0, sin(ang_pp) * 6.8), _rng.randf_range(0.84, 1.12))
			"caldera_azufre":
				_construir_fosa_lava_y_puentes(padre_celda, Vector3.ZERO, 0.84)
				_construir_colina_natural_transitable(padre_celda, Vector3(-6.0, 0.0, 5.8), 5.0, 1.75, mat_suelo, mat_roca)
				_construir_farol_runico(padre_celda, Vector3(6.2, 0.0, -5.6), mat_roca_osc_v, mat_veta_v)
				_construir_farol_runico(padre_celda, Vector3(-6.2, 0.0, -5.6), mat_roca_osc_v, mat_veta_v)
			"cripta_reaper_huesos":
				_construir_osario_gigante_volcan(padre_celda, Vector3(0.0, 0.0, 0.0), escala_preset * 1.15)
				_construir_osario_gigante_volcan(padre_celda, Vector3(-6.0, 0.0, -5.4), escala_preset * 0.72)
				_construir_osario_gigante_volcan(padre_celda, Vector3(6.0, 0.0, 5.4), escala_preset * 0.72)
				for idx_crp: int in range(4):
					var ang_crp: float = float(idx_crp) * (TAU / 4.0) + PI * 0.25
					LowPolyModelFactory.agregar_malla_custom(
						padre_celda, "CryptBoneObelisk_%d" % idx_crp,
						LowPolyModelFactory.crear_prisma_trapezoidal(0.82, 0.82, 0.36, 0.36, 3.2, 0.14),
						Vector3(cos(ang_crp) * 5.8, 1.6, sin(ang_crp) * 5.8),
						Vector3(0.0, -rad_to_deg(ang_crp), 8.0),
						mat_hueso_v if (idx_crp % 2 == 0) else mat_obsidiana
					)
			_:
				_construir_colina_natural_transitable(padre_celda, Vector3.ZERO, 6.4, 2.2, mat_suelo, mat_roca)
				_construir_osario_gigante_volcan(padre_celda, Vector3(-6.0, 0.0, 5.8), escala_preset * 0.85)
				_construir_columnas_basalto(padre_celda, Vector3(6.2, 0.0, -5.6), escala_preset * 0.92)

		# Registrar 1 boca de géiser accesible estrictamente sobre roca seca de la isla (8 exteriores + 2 centro = 10)
		var pos_geiser_loc: Vector3 = Vector3(5.4, 0.0, -4.8)
		for _ig: int in range(12):
			var gx_c: float = _rng.randf_range(-7.2, 7.2)
			var gz_c: float = _rng.randf_range(-7.2, 7.2)
			if Vector2(gx_c, gz_c).length() < 3.6:
				continue
			var g_glob: Vector3 = _transformar_celda_a_mapa(padre_celda, Vector3(gx_c, 0.0, gz_c))
			if es_punto_en_roca_seca_volcan(Vector2(g_glob.x, g_glob.z), 1.8):
				pos_geiser_loc = Vector3(gx_c, 0.0, gz_c)
				break
		_registrar_boca_geiser_volcan(padre_celda, pos_geiser_loc)

	# Estructuras principales por celda ubicadas periféricamente si la celda es abierta
	var es_celda_abierta: bool = (preset_id in [
		"campamento_goblin", "pantano_agua_lenta", "ruinas_antiguas", "aldea_gnomos",
		"cantera_enanos", "forja_abandonada", "fortaleza_montanesa", "glaciar_resbaladizo", "lago_congelado",
		"rio_lava_activo", "campo_geiseres", "caldera_azufre", "altar_obsidiana", "crater_magmatico"
	])
	var cant_adicionales: int = _rng.randi_range(10, 14) if bioma_mapa == "Volcan" else _rng.randi_range(14, 18)
	var ang_paso: float = TAU / float(cant_adicionales)
	for k: int in range(cant_adicionales):
		var ang_k: float = float(k) * ang_paso + _rng.randf_range(-0.15, 0.15)
		var rad_k: float = _rng.randf_range(7.2, 10.6) if bioma_mapa == "Volcan" else (_rng.randf_range(12.6, 15.4) if es_celda_abierta else _rng.randf_range(9.2, 15.0))
		var pos_k: Vector3 = Vector3(cos(ang_k) * rad_k, 0.0, sin(ang_k) * rad_k)
		var esc_k: float = _rng.randf_range(0.75, 1.05) if bioma_mapa == "Volcan" else _rng.randf_range(0.85, 1.25)
		var pos_global_k: Vector3 = _transformar_celda_a_mapa(padre_celda, pos_k)
		var pos_k_xz: Vector2 = Vector2(pos_global_k.x, pos_global_k.z)
		if bioma_mapa == "Volcan" and not es_punto_en_roca_seca_volcan(pos_k_xz, esc_k * 1.65):
			continue
		if not _punto_libre_en_mapa(pos_k_xz, esc_k * 1.5):
			continue

		var selector: int = k % 5
		if bioma_mapa == "Montanas":
			if selector == 0 or selector == 1:
				_construir_pino_helado(padre_celda, pos_k, esc_k)
			elif selector == 2:
				_construir_aguja_hielo_glaciar(padre_celda, pos_k, esc_k)
			elif selector == 3:
				_construir_roca_musgosa(padre_celda, pos_k, esc_k * 1.15, mat_roca, mat_musgo)
			else:
				_construir_pino_helado(padre_celda, pos_k, esc_k * 0.95)
		elif bioma_mapa == "Volcan":
			if selector == 0 or selector == 1:
				_construir_columnas_basalto(padre_celda, pos_k, esc_k)
			elif selector == 2:
				_construir_osario_gigante_volcan(padre_celda, pos_k, esc_k * 0.85)
			elif selector == 3:
				_construir_roca_musgosa(padre_celda, pos_k, esc_k * 1.15, mat_roca, _materiales_bioma["obsidiana"])
			else:
				_construir_columnas_basalto(padre_celda, pos_k, esc_k * 0.90)
		else:
			if selector == 0:
				_construir_pino_multicapa(padre_celda, pos_k, esc_k, mat_madera, mats_hojas)
			elif selector == 1:
				_construir_roble_antiguo(padre_celda, pos_k, esc_k, mat_madera, mats_hojas)
			elif selector == 2:
				_construir_roca_musgosa(padre_celda, pos_k, esc_k, mat_roca, mat_musgo)
			elif selector == 3:
				_construir_tronco_caido(padre_celda, pos_k, esc_k, mat_madera, mat_hongo_blanco)
			else:
				if _rng.randf() < 0.4:
					_construir_arbol_savia(padre_celda, pos_k, esc_k, mat_madera, mat_savia, mats_hojas)
				else:
					_construir_pino_multicapa(padre_celda, pos_k, esc_k, mat_madera, mats_hojas)


# ============================================================================
# CONSTRUCTORES ESPECÍFICOS DE PRESETS DEL BOSQUE (FASE 13.3)
# ============================================================================

func _construir_campamento_goblin_bosque(padre: Node3D, pos: Vector3, escala: float, _sub_variante: int) -> void:
	var camp: Node3D = Node3D.new()
	camp.name = "GoblinCampForest"
	camp.position = pos
	padre.add_child(camp)

	var mat_cuero: Material = _materiales_bioma["cuero_tienda"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_fuego: Material = _materiales_bioma["fuego"]

	# 3 tiendas cónicas de cuero con postes cruzados
	for idx_t: int in range(3):
		var ang_t: float = float(idx_t) * (TAU / 3.0) + 0.4
		var pos_t: Vector3 = Vector3(cos(ang_t) * 5.2, 0.0, sin(ang_t) * 5.2)
		var tienda: StaticBody3D = StaticBody3D.new()
		tienda.name = "GoblinTent_%d" % idx_t
		tienda.collision_layer = 1
		tienda.collision_mask = 0
		tienda.position = pos_t
		tienda.rotation.y = -ang_t
		camp.add_child(tienda)

		var lona: MeshInstance3D = MeshInstance3D.new()
		var cyl_l: CylinderMesh = CylinderMesh.new()
		cyl_l.radial_segments = 6
		cyl_l.top_radius = 0.08 * escala
		cyl_l.bottom_radius = 1.85 * escala
		cyl_l.height = 2.65 * escala
		cyl_l.material = mat_cuero
		lona.mesh = cyl_l
		lona.position = Vector3(0.0, 1.32 * escala, 0.0)
		tienda.add_child(lona)

		var col_t: CollisionShape3D = CollisionShape3D.new()
		var shape_t: CylinderShape3D = CylinderShape3D.new()
		shape_t.radius = 1.65 * escala
		shape_t.height = 2.5 * escala
		col_t.shape = shape_t
		col_t.position = Vector3(0.0, 1.25 * escala, 0.0)
		tienda.add_child(col_t)

	# Empalizadas de estacas diagonales rodeando el campamento
	var malla_estaca: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.26 * escala, 0.26 * escala, 0.08 * escala, 0.08 * escala, 2.2 * escala)
	for idx_p: int in range(8):
		var ang_p: float = float(idx_p) * (TAU / 8.0) + 0.15
		if idx_p == 0 or idx_p == 4:
			continue # Accesos abiertos
		LowPolyModelFactory.agregar_malla_custom(
			camp,
			"GoblinPalisade_%d" % idx_p,
			malla_estaca,
			Vector3(cos(ang_p) * 7.8, 0.96 * escala, sin(ang_p) * 7.8),
			Vector3(0.0, -rad_to_deg(ang_p), -20.0),
			mat_madera
		)

	_construir_fogata(camp, Vector3.ZERO, escala * 1.15, mat_roca, mat_fuego)
	var pos_g: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 8.2 * escala, "campamento_goblin")


func _construir_cementerio_bosque(padre: Node3D, pos: Vector3, escala: float) -> void:
	var cem: Node3D = Node3D.new()
	cem.name = "ForgottenGraveyardForest"
	cem.position = pos
	padre.add_child(cem)

	var mat_roca: Material = _materiales_bioma["roca_oscura"]
	var mat_musgo: Material = _materiales_bioma["musgo"]
	var mat_luz: Material = _materiales_bioma["runa_azul"]

	# Arco de entrada de piedra oscura y hierro
	_construir_arco_ancestral_central(cem, Vector3(0.0, 0.0, 6.8), mat_roca)
	_construir_farol_runico(cem, Vector3(-2.6, 0.0, 6.8), mat_roca, mat_luz)
	_construir_farol_runico(cem, Vector3(2.6, 0.0, 6.8), mat_roca, mat_luz)

	# 8 lápidas facetadas inclinadas en 2 filas
	var malla_lapida: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.72 * escala, 0.24 * escala, 0.56 * escala, 0.18 * escala, 1.35 * escala)
	for fila_g: int in range(2):
		for col_g: int in range(4):
			var px: float = lerpf(-5.4, 5.4, float(col_g) / 3.0)
			var pz: float = -4.2 + float(fila_g) * 5.2
			LowPolyModelFactory.agregar_malla_custom(
				cem,
				"GraveStone_%d_%d" % [fila_g, col_g],
				malla_lapida,
				Vector3(px, 0.65 * escala, pz),
				Vector3(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-14.0, 14.0), _rng.randf_range(-12.0, 12.0)),
				mat_roca if ((fila_g + col_g) % 2 == 0) else mat_musgo
			)

	var pos_g: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 7.8 * escala, "cementerio")


func _construir_pantano_bosque(padre: Node3D, pos: Vector3, escala: float, sub_variante: int) -> void:
	var mat_pantano: Material = _materiales_bioma["pantano"]
	var mat_madera: Material = _materiales_bioma["madera"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_musgo: Material = _materiales_bioma["musgo"]
	var mats_hojas: Array = _materiales_bioma["mats_hojas"]
	var mat_hongo_b: Material = _materiales_bioma["hongo_blanco"]

	var radio_p: float = 6.2 * escala
	var lago: Node3D = _construir_laguito_con_puente(padre, pos, radio_p, mat_pantano, mat_madera, mat_roca)
	# Juncos verticales alrededor de la orilla
	for idx_j: int in range(10):
		var ang_j: float = float(idx_j) * (TAU / 10.0) + 0.2
		var junco: MeshInstance3D = MeshInstance3D.new()
		junco.name = "SwampReed_%d" % idx_j
		var cyl_j: CylinderMesh = CylinderMesh.new()
		cyl_j.radial_segments = 5
		cyl_j.top_radius = 0.03
		cyl_j.bottom_radius = 0.07
		cyl_j.height = _rng.randf_range(1.1, 1.8)
		cyl_j.material = mat_musgo
		junco.mesh = cyl_j
		junco.position = Vector3(cos(ang_j) * (radio_p - 0.35), cyl_j.height * 0.5, sin(ang_j) * (radio_p - 0.35))
		junco.rotation_degrees = Vector3(_rng.randf_range(-8.0, 8.0), 0.0, _rng.randf_range(-8.0, 8.0))
		lago.add_child(junco)

	if sub_variante == 1:
		_construir_tronco_caido(padre, pos + Vector3(5.8, 0.0, -4.0), escala, mat_madera, mat_hongo_b)
	elif sub_variante == 2:
		_construir_roble_antiguo(padre, pos + Vector3(-5.8, 0.0, 4.8), escala * 1.15, mat_madera, mats_hojas)


func _construir_cascada_bosque_facetada(padre: Node3D, pos: Vector3, escala: float) -> void:
	var cascada: StaticBody3D = StaticBody3D.new()
	cascada.name = "ForestWaterfallCliff"
	cascada.position = pos
	cascada.collision_layer = 1
	cascada.collision_mask = 0
	padre.add_child(cascada)

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_musgo: Material = _materiales_bioma["musgo"]
	var mat_agua: Material = _materiales_bioma["agua"]
	var mat_espuma: Material = _materiales_bioma["espuma"]

	# Acantilado rocoso facetado en 2 flancos
	var malla_flanco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(4.2 * escala, 3.8 * escala, 2.8 * escala, 2.6 * escala, 7.2 * escala, -0.4 * escala)
	LowPolyModelFactory.agregar_malla_custom(cascada, "CliffFlankL", malla_flanco, Vector3(-3.2 * escala, 3.6 * escala, 0.0), Vector3(0.0, 12.0, -5.0), mat_roca_osc)
	LowPolyModelFactory.agregar_malla_custom(cascada, "CliffFlankR", malla_flanco, Vector3(3.2 * escala, 3.6 * escala, 0.0), Vector3(0.0, -12.0, 5.0), mat_roca)
	var malla_cornisa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(7.4 * escala, 3.2 * escala, 6.2 * escala, 2.6 * escala, 0.65 * escala)
	LowPolyModelFactory.agregar_malla_custom(cascada, "CliffMossCap", malla_cornisa, Vector3(0.0, 7.2 * escala, -0.4 * escala), Vector3.ZERO, mat_musgo)

	# Salto de agua facetado inclinado
	var malla_caida: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(2.6 * escala, 0.55 * escala, 2.0 * escala, 0.45 * escala, 7.1 * escala, -0.75 * escala)
	LowPolyModelFactory.agregar_malla_custom(cascada, "WaterfallStreamMesh", malla_caida, Vector3(0.0, 3.55 * escala, 1.35 * escala), Vector3(8.0, 0.0, 0.0), mat_agua)

	# Espuma blanca brillante en la base del salto
	for idx_es: int in range(4):
		var esp: MeshInstance3D = MeshInstance3D.new()
		esp.name = "WaterfallFoam_%d" % idx_es
		var sph_es: SphereMesh = SphereMesh.new()
		sph_es.radial_segments = 6
		sph_es.rings = 3
		sph_es.radius = (0.75 if idx_es % 2 == 0 else 0.55) * escala
		sph_es.height = 0.55 * escala
		sph_es.material = mat_espuma
		esp.mesh = sph_es
		esp.position = Vector3(lerpf(-1.2, 1.2, float(idx_es) / 3.0) * escala, 0.24 * escala, 2.1 * escala)
		cascada.add_child(esp)

	var col_cf: CollisionShape3D = CollisionShape3D.new()
	var box_cf: BoxShape3D = BoxShape3D.new()
	box_cf.size = Vector3(9.6 * escala, 7.2 * escala, 3.8 * escala)
	col_cf.shape = box_cf
	col_cf.position = Vector3(0.0, 3.6 * escala, 0.0)
	cascada.add_child(col_cf)

	var pos_g: Vector3 = padre.to_global(pos)
	_registrar_zona_ocupada(Vector2(pos_g.x, pos_g.z), 5.6 * escala, "cascada_bosque")


# ============================================================================
# MURALLA NATURAL PERIMETRAL EN ±54 M (~100 ÁRBOLES GIGANTES, PICOS Y CALDERA)
# ============================================================================

func _poblar_muralla_perimetral_natural() -> void:
	var mat_madera: Material = _materiales_bioma["madera"]
	var mats_hojas: Array = _materiales_bioma["mats_hojas"]
	var mat_roca: Material = _materiales_bioma["roca_oscura"]

	var cont_muralla_nat: Node3D = Node3D.new()
	cont_muralla_nat.name = "NaturalPerimeterBarrier"
	_contenedor_muros.add_child(cont_muralla_nat)

	var idx_farallon_mont: int = 0
	var idx_farallon_volc: int = 0
	var indices_cascada_volc: Array[int] = [1, 7, 14, 20, 27, 33, 39, 45]

	# Borde Norte (Z = -52.5 m) y Sur (Z = +52.5 m)
	for lad_z: float in [-52.5, 52.5]:
		for step: int in range(26):
			var px: float = lerpf(-52.0, 52.0, float(step) / 25.0)
			var pos_t: Vector3 = Vector3(px, 0.0, lad_z + _rng.randf_range(-0.8, 0.8))
			var esc: float = _rng.randf_range(1.3, 1.7)
			if bioma_mapa == "Montanas":
				if step % 2 == 0:
					_construir_farallon_montana_perimetral(cont_muralla_nat, Vector3(px, 0.0, lad_z * 1.032), esc, idx_farallon_mont)
					idx_farallon_mont += 1
				elif step % 4 == 1:
					_construir_pino_helado(cont_muralla_nat, pos_t, esc * 1.06)
				else:
					_construir_pico_glaciar_perimetral(cont_muralla_nat, Vector3(px, 0.0, lad_z * 1.018), esc * 0.98)
			elif bioma_mapa == "Volcan":
				if step % 2 == 0:
					var tiene_cascada: bool = indices_cascada_volc.has(idx_farallon_volc)
					_construir_farallon_volcan_perimetral(cont_muralla_nat, Vector3(px, 0.0, lad_z * 1.036), esc, idx_farallon_volc, tiene_cascada)
					idx_farallon_volc += 1
				else:
					_construir_paredon_caldera_perimetral(cont_muralla_nat, Vector3(px, 0.0, lad_z * 1.022), esc * 0.96, false)
			else:
				if step % 2 == 0:
					_construir_risco_perimetral(cont_muralla_nat, Vector3(px, 0.0, lad_z * 1.035), esc, mat_roca)
				else:
					_construir_pino_multicapa(cont_muralla_nat, pos_t, esc, mat_madera, mats_hojas)

	# Borde Oeste (X = -52.5 m) y Este (X = +52.5 m)
	for lad_x: float in [-52.5, 52.5]:
		for step: int in range(24):
			var pz: float = lerpf(-50.0, 50.0, float(step) / 23.0)
			var pos_t: Vector3 = Vector3(lad_x + _rng.randf_range(-0.8, 0.8), 0.0, pz)
			var esc: float = _rng.randf_range(1.3, 1.7)
			if bioma_mapa == "Montanas":
				if step % 2 == 0:
					_construir_farallon_montana_perimetral(cont_muralla_nat, Vector3(lad_x * 1.032, 0.0, pz), esc, idx_farallon_mont)
					idx_farallon_mont += 1
				elif step % 4 == 1:
					_construir_pino_helado(cont_muralla_nat, pos_t, esc * 1.06)
				else:
					_construir_pico_glaciar_perimetral(cont_muralla_nat, Vector3(lad_x * 1.018, 0.0, pz), esc * 0.98)
			elif bioma_mapa == "Volcan":
				if step % 2 == 0:
					var tiene_cascada_x: bool = indices_cascada_volc.has(idx_farallon_volc)
					_construir_farallon_volcan_perimetral(cont_muralla_nat, Vector3(lad_x * 1.036, 0.0, pz), esc, idx_farallon_volc, tiene_cascada_x)
					idx_farallon_volc += 1
				else:
					_construir_paredon_caldera_perimetral(cont_muralla_nat, Vector3(lad_x * 1.022, 0.0, pz), esc * 0.96, false)
			else:
				if step % 2 == 0:
					_construir_risco_perimetral(cont_muralla_nat, Vector3(lad_x * 1.035, 0.0, pz), esc, mat_roca)
				else:
					_construir_pino_multicapa(cont_muralla_nat, pos_t, esc, mat_madera, mats_hojas)

	if bioma_mapa == "Montanas":
		_construir_horizonte_alta_montana(cont_muralla_nat)
	elif bioma_mapa == "Volcan":
		_construir_crater_volcan_perimetral(cont_muralla_nat)


func _crear_material_color(color: Color, rugosidad: float = 0.88) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = rugosidad
	return mat


func _construir_horizonte_alta_montana(padre: Node3D) -> void:
	var cont_cordillera: Node3D = Node3D.new()
	cont_cordillera.name = "ColossalAlpineRange"
	padre.add_child(cont_cordillera)

	var perfil_h: Dictionary = _datos_ambiente_montana if not _datos_ambiente_montana.is_empty() else AMBIENTES_MONTANA[0]
	var col_roca_alp: Color = (perfil_h.get("roca_oscura", Color(0.24, 0.29, 0.37, 1.0)) as Color)
	var col_nieve_perp: Color = (perfil_h.get("copa_nieve", Color(0.92, 0.96, 1.0, 1.0)) as Color)
	var mat_roca_alpina: StandardMaterial3D = _crear_material_color(col_roca_alp, 0.94)
	var mat_nieve_perpetua: StandardMaterial3D = _crear_material_color(col_nieve_perp, 0.82)

	# 1. Anillo majestuoso de 24 Picos Alpinos Colosales (height = 28.0 m a 58.0 m, bottom_radius = 12.0 m a 22.0 m)
	for i: int in range(24):
		var ang: float = float(i) * (TAU / 24.0) + _rng.randf_range(-0.06, 0.06)
		var dist: float = _rng.randf_range(64.0, 86.0)
		var px: float = cos(ang) * dist
		var pz: float = sin(ang) * dist
		var h_pico: float = _rng.randf_range(28.0, 58.0)
		var r_base: float = _rng.randf_range(12.0, 22.0)
		var caras: int = 5 + (i % 3)

		var nodo_pico: Node3D = Node3D.new()
		nodo_pico.name = "ColossalAlpinePeak_%02d" % (i + 1)
		nodo_pico.position = Vector3(px, -2.0, pz)
		cont_cordillera.add_child(nodo_pico)

		var base_pico: MeshInstance3D = MeshInstance3D.new()
		base_pico.name = "ColossalPeakBaseMesh"
		var cyl_base: CylinderMesh = CylinderMesh.new()
		cyl_base.radial_segments = caras
		cyl_base.bottom_radius = r_base
		cyl_base.top_radius = r_base * 0.32
		cyl_base.height = h_pico
		cyl_base.material = mat_roca_alpina
		base_pico.mesh = cyl_base
		base_pico.position = Vector3(0.0, h_pico * 0.5, 0.0)
		nodo_pico.add_child(base_pico)

		var cumbre_pico: MeshInstance3D = MeshInstance3D.new()
		cumbre_pico.name = "ColossalPeakSnowCap"
		var cyl_cumbre: CylinderMesh = CylinderMesh.new()
		cyl_cumbre.radial_segments = caras
		cyl_cumbre.bottom_radius = r_base * 0.48
		cyl_cumbre.top_radius = 0.35
		cyl_cumbre.height = h_pico * 0.42
		cyl_cumbre.material = mat_nieve_perpetua
		cumbre_pico.mesh = cyl_cumbre
		cumbre_pico.position = Vector3(0.0, h_pico * 0.78, 0.0)
		nodo_pico.add_child(cumbre_pico)

	# 2. Mar de Nubes Bajas (CloudSeaLayer) alrededor del borde del precipicio (±56 m a ±80 m, y = -3.5 m a 1.5 m)
	var capa_nubes: Node3D = Node3D.new()
	capa_nubes.name = "CloudSeaLayer"
	padre.add_child(capa_nubes)

	var mat_nube: StandardMaterial3D = StandardMaterial3D.new()
	mat_nube.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_nube.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_nube.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_nube.albedo_color = Color(0.88, 0.93, 0.98, 0.72)

	for n_idx: int in range(32):
		var ang_n: float = float(n_idx) * (TAU / 32.0) + _rng.randf_range(-0.08, 0.08)
		var dist_n: float = _rng.randf_range(56.0, 80.0)
		var nube_m: MeshInstance3D = MeshInstance3D.new()
		nube_m.name = "AlpineCloudBank_%02d" % (n_idx + 1)
		var sph_n: SphereMesh = SphereMesh.new()
		sph_n.radial_segments = 10
		sph_n.rings = 5
		sph_n.radius = _rng.randf_range(9.5, 16.0)
		sph_n.height = _rng.randf_range(2.6, 4.5)
		sph_n.material = mat_nube
		nube_m.mesh = sph_n
		nube_m.position = Vector3(cos(ang_n) * dist_n, _rng.randf_range(-3.5, 1.5), sin(ang_n) * dist_n)
		capa_nubes.add_child(nube_m)


func _construir_crater_volcan_perimetral(padre: Node3D) -> void:
	var cont_crater: Node3D = Node3D.new()
	cont_crater.name = "ColossalVolcanoCraterRim"
	padre.add_child(cont_crater)

	var perfil_v: Dictionary = _datos_ambiente_volcan if not _datos_ambiente_volcan.is_empty() else AMBIENTES_VOLCAN[0]
	var col_roca_c: Color = perfil_v.get("roca_oscura", Color(0.11, 0.09, 0.10, 1.0)) as Color
	var col_lava_c: Color = perfil_v.get("lava", Color(1.0, 0.44, 0.06, 1.0)) as Color
	var col_veta_c: Color = perfil_v.get("veta_lava", Color(1.0, 0.84, 0.18, 1.0)) as Color

	var mat_roca_ignea: StandardMaterial3D = _crear_material_color(col_roca_c, 0.95)
	var mat_obsidiana: Material = _materiales_bioma["obsidiana"]
	var mat_magma_ext: StandardMaterial3D = StandardMaterial3D.new()
	mat_magma_ext.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_magma_ext.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_magma_ext.albedo_color = col_lava_c

	var mat_magma_nucleo: StandardMaterial3D = StandardMaterial3D.new()
	mat_magma_nucleo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_magma_nucleo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_magma_nucleo.albedo_color = col_veta_c

	# 1. Foso Perimetral de Lava al pie de la muralla (±54.5 m), fundido a nivel del mar de lava (y = -0.43 m)
	var foso_raiz: Node3D = Node3D.new()
	foso_raiz.name = "PerimeterLavaMoat"
	cont_crater.add_child(foso_raiz)

	var tramos_foso: Array[Dictionary] = [
		{"pos": Vector3(0.0, -0.43, -55.0), "tam": Vector3(114.0, 0.06, 4.8)},
		{"pos": Vector3(0.0, -0.43, 55.0), "tam": Vector3(114.0, 0.06, 4.8)},
		{"pos": Vector3(-55.0, -0.43, 0.0), "tam": Vector3(4.8, 0.06, 114.0)},
		{"pos": Vector3(55.0, -0.43, 0.0), "tam": Vector3(4.8, 0.06, 114.0)},
	]
	for tf: Dictionary in tramos_foso:
		var m_foso: MeshInstance3D = MeshInstance3D.new()
		m_foso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var box_f: BoxMesh = BoxMesh.new()
		box_f.size = tf["tam"] as Vector3
		box_f.material = mat_magma_ext
		m_foso.mesh = box_f
		m_foso.position = tf["pos"] as Vector3
		foso_raiz.add_child(m_foso)

	# 2. Pared de Cráter Volcánico Gigante de 28 m a 42 m de altura inclinada hacia adentro (±58 m a ±76 m)
	for i: int in range(24):
		var ang: float = float(i) * (TAU / 24.0)
		var dist: float = _rng.randf_range(62.0, 74.0)
		var h_pared: float = _rng.randf_range(28.0, 42.0)
		var px: float = cos(ang) * dist
		var pz: float = sin(ang) * dist

		var bloque_c: MeshInstance3D = MeshInstance3D.new()
		bloque_c.name = "ColossalCraterWall_%02d" % (i + 1)
		var cyl_c: CylinderMesh = CylinderMesh.new()
		cyl_c.radial_segments = 6
		cyl_c.bottom_radius = _rng.randf_range(11.0, 16.5)
		cyl_c.top_radius = _rng.randf_range(6.5, 10.5)
		cyl_c.height = h_pared
		cyl_c.material = mat_roca_ignea
		bloque_c.mesh = cyl_c
		bloque_c.position = Vector3(px, h_pared * 0.46, pz)
		bloque_c.look_at_from_position(bloque_c.position, Vector3(0.0, h_pared * 0.30, 0.0), Vector3.UP)
		cont_crater.add_child(bloque_c)

		# Costilla de obsidiana facetada curvada sobre el borde del cráter
		if i % 2 == 0:
			var malla_rib: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(3.4, 4.6, 1.8, 2.8, h_pared * 0.85, -1.6)
			LowPolyModelFactory.agregar_malla_custom(
				cont_crater,
				"CraterObsidianRib_%02d" % (i + 1),
				malla_rib,
				Vector3(cos(ang) * (dist - 4.5), h_pared * 0.42, sin(ang) * (dist - 4.5)),
				Vector3(0.0, -rad_to_deg(ang), 0.0),
				mat_obsidiana
			)

	# 3. 12 Cascadas Gigantes de Magma Incandescente (height = 26.0 m, width = 3.5 m)
	for c_idx: int in range(12):
		var ang_c: float = float(c_idx) * (TAU / 12.0) + 0.15
		var dist_c: float = 57.5
		var cascada_nodo: Node3D = Node3D.new()
		cascada_nodo.name = "GiantMagmaWaterfall_%02d" % (c_idx + 1)
		cascada_nodo.position = Vector3(cos(ang_c) * dist_c, 13.0, sin(ang_c) * dist_c)
		cascada_nodo.look_at_from_position(cascada_nodo.position, Vector3(0.0, 13.0, 0.0), Vector3.UP)
		cont_crater.add_child(cascada_nodo)

		var m_cascada: MeshInstance3D = MeshInstance3D.new()
		var box_cas: BoxMesh = BoxMesh.new()
		box_cas.size = Vector3(3.5, 26.0, 0.85)
		box_cas.material = mat_magma_ext
		m_cascada.mesh = box_cas
		cascada_nodo.add_child(m_cascada)

		var m_nucleo: MeshInstance3D = MeshInstance3D.new()
		var box_nuc: BoxMesh = BoxMesh.new()
		box_nuc.size = Vector3(1.45, 26.2, 0.95)
		box_nuc.material = mat_magma_nucleo
		m_nucleo.mesh = box_nuc
		cascada_nodo.add_child(m_nucleo)

	# 4. 4 Cráteres secundarios humeantes en las esquinas exteriores
	var esquinas_crater: Array[Vector3] = [
		Vector3(-62.0, 0.0, -62.0),
		Vector3(62.0, 0.0, -62.0),
		Vector3(-62.0, 0.0, 62.0),
		Vector3(62.0, 0.0, 62.0),
	]
	for idx_ec: int in range(esquinas_crater.size()):
		var cono_sec: MeshInstance3D = MeshInstance3D.new()
		cono_sec.name = "SecondarySmokingCrater_%02d" % (idx_ec + 1)
		var cyl_sec: CylinderMesh = CylinderMesh.new()
		cyl_sec.radial_segments = 8
		cyl_sec.bottom_radius = 12.0
		cyl_sec.top_radius = 4.5
		cyl_sec.height = 18.0
		cyl_sec.material = mat_roca_ignea
		cono_sec.mesh = cyl_sec
		cono_sec.position = esquinas_crater[idx_ec] + Vector3(0.0, 9.0, 0.0)
		cont_crater.add_child(cono_sec)


func _construir_farallon_montana_perimetral(padre: Node3D, pos: Vector3, escala: float, indice: int) -> StaticBody3D:
	var farallon: StaticBody3D = StaticBody3D.new()
	farallon.name = "MountainPerimeterCliff_%d" % indice
	farallon.position = pos
	farallon.collision_layer = 1
	farallon.collision_mask = 0
	padre.add_child(farallon)

	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var mat_cristal: Material = _materiales_bioma["cristal_mineral"]
	var yaw_f: float = _rng.randf_range(-20.0, 20.0)

	# Base de roca granítica oscura facetada en diagonal
	var h_base: float = 5.2 * escala
	var malla_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.6 * escala, 4.6 * escala, 4.4 * escala, 3.2 * escala, h_base, -0.45 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon, "MountainCliffBase", malla_base, Vector3(0.0, h_base * 0.5, 0.0), Vector3(0.0, yaw_f, _rng.randf_range(-6.0, 6.0)), mat_roca_osc
	)

	# Nivel superior inclinado + cornisa diagonal de nieve
	var h_sup: float = 3.8 * escala
	var malla_sup: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.2 * escala, 3.1 * escala, 2.0 * escala, 1.7 * escala, h_sup, 0.35 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon, "MountainCliffUpper", malla_sup, Vector3(_rng.randf_range(-0.5, 0.5) * escala, h_base + h_sup * 0.40, 0.0), Vector3(0.0, yaw_f + 16.0, _rng.randf_range(-8.0, 8.0)), mat_roca
	)

	var malla_cornisa_n: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.8 * escala, 3.4 * escala, 3.2 * escala, 2.2 * escala, 0.72 * escala, 0.25 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon, "MountainCliffSnowCornice", malla_cornisa_n, Vector3(0.0, h_base + 0.16 * escala, 0.0), Vector3(8.0, yaw_f, -6.0), mat_nieve
	)

	# Cresta/aguja de hielo sobresaliendo del farallón
	var malla_cresta_h: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		1.55 * escala, 1.40 * escala, 0.22 * escala, 0.20 * escala, 3.9 * escala, 0.24 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon,
		"MountainCliffIceRidge",
		malla_cresta_h,
		Vector3((1.35 if indice % 2 == 0 else -1.35) * escala, h_base * 0.76, 0.35 * escala),
		Vector3(10.0, yaw_f + 24.0, -18.0 if indice % 2 == 0 else 18.0),
		mat_hielo
	)
	if indice % 3 == 0:
		LowPolyModelFactory.agregar_malla_custom(
			farallon,
			"MountainCliffCrystalGleam",
			LowPolyModelFactory.crear_hoja_biselada(0.46 * escala, 0.12 * escala, 0.38 * escala, 0.85 * escala, 1.05 * escala),
			Vector3((-1.25 if indice % 2 == 0 else 1.25) * escala, h_base * 0.45, 0.65 * escala),
			Vector3(-12.0, yaw_f, 16.0 if indice % 2 == 0 else -16.0),
			mat_cristal
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = Vector3(5.8 * escala, h_base + h_sup * 0.65, 4.0 * escala)
	col.shape = box_s
	col.position = Vector3(0.0, box_s.size.y * 0.5, 0.0)
	farallon.add_child(col)

	return farallon


func _construir_pico_glaciar_perimetral(padre: Node3D, pos: Vector3, escala: float) -> StaticBody3D:
	var pico: StaticBody3D = StaticBody3D.new()
	pico.name = "GlacierPerimeterPeak"
	pico.position = pos
	pico.collision_layer = 1
	pico.collision_mask = 0
	padre.add_child(pico)

	var mat_roca: Material = _materiales_bioma["roca"]
	var mat_nieve: Material = _materiales_bioma["copa_nieve"]
	var mat_hielo: Material = _materiales_bioma["hielo_glaciar"]
	var yaw_pk: float = _rng.randf_range(0.0, 360.0)

	LowPolyModelFactory.agregar_malla_custom(
		pico, "GlacierPeakRockBase", LowPolyModelFactory.crear_prisma_trapezoidal(4.8 * escala, 4.4 * escala, 1.8 * escala, 1.6 * escala, 6.2 * escala, 0.25 * escala),
		Vector3(0.0, 3.1 * escala, 0.0), Vector3(0.0, yaw_pk, _rng.randf_range(-5.0, 5.0)), mat_roca
	)
	LowPolyModelFactory.agregar_malla_custom(
		pico, "GlacierPeakSnowSummit", LowPolyModelFactory.crear_prisma_trapezoidal(2.9 * escala, 2.6 * escala, 0.26 * escala, 0.24 * escala, 3.8 * escala, 0.20 * escala),
		Vector3(0.0, 6.5 * escala, 0.0), Vector3(4.0, yaw_pk + 18.0, 0.0), mat_nieve
	)
	LowPolyModelFactory.agregar_malla_custom(
		pico, "GlacierPeakIceFacet", LowPolyModelFactory.crear_prisma_trapezoidal(1.4 * escala, 1.2 * escala, 0.18 * escala, 0.16 * escala, 3.4 * escala),
		Vector3(1.2 * escala, 4.4 * escala, 0.5 * escala), Vector3(8.0, yaw_pk, -20.0), mat_hielo
	)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = Vector3(3.6 * escala, 7.5 * escala, 3.6 * escala)
	col.shape = box_s
	col.position = Vector3(0.0, 3.75 * escala, 0.0)
	pico.add_child(col)

	return pico


func _construir_farallon_volcan_perimetral(padre: Node3D, pos: Vector3, escala: float, indice: int, con_cascada_lava: bool) -> StaticBody3D:
	var farallon: StaticBody3D = StaticBody3D.new()
	farallon.name = "VolcanoPerimeterCliff_%d" % indice
	farallon.position = pos
	farallon.collision_layer = 1
	farallon.collision_mask = 0
	padre.add_child(farallon)

	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_roca_osc: Material = _materiales_bioma["roca_oscura"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var ang_hacia_centro: float = rad_to_deg(atan2(-pos.x, -pos.z))
	var yaw_f: float = ang_hacia_centro + _rng.randf_range(-14.0, 14.0)

	# Base colosal facetada de basalto hundiéndose en el foso de lava
	var h_base: float = 6.0 * escala
	var malla_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.8 * escala, 4.8 * escala, 4.5 * escala, 3.2 * escala, h_base, -0.55 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon, "VolcanoCliffBase", malla_base, Vector3(0.0, h_base * 0.44, 0.0), Vector3(0.0, yaw_f, _rng.randf_range(-5.0, 5.0)), mat_roca_osc
	)

	# Corona escarpada superior de basalto/obsidiana
	var h_sup: float = 4.2 * escala
	var malla_sup: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.4 * escala, 3.2 * escala, 1.9 * escala, 1.5 * escala, h_sup, 0.35 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		farallon, "VolcanoCliffCrest", malla_sup, Vector3(0.0, h_base + h_sup * 0.34, 0.0), Vector3(0.0, yaw_f + 16.0, _rng.randf_range(-7.0, 7.0)), mat_basalto
	)

	# Espolón diagonal de obsidiana
	LowPolyModelFactory.agregar_malla_custom(
		farallon,
		"VolcanoCliffObsidianSpur",
		LowPolyModelFactory.crear_hoja_biselada(1.25 * escala, 0.42 * escala, 0.96 * escala, 2.8 * escala, 2.2 * escala),
		Vector3((1.45 if indice % 2 == 0 else -1.45) * escala, h_base * 0.62, 0.45 * escala),
		Vector3(10.0, yaw_f, -16.0 if indice % 2 == 0 else 16.0),
		mat_obs
	)

	# Vetas incandescentes verticales o cascada de lava cayendo hacia PerimeterLavaMoat
	if con_cascada_lava:
		LowPolyModelFactory.agregar_malla_custom(
			farallon,
			"VolcanoCliffLavaWaterfall",
			LowPolyModelFactory.crear_prisma_trapezoidal(1.55 * escala, 0.72 * escala, 1.15 * escala, 0.55 * escala, h_base + 1.8 * escala),
			Vector3(0.0, h_base * 0.46, 0.0),
			Vector3(0.0, ang_hacia_centro, 0.0),
			mat_lava
		)
		LowPolyModelFactory.agregar_malla_custom(
			farallon,
			"VolcanoCliffLavaWaterfallCore",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.68 * escala, 0.84 * escala, 0.45 * escala, 0.66 * escala, h_base + 1.9 * escala),
			Vector3(0.0, h_base * 0.46, 0.0),
			Vector3(0.0, ang_hacia_centro, 0.0),
			mat_veta
		)
	elif indice % 2 == 0:
		LowPolyModelFactory.agregar_malla_custom(
			farallon,
			"VolcanoCliffMagmaVein",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.32 * escala, 0.24 * escala, 0.14 * escala, 0.18 * escala, h_base * 0.85),
			Vector3(cos(deg_to_rad(ang_hacia_centro)) * 0.4, h_base * 0.42, sin(deg_to_rad(ang_hacia_centro)) * 0.4),
			Vector3(0.0, yaw_f, 8.0 if indice % 4 == 0 else -8.0),
			mat_veta if indice % 4 == 0 else mat_lava
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = Vector3(5.6 * escala, h_base + h_sup * 0.6, 4.0 * escala)
	col.shape = box_s
	col.position = Vector3(0.0, box_s.size.y * 0.5, 0.0)
	farallon.add_child(col)

	return farallon


func _construir_paredon_caldera_perimetral(padre: Node3D, pos: Vector3, escala: float, con_cascada_lava: bool) -> StaticBody3D:
	var paredon: StaticBody3D = StaticBody3D.new()
	paredon.name = "VolcanicCalderaWall"
	paredon.position = pos
	paredon.collision_layer = 1
	paredon.collision_mask = 0
	padre.add_child(paredon)

	var mat_basalto: Material = _materiales_bioma["suelo"]
	var mat_obs: Material = _materiales_bioma["obsidiana"]
	var mat_lava: Material = _materiales_bioma["lava"]
	var mat_veta: Material = _materiales_bioma["veta_lava"]
	var yaw_p: float = rad_to_deg(atan2(-pos.x, -pos.z)) + _rng.randf_range(-16.0, 16.0)

	var tam: Vector3 = Vector3(4.2 * escala, 6.8 * escala, 3.8 * escala)
	LowPolyModelFactory.agregar_malla_custom(
		paredon,
		"CalderaWallBasaltBody",
		LowPolyModelFactory.crear_prisma_trapezoidal(tam.x, tam.z, tam.x * 0.64, tam.z * 0.62, tam.y, -0.35 * escala),
		Vector3(0.0, tam.y * 0.44, 0.0),
		Vector3(0.0, yaw_p, _rng.randf_range(-5.0, 5.0)),
		mat_basalto
	)
	LowPolyModelFactory.agregar_malla_custom(
		paredon,
		"CalderaWallObsidianCap",
		LowPolyModelFactory.crear_prisma_trapezoidal(tam.x * 0.58, tam.z * 0.54, tam.x * 0.22, tam.z * 0.22, 2.8 * escala, 0.22 * escala),
		Vector3(0.0, tam.y * 0.90, 0.0),
		Vector3(0.0, yaw_p + 20.0, 0.0),
		mat_obs
	)

	if con_cascada_lava:
		LowPolyModelFactory.agregar_malla_custom(
			paredon, "CalderaWallLavaFall",
			LowPolyModelFactory.crear_prisma_trapezoidal(1.20 * escala, 3.85 * escala, 0.90 * escala, 3.65 * escala, tam.y * 0.96),
			Vector3(0.0, tam.y * 0.45, 0.0), Vector3(0.0, yaw_p, 0.0), mat_lava
		)
		LowPolyModelFactory.agregar_malla_custom(
			paredon, "CalderaWallLavaCore",
			LowPolyModelFactory.crear_prisma_trapezoidal(0.46 * escala, 3.92 * escala, 0.34 * escala, 3.72 * escala, tam.y * 0.98),
			Vector3(0.0, tam.y * 0.46, 0.0), Vector3(0.0, yaw_p, 0.0), mat_veta
		)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = tam
	col.shape = box_s
	col.position = Vector3(0.0, tam.y * 0.5, 0.0)
	paredon.add_child(col)

	return paredon


func _construir_risco_perimetral(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material) -> StaticBody3D:
	var risco: StaticBody3D = StaticBody3D.new()
	risco.name = "ForestPerimeterCliff_%d" % padre.get_child_count()
	risco.position = pos
	risco.collision_layer = 1
	risco.collision_mask = 0
	padre.add_child(risco)

	var mat_roca_clara: Material = _materiales_bioma.get("roca", mat_roca)
	var mat_musgo: Material = _materiales_bioma.get("musgo", mat_roca)
	var yaw_r: float = _rng.randf_range(-18.0, 18.0)

	# Farallón rocoso facetado en 2 niveles escalonados con cornisa de césped musgoso
	var h_base: float = 4.6 * escala
	var malla_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		6.2 * escala, 4.4 * escala, 4.4 * escala, 3.2 * escala, h_base, -0.35 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		risco, "CliffTierBase", malla_base, Vector3(0.0, h_base * 0.5, 0.0), Vector3(0.0, yaw_r, _rng.randf_range(-5.0, 5.0)), mat_roca
	)

	var h_sup: float = 3.2 * escala
	var malla_sup: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.0 * escala, 3.0 * escala, 2.4 * escala, 2.0 * escala, h_sup, 0.25 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		risco, "CliffTierUpper", malla_sup, Vector3(_rng.randf_range(-0.6, 0.6) * escala, h_base + h_sup * 0.42, 0.0), Vector3(0.0, yaw_r + 14.0, _rng.randf_range(-6.0, 6.0)), mat_roca_clara
	)

	var malla_cornisa: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		4.6 * escala, 3.3 * escala, 3.6 * escala, 2.5 * escala, 0.55 * escala
	)
	LowPolyModelFactory.agregar_malla_custom(
		risco, "CliffGrassLedge", malla_cornisa, Vector3(0.0, h_base + 0.12, 0.0), Vector3(0.0, yaw_r, 0.0), mat_musgo
	)

	var col: CollisionShape3D = CollisionShape3D.new()
	var box_s: BoxShape3D = BoxShape3D.new()
	box_s.size = Vector3(5.6 * escala, h_base + h_sup * 0.6, 3.8 * escala)
	col.shape = box_s
	col.position = Vector3(0.0, box_s.size.y * 0.5, 0.0)
	risco.add_child(col)

	return risco


func _generar_puntos_spawn_enemigos() -> void:
	puntos_spawn_enemigos.clear()

	for datos: Dictionary in datos_celdas:
		var c_col: int = int(datos["col"])
		var c_fil: int = int(datos["fila"])
		if c_col == 0 and c_fil == 0:
			continue

		var centro: Vector3 = datos["centro"] as Vector3
		if bioma_mapa == "Volcan":
			var candidatos_v: Array[Vector3] = [
				centro + Vector3(-5.2, 0.2, -2.5),
				centro + Vector3(5.2, 0.2, 2.5),
				centro + Vector3(-4.5, 0.2, 3.8),
				centro + Vector3(4.5, 0.2, -3.8),
				centro + Vector3(0.0, 0.2, 0.0),
			]
			var agregados: int = 0
			for cand_sp: Vector3 in candidatos_v:
				if agregados >= 2:
					break
				if es_punto_en_roca_seca_volcan(Vector2(cand_sp.x, cand_sp.z), 1.2):
					puntos_spawn_enemigos.append(cand_sp)
					agregados += 1
			while agregados < 2:
				var p_respaldo: Vector3 = obtener_punto_en_isla_volcan_mas_cercana(centro)
				puntos_spawn_enemigos.append(Vector3(p_respaldo.x, 0.2, p_respaldo.z))
				agregados += 1
		else:
			# 2 puntos de spawn por celda perimetral en zonas accesibles
			puntos_spawn_enemigos.append(centro + Vector3(-8.0, 0.2, 0.0))
			puntos_spawn_enemigos.append(centro + Vector3(8.0, 0.2, 0.0))


func _crear_malla_mechon_pasto() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ancho_base: float = 0.26
	var altura_total: float = 0.36
	var y_medio: float = 0.21
	var mitad_base: float = ancho_base * 0.5
	var mitad_medio: float = ancho_base * 0.28

	for idx_b: int in range(3):
		var ang: float = deg_to_rad(float(idx_b) * 60.0)
		var dir_x: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var dir_n: Vector3 = Vector3(-sin(ang), 0.0, cos(ang))
		var curv_med: Vector3 = dir_n * 0.028
		var curv_top: Vector3 = dir_n * 0.068

		var b_l: Vector3 = -dir_x * mitad_base
		var b_r: Vector3 = dir_x * mitad_base
		var m_l: Vector3 = -dir_x * mitad_medio + Vector3(0.0, y_medio, 0.0) + curv_med
		var m_r: Vector3 = dir_x * mitad_medio + Vector3(0.0, y_medio, 0.0) + curv_med
		var tip: Vector3 = Vector3(0.0, altura_total, 0.0) + curv_top

		# Tramo inferior trapezoidal (2 triángulos)
		st.add_vertex(b_l); st.add_vertex(b_r); st.add_vertex(m_r)
		st.add_vertex(b_l); st.add_vertex(m_r); st.add_vertex(m_l)
		# Punta triangular arqueada
		st.add_vertex(m_l); st.add_vertex(m_r); st.add_vertex(tip)

	st.generate_normals()
	return st.commit()


func _crear_material_pasto_bosque() -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, diffuse_burley;

varying float v_tip_factor;

void vertex() {
	v_tip_factor = clamp(VERTEX.y / 0.36, 0.0, 1.0);
	float world_x = MODEL_MATRIX[3].x;
	float world_z = MODEL_MATRIX[3].z;
	float sway = sin(TIME * 2.3 + world_x * 0.35 + world_z * 0.35 + VERTEX.x * 4.0) * 0.055 * clamp(VERTEX.y * 2.5, 0.0, 1.0);
	VERTEX.x += sway;
	VERTEX.z += sway * 0.45;
}

void fragment() {
	ALBEDO = COLOR.rgb * mix(0.68, 1.08, v_tip_factor);
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	return mat


func _obtener_paleta_pasto_bosque() -> Array[Color]:
	match _ambiente_bosque_actual:
		"Bosque Otoñal":
			return [
				Color(0.32, 0.39, 0.14, 1.0),
				Color(0.46, 0.42, 0.15, 1.0),
				Color(0.56, 0.38, 0.14, 1.0),
				Color(0.27, 0.35, 0.13, 1.0),
			]
		"Arboleda Crepuscular":
			return [
				Color(0.11, 0.30, 0.20, 1.0),
				Color(0.14, 0.36, 0.28, 1.0),
				Color(0.09, 0.24, 0.18, 1.0),
				Color(0.16, 0.33, 0.24, 1.0),
			]
	return [
		Color(0.19, 0.48, 0.18, 1.0),
		Color(0.26, 0.56, 0.21, 1.0),
		Color(0.15, 0.40, 0.16, 1.0),
		Color(0.32, 0.59, 0.22, 1.0),
	]


func _es_punto_suelo_verde_valido_bosque(pos_xz: Vector2) -> bool:
	if pos_xz.length() < 11.0:
		return false
	if absf(pos_xz.x) < 3.6 or absf(pos_xz.y) < 3.6:
		return false
	if absf(absf(pos_xz.x) - TAMANO_CELDA) < 2.2 or absf(absf(pos_xz.y) - TAMANO_CELDA) < 2.2:
		return false
	return _punto_libre_en_mapa(pos_xz, 0.0, 0.35)


func _poblar_pasto_bosque_multimesh() -> void:
	if _contenedor_terreno == null or bioma_mapa != "Bosque":
		return

	var cantidad_objetivo: int = 1800
	var max_intentos: int = 14400
	var paleta: Array[Color] = _obtener_paleta_pasto_bosque()
	var lista_transforms: Array[Transform3D] = []
	var lista_colores: Array[Color] = []

	for _intento: int in range(max_intentos):
		if lista_transforms.size() >= cantidad_objetivo:
			break
		var px: float = _rng.randf_range(-50.5, 50.5)
		var pz: float = _rng.randf_range(-50.5, 50.5)
		if not _es_punto_suelo_verde_valido_bosque(Vector2(px, pz)):
			continue
		var yaw: float = _rng.randf_range(0.0, TAU)
		var esc_xz: float = _rng.randf_range(0.72, 1.35)
		var esc_y: float = _rng.randf_range(0.68, 1.45)
		var base_xf: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(esc_xz, esc_y, esc_xz))
		lista_transforms.append(Transform3D(base_xf, Vector3(px, 0.0, pz)))
		var col_base: Color = paleta[_rng.randi_range(0, paleta.size() - 1)]
		var variacion: float = _rng.randf_range(0.92, 1.08)
		lista_colores.append(Color(
			clampf(col_base.r * variacion, 0.0, 1.0),
			clampf(col_base.g * variacion, 0.0, 1.0),
			clampf(col_base.b * variacion, 0.0, 1.0),
			1.0
		))

	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _crear_malla_mechon_pasto()
	mm.instance_count = lista_transforms.size()
	for idx_m: int in range(lista_transforms.size()):
		mm.set_instance_transform(idx_m, lista_transforms[idx_m])
		mm.set_instance_color(idx_m, lista_colores[idx_m])

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "ForestGroundGrassMultiMesh"
	mmi.multimesh = mm
	mmi.material_override = _crear_material_pasto_bosque()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var muestras_pasto: Array[Vector3] = []
	var lim_muestras: int = mini(lista_transforms.size(), 200)
	for idx_s: int in range(lim_muestras):
		muestras_pasto.append(lista_transforms[idx_s].origin)
	mmi.set_meta("pasto_posiciones_muestra", muestras_pasto)
	_contenedor_terreno.add_child(mmi)


func _crear_malla_detalle_suelo_montana() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ancho_base: float = 0.24
	var altura_total: float = 0.30
	var y_medio: float = 0.17
	var mitad_base: float = ancho_base * 0.5
	var mitad_medio: float = ancho_base * 0.30

	# 3 láminas/esquirlas cruzadas en 0°, 60° y 120° (pivote en y = 0.0)
	for idx_l: int in range(3):
		var ang: float = deg_to_rad(float(idx_l) * 60.0)
		var dir_x: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var dir_n: Vector3 = Vector3(-sin(ang), 0.0, cos(ang))
		var inclin_med: Vector3 = dir_n * 0.022
		var inclin_top: Vector3 = dir_n * 0.048

		var b_l: Vector3 = -dir_x * mitad_base
		var b_r: Vector3 = dir_x * mitad_base
		var m_l: Vector3 = -dir_x * mitad_medio + Vector3(0.0, y_medio, 0.0) + inclin_med
		var m_r: Vector3 = dir_x * mitad_medio + Vector3(0.0, y_medio, 0.0) + inclin_med
		var tip: Vector3 = Vector3(0.0, altura_total, 0.0) + inclin_top

		st.add_vertex(b_l); st.add_vertex(b_r); st.add_vertex(m_r)
		st.add_vertex(b_l); st.add_vertex(m_r); st.add_vertex(m_l)
		st.add_vertex(m_l); st.add_vertex(m_r); st.add_vertex(tip)

	st.generate_normals()
	return st.commit()


func _crear_material_detalle_suelo_montana() -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, diffuse_burley;

varying float v_tip_factor;
varying float v_glint;

void vertex() {
	v_tip_factor = clamp(VERTEX.y / 0.30, 0.0, 1.0);
	float world_x = MODEL_MATRIX[3].x;
	float world_z = MODEL_MATRIX[3].z;
	float gust = sin(TIME * 3.1 + world_x * 0.42 + world_z * 0.38 + VERTEX.x * 4.5) * 0.038 * v_tip_factor;
	VERTEX.x += gust;
	VERTEX.z += gust * 0.40;
	v_glint = 0.5 + 0.5 * sin(TIME * 2.4 + world_x * 0.9 + world_z * 0.7);
}

void fragment() {
	vec3 col_tip = COLOR.rgb * mix(0.76, 1.14, v_tip_factor);
	vec3 frost_glint = vec3(0.78, 0.95, 1.0) * (0.12 * v_glint * v_tip_factor);
	ALBEDO = clamp(col_tip + frost_glint, vec3(0.0), vec3(1.0));
	ROUGHNESS = mix(0.86, 0.36, v_tip_factor);
	METALLIC = 0.05 * v_tip_factor;
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	return mat


func _obtener_paleta_detalle_suelo_montana() -> Array[Color]:
	match _ambiente_montana_actual:
		"Aurora Boreal":
			return [
				Color(0.12, 0.30, 0.32, 1.0),
				Color(0.62, 0.78, 0.92, 1.0),
				Color(0.24, 0.86, 0.74, 1.0),
				Color(0.44, 0.80, 0.88, 1.0),
			]
		"Ventisca Crepuscular":
			return [
				Color(0.18, 0.28, 0.32, 1.0),
				Color(0.82, 0.78, 0.88, 1.0),
				Color(0.48, 0.66, 0.84, 1.0),
				Color(0.68, 0.76, 0.90, 1.0),
			]
	return [
		Color(0.18, 0.38, 0.36, 1.0),
		Color(0.84, 0.92, 0.98, 1.0),
		Color(0.46, 0.82, 0.98, 1.0),
		Color(0.66, 0.88, 0.98, 1.0),
	]


func _es_punto_suelo_nevado_valido_montana(pos_xz: Vector2) -> bool:
	if pos_xz.length() < 11.0:
		return false
	if absf(pos_xz.x) < 3.6 or absf(pos_xz.y) < 3.6:
		return false
	if absf(absf(pos_xz.x) - TAMANO_CELDA) < 2.2 or absf(absf(pos_xz.y) - TAMANO_CELDA) < 2.2:
		return false
	return _punto_libre_en_mapa(pos_xz, 0.0, 0.40)


func _poblar_detalle_suelo_montana_multimesh() -> void:
	if _contenedor_terreno == null or bioma_mapa != "Montanas":
		return

	var cantidad_objetivo: int = 1500
	var max_intentos: int = 15000
	var paleta: Array[Color] = _obtener_paleta_detalle_suelo_montana()
	var lista_transforms: Array[Transform3D] = []
	var lista_colores: Array[Color] = []

	for _intento: int in range(max_intentos):
		if lista_transforms.size() >= cantidad_objetivo:
			break
		var px: float = _rng.randf_range(-50.5, 50.5)
		var pz: float = _rng.randf_range(-50.5, 50.5)
		if not _es_punto_suelo_nevado_valido_montana(Vector2(px, pz)):
			continue
		var yaw: float = _rng.randf_range(0.0, TAU)
		var esc_xz: float = _rng.randf_range(0.75, 1.38)
		var esc_y: float = _rng.randf_range(0.70, 1.42)
		var base_xf: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(esc_xz, esc_y, esc_xz))
		lista_transforms.append(Transform3D(base_xf, Vector3(px, 0.0, pz)))
		var col_base: Color = paleta[_rng.randi_range(0, paleta.size() - 1)]
		var variacion: float = _rng.randf_range(0.92, 1.08)
		lista_colores.append(Color(
			clampf(col_base.r * variacion, 0.0, 1.0),
			clampf(col_base.g * variacion, 0.0, 1.0),
			clampf(col_base.b * variacion, 0.0, 1.0),
			1.0
		))

	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _crear_malla_detalle_suelo_montana()
	mm.instance_count = lista_transforms.size()
	for idx_m: int in range(lista_transforms.size()):
		mm.set_instance_transform(idx_m, lista_transforms[idx_m])
		mm.set_instance_color(idx_m, lista_colores[idx_m])

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "MountainGroundDetailMultiMesh"
	mmi.multimesh = mm
	mmi.material_override = _crear_material_detalle_suelo_montana()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var muestras_detalle: Array[Vector3] = []
	for idx_s: int in range(lista_transforms.size()):
		muestras_detalle.append(lista_transforms[idx_s].origin)
	mmi.set_meta("detalle_posiciones_muestra", muestras_detalle)
	_contenedor_terreno.add_child(mmi)


func _crear_malla_detalle_suelo_volcan() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 3 fragmentos / esquirlas piramidales bajas de basalto, carbón y restos óseos (0.28 m x 0.24 m, pivote y = 0.0)
	var fragmentos: Array[Dictionary] = [
		{"off": Vector3(-0.07, 0.0, -0.04), "r": 0.095, "h": 0.24, "tilt": Vector3(0.03, 0.0, 0.02)},
		{"off": Vector3(0.08, 0.0, 0.02), "r": 0.085, "h": 0.19, "tilt": Vector3(-0.02, 0.0, 0.03)},
		{"off": Vector3(-0.01, 0.0, 0.08), "r": 0.075, "h": 0.14, "tilt": Vector3(0.01, 0.0, -0.02)},
	]
	for idx_f: int in range(fragmentos.size()):
		var fg: Dictionary = fragmentos[idx_f]
		var off: Vector3 = fg["off"] as Vector3
		var rad: float = float(fg["r"])
		var alt: float = float(fg["h"])
		var tilt: Vector3 = fg["tilt"] as Vector3
		var ang0: float = float(idx_f) * 1.05
		var p0: Vector3 = off + Vector3(cos(ang0) * rad, 0.0, sin(ang0) * rad)
		var p1: Vector3 = off + Vector3(cos(ang0 + TAU / 3.0) * rad, 0.0, sin(ang0 + TAU / 3.0) * rad)
		var p2: Vector3 = off + Vector3(cos(ang0 + 2.0 * TAU / 3.0) * rad, 0.0, sin(ang0 + 2.0 * TAU / 3.0) * rad)
		var apex: Vector3 = off + Vector3(0.0, alt, 0.0) + tilt

		st.add_vertex(p0); st.add_vertex(p1); st.add_vertex(apex)
		st.add_vertex(p1); st.add_vertex(p2); st.add_vertex(apex)
		st.add_vertex(p2); st.add_vertex(p0); st.add_vertex(apex)

	st.generate_normals()
	return st.commit()


func _crear_material_detalle_suelo_volcan() -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, diffuse_burley;

varying float v_tip_factor;
varying float v_heat_pulse;

void vertex() {
	v_tip_factor = clamp(VERTEX.y / 0.24, 0.0, 1.0);
	float world_x = MODEL_MATRIX[3].x;
	float world_z = MODEL_MATRIX[3].z;
	v_heat_pulse = 0.5 + 0.5 * sin(TIME * 2.8 + world_x * 0.65 + world_z * 0.55);
}

void fragment() {
	vec3 base_col = COLOR.rgb * mix(0.74, 1.12, v_tip_factor);
	float es_brasa = clamp((COLOR.r - COLOR.b) * 1.45 - 0.18, 0.0, 1.0);
	vec3 pulso_termico = vec3(1.0, 0.42, 0.08) * (es_brasa * (0.30 + 0.35 * v_heat_pulse) * (0.45 + 0.55 * v_tip_factor));
	ALBEDO = clamp(base_col, vec3(0.0), vec3(1.0));
	EMISSION = pulso_termico;
	ROUGHNESS = mix(0.92, 0.62, es_brasa);
	METALLIC = 0.08 * (1.0 - es_brasa);
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	return mat


func _obtener_paleta_detalle_suelo_volcan() -> Array[Color]:
	match _ambiente_volcan_actual:
		"Ceniza y Tormenta":
			return [
				Color(0.18, 0.17, 0.17, 1.0),
				Color(0.28, 0.25, 0.23, 1.0),
				Color(0.86, 0.24, 0.06, 1.0),
				Color(0.68, 0.64, 0.58, 1.0),
			]
		"Obsidiana Abisal":
			return [
				Color(0.09, 0.09, 0.16, 1.0),
				Color(0.16, 0.13, 0.24, 1.0),
				Color(0.92, 0.24, 0.34, 1.0),
				Color(0.74, 0.70, 0.78, 1.0),
			]
	return [
		Color(0.13, 0.11, 0.12, 1.0),
		Color(0.22, 0.16, 0.14, 1.0),
		Color(0.96, 0.38, 0.08, 1.0),
		Color(0.78, 0.72, 0.62, 1.0),
	]


func _es_punto_suelo_seco_valido_volcan(pos_xz: Vector2) -> bool:
	if pos_xz.length() < 10.5:
		return false
	if absf(pos_xz.x) > 50.5 or absf(pos_xz.y) > 50.5:
		return false
	if not es_punto_en_roca_seca_volcan(pos_xz, 1.1):
		return false
	return _punto_libre_en_mapa(pos_xz, 0.0, 0.30)


func _poblar_detalle_suelo_volcan_multimesh() -> void:
	if _contenedor_terreno == null or bioma_mapa != "Volcan" or _islas_volcan_transitables.is_empty():
		return

	var cantidad_objetivo: int = 1200
	var max_intentos: int = 16000
	var paleta: Array[Color] = _obtener_paleta_detalle_suelo_volcan()
	var lista_transforms: Array[Transform3D] = []
	var lista_colores: Array[Color] = []

	for intento: int in range(max_intentos):
		if lista_transforms.size() >= cantidad_objetivo:
			break
		var zona: Dictionary = _islas_volcan_transitables[_rng.randi_range(0, _islas_volcan_transitables.size() - 1)]
		var ext: Vector2 = zona.get("radio_o_ext", Vector2(4.0, 4.0)) as Vector2
		if ext.x <= 1.2 or ext.y <= 1.2:
			continue
		var p_xz: Vector2 = _muestrear_punto_en_zona_volcan(zona, 1.15)
		if intento < 12000:
			if not _es_punto_suelo_seco_valido_volcan(p_xz):
				continue
		else:
			if p_xz.length() < 10.5 or absf(p_xz.x) > 50.5 or absf(p_xz.y) > 50.5 or not es_punto_en_roca_seca_volcan(p_xz, 1.1):
				continue
		var yaw: float = _rng.randf_range(0.0, TAU)
		var esc_xz: float = _rng.randf_range(0.75, 1.38)
		var esc_y: float = _rng.randf_range(0.70, 1.40)
		var base_xf: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(esc_xz, esc_y, esc_xz))
		lista_transforms.append(Transform3D(base_xf, Vector3(p_xz.x, 0.0, p_xz.y)))
		var col_base: Color = paleta[_rng.randi_range(0, paleta.size() - 1)]
		var variacion: float = _rng.randf_range(0.92, 1.08)
		lista_colores.append(Color(
			clampf(col_base.r * variacion, 0.0, 1.0),
			clampf(col_base.g * variacion, 0.0, 1.0),
			clampf(col_base.b * variacion, 0.0, 1.0),
			1.0
		))

	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _crear_malla_detalle_suelo_volcan()
	mm.instance_count = lista_transforms.size()
	for idx_m: int in range(lista_transforms.size()):
		mm.set_instance_transform(idx_m, lista_transforms[idx_m])
		mm.set_instance_color(idx_m, lista_colores[idx_m])

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "VolcanoGroundDetailMultiMesh"
	mmi.multimesh = mm
	mmi.material_override = _crear_material_detalle_suelo_volcan()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var muestras_detalle: Array[Vector3] = []
	for idx_s: int in range(lista_transforms.size()):
		muestras_detalle.append(lista_transforms[idx_s].origin)
	mmi.set_meta("detalle_posiciones_muestra", muestras_detalle)
	_contenedor_terreno.add_child(mmi)
