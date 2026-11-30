extends Node
## Orquestador del estado de incursión, temporizador, combo, experiencia, mejoras y flujo de guardado.

const DURACION_COMBO_MAX: float = 4.0
const INTERVALO_NIVELES_VIDA_EXTRA: int = 5
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/main/MainMenu.tscn"

const DEFINICION_MEJORAS_NIVEL: Dictionary = {
	"vida": "+20 de Salud Máxima y cura +20 HP",
	"energia": "+15 de Energía Máxima y +1 regeneración/seg",
	"mana": "+25 de Maná Máximo y +2 regeneración/seg",
	"berserker": "+2.0 segundos adicionales a la duración del Berserker",
	"dano": "+5% de daño global para todas las armas",
	"regeneracion": "+0.8 HP/s Regeneración pasiva",
	"dash_extra": "+1 Carga de Dash adicional",
	"salto_extra": "+1 Salto en el aire adicional",
	"vida_extra": "Otorga 1 vida extra para revivir en el acto",
}

var mapa_actual: String = "Bosque"
var dificultad_actual: String = "Facil"
var ronda_actual: int = 1
var jefes_derrotados_en_incursion: int = 0
var tiempo_partida_segundos: float = 0.0
var partida_en_curso: bool = false

var clase_actual: String = "Caballero"
var clase_seleccionada: String:
	get:
		return clase_actual
	set(valor):
		clase_actual = valor
var nivel_actual: int = 1
var xp_actual: int = 0
var xp_total_acumulada: int = 0
var puntos_mejora_disponibles: int = 0

var combo_actual: int = 0
var combo_maximo: int = 0
var tiempo_restante_combo: float = 0.0

var estadisticas_jugador: Dictionary = {}
var arma_principal_equipada: WeaponData = null
var arma_secundaria_equipada: WeaponData = null
var hechizos_obtenidos: Array[String] = []
var semilla_mapa_actual: int = 0
var rng_mapa: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_progresion: RandomNumberGenerator = RandomNumberGenerator.new()
var snapshot_instante_guardado: Dictionary = {}

var modo_debug_activo: bool = false
var debug_vida_infinita: bool = false
var debug_vuelo_activo: bool = false
var debug_enemigos_pacificos: bool = false
var debug_permitir_gasto_recursos_modo_dios: bool = false

var _capa_filtro_visual: CanvasLayer = null
var _rect_filtro_visual: ColorRect = null
var _material_filtro_visual: ShaderMaterial = null
var modo_filtro_visual_actual: int = 0


func _ready() -> void:
	_inicializar_valores_por_defecto("Caballero")
	_construir_capa_filtro_visual()
	aplicar_filtro_visual_escena(UIKit.obtener_indice_filtro_visual())


func _process(delta: float) -> void:
	_actualizar_visibilidad_filtro_visual()

	if not partida_en_curso:
		return

	tiempo_partida_segundos += delta

	if tiempo_restante_combo > 0.0:
		tiempo_restante_combo = maxf(0.0, tiempo_restante_combo - delta)
		if tiempo_restante_combo <= 0.0:
			combo_actual = 0
			SignalBus.combo_actualizado.emit(combo_actual, 0.0)
		else:
			SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)


func _construir_capa_filtro_visual() -> void:
	if _capa_filtro_visual != null and is_instance_valid(_capa_filtro_visual):
		return

	_capa_filtro_visual = CanvasLayer.new()
	_capa_filtro_visual.name = "VisualStyleFilterLayer"
	_capa_filtro_visual.layer = 0
	_capa_filtro_visual.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_capa_filtro_visual)

	_rect_filtro_visual = ColorRect.new()
	_rect_filtro_visual.name = "VisualStyleFilterRect"
	_rect_filtro_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect_filtro_visual.visible = false
	_capa_filtro_visual.add_child(_rect_filtro_visual)
	_rect_filtro_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var shader_filtro: Shader = Shader.new()
	shader_filtro.code = """
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform int filter_mode = 0; // 0: off, 1: pixel, 2: cel/animacion, 3: animacion + pixel
uniform float pixel_size = 3.0;
uniform float color_steps = 6.0;
uniform float edge_threshold = 0.16;
uniform float edge_strength = 0.72;
uniform vec3 ink_color = vec3(0.07, 0.06, 0.10);

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 cuantizar_cel(vec3 col, float pasos) {
	float lum = max(luma(col), 0.0001);
	float lum_q = floor(lum * pasos + 0.5) / pasos;
	vec3 cel = col * (lum_q / lum);
	float gris = luma(cel);
	cel = mix(vec3(gris), cel, 1.12);
	return clamp(cel, 0.0, 1.0);
}

void fragment() {
	vec2 tex_size = vec2(textureSize(screen_texture, 0));
	vec2 safe_size = max(tex_size, vec2(1.0));
	vec2 uv = SCREEN_UV;
	vec2 paso_uv = 1.0 / safe_size;

	if (filter_mode == 1 || filter_mode == 3) {
		vec2 celda = max(vec2(pixel_size), vec2(1.0));
		uv = (floor(uv * safe_size / celda) + 0.5) * celda / safe_size;
		paso_uv = celda / safe_size;
	}

	vec3 col = texture(screen_texture, uv).rgb;

	if (filter_mode == 1) {
		// Pixelado retro con cuantización suave de paleta
		vec3 retro = floor(col * 20.0 + 0.5) / 20.0;
		COLOR = vec4(retro, 1.0);
	} else if (filter_mode == 2 || filter_mode == 3) {
		// Detección de bordes Sobel 3x3 sobre luminancia + crominancia (sin depth buffer)
		vec3 tl = texture(screen_texture, uv + vec2(-paso_uv.x, -paso_uv.y)).rgb;
		vec3 tc = texture(screen_texture, uv + vec2(0.0, -paso_uv.y)).rgb;
		vec3 tr = texture(screen_texture, uv + vec2(paso_uv.x, -paso_uv.y)).rgb;
		vec3 ml = texture(screen_texture, uv + vec2(-paso_uv.x, 0.0)).rgb;
		vec3 mr = texture(screen_texture, uv + vec2(paso_uv.x, 0.0)).rgb;
		vec3 bl = texture(screen_texture, uv + vec2(-paso_uv.x, paso_uv.y)).rgb;
		vec3 bc = texture(screen_texture, uv + vec2(0.0, paso_uv.y)).rgb;
		vec3 br = texture(screen_texture, uv + vec2(paso_uv.x, paso_uv.y)).rgb;

		vec3 gx = -tl - 2.0 * ml - bl + tr + 2.0 * mr + br;
		vec3 gy = -tl - 2.0 * tc - tr + bl + 2.0 * bc + br;
		float borde_grad = length(gx) + length(gy);
		float borde = smoothstep(edge_threshold, edge_threshold + 0.18, borde_grad);

		vec3 cel = cuantizar_cel(col, color_steps);
		vec3 final_col = mix(cel, ink_color, borde * edge_strength);
		COLOR = vec4(final_col, 1.0);
	} else {
		COLOR = vec4(col, 1.0);
	}
}
"""
	_material_filtro_visual = ShaderMaterial.new()
	_material_filtro_visual.shader = shader_filtro
	_material_filtro_visual.set_shader_parameter("filter_mode", modo_filtro_visual_actual)
	_rect_filtro_visual.material = _material_filtro_visual


