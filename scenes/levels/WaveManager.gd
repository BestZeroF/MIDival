class_name WaveManager
extends Node3D
## Orquestador de las 10 rondas por incursión, límite de 16 enemigos simultáneos, escolta de Jefe y altares (Rondas 2, 5 y 8).

const MAX_ENEMIGOS_SIMULTANEOS: int = 16
const TOTAL_RONDAS_INCURSION: int = 10
const CANTIDAD_SPAWNS_ANILLO: int = 8
const RADIO_ANILLO_SPAWN_M: float = 18.0
const TIEMPO_DESCANSO_ENTRE_RONDAS: float = 4.0
const RONDAS_ALTAR: Array[int] = [2, 5, 8]

const RUTA_ESCENA_ENEMIGO_BASE: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_ESCENA_ALTAR: String = "res://scenes/levels/RaidAltar.tscn"

const SCRIPTS_ESPECIALIZADOS_POR_ID: Dictionary = {
	"gnomos": "res://scenes/enemies/ForestEnemies.gd",
	"goblins": "res://scenes/enemies/ForestEnemies.gd",
	"arboles_vivientes": "res://scenes/enemies/ForestEnemies.gd",
	"brujo": "res://scenes/enemies/ForestEnemies.gd",
	"dragon": "res://scenes/enemies/BossDragon.gd",
	"golemitas_hielo": "res://scenes/enemies/MountainEnemies.gd",
	"enanos": "res://scenes/enemies/MountainEnemies.gd",
	"wendigo": "res://scenes/enemies/MountainEnemies.gd",
	"yeti": "res://scenes/enemies/MountainEnemies.gd",
	"golem_hielo": "res://scenes/enemies/BossIceGolem.gd",
	"cangrejo_magma": "res://scenes/enemies/VolcanoEnemies.gd",
	"esqueletos_reanimados": "res://scenes/enemies/VolcanoEnemies.gd",
	"wyrm_magma": "res://scenes/enemies/VolcanoEnemies.gd",
	"the_reaper": "res://scenes/enemies/VolcanoEnemies.gd",
	"serpiente_esqueletica": "res://scenes/enemies/BossSkeletalSerpent.gd",
	"serpiente_esqueletica_gigante": "res://scenes/enemies/BossSkeletalSerpent.gd",
}

@export_enum("Bosque", "Montanas", "Volcan") var bioma_nivel: String = "Bosque"
@export var puntos_spawn: Array[Node3D] = []
@export var posicion_altar: Vector3 = Vector3.ZERO
@export var iniciar_automaticamente: bool = true
@export var tiempo_maximo_espera_altar: float = 120.0
@export var escenas_enemigos_por_id: Dictionary = {}
@export var scripts_enemigos_por_id: Dictionary = {}
@export var auto_finalizar_en_ronda_10_sin_ui: bool = false

@onready var contenedor_enemigos: Node3D = $EnemiesContainer
@onready var contenedor_spawns: Node3D = $SpawnPointsContainer

var ronda_actual: int = 1
var esperando_decision_jefe: bool = false
var _ronda_en_progreso: bool = false
var _en_descanso: bool = false
var _temporizador_descanso: float = 0.0
var _esperando_altar: bool = false
var _temporizador_espera_altar: float = 0.0

var _cola_pendientes: Array[Dictionary] = []
var _enemigos_vivos: Array[Node] = []
var _altar_instanciado: RaidAltar = null
var _indice_spawn_rotativo: int = 0

var _escena_enemigo_base: PackedScene = null
var _escena_altar: PackedScene = null
var _cache_scripts_enemigos: Dictionary = {}
var _oleada_restaurada_desde_snapshot: bool = false
var _campeones_generados_en_ronda: int = 0
var _ronda_congelada_sin_enemigos_debug: bool = false


func _ready() -> void:
	if ResourceLoader.exists(RUTA_ESCENA_ENEMIGO_BASE):
		var rec_enemigo: Resource = ResourceLoader.load(RUTA_ESCENA_ENEMIGO_BASE)
		if rec_enemigo is PackedScene:
			_escena_enemigo_base = rec_enemigo

	if ResourceLoader.exists(RUTA_ESCENA_ALTAR):
		var rec_altar: Resource = ResourceLoader.load(RUTA_ESCENA_ALTAR)
		if rec_altar is PackedScene:
			_escena_altar = rec_altar

	if GameManager.partida_en_curso and not GameManager.mapa_actual.is_empty():
		bioma_nivel = GameManager.mapa_actual

	_asegurar_puntos_spawn()

	if not SignalBus.enemigo_eliminado.is_connected(_on_enemigo_eliminado):
		SignalBus.enemigo_eliminado.connect(_on_enemigo_eliminado)

	if not SignalBus.decision_post_jefe_tomada.is_connected(_on_decision_post_jefe_tomada):
		SignalBus.decision_post_jefe_tomada.connect(_on_decision_post_jefe_tomada)

	if iniciar_automaticamente:
		var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
		if GameManager.tiene_snapshot_instante_pendiente() and snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
			call_deferred("_restaurar_oleada_diferida_si_pendiente")
		else:
			var ronda_inicial: int = clampi(GameManager.ronda_actual, 1, TOTAL_RONDAS_INCURSION)
			call_deferred("iniciar_ronda", ronda_inicial)


