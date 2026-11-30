class_name HUD
extends CanvasLayer
## HUD de combate retro (Fase 7): barras de estado, ronda/jefe, combo/XP, armas/hechizos y los 3 selectores modales
## (Subida de Nivel, Mejora de Arma y Altar de Incursión). Toda la interfaz se construye con controles nativos.

const TOTAL_RONDAS_INCURSION: int = 10
const TOTAL_RANURAS_HECHIZOS: int = 9
const DURACION_AVISO_COMBATE_S: float = 1.8
const INTERVALO_SONDEO_HECHIZOS_S: float = 0.30
const TECLA_MENU_NIVEL: Key = KEY_U
const DELAY_APERTURA_SUBIDA_NIVEL_S: float = 0.45
const COOLDOWN_SEGURIDAD_CARTAS_S: float = 0.65

const COLOR_VIDA: Color = Color(0.82, 0.16, 0.20, 1.0)
const COLOR_ENERGIA: Color = Color(0.95, 0.80, 0.18, 1.0)
const COLOR_MANA: Color = Color(0.22, 0.48, 0.98, 1.0)
const COLOR_RABIA: Color = Color(0.92, 0.38, 0.10, 1.0)
const COLOR_BERSERKER: Color = Color(1.0, 0.68, 0.08, 1.0)
const COLOR_XP: Color = Color(0.55, 0.35, 0.90, 1.0)
const COLOR_COMBO: Color = Color(0.95, 0.55, 0.12, 1.0)
const COLOR_JEFE: Color = Color(0.70, 0.08, 0.55, 1.0)

const DEFINICION_MEJORAS_NIVEL: Array[Dictionary] = [
	{
		"tipo": "vida",
		"categoria": "MEJORA DE PERSONAJE",
		"titulo": "Vitalidad Robusta",
		"icono": "corazon",
		"color": Color(0.92, 0.22, 0.26, 1.0),
		"descripcion": "Incrementa permanentemente tu reserva de salud máxima para resistir emboscadas.",
		"texto": "+20 HP Salud máxima",
	},
	{
		"tipo": "energia",
		"categoria": "MEJORA DE PERSONAJE",
		"titulo": "Pulmones de Acero",
		"icono": "rayo_energia",
		"color": Color(0.96, 0.80, 0.18, 1.0),
		"descripcion": "Aumenta tu energía máxima para correr, bloquear y atacar cuerpo a cuerpo.",
		"texto": "+20 Energía máxima",
	},
	{
		"tipo": "dano",
		"categoria": "PODER DE COMBATE",
		"titulo": "Fuerza Letal",
		"icono": "espadas",
		"color": Color(1.0, 0.48, 0.16, 1.0),
		"descripcion": "Aumenta el multiplicador global de todo tu daño físico y mágico.",
		"texto": "+15% Daño global",
	},
	{
		"tipo": "regeneracion",
		"categoria": "HABILIDAD PASIVA",
		"titulo": "Sangre Regenerativa",
		"icono": "hoja_regen",
		"color": Color(0.28, 0.88, 0.44, 1.0),
		"descripcion": "Acelera la regeneración pasiva de salud tras salir de combate (4.0 s sin daño).",
		"texto": "+0.8 HP/s Regeneración",
	},
	{
		"tipo": "dash_extra",
		"categoria": "MOVILIDAD TÁCTICA",
		"titulo": "Paso Fantasma",
		"icono": "botas_dash",
		"color": Color(0.32, 0.86, 0.98, 1.0),
		"descripcion": "Añade una carga adicional de esquive rápido (Dash) con frames de invulnerabilidad.",
		"texto": "+1 Carga de Dash",
	},
	{
		"tipo": "salto_extra",
		"categoria": "MOVILIDAD AÉREA",
		"titulo": "Salto Céfiros",
		"icono": "alas_salto",
		"color": Color(0.62, 0.92, 0.78, 1.0),
		"descripcion": "Otorga una oportunidad adicional de saltar en el aire para mantener el multiplicador aéreo.",
		"texto": "+1 Salto en el aire",
	},
	{
		"tipo": "mana",
		"categoria": "PODER ARCANO",
		"titulo": "Pozo Astral",
		"icono": "cristal_mana",
		"color": Color(0.28, 0.56, 1.0, 1.0),
		"descripcion": "Expande tu reserva de maná para lanzar más hechizos y usar armas secundarias.",
		"texto": "+25 Maná máximo",
	},
	{
		"tipo": "berserker",
		"categoria": "FURIA PASIVA",
		"titulo": "Frenesí Inmortal",
		"icono": "llama_rabia",
		"color": Color(0.98, 0.36, 0.12, 1.0),
		"descripcion": "Extiende la duración activa del Modo Berserker al llenar la barra de Rabia.",
		"texto": "+2.5 s Modo Berserker",
	},
	{
		"tipo": "vida_extra",
		"categoria": "RELIQUIA LEGENDARIA",
		"titulo": "Sello de Resurrección",
		"icono": "halo_vida",
		"color": Color(1.0, 0.86, 0.28, 1.0),
		"descripcion": "Otorga 1 token para revivir al morir con el 100% de salud y 3 s de invulnerabilidad.",
		"texto": "+1 Vida Extra",
	},
]

const DEFINICION_MEJORAS_ARMA: Array[Dictionary] = [
	{
		"tipo": "velocidad",
		"categoria": "MEJORA DE ARMA",
		"titulo": "Filo Ligero",
		"icono": "velocidad_arma",
		"color": Color(0.35, 0.85, 0.95, 1.0),
		"descripcion": "Aligera el peso y balance del arma para reducir el tiempo entre golpes consecutivos.",
		"texto": "1) +12% Velocidad de ataque",
	},
	{
		"tipo": "dano",
		"categoria": "MEJORA DE ARMA",
		"titulo": "Acero Templado",
		"icono": "yunque_fuerza",
		"color": Color(1.0, 0.52, 0.18, 1.0),
		"descripcion": "Aumenta la penetración y el daño base de impacto de este armamento.",
		"texto": "2) +15% Daño",
	},
	{
		"tipo": "elemental_aleatorio",
		"categoria": "ENCANTAMIENTO",
		"titulo": "Infusión Elemental",
		"icono": "espiral_elemental",
		"color": Color(0.85, 0.42, 0.98, 1.0),
		"descripcion": "Infunde un efecto de estado aleatorio (Veneno, Fuego, Rayo o Sangrado) que se acumula con cada golpe.",
		"texto": "3) +1 Efecto elemental aleatorio",
	},
]

const COLOR_CROSSHAIR_NORMAL: Color = Color(0.95, 0.92, 0.85, 0.88)
const COLOR_CROSSHAIR_EN_RANGO: Color = Color(1.0, 0.24, 0.20, 1.0)
const COLOR_CROSSHAIR_PARRY: Color = Color(1.0, 0.88, 0.18, 1.0)

# --- Raíz y paneles ---
var raiz_ui: Control = null
var panel_superior_izquierdo: PanelContainer = null
var panel_superior_central: PanelContainer = null
var panel_derecho: PanelContainer = null
var panel_inferior: PanelContainer = null
var crosshair_central: Control = null
var _estado_rango_crosshair: bool = false
var _rect_cross_top: ColorRect = null
var _rect_cross_bot: ColorRect = null
var _rect_cross_left: ColorRect = null
var _rect_cross_right: ColorRect = null
var _rect_cross_center: ColorRect = null

# --- Estado del jugador ---
var barra_salud: ProgressBar = null
var barra_energia: ProgressBar = null
var barra_recurso: ProgressBar = null
var etiqueta_recurso_titulo: Label = null
var etiqueta_berserker: Label = null
var contenedor_pips_dash: HBoxContainer = null
var etiqueta_aviso_combate: Label = null
var etiqueta_escudo_inhabilitado: Label = null

# --- Ronda, tiempo y jefe ---
var etiqueta_ronda: Label = null
var etiqueta_tiempo: Label = null
var etiqueta_camara: Label = null
var panel_jefe: PanelContainer = null
var etiqueta_nombre_jefe: Label = null
var barra_jefe: ProgressBar = null
var panel_aviso_altar_obligatorio: PanelContainer = null
var etiqueta_aviso_altar_obligatorio: Label = null
var _altar_obligatorio_activo: bool = false
var _ronda_siguiente_altar_pendiente: int = 3
var _tiempo_pulso_banner_altar: float = 0.0

# --- Combo, nivel y XP ---
var panel_combo: Control = null
var etiqueta_combo: Label = null
var barra_combo: ProgressBar = null
var etiqueta_nivel: Label = null
var barra_xp: ProgressBar = null
var etiqueta_aviso_mejora: Label = null

# --- Armas y hechizos ---
var etiqueta_arma_activa: Label = null
var etiqueta_arma_reserva: Label = null
var etiqueta_titulo_hechizos: Label = null
var ranuras_panel: Array[PanelContainer] = []
var ranuras_nombre: Array[Label] = []
var ranuras_cooldown: Array[Label] = []

# --- Recuadro 3D de arma equipada (Fase 8.6) ---
var panel_recuadro_arma_3d: PanelContainer = null
var etiqueta_slot_arma_box: Label = null
var subviewport_container_arma_3d: SubViewportContainer = null
var viewport_arma_3d: SubViewport = null
var pivote_arma_hud_3d: Node3D = null
var etiqueta_nombre_arma_box: Label = null
var _arma_mostrada_hud_ref: WeaponData = null
var _nivel_arma_mostrada_hud: int = -1

# --- Modales ---
var modal_subida_nivel: Control = null
var modal_mejora_arma: Control = null
var modal_altar: Control = null
var etiqueta_puntos_nivel: Label = null
var etiqueta_feedback_nivel: Label = null
var botones_mejora_nivel: Dictionary = {}
var boton_objetivo_principal: Button = null
var boton_objetivo_secundaria: Button = null
var botones_opcion_arma: Dictionary = {}
var _es_arma_objetivo_principal_aleatoria: bool = true
var etiqueta_arma_elegida_azar: Label = null
var tarjeta_resumen_arma_modal: PanelContainer = null
var etiqueta_resumen_arma_modal: Label = null
var paneles_cartas_nivel: Dictionary = {}
var paneles_cartas_arma: Dictionary = {}
var etiqueta_subtitulo_altar: Label = null
var contenedor_opciones_altar: VBoxContainer = null

var _modal_activo: String = ""
var _modal_pauso_arbol: bool = false
var _mejoras_arma_pendientes: int = 0
var _nodos_mejora_pendientes: Array = []
var _nodo_mejora_actual: WeaponUpgradeNode = null
var _altares_pendientes: Array[Dictionary] = []
var _altar_actual: RaidAltar = null

var _tiempo_aviso_combate: float = 0.0
var _tiempo_escudo_restante: float = 0.0
var _tiempo_berserker_restante: float = 0.0
var _berserker_activo: bool = false
var _tipo_recurso_actual: String = "Mana"
var _indice_hechizo_seleccionado: int = 0
var _cooldowns_hechizos: Dictionary = {}
var _cantidad_hechizos_cacheada: int = -1
var _tiempo_sondeo_hechizos: float = 0.0
var _tiempo_flash: float = 0.0
var _maximo_dash_pips: int = 0
var _tiempo_ronda_banner: float = 3.0
var _tiempo_anuncio_ronda: float = 0.0
var _opciones_nivel_actuales: Array[String] = []
var _temporizador_apertura_nivel: float = 0.0
var _cooldown_seguridad_cartas: float = 0.0
var _etiqueta_cooldown_cartas: Label = null

# --- Modo Debug y Sandbox [F3] (Fase 9.2 y 9.3) ---
var boton_abrir_debug_hud: Button = null
var overlay_debug_sandbox: Control = null
var panel_debug_sandbox: PanelContainer = null
var chk_debug_vida_infinita: CheckButton = null
var chk_debug_gasto_recursos_dios: CheckButton = null
var chk_debug_vuelo: CheckButton = null
var chk_debug_pacificos: CheckButton = null
var selector_armas_debug: OptionButton = null
var _ids_armas_selector_debug: Array[String] = []
var etiqueta_estado_sandbox_debug: Label = null
var _progreso_konami_hud_flechas: int = 0
var _progreso_konami_hud_wasd: int = 0
var _debug_pauso_arbol: bool = false


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not is_in_group(UIKit.GRUPO_HUD):
		add_to_group(UIKit.GRUPO_HUD)

	_construir_interfaz()
	_conectar_senales_globales()
	_conectar_interactuables_existentes()
	_sincronizar_estado_inicial()


func _exit_tree() -> void:
	var arbol: SceneTree = get_tree()
	if arbol != null and arbol.node_added.is_connected(_on_nodo_agregado):
		arbol.node_added.disconnect(_on_nodo_agregado)


func _process(delta: float) -> void:
	_tiempo_flash += delta
	_actualizar_reloj()
	_animar_aviso_mejora()

	if boton_abrir_debug_hud != null:
		boton_abrir_debug_hud.visible = GameManager.modo_debug_activo

	if _cooldown_seguridad_cartas > 0.0:
		_cooldown_seguridad_cartas = maxf(0.0, _cooldown_seguridad_cartas - delta)

	if _temporizador_apertura_nivel > 0.0:
		_temporizador_apertura_nivel = maxf(0.0, _temporizador_apertura_nivel - delta)
		if _temporizador_apertura_nivel <= 0.0 and _modal_activo.is_empty() and GameManager.puntos_mejora_disponibles > 0 and UIKit.auto_abrir_menu_nivel:
			abrir_modal_subida_nivel()

	var debug_abierto: bool = (panel_debug_sandbox != null and panel_debug_sandbox.visible)
	if crosshair_central != null:
		crosshair_central.visible = (_modal_activo.is_empty() and not debug_abierto and not get_tree().paused)
		if crosshair_central.visible:
			_actualizar_estado_crosshair()

	var en_juego: bool = not get_tree().paused
	if en_juego:
		_actualizar_temporizadores(delta)

	if _altar_obligatorio_activo:
		_tiempo_pulso_banner_altar += delta
		_actualizar_texto_aviso_altar_obligatorio()
		if panel_aviso_altar_obligatorio != null:
			var pulso_altar: float = 0.5 + 0.5 * sin(_tiempo_pulso_banner_altar * 4.2)
			panel_aviso_altar_obligatorio.modulate = Color(
				lerpf(0.96, 1.15, pulso_altar),
				lerpf(0.92, 1.08, pulso_altar),
				lerpf(0.84, 0.96, pulso_altar),
				1.0
			)

	_tiempo_sondeo_hechizos += delta
	if _tiempo_sondeo_hechizos >= INTERVALO_SONDEO_HECHIZOS_S:
		_tiempo_sondeo_hechizos = 0.0
		if GameManager.hechizos_obtenidos.size() != _cantidad_hechizos_cacheada:
			_refrescar_ranuras_hechizos()

	if pivote_arma_hud_3d != null:
		pivote_arma_hud_3d.rotate_y(1.5 * delta)

	var arma_mostrable: WeaponData = null
	var jugador_nodo: Node = null
	if get_tree() != null:
		jugador_nodo = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if jugador_nodo != null:
		var arma_act: Variant = jugador_nodo.get("arma_activa")
		if arma_act is WeaponData:
			arma_mostrable = arma_act
	if arma_mostrable == null:
		arma_mostrable = GameManager.arma_principal_equipada

	if arma_mostrable != _arma_mostrada_hud_ref or (arma_mostrable != null and arma_mostrable.nivel != _nivel_arma_mostrada_hud):
		_actualizar_recuadro_arma_3d(arma_mostrable, jugador_nodo)


func _input(event: InputEvent) -> void:
	if not _es_valido():
		return
	if event is InputEventKey:
		var ev_k: InputEventKey = event as InputEventKey
		if ev_k.pressed and not ev_k.echo:
			var tecla_k: int = ev_k.keycode if ev_k.keycode != 0 else ev_k.physical_keycode
			if _procesar_tecla_konami_hud(tecla_k):
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
				return
			if tecla_k == KEY_F4:
				if not GameManager.modo_debug_activo:
					GameManager.activar_modo_debug(true)
					_mostrar_aviso("★ MODO DEBUG ACTIVADO [F4] ★", UIKit.COLOR_ORO)
					if boton_abrir_debug_hud != null:
						boton_abrir_debug_hud.visible = true
				alternar_panel_debug_sandbox()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
				return
			if tecla_k == KEY_F3 and GameManager.modo_debug_activo:
				alternar_panel_debug_sandbox()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
				return
	if panel_debug_sandbox != null and panel_debug_sandbox.visible:
		if event.is_action_pressed("ui_cancel") or _es_tecla_pulsada(event, KEY_ESCAPE):
			alternar_panel_debug_sandbox()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return
	if _modal_activo in ["nivel", "arma", "altar"]:
		if event.is_action_pressed("ui_cancel") or _es_tecla_pulsada(event, KEY_ESCAPE):
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return