func _escena_actual_es_mundo_3d() -> bool:
	var arbol: SceneTree = get_tree()
	return arbol != null and arbol.current_scene is Node3D


func _actualizar_visibilidad_filtro_visual() -> void:
	if _rect_filtro_visual == null or not is_instance_valid(_rect_filtro_visual):
		return
	_rect_filtro_visual.visible = (modo_filtro_visual_actual > 0 and _escena_actual_es_mundo_3d())


func notificar_inspectores_filtro_visual() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var escena_actual: Node = arbol.current_scene
	if escena_actual != null and is_instance_valid(escena_actual) and escena_actual.has_method("sincronizar_filtro_visual_inspector"):
		escena_actual.call("sincronizar_filtro_visual_inspector")
	for nodo_menu: Node in arbol.get_nodes_in_group(&"ui_main_menu_inspector"):
		if nodo_menu != null and is_instance_valid(nodo_menu) and nodo_menu != escena_actual and nodo_menu.has_method("sincronizar_filtro_visual_inspector"):
			nodo_menu.call("sincronizar_filtro_visual_inspector")


func aplicar_filtro_visual_escena(modo: int) -> void:
	modo_filtro_visual_actual = clampi(modo, 0, 3)
	if _material_filtro_visual != null:
		_material_filtro_visual.set_shader_parameter("filter_mode", modo_filtro_visual_actual)
	_actualizar_visibilidad_filtro_visual()
	notificar_inspectores_filtro_visual()


func configurar_semilla_partida(nueva_semilla: int) -> void:
	if nueva_semilla == 0:
		randomize()
		semilla_mapa_actual = abs(int(Time.get_ticks_usec()) ^ randi()) + 1
	else:
		semilla_mapa_actual = maxi(1, abs(nueva_semilla))
	rng_mapa.seed = int(semilla_mapa_actual) ^ 0x1A2B3C4D
	rng_progresion.seed = int(semilla_mapa_actual) ^ 0x5E6F7A8B


static func convertir_texto_a_semilla(texto_semilla: String) -> int:
	if texto_semilla.strip_edges().is_empty():
		return 0
	if texto_semilla.strip_edges().is_valid_int():
		return maxi(1, abs(texto_semilla.strip_edges().to_int()))
	return maxi(1, abs(texto_semilla.strip_edges().hash()))


func tiene_snapshot_instante_pendiente() -> bool:
	return not snapshot_instante_guardado.is_empty() and bool(snapshot_instante_guardado.get("activo", false))


