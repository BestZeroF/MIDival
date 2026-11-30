class_name UIKit
extends RefCounted
## Utilidades estáticas de interfaz retro (Fase 7): estilos pixel-art, constructores de controles nativos,
## ajustes de audio/pantalla compartidos y carga de la interfaz de combate en los niveles.

const RUTA_MENU_PRINCIPAL: String = "res://scenes/main/MainMenu.tscn"
const RUTA_MUSEO: String = "res://scenes/levels/MuseumScene.tscn"

const RUTAS_MAPAS: Dictionary = {
	"Bosque": "res://scenes/levels/LevelForest.tscn",
	"Montanas": "res://scenes/levels/LevelMountain.tscn",
	"Volcan": "res://scenes/levels/LevelVolcano.tscn",
}
const DIFICULTAD_POR_MAPA: Dictionary = {
	"Bosque": "Facil",
	"Montanas": "Medio",
	"Volcan": "Extremo",
}
const NOMBRES_MAPAS: Dictionary = {
	"Bosque": "Nivel 1: Bosque",
	"Montanas": "Nivel 2: Montañas y nieve",
	"Volcan": "Nivel 3: Volcán y lava",
}
const NOMBRES_CLASES: Dictionary = {
	"Caballero": "Caballero",
	"Barbaro": "Bárbaro",
	"Hechicero": "Hechicero",
}
const NOMBRES_DIFICULTADES: Dictionary = {
	"Facil": "Fácil",
	"Medio": "Medio",
	"Extremo": "Extremo",
}
const ETIQUETAS_ELEMENTOS: Dictionary = {
	"veneno": "Veneno",
	"electricidad": "Electricidad",
	"fuego": "Fuego",
	"sangrado": "Sangrado",
}

const RUTAS_INTERFAZ_COMBATE: Array[String] = [
	"res://scenes/main/HUD.tscn",
	"res://scenes/main/TabStatusPanel.tscn",
	"res://scenes/main/PauseMenu.tscn",
	"res://scenes/main/DeathVictoryScreen.tscn",
]

const RESOLUCIONES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]
const MODOS_PANTALLA: Array[String] = [
	"Ventana",
	"Pantalla completa",
	"Ventana completa sin bordes",
]
const MODOS_FILTRO_VISUAL: Array[String] = [
	"Desactivado",
	"Pixelado retro",
	"Animación (Cel-Shading)",
	"Animación + Pixel",
]

const GRUPO_HUD: StringName = &"ui_hud_combate"
const GRUPO_TAB_PANEL: StringName = &"ui_tab_status_panel"
const GRUPO_PAUSA: StringName = &"ui_pause_menu"
const GRUPO_PANTALLA_FINAL: StringName = &"ui_death_victory_screen"

const COLOR_FONDO_PANEL: Color = Color(0.07, 0.06, 0.09, 0.88)
const COLOR_BORDE: Color = Color(0.62, 0.48, 0.20, 1.0)
const COLOR_ORO: Color = Color(1.0, 0.82, 0.30, 1.0)
const COLOR_TEXTO: Color = Color(0.93, 0.89, 0.79, 1.0)
const COLOR_TEXTO_TENUE: Color = Color(0.62, 0.60, 0.56, 1.0)
const COLOR_PELIGRO: Color = Color(0.92, 0.25, 0.22, 1.0)
const COLOR_EXITO: Color = Color(0.45, 0.90, 0.40, 1.0)

const COLOR_PIZARRA_MEDIEVAL: Color = Color(0.11, 0.10, 0.09, 0.97)
const COLOR_HIERRO_FORJADO: Color = Color(0.20, 0.21, 0.24, 0.98)
const COLOR_BRONCE_ORLA: Color = Color(0.76, 0.58, 0.24, 1.0)

const COLOR_FONDO_OBSIDIANA: Color = Color(0.05, 0.04, 0.07, 0.94)
const COLOR_PANEL_TARJETA: Color = Color(0.09, 0.08, 0.12, 0.94)
const COLOR_BOTON_PRIMARIO: Color = Color(0.46, 0.30, 0.09, 0.98)
const COLOR_BOTON_PRIMARIO_HOVER: Color = Color(0.62, 0.42, 0.14, 1.0)
const COLOR_BOTON_PELIGRO: Color = Color(0.42, 0.11, 0.12, 0.98)
const COLOR_BOTON_PELIGRO_HOVER: Color = Color(0.58, 0.16, 0.17, 1.0)
const COLOR_BORDE_DORADO_SUAVE: Color = Color(0.74, 0.57, 0.25, 0.85)

static var indice_resolucion_elegida: int = 0
static var auto_abrir_menu_nivel: bool = true
static var indice_filtro_visual: int = 0
static var _shader_filtro_visual_viewport: Shader = null

const ACCIONES_REASIGNABLES: Array[Dictionary] = [
	{"accion": "move_forward", "nombre": "Mover adelante"},
	{"accion": "move_backward", "nombre": "Mover atrás"},
	{"accion": "move_left", "nombre": "Mover izquierda"},
	{"accion": "move_right", "nombre": "Mover derecha"},
	{"accion": "jump", "nombre": "Saltar"},
	{"accion": "sprint_dash", "nombre": "Correr / Dash"},
	{"accion": "crouch_slide", "nombre": "Agacharse / Deslizarse"},
	{"accion": "attack_primary", "nombre": "Ataque principal"},
	{"accion": "action_secondary", "nombre": "Parry / Bloqueo / Magia pesada"},
	{"accion": "swap_weapon", "nombre": "Cambiar arma"},
	{"accion": "cast_interact", "nombre": "Lanzar hechizo / Interactuar"},
	{"accion": "toggle_camera", "nombre": "Cambiar cámara (1P/3P)"},
	{"accion": "status_panel", "nombre": "Panel de estado (Tab)"},
]

static var _controles_por_defecto: Dictionary = {}


# ============================================================================
# CONSTRUCTORES DE CONTROLES NATIVOS CON ESTÉTICA PIXEL-ART
# ============================================================================

static func crear_stylebox(fondo: Color, borde: Color, grosor: int = 2, margen: int = 6, radio_esquina: int = 0) -> StyleBoxFlat:
	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(grosor)
	estilo.set_corner_radius_all(maxi(0, radio_esquina))
	estilo.set_content_margin_all(float(margen))
	estilo.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	estilo.shadow_size = 4
	estilo.shadow_offset = Vector2(0.0, 2.0)
	estilo.anti_aliasing = false
	return estilo


static func crear_panel(nombre: String, fondo: Color = COLOR_FONDO_PANEL, borde: Color = COLOR_BORDE) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = nombre
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", crear_stylebox(fondo, borde, 2, 8, 4))
	return panel


static func crear_label(texto: String, tamano: int = 14, color: Color = COLOR_TEXTO) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	etiqueta.add_theme_constant_override("outline_size", 3)
	etiqueta.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.78))
	etiqueta.add_theme_constant_override("shadow_offset_x", 1)
	etiqueta.add_theme_constant_override("shadow_offset_y", 2)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiqueta


