class_name DeathVictoryScreen
extends CanvasLayer
## Pantalla de muerte y victoria (Fase 7): resurrección con "Vida extra", registro único de derrota en el Museo,
## resumen de la incursión y navegación (reiniciar, menú principal, Museo).

enum Modo {
	OCULTO,
	MUERTE_PENDIENTE,
	DERROTA_DEFINITIVA,
	DECISION_JEFE,
	VICTORIA,
}

const TITULO_MUERTE: String = "MUERTE"
const TITULO_VICTORIA: String = "VICTORIA - ¡RONDA 10 SUPERADA!"

var modo_actual: Modo = Modo.OCULTO
var raiz_ui: Control = null
var etiqueta_titulo: Label = null
var etiqueta_subtitulo: Label = null
var etiqueta_resumen: Label = null
var boton_revivir: Button = null
var boton_rechazar_vida_extra: Button = null
var boton_reiniciar: Button = null
var boton_jugar_de_nuevo: Button = null
var boton_museo: Button = null
var boton_menu_principal: Button = null
var boton_continuar_rondas: Button = null
var boton_terminar_incursion_victoria: Button = null

var _derrota_registrada: bool = false
var _victoria_mostrada: bool = false
var _registro_final: Dictionary = {}
var _pauso_el_arbol: bool = false

var _velo_fondo: ColorRect = null
var _panel_principal: PanelContainer = null
var _panel_header: PanelContainer = null
var _tarjeta_resumen: PanelContainer = null


func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if not is_in_group(UIKit.GRUPO_PANTALLA_FINAL):
		add_to_group(UIKit.GRUPO_PANTALLA_FINAL)

	_construir_interfaz()

	SignalBus.jugador_sin_salud.connect(_on_jugador_sin_salud)
	SignalBus.incursion_finalizada.connect(_on_incursion_finalizada)
	if not SignalBus.jefe_ronda_superada.is_connected(_on_jefe_ronda_superada):
		SignalBus.jefe_ronda_superada.connect(_on_jefe_ronda_superada)


func _exit_tree() -> void:
	if _pauso_el_arbol and get_tree() != null:
		get_tree().paused = false
		_pauso_el_arbol = false


# ============================================================================
# API PÚBLICA
# ============================================================================

func esta_activa() -> bool:
	return visible and modo_actual != Modo.OCULTO


func obtener_registro_final() -> Dictionary:
	return _registro_final.duplicate(true)


func revivir_con_vida_extra() -> bool:
	## Consume 1 token de Vida extra, revive al jugador (100% salud + 3.0 s de invulnerabilidad) y reanuda la incursión.
	if modo_actual != Modo.MUERTE_PENDIENTE:
		return false
	if not GameManager.tiene_vida_extra_disponible():
		return false
	if not GameManager.consumir_vida_extra():
		return false

	var jugador: Node = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if jugador != null and jugador.has_method("revivir_con_vida_extra"):
		jugador.call("revivir_con_vida_extra")

	_ocultar_y_reanudar()
	return true


func aceptar_derrota() -> void:
	## Muerte definitiva: registra la derrota (una sola vez por incursión) y muestra el resumen final.
	if modo_actual != Modo.MUERTE_PENDIENTE and modo_actual != Modo.DERROTA_DEFINITIVA:
		return
	_registrar_derrota_definitiva()


func reiniciar_incursion() -> void:
	var clase: String = GameManager.clase_actual
	var mapa: String = GameManager.mapa_actual
	var dificultad: String = GameManager.dificultad_actual

	GameManager.iniciar_nueva_incursion(clase, mapa, dificultad)
	_liberar_pausa_y_raton(Input.MOUSE_MODE_CAPTURED)
	modo_actual = Modo.OCULTO
	visible = false

	var ruta_mapa: String = str(UIKit.RUTAS_MAPAS.get(GameManager.mapa_actual, UIKit.RUTAS_MAPAS["Bosque"]))
	get_tree().change_scene_to_file(ruta_mapa)


