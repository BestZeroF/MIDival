class_name TabStatusPanel
extends CanvasLayer
## Panel informativo de Tabulador (Fase 7): personaje, estadísticas acumuladas, vista 3D interactiva, desglose de armas y hechizos en tiempo real.
## Se despliega mientras se mantiene la acción `status_panel` o queda fijado al pulsarla brevemente (alternar).

const ACCION_PANEL: StringName = &"status_panel"
const UMBRAL_MANTENER_MS: int = 250
const INTERVALO_REFRESCO_S: float = 0.20
const DEFENSA_BONUS_BERSERKER: float = 0.30
const DESCUENTO_MANA_HECHICERO: float = 0.30

var etiqueta_personaje: Label = null
var etiqueta_estadisticas: Label = null
var etiqueta_arma_principal: Label = null
var etiqueta_arma_secundaria: Label = null
var etiqueta_hechizos: Label = null
var etiqueta_silueta_clase: Label = null

var _fijado: bool = false
var _instante_pulsacion_ms: int = 0
var _tiempo_refresco: float = 0.0

var viewport_silueta: SubViewport = null
var camara_silueta: Camera3D = null
var modelo_silueta: Node3D = null
var anclaje_arma_silueta: Node3D = null
var anclaje_secundaria_silueta: Node3D = null
var columna_izquierda: Control = null
var columna_derecha: Control = null

var _subviewport: SubViewport = null
var _nodo_rotacion_3d: Node3D = null
var _montura_arma_3d: Node3D = null
var _montura_secundaria_3d: Node3D = null
var _malla_silueta: MeshInstance3D = null
var _modelo_glb_silueta: Node3D = null
var _clase_glb_silueta_cargada: String = ""
var _pauso_el_arbol: bool = false


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if not is_in_group(UIKit.GRUPO_TAB_PANEL):
		add_to_group(UIKit.GRUPO_TAB_PANEL)
	_construir_interfaz()


func _exit_tree() -> void:
	if _pauso_el_arbol and get_tree() != null:
		get_tree().paused = false
		_pauso_el_arbol = false


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		ocultar_panel()
		get_viewport().set_input_as_handled()
		return

	if not InputMap.has_action(ACCION_PANEL):
		return

	if event.is_action_pressed(ACCION_PANEL, false):
		if visible and _fijado:
			ocultar_panel()
			return
		if _bloqueado_por_otras_capas():
			return
		_instante_pulsacion_ms = Time.get_ticks_msec()
		mostrar_panel()
	elif event.is_action_released(ACCION_PANEL):
		if not visible:
			return
		var duracion_pulsacion_ms: int = Time.get_ticks_msec() - _instante_pulsacion_ms
		if duracion_pulsacion_ms >= UMBRAL_MANTENER_MS and not _fijado:
			ocultar_panel()
		else:
			# Pulsación breve: el panel queda fijado hasta la siguiente pulsación (modo alternar).
			_fijado = true


func _bloqueado_por_otras_capas() -> bool:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return false
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_PAUSA):
		if not nodo.is_inside_tree() or nodo.is_queued_for_deletion():
			continue
		if nodo is CanvasLayer and (nodo as CanvasLayer).visible:
			return true
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_HUD):
		if not nodo.is_inside_tree() or nodo.is_queued_for_deletion():
			continue
		if nodo.has_method("hay_modal_abierto") and bool(nodo.call("hay_modal_abierto")):
			return true
	for nodo: Node in arbol.get_nodes_in_group(UIKit.GRUPO_PANTALLA_FINAL):
		if not nodo.is_inside_tree() or nodo.is_queued_for_deletion():
			continue
		if nodo is CanvasLayer and (nodo as CanvasLayer).visible:
			return true
	return false


func _process(delta: float) -> void:
	if not visible:
		return

	if _nodo_rotacion_3d != null:
		_nodo_rotacion_3d.rotate_y(delta * 0.75)

	_tiempo_refresco += delta
	if _tiempo_refresco >= INTERVALO_REFRESCO_S:
		_tiempo_refresco = 0.0
		actualizar_contenido()


func mostrar_panel() -> void:
	actualizar_contenido()
	visible = true
	if get_tree() != null and not get_tree().paused:
		get_tree().paused = true
		_pauso_el_arbol = true
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)