func _restaurar_oleada_diferida_si_pendiente() -> void:
	if _oleada_restaurada_desde_snapshot:
		return
	var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
	if snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
		restaurar_estado_oleada_exacto((snap_oleada_raw as Dictionary).duplicate(true))


func _process(delta: float) -> void:
	if _en_descanso:
		_temporizador_descanso -= delta
		if _temporizador_descanso <= 0.0:
			_en_descanso = false
			_oleada_restaurada_desde_snapshot = false
			iniciar_ronda(ronda_actual + 1)
		return

	if _esperando_altar:
		if _temporizador_espera_altar > 0.0:
			_temporizador_espera_altar -= delta
			if _temporizador_espera_altar <= 0.0:
				_finalizar_espera_altar_y_avanzar()
		return

	if _ronda_en_progreso:
		_verificar_estado_oleada()


func _on_decision_post_jefe_tomada(continuar_rondas: bool) -> void:
	if not esperando_decision_jefe:
		return
	esperando_decision_jefe = false
	if continuar_rondas:
		if GameManager.snapshot_instante_guardado.has("oleada"):
			GameManager.snapshot_instante_guardado.erase("oleada")
		_en_descanso = true
		_temporizador_descanso = 2.0
	else:
		GameManager.finalizar_incursion(true)


func iniciar_ronda(numero_ronda: int) -> void:
	if not GameManager.snapshot_instante_guardado.is_empty() and GameManager.snapshot_instante_guardado.has("oleada"):
		var snap_oleada_raw: Variant = GameManager.snapshot_instante_guardado.get("oleada", {})
		if snap_oleada_raw is Dictionary and not (snap_oleada_raw as Dictionary).is_empty():
			restaurar_estado_oleada_exacto(snap_oleada_raw as Dictionary)
			return

	if _oleada_restaurada_desde_snapshot and numero_ronda == ronda_actual and (_ronda_en_progreso or _en_descanso or _esperando_altar):
		_oleada_restaurada_desde_snapshot = false
		return
	_oleada_restaurada_desde_snapshot = false
	_ronda_congelada_sin_enemigos_debug = false

	for nodo_ant: Node in _enemigos_vivos:
		if nodo_ant != null and is_instance_valid(nodo_ant) and not nodo_ant.is_queued_for_deletion():
			nodo_ant.queue_free()
	_enemigos_vivos.clear()

	ronda_actual = maxi(1, numero_ronda)
	GameManager.ronda_actual = ronda_actual
	esperando_decision_jefe = false

	_en_descanso = false
	_esperando_altar = false
	_campeones_generados_en_ronda = 0
	_limpiar_altar_activo()
	_purgar_enemigos_caidos()

	_cola_pendientes = construir_composicion_ronda(ronda_actual)
	var total_enemigos_ronda: int = _cola_pendientes.size()
	_ronda_en_progreso = true

	SignalBus.ronda_iniciada.emit(ronda_actual, total_enemigos_ronda)
	_rellenar_oleada_hasta_limite()
	_verificar_estado_oleada()


func _es_enemigo_valido_activo(nodo: Node) -> bool:
	if nodo == null or not is_instance_valid(nodo):
		return false
	var cursor: Node = nodo
	while cursor != null:
		if cursor.is_queued_for_deletion():
			return false
		cursor = cursor.get_parent()
	return true


func desaparecer_enemigos_sin_acabar_ronda() -> int:
	_ronda_congelada_sin_enemigos_debug = true
	var eliminados: int = _cola_pendientes.size()
	_cola_pendientes.clear()
	var vistos: Dictionary = {}
	for nodo: Node in _enemigos_vivos:
		if _es_enemigo_valido_activo(nodo):
			vistos[nodo.get_instance_id()] = true
			nodo.queue_free()
			eliminados += 1
	_enemigos_vivos.clear()
	var arbol: SceneTree = get_tree()
	if arbol != null:
		for enem: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if _es_enemigo_valido_activo(enem) and not vistos.has(enem.get_instance_id()):
				vistos[enem.get_instance_id()] = true
				enem.queue_free()
				eliminados += 1
	return eliminados


func calcular_multiplicador_escalado_ronda(num_ronda: int) -> float:
	var base_dif: float = CombatDatabase.obtener_escalado_enemigo(GameManager.dificultad_actual)
	var factor_ronda: float = 1.0 + maxf(0.0, float(num_ronda - 1) * 0.08)
	if num_ronda > 10:
		factor_ronda += pow(float(num_ronda - 10), 1.30) * 0.22
	return base_dif * factor_ronda


func obtener_enemigos_vivos_actuales() -> int:
	_purgar_enemigos_caidos()
	return _enemigos_vivos.size()


func obtener_enemigos_pendientes_cola() -> int:
	return _cola_pendientes.size()


func esta_ronda_en_progreso() -> bool:
	return _ronda_en_progreso


func registrar_enemigo_invocado(nodo_enemigo: Node) -> void:
	if nodo_enemigo == null or not is_instance_valid(nodo_enemigo):
		return
	if _ronda_en_progreso and not _enemigos_vivos.has(nodo_enemigo):
		_enemigos_vivos.append(nodo_enemigo)