static func crear_divisor_ornamental_medieval(color_linea: Color = COLOR_BRONCE_ORLA) -> HBoxContainer:
	var fila: HBoxContainer = HBoxContainer.new()
	fila.name = "OrnamentalDivider"
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_theme_constant_override("separation", 8)

	var linea_izq: ColorRect = ColorRect.new()
	linea_izq.name = "LeftRule"
	linea_izq.color = color_linea
	linea_izq.custom_minimum_size = Vector2(24.0, 2.0)
	linea_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linea_izq.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linea_izq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(linea_izq)

	var contenedor_gema: Control = Control.new()
	contenedor_gema.name = "CenterGemHolder"
	contenedor_gema.custom_minimum_size = Vector2(14.0, 14.0)
	contenedor_gema.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	contenedor_gema.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(contenedor_gema)

	var rombo: ColorRect = ColorRect.new()
	rombo.name = "CenterGemDiamond"
	rombo.size = Vector2(8.0, 8.0)
	rombo.pivot_offset = Vector2(4.0, 4.0)
	rombo.position = Vector2(3.0, 3.0)
	rombo.rotation = deg_to_rad(45.0)
	rombo.color = COLOR_ORO
	rombo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor_gema.add_child(rombo)

	var brillo: ColorRect = ColorRect.new()
	brillo.name = "CenterGemHighlight"
	brillo.size = Vector2(4.0, 4.0)
	brillo.position = Vector2(2.0, 2.0)
	brillo.color = Color(1.0, 0.96, 0.74, 1.0)
	brillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rombo.add_child(brillo)

	var linea_der: ColorRect = ColorRect.new()
	linea_der.name = "RightRule"
	linea_der.color = color_linea
	linea_der.custom_minimum_size = Vector2(24.0, 2.0)
	linea_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linea_der.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linea_der.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(linea_der)

	return fila


static func crear_tarjeta_medieval(nombre: String, color_acento: Color = COLOR_BORDE_DORADO_SUAVE) -> PanelContainer:
	var tarjeta: PanelContainer = PanelContainer.new()
	tarjeta.name = nombre
	tarjeta.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var estilo: StyleBoxFlat = crear_stylebox(COLOR_PANEL_TARJETA, color_acento, 2, 10, 5)
	estilo.border_width_top = 3
	tarjeta.add_theme_stylebox_override("panel", estilo)
	return tarjeta


static func crear_insignia_texto(texto: String, color_acento: Color, tamano_fuente: int = 12) -> PanelContainer:
	var insignia: PanelContainer = PanelContainer.new()
	insignia.name = "BadgePanel"
	insignia.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	insignia.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var fondo_badge: Color = color_acento.darkened(0.76)
	fondo_badge.a = 0.94
	var estilo: StyleBoxFlat = crear_stylebox(fondo_badge, color_acento, 1, 4, 4)
	estilo.content_margin_left = 8.0
	estilo.content_margin_right = 8.0
	estilo.content_margin_top = 3.0
	estilo.content_margin_bottom = 3.0
	estilo.shadow_size = 2
	insignia.add_theme_stylebox_override("panel", estilo)

	var etiqueta: Label = crear_label(texto, tamano_fuente, color_acento.lightened(0.35))
	etiqueta.name = "BadgeLabel"
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	insignia.add_child(etiqueta)
	return insignia


static func obtener_tamano_viewport_seguro(nodo_ref: Node = null) -> Vector2:
	if nodo_ref != null and is_instance_valid(nodo_ref) and nodo_ref.is_inside_tree():
		var vp: Viewport = nodo_ref.get_viewport()
		if vp != null:
			var tam_vis: Vector2 = vp.get_visible_rect().size
			if tam_vis.x > 1.0 and tam_vis.y > 1.0:
				return tam_vis
	var ancho_cfg: float = float(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var alto_cfg: float = float(ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	return Vector2(maxf(320.0, ancho_cfg), maxf(260.0, alto_cfg))


static func ajustar_ventana_al_viewport(
	panel: Control,
	tamano_objetivo: Vector2,
	margen_xy: Vector2 = Vector2(40.0, 40.0)
) -> Vector2:
	if panel == null or not is_instance_valid(panel):
		return tamano_objetivo
	var vp: Vector2 = obtener_tamano_viewport_seguro(panel)
	var tam_acotado: Vector2 = Vector2(
		minf(tamano_objetivo.x, maxf(320.0, vp.x - margen_xy.x)),
		minf(tamano_objetivo.y, maxf(260.0, vp.y - margen_xy.y))
	)
	panel.custom_minimum_size = tam_acotado
	panel.size = tam_acotado
	panel.clip_contents = true
	return tam_acotado


static func ajustar_panel_a_viewport(
	panel: Control,
	tamano_objetivo: Vector2,
	margen_xy: Vector2 = Vector2(40.0, 40.0)
) -> Vector2:
	return ajustar_ventana_al_viewport(panel, tamano_objetivo, margen_xy)


static func conectar_ajuste_responsivo_ventana(
	panel: Control,
	tamano_objetivo: Vector2,
	margen_xy: Vector2 = Vector2(40.0, 40.0)
) -> void:
	if panel == null or not is_instance_valid(panel):
		return
	panel.set_meta("_uikit_tam_objetivo", tamano_objetivo)
	panel.set_meta("_uikit_margen_xy", margen_xy)
	ajustar_ventana_al_viewport(panel, tamano_objetivo, margen_xy)

	var aplicar_reajuste: Callable = func() -> void:
		if not is_instance_valid(panel):
			return
		var obj_raw: Variant = panel.get_meta("_uikit_tam_objetivo", tamano_objetivo)
		var mrg_raw: Variant = panel.get_meta("_uikit_margen_xy", margen_xy)
		var obj_v: Vector2 = obj_raw as Vector2 if obj_raw is Vector2 else tamano_objetivo
		var mrg_v: Vector2 = mrg_raw as Vector2 if mrg_raw is Vector2 else margen_xy
		ajustar_ventana_al_viewport(panel, obj_v, mrg_v)

	var vincular_viewport: Callable = func() -> void:
		if not is_instance_valid(panel) or not panel.is_inside_tree():
			return
		aplicar_reajuste.call()
		var vp: Viewport = panel.get_viewport()
		if vp != null and not bool(panel.get_meta("_uikit_vp_size_conectado", false)):
			panel.set_meta("_uikit_vp_size_conectado", true)
			vp.size_changed.connect(aplicar_reajuste)

	if panel.is_inside_tree():
		vincular_viewport.call()
	elif not bool(panel.get_meta("_uikit_tree_entered_conectado", false)):
		panel.set_meta("_uikit_tree_entered_conectado", true)
		panel.tree_entered.connect(vincular_viewport)


static func crear_marco_ventana_medieval(
	nombre: String,
	titulo: String,
	tamano_minimo: Vector2 = Vector2(720.0, 460.0),
	usar_scroll_cuerpo: bool = true
) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = nombre
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.clip_contents = true

	var estilo_marco: StyleBoxFlat = crear_stylebox(COLOR_FONDO_OBSIDIANA, COLOR_BRONCE_ORLA, 3, 10, 6)
	estilo_marco.content_margin_left = 14.0
	estilo_marco.content_margin_right = 14.0
	estilo_marco.content_margin_top = 10.0
	estilo_marco.content_margin_bottom = 10.0
	estilo_marco.shadow_size = 12
	estilo_marco.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	estilo_marco.shadow_offset = Vector2(0.0, 4.0)
	panel.add_theme_stylebox_override("panel", estilo_marco)
	conectar_ajuste_responsivo_ventana(panel, tamano_minimo, Vector2(44.0, 36.0))

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.name = "RootVBox"
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 6)
	panel.add_child(root_vbox)

	var header: PanelContainer = PanelContainer.new()
	header.name = "HeaderPlaque"
	header.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var estilo_header: StyleBoxFlat = crear_stylebox(Color(0.11, 0.11, 0.15, 0.98), COLOR_BRONCE_ORLA, 2, 6, 4)
	estilo_header.border_width_top = 3
	estilo_header.border_color = COLOR_ORO
	estilo_header.shadow_size = 4
	header.add_theme_stylebox_override("panel", estilo_header)
	root_vbox.add_child(header)

	var header_vbox: VBoxContainer = VBoxContainer.new()
	header_vbox.name = "HeaderVBox"
	header_vbox.add_theme_constant_override("separation", 2)
	header.add_child(header_vbox)

	var filete_superior: ColorRect = ColorRect.new()
	filete_superior.name = "HeaderGoldTrim"
	filete_superior.color = COLOR_BORDE_DORADO_SUAVE
	filete_superior.custom_minimum_size = Vector2(0.0, 2.0)
	filete_superior.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_vbox.add_child(filete_superior)

	var title_label: Label = crear_label(titulo, 22, COLOR_ORO)
	title_label.name = "TitleLabel"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.03, 1.0))
	title_label.add_theme_constant_override("outline_size", 5)
	title_label.add_theme_constant_override("shadow_offset_x", 2)
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	header_vbox.add_child(title_label)

	var divisor_header: HBoxContainer = crear_divisor_ornamental_medieval(COLOR_BRONCE_ORLA)
	divisor_header.name = "HeaderOrnamentalDivider"
	root_vbox.add_child(divisor_header)

	var superficie_contenido: PanelContainer = PanelContainer.new()
	superficie_contenido.name = "ContentSurfacePanel"
	superficie_contenido.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	superficie_contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	superficie_contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var estilo_contenido: StyleBoxFlat = crear_stylebox(COLOR_PANEL_TARJETA, COLOR_BORDE_DORADO_SUAVE, 1, 8, 4)
	estilo_contenido.shadow_size = 2
	superficie_contenido.add_theme_stylebox_override("panel", estilo_contenido)
	root_vbox.add_child(superficie_contenido)

	var scroll_cuerpo: ScrollContainer = null
	var content_vbox: VBoxContainer = VBoxContainer.new()
	content_vbox.name = "ContentVBox"
	content_vbox.add_theme_constant_override("separation", 6)
	content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if usar_scroll_cuerpo:
		scroll_cuerpo = ScrollContainer.new()
		scroll_cuerpo.name = "BodyScrollContainer"
		scroll_cuerpo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll_cuerpo.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		scroll_cuerpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll_cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
		superficie_contenido.add_child(scroll_cuerpo)
		scroll_cuerpo.add_child(content_vbox)
	else:
		content_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		superficie_contenido.add_child(content_vbox)

	return {
		"panel": panel,
		"header": header,
		"title_label": title_label,
		"titulo": title_label,
		"content_vbox": content_vbox,
		"contenido": content_vbox,
		"content_surface": superficie_contenido,
		"divider": divisor_header,
		"scroll": scroll_cuerpo,
		"raiz_vbox": root_vbox,
	}