func ocultar_panel() -> void:
	visible = false
	_fijado = false
	if _pauso_el_arbol and get_tree() != null:
		get_tree().paused = false
		_pauso_el_arbol = false
		UIKit.aplicar_modo_raton(Input.MOUSE_MODE_CAPTURED)


func alternar_panel() -> void:
	if visible:
		ocultar_panel()
	else:
		_fijado = true
		mostrar_panel()


func esta_fijado() -> bool:
	return _fijado


func actualizar_contenido() -> void:
	if etiqueta_personaje == null:
		return

	var mult_dano: float = float(GameManager.estadisticas_jugador.get("multiplicador_dano", 1.0))
	etiqueta_personaje.text = _construir_texto_personaje()
	etiqueta_estadisticas.text = _construir_texto_estadisticas()
	etiqueta_arma_principal.text = _construir_texto_arma("ARMA PRINCIPAL", GameManager.arma_principal_equipada, mult_dano)
	etiqueta_arma_secundaria.text = _construir_texto_arma("ARMA SECUNDARIA", GameManager.arma_secundaria_equipada, mult_dano)
	etiqueta_hechizos.text = _construir_texto_hechizos()
	if etiqueta_silueta_clase != null:
		etiqueta_silueta_clase.text = "%s  |  Nivel %d" % [UIKit.nombre_clase(GameManager.clase_actual), GameManager.nivel_actual]

	_actualizar_modelo_silueta_3d()


# ============================================================================
# CONSTRUCCIÓN DE LA INTERFAZ (3 COLUMNAS CON SILUETA 3D CENTRAL)
# ============================================================================