# ============================================================================
# PROGRESIÓN ESTRICTA DE LAS 10 RONDAS SEGÚN EL GDD
# ============================================================================

func construir_composicion_ronda(numero_ronda: int) -> Array[Dictionary]:
	if (numero_ronda % TOTAL_RONDAS_INCURSION) == 0:
		return _construir_composicion_ronda_jefe(numero_ronda)
	if numero_ronda > TOTAL_RONDAS_INCURSION:
		return _construir_composicion_ronda_infinita(numero_ronda)

	var cantidad_total: int = 6 + numero_ronda * 2
	var cola: Array[Dictionary] = []

	if numero_ronda <= 3:
		# Rondas 1 a 3: únicamente Categoría 1 / melee básicos del bioma
		var pool_r1_3: Array[Dictionary] = _obtener_pool_basico_melee(bioma_nivel)
		for i: int in range(cantidad_total):
			cola.append(pool_r1_3[i % pool_r1_3.size()].duplicate(true))
		return cola

	if numero_ronda <= 6:
		# Rondas 4 a 6: incorpora Categoría 2 (distancia, sigilo, apoyo/ingenieros) junto con Categoría 1
		var pool_basico: Array[Dictionary] = _obtener_pool_basico_melee(bioma_nivel)
		var pool_cat2: Array[Dictionary] = _obtener_pool_categoria_2(bioma_nivel)
		var cantidad_cat2: int = maxi(3, int(round(float(cantidad_total) * 0.40)))
		var cantidad_cat1: int = maxi(0, cantidad_total - cantidad_cat2)

		for i: int in range(cantidad_cat2):
			cola.append(pool_cat2[i % pool_cat2.size()].duplicate(true))
		for j: int in range(cantidad_cat1):
			cola.append(pool_basico[j % pool_basico.size()].duplicate(true))
		cola.shuffle()
		return cola

	# Rondas 7 a 9: integra unidades pesadas y élites de Categoría 3 junto con Categorías 1 y 2
	var pool_b: Array[Dictionary] = _obtener_pool_basico_melee(bioma_nivel)
	var pool_c2: Array[Dictionary] = _obtener_pool_categoria_2(bioma_nivel)
	var pool_c3: Array[Dictionary] = _obtener_pool_categoria_3(bioma_nivel)

	var cantidad_elites: int = clampi(numero_ronda - 5, 2, 4)
	var cantidad_tacticos: int = maxi(4, int(round(float(cantidad_total - cantidad_elites) * 0.45)))
	var cantidad_enjambre: int = maxi(0, cantidad_total - cantidad_elites - cantidad_tacticos)

	for i_c3: int in range(cantidad_elites):
		cola.append(pool_c3[i_c3 % pool_c3.size()].duplicate(true))
	for i_c2: int in range(cantidad_tacticos):
		cola.append(pool_c2[i_c2 % pool_c2.size()].duplicate(true))
	for i_c1: int in range(cantidad_enjambre):
		cola.append(pool_b[i_c1 % pool_b.size()].duplicate(true))

	cola.shuffle()
	return cola


func _construir_composicion_ronda_jefe(numero_ronda: int) -> Array[Dictionary]:
	var cola: Array[Dictionary] = []
	var ciclo_jefe: int = maxi(1, int(numero_ronda / float(TOTAL_RONDAS_INCURSION)))

	# 1. Jefe de Categoría 4 del bioma (primero en la cola para garantizar su presencia inmediata)
	var id_jefe: String = _obtener_id_jefe_bioma(bioma_nivel)
	cola.append({"id": id_jefe, "rol": "jefe", "ciclo_jefe": ciclo_jefe})

	# 2. Escolta exacta según la dificultad activa + escalado por ciclo adicional
	var escolta: Dictionary = CombatDatabase.obtener_escolta_ronda_10(GameManager.dificultad_actual)
	var num_basicas: int = int(escolta.get("basicas", 3))
	var num_tacticas: int = int(escolta.get("tacticas", 0))
	var num_apoyo: int = int(escolta.get("apoyo", 0))
	var num_pesadas: int = int(escolta.get("pesadas", 0))

	var ciclos_extra: int = ciclo_jefe - 1
	if ciclos_extra > 0:
		num_tacticas += ciclos_extra
		num_pesadas += ciclos_extra
		num_basicas += ciclos_extra * 2

	var id_enjambre_puro: String = _obtener_id_enjambre_cat1(bioma_nivel)
	var pool_tactico: Array[Dictionary] = _obtener_pool_tactico_ronda_10(bioma_nivel)
	var entrada_apoyo: Dictionary = _obtener_unidad_apoyo_bioma(bioma_nivel)
	var pool_pesado: Array[Dictionary] = _obtener_pool_categoria_3(bioma_nivel)

	for i_p: int in range(num_pesadas):
		cola.append(pool_pesado[i_p % pool_pesado.size()].duplicate(true))
	for i_a: int in range(num_apoyo):
		cola.append(entrada_apoyo.duplicate(true))
	for i_t: int in range(num_tacticas):
		cola.append(pool_tactico[i_t % pool_tactico.size()].duplicate(true))
	for _i_b: int in range(num_basicas):
		cola.append({"id": id_enjambre_puro, "rol": "melee"})

	return cola


func _construir_composicion_ronda_10() -> Array[Dictionary]:
	return _construir_composicion_ronda_jefe(10)