func iniciar_nueva_incursion(clase: String, mapa: String, dificultad: String, semilla_opcional: int = 0) -> void:
	var clase_valida: String = clase if CombatDatabase.CLASES_BASE.has(clase) else "Caballero"
	var mapas_validos: Array[String] = ["Bosque", "Montanas", "Volcan"]
	var mapa_valido: String = mapa if mapas_validos.has(mapa) else "Bosque"
	var dif_valida: String = dificultad if CombatDatabase.DIFICULTADES.has(dificultad) else "Facil"

	clase_actual = clase_valida
	mapa_actual = mapa_valido
	dificultad_actual = dif_valida
	ronda_actual = 1
	jefes_derrotados_en_incursion = 0
	tiempo_partida_segundos = 0.0
	partida_en_curso = true

	nivel_actual = 1
	xp_actual = 0
	xp_total_acumulada = 0
	puntos_mejora_disponibles = 0

	combo_actual = 0
	combo_maximo = 0
	tiempo_restante_combo = 0.0

	configurar_semilla_partida(semilla_opcional)
	snapshot_instante_guardado.clear()

	_inicializar_valores_por_defecto(clase_actual)

	var estado_inicial: Dictionary = construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(estado_inicial)
	snapshot_instante_guardado.clear()

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func restaurar_incursion_guardada(datos: Dictionary) -> void:
	mapa_actual = str(datos.get("mapa", "Bosque"))
	dificultad_actual = str(datos.get("dificultad", "Facil"))
	ronda_actual = maxi(1, int(datos.get("ronda_alcanzada", 1)))
	jefes_derrotados_en_incursion = int(datos.get("jefes_derrotados", 0))
	tiempo_partida_segundos = maxf(0.0, float(datos.get("tiempo_exacto_float", datos.get("tiempo_partida_segundos", 0.0))))
	configurar_semilla_partida(int(datos.get("semilla_mapa", 0)))

	var personaje_raw: Variant = datos.get("personaje", {})
	var dict_personaje: Dictionary = {}
	if personaje_raw is Dictionary:
		dict_personaje = personaje_raw

	var clase_guardada: String = str(dict_personaje.get("clase", "Caballero"))
	clase_actual = clase_guardada if CombatDatabase.CLASES_BASE.has(clase_guardada) else "Caballero"
	_inicializar_valores_por_defecto(clase_actual)

	nivel_actual = maxi(1, int(dict_personaje.get("nivel", dict_personaje.get("nivel_alcanzado", 1))))
	xp_actual = maxi(0, int(dict_personaje.get("xp_actual", 0)))
	xp_total_acumulada = maxi(0, int(dict_personaje.get("xp_total_acumulada", dict_personaje.get("xp_total", 0))))
	puntos_mejora_disponibles = maxi(0, int(dict_personaje.get("puntos_mejora_disponibles", 0)))
	combo_maximo = maxi(0, int(dict_personaje.get("combo_maximo", 0)))
	combo_actual = 0
	tiempo_restante_combo = 0.0

	var snap_raw: Variant = datos.get("estado_exacto_incursion", {})
	if snap_raw is Dictionary and not (snap_raw as Dictionary).is_empty():
		snapshot_instante_guardado = (snap_raw as Dictionary).duplicate(true)
		snapshot_instante_guardado["activo"] = true
		combo_actual = int(snapshot_instante_guardado.get("combo_actual", 0))
		tiempo_restante_combo = float(snapshot_instante_guardado.get("tiempo_restante_combo", 0.0))
	else:
		snapshot_instante_guardado.clear()

	var fuente_stats: Dictionary = dict_personaje
	var sub_stats_raw: Variant = dict_personaje.get("estadisticas_finales", dict_personaje.get("estadisticas", null))
	if sub_stats_raw is Dictionary:
		fuente_stats = sub_stats_raw

	estadisticas_jugador["vida_max"] = float(fuente_stats.get("vida_max", estadisticas_jugador["vida_max"]))
	estadisticas_jugador["energia_max"] = float(fuente_stats.get("energia_max", estadisticas_jugador["energia_max"]))
	estadisticas_jugador["mana_max"] = float(fuente_stats.get("mana_max", estadisticas_jugador["mana_max"]))
	estadisticas_jugador["multiplicador_dano"] = float(fuente_stats.get("multiplicador_dano", estadisticas_jugador["multiplicador_dano"]))
	estadisticas_jugador["duracion_berserker_extra"] = float(fuente_stats.get("duracion_berserker_extra", 0.0))
	estadisticas_jugador["vidas_extra_disponibles"] = int(fuente_stats.get("vidas_extra_disponibles", 0))
	estadisticas_jugador["vidas_extra_usadas"] = int(fuente_stats.get("vidas_extra_usadas", 0))
	estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = int(fuente_stats.get("ultimo_nivel_compra_vida_extra", 0))
	estadisticas_jugador["cargas_dash_extra"] = int(fuente_stats.get("cargas_dash_extra", 0))
	estadisticas_jugador["saltos_aire_extra"] = int(fuente_stats.get("saltos_aire_extra", 0))
	var default_regen: float = float(CombatDatabase.obtener_stats_clase(clase_actual).get("regen_salud", 1.5))
	estadisticas_jugador["regen_salud_seg"] = float(fuente_stats.get("regen_salud_seg", default_regen))
	var niveles_guardados: Variant = fuente_stats.get("niveles_mejoras", null)
	if niveles_guardados is Dictionary:
		estadisticas_jugador["niveles_mejoras"] = (niveles_guardados as Dictionary).duplicate(true)
	else:
		estadisticas_jugador["niveles_mejoras"] = {
			"vida": 0,
			"energia": 0,
			"dano": 0,
			"mana": 0,
			"berserker": 0,
			"regeneracion": 0,
			"dash_extra": 0,
			"salto_extra": 0,
			"vida_extra": 0,
		}

	var equip_raw: Variant = datos.get("equipamiento", {})
	if equip_raw is Dictionary:
		var dict_equip: Dictionary = equip_raw
		var principal_raw: Variant = dict_equip.get("arma_principal", null)
		if principal_raw is Dictionary:
			var dict_principal: Dictionary = principal_raw
			arma_principal_equipada = CombatDatabase.reconstruir_arma_desde_dict(dict_principal)

		var secundaria_raw: Variant = dict_equip.get("arma_secundaria", null)
		if secundaria_raw is Dictionary:
			var dict_secundaria: Dictionary = secundaria_raw
			arma_secundaria_equipada = CombatDatabase.reconstruir_arma_desde_dict(dict_secundaria)

	if clase_actual == "Hechicero":
		arma_secundaria_equipada = null

	hechizos_obtenidos.clear()
	var hechizos_raw: Variant = datos.get("hechizos_obtenidos", [])
	if hechizos_raw is Array:
		var arreglo_hechizos: Array = hechizos_raw
		for item: Variant in arreglo_hechizos:
			var id_hechizo: String = str(item)
			if not id_hechizo.is_empty():
				hechizos_obtenidos.append(id_hechizo)

	partida_en_curso = true
	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func registrar_dano_infligido() -> void:
	tiempo_restante_combo = DURACION_COMBO_MAX
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)