func _unhandled_input(event: InputEvent) -> void:
	if not _es_valido():
		return

	if _modal_activo.is_empty():
		if _es_tecla_pulsada(event, TECLA_MENU_NIVEL) and not get_tree().paused and GameManager.puntos_mejora_disponibles > 0:
			abrir_modal_subida_nivel()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel") or _es_tecla_pulsada(event, KEY_ESCAPE):
		# Selección obligatoria de carta: bloqueamos salir con Esc en los 3 modales de cartas
		if _modal_activo in ["nivel", "arma", "altar"]:
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		return

	if _cooldown_seguridad_cartas > 0.0:
		return

	if _modal_activo == "arma":
		if _es_tecla_pulsada(event, KEY_1):
			aplicar_mejora_arma_modal(_es_objetivo_principal(), "velocidad")
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		elif _es_tecla_pulsada(event, KEY_2):
			aplicar_mejora_arma_modal(_es_objetivo_principal(), "dano")
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		elif _es_tecla_pulsada(event, KEY_3):
			aplicar_mejora_arma_modal(_es_objetivo_principal(), "elemental_aleatorio")
			if get_viewport() != null:
				get_viewport().set_input_as_handled()


# ============================================================================
# API PÚBLICA
# ============================================================================

func hay_modal_abierto() -> bool:
	return not _modal_activo.is_empty()


func tiene_interfaz_interactiva_abierta() -> bool:
	return hay_modal_abierto() or (panel_debug_sandbox != null and panel_debug_sandbox.visible) or (overlay_debug_sandbox != null and overlay_debug_sandbox.visible)


func obtener_modal_activo() -> String:
	return _modal_activo


func abrir_modal_subida_nivel() -> void:
	if not _modal_activo.is_empty():
		return
	_generar_tres_opciones_aleatorias_nivel()
	_refrescar_modal_nivel()
	if etiqueta_feedback_nivel != null:
		etiqueta_feedback_nivel.text = ""
	_mostrar_modal("nivel")


func abrir_modal_mejora_arma(nodo: WeaponUpgradeNode = null) -> void:
	if not _modal_activo.is_empty():
		return
	_nodo_mejora_actual = nodo
	_preparar_modal_arma()
	_mostrar_modal("arma")


func abrir_modal_altar(opciones: Array[Dictionary], altar: RaidAltar) -> void:
	if not _modal_activo.is_empty():
		return
	_altar_actual = altar
	_preparar_modal_altar(opciones)
	_mostrar_modal("altar")


func cerrar_modal_activo() -> void:
	if _modal_activo.is_empty():
		return
	_ocultar_overlays()
	_modal_activo = ""
	_nodo_mejora_actual = null
	_altar_actual = null
	_procesar_pendientes()


func cerrar_todos_los_modales_sin_restaurar() -> void:
	## Cierra modales y descarta colas sin tocar pausa ni ratón (lo asume la pantalla de muerte/victoria).
	_ocultar_overlays()
	_modal_activo = ""
	_modal_pauso_arbol = false
	_nodo_mejora_actual = null
	_altar_actual = null
	_altares_pendientes.clear()
	_nodos_mejora_pendientes.clear()
	_mejoras_arma_pendientes = 0


func aplicar_mejora_nivel(tipo_mejora: String) -> bool:
	var exito: bool = GameManager.aplicar_mejora_personaje(tipo_mejora)
	if exito:
		_aplicar_mejora_al_jugador(tipo_mejora)
		_actualizar_aviso_mejora()
		if etiqueta_feedback_nivel != null:
			etiqueta_feedback_nivel.text = "¡Mejora aplicada!"
			etiqueta_feedback_nivel.add_theme_color_override("font_color", UIKit.COLOR_EXITO)
		_opciones_nivel_actuales.clear()
		if GameManager.puntos_mejora_disponibles > 0:
			_generar_tres_opciones_aleatorias_nivel()
			_cooldown_seguridad_cartas = COOLDOWN_SEGURIDAD_CARTAS_S
	elif etiqueta_feedback_nivel != null:
		etiqueta_feedback_nivel.text = "Mejora no disponible."
		etiqueta_feedback_nivel.add_theme_color_override("font_color", UIKit.COLOR_PELIGRO)

	_refrescar_modal_nivel()
	if exito and GameManager.puntos_mejora_disponibles <= 0 and _modal_activo == "nivel":
		cerrar_modal_activo()
	return exito


func aplicar_mejora_arma_modal(es_principal: bool, tipo_mejora: String) -> void:
	if _modal_activo != "arma":
		return

	if is_instance_valid(_nodo_mejora_actual) and not _nodo_mejora_actual.is_queued_for_deletion():
		_nodo_mejora_actual.aplicar_opcion_mejora_arma(es_principal, tipo_mejora)
	else:
		GameManager.aplicar_mejora_arma(es_principal, tipo_mejora)

	_mejoras_arma_pendientes = maxi(0, _mejoras_arma_pendientes - 1)
	_mostrar_aviso("¡Arma mejorada!", UIKit.COLOR_EXITO)
	cerrar_modal_activo()


func elegir_opcion_altar(indice: int) -> void:
	if _modal_activo != "altar":
		return

	if is_instance_valid(_altar_actual) and not _altar_actual.is_queued_for_deletion():
		_altar_actual.aplicar_recompensa_seleccionada(indice, _obtener_jugador())
		_mostrar_aviso("¡Recompensa del Altar obtenida!", UIKit.COLOR_ORO)

	_cantidad_hechizos_cacheada = -1
	_refrescar_ranuras_hechizos()
	ocultar_aviso_altar_obligatorio()
	cerrar_modal_activo()


# ============================================================================
# CONSTRUCCIÓN DE LA INTERFAZ (CONTROLES NATIVOS)
# ============================================================================

func _construir_interfaz() -> void:
	raiz_ui = Control.new()
	raiz_ui.name = "HUDRoot"
	raiz_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(raiz_ui)
	raiz_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Crosshair central pixel-art
	crosshair_central = Control.new()
	crosshair_central.name = "CenterCrosshair"
	crosshair_central.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(crosshair_central)
	crosshair_central.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

	_rect_cross_top = ColorRect.new()
	_rect_cross_top.color = COLOR_CROSSHAIR_NORMAL
	_rect_cross_top.size = Vector2(2, 6)
	_rect_cross_top.position = Vector2(-1, -9)
	crosshair_central.add_child(_rect_cross_top)

	_rect_cross_bot = ColorRect.new()
	_rect_cross_bot.color = COLOR_CROSSHAIR_NORMAL
	_rect_cross_bot.size = Vector2(2, 6)
	_rect_cross_bot.position = Vector2(-1, 3)
	crosshair_central.add_child(_rect_cross_bot)

	_rect_cross_left = ColorRect.new()
	_rect_cross_left.color = COLOR_CROSSHAIR_NORMAL
	_rect_cross_left.size = Vector2(6, 2)
	_rect_cross_left.position = Vector2(-9, -1)
	crosshair_central.add_child(_rect_cross_left)

	_rect_cross_right = ColorRect.new()
	_rect_cross_right.color = COLOR_CROSSHAIR_NORMAL
	_rect_cross_right.size = Vector2(6, 2)
	_rect_cross_right.position = Vector2(3, -1)
	crosshair_central.add_child(_rect_cross_right)

	_rect_cross_center = ColorRect.new()
	_rect_cross_center.color = UIKit.COLOR_ORO
	_rect_cross_center.size = Vector2(2, 2)
	_rect_cross_center.position = Vector2(-1, -1)
	crosshair_central.add_child(_rect_cross_center)

	var margen: MarginContainer = MarginContainer.new()
	margen.name = "HUDMargin"
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_theme_constant_override("margin_left", 24)
	margen.add_theme_constant_override("margin_right", 24)
	margen.add_theme_constant_override("margin_top", 18)
	margen.add_theme_constant_override("margin_bottom", 12)
	raiz_ui.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var columna: VBoxContainer = VBoxContainer.new()
	columna.name = "HUDColumn"
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_child(columna)

	var fila_superior: HBoxContainer = HBoxContainer.new()
	fila_superior.name = "TopRow"
	fila_superior.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_child(fila_superior)

	# Izquierda: Barras de estado (Salud, Energía, Maná/Rabia) y cargas de Dash
	panel_superior_izquierdo = _construir_panel_estado()
	fila_superior.add_child(panel_superior_izquierdo)

	fila_superior.add_child(_crear_espaciador_horizontal())

	# Centro: Reloj permanente + Banner de Ronda flotante (3.0s) + Barra de Jefe
	panel_superior_central = _construir_panel_central()
	fila_superior.add_child(panel_superior_central)

	fila_superior.add_child(_crear_espaciador_horizontal())

	# Derecha: Progreso, Nivel y XP
	panel_derecho = _construir_panel_progreso_izquierdo()
	fila_superior.add_child(panel_derecho)

	var espaciador_vertical: Control = Control.new()
	espaciador_vertical.name = "VerticalSpacer"
	espaciador_vertical.mouse_filter = Control.MOUSE_FILTER_IGNORE
	espaciador_vertical.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(espaciador_vertical)

	# Abajo: Hechizos minimalistas centrados
	panel_inferior = _construir_panel_inferior()
	columna.add_child(panel_inferior)

	_construir_combo_esquina_inferior_derecha()

	modal_subida_nivel = _construir_modal_subida_nivel()
	modal_mejora_arma = _construir_modal_mejora_arma()
	modal_altar = _construir_modal_altar()
	panel_debug_sandbox = _construir_panel_debug_sandbox()

	_configurar_mouse_ignore_hud(raiz_ui)