func _construir_composicion_ronda_infinita(numero_ronda: int) -> Array[Dictionary]:
	var cola: Array[Dictionary] = []
	var cantidad_total: int = mini(42, 6 + numero_ronda * 2)

	var pool_b: Array[Dictionary] = _obtener_pool_basico_melee(bioma_nivel)
	var pool_c2: Array[Dictionary] = _obtener_pool_categoria_2(bioma_nivel)
	var pool_c3: Array[Dictionary] = _obtener_pool_categoria_3(bioma_nivel)

	var ronda_en_decena: int = numero_ronda % TOTAL_RONDAS_INCURSION
	var cant_elites: int = clampi(2 + int(ronda_en_decena / 2), 2, 8)
	var cant_tacticos: int = maxi(4, int(round(float(cantidad_total - cant_elites) * 0.45)))
	var cant_enjambre: int = maxi(0, cantidad_total - cant_elites - cant_tacticos)

	for i_c3: int in range(cant_elites):
		cola.append(pool_c3[i_c3 % pool_c3.size()].duplicate(true))
	for i_c2: int in range(cant_tacticos):
		cola.append(pool_c2[i_c2 % pool_c2.size()].duplicate(true))
	for i_c1: int in range(cant_enjambre):
		cola.append(pool_b[i_c1 % pool_b.size()].duplicate(true))

	cola.shuffle()
	return cola


func _obtener_pool_basico_melee(bioma: String) -> Array[Dictionary]:
	match bioma:
		"Montanas":
			return [
				{"id": "golemitas_hielo", "rol": "melee"},
				{"id": "enanos", "rol": "melee"},
			]
		"Volcan":
			return [
				{"id": "cangrejo_magma", "rol": "melee"},
				{"id": "esqueletos_reanimados", "rol": "melee"},
			]
		_:
			return [
				{"id": "gnomos", "rol": "melee"},
				{"id": "goblins", "rol": "melee"},
			]


func _obtener_pool_categoria_2(bioma: String) -> Array[Dictionary]:
	match bioma:
		"Montanas":
			return [
				{"id": "enanos", "rol": "tirador"},
				{"id": "enanos", "rol": "ingeniero"},
				{"id": "wendigo", "rol": "sigilo"},
			]
		"Volcan":
			return [
				{"id": "esqueletos_reanimados", "rol": "tirador"},
				{"id": "esqueletos_reanimados", "rol": "ingeniero"},
			]
		_:
			return [
				{"id": "goblins", "rol": "tirador"},
				{"id": "goblins", "rol": "ingeniero"},
				{"id": "brujo", "rol": "apoyo"},
			]


func _obtener_pool_categoria_3(bioma: String) -> Array[Dictionary]:
	match bioma:
		"Montanas":
			return [{"id": "yeti", "rol": "pesado"}]
		"Volcan":
			return [
				{"id": "wyrm_magma", "rol": "pesado"},
				{"id": "the_reaper", "rol": "elite"},
			]
		_:
			return [{"id": "arboles_vivientes", "rol": "pesado"}]


func _obtener_id_enjambre_cat1(bioma: String) -> String:
	match bioma:
		"Montanas":
			return "golemitas_hielo"
		"Volcan":
			return "cangrejo_magma"
		_:
			return "gnomos"


func _obtener_pool_tactico_ronda_10(bioma: String) -> Array[Dictionary]:
	match bioma:
		"Montanas":
			return [
				{"id": "enanos", "rol": "tirador"},
				{"id": "wendigo", "rol": "sigilo"},
			]
		"Volcan":
			return [{"id": "esqueletos_reanimados", "rol": "tirador"}]
		_:
			return [{"id": "goblins", "rol": "tactico"}]


func _obtener_unidad_apoyo_bioma(bioma: String) -> Dictionary:
	match bioma:
		"Montanas":
			return {"id": "enanos", "rol": "ingeniero"}
		"Volcan":
			return {"id": "esqueletos_reanimados", "rol": "ingeniero"}
		_:
			return {"id": "brujo", "rol": "apoyo"}


func _obtener_id_jefe_bioma(bioma: String) -> String:
	match bioma:
		"Montanas":
			return "golem_hielo"
		"Volcan":
			return "serpiente_esqueletica"
		_:
			return "dragon"


# ============================================================================
# INSTANCIACIÓN, CONTROL DE LÍMITE (16) Y FLUJO DE ALTARES
# ============================================================================

func _rellenar_oleada_hasta_limite() -> void:
	_purgar_enemigos_caidos()
	while _enemigos_vivos.size() < MAX_ENEMIGOS_SIMULTANEOS and not _cola_pendientes.is_empty():
		var descriptor: Dictionary = _cola_pendientes.pop_front()
		_instanciar_enemigo_desde_descriptor(descriptor)