func ir_al_menu_principal() -> void:
	_liberar_pausa_y_raton(Input.MOUSE_MODE_VISIBLE)
	modo_actual = Modo.OCULTO
	visible = false
	get_tree().change_scene_to_file(UIKit.RUTA_MENU_PRINCIPAL)


func ir_al_museo() -> void:
	_liberar_pausa_y_raton(Input.MOUSE_MODE_VISIBLE)
	modo_actual = Modo.OCULTO
	visible = false
	get_tree().change_scene_to_file(UIKit.RUTA_MUSEO)


func continuar_rondas_infinitas() -> void:
	if modo_actual != Modo.DECISION_JEFE:
		return
	var jugador: Node = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER) if get_tree() != null else null
	if jugador != null:
		var hp_max: float = float(jugador.get("salud_max"))
		var en_max: float = float(jugador.get("energia_max"))
		if jugador.has_method("modificar_salud"):
			jugador.call("modificar_salud", hp_max)
		if jugador.has_method("modificar_energia"):
			jugador.call("modificar_energia", en_max)
	_ocultar_y_reanudar()
	SignalBus.decision_post_jefe_tomada.emit(true)


func terminar_incursion_con_victoria() -> void:
	if modo_actual != Modo.DECISION_JEFE:
		return
	SignalBus.decision_post_jefe_tomada.emit(false)
	if GameManager.partida_en_curso:
		GameManager.finalizar_incursion(true)


# ============================================================================
# SEÑALES
# ============================================================================

func _on_jugador_sin_salud(tiene_vida_extra: bool) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	if _victoria_mostrada or modo_actual == Modo.DERROTA_DEFINITIVA or modo_actual == Modo.VICTORIA:
		return

	_ocultar_panel_tabulador()
	_pausar_y_liberar_raton()
	modo_actual = Modo.MUERTE_PENDIENTE
	visible = true

	etiqueta_titulo.text = TITULO_MUERTE
	etiqueta_titulo.add_theme_color_override("font_color", UIKit.COLOR_PELIGRO)
	_aplicar_tema_modo(false)
	etiqueta_subtitulo.text = "Has caído en la Ronda %d" % GameManager.ronda_actual

	if tiene_vida_extra:
		var disponibles: int = int(GameManager.estadisticas_jugador.get("vidas_extra_disponibles", 0))
		etiqueta_resumen.text = "Tienes %d token(s) de Vida extra.\n¿Deseas consumir 1 para revivir con el 100%% de salud y 3.0 s de invulnerabilidad?" % disponibles
		_configurar_botones(true, true, false, false, false, false)
	else:
		etiqueta_resumen.text = "No tienes Vida extra disponible."
		_configurar_botones(false, false, false, false, false, false)
		_registrar_derrota_definitiva()


func _on_incursion_finalizada(victoria: bool, registro_partida: Dictionary) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return

	_registro_final = registro_partida.duplicate(true)

	if victoria:
		if modo_actual == Modo.DERROTA_DEFINITIVA:
			return
		_victoria_mostrada = true
		_ocultar_panel_tabulador()
		_pausar_y_liberar_raton()
		modo_actual = Modo.VICTORIA
		visible = true
		etiqueta_titulo.text = TITULO_VICTORIA
		etiqueta_titulo.add_theme_color_override("font_color", UIKit.COLOR_ORO)
		_aplicar_tema_modo(true)
		etiqueta_subtitulo.text = "¡Has completado la incursión!"
		etiqueta_resumen.text = _construir_resumen(registro_partida)
		_configurar_botones(false, false, false, true, true, true, false, false)
	else:
		if modo_actual == Modo.VICTORIA:
			return
		modo_actual = Modo.DERROTA_DEFINITIVA
		visible = true
		_pausar_y_liberar_raton()
		etiqueta_titulo.text = "%s - DERROTA" % TITULO_MUERTE
		etiqueta_titulo.add_theme_color_override("font_color", UIKit.COLOR_PELIGRO)
		_aplicar_tema_modo(false)
		etiqueta_subtitulo.text = "Incursión finalizada en la Ronda %d" % int(registro_partida.get("ronda_alcanzada", GameManager.ronda_actual))
		etiqueta_resumen.text = _construir_resumen(registro_partida)
		_configurar_botones(false, false, true, false, false, true, false, false)


