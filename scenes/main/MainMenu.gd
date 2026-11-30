class_name MainMenu
extends Control
## Menú principal retro dark-fantasy (Fase 9):
## Vista 1 (Pantalla de Inicio con fondo personalizable + 4 botones centrales biselados + Salir),
## Vista 2 (Ventana Modal de Selección de Nivel: Mapa + Dificultad),
## Vista 3 (Ventana Modal de Selección de Personaje: Caballero, Bárbaro, Hechicero + Iniciar Incursión)
## y Ventana Modal de Ajustes.

const CLASES_JUGABLES: Array[String] = ["Caballero", "Barbaro", "Hechicero"]
const MAPAS_JUGABLES: Array[String] = ["Bosque", "Montanas", "Volcan"]
const DIFICULTADES_JUGABLES: Array[String] = ["Facil", "Medio", "Extremo"]
const TAMANO_VISTA_PREVIA: Vector2 = Vector2(175.0, 115.0)

const RUTA_FONDO_MENU_PNG: String = "res://assets/ui/menu_background.png"
const RUTA_FONDO_MENU_JPG: String = "res://assets/ui/menu_background.jpg"
const RUTAS_IMAGENES_MAPAS: Dictionary = {
	"Bosque": "res://assets/ui/map_forest.png",
	"Montanas": "res://assets/ui/map_mountain.png",
	"Volcan": "res://assets/ui/map_volcano.png",
}
const RUTAS_IMAGENES_CLASES: Dictionary = {
	"Caballero": "res://assets/ui/char_knight.png",
	"Barbaro": "res://assets/ui/char_barbarian.png",
	"Hechicero": "res://assets/ui/char_sorcerer.png",
}

const ESTILOS_CLASE: Dictionary = {
	"Caballero": "Estilo: Equilibrado / Defensivo",
	"Barbaro": "Estilo: Agresivo / Cuerpo a Cuerpo",
	"Hechicero": "Estilo: Magia a Distancia / Control",
}

const DESCRIPCIONES_CLASE: Dictionary = {
	"Caballero": "Guerrero versátil equipado con espada y escudo. Domina el bloqueo, el parry perfecto y el combate táctico.",
	"Barbaro": "Combatiente feroz que acumula Rabia al golpear para desatar el Modo Berserker y golpes cargados devastadores.",
	"Hechicero": "Maestro arcano que canaliza maná y grimorios elementales para destruir oleadas a distancia con explosiones mágicas.",
}

const PALETA_HERALDICA_CLASE: Dictionary = {
	"Caballero": {
		"color": Color(0.36, 0.66, 0.96, 1.0),
		"rol": "GUARDIÁN · ESCUDO Y PARRY",
		"resumen": "Espada + Escudo / Arco · Bloqueo 90% · Regen 1.5 HP/s",
		"arma_inicial": "espada_escudo_inicial",
		"usa_escudo": true,
	},
	"Barbaro": {
		"color": Color(0.95, 0.34, 0.20, 1.0),
		"rol": "BERSERKER · FURIA MELEE",
		"resumen": "Hacha doble / Tomahawk · Modo Berserker · Sin hechizos",
		"arma_inicial": "hacha_doble_filo",
		"usa_escudo": false,
	},
	"Hechicero": {
		"color": Color(0.62, 0.42, 1.0, 1.0),
		"rol": "ARCANO · HECHIZOS Y ÁREA",
		"resumen": "Arma única · 3 hechizos iniciales · -30% costo de Maná",
		"arma_inicial": "baston_magico",
		"usa_escudo": false,
	},
}

var clase_seleccionada: String = "Caballero"
var mapa_seleccionado: String = "Bosque"
var dificultad_seleccionada: String = "Facil"
var campo_semilla_partida: LineEdit = null
var semilla_personalizada_actual: int = 0

const POSES_INSPECTOR: Array[String] = ["Reposo", "Correr", "Ataque", "Bloqueo", "Deslizamiento", "Victoria"]
const POSES_INSPECTOR_ENEMIGOS: Array[String] = ["Reposo", "Caminar", "Ataque / Parry", "Aturdido", "Campeón"]
const POSES_INSPECTOR_DRAGON: Array[String] = ["Reposo", "Caminar", "Ataque / Parry", "Aturdido", "Campeón", "Vuelo", "Tierra"]
const BIOMAS_FILTRO_INSPECTOR: Array[String] = ["Todos", "Bosque", "Montanas", "Volcan"]
const PRESETS_ILUMINACION_INSPECTOR: Array[String] = ["Estudio", "Antorcha cálida", "Noche lunar"]

const RESUMENES_MAPA: Dictionary = {
	"Bosque": "Claros ancestrales y ruinas élficas\nJefe R10: Dragón",
	"Montanas": "Cumbres heladas y minas enanas\nJefe R10: Golem de hielo",
	"Volcan": "Caldera de magma y plataformas frágiles\nJefe R10: Serpiente esquelética",
}

const CATALOGO_INSPECTOR_ENEMIGOS: Array[Dictionary] = [
	{"clave": "gnomos", "id": "gnomos", "rol": "melee", "bioma": "Bosque", "etiqueta": "Gnomo (Bosque)", "zoom_default": 2.4},
	{"clave": "goblins_melee", "id": "goblins", "rol": "melee", "bioma": "Bosque", "etiqueta": "Goblin melee (Bosque)", "zoom_default": 2.6},
	{"clave": "goblins_tirador", "id": "goblins", "rol": "tirador", "bioma": "Bosque", "etiqueta": "Goblin tirador (Bosque)", "zoom_default": 2.7},
	{"clave": "goblins_ingeniero", "id": "goblins", "rol": "ingeniero", "bioma": "Bosque", "etiqueta": "Goblin ingeniero (Bosque)", "zoom_default": 2.7},
	{"clave": "arboles_vivientes", "id": "arboles_vivientes", "rol": "melee", "bioma": "Bosque", "etiqueta": "Árbol viviente (Bosque)", "zoom_default": 4.2},
	{"clave": "brujo", "id": "brujo", "rol": "apoyo", "bioma": "Bosque", "etiqueta": "Brujo / Bruja (Bosque)", "zoom_default": 2.9},
	{"clave": "dragon", "id": "dragon", "rol": "jefe", "bioma": "Bosque", "etiqueta": "Dragón — Jefe (Bosque)", "zoom_default": 6.4},
	{"clave": "golemitas_hielo", "id": "golemitas_hielo", "rol": "melee", "bioma": "Montanas", "etiqueta": "Golemita de hielo (Montañas)", "zoom_default": 2.4},
	{"clave": "enanos_melee", "id": "enanos", "rol": "melee", "bioma": "Montanas", "etiqueta": "Enano guerrero (Montañas)", "zoom_default": 2.7},
	{"clave": "enanos_ballestero", "id": "enanos", "rol": "tirador", "bioma": "Montanas", "etiqueta": "Enano ballestero (Montañas)", "zoom_default": 2.7},
	{"clave": "enanos_ingeniero", "id": "enanos", "rol": "ingeniero", "bioma": "Montanas", "etiqueta": "Enano ingeniero (Montañas)", "zoom_default": 2.7},
	{"clave": "wendigo", "id": "wendigo", "rol": "apoyo", "bioma": "Montanas", "etiqueta": "Wendigo (Montañas)", "zoom_default": 3.0},
	{"clave": "yeti", "id": "yeti", "rol": "pesado", "bioma": "Montanas", "etiqueta": "Yeti (Montañas)", "zoom_default": 4.2},
	{"clave": "golem_hielo", "id": "golem_hielo", "rol": "jefe", "bioma": "Montanas", "etiqueta": "Golem de hielo — Jefe (Montañas)", "zoom_default": 5.4},
	{"clave": "cangrejo_magma", "id": "cangrejo_magma", "rol": "melee", "bioma": "Volcan", "etiqueta": "Cangrejo de magma (Volcán)", "zoom_default": 2.7},
	{"clave": "esqueletos_melee", "id": "esqueletos_reanimados", "rol": "melee", "bioma": "Volcan", "etiqueta": "Esqueleto guerrero (Volcán)", "zoom_default": 2.8},
	{"clave": "esqueletos_tirador", "id": "esqueletos_reanimados", "rol": "tirador", "bioma": "Volcan", "etiqueta": "Esqueleto tirador (Volcán)", "zoom_default": 2.8},
	{"clave": "esqueletos_ingeniero", "id": "esqueletos_reanimados", "rol": "ingeniero", "bioma": "Volcan", "etiqueta": "Esqueleto ingeniero (Volcán)", "zoom_default": 2.8},
	{"clave": "wyrm_magma", "id": "wyrm_magma", "rol": "pesado", "bioma": "Volcan", "etiqueta": "Wyrm de magma (Volcán)", "zoom_default": 4.4},
	{"clave": "the_reaper", "id": "the_reaper", "rol": "apoyo", "bioma": "Volcan", "etiqueta": "The Reaper (Volcán)", "zoom_default": 3.2},
	{"clave": "serpiente_esqueletica_gigante", "id": "serpiente_esqueletica_gigante", "rol": "jefe", "bioma": "Volcan", "etiqueta": "Serpiente esquelética — Jefe (Volcán)", "zoom_default": 5.8},
]

var contenedor_pantalla_inicio: Control = null
var textura_fondo_menu: TextureRect = null
var panel_nueva_partida: Control = null
var panel_seleccion_personaje: Control = null
var panel_configuracion: Control = null
var panel_inspector_personajes: Control = null

var boton_nueva_partida: Button = null
var boton_continuar: Button = null
var boton_museo: Button = null
var boton_inspector_personajes: Button = null
var boton_configuracion: Button = null
var boton_salir: Button = null
var boton_ir_seleccion_personaje: Button = null
var boton_volver_inicio_desde_nivel: Button = null
var boton_volver_nivel_desde_personaje: Button = null
var boton_iniciar_incursion: Button = null

var _inspector_viewport_container: SubViewportContainer = null
var _inspector_subviewport: SubViewport = null
var _material_filtro_inspector: ShaderMaterial = null
var _inspector_badge_filtro_label: Label = null
var _inspector_camera_rig: Node3D = null
var _inspector_camera: Camera3D = null
var _inspector_model_pivot: Node3D = null
var _inspector_modelo_glb: Node3D = null
var _inspector_enemigo_instancia: EnemyBase = null
var _inspector_weapon_right: Node3D = null
var _inspector_weapon_left: Node3D = null
var _inspector_luz_clave: DirectionalLight3D = null
var _inspector_luz_relleno: OmniLight3D = null
var _inspector_luz_contraluz: OmniLight3D = null
var _inspector_environment: Environment = null
var _inspector_sky_mat: ProceduralSkyMaterial = null
var _inspector_botones_clase: Dictionary = {}
var _inspector_weapon_selector: OptionButton = null
var _inspector_pose_selector: OptionButton = null
var _inspector_boton_turntable: Button = null
var _inspector_boton_iluminacion: Button = null
var _inspector_etiqueta_ficha: Label = null
var _inspector_etiqueta_arma: Label = null
var _inspector_titulo_ficha_label: Label = null
var _inspector_titulo_arma_label: Label = null

var _inspector_btn_modo_heroes: Button = null
var _inspector_btn_modo_enemigos: Button = null
var _inspector_contenedor_controles_heroes: VBoxContainer = null
var _inspector_contenedor_controles_enemigos: VBoxContainer = null
var _inspector_botones_bioma: Dictionary = {}
var _inspector_enemy_selector: OptionButton = null
var _inspector_enemy_pose_selector: OptionButton = null

var _inspector_modo_actual: String = "heroes"
var _inspector_bioma_enemigo_actual: String = "Todos"
var _inspector_enemigo_clave_actual: String = "gnomos"
var _inspector_pose_enemigo_actual: String = "Reposo"
var _inspector_enemigos_filtrados: Array[Dictionary] = []
var _inspector_poses_enemigo_activas: Array[String] = POSES_INSPECTOR_ENEMIGOS.duplicate()
var _inspector_zoom_default_actual: float = 2.65
var _inspector_target_y_default_actual: float = 0.95

var _inspector_clase_actual: String = "Caballero"
var _inspector_arma_id_actual: String = "espada_escudo_inicial"
var _inspector_pose_actual: String = "Reposo"
var _inspector_armas_clase_ids: Array[String] = []
var _inspector_yaw: float = 0.0
var _inspector_pitch: float = 0.0
var _inspector_target_y: float = 0.95
var _inspector_zoom: float = 2.65
var _inspector_giro_automatico: bool = true
var _inspector_preset_luz_idx: int = 0
var _inspector_tiempo_pose: float = 0.0
var _inspector_arrastrando_rotar: bool = false
var _inspector_arrastrando_encuadre: bool = false

var etiqueta_resumen_continuar: Label = null
var etiqueta_stats_clase: Label = null
var etiqueta_info_dificultad: Label = null
var botones_clase: Dictionary = {}
var tarjetas_clase: Dictionary = {}
var _hero_card_viewports: Dictionary = {}
var _hero_card_pivots: Dictionary = {}
var _hero_card_status_badges: Dictionary = {}
var _hero_card_headers: Dictionary = {}
var botones_mapa: Dictionary = {}
var tarjetas_mapa: Dictionary = {}
var botones_dificultad: Dictionary = {}
var referencias_ajustes: Dictionary = {}

var _grupo_clase: ButtonGroup = ButtonGroup.new()
var _grupo_mapa: ButtonGroup = ButtonGroup.new()
var _grupo_dificultad: ButtonGroup = ButtonGroup.new()

const SECUENCIA_KONAMI_FLECHAS: Array[int] = [
	KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A
]
const SECUENCIA_KONAMI_WASD: Array[int] = [
	KEY_W, KEY_W, KEY_S, KEY_S, KEY_A, KEY_D, KEY_A, KEY_D, KEY_B, KEY_A
]
var _progreso_konami_flechas: int = 0
var _progreso_konami_wasd: int = 0
var etiqueta_estado_debug_menu: Label = null


func _ready() -> void:
	if not is_in_group(&"ui_main_menu_inspector"):
		add_to_group(&"ui_main_menu_inspector")
	get_tree().paused = false
	UIKit.aplicar_modo_raton(Input.MOUSE_MODE_VISIBLE)
	SaveManager.cargar_datos()

	_construir_interfaz()
	seleccionar_clase("Caballero")
	seleccionar_mapa("Bosque")
	refrescar_continuar_partida()
	mostrar_pantalla_inicio()
	AudioManager.reproducir_musica("bgm_menu")


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo:
			var tecla: int = ev_key.keycode if ev_key.keycode != 0 else ev_key.physical_keycode
			procesar_tecla_konami(tecla)


func procesar_tecla_konami(tecla: int) -> bool:
	if _progreso_konami_flechas < SECUENCIA_KONAMI_FLECHAS.size() and tecla == SECUENCIA_KONAMI_FLECHAS[_progreso_konami_flechas]:
		_progreso_konami_flechas += 1
	else:
		_progreso_konami_flechas = 1 if tecla == KEY_UP else 0

	if _progreso_konami_wasd < SECUENCIA_KONAMI_WASD.size() and tecla == SECUENCIA_KONAMI_WASD[_progreso_konami_wasd]:
		_progreso_konami_wasd += 1
	else:
		_progreso_konami_wasd = 1 if tecla == KEY_W else 0

	if _progreso_konami_flechas >= 10 or _progreso_konami_wasd >= 10:
		_progreso_konami_flechas = 0
		_progreso_konami_wasd = 0
		GameManager.activar_modo_debug(true)
		AudioManager.reproducir_sfx("sfx_altar_reward")
		if etiqueta_estado_debug_menu != null:
			etiqueta_estado_debug_menu.text = "★ MODO DEBUG ACTIVADO (VIDA INFINITA + PANEL [F3] EN PARTIDA) ★"
			etiqueta_estado_debug_menu.visible = true
		return true
	return false