func _instanciar_enemigo_desde_descriptor(descriptor: Dictionary) -> void:
	var id_enemigo: String = str(descriptor.get("id", "gnomos"))
	var rol_variante: String = str(descriptor.get("rol", "estandar"))

	var escena_a_usar: PackedScene = _escena_enemigo_base
	var usa_escena_personalizada: bool = false
	if escenas_enemigos_por_id.has(id_enemigo):
		var candidata: Variant = escenas_enemigos_por_id[id_enemigo]
		if candidata is PackedScene:
			escena_a_usar = candidata
			usa_escena_personalizada = true
		elif candidata is String and ResourceLoader.exists(str(candidata)):
			var cargada: Resource = ResourceLoader.load(str(candidata))
			if cargada is PackedScene:
				escena_a_usar = cargada
				usa_escena_personalizada = true

	if escena_a_usar == null:
		push_warning("WaveManager: Escena EnemyBase no disponible para instanciar %s" % id_enemigo)
		return

	var instancia: Node = escena_a_usar.instantiate()
	if not (instancia is Node3D):
		instancia.queue_free()
		return

	if not usa_escena_personalizada:
		var script_especializado: Script = _resolver_script_enemigo(id_enemigo)
		if script_especializado != null:
			instancia.set_script(script_especializado)

	var enemigo_3d: Node3D = instancia
	var stats_enemigo: EnemyStats = CombatDatabase.crear_enemigo_stats(id_enemigo)
	_configurar_variante_en_stats(stats_enemigo, rol_variante)

	var mult_dificultad: float = calcular_multiplicador_escalado_ronda(ronda_actual)
	var pos_spawn: Vector3 = _obtener_siguiente_posicion_spawn()

	if enemigo_3d.has_method("inicializar_con_stats"):
		enemigo_3d.call("inicializar_con_stats", stats_enemigo, mult_dificultad)

	var padre_destino: Node = contenedor_enemigos if contenedor_enemigos != null else self
	padre_destino.add_child(enemigo_3d)

	if enemigo_3d.has_method("establecer_posicion_spawn"):
		enemigo_3d.call("establecer_posicion_spawn", pos_spawn)
	else:
		enemigo_3d.global_position = pos_spawn

	if stats_enemigo.categoria < 4 and enemigo_3d.has_method("promover_a_campeon"):
		var forzar_campeon: bool = bool(descriptor.get("forzar_campeon", false))
		var dif: String = GameManager.dificultad_actual
		var conf: Dictionary = CombatDatabase.CONFIG_CAMPEONES_DIFICULTAD.get(dif, {})
		var max_ronda: int = int(conf.get("max_por_ronda", 1))
		var prob: float = float(conf.get("probabilidad", 0.15))
		var es_ultimo_elite_sin_campeon: bool = (ronda_actual >= 3 and _campeones_generados_en_ronda == 0 and stats_enemigo.categoria == 3 and _cola_pendientes.is_empty())
		if forzar_campeon or ((ronda_actual >= 2 and _campeones_generados_en_ronda < max_ronda and GameManager.rng_progresion.randf() <= prob) or es_ultimo_elite_sin_campeon):
			enemigo_3d.call("promover_a_campeon", dif)
			_campeones_generados_en_ronda += 1
	elif stats_enemigo.categoria == 4 and enemigo_3d.has_method("configurar_ascension_jefe"):
		var ciclo_jefe_desc: int = int(descriptor.get("ciclo_jefe", maxi(1, int(ronda_actual / 10.0))))
		enemigo_3d.call("configurar_ascension_jefe", ciclo_jefe_desc)

	_enemigos_vivos.append(enemigo_3d)


func resolver_ruta_script_enemigo(id_enemigo: String) -> String:
	var id_canonico: String = str(CombatDatabase.ALIASES_ENEMIGOS.get(id_enemigo, id_enemigo))
	if scripts_enemigos_por_id.has(id_enemigo):
		var val_id: Variant = scripts_enemigos_por_id[id_enemigo]
		if val_id is String:
			return str(val_id)
	if scripts_enemigos_por_id.has(id_canonico):
		var val_can: Variant = scripts_enemigos_por_id[id_canonico]
		if val_can is String:
			return str(val_can)
	if SCRIPTS_ESPECIALIZADOS_POR_ID.has(id_enemigo):
		return str(SCRIPTS_ESPECIALIZADOS_POR_ID[id_enemigo])
	if SCRIPTS_ESPECIALIZADOS_POR_ID.has(id_canonico):
		return str(SCRIPTS_ESPECIALIZADOS_POR_ID[id_canonico])
	return "res://scenes/enemies/EnemyBase.gd"


func _resolver_script_enemigo(id_enemigo: String) -> Script:
	if scripts_enemigos_por_id.has(id_enemigo):
		var override_raw: Variant = scripts_enemigos_por_id[id_enemigo]
		if override_raw is Script:
			return override_raw

	var ruta_script: String = resolver_ruta_script_enemigo(id_enemigo)
	if ruta_script.is_empty() or ruta_script == "res://scenes/enemies/EnemyBase.gd":
		return null

	if _cache_scripts_enemigos.has(ruta_script):
		var cacheado: Variant = _cache_scripts_enemigos[ruta_script]
		if cacheado is Script:
			return cacheado

	if ResourceLoader.exists(ruta_script):
		var recurso_script: Resource = ResourceLoader.load(ruta_script)
		if recurso_script is Script:
			_cache_scripts_enemigos[ruta_script] = recurso_script
			return recurso_script
	return null


