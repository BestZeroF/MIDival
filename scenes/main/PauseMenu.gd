class_name PauseMenu
extends CanvasLayer
## Menú de pausa (Fase 7 / Fase 8.3): sliders de audio en vivo, resolución, modo de pantalla,
## reasignación de controles, guía rápida [F1], reanudar y guardar/salir al menú.
## Funciona tanto en los 3 niveles de combate como en el Museo de Partidas (Escena 3D).

const RUTAS_NIVELES_COMBATE: Array[String] = [
	"res://scenes/levels/LevelForest.tscn",
	"res://scenes/levels/LevelMountain.tscn",
	"res://scenes/levels/LevelVolcano.tscn",
]
const RUTA_MUSEO: String = "res://scenes/levels/MuseumScene.tscn"

var raiz_ui: Control = null
var slider_musica: HSlider = null
var slider_sfx: HSlider = null
var opcion_resolucion: OptionButton = null
var opcion_modo_pantalla: OptionButton = null
var boton_reanudar: Button = null
var boton_guardar_salir: Button = null

var modal_controles_f1: Control = null
var _capturador_f1: Node = null
var _capturador_pausa: Node = null

var _pauso_el_arbol: bool = false
var _abierto_desde_pausa: bool = false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if not is_in_group(UIKit.GRUPO_PAUSA):
		add_to_group(UIKit.GRUPO_PAUSA)
	_construir_interfaz()


func _exit_tree() -> void:
	if _pauso_el_arbol and get_tree() != null:
		get_tree().paused = false
		_pauso_el_arbol = false


func _input(event: InputEvent) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return

	# 1. Tecla F1: alternar menú rápido de controles
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo and ev_key.keycode == KEY_F1:
			if not _esta_capturando_rebind():
				alternar_guia_controles_f1()
				get_viewport().set_input_as_handled()
				return

	# 2. Escape (ui_cancel): orden de prioridad
	if event.is_action_pressed("ui_cancel"):
		if modal_controles_f1 != null and modal_controles_f1.visible:
			if not _esta_capturando_rebind():
				cerrar_guia_controles_f1()
				get_viewport().set_input_as_handled()
				return

		if visible and (raiz_ui != null and raiz_ui.visible):
			reanudar_partida()
			get_viewport().set_input_as_handled()
			return

		# Si hay un modal abierto en el HUD, permitimos que el HUD lo cierre con Esc primero
		if _hud_tiene_modal_abierto():
			return

		if puede_abrirse():
			abrir_menu()
			get_viewport().set_input_as_handled()


func puede_abrirse() -> bool:
	if not es_nivel_de_combate() and not es_escena_museo():
		return false
	if _pantalla_final_visible() or _hud_tiene_modal_abierto():
		return false
	if es_escena_museo() and _panel_inspeccion_museo_abierto():
		return false
	return true


func es_nivel_de_combate() -> bool:
	if GameManager.partida_en_curso:
		return true
	var padre: Node = get_parent()
	if padre != null and RUTAS_NIVELES_COMBATE.has(padre.scene_file_path):
		return true
	var arbol: SceneTree = get_tree()
	if arbol != null and arbol.current_scene != null:
		return RUTAS_NIVELES_COMBATE.has(arbol.current_scene.scene_file_path)
	return false


func es_escena_museo() -> bool:
	var padre: Node = get_parent()
	if padre != null and (padre is MuseumScene or padre.scene_file_path == RUTA_MUSEO):
		return true
	var arbol: SceneTree = get_tree()
	if arbol != null and arbol.current_scene != null:
		if arbol.current_scene is MuseumScene or arbol.current_scene.scene_file_path == RUTA_MUSEO:
			return true
	return false


func _panel_inspeccion_museo_abierto() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false
	var padre: Node = get_parent()
	if padre != null and padre is MuseumScene:
		var mus: MuseumScene = padre as MuseumScene
		return mus.panel_inspeccion_abierto
	if arbol.current_scene != null and arbol.current_scene is MuseumScene:
		var mus_sc: MuseumScene = arbol.current_scene as MuseumScene
		return mus_sc.panel_inspeccion_abierto
	return false


func abrir_menu() -> void:
	if visible and (raiz_ui != null and raiz_ui.visible):
		return
	_ocultar_panel_tabulador()
	_sincronizar_controles()
	if modal_controles_f1 != null:
		modal_controles_f1.visible = false
	if raiz_ui != null:
		raiz_ui.visible = true
	visible = true
	if not get_tree().paused:
		get_tree().paused = true
		_pauso_el_arbol = true
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)


func reanudar_partida() -> void:
	if not visible:
		return
	if modal_controles_f1 != null:
		modal_controles_f1.visible = false
	if raiz_ui != null:
		raiz_ui.visible = false
	visible = false
	_abierto_desde_pausa = false
	if _pauso_el_arbol:
		get_tree().paused = false
		_pauso_el_arbol = false
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func alternar_guia_controles_f1() -> void:
	if modal_controles_f1 != null and modal_controles_f1.visible:
		cerrar_guia_controles_f1()
	else:
		abrir_guia_controles_f1()