func registrar_baja_enemiga(stats: EnemyStats, en_aire: bool) -> void:
	if stats == null:
		return

	combo_actual += 1
	if combo_actual > combo_maximo:
		combo_maximo = combo_actual
	tiempo_restante_combo = DURACION_COMBO_MAX
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)

	var mult_dif: float = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	var xp_ganada: int = CombatDatabase.calcular_xp_baja(stats.xp_base, combo_actual, en_aire, mult_dif)
	xp_actual += xp_ganada
	xp_total_acumulada += xp_ganada

	var xp_requerida: int = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)
	while xp_actual >= xp_requerida:
		xp_actual -= xp_requerida
		nivel_actual += 1
		puntos_mejora_disponibles += 1
		SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
		xp_requerida = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)

	SignalBus.experiencia_ganada.emit(xp_ganada, xp_actual, xp_requerida)


func ganar_experiencia_directa(xp_base: int) -> int:
	if xp_base <= 0:
		return 0

	var mult_dif: float = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	var xp_ganada: int = maxi(1, int(round(float(xp_base) * mult_dif)))
	xp_actual += xp_ganada
	xp_total_acumulada += xp_ganada

	var xp_requerida: int = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)
	while xp_actual >= xp_requerida:
		xp_actual -= xp_requerida
		nivel_actual += 1
		puntos_mejora_disponibles += 1
		SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
		xp_requerida = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)

	SignalBus.experiencia_ganada.emit(xp_ganada, xp_actual, xp_requerida)
	return xp_ganada


func _transferir_progresion_arma(origen: Variant, destino: Variant) -> void:
	if origen == null or destino == null:
		return

	var niv: int = 1
	var b_dano: float = 0.0
	var b_vel: float = 0.0
	var elem: Dictionary = {}

	if origen is WeaponData:
		var w_orig: WeaponData = origen as WeaponData
		niv = w_orig.nivel
		b_dano = w_orig.bonus_dano_pct
		b_vel = w_orig.bonus_velocidad_pct
		elem = w_orig.efectos_elementales.duplicate(true)
	elif origen is Dictionary:
		var d_orig: Dictionary = origen as Dictionary
		niv = int(d_orig.get("nivel", 1))
		b_dano = float(d_orig.get("bonus_dano_pct", 0.0))
		b_vel = float(d_orig.get("bonus_velocidad_pct", 0.0))
		elem = (d_orig.get("efectos_elementales", {}) as Dictionary).duplicate(true)

	if destino is WeaponData:
		var w_dest: WeaponData = destino as WeaponData
		w_dest.nivel = niv
		w_dest.bonus_dano_pct = b_dano
		w_dest.bonus_velocidad_pct = b_vel
		w_dest.efectos_elementales = elem
	elif destino is Dictionary:
		var d_dest: Dictionary = destino as Dictionary
		d_dest["nivel"] = niv
		d_dest["bonus_dano_pct"] = b_dano
		d_dest["bonus_velocidad_pct"] = b_vel
		d_dest["efectos_elementales"] = elem


func equipar_arma_nueva(nueva_arma: WeaponData) -> void:
	if nueva_arma == null:
		return

	if clase_actual == "Hechicero":
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
		nueva_arma.slot = "Principal"
		arma_principal_equipada = nueva_arma
		arma_secundaria_equipada = null
	elif nueva_arma.slot == "Principal":
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
		arma_principal_equipada = nueva_arma
	elif nueva_arma.slot == "Secundaria":
		if arma_secundaria_equipada != null:
			_transferir_progresion_arma(arma_secundaria_equipada, nueva_arma)
		arma_secundaria_equipada = nueva_arma
	else:
		if clase_actual == "Barbaro":
			if arma_principal_equipada != null:
				_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
			nueva_arma.slot = "Principal"
			arma_principal_equipada = nueva_arma
		else:
			if arma_secundaria_equipada != null:
				_transferir_progresion_arma(arma_secundaria_equipada, nueva_arma)
			nueva_arma.slot = "Secundaria"
			arma_secundaria_equipada = nueva_arma

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func aprender_hechizo(id_hechizo: String) -> bool:
	if clase_actual == "Barbaro":
		return false
	if id_hechizo.is_empty() or not CombatDatabase.CATALOGO_HECHIZOS.has(id_hechizo):
		return false
	if hechizos_obtenidos.has(id_hechizo):
		return false

	hechizos_obtenidos.append(id_hechizo)
	var idx_nuevo: int = hechizos_obtenidos.size() - 1
	var datos_hechizo: SpellData = CombatDatabase.obtener_hechizo(id_hechizo)
	if idx_nuevo == 0:
		SignalBus.hechizo_seleccionado.emit(datos_hechizo, 0)
	return true