func _configurar_variante_en_stats(stats_enemigo: EnemyStats, rol_variante: String) -> void:
	if stats_enemigo == null:
		return
	stats_enemigo.rol = rol_variante
	stats_enemigo.parametros_especiales["variante_rol"] = rol_variante
	stats_enemigo.parametros_especiales["rol"] = rol_variante
	match rol_variante:
		"melee":
			stats_enemigo.parametros_especiales["usa_proyectiles"] = false
			stats_enemigo.parametros_especiales["coloca_mina"] = false
		"tirador":
			stats_enemigo.parametros_especiales["usa_proyectiles"] = true
		"ingeniero", "apoyo":
			stats_enemigo.parametros_especiales["otorga_resistencia_aliados"] = true


func _obtener_siguiente_posicion_spawn() -> Vector3:
	var centro: Vector3 = global_position if is_inside_tree() else position
	var jugador: Node = null
	if is_inside_tree():
		jugador = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if jugador is Node3D and is_instance_valid(jugador):
		centro = (jugador as Node3D).global_position
	elif not puntos_spawn.is_empty():
		_asegurar_puntos_spawn()
		if not puntos_spawn.is_empty():
			var marcador: Node3D = puntos_spawn[_indice_spawn_rotativo % puntos_spawn.size()]
			_indice_spawn_rotativo += 1
			if marcador != null and is_instance_valid(marcador):
				centro = marcador.global_position if marcador.is_inside_tree() else marcador.position

	if bioma_nivel == "Volcan":
		var builder_volcan: Node = null
		var padre_nivel: Node = get_parent()
		if padre_nivel != null:
			builder_volcan = padre_nivel.get_node_or_null("ProceduralMapBuilder")
			if builder_volcan == null:
				builder_volcan = padre_nivel.find_child("ProceduralMapBuilder", true, false)
		if builder_volcan == null and is_inside_tree():
			var escena_act: Node = get_tree().current_scene
			if escena_act != null:
				builder_volcan = escena_act.find_child("ProceduralMapBuilder", true, false)
		if builder_volcan != null and is_instance_valid(builder_volcan) and builder_volcan.has_method("obtener_punto_spawn_en_isla_cercana"):
			var pos_seca_v: Variant = builder_volcan.call("obtener_punto_spawn_en_isla_cercana", centro, 15.0, 27.0)
			if pos_seca_v is Vector3:
				var spawn_seco: Vector3 = pos_seca_v as Vector3
				spawn_seco.y = 0.2
				return spawn_seco

	var angulo: float = randf() * TAU
	var dist: float = randf_range(16.0, 26.0)
	var spawn_pos: Vector3 = centro + Vector3(cos(angulo) * dist, 0.0, sin(angulo) * dist)
	spawn_pos.x = clampf(spawn_pos.x, -48.0, 48.0)
	spawn_pos.z = clampf(spawn_pos.z, -48.0, 48.0)
	spawn_pos.y = 0.2
	return spawn_pos


func _asegurar_puntos_spawn() -> void:
	var validos: Array[Node3D] = []
	for nodo: Node3D in puntos_spawn:
		if nodo != null and is_instance_valid(nodo):
			validos.append(nodo)
	puntos_spawn = validos

	if not puntos_spawn.is_empty():
		return

	var padre_spawns: Node3D = contenedor_spawns if contenedor_spawns != null else self
	for i: int in range(CANTIDAD_SPAWNS_ANILLO):
		var angulo: float = (TAU * float(i)) / float(CANTIDAD_SPAWNS_ANILLO)
		var marcador: Marker3D = Marker3D.new()
		marcador.name = "AutoSpawnPoint_%02d" % i
		padre_spawns.add_child(marcador)
		marcador.global_position = global_position + Vector3(
			cos(angulo) * RADIO_ANILLO_SPAWN_M,
			0.2,
			sin(angulo) * RADIO_ANILLO_SPAWN_M
		)
		puntos_spawn.append(marcador)


func _on_enemigo_eliminado(_stats: EnemyStats, _en_aire: bool, _posicion: Vector3) -> void:
	if not _ronda_en_progreso:
		return
	_rellenar_oleada_hasta_limite()
	_verificar_estado_oleada()


func _verificar_estado_oleada() -> void:
	if not _ronda_en_progreso or _ronda_congelada_sin_enemigos_debug:
		return

	_purgar_enemigos_caidos()
	if _enemigos_vivos.is_empty() and not _cola_pendientes.is_empty():
		_rellenar_oleada_hasta_limite()

	if _enemigos_vivos.is_empty() and _cola_pendientes.is_empty():
		if _ronda_congelada_sin_enemigos_debug:
			return
		_completar_ronda_actual()


func _purgar_enemigos_caidos() -> void:
	var restantes: Array[Node] = []
	for nodo: Node in _enemigos_vivos:
		if nodo == null or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		restantes.append(nodo)
	_enemigos_vivos = restantes