func _construir_interfaz() -> void:
	var raiz: Control = Control.new()
	raiz.name = "TabRoot"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var velo: ColorRect = ColorRect.new()
	velo.name = "DimBackground"
	velo.color = Color(0.02, 0.01, 0.04, 0.65)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "CenterContainer"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_tab: Dictionary = UIKit.crear_marco_ventana_medieval("TabPanel", "CARTA DE ESTADO E INCURSIÓN", Vector2(1000.0, 580.0), false)
	var panel_principal: PanelContainer = marco_tab["panel"] as PanelContainer
	centro.add_child(panel_principal)

	var vbox: VBoxContainer = marco_tab["content_vbox"] as VBoxContainer
	vbox.name = "MainVBox"
	vbox.add_theme_constant_override("separation", 6)

	var fila_columnas: HBoxContainer = HBoxContainer.new()
	fila_columnas.name = "ColumnsRow"
	fila_columnas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_columnas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila_columnas.add_theme_constant_override("separation", 10)
	vbox.add_child(fila_columnas)

	# --- Columna 1: Personaje y Estadísticas con Scroll vertical automático ---
	var scroll_izq: ScrollContainer = ScrollContainer.new()
	scroll_izq.name = "LeftColumnScroll"
	scroll_izq.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_izq.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_izq.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila_columnas.add_child(scroll_izq)

	var col_izq: VBoxContainer = VBoxContainer.new()
	col_izq.name = "LeftColumn"
	col_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_izq.add_theme_constant_override("separation", 8)
	scroll_izq.add_child(col_izq)
	columna_izquierda = col_izq

	etiqueta_personaje = _agregar_seccion(col_izq, "PersonajeSection", "1. RESUMEN DE INCURSIÓN", 0.0)
	etiqueta_estadisticas = _agregar_seccion(col_izq, "StatsSection", "2. ESTADÍSTICAS MEJORADAS", 0.0)

	# --- Columna 2: Silueta 3D Central Rotatoria ---
	var col_centro: VBoxContainer = VBoxContainer.new()
	col_centro.name = "CenterColumn"
	col_centro.custom_minimum_size = Vector2(276.0, 0.0)
	col_centro.alignment = BoxContainer.ALIGNMENT_CENTER
	col_centro.add_theme_constant_override("separation", 6)
	fila_columnas.add_child(col_centro)

	var panel_3d: PanelContainer = UIKit.crear_panel("Preview3DPanel", UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_ORO)
	panel_3d.custom_minimum_size = Vector2(272.0, 340.0)
	panel_3d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_3d.add_theme_stylebox_override("panel", UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_ORO, 2, 4, 6))
	col_centro.add_child(panel_3d)

	var marco_gradiente_3d: Control = Control.new()
	marco_gradiente_3d.name = "Preview3DBackdrop"
	marco_gradiente_3d.custom_minimum_size = Vector2(262.0, 330.0)
	marco_gradiente_3d.clip_contents = true
	marco_gradiente_3d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_3d.add_child(marco_gradiente_3d)

	var grad_sup: ColorRect = ColorRect.new()
	grad_sup.name = "BackdropGradientTop"
	grad_sup.color = Color(0.09, 0.07, 0.14, 0.96)
	grad_sup.anchor_right = 1.0
	grad_sup.anchor_bottom = 0.52
	grad_sup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco_gradiente_3d.add_child(grad_sup)

	var grad_inf: ColorRect = ColorRect.new()
	grad_inf.name = "BackdropGradientBottom"
	grad_inf.color = Color(0.03, 0.03, 0.05, 0.98)
	grad_inf.anchor_top = 0.52
	grad_inf.anchor_right = 1.0
	grad_inf.anchor_bottom = 1.0
	grad_inf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco_gradiente_3d.add_child(grad_inf)

	var viewport_ctrl: Control = _construir_escena_3d_silueta()
	marco_gradiente_3d.add_child(viewport_ctrl)
	viewport_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var placa_clase: PanelContainer = UIKit.crear_tarjeta_medieval("ClassSilhouetteCard", UIKit.COLOR_BORDE_DORADO_SUAVE)
	col_centro.add_child(placa_clase)

	etiqueta_silueta_clase = UIKit.crear_label("Clase - Nivel 1", 14, UIKit.COLOR_ORO)
	etiqueta_silueta_clase.name = "ClassSilhouetteLabel"
	etiqueta_silueta_clase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	placa_clase.add_child(etiqueta_silueta_clase)

	# --- Columna 3: Armas equipadas y Hechizos con Scroll vertical automático ---
	var scroll_der: ScrollContainer = ScrollContainer.new()
	scroll_der.name = "RightColumnScroll"
	scroll_der.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_der.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila_columnas.add_child(scroll_der)

	var col_der: VBoxContainer = VBoxContainer.new()
	col_der.name = "RightColumn"
	col_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_der.add_theme_constant_override("separation", 8)
	scroll_der.add_child(col_der)
	columna_derecha = col_der

	etiqueta_arma_principal = _agregar_seccion(col_der, "PrimaryWeaponSection", "3a. ARMA PRINCIPAL", 0.0)
	etiqueta_arma_secundaria = _agregar_seccion(col_der, "SecondaryWeaponSection", "3b. ARMA SECUNDARIA", 0.0)
	etiqueta_hechizos = _agregar_seccion(col_der, "SpellsSection", "4. HECHIZOS ACTIVOS", 0.0)

	var raiz_tab_vbox: VBoxContainer = marco_tab["raiz_vbox"] as VBoxContainer
	raiz_tab_vbox.add_child(UIKit.crear_divisor_ornamental_medieval())
	var pista_f1: Label = UIKit.crear_label("[Tab] Alternar vista   |   [F1] Reasignar controles   |   [Esc] Cerrar panel", 12, UIKit.COLOR_TEXTO_TENUE)
	pista_f1.name = "ControlsHintLabel"
	pista_f1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz_tab_vbox.add_child(pista_f1)

	actualizar_contenido()


func _agregar_seccion(padre: Container, nombre: String, titulo: String, ancho: float) -> Label:
	var panel: PanelContainer = UIKit.crear_tarjeta_medieval(nombre, UIKit.COLOR_BORDE_DORADO_SUAVE)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if ancho > 0.0:
		panel.custom_minimum_size = Vector2(ancho, 0.0)
	padre.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var cabecera: Label = UIKit.crear_label(titulo, 13, UIKit.COLOR_ORO)
	cabecera.name = "HeaderLabel"
	vbox.add_child(cabecera)

	vbox.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_BORDE_DORADO_SUAVE))

	var contenido: Label = UIKit.crear_label("", 12, UIKit.COLOR_TEXTO)
	contenido.name = "ContentLabel"
	contenido.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if ancho > 24.0:
		contenido.custom_minimum_size = Vector2(ancho - 24.0, 0.0)
	vbox.add_child(contenido)
	return contenido


# ============================================================================
# ESCENA 3D SUBVIEWPORT PARA SILUETA DEL JUGADOR
# ============================================================================