static func estilizar_boton(boton: Button, tamano: int = 16) -> void:
	boton.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boton.focus_mode = Control.FOCUS_NONE
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	boton.add_theme_font_size_override("font_size", tamano)
	var col_placa: Color = Color(0.14, 0.14, 0.18, 0.96)
	var col_hover: Color = Color(0.22, 0.20, 0.24, 0.98)
	var col_press: Color = Color(0.28, 0.23, 0.14, 0.98)
	boton.add_theme_stylebox_override("normal", crear_stylebox(col_placa, COLOR_BORDE_DORADO_SUAVE, 2, 8, 4))
	boton.add_theme_stylebox_override("hover", crear_stylebox(col_hover, COLOR_ORO, 3, 8, 4))
	boton.add_theme_stylebox_override("pressed", crear_stylebox(col_press, COLOR_ORO, 3, 8, 4))
	boton.add_theme_stylebox_override("hover_pressed", crear_stylebox(col_press, COLOR_ORO, 3, 8, 4))
	boton.add_theme_stylebox_override("disabled", crear_stylebox(Color(0.09, 0.09, 0.11, 0.85), Color(0.28, 0.28, 0.32, 0.85), 2, 8, 4))
	boton.add_theme_color_override("font_color", COLOR_ORO)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.72, 1.0))
	boton.add_theme_color_override("font_pressed_color", Color(1.0, 0.96, 0.72, 1.0))
	boton.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.96, 0.72, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.44, 0.48, 0.85))
	boton.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.03, 1.0))
	boton.add_theme_constant_override("outline_size", 4)


static func estilizar_boton_primario(boton: Button, tamano: int = 16) -> void:
	boton.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boton.focus_mode = Control.FOCUS_NONE
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	boton.add_theme_font_size_override("font_size", tamano)
	var col_press: Color = COLOR_BOTON_PRIMARIO_HOVER.lightened(0.08)
	boton.add_theme_stylebox_override("normal", crear_stylebox(COLOR_BOTON_PRIMARIO, COLOR_ORO, 2, 8, 4))
	boton.add_theme_stylebox_override("hover", crear_stylebox(COLOR_BOTON_PRIMARIO_HOVER, Color(1.0, 0.92, 0.50, 1.0), 3, 8, 4))
	boton.add_theme_stylebox_override("pressed", crear_stylebox(col_press, Color(1.0, 0.95, 0.65, 1.0), 3, 8, 4))
	boton.add_theme_stylebox_override("hover_pressed", crear_stylebox(col_press, Color(1.0, 0.95, 0.65, 1.0), 3, 8, 4))
	boton.add_theme_stylebox_override("disabled", crear_stylebox(Color(0.14, 0.12, 0.10, 0.85), Color(0.32, 0.28, 0.22, 0.80), 2, 8, 4))
	boton.add_theme_color_override("font_color", Color(1.0, 0.95, 0.76, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(1.0, 0.99, 0.88, 1.0))
	boton.add_theme_color_override("font_pressed_color", Color(1.0, 0.99, 0.88, 1.0))
	boton.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.99, 0.88, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.50, 0.46, 0.40, 0.85))
	boton.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 1.0))
	boton.add_theme_constant_override("outline_size", 4)


static func estilizar_boton_peligro(boton: Button, tamano: int = 16) -> void:
	boton.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boton.focus_mode = Control.FOCUS_NONE
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	boton.add_theme_font_size_override("font_size", tamano)
	var col_borde_peligro: Color = Color(0.84, 0.34, 0.30, 1.0)
	var col_borde_hover: Color = Color(1.0, 0.56, 0.48, 1.0)
	var col_press: Color = COLOR_BOTON_PELIGRO_HOVER.lightened(0.08)
	boton.add_theme_stylebox_override("normal", crear_stylebox(COLOR_BOTON_PELIGRO, col_borde_peligro, 2, 8, 4))
	boton.add_theme_stylebox_override("hover", crear_stylebox(COLOR_BOTON_PELIGRO_HOVER, col_borde_hover, 3, 8, 4))
	boton.add_theme_stylebox_override("pressed", crear_stylebox(col_press, col_borde_hover, 3, 8, 4))
	boton.add_theme_stylebox_override("hover_pressed", crear_stylebox(col_press, col_borde_hover, 3, 8, 4))
	boton.add_theme_stylebox_override("disabled", crear_stylebox(Color(0.14, 0.09, 0.10, 0.85), Color(0.32, 0.22, 0.22, 0.80), 2, 8, 4))
	boton.add_theme_color_override("font_color", Color(1.0, 0.86, 0.82, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.92, 1.0))
	boton.add_theme_color_override("font_pressed_color", Color(1.0, 0.96, 0.92, 1.0))
	boton.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.96, 0.92, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.48, 0.40, 0.40, 0.85))
	boton.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.02, 1.0))
	boton.add_theme_constant_override("outline_size", 4)