func _completar_ronda_actual() -> void:
	_ronda_en_progreso = false
	_oleada_restaurada_desde_snapshot = false
	_limpiar_estructuras_temporales_ronda()
	SignalBus.ronda_completada.emit(ronda_actual)

	# Cada 10 rondas (10, 20, 30...) se supera al Jefe de ciclo y se pregunta al jugador si continúa o termina
	if (ronda_actual % TOTAL_RONDAS_INCURSION) == 0:
		var ciclo_jefe: int = maxi(1, int(ronda_actual / float(TOTAL_RONDAS_INCURSION)))
		var resumen_jefe: Dictionary = GameManager.registrar_jefe_ciclo_superado(ronda_actual)
		var hay_pantalla_decision: bool = false
		if get_tree() != null:
			hay_pantalla_decision = not get_tree().get_nodes_in_group(UIKit.GRUPO_PANTALLA_FINAL).is_empty()

		if hay_pantalla_decision and not auto_finalizar_en_ronda_10_sin_ui:
			esperando_decision_jefe = true
			SignalBus.jefe_ronda_superada.emit(ronda_actual, ciclo_jefe, resumen_jefe)
			return
		else:
			GameManager.finalizar_incursion(true)
			return

	# Los altares místicos aparecen en las rondas 2, 5 y 8 de cada bloque de 10 rondas (2, 5, 8, 12, 15, 18...)
	var ronda_en_decena: int = ronda_actual % TOTAL_RONDAS_INCURSION
	if RONDAS_ALTAR.has(ronda_en_decena):
		_desplegar_altar_incursion()
	else:
		_en_descanso = true
		_temporizador_descanso = TIEMPO_DESCANSO_ENTRE_RONDAS


func _limpiar_estructuras_temporales_ronda() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	for estructura: Node in arbol.get_nodes_in_group(&"dwarf_mines"):
		if estructura != null and is_instance_valid(estructura) and not estructura.is_queued_for_deletion():
			estructura.queue_free()
	for pila: Node in arbol.get_nodes_in_group(&"bone_piles"):
		if pila != null and is_instance_valid(pila) and not pila.is_queued_for_deletion():
			pila.queue_free()
	for choza: Node in arbol.get_nodes_in_group(&"goblin_huts"):
		if choza != null and is_instance_valid(choza) and not choza.is_queued_for_deletion():
			choza.queue_free()


func _desplegar_altar_incursion() -> void:
	_limpiar_altar_activo()
	_esperando_altar = true
	_temporizador_espera_altar = tiempo_maximo_espera_altar

	if _escena_altar != null:
		var instancia: Node = _escena_altar.instantiate()
		if instancia is RaidAltar:
			var altar: RaidAltar = instancia
			altar.ronda_origen = ronda_actual
			add_child(altar)
			altar.global_position = posicion_altar
			altar.recompensa_reclamada.connect(_on_altar_recompensa_reclamada)
			_altar_instanciado = altar

	SignalBus.altar_incursion_activado.emit(ronda_actual)


func _on_altar_recompensa_reclamada(_opcion: Dictionary) -> void:
	if not _esperando_altar:
		return
	_finalizar_espera_altar_y_avanzar()


func _finalizar_espera_altar_y_avanzar() -> void:
	_esperando_altar = false
	_temporizador_espera_altar = 0.0
	_oleada_restaurada_desde_snapshot = false
	_limpiar_altar_activo()
	call_deferred("iniciar_ronda", ronda_actual + 1)


func _limpiar_altar_activo() -> void:
	if _altar_instanciado != null and is_instance_valid(_altar_instanciado):
		if not _altar_instanciado.is_queued_for_deletion():
			_altar_instanciado.queue_free()
	_altar_instanciado = null


func exportar_estado_oleada_exacto() -> Dictionary:
	_purgar_enemigos_caidos()
	var cola_copia: Array[Dictionary] = []
	for item: Dictionary in _cola_pendientes:
		cola_copia.append(item.duplicate(true))

	var lista_enemigos: Array[Dictionary] = []
	for nodo: Node in _enemigos_vivos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		var enem: Node3D = nodo as Node3D
		var id_e: String = str(enem.get("enemy_id")) if enem.get("enemy_id") != null else "gnomos"
		var rol_e: String = "melee"
		var st_raw: Variant = enem.get("stats")
		if st_raw is EnemyStats:
			var st_e: EnemyStats = st_raw as EnemyStats
			rol_e = str(st_e.parametros_especiales.get("variante_rol", st_e.rol))
		var s_act: float = float(enem.get("salud_actual")) if enem.get("salud_actual") != null else 30.0
		var s_max: float = float(enem.get("salud_maxima")) if enem.get("salud_maxima") != null else 30.0
		var t_stun: float = float(enem.get("tiempo_stun_restante")) if enem.get("tiempo_stun_restante") != null else 0.0
		var pos_e: Vector3 = enem.global_position
		lista_enemigos.append({
			"id": id_e,
			"rol": rol_e,
			"pos": [pos_e.x, pos_e.y, pos_e.z],
			"rot_y": enem.rotation.y,
			"salud_actual": s_act,
			"salud_maxima": s_max,
			"tiempo_stun": t_stun,
		})

	var lista_estructuras: Array[Dictionary] = []
	var arbol: SceneTree = get_tree()
	if arbol != null:
		var grupos_estructuras: Array[StringName] = [&"goblin_huts", &"dwarf_mines", &"bone_piles"]
		for grp: StringName in grupos_estructuras:
			for n_est: Node in arbol.get_nodes_in_group(grp):
				if n_est is Node3D and is_instance_valid(n_est) and not n_est.is_queued_for_deletion():
					var est_3d: Node3D = n_est as Node3D
					var p_est: Vector3 = est_3d.global_position
					var s_est: float = float(est_3d.get("salud_actual")) if est_3d.get("salud_actual") != null else 35.0
					var sm_est: float = float(est_3d.get("salud_maxima")) if est_3d.get("salud_maxima") != null else 35.0
					lista_estructuras.append({
						"grupo": String(grp),
						"pos": [p_est.x, p_est.y, p_est.z],
						"salud_actual": s_est,
						"salud_maxima": sm_est,
					})

	return {
		"ronda_actual": ronda_actual,
		"ronda_en_progreso": _ronda_en_progreso,
		"en_descanso": _en_descanso,
		"temporizador_descanso": _temporizador_descanso,
		"esperando_altar": _esperando_altar,
		"temporizador_espera_altar": _temporizador_espera_altar,
		"cola_pendientes": cola_copia,
		"enemigos_vivos": lista_enemigos,
		"estructuras_vivas": lista_estructuras,
	}