func _process(delta: float) -> void:
	if panel_seleccion_personaje != null and panel_seleccion_personaje.visible:
		if _hero_card_pivots.has(clase_seleccionada):
			var piv_card: Node3D = _hero_card_pivots[clase_seleccionada] as Node3D
			if piv_card != null and is_instance_valid(piv_card):
				piv_card.rotation.y = wrapf(piv_card.rotation.y + 0.55 * delta, -PI, PI)

	if panel_inspector_personajes == null or not panel_inspector_personajes.visible:
		return
	if _inspector_giro_automatico and not _inspector_arrastrando_rotar:
		_inspector_yaw = wrapf(_inspector_yaw + 0.45 * delta, -PI, PI)
		_actualizar_camara_inspector()
	_actualizar_pose_inspector(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var tecla: int = event.keycode if event.keycode != 0 else event.physical_keycode
		if tecla == KEY_F4:
			GameManager.activar_modo_debug(not GameManager.modo_debug_activo)
			AudioManager.reproducir_sfx("sfx_altar_reward")
			if etiqueta_estado_debug_menu != null:
				etiqueta_estado_debug_menu.text = "★ MODO DEBUG ACTIVADO [F4] (VIDA INFINITA + PANEL [F4/F3] EN PARTIDA) ★"
				etiqueta_estado_debug_menu.visible = GameManager.modo_debug_activo
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return
		if tecla == KEY_R and panel_inspector_personajes != null and panel_inspector_personajes.visible:
			restablecer_vista_inspector()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("ui_cancel"):
		if panel_inspector_personajes != null and panel_inspector_personajes.visible:
			cerrar_inspector_personajes()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		elif panel_seleccion_personaje != null and panel_seleccion_personaje.visible:
			mostrar_ventana_seleccion_nivel()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		elif (panel_nueva_partida != null and panel_nueva_partida.visible) or (panel_configuracion != null and panel_configuracion.visible):
			mostrar_pantalla_inicio()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()


# ============================================================================
# CARGA DE IMÁGENES PERSONALIZABLES CON FALLBACK PROCEDURAL
# ============================================================================

func _cargar_textura_ui_con_fallback(ruta_primaria: String, ruta_alternativa: String = "") -> Texture2D:
	var rutas_a_probar: Array[String] = [ruta_primaria]
	if not ruta_alternativa.is_empty():
		rutas_a_probar.append(ruta_alternativa)

	# 1. Comprobar archivo externo junto al ejecutable o en assets/ui externo
	var dir_exe: String = OS.get_executable_path().get_base_dir()
	for ruta: String in rutas_a_probar:
		if ruta.is_empty():
			continue
		var nombre_archivo: String = ruta.get_file()
		var candidatos_externos: Array[String] = [
			dir_exe.path_join(nombre_archivo),
			dir_exe.path_join("assets/ui").path_join(nombre_archivo),
			ProjectSettings.globalize_path(ruta),
		]
		for ruta_ext: String in candidatos_externos:
			if FileAccess.file_exists(ruta_ext):
				var img: Image = Image.load_from_file(ruta_ext)
				if img != null and not img.is_empty():
					return ImageTexture.create_from_image(img)

	# 2. Comprobar recursos importados en res://
	for ruta: String in rutas_a_probar:
		if not ruta.is_empty() and ResourceLoader.exists(ruta):
			var recurso: Resource = load(ruta)
			if recurso is Texture2D:
				return recurso as Texture2D

	return null


func _generar_textura_fondo_procedural() -> Texture2D:
	## Genera un lienzo pixel-art panorámico (320x180) con los 3 biomas (Volcán, Bosque, Montañas nevadas)
	## cuando aún no se ha colocado res://assets/ui/menu_background.png.
	var ancho: int = 320
	var alto: int = 180
	var img: Image = Image.create(ancho, alto, false, Image.FORMAT_RGBA8)

	for y: int in range(alto):
		var t_cielo: float = clampf(float(y) / 95.0, 0.0, 1.0)
		for x: int in range(ancho):
			var color_px: Color
			if x < 106:
				# Cielo volcánico izquierdo
				color_px = Color(0.24, 0.08, 0.09, 1.0).lerp(Color(0.58, 0.22, 0.10, 1.0), t_cielo)
			elif x < 214:
				# Cielo bosque central
				color_px = Color(0.22, 0.44, 0.68, 1.0).lerp(Color(0.55, 0.76, 0.90, 1.0), t_cielo)
			else:
				# Cielo invernal derecho
				color_px = Color(0.30, 0.46, 0.68, 1.0).lerp(Color(0.74, 0.86, 0.96, 1.0), t_cielo)
			img.set_pixel(x, y, color_px)

	# Siluetas de volcán (izquierda), colinas y pinos (centro), picos nevados (derecha)
	for x: int in range(ancho):
		var altura_terreno: int = 115
		if x < 106:
			var dist_crater: int = absi(x - 52)
			altura_terreno = maxi(46, 52 + int(float(dist_crater) * 1.15))
		elif x < 214:
			altura_terreno = 104 + int(sin(float(x) * 0.08) * 8.0)
		else:
			var dist_pico: int = absi(x - 268)
			altura_terreno = maxi(44, 48 + int(float(dist_pico) * 1.10))

		for y: int in range(altura_terreno, alto):
			var col_suelo: Color
			if x < 106:
				if y < altura_terreno + 6 and absi(x - 52) < 12:
					col_suelo = Color(1.0, 0.46, 0.08, 1.0)
				elif y > 148 and ((x + y) % 11 < 3):
					col_suelo = Color(0.92, 0.32, 0.06, 1.0)
				else:
					col_suelo = Color(0.18, 0.13, 0.13, 1.0)
			elif x < 214:
				col_suelo = Color(0.18, 0.42, 0.20, 1.0) if y < 142 else Color(0.13, 0.31, 0.15, 1.0)
			else:
				col_suelo = Color(0.92, 0.96, 1.0, 1.0) if y < altura_terreno + 22 or y > 140 else Color(0.45, 0.52, 0.62, 1.0)
			img.set_pixel(x, y, col_suelo)

	return ImageTexture.create_from_image(img)


# ============================================================================
# API PÚBLICA Y NAVEGACIÓN ENTRE LAS 3 VISTAS
# ============================================================================

func _establecer_viewports_hero_cards_activos(activos: bool) -> void:
	var modo_upd: SubViewport.UpdateMode = SubViewport.UPDATE_ALWAYS if activos else SubViewport.UPDATE_DISABLED
	for clave_vp: Variant in _hero_card_viewports.keys():
		var vp_card: SubViewport = _hero_card_viewports[clave_vp] as SubViewport
		if vp_card != null and is_instance_valid(vp_card):
			vp_card.render_target_update_mode = modo_upd


func mostrar_pantalla_inicio() -> void:
	if contenedor_pantalla_inicio != null:
		contenedor_pantalla_inicio.visible = true
	if panel_nueva_partida != null:
		panel_nueva_partida.visible = false
	if panel_seleccion_personaje != null:
		panel_seleccion_personaje.visible = false
	if panel_configuracion != null:
		panel_configuracion.visible = false
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = false
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_establecer_viewports_hero_cards_activos(false)
	sincronizar_filtro_visual_inspector()


func sincronizar_filtro_visual_inspector() -> void:
	var modo_filtro: int = UIKit.obtener_indice_filtro_visual()
	if _inspector_viewport_container != null and is_instance_valid(_inspector_viewport_container):
		_inspector_viewport_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if modo_filtro <= 0:
			_inspector_viewport_container.material = null
		else:
			if _material_filtro_inspector == null:
				_material_filtro_inspector = UIKit.crear_material_filtro_visual_viewport(modo_filtro)
			else:
				_material_filtro_inspector.set_shader_parameter("filter_mode", modo_filtro)
			_inspector_viewport_container.material = _material_filtro_inspector

	if _inspector_badge_filtro_label != null and is_instance_valid(_inspector_badge_filtro_label):
		var nombre_modo: String = UIKit.MODOS_FILTRO_VISUAL[clampi(modo_filtro, 0, UIKit.MODOS_FILTRO_VISUAL.size() - 1)]
		_inspector_badge_filtro_label.text = "Filtro: %s" % nombre_modo
		_inspector_badge_filtro_label.add_theme_color_override("font_color", UIKit.COLOR_ORO if modo_filtro > 0 else UIKit.COLOR_TEXTO_TENUE)


func mostrar_ventana_seleccion_nivel() -> void:
	if panel_nueva_partida != null:
		panel_nueva_partida.visible = true
	if panel_seleccion_personaje != null:
		panel_seleccion_personaje.visible = false
	if panel_configuracion != null:
		panel_configuracion.visible = false
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = false
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_establecer_viewports_hero_cards_activos(false)
	_actualizar_resaltado_tarjetas()


func mostrar_ventana_seleccion_personaje() -> void:
	if panel_nueva_partida != null:
		panel_nueva_partida.visible = false
	if panel_seleccion_personaje != null:
		panel_seleccion_personaje.visible = true
	if panel_configuracion != null:
		panel_configuracion.visible = false
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = false
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_establecer_viewports_hero_cards_activos(true)
	_actualizar_resaltado_clases()


func mostrar_seccion_nueva_partida() -> void:
	mostrar_ventana_seleccion_nivel()


func mostrar_seccion_configuracion() -> void:
	if panel_nueva_partida != null:
		panel_nueva_partida.visible = false
	if panel_seleccion_personaje != null:
		panel_seleccion_personaje.visible = false
	if panel_configuracion != null:
		panel_configuracion.visible = true
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = false
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_establecer_viewports_hero_cards_activos(false)


func abrir_inspector_personajes() -> void:
	if contenedor_pantalla_inicio != null:
		contenedor_pantalla_inicio.visible = false
	if panel_nueva_partida != null:
		panel_nueva_partida.visible = false
	if panel_seleccion_personaje != null:
		panel_seleccion_personaje.visible = false
	if panel_configuracion != null:
		panel_configuracion.visible = false
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = true
	_establecer_viewports_hero_cards_activos(false)
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if _inspector_modo_actual == "enemigos":
		if _inspector_enemigo_instancia == null or not is_instance_valid(_inspector_enemigo_instancia):
			seleccionar_enemigo_inspector(_inspector_enemigo_clave_actual)
	elif _inspector_modelo_glb == null or not is_instance_valid(_inspector_modelo_glb):
		seleccionar_clase_inspector(_inspector_clase_actual)
	_actualizar_camara_inspector()
	_actualizar_pose_inspector(0.0)
	sincronizar_filtro_visual_inspector()


func cerrar_inspector_personajes() -> void:
	_inspector_arrastrando_rotar = false
	_inspector_arrastrando_encuadre = false
	if panel_inspector_personajes != null:
		panel_inspector_personajes.visible = false
	if _inspector_subviewport != null:
		_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	mostrar_pantalla_inicio()


func seleccionar_clase(clase: String) -> void:
	if not CLASES_JUGABLES.has(clase):
		return
	clase_seleccionada = clase
	if botones_clase.has(clase):
		var boton: Button = botones_clase[clase]
		boton.button_pressed = true
	if etiqueta_stats_clase != null:
		etiqueta_stats_clase.text = _construir_texto_clase(clase)
	_actualizar_resaltado_clases()


func seleccionar_mapa(mapa: String) -> void:
	## Al elegir un mapa se preselecciona su dificultad predeterminada (el jugador puede cambiarla después).
	if not MAPAS_JUGABLES.has(mapa):
		return
	mapa_seleccionado = mapa
	if botones_mapa.has(mapa):
		var boton: Button = botones_mapa[mapa]
		boton.button_pressed = true
	seleccionar_dificultad(str(UIKit.DIFICULTAD_POR_MAPA.get(mapa, "Facil")))
	_actualizar_resaltado_tarjetas()


func seleccionar_dificultad(dificultad: String) -> void:
	if not DIFICULTADES_JUGABLES.has(dificultad):
		return
	dificultad_seleccionada = dificultad
	if botones_dificultad.has(dificultad):
		var boton: Button = botones_dificultad[dificultad]
		boton.button_pressed = true
	if etiqueta_info_dificultad != null:
		etiqueta_info_dificultad.text = "Seleccionado: %s en %s" % [UIKit.nombre_dificultad(dificultad), UIKit.nombre_mapa(mapa_seleccionado)]


func obtener_seleccion() -> Dictionary:
	return {
		"clase": clase_seleccionada,
		"mapa": mapa_seleccionado,
		"dificultad": dificultad_seleccionada,
	}


func elegir_personaje_e_iniciar(clase: String) -> void:
	seleccionar_clase(clase)
	iniciar_nueva_partida()


func iniciar_nueva_partida() -> void:
	semilla_personalizada_actual = GameManager.convertir_texto_a_semilla(campo_semilla_partida.text) if campo_semilla_partida != null else 0
	iniciar_incursion()


func iniciar_incursion() -> void:
	_establecer_viewports_hero_cards_activos(false)
	if semilla_personalizada_actual == 0 and campo_semilla_partida != null:
		semilla_personalizada_actual = GameManager.convertir_texto_a_semilla(campo_semilla_partida.text)
	GameManager.iniciar_nueva_incursion(clase_seleccionada, mapa_seleccionado, dificultad_seleccionada, semilla_personalizada_actual)
	_cambiar_a_mapa(GameManager.mapa_actual)


func continuar_partida() -> void:
	if not SaveManager.hay_partida_activa():
		return
	var datos_guardados: Variant = SaveManager.obtener_partida_activa()
	if not (datos_guardados is Dictionary):
		return
	var datos: Dictionary = datos_guardados
	GameManager.restaurar_incursion_guardada(datos)
	_cambiar_a_mapa(GameManager.mapa_actual)


func abrir_museo() -> void:
	get_tree().change_scene_to_file(UIKit.RUTA_MUSEO)


func salir_del_juego() -> void:
	get_tree().quit()


func refrescar_continuar_partida() -> void:
	var hay_partida: bool = SaveManager.hay_partida_activa()
	if boton_continuar != null:
		boton_continuar.disabled = not hay_partida
	if etiqueta_resumen_continuar == null:
		return

	if not hay_partida:
		etiqueta_resumen_continuar.text = "No hay partida activa guardada."
		return

	var datos_raw: Variant = SaveManager.obtener_partida_activa()
	if not (datos_raw is Dictionary):
		etiqueta_resumen_continuar.text = "No hay partida activa guardada."
		if boton_continuar != null:
			boton_continuar.disabled = true
		return

	var datos: Dictionary = datos_raw
	var personaje_raw: Variant = datos.get("personaje", {})
	var clase: String = str(datos.get("clase", "Caballero"))
	if personaje_raw is Dictionary:
		var personaje: Dictionary = personaje_raw
		clase = str(personaje.get("clase", clase))

	var segundos_guardados: int = int(roundf(float(datos.get("tiempo_exacto_float", datos.get("duracion_segundos", 0.0)))))
	var texto_tiempo: String = GameManager.formatear_tiempo(segundos_guardados)
	var resumen: String = "Partida activa: %s | %s | Ronda %d/10 | Tiempo %s (%s)" % [
		UIKit.nombre_clase(clase),
		UIKit.nombre_mapa(str(datos.get("mapa", "Bosque"))),
		int(datos.get("ronda_alcanzada", 1)),
		texto_tiempo,
		UIKit.nombre_dificultad(str(datos.get("dificultad", "Facil"))),
	]
	etiqueta_resumen_continuar.text = resumen
	if boton_continuar != null:
		boton_continuar.tooltip_text = resumen


func _cambiar_a_mapa(mapa: String) -> void:
	var ruta: String = str(UIKit.RUTAS_MAPAS.get(mapa, UIKit.RUTAS_MAPAS["Bosque"]))
	get_tree().change_scene_to_file(ruta)


# ============================================================================
# CONSTRUCCIÓN DE LA INTERFAZ (3 VISTAS: INICIO, NIVEL, PERSONAJE)
# ============================================================================

func _construir_interfaz() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	# 1. Fondo completo con textura personalizable o fallback procedural de los 3 biomas
	textura_fondo_menu = TextureRect.new()
	textura_fondo_menu.name = "MenuBackgroundTexture"
	textura_fondo_menu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	textura_fondo_menu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	textura_fondo_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textura_fondo_menu.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex_fondo: Texture2D = _cargar_textura_ui_con_fallback(RUTA_FONDO_MENU_PNG, RUTA_FONDO_MENU_JPG)
	if tex_fondo == null:
		tex_fondo = _generar_textura_fondo_procedural()
	textura_fondo_menu.texture = tex_fondo
	add_child(textura_fondo_menu)
	textura_fondo_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Marco ornamental perimetral de hierro y oro
	var marco_hierro: Control = _crear_marco_ornamental_hierro_oro("MainPerimeterFrame")
	add_child(marco_hierro)
	marco_hierro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 2. Vista 1: Pantalla de Inicio
	contenedor_pantalla_inicio = _construir_vista_inicio()
	add_child(contenedor_pantalla_inicio)
	contenedor_pantalla_inicio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 3. Vista 2: Ventana Modal de Selección de Nivel
	panel_nueva_partida = _construir_modal_seleccion_nivel()
	add_child(panel_nueva_partida)
	panel_nueva_partida.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_nueva_partida.visible = false

	# 4. Vista 3: Ventana Modal de Selección de Personaje
	panel_seleccion_personaje = _construir_modal_seleccion_personaje()
	add_child(panel_seleccion_personaje)
	panel_seleccion_personaje.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_seleccion_personaje.visible = false

	# 5. Ventana Modal de Ajustes
	panel_configuracion = _construir_modal_configuracion()
	add_child(panel_configuracion)
	panel_configuracion.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_configuracion.visible = false

	# 6. Ventana Modal de Inspector Interactivo de Personajes 3D (Fase 12)
	panel_inspector_personajes = _construir_modal_inspector_personajes()
	add_child(panel_inspector_personajes)
	panel_inspector_personajes.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_inspector_personajes.visible = false


func _crear_marco_ornamental_hierro_oro(nombre: String) -> Control:
	var marco: Control = Control.new()
	marco.name = nombre
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var col_hierro: Color = Color(0.14, 0.15, 0.17, 0.96)
	var col_oro: Color = Color(0.90, 0.72, 0.26, 1.0)

	var b_top: ColorRect = ColorRect.new()
	b_top.color = col_hierro
	b_top.anchor_right = 1.0
	b_top.offset_bottom = 10.0
	b_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(b_top)

	var b_bot: ColorRect = ColorRect.new()
	b_bot.color = col_hierro
	b_bot.anchor_top = 1.0
	b_bot.anchor_right = 1.0
	b_bot.anchor_bottom = 1.0
	b_bot.offset_top = -10.0
	b_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(b_bot)

	var b_left: ColorRect = ColorRect.new()
	b_left.color = col_hierro
	b_left.anchor_bottom = 1.0
	b_left.offset_right = 10.0
	b_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(b_left)

	var b_right: ColorRect = ColorRect.new()
	b_right.color = col_hierro
	b_right.anchor_left = 1.0
	b_right.anchor_right = 1.0
	b_right.anchor_bottom = 1.0
	b_right.offset_left = -10.0
	b_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(b_right)

	# Filete interior dorado
	var f_top: ColorRect = ColorRect.new()
	f_top.color = col_oro
	f_top.anchor_right = 1.0
	f_top.offset_left = 10.0
	f_top.offset_top = 10.0
	f_top.offset_right = -10.0
	f_top.offset_bottom = 12.0
	f_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(f_top)

	var f_bot: ColorRect = ColorRect.new()
	f_bot.color = col_oro
	f_bot.anchor_top = 1.0
	f_bot.anchor_right = 1.0
	f_bot.anchor_bottom = 1.0
	f_bot.offset_left = 10.0
	f_bot.offset_top = -12.0
	f_bot.offset_right = -10.0
	f_bot.offset_bottom = -10.0
	f_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(f_bot)

	return marco


func _crear_boton_placa_hierro(texto: String, tamano_fuente: int = 24, minimo: Vector2 = Vector2(360.0, 62.0)) -> Button:
	var boton: Button = Button.new()
	boton.text = texto
	boton.custom_minimum_size = minimo
	boton.focus_mode = Control.FOCUS_NONE
	boton.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var col_placa: Color = Color(0.16, 0.17, 0.19, 0.96)
	var col_placa_hover: Color = Color(0.23, 0.24, 0.28, 0.98)
	var col_placa_press: Color = Color(0.28, 0.22, 0.12, 0.98)
	var col_acero: Color = Color(0.56, 0.58, 0.64, 1.0)
	var col_oro: Color = Color(0.98, 0.80, 0.32, 1.0)

	boton.add_theme_font_size_override("font_size", tamano_fuente)
	boton.add_theme_stylebox_override("normal", UIKit.crear_stylebox(col_placa, col_acero, 3, 10, 4))
	boton.add_theme_stylebox_override("hover", UIKit.crear_stylebox(col_placa_hover, col_oro, 3, 10, 4))
	boton.add_theme_stylebox_override("pressed", UIKit.crear_stylebox(col_placa_press, col_oro, 4, 10, 4))
	boton.add_theme_stylebox_override("hover_pressed", UIKit.crear_stylebox(col_placa_press.lightened(0.08), col_oro, 4, 10, 4))
	boton.add_theme_stylebox_override("disabled", UIKit.crear_stylebox(Color(0.10, 0.10, 0.12, 0.88), Color(0.28, 0.28, 0.32, 1.0), 2, 10, 4))

	boton.add_theme_color_override("font_color", col_oro)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.55, 1.0))
	boton.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.65, 1.0))
	boton.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.95, 0.65, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.48, 0.85))
	boton.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.03, 1.0))
	boton.add_theme_constant_override("outline_size", 4)

	# Adornos dorados en las 4 esquinas interiores
	for pos_esquina: Vector2 in [Vector2(5.0, 5.0), Vector2(-11.0, 5.0), Vector2(5.0, -11.0), Vector2(-11.0, -11.0)]:
		var esq: ColorRect = ColorRect.new()
		esq.color = col_oro
		esq.size = Vector2(6.0, 6.0)
		esq.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if pos_esquina.x < 0.0:
			esq.anchor_left = 1.0
			esq.anchor_right = 1.0
		if pos_esquina.y < 0.0:
			esq.anchor_top = 1.0
			esq.anchor_bottom = 1.0
		esq.position = pos_esquina
		boton.add_child(esq)

	return boton