func _construir_escena_3d_silueta() -> Control:
	var contenedor: SubViewportContainer = SubViewportContainer.new()
	contenedor.name = "Character3DContainer"
	contenedor.custom_minimum_size = Vector2(260.0, 326.0)
	contenedor.stretch = true

	_subviewport = SubViewport.new()
	_subviewport.name = "Character3DViewport"
	_subviewport.process_mode = Node.PROCESS_MODE_ALWAYS
	_subviewport.size = Vector2i(280, 360)
	_subviewport.transparent_bg = true
	_subviewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_subviewport.own_world_3d = true
	contenedor.add_child(_subviewport)

	var world: World3D = World3D.new()
	_subviewport.world_3d = world

	var cam: Camera3D = Camera3D.new()
	cam.name = "PreviewCamera"
	cam.position = Vector3(0.0, 0.92, 2.65)
	cam.fov = 48.0
	_subviewport.add_child(cam)

	var luz: DirectionalLight3D = DirectionalLight3D.new()
	luz.name = "PreviewLight"
	luz.rotation_degrees = Vector3(-25.0, 35.0, 0.0)
	luz.light_energy = 1.3
	luz.shadow_enabled = false
	luz.light_color = Color(1.0, 0.96, 0.90, 1.0)
	_subviewport.add_child(luz)

	var luz_fill: DirectionalLight3D = DirectionalLight3D.new()
	luz_fill.name = "PreviewFillLight"
	luz_fill.rotation_degrees = Vector3(15.0, -145.0, 0.0)
	luz_fill.light_energy = 0.5
	luz_fill.shadow_enabled = false
	luz_fill.light_color = Color(0.6, 0.7, 0.9, 1.0)
	_subviewport.add_child(luz_fill)

	_nodo_rotacion_3d = Node3D.new()
	_nodo_rotacion_3d.name = "RotatingRoot"
	_nodo_rotacion_3d.rotation = Vector3(0.0, PI, 0.0)
	_subviewport.add_child(_nodo_rotacion_3d)

	_malla_silueta = MeshInstance3D.new()
	_malla_silueta.name = "BodySilhouette"
	var capsule: CapsuleMesh = CapsuleMesh.new()
	capsule.radius = 0.30
	capsule.height = 1.6
	capsule.radial_segments = 12
	capsule.rings = 4
	_malla_silueta.mesh = capsule
	_malla_silueta.position = Vector3(0.0, 0.8, 0.0)
	_nodo_rotacion_3d.add_child(_malla_silueta)

	_montura_arma_3d = Node3D.new()
	_montura_arma_3d.name = "WeaponMountPrimary"
	_montura_arma_3d.position = Vector3(0.43, 0.77, -0.29)
	_montura_arma_3d.rotation_degrees = Vector3(-62.0, -10.0, 8.0)
	_montura_arma_3d.scale = Vector3.ONE * 0.74
	_nodo_rotacion_3d.add_child(_montura_arma_3d)

	_montura_secundaria_3d = Node3D.new()
	_montura_secundaria_3d.name = "WeaponMountSecondary"
	_montura_secundaria_3d.position = Vector3(-0.43, 0.75, -0.24)
	_montura_secundaria_3d.rotation_degrees = Vector3(-8.0, 52.0, -8.0)
	_montura_secundaria_3d.scale = Vector3.ONE * 0.74
	_nodo_rotacion_3d.add_child(_montura_secundaria_3d)

	viewport_silueta = _subviewport
	camara_silueta = cam
	modelo_silueta = _nodo_rotacion_3d
	anclaje_arma_silueta = _montura_arma_3d
	anclaje_secundaria_silueta = _montura_secundaria_3d

	return contenedor