func abrir_guia_controles_f1() -> void:
	if _pantalla_final_visible() or _hud_tiene_modal_abierto():
		return
	if es_escena_museo() and _panel_inspeccion_museo_abierto():
		return

	_ocultar_panel_tabulador()

	_abierto_desde_pausa = (visible and raiz_ui != null and raiz_ui.visible)
	if _abierto_desde_pausa and raiz_ui != null:
		raiz_ui.visible = false

	if _capturador_f1 != null and is_instance_valid(_capturador_f1):
		_capturador_f1.call("refrescar_textos")

	if modal_controles_f1 != null:
		modal_controles_f1.visible = true

	visible = true

	if not get_tree().paused:
		get_tree().paused = true
		_pauso_el_arbol = true

	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)


func cerrar_guia_controles_f1() -> void:
	if modal_controles_f1 != null:
		modal_controles_f1.visible = false

	if _abierto_desde_pausa and raiz_ui != null:
		raiz_ui.visible = true
		_abierto_desde_pausa = false
	else:
		visible = false
		_abierto_desde_pausa = false
		if _pauso_el_arbol and get_tree() != null:
			get_tree().paused = false
			_pauso_el_arbol = false
		UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func guardar_y_salir_al_menu() -> void:
	visible = false
	_pauso_el_arbol = false
	if get_tree() != null:
		get_tree().paused = false
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)

	if es_escena_museo():
		# En el Museo no modificamos "partida_activa" previa
		get_tree().change_scene_to_file(UIKit.RUTA_MENU_PRINCIPAL)
		return

	# GameManager persiste "partida_activa" vía SaveManager, despausa y cambia a MainMenu.tscn.
	GameManager.guardar_y_salir_al_menu()


func _esta_capturando_rebind() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false
	for nodo: Node in arbol.get_nodes_in_group("ui_rebind_capturers"):
		if not nodo.is_inside_tree() or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("esta_capturando") and bool(nodo.call("esta_capturando")):
			return true
	return false


# ============================================================================
# CONSTRUCCIÓN DE LA INTERFAZ
# ============================================================================

func _construir_interfaz() -> void:
	raiz_ui = Control.new()
	raiz_ui.name = "PauseRoot"
	raiz_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz_ui.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(raiz_ui)
	raiz_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var velo: ColorRect = ColorRect.new()
	velo.name = "DimBackground"
	velo.color = Color(0.02, 0.01, 0.03, 0.76)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "CenterContainer"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz_ui.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_pausa: Dictionary = UIKit.crear_marco_ventana_medieval("PausePanel", "PAUSA", Vector2(700.0, 580.0), true)
	var panel: PanelContainer = marco_pausa["panel"] as PanelContainer
	centro.add_child(panel)

	var vbox: VBoxContainer = marco_pausa["content_vbox"] as VBoxContainer
	vbox.name = "PauseVBox"
	vbox.add_theme_constant_override("separation", 8)

	var referencias: Dictionary = UIKit.construir_ajustes(vbox)
	slider_musica = referencias["slider_musica"]
	slider_sfx = referencias["slider_sfx"]
	opcion_resolucion = referencias["opcion_resolucion"]
	opcion_modo_pantalla = referencias["opcion_modo"]
	_capturador_pausa = referencias.get("capturador_controles", null)

	var raiz_pausa_vbox: VBoxContainer = marco_pausa["raiz_vbox"] as VBoxContainer
	raiz_pausa_vbox.add_child(UIKit.crear_divisor_ornamental_medieval())

	var pie_botones: HBoxContainer = HBoxContainer.new()
	pie_botones.name = "PauseFooterButtons"
	pie_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	pie_botones.add_theme_constant_override("separation", 12)
	raiz_pausa_vbox.add_child(pie_botones)

	boton_reanudar = UIKit.crear_boton("Reanudar partida", 16, Vector2(240.0, 40.0))
	boton_reanudar.name = "ResumeButton"
	boton_reanudar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.estilizar_boton_primario(boton_reanudar, 16)
	boton_reanudar.pressed.connect(reanudar_partida)
	pie_botones.add_child(boton_reanudar)

	boton_guardar_salir = UIKit.crear_boton("Guardar y salir al menú", 15, Vector2(240.0, 40.0))
	boton_guardar_salir.name = "SaveAndExitButton"
	boton_guardar_salir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.estilizar_boton_peligro(boton_guardar_salir, 15)
	boton_guardar_salir.pressed.connect(guardar_y_salir_al_menu)
	pie_botones.add_child(boton_guardar_salir)

	var pista: Label = UIKit.crear_label("Escape: reanudar  |  [F1] Guía rápida de controles", 12, UIKit.COLOR_TEXTO_TENUE)
	pista.name = "PauseFooterHint"
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz_pausa_vbox.add_child(pista)

	_construir_modal_controles_f1()