func _on_jefe_ronda_superada(ronda_superada: int, ciclo_jefe: int, resumen_actual: Dictionary) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return

	if get_tree() != null:
		for n: Node in get_tree().get_nodes_in_group(UIKit.GRUPO_HUD):
			if n.has_method("cerrar_todos_los_modales_sin_restaurar"):
				n.call("cerrar_todos_los_modales_sin_restaurar")

	_ocultar_panel_tabulador()
	_pausar_y_liberar_raton()
	modo_actual = Modo.DECISION_JEFE
	_registro_final = resumen_actual.duplicate(true)
	visible = true

	etiqueta_titulo.text = "¡JEFE DERROTADO! - RONDA %d SUPERADA" % ronda_superada
	etiqueta_titulo.add_theme_color_override("font_color", UIKit.COLOR_ORO)
	_aplicar_tema_modo(true)
	etiqueta_subtitulo.text = "Ascensión de Jefe Nv.%d completada — ¿Deseas continuar la incursión o terminar aquí?" % ciclo_jefe
	etiqueta_resumen.text = _construir_resumen_puntuacion_jefe(resumen_actual, ronda_superada)

	if boton_continuar_rondas != null:
		boton_continuar_rondas.text = "Seguir con las rondas (Ir a Ronda %d)" % (ronda_superada + 1)

	_configurar_botones(false, false, false, false, false, false, true, true)


# ============================================================================
# LÓGICA INTERNA
# ============================================================================

func _registrar_derrota_definitiva() -> void:
	if _derrota_registrada:
		return
	_derrota_registrada = true

	# Solo se registra si la incursión sigue abierta (evita duplicar tras una victoria o una derrota previa).
	if GameManager.partida_en_curso:
		GameManager.finalizar_incursion(false)
	else:
		_on_incursion_finalizada(false, GameManager.construir_diccionario_estado_actual("DERROTA"))


func _ocultar_y_reanudar() -> void:
	modo_actual = Modo.OCULTO
	visible = false
	_liberar_pausa_y_raton(Input.MOUSE_MODE_CAPTURED)


func _pausar_y_liberar_raton() -> void:
	if not get_tree().paused:
		get_tree().paused = true
		_pauso_el_arbol = true
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)


func _liberar_pausa_y_raton(modo_raton: Input.MouseMode) -> void:
	get_tree().paused = false
	_pauso_el_arbol = false
	UIKit.aplicar_modo_raton(modo_raton)


func _ocultar_panel_tabulador() -> void:
	for nodo: Node in get_tree().get_nodes_in_group(UIKit.GRUPO_TAB_PANEL):
		if nodo.has_method("ocultar_panel"):
			nodo.call("ocultar_panel")