static func crear_boton(texto: String, tamano: int = 16, minimo: Vector2 = Vector2(0.0, 36.0)) -> Button:
	var boton: Button = Button.new()
	boton.text = texto
	boton.custom_minimum_size = minimo
	estilizar_boton(boton, tamano)
	return boton


static func crear_barra(color_relleno: Color, minimo: Vector2 = Vector2(180.0, 16.0)) -> ProgressBar:
	var barra: ProgressBar = ProgressBar.new()
	barra.show_percentage = false
	barra.custom_minimum_size = minimo
	barra.min_value = 0.0
	barra.max_value = 100.0
	barra.value = 100.0
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	barra.add_theme_stylebox_override("background", crear_stylebox(Color(0.05, 0.04, 0.05, 0.95), Color(0.0, 0.0, 0.0, 1.0), 2, 0, 9))
	colorear_barra(barra, color_relleno)
	return barra


static func colorear_barra(barra: ProgressBar, color_relleno: Color) -> void:
	barra.add_theme_stylebox_override("fill", crear_stylebox(color_relleno, color_relleno.darkened(0.45), 1, 0, 9))


static func crear_separador_horizontal() -> ColorRect:
	var linea: ColorRect = ColorRect.new()
	linea.color = COLOR_BORDE
	linea.custom_minimum_size = Vector2(0.0, 2.0)
	linea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return linea


static func _agregar_rect_emblema(
	padre: Control,
	pos: Vector2,
	tam: Vector2,
	color_rect: Color,
	rot_deg: float = 0.0,
	centrar_pivote: bool = false
) -> ColorRect:
	var cr: ColorRect = ColorRect.new()
	cr.position = pos
	cr.size = tam
	if centrar_pivote:
		cr.pivot_offset = tam * 0.5
	cr.rotation = deg_to_rad(rot_deg)
	cr.color = color_rect
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	padre.add_child(cr)
	return cr


static func crear_icono_emblema_carta(tipo_icono: String, color_tema: Color) -> Control:
	var raiz: Control = Control.new()
	raiz.name = "CardBackdropIcon"
	raiz.custom_minimum_size = Vector2(68.0, 68.0)
	raiz.size = Vector2(68.0, 68.0)
	raiz.pivot_offset = Vector2(34.0, 34.0)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	raiz.modulate = Color(1.0, 1.0, 1.0, 0.96)

	var col_prim: Color = color_tema
	var col_sec: Color = color_tema.lightened(0.30)
	var col_osc: Color = color_tema.darkened(0.32)

	match tipo_icono:
		"corazon":
			_agregar_rect_emblema(raiz, Vector2(9.0, 12.0), Vector2(23.0, 23.0), col_prim)
			_agregar_rect_emblema(raiz, Vector2(36.0, 12.0), Vector2(23.0, 23.0), col_prim)
			_agregar_rect_emblema(raiz, Vector2(13.0, 27.0), Vector2(42.0, 18.0), col_prim)
			_agregar_rect_emblema(raiz, Vector2(22.0, 44.0), Vector2(24.0, 14.0), col_osc)
			_agregar_rect_emblema(raiz, Vector2(14.0, 16.0), Vector2(9.0, 9.0), col_sec)

		"rayo_energia":
			_agregar_rect_emblema(raiz, Vector2(28.0, 6.0), Vector2(18.0, 26.0), col_prim, 22.0)
			_agregar_rect_emblema(raiz, Vector2(18.0, 27.0), Vector2(32.0, 13.0), col_sec)
			_agregar_rect_emblema(raiz, Vector2(21.0, 35.0), Vector2(16.0, 27.0), col_prim, 22.0)

		"espadas", "arma_altar":
			_agregar_rect_emblema(raiz, Vector2(29.0, 6.0), Vector2(10.0, 56.0), col_prim, 40.0, true)
			_agregar_rect_emblema(raiz, Vector2(29.0, 6.0), Vector2(10.0, 56.0), col_sec, -40.0, true)
			_agregar_rect_emblema(raiz, Vector2(25.0, 25.0), Vector2(18.0, 18.0), COLOR_ORO, 45.0, true)

		"hoja_regen":
			_agregar_rect_emblema(raiz, Vector2(16.0, 16.0), Vector2(36.0, 36.0), col_prim, 45.0, true)
			_agregar_rect_emblema(raiz, Vector2(29.0, 16.0), Vector2(10.0, 36.0), col_sec)
			_agregar_rect_emblema(raiz, Vector2(16.0, 29.0), Vector2(36.0, 10.0), col_sec)

		"botas_dash":
			for c_idx: int in range(2):
				var off_x: float = float(c_idx) * 20.0
				_agregar_rect_emblema(raiz, Vector2(14.0 + off_x, 12.0), Vector2(10.0, 26.0), col_prim, -34.0)
				_agregar_rect_emblema(raiz, Vector2(14.0 + off_x, 34.0), Vector2(10.0, 26.0), col_sec, 34.0)

		"alas_salto":
			_agregar_rect_emblema(raiz, Vector2(13.0, 14.0), Vector2(12.0, 42.0), col_prim, -28.0)
			_agregar_rect_emblema(raiz, Vector2(44.0, 10.0), Vector2(12.0, 42.0), col_sec, 28.0)
			_agregar_rect_emblema(raiz, Vector2(23.0, 35.0), Vector2(22.0, 14.0), col_prim)

		"cristal_mana", "hechizo_altar":
			_agregar_rect_emblema(raiz, Vector2(15.0, 15.0), Vector2(38.0, 38.0), col_prim, 45.0, true)
			_agregar_rect_emblema(raiz, Vector2(23.0, 23.0), Vector2(22.0, 22.0), col_sec, 45.0, true)
			_agregar_rect_emblema(raiz, Vector2(29.0, 29.0), Vector2(10.0, 10.0), Color(0.95, 0.98, 1.0, 1.0), 45.0, true)

		"llama_rabia":
			_agregar_rect_emblema(raiz, Vector2(20.0, 20.0), Vector2(28.0, 38.0), col_prim)
			_agregar_rect_emblema(raiz, Vector2(25.0, 9.0), Vector2(18.0, 28.0), col_sec)
			_agregar_rect_emblema(raiz, Vector2(28.0, 30.0), Vector2(12.0, 20.0), Color(1.0, 0.92, 0.45, 1.0))

		"halo_vida", "bendicion_altar":
			_agregar_rect_emblema(raiz, Vector2(14.0, 14.0), Vector2(40.0, 40.0), col_prim, 45.0, true)
			_agregar_rect_emblema(raiz, Vector2(28.0, 15.0), Vector2(12.0, 38.0), col_sec)
			_agregar_rect_emblema(raiz, Vector2(15.0, 28.0), Vector2(38.0, 12.0), col_sec)

		"velocidad_arma":
			_agregar_rect_emblema(raiz, Vector2(30.0, 7.0), Vector2(12.0, 52.0), col_prim, 25.0)
			for s: int in range(3):
				_agregar_rect_emblema(raiz, Vector2(8.0, 16.0 + float(s) * 14.0), Vector2(20.0, 4.0), col_sec)

		"yunque_fuerza":
			_agregar_rect_emblema(raiz, Vector2(10.0, 16.0), Vector2(48.0, 16.0), col_prim)
			_agregar_rect_emblema(raiz, Vector2(22.0, 32.0), Vector2(24.0, 18.0), col_sec)
			_agregar_rect_emblema(raiz, Vector2(14.0, 50.0), Vector2(40.0, 11.0), col_osc)

		"espiral_elemental":
			var colores_4: Array[Color] = [
				Color(1.0, 0.46, 0.12, 1.0),
				Color(0.32, 0.94, 1.0, 1.0),
				Color(0.26, 0.96, 0.34, 1.0),
				Color(0.92, 0.14, 0.22, 1.0),
			]
			for i_elem: int in range(4):
				var ang_e: float = float(i_elem) * (TAU / 4.0)
				_agregar_rect_emblema(
					raiz,
					Vector2(26.0 + cos(ang_e) * 18.0, 26.0 + sin(ang_e) * 18.0),
					Vector2(16.0, 16.0),
					colores_4[i_elem],
					45.0,
					true
				)
			_agregar_rect_emblema(raiz, Vector2(27.0, 27.0), Vector2(14.0, 14.0), COLOR_ORO, 45.0, true)

		_:
			_agregar_rect_emblema(raiz, Vector2(16.0, 16.0), Vector2(36.0, 36.0), col_prim, 45.0, true)
			_agregar_rect_emblema(raiz, Vector2(24.0, 24.0), Vector2(20.0, 20.0), col_sec, 45.0, true)

	return raiz