func aplicar_mejora_personaje(tipo_mejora: String) -> bool:
	if puntos_mejora_disponibles <= 0:
		return false

	var clave_nivel: String = tipo_mejora
	match tipo_mejora:
		"vida":
			estadisticas_jugador["vida_max"] = float(estadisticas_jugador.get("vida_max", 100.0)) + 20.0
		"energia":
			estadisticas_jugador["energia_max"] = float(estadisticas_jugador.get("energia_max", 100.0)) + 20.0
		"dano":
			estadisticas_jugador["multiplicador_dano"] = float(estadisticas_jugador.get("multiplicador_dano", 1.0)) + 0.15
		"regeneracion":
			estadisticas_jugador["regen_salud_seg"] = float(estadisticas_jugador.get("regen_salud_seg", 1.5)) + 0.8
		"dash_extra":
			estadisticas_jugador["cargas_dash_extra"] = int(estadisticas_jugador.get("cargas_dash_extra", 0)) + 1
		"salto_extra":
			estadisticas_jugador["saltos_aire_extra"] = int(estadisticas_jugador.get("saltos_aire_extra", 0)) + 1
		"berserker", "especial_clase", "duracion_berserker":
			if clase_actual != "Barbaro":
				return false
			clave_nivel = "berserker"
			estadisticas_jugador["duracion_berserker_extra"] = float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)) + 2.5
		"mana":
			if clase_actual == "Barbaro":
				return false
			estadisticas_jugador["mana_max"] = float(estadisticas_jugador.get("mana_max", 100.0)) + 25.0
		"vida_extra":
			if not puede_comprar_vida_extra():
				return false
			estadisticas_jugador["vidas_extra_disponibles"] = int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) + 1
			estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = nivel_actual
		_:
			return false

	var dict_niveles: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
	dict_niveles[clave_nivel] = int(dict_niveles.get(clave_nivel, 0)) + 1
	estadisticas_jugador["niveles_mejoras"] = dict_niveles

	puntos_mejora_disponibles -= 1
	return true


func obtener_nivel_mejora_personaje(tipo_mejora: String) -> int:
	var clave: String = "berserker" if (tipo_mejora == "especial_clase" or tipo_mejora == "duracion_berserker") else tipo_mejora
	var niveles: Variant = estadisticas_jugador.get("niveles_mejoras", {})
	if niveles is Dictionary:
		return int((niveles as Dictionary).get(clave, 0))
	return 0


func puede_comprar_vida_extra() -> bool:
	var ultimo_nivel: int = int(estadisticas_jugador.get("ultimo_nivel_compra_vida_extra", 0))
	if ultimo_nivel <= 0:
		return true
	return (nivel_actual - ultimo_nivel) >= INTERVALO_NIVELES_VIDA_EXTRA


func tiene_vida_extra_disponible() -> bool:
	return int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) > 0


func consumir_vida_extra() -> bool:
	var disponibles: int = int(estadisticas_jugador.get("vidas_extra_disponibles", 0))
	if disponibles <= 0:
		return false
	estadisticas_jugador["vidas_extra_disponibles"] = disponibles - 1
	estadisticas_jugador["vidas_extra_usadas"] = int(estadisticas_jugador.get("vidas_extra_usadas", 0)) + 1
	SignalBus.jugador_revivido.emit()
	return true


func aplicar_mejora_arma(es_principal: bool, tipo_mejora: String) -> void:
	var arma: WeaponData = arma_principal_equipada if es_principal else arma_secundaria_equipada
	if arma == null:
		return

	match tipo_mejora:
		"velocidad":
			arma.bonus_velocidad_pct += 12
			arma.nivel += 1
		"dano":
			arma.bonus_dano_pct += 15
			arma.nivel += 1
		"elemental_aleatorio":
			var elementos: Array[String] = ["veneno", "electricidad", "fuego", "sangrado"]
			var indice: int = rng_progresion.randi() % elementos.size()
			var clave_elemento: String = elementos[indice]
			var stacks_actuales: int = int(arma.efectos_elementales.get(clave_elemento, 0))
			arma.efectos_elementales[clave_elemento] = stacks_actuales + 1
			arma.nivel += 1
		_:
			return

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func formatear_tiempo(segundos_totales: int) -> String:
	var limpios: int = maxi(0, segundos_totales)
	var minutos: int = int(float(limpios) / 60.0)
	var segundos: int = limpios % 60
	return "%02d:%02d" % [minutos, segundos]