func _construir_resumen_puntuacion_jefe(registro: Dictionary, ronda_superada: int) -> String:
	var personaje: Dictionary = _extraer_diccionario(registro, "personaje")
	var equipamiento: Dictionary = _extraer_diccionario(registro, "equipamiento")
	var arma_principal: Dictionary = _extraer_diccionario(equipamiento, "arma_principal")
	var arma_secundaria: Dictionary = _extraer_diccionario(equipamiento, "arma_secundaria")
	var stats_finales: Dictionary = _extraer_diccionario(personaje, "estadisticas_finales")

	var clase: String = str(personaje.get("clase", GameManager.clase_actual))
	var nivel: int = int(personaje.get("nivel_alcanzado", personaje.get("nivel", GameManager.nivel_actual)))
	var xp_total: int = int(personaje.get("xp_total_acumulada", personaje.get("xp_total", GameManager.xp_total_acumulada)))
	var combo_max: int = int(personaje.get("combo_maximo", GameManager.combo_maximo))
	var tiempo: String = str(registro.get("tiempo_formateado", GameManager.formatear_tiempo(int(GameManager.tiempo_partida_segundos))))
	var mapa: String = str(registro.get("mapa", GameManager.mapa_actual))
	var dificultad: String = str(registro.get("dificultad", GameManager.dificultad_actual))

	var hp_max: float = float(stats_finales.get("vida_max", 100.0))
	var en_max: float = float(stats_finales.get("energia_max", 100.0))
	var mult_dano: float = float(stats_finales.get("multiplicador_dano", 1.0))

	var lineas: Array[String] = [
		"Clase: %s  |  Nivel Actual: %d  |  Dificultad: %s (%s)" % [UIKit.nombre_clase(clase), nivel, UIKit.nombre_dificultad(dificultad), UIKit.nombre_mapa(mapa)],
		"Puntuación (XP total acumulada): %d  |  Combo Máximo: x%d" % [xp_total, combo_max],
		"Tiempo transcurrido: %s  |  Salud Máx: %.0f  |  Energía Máx: %.0f  |  Daño: +%.0f%%" % [tiempo, hp_max, en_max, (mult_dano - 1.0) * 100.0],
		"Arma Principal: %s" % _describir_arma(arma_principal),
		"Arma Secundaria: %s" % _describir_arma(arma_secundaria),
		"--------------------------------------------------------------------------------",
		"★ Si continúas: Salud y Energía restauradas al 100%%. En Ronda %d aparecerá el siguiente Jefe con nuevas tácticas y mejoras de ascensión." % (ronda_superada + 10),
		"★ Si terminas: Incursión registrada como VICTORIA con tu equipamiento en el Museo.",
	]
	return "\n".join(lineas)


func _construir_resumen(registro: Dictionary) -> String:
	var personaje: Dictionary = _extraer_diccionario(registro, "personaje")
	var equipamiento: Dictionary = _extraer_diccionario(registro, "equipamiento")
	var arma_principal: Dictionary = _extraer_diccionario(equipamiento, "arma_principal")
	var arma_secundaria: Dictionary = _extraer_diccionario(equipamiento, "arma_secundaria")

	var clase: String = str(personaje.get("clase", GameManager.clase_actual))
	var nivel: int = int(personaje.get("nivel_alcanzado", personaje.get("nivel", GameManager.nivel_actual)))
	var xp_total: int = int(personaje.get("xp_total_acumulada", personaje.get("xp_total", GameManager.xp_total_acumulada)))
	var tiempo: String = str(registro.get("tiempo_formateado", GameManager.formatear_tiempo(int(GameManager.tiempo_partida_segundos))))
	var mapa: String = str(registro.get("mapa", GameManager.mapa_actual))
	var dificultad: String = str(registro.get("dificultad", GameManager.dificultad_actual))
	var ronda: int = int(registro.get("ronda_alcanzada", GameManager.ronda_actual))

	var hechizos: int = 0
	var hechizos_raw: Variant = registro.get("hechizos_obtenidos", [])
	if hechizos_raw is Array:
		var lista_hechizos: Array = hechizos_raw
		hechizos = lista_hechizos.size()

	var lineas: Array[String] = [
		"Clase: %s  |  Nivel: %d" % [UIKit.nombre_clase(clase), nivel],
		"Mapa: %s  |  Dificultad: %s" % [UIKit.nombre_mapa(mapa), UIKit.nombre_dificultad(dificultad)],
		"Ronda alcanzada: %d / 10  |  Tiempo: %s" % [ronda, tiempo],
		"XP total acumulada: %d" % xp_total,
		"Arma principal: %s" % _describir_arma(arma_principal),
		"Arma secundaria: %s" % _describir_arma(arma_secundaria),
		"Hechizos obtenidos: %d" % hechizos,
		"Registrada en el Museo de Partidas.",
	]
	return "\n".join(lineas)


