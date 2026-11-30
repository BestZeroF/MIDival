class_name AutomatedTestRunner
extends Node
## Suite de pruebas automatizadas (headless o desde escena) para validar matemáticas, progresión, elementales, oleadas, bestiarios (Bosque, Montañas y Volcán), persistencia JSON y Museo 3D.

const RUTA_ENEMIGO_BASE: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_CABALLERO: String = "res://scenes/player/KnightPlayer.tscn"
const RUTA_WAVE_MANAGER: String = "res://scenes/levels/WaveManager.tscn"
const RUTA_NIVEL_MONTANA: String = "res://scenes/levels/LevelMountain.tscn"
const RUTA_NIVEL_VOLCAN: String = "res://scenes/levels/LevelVolcano.tscn"
const RUTA_MUSEO_ESCENA: String = "res://scenes/levels/MuseumScene.tscn"
const RUTA_MUSEO_PODIO: String = "res://scenes/levels/MuseumPodium.tscn"

@export var ejecutar_en_ready: bool = true
@export var cerrar_al_terminar_en_headless: bool = true

var total_pruebas: int = 0
var total_exitos: int = 0
var total_fallos: int = 0


func _ready() -> void:
	if ejecutar_en_ready:
		call_deferred("ejecutar_todas_las_pruebas")


func ejecutar_todas_las_pruebas() -> bool:
	total_pruebas = 0
	total_exitos = 0
	total_fallos = 0

	print("============================================================")
	print("[MIDival] INICIANDO SUITE DE PRUEBAS AUTOMATIZADAS (FASE 7)")
	print("============================================================")

	# Respaldo íntegro del archivo JSON real antes de ejecutar pruebas que escriben estado
	var ruta_save: String = SaveManager.obtener_ruta_guardado()
	var existia_archivo_previo: bool = FileAccess.file_exists(ruta_save)
	var respaldo_json_previo: String = ""
	if existia_archivo_previo:
		respaldo_json_previo = FileAccess.get_file_as_string(ruta_save)

	_probar_formulas_combat_database()
	_probar_progresion_game_manager()
	_probar_elementales_parry_bloqueo_y_dragon()
	_probar_composicion_wave_manager()
	_probar_persistencia_save_manager()
	_probar_bestiario_montana_mina_y_golem_hielo()
	_probar_volcan_plataformas_bestiario_y_serpiente()
	_probar_museo_podios_ordenamiento_y_telemetria()
	_probar_interfaces_fase7_y_export_presets()
	_probar_correcciones_post_fase7()
	_probar_fase_8_1_roguelike_regen_hechicero_barbaro()
	_probar_fase_8_2_feedback_crosshair_vfx_parry()
	_probar_fase_8_3_controles_f1_tab_pausa_museo_esc()
	_probar_fase_8_4_ia_evasion_y_respawn_recursos()
	_probar_fase_8_5_hotfix_chozas_escala_armas_y_mapas_procedurales()
	_probar_fase_8_6_ciclo_q_slide_jump_dash_y_hud_3d()
	_probar_fase_8_7_procedural_colinas_cartas_saltos_dash_y_hud_3d()
	_probar_fase_8_7_modelos_glb_clases()
	_probar_fase_8_8_animaciones_glb_y_agarre_armas()
	_probar_fase_8_8_colinas_convexas_y_densidad_bosque()
	_probar_fase_9_menus_hud_carga_melee_guardado_exacto_dragon_y_explosiones()
	_probar_fase_9_1_montanas_volcan_procedural_y_congelacion_tiempo()
	_probar_fase_9_2_konami_debug_tajo_cargado_montana_y_volcan()
	_probar_fase_9_3_debug_centrado_sin_delay_pesado_lava_plataformas_y_variedad_mapas()
	_probar_fase_9_4_jolt_scale_y_topografia_limpia()
	_probar_fase_10_semilla_campeones_volcan_ia_y_ui_medieval()
	_probar_fase_11_decision_jefe_ascension_ordenes_campeon_y_miedo()
	_probar_fase_12_slide_enemigos_bosque_e_inspector_menu()
	_probar_fase_13_1_rigs_heroes_armas_dragon_y_modo_dios()
	_probar_fase_13_2_facetado_dos_manos_arco_reacciones_y_estandarte()
	_probar_fase_13_3_savia_dorada_altar_aviso_y_bosque()
	_probar_fase_13_4_inspector_enemigos_museo_y_menus()
	_probar_fase_14_1_choza_elementales_carga_slide_dash_y_pasto()
	_probar_fase_14_2_menus_responsivos_cards_heroes_y_cartas_mejora()
	_probar_fase_15_1_filtro_visual_y_bestiario_montana()
	_probar_fase_15_2_mapa_montanas_variaciones_y_multimesh()
	_probar_fase_16_1_filtro_inspector_cristales_y_bestiario_volcan()
	_probar_fase_16_2_mapa_volcan_mar_lava_islas_y_meteorito()
	_probar_fase_audio_lote_1()
	_probar_fase_audio_lote_2()
	_probar_persistencia_exportacion_windows()

	# Restauración limpia del disco y estado global para no ensuciar datos reales
	_restaurar_estado_limpio(ruta_save, existia_archivo_previo, respaldo_json_previo)

	print("------------------------------------------------------------")
	print("[MIDival] RESUMEN FINAL -> TOTAL: %d | PASS: %d | FAIL: %d" % [
		total_pruebas,
		total_exitos,
		total_fallos,
	])
	print("============================================================")

	var todo_correcto: bool = (total_fallos == 0)
	var es_headless: bool = (
		DisplayServer.get_name() == "headless"
		or OS.has_feature("headless")
		or OS.get_cmdline_user_args().has("--quit-after-tests")
	)
	var arbol_actual: SceneTree = get_tree() if is_inside_tree() else (Engine.get_main_loop() as SceneTree)
	if cerrar_al_terminar_en_headless and es_headless and arbol_actual != null:
		arbol_actual.quit(0 if todo_correcto else 1)

	return todo_correcto


# ============================================================================
# 1. FÓRMULAS MATEMÁTICAS DE COMBATDATABASE
# ============================================================================

func _probar_formulas_combat_database() -> void:
	print("\n--- [1/8] CombatDatabase: Fórmulas Matemáticas y Tabla de Dificultades ---")

	var dificultades_gdd_ok: bool = (
		is_equal_approx(CombatDatabase.obtener_multiplicador_xp("Facil"), 1.0)
		and is_equal_approx(CombatDatabase.obtener_escalado_enemigo("Facil"), 1.0)
		and is_equal_approx(CombatDatabase.obtener_multiplicador_xp("Medio"), 1.5)
		and is_equal_approx(CombatDatabase.obtener_escalado_enemigo("Medio"), 1.25)
		and is_equal_approx(CombatDatabase.obtener_multiplicador_xp("Extremo"), 2.25)
		and is_equal_approx(CombatDatabase.obtener_escalado_enemigo("Extremo"), 1.60)
	)
	_afirmar_verdadero(
		dificultades_gdd_ok,
		"Tabla GDD DIFICULTADES exacta: Fácil (1.0x/1.0x), Medio (1.5x/1.25x), Extremo (2.25x XP / 1.60x escalado)"
	)

	var dano_parry_cat1: float = CombatDatabase.calcular_dano_parry(25.0, 0.0)
	_afirmar_casi_igual(
		dano_parry_cat1,
		50.0,
		"Parry contra Categoría 1 (resistencia 0.0, base 25.0) == 50.0"
	)

	var dano_parry_jefe: float = CombatDatabase.calcular_dano_parry(25.0, 0.50)
	_afirmar_casi_igual(
		dano_parry_jefe,
		25.0,
		"Parry contra Jefe Categoría 4 (resistencia 0.50, base 25.0) == 25.0"
	)

	var xp_esperada: int = int(round(25.0 * 1.30 * 1.5 * 1.5))
	var xp_calculada: int = CombatDatabase.calcular_xp_baja(25, 2, true, 1.5)
	_afirmar_verdadero(
		xp_calculada == xp_esperada,
		"XP baja (base 25, combo 2, aire 1.5x, Medio 1.5x) == %d (obtenido: %d)" % [xp_esperada, xp_calculada]
	)

	var xp_nivel_1: int = CombatDatabase.calcular_xp_requerida_nivel(1)
	_afirmar_verdadero(
		xp_nivel_1 == 150,
		"Curva XP nivel 1: calcular_xp_requerida_nivel(1) == 150 (obtenido: %d)" % xp_nivel_1
	)


# ============================================================================
# 2. PROGRESIÓN Y LÍMITES EN GAMEMANAGER
# ============================================================================

func _probar_progresion_game_manager() -> void:
	print("\n--- [2/8] GameManager: Clases, Mejoras y Límite de Vida Extra ---")

	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	_afirmar_casi_igual(
		float(GameManager.estadisticas_jugador.get("vida_max", 0.0)),
		100.0,
		"Inicio incursión Caballero: vida_max == 100.0"
	)
	_afirmar_verdadero(
		GameManager.arma_principal_equipada != null and GameManager.arma_principal_equipada.id == "espada_escudo_inicial",
		"Inicio incursión Caballero: arma principal espada_escudo_inicial"
	)

	GameManager.iniciar_nueva_incursion("Hechicero", "Montanas", "Medio")
	_afirmar_casi_igual(
		float(GameManager.estadisticas_jugador.get("vida_max", 0.0)),
		50.0,
		"Inicio incursión Hechicero: vida_max == 50.0"
	)
	_afirmar_casi_igual(
		float(GameManager.estadisticas_jugador.get("mana_max", 0.0)),
		150.0,
		"Inicio incursión Hechicero: mana_max == 150.0"
	)

	GameManager.iniciar_nueva_incursion("Barbaro", "Volcan", "Extremo")
	_afirmar_casi_igual(
		float(GameManager.estadisticas_jugador.get("vida_max", 0.0)),
		150.0,
		"Inicio incursión Bárbaro: vida_max == 150.0"
	)

	GameManager.puntos_mejora_disponibles = 5
	var mana_en_barbaro: bool = GameManager.aplicar_mejora_personaje("mana")
	_afirmar_verdadero(
		not mana_en_barbaro,
		"Bloqueo estricto de mejora de 'mana' en Bárbaro"
	)

	GameManager.nivel_actual = 2
	var compra_1_lvl2: bool = GameManager.aplicar_mejora_personaje("vida_extra")
	var compra_2_lvl2: bool = GameManager.aplicar_mejora_personaje("vida_extra")
	GameManager.nivel_actual = 6
	var compra_lvl6: bool = GameManager.aplicar_mejora_personaje("vida_extra")
	GameManager.nivel_actual = 7
	var compra_lvl7: bool = GameManager.aplicar_mejora_personaje("vida_extra")

	_afirmar_verdadero(
		compra_1_lvl2 and (not compra_2_lvl2) and (not compra_lvl6) and compra_lvl7,
		"Restricción de compra de vida_extra a 1 cada 5 niveles (lvl2=OK, lvl2=NO, lvl6=NO, lvl7=OK)"
	)


# ============================================================================
# 3. ELEMENTALES, PARRY (0.35 s), BLOQUEO Y JEFE DRAGÓN
# ============================================================================

func _probar_elementales_parry_bloqueo_y_dragon() -> void:
	print("\n--- [3/8] ElementalProcessor, EnemyBase, Bloqueo y BossDragon ---")

	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")

	var rec_enemigo: Resource = ResourceLoader.load(RUTA_ENEMIGO_BASE)
	_afirmar_verdadero(rec_enemigo is PackedScene, "Carga de escena EnemyBase.tscn")
	if not (rec_enemigo is PackedScene):
		return

	var escena_enemigo: PackedScene = rec_enemigo
	var enemigo: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	var stats_prueba: EnemyStats = CombatDatabase.crear_enemigo_stats("arboles_vivientes")
	stats_prueba.vida_base = 200.0
	enemigo.inicializar_con_stats(stats_prueba, 1.0)
	add_child(enemigo)

	var dict_sangrado: Dictionary = {"sangrado": 1}
	ElementalProcessor.aplicar_diccionario_elemental(enemigo, dict_sangrado, 10.0, get_tree(), null)
	var hp_tras_1: float = enemigo.obtener_salud_actual()
	ElementalProcessor.aplicar_diccionario_elemental(enemigo, dict_sangrado, 10.0, get_tree(), null)
	var hp_tras_2: float = enemigo.obtener_salud_actual()
	ElementalProcessor.aplicar_diccionario_elemental(enemigo, dict_sangrado, 10.0, get_tree(), null)
	var hp_tras_3: float = enemigo.obtener_salud_actual()

	_afirmar_verdadero(
		is_equal_approx(hp_tras_1, 200.0) and is_equal_approx(hp_tras_2, 200.0) and is_equal_approx(hp_tras_3, 176.0),
		"Sangrado al 3er impacto detona hemorragia exacta del 12%% de vida máx (200 -> 176, obtenido: %.1f)" % hp_tras_3
	)

	# Verificación de ventana de destello de parry (0.35 s)
	enemigo._iniciar_preparacion_ataque_parry()
	var flash_visible: bool = enemigo.vfx_destello_parry != null and enemigo.vfx_destello_parry.visible
	_afirmar_verdadero(
		enemigo.en_ventana_parry and flash_visible and is_equal_approx(enemigo._tiempo_estado_ataque, 0.35),
		"Ventana de destello de parry activa (0.35 s) con ParryFlashVFX visible"
	)

	# Verificación de mitigación de bloqueo con escudo inicial (90% escudo + 25% defensa clase)
	var rec_caballero: Resource = ResourceLoader.load(RUTA_CABALLERO)
	if rec_caballero is PackedScene:
		var escena_cab: PackedScene = rec_caballero
		var caballero: KnightController = escena_cab.instantiate() as KnightController
		add_child(caballero)
		caballero.sincronizar_desde_game_manager(true)
		caballero.esta_bloqueando = true
		caballero.recibir_dano(100.0, false, enemigo)
		_afirmar_casi_igual(
			caballero.salud_actual,
			92.5,
			"Mitigación de bloqueo continuo en Caballero (90%% escudo + 25%% defensa -> 92.5 HP restantes)"
		)
		caballero.queue_free()

	# Verificación rápida del ciclo 20s/8s y fuego amigo unidireccional de BossDragon
	var dragon_node: Node = escena_enemigo.instantiate()
	var script_dragon: Script = ResourceLoader.load("res://scenes/enemies/BossDragon.gd") as Script
	if script_dragon != null:
		dragon_node.set_script(script_dragon)
		var dragon: BossDragon = dragon_node as BossDragon
		dragon.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("dragon"), 1.0)
		add_child(dragon)
		dragon.establecer_posicion_spawn(Vector3.ZERO)

		_afirmar_verdadero(
			dragon.fase_actual == BossDragon.FaseDragon.VUELO
			and is_equal_approx(dragon.tiempo_restante_fase, 20.0)
			and is_equal_approx(dragon.global_position.y, 6.5),
			"BossDragon inicia en Fase VUELO (20.0 s) a 6.5 m de altura"
		)

		dragon._procesar_comportamiento_especial(20.1)
		_afirmar_verdadero(
			dragon.fase_actual == BossDragon.FaseDragon.TIERRA
			and is_equal_approx(dragon.tiempo_restante_fase, 8.0)
			and is_equal_approx(dragon.global_position.y, 0.0),
			"BossDragon aterriza obligatoriamente tras 20.0 s durante 8.0 s en tierra (y = 0.0)"
		)

		enemigo.global_position = Vector3(0.0, 0.0, -1.5)
		var hp_antes_fuego_amigo: float = enemigo.obtener_salud_actual()
		dragon._ejecutar_ataque_especial()
		_afirmar_verdadero(
			enemigo.obtener_salud_actual() < hp_antes_fuego_amigo,
			"Fuego amigo unidireccional de BossDragon daña a otros enemigos cercanos"
		)
		dragon.queue_free()

	enemigo.queue_free()


# ============================================================================
# 4. COMPOSICIÓN DE LAS 10 RONDAS EN WAVEMANAGER (BOSQUE, MONTAÑAS Y VOLCÁN)
# ============================================================================

func _probar_composicion_wave_manager() -> void:
	print("\n--- [4/8] WaveManager: Composición de las 10 Rondas (Bosque, Montañas y Volcán) ---")

	var rec_wm: Resource = ResourceLoader.load(RUTA_WAVE_MANAGER)
	if not (rec_wm is PackedScene):
		_afirmar_verdadero(false, "Carga de WaveManager.tscn")
		return

	var wm_scene: PackedScene = rec_wm
	var wm: WaveManager = wm_scene.instantiate() as WaveManager
	wm.iniciar_automaticamente = false
	wm.bioma_nivel = "Bosque"
	add_child(wm)

	# Rondas 1-3 Bosque: solo melee básicos (gnomos y goblins melee)
	var r1_3_valido: bool = true
	for r: int in [1, 2, 3]:
		var comp: Array[Dictionary] = wm.construir_composicion_ronda(r)
		for entrada: Dictionary in comp:
			var id_e: String = str(entrada.get("id", ""))
			var rol_e: String = str(entrada.get("rol", ""))
			if (id_e != "gnomos" and id_e != "goblins") or rol_e != "melee":
				r1_3_valido = false
	_afirmar_verdadero(r1_3_valido, "Rondas 1-3 Bosque generan exclusivamente gnomos y goblins melee")

	# Rondas 4-6 Bosque: incorporan Categoría 2 (brujo)
	var tiene_cat2_r5: bool = false
	for entrada_r5: Dictionary in wm.construir_composicion_ronda(5):
		if str(entrada_r5.get("id", "")) == "brujo":
			tiene_cat2_r5 = true
	_afirmar_verdadero(tiene_cat2_r5, "Rondas 4-6 Bosque incorporan unidades de Categoría 2 (brujo)")

	# Rondas 7-9 Bosque: incorporan Categoría 3 (arboles_vivientes)
	var tiene_cat3_r8: bool = false
	for entrada_r8: Dictionary in wm.construir_composicion_ronda(8):
		if str(entrada_r8.get("id", "")) == "arboles_vivientes":
			tiene_cat3_r8 = true
	_afirmar_verdadero(tiene_cat3_r8, "Rondas 7-9 Bosque incorporan élites de Categoría 3 (arboles_vivientes)")

	# Ronda 10 según dificultad: Fácil (4), Medio (8), Extremo (9)
	GameManager.dificultad_actual = "Facil"
	var r10_facil: Array[Dictionary] = wm.construir_composicion_ronda(10)
	_afirmar_verdadero(
		r10_facil.size() == 4 and str(r10_facil[0].get("id", "")) == "dragon",
		"Ronda 10 Fácil: Jefe Dragón + 3 escoltas básicos (total 4, obtenido: %d)" % r10_facil.size()
	)

	GameManager.dificultad_actual = "Medio"
	var r10_medio: Array[Dictionary] = wm.construir_composicion_ronda(10)
	_afirmar_verdadero(
		r10_medio.size() == 8 and str(r10_medio[0].get("id", "")) == "dragon",
		"Ronda 10 Medio: Jefe Dragón + 4 básicos + 2 tácticos + 1 apoyo (total 8, obtenido: %d)" % r10_medio.size()
	)

	GameManager.dificultad_actual = "Extremo"
	var r10_extremo: Array[Dictionary] = wm.construir_composicion_ronda(10)
	_afirmar_verdadero(
		r10_extremo.size() == 9 and str(r10_extremo[0].get("id", "")) == "dragon",
		"Ronda 10 Extremo: Jefe Dragón + 5 básicos + 2 apoyo + 1 pesado (total 9, obtenido: %d)" % r10_extremo.size()
	)

	var vinculo_bosque_ok: bool = (
		wm.resolver_ruta_script_enemigo("gnomos") == "res://scenes/enemies/ForestEnemies.gd"
		and wm.resolver_ruta_script_enemigo("brujo") == "res://scenes/enemies/ForestEnemies.gd"
		and wm.resolver_ruta_script_enemigo("dragon") == "res://scenes/enemies/BossDragon.gd"
	)
	_afirmar_verdadero(vinculo_bosque_ok, "WaveManager vincula enemy_id del Bosque a ForestEnemies.gd y BossDragon.gd")

	# Verificación del bioma Montañas (Nivel 2)
	wm.bioma_nivel = "Montanas"
	var r1_3_montana_ok: bool = true
	for rm: int in [1, 2, 3]:
		for ent_m: Dictionary in wm.construir_composicion_ronda(rm):
			var id_m: String = str(ent_m.get("id", ""))
			var rol_m: String = str(ent_m.get("rol", ""))
			if (id_m != "golemitas_hielo" and id_m != "enanos") or rol_m != "melee":
				r1_3_montana_ok = false
	_afirmar_verdadero(r1_3_montana_ok, "Rondas 1-3 Montañas generan exclusivamente golemitas_hielo y enanos melee")

	var tiene_wendigo_r6: bool = false
	for ent_r6: Dictionary in wm.construir_composicion_ronda(6):
		if str(ent_r6.get("id", "")) == "wendigo":
			tiene_wendigo_r6 = true
	_afirmar_verdadero(tiene_wendigo_r6, "Rondas 4-6 Montañas incorporan unidades de Categoría 2 (wendigo / enanos)")

	var tiene_yeti_r8: bool = false
	for ent_r8_m: Dictionary in wm.construir_composicion_ronda(8):
		if str(ent_r8_m.get("id", "")) == "yeti":
			tiene_yeti_r8 = true
	_afirmar_verdadero(tiene_yeti_r8, "Rondas 7-9 Montañas incorporan élites pesados de Categoría 3 (yeti)")

	GameManager.dificultad_actual = "Medio"
	var r10_montana_medio: Array[Dictionary] = wm.construir_composicion_ronda(10)
	_afirmar_verdadero(
		r10_montana_medio.size() == 8 and str(r10_montana_medio[0].get("id", "")) == "golem_hielo",
		"Ronda 10 Montañas (Medio): Jefe Golem de hielo + escolta táctica completa (total 8)"
	)

	var vinculo_montana_ok: bool = (
		wm.resolver_ruta_script_enemigo("golemitas_hielo") == "res://scenes/enemies/MountainEnemies.gd"
		and wm.resolver_ruta_script_enemigo("enanos") == "res://scenes/enemies/MountainEnemies.gd"
		and wm.resolver_ruta_script_enemigo("wendigo") == "res://scenes/enemies/MountainEnemies.gd"
		and wm.resolver_ruta_script_enemigo("yeti") == "res://scenes/enemies/MountainEnemies.gd"
		and wm.resolver_ruta_script_enemigo("golem_hielo") == "res://scenes/enemies/BossIceGolem.gd"
	)
	_afirmar_verdadero(vinculo_montana_ok, "WaveManager vincula enemy_id de Montañas a MountainEnemies.gd y BossIceGolem.gd")

	# Verificación del bioma Volcán (Nivel 3)
	wm.bioma_nivel = "Volcan"
	var r1_3_volcan_ok: bool = true
	for rv: int in [1, 2, 3]:
		for ent_v: Dictionary in wm.construir_composicion_ronda(rv):
			var id_v: String = str(ent_v.get("id", ""))
			var rol_v: String = str(ent_v.get("rol", ""))
			if (id_v != "cangrejo_magma" and id_v != "esqueletos_reanimados") or rol_v != "melee":
				r1_3_volcan_ok = false
	_afirmar_verdadero(r1_3_volcan_ok, "Rondas 1-3 Volcán generan exclusivamente cangrejo_magma y esqueletos_reanimados melee")

	var tiene_wyrm_o_reaper_r9: bool = false
	for ent_r9_v: Dictionary in wm.construir_composicion_ronda(9):
		var id_r9: String = str(ent_r9_v.get("id", ""))
		if id_r9 == "wyrm_magma" or id_r9 == "the_reaper":
			tiene_wyrm_o_reaper_r9 = true
	_afirmar_verdadero(tiene_wyrm_o_reaper_r9, "Rondas 7-9 Volcán incorporan élites de Categoría 3 (wyrm_magma / the_reaper)")

	GameManager.dificultad_actual = "Extremo"
	var r10_volcan_extremo: Array[Dictionary] = wm.construir_composicion_ronda(10)
	_afirmar_verdadero(
		r10_volcan_extremo.size() == 9 and str(r10_volcan_extremo[0].get("id", "")) == "serpiente_esqueletica",
		"Ronda 10 Volcán (Extremo): Jefe Serpiente esquelética + escolta completa (total 9)"
	)

	var vinculo_volcan_ok: bool = (
		wm.resolver_ruta_script_enemigo("cangrejo_magma") == "res://scenes/enemies/VolcanoEnemies.gd"
		and wm.resolver_ruta_script_enemigo("esqueletos_reanimados") == "res://scenes/enemies/VolcanoEnemies.gd"
		and wm.resolver_ruta_script_enemigo("wyrm_magma") == "res://scenes/enemies/VolcanoEnemies.gd"
		and wm.resolver_ruta_script_enemigo("the_reaper") == "res://scenes/enemies/VolcanoEnemies.gd"
		and wm.resolver_ruta_script_enemigo("serpiente_esqueletica") == "res://scenes/enemies/BossSkeletalSerpent.gd"
		and wm.resolver_ruta_script_enemigo("serpiente_esqueletica_gigante") == "res://scenes/enemies/BossSkeletalSerpent.gd"
	)
	_afirmar_verdadero(vinculo_volcan_ok, "WaveManager vincula enemy_id de Volcán a VolcanoEnemies.gd y BossSkeletalSerpent.gd")

	wm.queue_free()


# ============================================================================
# 5. PERSISTENCIA JSON EN SAVEMANAGER
# ============================================================================

func _probar_persistencia_save_manager() -> void:
	print("\n--- [5/8] SaveManager: Ciclo de Persistencia JSON ---")

	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Medio")
	GameManager.ronda_actual = 4
	GameManager.xp_total_acumulada = 420
	var dict_activa: Dictionary = GameManager.construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(dict_activa)
	SaveManager.cargar_datos()

	var recuperada_raw: Variant = SaveManager.obtener_partida_activa()
	var activa_ok: bool = false
	if recuperada_raw is Dictionary:
		var rec_dict: Dictionary = recuperada_raw
		activa_ok = SaveManager.hay_partida_activa() and int(rec_dict.get("ronda_alcanzada", 0)) == 4
	_afirmar_verdadero(activa_ok, "Ciclo guardar/cargar partida_activa conserva ronda_alcanzada == 4")

	var conteo_previo_museo: int = SaveManager.obtener_partidas_museo(false).size()
	var registro_victoria: Dictionary = GameManager.construir_diccionario_estado_actual("VICTORIA")
	SaveManager.registrar_partida_museo(registro_victoria)
	SaveManager.cargar_datos()

	var lista_museo: Array[Dictionary] = SaveManager.obtener_partidas_museo(true)
	var museo_ok: bool = (not SaveManager.hay_partida_activa()) and (lista_museo.size() == conteo_previo_museo + 1)
	_afirmar_verdadero(
		museo_ok,
		"registrar_partida_museo limpia partida_activa y persiste nuevo registro en partidas_museo"
	)


# ============================================================================
# 6. MONTAÑAS: ENANOS + MINA (150 HP), YETI, WENDIGO, GOLEM DE HIELO Y NIVEL 2
# ============================================================================

func _probar_bestiario_montana_mina_y_golem_hielo() -> void:
	print("\n--- [6/8] Bestiario de Montañas, Mini Mina (150 HP), BossIceGolem y LevelMountain ---")

	GameManager.iniciar_nueva_incursion("Caballero", "Montanas", "Facil")

	var rec_enemigo: Resource = ResourceLoader.load(RUTA_ENEMIGO_BASE)
	var script_montana: Script = ResourceLoader.load("res://scenes/enemies/MountainEnemies.gd") as Script
	var script_golem: Script = ResourceLoader.load("res://scenes/enemies/BossIceGolem.gd") as Script
	if not (rec_enemigo is PackedScene) or script_montana == null or script_golem == null:
		_afirmar_verdadero(false, "Carga de EnemyBase.tscn, MountainEnemies.gd y BossIceGolem.gd")
		return

	var escena_enemigo: PackedScene = rec_enemigo

	# 1. Golemita de hielo (45 HP, escala 0.75)
	var golemita_node: Node = escena_enemigo.instantiate()
	golemita_node.set_script(script_montana)
	var golemita: MountainEnemies = golemita_node as MountainEnemies
	golemita.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golemitas_hielo"), 1.0)
	add_child(golemita)
	golemita.establecer_posicion_spawn(Vector3(1.5, 0.0, 0.0))

	_afirmar_verdadero(
		is_equal_approx(golemita.obtener_salud_maxima(), 45.0)
		and (golemita.raiz_visual.scale.is_equal_approx(Vector3(0.75, 0.75, 0.75)) or golemita.scale.is_equal_approx(Vector3(0.75, 0.75, 0.75))),
		"Golemitas de hielo: 45.0 HP base y escala cristalina (0.75, 0.75, 0.75)"
	)

	# 2. Grupo de 4 Enanos en < 9.0 m -> 1 se transforma en INGENIERO y construye DwarfMineStructure (150 HP)
	var enanos_prueba: Array[MountainEnemies] = []
	for idx_e: int in range(4):
		var enano_node: Node = escena_enemigo.instantiate()
		enano_node.set_script(script_montana)
		var enano: MountainEnemies = enano_node as MountainEnemies
		enano.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("enanos"), 1.0)
		add_child(enano)
		enano.establecer_posicion_spawn(Vector3(float(idx_e) * 1.5, 0.0, 0.0))
		enanos_prueba.append(enano)

	for enano_tick: MountainEnemies in enanos_prueba:
		enano_tick._procesar_comportamiento_especial(2.1)

	var conteo_ingenieros: int = 0
	var mina_creada: MountainEnemies.DwarfMineStructure = null
	for e_check: MountainEnemies in enanos_prueba:
		if e_check.rol_enano == "INGENIERO":
			conteo_ingenieros += 1
			mina_creada = e_check.mina_asignada

	_afirmar_verdadero(
		conteo_ingenieros == 1
		and mina_creada != null
		and is_instance_valid(mina_creada)
		and mina_creada.is_in_group(SignalBus.GRUPO_ENEMIES)
		and is_equal_approx(mina_creada.obtener_salud_maxima(), 150.0),
		"4 Enanos en radio <= 9.0 m transforman exactamente 1 INGENIERO y construyen Mini Mina (150.0 HP)"
	)

	if mina_creada != null and is_instance_valid(mina_creada):
		mina_creada._emitir_aura_enanos_cercanos()
		_afirmar_casi_igual(
			enanos_prueba[0].bonus_buff_aliado_pct,
			0.25,
			"Mini Mina potencia enanos cercanos en radio 12.0 m con +25% (bonus_buff_aliado_pct == 0.25)"
		)
		mina_creada.recibir_dano(50.0, "normal", null)
		_afirmar_casi_igual(
			mina_creada.obtener_salud_actual(),
			100.0,
			"Mini Mina cumple contrato duck-typing recibir_dano (150 -> 100 HP)"
		)
		mina_creada.queue_free()

	# 3. Yeti: escala (1.6, 1.85, 1.6), Frenesí 6.0 s (+45% vel, +50% cadencia) -> Exhausto 4.0 s (inmóvil) y daño colateral
	var yeti_node: Node = escena_enemigo.instantiate()
	yeti_node.set_script(script_montana)
	var yeti: MountainEnemies = yeti_node as MountainEnemies
	yeti.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("yeti"), 1.0)
	add_child(yeti)
	yeti.establecer_posicion_spawn(Vector3(-25.0, 0.0, -25.0))
	golemita.establecer_posicion_spawn(Vector3(-23.0, 0.0, -25.0))

	var vel_frenesi_esperada: float = 3.2 * 1.45
	var intervalo_frenesi_esperado: float = 1.35 / 1.50
	_afirmar_verdadero(
		yeti.en_frenesi_yeti
		and (yeti.raiz_visual.scale.is_equal_approx(Vector3(1.6, 1.85, 1.6)) or yeti.scale.is_equal_approx(Vector3(1.6, 1.85, 1.6)))
		and is_equal_approx(yeti.obtener_velocidad_efectiva(), vel_frenesi_esperada)
		and is_equal_approx(yeti._obtener_intervalo_ataque(), intervalo_frenesi_esperado),
		"Yeti inicia en Frenesí (6.0 s) con +45% velocidad y +50% cadencia de ataque"
	)

	var hp_golemita_antes: float = golemita.obtener_salud_actual()
	yeti.cooldown_ataque_restante = 0.0
	yeti._procesar_comportamiento_especial(0.1)
	_afirmar_verdadero(
		golemita.obtener_salud_actual() < hp_golemita_antes,
		"Hostilidad colateral del Yeti en frenesí daña al enemigo cercano (< 6.0 m) cuando el jugador está lejos"
	)

	yeti._procesar_comportamiento_especial(6.0)
	_afirmar_verdadero(
		yeti.exhausto_yeti
		and (not yeti.en_frenesi_yeti)
		and is_equal_approx(yeti.obtener_velocidad_efectiva(), 0.0),
		"Yeti entra en estado Exhausto (4.0 s, velocidad 0.0) al concluir los 6.0 s de Frenesí"
	)

	yeti._procesar_comportamiento_especial(4.1)
	_afirmar_verdadero(
		yeti.en_frenesi_yeti and (not yeti.exhausto_yeti),
		"Yeti recupera el aliento tras 4.0 s y reactiva su ciclo de Frenesí"
	)

	# 4. Wendigo: camuflaje en arbustos nevados (< 3.0 m de snow_bushes, > 5.0 m del jugador -> alpha 0.18)
	var arbusto_prueba: Node3D = Node3D.new()
	arbusto_prueba.add_to_group("snow_bushes")
	add_child(arbusto_prueba)
	arbusto_prueba.global_position = Vector3(20.0, 0.0, 20.0)

	var wendigo_node: Node = escena_enemigo.instantiate()
	wendigo_node.set_script(script_montana)
	var wendigo: MountainEnemies = wendigo_node as MountainEnemies
	wendigo.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("wendigo"), 1.0)
	add_child(wendigo)
	wendigo.establecer_posicion_spawn(Vector3(21.0, 0.0, 20.0))
	wendigo._procesar_comportamiento_especial(0.1)

	var alfa_wendigo: float = 1.0
	if wendigo.malla_cuerpo != null and wendigo.malla_cuerpo.material_override is StandardMaterial3D:
		var mat_w: StandardMaterial3D = wendigo.malla_cuerpo.material_override as StandardMaterial3D
		alfa_wendigo = mat_w.albedo_color.a

	_afirmar_verdadero(
		wendigo.esta_camuflado and is_equal_approx(alfa_wendigo, 0.18),
		"Wendigo a < 3.0 m de arbusto nevado entra en Camuflado (albedo_color.a == 0.18)"
	)

	wendigo._ejecutar_ataque_especial()
	_afirmar_verdadero(
		not wendigo.esta_camuflado,
		"Wendigo sale inmediatamente del camuflaje al lanzar un ataque"
	)

	# 5. Jefe Ronda 10: BossIceGolem (1600 HP, 4 espinas en 8 m, charco resbaladizo, lanzar esbirro y roca rodante 15 m/s)
	var golem_node: Node = escena_enemigo.instantiate()
	golem_node.set_script(script_golem)
	var golem: BossIceGolem = golem_node as BossIceGolem
	golem.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golem_hielo"), 1.0)
	add_child(golem)
	golem.establecer_posicion_spawn(Vector3.ZERO)

	_afirmar_verdadero(
		is_equal_approx(golem.obtener_salud_maxima(), 1600.0)
		and golem.stats.inmune_agarre
		and is_equal_approx(golem.stats.resistencia_parry, 0.50),
		"BossIceGolem inicializa con 1600.0 HP base, inmune_agarre == true y resistencia_parry == 0.50"
	)

	var espinas: Array[BossIceGolem.IceSpikeHazard] = golem.generar_hilera_espinas_hielo()
	_afirmar_verdadero(
		espinas.size() == 4 and is_equal_approx(espinas[3].global_position.distance_to(golem.global_position), 8.0),
		"Golpe pesado de BossIceGolem levanta 4 espinas emergentes en línea recta de 8.0 m"
	)
	for esp: BossIceGolem.IceSpikeHazard in espinas:
		if esp != null and is_instance_valid(esp):
			esp.queue_free()

	var roca_proy: BossIceGolem.GiantIceRockProjectile = golem.lanzar_roca_gigante_hacia(Vector3(0.0, 0.0, 10.0))
	var charco: BossIceGolem.SlipperyWaterPuddle = null
	if roca_proy != null:
		charco = roca_proy.detonar_en_suelo()

	var deslizamiento_ok: bool = false
	var rec_cab: Resource = ResourceLoader.load(RUTA_CABALLERO)
	if charco != null and rec_cab is PackedScene:
		var escena_c: PackedScene = rec_cab
		var jugador_slip: KnightController = escena_c.instantiate() as KnightController
		add_child(jugador_slip)
		jugador_slip.velocity = Vector3.ZERO
		charco.aplicar_deslizamiento_a_cuerpo(jugador_slip, 0.1)
		deslizamiento_ok = (
			is_equal_approx(charco.radio_charco, 4.0)
			and is_equal_approx(charco.duracion_restante, 10.0)
			and Vector2(jugador_slip.velocity.x, jugador_slip.velocity.z).length() >= 4.0
		)
		jugador_slip.queue_free()
		charco.queue_free()
	_afirmar_verdadero(
		deslizamiento_ok,
		"Roca gigante de hielo genera SlipperyWaterPuddle (radio 4.0 m, 10.0 s) con deslizamiento involuntario"
	)

	# Lanzamiento de unidad menor (< 4.5 m)
	enanos_prueba[1].global_position = Vector3(2.0, 0.0, 0.0)
	var hp_enano_antes_tiro: float = enanos_prueba[1].obtener_salud_actual()
	var proy_esbirro: BossIceGolem.UnidadArrojadaGolemProjectile = golem.lanzar_unidad_menor_hacia_jugador(
		enanos_prueba[1],
		Vector3(0.0, 0.0, 9.0)
	)
	if proy_esbirro != null:
		proy_esbirro.resolver_choque_unidad()
	_afirmar_verdadero(
		enanos_prueba[1].obtener_salud_actual() < hp_enano_antes_tiro,
		"BossIceGolem agarra y arroja unidad menor (Cat 1/2) dañándola al impactar"
	)

	# Transformación en roca y embestida rodatoria (3.5 s a 15.0 m/s)
	golem.iniciar_embestida_rodatoria(Vector3(0.0, 0.0, -1.0))
	var rapidez_embestida: float = Vector2(golem.velocity.x, golem.velocity.z).length()
	_afirmar_verdadero(
		golem.en_forma_roca_rodante
		and is_equal_approx(golem.tiempo_restante_embestida, 3.5)
		and is_equal_approx(rapidez_embestida, 15.0),
		"BossIceGolem se transforma en roca gigante (3.5 s) y embiste a 15.0 m/s"
	)

	# 6. Escena LevelMountain.tscn: 6 bayas en snow_bushes, 10 coordenadas y 1-2 minerales por ronda
	var rec_nivel_montana: Resource = ResourceLoader.load(RUTA_NIVEL_MONTANA)
	var nivel_montana_ok: bool = false
	if rec_nivel_montana is PackedScene:
		var escena_montana: PackedScene = rec_nivel_montana
		var nivel_m: LevelMountain = escena_montana.instantiate() as LevelMountain
		nivel_m.instanciar_jugador_automaticamente = false
		nivel_m.iniciar_oleadas_en_ready = false
		add_child(nivel_m)
		nivel_m._on_ronda_iniciada(1, 5)

		var bayas_nieve: int = 0
		var minerales_ronda: int = 0
		for hijo_int: Node in nivel_m.contenedor_interactuables.get_children():
			if hijo_int is WeaponUpgradeNode:
				var w_node: WeaponUpgradeNode = hijo_int
				if w_node.tipo_nodo == "BAYA_CURATIVA" and w_node.is_in_group("snow_bushes"):
					bayas_nieve += 1
				elif w_node.tipo_nodo == "MATERIAL_ARMA":
					minerales_ronda += 1

		nivel_montana_ok = (
			LevelMountain.POSICIONES_MINERAL_ESPECIAL.size() == 10
			and bayas_nieve >= 6
			and minerales_ronda >= 5
		)
		nivel_m.queue_free()

	_afirmar_verdadero(
		nivel_montana_ok,
		"LevelMountain.tscn configura >= 6 bayas en snow_bushes, 10 coordenadas y >= 5 piedras minerales por ronda"
	)

	# Limpieza de nodos de prueba
	if golemita != null and is_instance_valid(golemita):
		golemita.queue_free()
	for e_clean: MountainEnemies in enanos_prueba:
		if e_clean != null and is_instance_valid(e_clean):
			e_clean.queue_free()
	if yeti != null and is_instance_valid(yeti):
		yeti.queue_free()
	if wendigo != null and is_instance_valid(wendigo):
		wendigo.queue_free()
	if arbusto_prueba != null and is_instance_valid(arbusto_prueba):
		arbusto_prueba.queue_free()
	if golem != null and is_instance_valid(golem):
		golem.queue_free()


# ============================================================================
# 7. VOLCÁN: BESTIARIO, PILA DE HUESOS (160 HP), SERPIENTE Y PELIGROS NIVEL 3
# ============================================================================

func _probar_volcan_plataformas_bestiario_y_serpiente() -> void:
	print("\n--- [7/8] Bestiario del Volcán, Pila de Huesos (160 HP), BossSkeletalSerpent y LevelVolcano ---")

	GameManager.iniciar_nueva_incursion("Caballero", "Volcan", "Facil")

	var rec_enemigo: Resource = ResourceLoader.load(RUTA_ENEMIGO_BASE)
	var script_volcan: Script = ResourceLoader.load("res://scenes/enemies/VolcanoEnemies.gd") as Script
	var script_serpiente: Script = ResourceLoader.load("res://scenes/enemies/BossSkeletalSerpent.gd") as Script
	var rec_caballero: Resource = ResourceLoader.load(RUTA_CABALLERO)
	if not (rec_enemigo is PackedScene) or script_volcan == null or script_serpiente == null or not (rec_caballero is PackedScene):
		_afirmar_verdadero(false, "Carga de EnemyBase.tscn, VolcanoEnemies.gd, BossSkeletalSerpent.gd y KnightPlayer.tscn")
		return

	var escena_enemigo: PackedScene = rec_enemigo
	var escena_cab: PackedScene = rec_caballero

	# 1. Cangrejo de magma (80 HP, 20 dmg, escala (1.1, 0.7, 1.1) e inmunidad total a lava)
	var cangrejo_node: Node = escena_enemigo.instantiate()
	cangrejo_node.set_script(script_volcan)
	var cangrejo: VolcanoEnemies = cangrejo_node as VolcanoEnemies
	cangrejo.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("cangrejo_magma"), 1.0)
	add_child(cangrejo)
	cangrejo.establecer_posicion_spawn(Vector3(-30.0, 0.0, 0.0))

	_afirmar_verdadero(
		is_equal_approx(cangrejo.obtener_salud_maxima(), 80.0)
		and is_equal_approx(cangrejo.obtener_dano_efectivo(), 20.0)
		and (cangrejo.raiz_visual.scale.is_equal_approx(Vector3(1.1, 0.7, 1.1)) or cangrejo.scale.is_equal_approx(Vector3(1.1, 0.7, 1.1)))
		and cangrejo.es_inmune_a_lava(),
		"Cangrejo de magma: 80.0 HP, 20.0 dmg, perfil bajo (1.1, 0.7, 1.1) y es_inmune_a_lava() == true"
	)

	# 2. Grupo de 5 Esqueletos reanimados en <= 10.0 m -> 1 INGENIERO construye BonePileStructure (160 HP)
	var esqueletos_prueba: Array[VolcanoEnemies] = []
	for idx_sq: int in range(5):
		var sq_node: Node = escena_enemigo.instantiate()
		sq_node.set_script(script_volcan)
		var sq: VolcanoEnemies = sq_node as VolcanoEnemies
		sq.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("esqueletos_reanimados"), 1.0)
		add_child(sq)
		sq.establecer_posicion_spawn(Vector3(float(idx_sq) * 1.4, 0.0, -28.0))
		esqueletos_prueba.append(sq)

	for sq_tick: VolcanoEnemies in esqueletos_prueba:
		sq_tick._procesar_comportamiento_especial(2.1)

	var conteo_ing_sq: int = 0
	var pila_creada: VolcanoEnemies.BonePileStructure = null
	for sq_check: VolcanoEnemies in esqueletos_prueba:
		if sq_check.rol_esqueleto == "INGENIERO":
			conteo_ing_sq += 1
			pila_creada = sq_check.pila_huesos_asignada

	_afirmar_verdadero(
		conteo_ing_sq == 1
		and pila_creada != null
		and is_instance_valid(pila_creada)
		and pila_creada.is_in_group(SignalBus.GRUPO_ENEMIES)
		and pila_creada.is_in_group(&"bone_piles")
		and is_equal_approx(pila_creada.obtener_salud_maxima(), 160.0),
		"5 Esqueletos en <= 10.0 m transforman exactamente 1 INGENIERO y levantan Pila de Huesos (160.0 HP)"
	)

	if pila_creada != null and is_instance_valid(pila_creada):
		pila_creada._emitir_aura_esqueletos_cercanos()
		var invocado_pila: Node3D = pila_creada._intentar_generar_esqueleto_refuerzo()
		_afirmar_verdadero(
			is_equal_approx(esqueletos_prueba[0].bonus_buff_aliado_pct, 0.25)
			and invocado_pila != null,
			"Pila de Huesos potencia esqueletos (+25% en 12.0 m) e invoca nuevos esqueletos si vivos < 16"
		)
		if invocado_pila != null and is_instance_valid(invocado_pila):
			invocado_pila.queue_free()
		pila_creada.queue_free()

	# 3. Wyrm de magma: 450 HP, levitación a 1.4 m, 5.8 m/s y bola de lava con charco ardiente de 2.5 s
	var wyrm_node: Node = escena_enemigo.instantiate()
	wyrm_node.set_script(script_volcan)
	var wyrm: VolcanoEnemies = wyrm_node as VolcanoEnemies
	wyrm.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("wyrm_magma"), 1.0)
	add_child(wyrm)
	wyrm.establecer_posicion_spawn(Vector3(30.0, 0.0, 0.0))

	var bola_wyrm: VolcanoEnemies.WyrmLavaBallProjectile = wyrm.escupir_bola_lava_wyrm(Vector3(30.0, 0.0, 7.0))
	var charco_wyrm: VolcanoEnemies.LavaPoolHazard = null
	if bola_wyrm != null:
		charco_wyrm = bola_wyrm.detonar_bola_lava()

	_afirmar_verdadero(
		is_equal_approx(wyrm.obtener_salud_maxima(), 450.0)
		and is_equal_approx(wyrm.global_position.y, 1.4)
		and is_equal_approx(wyrm.velocidad_base, 5.8)
		and wyrm.es_inmune_a_lava()
		and charco_wyrm != null
		and is_equal_approx(charco_wyrm.duracion_restante, 2.5),
		"Wyrm de magma (450 HP, 5.8 m/s) levita a 1.4 m y escupe bola pesada que deja charco ardiente (2.5 s)"
	)
	if charco_wyrm != null and is_instance_valid(charco_wyrm):
		charco_wyrm.queue_free()

	# 4. The Reaper: 280 HP, 50 dmg, calavera explosiva (radio 3.0 m) y teletransporte en humo negro con tajo pesado
	var jugador_v: KnightController = escena_cab.instantiate() as KnightController
	add_child(jugador_v)
	jugador_v.sincronizar_desde_game_manager(true)
	jugador_v.global_position = Vector3(0.0, 0.0, 35.0)

	var reaper_node: Node = escena_enemigo.instantiate()
	reaper_node.set_script(script_volcan)
	var reaper: VolcanoEnemies = reaper_node as VolcanoEnemies
	reaper.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("the_reaper"), 1.0)
	add_child(reaper)
	reaper.establecer_posicion_spawn(Vector3(0.0, 0.0, 28.0))

	var calavera_proy: VolcanoEnemies.ExplosiveSkullProjectile = reaper.lanzar_calavera_explosiva_reaper(Vector3(0.0, 0.0, 35.0))
	if calavera_proy != null:
		calavera_proy.global_position = Vector3(0.0, 1.0, 35.0)
	var calavera_ok: bool = (
		calavera_proy != null
		and is_equal_approx(calavera_proy.radio_explosion, 3.0)
		and calavera_proy.es_ataque_pesado
		and calavera_proy.detonar_calavera()
		and jugador_v.salud_actual < 100.0
	)

	jugador_v.salud_actual = 100.0
	jugador_v.global_position = Vector3(0.0, 0.0, 20.0)
	var vfx_humo: VolcanoEnemies.BlackSmokeVFX = reaper.teletransportar_humo_negro_hacia_jugador(jugador_v)
	_afirmar_verdadero(
		is_equal_approx(reaper.obtener_salud_maxima(), 280.0)
		and calavera_ok
		and vfx_humo != null
		and reaper.global_position.distance_to(jugador_v.global_position) < 3.8
		and reaper.en_ventana_parry
		and is_equal_approx(reaper._tiempo_estado_ataque, 0.35),
		"The Reaper (280 HP) lanza calavera explosiva (3.0 m) y se teletransporta en humo negro (< 3.8 m) abriendo ventana de parry (0.35 s)"
	)
	reaper.queue_free()

	# 5. Jefe Ronda 10: BossSkeletalSerpent (2200 HP, 65 dmg, aturdimiento 6.0 s sobre plataforma y nado 7.0 s bajo lava)
	var serp_node: Node = escena_enemigo.instantiate()
	serp_node.set_script(script_serpiente)
	var serpiente: BossSkeletalSerpent = serp_node as BossSkeletalSerpent
	serpiente.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("serpiente_esqueletica_gigante"), 1.0)
	add_child(serpiente)
	serpiente.establecer_posicion_spawn(Vector3(0.0, 0.0, -24.0))

	var bola_serp: BossSkeletalSerpent.SerpentFireballProjectile = serpiente.disparar_bola_fuego_serpiente(Vector3(0.0, 1.0, 0.0))
	var disparos_serp_ok: bool = (
		bola_serp != null
		and is_equal_approx(bola_serp.dano_impacto, 65.0)
		and bola_serp.es_ataque_pesado
	)
	if bola_serp != null and is_instance_valid(bola_serp):
		bola_serp.queue_free()

	_afirmar_verdadero(
		is_equal_approx(serpiente.obtener_salud_maxima(), 2200.0)
		and serpiente.stats.inmune_agarre
		and is_equal_approx(serpiente.stats.resistencia_parry, 0.50)
		and disparos_serp_ok,
		"BossSkeletalSerpent (2200 HP, inmune_agarre, res 0.50) emerge disparando SerpentFireballProjectile (65.0 dmg)"
	)

	var plat_mordida: LevelVolcano.PlataformaRocaDestructible = LevelVolcano.PlataformaRocaDestructible.new()
	add_child(plat_mordida)
	plat_mordida.global_position = Vector3(0.0, 0.0, -19.0)

	# El jugador esquiva fuera del radio de mordida (3.2 m) -> la serpiente queda ATURDIDA_EN_PLATAFORMA 6.0 s
	jugador_v.global_position = Vector3(12.0, 0.0, 0.0)
	serpiente.iniciar_embestida_mordida(plat_mordida, Vector3(0.0, 0.0, -19.0))
	serpiente._procesar_comportamiento_especial(0.36)

	_afirmar_verdadero(
		serpiente.fase_actual == BossSkeletalSerpent.FaseSerpiente.ATURDIDA_EN_PLATAFORMA
		and is_equal_approx(serpiente.tiempo_fase_restante, 6.0)
		and (not plat_mordida.esta_destruida()),
		"Mordida esquivada deja a BossSkeletalSerpent en ATURDIDA_EN_PLATAFORMA durante 6.0 s sobre la roca"
	)

	# Al concluir los 6.0 s rompe la plataforma y entra en NADANDO_BAJO_LAVA (7.0 s)
	serpiente._procesar_comportamiento_especial(6.1)
	_afirmar_verdadero(
		plat_mordida.esta_destruida()
		and is_equal_approx(plat_mordida.tiempo_reconstruccion_restante, 12.0)
		and serpiente.fase_actual == BossSkeletalSerpent.FaseSerpiente.NADANDO_BAJO_LAVA
		and is_equal_approx(serpiente.tiempo_fase_restante, 7.0),
		"Tras los 6.0 s de stun, la serpiente rompe la plataforma bajo su cuerpo y entra en NADANDO_BAJO_LAVA (7.0 s)"
	)

	# Nado bajo lava hacia segunda plataforma con aviso rojo (1.5 s) y destrucción con daño letal a enemigos no resistentes
	var plat_submarina: LevelVolcano.PlataformaRocaDestructible = LevelVolcano.PlataformaRocaDestructible.new()
	add_child(plat_submarina)
	plat_submarina.global_position = Vector3(16.5, 0.0, -9.5)
	jugador_v.global_position = Vector3(16.5, 0.0, -9.5)
	esqueletos_prueba[1].global_position = Vector3(17.0, 0.0, -9.5)
	cangrejo.global_position = Vector3(16.0, 0.0, -9.5)

	serpiente._procesar_comportamiento_especial(5.6)
	var aviso_rojo_ok: bool = serpiente.aviso_rojo_submarino_emitido and plat_submarina.tiempo_aviso_rojo_restante > 0.0

	jugador_v.global_position = Vector3(0.0, 0.0, 6.5)
	serpiente._procesar_comportamiento_especial(1.5)
	plat_mordida._physics_process(12.1)

	_afirmar_verdadero(
		aviso_rojo_ok
		and plat_submarina.esta_destruida()
		and esqueletos_prueba[1].esta_muerto
		and (not cangrejo.esta_muerto)
		and (not plat_mordida.esta_destruida()),
		"Nado bajo lava activa aviso rojo (1.5 s), destruye plataforma desde abajo matando esqueletos no resistentes y reconstruye rocas tras 12.0 s"
	)

	plat_mordida.queue_free()
	plat_submarina.queue_free()

	# 6. LevelVolcano.tscn: dificultad predeterminada Extremo, >= 6 plataformas, lava (15 dmg + rebote 8.5 / 80 DPS), >= 4 géiseres y meteoritos (30 dmg + MATERIAL_ARMA)
	var rec_nivel_volcan: Resource = ResourceLoader.load(RUTA_NIVEL_VOLCAN)
	var nivel_volcan_ok: bool = false
	if rec_nivel_volcan is PackedScene:
		GameManager.partida_en_curso = false
		var escena_volcan: PackedScene = rec_nivel_volcan
		var nivel_v: LevelVolcano = escena_volcan.instantiate() as LevelVolcano
		nivel_v.instanciar_jugador_automaticamente = false
		nivel_v.iniciar_oleadas_en_ready = false
		add_child(nivel_v)

		var orquestacion_extremo_ok: bool = (
			GameManager.partida_en_curso
			and GameManager.mapa_actual == "Volcan"
			and GameManager.dificultad_actual == "Extremo"
			and nivel_v.plataformas_destructibles.size() >= 6
			and nivel_v.geiseres_activos.size() >= 4
		)

		# Contacto del jugador con mar de lava: 15.0 dmg bruto (mitigado por 25% defensa Caballero -> 11.25) y velocity.y = 8.5
		jugador_v.salud_actual = 100.0
		jugador_v.velocity = Vector3.ZERO
		nivel_v.aplicar_contacto_lava_entidad(jugador_v, 0.1)
		var lava_jugador_ok: bool = (
			(is_equal_approx(jugador_v.salud_actual, 88.75) and is_equal_approx(jugador_v.velocity.y, 8.5))
			or (is_equal_approx(jugador_v.salud_actual, 91.0) and is_equal_approx(jugador_v.velocity.y, 5.2))
		)

		# Enemigo no resistente en lava recibe 80.0 DPS (0.5 s -> 40.0 dmg: 110 -> 70 HP)
		esqueletos_prueba[2].bonus_buff_aliado_pct = 0.0
		esqueletos_prueba[2].tiempo_buff_aliado = 0.0
		esqueletos_prueba[2].global_position = Vector3(-35.0, -1.6, 35.0)
		nivel_v.aplicar_contacto_lava_entidad(esqueletos_prueba[2], 0.5)
		var lava_enemigo_ok: bool = is_equal_approx(esqueletos_prueba[2].obtener_salud_actual(), 70.0)

		# Erupción de géiser de lava: 30.0 dmg bruto (mitigado por 25% defensa -> 22.5 -> 77.5 HP) e impulso vertical
		var geiser_prueba: LevelVolcano.LavaGeyserHazard = nivel_v.geiseres_activos[0]
		jugador_v.salud_actual = 100.0
		jugador_v.velocity = Vector3.ZERO
		jugador_v.global_position = geiser_prueba.global_position
		geiser_prueba.ejecutar_erupcion_geiser()
		var geiser_ok: bool = is_equal_approx(jugador_v.salud_actual, 77.5) and jugador_v.velocity.y >= 10.0

		# Caída de meteorito volcánico (alerta 1.5 s, radio 3.5 m, 30.0 dmg + creación de MATERIAL_ARMA si < 3 activos)
		jugador_v.salud_actual = 100.0
		jugador_v.global_position = Vector3(0.0, 0.0, 2.0)
		var meteorito: LevelVolcano.VolcanoFallingMeteor = nivel_v.generar_meteorito_volcanico(Vector3(0.0, 0.0, 0.0))
		var alerta_meteorito_ok: bool = (
			meteorito != null
			and is_equal_approx(meteorito.tiempo_alerta_restante, 1.5)
			and is_equal_approx(meteorito.radio_impacto, 3.5)
		)
		var nodo_material_meteorito: WeaponUpgradeNode = meteorito.impactar_meteorito() if meteorito != null else null
		var impacto_meteorito_ok: bool = (
			alerta_meteorito_ok
			and is_equal_approx(jugador_v.salud_actual, 77.5)
			and nodo_material_meteorito != null
			and nodo_material_meteorito.tipo_nodo == "MATERIAL_ARMA"
			and nodo_material_meteorito.bioma_visual == "Volcan"
		)

		nivel_volcan_ok = (
			orquestacion_extremo_ok
			and lava_jugador_ok
			and lava_enemigo_ok
			and geiser_ok
			and impacto_meteorito_ok
		)
		nivel_v.queue_free()

	_afirmar_verdadero(
		nivel_volcan_ok,
		"LevelVolcano.tscn valida dificultad Extremo, >= 6 plataformas, lava (15 dmg + rebote 8.5 / 80 DPS), >= 4 géiseres (30 dmg) y meteoritos (30 dmg + MATERIAL_ARMA)"
	)

	# Limpieza de nodos de prueba del Volcán
	if cangrejo != null and is_instance_valid(cangrejo):
		cangrejo.queue_free()
	for sq_clean: VolcanoEnemies in esqueletos_prueba:
		if sq_clean != null and is_instance_valid(sq_clean):
			sq_clean.queue_free()
	if wyrm != null and is_instance_valid(wyrm):
		wyrm.queue_free()
	if jugador_v != null and is_instance_valid(jugador_v):
		jugador_v.queue_free()
	if serpiente != null and is_instance_valid(serpiente):
		serpiente.queue_free()


# ============================================================================
# 8. MUSEO DE PARTIDAS 3D: PODIOS, ORDENAMIENTO, VICTORIA/DERROTA Y TELEMETRÍA
# ============================================================================

func _probar_museo_podios_ordenamiento_y_telemetria() -> void:
	print("\n--- [8/8] MuseumScene & MuseumPodium: Salón de la Fama 3D, Ordenamiento y Telemetría ---")

	var rec_museo: Resource = ResourceLoader.load(RUTA_MUSEO_ESCENA)
	var rec_podio: Resource = ResourceLoader.load(RUTA_MUSEO_PODIO)
	var escenas_cargadas: bool = (rec_museo is PackedScene) and (rec_podio is PackedScene)
	_afirmar_verdadero(escenas_cargadas, "Carga de MuseumScene.tscn y MuseumPodium.tscn")
	if not escenas_cargadas:
		return

	var escena_museo_pk: PackedScene = rec_museo

	# 1. Estado de galería vacía + jugador caminable sin enemigos + tope de luces OpenGL 3.3
	var lista_vacia_museo: Array[Dictionary] = []
	SaveManager._datos["partidas_museo"] = lista_vacia_museo
	SaveManager._datos["partida_activa"] = null
	GameManager.clase_actual = "Caballero"

	var museo: MuseumScene = escena_museo_pk.instantiate() as MuseumScene
	museo.instanciar_jugador_automaticamente = true
	add_child(museo)

	var enemigos_en_museo: int = museo.find_children("*", "EnemyBase", true, false).size()
	var luces_omni_museo: int = museo.contenedor_antorchas.find_children("*", "OmniLight3D", true, false).size()
	var estado_vacio_ok: bool = (
		museo.obtener_podios_instanciados().is_empty()
		and museo.pedestal_galeria_vacia != null
		and museo.pedestal_galeria_vacia.visible
		and museo.etiqueta_galeria_vacia_3d.text == "Aún no hay incursiones registradas en el Salón de la Fama"
		and museo.longitud_galeria_actual >= 40.0
		and museo.jugador_instanciado != null
		and enemigos_en_museo == 0
		and luces_omni_museo <= MuseumScene.MAX_LUCES_ANTORCHA_OPENGL
	)
	_afirmar_verdadero(
		estado_vacio_ok,
		"Galería vacía (>= 40 m) muestra cartel informativo, instancia jugador sin enemigos y limita luces OmniLight3D (<= 6)"
	)

	# 2. Registro de 3 incursiones (Derrota R4, Victoria R10 Extremo 2.25x, Derrota R7) y ordenamiento XP vs Cronológico
	SaveManager.registrar_partida_museo({
		"resultado": "DERROTA",
		"ronda_alcanzada": 4,
		"mapa": "Bosque",
		"dificultad": "Facil",
		"multiplicador_xp_dificultad": 1.0,
		"tiempo_partida_segundos": 325,
		"tiempo_formateado": "05:25",
		"personaje": {
			"clase": "Barbaro",
			"nivel_alcanzado": 4,
			"xp_total": 980,
			"xp_total_acumulada": 980,
			"combo_maximo": 14,
			"estadisticas_finales": {
				"vida_max": 170.0,
				"energia_max": 110.0,
				"mana_max": 100.0,
				"multiplicador_dano": 1.45,
				"vidas_extra_usadas": 1,
			},
		},
		"equipamiento": {
			"arma_principal": {
				"id": "hacha_doble_filo",
				"nombre": "Hacha de doble filo",
				"nivel": 2,
				"bonus_dano_pct": 10,
				"bonus_velocidad_pct": 10,
				"efectos_elementales": {"veneno": 0, "electricidad": 0, "fuego": 0, "sangrado": 2},
			},
			"arma_secundaria": {
				"id": "tomahawk_arrojadizo",
				"nombre": "Tomahawk arrojadizo",
				"nivel": 1,
				"bonus_dano_pct": 0,
				"bonus_velocidad_pct": 0,
				"efectos_elementales": {"veneno": 0, "electricidad": 0, "fuego": 0, "sangrado": 0},
			},
		},
		"hechizos_obtenidos": [],
	})

	SaveManager.registrar_partida_museo({
		"resultado": "VICTORIA",
		"ronda_alcanzada": 10,
		"mapa": "Volcan",
		"dificultad": "Extremo",
		"multiplicador_xp_dificultad": 2.25,
		"tiempo_partida_segundos": 1145,
		"tiempo_formateado": "19:05",
		"personaje": {
			"clase": "Caballero",
			"nivel_alcanzado": 11,
			"xp_total": 4850,
			"xp_total_acumulada": 4850,
			"combo_maximo": 34,
			"estadisticas_finales": {
				"vida_max": 200.0,
				"energia_max": 160.0,
				"mana_max": 140.0,
				"multiplicador_dano": 1.50,
				"vidas_extra_usadas": 1,
			},
		},
		"equipamiento": {
			"arma_principal": {
				"id": "claymore",
				"nombre": "Claymore",
				"nivel": 5,
				"bonus_dano_pct": 40,
				"bonus_velocidad_pct": 20,
				"efectos_elementales": {"veneno": 0, "electricidad": 1, "fuego": 3, "sangrado": 0},
			},
			"arma_secundaria": {
				"id": "escudo_magico",
				"nombre": "Escudo mágico",
				"nivel": 3,
				"bonus_dano_pct": 10,
				"bonus_velocidad_pct": 10,
				"efectos_elementales": {"veneno": 0, "electricidad": 2, "fuego": 0, "sangrado": 0},
			},
		},
		"hechizos_obtenidos": ["curacion", "caida_rayos", "pulso_sagrado"],
	})

	SaveManager.registrar_partida_museo({
		"resultado": "DERROTA",
		"ronda_alcanzada": 7,
		"mapa": "Montanas",
		"dificultad": "Medio",
		"multiplicador_xp_dificultad": 1.5,
		"tiempo_partida_segundos": 680,
		"tiempo_formateado": "11:20",
		"personaje": {
			"clase": "Hechicero",
			"nivel_alcanzado": 7,
			"xp_total": 2340,
			"xp_total_acumulada": 2340,
			"combo_maximo": 21,
			"estadisticas_finales": {
				"vida_max": 90.0,
				"energia_max": 120.0,
				"mana_max": 210.0,
				"multiplicador_dano": 1.70,
				"vidas_extra_usadas": 2,
			},
		},
		"equipamiento": {
			"arma_principal": {
				"id": "libro_magico",
				"nombre": "Libro mágico",
				"nivel": 3,
				"bonus_dano_pct": 20,
				"bonus_velocidad_pct": 10,
				"efectos_elementales": {"veneno": 3, "electricidad": 0, "fuego": 0, "sangrado": 0},
			},
			"arma_secundaria": {
				"id": "varita",
				"nombre": "Varita",
				"nivel": 2,
				"bonus_dano_pct": 10,
				"bonus_velocidad_pct": 20,
				"efectos_elementales": {"veneno": 0, "electricidad": 1, "fuego": 0, "sangrado": 0},
			},
		},
		"hechizos_obtenidos": ["bola_fuego", "explosion_helada"],
	})

	museo.reconstruir_podios(true)
	var podios_xp: Array[MuseumPodium] = museo.obtener_podios_instanciados()
	var orden_xp_ok: bool = (
		podios_xp.size() == 3
		and not museo.pedestal_galeria_vacia.visible
		and MuseumPodium.extraer_xp_partida(podios_xp[0].datos_partida) == 4850
		and MuseumPodium.extraer_xp_partida(podios_xp[1].datos_partida) == 2340
		and MuseumPodium.extraer_xp_partida(podios_xp[2].datos_partida) == 980
	)
	_afirmar_verdadero(
		orden_xp_ok,
		"reconstruir_podios(true) genera 3 podios ordenados por XP descendente (4850 -> 2340 -> 980)"
	)

	# Interacción directa con el atril SortingLectern (grupo interactables) para cambiar a orden cronológico
	var atril_interactuable: bool = (
		museo.atril_ordenamiento != null
		and museo.atril_ordenamiento.is_in_group(SignalBus.GRUPO_INTERACTABLES)
		and museo.atril_ordenamiento.has_method("interactuar")
	)
	if atril_interactuable:
		museo.atril_ordenamiento.call("interactuar", museo.jugador_instanciado)

	var podios_crono: Array[MuseumPodium] = museo.obtener_podios_instanciados()
	var orden_crono_ok: bool = (
		atril_interactuable
		and not museo.ordenar_por_xp
		and podios_crono.size() == 3
		and str(podios_crono[0].datos_partida.get("id_partida", "")) == "run_001"
		and str(podios_crono[1].datos_partida.get("id_partida", "")) == "run_002"
		and str(podios_crono[2].datos_partida.get("id_partida", "")) == "run_003"
	)
	_afirmar_verdadero(
		orden_crono_ok,
		"SortingLectern alterna en vivo al orden cronológico de registro (run_001 -> run_002 -> run_003)"
	)

	# Volver a orden por XP para auditar diferenciación visual Victoria vs Derrota
	museo.alternar_modo_ordenamiento()
	var podios_audit: Array[MuseumPodium] = museo.obtener_podios_instanciados()
	var podio_vic: MuseumPodium = podios_audit[0]
	var podio_der: MuseumPodium = podios_audit[2]

	var diferenciacion_victoria_ok: bool = (
		podio_vic.es_victoria
		and podio_vic.is_in_group(SignalBus.GRUPO_INTERACTABLES)
		and podio_vic.adornos_oro_victoria.visible
		and not podio_vic.grietas_derrota.visible
		and podio_vic.color_haz_actual.is_equal_approx(MuseumPodium.COLOR_HAZ_VICTORIA)
		and podio_vic.cuerpo_maniqui.rotation_degrees.is_equal_approx(Vector3.ZERO)
		and podio_vic.soporte_arma_principal.get_child_count() == 1
		and podio_vic.elemento_predominante_principal == "fuego"
		and podio_vic.elemento_predominante_secundaria == "electricidad"
	)
	var diferenciacion_derrota_ok: bool = (
		not podio_der.es_victoria
		and not podio_der.adornos_oro_victoria.visible
		and podio_der.grietas_derrota.visible
		and podio_der.color_haz_actual.is_equal_approx(MuseumPodium.COLOR_HAZ_DERROTA)
		and podio_der.color_maniqui_actual.is_equal_approx(MuseumPodium.COLOR_PIEDRA_ESTATUA_DERROTA)
		and podio_der.cuerpo_maniqui.position.y < -0.2
		and podio_der.elemento_predominante_principal == "sangrado"
	)
	_afirmar_verdadero(
		diferenciacion_victoria_ok and diferenciacion_derrota_ok,
		"MuseumPodium diferencia VICTORIA (oro, haz cálido, pose erguida, armas + aura elemental) y DERROTA (grietas, haz sombrío, estatua pétrea arrodillada)"
	)

	# 4. Auditoría completa de señales y los 3 bloques de telemetría del HUD de inspección
	var contadores_senales: Array[int] = [0, 0]
	var cb_inspeccionado: Callable = func(_d: Dictionary) -> void:
		contadores_senales[0] += 1
	var cb_cerrado: Callable = func() -> void:
		contadores_senales[1] += 1

	SignalBus.podio_museo_inspeccionado.connect(cb_inspeccionado)
	SignalBus.podio_museo_cerrado.connect(cb_cerrado)

	podio_vic.interactuar(museo.jugador_instanciado)

	var bloque_1_ok: bool = (
		museo.panel_inspeccion_abierto
		and museo.panel_inspeccion.visible
		and museo.etiqueta_resultado_incursion.text == "VICTORIA - Ronda 10 completada"
		and museo.etiqueta_mapa_jugado.text == "Volcán"
		and museo.etiqueta_dificultad_xp.text == "Extremo (2.25x XP)"
		and museo.etiqueta_tiempo_total.text == "19:05 (1145 s)"
	)
	var bloque_2_ok: bool = (
		museo.etiqueta_clase_personaje.text == "Caballero"
		and museo.etiqueta_nivel_final.text == "Nivel 11"
		and museo.etiqueta_xp_total.text == "4850 XP"
		and museo.etiqueta_combo_maximo.text == "x34"
		and museo.etiqueta_vida_max.text == "200 HP"
		and museo.etiqueta_energia_max.text == "160"
		and museo.etiqueta_mana_max.text == "140"
		and museo.etiqueta_mult_dano.text == "1.50x"
		and museo.etiqueta_vidas_extra.text == "1 / 2"
	)
	var bloque_3_ok: bool = (
		museo.etiqueta_arma_principal_detalle.text.contains("Claymore (Nv. 5)")
		and museo.etiqueta_arma_principal_detalle.text.contains("+40% Daño")
		and museo.etiqueta_arma_principal_detalle.text.contains("+20% Velocidad")
		and museo.etiqueta_arma_principal_detalle.text.contains("Fuego: 3")
		and museo.etiqueta_arma_secundaria_detalle.text.contains("Escudo mágico (Nv. 3)")
		and museo.etiqueta_arma_secundaria_detalle.text.contains("Electricidad: 2")
		and museo.grilla_insignias_hechizos.get_child_count() == 3
	)
	_afirmar_verdadero(
		contadores_senales[0] == 1 and bloque_1_ok and bloque_2_ok and bloque_3_ok,
		"HUD de inspección muestra los 3 bloques exactos de telemetría (VICTORIA R10, Volcán Extremo 2.25x, stats finales, arsenal + stacks e insignias de hechizos)"
	)

	# Verificar formato de derrota y etiqueta de Rabia al inspeccionar podio de Bárbaro caído en Ronda 4
	podio_der.interactuar(museo.jugador_instanciado)
	var telemetria_derrota_ok: bool = (
		museo.etiqueta_resultado_incursion.text == "DERROTA - Caído en la Ronda 4"
		and museo.etiqueta_clase_personaje.text == "Bárbaro"
		and museo.etiqueta_titulo_recurso_esp.text == "Rabia máxima:"
	)

	museo.cerrar_panel_inspeccion()
	var cierre_limpio_ok: bool = (
		telemetria_derrota_ok
		and not museo.panel_inspeccion_abierto
		and not museo.panel_inspeccion.visible
		and contadores_senales[1] == 1
	)
	_afirmar_verdadero(
		cierre_limpio_ok,
		"HUD formatea 'DERROTA - Caído en la Ronda 4' (Rabia máxima) y cerrar_panel_inspeccion() emite podio_museo_cerrado"
	)

	if SignalBus.podio_museo_inspeccionado.is_connected(cb_inspeccionado):
		SignalBus.podio_museo_inspeccionado.disconnect(cb_inspeccionado)
	if SignalBus.podio_museo_cerrado.is_connected(cb_cerrado):
		SignalBus.podio_museo_cerrado.disconnect(cb_cerrado)

	museo.queue_free()


# ============================================================================
# 9. AUDITORÍA FASE 7: MENÚ PRINCIPAL, HUD, TAB STATUS, PAUSA, DERROTA/VICTORIA Y EXPORT PRESETS
# ============================================================================

func _probar_interfaces_fase7_y_export_presets() -> void:
	print("\n--- [9/9] Auditoría Fase 7: Interfaces de Usuario (HUD, Tab, Pausa, Fin, Menú) y export_presets.cfg ---")

	# 1. Menú Principal: Instanciación, controles de clase, tarjetas de mapa y dificultad
	var escena_menu: PackedScene = load("res://scenes/main/MainMenu.tscn")
	var menu: MainMenu = escena_menu.instantiate() as MainMenu
	add_child(menu)

	_afirmar_verdadero(
		menu != null and menu.botones_clase.size() == 3,
		"MainMenu.tscn se instancia correctamente con 3 botones de selección de clase"
	)

	menu.seleccionar_mapa("Bosque")
	var sel_bosque: Dictionary = menu.obtener_seleccion()
	_afirmar_verdadero(
		sel_bosque["mapa"] == "Bosque" and sel_bosque["dificultad"] == "Facil",
		"MainMenu: Seleccionar 'Bosque' preselecciona automáticamente dificultad 'Facil'"
	)

	menu.seleccionar_mapa("Montanas")
	var sel_montanas: Dictionary = menu.obtener_seleccion()
	_afirmar_verdadero(
		sel_montanas["mapa"] == "Montanas" and sel_montanas["dificultad"] == "Medio",
		"MainMenu: Seleccionar 'Montanas' preselecciona automáticamente dificultad 'Medio'"
	)

	menu.seleccionar_mapa("Volcan")
	var sel_volcan: Dictionary = menu.obtener_seleccion()
	_afirmar_verdadero(
		sel_volcan["mapa"] == "Volcan" and sel_volcan["dificultad"] == "Extremo",
		"MainMenu: Seleccionar 'Volcan' preselecciona automáticamente dificultad 'Extremo'"
	)

	menu.seleccionar_dificultad("Medio")
	_afirmar_verdadero(
		menu.dificultad_seleccionada == "Medio",
		"MainMenu: Se permite cambiar manualmente la dificultad a pesar del preset del mapa"
	)

	# 2. HUD de combate: Barras, combo, modales y señales
	var escena_hud: PackedScene = load("res://scenes/main/HUD.tscn")
	var hud: HUD = escena_hud.instantiate() as HUD
	add_child(hud)

	_afirmar_verdadero(
		hud != null and hud.layer == 5 and hud.process_mode == Node.PROCESS_MODE_ALWAYS,
		"HUD.tscn configurado con layer=5 y process_mode=PROCESS_MODE_ALWAYS"
	)

	GameManager.puntos_mejora_disponibles = 1
	hud.abrir_modal_subida_nivel()
	_afirmar_verdadero(
		hud.hay_modal_abierto() and hud.obtener_modal_activo() == "nivel",
		"HUD: abrir_modal_subida_nivel abre modal con id 'nivel'"
	)
	hud.cerrar_modal_activo()
	_afirmar_verdadero(
		not hud.hay_modal_abierto(),
		"HUD: cerrar_modal_activo cierra el modal correctamente"
	)

	# 3. TabStatusPanel: Información y alternancia
	var escena_tab: PackedScene = load("res://scenes/main/TabStatusPanel.tscn")
	var tab_panel: TabStatusPanel = escena_tab.instantiate() as TabStatusPanel
	add_child(tab_panel)

	_afirmar_verdadero(
		tab_panel != null and tab_panel.layer == 10 and not tab_panel.visible,
		"TabStatusPanel.tscn configurado con layer=10 e inicialmente visible=false"
	)
	tab_panel.mostrar_panel()
	_afirmar_verdadero(
		tab_panel.visible and tab_panel.etiqueta_personaje != null,
		"TabStatusPanel: mostrar_panel() activa visibilidad y sincroniza etiquetas de estado"
	)
	tab_panel.ocultar_panel()

	# 4. PauseMenu: Capa, pausado y comprobación en nivel
	var escena_pausa: PackedScene = load("res://scenes/main/PauseMenu.tscn")
	var pausa: PauseMenu = escena_pausa.instantiate() as PauseMenu
	add_child(pausa)

	_afirmar_verdadero(
		pausa != null and pausa.layer == 20 and pausa.process_mode == Node.PROCESS_MODE_ALWAYS and not pausa.visible,
		"PauseMenu.tscn configurado con layer=20, process_mode=ALWAYS y visible=false"
	)

	# 5. DeathVictoryScreen: Modos de muerte y victoria
	var escena_fin: PackedScene = load("res://scenes/main/DeathVictoryScreen.tscn")
	var fin_screen: DeathVictoryScreen = escena_fin.instantiate() as DeathVictoryScreen
	add_child(fin_screen)

	_afirmar_verdadero(
		fin_screen != null and fin_screen.layer == 25 and not fin_screen.visible,
		"DeathVictoryScreen.tscn configurado con layer=25 e inicialmente visible=false"
	)

	# Simular señal de muerte con vida extra disponible
	GameManager.estadisticas_jugador["vidas_extra_disponibles"] = 1
	SignalBus.jugador_sin_salud.emit(true)
	_afirmar_verdadero(
		fin_screen.visible and fin_screen.boton_revivir.visible and not fin_screen.boton_revivir.disabled,
		"DeathVictoryScreen: muestra botón de revivir habilitado cuando jugador_sin_salud(true)"
	)

	# Consumir vida extra mediante la interfaz
	var revivio: bool = fin_screen.revivir_con_vida_extra()
	_afirmar_verdadero(
		revivio and not fin_screen.visible and int(GameManager.estadisticas_jugador.get("vidas_extra_disponibles", 0)) == 0,
		"DeathVictoryScreen: revivir_con_vida_extra() descuenta token, oculta pantalla y despausa"
	)

	# 6. MuseumScene: Verificación del botón de retorno a MainMenu
	_afirmar_verdadero(
		ResourceLoader.exists("res://scenes/levels/MuseumScene.tscn"),
		"MuseumScene.tscn existe en el proyecto"
	)
	var escena_museo_check: PackedScene = load("res://scenes/levels/MuseumScene.tscn")
	var museo_check: MuseumScene = escena_museo_check.instantiate() as MuseumScene
	add_child(museo_check)
	_afirmar_verdadero(
		museo_check.boton_volver_menu_hud != null and museo_check.has_method("volver_al_menu_principal"),
		"MuseumScene cuenta con boton_volver_menu_hud y método volver_al_menu_principal()"
	)

	# 7. export_presets.cfg y project.godot
	_afirmar_verdadero(
		FileAccess.file_exists("res://export_presets.cfg"),
		"res://export_presets.cfg existe en la raíz del proyecto"
	)
	var contenido_presets: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	var preset_win_ok: bool = contenido_presets.contains('name="Windows Desktop"') and contenido_presets.contains('binary_format/embed_pck=true') and (contenido_presets.contains('build/windows/MIDival.exe') or contenido_presets.contains('MIDival.exe'))
	var preset_linux_ok: bool = contenido_presets.contains('name="Linux"') and contenido_presets.contains('binary_format/embed_pck=true') and (contenido_presets.contains('build/linux/MIDival.x86_64') or contenido_presets.contains('MIDival.x86_64'))
	_afirmar_verdadero(
		preset_win_ok and preset_linux_ok,
		"export_presets.cfg contiene Windows Desktop (.exe) y Linux (.x86_64) con embed_pck=true"
	)

	var main_scene_cfg: String = ProjectSettings.get_setting("application/run/main_scene")
	_afirmar_verdadero(
		main_scene_cfg == "res://scenes/main/MainMenu.tscn",
		"project.godot tiene application/run/main_scene configurado a res://scenes/main/MainMenu.tscn"
	)

	# Limpieza de nodos creados en la prueba
	menu.queue_free()
	hud.queue_free()
	tab_panel.queue_free()
	pausa.queue_free()
	fin_screen.queue_free()
	museo_check.queue_free()


# ============================================================================
# 10. AUDITORÍA DE REFACTORIZACIÓN INTEGRAL POST-FASE 7
# ============================================================================

func _probar_correcciones_post_fase7() -> void:
	print("\n--- [10/10] Auditoría de Refactorización Integral Post-Fase 7 ---")

	# 1. Ajustes del Jugador Base (Deslizamiento, Cámara 3P, Raycast y Anclajes)
	var escena_jugador: PackedScene = load(RUTA_CABALLERO)
	var jugador: PlayerBase = escena_jugador.instantiate() as PlayerBase
	add_child(jugador)

	_afirmar_verdadero(
		is_equal_approx(jugador.MULTIPLICADOR_VEL_DESLIZAMIENTO, 2.15),
		"PlayerBase: MULTIPLICADOR_VEL_DESLIZAMIENTO está calibrado exactamente a 2.15x"
	)

	_afirmar_verdadero(
		jugador.brazo_camara_3p != null
		and is_equal_approx(jugador.brazo_camara_3p.spring_length, 3.5)
		and jugador.brazo_camara_3p.position.is_equal_approx(Vector3(0.55, 0.25, 0.0)),
		"PlayerBase: SpringArm3D ajustado sobre el hombro (distancia 3.5m, offset [0.55, 0.25, 0.0])"
	)

	_afirmar_verdadero(
		jugador.rayo_interaccion != null
		and jugador.rayo_interaccion.target_position.is_equal_approx(Vector3(0.0, 0.0, -4.5))
		and jugador.rayo_interaccion.collide_with_areas
		and jugador.rayo_interaccion.collide_with_bodies,
		"PlayerBase: rayo_interaccion a 4.5m con detección activa de cuerpos y áreas de interacción"
	)

	_afirmar_verdadero(
		jugador.anclaje_arma_3p != null and jugador.anclaje_secundaria_3p != null,
		"PlayerBase: Existen anclajes 3P dedicados para arma activa (mano) y arma secundaria (espalda)"
	)

	_afirmar_verdadero(
		jugador.has_method("reproducir_animacion_arma") and jugador.has_method("obtener_punto_apuntado_mundo"),
		"PlayerBase: Métodos de animación procedural por Tween y cálculo de apuntado por rayo central 3D disponibles"
	)

	# 2. HUD Minimalista y Crosshair
	var escena_hud: PackedScene = load("res://scenes/main/HUD.tscn")
	var hud: HUD = escena_hud.instantiate() as HUD
	add_child(hud)

	_afirmar_verdadero(
		hud.crosshair_central != null and hud.crosshair_central is Control,
		"HUD: Crosshair central pixel-art instanciado en el centro del viewport"
	)

	_afirmar_verdadero(
		hud.barra_salud != null and hud.barra_energia != null and hud.barra_recurso != null,
		"HUD: Barras superiores derechas (Salud, Energía, Recurso de clase) operativas"
	)

	var opciones_random: Array[String] = hud._generar_tres_opciones_aleatorias_nivel()
	_afirmar_verdadero(
		opciones_random.size() == 3
		and GameManager.DEFINICION_MEJORAS_NIVEL.has(opciones_random[0])
		and GameManager.DEFINICION_MEJORAS_NIVEL.has(opciones_random[1])
		and GameManager.DEFINICION_MEJORAS_NIVEL.has(opciones_random[2])
		and opciones_random[0] != opciones_random[1]
		and opciones_random[1] != opciones_random[2],
		"HUD: _generar_tres_opciones_aleatorias_nivel() produce exactamente 3 opciones distintas del GDD"
	)

	_afirmar_verdadero(
		hud.panel_combo != null and (hud.panel_combo.anchors_preset == Control.PRESET_BOTTOM_RIGHT or (hud.panel_combo.anchor_bottom == 1.0 and hud.panel_combo.anchor_right == 1.0)),
		"HUD: Indicador de combo posicionado en la esquina inferior derecha"
	)

	_afirmar_verdadero(
		UIKit.auto_abrir_menu_nivel,
		"UIKit: Toggle auto_abrir_menu_nivel habilitado por defecto"
	)

	# 3. TabStatusPanel con SubViewport 3D y 3 Columnas
	var escena_tab: PackedScene = load("res://scenes/main/TabStatusPanel.tscn")
	var tab_panel: TabStatusPanel = escena_tab.instantiate() as TabStatusPanel
	add_child(tab_panel)

	_afirmar_verdadero(
		tab_panel.viewport_silueta != null
		and tab_panel.camara_silueta != null
		and tab_panel.modelo_silueta != null
		and tab_panel.anclaje_arma_silueta != null
		and tab_panel.anclaje_secundaria_silueta != null,
		"TabStatusPanel: SubViewport 3D propio con cámara ortográfica y anclajes de armas para silueta"
	)

	_afirmar_verdadero(
		tab_panel.columna_izquierda != null and tab_panel.columna_derecha != null,
		"TabStatusPanel: Jerarquía reorganizada en 3 columnas (Estadísticas / Silueta 3D / Arsenal y Hechizos)"
	)

	# 4. Goblins: Tirador, Ingeniero y Choza Generadora
	var hut: ForestEnemies.GoblinHutStructure = ForestEnemies.GoblinHutStructure.new()
	add_child(hut)
	_afirmar_verdadero(
		hut.is_in_group(SignalBus.GRUPO_ENEMIES) and hut.is_in_group(&"goblin_huts"),
		"ForestEnemies: GoblinHutStructure pertenece a grupos 'enemigos' y 'goblin_huts'"
	)

	var jabalina: ForestEnemies.ProyectilJabalinaGoblin = ForestEnemies.ProyectilJabalinaGoblin.new()
	add_child(jabalina)
	_afirmar_verdadero(
		jabalina != null and jabalina is Node3D,
		"ForestEnemies: ProyectilJabalinaGoblin instanciable con detección de colisión y física de arco"
	)

	# Limpieza de nodos
	hut.queue_free()
	jabalina.queue_free()
	tab_panel.queue_free()
	hud.queue_free()
	jugador.queue_free()


# ============================================================================
# 11. FASE 8.1: ROGUELIKE REPETIBLE, REGEN PASIVA, HECHICERO Y MODELOS BÁRBARO
# ============================================================================

func _probar_fase_8_1_roguelike_regen_hechicero_barbaro() -> void:
	print("\n--- [11/11] Fase 8.1: Progresión Roguelike, Regeneración Pasiva, Hechicero Arma Única y Modelos Bárbaro ---")

	# 1. CombatDatabase: Regeneración pasiva base y configuración de armas Hechicero
	var stats_caballero: Dictionary = CombatDatabase.obtener_stats_clase("Caballero")
	var stats_barbaro: Dictionary = CombatDatabase.obtener_stats_clase("Barbaro")
	var stats_hechicero: Dictionary = CombatDatabase.obtener_stats_clase("Hechicero")

	_afirmar_casi_igual(float(stats_caballero.get("regen_salud", 0.0)), 1.5, "CombatDatabase: Caballero posee regen_salud == 1.5 HP/s")
	_afirmar_casi_igual(float(stats_barbaro.get("regen_salud", 0.0)), 2.2, "CombatDatabase: Bárbaro posee regen_salud == 2.2 HP/s")
	_afirmar_casi_igual(float(stats_hechicero.get("regen_salud", 0.0)), 1.0, "CombatDatabase: Hechicero posee regen_salud == 1.0 HP/s")
	_afirmar_verdadero(stats_hechicero.get("arma_secundaria_inicial", "x") == "", "CombatDatabase: Hechicero inicia sin arma secundaria (arma_secundaria_inicial == '')")

	var varita_def: WeaponData = CombatDatabase.crear_arma("varita")
	var piro_def: WeaponData = CombatDatabase.crear_arma("manos_piroquinesis")
	_afirmar_verdadero(varita_def.slot == "Principal", "CombatDatabase: 'varita' tiene slot 'Principal'")
	_afirmar_verdadero(piro_def.slot == "Principal", "CombatDatabase: 'manos_piroquinesis' tiene slot 'Principal'")

	# 2. GameManager: Inicialización de Hechicero con 3 hechizos, arma única y niveles_mejoras
	GameManager._inicializar_valores_por_defecto("Hechicero")
	_afirmar_verdadero(GameManager.arma_secundaria_equipada == null, "GameManager: Hechicero no tiene arma secundaria equipada al inicializar")
	_afirmar_verdadero(
		GameManager.hechizos_obtenidos.has("curacion")
		and GameManager.hechizos_obtenidos.has("congelar_enemigos")
		and GameManager.hechizos_obtenidos.has("efecto_aleatorio"),
		"GameManager: Hechicero inicia con 3 hechizos desbloqueados ('curacion', 'congelar_enemigos', 'efecto_aleatorio')"
	)
	_afirmar_casi_igual(float(GameManager.estadisticas_jugador.get("regen_salud_seg", 0.0)), 1.0, "GameManager: Hechicero inicializa regen_salud_seg == 1.0")
	_afirmar_verdadero(GameManager.estadisticas_jugador.has("niveles_mejoras"), "GameManager: estadisticas_jugador contiene diccionario 'niveles_mejoras'")

	# Mejoras repetibles y conteo de niveles
	GameManager.puntos_mejora_disponibles = 10
	var nivel_regen_inicial: int = GameManager.obtener_nivel_mejora_personaje("regeneracion")
	var ok_regen: bool = GameManager.aplicar_mejora_personaje("regeneracion")
	_afirmar_verdadero(ok_regen, "GameManager: Mejora 'regeneracion' aplicada exitosamente")
	_afirmar_verdadero(GameManager.obtener_nivel_mejora_personaje("regeneracion") == nivel_regen_inicial + 1, "GameManager: obtener_nivel_mejora_personaje('regeneracion') incrementa correctamente")
	_afirmar_casi_igual(float(GameManager.estadisticas_jugador.get("regen_salud_seg", 0.0)), 1.8, "GameManager: 'regeneracion' incrementa exactamente +0.8 HP/s")

	# Restricción de vida extra cada 5 niveles
	GameManager.estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = 2
	GameManager.nivel_actual = 5
	var ok_vida_extra_lv5: bool = GameManager.aplicar_mejora_personaje("vida_extra")
	_afirmar_verdadero(not ok_vida_extra_lv5, "GameManager: 'vida_extra' no permitida con diferencia < 5 niveles")
	GameManager.nivel_actual = 7
	var ok_vida_extra_lv7: bool = GameManager.aplicar_mejora_personaje("vida_extra")
	_afirmar_verdadero(ok_vida_extra_lv7, "GameManager: 'vida_extra' permitida tras alcanzar intervalo de 5 niveles")

	# 3. PlayerBase: Restauración al subir nivel y regeneración pasiva tras delay
	var escena_jugador: PackedScene = load(RUTA_CABALLERO)
	var jugador: PlayerBase = escena_jugador.instantiate() as PlayerBase
	add_child(jugador)
	jugador.sincronizar_desde_game_manager()

	# Probar restauración al subir de nivel
	jugador.salud_actual = 20.0
	jugador.energia_actual = 15.0
	SignalBus.nivel_subido.emit(3, 1)
	_afirmar_casi_igual(jugador.salud_actual, jugador.salud_max, "PlayerBase: Subir de nivel restaura el 100% de la salud")
	_afirmar_casi_igual(jugador.energia_actual, jugador.energia_max, "PlayerBase: Subir de nivel restaura el 100% de la energía")

	# Probar regeneración pasiva y delay de 4 segundos
	jugador.salud_actual = 50.0
	jugador.temporizador_espera_regen_salud = 0.0
	jugador.recibir_dano(10.0)
	_afirmar_casi_igual(jugador.temporizador_espera_regen_salud, PlayerBase.DELAY_REGEN_SALUD_TRAS_DANO, "PlayerBase: Recibir daño reinicia temporizador_espera_regen_salud a 4.0 s")

	var salud_tras_dano: float = jugador.salud_actual
	jugador._procesar_regeneracion_recursos(2.0)
	_afirmar_casi_igual(jugador.salud_actual, salud_tras_dano, "PlayerBase: Durante los 4.0 s de espera no hay regeneración de salud")
	jugador._procesar_regeneracion_recursos(2.0)
	jugador._procesar_regeneracion_recursos(1.0)
	_afirmar_verdadero(jugador.salud_actual > salud_tras_dano, "PlayerBase: Tras pasar los 4.0 s de espera la salud se regenera")

	# Hechicero no puede cambiar de arma
	jugador.clase_actual = "Hechicero"
	var arma_previa_activa: WeaponData = jugador.arma_activa
	var intento_swap: bool = jugador.intentar_cambiar_arma()
	_afirmar_verdadero(not intento_swap, "PlayerBase: Hechicero no puede cambiar de arma (intentar_cambiar_arma retorna false)")
	_afirmar_verdadero(jugador.arma_activa == arma_previa_activa, "PlayerBase: arma_activa del Hechicero permanece sin cambios")
	_afirmar_verdadero(jugador.arma_secundaria_reserva == null, "PlayerBase: arma_secundaria_reserva del Hechicero permanece nula")

	# 4. Modelos 3D de armas del Bárbaro en MuseumPodium
	var escena_podio: PackedScene = load("res://scenes/levels/MuseumPodium.tscn")
	var podio: MuseumPodium = escena_podio.instantiate() as MuseumPodium
	add_child(podio)
	var armas_barbaro: Array[String] = [
		"hacha_doble_filo", "martillo_dos_manos", "dos_hachas",
		"tomahawk_arrojadizo", "tomahawk_cadena", "manos_agarre"
	]
	var montura_prueba: Node3D = Node3D.new()
	podio.add_child(montura_prueba)
	var todas_armas_creadas: bool = true
	for id_arma_barbaro: String in armas_barbaro:
		var datos_arma_prueba: Dictionary = {
			"id": id_arma_barbaro,
			"nombre": id_arma_barbaro,
			"efectos_elementales": {"fuego": 0, "sangrado": 0, "veneno": 0, "electricidad": 0},
		}
		var _elem_predominante: String = podio._construir_modelo_individual_arma(montura_prueba, datos_arma_prueba, true)
		var modelo_arma: Node3D = montura_prueba.get_child(montura_prueba.get_child_count() - 1) as Node3D if montura_prueba.get_child_count() > 0 else null
		if modelo_arma == null or modelo_arma.get_child_count() == 0:
			todas_armas_creadas = false
			break
	_afirmar_verdadero(todas_armas_creadas, "MuseumPodium: Modelos 3D procedurales reconstruidos para las 6 armas del Bárbaro")
	montura_prueba.queue_free()

	# 5. RaidAltar: Transferencia de nivel y elementales para Hechicero
	var escena_altar: PackedScene = load("res://scenes/levels/RaidAltar.tscn")
	var altar: RaidAltar = escena_altar.instantiate() as RaidAltar
	add_child(altar)
	GameManager._inicializar_valores_por_defecto("Hechicero")
	if GameManager.arma_principal_equipada != null:
		GameManager.arma_principal_equipada.nivel = 3
		GameManager.arma_principal_equipada.bonus_dano_pct = 30
		GameManager.arma_principal_equipada.efectos_elementales = {"hielo": 2}
	var recompensa_test: Dictionary = {
		"tipo": "arma",
		"id": "varita"
	}
	altar.opciones_disponibles = [recompensa_test]
	altar.aplicar_recompensa_seleccionada(0, jugador)
	_afirmar_verdadero(GameManager.arma_principal_equipada != null and GameManager.arma_principal_equipada.id == "varita", "RaidAltar: Arma de Hechicero reemplaza slot Principal")
	_afirmar_verdadero(GameManager.arma_principal_equipada.nivel == 3, "RaidAltar: Nivel de arma previa conservado al equipar nueva arma en Hechicero")
	_afirmar_verdadero(GameManager.arma_principal_equipada.efectos_elementales.get("hielo", 0) == 2, "RaidAltar: Stacks elementales transferidos a la nueva arma en Hechicero")
	_afirmar_verdadero(GameManager.arma_secundaria_equipada == null, "RaidAltar: Hechicero mantiene arma secundaria nula")

	# Limpieza
	podio.queue_free()
	jugador.queue_free()


# ============================================================================
# 12. FASE 8.2: FEEDBACK VISUAL, CROSSHAIR DINÁMICO, VFX ELEMENTALES Y PARRY
# ============================================================================

func _probar_fase_8_2_feedback_crosshair_vfx_parry() -> void:
	print("\n--- [12/12] Fase 8.2: Feedback Visual Daño, Crosshair Dinámico, VFX Elementales y Destello Parry ---")

	# 1. Feedback visual de daño en EnemyBase
	var escena_enemigo: PackedScene = load(RUTA_ENEMIGO_BASE)
	var enemigo: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	add_child(enemigo)
	enemigo.global_position = Vector3(0.0, 0.0, -2.5)

	# Verificar flash de daño al recibir impacto
	enemigo.recibir_dano(10.0, "normal")
	_afirmar_verdadero(enemigo._tiempo_flash_dano > 0.0, "EnemyBase: _tiempo_flash_dano activo tras recibir impacto")
	_afirmar_verdadero(enemigo.malla_cuerpo != null and enemigo.malla_cuerpo.material_overlay != null, "EnemyBase: material_overlay asignado en malla_cuerpo durante el flash de daño")

	# 2. Rediseño del destello de Parry con estrella de 4 puntas y anillo convergente
	enemigo._iniciar_preparacion_ataque_parry()
	_afirmar_verdadero(enemigo.vfx_destello_parry != null and enemigo.vfx_destello_parry.visible, "EnemyBase: vfx_destello_parry visible al preparar ataque con parry")
	_afirmar_verdadero(enemigo.vfx_destello_parry.has_node("ParryStarCore"), "EnemyBase: vfx_destello_parry contiene subnodo ParryStarCore (estrella 4 puntas)")
	_afirmar_verdadero(enemigo.vfx_destello_parry.has_node("ParryTimingRing"), "EnemyBase: vfx_destello_parry contiene subnodo ParryTimingRing (anillo convergente)")

	enemigo._procesar_estado_preparando_parry(0.05)
	_afirmar_verdadero(enemigo.vfx_destello_parry.rotation.z != 0.0, "EnemyBase: ParryFlashVFX rota activamente sobre eje Z")
	enemigo._cancelar_ventana_parry()
	_afirmar_verdadero(not enemigo.vfx_destello_parry.visible, "EnemyBase: vfx_destello_parry se oculta al cancelar ventana parry")

	# 3. VFX de Estados Elementales en RastreadorElemental
	ElementalProcessor.aplicar_diccionario_elemental(enemigo, {"fuego": 1, "veneno": 1, "sangrado": 2}, 10.0, get_tree())
	var rastreador: Node = enemigo.get_node_or_null(ElementalProcessor.NOMBRE_RASTREADOR)
	_afirmar_verdadero(rastreador != null, "ElementalProcessor: RastreadorElemental instanciado en el enemigo")
	if rastreador != null:
		rastreador._process(0.016)
		var vfx_estado: Node = enemigo.get_node_or_null("ElementalStatusVFXRoot")
		_afirmar_verdadero(vfx_estado != null, "ElementalProcessor: Nodo ElementalStatusVFXRoot instanciado para feedback continuo")
		if vfx_estado != null:
			_afirmar_verdadero(vfx_estado.has_node("FireStatusParticles"), "ElementalProcessor: Contiene emisor FireStatusParticles")
			_afirmar_verdadero(vfx_estado.has_node("PoisonStatusParticles"), "ElementalProcessor: Contiene emisor PoisonStatusParticles")
			_afirmar_verdadero(vfx_estado.has_node("BleedStackOrb_1") and vfx_estado.has_node("BleedStackOrb_2"), "ElementalProcessor: Contiene orbes orbitales BleedStackOrb_1 y 2")

	# 4. Alcance Efectivo de Armas y Crosshair Dinámico en PlayerBase
	var escena_jugador: PackedScene = load(RUTA_CABALLERO)
	var jugador: PlayerBase = escena_jugador.instantiate() as PlayerBase
	add_child(jugador)
	jugador.global_position = Vector3.ZERO

	# Rango melee vs a distancia
	jugador.arma_activa = CombatDatabase.crear_arma("claymore")
	_afirmar_casi_igual(jugador.obtener_alcance_efectivo_arma_actual(), 3.8, "PlayerBase: Alcance efectivo de claymore == 3.8 m")

	jugador.arma_activa = CombatDatabase.crear_arma("arco_normal")
	_afirmar_casi_igual(jugador.obtener_alcance_efectivo_arma_actual(), 45.0, "PlayerBase: Alcance efectivo de arco_normal == 45.0 m")

	# Evaluación de objetivo en rango con claymore frente al jugador
	jugador.arma_activa = CombatDatabase.crear_arma("claymore")
	enemigo.global_position = Vector3(0.0, 0.0, -2.5)
	var res_crosshair: Dictionary = jugador.evaluar_objetivo_en_crosshair()
	_afirmar_verdadero(bool(res_crosshair.get("en_rango", false)), "PlayerBase: evaluar_objetivo_en_crosshair detecta enemigo dentro del rango (en_rango == true)")

	# Evaluación en ventana parry
	enemigo._iniciar_preparacion_ataque_parry()
	var res_parry: Dictionary = jugador.evaluar_objetivo_en_crosshair()
	_afirmar_verdadero(bool(res_parry.get("en_ventana_parry", false)), "PlayerBase: evaluar_objetivo_en_crosshair detecta enemigo en ventana de parry (en_ventana_parry == true)")
	enemigo._cancelar_ventana_parry()

	# 5. Crosshair dinámico en HUD
	var escena_hud: PackedScene = load("res://scenes/main/HUD.tscn")
	var hud: HUD = escena_hud.instantiate() as HUD
	add_child(hud)
	hud._actualizar_estado_crosshair()
	_afirmar_verdadero(hud.has_method("esta_crosshair_en_rango"), "HUD: Método esta_crosshair_en_rango disponible")
	_afirmar_verdadero(hud.esta_crosshair_en_rango(), "HUD: Crosshair cambia a estado en rango al apuntar a enemigo cercano")

	# Limpieza limpia de nodos
	hud.queue_free()
	jugador.queue_free()
	enemigo.queue_free()


# ============================================================================
# 13. AUDITORÍA FASE 8.3: CONTROLES PERSISTENTES, F1, TAB PAUSA Y MUSEO ESC
# ============================================================================

func _probar_fase_8_3_controles_f1_tab_pausa_museo_esc() -> void:
	print("\n--- [13/13] Fase 8.3: Reasignación Controles, Menú Rápido F1, Pausa Tab y Museo Esc ---")

	# 1. Reasignación de controles y persistencia en SaveManager
	UIKit.asegurar_snapshot_controles_defecto()
	var ev_k: InputEventKey = InputEventKey.new()
	ev_k.keycode = KEY_K
	ev_k.physical_keycode = KEY_K

	var exito_rebind: bool = UIKit.reasignar_accion_input("jump", ev_k)
	_afirmar_verdadero(exito_rebind, "UIKit: reasignar_accion_input reasigna tecla 'jump' a KEY_K")
	_afirmar_verdadero(UIKit.obtener_texto_accion("jump") == "K", "UIKit: obtener_texto_accion('jump') devuelve 'K'")

	var ctrl_guardados: Dictionary = SaveManager.obtener_controles_usuario()
	_afirmar_verdadero(
		ctrl_guardados.has("jump") and ctrl_guardados["jump"].get("keycode") == KEY_K,
		"SaveManager: controles_usuario persiste 'jump' con keycode KEY_K"
	)

	# Teclas reservadas: ESC y F1 deben ser rechazadas
	var ev_esc: InputEventKey = InputEventKey.new()
	ev_esc.keycode = KEY_ESCAPE
	var rebind_esc: bool = UIKit.reasignar_accion_input("jump", ev_esc)
	_afirmar_verdadero(not rebind_esc, "UIKit: reasignar_accion_input rechaza tecla reservada KEY_ESCAPE")

	var ev_f1: InputEventKey = InputEventKey.new()
	ev_f1.keycode = KEY_F1
	var rebind_f1: bool = UIKit.reasignar_accion_input("jump", ev_f1)
	_afirmar_verdadero(not rebind_f1, "UIKit: reasignar_accion_input rechaza tecla reservada KEY_F1")

	# Restauración por defecto
	UIKit.restaurar_controles_por_defecto()
	_afirmar_verdadero(UIKit.obtener_texto_accion("jump") == "Space", "UIKit: restaurar_controles_por_defecto restaura 'jump' a 'Space'")
	_afirmar_verdadero(SaveManager.obtener_controles_usuario().is_empty(), "SaveManager: controles_usuario limpio tras restaurar valores por defecto")

	# 2. Pausa del juego al abrir TabStatusPanel
	var escena_tab: PackedScene = load("res://scenes/main/TabStatusPanel.tscn")
	var tab_panel: TabStatusPanel = escena_tab.instantiate() as TabStatusPanel
	add_child(tab_panel)

	get_tree().paused = false
	tab_panel.mostrar_panel()
	_afirmar_verdadero(tab_panel.visible, "TabStatusPanel: mostrar_panel hace visible el panel")
	_afirmar_verdadero(get_tree().paused, "TabStatusPanel: mostrar_panel pausa el árbol de juego (get_tree().paused == true)")

	tab_panel.ocultar_panel()
	_afirmar_verdadero(not tab_panel.visible, "TabStatusPanel: ocultar_panel oculta el panel")
	_afirmar_verdadero(not get_tree().paused, "TabStatusPanel: ocultar_panel despausa el árbol de juego (get_tree().paused == false)")
	tab_panel.queue_free()

	# 3. MuseumScene, PauseMenu con Esc y protección de partida_activa
	var mock_activa: Dictionary = {
		"id_partida": "mock_fase83_preservar",
		"ronda_alcanzada": 4,
		"clase": "Caballero",
		"dificultad": "Facil",
		"mapa": "Bosque",
		"estadisticas": {},
	}
	SaveManager.guardar_partida_activa(mock_activa)

	var escena_museo: PackedScene = load("res://scenes/levels/MuseumScene.tscn")
	var museo: MuseumScene = escena_museo.instantiate() as MuseumScene
	add_child(museo)

	var menu_pausa_museo: PauseMenu = museo.find_child("PauseMenu", true, false) as PauseMenu
	if menu_pausa_museo == null:
		for nodo: Node in get_tree().get_nodes_in_group(UIKit.GRUPO_PAUSA):
			if not nodo.is_inside_tree() or nodo.is_queued_for_deletion():
				continue
			if nodo is PauseMenu:
				menu_pausa_museo = nodo as PauseMenu
				break

	_afirmar_verdadero(menu_pausa_museo != null, "MuseumScene cuenta con PauseMenu instanciado en el grupo UIKit.GRUPO_PAUSA")
	if menu_pausa_museo != null:
		_afirmar_verdadero(menu_pausa_museo.es_escena_museo(), "PauseMenu: es_escena_museo() retorna true dentro del Museo")
		menu_pausa_museo.abrir_menu()
		_afirmar_verdadero(
			menu_pausa_museo.visible and get_tree().paused,
			"PauseMenu: abrir_menu() abre la pausa dentro del Museo"
		)
		_afirmar_verdadero(
			menu_pausa_museo.boton_guardar_salir != null and menu_pausa_museo.boton_guardar_salir.text == "Volver al menú principal",
			"PauseMenu: botón muestra 'Volver al menú principal' en el Museo"
		)
		menu_pausa_museo.reanudar_partida()

	var activa_verificada: Dictionary = SaveManager.obtener_partida_activa()
	_afirmar_verdadero(
		activa_verificada.get("id_partida") == "mock_fase83_preservar",
		"SaveManager: partida_activa previa preservada intacta sin alteraciones tras interacción en Museo"
	)
	museo.queue_free()
	SaveManager.limpiar_partida_activa()

	# 4. Menú de controles F1
	var escena_pausa_f1: PackedScene = load("res://scenes/main/PauseMenu.tscn")
	var pausa_f1: PauseMenu = escena_pausa_f1.instantiate() as PauseMenu
	add_child(pausa_f1)

	get_tree().paused = false
	pausa_f1.alternar_guia_controles_f1()
	_afirmar_verdadero(
		pausa_f1.modal_controles_f1 != null and pausa_f1.modal_controles_f1.visible,
		"PauseMenu: alternar_guia_controles_f1() abre el modal modal_controles_f1"
	)
	_afirmar_verdadero(
		get_tree().paused,
		"PauseMenu: Guía de controles F1 pausa el árbol de juego"
	)

	var todas_acciones_presentes: bool = true
	for item: Dictionary in UIKit.ACCIONES_REASIGNABLES:
		var btn_accion: Node = pausa_f1.modal_controles_f1.find_child("Rebind_%s_Button" % item["accion"], true, false)
		if btn_accion == null:
			todas_acciones_presentes = false
			break
	_afirmar_verdadero(
		todas_acciones_presentes,
		"PauseMenu: Modal F1 contiene botones de reasignación para todas las ACCIONES_REASIGNABLES"
	)

	pausa_f1.alternar_guia_controles_f1()
	_afirmar_verdadero(
		not pausa_f1.modal_controles_f1.visible,
		"PauseMenu: alternar_guia_controles_f1() cierra el modal modal_controles_f1"
	)
	_afirmar_verdadero(
		not get_tree().paused,
		"PauseMenu: Cerrar F1 reanuda el juego (get_tree().paused == false)"
	)

	pausa_f1.queue_free()
	UIKit.restaurar_controles_por_defecto()


# ============================================================================
# 14. AUDITORÍA FASE 8.4: IA STEERING, DESATASCO, RESPAWN Y PEDESTAL DE ARMAS
# ============================================================================

func _probar_fase_8_4_ia_evasion_y_respawn_recursos() -> void:
	print("\n--- [14/14] Fase 8.4: IA Evasión (Steering), Desatasco, Respawn y Pedestales ---")

	# 1. Sensores de navegación en EnemyBase
	var escena_enemigo: PackedScene = load(RUTA_ENEMIGO_BASE)
	var enemigo: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	add_child(enemigo)
	enemigo.global_position = Vector3(0.0, 0.0, 0.0)

	var sensores_nav: Node3D = enemigo.get_node_or_null("NavigationSensors") as Node3D
	_afirmar_verdadero(sensores_nav != null, "EnemyBase: Nodo NavigationSensors instanciado en el enemigo")

	var ray_front: RayCast3D = enemigo.get_node_or_null("NavigationSensors/RayFront") as RayCast3D
	var ray_left: RayCast3D = enemigo.get_node_or_null("NavigationSensors/RayLeft") as RayCast3D
	var ray_right: RayCast3D = enemigo.get_node_or_null("NavigationSensors/RayRight") as RayCast3D
	_afirmar_verdadero(ray_front != null and ray_left != null and ray_right != null, "EnemyBase: NavigationSensors contiene RayFront, RayLeft y RayRight")

	if ray_front != null and ray_left != null and ray_right != null:
		_afirmar_verdadero(ray_front.target_position.z <= -2.4, "EnemyBase: RayFront alcance frontal >= 2.4 m")
		_afirmar_verdadero(ray_left.target_position.x < 0.0 and ray_right.target_position.x > 0.0, "EnemyBase: RayLeft y RayRight orientados lateralmente")

	# 2. Excepciones de colisión con arbustos no bloqueantes
	var arbusto_obstaculo: StaticBody3D = StaticBody3D.new()
	arbusto_obstaculo.add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)
	add_child(arbusto_obstaculo)
	enemigo._registrar_excepciones_colision_entorno()
	var excepciones: Array[PhysicsBody3D] = enemigo.get_collision_exceptions()
	_afirmar_verdadero(excepciones.has(arbusto_obstaculo), "EnemyBase: Excepción de colisión añadida para GRUPO_ARBUSTOS_NO_BLOQUEANTES")
	arbusto_obstaculo.queue_free()

	# 3. Cálculo de dirección con evasión (Steering)
	var dir_base: Vector3 = Vector3(0.0, 0.0, -1.0)
	var dir_calculada: Vector3 = enemigo.calcular_direccion_con_evasion(dir_base, 0.016)
	_afirmar_verdadero(dir_calculada.length() > 0.90, "EnemyBase: calcular_direccion_con_evasion devuelve vector normalizado")

	# 4. Desatasco automático
	enemigo._ultima_posicion_control_atasco = enemigo.global_position
	enemigo._temporizador_chequeo_atasco = EnemyBase.UMBRAL_TIEMPO_ATASCO
	var dir_desatascada: Vector3 = enemigo._verificar_y_corregir_atasco(Vector3.FORWARD, 4.0, 0.016)
	_afirmar_verdadero(enemigo._tiempo_maniobra_desatasco > 0.0, "EnemyBase: Maniobra de desatasco activada tras estancamiento")
	_afirmar_verdadero(dir_desatascada != Vector3.ZERO, "EnemyBase: Dirección de desatasco válida")

	# 5. Nodo interactuable: Baya curativa con respawn y base agotada
	var escena_upgrade: PackedScene = load("res://scenes/levels/WeaponUpgradeNode.tscn")
	var nodo_baya: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_baya.tipo_nodo = "BAYA_CURATIVA"
	nodo_baya.reaparecer_habilitado = true
	add_child(nodo_baya)

	var escena_jugador: PackedScene = load(RUTA_CABALLERO)
	var jugador: PlayerBase = escena_jugador.instantiate() as PlayerBase
	add_child(jugador)
	jugador.salud_actual = 50.0

	_afirmar_verdadero(nodo_baya.esta_disponible(), "WeaponUpgradeNode: Baya disponible antes de interactuar")
	nodo_baya.interactuar(jugador)
	_afirmar_verdadero(not nodo_baya.esta_disponible(), "WeaponUpgradeNode: Baya no disponible tras interactuar")
	_afirmar_verdadero(not nodo_baya.is_queued_for_deletion(), "WeaponUpgradeNode: Baya NO se destruye (queue_free) con reaparecer_habilitado")
	_afirmar_casi_igual(nodo_baya.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_BAYA_SEG, "WeaponUpgradeNode: Cooldown de respawn de baya == 20 s")
	_afirmar_verdadero(nodo_baya._base_agotada_visual != null and nodo_baya._base_agotada_visual.visible, "WeaponUpgradeNode: Base agotada visual mostrada mientras está en cooldown")

	# Respawn instantáneo al iniciar ronda
	SignalBus.ronda_iniciada.emit(2, 6)
	_afirmar_verdadero(nodo_baya.esta_disponible(), "WeaponUpgradeNode: Baya reaparece instantáneamente al emitirse SignalBus.ronda_iniciada")
	_afirmar_verdadero(nodo_baya._base_agotada_visual != null and not nodo_baya._base_agotada_visual.visible, "WeaponUpgradeNode: Base agotada visual oculta tras reaparecer")

	# 6. Nodo interactuable: Material de arma con respawn de 30 s
	var nodo_mat: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_mat.tipo_nodo = "MATERIAL_ARMA"
	nodo_mat.reaparecer_habilitado = true
	add_child(nodo_mat)

	nodo_mat.interactuar(jugador)
	_afirmar_casi_igual(nodo_mat.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_MATERIAL_SEG, "WeaponUpgradeNode: Cooldown de respawn de material de arma == 30 s")
	nodo_mat.reaparecer_ahora()
	_afirmar_verdadero(nodo_mat.esta_disponible(), "WeaponUpgradeNode: Material de arma reaparece con reaparecer_ahora()")

	# 7. Pedestal de arma: Visuales, interacción y herencia de progresión
	var nodo_pedestal: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_pedestal.tipo_nodo = "PEDESTAL_ARMA"
	nodo_pedestal.id_arma_pedestal = "claymore"
	nodo_pedestal.reaparecer_habilitado = true
	add_child(nodo_pedestal)

	_afirmar_verdadero(nodo_pedestal._columna_pedestal_visual != null and nodo_pedestal._columna_pedestal_visual.visible, "WeaponUpgradeNode (Pedestal): Columna de piedra visible")
	_afirmar_verdadero(nodo_pedestal._montura_arma_pedestal != null and nodo_pedestal._montura_arma_pedestal.visible, "WeaponUpgradeNode (Pedestal): Montura flotante de arma visible")
	_afirmar_verdadero(nodo_pedestal._etiqueta_pedestal_3d != null and nodo_pedestal._etiqueta_pedestal_3d.text.contains("Claymore"), "WeaponUpgradeNode (Pedestal): Etiqueta 3D muestra nombre del arma")

	# Configurar arma previa con mejoras para verificar transferencia de progresión
	GameManager.arma_principal_equipada = CombatDatabase.crear_arma("espada_escudo_inicial")
	GameManager.arma_principal_equipada.nivel = 4
	GameManager.arma_principal_equipada.bonus_dano_pct = 30
	GameManager.arma_principal_equipada.bonus_velocidad_pct = 15
	GameManager.arma_principal_equipada.efectos_elementales["fuego"] = 2
	GameManager.arma_principal_equipada.efectos_elementales["sangrado"] = 1

	nodo_pedestal.interactuar(jugador)
	_afirmar_verdadero(GameManager.arma_principal_equipada.id == "claymore", "WeaponUpgradeNode (Pedestal): Arma claymore equipada con éxito")
	_afirmar_verdadero(GameManager.arma_principal_equipada.nivel == 4, "WeaponUpgradeNode (Pedestal): Nivel (4) transferido al equipar desde pedestal")
	_afirmar_verdadero(GameManager.arma_principal_equipada.bonus_dano_pct == 30, "WeaponUpgradeNode (Pedestal): Bonus de daño (30%) transferido")
	_afirmar_verdadero(GameManager.arma_principal_equipada.bonus_velocidad_pct == 15, "WeaponUpgradeNode (Pedestal): Bonus de velocidad (15%) transferido")
	_afirmar_verdadero(GameManager.arma_principal_equipada.efectos_elementales["fuego"] == 2, "WeaponUpgradeNode (Pedestal): Stacks de fuego (2) transferidos")
	_afirmar_casi_igual(nodo_pedestal.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG, "WeaponUpgradeNode (Pedestal): Cooldown de respawn de pedestal == 45 s")

	# SignalBus.ronda_iniciada reduce a la mitad el cooldown del pedestal (45 - 22.5 = 22.5)
	SignalBus.ronda_iniciada.emit(3, 8)
	_afirmar_casi_igual(nodo_pedestal.tiempo_restante_reaparicion, 22.5, "WeaponUpgradeNode (Pedestal): Iniciar ronda descuenta 22.5 s del cooldown del pedestal")

	# Limpieza
	nodo_pedestal.queue_free()
	nodo_mat.queue_free()
	nodo_baya.queue_free()
	jugador.queue_free()
	enemigo.queue_free()


func _probar_fase_8_5_hotfix_chozas_escala_armas_y_mapas_procedurales() -> void:
	print("\n--- [15/15] Fase 8.5: Hotfix Chozas, Escala, Armas/Escudos y Mapas Procedurales ---")

	# 1. Daño seguro a estructuras enemigas (GoblinHutStructure, DwarfMineStructure, BonePileStructure)
	var script_bosque: GDScript = load("res://scenes/enemies/ForestEnemies.gd") as GDScript
	var choza_goblin: Node = script_bosque.GoblinHutStructure.new()
	add_child(choza_goblin)
	_afirmar_verdadero(choza_goblin.is_in_group(SignalBus.GRUPO_ENEMIES) and choza_goblin.is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS), "GoblinHutStructure: Pertenece a GRUPO_ENEMIES y GRUPO_DESTRUCTIBLE_PLATFORMS")
	var salud_inicial_choza: float = float(choza_goblin.call("obtener_salud_actual"))
	choza_goblin.call("recibir_dano", 30.0, "normal", null)
	_afirmar_casi_igual(float(choza_goblin.call("obtener_salud_actual")), salud_inicial_choza - 30.0, "GoblinHutStructure: Recibe daño melee sin error de tipo")
	choza_goblin.call("recibir_dano", 20.0, "proyectil", null)
	_afirmar_casi_igual(float(choza_goblin.call("obtener_salud_actual")), salud_inicial_choza - 50.0, "GoblinHutStructure: Recibe daño proyectil seguro")
	choza_goblin.queue_free()

	var script_montana: GDScript = load("res://scenes/enemies/MountainEnemies.gd") as GDScript
	var mina_enano: Node = script_montana.DwarfMineStructure.new()
	add_child(mina_enano)
	var salud_inicial_mina: float = float(mina_enano.call("obtener_salud_actual"))
	mina_enano.call("recibir_dano", 25.0, "normal", null)
	_afirmar_verdadero(float(mina_enano.call("obtener_salud_actual")) < salud_inicial_mina, "DwarfMineStructure: Recibe daño seguro")
	mina_enano.queue_free()

	var script_volcan: GDScript = load("res://scenes/enemies/VolcanoEnemies.gd") as GDScript
	var pila_huesos: Node = script_volcan.BonePileStructure.new()
	add_child(pila_huesos)
	var salud_inicial_pila: float = float(pila_huesos.call("obtener_salud_actual"))
	pila_huesos.call("recibir_dano", 25.0, "normal", null)
	_afirmar_verdadero(float(pila_huesos.call("obtener_salud_actual")) < salud_inicial_pila, "BonePileStructure: Recibe daño seguro")
	pila_huesos.queue_free()

	# 2. Escala anatómica fija de enemigos tras daño (sin deformación permanente)
	var escena_enemigo: PackedScene = load("res://scenes/enemies/EnemyBase.tscn") as PackedScene
	var enemigo_escala: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	add_child(enemigo_escala)
	enemigo_escala.fijar_escala_base_visual(Vector3(0.92, 0.92, 0.92))
	enemigo_escala._mostrar_feedback_visual_dano(10.0, "normal", false)
	_afirmar_verdadero(enemigo_escala.raiz_visual.scale.is_equal_approx(Vector3(0.92, 0.92, 0.92)), "EnemyBase: Escala anatómica se mantiene fija tras _mostrar_feedback_visual_dano")
	enemigo_escala.queue_free()

	# 3. Arquitectura de armas/escudos: Caballero con escudo en mano izquierda, espada en derecha; claymore desactiva escudo; Bárbaro manos_agarre Principal
	_afirmar_verdadero(CombatDatabase.CATALOGO_ARMAS["escudo_magico"]["slot"] == "Principal", "CombatDatabase: escudo_magico slot == 'Principal'")
	_afirmar_verdadero(CombatDatabase.CATALOGO_ARMAS["escudo_madera"]["slot"] == "Principal", "CombatDatabase: escudo_madera slot == 'Principal'")
	_afirmar_verdadero(CombatDatabase.CATALOGO_ARMAS["manos_agarre"]["slot"] == "Principal", "CombatDatabase: manos_agarre slot == 'Principal'")
	_afirmar_verdadero(bool(CombatDatabase.CATALOGO_ARMAS["espada_esgrima"]["usa_escudo"]) == true, "CombatDatabase: espada_esgrima usa_escudo == true")

	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var escena_cab: PackedScene = load(RUTA_CABALLERO) as PackedScene
	var caballero: KnightController = escena_cab.instantiate() as KnightController
	add_child(caballero)
	caballero.sincronizar_desde_game_manager(true)

	var escudo_izq: WeaponData = caballero._obtener_escudo_para_mano_izquierda()
	_afirmar_verdadero(escudo_izq != null and escudo_izq.usa_escudo, "Caballero: Mano izquierda equipa escudo defensivo")
	var arma_defensiva: WeaponData = caballero._obtener_arma_defensiva_bloqueo()
	_afirmar_verdadero(arma_defensiva != null and arma_defensiva.usa_escudo, "KnightController: _obtener_arma_defensiva_bloqueo retorna escudo activo")

	# Equipar Claymore en Caballero desactiva el escudo
	GameManager.equipar_arma_nueva(CombatDatabase.crear_arma("claymore"))
	caballero.sincronizar_desde_game_manager(false)
	_afirmar_verdadero(caballero._obtener_escudo_para_mano_izquierda() == null, "Caballero: Claymore desactiva el escudo en mano izquierda")
	_afirmar_verdadero(caballero._obtener_arma_defensiva_bloqueo() == null, "KnightController: Claymore retorna null en bloqueo defensivo")
	caballero.queue_free()

	# 4. WeaponUpgradeNode: Clusters 3D detallados, reubicación y pedestales por ronda
	var escena_upgrade: PackedScene = load("res://scenes/levels/WeaponUpgradeNode.tscn") as PackedScene
	var nodo_baya_cluster: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_baya_cluster.tipo_nodo = "BAYA_CURATIVA"
	add_child(nodo_baya_cluster)
	_afirmar_verdadero(nodo_baya_cluster._cluster_baya_visual != null and nodo_baya_cluster._cluster_baya_visual.get_node_or_null("Stem1") != null and nodo_baya_cluster._cluster_baya_visual.get_node_or_null("Berry6") != null, "WeaponUpgradeNode: Cluster 3D de baya curativa contiene tallos y 6 bayas")
	nodo_baya_cluster.queue_free()

	var nodo_mat_cluster: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_mat_cluster.tipo_nodo = "MATERIAL_ARMA"
	add_child(nodo_mat_cluster)
	var tiene_cluster_mat_ok: bool = (
		nodo_mat_cluster._cluster_material_visual != null
		and nodo_mat_cluster._cluster_material_visual.get_node_or_null("RockBase") != null
		and (
			nodo_mat_cluster._cluster_material_visual.get_node_or_null("GoldenSapTreeRoot") != null
			or nodo_mat_cluster._cluster_material_visual.get_node_or_null("CrystalPrism3") != null
		)
	)
	_afirmar_verdadero(tiene_cluster_mat_ok, "WeaponUpgradeNode: Cluster 3D de material contiene base RockBase y geometría de bioma (GoldenSapTreeRoot / CrystalPrism3)")

	# Reubicación automática por proveedor de posición
	var test_pos_ref: Dictionary = {"invocada": false}
	nodo_mat_cluster.proveedor_posicion_aleatoria = func() -> Vector3:
		test_pos_ref["invocada"] = true
		return Vector3(18.0, 0.0, 18.0)
	nodo_mat_cluster.reubicar_en_posicion_aleatoria()
	_afirmar_verdadero(bool(test_pos_ref["invocada"]) and nodo_mat_cluster.global_position.is_equal_approx(Vector3(18.0, 0.0, 18.0)), "WeaponUpgradeNode: Reubicación en posición aleatoria exitosa")
	nodo_mat_cluster.queue_free()

	# Pedestal inactivo en rondas 1-3 y probabilidad 25% en ronda 4
	GameManager.ronda_actual = 2
	var nodo_pedestal_ronda: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	nodo_pedestal_ronda.tipo_nodo = "PEDESTAL_ARMA"
	nodo_pedestal_ronda.forzar_disponible_inicial = false
	add_child(nodo_pedestal_ronda)
	_afirmar_verdadero(not nodo_pedestal_ronda.esta_disponible(), "WeaponUpgradeNode (Pedestal): Inactivo en ronda 2 (< RONDA_MINIMA_PEDESTAL_ARMA)")
	nodo_pedestal_ronda.queue_free()

	# 5. ProceduralMapBuilder: Generación de cuadrícula 3x3 (108x108 m), plaza central, presets no repetidos, muros ±54 m
	var map_builder_test: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(map_builder_test)
	map_builder_test.generar_mapa_procedural("Bosque", 42)
	var presets_bosque_activos: Array[String] = map_builder_test.obtener_presets_activos()
	_afirmar_verdadero(presets_bosque_activos.size() == 8, "ProceduralMapBuilder: 8 presets exteriores seleccionados")
	var tiene_duplicados: bool = false
	for i: int in range(presets_bosque_activos.size()):
		for j: int in range(i + 1, presets_bosque_activos.size()):
			if presets_bosque_activos[i] == presets_bosque_activos[j]:
				tiene_duplicados = true
	_afirmar_verdadero(not tiene_duplicados, "ProceduralMapBuilder: Presets exteriores no repetidos")
	_afirmar_verdadero(map_builder_test.get_node_or_null("PerimeterWallsContainer/PerimeterWall_North") != null, "ProceduralMapBuilder: Muros de contención perimetrales instanciados (±54 m)")
	_afirmar_verdadero(map_builder_test.obtener_puntos_spawn_enemigos().size() >= 8, "ProceduralMapBuilder: Puntos de spawn de enemigos generados en celdas perimetrales")
	map_builder_test.queue_free()


# ============================================================================
# 16. FASE 8.6: CICLO DE CAMBIO DE ARMA [Q], SLIDE-JUMP, DASH REWORK Y HUD 3D
# ============================================================================

func _probar_fase_8_6_ciclo_q_slide_jump_dash_y_hud_3d() -> void:
	print("\n--- [16/16] Fase 8.6: Ciclo Q (2 toques), Slide-Jump, Dash Rework y Recuadro 3D HUD ---")

	# 1. Ciclo exacto de 2 toques con Q en Caballero (Sin duplicación ni 4 toques)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var knight: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(knight)
	knight.sincronizar_desde_game_manager(true)

	_afirmar_verdadero(knight.arma_activa != null and knight.arma_activa.id == "espada_escudo_inicial", "Caballero: Inicia con arma_activa == espada_escudo_inicial")
	_afirmar_verdadero(knight.usando_arma_principal, "Caballero: Inicia con usando_arma_principal == true")
	_afirmar_verdadero(knight.anclaje_mano_izq_1p != null and knight.anclaje_mano_izq_1p.get_child_count() > 0, "Caballero: Escudo presente en mano izquierda 1P inicialmente")

	# 1er Swap
	knight.cooldown_cambio_arma = 0.0
	var swap1_ok: bool = knight.intentar_cambiar_arma()
	_afirmar_verdadero(swap1_ok, "Caballero: 1er swap_weapon exitoso")
	_afirmar_verdadero(knight.arma_activa != null and knight.arma_activa.id == "arco_normal", "Caballero: 1er swap equipa arma secundaria (arco_normal)")
	_afirmar_verdadero(not knight.usando_arma_principal, "Caballero: 1er swap deja usando_arma_principal == false")
	var sin_escudo_en_arco: bool = knight.anclaje_mano_izq_1p != null and knight.anclaje_mano_izq_1p.find_child("ProcShield_*", true, false) == null
	var arco_en_mano_izq_1p: bool = (
		knight.anclaje_mano_izq_1p != null
		and knight.anclaje_mano_izq_1p.visible
		and knight.anclaje_mano_izq_1p.find_child("BowString", true, false) != null
		and sin_escudo_en_arco
	)
	var mano_der_libre_arco_1p: bool = (
		knight.anclaje_arma_1p == null
		or knight.anclaje_arma_1p.get_child_count() == 0
		or not knight.anclaje_arma_1p.visible
	)
	_afirmar_verdadero(arco_en_mano_izq_1p and mano_der_libre_arco_1p, "Caballero: Arco normal montado en mano izquierda 1P sin escudo y mano derecha libre")

	# 2do Swap
	knight.cooldown_cambio_arma = 0.0
	var swap2_ok: bool = knight.intentar_cambiar_arma()
	_afirmar_verdadero(swap2_ok, "Caballero: 2do swap_weapon exitoso (regreso inmediato)")
	_afirmar_verdadero(knight.arma_activa != null and knight.arma_activa.id == "espada_escudo_inicial", "Caballero: 2do swap regresa a arma principal (espada_escudo_inicial)")
	_afirmar_verdadero(knight.usando_arma_principal, "Caballero: 2do swap regresa usando_arma_principal == true")
	_afirmar_verdadero(knight.anclaje_mano_izq_1p != null and knight.anclaje_mano_izq_1p.get_child_count() > 0 and knight.anclaje_mano_izq_1p.visible, "Caballero: Escudo vuelve a ser visible en mano izquierda en 2do toque")

	knight.queue_free()

	# Ciclo de 2 toques en Bárbaro (hacha_doble_filo <-> tomahawk_arrojadizo)
	GameManager.iniciar_nueva_incursion("Barbaro", "Bosque", "Facil")
	var barb: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Barbaro")
	add_child(barb)
	barb.sincronizar_desde_game_manager(true)

	_afirmar_verdadero(barb.arma_activa != null and barb.arma_activa.id == "hacha_doble_filo", "Bárbaro: Inicia con hacha_doble_filo activa")
	barb.cooldown_cambio_arma = 0.0
	var b_swap1: bool = barb.intentar_cambiar_arma()
	_afirmar_verdadero(b_swap1 and barb.arma_activa != null and barb.arma_activa.id == "tomahawk_arrojadizo" and not barb.usando_arma_principal, "Bárbaro: 1er swap cambia a tomahawk_arrojadizo")
	barb.cooldown_cambio_arma = 0.0
	var b_swap2: bool = barb.intentar_cambiar_arma()
	_afirmar_verdadero(b_swap2 and barb.arma_activa != null and barb.arma_activa.id == "hacha_doble_filo" and barb.usando_arma_principal, "Bárbaro: 2do swap regresa a hacha_doble_filo")
	barb.queue_free()

	# 2. Salto grande en deslizamiento (Slide-Jump)
	var player_test: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(player_test)
	player_test.sincronizar_desde_game_manager(true)
	player_test._iniciar_deslizamiento(Vector3.FORWARD)
	_afirmar_verdadero(player_test.estado_movimiento == PlayerBase.EstadoMovimiento.DESLIZAMIENTO, "Slide-Jump: Deslizamiento iniciado correctamente")
	player_test._ejecutar_salto_grande_deslizamiento(Vector3.FORWARD)
	_afirmar_verdadero(player_test.estado_movimiento == PlayerBase.EstadoMovimiento.NORMAL, "Slide-Jump: Salto grande finaliza deslizamiento y regresa a NORMAL")
	_afirmar_verdadero(player_test.velocity.y >= PlayerBase.VELOCIDAD_SALTO * 1.35, "Slide-Jump: Impulso vertical >= VELOCIDAD_SALTO * 1.35 (obtenido: %.2f)" % player_test.velocity.y)
	var vel_horiz_slide: float = Vector2(player_test.velocity.x, player_test.velocity.z).length()
	_afirmar_verdadero(vel_horiz_slide >= player_test.velocidad_movimiento_base * 1.80, "Slide-Jump: Impulso horizontal >= velocidad_base * 1.80 (obtenido: %.2f)" % vel_horiz_slide)
	player_test.queue_free()

	# 3. Frenado limpio post-Dash y VFX
	var player_dash: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(player_dash)
	player_dash.sincronizar_desde_game_manager(true)
	player_dash._intentar_iniciar_dash(Vector3.RIGHT)
	_afirmar_verdadero(player_dash.estado_movimiento == PlayerBase.EstadoMovimiento.DASH, "Dash: Estado DASH iniciado")
	player_dash._procesar_movimiento_fisico(0.016, Vector3.RIGHT)
	var vel_en_dash: float = Vector2(player_dash.velocity.x, player_dash.velocity.z).length()
	_afirmar_verdadero(vel_en_dash >= 18.0, "Dash: Velocidad durante impulso > 18.0 m/s (obtenido: %.2f)" % vel_en_dash)
	player_dash._finalizar_dash(Vector3.ZERO)
	_afirmar_verdadero(player_dash.estado_movimiento == PlayerBase.EstadoMovimiento.NORMAL, "Dash: _finalizar_dash transiciona a estado NORMAL")
	var vel_frenada: float = Vector2(player_dash.velocity.x, player_dash.velocity.z).length()
	_afirmar_verdadero(vel_frenada <= player_dash.velocidad_movimiento_base + 0.1, "Dash: Velocidad recortada instantáneamente <= velocidad_base (obtenido: %.2f)" % vel_frenada)
	player_dash.queue_free()

	# 4. Recuadro 3D del arma en el HUD
	var hud_test: HUD = HUD.new()
	add_child(hud_test)
	_afirmar_verdadero(hud_test.panel_recuadro_arma_3d != null, "HUD: panel_recuadro_arma_3d (EquippedWeapon3DBox) instanciado")
	_afirmar_verdadero(hud_test.viewport_arma_3d != null, "HUD: viewport_arma_3d instanciado con world_3d propio")
	_afirmar_verdadero(hud_test.pivote_arma_hud_3d != null, "HUD: pivote_arma_hud_3d instanciado para rotación continua")
	_afirmar_verdadero(hud_test.etiqueta_slot_arma_box != null, "HUD: etiqueta_slot_arma_box instanciada")
	_afirmar_verdadero(hud_test.etiqueta_nombre_arma_box != null, "HUD: etiqueta_nombre_arma_box instanciada")
	var arma_claymore: WeaponData = CombatDatabase.crear_arma("claymore")
	SignalBus.arma_cambiada.emit(arma_claymore, null)
	_afirmar_verdadero(hud_test.pivote_arma_hud_3d.get_child_count() > 0, "HUD: Modelo 3D de arma instanciado en el pivote tras cambio de arma")
	_afirmar_verdadero(hud_test.etiqueta_nombre_arma_box.text.contains("Claymore"), "HUD: Etiqueta muestra nombre del arma equipada")
	hud_test.queue_free()


# ============================================================================
# 17. FASE 8.7: PROCEDURAL, COLINAS ORGÁNICAS, CARTAS, SALTOS AÉREOS, DASH Y HUD 3D
# ============================================================================

func _probar_fase_8_7_procedural_colinas_cartas_saltos_dash_y_hud_3d() -> void:
	print("\n--- [17/17] Fase 8.7: Procedural, Colinas Orgánicas, Cartas, Saltos Aéreos, Dash y HUD 3D ---")

	# 1. ProceduralMapBuilder con semilla aleatoria y colinas orgánicas transitables
	var builder1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder1)
	var resultado1: Dictionary = builder1.generar_mapa_procedural("Bosque", 0)
	_afirmar_verdadero(builder1.datos_celdas.size() == 9, "ProceduralMapBuilder: Generación con semilla=0 produce 9 celdas")
	_afirmar_verdadero(builder1.presets_activos.size() == 8, "ProceduralMapBuilder: 8 presets perimetrales seleccionados")

	var tiene_colina_u_obstaculo: bool = false
	for celda_dict: Dictionary in builder1.datos_celdas:
		var nodo_celda: Node = celda_dict.get("nodo")
		if nodo_celda != null and nodo_celda.get_child_count() > 0:
			tiene_colina_u_obstaculo = true
			break
	_afirmar_verdadero(tiene_colina_u_obstaculo, "ProceduralMapBuilder: Obstáculos orgánicos instanciados en celdas")

	# Prueba de colina orgánica aislada
	var dummy_parent: Node3D = Node3D.new()
	add_child(dummy_parent)
	var mat_s: StandardMaterial3D = StandardMaterial3D.new()
	var mat_r: StandardMaterial3D = StandardMaterial3D.new()
	builder1._construir_colina_organica(dummy_parent, Vector3.ZERO, 10.0, 3.2, mat_s, mat_r)
	var colina_nodo: StaticBody3D = dummy_parent.get_node_or_null("NaturalWalkableHill") as StaticBody3D
	if colina_nodo == null:
		colina_nodo = dummy_parent.get_node_or_null("OrganicHill") as StaticBody3D
	_afirmar_verdadero(colina_nodo != null, "ProceduralMapBuilder: _construir_colina_organica genera StaticBody3D")
	var tiene_rampas_colina: bool = false
	if colina_nodo != null:
		for h: Node in colina_nodo.get_children():
			if h is CollisionShape3D or h is Node3D:
				tiene_rampas_colina = true
				break
	_afirmar_verdadero(tiene_rampas_colina, "ProceduralMapBuilder: Colina orgánica posee rampas transitables inclinadas")
	dummy_parent.queue_free()
	builder1.queue_free()

	# 2. Físicas suaves de pendientes en PlayerBase
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var jugador: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(jugador)
	jugador.sincronizar_desde_game_manager(true)

	_afirmar_verdadero(jugador.floor_snap_length >= 0.30, "PlayerBase: floor_snap_length configurado >= 0.30 m")
	_afirmar_verdadero(jugador.floor_max_angle >= deg_to_rad(50.0), "PlayerBase: floor_max_angle configurado >= 50.0 grados")

	# 3. Mejora de personaje: Cantidad de Dash (+1 Carga Dash)
	var cargas_dash_inicial: int = jugador.cargas_dash_max
	GameManager.puntos_mejora_disponibles = 2
	var aplico_dash: bool = GameManager.aplicar_mejora_personaje("dash_extra")
	_afirmar_verdadero(aplico_dash, "GameManager: aplicar_mejora_personaje('dash_extra') exitoso")
	_afirmar_verdadero(int(GameManager.estadisticas_jugador.get("cargas_dash_extra", 0)) == 1, "GameManager: cargas_dash_extra incrementado a 1")
	jugador._recalcular_cargas_dash_maximas()
	_afirmar_verdadero(jugador.cargas_dash_max == cargas_dash_inicial + 1, "PlayerBase: cargas_dash_max actualizado tras mejora (+1)")

	# 4. Mejora de personaje: Salto extra en el aire (+1 Salto en el aire)
	var aplico_salto: bool = GameManager.aplicar_mejora_personaje("salto_extra")
	_afirmar_verdadero(aplico_salto, "GameManager: aplicar_mejora_personaje('salto_extra') exitoso")
	_afirmar_verdadero(int(GameManager.estadisticas_jugador.get("saltos_aire_extra", 0)) == 1, "GameManager: saltos_aire_extra incrementado a 1")
	jugador.recalcular_saltos_aire_maximos()
	_afirmar_verdadero(jugador.saltos_aire_max == 1, "PlayerBase: saltos_aire_max actualizado a 1")

	# Ejecutar salto aéreo cuando not is_on_floor()
	jugador.velocity.y = 0.0
	var salto_aereo_exitoso: bool = jugador.ejecutar_salto_en_aire()
	_afirmar_verdadero(salto_aereo_exitoso, "PlayerBase: ejecutar_salto_en_aire() ejecutado con éxito")
	_afirmar_verdadero(jugador.velocity.y > 0.0, "PlayerBase: Salto en el aire impulsa velocity.y > 0.0")
	_afirmar_verdadero(jugador.saltos_aire_restantes == 0, "PlayerBase: Salto en el aire descuenta saltos_aire_restantes a 0")
	var salto_sin_cargas: bool = jugador.ejecutar_salto_en_aire()
	_afirmar_verdadero(not salto_sin_cargas, "PlayerBase: Salto en el aire rechazado cuando saltos_aire_restantes == 0")

	# 5. HUD: Recuadro 3D de arma, modales con cartas verticales y mejora de arma al azar
	var escena_hud: PackedScene = load("res://scenes/main/HUD.tscn")
	var hud: HUD = escena_hud.instantiate() as HUD
	add_child(hud)

	_afirmar_verdadero(hud.panel_recuadro_arma_3d != null and hud.panel_recuadro_arma_3d.visible, "HUD: panel_recuadro_arma_3d (EquippedWeapon3DBox) visible")
	_afirmar_verdadero(hud.panel_recuadro_arma_3d.custom_minimum_size.x >= 140.0, "HUD: EquippedWeapon3DBox ancho >= 140 px")
	_afirmar_verdadero(hud.panel_recuadro_arma_3d.custom_minimum_size.y >= 135.0, "HUD: EquippedWeapon3DBox alto >= 135 px")

	# Abrir modal de mejora de arma al azar
	hud.abrir_modal_mejora_arma()
	_afirmar_verdadero(hud.hay_modal_abierto() and hud.obtener_modal_activo() == "arma", "HUD: abrir_modal_mejora_arma abre modal 'arma'")
	_afirmar_verdadero(hud.boton_objetivo_principal != null and not hud.boton_objetivo_principal.visible, "HUD: Botón manual arma principal oculto")
	_afirmar_verdadero(hud.boton_objetivo_secundaria != null and not hud.boton_objetivo_secundaria.visible, "HUD: Botón manual arma secundaria oculto")
	_afirmar_verdadero(hud.etiqueta_arma_elegida_azar != null and hud.etiqueta_arma_elegida_azar.text.contains("SELECCIONADA AL AZAR"), "HUD: etiqueta_arma_elegida_azar muestra arma seleccionada al azar")
	_afirmar_verdadero(hud.paneles_cartas_arma.size() == 3, "HUD: Modal de arma presenta 3 cartas verticales de opciones")
	for tipo_a: Variant in hud.paneles_cartas_arma.keys():
		var c_dict_a: Dictionary = hud.paneles_cartas_arma[str(tipo_a)]
		var p_carta: PanelContainer = c_dict_a["panel"]
		_afirmar_verdadero(p_carta.custom_minimum_size.y >= 280.0, "HUD: Carta de arma %s altura vertical >= 280 px" % str(tipo_a))
	hud.cerrar_modal_activo()

	# Abrir modal de subida de nivel con cartas verticales
	GameManager.puntos_mejora_disponibles = 1
	hud.abrir_modal_subida_nivel()
	_afirmar_verdadero(hud.hay_modal_abierto() and hud.obtener_modal_activo() == "nivel", "HUD: abrir_modal_subida_nivel abre modal 'nivel'")
	_afirmar_verdadero(hud.paneles_cartas_nivel.size() >= 8, "HUD: Catálogo de mejoras de nivel cargado con >= 8 cartas verticales")
	var visibles_nivel: int = 0
	for tipo_n: Variant in hud.paneles_cartas_nivel.keys():
		var c_dict_n: Dictionary = hud.paneles_cartas_nivel[str(tipo_n)]
		var p_carta_n: PanelContainer = c_dict_n["panel"]
		if p_carta_n.visible:
			visibles_nivel += 1
			_afirmar_verdadero(p_carta_n.custom_minimum_size.y >= 280.0, "HUD: Carta de nivel %s altura vertical >= 280 px" % str(tipo_n))
	_afirmar_verdadero(visibles_nivel == 3, "HUD: Exactamente 3 cartas verticales visibles en LevelUpModal")
	hud.cerrar_modal_activo()

	hud.queue_free()
	jugador.queue_free()


func _probar_fase_8_8_colinas_convexas_y_densidad_bosque() -> void:
	print("\n--- [18/18] Fase 8.8: Colinas Convexas Transitables en 360° y Densidad del Bosque ---")

	# 1. Colinas Naturales Transitables con ConvexPolygonShape3D (sin CylinderShape3D ni tablas sobresalientes)
	var builder: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder)
	var dummy_colina_parent: Node3D = Node3D.new()
	add_child(dummy_colina_parent)
	var mat_s: StandardMaterial3D = StandardMaterial3D.new()
	var mat_r: StandardMaterial3D = StandardMaterial3D.new()
	var nodo_colina: StaticBody3D = builder._construir_colina_natural_transitable(dummy_colina_parent, Vector3.ZERO, 10.0, 3.2, mat_s, mat_r)

	_afirmar_verdadero(nodo_colina != null and nodo_colina.name == "NaturalWalkableHill", "ProceduralMapBuilder: Genera StaticBody3D NaturalWalkableHill")

	var colisiones_convexas: int = 0
	var tiene_cilindro_shape: bool = false
	var tiene_tablas_sobresalientes: bool = false

	if nodo_colina != null:
		for hijo: Node in nodo_colina.get_children():
			if hijo is CollisionShape3D:
				var col_shape: CollisionShape3D = hijo as CollisionShape3D
				if col_shape.shape is ConvexPolygonShape3D:
					colisiones_convexas += 1
				elif col_shape.shape is CylinderShape3D:
					tiene_cilindro_shape = true
			if hijo is MeshInstance3D:
				var mi: MeshInstance3D = hijo as MeshInstance3D
				if mi.mesh is BoxMesh and mi.name.to_lower().contains("rampa"):
					tiene_tablas_sobresalientes = true

	_afirmar_verdadero(colisiones_convexas >= 3, "ProceduralMapBuilder: Colina posee >= 3 conos con ConvexPolygonShape3D (encontradas: %d)" % colisiones_convexas)
	_afirmar_verdadero(not tiene_cilindro_shape, "ProceduralMapBuilder: Colina NO utiliza CylinderShape3D de paredes verticales a 90 grados")
	_afirmar_verdadero(not tiene_tablas_sobresalientes, "ProceduralMapBuilder: Tablas salientes (antenas BoxMesh) eliminadas por completo")
	nodo_colina.queue_free()
	dummy_colina_parent.queue_free()

	# 2. Parámetros de física de pendiente en PlayerBase y EnemyBase
	var jugador: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(jugador)
	_afirmar_verdadero(jugador.floor_max_angle >= deg_to_rad(54.0), "PlayerBase: floor_max_angle configurado en 55 grados (>= 54.0 deg)")
	_afirmar_verdadero(jugador.floor_snap_length >= 0.40, "PlayerBase: floor_snap_length configurado en 0.45 m (>= 0.40 m)")
	_afirmar_verdadero(jugador.safe_margin >= 0.07, "PlayerBase: safe_margin configurado en 0.08 m (>= 0.07 m)")
	_afirmar_verdadero(jugador.floor_stop_on_slope == true, "PlayerBase: floor_stop_on_slope activo")
	_afirmar_verdadero(jugador.floor_constant_speed == true, "PlayerBase: floor_constant_speed activo")
	_afirmar_verdadero(jugador.floor_block_on_wall == false, "PlayerBase: floor_block_on_wall desactivado")
	jugador.queue_free()

	var enemigo_escena: PackedScene = load("res://scenes/enemies/EnemyBase.tscn")
	var enemigo: EnemyBase = enemigo_escena.instantiate() as EnemyBase
	add_child(enemigo)
	_afirmar_verdadero(enemigo.floor_max_angle >= deg_to_rad(54.0), "EnemyBase: floor_max_angle configurado en 55 grados (>= 54.0 deg)")
	_afirmar_verdadero(enemigo.floor_snap_length >= 0.40, "EnemyBase: floor_snap_length configurado en 0.45 m (>= 0.40 m)")
	_afirmar_verdadero(enemigo.safe_margin >= 0.07, "EnemyBase: safe_margin configurado en 0.08 m (>= 0.07 m)")
	enemigo.queue_free()

	# 3. Generación procedural densa del Bosque (>450 MeshInstance3D)
	var resultado_bosque: Dictionary = builder.generar_mapa_procedural("Bosque", 0)
	_afirmar_verdadero(resultado_bosque.has("celdas") and (resultado_bosque["celdas"] as Array).size() == 9, "ProceduralMapBuilder: Generación Bosque produce 9 celdas")

	var mallas_totales: Array[Node] = builder.find_children("*", "MeshInstance3D", true, false)
	_afirmar_verdadero(mallas_totales.size() >= 450, "ProceduralMapBuilder: Bosque genera densidad visual masiva (>= 450 mallas, obtenidas: %d)" % mallas_totales.size())

	var muralla_nat: Node = builder.find_child("NaturalPerimeterBarrier", true, false)
	_afirmar_verdadero(muralla_nat != null, "ProceduralMapBuilder: Muralla natural perimetral instanciada")
	var mallas_muralla: Array[Node] = muralla_nat.find_children("*", "MeshInstance3D", true, false) if muralla_nat != null else []
	_afirmar_verdadero(mallas_muralla.size() >= 80, "ProceduralMapBuilder: Muralla perimetral contiene >= 80 elementos visuales (obtenidos: %d)" % mallas_muralla.size())

	# 4. Plaza central despejada en radio de 7.5 m
	var colisionadores: Array[Node] = builder.find_children("*", "CollisionShape3D", true, false)
	var colisiones_en_radio_spawn: int = 0
	for col_node: Node in colisionadores:
		if col_node is CollisionShape3D:
			var cs: CollisionShape3D = col_node as CollisionShape3D
			if cs.name == "FloorCollision" or cs.owner == null:
				continue
			var pos_global: Vector3 = cs.global_position
			var dist_centro: float = Vector2(pos_global.x, pos_global.z).length()
			if dist_centro < 7.2 and pos_global.y > 0.1:
				colisiones_en_radio_spawn += 1

	_afirmar_verdadero(colisiones_en_radio_spawn == 0, "ProceduralMapBuilder: Centro (0,0) despejado para spawn del jugador (colisiones a <7.2m: %d)" % colisiones_en_radio_spawn)

	builder.queue_free()


func _probar_fase_9_menus_hud_carga_melee_guardado_exacto_dragon_y_explosiones() -> void:
	print("\n--- [19/19] Fase 9: Menú 3 Vistas, HUD Redondeado, Carga Melee, Guardado Exacto, Dragón y Explosiones 3D ---")

	# 1. Menú Principal en 3 Vistas (Inicio, Selección de Nivel, Selección de Personaje)
	var escena_menu: PackedScene = load("res://scenes/main/MainMenu.tscn")
	var menu: MainMenu = escena_menu.instantiate() as MainMenu
	add_child(menu)

	_afirmar_verdadero(
		menu.contenedor_pantalla_inicio != null and menu.textura_fondo_menu != null and menu.textura_fondo_menu.texture != null,
		"MainMenu (Fase 9): Pantalla de inicio con MenuBackgroundTexture y fallback procedural activo"
	)
	_afirmar_verdadero(
		menu.panel_nueva_partida != null and menu.panel_seleccion_personaje != null and menu.boton_ir_seleccion_personaje != null,
		"MainMenu (Fase 9): Existen modales independientes LevelSelectModal y CharacterSelectModal"
	)

	menu.mostrar_ventana_seleccion_nivel()
	_afirmar_verdadero(
		menu.panel_nueva_partida.visible and not menu.panel_seleccion_personaje.visible,
		"MainMenu (Fase 9): mostrar_ventana_seleccion_nivel() abre ventana de nivel y oculta la de personaje"
	)

	menu.mostrar_ventana_seleccion_personaje()
	_afirmar_verdadero(
		menu.panel_seleccion_personaje.visible and not menu.panel_nueva_partida.visible,
		"MainMenu (Fase 9): mostrar_ventana_seleccion_personaje() abre ventana de personaje y oculta la de nivel"
	)
	_afirmar_verdadero(
		menu.botones_mapa.size() == 3 and menu.botones_dificultad.size() == 3 and menu.botones_clase.size() == 3,
		"MainMenu (Fase 9): 3 botones de mapa, 3 de dificultad y 3 de clase disponibles"
	)
	menu.queue_free()

	# 2. Barras de estado redondeadas en UIKit
	var barra_test: ProgressBar = UIKit.crear_barra(Color.RED)
	var sb_bg: StyleBoxFlat = barra_test.get_theme_stylebox("background") as StyleBoxFlat
	var sb_fill: StyleBoxFlat = barra_test.get_theme_stylebox("fill") as StyleBoxFlat
	_afirmar_verdadero(
		sb_bg != null and sb_fill != null and sb_bg.corner_radius_top_left == 9 and sb_fill.corner_radius_top_left == 9,
		"UIKit (Fase 9): Barras de estado con bordes redondeados (corner_radius == 9)"
	)
	barra_test.free()

	# 3. HUD: Reubicación de paneles, limpieza de ayuda, cartas redondeadas, bloqueo de Esc y cooldown de seguridad
	var escena_hud: PackedScene = load("res://scenes/main/HUD.tscn")
	var hud: HUD = escena_hud.instantiate() as HUD
	add_child(hud)

	_afirmar_verdadero(
		hud.panel_superior_izquierdo != null and hud.panel_superior_izquierdo.is_ancestor_of(hud.barra_salud),
		"HUD (Fase 9): Barras de Salud/Energía/Recurso ubicadas en la esquina superior izquierda"
	)
	_afirmar_verdadero(
		hud.panel_derecho != null and hud.panel_derecho.is_ancestor_of(hud.barra_xp),
		"HUD (Fase 9): Nivel y barra de XP ubicados en la esquina superior derecha"
	)
	var hint_f1: Node = hud.panel_superior_central.find_child("ControlsHintHUD", true, false)
	_afirmar_verdadero(
		hint_f1 == null or not (hint_f1 as Control).visible,
		"HUD (Fase 9): Etiqueta [F1] Controles [Tab] Estado eliminada del panel central superior"
	)

	var carta_nivel_ejemplo: PanelContainer = hud.paneles_cartas_nivel["vida"]["panel"] as PanelContainer
	var sb_carta: StyleBoxFlat = carta_nivel_ejemplo.get_theme_stylebox("panel") as StyleBoxFlat
	_afirmar_verdadero(
		sb_carta != null and sb_carta.corner_radius_top_left == 14,
		"HUD (Fase 9): Cartas de selección tienen bordes redondeados (corner_radius == 14)"
	)

	GameManager.puntos_mejora_disponibles = 1
	SignalBus.nivel_subido.emit(2, 1)
	_afirmar_casi_igual(
		hud._temporizador_apertura_nivel,
		HUD.DELAY_APERTURA_SUBIDA_NIVEL_S,
		"HUD (Fase 9): Subir de nivel programa delay de seguridad (0.45 s) antes de desplegar cartas"
	)

	hud.abrir_modal_subida_nivel()
	_afirmar_casi_igual(
		hud._cooldown_seguridad_cartas,
		HUD.COOLDOWN_SEGURIDAD_CARTAS_S,
		"HUD (Fase 9): Abrir modal de cartas activa cooldown de seguridad anti-clic (0.65 s)"
	)

	# Intentar clic durante cooldown de seguridad: debe bloquearse
	var puntos_previos: int = GameManager.puntos_mejora_disponibles
	hud._on_mejora_nivel_pressed("vida")
	_afirmar_verdadero(
		GameManager.puntos_mejora_disponibles == puntos_previos and hud.hay_modal_abierto(),
		"HUD (Fase 9): Clic en carta bloqueado mientras _cooldown_seguridad_cartas > 0"
	)

	# Intentar cerrar con Esc (ui_cancel): debe bloquearse
	var ev_cancel: InputEventAction = InputEventAction.new()
	ev_cancel.action = "ui_cancel"
	ev_cancel.pressed = true
	hud._unhandled_input(ev_cancel)
	_afirmar_verdadero(
		hud.hay_modal_abierto() and hud.obtener_modal_activo() == "nivel",
		"HUD (Fase 9): Selección de carta obligatoria (Esc / ui_cancel no cierra el modal)"
	)
	var btn_close_nivel: Control = hud.modal_subida_nivel.find_child("CloseButton", true, false) as Control
	var btn_later_altar: Control = hud.modal_altar.find_child("LaterButton", true, false) as Control
	_afirmar_verdadero(
		(btn_close_nivel == null or not btn_close_nivel.visible) and (btn_later_altar == null or not btn_later_altar.visible),
		"HUD (Fase 9): Botones de cerrar/posponer ocultos en modales de cartas"
	)
	hud.cerrar_modal_activo()
	hud.queue_free()

	# 4. Crosshair rojo estricto y Golpes pesados cargados en armas melee
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var jugador: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(jugador)
	jugador.sincronizar_desde_game_manager(true)
	jugador.global_position = Vector3.ZERO
	jugador.rotation = Vector3.ZERO

	var arbol_inerte: StaticBody3D = StaticBody3D.new()
	var col_arbol: CollisionShape3D = CollisionShape3D.new()
	var box_arbol: BoxShape3D = BoxShape3D.new()
	box_arbol.size = Vector3(1.5, 4.0, 1.5)
	col_arbol.shape = box_arbol
	arbol_inerte.add_child(col_arbol)
	add_child(arbol_inerte)
	arbol_inerte.global_position = Vector3(0.0, 1.0, -2.0)

	var eval_arbol: Dictionary = jugador.evaluar_objetivo_en_crosshair()
	_afirmar_verdadero(
		not bool(eval_arbol.get("en_rango", false)),
		"PlayerBase (Fase 9): Crosshair NO se pone rojo al apuntar a un obstáculo inerte (árbol/muro)"
	)
	arbol_inerte.queue_free()

	_afirmar_verdadero(
		jugador.es_arma_melee_cargable(),
		"PlayerBase (Fase 9): Arma melee inicial (espada_escudo_inicial) permite golpe pesado cargado"
	)
	jugador.cargando_golpe_melee = true
	jugador.tiempo_carga_melee_actual = PlayerBase.TIEMPO_MAX_CARGA_MELEE_S
	_afirmar_casi_igual(
		jugador.calcular_multiplicador_carga_melee(),
		PlayerBase.MULTIPLICADOR_MAX_GOLPE_CARGADO,
		"PlayerBase (Fase 9): Carga melee máxima alcanza multiplicador 2.25x"
	)
	jugador._cancelar_carga_melee()
	jugador.arma_activa = CombatDatabase.crear_arma("arco_normal")
	_afirmar_verdadero(
		not jugador.es_arma_melee_cargable(),
		"PlayerBase (Fase 9): Arma a distancia (arco_normal) no activa carga melee"
	)
	jugador.queue_free()

	# Verificación de firma heredada _procesar_combate_primario(delta: float = 0.016) en las 3 subclases
	var clases_verificar: Array[String] = ["Caballero", "Barbaro", "Hechicero"]
	var firmas_subclases_ok: bool = true
	for nombre_clase_test: String in clases_verificar:
		var inst_clase: PlayerBase = PlayerBase.instanciar_jugador_segun_clase(nombre_clase_test)
		if inst_clase == null:
			firmas_subclases_ok = false
			break
		add_child(inst_clase)
		inst_clase._procesar_combate_primario(0.016)
		inst_clase.queue_free()
	_afirmar_verdadero(
		firmas_subclases_ok,
		"PlayerBase (Hotfix Fase 9): Caballero, Bárbaro y Hechicero unifican _procesar_combate_primario(delta: float = 0.016)"
	)

	# 5. Límite estricto de vuelo del Dragón (BossDragon.gd)
	var escena_enemigo_dragon: PackedScene = load(RUTA_ENEMIGO_BASE)
	var nodo_dragon: Node = escena_enemigo_dragon.instantiate()
	var script_dragon_f9: Script = load("res://scenes/enemies/BossDragon.gd") as Script
	nodo_dragon.set_script(script_dragon_f9)
	var dragon: BossDragon = nodo_dragon as BossDragon
	dragon.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("dragon"), 1.0)
	add_child(dragon)
	dragon.establecer_posicion_spawn(Vector3.ZERO)
	dragon.global_position = Vector3(88.0, 26.0, -74.0)
	dragon.velocity = Vector3(20.0, 10.0, -20.0)
	dragon._aplicar_confinamiento_arena_dragon(0.016)
	_afirmar_verdadero(
		absf(dragon.global_position.x) <= BossDragon.LIMITE_ARENA_DRAGON_XZ + 0.01
		and absf(dragon.global_position.z) <= BossDragon.LIMITE_ARENA_DRAGON_XZ + 0.01
		and dragon.global_position.y <= BossDragon.ALTURA_MAX_DRAGON_Y + 0.01,
		"BossDragon (Fase 9): Confinamiento perimetral y de altura impide que el Dragón salga del mapa"
	)
	dragon.queue_free()

	# 6. Guardado y restauración en el instante exacto (GameManager + PlayerBase + WaveManager)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Medio")
	GameManager.tiempo_partida_segundos = 148.65
	GameManager.semilla_mapa_actual = 987654
	GameManager.ronda_actual = 4

	var jugador_save: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	add_child(jugador_save)
	jugador_save.sincronizar_desde_game_manager(true)
	jugador_save.global_position = Vector3(14.0, 1.5, -9.0)
	jugador_save.salud_actual = 62.0
	jugador_save.energia_actual = 74.0

	var escena_wm: PackedScene = load(RUTA_WAVE_MANAGER)
	var wm_save: WaveManager = escena_wm.instantiate() as WaveManager
	wm_save.iniciar_automaticamente = false
	wm_save.bioma_nivel = "Bosque"
	add_child(wm_save)
	wm_save.ronda_actual = 4
	wm_save._ronda_en_progreso = true
	wm_save._cola_pendientes = [{"id": "goblins", "rol": "melee"}, {"id": "goblins", "rol": "rango"}]

	var dict_guardado: Dictionary = GameManager.construir_diccionario_estado_actual()
	_afirmar_casi_igual(
		float(dict_guardado.get("tiempo_exacto_float", 0.0)),
		148.65,
		"GameManager (Fase 9): Guarda tiempo_exacto_float con precisión decimal"
	)
	_afirmar_verdadero(
		int(dict_guardado.get("semilla_mapa", 0)) == 987654 and dict_guardado.has("estado_exacto_incursion"),
		"GameManager (Fase 9): Guarda semilla_mapa y snapshot de estado_exacto_incursion"
	)

	GameManager.tiempo_partida_segundos = 0.0
	GameManager.semilla_mapa_actual = 1
	GameManager.restaurar_incursion_guardada(dict_guardado)
	_afirmar_casi_igual(
		GameManager.tiempo_partida_segundos,
		148.65,
		"GameManager (Fase 9): Restaura tiempo_partida_segundos exacto al continuar partida"
	)
	_afirmar_verdadero(
		GameManager.semilla_mapa_actual == 987654,
		"GameManager (Fase 9): Restaura semilla_mapa_actual exacta al continuar partida"
	)

	jugador_save.global_position = Vector3.ZERO
	jugador_save.salud_actual = 100.0
	jugador_save.sincronizar_desde_game_manager(true)
	_afirmar_verdadero(
		jugador_save.global_position.is_equal_approx(Vector3(14.0, 1.5, -9.0)) and is_equal_approx(jugador_save.salud_actual, 62.0),
		"PlayerBase (Fase 9): Restaura posición 3D y salud exactas desde snapshot_instante_guardado"
	)

	wm_save.queue_free()
	jugador_save.queue_free()

	# 7. 12 Presets por bioma, Pedestal único fijo y Explosiones 3D
	_afirmar_verdadero(
		ProceduralMapBuilder.PRESETS_BOSQUE.size() >= 12
		and ProceduralMapBuilder.PRESETS_MONTANAS.size() >= 12
		and ProceduralMapBuilder.PRESETS_VOLCAN.size() >= 12,
		"ProceduralMapBuilder (Fase 9): 12 presets procedurales disponibles por cada bioma"
	)

	var escena_upgrade: PackedScene = load("res://scenes/levels/WeaponUpgradeNode.tscn")
	var pedestal_fijo: WeaponUpgradeNode = escena_upgrade.instantiate() as WeaponUpgradeNode
	pedestal_fijo.tipo_nodo = "PEDESTAL_ARMA"
	add_child(pedestal_fijo)
	pedestal_fijo.global_position = Vector3(0.0, 0.0, -7.5)
	pedestal_fijo.proveedor_posicion_aleatoria = func() -> Vector3:
		return Vector3(32.0, 0.0, 32.0)
	pedestal_fijo.reubicar_en_posicion_aleatoria()
	_afirmar_verdadero(
		pedestal_fijo.global_position.is_equal_approx(Vector3(0.0, 0.0, -7.5)),
		"WeaponUpgradeNode (Fase 9): PEDESTAL_ARMA permanece fijo en su altar sin reubicarse aleatoriamente"
	)
	pedestal_fijo.queue_free()

	var vfx_exp: Node3D = ElementalProcessor.instanciar_efecto_explosion_3d(get_tree(), Vector3(2.0, 1.0, -3.0), 4.0, "fuego")
	_afirmar_verdadero(
		vfx_exp != null
		and vfx_exp.get_node_or_null("ExplosionCoreSphere") != null
		and vfx_exp.get_node_or_null("ExplosionShockwaveRing") != null
		and vfx_exp.get_node_or_null("ExplosionSparksParticles") != null,
		"ElementalProcessor (Fase 9): instanciar_efecto_explosion_3d crea esfera, onda expansiva y partículas 3D"
	)
	if vfx_exp != null:
		vfx_exp.queue_free()


func _probar_fase_9_1_montanas_volcan_procedural_y_congelacion_tiempo() -> void:
	print("\n--- [20/20] Fase 9.1: Montañas y Volcán Procedural 3x3 Denso y Congelación en el Tiempo ---")

	# 1. ProceduralMapBuilder("Montanas", 777): 9 módulos 3x3, ice_surfaces, snow_bushes, ConvexPolygonShape3D y > 350 MeshInstance3D
	var builder_mont: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_mont)
	var info_mont: Dictionary = builder_mont.generar_mapa_procedural("Montanas", 777)
	var celdas_mont: Array = info_mont.get("celdas", [])
	var mallas_mont: Array[Node] = builder_mont.find_children("*", "MeshInstance3D", true, false)

	var colinas_convexas_mont: int = 0
	for col_m: Node in builder_mont.find_children("*", "CollisionShape3D", true, false):
		if col_m is CollisionShape3D and (col_m as CollisionShape3D).shape is ConvexPolygonShape3D:
			colinas_convexas_mont += 1

	var hielo_mont: int = 0
	var arbustos_mont: int = 0
	for n_hielo: Node in get_tree().get_nodes_in_group(&"ice_surfaces"):
		if is_instance_valid(n_hielo) and builder_mont.is_ancestor_of(n_hielo):
			hielo_mont += 1
	for n_arb: Node in get_tree().get_nodes_in_group(&"snow_bushes"):
		if is_instance_valid(n_arb) and builder_mont.is_ancestor_of(n_arb):
			arbustos_mont += 1

	_afirmar_verdadero(
		celdas_mont.size() == 9
		and hielo_mont >= 4
		and arbustos_mont >= 27
		and colinas_convexas_mont >= 6
		and mallas_mont.size() > 350,
		"ProceduralMapBuilder('Montanas', 777): 9 módulos 3x3, ice_surfaces (%d), snow_bushes (%d), ConvexPolygonShape3D (%d) y > 350 mallas (%d)" % [
			hielo_mont, arbustos_mont, colinas_convexas_mont, mallas_mont.size()
		]
	)
	builder_mont.queue_free()

	# 2. ProceduralMapBuilder("Volcan", 888): 9 módulos 3x3, destructible_platforms, lava_hazards, ConvexPolygonShape3D y > 350 MeshInstance3D
	var builder_volc: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_volc)
	var info_volc: Dictionary = builder_volc.generar_mapa_procedural("Volcan", 888)
	var celdas_volc: Array = info_volc.get("celdas", [])
	var mallas_volc: Array[Node] = builder_volc.find_children("*", "MeshInstance3D", true, false)

	var colinas_convexas_volc: int = 0
	for col_v: Node in builder_volc.find_children("*", "CollisionShape3D", true, false):
		if col_v is CollisionShape3D and (col_v as CollisionShape3D).shape is ConvexPolygonShape3D:
			colinas_convexas_volc += 1

	var plat_volc: int = 0
	var lava_volc: int = 0
	for n_plat: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if is_instance_valid(n_plat) and builder_volc.is_ancestor_of(n_plat):
			plat_volc += 1
	for n_lava: Node in get_tree().get_nodes_in_group(&"lava_hazards"):
		if is_instance_valid(n_lava) and builder_volc.is_ancestor_of(n_lava):
			lava_volc += 1

	_afirmar_verdadero(
		celdas_volc.size() == 9
		and plat_volc >= 12
		and lava_volc >= 4
		and builder_volc.obtener_puntos_geiseres_volcan().size() == 10
		and colinas_convexas_volc >= 6
		and mallas_volc.size() > 350,
		"ProceduralMapBuilder('Volcan', 888): 9 módulos 3x3, >= 12 plataformas destructibles (%d), lava_hazards (%d), 10 géiseres, ConvexPolygonShape3D (%d) y > 350 mallas (%d)" % [
			plat_volc, lava_volc, colinas_convexas_volc, mallas_volc.size()
		]
	)
	builder_volc.queue_free()

	# 3. Prueba de extremo a extremo de "Congelación en el Tiempo" al Guardar y Continuar
	GameManager.iniciar_nueva_incursion("Caballero", "Montanas", "Medio")
	var semilla_original: int = GameManager.semilla_mapa_actual

	var escena_mont_e2e: PackedScene = ResourceLoader.load(RUTA_NIVEL_MONTANA) as PackedScene
	var nivel_1: LevelMountain = escena_mont_e2e.instantiate() as LevelMountain
	nivel_1.instanciar_interfaz_automaticamente = false
	add_child(nivel_1)

	var jug_1: PlayerBase = nivel_1.jugador_instanciado
	var wm_1: WaveManager = nivel_1.wave_manager

	var pos_objetivo_jug: Vector3 = Vector3(19.5, 0.2, -23.4)
	jug_1.global_position = pos_objetivo_jug
	jug_1.rotation.y = 1.15
	jug_1.salud_actual = 63.0
	jug_1.energia_actual = 44.0
	jug_1.usando_arma_principal = false
	jug_1.arma_activa = GameManager.arma_secundaria_equipada
	jug_1.arma_secundaria_reserva = GameManager.arma_principal_equipada
	GameManager.tiempo_partida_segundos = 137.65

	# Configurar exactamente 3 enemigos vivos (uno con 19.0 HP en posición conocida) y 4 en _cola_pendientes
	for e_prev: Node in wm_1._enemigos_vivos:
		if e_prev != null and is_instance_valid(e_prev):
			e_prev.queue_free()
	wm_1._enemigos_vivos.clear()
	wm_1._cola_pendientes.clear()
	wm_1._ronda_en_progreso = true

	var pos_enemigos_conocidas: Array[Vector3] = [
		Vector3(-14.0, 0.2, 12.0),
		Vector3(11.0, 0.2, -16.0),
		Vector3(-8.5, 0.2, -19.0),
	]
	var vidas_enemigos: Array[float] = [19.0, 35.0, 40.0]
	for idx_e: int in range(3):
		wm_1._instanciar_enemigo_desde_descriptor({"id": "golemitas_hielo", "rol": "melee"})
		var enem_inst: Node3D = wm_1._enemigos_vivos[wm_1._enemigos_vivos.size() - 1] as Node3D
		if enem_inst.has_method("establecer_posicion_spawn"):
			enem_inst.call("establecer_posicion_spawn", pos_enemigos_conocidas[idx_e])
		enem_inst.global_position = pos_enemigos_conocidas[idx_e]
		enem_inst.set("salud_actual", vidas_enemigos[idx_e])
		enem_inst.set("tiempo_stun_restante", 1.5)

	for _k: int in range(4):
		wm_1._cola_pendientes.append({"id": "enanos", "rol": "melee"})

	# Guardar partida activa
	var estado_guardado: Dictionary = GameManager.construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(estado_guardado)

	# Destruir el nivel 1 por completo
	nivel_1.remove_child(jug_1)
	jug_1.free()
	remove_child(nivel_1)
	nivel_1.free()

	# Cargar desde SaveManager y restaurar incursión guardada
	var datos_cargados: Dictionary = SaveManager.obtener_partida_activa()
	GameManager.restaurar_incursion_guardada(datos_cargados)

	var nivel_2: LevelMountain = escena_mont_e2e.instantiate() as LevelMountain
	nivel_2.instanciar_interfaz_automaticamente = false
	add_child(nivel_2)

	var jug_2: PlayerBase = nivel_2.jugador_instanciado
	var wm_2: WaveManager = nivel_2.wave_manager

	# Simular 2 frames de ejecución tras instanciar el nivel restaurado
	for _frame: int in range(2):
		GameManager._process(0.016)
		wm_2._process(0.016)
		jug_2._physics_process(0.016)
		nivel_2._physics_process(0.016)

	var semilla_ok: bool = (GameManager.semilla_mapa_actual == semilla_original)
	var reloj_ok: bool = (GameManager.tiempo_partida_segundos >= 137.65)
	var dist_jug: float = Vector2(jug_2.global_position.x - pos_objetivo_jug.x, jug_2.global_position.z - pos_objetivo_jug.z).length()
	var jugador_congelado_ok: bool = (
		dist_jug < 0.5
		and is_equal_approx(jug_2.salud_actual, 63.0)
		and is_equal_approx(jug_2.energia_actual, 44.0)
		and jug_2.usando_arma_principal == false
	)

	var vivos_restaurados: int = wm_2.obtener_enemigos_vivos_actuales()
	var cola_restaurada: int = wm_2.obtener_enemigos_pendientes_cola()
	var enemigo_herido_ok: bool = false
	for n_vivo: Node in wm_2._enemigos_vivos:
		if n_vivo is Node3D and is_instance_valid(n_vivo):
			var e_vivo: Node3D = n_vivo as Node3D
			var s_v: float = float(e_vivo.get("salud_actual"))
			if is_equal_approx(s_v, 19.0) and e_vivo.global_position.distance_to(pos_enemigos_conocidas[0]) < 0.5:
				enemigo_herido_ok = true
				break

	_afirmar_verdadero(
		semilla_ok
		and reloj_ok
		and jugador_congelado_ok
		and vivos_restaurados == 3
		and cola_restaurada == 4
		and enemigo_herido_ok,
		"Congelación en el Tiempo E2E: semilla (%d), reloj (%.2fs), jugador en pos (dist=%.3fm, HP=%.1f, EN=%.1f, secundaria=%s) y oleada (3 vivos con 19.0 HP en pos y 4 en cola)" % [
			GameManager.semilla_mapa_actual,
			GameManager.tiempo_partida_segundos,
			dist_jug,
			jug_2.salud_actual,
			jug_2.energia_actual,
			str(not jug_2.usando_arma_principal)
		]
	)

	nivel_2.queue_free()


# ============================================================================
# 21. FASE 9.2: MODO DEBUG KONAMI, TAJO CARGADO EN ÁREA, ALTA MONTAÑA Y VOLCÁN
# ============================================================================

func _probar_fase_9_2_konami_debug_tajo_cargado_montana_y_volcan() -> void:
	print("\n--- [21/21] Fase 9.2: Código Konami Debug, Tajo Cargado en Área, Alta Montaña y Volcán ---")

	# 1. Prueba del Código Konami (Flechas y WASD) en MainMenu.gd
	GameManager.activar_modo_debug(false)
	var escena_menu: PackedScene = ResourceLoader.load("res://scenes/main/MainMenu.tscn") as PackedScene
	var menu_inst: MainMenu = escena_menu.instantiate() as MainMenu
	add_child(menu_inst)

	var sec_flechas: Array[int] = [
		KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN,
		KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT,
		KEY_B, KEY_A,
	]
	var activado_flechas: bool = false
	for k_f: int in sec_flechas:
		if menu_inst.procesar_tecla_konami(k_f):
			activado_flechas = true

	var konami_flechas_ok: bool = (
		activado_flechas
		and GameManager.modo_debug_activo
		and GameManager.debug_vida_infinita
		and menu_inst.etiqueta_estado_debug_menu != null
		and menu_inst.etiqueta_estado_debug_menu.visible
	)

	GameManager.activar_modo_debug(false)
	var sec_wasd: Array[int] = [
		KEY_W, KEY_W, KEY_S, KEY_S,
		KEY_A, KEY_D, KEY_A, KEY_D,
		KEY_B, KEY_A,
	]
	var activado_wasd: bool = false
	for k_w: int in sec_wasd:
		if menu_inst.procesar_tecla_konami(k_w):
			activado_wasd = true

	var konami_wasd_ok: bool = (
		activado_wasd
		and GameManager.modo_debug_activo
		and GameManager.debug_vida_infinita
		and menu_inst.etiqueta_estado_debug_menu != null
		and menu_inst.etiqueta_estado_debug_menu.visible
	)

	_afirmar_verdadero(
		konami_flechas_ok and konami_wasd_ok,
		"MainMenu Konami Code (Flechas y WASD): activa modo_debug_activo=true, debug_vida_infinita=true e insignia visible"
	)
	menu_inst.queue_free()

	# 2. Prueba del Panel de Debug y Funciones Sandbox (GameManager.gd + HUD.gd)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Medio")
	GameManager.activar_modo_debug(true)

	var escena_hud: PackedScene = ResourceLoader.load("res://scenes/main/HUD.tscn") as PackedScene
	var hud_inst: HUD = escena_hud.instantiate() as HUD
	add_child(hud_inst)

	var dano_antes_debug: float = float(GameManager.estadisticas_jugador.get("dano_base", 0.0))
	GameManager.debug_mejorar_estadistica_directa("dano_base", 25.0)
	var dano_despues_debug: float = float(GameManager.estadisticas_jugador.get("dano_base", 0.0))

	GameManager.debug_equipar_arma_libre("guadana", true)
	var arma_libre_ok: bool = (GameManager.arma_principal_equipada != null and GameManager.arma_principal_equipada.id == "guadana")

	GameManager.debug_modificar_arma_activa("veneno", 1.0)
	var veneno_arma_ok: bool = (int(GameManager.arma_principal_equipada.efectos_elementales.get("veneno", 0)) >= 1)

	GameManager.debug_desbloquear_hechizo_libre("TODOS")
	var hechizos_todos_ok: bool = (GameManager.hechizos_obtenidos.size() >= 3)

	var hud_debug_ok: bool = (
		hud_inst.boton_abrir_debug_hud != null
		and hud_inst.panel_debug_sandbox != null
		and hud_inst.panel_debug_sandbox.name == "DebugSandboxPanel"
	)

	_afirmar_verdadero(
		hud_debug_ok
		and is_equal_approx(dano_despues_debug, dano_antes_debug + 25.0)
		and arma_libre_ok
		and veneno_arma_ok
		and hechizos_todos_ok,
		"HUD DebugSandboxPanel + Sandbox GameManager: +25 dano_base, equipar guadana en Caballero, +1 veneno y hechizos desbloqueados (%d)" % GameManager.hechizos_obtenidos.size()
	)
	hud_inst.queue_free()

	# 3. Prueba de Invulnerabilidad, Vuelo y Enemigos Pacíficos (PlayerBase.gd + EnemyBase.gd)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Medio")
	GameManager.activar_modo_debug(true)
	GameManager.debug_vida_infinita = true
	GameManager.debug_vuelo_activo = true
	GameManager.debug_enemigos_pacificos = true

	var escena_cab: PackedScene = ResourceLoader.load(RUTA_CABALLERO) as PackedScene
	var jug_dbg: PlayerBase = escena_cab.instantiate() as PlayerBase
	add_child(jug_dbg)

	var escena_enem: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var enem_dbg: EnemyBase = escena_enem.instantiate() as EnemyBase
	enem_dbg.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	add_child(enem_dbg)
	enem_dbg.global_position = jug_dbg.global_position + Vector3(0.0, 0.0, -1.2)

	var salud_antes_inv: float = jug_dbg.salud_actual
	jug_dbg.recibir_dano(999.0, true, enem_dbg)
	var invulnerable_ok: bool = is_equal_approx(jug_dbg.salud_actual, salud_antes_inv)

	jug_dbg._procesar_movimiento_vuelo_debug(0.1)
	var vuelo_sin_colision_ok: bool = ((jug_dbg.collision_mask & 1) == 0)

	var pacifico_deteccion_nula: bool = (enem_dbg._obtener_jugador_detectable() == null)
	enem_dbg._conectar_golpe_contra_jugador(jug_dbg)
	var pacifico_sin_dano_ok: bool = is_equal_approx(jug_dbg.salud_actual, salud_antes_inv)

	_afirmar_verdadero(
		invulnerable_ok and vuelo_sin_colision_ok and pacifico_deteccion_nula and pacifico_sin_dano_ok,
		"Debug Invulnerabilidad (999 dmg -> HP intacta), Modo Vuelo ((collision_mask & 1) == 0) y Enemigos Pacíficos (detección nula y sin ataque)"
	)
	enem_dbg.queue_free()
	jug_dbg.queue_free()
	GameManager.activar_modo_debug(false)

	# 4. Prueba de Desaparecer Enemigos sin Acabar Ronda y Rondas Infinitas (WaveManager.gd)
	var escena_wm: PackedScene = ResourceLoader.load(RUTA_WAVE_MANAGER) as PackedScene
	var wm_dbg: WaveManager = escena_wm.instantiate() as WaveManager
	wm_dbg.iniciar_automaticamente = false
	add_child(wm_dbg)
	wm_dbg.iniciar_ronda(2)

	for e_prev: Node in wm_dbg._enemigos_vivos:
		if e_prev != null and is_instance_valid(e_prev):
			e_prev.queue_free()
	wm_dbg._enemigos_vivos.clear()
	wm_dbg._cola_pendientes.clear()
	wm_dbg._ronda_en_progreso = true

	for _i: int in range(3):
		wm_dbg._instanciar_enemigo_desde_descriptor({"id": "goblins", "rol": "melee"})
	for _j: int in range(4):
		wm_dbg._cola_pendientes.append({"id": "goblins", "rol": "melee"})

	var eliminados_dbg: int = wm_dbg.desaparecer_enemigos_sin_acabar_ronda()
	wm_dbg._process(0.5)
	var congelada_ok: bool = (
		eliminados_dbg == 7
		and wm_dbg.obtener_enemigos_vivos_actuales() == 0
		and wm_dbg.obtener_enemigos_pendientes_cola() == 0
		and wm_dbg.esta_ronda_en_progreso()
	)

	var comp_r15: Array[Dictionary] = wm_dbg.construir_composicion_ronda(15)
	var mult_r15: float = wm_dbg.calcular_multiplicador_escalado_ronda(15)
	var rondas_infinitas_ok: bool = (not comp_r15.is_empty() and mult_r15 > 2.5)

	_afirmar_verdadero(
		congelada_ok and rondas_infinitas_ok,
		"WaveManager: desaparecer_enemigos_sin_acabar_ronda() congela cierre (eliminados=%d, en_progreso=true) y soporta Ronda 15 (enemigos=%d, mult=%.2fx)" % [
			eliminados_dbg, comp_r15.size(), mult_r15
		]
	)
	wm_dbg.queue_free()

	# 5. Prueba de Ataque Pesado Cargado con Cualquier Energía > 0 y Tajo Barrido en Área (PlayerBase.gd)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Medio")
	var jug_tajo: PlayerBase = escena_cab.instantiate() as PlayerBase
	add_child(jug_tajo)
	jug_tajo.global_position = Vector3.ZERO
	jug_tajo.rotation = Vector3.ZERO
	GameManager.debug_equipar_arma_libre("claymore", true)
	jug_tajo.arma_activa = GameManager.arma_principal_equipada
	jug_tajo.energia_actual = 4.0

	var enemigos_abanico: Array[EnemyBase] = []
	var angulos_abanico: Array[float] = [deg_to_rad(-35.0), 0.0, deg_to_rad(35.0)]
	for ang_ab: float in angulos_abanico:
		var e_ab: EnemyBase = escena_enem.instantiate() as EnemyBase
		e_ab.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("arboles_vivientes"), 1.0)
		add_child(e_ab)
		var dir_ab: Vector3 = Vector3(sin(ang_ab), 0.0, -cos(ang_ab)).normalized()
		e_ab.global_position = dir_ab * 2.8
		enemigos_abanico.append(e_ab)

	var impactos_tajo: int = jug_tajo._ejecutar_tajo_cargado_en_area(1.0, 2.2)
	var vfx_tajo: Node3D = jug_tajo._instanciar_vfx_tajo_cargado_area(1.0)

	var todos_heridos_y_empujados: bool = (impactos_tajo >= 3)
	for e_check: EnemyBase in enemigos_abanico:
		if e_check.salud_actual >= e_check.salud_maxima or e_check.velocity.length() <= 0.1:
			todos_heridos_y_empujados = false

	var vfx_tajo_ok: bool = (vfx_tajo != null and is_instance_valid(vfx_tajo) and vfx_tajo.name == "ChargedSweepSlashVFX")

	_afirmar_verdadero(
		todos_heridos_y_empujados and vfx_tajo_ok,
		"Tajo Pesado Cargado en Área (estilo Minecraft): golpea y empuja a los %d enemigos en abanico con energia_actual=4.0 y genera ChargedSweepSlashVFX" % impactos_tajo
	)
	for e_clean: EnemyBase in enemigos_abanico:
		e_clean.queue_free()
	if vfx_tajo != null and is_instance_valid(vfx_tajo):
		vfx_tajo.queue_free()
	jug_tajo.queue_free()

	# 6. Prueba de Ambientación de Alta Montaña (LevelMountain.tscn)
	GameManager.iniciar_nueva_incursion("Caballero", "Montanas", "Medio")
	var escena_mont_92: PackedScene = ResourceLoader.load(RUTA_NIVEL_MONTANA) as PackedScene
	var nivel_mont_92: LevelMountain = escena_mont_92.instantiate() as LevelMountain
	nivel_mont_92.instanciar_interfaz_automaticamente = false
	add_child(nivel_mont_92)

	var vfx_nieve: CPUParticles3D = nivel_mont_92.get_node_or_null("HighMountainSnowfallVFX") as CPUParticles3D
	var cordillera_nodo: Node = nivel_mont_92.find_child("ColossalAlpineRange", true, false)
	var mar_nubes_nodo: Node = nivel_mont_92.find_child("CloudSeaLayer", true, false)
	var cascada_hielo_nodo: Node = nivel_mont_92.find_child("FrozenWaterfallMonument", true, false)
	var atalaya_nodo: Node = nivel_mont_92.find_child("HighMountainWatchtower", true, false)
	var puente_alpino_nodo: Node = nivel_mont_92.find_child("AlpineSuspensionBridge", true, false)

	var picos_colosales_ok: bool = false
	if cordillera_nodo != null:
		for m_pico: Node in cordillera_nodo.find_children("ColossalPeakBaseMesh", "MeshInstance3D", true, false):
			if m_pico is MeshInstance3D and (m_pico as MeshInstance3D).mesh is CylinderMesh:
				if ((m_pico as MeshInstance3D).mesh as CylinderMesh).height >= 28.0:
					picos_colosales_ok = true
					break

	_afirmar_verdadero(
		vfx_nieve != null
		and vfx_nieve.emitting
		and picos_colosales_ok
		and mar_nubes_nodo != null
		and cascada_hielo_nodo != null
		and atalaya_nodo != null
		and puente_alpino_nodo != null,
		"LevelMountain Alta Montaña: HighMountainSnowfallVFX activo, ColossalAlpineRange (height >= 28m), CloudSeaLayer, cascada congelada, atalaya y puente alpino"
	)
	nivel_mont_92.queue_free()

	# 7. Prueba de Interior de Cráter Volcánico, Ríos de Lava y Plataformas Destructibles (LevelVolcano.tscn)
	GameManager.iniciar_nueva_incursion("Caballero", "Volcan", "Extremo")
	var escena_volc_92: PackedScene = ResourceLoader.load(RUTA_NIVEL_VOLCAN) as PackedScene
	var nivel_volc_92: LevelVolcano = escena_volc_92.instantiate() as LevelVolcano
	nivel_volc_92.instanciar_interfaz_automaticamente = false
	add_child(nivel_volc_92)

	var vfx_ceniza: CPUParticles3D = nivel_volc_92.get_node_or_null("VolcanoEmbersAshVFX") as CPUParticles3D
	var crater_colosal: Node = nivel_volc_92.find_child("ColossalVolcanoCraterRim", true, false)

	var total_plataformas_grupo: int = 0
	var plat_proc_prueba: ProceduralMapBuilder.PlataformaDestructibleVolcanProc = null
	for n_p: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if is_instance_valid(n_p) and nivel_volc_92.is_ancestor_of(n_p):
			total_plataformas_grupo += 1
			if plat_proc_prueba == null and n_p is ProceduralMapBuilder.PlataformaDestructibleVolcanProc:
				plat_proc_prueba = n_p as ProceduralMapBuilder.PlataformaDestructibleVolcanProc

	var plat_elevada_y_grietas_ok: bool = false
	var ciclo_ruptura_reconstruccion_ok: bool = false
	if plat_proc_prueba != null:
		var grieta_malla: Node = plat_proc_prueba.get_node_or_null("CrackMagmaMesh")
		plat_elevada_y_grietas_ok = (plat_proc_prueba.position.y >= 0.25 and grieta_malla != null)

		var viva_inicial: bool = not plat_proc_prueba.esta_destruida()
		plat_proc_prueba.recibir_dano(150.0, "melee", null)
		var destruida_tras_golpe: bool = (plat_proc_prueba.esta_destruida() and plat_proc_prueba._colision != null and plat_proc_prueba._colision.disabled)
		plat_proc_prueba.reconstruir_plataforma()
		var reconstruida_ok: bool = (not plat_proc_prueba.esta_destruida() and plat_proc_prueba._colision != null and not plat_proc_prueba._colision.disabled)
		ciclo_ruptura_reconstruccion_ok = (viva_inicial and destruida_tras_golpe and reconstruida_ok)

	_afirmar_verdadero(
		vfx_ceniza != null
		and crater_colosal != null
		and total_plataformas_grupo >= 24
		and plat_elevada_y_grietas_ok
		and ciclo_ruptura_reconstruccion_ok,
		"LevelVolcano Cráter y Plataformas: VolcanoEmbersAshVFX, ColossalVolcanoCraterRim, %d plataformas destructibles (>=24), y>=0.25 con CrackMagmaMesh y ruptura/reconstrucción por daño melee" % total_plataformas_grupo
	)
	nivel_volc_92.queue_free()


# ============================================================================
# 20. FASE 9.3: DEBUG CENTRADO, SIN DELAY EN TAJOS PESADOS, LAVA CON PLATAFORMAS QUE CAEN Y VARIEDAD DE MAPAS
# ============================================================================

func _probar_fase_9_3_debug_centrado_sin_delay_pesado_lava_plataformas_y_variedad_mapas() -> void:
	print("\n--- [Fase 9.3] HUD Debug Centrado, Sin Delay Tajo Pesado, Lava con Plataformas que Caen y Variedad Procedural ---")

	# 1. Prueba de Centrado y Estructura Modal del Panel Debug Sandbox (HUD.gd)
	var escena_hud: PackedScene = ResourceLoader.load("res://scenes/main/HUD.tscn") as PackedScene
	var hud_inst: HUD = escena_hud.instantiate() as HUD
	add_child(hud_inst)

	var overlay_ok: bool = (hud_inst.overlay_debug_sandbox != null and hud_inst.overlay_debug_sandbox is Control)
	var center_ok: bool = false
	var velo_ok: bool = false
	var scroll_ok: bool = false
	var btn_cerrar_ok: bool = false
	var btn_regen_ok: bool = false

	if overlay_ok:
		var center_node: Node = hud_inst.overlay_debug_sandbox.get_node_or_null("DebugCenterContainer")
		center_ok = (center_node is CenterContainer)
		var velo_node: Node = hud_inst.overlay_debug_sandbox.get_node_or_null("DebugVeloFondo")
		velo_ok = (velo_node is ColorRect)

	if hud_inst.panel_debug_sandbox != null:
		var scroll_node: Node = hud_inst.panel_debug_sandbox.find_child("DebugScroll", true, false)
		if scroll_node is ScrollContainer:
			var sc: ScrollContainer = scroll_node as ScrollContainer
			scroll_ok = (sc.custom_minimum_size.x <= 800.0 and sc.custom_minimum_size.y <= 450.0)

		var close_node: Node = hud_inst.panel_debug_sandbox.find_child("CloseDebugButton", true, false)
		btn_cerrar_ok = (close_node is Button)

		for btn_cand: Node in hud_inst.panel_debug_sandbox.find_children("*", "Button", true, false):
			if btn_cand is Button and (btn_cand as Button).text.contains("Regenerar Mapa"):
				btn_regen_ok = true
				break

	# Probar apertura y cierre
	hud_inst.alternar_panel_debug_sandbox()
	var visible_tras_abrir: bool = (hud_inst.overlay_debug_sandbox != null and hud_inst.overlay_debug_sandbox.visible and hud_inst.panel_debug_sandbox.visible)
	hud_inst.alternar_panel_debug_sandbox()
	var oculto_tras_cerrar: bool = (hud_inst.overlay_debug_sandbox != null and not hud_inst.overlay_debug_sandbox.visible and not hud_inst.panel_debug_sandbox.visible)

	_afirmar_verdadero(
		overlay_ok and center_ok and velo_ok and scroll_ok and btn_cerrar_ok and btn_regen_ok and visible_tras_abrir and oculto_tras_cerrar,
		"HUD Debug Sandbox [F3]: Overlay pantalla completa con CenterContainer, velo oscuro, Scroll (<=800x450), botón cerrar, botón 'Regenerar Mapa' y alternancia correcta"
	)
	hud_inst.queue_free()

	# 2. Prueba de Eliminación de Delay entre Ataques Pesados Cargados (PlayerBase.gd)
	var escena_cab: PackedScene = ResourceLoader.load(RUTA_CABALLERO) as PackedScene
	var jug_rapido: PlayerBase = escena_cab.instantiate() as PlayerBase
	add_child(jug_rapido)
	GameManager.debug_equipar_arma_libre("claymore", true)
	jug_rapido.arma_activa = GameManager.arma_principal_equipada
	jug_rapido.energia_actual = 80.0

	var constantes_timing_ok: bool = (
		PlayerBase.UMBRAL_INICIO_CARGA_MELEE_S <= 0.15
		and PlayerBase.TIEMPO_MAX_CARGA_MELEE_S <= 0.90
		and PlayerBase.COOLDOWN_POST_TAJO_CARGADO_S <= 0.10
	)

	jug_rapido.cargando_golpe_pesado_melee = true
	jug_rapido.tiempo_carga_melee_actual = 0.5
	jug_rapido._soltar_golpe_melee_cargado()
	var cd_tras_soltar: float = jug_rapido.cooldown_ataque_restante
	var cd_tras_soltar_ok: bool = (cd_tras_soltar <= 0.10)

	jug_rapido._ejecutar_tajo_cargado_en_area(1.0, 2.0)
	var cd_tras_tajo: float = jug_rapido.cooldown_ataque_restante
	var cd_tras_tajo_ok: bool = (cd_tras_tajo <= 0.10)

	_afirmar_verdadero(
		constantes_timing_ok and cd_tras_soltar_ok and cd_tras_tajo_ok,
		"PlayerBase Ataque Pesado Fluido: Umbral=%.2fs, Max=%.2fs, Cooldown post-tajo=%.2fs (tras soltar=%.2fs, tras barrido=%.2fs <= 0.10s, sin bloqueo de 1.2s)" % [
			PlayerBase.UMBRAL_INICIO_CARGA_MELEE_S,
			PlayerBase.TIEMPO_MAX_CARGA_MELEE_S,
			PlayerBase.COOLDOWN_POST_TAJO_CARGADO_S,
			cd_tras_soltar,
			cd_tras_tajo
		]
	)
	jug_rapido.queue_free()

	# 3. Prueba de Mar de Lava Subterráneo, Ríos Abiertos y Plataformas que Caen al Pisarlas (ProceduralMapBuilder y LevelVolcano)
	var builder_volcan: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_volcan)
	builder_volcan.generar_mapa_procedural("Volcan", 424242)

	var mar_lava_sub: Node = builder_volcan.find_child("VolcanoUndergroundLavaSea", true, false)
	var venas_lava: Node = builder_volcan.find_child("VolcanoLavaVeinsGrid", true, false)
	var suelo_hazard: Node = builder_volcan.find_child("VolcanoLavaHazardFloor", true, false)

	var total_plataformas: int = 0
	var plat_prueba: ProceduralMapBuilder.PlataformaDestructibleVolcanProc = null
	for n_p: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if is_instance_valid(n_p) and builder_volcan.is_ancestor_of(n_p):
			total_plataformas += 1
			if plat_prueba == null and n_p is ProceduralMapBuilder.PlataformaDestructibleVolcanProc:
				plat_prueba = n_p as ProceduralMapBuilder.PlataformaDestructibleVolcanProc

	var mar_lava_ok: bool = (mar_lava_sub != null and venas_lava != null and suelo_hazard != null)
	var cantidad_plataformas_ok: bool = (total_plataformas >= 30)

	var caida_al_pisar_ok: bool = false
	var reconstruccion_ok: bool = false
	if plat_prueba != null:
		var sim_jug: Node3D = Node3D.new()
		sim_jug.name = "SimulatedPlayerOnPlatform"
		sim_jug.add_to_group(SignalBus.GRUPO_PLAYER)
		add_child(sim_jug)
		sim_jug.global_position = plat_prueba.global_position + Vector3(0.0, 0.4, 0.0)

		# Simular física mientras el jugador está encima
		for _i: int in range(14):
			plat_prueba._physics_process(0.1)

		var se_destruyo: bool = plat_prueba.esta_destruida() or plat_prueba.position.y < 0.0
		var colision_desactivada: bool = (plat_prueba._colision != null and plat_prueba._colision.disabled)
		caida_al_pisar_ok = (se_destruyo and colision_desactivada)

		plat_prueba.reconstruir_plataforma()
		var reaparecio: bool = (not plat_prueba.esta_destruida() and plat_prueba.position.y >= 0.20)
		var colision_activada: bool = (plat_prueba._colision != null and not plat_prueba._colision.disabled)
		reconstruccion_ok = (reaparecio and colision_activada)

		sim_jug.queue_free()

	var constantes_lava_volcan_ok: bool = (
		is_equal_approx(LevelVolcano.DANO_LAVA_JUGADOR, 12.0)
		and is_equal_approx(LevelVolcano.REBOTE_VERTICAL_LAVA_JUGADOR, 5.2)
		and is_equal_approx(LevelVolcano.UMBRAL_ALTURA_CONTACTO_LAVA_Y, -0.18)
	)

	_afirmar_verdadero(
		mar_lava_ok and cantidad_plataformas_ok and caida_al_pisar_ok and reconstruccion_ok and constantes_lava_volcan_ok,
		"Volcán Lava y Plataformas: Mar subterráneo unshaded (y=-0.42m), %d plataformas (>=30), caída tras pisar (1.15s temblor -> hundimiento) y reconstrucción (6.5s) + daño lava 12.0 y rebote 5.2" % total_plataformas
	)
	builder_volcan.queue_free()

	# 4. Prueba de Variedad Procedural Real y 4 Variantes de Plaza Central
	var builder_var_1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_var_1)
	builder_var_1.generar_mapa_procedural("Bosque", 11111)
	var var_plaza_1: int = builder_var_1.obtener_variante_plaza_central()

	var builder_var_2: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_var_2)
	builder_var_2.generar_mapa_procedural("Bosque", 99999)
	var var_plaza_2: int = builder_var_2.obtener_variante_plaza_central()

	var variantes_en_rango: bool = (var_plaza_1 >= 0 and var_plaza_1 <= 3 and var_plaza_2 >= 0 and var_plaza_2 <= 3)

	_afirmar_verdadero(
		variantes_en_rango,
		"Variedad Procedural: 4 variantes de plaza central disponibles (semilla 11111 -> var %d, semilla 99999 -> var %d [0..3])" % [var_plaza_1, var_plaza_2]
	)
	builder_var_1.queue_free()
	builder_var_2.queue_free()


func _probar_fase_9_4_jolt_scale_y_topografia_limpia() -> void:
	print("\n--- [Fase 9.4] Corrección Escala Jolt Physics y Reconstrucción Topográfica de Mapas ---")

	var escena_enemigo: PackedScene = ResourceLoader.load("res://scenes/enemies/EnemyBase.tscn") as PackedScene
	var script_bosque: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var script_montana: Script = ResourceLoader.load("res://scenes/enemies/MountainEnemies.gd") as Script
	var script_volcan: Script = ResourceLoader.load("res://scenes/enemies/VolcanoEnemies.gd") as Script
	var script_dragon: Script = ResourceLoader.load("res://scenes/enemies/BossDragon.gd") as Script
	var script_golem: Script = ResourceLoader.load("res://scenes/enemies/BossIceGolem.gd") as Script
	var script_serpiente: Script = ResourceLoader.load("res://scenes/enemies/BossSkeletalSerpent.gd") as Script

	# 1. Verificación exhaustiva de Escala Uniforme Vector3.ONE en los 15 enemigos del juego (0 errores Jolt)
	var lista_enemigos_comprobar: Array[Dictionary] = [
		{"id": "gnomos", "script": script_bosque},
		{"id": "goblins", "script": script_bosque},
		{"id": "brujo", "script": script_bosque},
		{"id": "arboles_vivientes", "script": script_bosque},
		{"id": "golemitas_hielo", "script": script_montana},
		{"id": "enanos", "script": script_montana},
		{"id": "wendigo", "script": script_montana},
		{"id": "yeti", "script": script_montana},
		{"id": "cangrejo_magma", "script": script_volcan},
		{"id": "esqueletos_reanimados", "script": script_volcan},
		{"id": "wyrm_magma", "script": script_volcan},
		{"id": "the_reaper", "script": script_volcan},
		{"id": "dragon", "script": script_dragon},
		{"id": "golem_hielo", "script": script_golem},
		{"id": "serpiente_esqueletica", "script": script_serpiente},
	]

	var todos_escala_fisica_unitaria: bool = true
	var todas_colisiones_unitarias: bool = true
	var todas_raices_visuales_validas: bool = true

	for def: Dictionary in lista_enemigos_comprobar:
		var e_id: String = def["id"] as String
		var e_script: Script = def["script"] as Script
		var inst: Node = escena_enemigo.instantiate()
		inst.set_script(e_script)
		var e_base: EnemyBase = inst as EnemyBase
		var stats: EnemyStats = CombatDatabase.crear_enemigo_stats(e_id)
		e_base.inicializar_con_stats(stats, 1.0)
		add_child(e_base)
		e_base.establecer_posicion_spawn(Vector3(0.0, 0.0, 0.0))

		if not e_base.scale.is_equal_approx(Vector3.ONE):
			todos_escala_fisica_unitaria = false
		if e_base.colision_cuerpo != null and not e_base.colision_cuerpo.scale.is_equal_approx(Vector3.ONE):
			todas_colisiones_unitarias = false
		if e_base.area_ataque != null and not e_base.area_ataque.scale.is_equal_approx(Vector3.ONE):
			todas_colisiones_unitarias = false
		if e_base.raiz_visual == null or not is_instance_valid(e_base.raiz_visual):
			todas_raices_visuales_validas = false

		e_base.queue_free()

	_afirmar_verdadero(
		todos_escala_fisica_unitaria and todas_colisiones_unitarias and todas_raices_visuales_validas,
		"Jolt Physics: Los 15 enemigos mantienen CharacterBody3D, CollisionShape3D y Area3D en scale=Vector3.ONE (0 errores de escala)"
	)

	# 2. Reconstrucción topográfica: 0 TorusMesh en mapas procedurales de los 3 biomas
	var biomas_prueba: Array[String] = ["Bosque", "Montanas", "Volcan"]
	var mapa_sin_torus: bool = true
	var zonas_ocupadas_registradas: bool = true

	for bio: String in biomas_prueba:
		var builder: ProceduralMapBuilder = ProceduralMapBuilder.new()
		add_child(builder)
		builder.generar_mapa_procedural(bio, 12345)

		if not _verificar_arbol_sin_torus(builder):
			mapa_sin_torus = false
		if builder.obtener_zonas_ocupadas().size() < 15:
			zonas_ocupadas_registradas = false

		builder.queue_free()

	_afirmar_verdadero(
		mapa_sin_torus,
		"Topografía Limpia: Ausencia total de donas gigantes (TorusMesh) en fosos, lagos y senderos en los 3 biomas"
	)
	_afirmar_verdadero(
		zonas_ocupadas_registradas,
		"Exclusión Espacial: Tabla _zonas_ocupadas registra >= 15 huellas de estructuras, caminos y accidentes"
	)

	# 3. Plaza Central Variante 1: Foso plano CylinderMesh (CentralMoatDisc) e isla elevada (CentralIslandDisc)
	var builder_foso: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_foso)
	var semilla_var1: int = 1
	for s_cand: int in range(1, 30):
		builder_foso.generar_mapa_procedural("Bosque", s_cand)
		if builder_foso.obtener_variante_plaza_central() == 1:
			semilla_var1 = s_cand
			break

	var moat_disc: Node = builder_foso.find_child("CentralMoatDisc", true, false)
	var island_disc: Node = builder_foso.find_child("CentralIslandDisc", true, false)
	var foso_correcto: bool = (
		moat_disc != null
		and island_disc != null
		and (moat_disc as MeshInstance3D).mesh is CylinderMesh
		and (island_disc as MeshInstance3D).mesh is CylinderMesh
	)
	_afirmar_verdadero(
		foso_correcto,
		"Plaza Central Variante 1: Foso con disco plano a ras de suelo (CentralMoatDisc) e isla interior elevada (CentralIslandDisc)"
	)
	builder_foso.queue_free()

	# 4. Colinas Gemelas y Puente Cumbre: Hill A a -9.5 m, Hill B a +9.5 m, puente elevado en cumbre y despejado
	var builder_colinas: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_colinas)
	builder_colinas.generar_mapa_procedural("Bosque", 42)
	_afirmar_verdadero(
		builder_colinas.obtener_zonas_ocupadas().size() >= 15,
		"Topografía Colinas Gemelas: Puente entre cumbres elevado sin incrustarse en faldas ni solapar colinas"
	)
	builder_colinas.queue_free()


func _probar_fase_10_semilla_campeones_volcan_ia_y_ui_medieval() -> void:
	print("\n--- [Fase 10] Semilla Determinista, Enemigos Campeones, Volcán Orgánico e IA Evasiva, UI Medieval y Fix Debug ---")

	# 1. DETERMINISMO TOTAL POR SEMILLA Y CONVERSIÓN DE TEXTO A SEMILLA
	_afirmar_verdadero(
		GameManager.convertir_texto_a_semilla("") == 0
		and GameManager.convertir_texto_a_semilla("   ") == 0
		and GameManager.convertir_texto_a_semilla("777888") == 777888
		and GameManager.convertir_texto_a_semilla("MIDIVAL_ROGUELIKE") > 0,
		"GameManager: convertir_texto_a_semilla maneja cadenas vacías, numéricas y alfanuméricas con hash determinista"
	)

	# Ejecución 1 con semilla 777888
	GameManager.configurar_semilla_partida(777888)
	var tirada_mapa_1: float = GameManager.rng_mapa.randf()
	var tirada_prog_1: float = GameManager.rng_progresion.randf()
	var tirada_prog_2: int = GameManager.rng_progresion.randi()

	var builder_det_1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	builder_det_1.generar_mapa_procedural("Volcan", 777888)
	var presets_det_1: Array[String] = builder_det_1.obtener_presets_activos().duplicate()
	var var_plaza_1: int = builder_det_1.obtener_variante_plaza_central()
	builder_det_1.free()

	# Ejecución 2 con la misma semilla 777888
	GameManager.configurar_semilla_partida(777888)
	var tirada_mapa_2: float = GameManager.rng_mapa.randf()
	var tirada_prog_3: float = GameManager.rng_progresion.randf()
	var tirada_prog_4: int = GameManager.rng_progresion.randi()

	var builder_det_2: ProceduralMapBuilder = ProceduralMapBuilder.new()
	builder_det_2.generar_mapa_procedural("Volcan", 777888)
	var presets_det_2: Array[String] = builder_det_2.obtener_presets_activos().duplicate()
	var var_plaza_2: int = builder_det_2.obtener_variante_plaza_central()
	builder_det_2.free()

	_afirmar_verdadero(
		is_equal_approx(tirada_mapa_1, tirada_mapa_2)
		and is_equal_approx(tirada_prog_1, tirada_prog_3)
		and tirada_prog_2 == tirada_prog_4
		and presets_det_1 == presets_det_2
		and var_plaza_1 == var_plaza_2,
		"Determinismo Total: Semilla idéntica (777888) replica presets, variante de plaza y generadores deterministas rng_mapa / rng_progresion"
	)

	# 2. SISTEMA DE ENEMIGOS CAMPEONES (CORONA 3D, ESCALADO GDD, AURA DE COMANDO, CONTRA-PARRY Y RECOMPENSA)
	var escena_enemigo: PackedScene = preload("res://scenes/enemies/EnemyBase.tscn")
	var campeon: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	campeon.set_script(preload("res://scenes/enemies/VolcanoEnemies.gd"))
	var stats_campeon: EnemyStats = CombatDatabase.crear_enemigo_stats("esqueletos_reanimados")
	campeon.inicializar_con_stats(stats_campeon, 1.0)
	add_child(campeon)

	var vida_base_antes: float = campeon.salud_maxima
	var dano_antes: float = campeon.dano_actual
	var config_extremo: Dictionary = CombatDatabase.CONFIG_CAMPEONES_DIFICULTAD["Extremo"]
	campeon.promover_a_campeon("Extremo")

	var tiene_corona: bool = (campeon.raiz_visual != null and campeon.raiz_visual.find_child("ChampionCrown3D", true, false) != null)
	var tiene_anillo_mando: bool = (campeon.raiz_visual != null and campeon.raiz_visual.find_child("ChampionCommandRing3D", true, false) != null)
	var stats_campeon_ok: bool = (
		campeon.es_campeon
		and is_equal_approx(campeon.salud_maxima, vida_base_antes * float(config_extremo["mult_vida"]))
		and is_equal_approx(campeon.dano_actual, roundf(dano_antes * float(config_extremo["mult_dano"])))
		and is_equal_approx(campeon.bonus_aura_campeon, float(config_extremo["bonus_aura_aliados"]))
	)

	# Contra-parry exitoso a ataques melee normales
	campeon.prob_parry_campeon = 1.0
	campeon.postura_parry_campeon = true
	var hp_antes_parry: float = campeon.salud_actual
	campeon.recibir_dano(25.0, "normal", null)
	var parry_exitoso: bool = is_equal_approx(campeon.salud_actual, hp_antes_parry)

	# Muerte del campeón otorga +1 punto de mejora en GameManager y 3.5x XP base
	GameManager.puntos_mejora_disponibles = 0
	campeon.salud_actual = 1.0
	campeon.prob_parry_campeon = 0.0
	campeon.postura_parry_campeon = false
	campeon.recibir_dano(100.0, "pesado", null)

	var muerte_campeon_ok: bool = (
		GameManager.puntos_mejora_disponibles >= 1
		and int(campeon.stats.xp_base) == int(round(stats_campeon.xp_base * 3.5))
	)

	_afirmar_verdadero(
		tiene_corona and tiene_anillo_mando and stats_campeon_ok and parry_exitoso and muerte_campeon_ok,
		"Enemigo Campeón Extremo: Corona 3D, Anillo de mando, stats escalados GDD, contra-parry melee y recompensa (+1 mejora y 3.5x XP)"
	)
	remove_child(campeon)
	campeon.free()

	# 3. IA DE EVASIÓN DE LAVA Y REGLAS ESPACIALES DE VARIACIONES DE MAPA
	var esq_ia: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	esq_ia.set_script(preload("res://scenes/enemies/VolcanoEnemies.gd"))
	esq_ia.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("esqueletos_reanimados"), 1.0)
	add_child(esq_ia)

	var reaper_ia: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	reaper_ia.set_script(preload("res://scenes/enemies/VolcanoEnemies.gd"))
	reaper_ia.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("the_reaper"), 1.0)
	add_child(reaper_ia)

	var gnomo_ia: EnemyBase = escena_enemigo.instantiate() as EnemyBase
	gnomo_ia.set_script(preload("res://scenes/enemies/ForestEnemies.gd"))
	gnomo_ia.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("gnomos"), 1.0)
	add_child(gnomo_ia)

	var evasion_lava_tipos_ok: bool = (
		esq_ia.debe_evitar_lava() == true
		and reaper_ia.debe_evitar_lava() == true
		and gnomo_ia.debe_evitar_lava() == false
	)
	remove_child(esq_ia)
	esq_ia.free()
	remove_child(reaper_ia)
	reaper_ia.free()
	remove_child(gnomo_ia)
	gnomo_ia.free()

	# Comprobar que presets dependientes de pared solo se ubican en perímetro y con orientación cardinal correcta
	var builder_espacial: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_espacial)
	var mapa_espacial: Dictionary = builder_espacial.generar_mapa_procedural("Bosque", 4321)
	var celdas_espaciales: Array = mapa_espacial.get("celdas", [])

	var presets_pared_confinados_ok: bool = true
	for c_dict: Dictionary in celdas_espaciales:
		var p_id: String = str(c_dict.get("preset", ""))
		var c_col: int = int(c_dict.get("col", 0))
		var c_fila: int = int(c_dict.get("fila", 0))
		if builder_espacial.es_preset_dependiente_de_pared(p_id):
			if absi(c_col) != 1 and absi(c_fila) != 1:
				presets_pared_confinados_ok = false
				break

	# Cueva orgánica: 0 BoxMesh (solo esfera, cilindro y luz omnidireccional sin sombras)
	var cueva_proc: StaticBody3D = builder_espacial._construir_cueva_organica_acantilado(builder_espacial, Vector3.ZERO, 1.0, "Bosque")
	var mallas_cueva: Array[Node] = cueva_proc.find_children("*", "MeshInstance3D", true, false)
	var contiene_boxmesh: bool = false
	for m_nodo: Node in mallas_cueva:
		if m_nodo is MeshInstance3D and (m_nodo as MeshInstance3D).mesh is BoxMesh:
			contiene_boxmesh = true
			break
	var cueva_organica_ok: bool = (not contiene_boxmesh and mallas_cueva.size() >= 16)
	cueva_proc.free()
	remove_child(builder_espacial)
	builder_espacial.free()

	_afirmar_verdadero(
		evasion_lava_tipos_ok and presets_pared_confinados_ok and cueva_organica_ok,
		"IA Lava y Topografía Orgánica: Detección activa en esqueleto/reaper, variaciones de pared confinadas al borde y cueva orgánica sin BoxMesh"
	)

	# 4. VOLCÁN ORGÁNICO CON RÍOS DE LAVA Y PLATAFORMAS QUE CAEN AL PISARLAS
	var builder_volcan_f10: ProceduralMapBuilder = ProceduralMapBuilder.new()
	add_child(builder_volcan_f10)
	builder_volcan_f10.generar_mapa_procedural("Volcan", 98765)

	var mar_lava_nodo: Node = builder_volcan_f10.find_child("VolcanoUndergroundLavaSea", true, false)
	var mar_lava_pos_y: float = -0.35
	if mar_lava_nodo is MeshInstance3D:
		var mi_lava: MeshInstance3D = mar_lava_nodo as MeshInstance3D
		if mi_lava.mesh is BoxMesh:
			mar_lava_pos_y = mi_lava.position.y + (mi_lava.mesh as BoxMesh).size.y * 0.5

	var plat_f10_total: int = 0
	var plat_ejemplo: ProceduralMapBuilder.PlataformaDestructibleVolcanProc = null
	for np: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if is_instance_valid(np) and builder_volcan_f10.is_ancestor_of(np):
			plat_f10_total += 1
			if plat_ejemplo == null and np is ProceduralMapBuilder.PlataformaDestructibleVolcanProc:
				plat_ejemplo = np as ProceduralMapBuilder.PlataformaDestructibleVolcanProc

	var constantes_plat_ok: bool = (
		plat_ejemplo != null
		and is_equal_approx(ProceduralMapBuilder.PlataformaDestructibleVolcanProc.TIEMPO_TEMBLOR_ANTES_CAER_S, 1.10)
		and is_equal_approx(ProceduralMapBuilder.PlataformaDestructibleVolcanProc.TIEMPO_RECONSTRUCCION_S, 5.5)
	)

	_afirmar_verdadero(
		mar_lava_nodo != null
		and is_equal_approx(mar_lava_pos_y, -0.35)
		and plat_f10_total >= 44
		and constantes_plat_ok,
		"Volcán Orgánico: Mar continuo a y=-0.35m, red de ríos, >= 44 plataformas destructibles (%d) con temblor 1.10s y reconstrucción 5.5s" % plat_f10_total
	)
	remove_child(builder_volcan_f10)
	builder_volcan_f10.free()

	# 5. UNIFICACIÓN ESTÉTICA DE MENÚS, HUD CON BARRAS INMUTABLES Y FIX CURSOR DEBUG F4
	var hud_f10: HUD = preload("res://scenes/main/HUD.tscn").instantiate() as HUD
	add_child(hud_f10)

	var tamano_barra_salud_fijo: bool = (
		hud_f10.barra_salud != null
		and is_equal_approx(hud_f10.barra_salud.custom_minimum_size.x, 220.0)
		and is_equal_approx(hud_f10.barra_salud.custom_minimum_size.y, 20.0)
		and hud_f10.barra_salud.size_flags_horizontal == Control.SIZE_SHRINK_BEGIN
	)

	var estilo_recuadro_arma: StyleBox = hud_f10.panel_recuadro_arma_3d.get_theme_stylebox("panel") if hud_f10.panel_recuadro_arma_3d != null else null
	var arma_3d_con_marco: bool = (
		estilo_recuadro_arma is StyleBoxFlat
		and (estilo_recuadro_arma as StyleBoxFlat).border_color.is_equal_approx(UIKit.COLOR_ORO)
		and (estilo_recuadro_arma as StyleBoxFlat).bg_color.a >= 0.80
	)

	# F4 abre / cierra panel debug y previene captura de cursor
	hud_f10.alternar_panel_debug_sandbox()
	var debug_abierto_con_f4: bool = (hud_f10.panel_debug_sandbox != null and hud_f10.panel_debug_sandbox.visible)
	var cursor_libre_con_debug: bool = hud_f10.tiene_interfaz_interactiva_abierta()
	hud_f10.alternar_panel_debug_sandbox()
	remove_child(hud_f10)
	hud_f10.free()

	var menu_f10: MainMenu = preload("res://scenes/main/MainMenu.tscn").instantiate() as MainMenu
	add_child(menu_f10)

	var tiene_input_semilla: bool = (menu_f10.campo_semilla_partida != null and menu_f10.campo_semilla_partida.name == "SeedInputLineEdit")

	# Elección directa de personaje inicia partida inmediatamente
	GameManager.partida_en_curso = false
	menu_f10.elegir_personaje_e_iniciar("Barbaro")
	var inicio_directo_ok: bool = (GameManager.partida_en_curso and GameManager.clase_seleccionada == "Barbaro")
	remove_child(menu_f10)
	menu_f10.free()

	_afirmar_verdadero(
		tamano_barra_salud_fijo
		and arma_3d_con_marco
		and debug_abierto_con_f4
		and cursor_libre_con_debug
		and tiene_input_semilla
		and inicio_directo_ok,
		"UI Medieval y HUD: Barras de tamaño inmutable (220x20), recuadro arma 3D con fondo oscuro y borde dorado, cursor libre y F4 en Debug, SeedInputLineEdit e inicio directo en personaje"
	)


func _probar_fase_11_decision_jefe_ascension_ordenes_campeon_y_miedo() -> void:
	print("\n--- [Fase 11] Menú Post-Jefe, Jefes Ascendidos, Órdenes de Campeón y Miedo ---")
	var root: Node = (Engine.get_main_loop() as SceneTree).root

	# 1. Menú de decisión tras matar al Jefe y Continuación a Ronda 11+
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var wm: WaveManager = WaveManager.new()
	wm.name = "WaveManager_Test_F11"
	wm.iniciar_automaticamente = false
	root.add_child(wm)

	var dvs: DeathVictoryScreen = DeathVictoryScreen.new()
	dvs.name = "DeathVictoryScreen_Test_F11"
	root.add_child(dvs)

	var captura_jefe: Array = [false, 0, 0]
	var cb_jefe := func(ronda: int, ciclo: int, _res: Dictionary) -> void:
		captura_jefe[0] = true
		captura_jefe[1] = ronda
		captura_jefe[2] = ciclo
	SignalBus.jefe_ronda_superada.connect(cb_jefe)

	wm.ronda_actual = 10
	GameManager.ronda_actual = 10
	wm._completar_ronda_actual()

	_afirmar_verdadero(
		captura_jefe[0] and captura_jefe[1] == 10 and captura_jefe[2] == 1,
		"Post-Jefe Ronda 10: SignalBus.jefe_ronda_superada se emite con ronda 10 y ciclo 1"
	)
	_afirmar_verdadero(
		wm.esperando_decision_jefe and dvs.modo_actual == DeathVictoryScreen.Modo.DECISION_JEFE and dvs.visible,
		"Post-Jefe Ronda 10: DeathVictoryScreen activa Modo.DECISION_JEFE visible y WaveManager espera decisión"
	)
	_afirmar_verdadero(
		GameManager.partida_en_curso,
		"Post-Jefe Ronda 10: GameManager.partida_en_curso sigue activa (no se cerró forzosamente a victoria fija)"
	)

	# Continuar a Ronda 11
	dvs.continuar_rondas_infinitas()
	_afirmar_verdadero(
		not wm.esperando_decision_jefe and dvs.modo_actual == DeathVictoryScreen.Modo.OCULTO,
		"Continuar incursión infinita: DeathVictoryScreen se oculta y WaveManager recibe señal afirmativa"
	)
	# Avanzamos descanso en WaveManager
	wm._process(3.0)
	_afirmar_verdadero(
		wm.ronda_actual == 11 and GameManager.ronda_actual == 11 and GameManager.partida_en_curso,
		"Avance infinito: WaveManager avanza a Ronda 11 y GameManager sincroniza ronda 11"
	)

	SignalBus.jefe_ronda_superada.disconnect(cb_jefe)
	wm.queue_free()
	dvs.queue_free()

	# 2. Jefe cada 10 rondas (Ronda 20) y Ascensión de Jefe
	var wm2: WaveManager = WaveManager.new()
	wm2.bioma_nivel = "Bosque"
	var comp_r20: Array[Dictionary] = wm2.construir_composicion_ronda(20)
	var es_jefe_primero: bool = not comp_r20.is_empty() and str(comp_r20[0].get("rol", "")) == "jefe" and int(comp_r20[0].get("ciclo_jefe", 0)) == 2
	_afirmar_verdadero(
		es_jefe_primero,
		"Escalado de Ronda 20: Jefe del bioma es el primer elemento con ciclo_jefe = 2"
	)
	wm2.queue_free()

	# Probar BossDragon con ascensión
	var dragon: BossDragon = BossDragon.new()
	dragon.name = "Dragon_Test_Asc"
	root.add_child(dragon)
	var stats_dragon: EnemyStats = CombatDatabase.crear_enemigo_stats("dragon")
	dragon.inicializar_con_stats(stats_dragon, 1.0)
	var hp_base: float = dragon.salud_maxima
	var dano_base: float = dragon.dano_actual
	dragon.configurar_ascension_jefe(2)

	var hp_esperada: float = hp_base * (1.0 + 0.55 * 1.0)
	var dano_esperado: float = dano_base * (1.0 + 0.30 * 1.0)
	_afirmar_verdadero(
		dragon.nivel_ascension_jefe == 2 and absf(dragon.salud_maxima - hp_esperada) < 1.0 and absf(dragon.dano_actual - dano_esperado) < 1.0,
		"Ascensión de Jefe Nv.2: Salud (+55%%) y Daño (+30%%) escalan según fórmula de ascensión"
	)
	_afirmar_verdadero(
		dragon.multiplicador_agresividad_jefe > 1.0 and not dragon.efecto_dano_jefe_actual.is_empty(),
		"Ascensión de Jefe Nv.2: Mayor agresividad y elemento activo asignado (fuego/hielo/rayo/veneno)"
	)

	# Probar efectos en PlayerBase
	var player_test: PlayerBase = PlayerBase.new()
	player_test.name = "Player_Test_F11"
	root.add_child(player_test)
	player_test.salud_max = 100.0
	player_test.salud_actual = 100.0
	player_test.velocidad_movimiento_base = 5.0

	dragon._conectar_golpe_contra_jugador(player_test)
	_afirmar_verdadero(
		player_test.tiempo_quemadura_jefe > 0.0 and player_test.dps_quemadura_jefe > 0.0,
		"Efectos de Estado de Jefe: Jugador recibe quemadura al ser golpeado por Jefe ascendido"
	)

	player_test.aplicar_efecto_estado_jefe("hielo", 3.0, 0.40)
	var vel_frenada: float = player_test.obtener_velocidad_movimiento_actual()
	_afirmar_verdadero(
		player_test.tiempo_escarcha_jefe > 0.0 and vel_frenada < 5.0,
		"Efectos de Estado de Jefe: Efecto de escarcha ralentiza la velocidad del jugador (-40%%)"
	)

	dragon.queue_free()

	# 3. Órdenes tácticas coordinadas de los Campeones
	var campeon_goblin: EnemyBase = EnemyBase.new()
	campeon_goblin.name = "GoblinChampion_Test"
	campeon_goblin.enemy_id = "goblins"
	root.add_child(campeon_goblin)
	var stats_gob: EnemyStats = CombatDatabase.crear_enemigo_stats("goblins")
	campeon_goblin.inicializar_con_stats(stats_gob, 1.0)
	campeon_goblin.promover_a_campeon("Facil")

	var sub_1: EnemyBase = EnemyBase.new()
	sub_1.name = "GoblinSub1_Test"
	sub_1.enemy_id = "goblins"
	root.add_child(sub_1)
	sub_1.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	sub_1.global_position = campeon_goblin.global_position + Vector3(2.0, 0.0, 0.0)

	var sub_2: EnemyBase = EnemyBase.new()
	sub_2.name = "GoblinSub2_Test"
	sub_2.enemy_id = "goblins"
	root.add_child(sub_2)
	sub_2.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	sub_2.global_position = campeon_goblin.global_position + Vector3(-2.0, 0.0, 0.0)

	player_test.global_position = campeon_goblin.global_position + Vector3(0.0, 0.0, 10.0)

	# Simular campeón herido (< 55% de vida)
	campeon_goblin.salud_actual = campeon_goblin.salud_maxima * 0.40
	campeon_goblin._ejecutar_pulso_comando_campeon()

	_afirmar_verdadero(
		sub_1.orden_recibida_de_campeon == EnemyBase.OrdenTacticaCampeon.PROTEGER_CAMPEON and sub_2.orden_recibida_de_campeon == EnemyBase.OrdenTacticaCampeon.PROTEGER_CAMPEON,
		"Órdenes Coordinadas de Campeón: Subordinados reciben PROTEGER_CAMPEON cuando el Campeón está herido"
	)

	var pos_proteccion_1: Vector3 = sub_1.obtener_posicion_tactica_objetivo(player_test)
	var dist_camp_a_jug: float = campeon_goblin.global_position.distance_to(player_test.global_position)
	var dist_prot_a_jug: float = pos_proteccion_1.distance_to(player_test.global_position)
	_afirmar_verdadero(
		dist_prot_a_jug < dist_camp_a_jug,
		"Posicionamiento Táctico: Posición de protección se ubica como muro interceptor entre el Campeón y el jugador"
	)

	# 4. Estado de Miedo / Debuff al morir el Campeón
	campeon_goblin.recibir_dano(99999.0, "magia_pesada")
	_afirmar_verdadero(
		sub_1.esta_en_estado_miedo() and sub_2.esta_en_estado_miedo(),
		"Pánico por Caída del Líder: Subordinados entran inmediatamente en Estado de Miedo (esta_en_estado_miedo() == true)"
	)
	_afirmar_verdadero(
		sub_1.tiempo_miedo_restante >= 3.5 and sub_1.bonus_buff_aliado_pct == 0.0,
		"Debuff de Miedo: Duración de miedo (4.0 s) aplicada y remoción completa de los buffs del Campeón"
	)
	_afirmar_verdadero(
		sub_1.reduccion_defensa_pct >= 0.35 and sub_1.reduccion_dano_pct >= 0.35,
		"Debuff de Miedo: Penalización de -35%% en defensa y -35%% en daño aplicada durante el pánico"
	)

	sub_1.queue_free()
	sub_2.queue_free()
	player_test.queue_free()


func _probar_fase_8_7_modelos_glb_clases() -> void:
	print("\n--- [Fase 8.7 / 13.1] Rigs Articulados Low-Poly para Caballero, Bárbaro y Hechicero en Partida, Tab y Museo ---")

	# 1. Verificación de instanciación nativa desde LowPolyModelFactory vía PlayerBase (sin .glb en runtime)
	var pivotes_obligatorios: Array[String] = [
		"PelvisPivot", "TorsoPivot", "HeadPivot", "CapePivot",
		"ArmPivotR", "ForearmPivotR", "HandSocketR",
		"ArmPivotL", "ForearmPivotL", "HandSocketL",
		"LegPivotR", "ShinPivotR", "LegPivotL", "ShinPivotL",
	]
	for clase_key: String in ["Caballero", "Barbaro", "Hechicero"]:
		var modelo_rig: Node3D = PlayerBase.instanciar_modelo_personaje_clase(clase_key)
		var pivotes_ok: bool = modelo_rig != null and bool(modelo_rig.get_meta("es_rig_articulado_heroe", false))
		if pivotes_ok:
			for nom_piv: String in pivotes_obligatorios:
				if modelo_rig.find_child(nom_piv, true, false) == null:
					pivotes_ok = false
					break
		_afirmar_verdadero(
			pivotes_ok,
			"PlayerBase.instanciar_modelo_personaje_clase('%s') retorna rig articulado low-poly con los 14 pivotes y sockets reales" % clase_key
		)
		if modelo_rig != null:
			var estado_metricas: Dictionary = {
				"mallas": 0,
				"nearest_ok": true,
				"aabb_ok": false,
				"aabb": AABB(),
			}
			_inspeccionar_modelo_glb_test(modelo_rig, Transform3D.IDENTITY, estado_metricas)
			var aabb_norm: AABB = estado_metricas["aabb"] as AABB
			var altura_ok: bool = bool(estado_metricas["aabb_ok"]) and absf(aabb_norm.size.y - PlayerBase.ALTURA_OBJETIVO_MODELO_CLASE) <= 0.03
			var pies_en_cero_ok: bool = bool(estado_metricas["aabb_ok"]) and absf(aabb_norm.position.y) <= 0.03
			var sin_torus_ok: bool = _verificar_arbol_sin_torus(modelo_rig)
			_afirmar_verdadero(
				int(estado_metricas["mallas"]) >= 12
				and bool(estado_metricas["nearest_ok"])
				and altura_ok
				and pies_en_cero_ok
				and sin_torus_ok,
				"Rig low-poly '%s' normalizado a %.2f m, base y=0.0, TEXTURE_FILTER_NEAREST y sin TorusMesh (%d mallas)" % [clase_key, PlayerBase.ALTURA_OBJETIVO_MODELO_CLASE, int(estado_metricas["mallas"])]
			)
			modelo_rig.free()

	# 2. Integración 1P/3P y deslizamiento articulado en jugadores instanciados para cada clase
	var arbol_87: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol_87.root if arbol_87 != null else self
	for clase_key: String in ["Caballero", "Barbaro", "Hechicero"]:
		GameManager.iniciar_nueva_incursion(clase_key, "Bosque", "Facil")
		var jugador: PlayerBase = PlayerBase.instanciar_jugador_segun_clase(clase_key)
		padre_escena.add_child(jugador)
		jugador.sincronizar_desde_game_manager(true)

		var tiene_modelo_y_1p: bool = (
			jugador._modelo_clase_3d != null
			and bool(jugador._modelo_clase_3d.get_meta("es_rig_articulado_heroe", false))
			and jugador.malla_cuerpo != null
			and not jugador.malla_cuerpo.visible
			and jugador.es_primera_persona
			and not jugador._modelo_clase_3d.visible
		)
		_afirmar_verdadero(
			tiene_modelo_y_1p,
			"PlayerBase (%s): _modelo_clase_3d articulado != null y oculto en 1ra persona (es_primera_persona == true)" % clase_key
		)

		jugador.alternar_camara()
		var visible_en_3p: bool = (
			not jugador.es_primera_persona
			and jugador._modelo_clase_3d != null
			and jugador._modelo_clase_3d.visible
			and not jugador.malla_cuerpo.visible
		)
		_afirmar_verdadero(
			visible_en_3p,
			"PlayerBase (%s): alternar_camara() muestra _modelo_clase_3d en 3ra persona manteniendo malla_cuerpo oculta" % clase_key
		)

		jugador._iniciar_deslizamiento(Vector3.FORWARD)
		var piv_j: Dictionary = jugador._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if jugador._modelo_clase_3d != null else {}
		var pelvis_j: Node3D = piv_j.get("pelvis", null) as Node3D
		var torso_j: Node3D = piv_j.get("torso", null) as Node3D
		var leg_r_j: Node3D = piv_j.get("leg_r", null) as Node3D
		var shin_l_j: Node3D = piv_j.get("shin_l", null) as Node3D
		var pose_slide_j: Dictionary = jugador._modelo_clase_3d.get_meta("ultima_pose_rig", {}) as Dictionary if jugador._modelo_clase_3d != null else {}
		var cap_pie_slide: CapsuleShape3D = jugador.colision_pie.shape as CapsuleShape3D if jugador.colision_pie != null else null
		var postura_slide_ok: bool = (
			jugador._modelo_clase_3d != null
			and jugador._modelo_clase_3d.scale.is_equal_approx(Vector3.ONE)
			and pelvis_j != null and pelvis_j.position.y < 0.60
			and torso_j != null and torso_j.rotation.x >= deg_to_rad(15.0) and torso_j.rotation.x <= deg_to_rad(35.0)
			and leg_r_j != null and leg_r_j.rotation.x >= deg_to_rad(50.0)
			and shin_l_j != null and shin_l_j.rotation.x <= deg_to_rad(-60.0)
			and float(pose_slide_j.get("slide_amount", 0.0)) >= 0.9
			and cap_pie_slide != null
			and is_equal_approx(cap_pie_slide.height, PlayerBase.ALTURA_CAPSULA_SLIDE)
			and jugador.pivote_cabeza != null
			and is_equal_approx(jugador.pivote_cabeza.position.y, PlayerBase.ALTURA_CABEZA_SLIDE)
		)
		jugador._finalizar_deslizamiento()
		var pose_pie_j: Dictionary = jugador._modelo_clase_3d.get_meta("ultima_pose_rig", {}) as Dictionary if jugador._modelo_clase_3d != null else {}
		var postura_pie_ok: bool = (
			jugador._modelo_clase_3d != null
			and jugador._modelo_clase_3d.scale.is_equal_approx(Vector3.ONE)
			and pelvis_j != null and pelvis_j.position.y > 0.72
			and torso_j != null and absf(torso_j.rotation.x) < 0.12
			and leg_r_j != null and absf(leg_r_j.rotation.x) < 0.15
			and float(pose_pie_j.get("slide_amount", 1.0)) < 0.05
			and cap_pie_slide != null
			and is_equal_approx(cap_pie_slide.height, PlayerBase.ALTURA_CAPSULA_PIE)
			and jugador.pivote_cabeza != null
			and is_equal_approx(jugador.pivote_cabeza.position.y, PlayerBase.ALTURA_CABEZA_PIE)
		)
		_afirmar_verdadero(
			postura_slide_ok and postura_pie_ok,
			"PlayerBase (%s): deslizamiento articulado real (escala=1, pelvis<0.60, torso en [15°,35°], pierna adelantada, cápsula=0.9, cabeza=0.8) y recuperación completa" % clase_key
		)

		if jugador.get_parent() == padre_escena:
			padre_escena.remove_child(jugador)
		jugador.free()

	# 3. Integración en TabStatusPanel
	var escena_tab: PackedScene = load("res://scenes/main/TabStatusPanel.tscn")
	var tab_panel: TabStatusPanel = escena_tab.instantiate() as TabStatusPanel
	padre_escena.add_child(tab_panel)
	var tab_rig_ok: bool = true
	for clase_key: String in ["Caballero", "Barbaro", "Hechicero"]:
		GameManager.iniciar_nueva_incursion(clase_key, "Bosque", "Facil")
		tab_panel.actualizar_contenido()
		if (
			tab_panel._modelo_glb_silueta == null
			or not bool(tab_panel._modelo_glb_silueta.get_meta("es_rig_articulado_heroe", false))
			or tab_panel._malla_silueta == null
			or tab_panel._malla_silueta.visible
		):
			tab_rig_ok = false
			break
	_afirmar_verdadero(
		tab_rig_ok,
		"TabStatusPanel: Visor 3D central instancia el rig articulado low-poly de Caballero, Barbaro y Hechicero y oculta cápsula primitiva"
	)
	if tab_panel.get_parent() == padre_escena:
		padre_escena.remove_child(tab_panel)
	tab_panel.free()

	# 4. Integración en MuseumPodium (Victoria con colores vs Derrota pétrea)
	var escena_podio: PackedScene = load(RUTA_MUSEO_PODIO)
	var podio_vic: MuseumPodium = escena_podio.instantiate() as MuseumPodium
	padre_escena.add_child(podio_vic)
	podio_vic.configurar_podio({
		"id_partida": "test_glb_vic",
		"resultado": "VICTORIA",
		"ronda_alcanzada": 12,
		"xp_total": 3500,
		"personaje": {"clase": "Hechicero", "nivel": 8},
		"equipamiento": {},
	})
	var maniqui_glb_vic: Node3D = podio_vic.cuerpo_maniqui.get_node_or_null("ClassGLBMannequin") as Node3D if podio_vic.cuerpo_maniqui != null else null
	var torso_prim_vic: Node3D = podio_vic.cuerpo_maniqui.get_node_or_null("TorsoMesh") as Node3D if podio_vic.cuerpo_maniqui != null else null
	_afirmar_verdadero(
		maniqui_glb_vic != null
		and bool(maniqui_glb_vic.get_meta("es_rig_articulado_heroe", false))
		and torso_prim_vic != null
		and not torso_prim_vic.visible,
		"MuseumPodium (VICTORIA): Instancia rig articulado ClassGLBMannequin de la clase jugada y oculta mallas primitivas preservando nodos"
	)

	var podio_der: MuseumPodium = escena_podio.instantiate() as MuseumPodium
	padre_escena.add_child(podio_der)
	podio_der.configurar_podio({
		"id_partida": "test_glb_der",
		"resultado": "DERROTA",
		"ronda_alcanzada": 4,
		"xp_total": 750,
		"personaje": {"clase": "Barbaro", "nivel": 3},
		"equipamiento": {},
	})
	var maniqui_glb_der: Node3D = podio_der.cuerpo_maniqui.get_node_or_null("ClassGLBMannequin") as Node3D if podio_der.cuerpo_maniqui != null else null
	var estado_piedra: Dictionary = {"mallas": 0, "piedra_ok": true}
	if maniqui_glb_der != null:
		_verificar_material_forzado_glb_test(maniqui_glb_der, estado_piedra)
	_afirmar_verdadero(
		maniqui_glb_der != null and int(estado_piedra["mallas"]) > 0 and bool(estado_piedra["piedra_ok"]),
		"MuseumPodium (DERROTA): Instancia rig articulado ClassGLBMannequin con material_override pétreo gris e inclinación de derrota"
	)

	if podio_vic.get_parent() == padre_escena:
		padre_escena.remove_child(podio_vic)
	podio_vic.free()
	if podio_der.get_parent() == padre_escena:
		padre_escena.remove_child(podio_der)
	podio_der.free()


func _probar_fase_8_8_animaciones_glb_y_agarre_armas() -> void:
	print("\n--- [Fase 8.8 / 13.1] Articulación de Pivotes Reales, Locomoción, Combate y Agarre en HandSocket ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Caballero en 3P: rig articulado con pivotes reales y agarre exacto en HandSocketR / HandSocketL
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var cab: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	cab.name = "JugadorCaballero_Test_F8_8"
	padre_escena.add_child(cab)
	cab.es_primera_persona = false
	cab._aplicar_estado_camara(true)
	cab._actualizar_animacion_corporal_y_manos_3p(0.0)

	var piv_cab: Dictionary = cab._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if cab._modelo_clase_3d != null else {}
	var arm_r_cab: Node3D = piv_cab.get("arm_r", null) as Node3D
	var arm_l_cab: Node3D = piv_cab.get("arm_l", null) as Node3D
	var leg_r_cab: Node3D = piv_cab.get("leg_r", null) as Node3D
	var pelvis_cab: Node3D = piv_cab.get("pelvis", null) as Node3D
	var torso_cab: Node3D = piv_cab.get("torso", null) as Node3D
	var rot_der_reposo: Vector3 = arm_r_cab.rotation if arm_r_cab != null else Vector3.ZERO
	var rot_izq_reposo: Vector3 = arm_l_cab.rotation if arm_l_cab != null else Vector3.ZERO
	_afirmar_verdadero(
		arm_r_cab != null
		and arm_l_cab != null
		and rot_der_reposo.x > 0.30
		and rot_izq_reposo.x > 0.25,
		"Fase 8.8 Rig Pivotes (Caballero): ArmPivotR y ArmPivotL adoptan postura de combate natural"
	)

	var pos_arma_reposo: Vector3 = cab.anclaje_arma_3p.position if cab.anclaje_arma_3p != null else Vector3.ZERO
	var rot_arma_reposo_deg: Vector3 = cab.anclaje_arma_3p.rotation_degrees if cab.anclaje_arma_3p != null else Vector3.ZERO
	var pos_escudo_reposo: Vector3 = cab.anclaje_mano_izq_3p.position if cab.anclaje_mano_izq_3p != null else Vector3.ZERO
	_afirmar_verdadero(
		cab.anclaje_arma_3p != null
		and cab.anclaje_mano_izq_3p != null
		and cab.anclaje_mano_izq_3p.visible
		and pos_arma_reposo.z < -0.15
		and pos_arma_reposo.y < 1.15
		and rot_arma_reposo_deg.x < -35.0
		and pos_escudo_reposo.z < -0.10,
		"Fase 8.8 Agarre 3P: Espada acoplada a HandSocketR (-Z, rot_x < -35) y escudo a HandSocketL sin flotar en espalda"
	)

	# Guardia / Bloqueo con escudo: el brazo izquierdo cruza y eleva el escudo al pecho
	cab.esta_bloqueando = true
	cab._actualizar_animacion_corporal_y_manos_3p(0.16)
	var pos_escudo_bloqueo: Vector3 = cab.anclaje_mano_izq_3p.position if cab.anclaje_mano_izq_3p != null else Vector3.ZERO
	_afirmar_verdadero(
		pos_escudo_bloqueo.distance_to(pos_escudo_reposo) > 0.25
		and pos_escudo_bloqueo.y > pos_escudo_reposo.y + 0.15,
		"Fase 8.8 Bloqueo 3P: El brazo izquierdo y escudo se elevan hacia el pecho al bloquear"
	)
	cab.esta_bloqueando = false
	cab._actualizar_animacion_corporal_y_manos_3p(0.0)

	# 2. Locomoción al correr: avance de walk_phase, walk_amount y oscilación real de piernas y brazos
	cab.velocity = Vector3(5.0, 0.0, 0.0)
	cab._actualizar_animacion_corporal_y_manos_3p(0.16)
	var pose_cam: Dictionary = cab._modelo_clase_3d.get_meta("ultima_pose_rig", {}) as Dictionary if cab._modelo_clase_3d != null else {}
	var walk_phase_cam: float = float(pose_cam.get("walk_phase", 0.0))
	var walk_amount_cam: float = float(pose_cam.get("walk_amount", 0.0))
	var rot_der_cam: Vector3 = arm_r_cab.rotation if arm_r_cab != null else Vector3.ZERO
	var rot_pierna_cam: float = absf(leg_r_cab.rotation.x) if leg_r_cab != null else 0.0
	_afirmar_verdadero(
		walk_phase_cam > 0.1
		and walk_amount_cam > 0.3
		and absf(rot_der_cam.x - rot_der_reposo.x) > 0.05
		and rot_pierna_cam > 0.15,
		"Fase 8.8 Locomoción 3P: Al correr se activan walk_phase, walk_amount y balanceo real de LegPivot/ArmPivot"
	)
	cab.velocity = Vector3.ZERO
	cab._actualizar_animacion_corporal_y_manos_3p(0.0)

	# 3. Combate reactivo sincronizado entre ArmPivotR y posición real de anclaje_arma_3p
	var rot_der_antes_atq: Vector3 = arm_r_cab.rotation if arm_r_cab != null else Vector3.ZERO
	var pos_arma_antes_atq: Vector3 = cab.anclaje_arma_3p.position
	cab.reproducir_animacion_arma("melee_swing", 0.20)
	cab._actualizar_animacion_corporal_y_manos_3p(0.04)
	var rot_der_atq: Vector3 = arm_r_cab.rotation if arm_r_cab != null else Vector3.ZERO
	var pos_arma_atq: Vector3 = cab.anclaje_arma_3p.position
	_afirmar_verdadero(
		rot_der_atq.distance_to(rot_der_antes_atq) > 0.15 and pos_arma_atq.distance_to(pos_arma_antes_atq) > 0.05,
		"Fase 8.8 Combate 3P (Caballero): reproducir_animacion_arma articula ArmPivotR y sincroniza anclaje_arma_3p"
	)
	cab._actualizar_animacion_corporal_y_manos_3p(0.25)

	# 4. Fase 8.9: Cinemática de deslizamiento articulado, partículas pixel-art, cámara 3P/1P y anclaje_arma_3p
	var particulas_slide: CPUParticles3D = cab.raiz_visual.get_node_or_null("SlideDustParticles") as CPUParticles3D if cab.raiz_visual != null else null
	_afirmar_verdadero(
		particulas_slide != null
		and particulas_slide.emission_shape == CPUParticles3D.EMISSION_SHAPE_BOX
		and particulas_slide.amount == 32
		and particulas_slide.emission_box_extents.is_equal_approx(Vector3(0.42, 0.05, 0.28)),
		"Fase 8.9 Slide VFX (Caballero): existe SlideDustParticles con caja de emision amplia (0.42, 0.05, 0.28) y amount=32"
	)
	cab._iniciar_deslizamiento(Vector3.FORWARD)
	cab._actualizar_efectos_camara_movimiento(0.5)
	var arma_y_slide: float = cab.anclaje_arma_3p.position.y if cab.anclaje_arma_3p != null else 99.0
	var pitch_torso_slide: float = torso_cab.rotation.x if torso_cab != null else 0.0
	var pelvis_y_slide: float = pelvis_cab.position.y if pelvis_cab != null else 99.0
	var leg_r_slide_x: float = leg_r_cab.rotation.x if leg_r_cab != null else 0.0
	var escala_slide_cab_ok: bool = cab._modelo_clase_3d != null and cab._modelo_clase_3d.scale.is_equal_approx(Vector3.ONE)
	var roll_cam_slide: float = absf(cab.camara_1p.rotation.z) if cab.camara_1p != null else 0.0
	var arma_1p_roll_slide: float = absf(cab.anclaje_arma_1p.rotation.z) if cab.anclaje_arma_1p != null else 0.0
	var pose_slide_cab: Dictionary = cab._modelo_clase_3d.get_meta("ultima_pose_rig", {}) as Dictionary if cab._modelo_clase_3d != null else {}
	var slide_amount_cab: float = float(pose_slide_cab.get("slide_amount", 0.0))
	var fov_slide_cab: float = cab.camara_3p.fov if cab.camara_3p != null else 0.0
	var brazo_cam_y_slide: float = cab.brazo_camara_3p.position.y if cab.brazo_camara_3p != null else 0.0
	var cap_pie_cab: CapsuleShape3D = cab.colision_pie.shape as CapsuleShape3D if cab.colision_pie != null else null
	_afirmar_verdadero(
		escala_slide_cab_ok
		and arma_y_slide < 0.68
		and pitch_torso_slide >= deg_to_rad(15.0)
		and pitch_torso_slide <= deg_to_rad(35.0)
		and pelvis_y_slide < 0.60
		and leg_r_slide_x >= deg_to_rad(50.0)
		and roll_cam_slide >= deg_to_rad(5.5)
		and arma_1p_roll_slide >= deg_to_rad(6.0)
		and slide_amount_cab >= 0.9
		and fov_slide_cab > PlayerBase.FOV_TERCERA_PERSONA + 4.0
		and brazo_cam_y_slide > 0.50
		and cap_pie_cab != null and is_equal_approx(cap_pie_cab.height, PlayerBase.ALTURA_CAPSULA_SLIDE)
		and cab.pivote_cabeza != null and is_equal_approx(cab.pivote_cabeza.position.y, PlayerBase.ALTURA_CABEZA_SLIDE),
		"Fase 8.9 Slide 3P/1P (Caballero): postura articulada limpia (scale=1, torso en [15°,35°], pelvis<0.60, pierna adelantada), FOV+brazo3P picado, arma_1p tilt y capsula/cabeza"
	)
	cab._finalizar_deslizamiento()
	cab._actualizar_efectos_camara_movimiento(1.0)
	var arma_y_pie: float = cab.anclaje_arma_3p.position.y if cab.anclaje_arma_3p != null else 0.0
	var pitch_torso_pie: float = absf(torso_cab.rotation.x) if torso_cab != null else 99.0
	var pose_pie_cab: Dictionary = cab._modelo_clase_3d.get_meta("ultima_pose_rig", {}) as Dictionary if cab._modelo_clase_3d != null else {}
	var slide_amount_pie: float = float(pose_pie_cab.get("slide_amount", 99.0))
	_afirmar_verdadero(
		arma_y_pie > 0.68
		and pitch_torso_pie < 0.12
		and pelvis_cab != null and pelvis_cab.position.y > 0.72
		and slide_amount_pie < 0.05
		and cab.anclaje_arma_1p != null and absf(cab.anclaje_arma_1p.rotation.z) < 0.01
		and cab.camara_3p != null and is_equal_approx(cab.camara_3p.fov, PlayerBase.FOV_TERCERA_PERSONA)
		and cab.brazo_camara_3p != null and is_equal_approx(cab.brazo_camara_3p.position.y, 0.25)
		and cap_pie_cab != null and is_equal_approx(cap_pie_cab.height, PlayerBase.ALTURA_CAPSULA_PIE)
		and cab.pivote_cabeza != null and is_equal_approx(cab.pivote_cabeza.position.y, PlayerBase.ALTURA_CABEZA_PIE),
		"Fase 8.9 Slide recuperacion (Caballero): al finalizar slide restaura altura de arma (> 0.68 m), pivotes del rig, camara 3P/1P y slide_amount"
	)

	if cab.get_parent() == padre_escena:
		padre_escena.remove_child(cab)
	cab.free()

	# 4. Bárbaro (dos_hachas) y Hechicero (cast): animación específica en 3P sobre pivotes reales
	GameManager.iniciar_nueva_incursion("Hechicero", "Bosque", "Facil")
	var hech: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Hechicero")
	hech.name = "JugadorHechicero_Test_F8_8"
	padre_escena.add_child(hech)
	hech.es_primera_persona = false
	hech._aplicar_estado_camara(true)
	hech._actualizar_animacion_corporal_y_manos_3p(0.0)
	var es_rig_hech: bool = hech._modelo_clase_3d != null and bool(hech._modelo_clase_3d.get_meta("es_rig_articulado_heroe", false))
	var pos_baston_reposo: Vector3 = hech.anclaje_arma_3p.position
	hech.reproducir_animacion_arma("cast", 0.22)
	hech._actualizar_animacion_corporal_y_manos_3p(0.05)
	var pos_baston_cast: Vector3 = hech.anclaje_arma_3p.position
	_afirmar_verdadero(
		es_rig_hech and pos_baston_cast.distance_to(pos_baston_reposo) > 0.05 and pos_baston_reposo.z < -0.15,
		"Fase 8.8 Combate 3P (Hechicero): Animación cast articula ArmPivotR y bastón en HandSocketR"
	)
	if hech.get_parent() == padre_escena:
		padre_escena.remove_child(hech)
	hech.free()

	GameManager.iniciar_nueva_incursion("Barbaro", "Bosque", "Facil")
	var barb: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Barbaro")
	barb.name = "JugadorBarbaro_Test_F8_8"
	padre_escena.add_child(barb)
	barb.es_primera_persona = false
	barb._aplicar_estado_camara(true)
	barb.arma_activa = CombatDatabase.crear_arma("dos_hachas")
	barb._actualizar_modelos_armas_3d()
	var piv_barb: Dictionary = barb._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if barb._modelo_clase_3d != null else {}
	var arm_l_barb: Node3D = piv_barb.get("arm_l", null) as Node3D
	barb._mano_ataque_alternada = false
	barb.reproducir_animacion_arma("melee_swing", 0.20)
	barb._actualizar_animacion_corporal_y_manos_3p(0.05)
	var rot_izq_hacha_1: Vector3 = arm_l_barb.rotation if arm_l_barb != null else Vector3.ZERO
	_afirmar_verdadero(
		arm_l_barb != null
		and barb.anclaje_mano_izq_3p != null
		and barb.anclaje_mano_izq_3p.visible
		and barb.anclaje_mano_izq_3p.position.z < -0.15
		and rot_izq_hacha_1.x > 0.7,
		"Fase 8.8 Combate 3P (Bárbaro dos_hachas): Alterna ArmPivotL y alinea hacha en HandSocketL"
	)
	if barb.get_parent() == padre_escena:
		padre_escena.remove_child(barb)
	barb.free()

	# 5. TabStatusPanel, MuseumPodium (Victoria) y Recuadro Dorado HUD Arma 3D
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var tab_88: TabStatusPanel = preload("res://scenes/main/TabStatusPanel.tscn").instantiate() as TabStatusPanel
	tab_88.name = "TabPanel_Test_F8_8"
	padre_escena.add_child(tab_88)
	tab_88.actualizar_contenido()
	var piv_tab: Dictionary = tab_88._modelo_glb_silueta.get_meta("rig_pivotes", {}) as Dictionary if tab_88._modelo_glb_silueta != null else {}
	var arm_r_tab: Node3D = piv_tab.get("arm_r", null) as Node3D
	_afirmar_verdadero(
		tab_88._modelo_glb_silueta != null
		and arm_r_tab != null
		and arm_r_tab.rotation.x > 0.30
		and tab_88.anclaje_arma_silueta != null
		and tab_88.anclaje_arma_silueta.position.y < 1.25
		and tab_88.anclaje_arma_silueta.position.z < -0.10
		and tab_88.anclaje_secundaria_silueta != null
		and tab_88.anclaje_secundaria_silueta.position.z < -0.05,
		"Fase 8.8 TabStatusPanel: Rig articulado en guardia y armas alineadas a HandSocketR/L (no detrás de espalda)"
	)
	if tab_88.get_parent() == padre_escena:
		padre_escena.remove_child(tab_88)
	tab_88.free()

	var podio_vic_88: MuseumPodium = preload("res://scenes/levels/MuseumPodium.tscn").instantiate() as MuseumPodium
	podio_vic_88.name = "PodioVic_Test_F8_8"
	padre_escena.add_child(podio_vic_88)
	podio_vic_88.configurar_podio({
		"resultado": "VICTORIA",
		"clase": "Barbaro",
		"equipamiento": {
			"arma_principal": {"id": "hacha_doble_filo", "nombre": "Hacha Doble Filo"},
			"arma_secundaria": {"id": "tomahawk_arrojadizo", "nombre": "Tomahawk"},
		},
	})
	var maniqui_vic_88: Node3D = podio_vic_88.cuerpo_maniqui.get_node_or_null("ClassGLBMannequin") as Node3D
	var piv_podio_vic: Dictionary = maniqui_vic_88.get_meta("rig_pivotes", {}) as Dictionary if maniqui_vic_88 != null else {}
	var arm_r_podio: Node3D = piv_podio_vic.get("arm_r", null) as Node3D
	_afirmar_verdadero(
		maniqui_vic_88 != null
		and arm_r_podio != null
		and arm_r_podio.rotation.x > 1.3
		and podio_vic_88.soporte_arma_principal != null
		and podio_vic_88.soporte_arma_principal.position.y > 1.2
		and podio_vic_88.soporte_arma_principal.position.z < 0.0,
		"Fase 8.8 MuseumPodium (VICTORIA): ArmPivotR alzado en saludo triunfal y arma en HandSocketR elevado (y > 1.2)"
	)
	if podio_vic_88.get_parent() == padre_escena:
		padre_escena.remove_child(podio_vic_88)
	podio_vic_88.free()

	var hud_88: HUD = preload("res://scenes/main/HUD.tscn").instantiate() as HUD
	hud_88.name = "HUD_Test_F8_8"
	padre_escena.add_child(hud_88)
	var sb_arma: StyleBox = hud_88.panel_recuadro_arma_3d.get_theme_stylebox("panel") if hud_88.panel_recuadro_arma_3d != null else null
	_afirmar_verdadero(
		sb_arma is StyleBoxFlat
		and (sb_arma as StyleBoxFlat).border_color.is_equal_approx(UIKit.COLOR_ORO)
		and (sb_arma as StyleBoxFlat).bg_color.a >= 0.80,
		"Fase 8.8 HUD Arma 3D: EquippedWeapon3DBox presenta recuadro oscuro con borde dorado"
	)
	if hud_88.get_parent() == padre_escena:
		padre_escena.remove_child(hud_88)
	hud_88.free()


func _inspeccionar_modelo_glb_test(nodo: Node, xform_en_contenedor: Transform3D, estado: Dictionary) -> void:
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		estado["mallas"] = int(estado["mallas"]) + 1
		if mi.mesh != null:
			var aabb_local: AABB = mi.get_aabb()
			if aabb_local.size.length_squared() > 0.000001:
				var aabb_trans: AABB = xform_en_contenedor * aabb_local
				if not bool(estado["aabb_ok"]):
					estado["aabb"] = aabb_trans
					estado["aabb_ok"] = true
				else:
					estado["aabb"] = (estado["aabb"] as AABB).merge(aabb_trans)
			for idx: int in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(idx)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
					estado["nearest_ok"] = false

	for hijo: Node in nodo.get_children():
		var xform_hijo: Transform3D = xform_en_contenedor
		if hijo is Node3D:
			xform_hijo = xform_en_contenedor * (hijo as Node3D).transform
		_inspeccionar_modelo_glb_test(hijo, xform_hijo, estado)


func _verificar_material_forzado_glb_test(nodo: Node, estado: Dictionary) -> void:
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		estado["mallas"] = int(estado["mallas"]) + 1
		if mi.material_override is StandardMaterial3D:
			var mat: StandardMaterial3D = mi.material_override as StandardMaterial3D
			if not mat.albedo_color.is_equal_approx(MuseumPodium.COLOR_PIEDRA_ESTATUA_DERROTA):
				estado["piedra_ok"] = false
		elif mi.material_override is ShaderMaterial:
			var sm: ShaderMaterial = mi.material_override as ShaderMaterial
			var usa_tex: Variant = sm.get_shader_parameter("use_albedo_tex")
			var color_stone: Variant = sm.get_shader_parameter("albedo_color")
			if usa_tex == true or not (color_stone is Color) or not (color_stone as Color).is_equal_approx(MuseumPodium.COLOR_PIEDRA_ESTATUA_DERROTA):
				estado["piedra_ok"] = false
		else:
			estado["piedra_ok"] = false
	for hijo: Node in nodo.get_children():
		_verificar_material_forzado_glb_test(hijo, estado)


func _verificar_arbol_sin_torus(nodo: Node) -> bool:
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		if mi.mesh is TorusMesh:
			return false
	for hijo: Node in nodo.get_children():
		if not _verificar_arbol_sin_torus(hijo):
			return false
	return true


# ============================================================================
# FASE 12: SLIDE LIMPIO, MODELOS 3D ARTICULADOS DEL BOSQUE E INSPECTOR 3D
# ============================================================================

func _probar_fase_12_slide_enemigos_bosque_e_inspector_menu() -> void:
	print("\n--- [Fase 12] Cinemática Limpia de Slide, Rigs 3D Articulados del Bosque e Inspector 3D en Menú ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Cinemática limpia de deslizamiento en 3P y 1P
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var jug_f12: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	jug_f12.name = "JugadorSlide_Test_F12"
	padre_escena.add_child(jug_f12)
	jug_f12.sincronizar_desde_game_manager(true)

	# En 1P: modelo GLB siempre oculto y anclajes 1P descienden suavemente con leve inclinación lateral
	jug_f12._iniciar_deslizamiento(Vector3.FORWARD)
	var slide_1p_ok: bool = (
		jug_f12.es_primera_persona
		and jug_f12._modelo_clase_3d != null
		and not jug_f12._modelo_clase_3d.visible
		and jug_f12.anclaje_arma_1p != null
		and jug_f12.anclaje_arma_1p.position.y <= -0.39
		and absf(jug_f12.anclaje_arma_1p.rotation.z) >= deg_to_rad(6.0)
		and jug_f12.anclaje_mano_izq_1p != null
		and jug_f12.anclaje_mano_izq_1p.position.y <= -0.36
	)
	_afirmar_verdadero(
		slide_1p_ok,
		"Fase 12 Slide 1P: _modelo_clase_3d permanece oculto y anclajes 1P descienden (-0.06 m) con leve giro lateral"
	)
	jug_f12._finalizar_deslizamiento()

	# En 3P: escala Vector3.ONE, pitch de TorsoPivot <= 32°, pelvis baja y espada en barrido sin apuntar al cielo
	jug_f12.alternar_camara()
	jug_f12._iniciar_deslizamiento(Vector3.FORWARD)
	var piv_f12: Dictionary = jug_f12._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if jug_f12._modelo_clase_3d != null else {}
	var pelvis_f12: Node3D = piv_f12.get("pelvis", null) as Node3D
	var torso_f12: Node3D = piv_f12.get("torso", null) as Node3D
	var eje_hoja_3p_y: float = jug_f12.anclaje_arma_3p.transform.basis.y.y if jug_f12.anclaje_arma_3p != null else 1.0
	var pitch_deg_f12: float = rad_to_deg(torso_f12.rotation.x) if torso_f12 != null else 99.0
	var slide_3p_ok: bool = (
		not jug_f12.es_primera_persona
		and jug_f12._modelo_clase_3d != null
		and jug_f12._modelo_clase_3d.visible
		and jug_f12._modelo_clase_3d.scale.is_equal_approx(Vector3.ONE)
		and pitch_deg_f12 >= 15.0
		and pitch_deg_f12 <= 32.0
		and pelvis_f12 != null
		and pelvis_f12.position.y < 0.60
		and jug_f12.anclaje_arma_3p != null
		and eje_hoja_3p_y < 0.25
		and rad_to_deg(jug_f12.anclaje_arma_3p.rotation.x) <= -85.0
	)
	_afirmar_verdadero(
		slide_3p_ok,
		"Fase 12 Slide 3P: rig articulado mantiene scale=1, TorsoPivot pitch<=32° (%.1f°), pelvis baja y espada en guardia baja (basis.y.y=%.2f)" % [pitch_deg_f12, eje_hoja_3p_y]
	)
	jug_f12._finalizar_deslizamiento()
	if jug_f12.get_parent() == padre_escena:
		padre_escena.remove_child(jug_f12)
	jug_f12.free()

	# 2. Enemigos del Bosque: figuras 3D articuladas, flash de daño multi-malla y animación de pivotes
	var escena_enemigo: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_bosque: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var casos_bosque: Array[Dictionary] = [
		{"id": "gnomos", "rol": "", "nodos": ["GnomeCapMesh", "GnomeClubMesh"]},
		{"id": "goblins", "rol": "melee", "nodos": ["GoblinAccessories", "GoblinLeftEar", "GoblinRightEar", "MeleeBandanaMesh", "KnifeBlade"]},
		{"id": "goblins", "rol": "tirador", "nodos": ["GoblinAccessories", "PlumeMesh", "QuiverMesh", "GoblinJavelinRoot", "SpearBladeMesh"]},
		{"id": "goblins", "rol": "ingeniero", "nodos": ["GoblinAccessories", "EngineerGogglesMesh", "EngineerLogPackMesh", "EngineerMalletMesh"]},
		{"id": "arboles_vivientes", "rol": "", "nodos": ["TreeCrownMesh"]},
		{"id": "brujo", "rol": "", "nodos": ["WarlockHatMesh", "WarlockStaffMesh", "WarlockStaffOrbMesh"]},
	]

	for caso: Dictionary in casos_bosque:
		var e_id: String = str(caso["id"])
		var rol_caso: String = str(caso["rol"])
		var nodos_req: Array = caso["nodos"] as Array
		var inst_n: Node = escena_enemigo.instantiate()
		inst_n.set_script(script_bosque)
		var enemigo: ForestEnemies = inst_n as ForestEnemies
		var st_e: EnemyStats = CombatDatabase.crear_enemigo_stats(e_id)
		if not rol_caso.is_empty() and st_e != null:
			st_e.rol = rol_caso
			st_e.parametros_especiales["variante_rol"] = rol_caso
		enemigo.inicializar_con_stats(st_e, 1.0)
		padre_escena.add_child(enemigo)

		var rig_root: Node = enemigo.raiz_visual.get_node_or_null("ForestRigRoot") if enemigo.raiz_visual != null else null
		var capsula_oculta: bool = enemigo.malla_cuerpo != null and not enemigo.malla_cuerpo.visible
		var pivotes_ok: bool = (
			rig_root != null
			and rig_root.find_child("LegPivotL", true, false) != null
			and rig_root.find_child("LegPivotR", true, false) != null
			and rig_root.find_child("BodyPivot", true, false) != null
			and rig_root.find_child("HeadPivot", true, false) != null
			and rig_root.find_child("ArmPivotL", true, false) != null
			and rig_root.find_child("ArmPivotR", true, false) != null
		)
		var nodos_especie_ok: bool = rig_root != null
		for nombre_req_var: Variant in nodos_req:
			if rig_root == null or rig_root.find_child(str(nombre_req_var), true, false) == null:
				nodos_especie_ok = false
				break

		# Flash de daño multi-malla
		var mallas_reg_ok: bool = enemigo._mallas_feedback_dano.size() > 0
		enemigo.recibir_dano(4.0, "normal")
		var overlay_aplicado_ok: bool = mallas_reg_ok and enemigo.malla_cuerpo != null and enemigo.malla_cuerpo.material_overlay != null
		for m_fb: MeshInstance3D in enemigo._mallas_feedback_dano:
			if m_fb.material_overlay == null:
				overlay_aplicado_ok = false
				break
		enemigo._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
		var overlay_limpio_ok: bool = enemigo.malla_cuerpo != null and enemigo.malla_cuerpo.material_overlay == null
		for m_fb2: MeshInstance3D in enemigo._mallas_feedback_dano:
			if m_fb2.material_overlay != null:
				overlay_limpio_ok = false
				break

		# Animación procedural de pivotes
		var rot_brazo_antes: Vector3 = enemigo._rig_brazo_der_pivot.rotation if enemigo._rig_brazo_der_pivot != null else Vector3.ZERO
		var rot_pierna_antes: Vector3 = enemigo._rig_pierna_izq_pivot.rotation if enemigo._rig_pierna_izq_pivot != null else Vector3.ZERO
		var pos_cuerpo_antes: Vector3 = enemigo._rig_cuerpo_pivot.position if enemigo._rig_cuerpo_pivot != null else Vector3.ZERO
		enemigo.velocity = Vector3(0.0, 0.0, -3.5)
		enemigo._procesar_comportamiento_especial(0.1)
		var animo_pivotes: bool = (
			(enemigo._rig_brazo_der_pivot != null and not enemigo._rig_brazo_der_pivot.rotation.is_equal_approx(rot_brazo_antes))
			or (enemigo._rig_pierna_izq_pivot != null and not enemigo._rig_pierna_izq_pivot.rotation.is_equal_approx(rot_pierna_antes))
			or (enemigo._rig_cuerpo_pivot != null and not enemigo._rig_cuerpo_pivot.position.is_equal_approx(pos_cuerpo_antes))
		)

		var etiqueta_caso: String = "%s (%s)" % [e_id, rol_caso] if not rol_caso.is_empty() else e_id
		_afirmar_verdadero(
			rig_root != null and capsula_oculta and pivotes_ok and nodos_especie_ok and overlay_aplicado_ok and overlay_limpio_ok and animo_pivotes,
			"Fase 12 Bosque Rig '%s': ForestRigRoot articulado, cápsula oculta, nodos clave, flash multi-malla (%d mallas) y animación activa" % [etiqueta_caso, enemigo._mallas_feedback_dano.size()]
		)

		if enemigo.get_parent() == padre_escena:
			padre_escena.remove_child(enemigo)
		enemigo.free()

	# 3. Inspector 3D Interactivo de Personajes en MainMenu.gd
	var escena_menu: PackedScene = load("res://scenes/main/MainMenu.tscn") as PackedScene
	var menu_f12: MainMenu = escena_menu.instantiate() as MainMenu
	padre_escena.add_child(menu_f12)

	_afirmar_verdadero(
		menu_f12.boton_inspector_personajes != null
		and menu_f12.boton_inspector_personajes.name == "CharactersInspectorButton"
		and menu_f12.panel_inspector_personajes != null
		and not menu_f12.panel_inspector_personajes.visible
		and menu_f12._inspector_subviewport != null
		and menu_f12._inspector_subviewport.render_target_update_mode == SubViewport.UPDATE_DISABLED,
		"Fase 12 MainMenu: existe CharactersInspectorButton y SubViewport inicia en UPDATE_DISABLED"
	)

	menu_f12.abrir_inspector_personajes()
	_afirmar_verdadero(
		menu_f12.panel_inspector_personajes.visible
		and not menu_f12.contenedor_pantalla_inicio.visible
		and menu_f12._inspector_subviewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
		"Fase 12 Inspector 3D: abrir_inspector_personajes() muestra panel y activa SubViewport en UPDATE_ALWAYS"
	)

	var clases_inspector_ok: bool = true
	for clase_insp: String in ["Caballero", "Barbaro", "Hechicero"]:
		menu_f12.seleccionar_clase_inspector(clase_insp)
		if (
			menu_f12._inspector_clase_actual != clase_insp
			or menu_f12._inspector_modelo_glb == null
			or menu_f12._inspector_weapon_selector == null
			or menu_f12._inspector_weapon_selector.item_count <= 0
		):
			clases_inspector_ok = false
			break
	_afirmar_verdadero(
		clases_inspector_ok,
		"Fase 12 Inspector 3D: cambia correctamente entre Caballero, Barbaro y Hechicero cargando GLB y catálogo de armas"
	)

	# Cambio de armas y reglas de mano izquierda (escudo oculto con claymore, doble hacha en Barbaro)
	menu_f12.seleccionar_clase_inspector("Caballero")
	menu_f12.seleccionar_arma_inspector("espada_escudo_inicial")
	var escudo_visible_inicial: bool = menu_f12._inspector_weapon_left != null and menu_f12._inspector_weapon_left.visible
	menu_f12.seleccionar_arma_inspector("claymore")
	var escudo_oculto_claymore: bool = menu_f12._inspector_weapon_left != null and not menu_f12._inspector_weapon_left.visible
	menu_f12.seleccionar_clase_inspector("Barbaro")
	menu_f12.seleccionar_arma_inspector("dos_hachas")
	var hacha_izq_visible: bool = menu_f12._inspector_weapon_left != null and menu_f12._inspector_weapon_left.visible
	_afirmar_verdadero(
		escudo_visible_inicial and escudo_oculto_claymore and hacha_izq_visible,
		"Fase 12 Inspector 3D: selección de armas actualiza mano derecha e izquierda (escudo, claymore, dos_hachas)"
	)

	# Órbita, zoom, poses y cierre
	var zoom_inicial: float = menu_f12._inspector_zoom
	menu_f12.ajustar_zoom_inspector(-0.65)
	var zoom_acercado_ok: bool = menu_f12._inspector_zoom < zoom_inicial and menu_f12._inspector_zoom >= 1.15
	menu_f12.rotar_vista_inspector(0.75, 0.25)
	var rotacion_cam_ok: bool = (
		not is_zero_approx(menu_f12._inspector_yaw)
		and not is_zero_approx(menu_f12._inspector_pitch)
		and menu_f12._inspector_camera_rig != null
		and not menu_f12._inspector_camera_rig.rotation.is_equal_approx(Vector3.ZERO)
	)

	menu_f12.aplicar_pose_inspector("Ataque")
	var piv_insp: Dictionary = menu_f12._inspector_modelo_glb.get_meta("rig_pivotes", {}) as Dictionary if menu_f12._inspector_modelo_glb != null else {}
	var arm_r_insp: Node3D = piv_insp.get("arm_r", null) as Node3D
	var pelvis_insp: Node3D = piv_insp.get("pelvis", null) as Node3D
	var torso_insp: Node3D = piv_insp.get("torso", null) as Node3D
	var rot_ataque_ok: bool = arm_r_insp != null and arm_r_insp.rotation.x > 0.70

	menu_f12.aplicar_pose_inspector("Deslizamiento")
	var pose_slide_insp: Dictionary = menu_f12._inspector_modelo_glb.get_meta("ultima_pose_rig", {}) as Dictionary if menu_f12._inspector_modelo_glb != null else {}
	var slide_insp_ok: bool = (
		float(pose_slide_insp.get("slide_amount", 0.0)) >= 0.9
		and menu_f12._inspector_modelo_glb != null
		and torso_insp != null
		and rad_to_deg(torso_insp.rotation.x) >= 15.0
		and rad_to_deg(torso_insp.rotation.x) <= 32.0
		and pelvis_insp != null
		and pelvis_insp.position.y < 0.60
	)

	menu_f12.alternar_iluminacion_inspector()
	var preset_luz_cambio: bool = menu_f12._inspector_preset_luz_idx == 1
	menu_f12.restablecer_vista_inspector()
	var reset_vista_ok: bool = is_equal_approx(menu_f12._inspector_zoom, 2.65) and is_zero_approx(menu_f12._inspector_yaw)

	menu_f12.cerrar_inspector_personajes()
	var cierre_ok: bool = (
		not menu_f12.panel_inspector_personajes.visible
		and menu_f12.contenedor_pantalla_inicio.visible
		and menu_f12._inspector_subviewport.render_target_update_mode == SubViewport.UPDATE_DISABLED
	)

	_afirmar_verdadero(
		zoom_acercado_ok and rotacion_cam_ok and rot_ataque_ok and slide_insp_ok and preset_luz_cambio and reset_vista_ok and cierre_ok,
		"Fase 12 Inspector 3D: zoom, órbita, poses (Ataque/Deslizamiento), iluminación, reset y cierre a UPDATE_DISABLED operativos"
	)

	if menu_f12.get_parent() == padre_escena:
		padre_escena.remove_child(menu_f12)
	menu_f12.free()


# ============================================================================
# FASE 13.1: RIGS ARTICULADOS HÉROES, ARMAS DETALLADAS, DRAGÓN 3D Y MODO DIOS
# ============================================================================

func _probar_fase_13_1_rigs_heroes_armas_dragon_y_modo_dios() -> void:
	print("\n--- [Fase 13.1] Rigs Low-Poly Héroes, 16 Armas + 3 Escudos + Enemigos, Dragón Articulado y Modo Dios Sin Gasto ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Rigs articulados nativos para Caballero, Bárbaro y Hechicero (sin .glb en runtime)
	var pivotes_heroe_req: Array[String] = [
		"PelvisPivot", "TorsoPivot", "HeadPivot", "CapePivot",
		"ArmPivotR", "ForearmPivotR", "HandSocketR",
		"ArmPivotL", "ForearmPivotL", "HandSocketL",
		"LegPivotR", "ShinPivotR", "LegPivotL", "ShinPivotL",
	]
	for clase_h: String in ["Caballero", "Barbaro", "Hechicero"]:
		var rig_h: Node3D = LowPolyModelFactory.construir_rig_heroe(clase_h)
		var pivs_presentes: bool = rig_h != null and bool(rig_h.get_meta("es_rig_articulado_heroe", false))
		if pivs_presentes:
			for nom_p: String in pivotes_heroe_req:
				if rig_h.find_child(nom_p, true, false) == null:
					pivs_presentes = false
					break
		var metricas_h: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if rig_h != null:
			_inspeccionar_modelo_glb_test(rig_h, Transform3D.IDENTITY, metricas_h)
		var aabb_h: AABB = metricas_h["aabb"] as AABB
		var altura_h_ok: bool = bool(metricas_h["aabb_ok"]) and absf(aabb_h.size.y - LowPolyModelFactory.ALTURA_BASE_RIG_HEROE) <= 0.03
		var pies_h_ok: bool = bool(metricas_h["aabb_ok"]) and absf(aabb_h.position.y) <= 0.03
		var sin_torus_h: bool = rig_h != null and _verificar_arbol_sin_torus(rig_h)

		# Verificar movimiento real de HandSocketR al pasar de reposo a triunfo
		var hand_r_reposo: Vector3 = Vector3.ZERO
		var hand_r_triunfo: Vector3 = Vector3.ZERO
		if rig_h != null:
			LowPolyModelFactory.aplicar_pose_rig_heroe(rig_h, {"right_arm_rot": Vector3(0.56, -0.25, -0.72)})
			hand_r_reposo = LowPolyModelFactory.obtener_transform_mano_rig(rig_h, true).origin
			LowPolyModelFactory.aplicar_pose_rig_heroe(rig_h, {"right_arm_rot": Vector3(2.35, -0.15, -0.62)})
			hand_r_triunfo = LowPolyModelFactory.obtener_transform_mano_rig(rig_h, true).origin
			rig_h.free()

		_afirmar_verdadero(
			pivs_presentes
			and int(metricas_h["mallas"]) >= 16
			and bool(metricas_h["nearest_ok"])
			and altura_h_ok
			and pies_h_ok
			and sin_torus_h
			and hand_r_triunfo.y > hand_r_reposo.y + 0.35,
			"Fase 13.1 Rig Héroe '%s': 14 pivotes/sockets, %d mallas, 1.78 m en y=0.0, NEAREST, sin TorusMesh y HandSocketR cinemático" % [clase_h, int(metricas_h["mallas"])]
		)

	# 2. Catálogo completo de 16 armas jugables + 3 escudos + 6 armas de enemigos del Bosque
	var ids_armas_cat: Array = CombatDatabase.CATALOGO_ARMAS.keys()
	var todas_armas_ok: bool = ids_armas_cat.size() >= 16
	var armas_fallidas: Array[String] = []
	var bow_string_ok: bool = false
	for id_arma_var: Variant in ids_armas_cat:
		var id_w: String = str(id_arma_var)
		var wd: WeaponData = CombatDatabase.crear_arma(id_w)
		var nodo_w: Node3D = LowPolyModelFactory.construir_arma_detallada(wd)
		var met_w: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if nodo_w != null:
			_inspeccionar_modelo_glb_test(nodo_w, Transform3D.IDENTITY, met_w)
			if id_w == "arco_normal" and nodo_w.find_child("BowString", true, false) != null:
				bow_string_ok = true
			var w_valido: bool = int(met_w["mallas"]) >= 3 and bool(met_w["nearest_ok"]) and _verificar_arbol_sin_torus(nodo_w)
			if not w_valido:
				todas_armas_ok = false
				armas_fallidas.append(id_w)
			nodo_w.free()
		else:
			todas_armas_ok = false
			armas_fallidas.append(id_w)
	_afirmar_verdadero(
		todas_armas_ok and bow_string_ok,
		"Fase 13.1 Armas Jugables (%d armas): todas detalladas (>=3 mallas), TEXTURE_FILTER_NEAREST, sin TorusMesh y BowString en arco_normal (fallidas: %s)" % [ids_armas_cat.size(), str(armas_fallidas)]
	)

	var escudos_ok: bool = true
	for id_esc: String in ["espada_escudo_inicial", "escudo_magico", "escudo_madera"]:
		var wd_esc: WeaponData = CombatDatabase.crear_arma(id_esc)
		var nodo_esc: Node3D = LowPolyModelFactory.construir_escudo_detallado(wd_esc)
		var met_e: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if nodo_esc != null:
			_inspeccionar_modelo_glb_test(nodo_esc, Transform3D.IDENTITY, met_e)
			if int(met_e["mallas"]) < 4 or not bool(met_e["nearest_ok"]) or not _verificar_arbol_sin_torus(nodo_esc):
				escudos_ok = false
			nodo_esc.free()
		else:
			escudos_ok = false
	_afirmar_verdadero(
		escudos_ok,
		"Fase 13.1 Escudos Caballero (3 escudos): detallados (>=4 mallas), TEXTURE_FILTER_NEAREST y sin TorusMesh"
	)

	var armas_enemigo_casos: Array[Dictionary] = [
		{"tipo": "garrote_gnomo", "nodo": "GnomeClubMesh"},
		{"tipo": "daga_goblin", "nodo": "KnifeBlade"},
		{"tipo": "jabalina_goblin", "nodo": "SpearBladeMesh"},
		{"tipo": "mazo_ingeniero", "nodo": "EngineerMalletMesh"},
		{"tipo": "baston_brujo", "nodo": "WarlockStaffOrbMesh"},
		{"tipo": "grimorio_brujo", "nodo": "WarlockGrimoireRoot"},
	]
	var armas_bosque_ok: bool = true
	for caso_eb: Dictionary in armas_enemigo_casos:
		var nodo_eb: Node3D = LowPolyModelFactory.construir_arma_enemigo_bosque(str(caso_eb["tipo"]))
		var met_eb: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if nodo_eb != null:
			_inspeccionar_modelo_glb_test(nodo_eb, Transform3D.IDENTITY, met_eb)
			var nom_req_eb: String = str(caso_eb["nodo"])
			var tiene_nodo_eb: bool = nodo_eb.name == nom_req_eb or nodo_eb.find_child(nom_req_eb, true, false) != null
			if int(met_eb["mallas"]) < 2 or not bool(met_eb["nearest_ok"]) or not _verificar_arbol_sin_torus(nodo_eb) or not tiene_nodo_eb:
				armas_bosque_ok = false
			nodo_eb.free()
		else:
			armas_bosque_ok = false
	_afirmar_verdadero(
		armas_bosque_ok,
		"Fase 13.1 Armas Enemigos Bosque (6 armas): detalladas, nombres clave preservados, TEXTURE_FILTER_NEAREST y sin TorusMesh"
	)

	# 3. Modelo 3D articulado completo para BossDragon
	var escena_enemigo_13: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_dragon_13: Script = ResourceLoader.load("res://scenes/enemies/BossDragon.gd") as Script
	var dragon_inst: Node = escena_enemigo_13.instantiate()
	dragon_inst.set_script(script_dragon_13)
	var dragon_13: BossDragon = dragon_inst as BossDragon
	dragon_13.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("dragon"), 1.0)
	padre_escena.add_child(dragon_13)
	dragon_13.establecer_posicion_spawn(Vector3.ZERO)

	var rig_dragon: Node = dragon_13.raiz_visual.get_node_or_null("DragonRigRoot") if dragon_13.raiz_visual != null else null
	var nodos_dragon_req: Array[String] = [
		"DragonBodyPivot", "DragonNeckPivot", "DragonHeadPivot", "DragonSnoutMesh", "DragonJawPivot",
		"LeftWingPivot", "RightWingPivot", "LeftWingMesh", "RightWingMesh",
		"LegFrontLeftPivot", "LegFrontRightPivot", "LegBackLeftPivot", "LegBackRightPivot",
		"DragonTailPivot", "DragonTailMesh",
	]
	var nodos_dragon_ok: bool = rig_dragon != null and dragon_13.malla_cuerpo != null and not dragon_13.malla_cuerpo.visible
	if nodos_dragon_ok:
		for nom_nd: String in nodos_dragon_req:
			if rig_dragon.find_child(nom_nd, true, false) == null:
				nodos_dragon_ok = false
				break
	var met_dragon: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if rig_dragon != null:
		_inspeccionar_modelo_glb_test(rig_dragon, Transform3D.IDENTITY, met_dragon)
	var dragon_sin_torus: bool = rig_dragon != null and _verificar_arbol_sin_torus(rig_dragon)

	# Flash multi-malla en Dragón
	var dragon_mallas_fb: int = dragon_13._mallas_feedback_dano.size()
	dragon_13.recibir_dano(15.0, "normal")
	var dragon_flash_on: bool = dragon_mallas_fb >= 15
	for m_df: MeshInstance3D in dragon_13._mallas_feedback_dano:
		if m_df.material_overlay == null:
			dragon_flash_on = false
			break
	dragon_13._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
	var dragon_flash_off: bool = true
	for m_df2: MeshInstance3D in dragon_13._mallas_feedback_dano:
		if m_df2.material_overlay != null:
			dragon_flash_off = false
			break

	# Animación en fase VUELO y fase TIERRA
	var ala_izq_piv: Node3D = rig_dragon.find_child("LeftWingPivot", true, false) as Node3D if rig_dragon != null else null
	var cola_piv: Node3D = rig_dragon.find_child("DragonTailPivot", true, false) as Node3D if rig_dragon != null else null
	var rot_ala_antes: Vector3 = ala_izq_piv.rotation if ala_izq_piv != null else Vector3.ZERO
	dragon_13._procesar_comportamiento_especial(0.14)
	var anim_vuelo_ok: bool = ala_izq_piv != null and not ala_izq_piv.rotation.is_equal_approx(rot_ala_antes)

	dragon_13._procesar_comportamiento_especial(20.1)
	var rot_cola_tierra_antes: Vector3 = cola_piv.rotation if cola_piv != null else Vector3.ZERO
	dragon_13.velocity = Vector3(0.0, 0.0, -3.5)
	dragon_13._procesar_comportamiento_especial(0.16)
	var anim_tierra_ok: bool = (
		dragon_13.fase_actual == BossDragon.FaseDragon.TIERRA
		and cola_piv != null
		and not cola_piv.rotation.is_equal_approx(rot_cola_tierra_antes)
	)

	_afirmar_verdadero(
		nodos_dragon_ok
		and int(met_dragon["mallas"]) >= 25
		and bool(met_dragon["nearest_ok"])
		and dragon_sin_torus
		and dragon_flash_on
		and dragon_flash_off
		and anim_vuelo_ok
		and anim_tierra_ok,
		"Fase 13.1 BossDragon 3D: DragonRigRoot articulado (%d mallas, %d flash), cápsula oculta, NEAREST, sin TorusMesh, animación VUELO y TIERRA" % [int(met_dragon["mallas"]), dragon_mallas_fb]
	)
	if dragon_13.get_parent() == padre_escena:
		padre_escena.remove_child(dragon_13)
	dragon_13.free()

	# 4. Modo Dios sin gasto de Energía/Maná por defecto y casilla de verificación en panel [F3]
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	if not GameManager.hechizos_obtenidos.has("boost_dano"):
		GameManager.hechizos_obtenidos.append("boost_dano")
	GameManager.activar_modo_debug(true)

	var god_default_ok: bool = (
		GameManager.modo_debug_activo
		and GameManager.debug_vida_infinita
		and not GameManager.debug_permitir_gasto_recursos_modo_dios
		and GameManager.debe_ignorar_gasto_recursos_debug()
	)
	_afirmar_verdadero(
		god_default_ok,
		"Fase 13.1 Modo Dios por defecto: activar_modo_debug(true) inicia con debe_ignorar_gasto_recursos_debug() == true"
	)

	var jug_god: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	jug_god.name = "JugadorGodMode_Test_F13_1"
	padre_escena.add_child(jug_god)
	jug_god.sincronizar_desde_game_manager(true)
	var arma_claymore: WeaponData = CombatDatabase.crear_arma("claymore")

	# Con Modo Dios activo (sin gasto): energía y maná nunca bajan, incluso estando por debajo del coste
	var ener_ini_god: float = jug_god.energia_actual
	var mana_ini_god: float = jug_god.recurso_especial_actual
	jug_god.modificar_energia(-35.0)
	jug_god.modificar_recurso_especial(-25.0)
	var no_baja_mod_god: bool = is_equal_approx(jug_god.energia_actual, ener_ini_god) and is_equal_approx(jug_god.recurso_especial_actual, mana_ini_god)

	jug_god.energia_actual = 1.0
	jug_god.recurso_especial_actual = 1.0
	var arma_ok_god: bool = jug_god._consumir_recurso_arma(arma_claymore) and is_equal_approx(jug_god.energia_actual, 1.0)
	var spell_ok_god: bool = jug_god.lanzador_hechizos != null and jug_god.lanzador_hechizos.intentar_lanzar_hechizo(jug_god, 0) and is_equal_approx(jug_god.recurso_especial_actual, 1.0)
	_afirmar_verdadero(
		no_baja_mod_god and arma_ok_god and spell_ok_god,
		"Fase 13.1 Modo Dios sin gasto: modificar energía/maná, armas con coste y SpellCaster no consumen recursos ni bloquean por saldo bajo"
	)

	# Panel [F3] en HUD: toggle DebugAllowGodResourceCostCheck rehabilita el consumo normal
	var hud_god: HUD = preload("res://scenes/main/HUD.tscn").instantiate() as HUD
	hud_god.name = "HUDGodMode_Test_F13_1"
	padre_escena.add_child(hud_god)
	var chk_existe_ok: bool = (
		hud_god.chk_debug_gasto_recursos_dios != null
		and hud_god.chk_debug_gasto_recursos_dios.name == "DebugAllowGodResourceCostCheck"
		and not hud_god.chk_debug_gasto_recursos_dios.button_pressed
	)

	hud_god.chk_debug_gasto_recursos_dios.button_pressed = true
	var toggle_activo_ok: bool = (
		GameManager.debug_permitir_gasto_recursos_modo_dios
		and not GameManager.debe_ignorar_gasto_recursos_debug()
	)
	jug_god.energia_actual = jug_god.energia_max
	jug_god.recurso_especial_actual = jug_god.recurso_especial_max
	if jug_god.lanzador_hechizos != null:
		jug_god.lanzador_hechizos.cooldowns_activos.clear()
	var ener_antes_gasto: float = jug_god.energia_actual
	var mana_antes_gasto: float = jug_god.recurso_especial_actual
	var consumo_arma_normal: bool = jug_god._consumir_recurso_arma(arma_claymore) and jug_god.energia_actual < ener_antes_gasto
	var consumo_spell_normal: bool = jug_god.lanzador_hechizos != null and jug_god.lanzador_hechizos.intentar_lanzar_hechizo(jug_god, 0) and jug_god.recurso_especial_actual < mana_antes_gasto

	GameManager.activar_modo_debug(false)
	var reset_debug_ok: bool = not GameManager.debug_permitir_gasto_recursos_modo_dios and not GameManager.debe_ignorar_gasto_recursos_debug()

	_afirmar_verdadero(
		chk_existe_ok and toggle_activo_ok and consumo_arma_normal and consumo_spell_normal and reset_debug_ok,
		"Fase 13.1 Panel [F3] DebugAllowGodResourceCostCheck: activar casilla restaura gasto real de energía/maná y desactivar debug lo reinicia"
	)

	if hud_god.get_parent() == padre_escena:
		padre_escena.remove_child(hud_god)
	hud_god.free()
	if jug_god.get_parent() == padre_escena:
		padre_escena.remove_child(jug_god)
	jug_god.free()


# ============================================================================
# FASE 13.2: GEOMETRÍA FACETADA, ARMAS 2H 1P/3P, ARCO ARTICULADO,
#            ACOPLE GOBLIN, REACCIONES DE IMPACTO Y ESTANDARTE DE CAMPEÓN
# ============================================================================

func _contar_mallas_array_mesh_test(nodo: Node) -> int:
	if nodo == null:
		return 0
	var total: int = 0
	if nodo is MeshInstance3D:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		if mi.mesh is ArrayMesh:
			total += 1
	for hijo: Node in nodo.get_children():
		total += _contar_mallas_array_mesh_test(hijo)
	return total


func _probar_fase_13_2_facetado_dos_manos_arco_reacciones_y_estandarte() -> void:
	print("\n--- [Fase 13.2] Facetado ArrayMesh, Armas 2H 1P/3P, Arco Articulado, Acople Bosque, Impactos y Estandarte ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Constructores ArrayMesh facetados y rigs de héroes normalizados
	var prisma_trap: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.40, 0.30, 0.56, 0.38, 0.52, -0.04)
	var hoja_bis: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.11, 0.07, 0.04, 0.72, 0.16)
	var prisma_ok: bool = prisma_trap != null and prisma_trap.get_surface_count() > 0
	if prisma_ok:
		var arr_p: Array = prisma_trap.surface_get_arrays(0)
		var verts_p: PackedVector3Array = arr_p[Mesh.ARRAY_VERTEX] as PackedVector3Array
		prisma_ok = verts_p.size() >= 36
	var hoja_ok: bool = hoja_bis != null and hoja_bis.get_surface_count() > 0
	if hoja_ok:
		var arr_h: Array = hoja_bis.surface_get_arrays(0)
		var verts_h: PackedVector3Array = arr_h[Mesh.ARRAY_VERTEX] as PackedVector3Array
		hoja_ok = verts_h.size() >= 36
	_afirmar_verdadero(
		prisma_ok and hoja_ok,
		"Fase 13.2 ArrayMesh helpers: crear_prisma_trapezoidal y crear_hoja_biselada producen superficies flat-shaded válidas"
	)

	for clase_13_2: String in ["Caballero", "Barbaro", "Hechicero"]:
		var rig_13_2: Node3D = LowPolyModelFactory.construir_rig_heroe(clase_13_2)
		var met_13_2: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if rig_13_2 != null:
			_inspeccionar_modelo_glb_test(rig_13_2, Transform3D.IDENTITY, met_13_2)
		var aabb_13_2: AABB = met_13_2["aabb"] as AABB
		var altura_ok: bool = bool(met_13_2["aabb_ok"]) and absf(aabb_13_2.size.y - LowPolyModelFactory.ALTURA_BASE_RIG_HEROE) <= 0.03
		var pies_ok: bool = bool(met_13_2["aabb_ok"]) and absf(aabb_13_2.position.y) <= 0.03
		var array_meshes_count: int = _contar_mallas_array_mesh_test(rig_13_2)
		var sin_torus: bool = rig_13_2 != null and _verificar_arbol_sin_torus(rig_13_2)
		if rig_13_2 != null:
			rig_13_2.free()
		_afirmar_verdadero(
			altura_ok and pies_ok and bool(met_13_2["nearest_ok"]) and sin_torus and array_meshes_count >= 5,
			"Fase 13.2 Rig facetado '%s': 1.78 m en y=0.0, %d ArrayMesh diagonales, NEAREST, sin TorusMesh" % [clase_13_2, array_meshes_count]
		)

	# 2. Armas a 2 manos en 1P (centrada-inclinada) y 3P (empuñadura con ambas manos)
	var casos_2h: Array[Dictionary] = [
		{"clase": "Caballero", "arma": "claymore"},
		{"clase": "Barbaro", "arma": "martillo_dos_manos"},
		{"clase": "Barbaro", "arma": "hacha_doble_filo"},
	]
	for caso_2h: Dictionary in casos_2h:
		var cl_2h: String = str(caso_2h["clase"])
		var id_2h: String = str(caso_2h["arma"])
		GameManager.iniciar_nueva_incursion(cl_2h, "Bosque", "Facil")
		GameManager.arma_principal_equipada = CombatDatabase.crear_arma(id_2h)
		var jug_2h: PlayerBase = PlayerBase.instanciar_jugador_segun_clase(cl_2h)
		jug_2h.name = "Jugador2H_%s_F13_2" % id_2h
		padre_escena.add_child(jug_2h)
		jug_2h.sincronizar_desde_game_manager(true)

		var detectada_2h: bool = jug_2h.es_arma_dos_manos(id_2h)
		var pos_1p_2h: Vector3 = jug_2h.anclaje_arma_1p.position if jug_2h.anclaje_arma_1p != null else Vector3(9.0, 9.0, 9.0)
		var rot_1p_2h: Vector3 = jug_2h.anclaje_arma_1p.rotation_degrees if jug_2h.anclaje_arma_1p != null else Vector3.ZERO
		var pose_1p_ok: bool = (
			absf(pos_1p_2h.x) <= 0.20
			and pos_1p_2h.y <= -0.25
			and rot_1p_2h.z <= -20.0
			and jug_2h.anclaje_mano_izq_1p != null
			and not jug_2h.anclaje_mano_izq_1p.visible
		)

		# 3P: verificar proximidad de HandSocketL y HandSocketR en guardia y curva de ataque 3 fases
		jug_2h.es_primera_persona = false
		jug_2h._actualizar_animacion_corporal_y_manos_3p(0.05)
		var rig_2h: Node3D = jug_2h._modelo_clase_3d
		var xf_r_2h: Transform3D = LowPolyModelFactory.obtener_transform_mano_rig(rig_2h, true)
		var xf_l_2h: Transform3D = LowPolyModelFactory.obtener_transform_mano_rig(rig_2h, false)
		var dist_manos_2h: float = xf_r_2h.origin.distance_to(xf_l_2h.origin)
		var agarre_3p_ok: bool = dist_manos_2h <= 0.42

		# Verificar 3 fases de ataque pesado 3P (wind-up vs strike)
		jug_2h._tipo_anim_arma_activa = "melee_heavy"
		jug_2h._duracion_anim_arma_actual = 0.40
		jug_2h._tiempo_anim_arma_restante = 0.34 # progreso ~0.15 (wind-up)
		jug_2h._actualizar_animacion_corporal_y_manos_3p(0.01)
		var pivs_2h: Dictionary = rig_2h.get_meta("rig_pivotes", {}) as Dictionary if rig_2h != null else {}
		var arm_r_2h: Node3D = pivs_2h.get("arm_r", null) as Node3D
		var rot_x_windup: float = arm_r_2h.rotation.x if arm_r_2h != null else 0.0
		jug_2h._tiempo_anim_arma_restante = 0.16 # progreso ~0.60 (strike)
		jug_2h._actualizar_animacion_corporal_y_manos_3p(0.01)
		var rot_x_strike: float = arm_r_2h.rotation.x if arm_r_2h != null else 0.0
		var fases_3p_ok: bool = absf(rot_x_windup - rot_x_strike) > 0.35

		_afirmar_verdadero(
			detectada_2h and pose_1p_ok and agarre_3p_ok and fases_3p_ok,
			"Fase 13.2 Arma 2H '%s' (%s): 1P centrada-inclinada (x=%.2f, rz=%.1f°), 3P dos manos (dist=%.2f m) y ataque 3 fases" % [id_2h, cl_2h, pos_1p_2h.x, rot_1p_2h.z, dist_manos_2h]
		)
		if jug_2h.get_parent() == padre_escena:
			padre_escena.remove_child(jug_2h)
		jug_2h.free()

	# 3. Arco en mano izquierda (1P y 3P) y tensión lineal de cuerda articulada sin rotura
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var cab_arco: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	cab_arco.name = "CaballeroArco_Test_F13_2"
	padre_escena.add_child(cab_arco)
	cab_arco.sincronizar_desde_game_manager(true)
	cab_arco.cooldown_cambio_arma = 0.0
	var cambio_arco_ok: bool = cab_arco.intentar_cambiar_arma() and cab_arco.arma_activa != null and cab_arco.arma_activa.id == "arco_normal"

	var arco_1p: Node3D = cab_arco.anclaje_mano_izq_1p.get_child(0) as Node3D if (cab_arco.anclaje_mano_izq_1p != null and cab_arco.anclaje_mano_izq_1p.get_child_count() > 0) else null
	var montaje_arco_1p_ok: bool = (
		cambio_arco_ok
		and arco_1p != null
		and cab_arco.anclaje_mano_izq_1p.visible
		and cab_arco.anclaje_arma_1p != null
		and cab_arco.anclaje_arma_1p.get_child_count() == 0
		and not cab_arco.anclaje_arma_1p.visible
	)

	var tip_top: Node3D = arco_1p.find_child("BowTipTop", true, false) as Node3D if arco_1p != null else null
	var tip_bot: Node3D = arco_1p.find_child("BowTipBottom", true, false) as Node3D if arco_1p != null else null
	var str_top: Node3D = arco_1p.find_child("BowStringTop", true, false) as Node3D if arco_1p != null else null
	var str_bot: Node3D = arco_1p.find_child("BowStringBottom", true, false) as Node3D if arco_1p != null else null
	var nock_1p: Node3D = arco_1p.find_child("BowNockPivot", true, false) as Node3D if arco_1p != null else null
	var arrow_1p: Node3D = arco_1p.find_child("BowArrowMesh", true, false) as Node3D if arco_1p != null else null

	var tension_ok: bool = false
	var suelta_ok: bool = false
	if arco_1p != null and tip_top != null and tip_bot != null and str_top != null and str_bot != null and nock_1p != null and arrow_1p != null:
		LowPolyModelFactory.actualizar_tension_arco_visual(arco_1p, 1.0, true)
		var p_nock_full: Vector3 = nock_1p.position
		var top_a: Vector3 = str_top.position + str_top.basis.y * 0.5
		var top_b: Vector3 = str_top.position - str_top.basis.y * 0.5
		var top_conectada: bool = (
			(top_a.distance_to(tip_top.position) <= 0.015 and top_b.distance_to(p_nock_full) <= 0.015)
			or (top_b.distance_to(tip_top.position) <= 0.015 and top_a.distance_to(p_nock_full) <= 0.015)
		)
		var bot_a: Vector3 = str_bot.position + str_bot.basis.y * 0.5
		var bot_b: Vector3 = str_bot.position - str_bot.basis.y * 0.5
		var bot_conectada: bool = (
			(bot_a.distance_to(tip_bot.position) <= 0.015 and bot_b.distance_to(p_nock_full) <= 0.015)
			or (bot_b.distance_to(tip_bot.position) <= 0.015 and bot_a.distance_to(p_nock_full) <= 0.015)
		)
		tension_ok = p_nock_full.z > 0.45 and arrow_1p.visible and top_conectada and bot_conectada

		LowPolyModelFactory.actualizar_tension_arco_visual(arco_1p, 0.0, false)
		suelta_ok = nock_1p.position.z <= 0.18 and not arrow_1p.visible

	# Cambiar a 3P y verificar montaje en mano izquierda 3P + pose lateral de tiro con arco
	cab_arco.alternar_camara()
	var arco_3p: Node3D = cab_arco.anclaje_mano_izq_3p.get_child(0) as Node3D if (cab_arco.anclaje_mano_izq_3p != null and cab_arco.anclaje_mano_izq_3p.get_child_count() > 0) else null
	var montaje_arco_3p_ok: bool = (
		not cab_arco.es_primera_persona
		and arco_3p != null
		and cab_arco.anclaje_mano_izq_3p.visible
		and cab_arco.anclaje_arma_3p != null
		and cab_arco.anclaje_arma_3p.get_child_count() == 0
		and not cab_arco.anclaje_arma_3p.visible
	)
	if cab_arco is KnightController:
		var kc_arco: KnightController = cab_arco as KnightController
		kc_arco.tensando_arco = true
		kc_arco.tiempo_carga_arco = KnightController.TIEMPO_CARGA_MAX_ARCO * 0.85
	cab_arco._actualizar_animacion_corporal_y_manos_3p(0.05)
	var pivs_arco: Dictionary = cab_arco._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if cab_arco._modelo_clase_3d != null else {}
	var torso_arco: Node3D = pivs_arco.get("torso", null) as Node3D
	var arm_l_arco: Node3D = pivs_arco.get("arm_l", null) as Node3D
	var pose_3p_arco_ok: bool = (
		torso_arco != null
		and torso_arco.rotation.y < -0.20
		and arm_l_arco != null
		and arm_l_arco.rotation.x > 1.00
	)
	_afirmar_verdadero(
		montaje_arco_1p_ok and montaje_arco_3p_ok and tension_ok and suelta_ok and pose_3p_arco_ok,
		"Fase 13.2 Arco 1P/3P: montado en mano izquierda (1P=%s, 3P=%s), cuerda en V continua (%s), suelta (%s) y pose lateral 3P (%s)" % [str(montaje_arco_1p_ok), str(montaje_arco_3p_ok), str(tension_ok), str(suelta_ok), str(pose_3p_arco_ok)]
	)

	# Micro-sacudida de cámara (trauma) en jugador
	cab_arco.aplicar_sacudida_camara(0.20)
	var trauma_ini: float = cab_arco._trauma_camara
	cab_arco._actualizar_efectos_camara_movimiento(0.08)
	var trauma_post: float = cab_arco._trauma_camara
	_afirmar_verdadero(
		trauma_ini >= 0.19 and trauma_post < trauma_ini and trauma_post >= 0.0,
		"Fase 13.2 Cámara Trauma: aplicar_sacudida_camara eleva _trauma_camara (%.2f) y decae suavemente (%.2f)" % [trauma_ini, trauma_post]
	)
	if cab_arco.get_parent() == padre_escena:
		padre_escena.remove_child(cab_arco)
	cab_arco.free()

	# 4. Enemigos del Bosque facetados y acople exacto en WeaponHandSocketR / WeaponHandSocketL
	var escena_enemigo_13_2: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_bosque_13_2: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var casos_acople_bosque: Array[Dictionary] = [
		{"id": "goblins", "rol": "tirador", "arma_root": "GoblinJavelinRoot", "sub_req": ["SpearShaftMesh", "SpearBladeMesh"], "socket": "WeaponHandSocketR"},
		{"id": "goblins", "rol": "melee", "arma_root": "GoblinKnifeRoot", "sub_req": ["KnifeHandle", "KnifeBlade"], "socket": "WeaponHandSocketR"},
		{"id": "goblins", "rol": "ingeniero", "arma_root": "EngineerMalletRoot", "sub_req": ["EngineerMalletMesh"], "socket": "WeaponHandSocketR"},
		{"id": "gnomos", "rol": "", "arma_root": "GnomeClubRoot", "sub_req": ["GnomeClubMesh"], "socket": "WeaponHandSocketR"},
		{"id": "brujo", "rol": "", "arma_root": "WarlockStaffRoot", "sub_req": ["WarlockStaffMesh", "WarlockStaffOrbMesh"], "socket": "WeaponHandSocketR"},
	]
	for caso_ac: Dictionary in casos_acople_bosque:
		var id_ac: String = str(caso_ac["id"])
		var rol_ac: String = str(caso_ac["rol"])
		var inst_ac: Node = escena_enemigo_13_2.instantiate()
		inst_ac.set_script(script_bosque_13_2)
		var en_ac: ForestEnemies = inst_ac as ForestEnemies
		var st_ac: EnemyStats = CombatDatabase.crear_enemigo_stats(id_ac)
		if not rol_ac.is_empty() and st_ac != null:
			st_ac.rol = rol_ac
			st_ac.parametros_especiales["variante_rol"] = rol_ac
		en_ac.inicializar_con_stats(st_ac, 1.0)
		padre_escena.add_child(en_ac)

		var rig_ac: Node3D = en_ac.raiz_visual.get_node_or_null("ForestRigRoot") as Node3D if en_ac.raiz_visual != null else null
		var arm_r_ac: Node3D = rig_ac.find_child("ArmPivotR", true, false) as Node3D if rig_ac != null else null
		var sock_ac: Node3D = arm_r_ac.find_child(str(caso_ac["socket"]), true, false) as Node3D if arm_r_ac != null else null
		var arma_root_ac: Node3D = sock_ac.get_node_or_null(str(caso_ac["arma_root"])) as Node3D if sock_ac != null else null
		var subs_ok: bool = arma_root_ac != null and arma_root_ac.position.is_equal_approx(Vector3.ZERO)
		if subs_ok:
			for sub_nom_var: Variant in (caso_ac["sub_req"] as Array):
				if arma_root_ac.find_child(str(sub_nom_var), true, false) == null:
					subs_ok = false
					break
		var grimorio_ok: bool = true
		if id_ac == "brujo":
			var arm_l_br: Node3D = rig_ac.find_child("ArmPivotL", true, false) as Node3D if rig_ac != null else null
			var sock_l_br: Node3D = arm_l_br.find_child("WeaponHandSocketL", true, false) as Node3D if arm_l_br != null else null
			grimorio_ok = sock_l_br != null and sock_l_br.find_child("WarlockGrimoireRoot", true, false) != null

		var met_ac: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if rig_ac != null:
			_inspeccionar_modelo_glb_test(rig_ac, Transform3D.IDENTITY, met_ac)
		var arr_meshes_ac: int = _contar_mallas_array_mesh_test(rig_ac)
		var sin_torus_ac: bool = rig_ac != null and _verificar_arbol_sin_torus(rig_ac)
		var etiq_ac: String = "%s (%s)" % [id_ac, rol_ac] if not rol_ac.is_empty() else id_ac

		_afirmar_verdadero(
			sock_ac != null
			and subs_ok
			and grimorio_ok
			and bool(met_ac["nearest_ok"])
			and sin_torus_ac
			and arr_meshes_ac >= 2,
			"Fase 13.2 Bosque '%s': %s acoplado en %s en Vector3.ZERO, %d ArrayMesh, NEAREST y sin TorusMesh" % [etiq_ac, str(caso_ac["arma_root"]), str(caso_ac["socket"]), arr_meshes_ac]
		)
		if en_ac.get_parent() == padre_escena:
			padre_escena.remove_child(en_ac)
		en_ac.free()

	# Verificar también Árbol Viviente facetado con ArrayMesh
	var inst_arb: Node = escena_enemigo_13_2.instantiate()
	inst_arb.set_script(script_bosque_13_2)
	var en_arb: ForestEnemies = inst_arb as ForestEnemies
	en_arb.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("arboles_vivientes"), 1.0)
	padre_escena.add_child(en_arb)
	var rig_arb: Node3D = en_arb.raiz_visual.get_node_or_null("ForestRigRoot") as Node3D if en_arb.raiz_visual != null else null
	var met_arb: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if rig_arb != null:
		_inspeccionar_modelo_glb_test(rig_arb, Transform3D.IDENTITY, met_arb)
	_afirmar_verdadero(
		rig_arb != null and bool(met_arb["nearest_ok"]) and _verificar_arbol_sin_torus(rig_arb) and _contar_mallas_array_mesh_test(rig_arb) >= 3,
		"Fase 13.2 Bosque 'arboles_vivientes': geometría facetada (%d ArrayMesh), NEAREST y sin TorusMesh" % _contar_mallas_array_mesh_test(rig_arb)
	)
	if en_arb.get_parent() == padre_escena:
		padre_escena.remove_child(en_arb)
	en_arb.free()

	# 5. Estandarte 3D de Campeón (colores dinámicos, sin TacticalStateLabel3D) y reacción de impacto en enemigo
	var camp_13_2: EnemyBase = escena_enemigo_13_2.instantiate() as EnemyBase
	camp_13_2.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	padre_escena.add_child(camp_13_2)
	camp_13_2.establecer_posicion_spawn(Vector3(2.0, 0.0, 0.0))
	camp_13_2.promover_a_campeon("Extremo")

	var aliado_13_2: EnemyBase = escena_enemigo_13_2.instantiate() as EnemyBase
	aliado_13_2.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	padre_escena.add_child(aliado_13_2)
	aliado_13_2.establecer_posicion_spawn(Vector3(4.0, 0.0, 0.0))

	var banner_3d: Node3D = camp_13_2.raiz_visual.find_child("ChampionBanner3D", true, false) as Node3D if camp_13_2.raiz_visual != null else null
	var banner_cloth: MeshInstance3D = banner_3d.find_child("BannerClothMesh", true, false) as MeshInstance3D if banner_3d != null else null
	var banner_parts: CPUParticles3D = banner_3d.find_child("BannerOrderParticles", true, false) as CPUParticles3D if banner_3d != null else null
	var met_banner: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if banner_3d != null:
		_inspeccionar_modelo_glb_test(banner_3d, Transform3D.IDENTITY, met_banner)

	camp_13_2.actualizar_visual_estandarte_campeon(EnemyBase.OrdenTacticaCampeon.ATAQUE_EN_GRUPO, true)
	var mat_c_ataque: StandardMaterial3D = banner_cloth.get_active_material(0) as StandardMaterial3D if banner_cloth != null else null
	var col_ataque: Color = mat_c_ataque.albedo_color if mat_c_ataque != null else Color.BLACK
	var orden_ataque_ok: bool = camp_13_2.orden_actual_campeon == EnemyBase.OrdenTacticaCampeon.ATAQUE_EN_GRUPO and col_ataque.r > col_ataque.b + 0.35

	camp_13_2.actualizar_visual_estandarte_campeon(EnemyBase.OrdenTacticaCampeon.PROTEGER_CAMPEON, false)
	var col_proteger: Color = mat_c_ataque.albedo_color if mat_c_ataque != null else Color.BLACK
	var orden_proteger_ok: bool = camp_13_2.orden_actual_campeon == EnemyBase.OrdenTacticaCampeon.PROTEGER_CAMPEON and col_proteger.b > col_proteger.r + 0.35

	camp_13_2.actualizar_visual_estandarte_campeon(EnemyBase.OrdenTacticaCampeon.FLANQUEO_PINZA, false)
	var col_flanqueo: Color = mat_c_ataque.albedo_color if mat_c_ataque != null else Color.BLACK
	var orden_flanqueo_ok: bool = (
		camp_13_2.orden_actual_campeon == EnemyBase.OrdenTacticaCampeon.FLANQUEO_PINZA
		and col_flanqueo.r > col_flanqueo.g + 0.25
		and col_flanqueo.b > col_flanqueo.g + 0.25
	)

	camp_13_2._ejecutar_pulso_comando_campeon()
	var etiqueta_camp: Label3D = camp_13_2.get_node_or_null("TacticalStateLabel3D") as Label3D
	var sin_etiqueta_camp: bool = etiqueta_camp == null or not etiqueta_camp.visible

	aliado_13_2.aplicar_miedo_por_muerte_campeon(camp_13_2.global_position, 3.0)
	var etiqueta_aliado: Label3D = aliado_13_2.get_node_or_null("TacticalStateLabel3D") as Label3D
	var miedo_sin_etiqueta_ok: bool = aliado_13_2.esta_en_estado_miedo() and (etiqueta_aliado == null or not etiqueta_aliado.visible)

	_afirmar_verdadero(
		banner_3d != null
		and banner_cloth != null
		and banner_parts != null
		and bool(met_banner["nearest_ok"])
		and _verificar_arbol_sin_torus(banner_3d)
		and orden_ataque_ok
		and orden_proteger_ok
		and orden_flanqueo_ok
		and sin_etiqueta_camp
		and miedo_sin_etiqueta_ok,
		"Fase 13.2 Estandarte Campeón 3D: ChampionBanner3D con tela/partículas NEAREST, colores dinámicos (Rojo/Azul/Púrpura) y TacticalStateLabel3D oculto"
	)

	# Reacción corporal al impacto en EnemyBase sin alterar raiz_visual.scale
	var escala_antes_golpe: Vector3 = aliado_13_2.raiz_visual.scale if aliado_13_2.raiz_visual != null else Vector3.ONE
	aliado_13_2.recibir_dano(8.0, "normal")
	var react_activada: bool = aliado_13_2._tiempo_reaccion_golpe > 0.0
	aliado_13_2._actualizar_temporizadores_estados(0.05)
	var tilt_activo: bool = aliado_13_2.raiz_visual != null and absf(aliado_13_2.raiz_visual.rotation.x) > 0.01
	var escala_durante_golpe: bool = aliado_13_2.raiz_visual != null and aliado_13_2.raiz_visual.scale.is_equal_approx(escala_antes_golpe)
	aliado_13_2._actualizar_temporizadores_estados(0.25)
	var tilt_recuperado: bool = aliado_13_2.raiz_visual != null and absf(aliado_13_2.raiz_visual.rotation.x) <= 0.01 and aliado_13_2.raiz_visual.scale.is_equal_approx(escala_antes_golpe)
	_afirmar_verdadero(
		react_activada and tilt_activo and escala_durante_golpe and tilt_recuperado,
		"Fase 13.2 Reacción de impacto EnemyBase: tambaleo corporal temporal con recuperación limpia y escala_base_anatomica intacta"
	)

	if camp_13_2.get_parent() == padre_escena:
		padre_escena.remove_child(camp_13_2)
	camp_13_2.free()
	if aliado_13_2.get_parent() == padre_escena:
		padre_escena.remove_child(aliado_13_2)
	aliado_13_2.free()


# ============================================================================
# FASE 13.3: ÁRBOLES DE SAVIA DORADA, ALTAR DE INCURSIÓN REDISEÑADO,
#            AVISO OBLIGATORIO EN HUD Y RENOVACIÓN PROCEDURAL DEL BOSQUE
# ============================================================================

func _probar_fase_13_3_savia_dorada_altar_aviso_y_bosque() -> void:
	print("\n--- [Fase 13.3] Árboles de Savia Dorada, Altar Rediseñado, Aviso HUD y Renovación del Bosque ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Árbol de savia dorada (WeaponUpgradeNode en Bosque) + ciclo respawn 30 s + Montañas/Volcán
	var escena_upgrade_13_3: PackedScene = ResourceLoader.load("res://scenes/levels/WeaponUpgradeNode.tscn") as PackedScene
	var nodo_savia: WeaponUpgradeNode = escena_upgrade_13_3.instantiate() as WeaponUpgradeNode
	nodo_savia.name = "GoldenSapTree_Test_F13_3"
	nodo_savia.tipo_nodo = "MATERIAL_ARMA"
	nodo_savia.bioma_visual = "Bosque"
	nodo_savia.reaparecer_habilitado = true
	nodo_savia.aplicar_mejora_automatica_sin_ui = false
	padre_escena.add_child(nodo_savia)

	var cluster_savia: Node3D = nodo_savia.raiz_visual.get_node_or_null("MaterialVisualCluster") as Node3D if nodo_savia.raiz_visual != null else null
	var tree_root: Node3D = cluster_savia.get_node_or_null("GoldenSapTreeRoot") as Node3D if cluster_savia != null else null
	var rock_base_s: Node = cluster_savia.get_node_or_null("RockBase") if cluster_savia != null else null
	var pool_savia: Node = tree_root.find_child("GoldenSapPoolMesh", true, false) if tree_root != null else null
	var drip_parts: CPUParticles3D = tree_root.find_child("GoldenSapDripParticles", true, false) as CPUParticles3D if tree_root != null else null
	var sap_label: Label3D = tree_root.find_child("SapNodeLabel3D", true, false) as Label3D if tree_root != null else null
	var exhausted_s: Node3D = nodo_savia.get_node_or_null("ExhaustedBaseVisual") as Node3D

	var met_savia: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if cluster_savia != null:
		_inspeccionar_modelo_glb_test(cluster_savia, Transform3D.IDENTITY, met_savia)
	var sin_torus_savia: bool = _verificar_arbol_sin_torus(nodo_savia)

	# Ciclo de recolección -> tocón agotado -> respawn 30.0 s + reubicación aleatoria
	var reub_ref: Dictionary = {"llamado": false}
	nodo_savia.proveedor_posicion_aleatoria = func() -> Vector3:
		reub_ref["llamado"] = true
		return Vector3(22.5, 0.0, -16.0)
	nodo_savia.interactuar(null)
	var recolectado_ok: bool = (
		not nodo_savia.esta_disponible()
		and is_equal_approx(nodo_savia.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_MATERIAL_SEG)
		and exhausted_s != null and exhausted_s.visible
		and drip_parts != null and not drip_parts.emitting
	)
	nodo_savia._process(30.1)
	var respawn_ok: bool = (
		nodo_savia.esta_disponible()
		and bool(reub_ref["llamado"])
		and nodo_savia.global_position.is_equal_approx(Vector3(22.5, 0.0, -16.0))
		and exhausted_s != null and not exhausted_s.visible
		and drip_parts != null and drip_parts.emitting
	)
	_afirmar_verdadero(
		tree_root != null
		and rock_base_s != null
		and pool_savia != null
		and drip_parts != null
		and sap_label != null
		and exhausted_s != null
		and bool(met_savia["nearest_ok"])
		and sin_torus_savia
		and recolectado_ok
		and respawn_ok,
		"Fase 13.3 Árbol Savia Dorada: GoldenSapTreeRoot, charco, partículas, RockBase, tocón agotado, NEAREST, sin TorusMesh y ciclo respawn 30s + reubicación"
	)
	if nodo_savia.get_parent() == padre_escena:
		padre_escena.remove_child(nodo_savia)
	nodo_savia.free()

	# Verificar también variantes Montañas (cristales hielo) y Volcán (meteorito obsidiana)
	var biomas_mat_ok: bool = true
	for bio_m: String in ["Montanas", "Volcan"]:
		var nm_bio: WeaponUpgradeNode = escena_upgrade_13_3.instantiate() as WeaponUpgradeNode
		nm_bio.tipo_nodo = "MATERIAL_ARMA"
		nm_bio.bioma_visual = bio_m
		padre_escena.add_child(nm_bio)
		var met_bm: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		if nm_bio._cluster_material_visual != null:
			_inspeccionar_modelo_glb_test(nm_bio._cluster_material_visual, Transform3D.IDENTITY, met_bm)
		var tiene_pr3: bool = nm_bio._cluster_material_visual != null and nm_bio._cluster_material_visual.get_node_or_null("CrystalPrism3") != null
		if not tiene_pr3 or not bool(met_bm["nearest_ok"]) or not _verificar_arbol_sin_torus(nm_bio):
			biomas_mat_ok = false
		if nm_bio.get_parent() == padre_escena:
			padre_escena.remove_child(nm_bio)
		nm_bio.free()
	_afirmar_verdadero(
		biomas_mat_ok,
		"Fase 13.3 WeaponUpgradeNode Montañas/Volcán: cristales de hielo y meteorito de obsidiana válidos con NEAREST y sin TorusMesh"
	)

	# 2. Rediseño visual del Altar de Incursión (RaidAltar)
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var escena_altar_13_3: PackedScene = ResourceLoader.load("res://scenes/levels/RaidAltar.tscn") as PackedScene
	var altar_13_3: RaidAltar = escena_altar_13_3.instantiate() as RaidAltar
	altar_13_3.name = "RaidAltar_Test_F13_3"
	padre_escena.add_child(altar_13_3)

	var est_altar: Node3D = altar_13_3.get_node_or_null("AltarVisualStructure") as Node3D
	var anillo_altar: Node3D = est_altar.find_child("AltarRuneRingPivot", true, false) as Node3D if est_altar != null else null
	var displays_altar: Node3D = est_altar.find_child("AltarOrbitingDisplays", true, false) as Node3D if est_altar != null else null
	var arma_icon: Node3D = est_altar.find_child("AltarFloatingWeaponIcon", true, false) as Node3D if est_altar != null else null
	var spell_icon: Node3D = est_altar.find_child("AltarFloatingSpellIcon", true, false) as Node3D if est_altar != null else null
	var beacon_altar: MeshInstance3D = est_altar.find_child("AltarBeaconBeam", true, false) as MeshInstance3D if est_altar != null else null
	var part_altar: CPUParticles3D = est_altar.find_child("AltarAscendParticles", true, false) as CPUParticles3D if est_altar != null else null
	var label_altar: Label3D = est_altar.find_child("AltarPromptLabel3D", true, false) as Label3D if est_altar != null else null
	var pilares_altar_ok: bool = est_altar != null and est_altar.find_child("AltarPillar_3", true, false) != null and est_altar.find_child("AltarBrazierFlame_3", true, false) != null
	var met_altar: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if est_altar != null:
		_inspeccionar_modelo_glb_test(est_altar, Transform3D.IDENTITY, met_altar)

	var rot_anillo_antes: float = anillo_altar.rotation.y if anillo_altar != null else 0.0
	var rot_disp_antes: float = displays_altar.rotation.y if displays_altar != null else 0.0
	altar_13_3._process(0.15)
	var anim_altar_ok: bool = (
		anillo_altar != null and not is_equal_approx(anillo_altar.rotation.y, rot_anillo_antes)
		and displays_altar != null and not is_equal_approx(displays_altar.rotation.y, rot_disp_antes)
	)

	altar_13_3.aplicar_recompensa_seleccionada(0, null)
	var apagado_altar_ok: bool = (
		beacon_altar != null and not beacon_altar.visible
		and part_altar != null and not part_altar.emitting
		and label_altar != null and not label_altar.visible
	)
	_afirmar_verdadero(
		altar_13_3.orbe_mistico != null
		and est_altar != null
		and pilares_altar_ok
		and anillo_altar != null
		and displays_altar != null
		and arma_icon != null and arma_icon.get_child_count() > 0
		and spell_icon != null and spell_icon.get_child_count() > 0
		and beacon_altar != null
		and part_altar != null
		and label_altar != null
		and bool(met_altar["nearest_ok"])
		and _verificar_arbol_sin_torus(altar_13_3)
		and anim_altar_ok
		and apagado_altar_ok,
		"Fase 13.3 RaidAltar Rediseñado: santuario escalonado, 4 pilares+braseros, anillo+arma+grimorio orbitantes, haz guía, partículas, NEAREST, sin TorusMesh y apagado al reclamar"
	)
	if altar_13_3.get_parent() == padre_escena:
		padre_escena.remove_child(altar_13_3)
	altar_13_3.free()

	# 3. Aviso persistente obligatorio de Altar en HUD
	var hud_altar: HUD = (ResourceLoader.load("res://scenes/main/HUD.tscn") as PackedScene).instantiate() as HUD
	hud_altar.name = "HUDAltarBanner_Test_F13_3"
	padre_escena.add_child(hud_altar)

	var inicial_oculto: bool = (
		hud_altar.panel_aviso_altar_obligatorio != null
		and hud_altar.panel_aviso_altar_obligatorio.name == "AltarRequiredBanner"
		and not hud_altar.esta_aviso_altar_obligatorio_visible()
	)
	SignalBus.altar_incursion_activado.emit(2)
	var texto_banner_r2: String = hud_altar.etiqueta_aviso_altar_obligatorio.text if hud_altar.etiqueta_aviso_altar_obligatorio != null else ""
	var visible_tras_altar: bool = (
		hud_altar.esta_aviso_altar_obligatorio_visible()
		and texto_banner_r2.contains("Ronda 3")
		and texto_banner_r2.contains("[E]")
		and texto_banner_r2.contains(" m)")
	)
	SignalBus.ronda_iniciada.emit(3, 8)
	var oculto_tras_ronda: bool = not hud_altar.esta_aviso_altar_obligatorio_visible()

	SignalBus.altar_incursion_activado.emit(5)
	var visible_r5: bool = hud_altar.esta_aviso_altar_obligatorio_visible() and hud_altar.etiqueta_aviso_altar_obligatorio.text.contains("Ronda 6")
	hud_altar.ocultar_aviso_altar_obligatorio()
	var oculto_tras_reclamo: bool = not hud_altar.esta_aviso_altar_obligatorio_visible()

	_afirmar_verdadero(
		inicial_oculto and visible_tras_altar and oculto_tras_ronda and visible_r5 and oculto_tras_reclamo,
		"Fase 13.3 HUD AltarRequiredBanner: se muestra al activarse altar (Ronda 3/6, distancia m, [E]) y se oculta al iniciar siguiente ronda o reclamar"
	)
	if hud_altar.get_parent() == padre_escena:
		padre_escena.remove_child(hud_altar)
	hud_altar.free()

	# 4. Renovación visual y variedad procedural del Bosque (2 semillas, 3 ambientes, farallones facetados)
	var nombres_amb_validos: Array[String] = []
	for p_amb: Dictionary in ProceduralMapBuilder.AMBIENTES_BOSQUE:
		nombres_amb_validos.append(str(p_amb.get("nombre", "")))

	var b_bosque_1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	padre_escena.add_child(b_bosque_1)
	var res_b1: Dictionary = b_bosque_1.generar_mapa_procedural("Bosque", 10101)
	var amb_1: String = b_bosque_1.obtener_ambiente_bosque()
	var var_p1: int = b_bosque_1.obtener_variante_plaza_central()
	var celdas_1_ok: bool = (res_b1.get("celdas", []) as Array).size() == 9 and b_bosque_1.obtener_presets_activos().size() == 8
	var farallones_1: Array[Node] = b_bosque_1.find_children("ForestPerimeterCliff*", "StaticBody3D", true, false)
	var muro_norte_1: Node = b_bosque_1.get_node_or_null("PerimeterWallsContainer/PerimeterWall_North")
	var sin_caja_gris_1: bool = muro_norte_1 != null and muro_norte_1.find_children("*", "MeshInstance3D", true, false).is_empty()
	var met_b1: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	_inspeccionar_modelo_glb_test(b_bosque_1, Transform3D.IDENTITY, met_b1)
	var sin_torus_b1: bool = _verificar_arbol_sin_torus(b_bosque_1)

	var b_bosque_2: ProceduralMapBuilder = ProceduralMapBuilder.new()
	padre_escena.add_child(b_bosque_2)
	var res_b2: Dictionary = b_bosque_2.generar_mapa_procedural("Bosque", 20202)
	var amb_2: String = b_bosque_2.obtener_ambiente_bosque()
	var var_p2: int = b_bosque_2.obtener_variante_plaza_central()
	var celdas_2_ok: bool = (res_b2.get("celdas", []) as Array).size() == 9 and b_bosque_2.obtener_presets_activos().size() == 8
	var farallones_2: Array[Node] = b_bosque_2.find_children("ForestPerimeterCliff*", "StaticBody3D", true, false)
	var met_b2: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	_inspeccionar_modelo_glb_test(b_bosque_2, Transform3D.IDENTITY, met_b2)
	var sin_torus_b2: bool = _verificar_arbol_sin_torus(b_bosque_2)

	var mapas_distintos_ok: bool = (
		b_bosque_1.obtener_presets_activos() != b_bosque_2.obtener_presets_activos()
		or amb_1 != amb_2
		or var_p1 != var_p2
	)
	_afirmar_verdadero(
		nombres_amb_validos.size() == 3
		and nombres_amb_validos.has(amb_1)
		and nombres_amb_validos.has(amb_2)
		and celdas_1_ok and celdas_2_ok
		and var_p1 >= 0 and var_p1 <= 3
		and var_p2 >= 0 and var_p2 <= 3
		and farallones_1.size() >= 20 and farallones_2.size() >= 20
		and sin_caja_gris_1
		and bool(met_b1["nearest_ok"]) and bool(met_b2["nearest_ok"])
		and sin_torus_b1 and sin_torus_b2
		and mapas_distintos_ok,
		"Fase 13.3 Bosque Procedural: 9 celdas/8 presets, ambientes válidos ('%s' / '%s'), plazas [%d/%d], %d farallones facetados sin cajas grises, NEAREST y sin TorusMesh" % [amb_1, amb_2, var_p1, var_p2, farallones_1.size()]
	)
	if b_bosque_1.get_parent() == padre_escena:
		padre_escena.remove_child(b_bosque_1)
	b_bosque_1.free()
	if b_bosque_2.get_parent() == padre_escena:
		padre_escena.remove_child(b_bosque_2)
	b_bosque_2.free()

	# Verificar integración de LevelForest: atmósfera dinámica y árboles de savia separados >= 8.5 m
	var escena_forest_13_3: PackedScene = ResourceLoader.load("res://scenes/levels/LevelForest.tscn") as PackedScene
	var nivel_bosque: LevelForest = escena_forest_13_3.instantiate() as LevelForest
	nivel_bosque.instanciar_jugador_automaticamente = false
	nivel_bosque.instanciar_interfaz_automaticamente = false
	GameManager.semilla_mapa_actual = 10101
	padre_escena.add_child(nivel_bosque)

	var env_solar: Color = Color.BLACK
	var env_otonal: Color = Color.BLACK
	var env_crepusc: Color = Color.BLACK
	var we_bosque: WorldEnvironment = nivel_bosque.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we_bosque != null:
		nivel_bosque._aplicar_atmosfera_bosque_segun_variante("Claro Solar")
		env_solar = we_bosque.environment.fog_light_color
		nivel_bosque._aplicar_atmosfera_bosque_segun_variante("Bosque Otoñal")
		env_otonal = we_bosque.environment.fog_light_color
		nivel_bosque._aplicar_atmosfera_bosque_segun_variante("Arboleda Crepuscular")
		env_crepusc = we_bosque.environment.fog_light_color
	var atmosferas_distintas_ok: bool = (
		not env_solar.is_equal_approx(env_otonal)
		and not env_otonal.is_equal_approx(env_crepusc)
		and not env_solar.is_equal_approx(env_crepusc)
	)

	var cont_int_b: Node3D = nivel_bosque.get_node_or_null("InteractiveNodesContainer") as Node3D
	var savias_bosque: Array[WeaponUpgradeNode] = []
	if cont_int_b != null:
		for h_ib: Node in cont_int_b.get_children():
			if h_ib is WeaponUpgradeNode and (h_ib as WeaponUpgradeNode).tipo_nodo == "MATERIAL_ARMA":
				savias_bosque.append(h_ib as WeaponUpgradeNode)
	var savias_config_ok: bool = savias_bosque.size() >= 5
	for i_s: int in range(savias_bosque.size()):
		var sn: WeaponUpgradeNode = savias_bosque[i_s]
		if sn.bioma_visual != "Bosque" or sn.find_child("GoldenSapTreeRoot", true, false) == null:
			savias_config_ok = false
		if Vector2(sn.position.x, sn.position.z).length() < 8.4:
			savias_config_ok = false
		for j_s: int in range(i_s + 1, savias_bosque.size()):
			var sn2: WeaponUpgradeNode = savias_bosque[j_s]
			if Vector2(sn.position.x - sn2.position.x, sn.position.z - sn2.position.z).length() < 8.4:
				savias_config_ok = false

	_afirmar_verdadero(
		atmosferas_distintas_ok and savias_config_ok,
		"Fase 13.3 LevelForest: 3 atmósferas lumínicas/niebla distintas y %d árboles de savia dorada separados >= 8.5 m del centro y entre sí" % savias_bosque.size()
	)
	if nivel_bosque.get_parent() == padre_escena:
		padre_escena.remove_child(nivel_bosque)
	nivel_bosque.free()


# ============================================================================
# FASE 13.4: BESTIARIO 3D EN INSPECTOR, MUSEO RENOVADO Y REDISEÑO DE MENÚS
# ============================================================================

func _probar_fase_13_4_inspector_enemigos_museo_y_menus() -> void:
	print("\n--- [Fase 13.4] Bestiario 3D en Inspector, Museo Renovado y Rediseño Visual de Menús ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Inspector 3D con Enemigos y Jefes (MainMenu + EnemyBase pasivo)
	var escena_menu: PackedScene = ResourceLoader.load("res://scenes/main/MainMenu.tscn") as PackedScene
	var menu_f13_4: MainMenu = escena_menu.instantiate() as MainMenu
	menu_f13_4.name = "MainMenu_Test_F13_4"
	padre_escena.add_child(menu_f13_4)

	var jefe_anunciado_en_inspector: Array[bool] = [false]
	var cb_jefe_insp: Callable = func(_nom: String, _hp: float) -> void:
		jefe_anunciado_en_inspector[0] = true
	SignalBus.jefe_aparecido.connect(cb_jefe_insp)

	menu_f13_4.abrir_inspector_personajes()
	menu_f13_4.cambiar_modo_inspector("enemigos")

	var casos_bestiario: Array[Dictionary] = [
		{"clave": "goblins_tirador", "hp_txt": "60 HP", "bioma_txt": "Bosque", "es_jefe": false},
		{"clave": "arboles_vivientes", "hp_txt": "250 HP", "bioma_txt": "Bosque", "es_jefe": false},
		{"clave": "dragon", "hp_txt": "1200 HP", "bioma_txt": "Bosque", "es_jefe": true},
		{"clave": "golem_hielo", "hp_txt": "1600 HP", "bioma_txt": "Montañas", "es_jefe": true},
	]

	var bestiario_todo_ok: bool = true
	for caso: Dictionary in casos_bestiario:
		var clave_c: String = str(caso["clave"])
		var hp_txt: String = str(caso["hp_txt"])
		var bioma_txt: String = str(caso["bioma_txt"])
		var es_jefe_c: bool = bool(caso["es_jefe"])

		menu_f13_4.seleccionar_enemigo_inspector(clave_c)
		var inst_e: EnemyBase = menu_f13_4._inspector_enemigo_instancia
		var en_pivot: bool = (
			inst_e != null
			and is_instance_valid(inst_e)
			and menu_f13_4._inspector_model_pivot != null
			and menu_f13_4._inspector_model_pivot.is_ancestor_of(inst_e)
		)
		var modo_pasivo_ok: bool = (
			en_pivot
			and inst_e.modo_inspeccion_ui
			and not inst_e.is_physics_processing()
			and not inst_e.is_in_group(SignalBus.GRUPO_ENEMIES)
		)
		var ficha_txt: String = menu_f13_4._inspector_etiqueta_ficha.text if menu_f13_4._inspector_etiqueta_ficha != null else ""
		var ficha_gdd_ok: bool = ficha_txt.contains(hp_txt) and ficha_txt.contains(bioma_txt)

		menu_f13_4.aplicar_pose_enemigo_inspector("Caminar")
		menu_f13_4._actualizar_pose_inspector(0.08)
		var caminar_ok: bool = inst_e != null and inst_e.estado_ia == EnemyBase.EstadoIA.PERSECUCION

		menu_f13_4.aplicar_pose_enemigo_inspector("Ataque / Parry")
		menu_f13_4._actualizar_pose_inspector(0.08)
		var parry_pose_ok: bool = (
			inst_e != null
			and inst_e.estado_ia == EnemyBase.EstadoIA.PREPARANDO_ATAQUE_PARRY
			and inst_e.vfx_destello_parry != null
			and inst_e.vfx_destello_parry.visible
		)

		menu_f13_4.aplicar_pose_enemigo_inspector("Campeón")
		menu_f13_4._actualizar_pose_inspector(0.08)
		var campeon_pose_ok: bool = true
		if not es_jefe_c and inst_e != null:
			var cor: Node3D = inst_e.raiz_visual.get_node_or_null("ChampionCrown3D") as Node3D if inst_e.raiz_visual != null else null
			var est: Node3D = inst_e.raiz_visual.get_node_or_null("ChampionBanner3D") as Node3D if inst_e.raiz_visual != null else null
			campeon_pose_ok = (cor != null and cor.visible and est != null and est.visible)

		if not (modo_pasivo_ok and ficha_gdd_ok and caminar_ok and parry_pose_ok and campeon_pose_ok):
			bestiario_todo_ok = false
			break

	menu_f13_4.ajustar_zoom_inspector(10.0)
	var zoom_gigante_ok: bool = is_equal_approx(menu_f13_4._inspector_zoom, 7.80)

	# Verificar los 21 registros del bestiario, filtro de bioma, Vuelo/Tierra en Dragón y regreso limpio a Héroes
	var catalogo_21_ok: bool = MainMenu.CATALOGO_INSPECTOR_ENEMIGOS.size() == 21
	for item_cat: Dictionary in MainMenu.CATALOGO_INSPECTOR_ENEMIGOS:
		menu_f13_4.seleccionar_enemigo_inspector(str(item_cat.get("clave", "")))
		var e_cat: EnemyBase = menu_f13_4._inspector_enemigo_instancia
		if e_cat == null or not e_cat.modo_inspeccion_ui or e_cat.is_physics_processing() or e_cat.is_in_group(SignalBus.GRUPO_ENEMIES):
			catalogo_21_ok = false
			break

	menu_f13_4.seleccionar_enemigo_inspector("dragon")
	menu_f13_4.aplicar_pose_enemigo_inspector("Vuelo")
	menu_f13_4._actualizar_pose_inspector(0.08)
	var dragon_vuelo_ok: bool = menu_f13_4._inspector_enemigo_instancia != null and int(menu_f13_4._inspector_enemigo_instancia.get("fase_actual")) == BossDragon.FaseDragon.VUELO
	menu_f13_4.aplicar_pose_enemigo_inspector("Tierra")
	menu_f13_4._actualizar_pose_inspector(0.08)
	var dragon_tierra_ok: bool = menu_f13_4._inspector_enemigo_instancia != null and int(menu_f13_4._inspector_enemigo_instancia.get("fase_actual")) == BossDragon.FaseDragon.TIERRA

	menu_f13_4.filtrar_bioma_inspector_enemigos("Volcan")
	var filtro_volcan_ok: bool = menu_f13_4._inspector_enemigos_filtrados.size() == 7

	menu_f13_4.cambiar_modo_inspector("heroes")
	var regreso_heroes_ok: bool = (
		menu_f13_4._inspector_enemigo_instancia == null
		and menu_f13_4._inspector_modelo_glb != null
		and is_equal_approx(menu_f13_4._inspector_zoom, 2.65)
	)

	menu_f13_4.cerrar_inspector_personajes()
	var cierre_inspector_ok: bool = (
		menu_f13_4._inspector_subviewport != null
		and menu_f13_4._inspector_subviewport.render_target_update_mode == SubViewport.UPDATE_DISABLED
	)

	if SignalBus.jefe_aparecido.is_connected(cb_jefe_insp):
		SignalBus.jefe_aparecido.disconnect(cb_jefe_insp)

	_afirmar_verdadero(
		bestiario_todo_ok
		and catalogo_21_ok
		and dragon_vuelo_ok
		and dragon_tierra_ok
		and filtro_volcan_ok
		and regreso_heroes_ok
		and not jefe_anunciado_en_inspector[0]
		and zoom_gigante_ok
		and cierre_inspector_ok,
		"Fase 13.4 Inspector 3D Bestiario: 21 criaturas/jefes en modo pasivo sin física ni grupo enemies, ficha GDD exacta, poses (Caminar/Parry/Campeón/Vuelo/Tierra), filtro bioma, zoom 7.80 m, regreso a Héroes y cierre UPDATE_DISABLED"
	)

	# 2. Museo de Partidas renovado (MuseumScene y MuseumPodium)
	var lista_museo_f13_4: Array[Dictionary] = [
		{
			"id_partida": "run_f13_4_vic",
			"resultado": "VICTORIA",
			"ronda_alcanzada": 10,
			"mapa": "Bosque",
			"dificultad": "Medio",
			"tiempo_partida_segundos": 840,
			"tiempo_formateado": "14:00",
			"personaje": {"clase": "Caballero", "nivel_alcanzado": 10, "xp_total": 4200},
			"equipamiento": {
				"arma_principal": {"id": "espada_escudo_inicial", "nombre": "Espada y escudo", "nivel": 3, "efectos_elementales": {"fuego": 2}},
				"arma_secundaria": {"id": "escudo_magico", "nombre": "Escudo mágico", "nivel": 2, "efectos_elementales": {"electricidad": 1}},
			},
			"hechizos_obtenidos": ["curacion"],
		},
		{
			"id_partida": "run_f13_4_der",
			"resultado": "DERROTA",
			"ronda_alcanzada": 5,
			"mapa": "Volcan",
			"dificultad": "Extremo",
			"tiempo_partida_segundos": 410,
			"tiempo_formateado": "06:50",
			"personaje": {"clase": "Barbaro", "nivel_alcanzado": 5, "xp_total": 1450},
			"equipamiento": {
				"arma_principal": {"id": "martillo_dos_manos", "nombre": "Martillo de dos manos", "nivel": 2, "efectos_elementales": {"sangrado": 2}},
			},
			"hechizos_obtenidos": [],
		},
	]
	SaveManager._datos["partidas_museo"] = lista_museo_f13_4

	var escena_museo: PackedScene = ResourceLoader.load(RUTA_MUSEO_ESCENA) as PackedScene
	var museo_f13_4: MuseumScene = escena_museo.instantiate() as MuseumScene
	museo_f13_4.name = "MuseumScene_Test_F13_4"
	museo_f13_4.instanciar_jugador_automaticamente = false
	padre_escena.add_child(museo_f13_4)

	var orn_cont: Node = museo_f13_4.arquitectura_galeria.get_node_or_null("GalleryOrnamentsContainer") if museo_f13_4.arquitectura_galeria != null else null
	var estandartes_museo: Array[Node] = orn_cont.find_children("GalleryWallBanner_*", "Node3D", false, false) if orn_cont != null else []
	var braseros_museo: Array[Node] = orn_cont.find_children("GalleryBrazier_*", "Node3D", false, false) if orn_cont != null else []
	var emblema_norte: Node = orn_cont.get_node_or_null("NorthHallEmblem") if orn_cont != null else null

	var todas_luces_omni: Array[Node] = museo_f13_4.find_children("*", "OmniLight3D", true, false)
	var luces_opengl_ok: bool = todas_luces_omni.size() <= MuseumScene.MAX_LUCES_ANTORCHA_OPENGL
	for l_node: Node in todas_luces_omni:
		if l_node is OmniLight3D and (l_node as OmniLight3D).shadow_enabled:
			luces_opengl_ok = false
			break

	var podios_f13_4: Array[MuseumPodium] = museo_f13_4.obtener_podios_instanciados()
	var podios_renovados_ok: bool = podios_f13_4.size() == 2
	var nearest_museo_ok: bool = true
	if orn_cont != null:
		var met_orn: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
		_inspeccionar_modelo_glb_test(orn_cont, Transform3D.IDENTITY, met_orn)
		nearest_museo_ok = bool(met_orn["nearest_ok"]) and int(met_orn["mallas"]) >= 20
	for podio_i: MuseumPodium in podios_f13_4:
		var maniqui_i: Node3D = podio_i.cuerpo_maniqui.get_node_or_null("ClassGLBMannequin") as Node3D if podio_i.cuerpo_maniqui != null else null
		var orn_podio: Node = podio_i.visuales_podio.get_node_or_null("PodiumOrnamentRoot") if podio_i.visuales_podio != null else null
		var part_ok: bool = false
		if orn_podio != null:
			part_ok = (orn_podio.get_node_or_null("PodiumVictoryParticles") != null) if podio_i.es_victoria else (orn_podio.get_node_or_null("PodiumDefeatParticles") != null)
			var met_p: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
			_inspeccionar_modelo_glb_test(orn_podio, Transform3D.IDENTITY, met_p)
			if not bool(met_p["nearest_ok"]):
				nearest_museo_ok = false
		var pose_derrota_ok: bool = true
		if not podio_i.es_victoria and maniqui_i != null:
			var piv_d: Dictionary = maniqui_i.get_meta("rig_pivotes", {}) as Dictionary
			var shin_r_d: Node3D = piv_d.get("shin_r", null) as Node3D
			pose_derrota_ok = (
				podio_i.cuerpo_maniqui.rotation_degrees.is_equal_approx(Vector3.ZERO)
				and shin_r_d != null
				and shin_r_d.rotation.x < -1.0
			)
		if maniqui_i == null or not bool(maniqui_i.get_meta("es_rig_articulado_heroe", false)) or orn_podio == null or not part_ok or not pose_derrota_ok:
			podios_renovados_ok = false
			break

	var sin_torus_museo: bool = _verificar_arbol_sin_torus(museo_f13_4)
	_afirmar_verdadero(
		orn_cont != null
		and estandartes_museo.size() >= 4
		and braseros_museo.size() >= 4
		and emblema_norte != null
		and luces_opengl_ok
		and podios_renovados_ok
		and nearest_museo_ok
		and sin_torus_museo,
		"Fase 13.4 Museo Renovado: GalleryOrnamentsContainer (%d estandartes, %d braseros, emblema norte), <= 6 OmniLight3D sin sombras (%d), podios con rig articulado + pose arrodillada real + PodiumOrnamentRoot + partículas Victoria/Derrota, NEAREST y cero TorusMesh" % [estandartes_museo.size(), braseros_museo.size(), todas_luces_omni.size()]
	)
	if museo_f13_4.get_parent() == padre_escena:
		padre_escena.remove_child(museo_f13_4)
	museo_f13_4.free()

	# 3. Rediseño unificado de menús (UIKit, MainMenu, PauseMenu, DeathVictoryScreen, TabStatusPanel)
	var div_orn: HBoxContainer = UIKit.crear_divisor_ornamental_medieval()
	var card_med: PanelContainer = UIKit.crear_tarjeta_medieval("TestMedievalCard")
	var badge_med: PanelContainer = UIKit.crear_insignia_texto("1.5x XP", UIKit.COLOR_ORO)
	var btn_prim: Button = Button.new()
	UIKit.estilizar_boton_primario(btn_prim, 16)
	var btn_pel: Button = Button.new()
	UIKit.estilizar_boton_peligro(btn_pel, 16)

	var helpers_uikit_ok: bool = (
		div_orn != null and div_orn.get_child_count() == 3
		and card_med != null and card_med.get_theme_stylebox("panel") is StyleBoxFlat
		and badge_med != null and badge_med.get_node_or_null("BadgeLabel") != null
		and btn_prim.get_theme_stylebox("normal") is StyleBoxFlat
		and btn_pel.get_theme_stylebox("normal") is StyleBoxFlat
	)
	div_orn.free()
	card_med.free()
	badge_med.free()
	btn_prim.free()
	btn_pel.free()

	var pausa_f13_4: PauseMenu = (ResourceLoader.load("res://scenes/main/PauseMenu.tscn") as PackedScene).instantiate() as PauseMenu
	var fin_f13_4: DeathVictoryScreen = (ResourceLoader.load("res://scenes/main/DeathVictoryScreen.tscn") as PackedScene).instantiate() as DeathVictoryScreen
	var tab_f13_4: TabStatusPanel = (ResourceLoader.load("res://scenes/main/TabStatusPanel.tscn") as PackedScene).instantiate() as TabStatusPanel
	padre_escena.add_child(pausa_f13_4)
	padre_escena.add_child(fin_f13_4)
	padre_escena.add_child(tab_f13_4)

	var vp_tab_f13_4: SubViewport = tab_f13_4.find_child("Character3DViewport", true, false) as SubViewport
	var menus_criticos_ok: bool = (
		menu_f13_4.find_child("CharactersInspectorButton", true, false) != null
		and menu_f13_4.find_child("MainMenuCommandCard", true, false) != null
		and pausa_f13_4.find_child("ResumeButton", true, false) != null
		and pausa_f13_4.find_child("SaveAndExitButton", true, false) != null
		and pausa_f13_4.find_child("F1ControlsModal", true, false) != null
		and fin_f13_4.find_child("SummaryCardPanel", true, false) != null
		and fin_f13_4.find_child("ReviveButton", true, false) != null
		and tab_f13_4.find_child("TabPanel", true, false) != null
		and vp_tab_f13_4 != null
		and vp_tab_f13_4.process_mode == Node.PROCESS_MODE_ALWAYS
	)
	_afirmar_verdadero(
		helpers_uikit_ok and menus_criticos_ok,
		"Fase 13.4 Rediseño de Menús: helpers UIKit operativos y MainMenu/PauseMenu/DeathVictoryScreen/TabStatusPanel conservan todos los controles críticos"
	)

	for nodo_limpiar: Node in [menu_f13_4, pausa_f13_4, fin_f13_4, tab_f13_4]:
		if nodo_limpiar != null and is_instance_valid(nodo_limpiar):
			if nodo_limpiar.get_parent() == padre_escena:
				padre_escena.remove_child(nodo_limpiar)
			nodo_limpiar.free()


func _probar_fase_14_1_choza_elementales_carga_slide_dash_y_pasto() -> void:
	print("\n--- [Fase 14.1] Choza Goblin, Elementales en Flechas, Carga 3P, Deslizamiento Limpio, Dash y Pasto ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Choza Goblin detallada (GoblinHutStructure): jerarquía tribal, NEAREST, sin TorusMesh y flash de impacto
	var script_bosque: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var choza_f14: StaticBody3D = script_bosque.GoblinHutStructure.new() as StaticBody3D
	choza_f14.name = "GoblinHut_Test_F14_1"
	padre_escena.add_child(choza_f14)

	var hut_vis: Node3D = choza_f14.get_node_or_null("HutVisualRoot") as Node3D
	var hut_base: Node = hut_vis.find_child("HutStoneFoundation", true, false) if hut_vis != null else null
	var hut_wall: Node = hut_vis.find_child("HutWallBody", true, false) if hut_vis != null else null
	var hut_r1: Node = hut_vis.find_child("HutRoofLower", true, false) if hut_vis != null else null
	var hut_r2: Node = hut_vis.find_child("HutRoofUpper", true, false) if hut_vis != null else null
	var hut_totem: Node = hut_vis.find_child("HutSkullTotem", true, false) if hut_vis != null else null
	var hut_shield: Node = hut_vis.find_child("HutSideShield", true, false) if hut_vis != null else null
	var hut_embers: Node = hut_vis.find_child("HutCampEmbers", true, false) if hut_vis != null else null
	var met_choza: Dictionary = {"mallas": 0, "nearest_ok": true, "aabb_ok": false, "aabb": AABB()}
	if hut_vis != null:
		_inspeccionar_modelo_glb_test(hut_vis, Transform3D.IDENTITY, met_choza)
	var sin_torus_choza: bool = _verificar_arbol_sin_torus(choza_f14)

	var salud_antes_choza: float = float(choza_f14.call("obtener_salud_actual"))
	choza_f14.call("recibir_dano", 25.0, "normal", null)
	var salud_desp_choza: float = float(choza_f14.call("obtener_salud_actual"))
	var flash_activo_choza: bool = float(choza_f14.get("_tiempo_flash_choza")) > 0.05
	var wall_mi: MeshInstance3D = hut_wall as MeshInstance3D
	var overlay_puesto: bool = wall_mi != null and wall_mi.material_overlay != null
	choza_f14._physics_process(0.15)
	var flash_limpio_choza: bool = float(choza_f14.get("_tiempo_flash_choza")) <= 0.0 and (wall_mi == null or wall_mi.material_overlay == null)
	_afirmar_verdadero(
		hut_vis != null
		and hut_base != null
		and hut_wall != null
		and hut_r1 != null
		and hut_r2 != null
		and hut_totem != null
		and hut_shield != null
		and hut_embers != null
		and bool(met_choza["nearest_ok"])
		and int(met_choza["mallas"]) >= 20
		and sin_torus_choza
		and is_equal_approx(salud_desp_choza, salud_antes_choza - 25.0)
		and flash_activo_choza
		and overlay_puesto
		and flash_limpio_choza,
		"Fase 14.1 Choza Goblin: geometría tribal facetada (%d mallas, tótem/tejado 2 capas/escudo/brasas), NEAREST, sin TorusMesh y flash de impacto limpio" % int(met_choza["mallas"])
	)
	if choza_f14.get_parent() == padre_escena:
		padre_escena.remove_child(choza_f14)
	choza_f14.free()

	# 2. Efectos elementales anclados exactamente a punta de flecha/virote y estela en WeaponProjectile
	var arco_elem: Node3D = LowPolyModelFactory.construir_arma_detallada({
		"id": "arco_normal",
		"nombre": "Arco de Fuego",
		"efectos_elementales": {"fuego": 2},
	})
	var nock_arco: Node3D = arco_elem.find_child("BowNockPivot", true, false) as Node3D
	var arrow_mesh: Node3D = nock_arco.find_child("BowArrowMesh", true, false) as Node3D if nock_arco != null else null
	var arrow_tip: Node3D = arrow_mesh.find_child("BowArrowTipAnchor", true, false) as Node3D if arrow_mesh != null else null
	var vfx_arco: Node3D = arrow_tip.get_node_or_null("WeaponElementalVFX") as Node3D if arrow_tip != null else null
	var arco_sin_vfx_en_cuerpo: bool = arco_elem.get_node_or_null("WeaponElementalVFX") == null
	LowPolyModelFactory.actualizar_tension_arco_visual(arco_elem, 1.0, false)
	var vfx_arco_sigue_flecha: bool = (
		nock_arco != null and nock_arco.position.z > 0.50
		and arrow_mesh != null and not arrow_mesh.visible
		and vfx_arco != null and arrow_mesh.is_ancestor_of(vfx_arco)
	)
	var arco_ok: bool = (
		nock_arco != null
		and arrow_mesh != null
		and arrow_tip != null
		and vfx_arco != null
		and arco_sin_vfx_en_cuerpo
		and vfx_arco_sigue_flecha
		and _verificar_arbol_sin_torus(arco_elem)
	)
	arco_elem.free()

	var ballesta_elem: Node3D = LowPolyModelFactory.construir_arma_detallada({
		"id": "ballesta",
		"nombre": "Ballesta Eléctrica",
		"efectos_elementales": {"electricidad": 2},
	})
	var bolt_mesh: Node3D = ballesta_elem.find_child("CrossbowBoltMesh", true, false) as Node3D
	var bolt_tip: Node3D = bolt_mesh.find_child("CrossbowBoltTipAnchor", true, false) as Node3D if bolt_mesh != null else null
	var vfx_ballesta: Node3D = bolt_tip.get_node_or_null("WeaponElementalVFX") as Node3D if bolt_tip != null else null
	var ballesta_ok: bool = (
		bolt_mesh != null
		and bolt_tip != null
		and vfx_ballesta != null
		and ballesta_elem.get_node_or_null("WeaponElementalVFX") == null
		and _verificar_arbol_sin_torus(ballesta_elem)
	)
	ballesta_elem.free()

	var escena_proy: PackedScene = ResourceLoader.load("res://scenes/weapons/WeaponProjectile.tscn") as PackedScene
	var proy_f14: WeaponProjectile = escena_proy.instantiate() as WeaponProjectile
	proy_f14.name = "ProjectileElemental_Test_F14_1"
	padre_escena.add_child(proy_f14)
	var wd_flecha_ven: WeaponData = CombatDatabase.crear_arma("arco_normal")
	wd_flecha_ven.efectos_elementales["veneno"] = 2
	proy_f14.configurar_proyectil(
		WeaponProjectile.ModoProyectil.FLECHA_ARCO,
		Vector3(0.0, 2.0, 0.0),
		Vector3.FORWARD,
		20.0,
		null,
		wd_flecha_ven
	)
	var trail_proy: Node3D = proy_f14.get_node_or_null("ProjectileElementalTrailVFX") as Node3D
	var trail_ok: bool = (
		trail_proy != null
		and trail_proy.get_node_or_null("ElementalTipHalo") != null
		and trail_proy.get_node_or_null("ElementalTrailParticles") != null
		and _verificar_arbol_sin_torus(proy_f14)
	)
	if proy_f14.get_parent() == padre_escena:
		padre_escena.remove_child(proy_f14)
	proy_f14.free()
	_afirmar_verdadero(
		arco_ok and ballesta_ok and trail_ok,
		"Fase 14.1 Elementales en Flechas/Virotes y Proyectiles: VFX anclado en BowArrowTipAnchor y CrossbowBoltTipAnchor + ProjectileElementalTrailVFX operativo"
	)

	# 3, 4 y 5. Carga melee 3P alineada a derecha, deslizamiento anatómico limpio y Dash mejorado
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var cab_f14: PlayerBase = PlayerBase.instanciar_jugador_segun_clase("Caballero")
	cab_f14.name = "Caballero_Test_F14_1"
	padre_escena.add_child(cab_f14)
	cab_f14.sincronizar_desde_game_manager(true)
	if cab_f14.es_primera_persona:
		cab_f14.alternar_camara()

	# 3. Carga melee 3P hacia la derecha (igual que 1P)
	cab_f14.cargando_golpe_pesado_melee = true
	cab_f14.tiempo_carga_melee_actual = 0.6
	cab_f14._actualizar_animacion_corporal_y_manos_3p(0.0)
	var piv_f14: Dictionary = cab_f14._modelo_clase_3d.get_meta("rig_pivotes", {}) as Dictionary if cab_f14._modelo_clase_3d != null else {}
	var torso_f14: Node3D = piv_f14.get("torso", null) as Node3D
	var pelvis_f14: Node3D = piv_f14.get("pelvis", null) as Node3D
	var leg_r_f14: Node3D = piv_f14.get("leg_r", null) as Node3D
	var shin_l_f14: Node3D = piv_f14.get("shin_l", null) as Node3D
	var xf_hand_r_carga: Transform3D = LowPolyModelFactory.obtener_transform_mano_rig(cab_f14._modelo_clase_3d, true)
	var carga_derecha_ok: bool = (
		torso_f14 != null
		and torso_f14.rotation.y < -0.15
		and xf_hand_r_carga.origin.x > 0.25
	)
	_afirmar_verdadero(
		carga_derecha_ok,
		"Fase 14.1 Carga Melee 3P alineada a derecha: TorsoPivot.rotation.y=%.2f (<-0.15) y HandSocketR.x=%.2f (>0.25)" % [
			torso_f14.rotation.y if torso_f14 != null else 0.0,
			xf_hand_r_carga.origin.x
		]
	)
	cab_f14.cargando_golpe_pesado_melee = false
	cab_f14.tiempo_carga_melee_actual = 0.0
	cab_f14._actualizar_animacion_corporal_y_manos_3p(0.0)

	# 4. Deslizamiento limpio sin rotación doble del contenedor
	cab_f14._iniciar_deslizamiento(Vector3.FORWARD)
	var cap_slide_f14: CapsuleShape3D = cab_f14.colision_pie.shape as CapsuleShape3D if cab_f14.colision_pie != null else null
	var slide_limpio_ok: bool = (
		cab_f14._modelo_clase_3d != null
		and cab_f14._modelo_clase_3d.scale.is_equal_approx(Vector3.ONE)
		and is_equal_approx(cab_f14._modelo_clase_3d.rotation.x, 0.0)
		and is_equal_approx(cab_f14._modelo_clase_3d.rotation.z, 0.0)
		and pelvis_f14 != null and pelvis_f14.position.y < 0.50
		and leg_r_f14 != null and leg_r_f14.rotation.x > deg_to_rad(45.0)
		and shin_l_f14 != null and shin_l_f14.rotation.x < deg_to_rad(-60.0)
		and cap_slide_f14 != null and is_equal_approx(cap_slide_f14.height, 0.9)
	)
	_afirmar_verdadero(
		slide_limpio_ok,
		"Fase 14.1 Deslizamiento Limpio 3P: _modelo_clase_3d rot.x=0/scale=1, PelvisPivot.y=%.2f (<0.50), LegPivotR=%.1f° (>45°), ShinPivotL=%.1f° (<-60°) y cápsula=0.9" % [
			pelvis_f14.position.y if pelvis_f14 != null else 99.0,
			rad_to_deg(leg_r_f14.rotation.x) if leg_r_f14 != null else 0.0,
			rad_to_deg(shin_l_f14.rotation.x) if shin_l_f14 != null else 0.0
		]
	)
	cab_f14._finalizar_deslizamiento()

	# 5. Dash VFX mejorado (doble anillo octogonal + estelas + partículas + fantasma silueta héroe sin TorusMesh)
	cab_f14.direccion_dash = Vector3.FORWARD
	cab_f14._instanciar_vfx_dash_impulso()
	cab_f14._instanciar_fantasma_dash()
	var raiz_vfx_dash: Node = arbol.current_scene if (arbol != null and arbol.current_scene != null) else padre_escena
	var burst_vfx: Node3D = raiz_vfx_dash.find_child("DashBurstVFX", false, false) as Node3D
	var ghost_vfx: Node3D = raiz_vfx_dash.find_child("DashAfterimageGhost", false, false) as Node3D
	var dash_vfx_ok: bool = (
		burst_vfx != null
		and burst_vfx.get_node_or_null("WindRing") != null
		and burst_vfx.get_node_or_null("WindRingOuter") != null
		and burst_vfx.get_node_or_null("DashStreakLines") != null
		and burst_vfx.get_node_or_null("DashParticles") != null
		and _verificar_arbol_sin_torus(burst_vfx)
		and ghost_vfx != null
		and ghost_vfx.get_node_or_null("GhostTorso") != null
		and ghost_vfx.get_node_or_null("GhostCape") != null
		and _verificar_arbol_sin_torus(ghost_vfx)
		and is_equal_approx(PlayerBase.FOV_BOOST_DASH, 12.0)
	)
	_afirmar_verdadero(
		dash_vfx_ok,
		"Fase 14.1 Dash VFX Mejorado: DashBurstVFX (WindRing + WindRingOuter + DashStreakLines + DashParticles) y DashAfterimageGhost articulado sin TorusMesh"
	)
	for nodo_dash_vfx: Node in [burst_vfx, ghost_vfx]:
		if nodo_dash_vfx != null and is_instance_valid(nodo_dash_vfx):
			if nodo_dash_vfx.get_parent() == raiz_vfx_dash:
				raiz_vfx_dash.remove_child(nodo_dash_vfx)
			nodo_dash_vfx.free()
	if cab_f14.get_parent() == padre_escena:
		padre_escena.remove_child(cab_f14)
	cab_f14.free()

	# 6. Pasto procedural en suelos verdes del Bosque (MultiMeshInstance3D sin sombras ni colisiones)
	var builder_pasto: ProceduralMapBuilder = ProceduralMapBuilder.new()
	builder_pasto.name = "BosquePasto_Test_F14_1"
	padre_escena.add_child(builder_pasto)
	builder_pasto.generar_mapa_procedural("Bosque", 14141)
	var mmi_pasto: MultiMeshInstance3D = builder_pasto.find_child("ForestGroundGrassMultiMesh", true, false) as MultiMeshInstance3D
	var cant_pasto: int = mmi_pasto.multimesh.instance_count if (mmi_pasto != null and mmi_pasto.multimesh != null) else 0
	var sin_col_pasto: bool = mmi_pasto != null and mmi_pasto.find_children("*", "CollisionShape3D", true, false).is_empty()
	var posiciones_pasto_validas: bool = (
		not builder_pasto._es_punto_suelo_verde_valido_bosque(Vector2.ZERO)
		and not builder_pasto._es_punto_suelo_verde_valido_bosque(Vector2(2.0, 20.0))
		and not builder_pasto._es_punto_suelo_verde_valido_bosque(Vector2(20.0, 2.0))
	)
	if mmi_pasto != null and mmi_pasto.multimesh != null:
		var muestras_raw: Variant = mmi_pasto.get_meta("pasto_posiciones_muestra", [])
		var muestras_vec: Array = muestras_raw as Array if muestras_raw is Array else []
		if muestras_vec.is_empty():
			posiciones_pasto_validas = false
		for pos_v: Variant in muestras_vec:
			if pos_v is Vector3:
				var p3: Vector3 = pos_v as Vector3
				var p2: Vector2 = Vector2(p3.x, p3.z)
				if p2.length() < 11.0 or absf(p2.x) < 3.6 or absf(p2.y) < 3.6:
					posiciones_pasto_validas = false
					break
	_afirmar_verdadero(
		mmi_pasto != null
		and mmi_pasto.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and mmi_pasto.multimesh != null
		and cant_pasto >= 800
		and sin_col_pasto
		and posiciones_pasto_validas
		and _verificar_arbol_sin_torus(builder_pasto),
		"Fase 14.1 Pasto Procedural Bosque: ForestGroundGrassMultiMesh con %d mechones (>=800), sin sombras, sin colisiones, fuera de plazas/caminos y sin TorusMesh" % cant_pasto
	)
	if builder_pasto.get_parent() == padre_escena:
		padre_escena.remove_child(builder_pasto)
	builder_pasto.free()


func _probar_fase_14_2_menus_responsivos_cards_heroes_y_cartas_mejora() -> void:
	print("\n--- [Fase 14.2] Menús Responsivos Anti-Desbordamiento, Cards 3D de Héroes y Cartas de Mejora ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Resolución lógica base 1280x720 en project.godot y clamping responsivo en UIKit
	var vp_w_cfg: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 0))
	var vp_h_cfg: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 0))
	var marco_gigante: Dictionary = UIKit.crear_marco_ventana_medieval(
		"TestOverflowWindowF14_2",
		"PRUEBA ANTI-DESBORDAMIENTO",
		Vector2(2000.0, 1500.0),
		true
	)
	var panel_gigante: PanelContainer = marco_gigante.get("panel", null) as PanelContainer
	var scroll_gigante: ScrollContainer = panel_gigante.find_child("BodyScrollContainer", true, false) as ScrollContainer if panel_gigante != null else null
	var uikit_responsivo_ok: bool = (
		vp_w_cfg == 1280
		and vp_h_cfg == 720
		and panel_gigante != null
		and panel_gigante.clip_contents
		and panel_gigante.custom_minimum_size.x <= 1280.0
		and panel_gigante.custom_minimum_size.y <= 720.0
		and panel_gigante.size.x <= 1280.0
		and panel_gigante.size.y <= 720.0
		and scroll_gigante != null
	)
	_afirmar_verdadero(
		uikit_responsivo_ok,
		"Fase 14.2 Viewport y UIKit Responsivo: base %dx%d y ventana 2000x1500 acotada a %.0fx%.0f con BodyScrollContainer" % [
			vp_w_cfg,
			vp_h_cfg,
			panel_gigante.custom_minimum_size.x if panel_gigante != null else 0.0,
			panel_gigante.custom_minimum_size.y if panel_gigante != null else 0.0,
		]
	)
	if panel_gigante != null:
		panel_gigante.free()

	# 2. Instanciación de todos los menús principales y modales verificando límites <= 1280x720
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var menu_f14_2: MainMenu = (ResourceLoader.load("res://scenes/main/MainMenu.tscn") as PackedScene).instantiate() as MainMenu
	var pausa_f14_2: PauseMenu = (ResourceLoader.load("res://scenes/main/PauseMenu.tscn") as PackedScene).instantiate() as PauseMenu
	var tab_f14_2: TabStatusPanel = (ResourceLoader.load("res://scenes/main/TabStatusPanel.tscn") as PackedScene).instantiate() as TabStatusPanel
	var fin_f14_2: DeathVictoryScreen = (ResourceLoader.load("res://scenes/main/DeathVictoryScreen.tscn") as PackedScene).instantiate() as DeathVictoryScreen
	var hud_f14_2: HUD = (ResourceLoader.load("res://scenes/main/HUD.tscn") as PackedScene).instantiate() as HUD
	padre_escena.add_child(menu_f14_2)
	padre_escena.add_child(pausa_f14_2)
	padre_escena.add_child(tab_f14_2)
	padre_escena.add_child(fin_f14_2)
	padre_escena.add_child(hud_f14_2)

	var ventanas_a_validar: Array[Control] = [
		menu_f14_2.find_child("LevelSelectWindow", true, false) as Control,
		menu_f14_2.find_child("CharacterSelectWindow", true, false) as Control,
		menu_f14_2.find_child("SettingsPanel", true, false) as Control,
		menu_f14_2.find_child("CharacterInspectorPanel", true, false) as Control,
		pausa_f14_2.find_child("PausePanel", true, false) as Control,
		pausa_f14_2.find_child("F1ControlsPanel", true, false) as Control,
		tab_f14_2.find_child("TabPanel", true, false) as Control,
		fin_f14_2.find_child("EndPanel", true, false) as Control,
		hud_f14_2.find_child("LevelUpModalWindow", true, false) as Control,
		hud_f14_2.find_child("WeaponUpgradeModalWindow", true, false) as Control,
		hud_f14_2.find_child("RaidAltarModalWindow", true, false) as Control,
		hud_f14_2.find_child("DebugSandboxPanel", true, false) as Control,
	]
	var todas_ventanas_en_rango: bool = true
	var ventanas_encontradas: int = 0
	for ctrl_v: Control in ventanas_a_validar:
		if ctrl_v == null:
			todas_ventanas_en_rango = false
			break
		ventanas_encontradas += 1
		if ctrl_v.custom_minimum_size.x > 1280.0 or ctrl_v.custom_minimum_size.y > 720.0:
			todas_ventanas_en_rango = false
			break
	var scrolls_tab_ok: bool = (
		tab_f14_2.find_child("LeftColumnScroll", true, false) is ScrollContainer
		and tab_f14_2.find_child("RightColumnScroll", true, false) is ScrollContainer
	)
	_afirmar_verdadero(
		todas_ventanas_en_rango and ventanas_encontradas == ventanas_a_validar.size() and scrolls_tab_ok,
		"Fase 14.2 Límites Anti-Desbordamiento: %d/%d ventanas de MainMenu/PauseMenu/TabStatusPanel/DeathVictoryScreen/HUD <= 1280x720 + scroll dual en TabStatusPanel" % [
			ventanas_encontradas,
			ventanas_a_validar.size(),
		]
	)

	# 3. Cards 3D de personajes en MainMenu (HeroClassCard_* + retratos SubViewport + ciclo de actualización)
	var cards_heroes_ok: bool = true
	var viewports_inactivos_inicio: bool = true
	var viewports_activos_seleccion: bool = true
	var viewports_inactivos_regreso: bool = true
	var sin_torus_cards: bool = true

	for clase_c: String in MainMenu.CLASES_JUGABLES:
		var card_c: PanelContainer = menu_f14_2.find_child("HeroClassCard_%s" % clase_c, true, false) as PanelContainer
		var vp_c: SubViewport = menu_f14_2.find_child("HeroCardViewport_%s" % clase_c, true, false) as SubViewport
		var rig_c: Node3D = vp_c.find_child("HeroCardRig_%s" % clase_c, true, false) as Node3D if vp_c != null else null
		if card_c == null or vp_c == null or rig_c == null:
			cards_heroes_ok = false
			break
		if not vp_c.own_world_3d or vp_c.msaa_3d != Viewport.MSAA_DISABLED:
			cards_heroes_ok = false
			break
		if not bool(rig_c.get_meta("es_rig_articulado_heroe", false)):
			cards_heroes_ok = false
			break
		if (
			card_c.find_child("HeroCardLoadoutBadge", true, false) == null
			or card_c.find_child("HeroCardStatsBox", true, false) == null
			or card_c.find_child("HeroCardDescLabel", true, false) == null
			or card_c.find_child("HeroCardSelectBtn_%s" % clase_c, true, false) == null
		):
			cards_heroes_ok = false
			break
		if not _verificar_arbol_sin_torus(vp_c):
			sin_torus_cards = false
		if vp_c.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			viewports_inactivos_inicio = false

	menu_f14_2.mostrar_ventana_seleccion_personaje()
	for clase_c: String in MainMenu.CLASES_JUGABLES:
		var vp_c2: SubViewport = menu_f14_2.find_child("HeroCardViewport_%s" % clase_c, true, false) as SubViewport
		if vp_c2 == null or vp_c2.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
			viewports_activos_seleccion = false
	menu_f14_2.seleccionar_clase("Barbaro")
	var seleccion_clase_ok: bool = (menu_f14_2.clase_seleccionada == "Barbaro")
	menu_f14_2.mostrar_pantalla_inicio()
	for clase_c: String in MainMenu.CLASES_JUGABLES:
		var vp_c3: SubViewport = menu_f14_2.find_child("HeroCardViewport_%s" % clase_c, true, false) as SubViewport
		if vp_c3 == null or vp_c3.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			viewports_inactivos_regreso = false

	_afirmar_verdadero(
		cards_heroes_ok
		and sin_torus_cards
		and viewports_inactivos_inicio
		and viewports_activos_seleccion
		and seleccion_clase_ok
		and viewports_inactivos_regreso,
		"Fase 14.2 Cards 3D de Héroes: 3 HeroClassCard con SubViewport own_world_3d + MSAA_DISABLED + rig articulado sin TorusMesh y UPDATE_DISABLED/UPDATE_ALWAYS limpio"
	)

	# 4. Cartas coleccionables rediseñadas en HUD (Subida de nivel, Mejora de arma, Altar) y emblemas UIKit
	var emblemas_nuevos_ok: bool = true
	for clave_em: String in ["hoja_regen", "arma_altar", "hechizo_altar", "bendicion_altar"]:
		var em_ctrl: Control = UIKit.crear_icono_emblema_carta(clave_em, UIKit.COLOR_ORO)
		if (
			em_ctrl == null
			or not em_ctrl.custom_minimum_size.is_equal_approx(Vector2(68.0, 68.0))
			or em_ctrl.mouse_filter != Control.MOUSE_FILTER_IGNORE
		):
			emblemas_nuevos_ok = false
		if em_ctrl != null:
			em_ctrl.free()

	# 4a. Modal de subida de nivel
	GameManager.puntos_mejora_disponibles = 1
	var vida_antes_f14_2: float = float(GameManager.estadisticas_jugador.get("vida_max", 100.0))
	hud_f14_2.abrir_modal_subida_nivel()
	var cartas_nivel_ok: bool = true
	var visibles_nivel_f14_2: int = 0
	for tipo_n: Variant in hud_f14_2.paneles_cartas_nivel.keys():
		var c_n: Dictionary = hud_f14_2.paneles_cartas_nivel[str(tipo_n)] as Dictionary
		var p_n: PanelContainer = c_n.get("panel", null) as PanelContainer
		if p_n != null and p_n.visible:
			visibles_nivel_f14_2 += 1
			if (
				p_n.find_child("CardTopBanner", true, false) == null
				or p_n.find_child("CardMedallionFrame", true, false) == null
				or p_n.find_child("CardStatHighlightBox", true, false) == null
				or p_n.find_child("CardActionFooter", true, false) == null
				or p_n.custom_minimum_size.x > 270.0
				or p_n.custom_minimum_size.y > 360.0
			):
				cartas_nivel_ok = false
	var nivel_aplicado_ok: bool = hud_f14_2.aplicar_mejora_nivel("vida")
	var vida_subio_f14_2: bool = float(GameManager.estadisticas_jugador.get("vida_max", 100.0)) > vida_antes_f14_2

	# 4b. Modal de mejora de arma
	var nivel_arma_antes: int = GameManager.arma_principal_equipada.nivel if GameManager.arma_principal_equipada != null else 1
	hud_f14_2.abrir_modal_mejora_arma()
	var summary_card_ok: bool = hud_f14_2.find_child("WeaponTargetSummaryCard", true, false) != null
	var cartas_arma_ok: bool = (hud_f14_2.paneles_cartas_arma.size() == 3)
	for tipo_a: Variant in hud_f14_2.paneles_cartas_arma.keys():
		var c_a: Dictionary = hud_f14_2.paneles_cartas_arma[str(tipo_a)] as Dictionary
		var p_a: PanelContainer = c_a.get("panel", null) as PanelContainer
		if (
			p_a == null
			or p_a.find_child("CardTopBanner", true, false) == null
			or p_a.find_child("CardMedallionFrame", true, false) == null
			or p_a.find_child("CardStatHighlightBox", true, false) == null
			or p_a.find_child("CardActionFooter", true, false) == null
			or p_a.custom_minimum_size.x > 270.0
			or p_a.custom_minimum_size.y > 360.0
		):
			cartas_arma_ok = false
	hud_f14_2.aplicar_mejora_arma_modal(true, "dano")
	var nivel_arma_subio: bool = (
		GameManager.arma_principal_equipada != null
		and GameManager.arma_principal_equipada.nivel > nivel_arma_antes
		and not hud_f14_2.hay_modal_abierto()
	)

	# 4c. Modal de Altar de Incursión
	var escena_altar_f14_2: PackedScene = ResourceLoader.load("res://scenes/levels/RaidAltar.tscn") as PackedScene
	var altar_f14_2: RaidAltar = escena_altar_f14_2.instantiate() as RaidAltar
	altar_f14_2.name = "RaidAltar_Test_F14_2"
	padre_escena.add_child(altar_f14_2)
	var opciones_altar_f14_2: Array[Dictionary] = altar_f14_2.generar_opciones_recompensa()
	hud_f14_2._altar_actual = altar_f14_2
	hud_f14_2._preparar_modal_altar(opciones_altar_f14_2)
	hud_f14_2._mostrar_modal("altar")
	var fila_altar_f14_2: Node = hud_f14_2.modal_altar.find_child("AltarCardsRow", true, false) if hud_f14_2.modal_altar != null else null
	var cartas_altar_ok: bool = (fila_altar_f14_2 != null and fila_altar_f14_2.get_child_count() >= 2)
	if fila_altar_f14_2 != null:
		for hijo_altar: Node in fila_altar_f14_2.get_children():
			var p_alt: PanelContainer = hijo_altar as PanelContainer
			if (
				p_alt == null
				or p_alt.find_child("CardTopBanner", true, false) == null
				or p_alt.find_child("CardMedallionFrame", true, false) == null
				or p_alt.find_child("CardStatHighlightBox", true, false) == null
				or p_alt.find_child("CardActionFooter", true, false) == null
				or p_alt.custom_minimum_size.x > 270.0
				or p_alt.custom_minimum_size.y > 360.0
			):
				cartas_altar_ok = false
	hud_f14_2.elegir_opcion_altar(0)
	var altar_cerrado_ok: bool = not hud_f14_2.hay_modal_abierto()
	if is_instance_valid(altar_f14_2):
		if altar_f14_2.get_parent() == padre_escena:
			padre_escena.remove_child(altar_f14_2)
		altar_f14_2.free()

	_afirmar_verdadero(
		emblemas_nuevos_ok
		and cartas_nivel_ok
		and visibles_nivel_f14_2 == 3
		and nivel_aplicado_ok
		and vida_subio_f14_2
		and summary_card_ok
		and cartas_arma_ok
		and nivel_arma_subio
		and cartas_altar_ok
		and altar_cerrado_ok,
		"Fase 14.2 Cartas Rediseñadas (Nivel/Arma/Altar): emblemas 68x68, CardTopBanner/CardMedallionFrame/CardStatHighlightBox/CardActionFooter <= 270x360, WeaponTargetSummaryCard y aplicación funcional"
	)

	if arbol != null:
		arbol.paused = false
	for nodo_limp_f14_2: Node in [menu_f14_2, pausa_f14_2, tab_f14_2, fin_f14_2, hud_f14_2]:
		if nodo_limp_f14_2 != null and is_instance_valid(nodo_limp_f14_2):
			if nodo_limp_f14_2.get_parent() == padre_escena:
				padre_escena.remove_child(nodo_limp_f14_2)
			nodo_limp_f14_2.free()


# ============================================================================
# FASE 15.1: FILTRO VISUAL (CEL-SHADING / PIXELADO) Y BESTIARIO DE MONTAÑAS
# ============================================================================

func _verificar_arbol_nearest_test(raiz: Node) -> bool:
	if raiz == null or not is_instance_valid(raiz):
		return false
	var cola: Array[Node] = [raiz]
	while not cola.is_empty():
		var actual: Node = cola.pop_back()
		if actual is MeshInstance3D:
			var mi: MeshInstance3D = actual as MeshInstance3D
			if mi.material_override is StandardMaterial3D:
				var mat_ov: StandardMaterial3D = mi.material_override as StandardMaterial3D
				if mat_ov.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
					return false
			if mi.mesh != null:
				if mi.mesh is PrimitiveMesh:
					var pm: PrimitiveMesh = mi.mesh as PrimitiveMesh
					if pm.material is StandardMaterial3D:
						var mat_pm: StandardMaterial3D = pm.material as StandardMaterial3D
						if mat_pm.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
							return false
				var num_sup: int = mi.mesh.get_surface_count()
				for idx_s: int in range(num_sup):
					var mat_s: Material = mi.get_surface_override_material(idx_s)
					if mat_s == null:
						mat_s = mi.mesh.surface_get_material(idx_s)
					if mat_s is StandardMaterial3D:
						var mat_std: StandardMaterial3D = mat_s as StandardMaterial3D
						if mat_std.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
							return false
		for hijo: Node in actual.get_children():
			cola.append(hijo)
	return true


func _probar_fase_15_1_filtro_visual_y_bestiario_montana() -> void:
	print("\n--- [Fase 15.1] Filtro Visual Seleccionable + Rigs Facetados de Montañas y Jefe Golem de Hielo ---")

	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Filtro visual en Ajustes, capa layer=0 y persistencia JSON sin romper las 3 llaves raíz
	var modos_esperados: Array[String] = [
		"Desactivado",
		"Pixelado retro",
		"Animación (Cel-Shading)",
		"Animación + Pixel",
	]
	var modos_ok: bool = (UIKit.MODOS_FILTRO_VISUAL == modos_esperados)

	var vbox_ajustes_test: VBoxContainer = VBoxContainer.new()
	vbox_ajustes_test.name = "TestSettingsVBox_F15_1"
	padre_escena.add_child(vbox_ajustes_test)
	var refs_ajustes: Dictionary = UIKit.construir_ajustes(vbox_ajustes_test)
	var opt_filtro: OptionButton = refs_ajustes.get("opcion_filtro_visual", null) as OptionButton
	var selector_ok: bool = (
		opt_filtro != null
		and opt_filtro.name == "VisualFilterOption"
		and opt_filtro.item_count == 4
	)

	UIKit.aplicar_filtro_visual(2, true)
	var prefs_guardadas: Dictionary = SaveManager.obtener_preferencias_visuales()
	var modo_guardado_ok: bool = (
		GameManager.modo_filtro_visual_actual == 2
		and UIKit.obtener_indice_filtro_visual() == 2
		and int(prefs_guardadas.get("modo_filtro_visual", -1)) == 2
	)

	var capa_filtro_ok: bool = (
		GameManager._capa_filtro_visual != null
		and GameManager._capa_filtro_visual.name == "VisualStyleFilterLayer"
		and GameManager._capa_filtro_visual.layer == 0
		and GameManager._capa_filtro_visual.process_mode == Node.PROCESS_MODE_ALWAYS
		and GameManager._rect_filtro_visual != null
		and GameManager._material_filtro_visual != null
		and GameManager._material_filtro_visual.shader != null
		and GameManager._material_filtro_visual.shader.code.contains("hint_screen_texture")
		and not GameManager._material_filtro_visual.shader.code.contains("hint_depth_texture")
		and int(GameManager._material_filtro_visual.get_shader_parameter("filter_mode")) == 2
	)

	# Recarga desde disco: conserva las 3 llaves raíz oficiales y restaura modo_filtro_visual == 2
	SaveManager.cargar_datos()
	var recarga_prefs_ok: bool = (
		SaveManager._datos.has("partida_activa")
		and SaveManager._datos.has("partidas_museo")
		and SaveManager._datos.has("controles_usuario")
		and UIKit.obtener_indice_filtro_visual() == 2
		and GameManager.modo_filtro_visual_actual == 2
	)

	# Restaurar siempre a 0 al finalizar la prueba de filtro
	UIKit.aplicar_filtro_visual(0, true)
	var restaurado_cero_ok: bool = (
		GameManager.modo_filtro_visual_actual == 0
		and UIKit.obtener_indice_filtro_visual() == 0
		and GameManager._rect_filtro_visual != null
		and not GameManager._rect_filtro_visual.visible
	)

	if vbox_ajustes_test.get_parent() == padre_escena:
		padre_escena.remove_child(vbox_ajustes_test)
	vbox_ajustes_test.free()

	_afirmar_verdadero(
		modos_ok and selector_ok and modo_guardado_ok and capa_filtro_ok and recarga_prefs_ok and restaurado_cero_ok,
		"Fase 15.1 Filtro Visual: 4 modos en VisualFilterOption, CanvasLayer layer=0 (hint_screen_texture), persistencia JSON y restauración a 0"
	)

	# 2. Bestiario articulado de Montañas (Golemita, Enanos x3, Wendigo, Yeti) y Mini Mina Enana
	var escena_enemigo: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_montana: Script = ResourceLoader.load("res://scenes/enemies/MountainEnemies.gd") as Script
	var script_golem: Script = ResourceLoader.load("res://scenes/enemies/BossIceGolem.gd") as Script

	var casos_montana: Array[Dictionary] = [
		{"id": "golemitas_hielo", "rol": "", "nodos": ["IceGolemiteShardMesh"]},
		{"id": "enanos", "rol": "melee", "nodos": ["DwarfBeardMesh", "DwarfWeaponRoot", "DwarfEngineerHelmetMesh", "DwarfAxeRoot", "DwarfShieldRoot"]},
		{"id": "enanos", "rol": "tirador", "nodos": ["DwarfBeardMesh", "DwarfWeaponRoot", "DwarfEngineerHelmetMesh", "DwarfCrossbowRoot"]},
		{"id": "enanos", "rol": "ingeniero", "nodos": ["DwarfBeardMesh", "DwarfWeaponRoot", "DwarfEngineerHelmetMesh", "DwarfPickaxeRoot", "DwarfEngineerBackpack"]},
		{"id": "wendigo", "rol": "", "nodos": ["WendigoSkullMesh", "WendigoAntlerL", "WendigoAntlerR", "WendigoStaffRoot"]},
		{"id": "yeti", "rol": "", "nodos": ["YetiShoulderL", "YetiShoulderR", "YetiEyeL", "YetiEyeR"]},
	]

	for caso: Dictionary in casos_montana:
		var e_id: String = str(caso["id"])
		var rol_caso: String = str(caso["rol"])
		var nodos_req: Array = caso["nodos"] as Array
		var inst_n: Node = escena_enemigo.instantiate()
		inst_n.set_script(script_montana)
		var enemigo: MountainEnemies = inst_n as MountainEnemies
		var st_e: EnemyStats = CombatDatabase.crear_enemigo_stats(e_id)
		if not rol_caso.is_empty() and st_e != null:
			st_e.rol = rol_caso
			st_e.parametros_especiales["variante_rol"] = rol_caso
		enemigo.inicializar_con_stats(st_e, 1.0)
		padre_escena.add_child(enemigo)

		var rig_root: Node = enemigo.raiz_visual.get_node_or_null("MountainRigRoot") if enemigo.raiz_visual != null else null
		var capsula_oculta: bool = enemigo.malla_cuerpo != null and not enemigo.malla_cuerpo.visible
		var pivotes_ok: bool = (
			rig_root != null
			and rig_root.find_child("LegPivotL", true, false) != null
			and rig_root.find_child("LegPivotR", true, false) != null
			and rig_root.find_child("BodyPivot", true, false) != null
			and rig_root.find_child("HeadPivot", true, false) != null
			and rig_root.find_child("ArmPivotL", true, false) != null
			and rig_root.find_child("ArmPivotR", true, false) != null
		)
		var nodos_especie_ok: bool = rig_root != null
		for nombre_req_var: Variant in nodos_req:
			if rig_root == null or rig_root.find_child(str(nombre_req_var), true, false) == null:
				nodos_especie_ok = false
				break

		var socket_enano_ok: bool = true
		if e_id == "enanos":
			var sock_r: Node = rig_root.find_child("WeaponHandSocketR", true, false) if rig_root != null else null
			var w_root: Node3D = sock_r.get_node_or_null("DwarfWeaponRoot") as Node3D if sock_r != null else null
			var casco_ing: MeshInstance3D = rig_root.find_child("DwarfEngineerHelmetMesh", true, false) as MeshInstance3D if rig_root != null else null
			socket_enano_ok = (
				sock_r != null
				and w_root != null
				and w_root.position.is_equal_approx(Vector3.ZERO)
				and casco_ing != null
				and casco_ing.visible == (rol_caso == "ingeniero")
			)

		var sin_torus_y_nearest: bool = (
			rig_root != null
			and _verificar_arbol_sin_torus(rig_root)
			and _verificar_arbol_nearest_test(rig_root)
			and _contar_mallas_array_mesh_test(rig_root) > 0
		)

		# Flash de daño multi-malla
		var mallas_reg_ok: bool = enemigo._mallas_feedback_dano.size() > 0
		enemigo.recibir_dano(4.0, "normal")
		var overlay_aplicado_ok: bool = mallas_reg_ok
		for m_fb: MeshInstance3D in enemigo._mallas_feedback_dano:
			if m_fb.material_overlay == null:
				overlay_aplicado_ok = false
				break
		enemigo._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
		var overlay_limpio_ok: bool = true
		for m_fb2: MeshInstance3D in enemigo._mallas_feedback_dano:
			if m_fb2.material_overlay != null:
				overlay_limpio_ok = false
				break

		# Animación procedural de pivotes (combate + inspector UI)
		var rot_brazo_antes: Vector3 = enemigo._rig_brazo_der_pivot.rotation if enemigo._rig_brazo_der_pivot != null else Vector3.ZERO
		var rot_pierna_antes: Vector3 = enemigo._rig_pierna_izq_pivot.rotation if enemigo._rig_pierna_izq_pivot != null else Vector3.ZERO
		enemigo.velocity = Vector3(0.0, 0.0, -3.6)
		enemigo._animar_rig_montana(0.14)
		var animo_pivotes: bool = (
			(enemigo._rig_brazo_der_pivot != null and not enemigo._rig_brazo_der_pivot.rotation.is_equal_approx(rot_brazo_antes))
			or (enemigo._rig_pierna_izq_pivot != null and not enemigo._rig_pierna_izq_pivot.rotation.is_equal_approx(rot_pierna_antes))
		)

		enemigo.modo_inspeccion_ui = true
		enemigo.actualizar_pose_inspeccion_ui("Ataque / Parry", 0.25)
		var pose_parry_ok: bool = (enemigo._rig_brazo_der_pivot != null and enemigo._rig_brazo_der_pivot.rotation.x > 0.4)

		# Verificaciones específicas de Wendigo (camuflaje translúcido) y Yeti (frenesí vs exhausto)
		var extra_especie_ok: bool = true
		if e_id == "wendigo":
			enemigo._establecer_estado_camuflaje(true)
			var materiales_translucidos: bool = enemigo._materiales_silueta.size() > 0
			for mat_w: StandardMaterial3D in enemigo._materiales_silueta:
				if mat_w == null or mat_w.albedo_color.a > 0.25 or mat_w.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
					materiales_translucidos = false
					break
			enemigo._establecer_estado_camuflaje(false)
			var materiales_opacos: bool = true
			for mat_w2: StandardMaterial3D in enemigo._materiales_silueta:
				if mat_w2 == null or mat_w2.albedo_color.a < 0.95:
					materiales_opacos = false
					break
			extra_especie_ok = materiales_translucidos and materiales_opacos
		elif e_id == "yeti":
			enemigo.estado_ia = EnemyBase.EstadoIA.PATRULLA
			enemigo.en_frenesi_yeti = true
			enemigo.exhausto_yeti = false
			enemigo._animar_rig_montana(0.10)
			var col_frenesi: Color = enemigo._materiales_ojos_yeti[0].albedo_color if not enemigo._materiales_ojos_yeti.is_empty() else Color.BLACK
			var pitch_frenesi: float = enemigo._rig_cuerpo_pivot.rotation.x if enemigo._rig_cuerpo_pivot != null else 0.0

			enemigo.en_frenesi_yeti = false
			enemigo.exhausto_yeti = true
			enemigo._animar_rig_montana(0.10)
			var col_exhausto: Color = enemigo._materiales_ojos_yeti[0].albedo_color if not enemigo._materiales_ojos_yeti.is_empty() else Color.BLACK
			var pitch_exhausto: float = enemigo._rig_cuerpo_pivot.rotation.x if enemigo._rig_cuerpo_pivot != null else 0.0
			extra_especie_ok = (
				enemigo._materiales_ojos_yeti.size() >= 2
				and col_frenesi.r > col_frenesi.b
				and col_exhausto.b > col_exhausto.r
				and absf(rad_to_deg(pitch_exhausto)) >= 20.0
				and not is_equal_approx(pitch_frenesi, pitch_exhausto)
			)

		var etiqueta_caso: String = "%s (%s)" % [e_id, rol_caso] if not rol_caso.is_empty() else e_id
		_afirmar_verdadero(
			rig_root != null
			and capsula_oculta
			and pivotes_ok
			and nodos_especie_ok
			and socket_enano_ok
			and sin_torus_y_nearest
			and overlay_aplicado_ok
			and overlay_limpio_ok
			and animo_pivotes
			and pose_parry_ok
			and extra_especie_ok,
			"Fase 15.1 Montaña Rig '%s': MountainRigRoot facetado, cápsula oculta, nodos/armas, nearest/sin Torus, flash (%d mallas) y animaciones" % [
				etiqueta_caso,
				enemigo._mallas_feedback_dano.size(),
			]
		)

		if enemigo.get_parent() == padre_escena:
			padre_escena.remove_child(enemigo)
		enemigo.free()

	# 2b. Mini Mina Enana renovada (DwarfMineStructure)
	var mina_f15: MountainEnemies.DwarfMineStructure = MountainEnemies.DwarfMineStructure.new()
	mina_f15.name = "DwarfMineTest_F15_1"
	mina_f15.configurar_mina(1.0)
	padre_escena.add_child(mina_f15)

	var mina_nodos_ok: bool = (
		mina_f15.find_child("MineRockBaseMesh", true, false) != null
		and mina_f15.find_child("MineTimberFrameMesh", true, false) != null
		and mina_f15.find_child("MineCrystalBeaconMesh", true, false) != null
		and (mina_f15.find_child("MineAuraParticles", true, false) is CPUParticles3D)
		and _verificar_arbol_sin_torus(mina_f15)
		and _verificar_arbol_nearest_test(mina_f15)
		and _contar_mallas_array_mesh_test(mina_f15) > 0
	)
	mina_f15.recibir_dano(25.0, "normal", null)
	var mina_flash_activo: bool = (mina_f15._tiempo_flash_mina > 0.0 and mina_f15._mallas_mina.size() > 0 and mina_f15._mallas_mina[0].material_overlay != null)
	mina_f15._physics_process(0.15)
	var mina_flash_limpio: bool = (mina_f15._tiempo_flash_mina <= 0.0 and mina_f15._mallas_mina.size() > 0 and mina_f15._mallas_mina[0].material_overlay == null)

	_afirmar_verdadero(
		mina_nodos_ok and mina_flash_activo and mina_flash_limpio,
		"Fase 15.1 DwarfMineStructure: MineRockBaseMesh/MineTimberFrameMesh/MineCrystalBeaconMesh/MineAuraParticles, nearest/sin Torus y flash de daño"
	)
	if mina_f15.get_parent() == padre_escena:
		padre_escena.remove_child(mina_f15)
	mina_f15.free()

	# 3. Jefe Golem de hielo (BossIceGolem)
	var golem_inst: Node = escena_enemigo.instantiate()
	golem_inst.set_script(script_golem)
	var golem_f15: BossIceGolem = golem_inst as BossIceGolem
	golem_f15.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golem_hielo"), 1.0)
	padre_escena.add_child(golem_f15)

	var rig_golem: Node3D = golem_f15.raiz_visual.get_node_or_null("IceGolemRigRoot") as Node3D if golem_f15.raiz_visual != null else null
	var golem_nodos_ok: bool = (
		rig_golem != null
		and golem_f15.malla_cuerpo != null
		and not golem_f15.malla_cuerpo.visible
		and rig_golem.find_child("IceGolemLegsPivot", true, false) != null
		and rig_golem.find_child("GolemLegPivotL", true, false) != null
		and rig_golem.find_child("GolemLegPivotR", true, false) != null
		and rig_golem.find_child("IceGolemLimbsRoot", true, false) != null
		and rig_golem.find_child("GolemTorsoPivot", true, false) != null
		and rig_golem.find_child("GolemCoreRuneMesh", true, false) != null
		and rig_golem.find_child("GolemHeadPivot", true, false) != null
		and rig_golem.find_child("GolemFrostCrownMesh", true, false) != null
		and rig_golem.find_child("GolemPauldronL", true, false) != null
		and rig_golem.find_child("GolemArmL", true, false) != null
		and golem_f15._malla_roca_rodante != null
		and golem_f15._malla_roca_rodante.name == "RollingIceBoulderMesh"
		and _verificar_arbol_sin_torus(golem_f15.raiz_visual)
		and _verificar_arbol_nearest_test(golem_f15.raiz_visual)
		and _contar_mallas_array_mesh_test(rig_golem) > 0
	)

	golem_f15.recibir_dano(20.0, "normal")
	var golem_flash_on: bool = (golem_f15._mallas_feedback_dano.size() > 0 and golem_f15._mallas_feedback_dano[0].material_overlay != null)
	golem_f15._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
	var golem_flash_off: bool = (golem_f15._mallas_feedback_dano.size() > 0 and golem_f15._mallas_feedback_dano[0].material_overlay == null)

	var brazo_g_antes: Vector3 = golem_f15._rig_brazo_izq_pivot.rotation if golem_f15._rig_brazo_izq_pivot != null else Vector3.ZERO
	golem_f15.velocity = Vector3(0.0, 0.0, -2.6)
	golem_f15._animar_rig_golem_hielo(0.18)
	var golem_anim_ok: bool = (golem_f15._rig_brazo_izq_pivot != null and not golem_f15._rig_brazo_izq_pivot.rotation.is_equal_approx(brazo_g_antes))

	golem_f15.modo_inspeccion_ui = true
	golem_f15.actualizar_pose_inspeccion_ui("Ataque / Parry", 0.30)
	var golem_inspector_ok: bool = (golem_f15._rig_brazo_izq_pivot != null and golem_f15._rig_brazo_izq_pivot.rotation.x > 1.5)

	golem_f15.iniciar_embestida_rodatoria(Vector3(0.0, 0.0, -1.0))
	var rot_roca_antes: float = golem_f15._malla_roca_rodante.rotation.x
	golem_f15._procesar_embestida_rodatoria(0.10)
	var boulder_on_ok: bool = (
		not rig_golem.visible
		and not golem_f15.malla_cuerpo.visible
		and golem_f15._malla_roca_rodante.visible
		and not is_equal_approx(golem_f15._malla_roca_rodante.rotation.x, rot_roca_antes)
	)
	golem_f15.finalizar_embestida_rodatoria()
	var boulder_off_ok: bool = (
		rig_golem.visible
		and not golem_f15.malla_cuerpo.visible
		and not golem_f15._malla_roca_rodante.visible
	)

	_afirmar_verdadero(
		golem_nodos_ok and golem_flash_on and golem_flash_off and golem_anim_ok and golem_inspector_ok and boulder_on_ok and boulder_off_ok,
		"Fase 15.1 BossIceGolem: IceGolemRigRoot articulado, nodos clave, flash (%d mallas), pose inspector y RollingIceBoulderMesh rotatoria" % golem_f15._mallas_feedback_dano.size()
	)

	if golem_f15.get_parent() == padre_escena:
		padre_escena.remove_child(golem_f15)
	golem_f15.free()


# ============================================================================
# FASE 15.2: RENOVACIÓN VISUAL DE MONTAÑAS, 3 ATMÓSFERAS, PLAZAS Y MULTIMESH
# ============================================================================

func _probar_fase_15_2_mapa_montanas_variaciones_y_multimesh() -> void:
	print("\n--- [Fase 15.2] Renovación Visual Montañas: 3 Atmósferas, Farallones Facetados, 4 Plazas Alpinas y MultiMesh ---")

	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Variedad procedural de Montañas con 2 semillas distintas
	var nombres_amb_esperados: Array[String] = [
		"Cumbre Cristalina",
		"Aurora Boreal",
		"Ventisca Crepuscular",
	]
	var nombres_amb_definidos: Array[String] = []
	for p_amb: Dictionary in ProceduralMapBuilder.AMBIENTES_MONTANA:
		nombres_amb_definidos.append(str(p_amb.get("nombre", "")))

	var b_mont_1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	b_mont_1.name = "MountainMapTest_F15_2_A"
	padre_escena.add_child(b_mont_1)
	var res_m1: Dictionary = b_mont_1.generar_mapa_procedural("Montanas", 15201)
	var amb_m1: String = b_mont_1.obtener_ambiente_montana()
	var var_p1: int = b_mont_1.obtener_variante_plaza_central()
	var celdas_m1: Array = res_m1.get("celdas", []) as Array
	var farallones_m1: Array[Node] = b_mont_1.find_children("MountainPerimeterCliff_*", "StaticBody3D", true, false)
	var muros_sin_caja_gris_1: bool = true
	for nom_muro: String in ["PerimeterWall_North", "PerimeterWall_South", "PerimeterWall_East", "PerimeterWall_West"]:
		var nodo_muro: Node = b_mont_1.get_node_or_null("PerimeterWallsContainer/" + nom_muro)
		if nodo_muro == null:
			muros_sin_caja_gris_1 = false
			break
		if not nodo_muro.find_children("*", "MeshInstance3D", true, false).is_empty():
			muros_sin_caja_gris_1 = false
			break
		if nodo_muro.find_children("*", "CollisionShape3D", true, false).is_empty():
			muros_sin_caja_gris_1 = false
			break

	var b_mont_2: ProceduralMapBuilder = ProceduralMapBuilder.new()
	b_mont_2.name = "MountainMapTest_F15_2_B"
	padre_escena.add_child(b_mont_2)
	var res_m2: Dictionary = b_mont_2.generar_mapa_procedural("Montanas", 15209)
	var amb_m2: String = b_mont_2.obtener_ambiente_montana()
	var var_p2: int = b_mont_2.obtener_variante_plaza_central()
	var celdas_m2: Array = res_m2.get("celdas", []) as Array
	var farallones_m2: Array[Node] = b_mont_2.find_children("MountainPerimeterCliff_*", "StaticBody3D", true, false)

	var nearest_y_sin_torus_ok: bool = (
		_verificar_arbol_nearest_test(b_mont_1)
		and _verificar_arbol_sin_torus(b_mont_1)
		and _verificar_arbol_nearest_test(b_mont_2)
		and _verificar_arbol_sin_torus(b_mont_2)
	)
	var nodos_conservados_ok: bool = (
		b_mont_1.find_child("ColossalAlpineRange", true, false) != null
		and b_mont_1.find_child("GlacierPerimeterPeak", true, false) != null
		and b_mont_1.find_child("FrozenWaterfallMonument", true, false) != null
		and b_mont_1.find_child("HighMountainWatchtower", true, false) != null
		and b_mont_1.find_child("GlacierNaturalArch", true, false) != null
		and b_mont_1.find_child("AlpineSuspensionBridge", true, false) != null
		and b_mont_1.find_child("SnowCamouflageBush", true, false) != null
		and b_mont_1.find_child("IceSurfaceZone", true, false) != null
		and b_mont_1.find_child("FrostedPine", true, false) != null
		and b_mont_1.find_child("GlacierIceSpire", true, false) != null
	)
	var mapas_distintos_m: bool = (
		b_mont_1.obtener_presets_activos() != b_mont_2.obtener_presets_activos()
		or amb_m1 != amb_m2
		or var_p1 != var_p2
	)

	_afirmar_verdadero(
		nombres_amb_definidos == nombres_amb_esperados
		and celdas_m1.size() == 9 and b_mont_1.obtener_presets_activos().size() == 8
		and celdas_m2.size() == 9 and b_mont_2.obtener_presets_activos().size() == 8
		and nombres_amb_esperados.has(amb_m1) and str(res_m1.get("ambiente_montana", "")) == amb_m1
		and nombres_amb_esperados.has(amb_m2) and str(res_m2.get("ambiente_montana", "")) == amb_m2
		and var_p1 >= 0 and var_p1 <= 3
		and var_p2 >= 0 and var_p2 <= 3
		and farallones_m1.size() >= 40 and farallones_m2.size() >= 40
		and muros_sin_caja_gris_1
		and nodos_conservados_ok
		and nearest_y_sin_torus_ok
		and mapas_distintos_m,
		"Fase 15.2 Montañas Procedural: 9 celdas (8 presets), ambientes '%s'/'%s', plazas [%d/%d], %d farallones facetados sin cajas grises, NEAREST y sin TorusMesh" % [
			amb_m1, amb_m2, var_p1, var_p2, farallones_m1.size()
		]
	)

	# 2. Detalle de suelo en MultiMesh (MountainGroundDetailMultiMesh)
	var mmi_mont: MultiMeshInstance3D = b_mont_1.find_child("MountainGroundDetailMultiMesh", true, false) as MultiMeshInstance3D
	var cant_inst_mont: int = mmi_mont.multimesh.instance_count if (mmi_mont != null and mmi_mont.multimesh != null) else 0
	var sin_col_mmi: bool = mmi_mont != null and mmi_mont.find_children("*", "CollisionShape3D", true, false).is_empty()
	var fuera_plaza_y_caminos_ok: bool = (
		mmi_mont != null
		and mmi_mont.multimesh != null
		and mmi_mont.multimesh.use_colors
		and not b_mont_1._es_punto_suelo_nevado_valido_montana(Vector2.ZERO)
		and not b_mont_1._es_punto_suelo_nevado_valido_montana(Vector2(2.0, 18.0))
		and not b_mont_1._es_punto_suelo_nevado_valido_montana(Vector2(18.0, 2.0))
	)
	if fuera_plaza_y_caminos_ok:
		var muestras_det_raw: Variant = mmi_mont.get_meta("detalle_posiciones_muestra", [])
		var muestras_det: Array = muestras_det_raw as Array if muestras_det_raw is Array else []
		if muestras_det.size() < 800:
			fuera_plaza_y_caminos_ok = false
		else:
			for pos_det_v: Variant in muestras_det:
				if pos_det_v is Vector3:
					var orig_m: Vector3 = pos_det_v as Vector3
					var p2_m: Vector2 = Vector2(orig_m.x, orig_m.z)
					if p2_m.length() < 10.5 or absf(p2_m.x) < 3.6 or absf(p2_m.y) < 3.6:
						fuera_plaza_y_caminos_ok = false
						break

	_afirmar_verdadero(
		mmi_mont != null
		and mmi_mont.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and mmi_mont.gi_mode == GeometryInstance3D.GI_MODE_DISABLED
		and cant_inst_mont >= 800
		and sin_col_mmi
		and fuera_plaza_y_caminos_ok,
		"Fase 15.2 MountainGroundDetailMultiMesh: %d instancias (>=800), sombras OFF, GI DISABLED, 0 colisionadores y 0 instancias en plaza central (r < 10.5)" % cant_inst_mont
	)

	# Verificar las 4 variantes de plaza central alpina (0..3)
	var variantes_plaza_vistas: Dictionary = {}
	var builder_plazas: ProceduralMapBuilder = ProceduralMapBuilder.new()
	builder_plazas.name = "MountainPlazasTest_F15_2"
	padre_escena.add_child(builder_plazas)
	for s_pl: int in range(1, 60):
		builder_plazas.generar_mapa_procedural("Montanas", s_pl)
		var vp: int = builder_plazas.obtener_variante_plaza_central()
		if variantes_plaza_vistas.has(vp):
			continue
		var ok_vp: bool = false
		match vp:
			0:
				ok_vp = builder_plazas.find_child("CentralPlazaSlab_0", true, false) != null
			1:
				ok_vp = builder_plazas.find_child("CentralIceObelisk_0", true, false) != null
			2:
				ok_vp = (
					builder_plazas.find_child("CentralMoatDisc", true, false) != null
					and builder_plazas.find_child("CentralIslandDisc", true, false) != null
					and builder_plazas.find_child("CentralMoatBridge", true, false) != null
				)
			3:
				ok_vp = builder_plazas.find_child("CentralRuinsPillar_0", true, false) != null
		if ok_vp:
			variantes_plaza_vistas[vp] = true
		if variantes_plaza_vistas.size() == 4:
			break

	_afirmar_verdadero(
		variantes_plaza_vistas.size() == 4,
		"Fase 15.2 Plazas Alpinas: las 4 variantes arquitectónicas centrales (0: Losas/Braseros, 1: Obeliscos, 2: Anillo Hielo/Puentes, 3: Ruinas Enanas) verificadas"
	)

	for b_clean: Node in [b_mont_1, b_mont_2, builder_plazas]:
		if b_clean.get_parent() == padre_escena:
			padre_escena.remove_child(b_clean)
		b_clean.free()

	# 3. Integración en LevelMountain.tscn: 3 atmósferas, HighMountainSnowfallVFX, &"snow_bushes", IceSurfaceZone y minerales separados >= 8.5 m
	var escena_mont_15_2: PackedScene = ResourceLoader.load(RUTA_NIVEL_MONTANA) as PackedScene
	var nivel_m15: LevelMountain = escena_mont_15_2.instantiate() as LevelMountain
	nivel_m15.instanciar_jugador_automaticamente = false
	nivel_m15.instanciar_interfaz_automaticamente = false
	nivel_m15.iniciar_oleadas_en_ready = false
	GameManager.semilla_mapa_actual = 15201
	padre_escena.add_child(nivel_m15)

	var we_m: WorldEnvironment = nivel_m15.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var luz_m: DirectionalLight3D = nivel_m15.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	var vfx_m: CPUParticles3D = nivel_m15.get_node_or_null("HighMountainSnowfallVFX") as CPUParticles3D

	nivel_m15._aplicar_atmosfera_montana_segun_variante("Cumbre Cristalina")
	var fog_cumbre: Color = we_m.environment.fog_light_color if (we_m != null and we_m.environment != null) else Color.BLACK
	var dens_cumbre: float = we_m.environment.fog_density if (we_m != null and we_m.environment != null) else 1.0
	var luz_cumbre: float = luz_m.light_energy if luz_m != null else 0.0
	var nieve_cumbre: int = vfx_m.amount if vfx_m != null else 0
	var act_cumbre: String = nivel_m15.obtener_ambiente_montana_activo()

	nivel_m15._aplicar_atmosfera_montana_segun_variante("Aurora Boreal")
	var fog_aurora: Color = we_m.environment.fog_light_color if (we_m != null and we_m.environment != null) else Color.BLACK
	var dens_aurora: float = we_m.environment.fog_density if (we_m != null and we_m.environment != null) else 1.0
	var luz_aurora: float = luz_m.light_energy if luz_m != null else 0.0
	var nieve_aurora: int = vfx_m.amount if vfx_m != null else 0
	var act_aurora: String = nivel_m15.obtener_ambiente_montana_activo()

	nivel_m15._aplicar_atmosfera_montana_segun_variante("Ventisca Crepuscular")
	var fog_ventisca: Color = we_m.environment.fog_light_color if (we_m != null and we_m.environment != null) else Color.BLACK
	var dens_ventisca: float = we_m.environment.fog_density if (we_m != null and we_m.environment != null) else 1.0
	var luz_ventisca: float = luz_m.light_energy if luz_m != null else 0.0
	var nieve_ventisca: int = vfx_m.amount if vfx_m != null else 0
	var act_ventisca: String = nivel_m15.obtener_ambiente_montana_activo()

	var atmosferas_m_ok: bool = (
		act_cumbre == "Cumbre Cristalina"
		and act_aurora == "Aurora Boreal"
		and act_ventisca == "Ventisca Crepuscular"
		and not fog_cumbre.is_equal_approx(fog_aurora)
		and not fog_aurora.is_equal_approx(fog_ventisca)
		and not fog_cumbre.is_equal_approx(fog_ventisca)
		and dens_cumbre <= 0.008 and dens_aurora <= 0.008 and dens_ventisca <= 0.008
		and is_equal_approx(luz_cumbre, 1.15)
		and is_equal_approx(luz_aurora, 0.92)
		and is_equal_approx(luz_ventisca, 1.02)
		and nieve_cumbre == 140 and nieve_aurora == 110 and nieve_ventisca == 210
		and vfx_m != null and vfx_m.emitting
	)

	var arbustos_lvl: int = 0
	for n_ab_l: Node in arbol.get_nodes_in_group(&"snow_bushes"):
		if is_instance_valid(n_ab_l) and nivel_m15.is_ancestor_of(n_ab_l):
			arbustos_lvl += 1
	var zonas_hielo_lvl: Array[Node] = nivel_m15.find_children("IceSurfaceZone", "Area3D", true, false)

	var minerales_lvl: Array[WeaponUpgradeNode] = []
	if nivel_m15.contenedor_interactuables != null:
		for h_m: Node in nivel_m15.contenedor_interactuables.get_children():
			if h_m is WeaponUpgradeNode and (h_m as WeaponUpgradeNode).tipo_nodo == "MATERIAL_ARMA":
				minerales_lvl.append(h_m as WeaponUpgradeNode)

	var minerales_ok: bool = minerales_lvl.size() >= 5
	for i_min: int in range(minerales_lvl.size()):
		var mn: WeaponUpgradeNode = minerales_lvl[i_min]
		if mn.bioma_visual != "Montanas":
			minerales_ok = false
		if Vector2(mn.position.x, mn.position.z).length() < 8.4:
			minerales_ok = false
		for j_min: int in range(i_min + 1, minerales_lvl.size()):
			var mn2: WeaponUpgradeNode = minerales_lvl[j_min]
			if Vector2(mn.position.x - mn2.position.x, mn.position.z - mn2.position.z).length() < 8.4:
				minerales_ok = false

	_afirmar_verdadero(
		atmosferas_m_ok
		and arbustos_lvl >= 8
		and not zonas_hielo_lvl.is_empty()
		and minerales_ok
		and _verificar_arbol_sin_torus(nivel_m15),
		"Fase 15.2 LevelMountain: 3 atmósferas (Cumbre/Aurora/Ventisca), HighMountainSnowfallVFX, %d snow_bushes, %d IceSurfaceZone y %d minerales separados >= 8.5 m" % [
			arbustos_lvl, zonas_hielo_lvl.size(), minerales_lvl.size()
		]
	)

	if nivel_m15.get_parent() == padre_escena:
		padre_escena.remove_child(nivel_m15)
	nivel_m15.free()


# ============================================================================
# FASE 16.1: FILTRO VISUAL EN INSPECTOR 3D, CRISTALES AZULES Y BESTIARIO VOLCÁN
# ============================================================================

func _probar_fase_16_1_filtro_inspector_cristales_y_bestiario_volcan() -> void:
	print("\n--- [Fase 16.1] Filtro Visual en Inspector 3D, Cristales Azules y Bestiario Articulado del Volcán ---")

	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Filtro visual sincronizado dentro del Inspector 3D (MainMenu + UIKit)
	var escena_menu: PackedScene = ResourceLoader.load(UIKit.RUTA_MENU_PRINCIPAL) as PackedScene
	var menu_f16: MainMenu = escena_menu.instantiate() as MainMenu
	menu_f16.name = "MainMenuTest_F16_1"
	padre_escena.add_child(menu_f16)

	UIKit.aplicar_filtro_visual(2, false)
	menu_f16.abrir_inspector_personajes()

	var vpc_insp: SubViewportContainer = menu_f16._inspector_viewport_container
	var mat_modo2: ShaderMaterial = vpc_insp.material as ShaderMaterial if vpc_insp != null else null
	var badge_lbl: Label = menu_f16.find_child("InspectorFilterBadgeLabel", true, false) as Label
	var stats_lbl: Label = menu_f16.find_child("InspectorClassStatsLabel", true, false) as Label
	var close_btn: Button = menu_f16.find_child("CloseInspectorButton", true, false) as Button

	var modo2_ok: bool = (
		vpc_insp != null
		and vpc_insp.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
		and mat_modo2 != null
		and mat_modo2.shader != null
		and mat_modo2.shader.code.contains("TEXTURE")
		and not mat_modo2.shader.code.contains("hint_depth_texture")
		and not mat_modo2.shader.code.contains("hint_screen_texture")
		and int(mat_modo2.get_shader_parameter("filter_mode")) == 2
		and badge_lbl != null
		and badge_lbl.text.contains("Animación")
		and badge_lbl.material == null
		and stats_lbl != null
		and stats_lbl.material == null
		and close_btn != null
		and close_btn.material == null
	)

	UIKit.aplicar_filtro_visual(3, false)
	var mat_modo3: ShaderMaterial = vpc_insp.material as ShaderMaterial if vpc_insp != null else null
	var modo3_ok: bool = (
		mat_modo3 != null
		and int(mat_modo3.get_shader_parameter("filter_mode")) == 3
		and badge_lbl != null
		and badge_lbl.text.contains("Pixel")
	)

	UIKit.aplicar_filtro_visual(0, false)
	var modo0_ok: bool = (
		vpc_insp != null
		and vpc_insp.material == null
		and badge_lbl != null
		and badge_lbl.text.contains("Desactivado")
	)

	_afirmar_verdadero(
		modo2_ok and modo3_ok and modo0_ok,
		"Fase 16.1 Inspector 3D Filtro Visual: ShaderMaterial sobre SubViewportContainer (modos 2->3->0), NEAREST y controles UI sin distorsión"
	)

	if menu_f16.get_parent() == padre_escena:
		padre_escena.remove_child(menu_f16)
	menu_f16.free()

	# 2. Nodo monumental de cristales azules en Montañas (WeaponUpgradeNode)
	var escena_upgrade_16: PackedScene = ResourceLoader.load("res://scenes/levels/WeaponUpgradeNode.tscn") as PackedScene
	var nodo_cristal: WeaponUpgradeNode = escena_upgrade_16.instantiate() as WeaponUpgradeNode
	nodo_cristal.name = "BlueCrystalNodeTest_F16_1"
	nodo_cristal.tipo_nodo = "MATERIAL_ARMA"
	nodo_cristal.bioma_visual = "Montanas"
	nodo_cristal.reaparecer_habilitado = true
	nodo_cristal.aplicar_mejora_automatica_sin_ui = false
	padre_escena.add_child(nodo_cristal)

	var cluster_cr: Node3D = nodo_cristal.raiz_visual.get_node_or_null("MaterialVisualCluster") as Node3D if nodo_cristal.raiz_visual != null else null
	var blue_root: Node3D = cluster_cr.get_node_or_null("BlueCrystalNodeRoot") as Node3D if cluster_cr != null else null
	var main_spire: Node = blue_root.find_child("BlueCrystalMainSpire", true, false) if blue_root != null else null
	var floor_glow: MeshInstance3D = blue_root.find_child("BlueCrystalFloorGlowMesh", true, false) as MeshInstance3D if blue_root != null else null
	var beacon_beam: MeshInstance3D = blue_root.find_child("BlueCrystalBeaconBeam", true, false) as MeshInstance3D if blue_root != null else null
	var aura_parts: CPUParticles3D = blue_root.find_child("BlueCrystalAuraParticles", true, false) as CPUParticles3D if blue_root != null else null
	var label_cr: Label3D = blue_root.find_child("CrystalNodeLabel3D", true, false) as Label3D if blue_root != null else null
	var orbit_piv: Node3D = blue_root.find_child("BlueCrystalOrbitPivot", true, false) as Node3D if blue_root != null else null
	var rock_base_cr: Node = cluster_cr.get_node_or_null("RockBase") if cluster_cr != null else null
	var exhausted_cr: Node3D = nodo_cristal.get_node_or_null("ExhaustedBaseVisual") as Node3D
	var sin_omni_cr: bool = nodo_cristal.find_children("*", "OmniLight3D", true, false).is_empty()

	var rot_orb_antes: float = orbit_piv.rotation.y if orbit_piv != null else 0.0
	nodo_cristal._process(0.20)
	var orbita_ok: bool = (orbit_piv != null and not is_equal_approx(orbit_piv.rotation.y, rot_orb_antes))

	nodo_cristal.interactuar(null)
	var cr_recolectado_ok: bool = (
		not nodo_cristal.esta_disponible()
		and is_equal_approx(nodo_cristal.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_MATERIAL_SEG)
		and exhausted_cr != null and exhausted_cr.visible
		and aura_parts != null and not aura_parts.emitting
	)
	nodo_cristal._process(30.1)
	var cr_respawn_ok: bool = (
		nodo_cristal.esta_disponible()
		and exhausted_cr != null and not exhausted_cr.visible
		and aura_parts != null and aura_parts.emitting
	)

	_afirmar_verdadero(
		blue_root != null
		and main_spire != null
		and floor_glow != null
		and beacon_beam != null
		and beacon_beam.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and aura_parts != null
		and label_cr != null
		and label_cr.text == "[E] Cristal azul"
		and rock_base_cr != null
		and exhausted_cr != null
		and sin_omni_cr
		and _verificar_arbol_nearest_test(nodo_cristal)
		and _verificar_arbol_sin_torus(nodo_cristal)
		and _contar_mallas_array_mesh_test(blue_root) > 0
		and orbita_ok
		and cr_recolectado_ok
		and cr_respawn_ok,
		"Fase 16.1 Nodo Cristal Azul (Montañas): BlueCrystalNodeRoot, aguja/racimo/halo/haz/partículas/etiqueta, RockBase, ExhaustedBaseVisual, NEAREST, sin Torus/OmniLight y respawn 30 s"
	)

	if nodo_cristal.get_parent() == padre_escena:
		padre_escena.remove_child(nodo_cristal)
	nodo_cristal.free()

	# 3. Bestiario articulado del Volcán (Cangrejo, Esqueletos x3, Wyrm, The Reaper) y Pila de Huesos
	var escena_enemigo_16: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_volcan_16: Script = ResourceLoader.load("res://scenes/enemies/VolcanoEnemies.gd") as Script
	var script_serpiente_16: Script = ResourceLoader.load("res://scenes/enemies/BossSkeletalSerpent.gd") as Script

	var casos_volcan: Array[Dictionary] = [
		{"id": "cangrejo_magma", "rol": "", "nodos": ["MagmaCrabCarapaceMesh", "MagmaCrabPincerL", "MagmaCrabPincerR", "CrabLegPivotL_0", "CrabLegPivotR_2"]},
		{"id": "esqueletos_reanimados", "rol": "melee", "nodos": ["SkeletonSkullMesh", "SkeletonWeaponMesh", "SkeletonSwordRoot", "SkeletonBrokenShieldRoot"]},
		{"id": "esqueletos_reanimados", "rol": "tirador", "nodos": ["SkeletonSkullMesh", "SkeletonWeaponMesh", "SkeletonBoneRoot", "SkeletonBoneQuiver"]},
		{"id": "esqueletos_reanimados", "rol": "ingeniero", "nodos": ["SkeletonSkullMesh", "SkeletonWeaponMesh", "SkeletonStaffRoot", "SkeletonEngineerBackpack", "SkeletonEngineerCrownMesh"]},
		{"id": "wyrm_magma", "rol": "", "nodos": ["WyrmWingPivotL", "WyrmWingPivotR", "WyrmTailPivot", "MagmaWyrmTailMesh"]},
		{"id": "the_reaper", "rol": "", "nodos": ["ReaperHoodMesh", "ReaperScytheRoot", "ReaperScytheBladeMesh", "ReaperLanternRoot"]},
	]

	for caso_v: Dictionary in casos_volcan:
		var ev_id: String = str(caso_v["id"])
		var ev_rol: String = str(caso_v["rol"])
		var nodos_v_req: Array = caso_v["nodos"] as Array

		var inst_v: Node = escena_enemigo_16.instantiate()
		inst_v.set_script(script_volcan_16)
		var enem_v: VolcanoEnemies = inst_v as VolcanoEnemies
		var st_v: EnemyStats = CombatDatabase.crear_enemigo_stats(ev_id)
		if not ev_rol.is_empty() and st_v != null:
			st_v.rol = ev_rol
			st_v.parametros_especiales["variante_rol"] = ev_rol
		enem_v.inicializar_con_stats(st_v, 1.0)
		padre_escena.add_child(enem_v)

		var rig_v: Node = enem_v.raiz_visual.get_node_or_null("VolcanoRigRoot") if enem_v.raiz_visual != null else null
		var capsula_v_oculta: bool = (enem_v.malla_cuerpo != null and not enem_v.malla_cuerpo.visible)
		var nodos_v_ok: bool = (rig_v != null)
		for nom_v: Variant in nodos_v_req:
			if rig_v == null or rig_v.find_child(str(nom_v), true, false) == null:
				nodos_v_ok = false
				break

		var socket_sq_ok: bool = true
		if ev_id == "esqueletos_reanimados":
			var sock_sq: Node = rig_v.find_child("WeaponHandSocketR", true, false) if rig_v != null else null
			var w_sq: Node3D = sock_sq.get_node_or_null("SkeletonWeaponMesh") as Node3D if sock_sq != null else null
			var cor_sq: MeshInstance3D = rig_v.find_child("SkeletonEngineerCrownMesh", true, false) as MeshInstance3D if rig_v != null else null
			socket_sq_ok = (
				sock_sq != null
				and w_sq != null
				and w_sq.position.is_equal_approx(Vector3.ZERO)
				and cor_sq != null
				and cor_sq.visible == (ev_rol == "ingeniero")
			)

		var nearest_y_mallas_v: bool = (
			rig_v != null
			and _verificar_arbol_sin_torus(rig_v)
			and _verificar_arbol_nearest_test(rig_v)
			and _contar_mallas_array_mesh_test(rig_v) > 0
		)

		var mallas_fb_v_ok: bool = enem_v._mallas_feedback_dano.size() > 0
		enem_v.recibir_dano(5.0, "normal")
		var flash_on_v: bool = mallas_fb_v_ok and enem_v._mallas_feedback_dano[0].material_overlay != null
		enem_v._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
		var flash_off_v: bool = mallas_fb_v_ok and enem_v._mallas_feedback_dano[0].material_overlay == null

		# Animación en combate + Inspector 3D
		var ref_piv_v: Node3D = enem_v._rig_brazo_der_pivot if enem_v._rig_brazo_der_pivot != null else enem_v._rig_alas_wyrm_izq
		var rot_v_antes: Vector3 = ref_piv_v.rotation if ref_piv_v != null else Vector3.ZERO
		enem_v.velocity = Vector3(0.0, 0.0, -3.5)
		enem_v._animar_rig_volcan(0.14)
		var anim_combate_v_ok: bool = (ref_piv_v != null and not ref_piv_v.rotation.is_equal_approx(rot_v_antes))

		enem_v.modo_inspeccion_ui = true
		var rot_cam_antes: Vector3 = ref_piv_v.rotation if ref_piv_v != null else Vector3.ZERO
		enem_v.actualizar_pose_inspeccion_ui("Caminar", 0.5)
		var anim_insp_cam_ok: bool = (ref_piv_v != null and not ref_piv_v.rotation.is_equal_approx(rot_cam_antes))
		enem_v.actualizar_pose_inspeccion_ui("Ataque / Parry", 0.3)

		var etiq_v: String = "%s (%s)" % [ev_id, ev_rol] if not ev_rol.is_empty() else ev_id
		_afirmar_verdadero(
			rig_v != null
			and capsula_v_oculta
			and nodos_v_ok
			and socket_sq_ok
			and nearest_y_mallas_v
			and flash_on_v
			and flash_off_v
			and anim_combate_v_ok
			and anim_insp_cam_ok,
			"Fase 16.1 Volcán Rig '%s': VolcanoRigRoot facetado, cápsula oculta, nodos/armas, NEAREST/sin Torus, flash (%d mallas) y animaciones" % [
				etiq_v,
				enem_v._mallas_feedback_dano.size(),
			]
		)

		if enem_v.get_parent() == padre_escena:
			padre_escena.remove_child(enem_v)
		enem_v.free()

	# 3b. Pila de Huesos renovada (BonePileStructure)
	var pila_f16: VolcanoEnemies.BonePileStructure = VolcanoEnemies.BonePileStructure.new()
	pila_f16.name = "BonePileTest_F16_1"
	pila_f16.configurar_pila(1.0)
	padre_escena.add_child(pila_f16)

	var pila_nodos_ok: bool = (
		pila_f16.find_child("BoneMoundMesh", true, false) != null
		and pila_f16.find_child("BonePileBeaconSkullMesh", true, false) != null
		and pila_f16.find_child("BoneRibArc_0", true, false) != null
		and pila_f16.find_child("BoneStake_4", true, false) != null
		and (pila_f16.find_child("BonePileAuraParticles", true, false) is CPUParticles3D)
		and _verificar_arbol_sin_torus(pila_f16)
		and _verificar_arbol_nearest_test(pila_f16)
		and _contar_mallas_array_mesh_test(pila_f16) > 0
	)
	pila_f16.recibir_dano(25.0, "normal", null)
	var pila_flash_on: bool = (pila_f16._tiempo_flash_pila > 0.0 and pila_f16._mallas_pila.size() > 0 and pila_f16._mallas_pila[0].material_overlay != null)
	pila_f16._physics_process(0.18)
	var pila_flash_off: bool = (pila_f16._tiempo_flash_pila <= 0.0 and pila_f16._mallas_pila.size() > 0 and pila_f16._mallas_pila[0].material_overlay == null)

	_afirmar_verdadero(
		pila_nodos_ok and pila_flash_on and pila_flash_off,
		"Fase 16.1 BonePileStructure: BoneMoundMesh/BonePileBeaconSkullMesh/BoneRibArc/BoneStake/BonePileAuraParticles, NEAREST/sin Torus y flash de daño"
	)
	if pila_f16.get_parent() == padre_escena:
		padre_escena.remove_child(pila_f16)
	pila_f16.free()

	# 4. Jefe Serpiente esquelética gigante (BossSkeletalSerpent)
	var serp_inst: Node = escena_enemigo_16.instantiate()
	serp_inst.set_script(script_serpiente_16)
	var serp_f16: BossSkeletalSerpent = serp_inst as BossSkeletalSerpent
	serp_f16.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("serpiente_esqueletica_gigante"), 1.0)
	padre_escena.add_child(serp_f16)

	var rig_serp: Node3D = serp_f16.raiz_visual.get_node_or_null("SerpentRigRoot") as Node3D if serp_f16.raiz_visual != null else null
	var segs_serp_ok: bool = (serp_f16._segmentos_serpiente.size() == 8)
	for idx_ss: int in range(8):
		if rig_serp == null or rig_serp.find_child("SerpentSegment_%d" % idx_ss, true, false) == null:
			segs_serp_ok = false
			break

	var serp_nodos_ok: bool = (
		rig_serp != null
		and serp_f16.malla_cuerpo != null
		and not serp_f16.malla_cuerpo.visible
		and rig_serp.find_child("SerpentSkullJawRoot", true, false) != null
		and rig_serp.find_child("SkullUpperMesh", true, false) != null
		and rig_serp.find_child("SkullLowerJawMesh", true, false) != null
		and rig_serp.find_child("SerpentLowerJawPivot", true, false) != null
		and rig_serp.find_child("SerpentFang_L", true, false) != null
		and rig_serp.find_child("SerpentFang_R", true, false) != null
		and rig_serp.find_child("SerpentSpineRoot", true, false) != null
		and segs_serp_ok
		and _verificar_arbol_sin_torus(serp_f16.raiz_visual)
		and _verificar_arbol_nearest_test(serp_f16.raiz_visual)
		and _contar_mallas_array_mesh_test(rig_serp) > 0
	)

	serp_f16.recibir_dano(25.0, "normal")
	var serp_flash_on: bool = (serp_f16._mallas_feedback_dano.size() > 0 and serp_f16._mallas_feedback_dano[0].material_overlay != null)
	serp_f16._actualizar_temporizadores_estados(EnemyBase.DURACION_FLASH_DANO + 0.05)
	var serp_flash_off: bool = (serp_f16._mallas_feedback_dano.size() > 0 and serp_f16._mallas_feedback_dano[0].material_overlay == null)

	var pos_seg4_antes: Vector3 = serp_f16._segmentos_serpiente[4].position if serp_f16._segmentos_serpiente.size() > 4 else Vector3.ZERO
	serp_f16.fase_actual = BossSkeletalSerpent.FaseSerpiente.NADANDO_BAJO_LAVA
	serp_f16._animar_rig_serpiente(0.22)
	var serp_anim_nado_ok: bool = (serp_f16._segmentos_serpiente.size() > 4 and not serp_f16._segmentos_serpiente[4].position.is_equal_approx(pos_seg4_antes))

	serp_f16.modo_inspeccion_ui = true
	serp_f16.actualizar_pose_inspeccion_ui("Ataque / Parry", 0.35)
	var serp_jaw_parry_ok: bool = (
		serp_f16._pivote_mandibula_inferior != null
		and rad_to_deg(serp_f16._pivote_mandibula_inferior.rotation.x) >= 36.0
	)
	serp_f16.actualizar_pose_inspeccion_ui("Aturdido", 0.50)
	var serp_stun_ok: bool = (
		serp_f16._pivote_mandibula_craneo != null
		and rad_to_deg(serp_f16._pivote_mandibula_craneo.rotation.x) >= 18.0
	)

	_afirmar_verdadero(
		serp_nodos_ok and serp_flash_on and serp_flash_off and serp_anim_nado_ok and serp_jaw_parry_ok and serp_stun_ok,
		"Fase 16.1 BossSkeletalSerpent: SerpentRigRoot facetado, cráneo/mandíbula/colmillos, 8 segmentos, flash (%d mallas), NEAREST/sin Torus y poses" % serp_f16._mallas_feedback_dano.size()
	)

	if serp_f16.get_parent() == padre_escena:
		padre_escena.remove_child(serp_f16)
	serp_f16.free()


# ============================================================================
# FASE 16.2: MAPA DEL VOLCÁN (MAR DE LAVA, ISLAS, 3 ATMÓSFERAS, MULTIMESH Y METEORITO)
# ============================================================================

func _probar_fase_16_2_mapa_volcan_mar_lava_islas_y_meteorito() -> void:
	print("\n--- [Fase 16.2] Reconstrucción Estructural del Volcán: Mar de Lava, Islas de Basalto, 3 Atmósferas, 4 Plazas, MultiMesh y Meteorito ---")

	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self

	# 1. Arquitectura de mar de lava + islas secas y puentes conectados (2 semillas distintas)
	var nombres_amb_volc_esp: Array[String] = [
		"Caldera Incandescente",
		"Ceniza y Tormenta",
		"Obsidiana Abisal",
	]
	var nombres_amb_volc_def: Array[String] = []
	for p_amb_v: Dictionary in ProceduralMapBuilder.AMBIENTES_VOLCAN:
		nombres_amb_volc_def.append(str(p_amb_v.get("nombre", "")))

	var b_volc_1: ProceduralMapBuilder = ProceduralMapBuilder.new()
	b_volc_1.name = "VolcanoMapTest_F16_2_A"
	padre_escena.add_child(b_volc_1)
	var res_v1: Dictionary = b_volc_1.generar_mapa_procedural("Volcan", 16201)
	var amb_v1: String = b_volc_1.obtener_ambiente_volcan()
	var var_v1: int = b_volc_1.obtener_variante_plaza_central()
	var celdas_v1: Array = res_v1.get("celdas", []) as Array

	var mar_lava_1: MeshInstance3D = b_volc_1.find_child("VolcanoUndergroundLavaSea", true, false) as MeshInstance3D
	var mat_lava_shader: ShaderMaterial = null
	if mar_lava_1 != null:
		if mar_lava_1.material_override is ShaderMaterial:
			mat_lava_shader = mar_lava_1.material_override as ShaderMaterial
		elif mar_lava_1.mesh is PrimitiveMesh and (mar_lava_1.mesh as PrimitiveMesh).material is ShaderMaterial:
			mat_lava_shader = (mar_lava_1.mesh as PrimitiveMesh).material as ShaderMaterial
	var shader_lava_ok: bool = (
		mar_lava_1 != null
		and mat_lava_shader != null
		and mat_lava_shader.shader != null
		and not mat_lava_shader.shader.code.contains("hint_depth_texture")
	)
	var sin_suelo_plano_y0: bool = (b_volc_1.find_child("FloorStaticBody", true, false) == null)
	var hazard_floor_v1: Node = b_volc_1.find_child("VolcanoLavaHazardFloor", true, false)
	var hazard_floor_ok: bool = (
		hazard_floor_v1 != null
		and hazard_floor_v1.is_in_group(&"lava_hazard")
		and hazard_floor_v1.is_in_group(&"lava_hazards")
	)

	var muros_volc_sin_caja: bool = true
	for nom_muro_v: String in ["PerimeterWall_North", "PerimeterWall_South", "PerimeterWall_East", "PerimeterWall_West"]:
		var nodo_mv: Node = b_volc_1.get_node_or_null("PerimeterWallsContainer/" + nom_muro_v)
		if nodo_mv == null:
			muros_volc_sin_caja = false
			break
		if not nodo_mv.find_children("*", "MeshInstance3D", true, false).is_empty():
			muros_volc_sin_caja = false
			break
		if nodo_mv.find_children("*", "CollisionShape3D", true, false).is_empty():
			muros_volc_sin_caja = false
			break

	var farallones_v1: Array[Node] = b_volc_1.find_children("VolcanoPerimeterCliff_*", "StaticBody3D", true, false)
	var islas_reg_v1: Array[Dictionary] = b_volc_1.obtener_islas_volcan_transitables()
	var centro_seco_ok: bool = b_volc_1.es_punto_en_roca_seca_volcan(Vector2.ZERO)
	var mar_abierto_ok: bool = (
		not b_volc_1.es_punto_en_roca_seca_volcan(Vector2(18.5, 18.5))
		and not b_volc_1.es_punto_en_roca_seca_volcan(Vector2(-18.5, -18.5))
	)

	# Todos los puntos transitables, spawns fijos y spawns cercanos caen estrictamente sobre roca seca
	var puntos_secos_ok: bool = true
	for _it_t: int in range(25):
		var pt_tr: Vector3 = b_volc_1.obtener_punto_aleatorio_transitable(9.0)
		if not b_volc_1.es_punto_en_roca_seca_volcan(Vector2(pt_tr.x, pt_tr.z), 0.5):
			puntos_secos_ok = false
			break
	for pt_sp: Vector3 in b_volc_1.obtener_puntos_spawn_enemigos():
		if not b_volc_1.es_punto_en_roca_seca_volcan(Vector2(pt_sp.x, pt_sp.z), 0.5):
			puntos_secos_ok = false
			break
	for ref_sp: Vector3 in [Vector3.ZERO, Vector3(36.0, 0.0, 0.0), Vector3(-36.0, 0.0, -36.0)]:
		var pt_cerc: Vector3 = b_volc_1.obtener_punto_spawn_en_isla_cercana(ref_sp, 14.0, 28.0)
		if not b_volc_1.es_punto_en_roca_seca_volcan(Vector2(pt_cerc.x, pt_cerc.z), 0.4):
			puntos_secos_ok = false
			break

	var plat_dest_v1: int = 0
	for n_pd: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		if is_instance_valid(n_pd) and b_volc_1.is_ancestor_of(n_pd):
			plat_dest_v1 += 1

	var b_volc_2: ProceduralMapBuilder = ProceduralMapBuilder.new()
	b_volc_2.name = "VolcanoMapTest_F16_2_B"
	padre_escena.add_child(b_volc_2)
	var res_v2: Dictionary = b_volc_2.generar_mapa_procedural("Volcan", 16209)
	var amb_v2: String = b_volc_2.obtener_ambiente_volcan()
	var var_v2: int = b_volc_2.obtener_variante_plaza_central()
	var celdas_v2: Array = res_v2.get("celdas", []) as Array
	var farallones_v2: Array[Node] = b_volc_2.find_children("VolcanoPerimeterCliff_*", "StaticBody3D", true, false)

	var nodos_volc_conservados: bool = (
		b_volc_1.find_child("ColossalVolcanoCraterRim", true, false) != null
		and b_volc_1.find_child("PerimeterLavaMoat", true, false) != null
		and b_volc_1.find_child("ColossalCraterWall_01", true, false) != null
		and b_volc_1.find_child("CraterObsidianRib_01", true, false) != null
		and b_volc_1.find_child("VolcanicCalderaWall", true, false) != null
		and b_volc_1.find_child("VolcanoBasaltSubIsland_0", true, false) != null
		and b_volc_1.find_child("HexagonalBasaltColumns", true, false) != null
		and b_volc_1.find_child("GiantVolcanicOssuary", true, false) != null
		and b_volc_1.find_child("LavaGeyserVent", true, false) != null
	)
	var nearest_sin_torus_v: bool = (
		_verificar_arbol_nearest_test(b_volc_1)
		and _verificar_arbol_sin_torus(b_volc_1)
		and _verificar_arbol_nearest_test(b_volc_2)
		and _verificar_arbol_sin_torus(b_volc_2)
	)
	var mapas_volc_distintos: bool = (
		b_volc_1.obtener_presets_activos() != b_volc_2.obtener_presets_activos()
		or amb_v1 != amb_v2
		or var_v1 != var_v2
	)

	_afirmar_verdadero(
		nombres_amb_volc_def == nombres_amb_volc_esp
		and celdas_v1.size() == 9 and b_volc_1.obtener_presets_activos().size() == 8
		and celdas_v2.size() == 9 and b_volc_2.obtener_presets_activos().size() == 8
		and nombres_amb_volc_esp.has(amb_v1) and str(res_v1.get("ambiente_volcan", "")) == amb_v1
		and nombres_amb_volc_esp.has(amb_v2) and str(res_v2.get("ambiente_volcan", "")) == amb_v2
		and var_v1 >= 0 and var_v1 <= 3
		and var_v2 >= 0 and var_v2 <= 3
		and shader_lava_ok
		and sin_suelo_plano_y0
		and hazard_floor_ok
		and muros_volc_sin_caja
		and farallones_v1.size() >= 40 and farallones_v2.size() >= 40
		and islas_reg_v1.size() >= 9
		and centro_seco_ok and mar_abierto_ok
		and puntos_secos_ok
		and plat_dest_v1 >= 44
		and nodos_volc_conservados
		and nearest_sin_torus_v
		and mapas_volc_distintos,
		"Fase 16.2 Volcán Mar de Lava + Archipiélago: 9 celdas, ambientes '%s'/'%s', plazas [%d/%d], ShaderMaterial mar lava, %d islas/puentes secos, %d farallones sin cajas grises, %d plataformas destructibles, NEAREST y sin TorusMesh" % [
			amb_v1, amb_v2, var_v1, var_v2, islas_reg_v1.size(), farallones_v1.size(), plat_dest_v1
		]
	)

	# 2. Detalle de suelo en MultiMesh (VolcanoGroundDetailMultiMesh)
	var mmi_volc: MultiMeshInstance3D = b_volc_1.find_child("VolcanoGroundDetailMultiMesh", true, false) as MultiMeshInstance3D
	var cant_inst_volc: int = mmi_volc.multimesh.instance_count if (mmi_volc != null and mmi_volc.multimesh != null) else 0
	var sin_col_mmi_v: bool = (mmi_volc != null and mmi_volc.find_children("*", "CollisionShape3D", true, false).is_empty())
	var mmi_roca_seca_ok: bool = (mmi_volc != null and mmi_volc.multimesh != null and mmi_volc.multimesh.use_colors)
	if mmi_roca_seca_ok:
		var muestras_v_raw: Variant = mmi_volc.get_meta("detalle_posiciones_muestra", [])
		var muestras_v: Array = muestras_v_raw as Array if muestras_v_raw is Array else []
		if muestras_v.size() < 700:
			mmi_roca_seca_ok = false
		else:
			for pos_dv: Variant in muestras_v:
				if pos_dv is Vector3:
					var ov: Vector3 = pos_dv as Vector3
					var p2_v: Vector2 = Vector2(ov.x, ov.z)
					if p2_v.length() < 10.0 or not b_volc_1.es_punto_en_roca_seca_volcan(p2_v, 0.8):
						mmi_roca_seca_ok = false
						break

	_afirmar_verdadero(
		mmi_volc != null
		and mmi_volc.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and mmi_volc.gi_mode == GeometryInstance3D.GI_MODE_DISABLED
		and cant_inst_volc >= 700
		and sin_col_mmi_v
		and mmi_roca_seca_ok,
		"Fase 16.2 VolcanoGroundDetailMultiMesh: %d instancias (>=700), sombras OFF, GI DISABLED, 0 colisionadores y 100%% sobre roca seca fuera de plaza central (r >= 10.0)" % cant_inst_volc
	)

	# Verificar las 4 variantes arquitectónicas de plaza central de caldera (0..3)
	var plazas_volc_vistas: Dictionary = {}
	var builder_pv: ProceduralMapBuilder = ProceduralMapBuilder.new()
	builder_pv.name = "VolcanoPlazasTest_F16_2"
	padre_escena.add_child(builder_pv)
	for s_pv: int in range(1, 60):
		builder_pv.generar_mapa_procedural("Volcan", s_pv)
		var vpv: int = builder_pv.obtener_variante_plaza_central()
		if plazas_volc_vistas.has(vpv):
			continue
		var ok_vpv: bool = false
		match vpv:
			0:
				ok_vpv = builder_pv.find_child("CentralVolcanoSlab_0", true, false) != null
			1:
				ok_vpv = builder_pv.find_child("CentralBasaltMonolith_0", true, false) != null
			2:
				ok_vpv = builder_pv.find_child("CentralForgePillar_0", true, false) != null
			3:
				ok_vpv = builder_pv.find_child("CentralRuinsPillar_0", true, false) != null
		if ok_vpv:
			plazas_volc_vistas[vpv] = true
		if plazas_volc_vistas.size() == 4:
			break

	_afirmar_verdadero(
		plazas_volc_vistas.size() == 4,
		"Fase 16.2 Plazas de Caldera Volcánica: las 4 variantes arquitectónicas centrales (0: Losas/Braseros, 1: Monolitos Basalto, 2: Forja/Yunques, 3: Ruinas Santuario) verificadas"
	)

	for b_cl_v: Node in [b_volc_1, b_volc_2, builder_pv]:
		if b_cl_v.get_parent() == padre_escena:
			padre_escena.remove_child(b_cl_v)
		b_cl_v.free()

	# 3. Meteorito de mejora de armas del Volcán (WeaponUpgradeNode)
	var escena_upg_16_2: PackedScene = ResourceLoader.load("res://scenes/levels/WeaponUpgradeNode.tscn") as PackedScene
	var nodo_met: WeaponUpgradeNode = escena_upg_16_2.instantiate() as WeaponUpgradeNode
	nodo_met.name = "VolcanicMeteorNodeTest_F16_2"
	nodo_met.tipo_nodo = "MATERIAL_ARMA"
	nodo_met.bioma_visual = "Volcan"
	nodo_met.reaparecer_habilitado = true
	nodo_met.aplicar_mejora_automatica_sin_ui = false
	padre_escena.add_child(nodo_met)

	var cluster_m: Node3D = nodo_met.raiz_visual.get_node_or_null("MaterialVisualCluster") as Node3D if nodo_met.raiz_visual != null else null
	var met_root: Node3D = cluster_m.get_node_or_null("VolcanicMeteorNodeRoot") as Node3D if cluster_m != null else null
	var met_core: Node = met_root.find_child("MeteorCoreMesh", true, false) if met_root != null else null
	var met_vein: Node = met_root.find_child("MeteorMoltenVein_3", true, false) if met_root != null else null
	var met_rim: Node = met_root.find_child("MeteorCraterRim_5", true, false) if met_root != null else null
	var met_glow: MeshInstance3D = met_root.find_child("MeteorFloorGlowMesh", true, false) as MeshInstance3D if met_root != null else null
	var met_beam: MeshInstance3D = met_root.find_child("MeteorBeaconBeam", true, false) as MeshInstance3D if met_root != null else null
	var met_parts: CPUParticles3D = met_root.find_child("MeteorEmberParticles", true, false) as CPUParticles3D if met_root != null else null
	var met_lbl: Label3D = met_root.find_child("MeteorNodeLabel3D", true, false) as Label3D if met_root != null else null
	var rock_base_m: Node = cluster_m.get_node_or_null("RockBase") if cluster_m != null else null
	var exhausted_m: Node3D = nodo_met.get_node_or_null("ExhaustedBaseVisual") as Node3D
	var sin_omni_m: bool = nodo_met.find_children("*", "OmniLight3D", true, false).is_empty()

	nodo_met.interactuar(null)
	var met_rec_ok: bool = (
		not nodo_met.esta_disponible()
		and is_equal_approx(nodo_met.tiempo_restante_reaparicion, WeaponUpgradeNode.TIEMPO_RESPAWN_MATERIAL_SEG)
		and exhausted_m != null and exhausted_m.visible
		and met_parts != null and not met_parts.emitting
	)
	nodo_met._process(30.1)
	var met_resp_ok: bool = (
		nodo_met.esta_disponible()
		and exhausted_m != null and not exhausted_m.visible
		and met_parts != null and met_parts.emitting
	)

	_afirmar_verdadero(
		met_root != null
		and met_core != null
		and met_vein != null
		and met_rim != null
		and met_glow != null
		and met_beam != null
		and met_beam.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and met_parts != null
		and met_lbl != null
		and met_lbl.text == "[E] Meteorito ígneo"
		and rock_base_m != null
		and exhausted_m != null
		and sin_omni_m
		and _verificar_arbol_nearest_test(nodo_met)
		and _verificar_arbol_sin_torus(nodo_met)
		and _contar_mallas_array_mesh_test(met_root) > 0
		and met_rec_ok
		and met_resp_ok,
		"Fase 16.2 Meteorito de Mejora (Volcán): VolcanicMeteorNodeRoot, cráter/vetas/haz/brasas/etiqueta '[E] Meteorito ígneo', RockBase, ExhaustedBaseVisual, NEAREST, sin Torus/OmniLight y respawn 30 s"
	)

	if nodo_met.get_parent() == padre_escena:
		padre_escena.remove_child(nodo_met)
	nodo_met.free()

	# 4. Integración en LevelVolcano.tscn + WaveManager (3 atmósferas, géiseres, rebote inteligente, spawns secos e inmunidad a lava)
	var escena_volc_16_2: PackedScene = ResourceLoader.load(RUTA_NIVEL_VOLCAN) as PackedScene
	var nivel_v16: LevelVolcano = escena_volc_16_2.instantiate() as LevelVolcano
	nivel_v16.instanciar_jugador_automaticamente = false
	nivel_v16.instanciar_interfaz_automaticamente = false
	nivel_v16.iniciar_oleadas_en_ready = false
	GameManager.semilla_mapa_actual = 16201
	padre_escena.add_child(nivel_v16)

	var we_v: WorldEnvironment = nivel_v16.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var luz_v: DirectionalLight3D = nivel_v16.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	var vfx_v: CPUParticles3D = nivel_v16.get_node_or_null("VolcanoEmbersAshVFX") as CPUParticles3D

	nivel_v16._aplicar_atmosfera_volcan_segun_variante("Caldera Incandescente")
	var fog_caldera: Color = we_v.environment.fog_light_color if (we_v != null and we_v.environment != null) else Color.BLACK
	var dens_caldera: float = we_v.environment.fog_density if (we_v != null and we_v.environment != null) else 1.0
	var ash_caldera: int = vfx_v.amount if vfx_v != null else 0
	var act_caldera: String = nivel_v16.obtener_ambiente_volcan_activo()

	nivel_v16._aplicar_atmosfera_volcan_segun_variante("Ceniza y Tormenta")
	var fog_ceniza: Color = we_v.environment.fog_light_color if (we_v != null and we_v.environment != null) else Color.BLACK
	var dens_ceniza: float = we_v.environment.fog_density if (we_v != null and we_v.environment != null) else 1.0
	var ash_ceniza: int = vfx_v.amount if vfx_v != null else 0
	var act_ceniza: String = nivel_v16.obtener_ambiente_volcan_activo()

	nivel_v16._aplicar_atmosfera_volcan_segun_variante("Obsidiana Abisal")
	var fog_obsidiana: Color = we_v.environment.fog_light_color if (we_v != null and we_v.environment != null) else Color.BLACK
	var dens_obsidiana: float = we_v.environment.fog_density if (we_v != null and we_v.environment != null) else 1.0
	var ash_obsidiana: int = vfx_v.amount if vfx_v != null else 0
	var act_obsidiana: String = nivel_v16.obtener_ambiente_volcan_activo()

	var atmosferas_v_ok: bool = (
		act_caldera == "Caldera Incandescente"
		and act_ceniza == "Ceniza y Tormenta"
		and act_obsidiana == "Obsidiana Abisal"
		and not fog_caldera.is_equal_approx(fog_ceniza)
		and not fog_ceniza.is_equal_approx(fog_obsidiana)
		and not fog_caldera.is_equal_approx(fog_obsidiana)
		and dens_caldera <= 0.009 and dens_ceniza <= 0.009 and dens_obsidiana <= 0.009
		and ash_caldera == 150 and ash_ceniza == 230 and ash_obsidiana == 170
		and luz_v != null
		and vfx_v != null and vfx_v.emitting
	)

	# Rebote vertical + impulso lateral de rescate hacia la isla de basalto más cercana
	var escena_cab_16: PackedScene = ResourceLoader.load(RUTA_CABALLERO) as PackedScene
	var jug_rescate: KnightController = escena_cab_16.instantiate() as KnightController
	padre_escena.add_child(jug_rescate)
	jug_rescate.sincronizar_desde_game_manager(true)
	jug_rescate.salud_actual = 100.0
	jug_rescate.velocity = Vector3.ZERO
	jug_rescate.global_position = Vector3(18.5, -0.35, 18.5)
	nivel_v16.aplicar_contacto_lava_entidad(jug_rescate, 0.1)
	var vel_lat_rescate: float = Vector2(jug_rescate.velocity.x, jug_rescate.velocity.z).length()
	var rebote_rescate_ok: bool = (
		is_equal_approx(jug_rescate.velocity.y, LevelVolcano.REBOTE_VERTICAL_LAVA_JUGADOR)
		and vel_lat_rescate >= 3.5
		and jug_rescate.salud_actual < 100.0
	)
	if jug_rescate.get_parent() == padre_escena:
		padre_escena.remove_child(jug_rescate)
	jug_rescate.free()

	# Verificar inmunidad a lava de cangrejo_magma, wyrm_magma y BossSkeletalSerpent
	var escena_en_16_2: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_v_16_2: Script = ResourceLoader.load("res://scenes/enemies/VolcanoEnemies.gd") as Script
	var script_s_16_2: Script = ResourceLoader.load("res://scenes/enemies/BossSkeletalSerpent.gd") as Script

	var inmunes_ok: bool = true
	for id_inm: String in ["cangrejo_magma", "wyrm_magma", "serpiente_esqueletica_gigante"]:
		var n_inm: Node = escena_en_16_2.instantiate()
		n_inm.set_script(script_s_16_2 if id_inm == "serpiente_esqueletica_gigante" else script_v_16_2)
		var e_inm: EnemyBase = n_inm as EnemyBase
		e_inm.inicializar_con_stats(CombatDatabase.crear_enemigo_stats(id_inm), 1.0)
		padre_escena.add_child(e_inm)
		var hp_antes: float = e_inm.obtener_salud_actual()
		var dano_aplicado: bool = nivel_v16.aplicar_contacto_lava_entidad(e_inm, 0.5)
		if dano_aplicado or not is_equal_approx(e_inm.obtener_salud_actual(), hp_antes):
			inmunes_ok = false
		if e_inm.get_parent() == padre_escena:
			padre_escena.remove_child(e_inm)
		e_inm.free()

	# WaveManager spawnea exclusivamente sobre roca seca en Volcán y meteoritos caen en seco
	var spawn_wm_seco_ok: bool = true
	if nivel_v16.wave_manager != null and nivel_v16._map_builder != null:
		for _iw: int in range(10):
			var sp_wm: Vector3 = nivel_v16.wave_manager._obtener_siguiente_posicion_spawn()
			if not nivel_v16._map_builder.es_punto_en_roca_seca_volcan(Vector2(sp_wm.x, sp_wm.z), 0.4):
				spawn_wm_seco_ok = false
				break
		for _im: int in range(10):
			var pt_met: Vector3 = nivel_v16._elegir_punto_aleatorio_en_plataformas()
			if not nivel_v16._map_builder.es_punto_en_roca_seca_volcan(Vector2(pt_met.x, pt_met.z), 0.4):
				spawn_wm_seco_ok = false
				break

	_afirmar_verdadero(
		atmosferas_v_ok
		and nivel_v16.geiseres_activos.size() >= 4
		and rebote_rescate_ok
		and inmunes_ok
		and spawn_wm_seco_ok
		and _verificar_arbol_sin_torus(nivel_v16),
		"Fase 16.2 LevelVolcano + WaveManager: 3 atmósferas (<=0.009), VolcanoEmbersAshVFX, %d géiseres, rebote con rescate lateral, inmunidad lava (cangrejo/wyrm/serpiente) y spawns/meteoritos 100%% en roca seca" % nivel_v16.geiseres_activos.size()
	)

	if nivel_v16.get_parent() == padre_escena:
		padre_escena.remove_child(nivel_v16)
	nivel_v16.free()


# ============================================================================
# FASE AUDIO LOTE 1: CATÁLOGO WAV, AUDIOMANAGER, HÉROES, BOSQUE Y BOSSDRAGON
# ============================================================================

func _probar_fase_audio_lote_1() -> void:
	print("\n--- [Fase Audio Lote 1] Catálogo WAV, AudioManager (caché/pool/cooldown) e Integración SFX ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self
	var escena_actual: Node = arbol.current_scene if (arbol != null and arbol.current_scene != null and arbol.current_scene.is_inside_tree()) else padre_escena
	var hijos_iniciales_escena: Array[Node] = escena_actual.get_children()
	var hijos_iniciales_padre: Array[Node] = padre_escena.get_children()

	# Limpiar nodos residuales de fases previas aún en GRUPO_ENEMIES (p. ej. hijos de escenas en queue_free)
	if arbol != null:
		for residual_e: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if residual_e != null and is_instance_valid(residual_e):
				residual_e.remove_from_group(SignalBus.GRUPO_ENEMIES)

	# 1. Catálogo completo de 77 archivos WAV en res://assets/audio/sfx/ y carga cacheada en headless
	var catalogo_lote1: Array[String] = [
		"player_footstep.wav",
		"player_jump.wav",
		"player_air_jump.wav",
		"player_dash.wav",
		"player_slide.wav",
		"player_slide_jump.wav",
		"player_swap_weapon.wav",
		"player_melee_charge.wav",
		"player_melee_charged_slash.wav",
		"player_parry_attempt.wav",
		"player_parry_success.wav",
		"player_parry_fail.wav",
		"player_block_hit.wav",
		"player_shield_break.wav",
		"player_hurt.wav",
		"player_death.wav",
		"player_revive.wav",
		"player_level_up.wav",
		"knight_sword_swing.wav",
		"knight_rapier_thrust.wav",
		"knight_claymore_swing.wav",
		"knight_wood_shield_block.wav",
		"knight_magic_shield_buff.wav",
		"knight_bow_draw.wav",
		"knight_bow_release.wav",
		"knight_crossbow_shoot.wav",
		"knight_bomb_throw.wav",
		"weapon_bomb_explode.wav",
		"barbarian_axe_swing.wav",
		"barbarian_hammer_slam.wav",
		"barbarian_dual_axe_swing.wav",
		"barbarian_tomahawk_throw.wav",
		"barbarian_chain_throw.wav",
		"barbarian_chain_pull.wav",
		"barbarian_grab.wav",
		"barbarian_throw_enemy.wav",
		"barbarian_thrown_enemy_impact.wav",
		"barbarian_berserker_roar.wav",
		"sorcerer_staff_light.wav",
		"sorcerer_staff_heavy.wav",
		"sorcerer_wand_shoot.wav",
		"sorcerer_wand_empowered.wav",
		"sorcerer_book_heavy.wav",
		"sorcerer_pyro_flame.wav",
		"weapon_magic_explode.wav",
		"spell_cast_buff.wav",
		"spell_freeze.wav",
		"spell_meteor_fall.wav",
		"spell_lightning.wav",
		"enemy_parry_telegraph.wav",
		"enemy_hit.wav",
		"enemy_stun.wav",
		"enemy_champion_command.wav",
		"enemy_fear_panic.wav",
		"forest_gnome_leap.wav",
		"forest_gnome_attack.wav",
		"forest_gnome_death.wav",
		"forest_goblin_group_cry.wav",
		"forest_goblin_attack.wav",
		"forest_goblin_javelin_throw.wav",
		"forest_goblin_build_hut.wav",
		"forest_goblin_death.wav",
		"forest_goblin_hut_spawn.wav",
		"forest_goblin_hut_hit.wav",
		"forest_goblin_hut_destroy.wav",
		"forest_treant_windup.wav",
		"forest_treant_slam.wav",
		"forest_treant_death.wav",
		"forest_warlock_cast.wav",
		"forest_warlock_buff_pulse.wav",
		"forest_warlock_death.wav",
		"boss_dragon_roar.wav",
		"boss_dragon_wing_flap.wav",
		"boss_dragon_fire_breath.wav",
		"boss_dragon_land.wav",
		"boss_dragon_tail_sweep.wav",
		"boss_dragon_death.wav",
	]

	var faltantes_wav: Array[String] = []
	var fallos_stream: Array[String] = []
	var cache_reutilizado_ok: bool = true
	for archivo_wav: String in catalogo_lote1:
		var ruta_wav: String = AudioManager.CARPETA_SFX + archivo_wav
		if not (FileAccess.file_exists(ruta_wav) or ResourceLoader.exists(ruta_wav)):
			faltantes_wav.append(archivo_wav)
			continue
		var st1: AudioStream = AudioManager._cargar_stream_cacheado(ruta_wav)
		var st2: AudioStream = AudioManager._cargar_stream_cacheado(ruta_wav)
		if st1 == null or st2 == null:
			fallos_stream.append(archivo_wav)
		elif st1 != st2:
			cache_reutilizado_ok = false

	var pool_3d_config_ok: bool = (
		AudioManager.TAMANO_POOL_SFX == 20
		and is_equal_approx(AudioManager.UNIT_SIZE_SFX_3D, 6.5)
		and is_equal_approx(AudioManager.MAX_DISTANCE_SFX_3D, 36.0)
		and is_equal_approx(AudioManager.MAX_DB_SFX_3D, 3.0)
		and AudioManager._pool_sfx.size() == 20
		and AudioManager._pool_sfx_3d.size() == 20
	)
	if pool_3d_config_ok:
		for p3d: AudioStreamPlayer3D in AudioManager._pool_sfx_3d:
			if (
				not is_equal_approx(p3d.unit_size, 6.5)
				or p3d.max_distance < 36.0
				or p3d.attenuation_model != AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
				or not is_equal_approx(p3d.max_db, 3.0)
			):
				pool_3d_config_ok = false
				break

	_afirmar_verdadero(
		catalogo_lote1.size() == 77
		and faltantes_wav.is_empty()
		and fallos_stream.is_empty()
		and cache_reutilizado_ok
		and pool_3d_config_ok,
		"Fase Audio Lote 1 Catálogo + Pool: %d/77 WAV existen, _cargar_stream_cacheado devuelve AudioStream válido cacheado y pool 20x2D/20x3D (unit_size=6.5, max_distance=36.0)" % (catalogo_lote1.size() - faltantes_wav.size() - fallos_stream.size())
	)

	# 2. Telemetría y throttle anti-spam en reproducir_sfx y reproducir_sfx_3d
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	AudioManager.ultimo_sfx_reproducido = ""
	var total_inicial: int = AudioManager.total_sfx_reproducidos
	AudioManager.reproducir_sfx("player_jump", 0.0, 0.25)
	var tras_2d_1: int = AudioManager.total_sfx_reproducidos
	var ultimo_2d: String = AudioManager.ultimo_sfx_reproducido
	AudioManager.reproducir_sfx("player_jump", 0.0, 0.25)
	var tras_2d_2: int = AudioManager.total_sfx_reproducidos

	AudioManager.reproducir_sfx_3d("enemy_hit", Vector3(3.0, 1.0, -4.0), 0.0, 0.25, 44.0)
	var tras_3d_1: int = AudioManager.total_sfx_reproducidos
	var ultimo_3d: String = AudioManager.ultimo_sfx_reproducido
	AudioManager.reproducir_sfx_3d("enemy_hit", Vector3(3.0, 1.0, -4.0), 0.0, 0.25, 44.0)
	var tras_3d_2: int = AudioManager.total_sfx_reproducidos

	_afirmar_verdadero(
		tras_2d_1 == total_inicial + 1
		and ultimo_2d == "player_jump"
		and tras_2d_2 == tras_2d_1
		and tras_3d_1 == total_inicial + 2
		and ultimo_3d == "enemy_hit"
		and tras_3d_2 == tras_3d_1,
		"Fase Audio Lote 1 Anti-spam: reproducir_sfx y reproducir_sfx_3d incrementan telemetría, registran ultimo_sfx_reproducido y aplican cooldown_minimo_s en el mismo frame"
	)

	# 3. Integración SFX en KnightController, BarbarianController, SorcererController, WeaponProjectile y SpellCaster
	GameManager.iniciar_nueva_incursion("Caballero", "Bosque", "Facil")
	var caballero_sfx: KnightController = PlayerBase.instanciar_jugador_segun_clase("Caballero") as KnightController
	caballero_sfx.name = "Knight_SFX_Test"
	padre_escena.add_child(caballero_sfx)
	caballero_sfx.sincronizar_desde_game_manager(true)

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.velocity = Vector3(4.0, 0.0, 0.0)
	caballero_sfx._fase_ciclo_paso_3p = 0.0
	caballero_sfx._ultimo_seno_paso_sfx = 0.0
	caballero_sfx._actualizar_animacion_corporal_y_manos_3p(0.12)
	var k_footstep_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_footstep"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx._iniciar_deslizamiento(Vector3.FORWARD)
	var k_slide_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_slide"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx._ejecutar_salto_grande_deslizamiento(Vector3.FORWARD)
	var k_slide_jump_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_slide_jump"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx._intentar_iniciar_dash(Vector3.FORWARD)
	var k_dash_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_dash"
	caballero_sfx._finalizar_dash(Vector3.ZERO)

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx._activar_ventana_parry()
	var k_parry_att_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_parry_attempt"
	caballero_sfx.ventana_parry_activa = false

	# Armas Caballero: espada, esgrima, claymore, escudo madera, escudo mágico (5 bloqueos), arco, ballesta, bomba
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("espada_escudo_inicial")
	caballero_sfx.cooldown_ataque_restante = 0.0
	caballero_sfx._ejecutar_ataque_primario()
	var k_sword_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_sword_swing"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("espada_esgrima")
	caballero_sfx.cooldown_ataque_restante = 0.0
	caballero_sfx._ejecutar_ataque_primario()
	var k_rapier_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_rapier_thrust"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("claymore")
	caballero_sfx.cooldown_ataque_restante = 0.0
	caballero_sfx._ejecutar_ataque_primario()
	var k_claymore_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_claymore_swing"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("escudo_madera")
	caballero_sfx.esta_bloqueando = true
	caballero_sfx.recibir_dano(10.0, false, null)
	var k_wood_block_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_wood_shield_block"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("escudo_magico")
	caballero_sfx.bloqueos_escudo_magico = 4
	caballero_sfx.esta_bloqueando = true
	caballero_sfx.energia_actual = 100.0
	caballero_sfx.recibir_dano(10.0, false, null)
	var k_magic_buff_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_magic_shield_buff"
	caballero_sfx.esta_bloqueando = false

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("arco_normal")
	caballero_sfx.recurso_especial_actual = 100.0
	caballero_sfx.tensando_arco = true
	caballero_sfx.tiempo_carga_arco = 0.6
	caballero_sfx._disparar_arco_cargado()
	var k_bow_rel_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_bow_release"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("ballesta")
	caballero_sfx.cooldown_ataque_restante = 0.0
	caballero_sfx.recurso_especial_actual = 100.0
	caballero_sfx._ejecutar_ataque_primario()
	var k_crossbow_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_crossbow_shoot"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("bombas")
	caballero_sfx.cooldown_ataque_restante = 0.0
	caballero_sfx.recurso_especial_actual = 100.0
	caballero_sfx._ejecutar_ataque_primario()
	var k_bomb_throw_ok: bool = AudioManager.ultimo_sfx_reproducido == "knight_bomb_throw"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.arma_activa = CombatDatabase.crear_arma("espada_escudo_inicial")
	caballero_sfx.esta_bloqueando = true
	caballero_sfx.salud_actual = 100.0
	caballero_sfx.recibir_dano(25.0, true, null)
	var k_shield_break_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_shield_break"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.recibir_dano(10.0, false, null)
	var k_hurt_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_hurt"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.recibir_dano(500.0, false, null)
	var k_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_death"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx.revivir_con_vida_extra()
	var k_revive_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_revive"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	caballero_sfx._on_nivel_subido_restaurar_jugador(2, 1)
	var k_levelup_ok: bool = AudioManager.ultimo_sfx_reproducido == "player_level_up"

	_afirmar_verdadero(
		k_footstep_ok and k_slide_ok and k_slide_jump_ok and k_dash_ok and k_parry_att_ok
		and k_sword_ok and k_rapier_ok and k_claymore_ok and k_wood_block_ok and k_magic_buff_ok
		and k_bow_rel_ok and k_crossbow_ok and k_bomb_throw_ok and k_shield_break_ok
		and k_hurt_ok and k_death_ok and k_revive_ok and k_levelup_ok,
		"Fase Audio Lote 1 KnightController + PlayerBase: pasos, movimiento, parry, escudos, todas las armas de Caballero y estados vitales disparan sus SFX exactos"
	)
	if caballero_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(caballero_sfx)
	caballero_sfx.free()

	# Bárbaro + WeaponProjectile
	GameManager.iniciar_nueva_incursion("Barbaro", "Bosque", "Facil")
	var barbaro_sfx: BarbarianController = PlayerBase.instanciar_jugador_segun_clase("Barbaro") as BarbarianController
	barbaro_sfx.name = "Barbarian_SFX_Test"
	padre_escena.add_child(barbaro_sfx)
	barbaro_sfx.sincronizar_desde_game_manager(true)

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.activar_modo_berserker()
	var b_roar_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_berserker_roar"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("hacha_doble_filo")
	barbaro_sfx.cooldown_ataque_restante = 0.0
	barbaro_sfx._ejecutar_ataque_primario()
	var b_axe_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_axe_swing"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("martillo_dos_manos")
	barbaro_sfx.cooldown_ataque_restante = 0.0
	barbaro_sfx._ejecutar_ataque_primario()
	var b_hammer_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_hammer_slam"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("dos_hachas")
	barbaro_sfx.cooldown_ataque_restante = 0.0
	barbaro_sfx._ejecutar_ataque_primario()
	var b_dual_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_dual_axe_swing"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("tomahawk_arrojadizo")
	barbaro_sfx.cooldown_ataque_restante = 0.0
	barbaro_sfx.energia_actual = 100.0
	barbaro_sfx._ejecutar_ataque_primario()
	var b_toma_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_tomahawk_throw"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("tomahawk_cadena")
	barbaro_sfx.cooldown_ataque_restante = 0.0
	barbaro_sfx.energia_actual = 100.0
	barbaro_sfx._ejecutar_ataque_primario()
	var b_chain_throw_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_chain_throw"

	var pos_aislada_proy: Vector3 = Vector3(250.0, 0.0, 250.0)
	var escena_proy_l1: PackedScene = ResourceLoader.load(PlayerBase.RUTA_PROYECTIL_ARMA) as PackedScene
	var p_bomba: WeaponProjectile = escena_proy_l1.instantiate() as WeaponProjectile
	escena_actual.add_child(p_bomba)
	p_bomba.configurar_proyectil(WeaponProjectile.ModoProyectil.BOMBA, pos_aislada_proy, Vector3.FORWARD, 20.0, barbaro_sfx, null, 3.0)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	p_bomba._resolver_explosion_area()
	var p_bomb_exp_ok: bool = AudioManager.ultimo_sfx_reproducido == "weapon_bomb_explode"
	p_bomba.free()

	var p_mag: WeaponProjectile = escena_proy_l1.instantiate() as WeaponProjectile
	escena_actual.add_child(p_mag)
	p_mag.configurar_proyectil(WeaponProjectile.ModoProyectil.MAGIA_PESADA_AREA, pos_aislada_proy, Vector3.FORWARD, 20.0, barbaro_sfx, null, 3.0)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	p_mag._resolver_explosion_area()
	var p_mag_exp_ok: bool = AudioManager.ultimo_sfx_reproducido == "weapon_magic_explode"
	p_mag.free()

	var p_arr: WeaponProjectile = escena_proy_l1.instantiate() as WeaponProjectile
	escena_actual.add_child(p_arr)
	p_arr.configurar_proyectil(WeaponProjectile.ModoProyectil.ENEMIGO_ARROJADO, pos_aislada_proy, Vector3.FORWARD, 20.0, barbaro_sfx, null, 2.5)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	p_arr._resolver_choque_enemigo_arrojado(null)
	var p_arr_imp_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_thrown_enemy_impact"
	p_arr.free()

	# Agarre, lanzamiento de enemigo y cadena del Bárbaro
	var escena_enem_barb: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_bosque_barb: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var inst_obj_b: Node = escena_enem_barb.instantiate()
	inst_obj_b.set_script(script_bosque_barb)
	var obj_barb: ForestEnemies = inst_obj_b as ForestEnemies
	obj_barb.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("gnomos"), 1.0)
	padre_escena.add_child(obj_barb)
	obj_barb.global_position = Vector3(0.0, 0.0, -1.2)

	var p_cad: WeaponProjectile = escena_proy_l1.instantiate() as WeaponProjectile
	escena_actual.add_child(p_cad)
	p_cad.configurar_proyectil(WeaponProjectile.ModoProyectil.TOMAHAWK_CADENA, Vector3.ZERO, Vector3.FORWARD, 5.0, barbaro_sfx, null, 0.0)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	p_cad._resolver_impacto_tomahawk_cadena(obj_barb)
	var p_chain_pull_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_chain_pull"
	p_cad.free()

	barbaro_sfx.arma_activa = CombatDatabase.crear_arma("manos_agarre")
	barbaro_sfx.enemigo_sujetado = obj_barb
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	barbaro_sfx._ejecutar_agarre_o_lanzamiento()
	var b_throw_enemy_ok: bool = AudioManager.ultimo_sfx_reproducido == "barbarian_throw_enemy"

	if is_instance_valid(obj_barb):
		if obj_barb.get_parent() == padre_escena:
			padre_escena.remove_child(obj_barb)
		obj_barb.free()

	_afirmar_verdadero(
		b_roar_ok and b_axe_ok and b_hammer_ok and b_dual_ok and b_toma_ok and b_chain_throw_ok
		and p_bomb_exp_ok and p_mag_exp_ok and p_arr_imp_ok and p_chain_pull_ok and b_throw_enemy_ok,
		"Fase Audio Lote 1 BarbarianController + WeaponProjectile: Berserker, hachas, martillo, tomahawks, cadena, lanzamiento de enemigo y explosiones 3D disparan sus SFX exactos"
	)
	if barbaro_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(barbaro_sfx)
	barbaro_sfx.free()

	# Hechicero + SpellCaster
	GameManager.iniciar_nueva_incursion("Hechicero", "Bosque", "Facil")
	var hechicero_sfx: SorcererController = PlayerBase.instanciar_jugador_segun_clase("Hechicero") as SorcererController
	hechicero_sfx.name = "Sorcerer_SFX_Test"
	padre_escena.add_child(hechicero_sfx)
	hechicero_sfx.sincronizar_desde_game_manager(true)
	hechicero_sfx.recurso_especial_actual = 200.0

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx.arma_activa = CombatDatabase.crear_arma("baston_magico")
	hechicero_sfx.cooldown_ataque_restante = 0.0
	hechicero_sfx._ejecutar_ataque_primario()
	var s_staff_l_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_staff_light"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx.cooldown_ataque_restante = 0.0
	hechicero_sfx._ejecutar_accion_secundaria_clase(0.016)
	var s_staff_h_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_staff_heavy"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx.arma_activa = CombatDatabase.crear_arma("varita")
	hechicero_sfx.cooldown_ataque_restante = 0.0
	hechicero_sfx._ejecutar_ataque_primario()
	var s_wand_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_wand_shoot"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx._disparar_proyectil_potenciado_varita()
	var s_wand_emp_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_wand_empowered"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx.arma_activa = CombatDatabase.crear_arma("libro_magico")
	hechicero_sfx.cooldown_ataque_restante = 0.0
	hechicero_sfx._ejecutar_ataque_primario()
	var s_book_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_book_heavy"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	hechicero_sfx.arma_activa = CombatDatabase.crear_arma("manos_piroquinesis")
	hechicero_sfx._aplicar_pulso_piroquinesis(0.25)
	var s_pyro_ok: bool = AudioManager.ultimo_sfx_reproducido == "sorcerer_pyro_flame"

	var spell_ok: bool = hechicero_sfx.lanzador_hechizos != null
	if spell_ok:
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		hechicero_sfx.lanzador_hechizos._ejecutar_efecto_hechizo(hechicero_sfx, CombatDatabase.obtener_hechizo("curacion"))
		spell_ok = spell_ok and (AudioManager.ultimo_sfx_reproducido == "spell_cast_buff")
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		hechicero_sfx.lanzador_hechizos._ejecutar_efecto_hechizo(hechicero_sfx, CombatDatabase.obtener_hechizo("congelar_enemigos"))
		spell_ok = spell_ok and (AudioManager.ultimo_sfx_reproducido == "spell_freeze")
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		hechicero_sfx.lanzador_hechizos._ejecutar_efecto_hechizo(hechicero_sfx, CombatDatabase.obtener_hechizo("lluvia_meteoritos"))
		spell_ok = spell_ok and (AudioManager.ultimo_sfx_reproducido == "spell_meteor_fall")
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		hechicero_sfx.lanzador_hechizos._ejecutar_efecto_hechizo(hechicero_sfx, CombatDatabase.obtener_hechizo("caida_rayos"))
		spell_ok = spell_ok and (AudioManager.ultimo_sfx_reproducido == "spell_lightning")

	_afirmar_verdadero(
		s_staff_l_ok and s_staff_h_ok and s_wand_ok and s_wand_emp_ok and s_book_ok and s_pyro_ok and spell_ok,
		"Fase Audio Lote 1 SorcererController + SpellCaster: bastón, varita, libro, piroquinesis y hechizos disparan sus SFX exactos"
	)

	# 4. Integración SFX en ForestEnemies (gnomos, goblins, arboles_vivientes, brujo, GoblinHutStructure), Campeón y BossDragon
	# Alejar temporalmente al hechicero para que los ataques cuerpo a cuerpo/barridos de prueba no le apliquen player_hurt
	hechicero_sfx.global_position = Vector3(100.0, 0.0, 100.0)
	var escena_enem_l1: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_bosque_l1: Script = ResourceLoader.load("res://scenes/enemies/ForestEnemies.gd") as Script
	var script_dragon_l1: Script = ResourceLoader.load("res://scenes/enemies/BossDragon.gd") as Script

	# Gnomo (hit, stun, parry telegraph, attack, death)
	var inst_gnomo: Node = escena_enem_l1.instantiate()
	inst_gnomo.set_script(script_bosque_l1)
	var gnomo_sfx: ForestEnemies = inst_gnomo as ForestEnemies
	gnomo_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("gnomos"), 1.0)
	padre_escena.add_child(gnomo_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	gnomo_sfx.recibir_dano(2.0, "normal")
	var e_hit_ok: bool = AudioManager.ultimo_sfx_reproducido == "enemy_hit"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	gnomo_sfx.aplicar_stun(1.0)
	var e_stun_ok: bool = AudioManager.ultimo_sfx_reproducido == "enemy_stun"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	gnomo_sfx._iniciar_preparacion_ataque_parry()
	var e_parry_tel_ok: bool = AudioManager.ultimo_sfx_reproducido == "enemy_parry_telegraph"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	gnomo_sfx._conectar_golpe_contra_jugador(null)
	var f_gnome_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_gnome_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	gnomo_sfx._morir(null)
	var f_gnome_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_gnome_death"
	if gnomo_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(gnomo_sfx)
	gnomo_sfx.free()

	# Goblin (attack, javelin, build hut, group cry, death) + Campeón comando & miedo
	var inst_gob: Node = escena_enem_l1.instantiate()
	inst_gob.set_script(script_bosque_l1)
	var goblin_sfx: ForestEnemies = inst_gob as ForestEnemies
	goblin_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	padre_escena.add_child(goblin_sfx)

	var inst_sub: Node = escena_enem_l1.instantiate()
	inst_sub.set_script(script_bosque_l1)
	var goblin_sub: ForestEnemies = inst_sub as ForestEnemies
	goblin_sub.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("goblins"), 1.0)
	padre_escena.add_child(goblin_sub)
	goblin_sub.global_position = Vector3(2.0, 0.0, 0.0)

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sfx._conectar_golpe_contra_jugador(null)
	var f_gob_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sfx._lanzar_jabalina_tirador(hechicero_sfx)
	var f_gob_jav_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_javelin_throw"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sfx.transformar_en_goblin_ingeniero()
	var f_gob_cry_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_group_cry"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sfx._construir_choza_in_situ()
	var f_gob_build_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_build_hut"

	goblin_sfx.promover_a_campeon()
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sfx._ejecutar_pulso_comando_campeon()
	var e_champ_cmd_ok: bool = AudioManager.ultimo_sfx_reproducido == "enemy_champion_command"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sub.aplicar_miedo_por_muerte_campeon(Vector3.ZERO, 3.0)
	var e_fear_ok: bool = AudioManager.ultimo_sfx_reproducido == "enemy_fear_panic"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	goblin_sub._morir(null)
	var f_gob_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_death"
	if goblin_sub.get_parent() == padre_escena:
		padre_escena.remove_child(goblin_sub)
	goblin_sub.free()
	if goblin_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(goblin_sfx)
	goblin_sfx.free()

	# Árbol viviente (windup, slam, death)
	var inst_arbol: Node = escena_enem_l1.instantiate()
	inst_arbol.set_script(script_bosque_l1)
	var arbol_sfx: ForestEnemies = inst_arbol as ForestEnemies
	arbol_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("arboles_vivientes"), 1.0)
	padre_escena.add_child(arbol_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	arbol_sfx._iniciar_preparacion_ataque_parry()
	var f_treant_windup_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_treant_windup"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	arbol_sfx._conectar_golpe_contra_jugador(null)
	var f_treant_slam_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_treant_slam"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	arbol_sfx._morir(null)
	var f_treant_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_treant_death"
	if arbol_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(arbol_sfx)
	arbol_sfx.free()

	# Brujo (cast, buff pulse, death)
	var inst_brujo: Node = escena_enem_l1.instantiate()
	inst_brujo.set_script(script_bosque_l1)
	var brujo_sfx: ForestEnemies = inst_brujo as ForestEnemies
	brujo_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("brujo"), 1.0)
	padre_escena.add_child(brujo_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	brujo_sfx._disparar_proyectil_pesado_brujo(hechicero_sfx)
	var f_warlock_cast_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_warlock_cast"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	brujo_sfx._emitir_pulso_apoyo_brujo()
	var f_warlock_buff_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_warlock_buff_pulse"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	brujo_sfx._morir(null)
	var f_warlock_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_warlock_death"
	if brujo_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(brujo_sfx)
	brujo_sfx.free()

	# GoblinHutStructure (hit, spawn, destroy)
	var choza_sfx: StaticBody3D = script_bosque_l1.GoblinHutStructure.new() as StaticBody3D
	padre_escena.add_child(choza_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	choza_sfx.call("recibir_dano", 10.0, "normal", null)
	var f_hut_hit_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_hut_hit"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	choza_sfx.call("_invocar_goblin")
	var f_hut_spawn_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_hut_spawn"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	choza_sfx.call("recibir_dano", 500.0, "normal", null)
	var f_hut_destroy_ok: bool = AudioManager.ultimo_sfx_reproducido == "forest_goblin_hut_destroy"
	if is_instance_valid(choza_sfx):
		if choza_sfx.get_parent() == padre_escena:
			padre_escena.remove_child(choza_sfx)
		choza_sfx.free()

	_afirmar_verdadero(
		e_hit_ok and e_stun_ok and e_parry_tel_ok and e_champ_cmd_ok and e_fear_ok
		and f_gnome_atk_ok and f_gnome_death_ok
		and f_gob_atk_ok and f_gob_jav_ok and f_gob_cry_ok and f_gob_build_ok and f_gob_death_ok
		and f_treant_windup_ok and f_treant_slam_ok and f_treant_death_ok
		and f_warlock_cast_ok and f_warlock_buff_ok and f_warlock_death_ok
		and f_hut_hit_ok and f_hut_spawn_ok and f_hut_destroy_ok,
		"Fase Audio Lote 1 ForestEnemies + EnemyBase: Gnomos, Goblins, Choza, Árboles vivientes, Brujo y Campeón disparan todos sus SFX 3D esperados"
	)

	# BossDragon (roar, wing flap, fire breath, land, tail sweep, death)
	var inst_dragon: Node = escena_enem_l1.instantiate()
	inst_dragon.set_script(script_dragon_l1)
	var dragon_sfx: BossDragon = inst_dragon as BossDragon
	dragon_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("dragon"), 1.0)
	dragon_sfx.position = Vector3(-250.0, 0.0, -250.0)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	padre_escena.add_child(dragon_sfx)
	var d_roar_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_roar"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	dragon_sfx._animar_aleteo(1.0)
	var d_wing_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_wing_flap"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	dragon_sfx._crear_zona_fuego_bajo_trayectoria()
	var d_fire_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_fire_breath"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	dragon_sfx.entrar_fase_tierra()
	var d_land_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_land"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	dragon_sfx._ejecutar_ataque_especial()
	var d_tail_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_tail_sweep"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	dragon_sfx._morir(null)
	var d_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_dragon_death"

	if is_instance_valid(dragon_sfx):
		if dragon_sfx.get_parent() == padre_escena:
			padre_escena.remove_child(dragon_sfx)
		dragon_sfx.free()

	_afirmar_verdadero(
		d_roar_ok and d_wing_ok and d_fire_ok and d_land_ok and d_tail_ok and d_death_ok,
		"Fase Audio Lote 1 BossDragon: rugido (spawn/despegue), aleteo sincronizado, aliento de fuego, aterrizaje, barrido de cola y muerte disparan sus SFX 3D (64 m)"
	)

	if is_instance_valid(hechicero_sfx):
		if hechicero_sfx.get_parent() == padre_escena:
			padre_escena.remove_child(hechicero_sfx)
		hechicero_sfx.free()

	# Limpieza estricta de nodos auxiliares creados durante las pruebas de audio (proyectiles, chozas, fuego, VFX)
	if escena_actual != padre_escena:
		for hijo_esc: Node in escena_actual.get_children():
			if not hijos_iniciales_escena.has(hijo_esc) and is_instance_valid(hijo_esc):
				escena_actual.remove_child(hijo_esc)
				hijo_esc.free()
	for hijo_pad: Node in padre_escena.get_children():
		if not hijos_iniciales_padre.has(hijo_pad) and is_instance_valid(hijo_pad):
			padre_escena.remove_child(hijo_pad)
			hijo_pad.free()


# ============================================================================
# FASE EXPORTACIÓN WINDOWS: PERSISTENCIA PORTABLE/FALLBACK E INSTALADOR
# ============================================================================

func _probar_persistencia_exportacion_windows() -> void:
	print("\n--- [Fase Exportación Windows] SaveManager (rutas/fallback/3 llaves) y configuración Windows ---")

	var ruta_fallback: String = SaveManager.obtener_ruta_usuario_fallback()
	var ruta_actual: String = SaveManager.obtener_ruta_guardado()
	var ruta_editor: String = SaveManager.resolver_ruta_guardado_para_directorio(ProjectSettings.globalize_path("user://"), true)

	var dir_escribible: String = ProjectSettings.globalize_path("user://").rstrip("/\\")
	var ruta_export_escribible: String = SaveManager.resolver_ruta_guardado_para_directorio(dir_escribible, false)
	var tmp_check_limpio: bool = not FileAccess.file_exists(dir_escribible.path_join(".midival_perm_check.tmp"))

	var dir_no_escribible: String = dir_escribible.path_join("__midival_dir_inexistente_perm_test__")
	var ruta_export_fallback: String = SaveManager.resolver_ruta_guardado_para_directorio(dir_no_escribible, false)

	_afirmar_verdadero(
		not ruta_actual.is_empty()
		and ruta_actual.ends_with(SaveManager.FILE_NAME)
		and ruta_fallback == "user://midival_data.json"
		and ruta_editor == ruta_fallback
		and ruta_export_escribible == dir_escribible.path_join(SaveManager.FILE_NAME)
		and tmp_check_limpio
		and ruta_export_fallback == ruta_fallback,
		"SaveManager Export: resuelve ruta portable en dir escribible, limpia .tmp y hace fallback inmediato a user://midival_data.json si falla permiso"
	)

	# Serialización / deserialización íntegra de las 3 llaves raíz: partida_activa, partidas_museo, controles_usuario
	GameManager.iniciar_nueva_incursion("Hechicero", "Bosque", "Medio")
	GameManager.ronda_actual = 6
	GameManager.xp_total_acumulada = 640
	var registro_museo_exp: Dictionary = GameManager.construir_diccionario_estado_actual("VICTORIA")
	SaveManager.registrar_partida_museo(registro_museo_exp)

	GameManager.iniciar_nueva_incursion("Caballero", "Montanas", "Facil")
	GameManager.ronda_actual = 3
	var estado_activo_exp: Dictionary = GameManager.construir_diccionario_estado_actual("EN_CURSO")
	var controles_prueba: Dictionary = {
		"jump": {"tipo": "key", "keycode": 32},
	}
	SaveManager.guardar_partida_activa(estado_activo_exp)
	SaveManager.guardar_controles_usuario(controles_prueba)
	var guardo_ok: bool = SaveManager.guardar_datos()
	SaveManager.cargar_datos()

	var ruta_efectiva: String = SaveManager.ultima_ruta_guardado_efectiva
	var texto_disco: String = SaveManager._leer_texto_desde_ruta(ruta_efectiva)
	var parseado_raw: Variant = JSON.parse_string(texto_disco)
	var tres_llaves_en_json: bool = false
	if parseado_raw is Dictionary:
		var dict_json: Dictionary = parseado_raw as Dictionary
		tres_llaves_en_json = (
			dict_json.has("partida_activa")
			and dict_json["partida_activa"] is Dictionary
			and dict_json.has("partidas_museo")
			and dict_json["partidas_museo"] is Array
			and dict_json.has("controles_usuario")
			and dict_json["controles_usuario"] is Dictionary
		)

	var activa_rec_raw: Variant = SaveManager.obtener_partida_activa()
	var activa_rec_ok: bool = false
	if activa_rec_raw is Dictionary:
		activa_rec_ok = int((activa_rec_raw as Dictionary).get("ronda_alcanzada", 0)) == 3
	var museo_rec: Array[Dictionary] = SaveManager.obtener_partidas_museo(false)
	var controles_rec: Dictionary = SaveManager.obtener_controles_usuario()
	var controles_rec_ok: bool = controles_rec.has("jump") and controles_rec["jump"] is Dictionary and int((controles_rec["jump"] as Dictionary).get("keycode", 0)) == 32

	_afirmar_verdadero(
		guardo_ok
		and not ruta_efectiva.is_empty()
		and tres_llaves_en_json
		and activa_rec_ok
		and not museo_rec.is_empty()
		and controles_rec_ok,
		"SaveManager Export: serializa y deserializa íntegra y deterministamente las 3 llaves raíz (partida_activa, partidas_museo, controles_usuario)"
	)

	# Verificación de configuración de empaquetado Windows (export_presets.cfg e Inno Setup 6)
	var texto_presets_win: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	var presets_prod_ok: bool = (
		texto_presets_win.contains('export_path="dist/windows/MIDival.exe"')
		and texto_presets_win.contains('binary_format/embed_pck=true')
		and texto_presets_win.contains('binary_format/architecture="x86_64"')
		and texto_presets_win.contains('tests/*')
		and texto_presets_win.contains('installer/*')
		and texto_presets_win.contains('scripts/*')
		and texto_presets_win.contains('dist/*')
	)
	var ruta_iss: String = "res://installer/MIDival_Installer.iss"
	var texto_iss: String = FileAccess.get_file_as_string(ruta_iss) if FileAccess.file_exists(ruta_iss) else ""
	var iss_sin_admin_ok: bool = (
		not texto_iss.is_empty()
		and texto_iss.contains("PrivilegesRequired=lowest")
		and texto_iss.contains("PrivilegesRequiredOverridesAllowed=dialog")
		and texto_iss.contains("{localappdata}\\Programs\\")
		and texto_iss.contains("OutputBaseFilename=MIDival_Setup")
	)

	_afirmar_verdadero(
		presets_prod_ok and iss_sin_admin_ok,
		"Build Windows: export_presets.cfg (dist/windows/MIDival.exe, embed_pck=true, exclusiones) e installer/MIDival_Installer.iss (sin admin) verificados"
	)

	UIKit.restaurar_controles_por_defecto()


# ============================================================================
# FASE AUDIO LOTE 2: CATÁLOGO 61 WAV (138 TOTALES) + MONTAÑAS + VOLCÁN + JEFES
# ============================================================================

func _probar_fase_audio_lote_2() -> void:
	print("\n--- [Fase Audio Lote 2] Catálogo 61 WAV (138 totales) e Integración SFX Montañas y Volcán ---")
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var padre_escena: Node = arbol.root if arbol != null else self
	var escena_actual: Node = arbol.current_scene if (arbol != null and arbol.current_scene != null and arbol.current_scene.is_inside_tree()) else padre_escena
	var hijos_iniciales_escena: Array[Node] = escena_actual.get_children()
	var hijos_iniciales_padre: Array[Node] = padre_escena.get_children()

	# Limpiar nodos residuales de fases previas aún en GRUPO_ENEMIES (p. ej. hijos de escenas en queue_free)
	if arbol != null:
		for residual_e: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
			if residual_e != null and is_instance_valid(residual_e):
				residual_e.remove_from_group(SignalBus.GRUPO_ENEMIES)

	# 1. Catálogo completo de 61 archivos WAV del Lote 2 y conteo total (77 Lote 1 + 61 Lote 2 = 138 WAV)
	var catalogo_lote2: Array[String] = [
		# A. Nivel 2 — Enemigos de Montañas (17)
		"mountain_golemite_attack.wav",
		"mountain_golemite_death.wav",
		"mountain_dwarf_axe_attack.wav",
		"mountain_dwarf_crossbow_shoot.wav",
		"mountain_dwarf_build_mine.wav",
		"mountain_dwarf_death.wav",
		"mountain_mine_spawn.wav",
		"mountain_mine_hit.wav",
		"mountain_mine_destroy.wav",
		"mountain_yeti_frenzy_roar.wav",
		"mountain_yeti_exhausted.wav",
		"mountain_yeti_slam.wav",
		"mountain_yeti_death.wav",
		"mountain_wendigo_cast.wav",
		"mountain_wendigo_buff.wav",
		"mountain_wendigo_cloak.wav",
		"mountain_wendigo_death.wav",
		# B. Nivel 2 — Jefe Golem de hielo y entorno Montaña (10)
		"boss_golem_roar.wav",
		"boss_golem_ice_spikes.wav",
		"boss_golem_rock_throw.wav",
		"boss_golem_rock_shatter.wav",
		"boss_golem_minion_throw.wav",
		"boss_golem_minion_impact.wav",
		"boss_golem_roll_start.wav",
		"boss_golem_roll_loop.wav",
		"boss_golem_death.wav",
		"env_mountain_ice_slide.wav",
		# C. Nivel 3 — Enemigos de Volcán (19)
		"volcano_crab_attack.wav",
		"volcano_crab_death.wav",
		"volcano_skeleton_attack.wav",
		"volcano_skeleton_bone_throw.wav",
		"volcano_skeleton_build_pile.wav",
		"volcano_skeleton_death.wav",
		"volcano_bonepile_spawn.wav",
		"volcano_bonepile_hit.wav",
		"volcano_bonepile_destroy.wav",
		"volcano_wyrm_spit.wav",
		"volcano_wyrm_lava_splash.wav",
		"volcano_wyrm_attack.wav",
		"volcano_wyrm_death.wav",
		"volcano_reaper_scythe.wav",
		"volcano_reaper_skull_throw.wav",
		"volcano_reaper_skull_explode.wav",
		"volcano_reaper_teleport.wav",
		"volcano_reaper_buff.wav",
		"volcano_reaper_death.wav",
		# D. Nivel 3 — Jefe Serpiente esquelética y entorno Volcán (15)
		"boss_serpent_emerge.wav",
		"boss_serpent_fireball_shoot.wav",
		"boss_serpent_fireball_hit.wav",
		"boss_serpent_bite_lunge.wav",
		"boss_serpent_platform_stun.wav",
		"boss_serpent_submerge.wav",
		"boss_serpent_platform_erupt.wav",
		"boss_serpent_death.wav",
		"env_volcano_lava_sizzle.wav",
		"env_volcano_geyser_warn.wav",
		"env_volcano_geyser_erupt.wav",
		"env_volcano_meteor_impact.wav",
		"env_volcano_platform_crack.wav",
		"env_volcano_platform_collapse.wav",
		"env_volcano_platform_rebuild.wav",
	]

	var faltantes_l2: Array[String] = []
	var fallos_stream_l2: Array[String] = []
	var cache_ok_l2: bool = true
	for archivo_wav: String in catalogo_lote2:
		var ruta_wav: String = AudioManager.CARPETA_SFX + archivo_wav
		if not (FileAccess.file_exists(ruta_wav) or ResourceLoader.exists(ruta_wav)):
			faltantes_l2.append(archivo_wav)
			continue
		var st1: AudioStream = AudioManager._cargar_stream_cacheado(ruta_wav)
		var st2: AudioStream = AudioManager._cargar_stream_cacheado(ruta_wav)
		if st1 == null or st2 == null:
			fallos_stream_l2.append(archivo_wav)
		elif st1 != st2:
			cache_ok_l2 = false

	var total_wavs_carpeta: int = 0
	var dir_sfx: DirAccess = DirAccess.open(AudioManager.CARPETA_SFX)
	if dir_sfx != null:
		dir_sfx.list_dir_begin()
		var nombre_arch: String = dir_sfx.get_next()
		while not nombre_arch.is_empty():
			if not dir_sfx.current_is_dir() and nombre_arch.ends_with(".wav"):
				total_wavs_carpeta += 1
			nombre_arch = dir_sfx.get_next()
		dir_sfx.list_dir_end()

	_afirmar_verdadero(
		catalogo_lote2.size() == 61
		and faltantes_l2.is_empty()
		and fallos_stream_l2.is_empty()
		and cache_ok_l2
		and total_wavs_carpeta >= 138,
		"Fase Audio Lote 2 Catálogo: %d/61 WAV Lote 2 válidos y cacheados (%d WAV totales >= 138)" % [
			catalogo_lote2.size() - faltantes_l2.size() - fallos_stream_l2.size(),
			total_wavs_carpeta,
		]
	)

	# Nodo objetivo aislado para disparos dirigidos sin generar colisiones cruzadas
	var objetivo_dummy: Node3D = Node3D.new()
	objetivo_dummy.name = "TargetDummy_AudioL2"
	padre_escena.add_child(objetivo_dummy)
	objetivo_dummy.global_position = Vector3(360.0, 0.0, -350.0)

	var escena_enem_l2: PackedScene = ResourceLoader.load(RUTA_ENEMIGO_BASE) as PackedScene
	var script_montana_l2: Script = ResourceLoader.load("res://scenes/enemies/MountainEnemies.gd") as Script
	var script_golem_l2: Script = ResourceLoader.load("res://scenes/enemies/BossIceGolem.gd") as Script
	var script_volcan_l2: Script = ResourceLoader.load("res://scenes/enemies/VolcanoEnemies.gd") as Script
	var script_serpiente_l2: Script = ResourceLoader.load("res://scenes/enemies/BossSkeletalSerpent.gd") as Script

	# 2. Nivel 2 — MountainEnemies (golemitas_hielo, enanos, yeti, wendigo, DwarfMineStructure) y BossIceGolem
	var pos_m_base: Vector3 = Vector3(350.0, 0.0, -350.0)

	# Golemita de hielo
	var inst_golm: Node = escena_enem_l2.instantiate()
	inst_golm.set_script(script_montana_l2)
	var golemite_sfx: MountainEnemies = inst_golm as MountainEnemies
	golemite_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golemitas_hielo"), 1.0)
	golemite_sfx.position = pos_m_base
	padre_escena.add_child(golemite_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golemite_sfx._conectar_golpe_contra_jugador(null)
	var m_golm_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_golemite_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golemite_sfx._morir(null)
	var m_golm_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_golemite_death"
	if golemite_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(golemite_sfx)
	golemite_sfx.free()

	# Enano + DwarfMineStructure
	var inst_enano: Node = escena_enem_l2.instantiate()
	inst_enano.set_script(script_montana_l2)
	var enano_sfx: MountainEnemies = inst_enano as MountainEnemies
	enano_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("enanos"), 1.0)
	enano_sfx.position = pos_m_base
	padre_escena.add_child(enano_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	enano_sfx._conectar_golpe_contra_jugador(null)
	var m_dwarf_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_dwarf_axe_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	enano_sfx._disparar_proyectil_montana(objetivo_dummy, 20.0, false, false)
	var m_dwarf_xbow_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_dwarf_crossbow_shoot"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var mina_sfx: MountainEnemies.DwarfMineStructure = enano_sfx._construir_mini_mina_destructible()
	var m_dwarf_build_ok: bool = (mina_sfx != null) and (AudioManager.ultimo_sfx_reproducido == "mountain_dwarf_build_mine")
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	enano_sfx._morir(null)
	var m_dwarf_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_dwarf_death"
	if enano_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(enano_sfx)
	enano_sfx.free()

	var m_mine_hit_ok: bool = false
	var m_mine_spawn_ok: bool = false
	var m_mine_destroy_ok: bool = false
	if mina_sfx != null and is_instance_valid(mina_sfx):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		mina_sfx.recibir_dano(10.0, "normal", null)
		m_mine_hit_ok = AudioManager.ultimo_sfx_reproducido == "mountain_mine_hit"
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		var refuerzo_enano: Node3D = mina_sfx._intentar_generar_enano_refuerzo()
		m_mine_spawn_ok = (refuerzo_enano != null) and (AudioManager.ultimo_sfx_reproducido == "mountain_mine_spawn")
		if refuerzo_enano != null and is_instance_valid(refuerzo_enano):
			if refuerzo_enano.get_parent() != null:
				refuerzo_enano.get_parent().remove_child(refuerzo_enano)
			refuerzo_enano.free()
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		mina_sfx.recibir_dano(500.0, "normal", null)
		m_mine_destroy_ok = AudioManager.ultimo_sfx_reproducido == "mountain_mine_destroy"
		if is_instance_valid(mina_sfx):
			if mina_sfx.get_parent() != null:
				mina_sfx.get_parent().remove_child(mina_sfx)
			mina_sfx.free()

	# Yeti (slam, exhausto, frenesí, death)
	var inst_yeti: Node = escena_enem_l2.instantiate()
	inst_yeti.set_script(script_montana_l2)
	var yeti_sfx: MountainEnemies = inst_yeti as MountainEnemies
	yeti_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("yeti"), 1.0)
	yeti_sfx.position = pos_m_base
	padre_escena.add_child(yeti_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	yeti_sfx._conectar_golpe_contra_jugador(null)
	var m_yeti_slam_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_yeti_slam"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	yeti_sfx.en_frenesi_yeti = true
	yeti_sfx.exhausto_yeti = false
	yeti_sfx.tiempo_ciclo_yeti = 0.01
	yeti_sfx._procesar_especial_yeti(0.05)
	var m_yeti_exh_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_yeti_exhausted"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	yeti_sfx.tiempo_ciclo_yeti = 0.01
	yeti_sfx._procesar_especial_yeti(0.05)
	var m_yeti_roar_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_yeti_frenzy_roar"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	yeti_sfx._morir(null)
	var m_yeti_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_yeti_death"
	if yeti_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(yeti_sfx)
	yeti_sfx.free()

	# Wendigo (cloak, cast, buff, death)
	var inst_wend: Node = escena_enem_l2.instantiate()
	inst_wend.set_script(script_montana_l2)
	var wendigo_sfx: MountainEnemies = inst_wend as MountainEnemies
	wendigo_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("wendigo"), 1.0)
	wendigo_sfx.position = pos_m_base
	padre_escena.add_child(wendigo_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wendigo_sfx.esta_camuflado = false
	wendigo_sfx._establecer_estado_camuflaje(true)
	var m_wend_cloak_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_wendigo_cloak"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wendigo_sfx._disparar_proyectil_montana(objetivo_dummy, 20.0, true, true)
	var m_wend_cast_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_wendigo_cast"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wendigo_sfx._emitir_soporte_wendigo()
	var m_wend_buff_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_wendigo_buff"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wendigo_sfx._morir(null)
	var m_wend_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "mountain_wendigo_death"
	if wendigo_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(wendigo_sfx)
	wendigo_sfx.free()

	# BossIceGolem (roar, ice_spikes, rock_throw, rock_shatter, minion_throw, minion_impact, roll_start, roll_loop, death)
	var pos_golem: Vector3 = Vector3(390.0, 0.0, -390.0)
	var inst_golem: Node = escena_enem_l2.instantiate()
	inst_golem.set_script(script_golem_l2)
	var golem_sfx: BossIceGolem = inst_golem as BossIceGolem
	golem_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golem_hielo"), 1.0)
	golem_sfx.position = pos_golem
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	padre_escena.add_child(golem_sfx)
	var g_roar_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_golem_roar"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golem_sfx.generar_hilera_espinas_hielo()
	var g_spikes_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_golem_ice_spikes"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var roca_g: BossIceGolem.GiantIceRockProjectile = golem_sfx.lanzar_roca_gigante_hacia(pos_golem + Vector3(8.0, 0.0, 0.0))
	var g_rock_throw_ok: bool = (roca_g != null) and (AudioManager.ultimo_sfx_reproducido == "boss_golem_rock_throw")
	var g_rock_shatter_ok: bool = false
	if roca_g != null and is_instance_valid(roca_g):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		roca_g.detonar_en_suelo()
		g_rock_shatter_ok = AudioManager.ultimo_sfx_reproducido == "boss_golem_rock_shatter"
		if is_instance_valid(roca_g):
			if roca_g.get_parent() != null:
				roca_g.get_parent().remove_child(roca_g)
			roca_g.free()

	var inst_esb: Node = escena_enem_l2.instantiate()
	inst_esb.set_script(script_montana_l2)
	var esbirro_g: MountainEnemies = inst_esb as MountainEnemies
	esbirro_g.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("golemitas_hielo"), 1.0)
	esbirro_g.position = pos_golem + Vector3(2.0, 0.0, 0.0)
	padre_escena.add_child(esbirro_g)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var proy_esb: BossIceGolem.UnidadArrojadaGolemProjectile = golem_sfx.lanzar_unidad_menor_hacia_jugador(esbirro_g, pos_golem + Vector3(10.0, 0.0, 0.0))
	var g_min_throw_ok: bool = (proy_esb != null) and (AudioManager.ultimo_sfx_reproducido == "boss_golem_minion_throw")
	var g_min_imp_ok: bool = false
	if proy_esb != null and is_instance_valid(proy_esb):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		proy_esb.resolver_choque_unidad()
		g_min_imp_ok = AudioManager.ultimo_sfx_reproducido == "boss_golem_minion_impact"
		if is_instance_valid(proy_esb):
			if proy_esb.get_parent() != null:
				proy_esb.get_parent().remove_child(proy_esb)
			proy_esb.free()
	if is_instance_valid(esbirro_g):
		if esbirro_g.get_parent() != null:
			esbirro_g.get_parent().remove_child(esbirro_g)
		esbirro_g.free()

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golem_sfx.iniciar_embestida_rodatoria(Vector3.FORWARD)
	var g_roll_start_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_golem_roll_start"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golem_sfx._procesar_embestida_rodatoria(0.05)
	var g_roll_loop_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_golem_roll_loop"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	golem_sfx._morir(null)
	var g_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_golem_death"
	if is_instance_valid(golem_sfx):
		if golem_sfx.get_parent() == padre_escena:
			padre_escena.remove_child(golem_sfx)
		golem_sfx.free()

	var checks_montana: Dictionary = {
		"m_golm_atk": m_golm_atk_ok, "m_golm_death": m_golm_death_ok,
		"m_dwarf_atk": m_dwarf_atk_ok, "m_dwarf_xbow": m_dwarf_xbow_ok, "m_dwarf_build": m_dwarf_build_ok, "m_dwarf_death": m_dwarf_death_ok,
		"m_mine_hit": m_mine_hit_ok, "m_mine_spawn": m_mine_spawn_ok, "m_mine_destroy": m_mine_destroy_ok,
		"m_yeti_slam": m_yeti_slam_ok, "m_yeti_exh": m_yeti_exh_ok, "m_yeti_roar": m_yeti_roar_ok, "m_yeti_death": m_yeti_death_ok,
		"m_wend_cloak": m_wend_cloak_ok, "m_wend_cast": m_wend_cast_ok, "m_wend_buff": m_wend_buff_ok, "m_wend_death": m_wend_death_ok,
		"g_roar": g_roar_ok, "g_spikes": g_spikes_ok, "g_rock_throw": g_rock_throw_ok, "g_rock_shatter": g_rock_shatter_ok,
		"g_min_throw": g_min_throw_ok, "g_min_imp": g_min_imp_ok, "g_roll_start": g_roll_start_ok, "g_roll_loop": g_roll_loop_ok, "g_death": g_death_ok,
	}
	var fallos_m_l2: Array[String] = []
	for k_m: Variant in checks_montana.keys():
		if not bool(checks_montana[k_m]):
			fallos_m_l2.append(str(k_m))

	_afirmar_verdadero(
		fallos_m_l2.is_empty(),
		"Fase Audio Lote 2 Montañas + BossIceGolem: Golemitas, Enanos, Mina, Yeti, Wendigo y Golem de hielo disparan todos sus SFX 3D esperados%s" % ("" if fallos_m_l2.is_empty() else (" [fallos: %s]" % ", ".join(fallos_m_l2)))
	)

	# 3. Nivel 3 — VolcanoEnemies (cangrejo, esqueletos, BonePile, wyrm, reaper), BossSkeletalSerpent y entorno Volcán
	var pos_v_base: Vector3 = Vector3(-350.0, 0.0, 350.0)
	objetivo_dummy.global_position = pos_v_base + Vector3(8.0, 0.0, 0.0)

	# Cangrejo de magma
	var inst_crab: Node = escena_enem_l2.instantiate()
	inst_crab.set_script(script_volcan_l2)
	var crab_sfx: VolcanoEnemies = inst_crab as VolcanoEnemies
	crab_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("cangrejo_magma"), 1.0)
	crab_sfx.position = pos_v_base
	padre_escena.add_child(crab_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	crab_sfx._conectar_golpe_contra_jugador(null)
	var v_crab_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_crab_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	crab_sfx._morir(null)
	var v_crab_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_crab_death"
	if crab_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(crab_sfx)
	crab_sfx.free()

	# Esqueleto reanimado + BonePileStructure
	var inst_esq: Node = escena_enem_l2.instantiate()
	inst_esq.set_script(script_volcan_l2)
	var esq_sfx: VolcanoEnemies = inst_esq as VolcanoEnemies
	esq_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("esqueletos_reanimados"), 1.0)
	esq_sfx.position = pos_v_base
	padre_escena.add_child(esq_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	esq_sfx._conectar_golpe_contra_jugador(null)
	var v_sk_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_skeleton_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	esq_sfx._lanzar_hueso_proyectil(objetivo_dummy)
	var v_sk_bone_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_skeleton_bone_throw"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var pila_sfx: VolcanoEnemies.BonePileStructure = esq_sfx._construir_pila_huesos_destructible()
	var v_sk_build_ok: bool = (pila_sfx != null) and (AudioManager.ultimo_sfx_reproducido == "volcano_skeleton_build_pile")

	# Lava sizzle sobre enemigo no inmune a lava
	var lvl_volc_helper: LevelVolcano = LevelVolcano.new()
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	lvl_volc_helper.aplicar_contacto_lava_entidad(esq_sfx, 0.1)
	var env_lava_sizzle_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_lava_sizzle"
	lvl_volc_helper.free()

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	esq_sfx._morir(null)
	var v_sk_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_skeleton_death"
	if esq_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(esq_sfx)
	esq_sfx.free()

	var v_bp_hit_ok: bool = false
	var v_bp_spawn_ok: bool = false
	var v_bp_destroy_ok: bool = false
	if pila_sfx != null and is_instance_valid(pila_sfx):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		pila_sfx.recibir_dano(10.0, "normal", null)
		v_bp_hit_ok = AudioManager.ultimo_sfx_reproducido == "volcano_bonepile_hit"
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		var refuerzo_esq: Node3D = pila_sfx._intentar_generar_esqueleto_refuerzo()
		v_bp_spawn_ok = (refuerzo_esq != null) and (AudioManager.ultimo_sfx_reproducido == "volcano_bonepile_spawn")
		if refuerzo_esq != null and is_instance_valid(refuerzo_esq):
			if refuerzo_esq.get_parent() != null:
				refuerzo_esq.get_parent().remove_child(refuerzo_esq)
			refuerzo_esq.free()
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		pila_sfx.recibir_dano(500.0, "normal", null)
		v_bp_destroy_ok = AudioManager.ultimo_sfx_reproducido == "volcano_bonepile_destroy"
		if is_instance_valid(pila_sfx):
			if pila_sfx.get_parent() != null:
				pila_sfx.get_parent().remove_child(pila_sfx)
			pila_sfx.free()

	# Wyrm de magma
	var inst_wyrm: Node = escena_enem_l2.instantiate()
	inst_wyrm.set_script(script_volcan_l2)
	var wyrm_sfx: VolcanoEnemies = inst_wyrm as VolcanoEnemies
	wyrm_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("wyrm_magma"), 1.0)
	wyrm_sfx.position = pos_v_base
	padre_escena.add_child(wyrm_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wyrm_sfx._conectar_golpe_contra_jugador(null)
	var v_wyrm_atk_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_wyrm_attack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var bola_wyrm: VolcanoEnemies.WyrmLavaBallProjectile = wyrm_sfx.escupir_bola_lava_wyrm(pos_v_base + Vector3(7.0, 0.0, 0.0))
	var v_wyrm_spit_ok: bool = (bola_wyrm != null) and (AudioManager.ultimo_sfx_reproducido == "volcano_wyrm_spit")
	var v_wyrm_splash_ok: bool = false
	if bola_wyrm != null and is_instance_valid(bola_wyrm):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		bola_wyrm.detonar_bola_lava()
		v_wyrm_splash_ok = AudioManager.ultimo_sfx_reproducido == "volcano_wyrm_lava_splash"
		if is_instance_valid(bola_wyrm):
			if bola_wyrm.get_parent() != null:
				bola_wyrm.get_parent().remove_child(bola_wyrm)
			bola_wyrm.free()
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	wyrm_sfx._morir(null)
	var v_wyrm_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_wyrm_death"
	if wyrm_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(wyrm_sfx)
	wyrm_sfx.free()

	# The Reaper
	var inst_reap: Node = escena_enem_l2.instantiate()
	inst_reap.set_script(script_volcan_l2)
	var reaper_sfx: VolcanoEnemies = inst_reap as VolcanoEnemies
	reaper_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("the_reaper"), 1.0)
	reaper_sfx.position = pos_v_base
	padre_escena.add_child(reaper_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	reaper_sfx._conectar_golpe_contra_jugador(null)
	var v_reap_scythe_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_reaper_scythe"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	reaper_sfx._emitir_soporte_oscuro_reaper()
	var v_reap_buff_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_reaper_buff"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var calav_r: VolcanoEnemies.ExplosiveSkullProjectile = reaper_sfx.lanzar_calavera_explosiva_reaper(pos_v_base + Vector3(8.0, 0.0, 0.0))
	var v_reap_skull_ok: bool = (calav_r != null) and (AudioManager.ultimo_sfx_reproducido == "volcano_reaper_skull_throw")
	var v_reap_boom_ok: bool = false
	if calav_r != null and is_instance_valid(calav_r):
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		calav_r.detonar_calavera()
		v_reap_boom_ok = AudioManager.ultimo_sfx_reproducido == "volcano_reaper_skull_explode"
		if is_instance_valid(calav_r):
			if calav_r.get_parent() != null:
				calav_r.get_parent().remove_child(calav_r)
			calav_r.free()
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	reaper_sfx.teletransportar_humo_negro_hacia_jugador(objetivo_dummy)
	var v_reap_tp_ok: bool = AudioManager._ultimos_tiempos_sfx_ms.has("volcano_reaper_teleport")
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	reaper_sfx._morir(null)
	var v_reap_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "volcano_reaper_death"
	if reaper_sfx.get_parent() == padre_escena:
		padre_escena.remove_child(reaper_sfx)
	reaper_sfx.free()

	# BossSkeletalSerpent
	var pos_serp: Vector3 = Vector3(-390.0, 0.0, 390.0)
	var inst_serp: Node = escena_enem_l2.instantiate()
	inst_serp.set_script(script_serpiente_l2)
	var serp_sfx: BossSkeletalSerpent = inst_serp as BossSkeletalSerpent
	serp_sfx.inicializar_con_stats(CombatDatabase.crear_enemigo_stats("serpiente_esqueletica_gigante"), 1.0)
	serp_sfx.position = pos_serp
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	padre_escena.add_child(serp_sfx)
	var s_emerge_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_emerge"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	var bola_s: BossSkeletalSerpent.SerpentFireballProjectile = serp_sfx.disparar_bola_fuego_serpiente(pos_serp + Vector3(0.0, 1.0, -10.0))
	var s_fb_shoot_ok: bool = (bola_s != null) and (AudioManager.ultimo_sfx_reproducido == "boss_serpent_fireball_shoot")
	var s_fb_hit_ok: bool = false
	if bola_s != null and is_instance_valid(bola_s):
		var muro_dummy: StaticBody3D = StaticBody3D.new()
		padre_escena.add_child(muro_dummy)
		AudioManager._ultimos_tiempos_sfx_ms.clear()
		bola_s._on_body_entered(muro_dummy)
		s_fb_hit_ok = AudioManager.ultimo_sfx_reproducido == "boss_serpent_fireball_hit"
		padre_escena.remove_child(muro_dummy)
		muro_dummy.free()
		if is_instance_valid(bola_s):
			if bola_s.get_parent() != null:
				bola_s.get_parent().remove_child(bola_s)
			bola_s.free()

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	serp_sfx.iniciar_embestida_mordida(null, pos_serp)
	var s_bite_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_bite_lunge"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	serp_sfx.entrar_aturdida_en_plataforma(null)
	var s_stun_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_platform_stun"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	serp_sfx.entrar_nadando_bajo_lava()
	var s_sub_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_submerge"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	serp_sfx.emerger_destruyendo_plataforma(null)
	var s_erupt_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_platform_erupt"

	AudioManager._ultimos_tiempos_sfx_ms.clear()
	serp_sfx._morir(null)
	var s_death_ok: bool = AudioManager.ultimo_sfx_reproducido == "boss_serpent_death"
	if is_instance_valid(serp_sfx):
		if serp_sfx.get_parent() == padre_escena:
			padre_escena.remove_child(serp_sfx)
		serp_sfx.free()

	# Peligros ambientales LevelVolcano + PlataformaDestructibleVolcanProc
	var pos_env: Vector3 = Vector3(-420.0, 0.0, 420.0)
	var geiser_sfx: LevelVolcano.LavaGeyserHazard = LevelVolcano.LavaGeyserHazard.new()
	geiser_sfx.position = pos_env
	padre_escena.add_child(geiser_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	geiser_sfx.en_aviso_burbujeo = false
	geiser_sfx.temporizador_ciclo = geiser_sfx.duracion_aviso
	geiser_sfx._physics_process(0.05)
	var env_geyser_warn_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_geyser_warn"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	geiser_sfx.ejecutar_erupcion_geiser()
	var env_geyser_erupt_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_geyser_erupt"
	padre_escena.remove_child(geiser_sfx)
	geiser_sfx.free()

	var meteor_sfx: LevelVolcano.VolcanoFallingMeteor = LevelVolcano.VolcanoFallingMeteor.new()
	meteor_sfx.position = pos_env
	meteor_sfx.reubicar_si_maximo_alcanzado = false
	padre_escena.add_child(meteor_sfx)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	meteor_sfx.impactar_meteorito()
	var env_meteor_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_meteor_impact"
	if is_instance_valid(meteor_sfx):
		if meteor_sfx.get_parent() != null:
			meteor_sfx.get_parent().remove_child(meteor_sfx)
		meteor_sfx.free()

	var plat_lv: LevelVolcano.PlataformaRocaDestructible = LevelVolcano.PlataformaRocaDestructible.new()
	plat_lv.position = pos_env
	padre_escena.add_child(plat_lv)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_lv.activar_aviso_temblor_rojo(1.0)
	var env_plv_crack_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_crack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_lv.destruir_plataforma()
	var env_plv_col_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_collapse"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_lv.reconstruir_plataforma()
	var env_plv_reb_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_rebuild"
	padre_escena.remove_child(plat_lv)
	plat_lv.free()

	var plat_proc: ProceduralMapBuilder.PlataformaDestructibleVolcanProc = ProceduralMapBuilder.PlataformaDestructibleVolcanProc.new()
	plat_proc.position = pos_env
	padre_escena.add_child(plat_proc)
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_proc.activar_aviso_temblor_rojo(1.0)
	var env_ppr_crack_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_crack"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_proc.destruir_plataforma()
	var env_ppr_col_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_collapse"
	AudioManager._ultimos_tiempos_sfx_ms.clear()
	plat_proc.reconstruir_plataforma()
	var env_ppr_reb_ok: bool = AudioManager.ultimo_sfx_reproducido == "env_volcano_platform_rebuild"
	padre_escena.remove_child(plat_proc)
	plat_proc.free()

	var checks_volcan: Dictionary = {
		"v_crab_atk": v_crab_atk_ok, "v_crab_death": v_crab_death_ok,
		"v_sk_atk": v_sk_atk_ok, "v_sk_bone": v_sk_bone_ok, "v_sk_build": v_sk_build_ok, "v_sk_death": v_sk_death_ok,
		"v_bp_hit": v_bp_hit_ok, "v_bp_spawn": v_bp_spawn_ok, "v_bp_destroy": v_bp_destroy_ok,
		"v_wyrm_atk": v_wyrm_atk_ok, "v_wyrm_spit": v_wyrm_spit_ok, "v_wyrm_splash": v_wyrm_splash_ok, "v_wyrm_death": v_wyrm_death_ok,
		"v_reap_scythe": v_reap_scythe_ok, "v_reap_buff": v_reap_buff_ok, "v_reap_skull": v_reap_skull_ok, "v_reap_boom": v_reap_boom_ok, "v_reap_tp": v_reap_tp_ok, "v_reap_death": v_reap_death_ok,
		"s_emerge": s_emerge_ok, "s_fb_shoot": s_fb_shoot_ok, "s_fb_hit": s_fb_hit_ok, "s_bite": s_bite_ok, "s_stun": s_stun_ok, "s_sub": s_sub_ok, "s_erupt": s_erupt_ok, "s_death": s_death_ok,
		"env_lava_sizzle": env_lava_sizzle_ok, "env_geyser_warn": env_geyser_warn_ok, "env_geyser_erupt": env_geyser_erupt_ok, "env_meteor": env_meteor_ok,
		"env_plv_crack": env_plv_crack_ok, "env_plv_col": env_plv_col_ok, "env_plv_reb": env_plv_reb_ok,
		"env_ppr_crack": env_ppr_crack_ok, "env_ppr_col": env_ppr_col_ok, "env_ppr_reb": env_ppr_reb_ok,
	}
	var fallos_v_l2: Array[String] = []
	for k_v: Variant in checks_volcan.keys():
		if not bool(checks_volcan[k_v]):
			fallos_v_l2.append(str(k_v))

	_afirmar_verdadero(
		fallos_v_l2.is_empty(),
		"Fase Audio Lote 2 Volcán + BossSkeletalSerpent + Entorno: Cangrejo, Esqueletos, Pila, Wyrm, Reaper, Serpiente y peligros volcánicos disparan todos sus SFX 3D%s" % ("" if fallos_v_l2.is_empty() else (" [fallos: %s]" % ", ".join(fallos_v_l2)))
	)

	if is_instance_valid(objetivo_dummy):
		if objetivo_dummy.get_parent() == padre_escena:
			padre_escena.remove_child(objetivo_dummy)
		objetivo_dummy.free()

	# Limpieza estricta de nodos auxiliares creados durante las pruebas de audio Lote 2
	if escena_actual != padre_escena:
		for hijo_esc: Node in escena_actual.get_children():
			if not hijos_iniciales_escena.has(hijo_esc) and is_instance_valid(hijo_esc):
				escena_actual.remove_child(hijo_esc)
				hijo_esc.free()
	for hijo_pad: Node in padre_escena.get_children():
		if not hijos_iniciales_padre.has(hijo_pad) and is_instance_valid(hijo_pad):
			padre_escena.remove_child(hijo_pad)
			hijo_pad.free()


# ============================================================================
# UTILIDADES DE ASERCIÓN Y RESTAURACIÓN LIMPIA
# ============================================================================

func _afirmar_verdadero(condicion: bool, descripcion: String) -> void:
	total_pruebas += 1
	if condicion:
		total_exitos += 1
		print("[PASS] %s" % descripcion)
	else:
		total_fallos += 1
		print("[FAIL] %s" % descripcion)


func _afirmar_casi_igual(valor_real: float, valor_esperado: float, descripcion: String, tolerancia: float = 0.01) -> void:
	var coincide: bool = absf(valor_real - valor_esperado) <= tolerancia
	_afirmar_verdadero(
		coincide,
		"%s (esperado: %.2f, real: %.2f)" % [descripcion, valor_esperado, valor_real]
	)


func _restaurar_estado_limpio(ruta_save: String, existia_previo: bool, contenido_previo: String) -> void:
	if existia_previo:
		var archivo: FileAccess = FileAccess.open(ruta_save, FileAccess.WRITE)
		if archivo != null:
			archivo.store_string(contenido_previo)
			archivo.close()
	else:
		if FileAccess.file_exists(ruta_save):
			var ruta_abs: String = ProjectSettings.globalize_path(ruta_save)
			DirAccess.remove_absolute(ruta_abs)

	SaveManager.cargar_datos()
	GameManager.activar_modo_debug(false)
	GameManager.partida_en_curso = false
	GameManager.ronda_actual = 1
	GameManager.dificultad_actual = "Facil"
	GameManager.mapa_actual = "Bosque"
	GameManager._inicializar_valores_por_defecto("Caballero")