func construir_diccionario_estado_actual(resultado: String = "EN_CURSO") -> Dictionary:
	var segundos_enteros: int = maxi(0, int(floor(tiempo_partida_segundos)))
	var registro: RunRecord = RunRecord.new()
	registro.id_partida = ""
	registro.resultado = resultado
	registro.ronda_alcanzada = ronda_actual
	registro.mapa = mapa_actual
	registro.dificultad = dificultad_actual
	registro.multiplicador_xp_dificultad = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	registro.tiempo_partida_segundos = segundos_enteros
	registro.tiempo_formateado = formatear_tiempo(segundos_enteros)

	var stats_finales: Dictionary = {
		"vida_max": float(estadisticas_jugador.get("vida_max", 100.0)),
		"energia_max": float(estadisticas_jugador.get("energia_max", 100.0)),
		"mana_max": float(estadisticas_jugador.get("mana_max", 100.0)),
		"multiplicador_dano": float(estadisticas_jugador.get("multiplicador_dano", 1.0)),
		"duracion_berserker_extra": float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)),
		"vidas_extra_disponibles": int(estadisticas_jugador.get("vidas_extra_disponibles", 0)),
		"vidas_extra_usadas": int(estadisticas_jugador.get("vidas_extra_usadas", 0)),
		"ultimo_nivel_compra_vida_extra": int(estadisticas_jugador.get("ultimo_nivel_compra_vida_extra", 0)),
		"cargas_dash_extra": int(estadisticas_jugador.get("cargas_dash_extra", 0)),
		"saltos_aire_extra": int(estadisticas_jugador.get("saltos_aire_extra", 0)),
		"regen_salud_seg": float(estadisticas_jugador.get("regen_salud_seg", 1.5)),
		"niveles_mejoras": (estadisticas_jugador.get("niveles_mejoras", {}) as Dictionary).duplicate(true),
	}

	registro.personaje = {
		"clase": clase_actual,
		"nivel": nivel_actual,
		"nivel_alcanzado": nivel_actual,
		"xp_actual": xp_actual,
		"xp_total": xp_total_acumulada,
		"xp_total_acumulada": xp_total_acumulada,
		"puntos_mejora_disponibles": puntos_mejora_disponibles,
		"combo_maximo": combo_maximo,
		"estadisticas_finales": stats_finales.duplicate(true),
		"vida_max": float(stats_finales["vida_max"]),
		"energia_max": float(stats_finales["energia_max"]),
		"mana_max": float(stats_finales["mana_max"]),
		"multiplicador_dano": float(stats_finales["multiplicador_dano"]),
		"duracion_berserker_extra": float(stats_finales["duracion_berserker_extra"]),
		"vidas_extra_disponibles": int(stats_finales["vidas_extra_disponibles"]),
		"vidas_extra_usadas": int(stats_finales["vidas_extra_usadas"]),
		"ultimo_nivel_compra_vida_extra": int(stats_finales["ultimo_nivel_compra_vida_extra"]),
		"cargas_dash_extra": int(stats_finales["cargas_dash_extra"]),
		"saltos_aire_extra": int(stats_finales["saltos_aire_extra"]),
		"regen_salud_seg": float(stats_finales["regen_salud_seg"]),
		"niveles_mejoras": (stats_finales["niveles_mejoras"] as Dictionary).duplicate(true),
	}

	var dict_principal: Dictionary = arma_principal_equipada.to_dict() if arma_principal_equipada != null else {}
	var dict_secundaria: Dictionary = arma_secundaria_equipada.to_dict() if arma_secundaria_equipada != null else {}
	registro.equipamiento = {
		"arma_principal": dict_principal,
		"arma_secundaria": dict_secundaria,
	}

	var copia_hechizos: Array[String] = []
	for h: String in hechizos_obtenidos:
		copia_hechizos.append(h)
	registro.hechizos_obtenidos = copia_hechizos

	var dict_estado: Dictionary = registro.to_dict()
	dict_estado["tiempo_exacto_float"] = tiempo_partida_segundos
	dict_estado["semilla_mapa"] = semilla_mapa_actual
	dict_estado["jefes_derrotados"] = jefes_derrotados_en_incursion
	if resultado == "EN_CURSO":
		var snap_actual: Dictionary = _capturar_snapshot_instante_escena()
		if not snap_actual.is_empty():
			snapshot_instante_guardado = snap_actual
		dict_estado["estado_exacto_incursion"] = snapshot_instante_guardado.duplicate(true)
	return dict_estado


func _capturar_snapshot_instante_escena() -> Dictionary:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return snapshot_instante_guardado.duplicate(true)

	var snap: Dictionary = {
		"activo": true,
		"combo_actual": combo_actual,
		"tiempo_restante_combo": tiempo_restante_combo,
	}

	var jug: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	for cand_j: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if cand_j is PlayerBase and is_instance_valid(cand_j) and not cand_j.is_queued_for_deletion():
			jug = cand_j
	if jug is PlayerBase and is_instance_valid(jug):
		snap["jugador"] = (jug as PlayerBase).exportar_estado_exacto_jugador()

	var wave_mgr: Node = null
	if arbol.current_scene != null and is_instance_valid(arbol.current_scene):
		wave_mgr = arbol.current_scene.find_child("WaveManager", true, false)
	if (wave_mgr == null or wave_mgr.is_queued_for_deletion()) and arbol.root != null:
		var candidatos_wm: Array[Node] = arbol.root.find_children("*", "WaveManager", true, false)
		for cand: Node in candidatos_wm:
			if is_instance_valid(cand) and not cand.is_queued_for_deletion():
				wave_mgr = cand
	if wave_mgr != null and is_instance_valid(wave_mgr) and wave_mgr.has_method("exportar_estado_oleada_exacto"):
		var estado_wm: Variant = wave_mgr.call("exportar_estado_oleada_exacto")
		if estado_wm is Dictionary:
			snap["oleada"] = (estado_wm as Dictionary).duplicate(true)

	var lista_nodos_mapa: Array[Dictionary] = []
	for nodo_int: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
		if nodo_int is WeaponUpgradeNode and is_instance_valid(nodo_int) and not nodo_int.is_queued_for_deletion():
			var w_nodo: WeaponUpgradeNode = nodo_int as WeaponUpgradeNode
			lista_nodos_mapa.append({
				"tipo_nodo": w_nodo.tipo_nodo,
				"pos": [w_nodo.global_position.x, w_nodo.global_position.y, w_nodo.global_position.z],
				"recolectado": not w_nodo.esta_disponible(),
				"tiempo_restante": w_nodo.tiempo_restante_reaparicion,
				"id_arma_pedestal": w_nodo.id_arma_pedestal,
			})
	snap["nodos_mapa"] = lista_nodos_mapa

	return snap


func guardar_y_salir_al_menu() -> void:
	var estado_actual: Dictionary = construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(estado_actual)
	partida_en_curso = false
	combo_actual = 0
	tiempo_restante_combo = 0.0

	if get_tree() != null:
		get_tree().paused = false
		if ResourceLoader.exists(ESCENA_MENU_PRINCIPAL):
			get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)