func restaurar_estado_oleada_exacto(estado: Dictionary) -> void:
	if estado.is_empty():
		return

	_oleada_restaurada_desde_snapshot = true
	_limpiar_altar_activo()

	for existente: Node in _enemigos_vivos:
		if existente != null and is_instance_valid(existente) and not existente.is_queued_for_deletion():
			existente.queue_free()
	_enemigos_vivos.clear()

	if contenedor_enemigos != null:
		for hijo_e: Node in contenedor_enemigos.get_children():
			if hijo_e != null and is_instance_valid(hijo_e) and not hijo_e.is_queued_for_deletion():
				hijo_e.queue_free()

	ronda_actual = clampi(int(estado.get("ronda_actual", GameManager.ronda_actual)), 1, TOTAL_RONDAS_INCURSION)
	GameManager.ronda_actual = ronda_actual
	_ronda_en_progreso = bool(estado.get("ronda_en_progreso", true))
	_en_descanso = bool(estado.get("en_descanso", false))
	_temporizador_descanso = maxf(0.0, float(estado.get("temporizador_descanso", 0.0)))
	_esperando_altar = bool(estado.get("esperando_altar", false))
	_temporizador_espera_altar = maxf(0.0, float(estado.get("temporizador_espera_altar", tiempo_maximo_espera_altar)))

	_cola_pendientes.clear()
	var cola_raw: Variant = estado.get("cola_pendientes", [])
	if cola_raw is Array:
		for item_raw: Variant in (cola_raw as Array):
			if item_raw is Dictionary:
				_cola_pendientes.append((item_raw as Dictionary).duplicate(true))

	var vivos_raw: Variant = estado.get("enemigos_vivos", [])
	if vivos_raw is Array:
		for v_raw: Variant in (vivos_raw as Array):
			if not (v_raw is Dictionary):
				continue
			var d_vivo: Dictionary = v_raw
			var count_previo: int = _enemigos_vivos.size()
			_instanciar_enemigo_desde_descriptor({
				"id": str(d_vivo.get("id", "gnomos")),
				"rol": str(d_vivo.get("rol", "melee")),
			})
			if _enemigos_vivos.size() > count_previo:
				var inst_e: Node = _enemigos_vivos[_enemigos_vivos.size() - 1]
				if inst_e is Node3D and is_instance_valid(inst_e):
					var e3d: Node3D = inst_e as Node3D
					var pos_arr: Variant = d_vivo.get("pos", [])
					if pos_arr is Array and (pos_arr as Array).size() >= 3:
						var p_arr: Array = pos_arr
						var pos_restaurada: Vector3 = Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
						if e3d.has_method("establecer_posicion_spawn"):
							e3d.call("establecer_posicion_spawn", pos_restaurada)
						e3d.global_position = pos_restaurada
					if d_vivo.has("rot_y"):
						e3d.rotation.y = float(d_vivo.get("rot_y", 0.0))
					if d_vivo.has("salud_maxima"):
						e3d.set("salud_maxima", maxf(1.0, float(d_vivo.get("salud_maxima", 30.0))))
					if d_vivo.has("salud_actual"):
						e3d.set("salud_actual", maxf(0.1, float(d_vivo.get("salud_actual", 30.0))))
					if d_vivo.has("tiempo_stun"):
						e3d.set("tiempo_stun_restante", maxf(0.0, float(d_vivo.get("tiempo_stun", 0.0))))
					var st_inst: Variant = e3d.get("stats")
					if st_inst is EnemyStats and (st_inst as EnemyStats).categoria == 4:
						SignalBus.jefe_salud_cambiada.emit(float(e3d.get("salud_actual")), float(e3d.get("salud_maxima")))

	if _esperando_altar:
		_ronda_en_progreso = false
		_desplegar_altar_incursion()
		if _temporizador_espera_altar > 0.0:
			_temporizador_espera_altar = maxf(0.1, float(estado.get("temporizador_espera_altar", tiempo_maximo_espera_altar)))
	elif _en_descanso:
		_ronda_en_progreso = false
	else:
		_ronda_en_progreso = true
		SignalBus.ronda_iniciada.emit(ronda_actual, _enemigos_vivos.size() + _cola_pendientes.size())

	if GameManager.snapshot_instante_guardado.has("oleada"):
		GameManager.snapshot_instante_guardado.erase("oleada")
	if not GameManager.snapshot_instante_guardado.has("jugador"):
		GameManager.snapshot_instante_guardado["activo"] = false