func _construir_vista_inicio() -> Control:
	var raiz: Control = Control.new()
	raiz.name = "MainScreenContainer"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var margen: MarginContainer = MarginContainer.new()
	margen.name = "StartScreenMargin"
	margen.add_theme_constant_override("margin_left", 24)
	margen.add_theme_constant_override("margin_right", 24)
	margen.add_theme_constant_override("margin_top", 10)
	margen.add_theme_constant_override("margin_bottom", 10)
	raiz.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var columna: VBoxContainer = VBoxContainer.new()
	columna.name = "StartScreenColumn"
	columna.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.add_theme_constant_override("separation", 6)
	margen.add_child(columna)

	# Encabezado heráldico enmarcado compacto (cabe holgadamente en 1280x720 y 1152x648)
	var placa_titulo: PanelContainer = UIKit.crear_tarjeta_medieval("TitlePlaqueCard", UIKit.COLOR_BORDE_DORADO_SUAVE)
	placa_titulo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	placa_titulo.custom_minimum_size = Vector2(490.0, 0.0)
	var est_titulo: StyleBoxFlat = UIKit.crear_stylebox(Color(0.05, 0.04, 0.07, 0.86), UIKit.COLOR_BORDE_DORADO_SUAVE, 2, 8, 6)
	est_titulo.border_width_top = 3
	est_titulo.shadow_size = 10
	placa_titulo.add_theme_stylebox_override("panel", est_titulo)
	columna.add_child(placa_titulo)

	var vbox_titulo: VBoxContainer = VBoxContainer.new()
	vbox_titulo.name = "TitlePlaqueVBox"
	vbox_titulo.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_titulo.add_theme_constant_override("separation", 2)
	placa_titulo.add_child(vbox_titulo)

	var insignia_heraldica: PanelContainer = UIKit.crear_insignia_texto("⚔ CRÓNICA DE INCURSIONES ⚔", UIKit.COLOR_BRONCE_ORLA, 10)
	insignia_heraldica.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox_titulo.add_child(insignia_heraldica)

	var titulo: Label = UIKit.crear_label("MIDIVAL", 46, Color(0.98, 0.82, 0.34, 1.0))
	titulo.name = "TitleLabel"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_outline_color", Color(0.10, 0.06, 0.02, 1.0))
	titulo.add_theme_constant_override("outline_size", 8)
	titulo.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	titulo.add_theme_constant_override("shadow_offset_x", 2)
	titulo.add_theme_constant_override("shadow_offset_y", 4)
	vbox_titulo.add_child(titulo)

	vbox_titulo.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_ORO))

	var subtitulo: Label = UIKit.crear_label("Acción roguelike medieval · 10 rondas por bioma", 12, UIKit.COLOR_TEXTO)
	subtitulo.name = "SubtitleLabel"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox_titulo.add_child(subtitulo)

	etiqueta_estado_debug_menu = UIKit.crear_label(
		"★ MODO DEBUG ACTIVADO (VIDA INFINITA + PANEL [F3/F4] EN PARTIDA) ★",
		12,
		Color(1.0, 0.88, 0.25, 1.0)
	)
	etiqueta_estado_debug_menu.name = "DebugStatusBannerLabel"
	etiqueta_estado_debug_menu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_estado_debug_menu.add_theme_color_override("font_outline_color", Color(0.10, 0.06, 0.02, 1.0))
	etiqueta_estado_debug_menu.add_theme_constant_override("outline_size", 4)
	etiqueta_estado_debug_menu.visible = GameManager.modo_debug_activo
	columna.add_child(etiqueta_estado_debug_menu)

	# Tablero de comandos forjado compacto
	var tarjeta_comandos: PanelContainer = UIKit.crear_tarjeta_medieval("MainMenuCommandCard", UIKit.COLOR_BORDE_DORADO_SUAVE)
	tarjeta_comandos.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tarjeta_comandos.custom_minimum_size = Vector2(384.0, 0.0)
	var est_cmd: StyleBoxFlat = UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_BORDE_DORADO_SUAVE, 2, 10, 6)
	est_cmd.border_width_top = 3
	est_cmd.shadow_size = 12
	tarjeta_comandos.add_theme_stylebox_override("panel", est_cmd)
	columna.add_child(tarjeta_comandos)

	var caja_botones: VBoxContainer = VBoxContainer.new()
	caja_botones.name = "CenterButtonsColumn"
	caja_botones.add_theme_constant_override("separation", 6)
	tarjeta_comandos.add_child(caja_botones)

	boton_continuar = UIKit.crear_boton("CONTINUAR PARTIDA", 16, Vector2(352.0, 36.0))
	boton_continuar.name = "ContinueButton"
	UIKit.estilizar_boton_primario(boton_continuar, 16)
	boton_continuar.pressed.connect(continuar_partida)
	caja_botones.add_child(boton_continuar)

	etiqueta_resumen_continuar = UIKit.crear_label("", 11, Color(0.90, 0.86, 0.74, 0.95))
	etiqueta_resumen_continuar.name = "ContinueSummaryLabel"
	etiqueta_resumen_continuar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_resumen_continuar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_resumen_continuar.custom_minimum_size = Vector2(348.0, 0.0)
	caja_botones.add_child(etiqueta_resumen_continuar)

	boton_nueva_partida = UIKit.crear_boton("NUEVA PARTIDA", 17, Vector2(352.0, 38.0))
	boton_nueva_partida.name = "NewGameButton"
	UIKit.estilizar_boton_primario(boton_nueva_partida, 17)
	boton_nueva_partida.pressed.connect(mostrar_ventana_seleccion_nivel)
	caja_botones.add_child(boton_nueva_partida)

	caja_botones.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_BORDE_DORADO_SUAVE))

	boton_inspector_personajes = _crear_boton_placa_hierro("Inspeccionar personajes", 15, Vector2(352.0, 35.0))
	boton_inspector_personajes.name = "CharactersInspectorButton"
	boton_inspector_personajes.pressed.connect(abrir_inspector_personajes)
	caja_botones.add_child(boton_inspector_personajes)

	boton_museo = _crear_boton_placa_hierro("Museo de partidas", 15, Vector2(352.0, 35.0))
	boton_museo.name = "MuseumButton"
	boton_museo.pressed.connect(abrir_museo)
	caja_botones.add_child(boton_museo)

	boton_configuracion = _crear_boton_placa_hierro("Configuración", 15, Vector2(352.0, 35.0))
	boton_configuracion.name = "SettingsButton"
	boton_configuracion.pressed.connect(mostrar_seccion_configuracion)
	caja_botones.add_child(boton_configuracion)

	caja_botones.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_BORDE_DORADO_SUAVE))

	boton_salir = UIKit.crear_boton("SALIR", 15, Vector2(210.0, 34.0))
	boton_salir.name = "QuitButton"
	UIKit.estilizar_boton_peligro(boton_salir, 15)
	boton_salir.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton_salir.pressed.connect(salir_del_juego)
	caja_botones.add_child(boton_salir)

	var pie_version: Label = UIKit.crear_label("MIDival · OpenGL 3.3 Low-Poly Edition", 11, UIKit.COLOR_TEXTO_TENUE)
	pie_version.name = "VersionFooterLabel"
	pie_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(pie_version)

	return raiz


# ============================================================================
# VISTA 2: VENTANA MODAL DE SELECCIÓN DE NIVEL
# ============================================================================

func _construir_modal_seleccion_nivel() -> Control:
	var overlay: Control = Control.new()
	overlay.name = "LevelSelectModal"
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var velo: ColorRect = ColorRect.new()
	velo.name = "ModalDimmer"
	velo.color = Color(0.02, 0.01, 0.04, 0.68)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "LevelModalCenter"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_nivel: Dictionary = UIKit.crear_marco_ventana_medieval("LevelSelectWindow", "SELECCIÓN DE NIVEL", Vector2(980.0, 620.0), true)
	var ventana: PanelContainer = marco_nivel["panel"] as PanelContainer
	centro.add_child(ventana)

	var vbox: VBoxContainer = marco_nivel["content_vbox"] as VBoxContainer
	vbox.name = "LevelSelectVBox"
	vbox.add_theme_constant_override("separation", 6)

	# 1. Elige el mapa
	var sub_mapa: Label = UIKit.crear_label("1. ELIGE EL BIOMA", 13, UIKit.COLOR_ORO)
	sub_mapa.name = "ChooseMapSubtitle"
	vbox.add_child(sub_mapa)

	var fila_mapas: HBoxContainer = HBoxContainer.new()
	fila_mapas.name = "MapCardsRow"
	fila_mapas.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_mapas.add_theme_constant_override("separation", 12)
	vbox.add_child(fila_mapas)
	for mapa: String in MAPAS_JUGABLES:
		fila_mapas.add_child(_crear_tarjeta_mapa(mapa))

	vbox.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_BORDE_DORADO_SUAVE))

	# 2. Dificultad
	var sub_dif: Label = UIKit.crear_label("2. DIFICULTAD Y MULTIPLICADOR DE XP", 13, UIKit.COLOR_ORO)
	sub_dif.name = "ChooseDifficultySubtitle"
	vbox.add_child(sub_dif)

	var fila_dificultad: HBoxContainer = HBoxContainer.new()
	fila_dificultad.name = "DifficultyRow"
	fila_dificultad.add_theme_constant_override("separation", 10)
	vbox.add_child(fila_dificultad)
	for dificultad: String in DIFICULTADES_JUGABLES:
		var boton_dif: Button = UIKit.crear_boton(_construir_texto_dificultad(dificultad), 13, Vector2(0.0, 42.0))
		boton_dif.name = "Difficulty_%s_Button" % dificultad
		boton_dif.toggle_mode = true
		boton_dif.button_group = _grupo_dificultad
		boton_dif.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		boton_dif.pressed.connect(seleccionar_dificultad.bind(dificultad))
		fila_dificultad.add_child(boton_dif)
		botones_dificultad[dificultad] = boton_dif

	etiqueta_info_dificultad = UIKit.crear_label("", 12, UIKit.COLOR_TEXTO)
	etiqueta_info_dificultad.name = "DifficultyInfoLabel"
	etiqueta_info_dificultad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(etiqueta_info_dificultad)

	# 3. Semilla del mapa (Opcional)
	var tarjeta_semilla: PanelContainer = UIKit.crear_tarjeta_medieval("SeedCardPanel", UIKit.COLOR_BORDE_DORADO_SUAVE)
	vbox.add_child(tarjeta_semilla)

	var fila_semilla: HBoxContainer = HBoxContainer.new()
	fila_semilla.name = "SeedRow"
	fila_semilla.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_semilla.add_theme_constant_override("separation", 10)
	tarjeta_semilla.add_child(fila_semilla)

	var sub_semilla: Label = UIKit.crear_label("3. SEMILLA DEL MAPA:", 12, UIKit.COLOR_ORO)
	sub_semilla.name = "ChooseSeedSubtitle"
	fila_semilla.add_child(sub_semilla)

	campo_semilla_partida = LineEdit.new()
	campo_semilla_partida.name = "SeedInputLineEdit"
	campo_semilla_partida.placeholder_text = "Semilla (vacío = aleatoria)"
	campo_semilla_partida.custom_minimum_size = Vector2(240.0, 32.0)
	campo_semilla_partida.alignment = HORIZONTAL_ALIGNMENT_CENTER
	campo_semilla_partida.add_theme_stylebox_override("normal", UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_BORDE_DORADO_SUAVE, 2, 6, 4))
	campo_semilla_partida.add_theme_color_override("font_color", UIKit.COLOR_TEXTO)
	fila_semilla.add_child(campo_semilla_partida)

	var boton_semilla_azar: Button = UIKit.crear_boton("🎲 Aleatoria", 13, Vector2(130.0, 32.0))
	boton_semilla_azar.name = "RandomSeedButton"
	boton_semilla_azar.pressed.connect(func() -> void:
		randomize()
		var s_rand: int = maxi(1, abs(int(Time.get_ticks_usec()) ^ randi()))
		campo_semilla_partida.text = str(s_rand)
	)
	fila_semilla.add_child(boton_semilla_azar)

	# Pie fijo inferior en raiz_vbox para que los botones de acción nunca salgan de pantalla
	var raiz_nivel_vbox: VBoxContainer = marco_nivel["raiz_vbox"] as VBoxContainer
	var fila_pie: HBoxContainer = HBoxContainer.new()
	fila_pie.name = "LevelModalFooter"
	fila_pie.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_pie.add_theme_constant_override("separation", 20)
	raiz_nivel_vbox.add_child(fila_pie)

	boton_volver_inicio_desde_nivel = UIKit.crear_boton("VOLVER", 15, Vector2(190.0, 38.0))
	boton_volver_inicio_desde_nivel.name = "BackToStartButton"
	boton_volver_inicio_desde_nivel.pressed.connect(mostrar_pantalla_inicio)
	fila_pie.add_child(boton_volver_inicio_desde_nivel)

	boton_ir_seleccion_personaje = UIKit.crear_boton("SIGUIENTE: ELEGIR HÉROE", 16, Vector2(310.0, 38.0))
	boton_ir_seleccion_personaje.name = "ProceedToCharacterSelectButton"
	UIKit.estilizar_boton_primario(boton_ir_seleccion_personaje, 16)
	boton_ir_seleccion_personaje.pressed.connect(mostrar_ventana_seleccion_personaje)
	fila_pie.add_child(boton_ir_seleccion_personaje)

	return overlay


func _crear_tarjeta_mapa(mapa: String) -> Control:
	var tarjeta: PanelContainer = UIKit.crear_tarjeta_medieval("MapCard_%s" % mapa, UIKit.COLOR_BORDE_DORADO_SUAVE)
	tarjeta.custom_minimum_size = Vector2(260.0, 226.0)
	tarjeta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tarjetas_mapa[mapa] = tarjeta

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	tarjeta.add_child(vbox)

	vbox.add_child(_crear_vista_previa(mapa))

	var nombre: Label = UIKit.crear_label(UIKit.nombre_mapa(mapa).to_upper(), 14, UIKit.COLOR_ORO)
	nombre.name = "MapNameLabel"
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(nombre)

	var sugerida: String = str(UIKit.DIFICULTAD_POR_MAPA.get(mapa, "Facil"))
	var mult_xp_sug: float = CombatDatabase.obtener_multiplicador_xp(sugerida)
	var col_badge: Color = UIKit.COLOR_EXITO if sugerida == "Facil" else (UIKit.COLOR_ORO if sugerida == "Medio" else UIKit.COLOR_PELIGRO)
	var badge_xp: PanelContainer = UIKit.crear_insignia_texto("%s · %sx XP" % [UIKit.nombre_dificultad(sugerida), _formatear_multiplicador(mult_xp_sug)], col_badge, 10)
	badge_xp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(badge_xp)

	var info: Label = UIKit.crear_label(str(RESUMENES_MAPA.get(mapa, "Dificultad por defecto: %s" % UIKit.nombre_dificultad(sugerida))), 11, UIKit.COLOR_TEXTO)
	info.name = "MapDefaultDifficultyLabel"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(info)

	var boton: Button = UIKit.crear_boton("SELECCIONAR", 13, Vector2(0.0, 30.0))
	boton.name = "MapSelect_%s_Button" % mapa
	boton.toggle_mode = true
	boton.button_group = _grupo_mapa
	boton.pressed.connect(seleccionar_mapa.bind(mapa))
	vbox.add_child(boton)
	botones_mapa[mapa] = boton

	return tarjeta


# ============================================================================
# VISTA 3: VENTANA MODAL DE SELECCIÓN DE PERSONAJE (CARDS CON RETRATO 3D VIVO)
# ============================================================================

func _construir_modal_seleccion_personaje() -> Control:
	var overlay: Control = Control.new()
	overlay.name = "CharacterSelectModal"
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var velo: ColorRect = ColorRect.new()
	velo.name = "CharacterModalDimmer"
	velo.color = Color(0.02, 0.01, 0.04, 0.68)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "CharacterModalCenter"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_char: Dictionary = UIKit.crear_marco_ventana_medieval("CharacterSelectWindow", "SELECCIÓN DE PERSONAJE", Vector2(1060.0, 640.0), true)
	var ventana: PanelContainer = marco_char["panel"] as PanelContainer
	centro.add_child(ventana)

	var vbox: VBoxContainer = marco_char["content_vbox"] as VBoxContainer
	vbox.name = "CharacterSelectVBox"
	vbox.add_theme_constant_override("separation", 6)

	var fila_clases: HBoxContainer = HBoxContainer.new()
	fila_clases.name = "CharacterColumnsRow"
	fila_clases.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_clases.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_clases.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila_clases.add_theme_constant_override("separation", 12)
	vbox.add_child(fila_clases)

	botones_clase.clear()
	tarjetas_clase.clear()
	_hero_card_viewports.clear()
	_hero_card_pivots.clear()
	_hero_card_status_badges.clear()
	_hero_card_headers.clear()
	for clase: String in CLASES_JUGABLES:
		fila_clases.add_child(_crear_columna_personaje(clase))

	# Pie fijo inferior con Volver e Iniciar Incursión siempre accesibles
	var raiz_char_vbox: VBoxContainer = marco_char["raiz_vbox"] as VBoxContainer
	var fila_pie: HBoxContainer = HBoxContainer.new()
	fila_pie.name = "CharacterModalFooter"
	fila_pie.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_pie.add_theme_constant_override("separation", 20)
	raiz_char_vbox.add_child(fila_pie)

	boton_volver_nivel_desde_personaje = UIKit.crear_boton("VOLVER", 15, Vector2(180.0, 38.0))
	boton_volver_nivel_desde_personaje.name = "BackToLevelSelectButton"
	boton_volver_nivel_desde_personaje.pressed.connect(mostrar_ventana_seleccion_nivel)
	fila_pie.add_child(boton_volver_nivel_desde_personaje)

	boton_iniciar_incursion = UIKit.crear_boton("INICIAR INCURSIÓN", 17, Vector2(320.0, 40.0))
	boton_iniciar_incursion.name = "StartRunButton"
	UIKit.estilizar_boton_primario(boton_iniciar_incursion, 17)
	boton_iniciar_incursion.pressed.connect(iniciar_nueva_partida)
	fila_pie.add_child(boton_iniciar_incursion)

	return overlay