func registrar_jefe_ciclo_superado(ronda_superada: int) -> Dictionary:
	ronda_actual = maxi(ronda_actual, ronda_superada)
	var ciclo: int = maxi(1, int(ronda_superada / 10.0))
	jefes_derrotados_en_incursion = maxi(jefes_derrotados_en_incursion, ciclo)
	var resumen: Dictionary = construir_diccionario_estado_actual("VICTORIA")
	if snapshot_instante_guardado.has("oleada"):
		snapshot_instante_guardado.erase("oleada")
	SaveManager.guardar_partida_activa(construir_diccionario_estado_actual("EN_CURSO"))
	return resumen


func finalizar_incursion(victoria: bool) -> void:
	# Idempotente: una incursión ya cerrada (victoria o derrota) no vuelve a registrarse en el Museo.
	if not partida_en_curso:
		return

	partida_en_curso = false
	combo_actual = 0
	tiempo_restante_combo = 0.0

	var etiqueta_resultado: String = "VICTORIA" if victoria else "DERROTA"
	var registro_final: Dictionary = construir_diccionario_estado_actual(etiqueta_resultado)
	SaveManager.registrar_partida_museo(registro_final)
	SignalBus.incursion_finalizada.emit(victoria, registro_final)


func _inicializar_valores_por_defecto(nombre_clase: String) -> void:
	clase_actual = nombre_clase
	var stats_base: Dictionary = CombatDatabase.obtener_stats_clase(nombre_clase)
	var tipo_recurso_clase: String = str(stats_base.get("tipo_recurso", "Mana"))
	var mana_inicial: float = float(stats_base.get("recurso_especial", 100.0)) if tipo_recurso_clase == "Mana" else 0.0

	estadisticas_jugador = {
		"vida_max": float(stats_base.get("vida", 100.0)),
		"energia_max": float(stats_base.get("energia", 100.0)),
		"mana_max": mana_inicial,
		"multiplicador_dano": float(stats_base.get("mult_ataque", 1.0)),
		"duracion_berserker_extra": 0.0,
		"vidas_extra_disponibles": 0,
		"vidas_extra_usadas": 0,
		"ultimo_nivel_compra_vida_extra": 0,
		"cargas_dash_extra": 0,
		"saltos_aire_extra": 0,
		"regen_salud_seg": float(stats_base.get("regen_salud", 1.5)),
		"niveles_mejoras": {
			"vida": 0,
			"energia": 0,
			"dano": 0,
			"mana": 0,
			"berserker": 0,
			"regeneracion": 0,
			"dash_extra": 0,
			"salto_extra": 0,
			"vida_extra": 0,
		},
	}

	var id_principal: String = str(stats_base.get("arma_principal_inicial", "espada_escudo_inicial"))
	var id_secundaria: String = str(stats_base.get("arma_secundaria_inicial", "arco_normal"))
	arma_principal_equipada = CombatDatabase.crear_arma(id_principal)
	if id_secundaria.is_empty():
		arma_secundaria_equipada = null
	else:
		arma_secundaria_equipada = CombatDatabase.crear_arma(id_secundaria)

	if nombre_clase == "Hechicero":
		hechizos_obtenidos = ["curacion", "congelar_enemigos", "efecto_aleatorio"]
		SignalBus.hechizo_seleccionado.emit(CombatDatabase.obtener_hechizo(hechizos_obtenidos[0]), 0)
	else:
		hechizos_obtenidos = []


# ============================================================================
# API DE MODO DEBUG Y SANDBOX EN VIVO (FASE 9.2)
# ============================================================================

func _obtener_jugador_activo_escena() -> PlayerBase:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	for cand: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if cand is PlayerBase and is_instance_valid(cand) and not cand.is_queued_for_deletion():
			return cand as PlayerBase
	return null


func debe_ignorar_gasto_recursos_debug() -> bool:
	return modo_debug_activo and debug_vida_infinita and not debug_permitir_gasto_recursos_modo_dios


func activar_modo_debug(activo: bool = true) -> void:
	modo_debug_activo = activo
	debug_vida_infinita = activo
	if not activo:
		debug_vuelo_activo = false
		debug_enemigos_pacificos = false
		debug_permitir_gasto_recursos_modo_dios = false
	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null and jug.has_method("sincronizar_estado_debug"):
		jug.call("sincronizar_estado_debug")