# ============================================================================
# FORMATO DE TEXTOS COMPARTIDOS
# ============================================================================

static func nombre_mapa(mapa: String) -> String:
	return str(NOMBRES_MAPAS.get(mapa, mapa))


static func nombre_clase(clase: String) -> String:
	return str(NOMBRES_CLASES.get(clase, clase))


static func nombre_dificultad(dificultad: String) -> String:
	return str(NOMBRES_DIFICULTADES.get(dificultad, dificultad))


static func formatear_stacks(arma: WeaponData) -> String:
	if arma == null:
		return "-"
	var partes: Array[String] = []
	for clave: String in ["veneno", "electricidad", "fuego", "sangrado"]:
		partes.append("%s %d" % [str(ETIQUETAS_ELEMENTOS[clave]), int(arma.efectos_elementales.get(clave, 0))])
	return " | ".join(partes)


static func formatear_multiplicador(valor: float) -> String:
	return "%.2fx" % valor


# ============================================================================
# MODO DE RATÓN SEGURO (OMITE EN HEADLESS)
# ============================================================================

static func es_headless() -> bool:
	return DisplayServer.get_name() == "headless" or OS.has_feature("headless")


static func aplicar_modo_raton(modo: Input.MouseMode) -> void:
	if es_headless():
		return
	Input.set_mouse_mode(modo)


# ============================================================================
# AJUSTES GRÁFICOS Y DE AUDIO COMPARTIDOS (MENÚ PRINCIPAL + MENÚ DE PAUSA)
# ============================================================================

static func aplicar_resolucion(indice: int) -> void:
	var idx: int = clampi(indice, 0, RESOLUCIONES.size() - 1)
	indice_resolucion_elegida = idx
	if es_headless():
		return

	var modo_actual: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	var sin_bordes: bool = DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)
	# La resolución solo se redimensiona en modo ventana; en pantalla completa queda memorizada.
	if modo_actual != DisplayServer.WINDOW_MODE_WINDOWED or sin_bordes:
		return

	var tamano: Vector2i = RESOLUCIONES[idx]
	DisplayServer.window_set_size(tamano)
	var pantalla: int = DisplayServer.window_get_current_screen()
	var origen: Vector2i = DisplayServer.screen_get_position(pantalla)
	var area: Vector2i = DisplayServer.screen_get_size(pantalla)
	DisplayServer.window_set_position(origen + (area - tamano) / 2)


static func aplicar_modo_pantalla(indice: int) -> void:
	var idx: int = clampi(indice, 0, MODOS_PANTALLA.size() - 1)
	if es_headless():
		return

	match idx:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			aplicar_resolucion(indice_resolucion_elegida)
		1:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			var pantalla: int = DisplayServer.window_get_current_screen()
			DisplayServer.window_set_size(DisplayServer.screen_get_size(pantalla))
			DisplayServer.window_set_position(DisplayServer.screen_get_position(pantalla))


static func obtener_indice_modo_pantalla() -> int:
	if es_headless():
		return 0
	var modo: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN or modo == DisplayServer.WINDOW_MODE_FULLSCREEN:
		return 1
	if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS):
		return 2
	return 0


static func obtener_indice_resolucion() -> int:
	if es_headless():
		return clampi(indice_resolucion_elegida, 0, RESOLUCIONES.size() - 1)
	var tamano_actual: Vector2i = DisplayServer.window_get_size()
	for i: int in range(RESOLUCIONES.size()):
		if RESOLUCIONES[i] == tamano_actual:
			return i
	return clampi(indice_resolucion_elegida, 0, RESOLUCIONES.size() - 1)