func _agregar_barra_stat_clase(padre: Container, etiqueta: String, valor_norm: float, texto_valor: String, color_barra: Color) -> void:
	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(fila)

	var lbl_nom: Label = UIKit.crear_label(etiqueta, 11, UIKit.COLOR_TEXTO_TENUE)
	lbl_nom.custom_minimum_size = Vector2(60.0, 0.0)
	fila.add_child(lbl_nom)

	var barra: ProgressBar = UIKit.crear_barra(color_barra, Vector2(96.0, 10.0))
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.value = clampf(valor_norm * 100.0, 8.0, 100.0)
	fila.add_child(barra)

	var lbl_val: Label = UIKit.crear_label(texto_valor, 11, UIKit.COLOR_TEXTO)
	lbl_val.custom_minimum_size = Vector2(46.0, 0.0)
	lbl_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fila.add_child(lbl_val)


func _crear_retrato_3d_card_heroe(clase: String, datos_heraldica: Dictionary) -> Control:
	var color_acento: Color = datos_heraldica.get("color", UIKit.COLOR_ORO) as Color
	var arma_inicial_id: String = str(datos_heraldica.get("arma_inicial", "espada_escudo_inicial"))
	var usa_escudo: bool = bool(datos_heraldica.get("usa_escudo", false))

	var marco: PanelContainer = PanelContainer.new()
	marco.name = "HeroCardPortraitFrame"
	marco.custom_minimum_size = Vector2(260.0, 136.0)
	marco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var est_marco: StyleBoxFlat = UIKit.crear_stylebox(Color(0.04, 0.04, 0.07, 1.0), color_acento, 2, 2, 4)
	marco.add_theme_stylebox_override("panel", est_marco)

	var svc: SubViewportContainer = SubViewportContainer.new()
	svc.name = "HeroCardViewportContainer_%s" % clase
	svc.custom_minimum_size = Vector2(256.0, 132.0)
	svc.stretch = true
	svc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(svc)

	var vp: SubViewport = SubViewport.new()
	vp.name = "HeroCardViewport_%s" % clase
	vp.own_world_3d = true
	vp.world_3d = World3D.new()
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.transparent_bg = false
	vp.size = Vector2i(256, 132)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	svc.add_child(vp)
	_hero_card_viewports[clase] = vp

	var mundo: Node3D = Node3D.new()
	mundo.name = "HeroCardWorld3D"
	vp.add_child(mundo)

	var env_node: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(color_acento.r * 0.14, color_acento.g * 0.14, color_acento.b * 0.18, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.70, 0.78, 1.0)
	env.ambient_light_energy = 0.75
	env_node.environment = env
	mundo.add_child(env_node)

	var luz_clave: DirectionalLight3D = DirectionalLight3D.new()
	luz_clave.shadow_enabled = false
	luz_clave.light_energy = 1.15
	luz_clave.light_color = Color(1.0, 0.96, 0.88, 1.0)
	luz_clave.rotation_degrees = Vector3(-32.0, 28.0, 0.0)
	mundo.add_child(luz_clave)

	var luz_rim: OmniLight3D = OmniLight3D.new()
	luz_rim.shadow_enabled = false
	luz_rim.light_color = color_acento.lightened(0.20)
	luz_rim.light_energy = 1.5
	luz_rim.omni_range = 6.0
	luz_rim.position = Vector3(-1.35, 1.55, -1.25)
	mundo.add_child(luz_rim)

	var pivote_heroe: Node3D = Node3D.new()
	pivote_heroe.name = "HeroCardPivot"
	pivote_heroe.rotation_degrees = Vector3(0.0, 162.0, 0.0)
	mundo.add_child(pivote_heroe)
	_hero_card_pivots[clase] = pivote_heroe

	var rig: Node3D = LowPolyModelFactory.construir_rig_heroe(clase, 1.72)
	rig.name = "HeroCardRig_%s" % clase
	pivote_heroe.add_child(rig)
	LowPolyModelFactory.aplicar_pose_rig_heroe(rig, {
		"breathe_phase": 0.4,
		"es_dos_manos": arma_inicial_id == "hacha_doble_filo",
	})

	var xform_r: Transform3D = LowPolyModelFactory.obtener_transform_mano_rig(rig, true)
	var arma_r: Node3D = LowPolyModelFactory.construir_arma_detallada(arma_inicial_id)
	arma_r.name = "HeroCardWeaponR"
	arma_r.position = xform_r.origin
	arma_r.rotation_degrees = Vector3(-68.0, -14.0, 10.0)
	arma_r.scale = Vector3.ONE * 0.78
	pivote_heroe.add_child(arma_r)

	if usa_escudo:
		var xform_l: Transform3D = LowPolyModelFactory.obtener_transform_mano_rig(rig, false)
		var escudo_l: Node3D = LowPolyModelFactory.construir_escudo_detallado("escudo_inicial")
		escudo_l.name = "HeroCardShieldL"
		escudo_l.position = xform_l.origin
		escudo_l.rotation_degrees = Vector3(-8.0, 42.0, -8.0)
		escudo_l.scale = Vector3.ONE * 0.78
		pivote_heroe.add_child(escudo_l)

	var cam: Camera3D = Camera3D.new()
	cam.name = "HeroCardCamera"
	cam.fov = 38.0
	mundo.add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 1.15, 2.45), Vector3(0.0, 1.00, 0.0), Vector3.UP)

	return marco


func _crear_columna_personaje(clase: String) -> Control:
	var datos_heraldica: Dictionary = PALETA_HERALDICA_CLASE.get(clase, PALETA_HERALDICA_CLASE["Caballero"]) as Dictionary
	var color_acento: Color = datos_heraldica.get("color", UIKit.COLOR_ORO) as Color
	var texto_rol: String = str(datos_heraldica.get("rol", ESTILOS_CLASE.get(clase, "")))
	var texto_resumen: String = str(datos_heraldica.get("resumen", ""))

	var tarjeta_clase: PanelContainer = UIKit.crear_tarjeta_medieval("HeroClassCard_%s" % clase, color_acento)
	tarjeta_clase.custom_minimum_size = Vector2(298.0, 0.0)
	tarjeta_clase.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tarjeta_clase.mouse_filter = Control.MOUSE_FILTER_STOP
	tarjeta_clase.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tarjetas_clase[clase] = tarjeta_clase

	tarjeta_clase.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				seleccionar_clase(clase)
				if mb.double_click:
					iniciar_nueva_partida()
	)

	var columna: VBoxContainer = VBoxContainer.new()
	columna.name = "HeroCardVBox"
	columna.add_theme_constant_override("separation", 6)
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tarjeta_clase.add_child(columna)

	# 1. Cabecera heráldica
	var header_card: PanelContainer = PanelContainer.new()
	header_card.name = "HeroCardHeader"
	header_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var est_hdr: StyleBoxFlat = UIKit.crear_stylebox(
		Color(color_acento.r * 0.22, color_acento.g * 0.22, color_acento.b * 0.28, 0.94),
		color_acento,
		2,
		6,
		4
	)
	est_hdr.border_width_top = 3
	header_card.add_theme_stylebox_override("panel", est_hdr)
	columna.add_child(header_card)
	_hero_card_headers[clase] = header_card

	var hdr_vbox: VBoxContainer = VBoxContainer.new()
	hdr_vbox.add_theme_constant_override("separation", 1)
	hdr_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_card.add_child(hdr_vbox)

	var lbl_estado_badge: Label = UIKit.crear_label(texto_rol, 10, color_acento.lightened(0.32))
	lbl_estado_badge.name = "HeroCardRoleBadge"
	lbl_estado_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr_vbox.add_child(lbl_estado_badge)
	_hero_card_status_badges[clase] = lbl_estado_badge

	var lbl_nombre: Label = UIKit.crear_label(UIKit.nombre_clase(clase).to_upper(), 18, UIKit.COLOR_ORO)
	lbl_nombre.name = "CharacterNameLabel"
	lbl_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr_vbox.add_child(lbl_nombre)

	# 2. Retrato 3D en vivo enmarcado (LowPolyModelFactory + arma inicial)
	columna.add_child(_crear_retrato_3d_card_heroe(clase, datos_heraldica))

	# 3. Franja de arquetipo y equipamiento inicial
	var badge_loadout: PanelContainer = UIKit.crear_tarjeta_medieval("HeroCardLoadoutBadge", color_acento.darkened(0.15))
	badge_loadout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var est_loadout: StyleBoxFlat = UIKit.crear_stylebox(Color(0.05, 0.05, 0.08, 0.96), color_acento, 1, 5, 4)
	badge_loadout.add_theme_stylebox_override("panel", est_loadout)
	columna.add_child(badge_loadout)

	var lbl_loadout: Label = UIKit.crear_label(texto_resumen, 10, UIKit.COLOR_TEXTO)
	lbl_loadout.name = "HeroCardLoadoutLabel"
	lbl_loadout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_loadout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	badge_loadout.add_child(lbl_loadout)

	# 4. Grilla de 4 barras de estadísticas desde CombatDatabase
	var stats_c: Dictionary = CombatDatabase.obtener_stats_clase(clase)
	var caja_barras: VBoxContainer = VBoxContainer.new()
	caja_barras.name = "HeroCardStatsBox"
	caja_barras.add_theme_constant_override("separation", 3)
	caja_barras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_child(caja_barras)

	var vida_c: float = float(stats_c.get("vida", 100.0))
	var vel_c: float = float(stats_c.get("velocidad", 5.0))
	var dano_c: float = float(stats_c.get("mult_ataque", 1.0))
	var def_c: float = float(stats_c.get("defensa", 0.25))
	_agregar_barra_stat_clase(caja_barras, "Vida", vida_c / 150.0, "%d HP" % roundi(vida_c), Color(0.86, 0.24, 0.24, 1.0))
	_agregar_barra_stat_clase(caja_barras, "Velocidad", vel_c / 7.0, "%.1f" % vel_c, Color(0.28, 0.80, 0.46, 1.0))
	_agregar_barra_stat_clase(caja_barras, "Daño", dano_c / 1.5, "%sx" % _formatear_multiplicador(dano_c), Color(0.96, 0.66, 0.20, 1.0))
	_agregar_barra_stat_clase(caja_barras, "Defensa", def_c / 0.35, "%d%%" % roundi(def_c * 100.0), color_acento)

	# 5. Descripción breve
	var lbl_desc: Label = UIKit.crear_label(str(DESCRIPCIONES_CLASE.get(clase, "")), 11, UIKit.COLOR_TEXTO_TENUE)
	lbl_desc.name = "HeroCardDescLabel"
	lbl_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(lbl_desc)

	# 6. Pie interactivo de selección
	var boton: Button = UIKit.crear_boton("Elegir %s" % UIKit.nombre_clase(clase), 14, Vector2(0.0, 34.0))
	boton.name = "HeroCardSelectBtn_%s" % clase
	boton.toggle_mode = true
	boton.button_group = _grupo_clase
	boton.pressed.connect(seleccionar_clase.bind(clase))
	columna.add_child(boton)
	botones_clase[clase] = boton

	return tarjeta_clase


func _crear_retrato_clase(clase: String) -> Control:
	var contenedor: Control = Control.new()
	contenedor.name = "CharacterPortrait_%s" % clase
	contenedor.custom_minimum_size = Vector2(220.0, 175.0)
	contenedor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	contenedor.clip_contents = true
	contenedor.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ruta_img: String = str(RUTAS_IMAGENES_CLASES.get(clase, ""))
	var tex_clase: Texture2D = _cargar_textura_ui_con_fallback(ruta_img)
	if tex_clase != null:
		var tex_rect: TextureRect = TextureRect.new()
		tex_rect.texture = tex_clase
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		contenedor.add_child(tex_rect)
		return contenedor

	# Retrato pixel-art procedural detallado si no hay imagen externa
	match clase:
		"Caballero":
			_agregar_rect(contenedor, 0.0, 0.0, 220.0, 175.0, Color(0.14, 0.20, 0.30, 1.0))
			# Capa azul y armadura de placas plateada
			_agregar_rect(contenedor, 62.0, 74.0, 96.0, 95.0, Color(0.18, 0.34, 0.68, 1.0))
			_agregar_rect(contenedor, 72.0, 68.0, 76.0, 85.0, Color(0.72, 0.76, 0.82, 1.0))
			# Yelmo medieval con visor y penacho dorado
			_agregar_rect(contenedor, 84.0, 26.0, 52.0, 44.0, Color(0.80, 0.84, 0.90, 1.0))
			_agregar_rect(contenedor, 92.0, 42.0, 36.0, 8.0, Color(0.12, 0.14, 0.18, 1.0))
			_agregar_rect(contenedor, 102.0, 12.0, 16.0, 16.0, Color(0.96, 0.78, 0.24, 1.0))
			# Espada y escudo
			_agregar_rect(contenedor, 42.0, 74.0, 38.0, 54.0, Color(0.88, 0.70, 0.24, 1.0))
			_agregar_rect(contenedor, 46.0, 78.0, 30.0, 46.0, Color(0.20, 0.38, 0.74, 1.0))
			_agregar_rect(contenedor, 158.0, 32.0, 10.0, 92.0, Color(0.88, 0.92, 0.96, 1.0))
			_agregar_rect(contenedor, 146.0, 96.0, 34.0, 8.0, Color(0.92, 0.74, 0.24, 1.0))
		"Barbaro":
			_agregar_rect(contenedor, 0.0, 0.0, 220.0, 175.0, Color(0.28, 0.12, 0.08, 1.0))
			# Torso musculoso y pieles
			_agregar_rect(contenedor, 68.0, 68.0, 84.0, 95.0, Color(0.78, 0.54, 0.38, 1.0))
			_agregar_rect(contenedor, 72.0, 104.0, 76.0, 55.0, Color(0.38, 0.22, 0.12, 1.0))
			# Cabeza, barba y casco con cuernos
			_agregar_rect(contenedor, 86.0, 28.0, 48.0, 42.0, Color(0.80, 0.56, 0.40, 1.0))
			_agregar_rect(contenedor, 84.0, 50.0, 52.0, 24.0, Color(0.22, 0.12, 0.08, 1.0))
			_agregar_rect(contenedor, 70.0, 18.0, 18.0, 18.0, Color(0.92, 0.88, 0.78, 1.0))
			_agregar_rect(contenedor, 132.0, 18.0, 18.0, 18.0, Color(0.92, 0.88, 0.78, 1.0))
			# Hacha de doble filo
			_agregar_rect(contenedor, 160.0, 28.0, 8.0, 118.0, Color(0.46, 0.28, 0.14, 1.0))
			_agregar_rect(contenedor, 138.0, 36.0, 52.0, 32.0, Color(0.78, 0.82, 0.86, 1.0))
		_:
			_agregar_rect(contenedor, 0.0, 0.0, 220.0, 175.0, Color(0.12, 0.08, 0.24, 1.0))
			# Túnica arcana y capucha
			_agregar_rect(contenedor, 68.0, 68.0, 84.0, 98.0, Color(0.24, 0.14, 0.44, 1.0))
			_agregar_rect(contenedor, 80.0, 22.0, 60.0, 50.0, Color(0.28, 0.16, 0.52, 1.0))
			_agregar_rect(contenedor, 92.0, 38.0, 36.0, 28.0, Color(0.10, 0.08, 0.16, 1.0))
			# Ojos brillantes y llama arcana
			_agregar_rect(contenedor, 98.0, 48.0, 8.0, 6.0, Color(0.40, 0.88, 1.0, 1.0))
			_agregar_rect(contenedor, 114.0, 48.0, 8.0, 6.0, Color(0.40, 0.88, 1.0, 1.0))
			_agregar_rect(contenedor, 44.0, 54.0, 24.0, 28.0, Color(1.0, 0.48, 0.12, 1.0))
			_agregar_rect(contenedor, 158.0, 24.0, 8.0, 122.0, Color(0.42, 0.26, 0.14, 1.0))
			_agregar_rect(contenedor, 150.0, 14.0, 24.0, 24.0, Color(0.36, 0.82, 1.0, 1.0))

	return contenedor


# ============================================================================
# VENTANA MODAL DE CONFIGURACIÓN / AJUSTES
# ============================================================================

func _construir_modal_configuracion() -> Control:
	var overlay: Control = Control.new()
	overlay.name = "SettingsModal"
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var velo: ColorRect = ColorRect.new()
	velo.name = "SettingsDimmer"
	velo.color = Color(0.02, 0.01, 0.04, 0.72)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "SettingsCenter"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco_cfg: Dictionary = UIKit.crear_marco_ventana_medieval("SettingsPanel", "CONFIGURACIÓN", Vector2(760.0, 580.0), true)
	var panel: PanelContainer = marco_cfg["panel"] as PanelContainer
	centro.add_child(panel)

	var vbox: VBoxContainer = marco_cfg["content_vbox"] as VBoxContainer
	vbox.name = "SettingsVBox"
	vbox.add_theme_constant_override("separation", 8)

	referencias_ajustes = UIKit.construir_ajustes(vbox)

	var nota: Label = UIKit.crear_label("La resolución se aplica en modo ventana. Los cambios de audio son inmediatos.", 12, UIKit.COLOR_TEXTO_TENUE)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(nota)

	var raiz_cfg_vbox: VBoxContainer = marco_cfg["raiz_vbox"] as VBoxContainer
	var btn_cerrar_ajustes: Button = UIKit.crear_boton("VOLVER AL MENÚ", 15, Vector2(240.0, 38.0))
	btn_cerrar_ajustes.name = "CloseSettingsButton"
	UIKit.estilizar_boton_primario(btn_cerrar_ajustes, 15)
	btn_cerrar_ajustes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_cerrar_ajustes.pressed.connect(mostrar_pantalla_inicio)
	raiz_cfg_vbox.add_child(btn_cerrar_ajustes)

	return overlay