func _configurar_mouse_ignore_hud(nodo: Node) -> void:
	if nodo == null:
		return
	if nodo == modal_subida_nivel or nodo == modal_mejora_arma or nodo == modal_altar or nodo == panel_debug_sandbox or nodo == boton_abrir_debug_hud or nodo == overlay_debug_sandbox:
		return
	if overlay_debug_sandbox != null and overlay_debug_sandbox.is_ancestor_of(nodo):
		return
	if nodo is Control:
		(nodo as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for hijo: Node in nodo.get_children():
		_configurar_mouse_ignore_hud(hijo)


func _construir_combo_esquina_inferior_derecha() -> void:
	var contenedor_esquina_inf_der: VBoxContainer = VBoxContainer.new()
	contenedor_esquina_inf_der.name = "BottomRightHUDContainer"
	contenedor_esquina_inf_der.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(contenedor_esquina_inf_der)
	contenedor_esquina_inf_der.anchor_left = 1.0
	contenedor_esquina_inf_der.anchor_top = 1.0
	contenedor_esquina_inf_der.anchor_right = 1.0
	contenedor_esquina_inf_der.anchor_bottom = 1.0
	contenedor_esquina_inf_der.offset_left = -168.0
	contenedor_esquina_inf_der.offset_top = -210.0
	contenedor_esquina_inf_der.offset_right = -16.0
	contenedor_esquina_inf_der.offset_bottom = -16.0
	contenedor_esquina_inf_der.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	contenedor_esquina_inf_der.grow_vertical = Control.GROW_DIRECTION_BEGIN
	contenedor_esquina_inf_der.alignment = BoxContainer.ALIGNMENT_END
	contenedor_esquina_inf_der.add_theme_constant_override("separation", 6)
	panel_combo = contenedor_esquina_inf_der

	etiqueta_combo = UIKit.crear_label("COMBO x0", 22, COLOR_COMBO)
	etiqueta_combo.name = "ComboLabel"
	etiqueta_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiqueta_combo.visible = false
	contenedor_esquina_inf_der.add_child(etiqueta_combo)

	barra_combo = UIKit.crear_barra(COLOR_COMBO, Vector2(144.0, 8.0))
	barra_combo.name = "ComboTimerBar"
	barra_combo.max_value = GameManager.DURACION_COMBO_MAX
	barra_combo.value = 0.0
	barra_combo.visible = false
	contenedor_esquina_inf_der.add_child(barra_combo)

	# --- Recuadro 3D del arma equipada abajo a la derecha (marco dorado y fondo oscuro) ---
	panel_recuadro_arma_3d = PanelContainer.new()
	panel_recuadro_arma_3d.name = "EquippedWeapon3DBox"
	panel_recuadro_arma_3d.custom_minimum_size = Vector2(144.0, 138.0)
	panel_recuadro_arma_3d.size_flags_horizontal = Control.SIZE_SHRINK_END
	panel_recuadro_arma_3d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_recuadro_arma_3d.visible = true
	var estilo_recuadro: StyleBoxFlat = UIKit.crear_stylebox(Color(0.06, 0.05, 0.09, 0.90), UIKit.COLOR_ORO, 2, 4, 4)
	panel_recuadro_arma_3d.add_theme_stylebox_override("panel", estilo_recuadro)
	contenedor_esquina_inf_der.add_child(panel_recuadro_arma_3d)

	var vbox_box: VBoxContainer = VBoxContainer.new()
	vbox_box.name = "WeaponBoxVBox"
	vbox_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox_box.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_box.add_theme_constant_override("separation", 3)
	panel_recuadro_arma_3d.add_child(vbox_box)

	etiqueta_slot_arma_box = UIKit.crear_label("ACTIVA [Q]", 11, UIKit.COLOR_ORO)
	etiqueta_slot_arma_box.name = "WeaponSlotLabel"
	etiqueta_slot_arma_box.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_slot_arma_box.visible = false
	vbox_box.add_child(etiqueta_slot_arma_box)

	subviewport_container_arma_3d = SubViewportContainer.new()
	subviewport_container_arma_3d.name = "WeaponViewportContainer"
	subviewport_container_arma_3d.custom_minimum_size = Vector2(140.0, 110.0)
	subviewport_container_arma_3d.stretch = true
	subviewport_container_arma_3d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox_box.add_child(subviewport_container_arma_3d)

	viewport_arma_3d = SubViewport.new()
	viewport_arma_3d.name = "Weapon3DViewport"
	viewport_arma_3d.own_world_3d = true
	viewport_arma_3d.transparent_bg = true
	viewport_arma_3d.size = Vector2i(140, 110)
	viewport_arma_3d.msaa_3d = Viewport.MSAA_DISABLED
	viewport_arma_3d.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	subviewport_container_arma_3d.add_child(viewport_arma_3d)

	var cam_hud: Camera3D = Camera3D.new()
	cam_hud.name = "HUDWeaponCamera"
	cam_hud.position = Vector3(0.0, 0.30, 1.35)
	cam_hud.fov = 38.0
	viewport_arma_3d.add_child(cam_hud)

	var luz_hud: DirectionalLight3D = DirectionalLight3D.new()
	luz_hud.name = "HUDWeaponLight"
	luz_hud.rotation_degrees = Vector3(-25.0, 35.0, 0.0)
	luz_hud.light_energy = 1.35
	luz_hud.shadow_enabled = false
	viewport_arma_3d.add_child(luz_hud)

	var luz_fill: DirectionalLight3D = DirectionalLight3D.new()
	luz_fill.name = "HUDWeaponLightFill"
	luz_fill.rotation_degrees = Vector3(20.0, -145.0, 0.0)
	luz_fill.light_energy = 0.65
	luz_fill.shadow_enabled = false
	viewport_arma_3d.add_child(luz_fill)

	var omni_hud: OmniLight3D = OmniLight3D.new()
	omni_hud.name = "HUDWeaponOmni"
	omni_hud.position = Vector3(0.0, 0.5, 0.8)
	omni_hud.omni_range = 3.0
	omni_hud.light_energy = 0.75
	omni_hud.shadow_enabled = false
	viewport_arma_3d.add_child(omni_hud)

	pivote_arma_hud_3d = Node3D.new()
	pivote_arma_hud_3d.name = "WeaponPivot3D"
	viewport_arma_3d.add_child(pivote_arma_hud_3d)

	etiqueta_nombre_arma_box = UIKit.crear_label("-", 12, UIKit.COLOR_TEXTO)
	etiqueta_nombre_arma_box.name = "WeaponNameLabel"
	etiqueta_nombre_arma_box.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_nombre_arma_box.visible = false
	vbox_box.add_child(etiqueta_nombre_arma_box)


func _crear_espaciador_horizontal() -> Control:
	var espaciador: Control = Control.new()
	espaciador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	espaciador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return espaciador


func _crear_barra_con_texto(nombre: String, color: Color, minimo: Vector2) -> ProgressBar:
	var barra: ProgressBar = UIKit.crear_barra(color, minimo)
	barra.name = nombre
	barra.custom_minimum_size = minimo
	barra.size = minimo
	barra.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var texto: Label = UIKit.crear_label("", 12)
	texto.name = "ValueLabel"
	barra.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return barra


func _construir_panel_progreso_izquierdo() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "ProgressPanel"
	var estilo_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel", estilo_vacio)
	panel.custom_minimum_size = Vector2(230.0, 0.0)
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "ProgressVBox"
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	etiqueta_nivel = UIKit.crear_label("NIVEL 1", 16, UIKit.COLOR_ORO)
	etiqueta_nivel.name = "LevelLabel"
	etiqueta_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vbox.add_child(etiqueta_nivel)

	barra_xp = _crear_barra_con_texto("ExperienceBar", COLOR_XP, Vector2(220.0, 14.0))
	vbox.add_child(barra_xp)

	etiqueta_aviso_mejora = UIKit.crear_label("", 12, UIKit.COLOR_ORO)
	etiqueta_aviso_mejora.name = "LevelUpNoticeLabel"
	etiqueta_aviso_mejora.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiqueta_aviso_mejora.visible = false
	vbox.add_child(etiqueta_aviso_mejora)

	return panel


func _construir_panel_estado() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "PlayerStatusPanel"
	var estilo_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel", estilo_vacio)
	panel.custom_minimum_size = Vector2(236.0, 96.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "StatusVBox"
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	barra_salud = _crear_barra_con_texto("HealthBar", COLOR_VIDA, Vector2(220.0, 20.0))
	vbox.add_child(barra_salud)

	barra_energia = _crear_barra_con_texto("EnergyBar", COLOR_ENERGIA, Vector2(220.0, 20.0))
	vbox.add_child(barra_energia)

	barra_recurso = _crear_barra_con_texto("SpecialResourceBar", COLOR_MANA, Vector2(220.0, 20.0))
	vbox.add_child(barra_recurso)

	etiqueta_recurso_titulo = UIKit.crear_label("", 1)
	etiqueta_recurso_titulo.visible = false
	vbox.add_child(etiqueta_recurso_titulo)

	var fila_dash: HBoxContainer = HBoxContainer.new()
	fila_dash.name = "DashRow"
	fila_dash.alignment = BoxContainer.ALIGNMENT_BEGIN
	fila_dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila_dash.add_theme_constant_override("separation", 4)
	vbox.add_child(fila_dash)

	contenedor_pips_dash = HBoxContainer.new()
	contenedor_pips_dash.name = "DashPips"
	contenedor_pips_dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor_pips_dash.add_theme_constant_override("separation", 4)
	fila_dash.add_child(contenedor_pips_dash)

	etiqueta_berserker = UIKit.crear_label("¡MODO BERSERKER!", 13, COLOR_BERSERKER)
	etiqueta_berserker.name = "BerserkerLabel"
	etiqueta_berserker.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta_berserker.visible = false
	vbox.add_child(etiqueta_berserker)

	etiqueta_escudo_inhabilitado = UIKit.crear_label("", 13, UIKit.COLOR_PELIGRO)
	etiqueta_escudo_inhabilitado.name = "ShieldCooldownLabel"
	etiqueta_escudo_inhabilitado.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta_escudo_inhabilitado.visible = false
	vbox.add_child(etiqueta_escudo_inhabilitado)

	etiqueta_aviso_combate = UIKit.crear_label("", 15, UIKit.COLOR_ORO)
	etiqueta_aviso_combate.name = "CombatNoticeLabel"
	etiqueta_aviso_combate.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta_aviso_combate.visible = false
	vbox.add_child(etiqueta_aviso_combate)

	return panel


func _construir_panel_central() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "RoundInfoPanel"
	var estilo_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel", estilo_vacio)
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "RoundVBox"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 3)
	panel.add_child(vbox)

	etiqueta_tiempo = UIKit.crear_label("00:00", 18)
	etiqueta_tiempo.name = "TimeLabel"
	etiqueta_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(etiqueta_tiempo)

	boton_abrir_debug_hud = UIKit.crear_boton("⚙ DEBUG [F3]", 13, Vector2(148.0, 28.0))
	boton_abrir_debug_hud.name = "DebugToggleButton"
	boton_abrir_debug_hud.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton_abrir_debug_hud.visible = GameManager.modo_debug_activo
	boton_abrir_debug_hud.pressed.connect(alternar_panel_debug_sandbox)
	vbox.add_child(boton_abrir_debug_hud)

	etiqueta_ronda = UIKit.crear_label("RONDA 1 / %d" % TOTAL_RONDAS_INCURSION, 20, UIKit.COLOR_ORO)
	etiqueta_ronda.name = "RoundLabel"
	etiqueta_ronda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_ronda.visible = false
	vbox.add_child(etiqueta_ronda)

	etiqueta_camara = UIKit.crear_label("", 1)
	etiqueta_camara.name = "CameraLabel"
	etiqueta_camara.visible = false
	vbox.add_child(etiqueta_camara)

	panel_jefe = UIKit.crear_panel("BossHealthPanel", Color(0.10, 0.04, 0.09, 0.92), COLOR_JEFE)
	panel_jefe.custom_minimum_size = Vector2(380.0, 0.0)
	panel_jefe.visible = false
	vbox.add_child(panel_jefe)

	var vbox_jefe: VBoxContainer = VBoxContainer.new()
	vbox_jefe.name = "BossVBox"
	vbox_jefe.add_theme_constant_override("separation", 2)
	panel_jefe.add_child(vbox_jefe)

	etiqueta_nombre_jefe = UIKit.crear_label("JEFE", 15, Color(1.0, 0.55, 0.85, 1.0))
	etiqueta_nombre_jefe.name = "BossNameLabel"
	etiqueta_nombre_jefe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox_jefe.add_child(etiqueta_nombre_jefe)

	barra_jefe = _crear_barra_con_texto("BossHealthBar", COLOR_JEFE, Vector2(370.0, 18.0))
	vbox_jefe.add_child(barra_jefe)

	panel_aviso_altar_obligatorio = UIKit.crear_panel("AltarRequiredBanner", Color(0.14, 0.09, 0.04, 0.94), UIKit.COLOR_ORO)
	panel_aviso_altar_obligatorio.custom_minimum_size = Vector2(460.0, 0.0)
	panel_aviso_altar_obligatorio.visible = false
	panel_aviso_altar_obligatorio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(panel_aviso_altar_obligatorio)

	etiqueta_aviso_altar_obligatorio = UIKit.crear_label("", 15, UIKit.COLOR_ORO)
	etiqueta_aviso_altar_obligatorio.name = "AltarRequiredLabel"
	etiqueta_aviso_altar_obligatorio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_aviso_altar_obligatorio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_aviso_altar_obligatorio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_aviso_altar_obligatorio.add_child(etiqueta_aviso_altar_obligatorio)

	return panel


func _construir_panel_derecho() -> PanelContainer:
	# Retornado como panel de estado para compatibilidad con código existente
	return panel_derecho


func _construir_panel_inferior() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "WeaponsSpellsPanel"
	var estilo_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel", estilo_vacio)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var fila: HBoxContainer = HBoxContainer.new()
	fila.name = "BottomRow"
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 12)
	panel.add_child(fila)

	var vbox_armas: VBoxContainer = VBoxContainer.new()
	vbox_armas.name = "WeaponsVBox"
	vbox_armas.visible = false
	fila.add_child(vbox_armas)

	etiqueta_arma_activa = UIKit.crear_label("ACTIVA: -", 12)
	etiqueta_arma_activa.name = "ActiveWeaponLabel"
	etiqueta_arma_activa.visible = false
	vbox_armas.add_child(etiqueta_arma_activa)

	etiqueta_arma_reserva = UIKit.crear_label("RESERVA: -", 12)
	etiqueta_arma_reserva.name = "SecondaryWeaponLabel"
	etiqueta_arma_reserva.visible = false
	vbox_armas.add_child(etiqueta_arma_reserva)

	var vbox_hechizos: VBoxContainer = VBoxContainer.new()
	vbox_hechizos.name = "SpellsVBox"
	vbox_hechizos.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_hechizos.add_theme_constant_override("separation", 3)
	fila.add_child(vbox_hechizos)

	etiqueta_titulo_hechizos = UIKit.crear_label("", 1, UIKit.COLOR_TEXTO_TENUE)
	etiqueta_titulo_hechizos.name = "SpellsTitleLabel"
	etiqueta_titulo_hechizos.visible = false
	vbox_hechizos.add_child(etiqueta_titulo_hechizos)

	var fila_ranuras: HBoxContainer = HBoxContainer.new()
	fila_ranuras.name = "SpellSlots"
	fila_ranuras.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_ranuras.add_theme_constant_override("separation", 6)
	vbox_hechizos.add_child(fila_ranuras)

	ranuras_panel.clear()
	ranuras_nombre.clear()
	ranuras_cooldown.clear()
	for i: int in range(TOTAL_RANURAS_HECHIZOS):
		var ranura: PanelContainer = UIKit.crear_panel("SpellSlot%d" % (i + 1), Color(0.10, 0.09, 0.12, 0.95), Color(0.30, 0.27, 0.22, 1.0))
		ranura.custom_minimum_size = Vector2(46.0, 46.0)
		fila_ranuras.add_child(ranura)

		var caja_ranura: Control = Control.new()
		caja_ranura.custom_minimum_size = Vector2(42.0, 42.0)
		caja_ranura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranura.add_child(caja_ranura)

		var etiqueta_num: Label = UIKit.crear_label("%d" % (i + 1), 10, UIKit.COLOR_ORO)
		etiqueta_num.name = "KeyNumLabel"
		etiqueta_num.position = Vector2(3.0, 1.0)
		caja_ranura.add_child(etiqueta_num)

		var etiqueta_nombre: Label = UIKit.crear_label("", 10, UIKit.COLOR_TEXTO)
		etiqueta_nombre.name = "NameLabel"
		etiqueta_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta_nombre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiqueta_nombre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		caja_ranura.add_child(etiqueta_nombre)

		var etiqueta_cd: Label = UIKit.crear_label("", 13, UIKit.COLOR_PELIGRO)
		etiqueta_cd.name = "CooldownLabel"
		etiqueta_cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta_cd.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiqueta_cd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		caja_ranura.add_child(etiqueta_cd)

		ranuras_panel.append(ranura)
		ranuras_nombre.append(etiqueta_nombre)
		ranuras_cooldown.append(etiqueta_cd)

	return panel


# --- Modales ---

func _construir_modal_base(nombre: String, titulo: String, ancho: float, alto: float = 540.0) -> Dictionary:
	var overlay: Control = Control.new()
	overlay.name = nombre
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	raiz_ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var velo: ColorRect = ColorRect.new()
	velo.name = "DimBackground"
	velo.color = Color(0.03, 0.02, 0.05, 0.66)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader_blur: Shader = Shader.new()
	shader_blur.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod : hint_range(0.0, 5.0) = 2.6;