func _describir_arma(datos_arma: Dictionary) -> String:
	if datos_arma.is_empty():
		return "-"
	var efectos: Dictionary = _extraer_diccionario(datos_arma, "efectos_elementales")
	var total_stacks: int = 0
	for clave: Variant in efectos.keys():
		total_stacks += int(efectos[clave])
	return "%s (Nv.%d, +%d%% daño, +%d%% vel., %d stacks elementales)" % [
		str(datos_arma.get("nombre", "?")),
		int(datos_arma.get("nivel", 1)),
		int(datos_arma.get("bonus_dano_pct", 0)),
		int(datos_arma.get("bonus_velocidad_pct", 0)),
		total_stacks,
	]


func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:
	var crudo: Variant = contenedor.get(llave, {})
	if crudo is Dictionary:
		var diccionario: Dictionary = crudo
		return diccionario
	return {}


# ============================================================================
# CONSTRUCCIÓN DE LA INTERFAZ
# ============================================================================

func _configurar_botones(revivir: bool, rechazar: bool, reiniciar: bool, jugar_de_nuevo: bool, museo: bool, menu: bool, continuar_infinito: bool = false, terminar_victoria: bool = false) -> void:
	boton_revivir.visible = revivir
	boton_revivir.disabled = not (revivir and GameManager.tiene_vida_extra_disponible())
	boton_rechazar_vida_extra.visible = rechazar
	boton_reiniciar.visible = reiniciar
	boton_jugar_de_nuevo.visible = jugar_de_nuevo
	boton_museo.visible = museo
	boton_menu_principal.visible = menu or reiniciar
	if boton_continuar_rondas != null:
		boton_continuar_rondas.visible = continuar_infinito
	if boton_terminar_incursion_victoria != null:
		boton_terminar_incursion_victoria.visible = terminar_victoria


func _aplicar_tema_modo(es_tema_victoria: bool) -> void:
	if _velo_fondo != null:
		_velo_fondo.color = Color(0.04, 0.03, 0.01, 0.80) if es_tema_victoria else Color(0.05, 0.01, 0.01, 0.84)

	var col_borde_marco: Color = UIKit.COLOR_ORO if es_tema_victoria else Color(0.74, 0.20, 0.18, 1.0)
	var col_fondo_header: Color = Color(0.18, 0.14, 0.06, 0.98) if es_tema_victoria else Color(0.16, 0.06, 0.07, 0.98)
	var col_borde_tarjeta: Color = UIKit.COLOR_BORDE_DORADO_SUAVE if es_tema_victoria else Color(0.62, 0.22, 0.20, 0.90)

	if _panel_principal != null:
		var est_marco: StyleBoxFlat = UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, col_borde_marco, 3, 14, 6)
		est_marco.shadow_size = 12
		est_marco.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
		_panel_principal.add_theme_stylebox_override("panel", est_marco)

	if _panel_header != null:
		var est_hdr: StyleBoxFlat = UIKit.crear_stylebox(col_fondo_header, col_borde_marco, 2, 8, 4)
		est_hdr.border_width_top = 3
		_panel_header.add_theme_stylebox_override("panel", est_hdr)

	if _tarjeta_resumen != null:
		var est_card: StyleBoxFlat = UIKit.crear_stylebox(Color(0.06, 0.05, 0.08, 0.95), col_borde_tarjeta, 2, 12, 5)
		est_card.border_width_top = 3
		_tarjeta_resumen.add_theme_stylebox_override("panel", est_card)