func _crear_vista_previa(mapa: String) -> Control:
	var vista: Control = Control.new()
	vista.name = "MapPreview_%s" % mapa
	vista.custom_minimum_size = TAMANO_VISTA_PREVIA
	vista.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vista.clip_contents = true
	vista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vista.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ruta_mapa: String = str(RUTAS_IMAGENES_MAPAS.get(mapa, ""))
	var tex_mapa: Texture2D = _cargar_textura_ui_con_fallback(ruta_mapa)
	if tex_mapa != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = tex_mapa
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vista.add_child(tr)
		return vista

	match mapa:
		"Bosque":
			_agregar_rect(vista, 0.0, 0.0, 200.0, 115.0, Color(0.45, 0.72, 0.90, 1.0))
			_agregar_rect(vista, 148.0, 10.0, 14.0, 14.0, Color(1.0, 0.92, 0.35, 1.0))
			_agregar_rect(vista, 0.0, 62.0, 200.0, 53.0, Color(0.20, 0.45, 0.25, 1.0))
			_agregar_rect(vista, 0.0, 86.0, 200.0, 29.0, Color(0.13, 0.33, 0.15, 1.0))
			for x_arbol: float in [14.0, 56.0, 98.0, 140.0]:
				_agregar_rect(vista, x_arbol + 8.0, 72.0, 6.0, 22.0, Color(0.38, 0.25, 0.14, 1.0))
				_agregar_rect(vista, x_arbol, 62.0, 22.0, 10.0, Color(0.12, 0.50, 0.20, 1.0))
				_agregar_rect(vista, x_arbol + 3.0, 52.0, 16.0, 10.0, Color(0.14, 0.56, 0.22, 1.0))
				_agregar_rect(vista, x_arbol + 6.0, 42.0, 10.0, 10.0, Color(0.16, 0.62, 0.24, 1.0))
		"Montanas":
			_agregar_rect(vista, 0.0, 0.0, 200.0, 115.0, Color(0.62, 0.78, 0.95, 1.0))
			_agregar_piramide_escalonada(vista, 65.0, 24.0, 8, 9.0, 16.0, Color(0.48, 0.53, 0.62, 1.0), Color(0.96, 0.98, 1.0, 1.0), 2)
			_agregar_piramide_escalonada(vista, 135.0, 42.0, 6, 9.0, 14.0, Color(0.42, 0.47, 0.56, 1.0), Color(0.94, 0.97, 1.0, 1.0), 2)
			_agregar_rect(vista, 0.0, 92.0, 200.0, 23.0, Color(0.90, 0.94, 0.98, 1.0))
		_:
			_agregar_rect(vista, 0.0, 0.0, 200.0, 115.0, Color(0.28, 0.07, 0.07, 1.0))
			_agregar_piramide_escalonada(vista, 90.0, 26.0, 8, 9.0, 18.0, Color(0.22, 0.15, 0.14, 1.0), Color(1.0, 0.50, 0.10, 1.0), 1)
			_agregar_rect(vista, 86.0, 35.0, 8.0, 50.0, Color(1.0, 0.45, 0.10, 1.0))
			_agregar_rect(vista, 0.0, 94.0, 200.0, 21.0, Color(0.85, 0.25, 0.05, 1.0))
	return vista


func _agregar_piramide_escalonada(padre: Control, centro_x: float, y_inicio: float, filas: int, alto_fila: float, incremento_ancho: float, color_roca: Color, color_cima: Color, filas_cima: int) -> void:
	for i: int in range(filas):
		var ancho: float = 14.0 + float(i) * incremento_ancho
		var color_fila: Color = color_cima if i < filas_cima else color_roca
		_agregar_rect(padre, centro_x - ancho * 0.5, y_inicio + float(i) * alto_fila, ancho, alto_fila, color_fila)


func _agregar_rect(padre: Control, x: float, y: float, ancho: float, alto: float, color: Color) -> void:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.position = Vector2(x, y)
	rect.size = Vector2(ancho, alto)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(rect)


func _actualizar_resaltado_tarjetas() -> void:
	for mapa: Variant in tarjetas_mapa.keys():
		var tarjeta: PanelContainer = tarjetas_mapa[mapa]
		var seleccionada: bool = str(mapa) == mapa_seleccionado
		var borde: Color = UIKit.COLOR_ORO if seleccionada else UIKit.COLOR_BORDE_DORADO_SUAVE
		var fondo: Color = Color(0.18, 0.14, 0.08, 0.98) if seleccionada else UIKit.COLOR_PANEL_TARJETA
		var estilo: StyleBoxFlat = UIKit.crear_stylebox(fondo, borde, 3 if seleccionada else 2, 10, 5)
		estilo.border_width_top = 4 if seleccionada else 3
		tarjeta.add_theme_stylebox_override("panel", estilo)


func _actualizar_resaltado_clases() -> void:
	for clase_key: Variant in tarjetas_clase.keys():
		var clase: String = str(clase_key)
		var tarjeta: PanelContainer = tarjetas_clase[clase] as PanelContainer
		var seleccionada: bool = (clase == clase_seleccionada)
		var datos_her: Dictionary = PALETA_HERALDICA_CLASE.get(clase, PALETA_HERALDICA_CLASE["Caballero"]) as Dictionary
		var color_acento: Color = datos_her.get("color", UIKit.COLOR_ORO) as Color

		var borde: Color = UIKit.COLOR_ORO if seleccionada else color_acento.darkened(0.25)
		var fondo: Color = Color(0.17, 0.14, 0.09, 0.98) if seleccionada else UIKit.COLOR_PANEL_TARJETA
		var estilo: StyleBoxFlat = UIKit.crear_stylebox(fondo, borde, 3 if seleccionada else 2, 8, 5)
		estilo.border_width_top = 4 if seleccionada else 2
		tarjeta.add_theme_stylebox_override("panel", estilo)
		tarjeta.modulate = Color.WHITE if seleccionada else Color(0.86, 0.86, 0.90, 1.0)

		if _hero_card_status_badges.has(clase):
			var lbl_badge: Label = _hero_card_status_badges[clase] as Label
			if lbl_badge != null:
				lbl_badge.text = "★ SELECCIONADO ★" if seleccionada else str(datos_her.get("rol", ""))
				lbl_badge.add_theme_color_override("font_color", UIKit.COLOR_ORO if seleccionada else color_acento.lightened(0.32))

		if _hero_card_headers.has(clase):
			var hdr: PanelContainer = _hero_card_headers[clase] as PanelContainer
			if hdr != null:
				var col_bg_hdr: Color = Color(0.34, 0.24, 0.08, 0.96) if seleccionada else Color(color_acento.r * 0.22, color_acento.g * 0.22, color_acento.b * 0.28, 0.94)
				var est_hdr: StyleBoxFlat = UIKit.crear_stylebox(col_bg_hdr, UIKit.COLOR_ORO if seleccionada else color_acento, 2, 6, 4)
				est_hdr.border_width_top = 3
				hdr.add_theme_stylebox_override("panel", est_hdr)

		if botones_clase.has(clase):
			var btn_c: Button = botones_clase[clase] as Button
			if btn_c != null:
				if seleccionada:
					btn_c.text = "✓ HÉROE SELECCIONADO"
					UIKit.estilizar_boton_primario(btn_c, 13)
				else:
					btn_c.text = "Elegir %s" % UIKit.nombre_clase(clase)
					UIKit.estilizar_boton(btn_c, 13)


# ============================================================================
# TEXTOS DESCRIPTIVOS
# ============================================================================

func _construir_texto_clase(clase: String) -> String:
	var stats: Dictionary = CombatDatabase.obtener_stats_clase(clase)
	var tipo_recurso: String = str(stats.get("tipo_recurso", "Mana"))
	var texto_recurso: String = "Maná (%d)" % roundi(float(stats.get("max_recurso_especial", 100.0)))
	if tipo_recurso == "Rabia":
		texto_recurso = "Rabia (0-100, activa Berserker)"

	var arma_principal: WeaponData = CombatDatabase.crear_arma(str(stats.get("arma_principal_inicial", "")))
	var id_sec: String = str(stats.get("arma_secundaria_inicial", ""))
	var texto_armas: String = arma_principal.nombre if arma_principal != null else "-"
	if not id_sec.is_empty():
		var arma_secundaria: WeaponData = CombatDatabase.crear_arma(id_sec)
		if arma_secundaria != null:
			texto_armas += " + " + arma_secundaria.nombre

	return "Vida: %d HP  |  Vel: %.1f m/s  |  %s\nArmas: %s" % [
		roundi(float(stats.get("vida", 100.0))),
		float(stats.get("velocidad", 5.0)),
		texto_recurso,
		texto_armas,
	]


func _construir_texto_dificultad(dificultad: String) -> String:
	var mult_xp: float = CombatDatabase.obtener_multiplicador_xp(dificultad)
	var escalado: float = CombatDatabase.obtener_escalado_enemigo(dificultad)
	return "%s\n%sx XP / %sx Enemigos" % [UIKit.nombre_dificultad(dificultad).to_upper(), _formatear_multiplicador(mult_xp), _formatear_multiplicador(escalado)]