func _actualizar_modelo_silueta_3d() -> void:
	if _nodo_rotacion_3d == null or _malla_silueta == null or _montura_arma_3d == null or _montura_secundaria_3d == null:
		return

	var clase_objetivo: String = GameManager.clase_actual
	if _modelo_glb_silueta == null or not is_instance_valid(_modelo_glb_silueta) or _clase_glb_silueta_cargada != clase_objetivo:
		if _modelo_glb_silueta != null and is_instance_valid(_modelo_glb_silueta):
			if _modelo_glb_silueta.get_parent() != null:
				_modelo_glb_silueta.get_parent().remove_child(_modelo_glb_silueta)
			_modelo_glb_silueta.queue_free()
			_modelo_glb_silueta = null
		_modelo_glb_silueta = PlayerBase.instanciar_modelo_glb_clase(clase_objetivo, 1.75)
		if _modelo_glb_silueta != null:
			_clase_glb_silueta_cargada = clase_objetivo
			_nodo_rotacion_3d.add_child(_modelo_glb_silueta)
		else:
			_clase_glb_silueta_cargada = ""

	var tamano_glb: Vector3 = Vector3(1.70, 1.75, 0.50)
	var es_rig_articulado: bool = false
	if _modelo_glb_silueta != null and is_instance_valid(_modelo_glb_silueta):
		_malla_silueta.visible = false
		es_rig_articulado = bool(_modelo_glb_silueta.get_meta("es_rig_articulado_heroe", false))
		var rot_brazo_der_tab: Vector3 = Vector3(0.56, -0.25, -0.72)
		var rot_brazo_izq_tab: Vector3 = Vector3(0.46, 0.28, 0.72)
		PlayerBase.aplicar_pose_brazos_modelo_glb(_modelo_glb_silueta, rot_brazo_der_tab, rot_brazo_izq_tab, 0.0, 0.0)
		var tamano_var: Variant = _modelo_glb_silueta.get_meta("aabb_normalizado_size", tamano_glb)
		if tamano_var is Vector3:
			tamano_glb = tamano_var
		if es_rig_articulado:
			_montura_arma_3d.position = PlayerBase.obtener_transform_mano_rig(_modelo_glb_silueta, true).origin
			_montura_secundaria_3d.position = PlayerBase.obtener_transform_mano_rig(_modelo_glb_silueta, false).origin
		else:
			_montura_arma_3d.position = PlayerBase.calcular_posicion_mano_modelo_glb(true, rot_brazo_der_tab, 0.0, 0.0, tamano_glb, 0.0)
			_montura_secundaria_3d.position = PlayerBase.calcular_posicion_mano_modelo_glb(false, rot_brazo_izq_tab, 0.0, 0.0, tamano_glb, 0.28)
	else:
		_malla_silueta.visible = true
		var mat_cuerpo: StandardMaterial3D = StandardMaterial3D.new()
		mat_cuerpo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		match clase_objetivo:
			"Caballero":
				mat_cuerpo.albedo_color = Color(0.24, 0.45, 0.75, 1.0)
				mat_cuerpo.metallic = 0.65
				mat_cuerpo.roughness = 0.40
			"Barbaro":
				mat_cuerpo.albedo_color = Color(0.75, 0.22, 0.18, 1.0)
				mat_cuerpo.roughness = 0.85
			"Hechicero":
				mat_cuerpo.albedo_color = Color(0.48, 0.22, 0.75, 1.0)
				mat_cuerpo.roughness = 0.60
			_:
				mat_cuerpo.albedo_color = Color(0.40, 0.45, 0.50, 1.0)
		_malla_silueta.material_override = mat_cuerpo

	# Reconstrucción de armas alineadas con las manos anatómicas
	for c: Node in _montura_arma_3d.get_children():
		c.queue_free()
	for c: Node in _montura_secundaria_3d.get_children():
		c.queue_free()

	var arma_p: WeaponData = GameManager.arma_principal_equipada
	var arma_s: WeaponData = GameManager.arma_secundaria_equipada

	if arma_p != null:
		var rot_base_p: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(arma_p.id)
		_montura_arma_3d.rotation_degrees = rot_base_p
		_montura_arma_3d.scale = Vector3.ONE * 0.64 if arma_p.id == "manos_agarre" else Vector3.ONE * 0.74
		var modelo_p: Node3D = _crear_malla_procedural_tab(arma_p.id, arma_p.nombre)
		_montura_arma_3d.add_child(modelo_p)

	if arma_s != null:
		var rot_base_s: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(arma_s.id)
		_montura_secundaria_3d.rotation_degrees = Vector3(rot_base_s.x, -rot_base_s.y, -rot_base_s.z)
		_montura_secundaria_3d.scale = Vector3.ONE * 0.70
		var modelo_s: Node3D = _crear_malla_procedural_tab(arma_s.id, arma_s.nombre)
		_montura_secundaria_3d.add_child(modelo_s)
	elif arma_p != null and clase_objetivo == "Caballero" and (arma_p.usa_escudo or arma_p.id in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]) and arma_p.id != "claymore":
		_montura_secundaria_3d.rotation_degrees = Vector3(-8.0, 52.0, -8.0)
		_montura_secundaria_3d.scale = Vector3.ONE * 0.74
		if _modelo_glb_silueta != null and is_instance_valid(_modelo_glb_silueta) and not es_rig_articulado:
			_montura_secundaria_3d.position = PlayerBase.calcular_posicion_mano_modelo_glb(false, Vector3(0.46, 0.28, 0.72), 0.0, 0.0, tamano_glb, 0.48)
		var id_esc: String = "escudo_madera" if arma_p.id == "escudo_madera" else ("escudo_magico" if arma_p.id == "escudo_magico" else "espada_escudo_inicial")
		_montura_secundaria_3d.add_child(LowPolyModelFactory.construir_escudo_detallado(id_esc))
	elif arma_p != null and arma_p.id in ["dos_hachas", "manos_agarre"]:
		var rot_base_dual: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(arma_p.id)
		_montura_secundaria_3d.rotation_degrees = Vector3(rot_base_dual.x, -rot_base_dual.y, -rot_base_dual.z)
		_montura_secundaria_3d.scale = Vector3.ONE * (0.64 if arma_p.id == "manos_agarre" else 0.72)
		if _modelo_glb_silueta != null and is_instance_valid(_modelo_glb_silueta) and not es_rig_articulado:
			_montura_secundaria_3d.position = PlayerBase.calcular_posicion_mano_modelo_glb(false, Vector3(0.46, 0.28, 0.72), 0.0, 0.0, tamano_glb, 0.28 if arma_p.id == "manos_agarre" else 0.0)
		var id_izq_dual: String = "dos_hachas_izq" if arma_p.id == "dos_hachas" else "manos_agarre_izq"
		_montura_secundaria_3d.add_child(_crear_malla_procedural_tab(id_izq_dual, arma_p.nombre))