uniform vec4 tint : source_color = vec4(0.03, 0.02, 0.05, 0.66);
void fragment() {
	vec4 col = textureLod(screen_tex, SCREEN_UV, lod);
	COLOR = vec4(mix(col.rgb, tint.rgb, tint.a), 1.0);
}
"""
	var mat_blur: ShaderMaterial = ShaderMaterial.new()
	mat_blur.shader = shader_blur
	velo.material = mat_blur
	overlay.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "CenterContainer"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco: Dictionary = UIKit.crear_marco_ventana_medieval(
		nombre + "Window",
		titulo,
		Vector2(ancho, alto),
		true
	)
	var ventana: PanelContainer = marco["panel"] as PanelContainer
	UIKit.conectar_ajuste_responsivo_ventana(ventana, Vector2(ancho, alto), Vector2(48.0, 40.0))
	centro.add_child(ventana)

	var contenido: VBoxContainer = marco["content_vbox"] as VBoxContainer
	contenido.name = "Content"
	contenido.alignment = BoxContainer.ALIGNMENT_CENTER
	contenido.add_theme_constant_override("separation", 10)

	return {
		"overlay": overlay,
		"contenido": contenido,
		"ventana": ventana,
		"raiz_vbox": marco["raiz_vbox"],
	}


func _construir_modal_subida_nivel() -> Control:
	var base: Dictionary = _construir_modal_base("LevelUpModal", "SUBIDA DE NIVEL", 860.0, 520.0)
	var overlay: Control = base["overlay"] as Control
	var contenido: VBoxContainer = base["contenido"] as VBoxContainer

	etiqueta_puntos_nivel = UIKit.crear_label("Puntos de mejora disponibles: 0", 14, UIKit.COLOR_ORO)
	etiqueta_puntos_nivel.name = "PointsLabel"
	etiqueta_puntos_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contenido.add_child(etiqueta_puntos_nivel)

	var hbox_cartas: HBoxContainer = HBoxContainer.new()
	hbox_cartas.name = "LevelCardsRow"
	hbox_cartas.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox_cartas.add_theme_constant_override("separation", 16)
	contenido.add_child(hbox_cartas)

	botones_mejora_nivel.clear()
	paneles_cartas_nivel.clear()
	for definicion: Dictionary in DEFINICION_MEJORAS_NIVEL:
		var tipo: String = str(definicion["tipo"])
		var c_dict: Dictionary = _crear_carta_vertical_interactiva(
			tipo,
			definicion,
			_on_mejora_nivel_pressed.bind(tipo),
			false
		)
		var panel_carta: PanelContainer = c_dict["panel"] as PanelContainer
		hbox_cartas.add_child(panel_carta)
		paneles_cartas_nivel[tipo] = c_dict
		botones_mejora_nivel[tipo] = c_dict["boton"]

	etiqueta_feedback_nivel = UIKit.crear_label("", 13, UIKit.COLOR_EXITO)
	etiqueta_feedback_nivel.name = "FeedbackLabel"
	etiqueta_feedback_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contenido.add_child(etiqueta_feedback_nivel)

	var boton_cerrar: Button = UIKit.crear_boton("Cerrar [Esc]", 14, Vector2(0.0, 32.0))
	boton_cerrar.name = "CloseButton"
	boton_cerrar.visible = false
	contenido.add_child(boton_cerrar)

	return overlay


func _construir_modal_mejora_arma() -> Control:
	var base: Dictionary = _construir_modal_base("WeaponUpgradeModal", "MATERIAL DE ARMA RECOLECTADO", 860.0, 560.0)
	var overlay: Control = base["overlay"] as Control
	var contenido: VBoxContainer = base["contenido"] as VBoxContainer

	tarjeta_resumen_arma_modal = UIKit.crear_tarjeta_medieval("WeaponTargetSummaryCard", UIKit.COLOR_ORO)
	tarjeta_resumen_arma_modal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido.add_child(tarjeta_resumen_arma_modal)

	var resumen_vbox: VBoxContainer = VBoxContainer.new()
	resumen_vbox.name = "WeaponTargetSummaryVBox"
	resumen_vbox.add_theme_constant_override("separation", 3)
	tarjeta_resumen_arma_modal.add_child(resumen_vbox)

	etiqueta_arma_elegida_azar = UIKit.crear_label("ARMA SELECCIONADA AL AZAR", 14, UIKit.COLOR_ORO)
	etiqueta_arma_elegida_azar.name = "RandomWeaponLabel"
	etiqueta_arma_elegida_azar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	resumen_vbox.add_child(etiqueta_arma_elegida_azar)

	etiqueta_resumen_arma_modal = UIKit.crear_label("Daño: -  |  Cadencia: -  |  Elementos: Ninguno", 12, UIKit.COLOR_TEXTO)
	etiqueta_resumen_arma_modal.name = "WeaponTargetSummaryLabel"
	etiqueta_resumen_arma_modal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_resumen_arma_modal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen_vbox.add_child(etiqueta_resumen_arma_modal)

	var fila_objetivo: HBoxContainer = HBoxContainer.new()
	fila_objetivo.name = "TargetRow"
	fila_objetivo.visible = false
	contenido.add_child(fila_objetivo)

	var grupo_objetivo: ButtonGroup = ButtonGroup.new()
	boton_objetivo_principal = UIKit.crear_boton("Arma Principal", 14, Vector2(0.0, 40.0))
	boton_objetivo_principal.name = "TargetPrimaryButton"
	boton_objetivo_principal.toggle_mode = true
	boton_objetivo_principal.button_group = grupo_objetivo
	boton_objetivo_principal.button_pressed = true
	fila_objetivo.add_child(boton_objetivo_principal)

	boton_objetivo_secundaria = UIKit.crear_boton("Arma Secundaria", 14, Vector2(0.0, 40.0))
	boton_objetivo_secundaria.name = "TargetSecondaryButton"
	boton_objetivo_secundaria.toggle_mode = true
	boton_objetivo_secundaria.button_group = grupo_objetivo
	fila_objetivo.add_child(boton_objetivo_secundaria)

	var hbox_cartas_arma: HBoxContainer = HBoxContainer.new()
	hbox_cartas_arma.name = "WeaponCardsRow"
	hbox_cartas_arma.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox_cartas_arma.add_theme_constant_override("separation", 16)
	contenido.add_child(hbox_cartas_arma)

	botones_opcion_arma.clear()
	paneles_cartas_arma.clear()
	for definicion: Dictionary in DEFINICION_MEJORAS_ARMA:
		var tipo: String = str(definicion["tipo"])
		var c_dict: Dictionary = _crear_carta_vertical_interactiva(
			tipo,
			definicion,
			_on_opcion_arma_pressed.bind(tipo),
			true
		)
		var panel_carta: PanelContainer = c_dict["panel"] as PanelContainer
		hbox_cartas_arma.add_child(panel_carta)
		paneles_cartas_arma[tipo] = c_dict
		botones_opcion_arma[tipo] = c_dict["boton"]

	return overlay


func _crear_estilo_carta_medieval(color_borde: Color, fondo: Color, grosor_borde: int = 3) -> StyleBoxFlat:
	var est: StyleBoxFlat = UIKit.crear_stylebox(fondo, color_borde, grosor_borde, 0, 14)
	est.border_width_top = grosor_borde + 1
	est.shadow_size = 8
	est.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	est.shadow_offset = Vector2(0.0, 4.0)
	return est


func _crear_carta_vertical_interactiva(tipo: String, definicion: Dictionary, callback: Callable, es_mejora_arma: bool) -> Dictionary:
	var color_tema: Color = definicion.get("color", UIKit.COLOR_ORO) as Color
	var categoria_txt: String = str(definicion.get("categoria", "MEJORA")).to_upper()
	var titulo_txt: String = str(definicion.get("titulo", tipo.capitalize()))
	var icono_txt: String = str(definicion.get("icono", "espadas"))
	var desc_txt: String = str(definicion.get("descripcion", ""))
	var texto_efecto: String = str(definicion.get("texto", ""))
	var badge_inicial: String = str(definicion.get("badge", "RELIQUIA" if tipo == "vida_extra" else ("ENCANT." if tipo == "elemental_aleatorio" else "Nv. 1")))
	var pie_txt: String = str(definicion.get("pie", "FORJAR MEJORA" if es_mejora_arma else "ELEGIR MEJORA"))

	var es_reliquia: bool = (tipo == "vida_extra")
	var es_encantamiento: bool = (tipo == "elemental_aleatorio")
	var color_borde_base: Color = UIKit.COLOR_ORO if es_reliquia else color_tema
	var fondo_base: Color = Color(0.14, 0.11, 0.06, 0.97) if es_reliquia else (Color(0.11, 0.07, 0.16, 0.96) if es_encantamiento else Color(0.08, 0.07, 0.11, 0.96))

	var carta: PanelContainer = PanelContainer.new()
	carta.name = "Card_" + tipo
	carta.custom_minimum_size = Vector2(248.0, 340.0)
	carta.pivot_offset = Vector2(124.0, 170.0)
	carta.mouse_filter = Control.MOUSE_FILTER_STOP
	carta.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	carta.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carta.clip_contents = true
	carta.add_theme_stylebox_override("panel", _crear_estilo_carta_medieval(color_borde_base, fondo_base, 3))

	var margen: MarginContainer = MarginContainer.new()
	margen.name = "CardInnerMargin"
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_theme_constant_override("margin_left", 8)
	margen.add_theme_constant_override("margin_right", 8)
	margen.add_theme_constant_override("margin_top", 8)
	margen.add_theme_constant_override("margin_bottom", 8)
	carta.add_child(margen)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "CardInnerVBox"
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 6)
	margen.add_child(vbox)

	# 1. Banda superior de rareza / categoría + insignia de nivel
	var top_banner: PanelContainer = PanelContainer.new()
	top_banner.name = "CardTopBanner"
	top_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var est_banner: StyleBoxFlat = UIKit.crear_stylebox(
		Color(color_tema.r, color_tema.g, color_tema.b, 0.28),
		color_tema,
		0,
		4,
		6
	)
	est_banner.border_width_bottom = 2
	est_banner.content_margin_left = 7.0
	est_banner.content_margin_right = 7.0
	est_banner.content_margin_top = 4.0
	est_banner.content_margin_bottom = 4.0
	top_banner.add_theme_stylebox_override("panel", est_banner)
	vbox.add_child(top_banner)

	var banner_hbox: HBoxContainer = HBoxContainer.new()
	banner_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_hbox.add_theme_constant_override("separation", 4)
	top_banner.add_child(banner_hbox)

	var cat_label: Label = UIKit.crear_label(categoria_txt, 10, color_tema.lightened(0.35))
	cat_label.name = "CategoryLabel"
	cat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_label.clip_text = true
	banner_hbox.add_child(cat_label)

	var badge_panel: PanelContainer = PanelContainer.new()
	badge_panel.name = "CardLevelBadge"
	badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var est_badge: StyleBoxFlat = UIKit.crear_stylebox(
		Color(0.05, 0.04, 0.08, 0.92),
		UIKit.COLOR_ORO if es_reliquia else color_tema,
		1,
		3,
		4
	)
	est_badge.content_margin_left = 6.0
	est_badge.content_margin_right = 6.0
	est_badge.content_margin_top = 1.0
	est_badge.content_margin_bottom = 1.0
	badge_panel.add_theme_stylebox_override("panel", est_badge)
	banner_hbox.add_child(badge_panel)

	var nivel_label: Label = UIKit.crear_label(badge_inicial, 10, UIKit.COLOR_ORO if es_reliquia else UIKit.COLOR_TEXTO)
	nivel_label.name = "LevelBadgeLabel"
	nivel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_panel.add_child(nivel_label)

	# 2. Visor de medallón central con emblema protagonista y líneas ornamentales
	var medallion_frame: PanelContainer = PanelContainer.new()
	medallion_frame.name = "CardMedallionFrame"
	medallion_frame.custom_minimum_size = Vector2(0.0, 78.0)
	medallion_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medallion_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var col_med_bg: Color = Color(0.18, 0.13, 0.04, 0.92) if es_reliquia else Color(0.05, 0.04, 0.08, 0.94)
	var est_med: StyleBoxFlat = UIKit.crear_stylebox(col_med_bg, color_borde_base, 1, 4, 8)
	est_med.border_width_top = 2
	medallion_frame.add_theme_stylebox_override("panel", est_med)
	vbox.add_child(medallion_frame)

	var med_hbox: HBoxContainer = HBoxContainer.new()
	med_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	med_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_hbox.add_theme_constant_override("separation", 10)
	medallion_frame.add_child(med_hbox)

	var linea_med_l: ColorRect = ColorRect.new()
	linea_med_l.custom_minimum_size = Vector2(26.0, 2.0)
	linea_med_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linea_med_l.color = Color(color_borde_base.r, color_borde_base.g, color_borde_base.b, 0.65)
	linea_med_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_hbox.add_child(linea_med_l)

	var med_center: CenterContainer = CenterContainer.new()
	med_center.custom_minimum_size = Vector2(70.0, 70.0)
	med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_hbox.add_child(med_center)

	var icono_fondo: Control = UIKit.crear_icono_emblema_carta(icono_txt, color_tema)
	med_center.add_child(icono_fondo)

	var linea_med_r: ColorRect = ColorRect.new()
	linea_med_r.custom_minimum_size = Vector2(26.0, 2.0)
	linea_med_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linea_med_r.color = Color(color_borde_base.r, color_borde_base.g, color_borde_base.b, 0.65)
	linea_med_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_hbox.add_child(linea_med_r)

	# 3. Título de la carta
	var title_label: Label = UIKit.crear_label(titulo_txt, 17, UIKit.COLOR_ORO)
	title_label.name = "CardTitleLabel"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title_label)

	if es_encantamiento:
		var sub_elem: Label = UIKit.crear_label("Fuego · Veneno · Rayo · Sangrado", 10, color_tema.lightened(0.28))
		sub_elem.name = "EnchantmentElementsSubtitle"
		sub_elem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(sub_elem)

	# 4. Divisor ornamental compacto
	vbox.add_child(UIKit.crear_divisor_ornamental_medieval(color_borde_base))

	# 5. Placa destacada de efecto numérico
	var delta_panel: PanelContainer = PanelContainer.new()
	delta_panel.name = "CardStatHighlightBox"
	delta_panel.custom_minimum_size = Vector2(0.0, 42.0)
	delta_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	delta_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var estilo_delta: StyleBoxFlat = UIKit.crear_stylebox(Color(0.05, 0.04, 0.08, 0.96), color_borde_base, 1, 5, 6)
	estilo_delta.border_width_left = 4
	delta_panel.add_theme_stylebox_override("panel", estilo_delta)
	vbox.add_child(delta_panel)

	var stat_label: Label = UIKit.crear_label(texto_efecto, 13, color_tema.lightened(0.32))
	stat_label.name = "StatDeltaLabel"
	stat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	delta_panel.add_child(stat_label)

	# 6. Descripción legible con ajuste de líneas
	var desc_label: Label = UIKit.crear_label(desc_txt, 11, UIKit.COLOR_TEXTO_TENUE)
	desc_label.name = "DescriptionLabel"
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(desc_label)

	# 7. Pie interactivo de acción
	var footer_panel: PanelContainer = PanelContainer.new()
	footer_panel.name = "CardActionFooter"
	footer_panel.custom_minimum_size = Vector2(0.0, 28.0)
	footer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var est_footer: StyleBoxFlat = UIKit.crear_stylebox(
		Color(color_borde_base.r * 0.20, color_borde_base.g * 0.20, color_borde_base.b * 0.24, 0.95),
		color_borde_base,
		1,
		4,
		6
	)
	footer_panel.add_theme_stylebox_override("panel", est_footer)
	vbox.add_child(footer_panel)

	var footer_label: Label = UIKit.crear_label(pie_txt, 11, UIKit.COLOR_TEXTO)
	footer_label.name = "CardActionFooterLabel"
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer_panel.add_child(footer_label)

	carta.set_meta("card_color_base", color_borde_base)
	carta.set_meta("card_fondo_base", fondo_base)
	carta.set_meta("card_footer_panel", footer_panel)
	carta.set_meta("card_footer_label", footer_label)

	# 8. Botón invisible superpuesto para click y hover
	var boton: Button = Button.new()
	boton.name = ("WeaponOption_%s_Button" if es_mejora_arma else "Upgrade_%s_Button") % tipo
	boton.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boton.flat = true
	boton.focus_mode = Control.FOCUS_NONE
	boton.mouse_filter = Control.MOUSE_FILTER_STOP
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	boton.pressed.connect(callback)
	boton.mouse_entered.connect(_on_carta_mouse_entered.bind(carta, icono_fondo, color_borde_base))
	boton.mouse_exited.connect(_on_carta_mouse_exited.bind(carta, icono_fondo, color_borde_base))
	carta.add_child(boton)

	return {
		"panel": carta,
		"boton": boton,
		"cat_label": cat_label,
		"title_label": title_label,
		"desc_label": desc_label,
		"etiqueta_descripcion": desc_label,
		"stat_label": stat_label,
		"etiqueta_efecto": stat_label,
		"etiqueta_nivel": nivel_label,
		"icono_fondo": icono_fondo,
		"medallion_frame": medallion_frame,
		"footer_panel": footer_panel,
		"footer_label": footer_label,
		"color": color_tema,
		"categoria": categoria_txt,
		"tipo": tipo,
	}


func _on_carta_mouse_entered(carta: PanelContainer, icono_fondo: Control, _color_tema: Color) -> void:
	if carta == null or not is_instance_valid(carta):
		return
	var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	tw.tween_property(carta, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if icono_fondo != null and is_instance_valid(icono_fondo):
		tw.tween_property(icono_fondo, "modulate", Color(1.22, 1.22, 1.22, 1.0), 0.12)
		tw.tween_property(icono_fondo, "scale", Vector2(1.12, 1.12), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	carta.add_theme_stylebox_override("panel", _crear_estilo_carta_medieval(UIKit.COLOR_ORO, Color(0.16, 0.13, 0.20, 0.98), 3))
	var f_panel: PanelContainer = carta.get_meta("card_footer_panel", null) as PanelContainer
	var f_label: Label = carta.get_meta("card_footer_label", null) as Label
	if f_panel != null and is_instance_valid(f_panel):
		f_panel.add_theme_stylebox_override("panel", UIKit.crear_stylebox(UIKit.COLOR_BOTON_PRIMARIO, UIKit.COLOR_ORO, 2, 4, 6))
	if f_label != null and is_instance_valid(f_label):
		f_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84, 1.0))


func _on_carta_mouse_exited(carta: PanelContainer, icono_fondo: Control, color_tema: Color) -> void:
	if carta == null or not is_instance_valid(carta):
		return
	var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	tw.tween_property(carta, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if icono_fondo != null and is_instance_valid(icono_fondo):
		tw.tween_property(icono_fondo, "modulate", Color(1.0, 1.0, 1.0, 0.96), 0.12)
		tw.tween_property(icono_fondo, "scale", Vector2.ONE, 0.12)
	var col_borde_raw: Variant = carta.get_meta("card_color_base", color_tema)
	var col_fondo_raw: Variant = carta.get_meta("card_fondo_base", Color(0.08, 0.07, 0.11, 0.96))
	var col_borde: Color = col_borde_raw as Color if col_borde_raw is Color else color_tema
	var col_fondo: Color = col_fondo_raw as Color if col_fondo_raw is Color else Color(0.08, 0.07, 0.11, 0.96)
	carta.add_theme_stylebox_override("panel", _crear_estilo_carta_medieval(col_borde, col_fondo, 3))
	var f_panel: PanelContainer = carta.get_meta("card_footer_panel", null) as PanelContainer
	var f_label: Label = carta.get_meta("card_footer_label", null) as Label
	if f_panel != null and is_instance_valid(f_panel):
		f_panel.add_theme_stylebox_override(
			"panel",
			UIKit.crear_stylebox(Color(col_borde.r * 0.20, col_borde.g * 0.20, col_borde.b * 0.24, 0.95), col_borde, 1, 4, 6)
		)
	if f_label != null and is_instance_valid(f_label):
		f_label.add_theme_color_override("font_color", UIKit.COLOR_TEXTO)


func _construir_modal_altar() -> Control:
	var base: Dictionary = _construir_modal_base("RaidAltarModal", "ALTAR DE INCURSIÓN", 860.0, 520.0)
	var overlay: Control = base["overlay"] as Control
	var contenido: VBoxContainer = base["contenido"] as VBoxContainer

	etiqueta_subtitulo_altar = UIKit.crear_label("Elige tu recompensa", 14, UIKit.COLOR_ORO)
	etiqueta_subtitulo_altar.name = "SubtitleLabel"
	etiqueta_subtitulo_altar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contenido.add_child(etiqueta_subtitulo_altar)

	contenedor_opciones_altar = VBoxContainer.new()
	contenedor_opciones_altar.name = "OptionsVBox"
	contenedor_opciones_altar.alignment = BoxContainer.ALIGNMENT_CENTER
	contenedor_opciones_altar.add_theme_constant_override("separation", 10)
	contenido.add_child(contenedor_opciones_altar)

	var boton_luego: Button = UIKit.crear_boton("Decidir más tarde [Esc]", 14, Vector2(0.0, 32.0))
	boton_luego.name = "LaterButton"
	boton_luego.visible = false
	contenido.add_child(boton_luego)

	return overlay


# ============================================================================
# CONEXIÓN DE SEÑALES
# ============================================================================

func _conectar_senales_globales() -> void:
	SignalBus.salud_cambiada.connect(_on_salud_cambiada)
	SignalBus.energia_cambiada.connect(_on_energia_cambiada)
	SignalBus.recurso_especial_cambiado.connect(_on_recurso_especial_cambiado)
	SignalBus.cargas_dash_cambiadas.connect(_on_cargas_dash_cambiadas)
	SignalBus.camara_alternada.connect(_on_camara_alternada)
	SignalBus.arma_cambiada.connect(_on_arma_cambiada)
	SignalBus.hechizo_seleccionado.connect(_on_hechizo_seleccionado)
	SignalBus.hechizo_lanzado.connect(_on_hechizo_lanzado)
	SignalBus.modo_berserker_estado.connect(_on_modo_berserker_estado)
	SignalBus.parry_ejecutado.connect(_on_parry_ejecutado)
	SignalBus.escudo_inhabilitado.connect(_on_escudo_inhabilitado)
	SignalBus.combo_actualizado.connect(_on_combo_actualizado)
	SignalBus.experiencia_ganada.connect(_on_experiencia_ganada)
	SignalBus.nivel_subido.connect(_on_nivel_subido)
	SignalBus.material_arma_recolectado.connect(_on_material_arma_recolectado)
	SignalBus.altar_incursion_activado.connect(_on_altar_incursion_activado)
	SignalBus.ronda_iniciada.connect(_on_ronda_iniciada)
	SignalBus.ronda_completada.connect(_on_ronda_completada)
	SignalBus.jefe_aparecido.connect(_on_jefe_aparecido)
	SignalBus.jefe_salud_cambiada.connect(_on_jefe_salud_cambiada)
	SignalBus.jugador_sin_salud.connect(_on_jugador_sin_salud)
	SignalBus.incursion_finalizada.connect(_on_incursion_finalizada)

	get_tree().node_added.connect(_on_nodo_agregado)


func _conectar_interactuables_existentes() -> void:
	for nodo: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
		_conectar_interactuable(nodo)


func _on_nodo_agregado(nodo: Node) -> void:
	if nodo is WeaponUpgradeNode or nodo is RaidAltar:
		_conectar_interactuable(nodo)


func _conectar_interactuable(nodo: Node) -> void:
	if nodo is WeaponUpgradeNode:
		var mejora: WeaponUpgradeNode = nodo
		if not mejora.mejora_arma_pendiente.is_connected(_on_mejora_arma_pendiente):
			mejora.mejora_arma_pendiente.connect(_on_mejora_arma_pendiente)
	elif nodo is RaidAltar:
		var altar: RaidAltar = nodo
		var receptor: Callable = _on_altar_opciones_generadas.bind(altar)
		if not altar.opciones_generadas.is_connected(receptor):
			altar.opciones_generadas.connect(receptor)


# ============================================================================
# SINCRONIZACIÓN INICIAL
# ============================================================================

func _sincronizar_estado_inicial() -> void:
	var vida_max: float = float(GameManager.estadisticas_jugador.get("vida_max", 100.0))
	var energia_max: float = float(GameManager.estadisticas_jugador.get("energia_max", 100.0))
	_on_salud_cambiada(vida_max, vida_max)
	_on_energia_cambiada(energia_max, energia_max)

	var stats_clase: Dictionary = CombatDatabase.obtener_stats_clase(GameManager.clase_actual)
	var tipo_recurso: String = str(stats_clase.get("tipo_recurso", "Mana"))
	if tipo_recurso == "Mana":
		var mana_max: float = float(GameManager.estadisticas_jugador.get("mana_max", 100.0))
		_on_recurso_especial_cambiado(mana_max, mana_max, tipo_recurso)
	else:
		_on_recurso_especial_cambiado(0.0, float(stats_clase.get("max_recurso_especial", 100.0)), tipo_recurso)

	_on_cargas_dash_cambiadas(int(stats_clase.get("cargas_dash", 2)), int(stats_clase.get("cargas_dash", 2)))

	etiqueta_ronda.text = "RONDA %d / %d" % [clampi(GameManager.ronda_actual, 1, TOTAL_RONDAS_INCURSION), TOTAL_RONDAS_INCURSION]
	etiqueta_ronda.visible = false
	_tiempo_anuncio_ronda = 0.0
	_tiempo_ronda_banner = 0.0
	_on_experiencia_ganada(0, GameManager.xp_actual, CombatDatabase.calcular_xp_requerida_nivel(GameManager.nivel_actual))
	_on_arma_cambiada(GameManager.arma_principal_equipada, GameManager.arma_secundaria_equipada)
	_on_combo_actualizado(GameManager.combo_actual, GameManager.tiempo_restante_combo)
	_cantidad_hechizos_cacheada = -1
	_refrescar_ranuras_hechizos()
	_actualizar_aviso_mejora()
	_actualizar_reloj()


# ============================================================================
# MANEJADORES DE SEÑALES: ESTADO DEL JUGADOR
# ============================================================================

func _actualizar_barra(barra: ProgressBar, actual: float, maximo: float) -> void:
	if barra == null:
		return
	barra.max_value = maxf(1.0, maximo)
	barra.value = clampf(actual, 0.0, barra.max_value)
	var texto: Node = barra.get_node_or_null("ValueLabel")
	if texto is Label:
		var etiqueta: Label = texto
		etiqueta.text = "%d / %d" % [roundi(actual), roundi(maximo)]


func _on_salud_cambiada(actual: float, maxima: float) -> void:
	_actualizar_barra(barra_salud, actual, maxima)


func _on_energia_cambiada(actual: float, maxima: float) -> void:
	_actualizar_barra(barra_energia, actual, maxima)


func _on_recurso_especial_cambiado(actual: float, maximo: float, tipo_recurso: String) -> void:
	_tipo_recurso_actual = tipo_recurso
	_actualizar_barra(barra_recurso, actual, maximo)
	if tipo_recurso == "Rabia":
		etiqueta_recurso_titulo.text = "RABIA"
	else:
		etiqueta_recurso_titulo.text = "MANÁ"
	_aplicar_color_recurso()


func _aplicar_color_recurso() -> void:
	if barra_recurso == null:
		return
	if _tipo_recurso_actual == "Rabia":
		UIKit.colorear_barra(barra_recurso, COLOR_BERSERKER if _berserker_activo else COLOR_RABIA)
	else:
		UIKit.colorear_barra(barra_recurso, COLOR_MANA)


func _on_modo_berserker_estado(activo: bool, duracion: float) -> void:
	_berserker_activo = activo
	_tiempo_berserker_restante = duracion if activo else 0.0
	etiqueta_berserker.visible = activo
	if activo:
		etiqueta_berserker.text = "¡MODO BERSERKER! %.1f s" % _tiempo_berserker_restante
	_aplicar_color_recurso()


func _on_cargas_dash_cambiadas(cargas_actuales: int, cargas_maximas: int) -> void:
	if contenedor_pips_dash == null:
		return
	if _maximo_dash_pips != cargas_maximas:
		for hijo: Node in contenedor_pips_dash.get_children():
			contenedor_pips_dash.remove_child(hijo)
			hijo.queue_free()
		for i: int in range(cargas_maximas):
			var pip: ColorRect = ColorRect.new()
			pip.name = "DashPip%d" % (i + 1)
			pip.custom_minimum_size = Vector2(26.0, 12.0)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			contenedor_pips_dash.add_child(pip)
		_maximo_dash_pips = cargas_maximas

	var pips: Array[Node] = contenedor_pips_dash.get_children()
	for i: int in range(pips.size()):
		var pip_color: ColorRect = pips[i] as ColorRect
		if pip_color != null:
			pip_color.color = Color(0.35, 0.85, 0.95, 1.0) if i < cargas_actuales else Color(0.16, 0.20, 0.24, 1.0)


func _on_camara_alternada(es_primera_persona: bool) -> void:
	etiqueta_camara.text = "CÁMARA: %s" % ("1P" if es_primera_persona else "3P")


func _on_parry_ejecutado(exitoso: bool) -> void:
	if exitoso:
		_mostrar_aviso("¡PARRY PERFECTO!", UIKit.COLOR_ORO)
	else:
		_mostrar_aviso("PARRY FALLIDO", UIKit.COLOR_PELIGRO)


func _on_escudo_inhabilitado(tiempo_enfriamiento: float) -> void:
	_tiempo_escudo_restante = maxf(0.0, tiempo_enfriamiento)
	etiqueta_escudo_inhabilitado.visible = _tiempo_escudo_restante > 0.0
	etiqueta_escudo_inhabilitado.text = "ESCUDO INHABILITADO: %.1f s" % _tiempo_escudo_restante


func _mostrar_aviso(texto: String, color: Color) -> void:
	if etiqueta_aviso_combate == null:
		return
	etiqueta_aviso_combate.text = texto
	etiqueta_aviso_combate.add_theme_color_override("font_color", color)
	etiqueta_aviso_combate.visible = true
	_tiempo_aviso_combate = DURACION_AVISO_COMBATE_S


# ============================================================================
# MANEJADORES DE SEÑALES: RONDA, JEFE, COMBO, XP
# ============================================================================

func _on_ronda_iniciada(numero_ronda: int, _total_enemigos: int) -> void:
	ocultar_aviso_altar_obligatorio()
	if numero_ronda > TOTAL_RONDAS_INCURSION:
		etiqueta_ronda.text = "RONDA %d (CICLO %d)" % [numero_ronda, int(ceil(float(numero_ronda) / 10.0))]
	else:
		etiqueta_ronda.text = "RONDA %d / %d" % [clampi(numero_ronda, 1, TOTAL_RONDAS_INCURSION), TOTAL_RONDAS_INCURSION]
	etiqueta_ronda.visible = true
	_tiempo_anuncio_ronda = 3.0
	_tiempo_ronda_banner = 3.0
	if panel_debug_sandbox != null and panel_debug_sandbox.visible:
		_refrescar_panel_debug_sandbox()


func _on_ronda_completada(numero_ronda: int) -> void:
	if numero_ronda > TOTAL_RONDAS_INCURSION:
		etiqueta_ronda.text = "¡RONDA %d (CICLO %d) COMPLETADA!" % [numero_ronda, int(ceil(float(numero_ronda) / 10.0))]
	else:
		etiqueta_ronda.text = "¡RONDA %d COMPLETADA!" % numero_ronda
	etiqueta_ronda.visible = true
	_tiempo_anuncio_ronda = 3.0
	_tiempo_ronda_banner = 3.0
	_mostrar_aviso("¡Ronda %d completada!" % numero_ronda, UIKit.COLOR_EXITO)


func _on_jefe_aparecido(nombre_jefe: String, vida_maxima: float) -> void:
	panel_jefe.visible = true
	etiqueta_nombre_jefe.text = nombre_jefe.to_upper()
	_actualizar_barra(barra_jefe, vida_maxima, vida_maxima)


func _on_jefe_salud_cambiada(vida_actual: float, vida_maxima: float) -> void:
	if not panel_jefe.visible and vida_actual > 0.0:
		panel_jefe.visible = true
	_actualizar_barra(barra_jefe, vida_actual, vida_maxima)
	if vida_actual <= 0.0:
		panel_jefe.visible = false


func _on_combo_actualizado(combo_actual: int, tiempo_restante: float) -> void:
	etiqueta_combo.text = "x%d" % combo_actual
	barra_combo.max_value = GameManager.DURACION_COMBO_MAX
	barra_combo.value = clampf(tiempo_restante, 0.0, GameManager.DURACION_COMBO_MAX)
	var mostrar_combo: bool = combo_actual > 0 and tiempo_restante > 0.0
	etiqueta_combo.visible = mostrar_combo
	barra_combo.visible = mostrar_combo


func _on_experiencia_ganada(_xp_ganada: int, xp_actual: int, xp_requerida: int) -> void:
	etiqueta_nivel.text = "NIVEL %d" % GameManager.nivel_actual
	var texto_barra: Node = barra_xp.get_node_or_null("ValueLabel")
	_actualizar_barra(barra_xp, float(xp_actual), float(xp_requerida))
	if texto_barra is Label:
		var etiqueta: Label = texto_barra
		etiqueta.text = "%d / %d XP" % [xp_actual, xp_requerida]


func _on_nivel_subido(nuevo_nivel: int, _puntos_disponibles: int) -> void:
	etiqueta_nivel.text = "NIVEL %d" % nuevo_nivel
	_actualizar_aviso_mejora()
	_mostrar_aviso("¡NIVEL %d!" % nuevo_nivel, UIKit.COLOR_ORO)
	if UIKit.auto_abrir_menu_nivel and _modal_activo.is_empty():
		_temporizador_apertura_nivel = DELAY_APERTURA_SUBIDA_NIVEL_S


func _actualizar_aviso_mejora() -> void:
	if etiqueta_aviso_mejora == null:
		return
	var puntos: int = GameManager.puntos_mejora_disponibles
	etiqueta_aviso_mejora.visible = puntos > 0
	if puntos > 0:
		etiqueta_aviso_mejora.text = "¡%d PUNTO(S) DE MEJORA! [U]" % puntos


func _animar_aviso_mejora() -> void:
	if etiqueta_aviso_mejora != null and etiqueta_aviso_mejora.visible:
		var brillo: float = 0.60 + 0.40 * sin(_tiempo_flash * 6.0)
		etiqueta_aviso_mejora.modulate = Color(1.0, 1.0, 1.0, brillo)


# ============================================================================
# MANEJADORES DE SEÑALES: ARMAS Y HECHIZOS
# ============================================================================

func _formatear_arma(prefijo: String, arma: WeaponData) -> String:
	if arma == null:
		return "%s: -" % prefijo
	return "%s: %s  Nv.%d  Daño %.0f\n%s" % [prefijo, arma.nombre, arma.nivel, arma.obtener_dano_actual(), UIKit.formatear_stacks(arma)]


func _on_arma_cambiada(arma_activa: WeaponData, arma_secundaria: WeaponData) -> void:
	etiqueta_arma_activa.text = _formatear_arma("ACTIVA", arma_activa)
	etiqueta_arma_reserva.text = _formatear_arma("RESERVA [Q]", arma_secundaria)

	var jugador_nodo: Node = get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER) if is_inside_tree() else null
	_actualizar_recuadro_arma_3d(arma_activa, jugador_nodo)


func _actualizar_recuadro_arma_3d(arma: WeaponData, jugador_nodo: Node = null) -> void:
	_arma_mostrada_hud_ref = arma
	_nivel_arma_mostrada_hud = arma.nivel if arma != null else -1

	if etiqueta_slot_arma_box != null:
		etiqueta_slot_arma_box.visible = false
		if GameManager.clase_actual == "Hechicero" or (arma == null and GameManager.arma_secundaria_equipada == null):
			etiqueta_slot_arma_box.text = "ARMA ÚNICA"
		else:
			var usando_principal: bool = true
			if jugador_nodo != null:
				usando_principal = bool(jugador_nodo.get("usando_arma_principal"))
			etiqueta_slot_arma_box.text = "ACTIVA [Q]" if usando_principal else "SECUNDARIA [Q]"

	if etiqueta_nombre_arma_box != null:
		etiqueta_nombre_arma_box.visible = false
		if arma != null:
			etiqueta_nombre_arma_box.text = "%s Nv.%d" % [arma.nombre, arma.nivel]
		else:
			etiqueta_nombre_arma_box.text = "-"

	if pivote_arma_hud_3d != null:
		for c: Node in pivote_arma_hud_3d.get_children():
			c.queue_free()
		if arma != null:
			var modelo_3d: Node3D = _crear_malla_arma_procedural_hud(arma)
			pivote_arma_hud_3d.add_child(modelo_3d)


func _crear_malla_arma_procedural_hud(arma: WeaponData) -> Node3D:
	var raiz: Node3D = Node3D.new()
	raiz.name = "HUDWeaponModel"
	if arma == null:
		return raiz

	raiz.scale = Vector3.ONE * 0.80
	raiz.position = Vector3(0.0, 0.05, 0.0)

	var id_arma: String = arma.id
	var usa_escudo_hud: bool = (
		GameManager.clase_actual == "Caballero"
		and (arma.usa_escudo or id_arma in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"])
		and id_arma != "claymore"
		and not bool(arma.parametros_especiales.get("deshabilita_escudo", false))
	)

	var modelo_principal: Node3D = LowPolyModelFactory.construir_arma_detallada(arma)
	if usa_escudo_hud:
		modelo_principal.position = Vector3(0.16, 0.0, 0.0)
		raiz.add_child(modelo_principal)
		var modelo_escudo: Node3D = LowPolyModelFactory.construir_escudo_detallado(arma)
		modelo_escudo.position = Vector3(-0.24, 0.28, 0.06)
		modelo_escudo.rotation_degrees = Vector3(0.0, 18.0, 0.0)
		raiz.add_child(modelo_escudo)
	elif id_arma == "dos_hachas":
		modelo_principal.position = Vector3(0.18, 0.0, 0.0)
		modelo_principal.rotation_degrees = Vector3(0.0, 0.0, -10.0)
		raiz.add_child(modelo_principal)
		var modelo_hacha_izq: Node3D = LowPolyModelFactory.construir_arma_detallada("dos_hachas_izq", "Hacha Izquierda")
		modelo_hacha_izq.position = Vector3(-0.18, 0.0, 0.0)
		modelo_hacha_izq.rotation_degrees = Vector3(0.0, 0.0, 10.0)
		raiz.add_child(modelo_hacha_izq)
	elif id_arma == "manos_agarre":
		modelo_principal.position = Vector3(0.18, 0.08, 0.0)
		raiz.add_child(modelo_principal)
		var modelo_guante_izq: Node3D = LowPolyModelFactory.construir_arma_detallada("manos_agarre_izq", "Guantelete Izquierdo")
		modelo_guante_izq.position = Vector3(-0.18, 0.08, 0.0)
		raiz.add_child(modelo_guante_izq)
	else:
		raiz.add_child(modelo_principal)

	return raiz


func _agregar_box_hud(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tam
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	padre.add_child(mi)


func _agregar_cylinder_hud(padre: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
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


func _agregar_sphere_hud(padre: Node3D, r: float, pos: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 10
	sm.rings = 5
	sm.material = mat
	mi.mesh = sm
	mi.position = pos
	padre.add_child(mi)


func _on_hechizo_seleccionado(_hechizo: SpellData, indice: int) -> void:
	_indice_hechizo_seleccionado = indice
	_cantidad_hechizos_cacheada = -1
	_refrescar_ranuras_hechizos()


func _on_hechizo_lanzado(hechizo: SpellData, cooldown_efectivo: float) -> void:
	if hechizo == null:
		return
	_cooldowns_hechizos[hechizo.id] = maxf(0.0, cooldown_efectivo)


func _refrescar_ranuras_hechizos() -> void:
	var total_hechizos: int = GameManager.hechizos_obtenidos.size()
	_cantidad_hechizos_cacheada = total_hechizos
	var es_barbaro: bool = GameManager.clase_actual == "Barbaro"

	if panel_inferior != null:
		panel_inferior.visible = (not es_barbaro) and total_hechizos > 0

	for i: int in range(ranuras_panel.size()):
		var panel: PanelContainer = ranuras_panel[i]
		var etiqueta_nombre: Label = ranuras_nombre[i]
		var tiene_hechizo: bool = (not es_barbaro) and i < total_hechizos

		panel.visible = tiene_hechizo
		if tiene_hechizo:
			var datos: SpellData = CombatDatabase.obtener_hechizo(GameManager.hechizos_obtenidos[i])
			etiqueta_nombre.text = datos.nombre.left(4).to_upper()
			var seleccionado: bool = (i == _indice_hechizo_seleccionado)
			var borde: Color = UIKit.COLOR_ORO if seleccionado else Color(0.35, 0.32, 0.28, 1.0)
			var fondo: Color = Color(0.24, 0.18, 0.10, 0.95) if seleccionado else Color(0.10, 0.09, 0.12, 0.95)
			panel.add_theme_stylebox_override("panel", UIKit.crear_stylebox(fondo, borde, 2 if seleccionado else 1, 2))
			panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			etiqueta_nombre.text = ""
			ranuras_cooldown[i].text = ""


# ============================================================================
# TEMPORIZADORES EN VIVO
# ============================================================================

func _actualizar_reloj() -> void:
	if etiqueta_tiempo != null:
		etiqueta_tiempo.text = GameManager.formatear_tiempo(int(GameManager.tiempo_partida_segundos))


func _actualizar_temporizadores(delta: float) -> void:
	if _tiempo_anuncio_ronda > 0.0:
		_tiempo_anuncio_ronda = maxf(0.0, _tiempo_anuncio_ronda - delta)
		if _tiempo_anuncio_ronda <= 0.0 and etiqueta_ronda != null:
			etiqueta_ronda.visible = false

	if _tiempo_aviso_combate > 0.0:
		_tiempo_aviso_combate = maxf(0.0, _tiempo_aviso_combate - delta)
		if _tiempo_aviso_combate <= 0.0:
			etiqueta_aviso_combate.visible = false

	if _tiempo_escudo_restante > 0.0:
		_tiempo_escudo_restante = maxf(0.0, _tiempo_escudo_restante - delta)
		etiqueta_escudo_inhabilitado.text = "ESCUDO INHABILITADO: %.1f s" % _tiempo_escudo_restante
		if _tiempo_escudo_restante <= 0.0:
			etiqueta_escudo_inhabilitado.visible = false

	if _berserker_activo and _tiempo_berserker_restante > 0.0:
		_tiempo_berserker_restante = maxf(0.0, _tiempo_berserker_restante - delta)
		etiqueta_berserker.text = "¡MODO BERSERKER! %.1f s" % _tiempo_berserker_restante

	if not _cooldowns_hechizos.is_empty():
		for clave: Variant in _cooldowns_hechizos.keys():
			_cooldowns_hechizos[clave] = maxf(0.0, float(_cooldowns_hechizos[clave]) - delta)
		_actualizar_textos_cooldown_hechizos()


func _actualizar_textos_cooldown_hechizos() -> void:
	if GameManager.clase_actual == "Barbaro":
		return
	for i: int in range(ranuras_cooldown.size()):
		if i >= GameManager.hechizos_obtenidos.size():
			ranuras_cooldown[i].text = ""
			continue
		var restante: float = float(_cooldowns_hechizos.get(GameManager.hechizos_obtenidos[i], 0.0))
		ranuras_cooldown[i].text = "%.1f" % restante if restante > 0.0 else ""


# ============================================================================
# GESTIÓN DE MODALES (PAUSA + RATÓN + COLA)
# ============================================================================

func _mostrar_modal(identificador: String) -> void:
	_modal_activo = identificador
	_cooldown_seguridad_cartas = COOLDOWN_SEGURIDAD_CARTAS_S
	_ocultar_overlays()
	if crosshair_central != null:
		crosshair_central.visible = false
	match identificador:
		"nivel":
			modal_subida_nivel.visible = true
		"arma":
			modal_mejora_arma.visible = true
		"altar":
			modal_altar.visible = true

	if not get_tree().paused:
		get_tree().paused = true
		_modal_pauso_arbol = true
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)


func _ocultar_overlays() -> void:
	if crosshair_central != null:
		crosshair_central.visible = true
	if modal_subida_nivel != null:
		modal_subida_nivel.visible = false
	if modal_mejora_arma != null:
		modal_mejora_arma.visible = false
	if modal_altar != null:
		modal_altar.visible = false


func _procesar_pendientes() -> void:
	if not _modal_activo.is_empty() or not _es_valido():
		return

	if _mejoras_arma_pendientes > 0:
		_nodo_mejora_actual = _extraer_nodo_mejora_valido()
		_preparar_modal_arma()
		_mostrar_modal("arma")
		return

	while not _altares_pendientes.is_empty():
		var pendiente: Dictionary = _altares_pendientes.pop_front()
		var altar_raw: Variant = pendiente.get("altar", null)
		if not is_instance_valid(altar_raw):
			continue
		var altar_pendiente: RaidAltar = altar_raw as RaidAltar
		if altar_pendiente == null or altar_pendiente.is_queued_for_deletion():
			continue
		var opciones_pendientes: Array[Dictionary] = []
		var opciones_raw: Variant = pendiente.get("opciones", [])
		if opciones_raw is Array:
			var arreglo: Array = opciones_raw
			for item: Variant in arreglo:
				if item is Dictionary:
					var dict_item: Dictionary = item
					opciones_pendientes.append(dict_item)
		_altar_actual = altar_pendiente
		_preparar_modal_altar(opciones_pendientes)
		_mostrar_modal("altar")
		return

	_restaurar_estado_juego()


func _restaurar_estado_juego() -> void:
	if _modal_pauso_arbol:
		_modal_pauso_arbol = false
		get_tree().paused = false
	if not get_tree().paused:
		UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func _extraer_nodo_mejora_valido() -> WeaponUpgradeNode:
	while not _nodos_mejora_pendientes.is_empty():
		var candidato_raw: Variant = _nodos_mejora_pendientes.pop_front()
		if not is_instance_valid(candidato_raw):
			continue
		var candidato: WeaponUpgradeNode = candidato_raw as WeaponUpgradeNode
		if candidato != null and not candidato.is_queued_for_deletion():
			return candidato
	return null


func _on_material_arma_recolectado() -> void:
	_mejoras_arma_pendientes += 1
	call_deferred("_procesar_pendientes")


func _on_mejora_arma_pendiente(nodo: WeaponUpgradeNode) -> void:
	if nodo != null and not _nodos_mejora_pendientes.has(nodo):
		_nodos_mejora_pendientes.append(nodo)


func _on_altar_opciones_generadas(opciones: Array[Dictionary], altar: RaidAltar) -> void:
	for pendiente: Dictionary in _altares_pendientes:
		if pendiente.get("altar", null) == altar:
			return
	if _modal_activo == "altar" and _altar_actual == altar:
		return
	_altares_pendientes.append({"altar": altar, "opciones": opciones.duplicate(true)})
	call_deferred("_procesar_pendientes")


func _obtener_distancia_al_altar_m() -> int:
	if not is_inside_tree():
		return 0
	var pos_altar: Vector3 = Vector3.ZERO
	var arbol: SceneTree = get_tree()
	if arbol != null:
		for nodo_int: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
			if nodo_int is RaidAltar and is_instance_valid(nodo_int) and not nodo_int.is_queued_for_deletion():
				var altar_3d: Node3D = nodo_int as Node3D
				if altar_3d.is_inside_tree():
					pos_altar = altar_3d.global_position
				else:
					pos_altar = altar_3d.position
				break

	var pos_jug: Vector3 = Vector3.ZERO
	var jugador_ref: Node = _obtener_jugador()
	if jugador_ref is Node3D and is_instance_valid(jugador_ref):
		var jug_3d: Node3D = jugador_ref as Node3D
		pos_jug = jug_3d.global_position if jug_3d.is_inside_tree() else jug_3d.position

	var dist_xz: float = Vector2(pos_jug.x - pos_altar.x, pos_jug.z - pos_altar.z).length()
	return maxi(0, int(roundf(dist_xz)))


func _actualizar_texto_aviso_altar_obligatorio() -> void:
	if etiqueta_aviso_altar_obligatorio == null:
		return
	var dist_m: int = _obtener_distancia_al_altar_m()
	etiqueta_aviso_altar_obligatorio.text = "¡ALTAR DE INCURSIÓN LISTO! Ve al centro (%d m) y elige arma o hechizo [E] para iniciar la Ronda %d" % [
		dist_m,
		_ronda_siguiente_altar_pendiente,
	]


func mostrar_aviso_altar_obligatorio(ronda_completada: int) -> void:
	_altar_obligatorio_activo = true
	_ronda_siguiente_altar_pendiente = ronda_completada + 1
	_tiempo_pulso_banner_altar = 0.0
	_actualizar_texto_aviso_altar_obligatorio()
	if panel_aviso_altar_obligatorio != null:
		panel_aviso_altar_obligatorio.modulate = Color.WHITE
		panel_aviso_altar_obligatorio.visible = true


func ocultar_aviso_altar_obligatorio() -> void:
	_altar_obligatorio_activo = false
	if panel_aviso_altar_obligatorio != null:
		panel_aviso_altar_obligatorio.visible = false
		panel_aviso_altar_obligatorio.modulate = Color.WHITE


func esta_aviso_altar_obligatorio_visible() -> bool:
	return _altar_obligatorio_activo and panel_aviso_altar_obligatorio != null and panel_aviso_altar_obligatorio.visible


func _on_altar_incursion_activado(ronda_actual: int) -> void:
	mostrar_aviso_altar_obligatorio(ronda_actual)
	_mostrar_aviso("¡ALTAR DE INCURSIÓN (Ronda %d)! Pulsa [E] cerca de él" % ronda_actual, UIKit.COLOR_ORO)


func _on_jugador_sin_salud(_tiene_vida_extra: bool) -> void:
	cerrar_todos_los_modales_sin_restaurar()


func _on_incursion_finalizada(_victoria: bool, _registro: Dictionary) -> void:
	ocultar_aviso_altar_obligatorio()
	cerrar_todos_los_modales_sin_restaurar()


# ============================================================================
# CONTENIDO DE LOS MODALES
# ============================================================================

func _generar_tres_opciones_aleatorias_nivel() -> Array[String]:
	var es_barbaro: bool = (GameManager.clase_actual == "Barbaro")
	var pool_estandar: Array[String] = ["vida", "energia", "dano", "regeneracion", "dash_extra", "salto_extra"]
	if es_barbaro:
		pool_estandar.append("berserker")
	else:
		pool_estandar.append("mana")

	# Barajado determinista ligado a la semilla de progresión
	for i: int in range(pool_estandar.size() - 1, 0, -1):
		var j: int = GameManager.rng_progresion.randi_range(0, i)
		var tmp: String = pool_estandar[i]
		pool_estandar[i] = pool_estandar[j]
		pool_estandar[j] = tmp

	var incluir_vida_extra: bool = false
	if GameManager.puede_comprar_vida_extra() and GameManager.rng_progresion.randf() < 0.12:
		incluir_vida_extra = true

	_opciones_nivel_actuales.clear()
	if incluir_vida_extra:
		_opciones_nivel_actuales.append("vida_extra")
		for i: int in range(mini(2, pool_estandar.size())):
			_opciones_nivel_actuales.append(pool_estandar[i])
		for i: int in range(_opciones_nivel_actuales.size() - 1, 0, -1):
			var j: int = GameManager.rng_progresion.randi_range(0, i)
			var tmp2: String = _opciones_nivel_actuales[i]
			_opciones_nivel_actuales[i] = _opciones_nivel_actuales[j]
			_opciones_nivel_actuales[j] = tmp2
	else:
		for i: int in range(mini(3, pool_estandar.size())):
			_opciones_nivel_actuales.append(pool_estandar[i])

	return _opciones_nivel_actuales


func _refrescar_modal_nivel() -> void:
	var es_barbaro: bool = GameManager.clase_actual == "Barbaro"
	var puntos: int = GameManager.puntos_mejora_disponibles
	etiqueta_puntos_nivel.text = "Nivel %d  |  Puntos de mejora disponibles: %d" % [GameManager.nivel_actual, puntos]

	if _opciones_nivel_actuales.is_empty():
		_generar_tres_opciones_aleatorias_nivel()

	var stats: Dictionary = GameManager.estadisticas_jugador
	var hp_act: float = float(stats.get("vida_max", 100.0))
	var en_act: float = float(stats.get("energia_max", 100.0))
	var dano_act: float = float(stats.get("multiplicador_dano", 1.0))
	var reg_act: float = float(stats.get("regen_salud_seg", 1.5))
	var dash_max_actual: int = 2 + int(stats.get("cargas_dash_extra", 0))
	var saltos_max_actual: int = int(stats.get("saltos_aire_extra", 0))
	var mana_act: float = float(stats.get("mana_max", 100.0))
	var bers_act: float = float(stats.get("duracion_berserker_extra", 0.0))
	var vidas_act: int = int(stats.get("vidas_extra_disponibles", 0))

	for tipo: Variant in paneles_cartas_nivel.keys():
		var str_tipo: String = str(tipo)
		var c_dict: Dictionary = paneles_cartas_nivel[str_tipo]
		var panel_carta: PanelContainer = c_dict["panel"] as PanelContainer
		var boton: Button = c_dict["boton"] as Button
		var cat_label: Label = c_dict["cat_label"] as Label
		var stat_label: Label = c_dict["stat_label"] as Label
		var nivel_label: Label = c_dict.get("etiqueta_nivel", null) as Label

		if not _opciones_nivel_actuales.has(str_tipo):
			panel_carta.visible = false
			continue

		panel_carta.visible = true
		var habilitado: bool = puntos > 0
		var nivel_mejora: int = GameManager.obtener_nivel_mejora_personaje(str_tipo)
		cat_label.text = str(c_dict["categoria"])
		if nivel_label != null:
			nivel_label.text = "RELIQUIA" if str_tipo == "vida_extra" else "Nv.%d → %d" % [nivel_mejora, nivel_mejora + 1]

		match str_tipo:
			"vida":
				stat_label.text = "+20 HP Máx. (%d -> %d)" % [roundi(hp_act), roundi(hp_act + 20)]
			"energia":
				stat_label.text = "+20 Energía (%d -> %d)" % [roundi(en_act), roundi(en_act + 20)]
			"dano":
				stat_label.text = "+15%% Daño (x%.2f -> x%.2f)" % [dano_act, dano_act + 0.15]
			"regeneracion":
				stat_label.text = "+0.8 HP/s (%.1f -> %.1f HP/s)" % [reg_act, reg_act + 0.8]
			"dash_extra":
				stat_label.text = "+1 Carga Dash (%d -> %d)" % [dash_max_actual, dash_max_actual + 1]
			"salto_extra":
				stat_label.text = "+1 Salto Aéreo (%d -> %d)" % [saltos_max_actual, saltos_max_actual + 1]
			"mana":
				if es_barbaro:
					stat_label.text = "No disponible para Bárbaro"
					habilitado = false
				else:
					stat_label.text = "+25 Maná (%d -> %d)" % [roundi(mana_act), roundi(mana_act + 25)]
			"berserker":
				stat_label.text = "+2.5 s Berserker (%.1f s -> %.1f s)" % [bers_act, bers_act + 2.5]
				habilitado = habilitado and es_barbaro
			"vida_extra":
				if GameManager.puede_comprar_vida_extra():
					stat_label.text = "+1 Vida Extra (%d -> %d)" % [vidas_act, vidas_act + 1]
				else:
					stat_label.text = "Bloqueada (1 cada 5 niveles)"
					habilitado = false

		boton.disabled = not habilitado
		panel_carta.modulate = Color.WHITE if habilitado else Color(0.65, 0.65, 0.72, 0.90)


func _preparar_modal_arma() -> void:
	if boton_objetivo_principal != null:
		boton_objetivo_principal.visible = false
	if boton_objetivo_secundaria != null:
		boton_objetivo_secundaria.visible = false

	var principal: WeaponData = GameManager.arma_principal_equipada
	var secundaria: WeaponData = GameManager.arma_secundaria_equipada

	if GameManager.clase_actual == "Hechicero" or secundaria == null:
		_es_arma_objetivo_principal_aleatoria = true
	elif principal == null:
		_es_arma_objetivo_principal_aleatoria = false
	else:
		_es_arma_objetivo_principal_aleatoria = (GameManager.rng_progresion.randi() % 2 == 0)

	var arma_objetivo: WeaponData = principal if _es_arma_objetivo_principal_aleatoria else secundaria

	if arma_objetivo != null and etiqueta_arma_elegida_azar != null:
		var tipo_slot_txt: String = "ARMA PRINCIPAL" if _es_arma_objetivo_principal_aleatoria else "ARMA SECUNDARIA"
		if GameManager.clase_actual == "Hechicero":
			tipo_slot_txt = "ARMA ARCANA"
		etiqueta_arma_elegida_azar.text = "ARMA SELECCIONADA AL AZAR (%s): %s [Nv.%d]" % [
			tipo_slot_txt,
			arma_objetivo.nombre.to_upper(),
			arma_objetivo.nivel
		]

	# Actualizamos el resumen del arma objetivo y las estadísticas mostradas en las 3 cartas de arma
	if arma_objetivo != null:
		var dano_actual: float = arma_objetivo.obtener_dano_actual()
		var cadencia_actual: float = arma_objetivo.obtener_velocidad_actual()
		if etiqueta_resumen_arma_modal != null:
			var stacks_txt: String = UIKit.formatear_stacks(arma_objetivo)
			etiqueta_resumen_arma_modal.text = "Nivel %d  |  Daño actual: %.0f  |  Cadencia: %.2f/s  |  Elementos: %s" % [
				arma_objetivo.nivel,
				dano_actual,
				cadencia_actual,
				stacks_txt
			]

		var texto_prog_arma: String = "Nv.%d → %d" % [arma_objetivo.nivel, arma_objetivo.nivel + 1]
		if paneles_cartas_arma.has("velocidad"):
			var dict_v: Dictionary = paneles_cartas_arma["velocidad"]
			var lbl_v: Label = dict_v["stat_label"] as Label
			lbl_v.text = "+12%% Cadencia (%.2f -> %.2f/s)" % [cadencia_actual, cadencia_actual * 1.12]
			var nv_v: Label = dict_v.get("etiqueta_nivel", null) as Label
			if nv_v != null:
				nv_v.text = texto_prog_arma

		if paneles_cartas_arma.has("dano"):
			var dict_d: Dictionary = paneles_cartas_arma["dano"]
			var lbl_d: Label = dict_d["stat_label"] as Label
			lbl_d.text = "+15%% Daño (%.0f -> %.0f)" % [dano_actual, dano_actual * 1.15]
			var nv_d: Label = dict_d.get("etiqueta_nivel", null) as Label
			if nv_d != null:
				nv_d.text = texto_prog_arma

		if paneles_cartas_arma.has("elemental_aleatorio"):
			var dict_e: Dictionary = paneles_cartas_arma["elemental_aleatorio"]
			var lbl_e: Label = dict_e["stat_label"] as Label
			lbl_e.text = "+1 Efecto Elemental Aleatorio"
			var nv_e: Label = dict_e.get("etiqueta_nivel", null) as Label
			if nv_e != null:
				nv_e.text = "ENCANT."


func _preparar_modal_altar(opciones: Array[Dictionary]) -> void:
	for hijo: Node in contenedor_opciones_altar.get_children():
		contenedor_opciones_altar.remove_child(hijo)
		hijo.queue_free()

	etiqueta_subtitulo_altar.text = "Ronda %d  ·  Elige UNA recompensa del Altar" % GameManager.ronda_actual

	var fila_cartas_altar: HBoxContainer = HBoxContainer.new()
	fila_cartas_altar.name = "AltarCardsRow"
	fila_cartas_altar.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_cartas_altar.add_theme_constant_override("separation", 16)
	contenedor_opciones_altar.add_child(fila_cartas_altar)

	for i: int in range(opciones.size()):
		var opcion: Dictionary = opciones[i]
		var tipo_rec: String = str(opcion.get("tipo", "recompensa")).to_lower()
		var color_carta: Color = UIKit.COLOR_ORO
		var cat_carta: String = "ARMA DE ALTAR"
		var icono_carta: String = "arma_altar"
		var badge_carta: String = "ARMA"
		var efecto_carta: String = "Nuevo armamento forjado"
		var pie_carta: String = "EQUIPAR ARMA"
		if tipo_rec.contains("hechizo") or tipo_rec.contains("magia") or tipo_rec.contains("spell"):
			color_carta = Color(0.32, 0.78, 1.0, 1.0)
			cat_carta = "TOMO ARCANO"
			icono_carta = "hechizo_altar"
			badge_carta = "HECHIZO"
			efecto_carta = "Desbloquea hechizo activo"
			pie_carta = "RECLAMAR HECHIZO"
		elif not tipo_rec.contains("arma"):
			color_carta = Color(0.28, 0.88, 0.54, 1.0)
			cat_carta = "BENDICIÓN DE ALTAR"
			icono_carta = "bendicion_altar"
			badge_carta = "BENDICIÓN"
			efecto_carta = "Bendición inmediata de incursión"
			pie_carta = "RECLAMAR BENDICIÓN"

		var def_carta: Dictionary = {
			"color": color_carta,
			"categoria": cat_carta,
			"titulo": str(opcion.get("titulo", "Recompensa")),
			"icono": icono_carta,
			"descripcion": str(opcion.get("descripcion", "")),
			"texto": str(opcion.get("resumen", efecto_carta)),
			"badge": badge_carta,
			"pie": pie_carta,
		}
		var c_dict: Dictionary = _crear_carta_vertical_interactiva(
			"altar_%d" % (i + 1),
			def_carta,
			_on_opcion_altar_pressed.bind(i),
			false
		)
		var panel_carta: PanelContainer = c_dict["panel"] as PanelContainer
		var boton: Button = c_dict["boton"] as Button
		boton.name = "AltarOption%d_Button" % (i + 1)
		fila_cartas_altar.add_child(panel_carta)


func _on_mejora_nivel_pressed(tipo: String) -> void:
	if _cooldown_seguridad_cartas > 0.0:
		return
	aplicar_mejora_nivel(tipo)


func _on_opcion_arma_pressed(tipo: String) -> void:
	if _cooldown_seguridad_cartas > 0.0:
		return
	aplicar_mejora_arma_modal(_es_objetivo_principal(), tipo)


func _on_opcion_altar_pressed(indice: int) -> void:
	if _cooldown_seguridad_cartas > 0.0:
		return
	elegir_opcion_altar(indice)


func _es_objetivo_principal() -> bool:
	return _es_arma_objetivo_principal_aleatoria


func _aplicar_mejora_al_jugador(tipo_mejora: String) -> void:
	var jugador: Node = _obtener_jugador()
	if jugador == null:
		return

	match tipo_mejora:
		"vida":
			jugador.set("salud_max", float(GameManager.estadisticas_jugador.get("vida_max", 100.0)))
			if jugador.has_method("modificar_salud"):
				jugador.call("modificar_salud", 20.0)
		"energia":
			jugador.set("energia_max", float(GameManager.estadisticas_jugador.get("energia_max", 100.0)))
			if jugador.has_method("modificar_energia"):
				jugador.call("modificar_energia", 20.0)
		"mana":
			jugador.set("recurso_especial_max", float(GameManager.estadisticas_jugador.get("mana_max", 100.0)))
			if jugador.has_method("modificar_recurso_especial"):
				jugador.call("modificar_recurso_especial", 25.0)
		"regeneracion":
			jugador.set("regen_salud_por_seg", float(GameManager.estadisticas_jugador.get("regen_salud_seg", 1.5)))
		"dash_extra":
			if jugador.has_method("_recalcular_cargas_dash_maximas"):
				jugador.call("_recalcular_cargas_dash_maximas")
		"salto_extra":
			if jugador.has_method("recalcular_saltos_aire_maximos"):
				jugador.call("recalcular_saltos_aire_maximos")
		_:
			# "dano", "berserker" y "vida_extra" se leen directamente desde GameManager.estadisticas_jugador.
			pass


# ============================================================================
# UTILIDADES
# ============================================================================

func esta_crosshair_en_rango() -> bool:
	return _estado_rango_crosshair


func _actualizar_estado_crosshair() -> void:
	if crosshair_central == null or _rect_cross_top == null:
		return

	var jugador: Node = _obtener_jugador()
	if jugador == null or not is_instance_valid(jugador):
		_estado_rango_crosshair = false
		_aplicar_estilo_crosshair(COLOR_CROSSHAIR_NORMAL, 0)
		return

	if not jugador.has_method("evaluar_objetivo_en_crosshair"):
		_estado_rango_crosshair = false
		_aplicar_estilo_crosshair(COLOR_CROSSHAIR_NORMAL, 0)
		return

	var evaluacion: Dictionary = jugador.call("evaluar_objetivo_en_crosshair")
	var en_parry: bool = bool(evaluacion.get("en_ventana_parry", false))
	var en_rango: bool = bool(evaluacion.get("en_rango", false))

	if en_parry:
		_estado_rango_crosshair = true
		_aplicar_estilo_crosshair(COLOR_CROSSHAIR_PARRY, 2)
	elif en_rango:
		_estado_rango_crosshair = true
		_aplicar_estilo_crosshair(COLOR_CROSSHAIR_EN_RANGO, 1)
	else:
		_estado_rango_crosshair = false
		_aplicar_estilo_crosshair(COLOR_CROSSHAIR_NORMAL, 0)


func _aplicar_estilo_crosshair(color: Color, offset_px: int) -> void:
	if _rect_cross_top != null:
		_rect_cross_top.color = color
		_rect_cross_top.position = Vector2(-1, -9 - offset_px)
	if _rect_cross_bot != null:
		_rect_cross_bot.color = color
		_rect_cross_bot.position = Vector2(-1, 3 + offset_px)
	if _rect_cross_left != null:
		_rect_cross_left.color = color
		_rect_cross_left.position = Vector2(-9 - offset_px, -1)
	if _rect_cross_right != null:
		_rect_cross_right.color = color
		_rect_cross_right.position = Vector2(3 + offset_px, -1)
	if _rect_cross_center != null:
		_rect_cross_center.color = color if offset_px > 0 else UIKit.COLOR_ORO


func _obtener_jugador() -> Node:
	if get_tree() == null:
		return null
	return get_tree().get_first_node_in_group(SignalBus.GRUPO_PLAYER)


func _es_valido() -> bool:
	return is_inside_tree() and not is_queued_for_deletion()


func _es_tecla_pulsada(evento: InputEvent, tecla: Key) -> bool:
	if evento is InputEventKey:
		var evento_tecla: InputEventKey = evento
		return evento_tecla.pressed and not evento_tecla.echo and evento_tecla.keycode == tecla
	return false


# ============================================================================
# PANEL SANDBOX DE MODO DEBUG [F3] (FASE 9.2)
# ============================================================================

func _procesar_tecla_konami_hud(tecla: int) -> bool:
	var sec_flechas: Array[int] = [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A]
	var sec_wasd: Array[int] = [KEY_W, KEY_W, KEY_S, KEY_S, KEY_A, KEY_D, KEY_A, KEY_D, KEY_B, KEY_A]

	if _progreso_konami_hud_flechas < sec_flechas.size() and tecla == sec_flechas[_progreso_konami_hud_flechas]:
		_progreso_konami_hud_flechas += 1
	else:
		_progreso_konami_hud_flechas = 1 if tecla == KEY_UP else 0

	if _progreso_konami_hud_wasd < sec_wasd.size() and tecla == sec_wasd[_progreso_konami_hud_wasd]:
		_progreso_konami_hud_wasd += 1
	else:
		_progreso_konami_hud_wasd = 1 if tecla == KEY_W else 0

	if _progreso_konami_hud_flechas >= 10 or _progreso_konami_hud_wasd >= 10:
		_progreso_konami_hud_flechas = 0
		_progreso_konami_hud_wasd = 0
		GameManager.activar_modo_debug(true)
		AudioManager.reproducir_sfx("sfx_altar_reward")
		_mostrar_aviso("★ MODO DEBUG ACTIVADO [F3] ★", UIKit.COLOR_ORO)
		if boton_abrir_debug_hud != null:
			boton_abrir_debug_hud.visible = true
		return true
	return false


func alternar_panel_debug_sandbox() -> void:
	if panel_debug_sandbox == null:
		return
	var nuevo_estado: bool = not panel_debug_sandbox.visible
	panel_debug_sandbox.visible = nuevo_estado
	if overlay_debug_sandbox != null:
		overlay_debug_sandbox.visible = nuevo_estado
	if nuevo_estado:
		if not get_tree().paused:
			get_tree().paused = true
			_debug_pauso_arbol = true
		_refrescar_panel_debug_sandbox()
		UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)
	else:
		if _debug_pauso_arbol:
			get_tree().paused = false
			_debug_pauso_arbol = false
		if _modal_activo.is_empty() and not get_tree().paused:
			UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func _construir_panel_debug_sandbox() -> PanelContainer:
	overlay_debug_sandbox = Control.new()
	overlay_debug_sandbox.name = "DebugSandboxOverlay"
	overlay_debug_sandbox.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay_debug_sandbox.visible = false
	overlay_debug_sandbox.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_debug_sandbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz_ui.add_child(overlay_debug_sandbox)

	var velo: ColorRect = ColorRect.new()
	velo.name = "DebugVeloFondo"
	velo.color = Color(0.02, 0.02, 0.04, 0.55)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_debug_sandbox.add_child(velo)

	var center_cont: CenterContainer = CenterContainer.new()
	center_cont.name = "DebugCenterContainer"
	center_cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_cont.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_debug_sandbox.add_child(center_cont)

	var marco_dbg: Dictionary = UIKit.crear_marco_ventana_medieval("DebugSandboxPanel", "★ PANEL SANDBOX DE MODO DEBUG [F3/F4] ★", Vector2(820.0, 560.0), true)
	var scroll_dbg: ScrollContainer = marco_dbg.get("scroll", null) as ScrollContainer
	if scroll_dbg != null:
		scroll_dbg.name = "DebugScroll"
	var panel: PanelContainer = marco_dbg["panel"] as PanelContainer
	UIKit.conectar_ajuste_responsivo_ventana(panel, Vector2(820.0, 560.0), Vector2(48.0, 40.0))
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	panel_debug_sandbox = panel
	center_cont.add_child(panel)

	var vbox: VBoxContainer = marco_dbg["content_vbox"] as VBoxContainer
	vbox.name = "DebugScrollContentVBox"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	# Cabecera fija superior con estado y botón de cierre siempre visible
	var raiz_dbg_vbox: VBoxContainer = marco_dbg["raiz_vbox"] as VBoxContainer
	var fila_cabecera: HBoxContainer = HBoxContainer.new()
	fila_cabecera.name = "DebugHeaderBar"
	fila_cabecera.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_cabecera.add_theme_constant_override("separation", 12)
	raiz_dbg_vbox.add_child(fila_cabecera)
	raiz_dbg_vbox.move_child(fila_cabecera, 2)

	etiqueta_estado_sandbox_debug = UIKit.crear_label("", 12, UIKit.COLOR_TEXTO_TENUE)
	etiqueta_estado_sandbox_debug.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	etiqueta_estado_sandbox_debug.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fila_cabecera.add_child(etiqueta_estado_sandbox_debug)

	var btn_cerrar_dbg: Button = UIKit.crear_boton("Cerrar [F3] / [Esc]", 13, Vector2(150.0, 30.0))
	btn_cerrar_dbg.name = "CloseDebugButton"
	UIKit.estilizar_boton_peligro(btn_cerrar_dbg, 13)
	btn_cerrar_dbg.pressed.connect(alternar_panel_debug_sandbox)
	fila_cabecera.add_child(btn_cerrar_dbg)

	# --- FILA 1: Estados y Toggles ---
	vbox.add_child(UIKit.crear_label("1. ESTADOS Y TOGGLES DE JUGADOR / IA", 14, UIKit.COLOR_ORO))
	var fila_1: HFlowContainer = HFlowContainer.new()
	fila_1.add_theme_constant_override("h_separation", 8)
	fila_1.add_theme_constant_override("v_separation", 6)
	vbox.add_child(fila_1)

	chk_debug_vida_infinita = CheckButton.new()
	chk_debug_vida_infinita.name = "InfiniteHealthCheck"
	chk_debug_vida_infinita.text = "Vida Infinita / Invulnerable"
	chk_debug_vida_infinita.button_pressed = GameManager.debug_vida_infinita
	chk_debug_vida_infinita.toggled.connect(func(activo: bool) -> void:
		GameManager.debug_vida_infinita = activo
		var jug_v: Node = _obtener_jugador()
		if jug_v != null and jug_v.has_method("sincronizar_estado_debug"):
			jug_v.call("sincronizar_estado_debug")
		_refrescar_panel_debug_sandbox()
	)
	fila_1.add_child(chk_debug_vida_infinita)

	chk_debug_gasto_recursos_dios = CheckButton.new()
	chk_debug_gasto_recursos_dios.name = "DebugAllowGodResourceCostCheck"
	chk_debug_gasto_recursos_dios.text = "Gastar Energía/Maná en Modo Dios"
	chk_debug_gasto_recursos_dios.button_pressed = GameManager.debug_permitir_gasto_recursos_modo_dios
	chk_debug_gasto_recursos_dios.toggled.connect(func(activo: bool) -> void:
		GameManager.debug_permitir_gasto_recursos_modo_dios = activo
		var jug_r: Node = _obtener_jugador()
		if jug_r != null and jug_r.has_method("sincronizar_estado_debug"):
			jug_r.call("sincronizar_estado_debug")
		_refrescar_panel_debug_sandbox()
	)
	fila_1.add_child(chk_debug_gasto_recursos_dios)

	chk_debug_vuelo = CheckButton.new()
	chk_debug_vuelo.name = "FreeFlyCheck"
	chk_debug_vuelo.text = "Modo Vuelo Libre [Espacio/Ctrl]"
	chk_debug_vuelo.button_pressed = GameManager.debug_vuelo_activo
	chk_debug_vuelo.toggled.connect(func(activo: bool) -> void:
		GameManager.debug_vuelo_activo = activo
		_refrescar_panel_debug_sandbox()
	)
	fila_1.add_child(chk_debug_vuelo)

	chk_debug_pacificos = CheckButton.new()
	chk_debug_pacificos.name = "PeacefulEnemiesCheck"
	chk_debug_pacificos.text = "Enemigos Pacíficos (No atacan)"
	chk_debug_pacificos.button_pressed = GameManager.debug_enemigos_pacificos
	chk_debug_pacificos.toggled.connect(func(activo: bool) -> void:
		GameManager.debug_enemigos_pacificos = activo
		_refrescar_panel_debug_sandbox()
	)
	fila_1.add_child(chk_debug_pacificos)

	var btn_curar_todo: Button = UIKit.crear_boton("Curar y Rellenar Todo al 100%", 12, Vector2(210.0, 28.0))
	btn_curar_todo.pressed.connect(_on_debug_curar_todo)
	fila_1.add_child(btn_curar_todo)

	# --- FILA 2: Control de Oleadas, Rondas y Dificultad ---
	vbox.add_child(UIKit.crear_label("2. CONTROL DE OLEADAS, RONDAS INFINITAS Y MAPA", 14, UIKit.COLOR_ORO))
	var fila_2: HFlowContainer = HFlowContainer.new()
	fila_2.add_theme_constant_override("h_separation", 6)
	fila_2.add_theme_constant_override("v_separation", 6)
	vbox.add_child(fila_2)

	var btn_desaparecer: Button = UIKit.crear_boton("Desaparecer Enemigos (Sin acabar ronda)", 12, Vector2(260.0, 28.0))
	btn_desaparecer.name = "VanishEnemiesButton"
	btn_desaparecer.pressed.connect(_on_debug_desaparecer_enemigos)
	fila_2.add_child(btn_desaparecer)

	var botones_rondas_cfg: Array[Dictionary] = [
		{"txt": "-1 Ronda", "delta": -1, "fijo": 0},
		{"txt": "+1 Ronda", "delta": 1, "fijo": 0},
		{"txt": "+5 Rondas", "delta": 5, "fijo": 0},
		{"txt": "Ir a Ronda 10 (Jefe)", "delta": 0, "fijo": 10},
		{"txt": "Ir a Ronda 15 (Escalado)", "delta": 0, "fijo": 15},
		{"txt": "Reiniciar Ronda Actual", "delta": 0, "fijo": -1},
	]
	for cfg_r: Dictionary in botones_rondas_cfg:
		var btn_r: Button = UIKit.crear_boton(str(cfg_r["txt"]), 12, Vector2(140.0, 28.0))
		var d_r: int = int(cfg_r["delta"])
		var f_r: int = int(cfg_r["fijo"])
		btn_r.pressed.connect(func() -> void: _on_debug_cambiar_ronda(d_r, f_r))
		fila_2.add_child(btn_r)

	for dif_id: String in ["Facil", "Medio", "Extremo"]:
		var btn_dif: Button = UIKit.crear_boton("Dif: %s" % UIKit.nombre_dificultad(dif_id), 12, Vector2(105.0, 28.0))
		btn_dif.pressed.connect(func() -> void:
			GameManager.debug_cambiar_dificultad_en_vivo(dif_id)
			_refrescar_panel_debug_sandbox()
		)
		fila_2.add_child(btn_dif)

	for mapa_id: String in ["Bosque", "Montanas", "Volcan"]:
		var btn_mapa: Button = UIKit.crear_boton("Ir a %s" % UIKit.nombre_mapa(mapa_id), 12, Vector2(125.0, 28.0))
		btn_mapa.pressed.connect(func() -> void: _on_debug_cambiar_mapa(mapa_id))
		fila_2.add_child(btn_mapa)

	var btn_regen_mapa: Button = UIKit.crear_boton("🎲 Regenerar Mapa (Nueva Semilla)", 12, Vector2(230.0, 28.0))
	btn_regen_mapa.pressed.connect(_on_debug_regenerar_mapa_actual)
	fila_2.add_child(btn_regen_mapa)

	# --- FILA 3: Mejoras Infinitas de Personaje ---
	vbox.add_child(UIKit.crear_label("3. MEJORAS INFINITAS DE ESTADÍSTICAS Y NIVEL", 14, UIKit.COLOR_ORO))
	var fila_3: HFlowContainer = HFlowContainer.new()
	fila_3.add_theme_constant_override("h_separation", 6)
	fila_3.add_theme_constant_override("v_separation", 6)
	vbox.add_child(fila_3)

	var stats_debug_cfg: Array[Dictionary] = [
		{"txt": "+20 Vida", "tipo": "vida"},
		{"txt": "+20 Energía", "tipo": "energia"},
		{"txt": "+15% Daño", "tipo": "dano"},
		{"txt": "+25 Maná", "tipo": "mana"},
		{"txt": "+0.8 Regen", "tipo": "regeneracion"},
		{"txt": "+1 Dash", "tipo": "dash_extra"},
		{"txt": "+1 Salto Aéreo", "tipo": "salto_extra"},
		{"txt": "+2.5s Berserker", "tipo": "berserker"},
		{"txt": "+1 Vida Extra", "tipo": "vida_extra"},
	]
	for st_cfg: Dictionary in stats_debug_cfg:
		var tipo_st: String = str(st_cfg["tipo"])
		var btn_st: Button = UIKit.crear_boton(str(st_cfg["txt"]), 12, Vector2(120.0, 28.0))
		btn_st.pressed.connect(func() -> void:
			GameManager.debug_mejorar_estadistica_directa(tipo_st, 1)
			_refrescar_panel_debug_sandbox()
		)
		fila_3.add_child(btn_st)

	var btn_lvl_1: Button = UIKit.crear_boton("+1 Nivel", 12, Vector2(100.0, 28.0))
	btn_lvl_1.pressed.connect(func() -> void:
		GameManager.debug_subir_niveles(1)
		_refrescar_panel_debug_sandbox()
	)
	fila_3.add_child(btn_lvl_1)

	var btn_lvl_5: Button = UIKit.crear_boton("+5 Niveles", 12, Vector2(105.0, 28.0))
	btn_lvl_5.pressed.connect(func() -> void:
		GameManager.debug_subir_niveles(5)
		_refrescar_panel_debug_sandbox()
	)
	fila_3.add_child(btn_lvl_5)

	# --- FILA 4: Selector de Armas y Mejoras de Arma / Hechizos ---
	vbox.add_child(UIKit.crear_label("4. ARSENAL LIBRE (18 ARMAS), ELEMENTOS Y HECHIZOS", 14, UIKit.COLOR_ORO))
	var fila_4: HFlowContainer = HFlowContainer.new()
	fila_4.add_theme_constant_override("h_separation", 6)
	fila_4.add_theme_constant_override("v_separation", 6)
	vbox.add_child(fila_4)

	selector_armas_debug = OptionButton.new()
	selector_armas_debug.name = "DebugWeaponSelector"
	selector_armas_debug.custom_minimum_size = Vector2(240.0, 30.0)
	_ids_armas_selector_debug.clear()
	for clave_arma_var: Variant in CombatDatabase.CATALOGO_ARMAS.keys():
		var id_a: String = str(clave_arma_var)
		var cfg_a: Dictionary = CombatDatabase.CATALOGO_ARMAS[id_a]
		var texto_opcion: String = "%s (%s)" % [str(cfg_a.get("nombre", id_a)), str(cfg_a.get("clase_permitida", ""))]
		selector_armas_debug.add_item(texto_opcion)
		_ids_armas_selector_debug.append(id_a)
	fila_4.add_child(selector_armas_debug)

	var btn_eq_prin: Button = UIKit.crear_boton("Equipar en Principal", 12, Vector2(150.0, 28.0))
	btn_eq_prin.pressed.connect(func() -> void: _on_debug_equipar_arma_seleccionada(true))
	fila_4.add_child(btn_eq_prin)

	var btn_eq_sec: Button = UIKit.crear_boton("Equipar en Secundaria", 12, Vector2(160.0, 28.0))
	btn_eq_sec.pressed.connect(func() -> void: _on_debug_equipar_arma_seleccionada(false))
	fila_4.add_child(btn_eq_sec)

	var mods_arma_cfg: Array[Dictionary] = [
		{"txt": "+15% Daño Arma", "mod": "dano"},
		{"txt": "+12% Vel. Arma", "mod": "velocidad"},
		{"txt": "+1 Fuego", "mod": "fuego"},
		{"txt": "+1 Veneno", "mod": "veneno"},
		{"txt": "+1 Rayo", "mod": "electricidad"},
		{"txt": "+1 Sangrado", "mod": "sangrado"},
	]
	for m_cfg: Dictionary in mods_arma_cfg:
		var tipo_m: String = str(m_cfg["mod"])
		var btn_m: Button = UIKit.crear_boton(str(m_cfg["txt"]), 12, Vector2(130.0, 28.0))
		btn_m.pressed.connect(func() -> void:
			GameManager.debug_modificar_arma_activa(tipo_m)
			_refrescar_panel_debug_sandbox()
		)
		fila_4.add_child(btn_m)

	var btn_hechizos: Button = UIKit.crear_boton("Desbloquear los 9 Hechizos", 12, Vector2(195.0, 28.0))
	btn_hechizos.pressed.connect(func() -> void:
		GameManager.debug_desbloquear_hechizo_libre("TODOS")
		_cantidad_hechizos_cacheada = -1
		_refrescar_ranuras_hechizos()
		_refrescar_panel_debug_sandbox()
	)
	fila_4.add_child(btn_hechizos)

	var btn_reset_cd: Button = UIKit.crear_boton("Resetear Cooldowns de Hechizos", 12, Vector2(215.0, 28.0))
	btn_reset_cd.pressed.connect(_on_debug_resetear_cooldowns_hechizos)
	fila_4.add_child(btn_reset_cd)

	return panel


func _obtener_wave_manager_escena() -> WaveManager:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	if arbol.current_scene != null:
		var wm: Node = arbol.current_scene.find_child("WaveManager", true, false)
		if wm is WaveManager:
			return wm as WaveManager
	if arbol.root != null:
		var lista_wm: Array[Node] = arbol.root.find_children("*", "WaveManager", true, false)
		for cand: Node in lista_wm:
			if cand is WaveManager and is_instance_valid(cand) and not cand.is_queued_for_deletion():
				return cand as WaveManager
	return null


func _refrescar_panel_debug_sandbox() -> void:
	if chk_debug_vida_infinita != null:
		chk_debug_vida_infinita.set_pressed_no_signal(GameManager.debug_vida_infinita)
	if chk_debug_gasto_recursos_dios != null:
		chk_debug_gasto_recursos_dios.set_pressed_no_signal(GameManager.debug_permitir_gasto_recursos_modo_dios)
	if chk_debug_vuelo != null:
		chk_debug_vuelo.set_pressed_no_signal(GameManager.debug_vuelo_activo)
	if chk_debug_pacificos != null:
		chk_debug_pacificos.set_pressed_no_signal(GameManager.debug_enemigos_pacificos)
	if etiqueta_estado_sandbox_debug != null:
		var wm: WaveManager = _obtener_wave_manager_escena()
		var r_act: int = wm.ronda_actual if wm != null else GameManager.ronda_actual
		var mult_r: float = wm.calcular_multiplicador_escalado_ronda(r_act) if wm != null else 1.0
		etiqueta_estado_sandbox_debug.text = "Mapa: %s | Semilla: %d | Dif: %s | Ronda: %d (Escalado %.2fx) | Nivel: %d | Daño Global: %.2fx" % [
			GameManager.mapa_actual,
			GameManager.semilla_mapa_actual,
			GameManager.dificultad_actual,
			r_act,
			mult_r,
			GameManager.nivel_actual,
			float(GameManager.estadisticas_jugador.get("multiplicador_dano", 1.0))
		]


func _on_debug_regenerar_mapa_actual() -> void:
	randomize()
	var nueva_semilla: int = abs(int(Time.get_ticks_usec()) ^ randi()) + 1
	GameManager.semilla_mapa_actual = nueva_semilla
	var nivel_actual: Node = null
	var arbol: SceneTree = get_tree()
	if arbol != null:
		if arbol.current_scene != null and (arbol.current_scene is LevelForest or arbol.current_scene is LevelMountain or arbol.current_scene is LevelVolcano):
			nivel_actual = arbol.current_scene
		else:
			for hijo: Node in arbol.root.get_children():
				if hijo != null and (hijo is LevelForest or hijo is LevelMountain or hijo is LevelVolcano):
					nivel_actual = hijo
					break
	if nivel_actual != null:
		var builder: ProceduralMapBuilder = nivel_actual.get("map_builder") as ProceduralMapBuilder
		if builder == null:
			builder = nivel_actual.get("_map_builder") as ProceduralMapBuilder
		if builder != null:
			builder.generar_mapa_procedural(GameManager.mapa_actual, nueva_semilla)
	_refrescar_panel_debug_sandbox()
	_mostrar_aviso("Mapa regenerado con semilla %d" % nueva_semilla, UIKit.COLOR_EXITO)


func _on_debug_curar_todo() -> void:
	var jug: Node = _obtener_jugador()
	if jug is PlayerBase:
		var p: PlayerBase = jug as PlayerBase
		p.salud_actual = p.salud_max
		p.energia_actual = p.energia_max
		p.recurso_especial_actual = p.recurso_especial_max
		p.cargas_dash_actuales = p.cargas_dash_max
		p.saltos_aire_restantes = p.saltos_aire_max
		SignalBus.salud_cambiada.emit(p.salud_actual, p.salud_max)
		SignalBus.energia_cambiada.emit(p.energia_actual, p.energia_max)
		SignalBus.recurso_especial_cambiado.emit(p.recurso_especial_actual, p.recurso_especial_max, p.tipo_recurso_especial)
	_mostrar_aviso("¡Salud, Energía y Recursos al 100%!", UIKit.COLOR_EXITO)


func _on_debug_desaparecer_enemigos() -> void:
	var wm: WaveManager = _obtener_wave_manager_escena()
	if wm != null:
		var borrados: int = wm.desaparecer_enemigos_sin_acabar_ronda()
		_mostrar_aviso("Enemigos eliminados (%d) - Ronda congelada" % borrados, UIKit.COLOR_ORO)
		_refrescar_panel_debug_sandbox()


func _on_debug_cambiar_ronda(delta_ronda: int, ronda_fija: int) -> void:
	var wm: WaveManager = _obtener_wave_manager_escena()
	var base_ronda: int = wm.ronda_actual if wm != null else GameManager.ronda_actual
	var destino: int = base_ronda
	if ronda_fija > 0:
		destino = ronda_fija
	elif ronda_fija == 0:
		destino = maxi(1, base_ronda + delta_ronda)
	GameManager.ronda_actual = destino
	if wm != null:
		wm.iniciar_ronda(destino)
	_refrescar_panel_debug_sandbox()


func _on_debug_cambiar_mapa(nuevo_mapa: String) -> void:
	GameManager.mapa_actual = nuevo_mapa
	var ruta: String = str(UIKit.RUTAS_MAPAS.get(nuevo_mapa, ""))
	if not ruta.is_empty() and get_tree() != null and ResourceLoader.exists(ruta):
		get_tree().paused = false
		get_tree().change_scene_to_file(ruta)


func _on_debug_equipar_arma_seleccionada(en_principal: bool) -> void:
	if selector_armas_debug == null:
		return
	var idx: int = selector_armas_debug.selected
	if idx < 0 or idx >= _ids_armas_selector_debug.size():
		return
	var id_arma: String = _ids_armas_selector_debug[idx]
	GameManager.debug_equipar_arma_libre(id_arma, en_principal)
	_refrescar_panel_debug_sandbox()


func _on_debug_resetear_cooldowns_hechizos() -> void:
	_cooldowns_hechizos.clear()
	var jug: Node = _obtener_jugador()
	if jug != null:
		var cds_raw: Variant = jug.get("cooldowns_hechizos")
		if cds_raw is Dictionary:
			(cds_raw as Dictionary).clear()
	_refrescar_ranuras_hechizos()
	_mostrar_aviso("Cooldowns de hechizos reseteados", UIKit.COLOR_EXITO)