func debug_mejorar_estadistica_directa(tipo_mejora: String, cantidad: float = 1.0) -> void:
	var pasadas: int = maxi(1, int(round(cantidad)))
	if tipo_mejora == "dano_base":
		estadisticas_jugador["dano_base"] = float(estadisticas_jugador.get("dano_base", 0.0)) + cantidad
	elif tipo_mejora == "vida_extra":
		estadisticas_jugador["vidas_extra_disponibles"] = int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) + pasadas
		estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = nivel_actual
		var dict_niv_ve: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
		dict_niv_ve["vida_extra"] = int(dict_niv_ve.get("vida_extra", 0)) + pasadas
		estadisticas_jugador["niveles_mejoras"] = dict_niv_ve
	else:
		for _i: int in range(pasadas):
			puntos_mejora_disponibles += 1
			var aplicado: bool = aplicar_mejora_personaje(tipo_mejora)
			if not aplicado:
				puntos_mejora_disponibles = maxi(0, puntos_mejora_disponibles - 1)
				if tipo_mejora == "mana":
					estadisticas_jugador["mana_max"] = float(estadisticas_jugador.get("mana_max", 100.0)) + 25.0
					var dn_m: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
					dn_m["mana"] = int(dn_m.get("mana", 0)) + 1
					estadisticas_jugador["niveles_mejoras"] = dn_m
				elif tipo_mejora == "berserker" or tipo_mejora == "especial_clase" or tipo_mejora == "duracion_berserker":
					estadisticas_jugador["duracion_berserker_extra"] = float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)) + 2.5
					var dn_b: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
					dn_b["berserker"] = int(dn_b.get("berserker", 0)) + 1
					estadisticas_jugador["niveles_mejoras"] = dn_b

	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null:
		jug.salud_max = float(estadisticas_jugador.get("vida_max", jug.salud_max))
		jug.salud_actual = jug.salud_max
		jug.energia_max = float(estadisticas_jugador.get("energia_max", jug.energia_max))
		jug.energia_actual = jug.energia_max
		if jug.tipo_recurso_especial == "Mana":
			jug.recurso_especial_max = maxf(25.0, float(estadisticas_jugador.get("mana_max", jug.recurso_especial_max)))
			jug.recurso_especial_actual = jug.recurso_especial_max
		jug.regen_salud_por_seg = float(estadisticas_jugador.get("regen_salud_seg", jug.regen_salud_por_seg))
		jug._recalcular_cargas_dash_maximas()
		jug.cargas_dash_actuales = jug.cargas_dash_max
		jug.recalcular_saltos_aire_maximos()
		jug.saltos_aire_restantes = jug.saltos_aire_max
		SignalBus.salud_cambiada.emit(jug.salud_actual, jug.salud_max)
		SignalBus.energia_cambiada.emit(jug.energia_actual, jug.energia_max)
		SignalBus.recurso_especial_cambiado.emit(jug.recurso_especial_actual, jug.recurso_especial_max, jug.tipo_recurso_especial)


func debug_subir_niveles(cantidad: int = 1) -> void:
	var inc: int = maxi(1, cantidad)
	nivel_actual += inc
	puntos_mejora_disponibles += inc
	SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func debug_equipar_arma_libre(id_arma: String, en_slot_principal: bool = true) -> bool:
	var id_resuelto: String = str(CombatDatabase.ALIASES_ARMAS.get(id_arma, id_arma))
	var nueva: WeaponData = null
	if CombatDatabase.CATALOGO_ARMAS.has(id_resuelto):
		nueva = CombatDatabase.crear_arma(id_resuelto)
	elif id_arma == "guadana":
		nueva = CombatDatabase.crear_arma("martillo_dos_manos")
		nueva.id = "guadana"
		nueva.nombre = "Guadaña"
	else:
		return false
	if en_slot_principal:
		nueva.slot = "Principal"
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva)
		arma_principal_equipada = nueva
	else:
		nueva.slot = "Secundaria"
		if arma_secundaria_equipada != null:
			_transferir_progresion_arma(arma_secundaria_equipada, nueva)
		arma_secundaria_equipada = nueva

	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null:
		if en_slot_principal:
			jug.usando_arma_principal = true
			jug.arma_activa = arma_principal_equipada
			jug.arma_secundaria_reserva = arma_secundaria_equipada
		else:
			if jug.usando_arma_principal:
				jug.arma_activa = arma_principal_equipada
				jug.arma_secundaria_reserva = arma_secundaria_equipada
			else:
				jug.arma_activa = arma_secundaria_equipada
				jug.arma_secundaria_reserva = arma_principal_equipada
		jug._actualizar_modelos_armas_3d()

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	return true


@warning_ignore("unused_parameter")
func debug_modificar_arma_activa(tipo_mod: String, _valor: float = 1.0) -> void:
	var jug: PlayerBase = _obtener_jugador_activo_escena()
	var arma_obj: WeaponData = null
	if jug != null and jug.arma_activa != null:
		arma_obj = jug.arma_activa
	else:
		arma_obj = arma_principal_equipada
	if arma_obj == null:
		return

	match tipo_mod:
		"dano":
			arma_obj.bonus_dano_pct += 15
			arma_obj.nivel += 1
		"velocidad":
			arma_obj.bonus_velocidad_pct += 12
			arma_obj.nivel += 1
		"veneno", "electricidad", "fuego", "sangrado":
			var actuales: int = int(arma_obj.efectos_elementales.get(tipo_mod, 0))
			arma_obj.efectos_elementales[tipo_mod] = actuales + 1
			arma_obj.nivel += 1
		_:
			return

	if jug != null:
		jug._actualizar_modelos_armas_3d()
	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func debug_desbloquear_hechizo_libre(id_hechizo: String = "TODOS") -> void:
	if id_hechizo == "TODOS":
		var todos: Array[String] = CombatDatabase.obtener_todos_ids_hechizos()
		for h_id: String in todos:
			if not hechizos_obtenidos.has(h_id):
				hechizos_obtenidos.append(h_id)
	elif CombatDatabase.CATALOGO_HECHIZOS.has(id_hechizo):
		if not hechizos_obtenidos.has(id_hechizo):
			hechizos_obtenidos.append(id_hechizo)

	if not hechizos_obtenidos.is_empty():
		SignalBus.hechizo_seleccionado.emit(CombatDatabase.obtener_hechizo(hechizos_obtenidos[0]), 0)


func debug_cambiar_dificultad_en_vivo(nueva_dificultad: String) -> void:
	if CombatDatabase.DIFICULTADES.has(nueva_dificultad):
		dificultad_actual = nueva_dificultad