func _formatear_multiplicador(valor: float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return "%.1f" % valor
	if is_equal_approx(valor * 10.0, roundf(valor * 10.0)) and not is_equal_approx(valor, 1.6):
		return "%.1f" % valor
	return "%.2f" % valor


# ============================================================================
# FASE 12: INSPECTOR INTERACTIVO 3D DE PERSONAJES EN EL MENÚ PRINCIPAL
# ============================================================================

func _construir_modal_inspector_personajes() -> Control:
	var contenedor: Control = Control.new()
	contenedor.name = "CharacterInspectorModal"
	contenedor.mouse_filter = Control.MOUSE_FILTER_STOP
	contenedor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var velo: ColorRect = ColorRect.new()
	velo.name = "InspectorBackdrop"
	velo.color = Color(0.02, 0.02, 0.04, 0.80)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	contenedor.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro: CenterContainer = CenterContainer.new()
	centro.name = "InspectorCenter"
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var marco: Dictionary = UIKit.crear_marco_ventana_medieval(
		"CharacterInspectorPanel",
		"INSPECTOR 3D — HÉROES Y BESTIARIO",
		Vector2(1040.0, 620.0),
		false
	)
	var panel: PanelContainer = marco["panel"] as PanelContainer
	centro.add_child(panel)

	var content_vbox: VBoxContainer = marco["content_vbox"] as VBoxContainer
	content_vbox.add_theme_constant_override("separation", 6)

	var fila_principal: HBoxContainer = HBoxContainer.new()
	fila_principal.name = "InspectorMainRow"
	fila_principal.add_theme_constant_override("separation", 10)
	fila_principal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_principal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_vbox.add_child(fila_principal)

	# --- ZONA IZQUIERDA: VISOR 3D INTERACTIVO ESCALABLE ---
	var zona_izq: VBoxContainer = VBoxContainer.new()
	zona_izq.name = "InspectorLeftZone"
	zona_izq.custom_minimum_size = Vector2(480.0, 410.0)
	zona_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zona_izq.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona_izq.add_theme_constant_override("separation", 6)
	fila_principal.add_child(zona_izq)

	var marco_viewport: PanelContainer = UIKit.crear_panel(
		"InspectorViewportFrame",
		Color(0.04, 0.04, 0.06, 1.0),
		UIKit.COLOR_ORO
	)
	marco_viewport.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marco_viewport.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona_izq.add_child(marco_viewport)

	_inspector_viewport_container = SubViewportContainer.new()
	_inspector_viewport_container.name = "InspectorViewportContainer"
	_inspector_viewport_container.stretch = true
	_inspector_viewport_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_inspector_viewport_container.mouse_filter = Control.MOUSE_FILTER_STOP
	_inspector_viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspector_viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inspector_viewport_container.custom_minimum_size = Vector2(468.0, 360.0)
	_inspector_viewport_container.gui_input.connect(_on_inspector_viewport_gui_input)
	marco_viewport.add_child(_inspector_viewport_container)

	_inspector_subviewport = SubViewport.new()
	_inspector_subviewport.name = "InspectorSubViewport"
	_inspector_subviewport.own_world_3d = true
	_inspector_subviewport.world_3d = World3D.new()
	_inspector_subviewport.transparent_bg = false
	_inspector_subviewport.msaa_3d = Viewport.MSAA_DISABLED
	_inspector_subviewport.size = Vector2i(468, 360)
	_inspector_subviewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_inspector_viewport_container.add_child(_inspector_subviewport)

	_construir_escena_3d_inspector(_inspector_subviewport)

	var barra_herramientas: HBoxContainer = HBoxContainer.new()
	barra_herramientas.name = "InspectorToolbar"
	barra_herramientas.alignment = BoxContainer.ALIGNMENT_CENTER
	barra_herramientas.add_theme_constant_override("separation", 5)
	zona_izq.add_child(barra_herramientas)

	var btn_zoom_mas: Button = UIKit.crear_boton("Zoom +", 12, Vector2(64.0, 30.0))
	btn_zoom_mas.name = "InspectorZoomInButton"
	btn_zoom_mas.pressed.connect(func() -> void: ajustar_zoom_inspector(-0.35))
	barra_herramientas.add_child(btn_zoom_mas)

	var btn_zoom_menos: Button = UIKit.crear_boton("Zoom -", 12, Vector2(64.0, 30.0))
	btn_zoom_menos.name = "InspectorZoomOutButton"
	btn_zoom_menos.pressed.connect(func() -> void: ajustar_zoom_inspector(0.35))
	barra_herramientas.add_child(btn_zoom_menos)

	_inspector_boton_turntable = UIKit.crear_boton("Giro automático: ON", 12, Vector2(138.0, 30.0))
	_inspector_boton_turntable.name = "InspectorTurntableButton"
	_inspector_boton_turntable.toggle_mode = true
	_inspector_boton_turntable.button_pressed = _inspector_giro_automatico
	_inspector_boton_turntable.toggled.connect(alternar_giro_automatico_inspector)
	barra_herramientas.add_child(_inspector_boton_turntable)

	var btn_reset: Button = UIKit.crear_boton("Restablecer vista", 12, Vector2(118.0, 30.0))
	btn_reset.name = "InspectorResetViewButton"
	btn_reset.pressed.connect(restablecer_vista_inspector)
	barra_herramientas.add_child(btn_reset)

	_inspector_boton_iluminacion = UIKit.crear_boton("Luz: Estudio", 12, Vector2(112.0, 30.0))
	_inspector_boton_iluminacion.name = "InspectorLightingButton"
	_inspector_boton_iluminacion.pressed.connect(alternar_iluminacion_inspector)
	barra_herramientas.add_child(_inspector_boton_iluminacion)

	_inspector_badge_filtro_label = UIKit.crear_label("Filtro: Desactivado", 11, UIKit.COLOR_TEXTO_TENUE)
	_inspector_badge_filtro_label.name = "InspectorFilterBadgeLabel"
	_inspector_badge_filtro_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspector_badge_filtro_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	barra_herramientas.add_child(_inspector_badge_filtro_label)

	# --- ZONA DERECHA: SCROLL VERTICAL + CONTROLES + BOTÓN CERRAR FIJO ---
	var col_der_wrapper: VBoxContainer = VBoxContainer.new()
	col_der_wrapper.name = "InspectorRightWrapper"
	col_der_wrapper.custom_minimum_size = Vector2(364.0, 0.0)
	col_der_wrapper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_der_wrapper.add_theme_constant_override("separation", 6)
	fila_principal.add_child(col_der_wrapper)

	var scroll_der: ScrollContainer = ScrollContainer.new()
	scroll_der.name = "InspectorRightScroll"
	scroll_der.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_der.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_der_wrapper.add_child(scroll_der)

	var zona_der: VBoxContainer = VBoxContainer.new()
	zona_der.name = "InspectorRightZone"
	zona_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zona_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona_der.add_theme_constant_override("separation", 6)
	scroll_der.add_child(zona_der)

	# Selector de categoría: Héroes / Enemigos y jefes
	var fila_tabs: HBoxContainer = HBoxContainer.new()
	fila_tabs.name = "InspectorModeTabsRow"
	fila_tabs.add_theme_constant_override("separation", 6)
	zona_der.add_child(fila_tabs)

	_inspector_btn_modo_heroes = UIKit.crear_boton("Héroes", 14, Vector2(0.0, 34.0))
	_inspector_btn_modo_heroes.name = "InspectorModeBtn_Heroes"
	_inspector_btn_modo_heroes.toggle_mode = true
	_inspector_btn_modo_heroes.button_pressed = true
	_inspector_btn_modo_heroes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspector_btn_modo_heroes.pressed.connect(cambiar_modo_inspector.bind("heroes"))
	fila_tabs.add_child(_inspector_btn_modo_heroes)

	_inspector_btn_modo_enemigos = UIKit.crear_boton("Enemigos y jefes", 14, Vector2(0.0, 34.0))
	_inspector_btn_modo_enemigos.name = "InspectorModeBtn_Enemigos"
	_inspector_btn_modo_enemigos.toggle_mode = true
	_inspector_btn_modo_enemigos.button_pressed = false
	_inspector_btn_modo_enemigos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspector_btn_modo_enemigos.pressed.connect(cambiar_modo_inspector.bind("enemigos"))
	fila_tabs.add_child(_inspector_btn_modo_enemigos)

	# Controles modo HÉROES
	_inspector_contenedor_controles_heroes = VBoxContainer.new()
	_inspector_contenedor_controles_heroes.name = "InspectorHeroesControls"
	_inspector_contenedor_controles_heroes.add_theme_constant_override("separation", 5)
	zona_der.add_child(_inspector_contenedor_controles_heroes)

	var lbl_clase: Label = UIKit.crear_label("CLASE DE PERSONAJE", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_heroes.add_child(lbl_clase)

	var fila_clases: HBoxContainer = HBoxContainer.new()
	fila_clases.name = "InspectorClassSelectorRow"
	fila_clases.add_theme_constant_override("separation", 6)
	_inspector_contenedor_controles_heroes.add_child(fila_clases)

	_inspector_botones_clase.clear()
	for clave_clase: String in CLASES_JUGABLES:
		var btn_c: Button = UIKit.crear_boton(UIKit.nombre_clase(clave_clase), 13, Vector2(114.0, 32.0))
		btn_c.name = "InspectorClassBtn_%s" % clave_clase
		btn_c.toggle_mode = true
		btn_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_c.pressed.connect(seleccionar_clase_inspector.bind(clave_clase))
		fila_clases.add_child(btn_c)
		_inspector_botones_clase[clave_clase] = btn_c

	var lbl_arma: Label = UIKit.crear_label("ARMAMENTO DE LA CLASE", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_heroes.add_child(lbl_arma)

	_inspector_weapon_selector = OptionButton.new()
	_inspector_weapon_selector.name = "InspectorWeaponSelector"
	_inspector_weapon_selector.custom_minimum_size = Vector2(0.0, 32.0)
	UIKit.estilizar_boton(_inspector_weapon_selector, 13)
	_inspector_weapon_selector.item_selected.connect(_on_inspector_weapon_selected)
	_inspector_contenedor_controles_heroes.add_child(_inspector_weapon_selector)

	var lbl_pose: Label = UIKit.crear_label("POSE / ANIMACIÓN", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_heroes.add_child(lbl_pose)

	_inspector_pose_selector = OptionButton.new()
	_inspector_pose_selector.name = "InspectorPoseSelector"
	_inspector_pose_selector.custom_minimum_size = Vector2(0.0, 32.0)
	UIKit.estilizar_boton(_inspector_pose_selector, 13)
	for pose_nombre: String in POSES_INSPECTOR:
		_inspector_pose_selector.add_item(pose_nombre)
	_inspector_pose_selector.item_selected.connect(_on_inspector_pose_selected)
	_inspector_contenedor_controles_heroes.add_child(_inspector_pose_selector)

	# Controles modo ENEMIGOS Y JEFES (Bestiario 3D)
	_inspector_contenedor_controles_enemigos = VBoxContainer.new()
	_inspector_contenedor_controles_enemigos.name = "InspectorEnemiesControls"
	_inspector_contenedor_controles_enemigos.add_theme_constant_override("separation", 5)
	_inspector_contenedor_controles_enemigos.visible = false
	zona_der.add_child(_inspector_contenedor_controles_enemigos)

	var lbl_bioma_en: Label = UIKit.crear_label("FILTRO DE BIOMA", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_enemigos.add_child(lbl_bioma_en)

	var fila_biomas: HBoxContainer = HBoxContainer.new()
	fila_biomas.name = "InspectorEnemyBiomeRow"
	fila_biomas.add_theme_constant_override("separation", 4)
	_inspector_contenedor_controles_enemigos.add_child(fila_biomas)

	_inspector_botones_bioma.clear()
	for bioma_clave: String in BIOMAS_FILTRO_INSPECTOR:
		var texto_b: String = "Montañas" if bioma_clave == "Montanas" else ("Volcán" if bioma_clave == "Volcan" else bioma_clave)
		var btn_b: Button = UIKit.crear_boton(texto_b, 12, Vector2(0.0, 30.0))
		btn_b.name = "InspectorBiomeBtn_%s" % bioma_clave
		btn_b.toggle_mode = true
		btn_b.button_pressed = (bioma_clave == "Todos")
		btn_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_b.pressed.connect(filtrar_bioma_inspector_enemigos.bind(bioma_clave))
		fila_biomas.add_child(btn_b)
		_inspector_botones_bioma[bioma_clave] = btn_b

	var lbl_criatura: Label = UIKit.crear_label("CRIATURA / JEFE DEL BESTIARIO", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_enemigos.add_child(lbl_criatura)

	_inspector_enemy_selector = OptionButton.new()
	_inspector_enemy_selector.name = "InspectorEnemySelector"
	_inspector_enemy_selector.custom_minimum_size = Vector2(0.0, 32.0)
	UIKit.estilizar_boton(_inspector_enemy_selector, 13)
	_inspector_enemy_selector.item_selected.connect(_on_inspector_enemy_selected)
	_inspector_contenedor_controles_enemigos.add_child(_inspector_enemy_selector)

	var lbl_pose_en: Label = UIKit.crear_label("POSE / ESTADO DE CRIATURA", 12, UIKit.COLOR_ORO)
	_inspector_contenedor_controles_enemigos.add_child(lbl_pose_en)

	_inspector_enemy_pose_selector = OptionButton.new()
	_inspector_enemy_pose_selector.name = "InspectorEnemyPoseSelector"
	_inspector_enemy_pose_selector.custom_minimum_size = Vector2(0.0, 32.0)
	UIKit.estilizar_boton(_inspector_enemy_pose_selector, 13)
	for pose_en: String in POSES_INSPECTOR_ENEMIGOS:
		_inspector_enemy_pose_selector.add_item(pose_en)
	_inspector_enemy_pose_selector.item_selected.connect(_on_inspector_enemy_pose_selected)
	_inspector_contenedor_controles_enemigos.add_child(_inspector_enemy_pose_selector)

	var panel_ficha: PanelContainer = UIKit.crear_tarjeta_medieval(
		"InspectorStatsPanel",
		UIKit.COLOR_BORDE_DORADO_SUAVE
	)
	panel_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_ficha.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_ficha.custom_minimum_size = Vector2(0.0, 175.0)
	zona_der.add_child(panel_ficha)

	var scroll_ficha: ScrollContainer = ScrollContainer.new()
	scroll_ficha.name = "InspectorStatsScroll"
	scroll_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_ficha.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_ficha.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel_ficha.add_child(scroll_ficha)

	var vbox_ficha: VBoxContainer = VBoxContainer.new()
	vbox_ficha.name = "InspectorStatsVBox"
	vbox_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_ficha.add_theme_constant_override("separation", 6)
	scroll_ficha.add_child(vbox_ficha)

	_inspector_titulo_ficha_label = UIKit.crear_label("FICHA TÉCNICA (GDD)", 13, UIKit.COLOR_ORO)
	vbox_ficha.add_child(_inspector_titulo_ficha_label)

	_inspector_etiqueta_ficha = UIKit.crear_label("", 12, UIKit.COLOR_TEXTO)
	_inspector_etiqueta_ficha.name = "InspectorClassStatsLabel"
	_inspector_etiqueta_ficha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspector_etiqueta_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_ficha.add_child(_inspector_etiqueta_ficha)

	vbox_ficha.add_child(UIKit.crear_divisor_ornamental_medieval(UIKit.COLOR_BORDE_DORADO_SUAVE))

	_inspector_titulo_arma_label = UIKit.crear_label("ESTADÍSTICAS DEL ARMA", 13, UIKit.COLOR_ORO)
	vbox_ficha.add_child(_inspector_titulo_arma_label)

	_inspector_etiqueta_arma = UIKit.crear_label("", 12, UIKit.COLOR_TEXTO)
	_inspector_etiqueta_arma.name = "InspectorWeaponStatsLabel"
	_inspector_etiqueta_arma.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspector_etiqueta_arma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_ficha.add_child(_inspector_etiqueta_arma)

	var btn_cerrar: Button = UIKit.crear_boton("Volver al menú", 14, Vector2(0.0, 34.0))
	btn_cerrar.name = "CloseInspectorButton"
	UIKit.estilizar_boton_peligro(btn_cerrar, 14)
	btn_cerrar.pressed.connect(cerrar_inspector_personajes)
	col_der_wrapper.add_child(btn_cerrar)

	# --- BARRA DE AYUDA INFERIOR FIJA ---
	var raiz_insp_vbox: VBoxContainer = marco["raiz_vbox"] as VBoxContainer
	var ayuda_inspector: Label = UIKit.crear_label(
		"Arrastrar Izq: Rotar | Arrastrar Der: Encuadrar | Rueda: Zoom | [R] Restablecer | [Esc] Volver",
		11,
		UIKit.COLOR_TEXTO_TENUE
	)
	ayuda_inspector.name = "InspectorHelpLabel"
	ayuda_inspector.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz_insp_vbox.add_child(ayuda_inspector)

	_aplicar_iluminacion_inspector()
	_actualizar_camara_inspector()
	filtrar_bioma_inspector_enemigos("Todos", false)
	_actualizar_estilo_tabs_inspector()
	seleccionar_clase_inspector("Caballero")
	sincronizar_filtro_visual_inspector()

	return contenedor


func _construir_escena_3d_inspector(vp: SubViewport) -> void:
	# 1. Entorno atmosférico medieval compatible con gl_compatibility
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "InspectorWorldEnvironment"
	_inspector_environment = Environment.new()
	_inspector_environment.background_mode = Environment.BG_SKY
	var cielo: Sky = Sky.new()
	_inspector_sky_mat = ProceduralSkyMaterial.new()
	_inspector_sky_mat.sky_top_color = Color(0.06, 0.08, 0.14, 1.0)
	_inspector_sky_mat.sky_horizon_color = Color(0.14, 0.13, 0.18, 1.0)
	_inspector_sky_mat.ground_horizon_color = Color(0.10, 0.09, 0.12, 1.0)
	_inspector_sky_mat.ground_bottom_color = Color(0.04, 0.04, 0.06, 1.0)
	cielo.sky_material = _inspector_sky_mat
	_inspector_environment.sky = cielo
	_inspector_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_inspector_environment.ambient_light_color = Color(0.32, 0.34, 0.42, 1.0)
	_inspector_environment.ambient_light_energy = 0.75
	world_env.environment = _inspector_environment
	vp.add_child(world_env)

	# 2. Luces del visor sin sombras (DirectionalLight3D clave + 2 OmniLight3D relleno/contraluz)
	_inspector_luz_clave = DirectionalLight3D.new()
	_inspector_luz_clave.name = "InspectorKeyLight"
	_inspector_luz_clave.shadow_enabled = false
	_inspector_luz_clave.rotation_degrees = Vector3(-30.0, 32.0, 0.0)
	_inspector_luz_clave.light_energy = 1.35
	vp.add_child(_inspector_luz_clave)

	_inspector_luz_relleno = OmniLight3D.new()
	_inspector_luz_relleno.name = "InspectorFillLight"
	_inspector_luz_relleno.shadow_enabled = false
	_inspector_luz_relleno.position = Vector3(-3.2, 2.2, 3.0)
	_inspector_luz_relleno.omni_range = 18.0
	_inspector_luz_relleno.light_energy = 1.15
	vp.add_child(_inspector_luz_relleno)

	_inspector_luz_contraluz = OmniLight3D.new()
	_inspector_luz_contraluz.name = "InspectorRimLight"
	_inspector_luz_contraluz.shadow_enabled = false
	_inspector_luz_contraluz.position = Vector3(3.0, 2.6, -3.2)
	_inspector_luz_contraluz.omni_range = 18.0
	_inspector_luz_contraluz.light_energy = 1.30
	vp.add_child(_inspector_luz_contraluz)

	# 3. Pedestal circular de piedra rúnica con borde dorado en y = 0.0 (TEXTURE_FILTER_NEAREST)
	var pedestal_root: Node3D = Node3D.new()
	pedestal_root.name = "InspectorPedestal"
	pedestal_root.position = Vector3.ZERO
	vp.add_child(pedestal_root)

	var mat_piedra: StandardMaterial3D = StandardMaterial3D.new()
	mat_piedra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_piedra.albedo_color = Color(0.24, 0.24, 0.28, 1.0)
	mat_piedra.roughness = 0.90

	var mat_borde_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_borde_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_borde_oro.albedo_color = Color(0.86, 0.68, 0.24, 1.0)
	mat_borde_oro.roughness = 0.35
	mat_borde_oro.metallic = 0.78

	var mat_runa: StandardMaterial3D = StandardMaterial3D.new()
	mat_runa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_runa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_runa.albedo_color = Color(0.45, 0.78, 1.0, 1.0)

	var base_piedra: MeshInstance3D = MeshInstance3D.new()
	base_piedra.name = "PedestalStoneBase"
	var cil_base: CylinderMesh = CylinderMesh.new()
	cil_base.top_radius = 0.92
	cil_base.bottom_radius = 1.04
	cil_base.height = 0.20
	cil_base.radial_segments = 16
	cil_base.material = mat_piedra
	base_piedra.mesh = cil_base
	base_piedra.position = Vector3(0.0, -0.10, 0.0)
	pedestal_root.add_child(base_piedra)

	var borde_oro: MeshInstance3D = MeshInstance3D.new()
	borde_oro.name = "PedestalGoldRim"
	var cil_oro: CylinderMesh = CylinderMesh.new()
	cil_oro.top_radius = 0.95
	cil_oro.bottom_radius = 0.95
	cil_oro.height = 0.036
	cil_oro.radial_segments = 16
	cil_oro.material = mat_borde_oro
	borde_oro.mesh = cil_oro
	borde_oro.position = Vector3(0.0, -0.018, 0.0)
	pedestal_root.add_child(borde_oro)

	for idx_runa: int in range(8):
		var ang_r: float = float(idx_runa) * (TAU / 8.0)
		var runa: MeshInstance3D = MeshInstance3D.new()
		runa.name = "PedestalRune_%d" % idx_runa
		var box_r: BoxMesh = BoxMesh.new()
		box_r.size = Vector3(0.09, 0.014, 0.04)
		box_r.material = mat_runa
		runa.mesh = box_r
		runa.position = Vector3(cos(ang_r) * 0.80, 0.002, sin(ang_r) * 0.80)
		runa.rotation.y = -ang_r
		pedestal_root.add_child(runa)

	# 4. Pivote del modelo 3D y anclajes de armas 3P
	_inspector_model_pivot = Node3D.new()
	_inspector_model_pivot.name = "InspectorModelPivot"
	_inspector_model_pivot.position = Vector3.ZERO
	_inspector_model_pivot.rotation = Vector3(0.0, PI, 0.0)
	vp.add_child(_inspector_model_pivot)

	_inspector_weapon_right = Node3D.new()
	_inspector_weapon_right.name = "InspectorWeaponRight"
	_inspector_model_pivot.add_child(_inspector_weapon_right)

	_inspector_weapon_left = Node3D.new()
	_inspector_weapon_left.name = "InspectorWeaponLeft"
	_inspector_model_pivot.add_child(_inspector_weapon_left)

	# 5. Rig de órbita de cámara
	_inspector_camera_rig = Node3D.new()
	_inspector_camera_rig.name = "InspectorCameraRig"
	_inspector_camera_rig.position = Vector3(0.0, _inspector_target_y, 0.0)
	vp.add_child(_inspector_camera_rig)

	_inspector_camera = Camera3D.new()
	_inspector_camera.name = "InspectorCamera3D"
	_inspector_camera.fov = 44.0
	_inspector_camera.position = Vector3(0.0, 0.0, _inspector_zoom)
	_inspector_camera_rig.add_child(_inspector_camera)


func _actualizar_estilo_tabs_inspector() -> void:
	var es_enemigos: bool = (_inspector_modo_actual == "enemigos")
	if _inspector_btn_modo_heroes != null:
		_inspector_btn_modo_heroes.button_pressed = not es_enemigos
		if es_enemigos:
			UIKit.estilizar_boton(_inspector_btn_modo_heroes, 14)
		else:
			UIKit.estilizar_boton_primario(_inspector_btn_modo_heroes, 14)
	if _inspector_btn_modo_enemigos != null:
		_inspector_btn_modo_enemigos.button_pressed = es_enemigos
		if es_enemigos:
			UIKit.estilizar_boton_primario(_inspector_btn_modo_enemigos, 14)
		else:
			UIKit.estilizar_boton(_inspector_btn_modo_enemigos, 14)
	if _inspector_contenedor_controles_heroes != null:
		_inspector_contenedor_controles_heroes.visible = not es_enemigos
	if _inspector_contenedor_controles_enemigos != null:
		_inspector_contenedor_controles_enemigos.visible = es_enemigos


func _limpiar_enemigo_inspector() -> void:
	if _inspector_enemigo_instancia != null and is_instance_valid(_inspector_enemigo_instancia):
		if _inspector_enemigo_instancia.get_parent() != null:
			_inspector_enemigo_instancia.get_parent().remove_child(_inspector_enemigo_instancia)
		_inspector_enemigo_instancia.queue_free()
	_inspector_enemigo_instancia = null


func cambiar_modo_inspector(modo: String) -> void:
	var modo_norm: String = modo.strip_edges().to_lower()
	if modo_norm != "heroes" and modo_norm != "enemigos":
		return
	_inspector_modo_actual = modo_norm
	_actualizar_estilo_tabs_inspector()

	if _inspector_modo_actual == "heroes":
		_limpiar_enemigo_inspector()
		_inspector_zoom_default_actual = 2.65
		_inspector_target_y_default_actual = 0.95
		if _inspector_titulo_ficha_label != null:
			_inspector_titulo_ficha_label.text = "FICHA TÉCNICA (GDD)"
		if _inspector_titulo_arma_label != null:
			_inspector_titulo_arma_label.text = "ESTADÍSTICAS DEL ARMA"
		seleccionar_clase_inspector(_inspector_clase_actual)
		restablecer_vista_inspector()
	else:
		if _inspector_modelo_glb != null and is_instance_valid(_inspector_modelo_glb):
			if _inspector_modelo_glb.get_parent() != null:
				_inspector_modelo_glb.get_parent().remove_child(_inspector_modelo_glb)
			_inspector_modelo_glb.queue_free()
			_inspector_modelo_glb = null
		if _inspector_weapon_right != null:
			_inspector_weapon_right.visible = false
		if _inspector_weapon_left != null:
			_inspector_weapon_left.visible = false
		filtrar_bioma_inspector_enemigos(_inspector_bioma_enemigo_actual, false)
		seleccionar_enemigo_inspector(_inspector_enemigo_clave_actual)


func filtrar_bioma_inspector_enemigos(bioma: String, auto_seleccionar: bool = true) -> void:
	var bioma_valido: String = bioma if BIOMAS_FILTRO_INSPECTOR.has(bioma) else "Todos"
	_inspector_bioma_enemigo_actual = bioma_valido

	for b_key_var: Variant in _inspector_botones_bioma.keys():
		var b_key: String = str(b_key_var)
		var btn_b: Button = _inspector_botones_bioma[b_key_var] as Button
		if btn_b != null:
			btn_b.button_pressed = (b_key == bioma_valido)
			if b_key == bioma_valido:
				UIKit.estilizar_boton_primario(btn_b, 12)
			else:
				UIKit.estilizar_boton(btn_b, 12)

	_inspector_enemigos_filtrados.clear()
	for entry: Dictionary in CATALOGO_INSPECTOR_ENEMIGOS:
		if bioma_valido == "Todos" or str(entry.get("bioma", "")) == bioma_valido:
			_inspector_enemigos_filtrados.append(entry)

	var idx_actual: int = -1
	if _inspector_enemy_selector != null:
		_inspector_enemy_selector.clear()
		for i: int in range(_inspector_enemigos_filtrados.size()):
			var item: Dictionary = _inspector_enemigos_filtrados[i]
			_inspector_enemy_selector.add_item(str(item.get("etiqueta", item.get("clave", ""))))
			if str(item.get("clave", "")) == _inspector_enemigo_clave_actual:
				idx_actual = i
		if idx_actual >= 0:
			_inspector_enemy_selector.select(idx_actual)
		elif _inspector_enemy_selector.item_count > 0:
			_inspector_enemy_selector.select(0)

	if auto_seleccionar and not _inspector_enemigos_filtrados.is_empty():
		var clave_sel: String = _inspector_enemigo_clave_actual if idx_actual >= 0 else str(_inspector_enemigos_filtrados[0].get("clave", "gnomos"))
		seleccionar_enemigo_inspector(clave_sel)


func _buscar_entrada_enemigo_inspector(clave_enemigo: String) -> Dictionary:
	for entry: Dictionary in CATALOGO_INSPECTOR_ENEMIGOS:
		if str(entry.get("clave", "")) == clave_enemigo:
			return entry
	return CATALOGO_INSPECTOR_ENEMIGOS[0]


func _obtener_target_y_enemigo_inspector(id_enemigo: String) -> float:
	match id_enemigo:
		"dragon":
			return 1.65
		"golem_hielo":
			return 1.85
		"serpiente_esqueletica_gigante":
			return 1.75
		"arboles_vivientes", "yeti", "wyrm_magma":
			return 1.45
		"the_reaper":
			return 1.30
		"gnomos", "golemitas_hielo":
			return 0.65
		_:
			return 0.95


func seleccionar_enemigo_inspector(clave_enemigo: String) -> void:
	var entrada: Dictionary = _buscar_entrada_enemigo_inspector(clave_enemigo)
	var clave_real: String = str(entrada.get("clave", "gnomos"))
	var id_enemigo: String = str(entrada.get("id", "gnomos"))
	var rol_enemigo: String = str(entrada.get("rol", "melee"))
	_inspector_enemigo_clave_actual = clave_real

	if _inspector_modo_actual != "enemigos":
		_inspector_modo_actual = "enemigos"
		_actualizar_estilo_tabs_inspector()

	# Sincronizar selector desplegable (si la criatura no está en el filtro actual, volver a Todos)
	var idx_en_lista: int = -1
	for i: int in range(_inspector_enemigos_filtrados.size()):
		if str(_inspector_enemigos_filtrados[i].get("clave", "")) == clave_real:
			idx_en_lista = i
			break
	if idx_en_lista < 0:
		filtrar_bioma_inspector_enemigos("Todos", false)
		for i2: int in range(_inspector_enemigos_filtrados.size()):
			if str(_inspector_enemigos_filtrados[i2].get("clave", "")) == clave_real:
				idx_en_lista = i2
				break
	if _inspector_enemy_selector != null and idx_en_lista >= 0 and idx_en_lista < _inspector_enemy_selector.item_count:
		_inspector_enemy_selector.select(idx_en_lista)

	# Limpiar cualquier modelo previo (héroe o enemigo)
	if _inspector_modelo_glb != null and is_instance_valid(_inspector_modelo_glb):
		if _inspector_modelo_glb.get_parent() != null:
			_inspector_modelo_glb.get_parent().remove_child(_inspector_modelo_glb)
		_inspector_modelo_glb.queue_free()
		_inspector_modelo_glb = null
	if _inspector_weapon_right != null:
		_inspector_weapon_right.visible = false
	if _inspector_weapon_left != null:
		_inspector_weapon_left.visible = false
	_limpiar_enemigo_inspector()

	var stats_enemigo: EnemyStats = CombatDatabase.crear_enemigo_stats(id_enemigo)
	if stats_enemigo != null:
		stats_enemigo.rol = rol_enemigo
		stats_enemigo.parametros_especiales["variante_rol"] = rol_enemigo
		stats_enemigo.parametros_especiales["rol"] = rol_enemigo

	var rec_escena: Resource = ResourceLoader.load(WaveManager.RUTA_ESCENA_ENEMIGO_BASE)
	if rec_escena is PackedScene and _inspector_model_pivot != null:
		var inst_raw: Node = (rec_escena as PackedScene).instantiate()
		var ruta_script: String = str(WaveManager.SCRIPTS_ESPECIALIZADOS_POR_ID.get(id_enemigo, ""))
		if not ruta_script.is_empty() and ResourceLoader.exists(ruta_script):
			var script_esp: Resource = ResourceLoader.load(ruta_script)
			if script_esp is Script:
				inst_raw.set_script(script_esp)

		var enemigo: EnemyBase = inst_raw as EnemyBase
		if enemigo != null:
			enemigo.name = "InspectorEnemy_%s" % clave_real
			enemigo.modo_inspeccion_ui = true
			if id_enemigo == "dragon":
				enemigo.set("iniciar_en_vuelo", false)
			enemigo.inicializar_con_stats(stats_enemigo, 1.0)
			_inspector_model_pivot.add_child(enemigo)

			if rol_enemigo == "ingeniero":
				if enemigo.has_method("_asignar_rol_enano"):
					enemigo.call("_asignar_rol_enano", "INGENIERO")
				if enemigo.has_method("_asignar_rol_esqueleto"):
					enemigo.call("_asignar_rol_esqueleto", "INGENIERO")

			enemigo.position = Vector3(0.0, 0.45, 0.0) if id_enemigo == "wyrm_magma" else Vector3.ZERO
			enemigo.rotation = Vector3.ZERO
			enemigo.set_physics_process(false)
			if enemigo.is_in_group(SignalBus.GRUPO_ENEMIES):
				enemigo.remove_from_group(SignalBus.GRUPO_ENEMIES)
			_inspector_enemigo_instancia = enemigo

	# Actualizar lista de poses según especie (Dragón incluye Vuelo y Tierra)
	_inspector_poses_enemigo_activas = POSES_INSPECTOR_DRAGON.duplicate() if id_enemigo == "dragon" else POSES_INSPECTOR_ENEMIGOS.duplicate()
	if not _inspector_poses_enemigo_activas.has(_inspector_pose_enemigo_actual):
		_inspector_pose_enemigo_actual = "Reposo"
	if _inspector_enemy_pose_selector != null:
		_inspector_enemy_pose_selector.clear()
		for p_nom: String in _inspector_poses_enemigo_activas:
			_inspector_enemy_pose_selector.add_item(p_nom)
		var idx_p: int = _inspector_poses_enemigo_activas.find(_inspector_pose_enemigo_actual)
		_inspector_enemy_pose_selector.select(maxi(0, idx_p))

	_inspector_zoom_default_actual = clampf(float(entrada.get("zoom_default", 2.8)), 1.15, 7.80)
	_inspector_target_y_default_actual = _obtener_target_y_enemigo_inspector(id_enemigo)
	_inspector_zoom = _inspector_zoom_default_actual
	_inspector_target_y = _inspector_target_y_default_actual
	_inspector_pitch = deg_to_rad(10.0) if (stats_enemigo != null and stats_enemigo.categoria >= 4) else 0.0
	_actualizar_camara_inspector()

	_actualizar_ficha_tecnica_enemigo_inspector(entrada, stats_enemigo)
	aplicar_pose_enemigo_inspector(_inspector_pose_enemigo_actual)


func aplicar_pose_enemigo_inspector(nombre_pose: String) -> void:
	if not _inspector_poses_enemigo_activas.has(nombre_pose):
		return
	_inspector_pose_enemigo_actual = nombre_pose
	_inspector_tiempo_pose = 0.0
	if _inspector_enemy_pose_selector != null:
		var idx_p: int = _inspector_poses_enemigo_activas.find(nombre_pose)
		if idx_p >= 0 and idx_p < _inspector_enemy_pose_selector.item_count:
			_inspector_enemy_pose_selector.select(idx_p)
	if _inspector_enemigo_instancia != null and is_instance_valid(_inspector_enemigo_instancia):
		_inspector_enemigo_instancia.actualizar_pose_inspeccion_ui(_inspector_pose_enemigo_actual, 0.0)


func _on_inspector_enemy_selected(indice: int) -> void:
	if indice >= 0 and indice < _inspector_enemigos_filtrados.size():
		seleccionar_enemigo_inspector(str(_inspector_enemigos_filtrados[indice].get("clave", "gnomos")))


func _on_inspector_enemy_pose_selected(indice: int) -> void:
	if indice >= 0 and indice < _inspector_poses_enemigo_activas.size():
		aplicar_pose_enemigo_inspector(_inspector_poses_enemigo_activas[indice])


func _actualizar_ficha_tecnica_enemigo_inspector(entrada: Dictionary, st: EnemyStats) -> void:
	if _inspector_titulo_ficha_label != null:
		_inspector_titulo_ficha_label.text = "FICHA DEL BESTIARIO (GDD)"
	if _inspector_titulo_arma_label != null:
		_inspector_titulo_arma_label.text = "COMPORTAMIENTO Y ROL TÁCTICO"

	if st == null:
		return

	var bioma_txt: String = "Montañas" if st.bioma == "Montanas" else ("Volcán" if st.bioma == "Volcan" else st.bioma)
	var cat_desc: String = "Enjambre"
	match st.categoria:
		2:
			cat_desc = "Táctico / Apoyo"
		3:
			cat_desc = "Pesado / Élite"
		4:
			cat_desc = "Jefe de Ronda 10"
	var tipo_ataque_txt: String = "Pesado (rompe bloqueo estándar)" if st.ataque_es_pesado else "Normal (bloqueable)"
	var agarre_txt: String = "Inmune al agarre" if st.inmune_agarre else ("Costo %.0f EP" % st.costo_agarre_energia)
	var rol_txt: String = str(entrada.get("rol", st.rol)).capitalize()

	if _inspector_etiqueta_ficha != null:
		_inspector_etiqueta_ficha.text = "• Criatura: %s (%s)\n• Bioma: %s  |  Categoría %d (%s)\n• Vida base: %d HP  |  Daño base: %.0f\n• Velocidad: %.1f m/s  |  XP base: %d XP\n• Resistencia a Parry: %d%%\n• Agarre (Bárbaro): %s\n• Tipo de ataque: %s" % [
			st.nombre,
			rol_txt,
			bioma_txt,
			st.categoria,
			cat_desc,
			roundi(st.vida_base),
			st.dano_base,
			st.velocidad_movimiento,
			st.xp_base,
			roundi(st.resistencia_parry * 100.0),
			agarre_txt,
			tipo_ataque_txt,
		]

	if _inspector_etiqueta_arma != null:
		var notas_rol: String = "Unidad estándar de incursión con ventana de parry visible (0.35 s)."
		match str(entrada.get("clave", "")):
			"gnomos":
				notas_rol = "Enjambre ágil del Bosque. Ejecuta saltos abalanzados entre 2.5 m y 4.5 m."
			"goblins_tirador":
				notas_rol = "Hostiga desde 8–14 m arrojando jabalinas y manteniendo distancia táctica."
			"goblins_ingeniero":
				notas_rol = "Erige Chozas de Goblins (140 HP) que potencian aliados (+20%) y generan refuerzos."
			"arboles_vivientes":
				notas_rol = "Coloso pesado con telégrafo de 0.60 s y golpes devastadores en área."
			"brujo":
				notas_rol = "Mago de apoyo que lanza proyectiles pesados y emite pulsos de +25% a aliados cercanos."
			"dragon":
				notas_rol = "Jefe del Bosque: alterna 20 s de vuelo incendiario (fuego amigo a enemigos) con 8 s en tierra."
			"golemitas_hielo":
				notas_rol = "Enjambre cristalino que alerta a aliados cercanos al detectar al héroe."
			"enanos_ballestero":
				notas_rol = "Dispara virotes de ballesta desde media distancia cubriendo a la vanguardia."
			"enanos_ingeniero":
				notas_rol = "Construye Mini Minas (150 HP) que refuerzan escuadrones de enanos (+25%)."
			"wendigo":
				notas_rol = "Se camufla cerca de arbustos nevados y embosca con proyectiles pesados arcanos."
			"yeti":
				notas_rol = "Ciclo de Frenesí (6 s, +45% vel / +50% cadencia, hostilidad colateral) seguido de 4 s Exhausto."
			"golem_hielo":
				notas_rol = "Jefe de Montañas: espinas de hielo en línea (8 m), rocas con charcos resbaladizos, arroja esbirros y embestida rodatoria."
			"cangrejo_magma":
				notas_rol = "Inmune a la lava. Persecución implacable con caparazón incandescente."
			"esqueletos_tirador":
				notas_rol = "Arroja huesos a distancia mientras evita lagos y ríos de lava."
			"esqueletos_ingeniero":
				notas_rol = "Invoca Pilas de Huesos que otorgan aura y reaniman esqueletos."
			"wyrm_magma":
				notas_rol = "Serpiente levitante resistente al calor que escupe lava y embiste a gran velocidad."
			"the_reaper":
				notas_rol = "Espectro letal que se teletransporta en humo negro, lanza calaveras explosivas y apoya aliados."
			"serpiente_esqueletica_gigante":
				notas_rol = "Jefe del Volcán: ráfagas de fuego, mordida con parry sobre plataforma (6 s stun) y nado bajo lava destruyendo plataformas."
		_inspector_etiqueta_arma.text = notas_rol


func seleccionar_clase_inspector(clase: String) -> void:
	if not CLASES_JUGABLES.has(clase):
		return
	_limpiar_enemigo_inspector()
	if _inspector_modo_actual != "heroes":
		_inspector_modo_actual = "heroes"
		_actualizar_estilo_tabs_inspector()
	_inspector_zoom_default_actual = 2.65
	_inspector_target_y_default_actual = 0.95
	if _inspector_titulo_ficha_label != null:
		_inspector_titulo_ficha_label.text = "FICHA TÉCNICA (GDD)"
	if _inspector_titulo_arma_label != null:
		_inspector_titulo_arma_label.text = "ESTADÍSTICAS DEL ARMA"
	_inspector_clase_actual = clase

	for clave_var: Variant in _inspector_botones_clase.keys():
		var clave_str: String = str(clave_var)
		var btn: Button = _inspector_botones_clase[clave_var] as Button
		if btn != null:
			btn.button_pressed = (clave_str == clase)

	if _inspector_modelo_glb != null and is_instance_valid(_inspector_modelo_glb):
		if _inspector_modelo_glb.get_parent() != null:
			_inspector_modelo_glb.get_parent().remove_child(_inspector_modelo_glb)
		_inspector_modelo_glb.queue_free()
		_inspector_modelo_glb = null

	if _inspector_model_pivot != null:
		_inspector_modelo_glb = PlayerBase.instanciar_modelo_glb_clase(clase, 1.78)
		if _inspector_modelo_glb != null:
			_inspector_modelo_glb.position = Vector3.ZERO
			_inspector_modelo_glb.scale = Vector3.ONE
			_inspector_model_pivot.add_child(_inspector_modelo_glb)

	_inspector_armas_clase_ids = CombatDatabase.obtener_armas_por_clase(clase)
	var stats_clase: Dictionary = CombatDatabase.obtener_stats_clase(clase)
	var arma_inicial: String = str(stats_clase.get("arma_principal_inicial", ""))
	if arma_inicial.is_empty() and not _inspector_armas_clase_ids.is_empty():
		arma_inicial = _inspector_armas_clase_ids[0]

	if _inspector_weapon_selector != null:
		_inspector_weapon_selector.clear()
		var idx_inicial: int = 0
		for i: int in range(_inspector_armas_clase_ids.size()):
			var id_a: String = _inspector_armas_clase_ids[i]
			var cfg_a: Dictionary = CombatDatabase.CATALOGO_ARMAS.get(id_a, {}) as Dictionary
			var nom_a: String = str(cfg_a.get("nombre", id_a))
			_inspector_weapon_selector.add_item(nom_a)
			if id_a == arma_inicial:
				idx_inicial = i
		if _inspector_weapon_selector.item_count > 0:
			_inspector_weapon_selector.select(idx_inicial)

	seleccionar_arma_inspector(arma_inicial)
	_actualizar_ficha_tecnica_inspector()


func seleccionar_arma_inspector(id_arma: String) -> void:
	if id_arma.is_empty():
		return
	_inspector_arma_id_actual = id_arma

	if _inspector_weapon_selector != null:
		var idx_buscado: int = _inspector_armas_clase_ids.find(id_arma)
		if idx_buscado >= 0 and idx_buscado < _inspector_weapon_selector.item_count:
			_inspector_weapon_selector.select(idx_buscado)

	if _inspector_weapon_right != null:
		for c: Node in _inspector_weapon_right.get_children():
			_inspector_weapon_right.remove_child(c)
			c.queue_free()
	if _inspector_weapon_left != null:
		for c: Node in _inspector_weapon_left.get_children():
			_inspector_weapon_left.remove_child(c)
			c.queue_free()

	var arma_data: WeaponData = CombatDatabase.crear_arma(id_arma)
	if arma_data == null:
		return

	if _inspector_weapon_right != null:
		_inspector_weapon_right.visible = true
		_inspector_weapon_right.scale = Vector3.ONE * (0.64 if id_arma == "manos_agarre" else 0.74)
		_inspector_weapon_right.add_child(PlayerBase.crear_malla_arma_procedural(arma_data))

	if _inspector_weapon_left != null:
		if _inspector_clase_actual == "Caballero":
			var con_escudo: bool = (
				(arma_data.usa_escudo or id_arma in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"])
				and id_arma != "claymore"
				and not bool(arma_data.parametros_especiales.get("deshabilita_escudo", false))
			)
			if con_escudo:
				_inspector_weapon_left.visible = true
				_inspector_weapon_left.scale = Vector3.ONE * 0.76
				_inspector_weapon_left.add_child(PlayerBase.crear_malla_escudo_procedural(arma_data))
			else:
				_inspector_weapon_left.visible = false
		elif _inspector_clase_actual == "Barbaro":
			if id_arma == "dos_hachas":
				_inspector_weapon_left.visible = true
				_inspector_weapon_left.scale = Vector3.ONE * 0.72
				_inspector_weapon_left.add_child(PlayerBase.crear_malla_arma_procedural("dos_hachas_izq", "Hacha Izquierda"))
			elif id_arma == "manos_agarre":
				_inspector_weapon_left.visible = true
				_inspector_weapon_left.scale = Vector3.ONE * 0.64
				_inspector_weapon_left.add_child(PlayerBase.crear_malla_arma_procedural("manos_agarre_izq", "Guantelete Izquierdo"))
			else:
				_inspector_weapon_left.visible = false
		elif _inspector_clase_actual == "Hechicero" and id_arma == "manos_piroquinesis":
			_inspector_weapon_left.visible = true
			_inspector_weapon_left.scale = Vector3.ONE * 0.70
			_inspector_weapon_left.add_child(PlayerBase.crear_malla_arma_procedural(arma_data))
		else:
			_inspector_weapon_left.visible = false

	_actualizar_ficha_tecnica_inspector()
	_actualizar_pose_inspector(0.0)


func aplicar_pose_inspector(nombre_pose: String) -> void:
	if not POSES_INSPECTOR.has(nombre_pose):
		return
	_inspector_pose_actual = nombre_pose
	_inspector_tiempo_pose = 0.0
	if _inspector_pose_selector != null:
		var idx: int = POSES_INSPECTOR.find(nombre_pose)
		if idx >= 0 and idx < _inspector_pose_selector.item_count:
			_inspector_pose_selector.select(idx)
	_actualizar_pose_inspector(0.0)


func ajustar_zoom_inspector(delta_zoom: float) -> void:
	_inspector_zoom = clampf(_inspector_zoom + delta_zoom, 1.15, 7.80)
	_actualizar_camara_inspector()


func rotar_vista_inspector(delta_yaw: float, delta_pitch: float = 0.0) -> void:
	_inspector_yaw = wrapf(_inspector_yaw + delta_yaw, -PI, PI)
	_inspector_pitch = clampf(_inspector_pitch + delta_pitch, deg_to_rad(-30.0), deg_to_rad(42.0))
	_actualizar_camara_inspector()


func desplazar_encuadre_inspector(delta_y: float) -> void:
	_inspector_target_y = clampf(_inspector_target_y + delta_y, 0.35, 3.20)
	_actualizar_camara_inspector()


func alternar_giro_automatico_inspector(activo: bool) -> void:
	_inspector_giro_automatico = activo
	if _inspector_boton_turntable != null:
		_inspector_boton_turntable.button_pressed = activo
		_inspector_boton_turntable.text = "Giro automático: ON" if activo else "Giro automático: OFF"


func restablecer_vista_inspector() -> void:
	_inspector_yaw = 0.0
	_inspector_pitch = 0.0
	if _inspector_modo_actual == "enemigos":
		_inspector_target_y = _inspector_target_y_default_actual
		_inspector_zoom = _inspector_zoom_default_actual
	else:
		_inspector_target_y = 0.95
		_inspector_zoom = 2.65
	_actualizar_camara_inspector()


func alternar_iluminacion_inspector() -> void:
	_inspector_preset_luz_idx = (_inspector_preset_luz_idx + 1) % PRESETS_ILUMINACION_INSPECTOR.size()
	_aplicar_iluminacion_inspector()


func _aplicar_iluminacion_inspector() -> void:
	var nombre_preset: String = PRESETS_ILUMINACION_INSPECTOR[_inspector_preset_luz_idx]
	if _inspector_boton_iluminacion != null:
		_inspector_boton_iluminacion.text = "Luz: %s" % nombre_preset
	if _inspector_luz_clave == null or _inspector_luz_relleno == null or _inspector_luz_contraluz == null:
		return

	match nombre_preset:
		"Antorcha cálida":
			_inspector_luz_clave.light_color = Color(1.0, 0.72, 0.42, 1.0)
			_inspector_luz_clave.light_energy = 1.45
			_inspector_luz_relleno.light_color = Color(1.0, 0.56, 0.22, 1.0)
			_inspector_luz_relleno.light_energy = 1.45
			_inspector_luz_contraluz.light_color = Color(0.95, 0.32, 0.14, 1.0)
			_inspector_luz_contraluz.light_energy = 1.35
			if _inspector_sky_mat != null:
				_inspector_sky_mat.sky_top_color = Color(0.10, 0.04, 0.03, 1.0)
				_inspector_sky_mat.sky_horizon_color = Color(0.24, 0.11, 0.06, 1.0)
			if _inspector_environment != null:
				_inspector_environment.ambient_light_color = Color(0.45, 0.26, 0.16, 1.0)
		"Noche lunar":
			_inspector_luz_clave.light_color = Color(0.68, 0.80, 1.0, 1.0)
			_inspector_luz_clave.light_energy = 1.25
			_inspector_luz_relleno.light_color = Color(0.36, 0.48, 0.86, 1.0)
			_inspector_luz_relleno.light_energy = 1.15
			_inspector_luz_contraluz.light_color = Color(0.55, 0.88, 1.0, 1.0)
			_inspector_luz_contraluz.light_energy = 1.45
			if _inspector_sky_mat != null:
				_inspector_sky_mat.sky_top_color = Color(0.02, 0.04, 0.11, 1.0)
				_inspector_sky_mat.sky_horizon_color = Color(0.08, 0.12, 0.24, 1.0)
			if _inspector_environment != null:
				_inspector_environment.ambient_light_color = Color(0.20, 0.26, 0.44, 1.0)
		_:
			_inspector_luz_clave.light_color = Color(1.0, 0.97, 0.92, 1.0)
			_inspector_luz_clave.light_energy = 1.35
			_inspector_luz_relleno.light_color = Color(0.62, 0.74, 0.95, 1.0)
			_inspector_luz_relleno.light_energy = 1.10
			_inspector_luz_contraluz.light_color = Color(1.0, 0.86, 0.56, 1.0)
			_inspector_luz_contraluz.light_energy = 1.25
			if _inspector_sky_mat != null:
				_inspector_sky_mat.sky_top_color = Color(0.06, 0.08, 0.14, 1.0)
				_inspector_sky_mat.sky_horizon_color = Color(0.14, 0.13, 0.18, 1.0)
			if _inspector_environment != null:
				_inspector_environment.ambient_light_color = Color(0.32, 0.34, 0.42, 1.0)


func _actualizar_camara_inspector() -> void:
	if _inspector_camera_rig != null:
		_inspector_camera_rig.position = Vector3(0.0, _inspector_target_y, 0.0)
		_inspector_camera_rig.rotation = Vector3(-_inspector_pitch, _inspector_yaw, 0.0)
	if _inspector_camera != null:
		_inspector_camera.position = Vector3(0.0, 0.0, _inspector_zoom)


func _on_inspector_viewport_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var ev_btn: InputEventMouseButton = event as InputEventMouseButton
		match ev_btn.button_index:
			MOUSE_BUTTON_LEFT:
				_inspector_arrastrando_rotar = ev_btn.pressed
			MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				_inspector_arrastrando_encuadre = ev_btn.pressed
			MOUSE_BUTTON_WHEEL_UP:
				if ev_btn.pressed:
					ajustar_zoom_inspector(-0.22)
			MOUSE_BUTTON_WHEEL_DOWN:
				if ev_btn.pressed:
					ajustar_zoom_inspector(0.22)
	elif event is InputEventMouseMotion:
		var ev_mot: InputEventMouseMotion = event as InputEventMouseMotion
		if _inspector_arrastrando_rotar:
			rotar_vista_inspector(-ev_mot.relative.x * 0.010, ev_mot.relative.y * 0.008)
		if _inspector_arrastrando_encuadre:
			desplazar_encuadre_inspector(ev_mot.relative.y * 0.004)


func _on_inspector_weapon_selected(indice: int) -> void:
	if indice >= 0 and indice < _inspector_armas_clase_ids.size():
		seleccionar_arma_inspector(_inspector_armas_clase_ids[indice])


func _on_inspector_pose_selected(indice: int) -> void:
	if indice >= 0 and indice < POSES_INSPECTOR.size():
		aplicar_pose_inspector(POSES_INSPECTOR[indice])


func _actualizar_ficha_tecnica_inspector() -> void:
	var stats: Dictionary = CombatDatabase.obtener_stats_clase(_inspector_clase_actual)
	var tipo_recurso: String = str(stats.get("tipo_recurso", "Mana"))
	var max_rec: int = roundi(float(stats.get("max_recurso_especial", 100.0)))
	var texto_recurso: String = "Maná: %d (Regen %.1f/s)" % [max_rec, float(stats.get("regen_mana", 0.0))]
	if tipo_recurso == "Rabia":
		texto_recurso = "Rabia: 0-%d (Modo Berserker)" % max_rec

	if _inspector_etiqueta_ficha != null:
		_inspector_etiqueta_ficha.text = "%s\n\n• Vida: %d HP  |  Energía: %d\n• %s\n• Velocidad: %.1f m/s  |  Mult. Ataque: %sx\n• Defensa base: %d%%  |  Regen. Salud: %.1f HP/s\n• Cargas de Dash: %d" % [
			str(DESCRIPCIONES_CLASE.get(_inspector_clase_actual, "")),
			roundi(float(stats.get("vida", 100.0))),
			roundi(float(stats.get("energia", 100.0))),
			texto_recurso,
			float(stats.get("velocidad", 5.0)),
			_formatear_multiplicador(float(stats.get("mult_ataque", 1.0))),
			roundi(float(stats.get("defensa", 0.0)) * 100.0),
			float(stats.get("regen_salud", 1.0)),
			int(stats.get("cargas_dash", 2)),
		]

	var cfg_arma: Dictionary = CombatDatabase.CATALOGO_ARMAS.get(_inspector_arma_id_actual, {}) as Dictionary
	if _inspector_etiqueta_arma != null:
		var costo: float = float(cfg_arma.get("costo_recurso", 0.0))
		var recurso_arma: String = str(cfg_arma.get("tipo_recurso", "Energia"))
		var usa_esc: String = "Sí (Mitiga %d%%)" % roundi(float(cfg_arma.get("mitigacion_bloqueo", 0.0)) * 100.0) if bool(cfg_arma.get("usa_escudo", false)) else "No"
		_inspector_etiqueta_arma.text = "• Arma: %s\n• Slot: %s  |  Daño base: %.1f\n• Cadencia: %.2f atq/s\n• Recurso: %s (Costo: %.0f)\n• Escudo: %s" % [
			str(cfg_arma.get("nombre", _inspector_arma_id_actual)),
			str(cfg_arma.get("slot", "Principal")),
			float(cfg_arma.get("dano_base", 0.0)),
			float(cfg_arma.get("velocidad_ataque", 1.0)),
			recurso_arma,
			costo,
			usa_esc,
		]


func _actualizar_pose_inspector(delta: float) -> void:
	if _inspector_modo_actual == "enemigos":
		_inspector_tiempo_pose += maxf(0.0, delta)
		if _inspector_enemigo_instancia != null and is_instance_valid(_inspector_enemigo_instancia):
			_inspector_enemigo_instancia.actualizar_pose_inspeccion_ui(_inspector_pose_enemigo_actual, _inspector_tiempo_pose)
		return

	if _inspector_modelo_glb == null or not is_instance_valid(_inspector_modelo_glb):
		return

	_inspector_tiempo_pose += maxf(0.0, delta)
	var t: float = _inspector_tiempo_pose

	var walk_phase: float = 0.0
	var walk_amount: float = 0.0
	var slide_amount: float = 0.0
	var breathe_phase: float = fmod(t * 2.4, TAU)
	var torso_twist: float = 0.0
	var torso_pitch: float = 0.0
	var rot_der: Vector3 = Vector3(0.56, -0.25, -0.72)
	var rot_izq: Vector3 = Vector3(0.46, 0.28, 0.72)
	var pos_modelo: Vector3 = Vector3.ZERO
	var rot_modelo: Vector3 = Vector3.ZERO
	var peso_bloqueo: float = 0.0
	var es_victoria: bool = false

	var id_arma: String = _inspector_arma_id_actual
	var es_dos_manos: bool = id_arma in ["claymore", "martillo_dos_manos"]
	var es_arma_rango_o_baston: bool = id_arma in ["arco_normal", "ballesta", "baston_magico", "varita", "libro_magico", "manos_piroquinesis", "bombas"]

	match _inspector_pose_actual:
		"Correr":
			walk_phase = fmod(t * 10.5 + 0.65, TAU)
			walk_amount = 1.15
			torso_pitch = -0.10
			var swing_c: float = sin(walk_phase) * 0.42
			rot_der.x += swing_c
			rot_izq.x -= swing_c
			pos_modelo.y = absf(cos(walk_phase)) * 0.035
			rot_modelo.x = -0.08
		"Ataque":
			var fase_atq: float = fmod(t * 3.8 + 0.45, PI)
			var onda_atq: float = sin(fase_atq)
			if _inspector_clase_actual == "Hechicero":
				rot_der += Vector3(1.25 * onda_atq, 0.15 * onda_atq, 0.45 * onda_atq)
				rot_izq += Vector3(0.52 * onda_atq, -0.14 * onda_atq, -0.18 * onda_atq)
				torso_pitch = 0.08 * onda_atq
			else:
				rot_der += Vector3(1.18 * onda_atq, -0.72 * onda_atq, 0.34 * onda_atq)
				torso_twist = -0.38 * onda_atq
				torso_pitch = -0.16 * onda_atq
				if es_dos_manos:
					rot_izq += Vector3(0.75 * onda_atq, -0.45 * onda_atq, -0.22 * onda_atq)
		"Bloqueo":
			peso_bloqueo = 1.0
			rot_izq = Vector3(1.18, 0.52, 0.58)
			rot_der = Vector3(0.92, -0.34, -0.66)
			torso_twist = 0.18
		"Deslizamiento":
			slide_amount = 1.0
			rot_der = Vector3(0.28, -0.45, -0.82)
			rot_izq = Vector3(0.88, 0.42, 0.58)
			torso_pitch = -0.26
			torso_twist = 0.28
			pos_modelo = PlayerBase.OFFSET_POS_MODELO_DESLIZAMIENTO
			rot_modelo = Vector3(
				PlayerBase.PITCH_MODELO_DESLIZAMIENTO_RAD,
				PlayerBase.YAW_PERFIL_DESLIZAMIENTO_RAD,
				PlayerBase.ROLL_MODELO_DESLIZAMIENTO_RAD
			)
		"Victoria":
			es_victoria = true
			rot_der = Vector3(2.35, -0.15, -0.62)
			rot_izq = Vector3(0.48, 0.30, 0.72)
			torso_pitch = 0.08
		_:
			var resp: float = sin(breathe_phase) * 0.03
			rot_der.z -= resp * 0.5
			rot_izq.z += resp * 0.5
			if es_dos_manos:
				rot_izq = rot_izq.lerp(Vector3(0.68, 0.46, 0.62), 0.7)

	var es_rig_articulado: bool = bool(_inspector_modelo_glb.get_meta("es_rig_articulado_heroe", false))
	_inspector_modelo_glb.scale = Vector3.ONE
	if es_rig_articulado:
		_inspector_modelo_glb.position = Vector3.ZERO
		_inspector_modelo_glb.rotation = Vector3.ZERO
	else:
		_inspector_modelo_glb.position = pos_modelo
		_inspector_modelo_glb.rotation = rot_modelo

	PlayerBase.aplicar_pose_modelo_glb(_inspector_modelo_glb, {
		"walk_phase": walk_phase,
		"walk_amount": walk_amount,
		"air_amount": 0.0,
		"slide_amount": slide_amount,
		"breathe_phase": breathe_phase,
		"torso_twist": torso_twist,
		"torso_pitch": torso_pitch,
		"right_arm_rot": rot_der,
		"left_arm_rot": rot_izq,
		"bloqueo_amount": peso_bloqueo,
	})

	var tamano_var: Variant = _inspector_modelo_glb.get_meta("aabb_normalizado_size", Vector3(1.74, 1.78, 0.52))
	var tamano_glb: Vector3 = tamano_var if tamano_var is Vector3 else Vector3(1.74, 1.78, 0.52)
	var xform_modelo: Transform3D = _inspector_modelo_glb.transform
	var basis_modelo: Basis = xform_modelo.basis.orthonormalized()
	var descenso_slide_y: float = 0.0 if es_rig_articulado else (0.10 * tamano_glb.y * slide_amount)

	if _inspector_weapon_right != null and _inspector_weapon_right.visible:
		if es_rig_articulado:
			var xform_mano_der: Transform3D = PlayerBase.obtener_transform_mano_rig(_inspector_modelo_glb, true)
			_inspector_weapon_right.position = (xform_modelo * xform_mano_der).origin
		else:
			var offset_der: float = 0.28 if id_arma == "manos_agarre" else 0.0
			var pos_mano_der: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
				true,
				rot_der,
				torso_twist,
				torso_pitch,
				tamano_glb,
				offset_der
			)
			pos_mano_der.y -= descenso_slide_y
			_inspector_weapon_right.position = xform_modelo * pos_mano_der
		if slide_amount > 0.5:
			_inspector_weapon_right.rotation = (
				Vector3(deg_to_rad(-55.0), deg_to_rad(-10.0), deg_to_rad(8.0))
				if es_arma_rango_o_baston
				else Vector3(deg_to_rad(-108.0), deg_to_rad(-34.0), deg_to_rad(18.0))
			)
		elif es_victoria:
			_inspector_weapon_right.rotation = Vector3(deg_to_rad(-18.0), deg_to_rad(-10.0), deg_to_rad(-10.0))
		else:
			var rot_base_der: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_arma)
			var delta_hombro_deg: float = rad_to_deg(rot_der.x - 0.56) * 0.45
			var rot_local_der_rad: Vector3 = Vector3(
				deg_to_rad(clampf(rot_base_der.x - delta_hombro_deg, -112.0, -8.0 if id_arma == "ballesta" else -38.0)),
				deg_to_rad(rot_base_der.y + rad_to_deg(torso_twist) * 0.75 + rad_to_deg(rot_der.y + 0.25) * 0.45),
				deg_to_rad(rot_base_der.z + rad_to_deg(rot_der.z + 0.72) * 0.35)
			)
			_inspector_weapon_right.rotation = (basis_modelo * Basis.from_euler(rot_local_der_rad)).get_euler()

	if _inspector_weapon_left != null and _inspector_weapon_left.visible:
		var es_dual_izq: bool = id_arma in ["dos_hachas", "manos_agarre", "manos_piroquinesis"]
		if es_rig_articulado:
			var xform_mano_izq: Transform3D = PlayerBase.obtener_transform_mano_rig(_inspector_modelo_glb, false)
			_inspector_weapon_left.position = (xform_modelo * xform_mano_izq).origin
		else:
			var offset_izq: float = 0.0 if id_arma in ["dos_hachas", "manos_piroquinesis"] else (0.28 if id_arma == "manos_agarre" else 0.48)
			var pos_mano_izq: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
				false,
				rot_izq,
				torso_twist,
				torso_pitch,
				tamano_glb,
				offset_izq
			)
			pos_mano_izq.y -= descenso_slide_y
			_inspector_weapon_left.position = xform_modelo * pos_mano_izq
		if es_dual_izq:
			if slide_amount > 0.5:
				_inspector_weapon_left.rotation = Vector3(deg_to_rad(-88.0), deg_to_rad(28.0), deg_to_rad(-14.0))
			else:
				var rot_base_izq: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_arma)
				var rot_local_izq_rad: Vector3 = Vector3(
					deg_to_rad(clampf(rot_base_izq.x - rad_to_deg(rot_izq.x - 0.46) * 0.45, -112.0, -38.0)),
					deg_to_rad(-rot_base_izq.y + rad_to_deg(torso_twist) * 0.75),
					deg_to_rad(-rot_base_izq.z)
				)
				_inspector_weapon_left.rotation = (basis_modelo * Basis.from_euler(rot_local_izq_rad)).get_euler()
		else:
			if slide_amount > 0.5:
				_inspector_weapon_left.rotation = Vector3(deg_to_rad(-6.0), deg_to_rad(22.0), deg_to_rad(-10.0))
			else:
				var rot_escudo_deg: Vector3 = Vector3(-8.0, 52.0, -8.0).lerp(Vector3(-4.0, 10.0, -4.0), peso_bloqueo)
				var rot_local_esc_rad: Vector3 = Vector3(deg_to_rad(rot_escudo_deg.x), deg_to_rad(rot_escudo_deg.y), deg_to_rad(rot_escudo_deg.z))
				_inspector_weapon_left.rotation = (basis_modelo * Basis.from_euler(rot_local_esc_rad)).get_euler()