func _crear_malla_procedural_tab(id_arma: String, nombre_arma: String) -> Node3D:
	var clave: String = (id_arma + "_" + nombre_arma).to_lower()
	if clave.contains("escudo") and not clave.contains("espada"):
		return LowPolyModelFactory.construir_escudo_detallado(id_arma)
	return LowPolyModelFactory.construir_arma_detallada(id_arma, nombre_arma)


func _proc_box(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tam
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	padre.add_child(mi)


func _proc_cylinder(padre: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:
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


func _proc_sphere(padre: Node3D, r: float, pos: Vector3, mat: Material) -> void:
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


# ============================================================================
# GENERACIÓN DE TEXTOS EN TIEMPO REAL CON ÍCONOS COMPACTOS
# ============================================================================

func _construir_texto_personaje() -> String:
	var xp_req: int = CombatDatabase.calcular_xp_requerida_nivel(GameManager.nivel_actual)
	var mult_xp: float = CombatDatabase.obtener_multiplicador_xp(GameManager.dificultad_actual)
	var lineas: Array[String] = [
		"Clase: %s (Nv. %d)" % [UIKit.nombre_clase(GameManager.clase_actual), GameManager.nivel_actual],
		"XP: %d / %d (Total: %d)" % [GameManager.xp_actual, xp_req, GameManager.xp_total_acumulada],
		"Mapa: %s" % UIKit.nombre_mapa(GameManager.mapa_actual),
		"Dificultad: %s (x%s)" % [UIKit.nombre_dificultad(GameManager.dificultad_actual), str(mult_xp)],
	]
	return "\n".join(lineas)


func _construir_texto_estadisticas() -> String:
	var stats: Dictionary = GameManager.estadisticas_jugador
	var es_barbaro: bool = GameManager.clase_actual == "Barbaro"
	var stats_clase: Dictionary = CombatDatabase.obtener_stats_clase(GameManager.clase_actual)

	var def_base: float = float(stats_clase.get("defensa", 0.25))
	var def_pct: int = roundi(def_base * 100.0)
	var vidas_disp: int = int(stats.get("vidas_extra_disponibles", 0))
	var vidas_usadas: int = int(stats.get("vidas_extra_usadas", 0))
	var tiempo_str: String = GameManager.formatear_tiempo(int(GameManager.tiempo_partida_segundos))
	var regen_val: float = float(stats.get("regen_salud_seg", stats_clase.get("regen_salud", 1.5)))

	var recurso_val: int = roundi(float(stats_clase.get("max_recurso_especial", 100.0))) if es_barbaro else roundi(float(stats.get("mana_max", 100.0)))
	var recurso_nom: String = "Rabia" if es_barbaro else "Maná"

	var cargas_dash_totales: int = int(stats_clase.get("cargas_dash", 2)) + int(stats.get("cargas_dash_extra", 0))
	var saltos_aire_totales: int = int(stats.get("saltos_aire_extra", 0))

	var lineas: Array[String] = [
		"[♥]  Salud máx: %d HP" % roundi(float(stats.get("vida_max", 100.0))),
		"[✚]  Regen. Salud: %.1f HP/s" % regen_val,
		"[⚡]  Energía máx: %d EP" % roundi(float(stats.get("energia_max", 100.0))),
		"[✦]  %s máx: %d" % [recurso_nom, recurso_val],
		"[⚔]  Multiplicador Daño: x%.2f" % float(stats.get("multiplicador_dano", 1.0)),
		"[🛡]  Mitigación Defensa: %d%%%s" % [def_pct, " (+30% Berserker)" if es_barbaro else ""],
		"[💨]  Cargas de Dash: %d" % cargas_dash_totales,
		"[🪶]  Saltos en el aire: +%d" % saltos_aire_totales,
		"[🔥]  Combo Máximo: x%d" % GameManager.combo_maximo,
		"[✚]  Vidas Extra: %d / %d" % [vidas_disp, vidas_usadas],
		"[⏱]  Ronda %d/10  |  %s" % [GameManager.ronda_actual, tiempo_str],
	]
	return "\n".join(lineas)


func _construir_texto_arma(titulo: String, arma: WeaponData, mult_dano: float) -> String:
	if titulo.contains("SECUNDARIA") and (GameManager.clase_actual == "Hechicero" or GameManager.arma_secundaria_equipada == null):
		return "%s: Arma Única Arcana\n(El Hechicero canaliza su magia en una sola arma)" % titulo

	if arma == null:
		return "%s: Sin equipar" % titulo

	var dano_total: float = arma.obtener_dano_actual() * mult_dano
	var cadencia: float = arma.obtener_velocidad_actual()
	var v_veneno: int = int(arma.efectos_elementales.get("veneno", 0))
	var v_elec: int = int(arma.efectos_elementales.get("electricidad", 0))
	var v_fuego: int = int(arma.efectos_elementales.get("fuego", 0))
	var v_sangre: int = int(arma.efectos_elementales.get("sangrado", 0))

	var lineas: Array[String] = [
		"%s: %s (Nv.%d)" % [titulo, arma.nombre, arma.nivel],
		"⚔ Daño: %.1f  |  Cadencia: %.2f/s" % [dano_total, cadencia],
		"Efectos Elementales:",
		"  [🧪 Veneno: %d]  [⚡ Elec: %d]" % [v_veneno, v_elec],
		"  [🔥 Fuego: %d]   [🩸 Sangrado: %d]" % [v_fuego, v_sangre],
	]
	if arma.usa_escudo:
		lineas.append("🛡 Bloqueo: %d%% mitigación" % roundi(arma.mitigacion_bloqueo * 100.0))
	return "\n".join(lineas)


func _construir_texto_hechizos() -> String:
	if GameManager.clase_actual == "Barbaro":
		return "El Bárbaro no usa hechizos.\nPulsa [E] con Rabia llena para activar Berserker."
	if GameManager.hechizos_obtenidos.is_empty():
		return "Sin hechizos aprendidos.\nReclama el Altar en Rondas 2, 5 y 8."

	var stats_clase: Dictionary = CombatDatabase.obtener_stats_clase(GameManager.clase_actual)
	var descuento: float = float(stats_clase.get("descuento_mana_hechizos", 0.0))
	var lineas: Array[String] = []
	for i: int in range(GameManager.hechizos_obtenidos.size()):
		var hechizo: SpellData = CombatDatabase.obtener_hechizo(GameManager.hechizos_obtenidos[i])
		var costo: float = hechizo.calcular_costo_mana_efectivo(descuento)
		lineas.append("[%d] %s  (%.0f MP | CD %.1fs)" % [i + 1, hechizo.nombre, costo, hechizo.cooldown])
	return "\n".join(lineas)