func _construir_modal_controles_f1() -> void:
	modal_controles_f1 = Control.new()
	modal_controles_f1.name = "F1ControlsModal"
	modal_controles_f1.visible = false
	modal_controles_f1.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_controles_f1.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(modal_controles_f1)
	modal_controles_f1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var velo: ColorRect = ColorRect.new()
	velo.name = "F1DimBackground"
	velo.color = Color(0.02, 0.01, 0.03, 0.82)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_controles_f1.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "F1CenterContainer"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_controles_f1.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_f1: Dictionary = UIKit.crear_marco_ventana_medieval("F1ControlsPanel", "GUÍA DE CONTROLES [F1]", Vector2(720.0, 560.0), true)
	var panel: PanelContainer = marco_f1["panel"] as PanelContainer
	centro.add_child(panel)

	var vbox: VBoxContainer = marco_f1["content_vbox"] as VBoxContainer
	vbox.name = "F1VBox"
	vbox.add_theme_constant_override("separation", 8)

	var tarjeta_fijas: PanelContainer = UIKit.crear_tarjeta_medieval("FixedActionsCard", UIKit.COLOR_BORDE_DORADO_SUAVE)
	vbox.add_child(tarjeta_fijas)

	var pista_fijas: Label = UIKit.crear_label(
		"Acciones fijas:  [1-9 / Rueda] Hechizos  |  [F1] Guía rápida  |  [Esc] Cerrar / Pausa",
		12,
		UIKit.COLOR_TEXTO
	)
	pista_fijas.name = "FixedActionsLabel"
	pista_fijas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pista_fijas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tarjeta_fijas.add_child(pista_fijas)

	var refs_ctrl: Dictionary = UIKit.construir_seccion_controles(vbox, 215.0)
	_capturador_f1 = refs_ctrl.get("capturador", null)

	var raiz_f1_vbox: VBoxContainer = marco_f1["raiz_vbox"] as VBoxContainer
	raiz_f1_vbox.add_child(UIKit.crear_divisor_ornamental_medieval())

	var boton_cerrar_f1: Button = UIKit.crear_boton("Cerrar guía [F1 / Esc]", 16, Vector2(280.0, 38.0))
	boton_cerrar_f1.name = "CloseF1Button"
	boton_cerrar_f1.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIKit.estilizar_boton_primario(boton_cerrar_f1, 16)
	boton_cerrar_f1.pressed.connect(cerrar_guia_controles_f1)
	raiz_f1_vbox.add_child(boton_cerrar_f1)


func _sincronizar_controles() -> void:
	if slider_musica != null:
		slider_musica.set_value_no_signal(roundf(AudioManager.volumen_musica * 100.0))
	if slider_sfx != null:
		slider_sfx.set_value_no_signal(roundf(AudioManager.volumen_sfx * 100.0))
	if opcion_resolucion != null:
		opcion_resolucion.select(UIKit.obtener_indice_resolucion())
	if opcion_modo_pantalla != null:
		opcion_modo_pantalla.select(UIKit.obtener_indice_modo_pantalla())
	if boton_guardar_salir != null:
		boton_guardar_salir.text = "Volver al menú principal" if es_escena_museo() else "Guardar y salir al menú"
	if _capturador_pausa != null and is_instance_valid(_capturador_pausa):
		_capturador_pausa.call("refrescar_textos")


# ============================================================================
# UTILIDADES DE COORDINACIÓN CON OTRAS CAPAS DE INTERFAZ
# ============================================================================

func _nodo_o_ancestro_en_cola_borrado(nodo: Node) -> bool:
	var actual: Node = nodo
	while actual != null:
		if actual.is_queued_for_deletion():
			return true
		actual = actual.get_parent()
	return false


func _pantalla_final_visible() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_PANTALLA_FINAL):
		if not nodo.is_inside_tree() or _nodo_o_ancestro_en_cola_borrado(nodo):
			continue
		if nodo is CanvasLayer:
			var capa: CanvasLayer = nodo
			if capa.visible:
				return true
	return false


func _hud_tiene_modal_abierto() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_HUD):
		if not nodo.is_inside_tree() or _nodo_o_ancestro_en_cola_borrado(nodo):
			continue
		if nodo.has_method("hay_modal_abierto") and bool(nodo.call("hay_modal_abierto")):
			return true
	return false


func _ocultar_panel_tabulador() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_TAB_PANEL):
		if not nodo.is_inside_tree() or _nodo_o_ancestro_en_cola_borrado(nodo):
			continue
		if nodo.has_method("ocultar_panel"):
			nodo.call("ocultar_panel")