func _construir_interfaz() -> void:
	raiz_ui = Control.new()
	raiz_ui.name = "EndScreenRoot"
	raiz_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz_ui.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(raiz_ui)
	raiz_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_velo_fondo = ColorRect.new()
	_velo_fondo.name = "DimBackground"
	_velo_fondo.color = Color(0.05, 0.01, 0.01, 0.84)
	_velo_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(_velo_fondo)
	_velo_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "CenterContainer"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_end: Dictionary = UIKit.crear_marco_ventana_medieval("EndPanel", TITULO_MUERTE, Vector2(720.0, 560.0), true)
	_panel_principal = marco_end["panel"] as PanelContainer
	_panel_header = marco_end["header"] as PanelContainer
	centro.add_child(_panel_principal)

	etiqueta_titulo = marco_end["title_label"] as Label
	etiqueta_titulo.name = "TitleLabel"
	etiqueta_titulo.add_theme_color_override("font_color", UIKit.COLOR_PELIGRO)

	var vbox: VBoxContainer = marco_end["content_vbox"] as VBoxContainer
	vbox.name = "EndVBox"
	vbox.add_theme_constant_override("separation", 8)

	etiqueta_subtitulo = UIKit.crear_label("", 15, UIKit.COLOR_TEXTO)
	etiqueta_subtitulo.name = "SubtitleLabel"
	etiqueta_subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(etiqueta_subtitulo)
	vbox.add_child(UIKit.crear_divisor_ornamental_medieval())

	_tarjeta_resumen = UIKit.crear_tarjeta_medieval("SummaryCardPanel", UIKit.COLOR_BORDE_DORADO_SUAVE)
	_tarjeta_resumen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_tarjeta_resumen)

	etiqueta_resumen = UIKit.crear_label("", 14, UIKit.COLOR_TEXTO)
	etiqueta_resumen.name = "SummaryLabel"
	etiqueta_resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_resumen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tarjeta_resumen.add_child(etiqueta_resumen)

	var raiz_end_vbox: VBoxContainer = marco_end["raiz_vbox"] as VBoxContainer
	raiz_end_vbox.add_child(UIKit.crear_divisor_ornamental_medieval())

	var acciones_vbox: VBoxContainer = VBoxContainer.new()
	acciones_vbox.name = "EndActionButtonsVBox"
	acciones_vbox.add_theme_constant_override("separation", 6)
	raiz_end_vbox.add_child(acciones_vbox)

	boton_revivir = _crear_boton_accion(acciones_vbox, "ReviveButton", "Consumir Vida Extra y Revivir", revivir_con_vida_extra)
	UIKit.estilizar_boton_primario(boton_revivir, 16)

	boton_rechazar_vida_extra = _crear_boton_accion(acciones_vbox, "DeclineExtraLifeButton", "No usar Vida Extra (aceptar derrota)", aceptar_derrota)
	UIKit.estilizar_boton_peligro(boton_rechazar_vida_extra, 15)

	boton_reiniciar = _crear_boton_accion(acciones_vbox, "RestartButton", "Reiniciar incursión desde cero", reiniciar_incursion)
	UIKit.estilizar_boton_primario(boton_reiniciar, 16)

	boton_jugar_de_nuevo = _crear_boton_accion(acciones_vbox, "PlayAgainButton", "Jugar de nuevo", reiniciar_incursion)
	UIKit.estilizar_boton_primario(boton_jugar_de_nuevo, 16)

	boton_continuar_rondas = _crear_boton_accion(acciones_vbox, "ContinueEndlessButton", "Seguir con las rondas (Ronda 11)", continuar_rondas_infinitas)
	UIKit.estilizar_boton_primario(boton_continuar_rondas, 16)

	boton_terminar_incursion_victoria = _crear_boton_accion(acciones_vbox, "FinishRaidVictoryButton", "Terminar incursión aquí (Guardar Victoria)", terminar_incursion_con_victoria)
	UIKit.estilizar_boton(boton_terminar_incursion_victoria, 15)

	boton_museo = _crear_boton_accion(acciones_vbox, "MuseumButton", "Ir al Museo de partidas", ir_al_museo)
	UIKit.estilizar_boton(boton_museo, 15)

	boton_menu_principal = _crear_boton_accion(acciones_vbox, "MainMenuButton", "Volver al menú principal", ir_al_menu_principal)
	UIKit.estilizar_boton(boton_menu_principal, 15)

	_aplicar_tema_modo(false)
	_configurar_botones(false, false, false, false, false, false, false, false)


func _crear_boton_accion(padre: Container, nombre: String, texto: String, accion: Callable) -> Button:
	var boton: Button = UIKit.crear_boton(texto, 17, Vector2(0.0, 42.0))
	boton.name = nombre
	boton.pressed.connect(accion)
	padre.add_child(boton)
	return boton