static func crear_material_filtro_visual_viewport(modo: int) -> ShaderMaterial:
	if _shader_filtro_visual_viewport == null:
		_shader_filtro_visual_viewport = Shader.new()
		_shader_filtro_visual_viewport.code = """
shader_type canvas_item;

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
	vec2 safe_size = max(1.0 / max(TEXTURE_PIXEL_SIZE, vec2(0.00001)), vec2(1.0));
	vec2 uv = UV;
	vec2 paso_uv = TEXTURE_PIXEL_SIZE;

	if (filter_mode == 1 || filter_mode == 3) {
		vec2 celda = max(vec2(pixel_size), vec2(1.0));
		uv = (floor(uv * safe_size / celda) + 0.5) * celda / safe_size;
		paso_uv = celda / safe_size;
	}

	vec4 muestra = texture(TEXTURE, uv);
	vec3 col = muestra.rgb;

	if (filter_mode == 1) {
		vec3 retro = floor(col * 20.0 + 0.5) / 20.0;
		COLOR = vec4(retro, muestra.a);
	} else if (filter_mode == 2 || filter_mode == 3) {
		vec3 tl = texture(TEXTURE, uv + vec2(-paso_uv.x, -paso_uv.y)).rgb;
		vec3 tc = texture(TEXTURE, uv + vec2(0.0, -paso_uv.y)).rgb;
		vec3 tr = texture(TEXTURE, uv + vec2(paso_uv.x, -paso_uv.y)).rgb;
		vec3 ml = texture(TEXTURE, uv + vec2(-paso_uv.x, 0.0)).rgb;
		vec3 mr = texture(TEXTURE, uv + vec2(paso_uv.x, 0.0)).rgb;
		vec3 bl = texture(TEXTURE, uv + vec2(-paso_uv.x, paso_uv.y)).rgb;
		vec3 bc = texture(TEXTURE, uv + vec2(0.0, paso_uv.y)).rgb;
		vec3 br = texture(TEXTURE, uv + vec2(paso_uv.x, paso_uv.y)).rgb;

		vec3 gx = -tl - 2.0 * ml - bl + tr + 2.0 * mr + br;
		vec3 gy = -tl - 2.0 * tc - tr + bl + 2.0 * bc + br;
		float borde_grad = length(gx) + length(gy);
		float borde = smoothstep(edge_threshold, edge_threshold + 0.18, borde_grad);

		vec3 cel = cuantizar_cel(col, color_steps);
		vec3 final_col = mix(cel, ink_color, borde * edge_strength);
		COLOR = vec4(final_col, muestra.a);
	} else {
		COLOR = muestra;
	}
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = _shader_filtro_visual_viewport
	mat.set_shader_parameter("filter_mode", clampi(modo, 0, MODOS_FILTRO_VISUAL.size() - 1))
	return mat


static func aplicar_filtro_visual(indice: int, guardar: bool = true) -> void:
	indice_filtro_visual = clampi(indice, 0, MODOS_FILTRO_VISUAL.size() - 1)
	if GameManager != null and GameManager.has_method("aplicar_filtro_visual_escena"):
		GameManager.aplicar_filtro_visual_escena(indice_filtro_visual)
	var bucle: MainLoop = Engine.get_main_loop()
	if bucle is SceneTree:
		var arbol: SceneTree = bucle as SceneTree
		var escena_actual: Node = arbol.current_scene
		if escena_actual != null and is_instance_valid(escena_actual) and escena_actual.has_method("sincronizar_filtro_visual_inspector"):
			escena_actual.call("sincronizar_filtro_visual_inspector")
		for nodo_menu: Node in arbol.get_nodes_in_group(&"ui_main_menu_inspector"):
			if nodo_menu != null and is_instance_valid(nodo_menu) and nodo_menu != escena_actual and nodo_menu.has_method("sincronizar_filtro_visual_inspector"):
				nodo_menu.call("sincronizar_filtro_visual_inspector")
	if guardar and SaveManager != null:
		SaveManager.guardar_preferencias_visuales({"modo_filtro_visual": indice_filtro_visual})


static func obtener_indice_filtro_visual() -> int:
	return clampi(indice_filtro_visual, 0, MODOS_FILTRO_VISUAL.size() - 1)


static func aplicar_preferencias_visuales_guardadas(datos: Dictionary) -> void:
	aplicar_filtro_visual(int(datos.get("modo_filtro_visual", 0)), false)


static func construir_ajustes(padre: Container) -> Dictionary:
	## Crea sliders de volumen (Música/SFX) y selectores de resolución/modo de ventana agrupados en tarjetas medievales.
	var referencias: Dictionary = {}

	var tarjeta_audio: PanelContainer = crear_tarjeta_medieval("AudioSettingsCard", COLOR_BORDE_DORADO_SUAVE)
	padre.add_child(tarjeta_audio)
	var vbox_audio: VBoxContainer = VBoxContainer.new()
	vbox_audio.name = "AudioSettingsVBox"
	vbox_audio.add_theme_constant_override("separation", 6)
	tarjeta_audio.add_child(vbox_audio)

	var tit_audio: Label = crear_label("AUDIO Y AMBIENTE", 13, COLOR_ORO)
	tit_audio.name = "AudioSectionTitle"
	vbox_audio.add_child(tit_audio)
	vbox_audio.add_child(crear_divisor_ornamental_medieval(COLOR_BORDE_DORADO_SUAVE))

	var al_cambiar_musica: Callable = func(valor: float) -> void:
		AudioManager.volumen_musica = valor / 100.0
	referencias["slider_musica"] = _agregar_fila_slider(vbox_audio, "Volumen de Música", "MusicVolumeSlider", AudioManager.volumen_musica, al_cambiar_musica)

	var al_cambiar_sfx: Callable = func(valor: float) -> void:
		AudioManager.volumen_sfx = valor / 100.0
	referencias["slider_sfx"] = _agregar_fila_slider(vbox_audio, "Volumen de Efectos (SFX)", "SfxVolumeSlider", AudioManager.volumen_sfx, al_cambiar_sfx)

	var tarjeta_video: PanelContainer = crear_tarjeta_medieval("VideoSettingsCard", COLOR_BORDE_DORADO_SUAVE)
	padre.add_child(tarjeta_video)
	var vbox_video: VBoxContainer = VBoxContainer.new()
	vbox_video.name = "VideoSettingsVBox"
	vbox_video.add_theme_constant_override("separation", 6)
	tarjeta_video.add_child(vbox_video)

	var tit_video: Label = crear_label("PANTALLA Y JUEGO", 13, COLOR_ORO)
	tit_video.name = "VideoSectionTitle"
	vbox_video.add_child(tit_video)
	vbox_video.add_child(crear_divisor_ornamental_medieval(COLOR_BORDE_DORADO_SUAVE))

	var textos_resolucion: Array[String] = []
	for tamano: Vector2i in RESOLUCIONES:
		textos_resolucion.append("%dx%d" % [tamano.x, tamano.y])

	var al_elegir_resolucion: Callable = func(indice: int) -> void:
		UIKit.aplicar_resolucion(indice)
	referencias["opcion_resolucion"] = _agregar_fila_opciones(vbox_video, "Resolución", "ResolutionOption", textos_resolucion, obtener_indice_resolucion(), al_elegir_resolucion)

	var al_elegir_modo: Callable = func(indice: int) -> void:
		UIKit.aplicar_modo_pantalla(indice)
	referencias["opcion_modo"] = _agregar_fila_opciones(vbox_video, "Modo de pantalla", "WindowModeOption", MODOS_PANTALLA, obtener_indice_modo_pantalla(), al_elegir_modo)

	var al_elegir_filtro: Callable = func(idx: int) -> void:
		UIKit.aplicar_filtro_visual(idx, true)
	var selector_filtro: OptionButton = _agregar_fila_opciones(
		vbox_video,
		"Filtro visual",
		"VisualFilterOption",
		MODOS_FILTRO_VISUAL,
		obtener_indice_filtro_visual(),
		al_elegir_filtro
	)
	selector_filtro.visibility_changed.connect(func() -> void:
		if is_instance_valid(selector_filtro) and selector_filtro.is_visible_in_tree():
			selector_filtro.select(UIKit.obtener_indice_filtro_visual())
	)
	referencias["opcion_filtro_visual"] = selector_filtro

	var opciones_autonivel: Array[String] = ["Activado", "Desactivado"]
	var indice_autonivel: int = 0 if auto_abrir_menu_nivel else 1
	var al_cambiar_autonivel: Callable = func(indice: int) -> void:
		auto_abrir_menu_nivel = (indice == 0)
	referencias["auto_nivel"] = _agregar_fila_opciones(vbox_video, "Abrir menú al subir de nivel", "AutoLevelUpCheck", opciones_autonivel, indice_autonivel, al_cambiar_autonivel)

	var res_ctrl: Dictionary = construir_seccion_controles(padre, 150.0)
	referencias["botones_controles"] = res_ctrl["botones_controles"]
	referencias["boton_restaurar_controles"] = res_ctrl["boton_restaurar_controles"]
	referencias["capturador_controles"] = res_ctrl["capturador"]

	return referencias


class RebindInputCapturer extends Node:
	var accion_actual: String = ""
	var boton_activo: Button = null
	var botones_mapa: Dictionary = {}

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		add_to_group("ui_rebind_capturers")

	func esta_capturando() -> bool:
		return not accion_actual.is_empty()

	func iniciar_captura(accion: String, boton: Button, todos_botones: Dictionary) -> void:
		accion_actual = accion
		boton_activo = boton
		botones_mapa = todos_botones
		boton.text = "Pulsa tecla o clic..."

	func cancelar_captura() -> void:
		if accion_actual.is_empty():
			return
		if boton_activo != null and is_instance_valid(boton_activo):
			boton_activo.text = UIKit.obtener_texto_accion(accion_actual)
		accion_actual = ""
		boton_activo = null

	func refrescar_textos() -> void:
		for act: String in botones_mapa.keys():
			var btn: Button = botones_mapa[act]
			if btn != null and is_instance_valid(btn):
				btn.text = UIKit.obtener_texto_accion(act)

	func _input(event: InputEvent) -> void:
		if accion_actual.is_empty():
			return

		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_ESCAPE):
			cancelar_captura()
			get_viewport().set_input_as_handled()
			return

		if event is InputEventKey:
			var ek: InputEventKey = event as InputEventKey
			if not ek.pressed or ek.echo:
				return
			if ek.keycode == KEY_F1:
				return
			var exito: bool = UIKit.reasignar_accion_input(accion_actual, ek)
			if exito:
				accion_actual = ""
				boton_activo = null
				refrescar_textos()
				get_viewport().set_input_as_handled()
			return

		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if not mb.pressed:
				return
			var exito_m: bool = UIKit.reasignar_accion_input(accion_actual, mb)
			if exito_m:
				accion_actual = ""
				boton_activo = null
				refrescar_textos()
				get_viewport().set_input_as_handled()
			return


static func asegurar_snapshot_controles_defecto() -> void:
	if not _controles_por_defecto.is_empty():
		return
	for item: Dictionary in ACCIONES_REASIGNABLES:
		var accion: String = item["accion"]
		if InputMap.has_action(accion):
			var eventos: Array[InputEvent] = InputMap.action_get_events(accion)
			var lista_clonada: Array[InputEvent] = []
			for ev: InputEvent in eventos:
				lista_clonada.append(ev.duplicate(true) as InputEvent)
			_controles_por_defecto[accion] = lista_clonada


static func obtener_texto_accion(accion: String) -> String:
	if not InputMap.has_action(accion):
		return "Sin asignar"
	var eventos: Array[InputEvent] = InputMap.action_get_events(accion)
	if eventos.is_empty():
		return "Sin asignar"

	for ev: InputEvent in eventos:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			match mb.button_index:
				MOUSE_BUTTON_LEFT:
					return "Clic Izquierdo"
				MOUSE_BUTTON_RIGHT:
					return "Clic Derecho"
				MOUSE_BUTTON_MIDDLE:
					return "Clic Central"
				MOUSE_BUTTON_WHEEL_UP:
					return "Rueda Arriba"
				MOUSE_BUTTON_WHEEL_DOWN:
					return "Rueda Abajo"
				_:
					return "Botón Ratón %d" % int(mb.button_index)
		elif ev is InputEventKey:
			var ek: InputEventKey = ev as InputEventKey
			var codigo: Key = ek.physical_keycode if ek.physical_keycode != KEY_NONE else ek.keycode
			if codigo != KEY_NONE:
				var str_key: String = OS.get_keycode_string(codigo)
				if not str_key.is_empty():
					return str_key
			if ek.key_label != KEY_NONE:
				var str_label: String = OS.get_keycode_string(ek.key_label)
				if not str_label.is_empty():
					return str_label
			return "Tecla %d" % int(codigo)

	return "Sin asignar"


static func reasignar_accion_input(accion: String, nuevo_evento: InputEvent) -> bool:
	if nuevo_evento == null:
		return false

	var evento_limpio: InputEvent = null
	if nuevo_evento is InputEventKey:
		var ek: InputEventKey = nuevo_evento as InputEventKey
		var codigo: Key = ek.physical_keycode if ek.physical_keycode != KEY_NONE else ek.keycode
		if codigo == KEY_NONE or codigo == KEY_ESCAPE or codigo == KEY_F1:
			return false
		var ev_k: InputEventKey = InputEventKey.new()
		ev_k.physical_keycode = codigo
		ev_k.keycode = codigo
		evento_limpio = ev_k
	elif nuevo_evento is InputEventMouseButton:
		var mb: InputEventMouseButton = nuevo_evento as InputEventMouseButton
		if mb.button_index < 1 or mb.button_index > 5:
			return false
		var ev_m: InputEventMouseButton = InputEventMouseButton.new()
		ev_m.button_index = mb.button_index
		evento_limpio = ev_m
	else:
		return false

	asegurar_snapshot_controles_defecto()

	if not InputMap.has_action(accion):
		InputMap.add_action(accion)

	InputMap.action_erase_events(accion)
	InputMap.action_add_event(accion, evento_limpio)

	SaveManager.guardar_controles_usuario(exportar_controles_actuales())
	return true


static func restaurar_controles_por_defecto() -> void:
	asegurar_snapshot_controles_defecto()
	for item: Dictionary in ACCIONES_REASIGNABLES:
		var accion: String = item["accion"]
		if _controles_por_defecto.has(accion):
			if not InputMap.has_action(accion):
				InputMap.add_action(accion)
			InputMap.action_erase_events(accion)
			var lista_orig: Array = _controles_por_defecto[accion]
			for ev_raw: Variant in lista_orig:
				if ev_raw is InputEvent:
					var ev_orig: InputEvent = (ev_raw as InputEvent).duplicate(true) as InputEvent
					InputMap.action_add_event(accion, ev_orig)

	SaveManager.guardar_controles_usuario({})


static func exportar_controles_actuales() -> Dictionary:
	var exportados: Dictionary = {}
	for item: Dictionary in ACCIONES_REASIGNABLES:
		var accion: String = item["accion"]
		if not InputMap.has_action(accion):
			continue
		var eventos: Array[InputEvent] = InputMap.action_get_events(accion)
		if eventos.is_empty():
			continue
		var primer_ev: InputEvent = eventos[0]
		if primer_ev is InputEventKey:
			var ek: InputEventKey = primer_ev as InputEventKey
			var codigo: int = int(ek.physical_keycode if ek.physical_keycode != KEY_NONE else ek.keycode)
			exportados[accion] = {
				"tipo": "key",
				"keycode": codigo,
				"physical_keycode": codigo,
			}
		elif primer_ev is InputEventMouseButton:
			var mb: InputEventMouseButton = primer_ev as InputEventMouseButton
			exportados[accion] = {
				"tipo": "mouse",
				"button_index": int(mb.button_index),
			}
	return exportados


static func aplicar_controles_guardados(datos: Dictionary) -> void:
	asegurar_snapshot_controles_defecto()
	if datos.is_empty():
		return

	for item: Dictionary in ACCIONES_REASIGNABLES:
		var accion: String = item["accion"]
		if not datos.has(accion):
			continue
		var raw: Variant = datos[accion]
		if not (raw is Dictionary):
			continue
		var info: Dictionary = raw
		var tipo: String = String(info.get("tipo", ""))
		if tipo == "key":
			var codigo_int: int = int(info.get("physical_keycode", info.get("keycode", 0)))
			if codigo_int <= 0:
				continue
			var ev_key: InputEventKey = InputEventKey.new()
			ev_key.physical_keycode = codigo_int as Key
			ev_key.keycode = codigo_int as Key
			if not InputMap.has_action(accion):
				InputMap.add_action(accion)
			InputMap.action_erase_events(accion)
			InputMap.action_add_event(accion, ev_key)
		elif tipo == "mouse":
			var btn_idx: int = int(info.get("button_index", 1))
			var ev_mouse: InputEventMouseButton = InputEventMouseButton.new()
			ev_mouse.button_index = btn_idx as MouseButton
			if not InputMap.has_action(accion):
				InputMap.add_action(accion)
			InputMap.action_erase_events(accion)
			InputMap.action_add_event(accion, ev_mouse)


static func construir_seccion_controles(padre: Container, altura_scroll: float = 170.0) -> Dictionary:
	var res: Dictionary = {}

	var tarjeta_ctrl: PanelContainer = crear_tarjeta_medieval("ControlsSettingsCard", COLOR_BORDE_DORADO_SUAVE)
	padre.add_child(tarjeta_ctrl)

	var vbox_tarjeta: VBoxContainer = VBoxContainer.new()
	vbox_tarjeta.name = "ControlsCardVBox"
	vbox_tarjeta.add_theme_constant_override("separation", 6)
	tarjeta_ctrl.add_child(vbox_tarjeta)

	var fila_titulo: HBoxContainer = HBoxContainer.new()
	fila_titulo.name = "ControlsTitleRow"
	vbox_tarjeta.add_child(fila_titulo)

	var titulo: Label = crear_label("CONTROLES DE JUEGO [F1]", 13, COLOR_ORO)
	titulo.name = "ControlsSectionTitle"
	fila_titulo.add_child(titulo)

	vbox_tarjeta.add_child(crear_divisor_ornamental_medieval(COLOR_BORDE_DORADO_SUAVE))

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "ControlsScrollContainer"
	scroll.custom_minimum_size = Vector2(0.0, altura_scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_tarjeta.add_child(scroll)

	var vbox_filas: VBoxContainer = VBoxContainer.new()
	vbox_filas.name = "ControlsVBox"
	vbox_filas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_filas.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox_filas)

	var capturador: RebindInputCapturer = RebindInputCapturer.new()
	capturador.name = "RebindInputCapturer"
	vbox_tarjeta.add_child(capturador)

	var dict_botones: Dictionary = {}

	for item: Dictionary in ACCIONES_REASIGNABLES:
		var accion: String = item["accion"]
		var nombre_legible: String = item["nombre"]

		var fila: HBoxContainer = HBoxContainer.new()
		fila.name = "Row_%s" % accion
		fila.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox_filas.add_child(fila)

		var lbl: Label = crear_label(nombre_legible, 13)
		lbl.custom_minimum_size = Vector2(240.0, 0.0)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(lbl)

		var btn: Button = crear_boton(obtener_texto_accion(accion), 13, Vector2(170.0, 26.0))
		btn.name = "Rebind_%s_Button" % accion
		btn.focus_mode = Control.FOCUS_NONE
		fila.add_child(btn)

		dict_botones[accion] = btn

		btn.pressed.connect(func() -> void:
			capturador.iniciar_captura(accion, btn, dict_botones)
		)

	var fila_reset: HBoxContainer = HBoxContainer.new()
	fila_reset.name = "ResetRow"
	vbox_tarjeta.add_child(fila_reset)

	var btn_reset: Button = crear_boton("Restaurar controles por defecto", 13, Vector2(0.0, 32.0))
	btn_reset.name = "ResetControlsButton"
	btn_reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_reset.add_child(btn_reset)

	btn_reset.pressed.connect(func() -> void:
		capturador.cancelar_captura()
		restaurar_controles_por_defecto()
		capturador.refrescar_textos()
	)

	res["botones_controles"] = dict_botones
	res["boton_restaurar_controles"] = btn_reset
	res["capturador"] = capturador
	return res


static func _agregar_fila_slider(padre: Container, titulo: String, nombre_nodo: String, valor_unitario: float, al_cambiar: Callable) -> HSlider:
	var fila: HBoxContainer = HBoxContainer.new()
	fila.name = nombre_nodo + "Row"
	fila.add_theme_constant_override("separation", 10)
	padre.add_child(fila)

	var etiqueta: Label = crear_label(titulo, 14)
	etiqueta.custom_minimum_size = Vector2(200.0, 0.0)
	fila.add_child(etiqueta)

	var slider: HSlider = HSlider.new()
	slider.name = nombre_nodo
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = roundf(clampf(valor_unitario, 0.0, 1.0) * 100.0)
	slider.custom_minimum_size = Vector2(220.0, 24.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	fila.add_child(slider)

	var etiqueta_valor: Label = crear_label("%d%%" % int(slider.value), 14, COLOR_ORO)
	etiqueta_valor.custom_minimum_size = Vector2(52.0, 0.0)
	fila.add_child(etiqueta_valor)

	var al_mover: Callable = func(valor: float) -> void:
		etiqueta_valor.text = "%d%%" % int(valor)
		al_cambiar.call(valor)
	slider.value_changed.connect(al_mover)
	return slider


static func _agregar_fila_opciones(padre: Container, titulo: String, nombre_nodo: String, textos: Array[String], indice_inicial: int, al_elegir: Callable) -> OptionButton:
	var fila: HBoxContainer = HBoxContainer.new()
	fila.name = nombre_nodo + "Row"
	fila.add_theme_constant_override("separation", 10)
	padre.add_child(fila)

	var etiqueta: Label = crear_label(titulo, 14)
	etiqueta.custom_minimum_size = Vector2(200.0, 0.0)
	fila.add_child(etiqueta)

	var selector: OptionButton = OptionButton.new()
	selector.name = nombre_nodo
	selector.custom_minimum_size = Vector2(272.0, 30.0)
	selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selector.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	selector.focus_mode = Control.FOCUS_NONE
	selector.add_theme_font_size_override("font_size", 14)
	selector.add_theme_stylebox_override("normal", crear_stylebox(Color(0.12, 0.12, 0.16, 0.98), COLOR_BORDE_DORADO_SUAVE, 2, 6, 4))
	selector.add_theme_stylebox_override("hover", crear_stylebox(Color(0.22, 0.19, 0.14, 1.0), COLOR_ORO, 2, 6, 4))
	selector.add_theme_stylebox_override("pressed", crear_stylebox(COLOR_BOTON_PRIMARIO, COLOR_ORO, 2, 6, 4))
	selector.add_theme_color_override("font_color", COLOR_TEXTO)
	selector.add_theme_color_override("font_hover_color", COLOR_ORO)
	for texto: String in textos:
		selector.add_item(texto)
	selector.select(clampi(indice_inicial, 0, textos.size() - 1))
	selector.item_selected.connect(al_elegir)
	fila.add_child(selector)
	return selector


# ============================================================================
# CARGA DE LA INTERFAZ DE COMBATE EN LOS NIVELES
# ============================================================================

static func instanciar_interfaz_combate(nivel: Node) -> Array[Node]:
	## Instancia HUD, panel Tabulador, menú de pausa y pantalla de muerte/victoria (sin duplicar si ya existen).
	var instancias: Array[Node] = []
	if nivel == null:
		return instancias

	for ruta: String in RUTAS_INTERFAZ_COMBATE:
		var nombre_nodo: String = ruta.get_file().get_basename()
		if nivel.has_node(NodePath(nombre_nodo)):
			continue
		if not ResourceLoader.exists(ruta):
			push_warning("UIKit: escena de interfaz inexistente: %s" % ruta)
			continue

		var recurso: Resource = ResourceLoader.load(ruta)
		if recurso is PackedScene:
			var escena: PackedScene = recurso
			var nodo: Node = escena.instantiate()
			nivel.add_child(nodo)
			instancias.append(nodo)

	return instancias
