class_name MuseumScene
extends Node3D
## Escena 3D del Museo de Partidas (Salón de la Fama): galería medieval extensible (>= 40 m) con antorchas optimizadas para gl_compatibility, atril de ordenamiento y HUD de telemetría de 3 bloques.

const RUTA_PODIO_MUSEO: String = "res://scenes/levels/MuseumPodium.tscn"

const LONGITUD_MINIMA_GALERIA: float = 40.0
const ANCHO_GALERIA: float = 16.0
const ALTURA_GALERIA: float = 8.0
const Z_ENTRADA_GALERIA: float = 4.0
const Z_PRIMER_PODIO: float = -8.5
const ESPACIADO_FILAS_PODIOS: float = 6.5
const X_FILA_PODIO: float = 3.8
const ESPACIADO_COLUMNAS_M: float = 8.0
const MAX_LUCES_ANTORCHA_OPENGL: int = 6

const COLORES_INSIGNIA_HECHIZO: Dictionary = {
	"curacion": Color(0.24, 0.86, 0.42, 1.0),
	"bola_fuego": Color(0.98, 0.42, 0.12, 1.0),
	"rafaga_viento": Color(0.58, 0.92, 0.88, 1.0),
	"escudo_temporal": Color(0.36, 0.68, 0.98, 1.0),
	"aumento_velocidad": Color(0.98, 0.86, 0.26, 1.0),
	"explosion_helada": Color(0.44, 0.86, 1.0, 1.0),
	"invocacion_menor": Color(0.72, 0.42, 0.96, 1.0),
	"pulso_sagrado": Color(1.0, 0.92, 0.52, 1.0),
	"caida_rayos": Color(0.32, 0.76, 1.0, 1.0),
}


# ============================================================================
# CLASE INTERNA: ATRIL DE ORDENAMIENTO INTERACTUABLE (GRUPO "interactables")
# ============================================================================

class SortingLecternInteractable extends StaticBody3D:
	var escena_museo: MuseumScene = null

	func _ready() -> void:
		if not is_in_group(SignalBus.GRUPO_INTERACTABLES):
			add_to_group(SignalBus.GRUPO_INTERACTABLES)

	@warning_ignore("unused_parameter")
	func interactuar(_jugador: Node = null) -> void:
		if escena_museo != null and is_instance_valid(escena_museo):
			AudioManager.reproducir_sfx_3d("sfx_lectern_toggle", global_position)
			escena_museo.alternar_modo_ordenamiento()


# ============================================================================
# PROPIEDADES Y REFERENCIAS DE ESCENA
# ============================================================================

@export var instanciar_jugador_automaticamente: bool = true
@export var ordenar_por_xp_inicial: bool = true

@onready var arquitectura_galeria: Node3D = $GalleryArchitecture
@onready var cuerpo_suelo: StaticBody3D = $GalleryArchitecture/FloorBody
@onready var colision_suelo: CollisionShape3D = $GalleryArchitecture/FloorBody/FloorCollision
@onready var malla_suelo: MeshInstance3D = $GalleryArchitecture/FloorBody/FloorMesh
@onready var malla_alfombra: MeshInstance3D = $GalleryArchitecture/FloorBody/CarpetRunnerMesh
@onready var cuerpo_techo: StaticBody3D = $GalleryArchitecture/CeilingBody
@onready var colision_techo: CollisionShape3D = $GalleryArchitecture/CeilingBody/CeilingCollision
@onready var malla_techo: MeshInstance3D = $GalleryArchitecture/CeilingBody/CeilingMesh
@onready var pared_oeste: StaticBody3D = $GalleryArchitecture/WestWallBody
@onready var colision_pared_oeste: CollisionShape3D = $GalleryArchitecture/WestWallBody/WallCollision
@onready var malla_pared_oeste: MeshInstance3D = $GalleryArchitecture/WestWallBody/WallMesh
@onready var pared_este: StaticBody3D = $GalleryArchitecture/EastWallBody
@onready var colision_pared_este: CollisionShape3D = $GalleryArchitecture/EastWallBody/WallCollision
@onready var malla_pared_este: MeshInstance3D = $GalleryArchitecture/EastWallBody/WallMesh
@onready var pared_entrada_sur: StaticBody3D = $GalleryArchitecture/SouthEntranceWallBody
@onready var pared_fondo_norte: StaticBody3D = $GalleryArchitecture/NorthEndWallBody
@onready var contenedor_columnas: Node3D = $GalleryArchitecture/ColumnsContainer
@onready var contenedor_antorchas: Node3D = $GalleryArchitecture/TorchesContainer

@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var atril_ordenamiento: StaticBody3D = $SortingLectern
@onready var etiqueta_atril_3d: Label3D = $SortingLectern/LecternLabel3D
@onready var pedestal_galeria_vacia: Node3D = $EmptyHallPedestal
@onready var etiqueta_galeria_vacia_3d: Label3D = $EmptyHallPedestal/EmptyHallLabel3D
@onready var contenedor_podios: Node3D = $PodiumsContainer

@onready var capa_hud_inspeccion: CanvasLayer = $InspectionHUDLayer
@onready var etiqueta_modo_orden_hud: Label = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/SortModeStatusLabel
@onready var boton_alternar_orden_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/SortToggleButton
@onready var boton_demo_vacio_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/PreviewDemoButton
@onready var boton_volver_menu_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/ReturnToMainMenuButton
@onready var etiqueta_aviso_proximidad: Label = $InspectionHUDLayer/ProximityPromptLabel
@onready var panel_inspeccion: PanelContainer = $InspectionHUDLayer/InspectionPanel
@onready var etiqueta_titulo_panel: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/HeaderHBox/RunTitleLabel
@onready var boton_cerrar_panel: Button = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/HeaderHBox/CloseInspectionButton

# Bloque 1: Resumen de la incursión
@onready var etiqueta_resultado_incursion: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/ResultStatusLabel
@onready var etiqueta_mapa_jugado: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/MapValueLabel
@onready var etiqueta_dificultad_xp: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/DifficultyValueLabel
@onready var etiqueta_tiempo_total: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/DurationValueLabel

# Bloque 2: Progreso del personaje
@onready var etiqueta_clase_personaje: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/ClassValueLabel
@onready var etiqueta_nivel_final: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/LevelValueLabel
@onready var etiqueta_xp_total: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/TotalXPValueLabel
@onready var etiqueta_combo_maximo: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/MaxComboValueLabel
@onready var etiqueta_vida_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxHealthValueLabel
@onready var etiqueta_energia_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxStaminaValueLabel
@onready var etiqueta_titulo_recurso_esp: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/SpecialResourceTitleLabel
@onready var etiqueta_mana_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxManaValueLabel
@onready var etiqueta_mult_dano: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/DamageMultValueLabel
@onready var etiqueta_vidas_extra: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/ExtraLivesValueLabel

# Bloque 3: Arsenal y mejoras obtenidas
@onready var etiqueta_arma_principal_detalle: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/PrimaryWeaponDetailLabel
@onready var etiqueta_arma_secundaria_detalle: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/SecondaryWeaponDetailLabel
@onready var grilla_insignias_hechizos: GridContainer = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/SpellsBadgesGrid

var ordenar_por_xp: bool = true
var longitud_galeria_actual: float = LONGITUD_MINIMA_GALERIA
var panel_inspeccion_abierto: bool = false
var datos_inspeccion_actual: Dictionary = {}
var podios_instanciados: Array[MuseumPodium] = []
var jugador_instanciado: PlayerBase = null

var _escena_podio: PackedScene = null
var _podio_cercano_actual: MuseumPodium = null
var _frame_apertura_panel: int = -1
var _partidas_demostracion_temporales: Array[Dictionary] = []


func _ready() -> void:
	if ResourceLoader.exists(RUTA_PODIO_MUSEO):
		var recurso_podio: Resource = ResourceLoader.load(RUTA_PODIO_MUSEO)
		if recurso_podio is PackedScene:
			_escena_podio = recurso_podio

	ordenar_por_xp = ordenar_por_xp_inicial
	_inicializar_atril_ordenamiento()
	_conectar_senales_museo()
	_estilizar_hud_museo()

	if panel_inspeccion != null:
		panel_inspeccion.visible = false
	if etiqueta_aviso_proximidad != null:
		etiqueta_aviso_proximidad.visible = false

	reconstruir_podios(ordenar_por_xp)

	if instanciar_jugador_automaticamente:
		_asegurar_jugador_sin_enemigos()

	if find_child("PauseMenu", true, false) == null:
		var escena_pausa: PackedScene = load("res://scenes/main/PauseMenu.tscn")
		if escena_pausa != null:
			var menu_pausa: PauseMenu = escena_pausa.instantiate() as PauseMenu
			add_child(menu_pausa)

	AudioManager.reproducir_musica("bgm_museum_hall")


func _exit_tree() -> void:
	if SignalBus.podio_museo_inspeccionado.is_connected(_on_podio_museo_inspeccionado):
		SignalBus.podio_museo_inspeccionado.disconnect(_on_podio_museo_inspeccionado)


func _input(event: InputEvent) -> void:
	if not panel_inspeccion_abierto:
		return

	if Engine.get_process_frames() == _frame_apertura_panel:
		return

	if (
		event.is_action_pressed("cast_interact")
		or event.is_action_pressed("ui_cancel")
		or (InputMap.has_action("pause_menu") and event.is_action_pressed("pause_menu"))
	):
		cerrar_panel_inspeccion()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if panel_inspeccion_abierto:
		return

	# Permite alternar el ordenamiento también mediante tecla rápida (O) o interactuar por proximidad
	if event is InputEventKey:
		var ev_tecla: InputEventKey = event
		if ev_tecla.pressed and not ev_tecla.echo and ev_tecla.keycode == KEY_O:
			alternar_modo_ordenamiento()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("cast_interact") and _podio_cercano_actual != null:
		if is_instance_valid(_podio_cercano_actual):
			_podio_cercano_actual.interactuar(jugador_instanciado)
			get_viewport().set_input_as_handled()


# ============================================================================
# API PÚBLICA DEL MUSEO: PODIOS, ORDENAMIENTO Y HUD DE TELEMETRÍA
# ============================================================================

func reconstruir_podios(modo_orden_xp: bool) -> void:
	ordenar_por_xp = modo_orden_xp
	_podio_cercano_actual = null
	_limpiar_podios_existentes()

	var registros: Array[Dictionary] = _obtener_registros_ordenados(ordenar_por_xp)
	var cantidad_partidas: int = registros.size()
	var filas_necesarias: int = int(ceil(float(cantidad_partidas) / 2.0))

	longitud_galeria_actual = maxf(
		LONGITUD_MINIMA_GALERIA,
		18.0 + float(maxi(1, filas_necesarias)) * ESPACIADO_FILAS_PODIOS
	)
	_ajustar_arquitectura_galeria(longitud_galeria_actual)

	if pedestal_galeria_vacia != null:
		pedestal_galeria_vacia.visible = (cantidad_partidas == 0)
	if etiqueta_galeria_vacia_3d != null:
		etiqueta_galeria_vacia_3d.text = "Aún no hay incursiones registradas en el Salón de la Fama"
	if boton_demo_vacio_hud != null:
		boton_demo_vacio_hud.visible = (cantidad_partidas == 0)

	for indice: int in range(cantidad_partidas):
		var datos_run: Dictionary = registros[indice]
		var podio: MuseumPodium = _instanciar_podio_individual()
		if podio == null:
			continue

		var fila: int = int(indice / 2.0)
		var es_columna_izquierda: bool = ((indice % 2) == 0)
		var pos_x: float = -X_FILA_PODIO if es_columna_izquierda else X_FILA_PODIO
		var pos_z: float = Z_PRIMER_PODIO - float(fila) * ESPACIADO_FILAS_PODIOS

		podio.name = "MuseumPodium_%02d_%s" % [indice + 1, str(datos_run.get("id_partida", "run"))]
		contenedor_podios.add_child(podio)
		podio.position = Vector3(pos_x, 0.0, pos_z)
		podio.rotation_degrees = Vector3(0.0, -125.0 if es_columna_izquierda else 125.0, 0.0)
		podio.configurar_podio(datos_run)

		if not podio.proximidad_jugador_cambiada.is_connected(_on_podio_proximidad_cambiada):
			podio.proximidad_jugador_cambiada.connect(_on_podio_proximidad_cambiada)

		podios_instanciados.append(podio)

	_actualizar_textos_modo_ordenamiento(cantidad_partidas)
	_actualizar_aviso_proximidad_hud()


func alternar_modo_ordenamiento() -> void:
	reconstruir_podios(not ordenar_por_xp)


func mostrar_panel_inspeccion(datos: Dictionary) -> void:
	if datos.is_empty():
		return

	datos_inspeccion_actual = datos.duplicate(true)
	_poblar_tres_bloques_telemetria(datos_inspeccion_actual)

	panel_inspeccion_abierto = true
	_frame_apertura_panel = Engine.get_process_frames()
	if panel_inspeccion != null:
		panel_inspeccion.visible = true
	_actualizar_aviso_proximidad_hud()
	_aplicar_modo_raton_seguro(Input.MOUSE_MODE_VISIBLE)


func cerrar_panel_inspeccion() -> void:
	var estaba_abierto: bool = panel_inspeccion_abierto
	panel_inspeccion_abierto = false
	if panel_inspeccion != null:
		panel_inspeccion.visible = false
	_actualizar_aviso_proximidad_hud()

	if jugador_instanciado != null and is_instance_valid(jugador_instanciado):
		_aplicar_modo_raton_seguro(Input.MOUSE_MODE_CAPTURED)

	if estaba_abierto:
		SignalBus.podio_museo_cerrado.emit()


func obtener_podios_instanciados() -> Array[MuseumPodium]:
	return podios_instanciados


func generar_partidas_demostracion_temporal() -> void:
	_partidas_demostracion_temporales = [
		{
			"id_partida": "demo_001",
			"resultado": "VICTORIA",
			"ronda_alcanzada": 10,
			"mapa": "Bosque",
			"dificultad": "Medio",
			"multiplicador_xp_dificultad": 1.5,
			"tiempo_partida_segundos": 915,
			"tiempo_formateado": "15:15",
			"personaje": {
				"clase": "Caballero",
				"nivel_alcanzado": 9,
				"xp_total": 3420,
				"combo_maximo": 22,
				"estadisticas_finales": {
					"vida_max": 180.0,
					"energia_max": 140.0,
					"mana_max": 120.0,
					"multiplicador_dano": 1.30,
					"vidas_extra_usadas": 0,
				},
			},
			"equipamiento": {
				"arma_principal": {
					"id": "claymore",
					"nombre": "Claymore",
					"nivel": 4,
					"bonus_dano_pct": 30,
					"bonus_velocidad_pct": 10,
					"efectos_elementales": {"veneno": 0, "electricidad": 1, "fuego": 3, "sangrado": 1},
				},
				"arma_secundaria": {
					"id": "escudo_magico",
					"nombre": "Escudo mágico",
					"nivel": 2,
					"bonus_dano_pct": 10,
					"bonus_velocidad_pct": 0,
					"efectos_elementales": {"veneno": 0, "electricidad": 2, "fuego": 0, "sangrado": 0},
				},
			},
			"hechizos_obtenidos": ["curacion", "pulso_sagrado", "caida_rayos"],
		},
		{
			"id_partida": "demo_002",
			"resultado": "DERROTA",
			"ronda_alcanzada": 6,
			"mapa": "Volcan",
			"dificultad": "Extremo",
			"multiplicador_xp_dificultad": 2.25,
			"tiempo_partida_segundos": 548,
			"tiempo_formateado": "09:08",
			"personaje": {
				"clase": "Barbaro",
				"nivel_alcanzado": 6,
				"xp_total": 1890,
				"combo_maximo": 17,
				"estadisticas_finales": {
					"vida_max": 210.0,
					"energia_max": 120.0,
					"mana_max": 100.0,
					"multiplicador_dano": 1.55,
					"vidas_extra_usadas": 1,
				},
			},
			"equipamiento": {
				"arma_principal": {
					"id": "martillo_guerra",
					"nombre": "Martillo de guerra",
					"nivel": 3,
					"bonus_dano_pct": 20,
					"bonus_velocidad_pct": 10,
					"efectos_elementales": {"veneno": 0, "electricidad": 0, "fuego": 1, "sangrado": 3},
				},
				"arma_secundaria": {
					"id": "tomahawk_cadena",
					"nombre": "Tomahawk con cadena",
					"nivel": 2,
					"bonus_dano_pct": 10,
					"bonus_velocidad_pct": 10,
					"efectos_elementales": {"veneno": 0, "electricidad": 0, "fuego": 0, "sangrado": 1},
				},
			},
			"hechizos_obtenidos": ["aumento_velocidad"],
		},
	]
	reconstruir_podios(ordenar_por_xp)


# ============================================================================
# POBLACIÓN DETALLADA DE LOS 3 BLOQUES DE TELEMETRÍA DEL GDD
# ============================================================================

func _poblar_tres_bloques_telemetria(datos: Dictionary) -> void:
	var id_run: String = str(datos.get("id_partida", "run_001"))
	var resultado_bruto: String = str(datos.get("resultado", "DERROTA")).to_upper()
	var es_victoria: bool = (resultado_bruto == "VICTORIA")
	var ronda_alcanzada: int = maxi(1, int(datos.get("ronda_alcanzada", 1)))

	if etiqueta_titulo_panel != null:
		etiqueta_titulo_panel.text = "REGISTRO DE INCURSIÓN #%s" % id_run

	# --- 1. RESUMEN DE LA INCURSIÓN ---
	if etiqueta_resultado_incursion != null:
		if es_victoria:
			etiqueta_resultado_incursion.text = "VICTORIA - Ronda 10 completada"
			etiqueta_resultado_incursion.modulate = Color(1.0, 0.86, 0.34, 1.0)
		else:
			etiqueta_resultado_incursion.text = "DERROTA - Caído en la Ronda %d" % ronda_alcanzada
			etiqueta_resultado_incursion.modulate = Color(0.95, 0.44, 0.44, 1.0)

	var mapa_raw: String = str(datos.get("mapa", "Bosque"))
	if etiqueta_mapa_jugado != null:
		etiqueta_mapa_jugado.text = _formatear_nombre_mapa(mapa_raw)

	var dificultad_raw: String = str(datos.get("dificultad", "Facil"))
	var mult_xp: float = float(
		datos.get(
			"multiplicador_xp_dificultad",
			CombatDatabase.obtener_multiplicador_xp(dificultad_raw)
		)
	)
	if etiqueta_dificultad_xp != null:
		etiqueta_dificultad_xp.text = "%s (%.2fx XP)" % [_formatear_nombre_dificultad(dificultad_raw), mult_xp]

	var seg_totales: int = maxi(0, int(datos.get("tiempo_partida_segundos", 0)))
	var tiempo_fmt: String = str(datos.get("tiempo_formateado", "")).strip_edges()
	if tiempo_fmt.is_empty() or (tiempo_fmt == "00:00" and seg_totales > 0):
		var min_calc: int = int(seg_totales / 60.0)
		var seg_calc: int = seg_totales % 60
		tiempo_fmt = "%02d:%02d" % [min_calc, seg_calc]
	if etiqueta_tiempo_total != null:
		etiqueta_tiempo_total.text = "%s (%d s)" % [tiempo_fmt, seg_totales]

	# --- 2. PROGRESO DEL PERSONAJE ---
	var dict_personaje: Dictionary = _extraer_diccionario(datos, "personaje")
	var clase_raw: String = str(dict_personaje.get("clase", "Caballero"))
	var nivel_final: int = maxi(
		1,
		int(dict_personaje.get("nivel_alcanzado", dict_personaje.get("nivel", 1)))
	)
	var xp_total: int = MuseumPodium.extraer_xp_partida(datos)
	var combo_max: int = maxi(0, int(dict_personaje.get("combo_maximo", 0)))

	if etiqueta_clase_personaje != null:
		etiqueta_clase_personaje.text = _formatear_nombre_clase(clase_raw)
	if etiqueta_nivel_final != null:
		etiqueta_nivel_final.text = "Nivel %d" % nivel_final
	if etiqueta_xp_total != null:
		etiqueta_xp_total.text = "%d XP" % xp_total
	if etiqueta_combo_maximo != null:
		etiqueta_combo_maximo.text = "x%d" % combo_max

	var stats_finales: Dictionary = _extraer_diccionario(dict_personaje, "estadisticas_finales")
	var vida_max: float = float(stats_finales.get("vida_max", dict_personaje.get("vida_max", 100.0)))
	var energia_max: float = float(stats_finales.get("energia_max", dict_personaje.get("energia_max", 100.0)))
	var mana_max: float = float(stats_finales.get("mana_max", dict_personaje.get("mana_max", 100.0)))
	var mult_dano: float = float(stats_finales.get("multiplicador_dano", dict_personaje.get("multiplicador_dano", 1.0)))
	var vidas_extra_usadas: int = maxi(
		0,
		int(stats_finales.get("vidas_extra_usadas", dict_personaje.get("vidas_extra_usadas", 0)))
	)

	if etiqueta_vida_max != null:
		etiqueta_vida_max.text = "%.0f HP" % vida_max
	if etiqueta_energia_max != null:
		etiqueta_energia_max.text = "%.0f" % energia_max
	if etiqueta_titulo_recurso_esp != null:
		etiqueta_titulo_recurso_esp.text = "Rabia máxima:" if clase_raw == "Barbaro" else "Maná máximo:"
	if etiqueta_mana_max != null:
		etiqueta_mana_max.text = "%.0f" % mana_max
	if etiqueta_mult_dano != null:
		etiqueta_mult_dano.text = "%.2fx" % mult_dano
	if etiqueta_vidas_extra != null:
		etiqueta_vidas_extra.text = "%d / %d" % [vidas_extra_usadas, CombatDatabase.MAX_VIDAS_EXTRA_POR_INCURSION]

	# --- 3. ARSENAL Y MEJORAS OBTENIDAS ---
	var dict_equipamiento: Dictionary = _extraer_diccionario(datos, "equipamiento")
	var arma_primaria: Dictionary = _extraer_diccionario(dict_equipamiento, "arma_principal")
	var arma_secundaria: Dictionary = _extraer_diccionario(dict_equipamiento, "arma_secundaria")

	if etiqueta_arma_principal_detalle != null:
		etiqueta_arma_principal_detalle.text = _formatear_detalle_arma("Arma Principal", arma_primaria)
	if etiqueta_arma_secundaria_detalle != null:
		etiqueta_arma_secundaria_detalle.text = _formatear_detalle_arma("Arma Secundaria", arma_secundaria)

	_poblar_insignias_hechizos_y_objetos(datos)


func _formatear_detalle_arma(titulo_slot: String, datos_arma: Dictionary) -> String:
	if datos_arma.is_empty():
		return "%s: Sin equipar" % titulo_slot

	var nombre_arma: String = str(datos_arma.get("nombre", "")).strip_edges()
	if nombre_arma.is_empty():
		var id_fallback: String = str(datos_arma.get("id", "Arma"))
		nombre_arma = id_fallback if not id_fallback.is_empty() else "Sin equipar"

	var nivel_arma: int = maxi(1, int(datos_arma.get("nivel", 1)))
	var bonus_dano: int = int(datos_arma.get("bonus_dano_pct", 0))
	var bonus_vel: int = int(datos_arma.get("bonus_velocidad_pct", 0))

	var efectos: Dictionary = _extraer_diccionario(datos_arma, "efectos_elementales")
	var st_veneno: int = int(efectos.get("veneno", 0))
	var st_elec: int = int(efectos.get("electricidad", 0))
	var st_fuego: int = int(efectos.get("fuego", 0))
	var st_sangrado: int = int(efectos.get("sangrado", 0))

	return (
		"%s: %s (Nv. %d)\n"
		+ "Mejoras: +%d%% Daño | +%d%% Velocidad de ataque\n"
		+ "Stacks Elementales -> Veneno: %d | Electricidad: %d | Fuego: %d | Sangrado: %d"
	) % [
		titulo_slot,
		nombre_arma,
		nivel_arma,
		bonus_dano,
		bonus_vel,
		st_veneno,
		st_elec,
		st_fuego,
		st_sangrado,
	]


func _poblar_insignias_hechizos_y_objetos(datos: Dictionary) -> void:
	if grilla_insignias_hechizos == null:
		return

	for hijo: Node in grilla_insignias_hechizos.get_children():
		grilla_insignias_hechizos.remove_child(hijo)
		hijo.queue_free()

	var total_insignias: int = 0
	var hechizos_raw: Variant = datos.get("hechizos_obtenidos", [])
	if hechizos_raw is Array:
		var lista_hechizos: Array = hechizos_raw
		for item_var: Variant in lista_hechizos:
			var id_hechizo: String = str(item_var).strip_edges()
			if id_hechizo.is_empty():
				continue
			var nombre_mostrar: String = id_hechizo
			if CombatDatabase.CATALOGO_HECHIZOS.has(id_hechizo):
				var datos_hechizo: SpellData = CombatDatabase.obtener_hechizo(id_hechizo)
				nombre_mostrar = datos_hechizo.nombre
			var color_icono: Color = COLORES_INSIGNIA_HECHIZO.get(
				id_hechizo,
				Color(0.68, 0.52, 0.96, 1.0)
			)
			grilla_insignias_hechizos.add_child(_crear_insignia_pixel_art(nombre_mostrar, color_icono))
			total_insignias += 1

	# Si el registro incluye objetos o materiales recolectados opcionales, añadirlos también
	var objetos_raw: Variant = datos.get("objetos_obtenidos", datos.get("materiales_recolectados", []))
	if objetos_raw is Array:
		var lista_obj: Array = objetos_raw
		for obj_var: Variant in lista_obj:
			var texto_obj: String = str(obj_var).strip_edges()
			if texto_obj.is_empty():
				continue
			grilla_insignias_hechizos.add_child(
				_crear_insignia_pixel_art(texto_obj, Color(0.88, 0.72, 0.28, 1.0))
			)
			total_insignias += 1

	if total_insignias == 0:
		var etiqueta_vacia: Label = Label.new()
		etiqueta_vacia.name = "NoSpellsBadgeLabel"
		etiqueta_vacia.text = "Ningún hechizo temporal registrado"
		etiqueta_vacia.modulate = Color(0.72, 0.74, 0.80, 1.0)
		grilla_insignias_hechizos.add_child(etiqueta_vacia)


func _crear_insignia_pixel_art(texto: String, color_principal: Color) -> PanelContainer:
	var insignia: PanelContainer = PanelContainer.new()
	insignia.name = "SpellBadgePanel"

	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = Color(0.14, 0.14, 0.18, 0.96)
	estilo.border_width_left = 2
	estilo.border_width_top = 2
	estilo.border_width_right = 2
	estilo.border_width_bottom = 2
	estilo.border_color = color_principal
	estilo.content_margin_left = 8.0
	estilo.content_margin_right = 8.0
	estilo.content_margin_top = 5.0
	estilo.content_margin_bottom = 5.0
	insignia.add_theme_stylebox_override("panel", estilo)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	insignia.add_child(fila)

	# Icono pixel-art en dos tonos nítidos (marco + núcleo brillante)
	var marco_icono: ColorRect = ColorRect.new()
	marco_icono.custom_minimum_size = Vector2(16.0, 16.0)
	marco_icono.color = color_principal.darkened(0.35)
	fila.add_child(marco_icono)

	var nucleo_icono: ColorRect = ColorRect.new()
	nucleo_icono.position = Vector2(4.0, 4.0)
	nucleo_icono.size = Vector2(8.0, 8.0)
	nucleo_icono.color = color_principal.lightened(0.28)
	marco_icono.add_child(nucleo_icono)

	var etiqueta: Label = Label.new()
	etiqueta.name = "BadgeTitleLabel"
	etiqueta.text = texto
	fila.add_child(etiqueta)

	return insignia


# ============================================================================
# CONSTRUCCIÓN DINÁMICA DE LA GALERÍA MEDIEVAL DE PIEDRA (>= 40 M, OPENGL 3.3)
# ============================================================================

func _ajustar_arquitectura_galeria(largo_m: float) -> void:
	var z_centro: float = Z_ENTRADA_GALERIA - (largo_m * 0.5)
	var z_fondo: float = Z_ENTRADA_GALERIA - largo_m

	# Suelo y alfombra real central
	if cuerpo_suelo != null:
		cuerpo_suelo.position = Vector3(0.0, -0.25, z_centro)
	if colision_suelo != null:
		var forma_suelo: BoxShape3D = BoxShape3D.new()
		forma_suelo.size = Vector3(ANCHO_GALERIA, 0.5, largo_m)
		colision_suelo.shape = forma_suelo
	if malla_suelo != null:
		var caja_suelo: BoxMesh = BoxMesh.new()
		caja_suelo.size = Vector3(ANCHO_GALERIA, 0.5, largo_m)
		caja_suelo.material = _crear_material_piedra(Color(0.24, 0.24, 0.27, 1.0))
		malla_suelo.mesh = caja_suelo
	if malla_alfombra != null:
		var caja_alfombra: BoxMesh = BoxMesh.new()
		caja_alfombra.size = Vector3(3.2, 0.04, maxf(4.0, largo_m - 3.0))
		caja_alfombra.material = _crear_material_piedra(Color(0.56, 0.12, 0.14, 1.0))
		malla_alfombra.mesh = caja_alfombra
		malla_alfombra.position = Vector3(0.0, 0.27, 0.0)

	# Techo abovedado de piedra
	if cuerpo_techo != null:
		cuerpo_techo.position = Vector3(0.0, ALTURA_GALERIA + 0.25, z_centro)
	if colision_techo != null:
		var forma_techo: BoxShape3D = BoxShape3D.new()
		forma_techo.size = Vector3(ANCHO_GALERIA, 0.5, largo_m)
		colision_techo.shape = forma_techo
	if malla_techo != null:
		var caja_techo: BoxMesh = BoxMesh.new()
		caja_techo.size = Vector3(ANCHO_GALERIA, 0.5, largo_m)
		caja_techo.material = _crear_material_piedra(Color(0.18, 0.18, 0.21, 1.0))
		malla_techo.mesh = caja_techo

	# Muros laterales Este y Oeste
	var mat_muro: StandardMaterial3D = _crear_material_piedra(Color(0.28, 0.27, 0.31, 1.0))
	for es_oeste: bool in [true, false]:
		var cuerpo_lat: StaticBody3D = pared_oeste if es_oeste else pared_este
		var col_lat: CollisionShape3D = colision_pared_oeste if es_oeste else colision_pared_este
		var malla_lat: MeshInstance3D = malla_pared_oeste if es_oeste else malla_pared_este
		var pos_x_muro: float = (-ANCHO_GALERIA * 0.5) if es_oeste else (ANCHO_GALERIA * 0.5)

		if cuerpo_lat != null:
			cuerpo_lat.position = Vector3(pos_x_muro, ALTURA_GALERIA * 0.5, z_centro)
		if col_lat != null:
			var forma_lat: BoxShape3D = BoxShape3D.new()
			forma_lat.size = Vector3(0.8, ALTURA_GALERIA, largo_m)
			col_lat.shape = forma_lat
		if malla_lat != null:
			var caja_lat: BoxMesh = BoxMesh.new()
			caja_lat.size = Vector3(0.8, ALTURA_GALERIA, largo_m)
			caja_lat.material = mat_muro
			malla_lat.mesh = caja_lat

	# Muros de entrada (Sur) y cierre monumental (Norte)
	if pared_entrada_sur != null:
		pared_entrada_sur.position = Vector3(0.0, ALTURA_GALERIA * 0.5, Z_ENTRADA_GALERIA + 0.4)
	if pared_fondo_norte != null:
		pared_fondo_norte.position = Vector3(0.0, ALTURA_GALERIA * 0.5, z_fondo - 0.4)

	_reconstruir_columnas_y_antorchas(largo_m)
	_construir_ornamentos_galeria(largo_m)


func _estilizar_hud_museo() -> void:
	if capa_hud_inspeccion == null:
		return

	var barra_superior: PanelContainer = capa_hud_inspeccion.get_node_or_null("TopBarPanel") as PanelContainer
	if barra_superior != null:
		barra_superior.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var est_top: StyleBoxFlat = UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_BRONCE_ORLA, 2, 6, 5)
		est_top.border_width_top = 3
		barra_superior.add_theme_stylebox_override("panel", est_top)

	if etiqueta_modo_orden_hud != null:
		etiqueta_modo_orden_hud.add_theme_font_size_override("font_size", 14)
		etiqueta_modo_orden_hud.add_theme_color_override("font_color", UIKit.COLOR_ORO)
		etiqueta_modo_orden_hud.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02, 1.0))
		etiqueta_modo_orden_hud.add_theme_constant_override("outline_size", 4)
		etiqueta_modo_orden_hud.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.80))
		etiqueta_modo_orden_hud.add_theme_constant_override("shadow_offset_x", 1)
		etiqueta_modo_orden_hud.add_theme_constant_override("shadow_offset_y", 2)

	if etiqueta_aviso_proximidad != null:
		etiqueta_aviso_proximidad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		etiqueta_aviso_proximidad.add_theme_font_size_override("font_size", 16)
		etiqueta_aviso_proximidad.add_theme_color_override("font_color", UIKit.COLOR_ORO)
		etiqueta_aviso_proximidad.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 1.0))
		etiqueta_aviso_proximidad.add_theme_constant_override("outline_size", 4)
		etiqueta_aviso_proximidad.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
		etiqueta_aviso_proximidad.add_theme_constant_override("shadow_offset_x", 1)
		etiqueta_aviso_proximidad.add_theme_constant_override("shadow_offset_y", 2)
		etiqueta_aviso_proximidad.add_theme_stylebox_override(
			"normal",
			UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_ORO, 2, 8, 5)
		)

	if panel_inspeccion != null:
		panel_inspeccion.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		panel_inspeccion.anchor_left = 0.06
		panel_inspeccion.anchor_right = 0.94
		panel_inspeccion.anchor_top = 0.08
		panel_inspeccion.anchor_bottom = 0.92
		panel_inspeccion.offset_left = 0.0
		panel_inspeccion.offset_right = 0.0
		panel_inspeccion.offset_top = 0.0
		panel_inspeccion.offset_bottom = 0.0
		panel_inspeccion.clip_contents = true
		var estilo_marco: StyleBoxFlat = UIKit.crear_stylebox(UIKit.COLOR_FONDO_OBSIDIANA, UIKit.COLOR_BRONCE_ORLA, 3, 12, 6)
		estilo_marco.shadow_size = 12
		estilo_marco.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
		panel_inspeccion.add_theme_stylebox_override("panel", estilo_marco)

	if etiqueta_titulo_panel != null:
		etiqueta_titulo_panel.add_theme_font_size_override("font_size", 22)
		etiqueta_titulo_panel.add_theme_color_override("font_color", UIKit.COLOR_ORO)
		etiqueta_titulo_panel.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 1.0))
		etiqueta_titulo_panel.add_theme_constant_override("outline_size", 5)

	var rutas_bloques: Array[String] = [
		"InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel",
		"InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel",
		"InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel",
	]
	for ruta_b: String in rutas_bloques:
		var bloque: PanelContainer = capa_hud_inspeccion.get_node_or_null(ruta_b) as PanelContainer
		if bloque != null:
			bloque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var est_b: StyleBoxFlat = UIKit.crear_stylebox(UIKit.COLOR_PANEL_TARJETA, UIKit.COLOR_BORDE_DORADO_SUAVE, 2, 8, 5)
			est_b.border_width_top = 3
			bloque.add_theme_stylebox_override("panel", est_b)

	if boton_alternar_orden_hud != null:
		UIKit.estilizar_boton(boton_alternar_orden_hud, 14)
	if boton_demo_vacio_hud != null:
		UIKit.estilizar_boton_primario(boton_demo_vacio_hud, 14)
	if boton_volver_menu_hud != null:
		UIKit.estilizar_boton_peligro(boton_volver_menu_hud, 14)
	if boton_cerrar_panel != null:
		UIKit.estilizar_boton_peligro(boton_cerrar_panel, 14)


func _reconstruir_columnas_y_antorchas(largo_m: float) -> void:
	if contenedor_columnas != null:
		for c: Node in contenedor_columnas.get_children():
			contenedor_columnas.remove_child(c)
			c.queue_free()

	if contenedor_antorchas != null:
		for t: Node in contenedor_antorchas.get_children():
			contenedor_antorchas.remove_child(t)
			t.queue_free()

	var cantidad_tramos: int = maxi(4, int(floor(largo_m / ESPACIADO_COLUMNAS_M)))
	var mat_columna: StandardMaterial3D = _crear_material_piedra(Color(0.34, 0.33, 0.38, 1.0))
	var mat_capitel: StandardMaterial3D = _crear_material_piedra(Color(0.42, 0.40, 0.46, 1.0))
	var mat_oro_clave: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro_clave.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_oro_clave.albedo_color = Color(0.88, 0.70, 0.24, 1.0)
	mat_oro_clave.metallic = 0.65
	mat_oro_clave.roughness = 0.35
	var mat_soporte_hierro: StandardMaterial3D = _crear_material_piedra(Color(0.16, 0.16, 0.18, 1.0))

	var mat_llama_unshaded: StandardMaterial3D = StandardMaterial3D.new()
	mat_llama_unshaded.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_llama_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_llama_unshaded.albedo_color = Color(1.0, 0.64, 0.16, 1.0)

	var malla_basa_col: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.08, 1.08, 1.32, 1.32, 0.56)
	var malla_capitel_col: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.36, 1.36, 0.96, 0.96, 0.52)
	var malla_nervio_arco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.42, 0.50, 0.56, 0.56, 6.20)
	var malla_clave_arco: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.68, 0.68, 0.48, 0.68, 0.54)

	# Distribuir un máximo estricto de luces Omni sin sombras para 60 FPS en OpenGL 3.3
	var total_antorchas: int = cantidad_tramos * 2
	var paso_luz: int = maxi(1, int(ceil(float(total_antorchas) / float(MAX_LUCES_ANTORCHA_OPENGL))))
	var luces_creadas: int = 0
	var indice_antorcha: int = 0

	for i: int in range(cantidad_tramos):
		var z_tramo: float = Z_ENTRADA_GALERIA - 4.0 - float(i) * ESPACIADO_COLUMNAS_M

		# Viga transversal + arcos góticos apuntados facetados en bóveda
		if contenedor_columnas != null:
			var arco_techo: MeshInstance3D = MeshInstance3D.new()
			arco_techo.name = "VaultArchBeam_%02d" % (i + 1)
			var caja_arco: BoxMesh = BoxMesh.new()
			caja_arco.size = Vector3(ANCHO_GALERIA - 1.0, 0.45, 0.55)
			caja_arco.material = mat_columna
			arco_techo.mesh = caja_arco
			arco_techo.position = Vector3(0.0, ALTURA_GALERIA - 0.24, z_tramo)
			contenedor_columnas.add_child(arco_techo)

			LowPolyModelFactory.agregar_malla_custom(
				contenedor_columnas,
				"VaultGothicRibL_%02d" % (i + 1),
				malla_nervio_arco,
				Vector3(-3.65, ALTURA_GALERIA - 1.45, z_tramo),
				Vector3(0.0, 0.0, -64.0),
				mat_capitel
			)
			LowPolyModelFactory.agregar_malla_custom(
				contenedor_columnas,
				"VaultGothicRibR_%02d" % (i + 1),
				malla_nervio_arco,
				Vector3(3.65, ALTURA_GALERIA - 1.45, z_tramo),
				Vector3(0.0, 0.0, 64.0),
				mat_capitel
			)
			LowPolyModelFactory.agregar_malla_custom(
				contenedor_columnas,
				"VaultKeystone_%02d" % (i + 1),
				malla_clave_arco,
				Vector3(0.0, ALTURA_GALERIA - 0.56, z_tramo),
				Vector3.ZERO,
				mat_oro_clave
			)

		for signo_x: float in [-1.0, 1.0]:
			var sufijo: String = "W" if signo_x < 0.0 else "E"
			if contenedor_columnas != null:
				var x_col: float = signo_x * 6.8
				var col_mesh: MeshInstance3D = MeshInstance3D.new()
				col_mesh.name = "StoneColumn_%02d_%s" % [i + 1, sufijo]
				var cil_col: CylinderMesh = CylinderMesh.new()
				cil_col.top_radius = 0.42
				cil_col.bottom_radius = 0.48
				cil_col.height = ALTURA_GALERIA
				cil_col.radial_segments = 8
				cil_col.material = mat_columna
				col_mesh.mesh = cil_col
				col_mesh.position = Vector3(x_col, ALTURA_GALERIA * 0.5, z_tramo)
				contenedor_columnas.add_child(col_mesh)

				# Basa y capitel facetados
				LowPolyModelFactory.agregar_malla_custom(
					contenedor_columnas,
					"ColumnBase_%02d_%s" % [i + 1, sufijo],
					malla_basa_col,
					Vector3(x_col, 0.28, z_tramo),
					Vector3.ZERO,
					mat_capitel
				)
				LowPolyModelFactory.agregar_malla_custom(
					contenedor_columnas,
					"ColumnCapital_%02d_%s" % [i + 1, sufijo],
					malla_capitel_col,
					Vector3(x_col, ALTURA_GALERIA - 0.62, z_tramo),
					Vector3.ZERO,
					mat_capitel
				)

			if contenedor_antorchas != null:
				var nodo_antorcha: Node3D = Node3D.new()
				nodo_antorcha.name = "WallTorch_%02d_%s" % [i + 1, sufijo]
				nodo_antorcha.position = Vector3(signo_x * 6.25, 3.35, z_tramo)
				contenedor_antorchas.add_child(nodo_antorcha)

				var brazo_antorcha: MeshInstance3D = MeshInstance3D.new()
				brazo_antorcha.name = "TorchBracketMesh"
				var cil_brazo: CylinderMesh = CylinderMesh.new()
				cil_brazo.top_radius = 0.06
				cil_brazo.bottom_radius = 0.04
				cil_brazo.height = 0.48
				cil_brazo.radial_segments = 6
				cil_brazo.material = mat_soporte_hierro
				brazo_antorcha.mesh = cil_brazo
				brazo_antorcha.rotation_degrees = Vector3(0.0, 0.0, signo_x * 22.0)
				nodo_antorcha.add_child(brazo_antorcha)

				var llama_mesh: MeshInstance3D = MeshInstance3D.new()
				llama_mesh.name = "TorchFlameUnshadedMesh"
				var prisma_llama: PrismMesh = PrismMesh.new()
				prisma_llama.size = Vector3(0.22, 0.36, 0.22)
				prisma_llama.material = mat_llama_unshaded
				llama_mesh.mesh = prisma_llama
				llama_mesh.position = Vector3(-signo_x * 0.10, 0.30, 0.0)
				nodo_antorcha.add_child(llama_mesh)

				if (indice_antorcha % paso_luz) == 0 and luces_creadas < MAX_LUCES_ANTORCHA_OPENGL:
					var luz_antorcha: OmniLight3D = OmniLight3D.new()
					luz_antorcha.name = "WarmTorchOmniLight"
					luz_antorcha.light_color = Color(1.0, 0.68, 0.30, 1.0)
					luz_antorcha.light_energy = 1.15
					luz_antorcha.omni_range = 14.0
					luz_antorcha.shadow_enabled = false
					luz_antorcha.position = Vector3(-signo_x * 0.25, 0.38, 0.0)
					nodo_antorcha.add_child(luz_antorcha)
					luces_creadas += 1

				indice_antorcha += 1


func _construir_ornamentos_galeria(largo_m: float) -> void:
	if arquitectura_galeria == null:
		return

	var existente: Node = arquitectura_galeria.get_node_or_null("GalleryOrnamentsContainer")
	if existente != null:
		arquitectura_galeria.remove_child(existente)
		existente.queue_free()

	var orn_cont: Node3D = Node3D.new()
	orn_cont.name = "GalleryOrnamentsContainer"
	arquitectura_galeria.add_child(orn_cont)

	var z_centro: float = Z_ENTRADA_GALERIA - (largo_m * 0.5)
	var z_fondo: float = Z_ENTRADA_GALERIA - largo_m

	var mat_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_oro.albedo_color = Color(0.92, 0.74, 0.24, 1.0)
	mat_oro.metallic = 0.70
	mat_oro.roughness = 0.32

	var mat_carmesi: StandardMaterial3D = StandardMaterial3D.new()
	mat_carmesi.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_carmesi.albedo_color = Color(0.54, 0.09, 0.11, 1.0)
	mat_carmesi.roughness = 0.88
	mat_carmesi.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mat_hierro_osc: StandardMaterial3D = _crear_material_piedra(Color(0.14, 0.15, 0.18, 1.0))
	var mat_piedra_bras: StandardMaterial3D = _crear_material_piedra(Color(0.22, 0.21, 0.25, 1.0))

	var mat_llama_naranja: StandardMaterial3D = StandardMaterial3D.new()
	mat_llama_naranja.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_llama_naranja.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_llama_naranja.albedo_color = Color(1.0, 0.52, 0.12, 1.0)

	var mat_llama_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_llama_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_llama_oro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_llama_oro.albedo_color = Color(1.0, 0.84, 0.26, 1.0)

	# 1. Ribetes dorados laterales en la alfombra real central
	var largo_alfombra: float = maxf(4.0, largo_m - 3.0)
	for es_izq: bool in [true, false]:
		var ribete: MeshInstance3D = MeshInstance3D.new()
		ribete.name = "CarpetGoldTrimL" if es_izq else "CarpetGoldTrimR"
		var caja_rib: BoxMesh = BoxMesh.new()
		caja_rib.size = Vector3(0.14, 0.045, largo_alfombra)
		caja_rib.material = mat_oro
		ribete.mesh = caja_rib
		ribete.position = Vector3(-1.66 if es_izq else 1.66, 0.025, z_centro)
		orn_cont.add_child(ribete)

	# 2. Estandartes colgantes carmesí y oro a lo largo de ambos muros laterales
	var cantidad_tramos: int = maxi(4, int(floor(largo_m / ESPACIADO_COLUMNAS_M)))
	var malla_pano_muro: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.16, 0.05, 0.82, 0.05, 2.75)
	var malla_franja_oro: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.92, 0.06, 0.78, 0.06, 0.26)
	for i: int in range(cantidad_tramos):
		var z_est: float = Z_ENTRADA_GALERIA - 8.0 - float(i) * ESPACIADO_COLUMNAS_M
		if z_est <= z_fondo + 2.5:
			continue
		for signo_x: float in [-1.0, 1.0]:
			var sufijo: String = "W" if signo_x < 0.0 else "E"
			var banner_root: Node3D = Node3D.new()
			banner_root.name = "GalleryWallBanner_%02d_%s" % [i + 1, sufijo]
			banner_root.position = Vector3(signo_x * 7.45, 4.75, z_est)
			banner_root.rotation_degrees = Vector3(0.0, 90.0 if signo_x < 0.0 else -90.0, 0.0)
			orn_cont.add_child(banner_root)

			var barra: MeshInstance3D = MeshInstance3D.new()
			barra.name = "BannerRodMesh"
			var cil_barra: CylinderMesh = CylinderMesh.new()
			cil_barra.top_radius = 0.055
			cil_barra.bottom_radius = 0.055
			cil_barra.height = 1.48
			cil_barra.radial_segments = 6
			cil_barra.material = mat_hierro_osc
			barra.mesh = cil_barra
			barra.position = Vector3(0.0, 1.42, 0.0)
			barra.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			banner_root.add_child(barra)

			for s_rem: float in [-1.0, 1.0]:
				var remate: MeshInstance3D = MeshInstance3D.new()
				remate.name = "BannerFinial_%s" % ("L" if s_rem < 0.0 else "R")
				var esf_rem: SphereMesh = SphereMesh.new()
				esf_rem.radius = 0.09
				esf_rem.height = 0.18
				esf_rem.radial_segments = 6
				esf_rem.rings = 4
				esf_rem.material = mat_oro
				remate.mesh = esf_rem
				remate.position = Vector3(s_rem * 0.78, 1.42, 0.0)
				banner_root.add_child(remate)

			LowPolyModelFactory.agregar_malla_custom(
				banner_root,
				"BannerClothMesh",
				malla_pano_muro,
				Vector3(0.0, 0.0, 0.02),
				Vector3.ZERO,
				mat_carmesi
			)
			LowPolyModelFactory.agregar_malla_custom(
				banner_root,
				"BannerGoldHemMesh",
				malla_franja_oro,
				Vector3(0.0, -1.24, 0.03),
				Vector3.ZERO,
				mat_oro
			)

			var emblema_est: MeshInstance3D = MeshInstance3D.new()
			emblema_est.name = "BannerCrestMesh"
			var prisma_emb: PrismMesh = PrismMesh.new()
			prisma_emb.size = Vector3(0.42, 0.52, 0.08)
			prisma_emb.material = mat_oro
			emblema_est.mesh = prisma_emb
			emblema_est.position = Vector3(0.0, 0.18, 0.05)
			banner_root.add_child(emblema_est)

	# 3. Braseros de piedra en el piso (entrada y fondo norte, sin OmniLight3D para respetar tope <= 6)
	var defs_braseros: Array[Dictionary] = [
		{"nombre": "GalleryBrazier_Entrance_W", "pos": Vector3(-5.2, 0.0, Z_ENTRADA_GALERIA - 3.2)},
		{"nombre": "GalleryBrazier_Entrance_E", "pos": Vector3(5.2, 0.0, Z_ENTRADA_GALERIA - 3.2)},
		{"nombre": "GalleryBrazier_North_W", "pos": Vector3(-5.2, 0.0, z_fondo + 3.2)},
		{"nombre": "GalleryBrazier_North_E", "pos": Vector3(5.2, 0.0, z_fondo + 3.2)},
	]
	var malla_pie_brasero: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.56, 0.56, 0.88, 0.88, 0.72)
	var malla_cuenco_brasero: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.96, 0.96, 0.52, 0.52, 0.40)

	for def_b: Dictionary in defs_braseros:
		var brazier: Node3D = Node3D.new()
		brazier.name = str(def_b["nombre"])
		brazier.position = def_b["pos"] as Vector3
		orn_cont.add_child(brazier)

		LowPolyModelFactory.agregar_malla_custom(
			brazier,
			"BrazierBaseMesh",
			malla_pie_brasero,
			Vector3(0.0, 0.36, 0.0),
			Vector3(0.0, 45.0, 0.0),
			mat_piedra_bras
		)
		LowPolyModelFactory.agregar_malla_custom(
			brazier,
			"BrazierBowlMesh",
			malla_cuenco_brasero,
			Vector3(0.0, 0.90, 0.0),
			Vector3(0.0, 45.0, 0.0),
			mat_hierro_osc
		)

		var brasas: MeshInstance3D = MeshInstance3D.new()
		brasas.name = "BrazierEmbersMesh"
		var cil_bras: CylinderMesh = CylinderMesh.new()
		cil_bras.top_radius = 0.38
		cil_bras.bottom_radius = 0.34
		cil_bras.height = 0.08
		cil_bras.radial_segments = 8
		cil_bras.material = mat_llama_naranja
		brasas.mesh = cil_bras
		brasas.position = Vector3(0.0, 1.09, 0.0)
		brazier.add_child(brasas)

		var llama_ext: MeshInstance3D = MeshInstance3D.new()
		llama_ext.name = "BrazierOuterFlameMesh"
		var pm_ext: PrismMesh = PrismMesh.new()
		pm_ext.size = Vector3(0.46, 0.68, 0.46)
		pm_ext.material = mat_llama_naranja
		llama_ext.mesh = pm_ext
		llama_ext.position = Vector3(0.0, 1.42, 0.0)
		brazier.add_child(llama_ext)

		var llama_int: MeshInstance3D = MeshInstance3D.new()
		llama_int.name = "BrazierInnerFlameMesh"
		var pm_int: PrismMesh = PrismMesh.new()
		pm_int.size = Vector3(0.24, 0.46, 0.24)
		pm_int.material = mat_llama_oro
		llama_int.mesh = pm_int
		llama_int.position = Vector3(0.0, 1.38, 0.0)
		llama_int.rotation_degrees = Vector3(0.0, 45.0, 0.0)
		brazier.add_child(llama_int)

		var chispas: CPUParticles3D = CPUParticles3D.new()
		chispas.name = "BrazierSparkParticles"
		chispas.amount = 8
		chispas.lifetime = 1.6
		chispas.local_coords = true
		chispas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		chispas.emission_box_extents = Vector3(0.22, 0.08, 0.22)
		chispas.gravity = Vector3(0.0, 0.95, 0.0)
		chispas.initial_velocity_min = 0.35
		chispas.initial_velocity_max = 0.85
		chispas.direction = Vector3(0.0, 1.0, 0.0)
		chispas.spread = 22.0
		var box_ch: BoxMesh = BoxMesh.new()
		box_ch.size = Vector3(0.045, 0.045, 0.045)
		box_ch.material = mat_llama_oro
		chispas.mesh = box_ch
		chispas.position = Vector3(0.0, 1.48, 0.0)
		brazier.add_child(chispas)

	# 4. Rosetón / Emblema monumental en el muro norte
	var emblema_norte: Node3D = Node3D.new()
	emblema_norte.name = "NorthHallEmblem"
	emblema_norte.position = Vector3(0.0, 4.45, z_fondo + 0.14)
	orn_cont.add_child(emblema_norte)

	var marco_oct: MeshInstance3D = MeshInstance3D.new()
	marco_oct.name = "NorthEmblemStoneFrame"
	var cil_marco: CylinderMesh = CylinderMesh.new()
	cil_marco.top_radius = 2.05
	cil_marco.bottom_radius = 2.15
	cil_marco.height = 0.26
	cil_marco.radial_segments = 8
	cil_marco.material = mat_piedra_bras
	marco_oct.mesh = cil_marco
	marco_oct.rotation_degrees = Vector3(90.0, 0.0, 22.5)
	emblema_norte.add_child(marco_oct)

	var anillo_oro: MeshInstance3D = MeshInstance3D.new()
	anillo_oro.name = "NorthEmblemGoldMedallion"
	var cil_oro: CylinderMesh = CylinderMesh.new()
	cil_oro.top_radius = 1.72
	cil_oro.bottom_radius = 1.78
	cil_oro.height = 0.18
	cil_oro.radial_segments = 8
	cil_oro.material = mat_oro
	anillo_oro.mesh = cil_oro
	anillo_oro.position = Vector3(0.0, 0.0, 0.08)
	anillo_oro.rotation_degrees = Vector3(90.0, 0.0, 22.5)
	emblema_norte.add_child(anillo_oro)

	var escudo_norte: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.38, 0.16, 0.68, 0.16, 1.65)
	LowPolyModelFactory.agregar_malla_custom(
		emblema_norte,
		"NorthEmblemShield",
		escudo_norte,
		Vector3(0.0, -0.08, 0.18),
		Vector3.ZERO,
		mat_carmesi
	)

	var hoja_cruzada: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.24, 0.12, 0.07, 1.65, 0.45)
	for s_esp: float in [-1.0, 1.0]:
		LowPolyModelFactory.agregar_malla_custom(
			emblema_norte,
			"NorthEmblemSword_%s" % ("L" if s_esp < 0.0 else "R"),
			hoja_cruzada,
			Vector3(s_esp * -0.55, -0.58, 0.28),
			Vector3(0.0, 0.0, s_esp * -38.0),
			mat_oro
		)


# ============================================================================
# ORDENAMIENTO, INICIALIZACIÓN DEL JUGADOR Y CONEXIONES INTERNAS
# ============================================================================

func _obtener_registros_ordenados(por_xp_descendente: bool) -> Array[Dictionary]:
	var lista: Array[Dictionary] = SaveManager.obtener_partidas_museo(por_xp_descendente)
	if lista.is_empty() and not _partidas_demostracion_temporales.is_empty():
		for item_demo: Dictionary in _partidas_demostracion_temporales:
			lista.append(item_demo.duplicate(true))

	if lista.size() > 1:
		if por_xp_descendente:
			lista.sort_custom(_comparar_por_xp_descendente)
		else:
			lista.sort_custom(_comparar_por_orden_cronologico)

	return lista


func _comparar_por_xp_descendente(a: Dictionary, b: Dictionary) -> bool:
	var xp_a: int = MuseumPodium.extraer_xp_partida(a)
	var xp_b: int = MuseumPodium.extraer_xp_partida(b)
	if xp_a != xp_b:
		return xp_a > xp_b
	var ronda_a: int = int(a.get("ronda_alcanzada", 0))
	var ronda_b: int = int(b.get("ronda_alcanzada", 0))
	if ronda_a != ronda_b:
		return ronda_a > ronda_b
	return _extraer_indice_cronologico_id(a) < _extraer_indice_cronologico_id(b)


func _comparar_por_orden_cronologico(a: Dictionary, b: Dictionary) -> bool:
	var idx_a: int = _extraer_indice_cronologico_id(a)
	var idx_b: int = _extraer_indice_cronologico_id(b)
	if idx_a != idx_b:
		return idx_a < idx_b
	return str(a.get("id_partida", "")) < str(b.get("id_partida", ""))


func _extraer_indice_cronologico_id(datos: Dictionary) -> int:
	var id_txt: String = str(datos.get("id_partida", "")).strip_edges()
	var guion_pos: int = id_txt.rfind("_")
	if guion_pos >= 0 and (guion_pos + 1) < id_txt.length():
		var sufijo: String = id_txt.substr(guion_pos + 1)
		if sufijo.is_valid_int():
			return sufijo.to_int()
	return 999999


func _inicializar_atril_ordenamiento() -> void:
	if atril_ordenamiento == null:
		return
	var molde: SortingLecternInteractable = SortingLecternInteractable.new()
	var script_atril: Script = molde.get_script() as Script
	molde.free()

	if not (atril_ordenamiento is SortingLecternInteractable) and script_atril != null:
		atril_ordenamiento.set_script(script_atril)
	if atril_ordenamiento is SortingLecternInteractable:
		var atril_tipado: SortingLecternInteractable = atril_ordenamiento
		atril_tipado.escena_museo = self
	if not atril_ordenamiento.is_in_group(SignalBus.GRUPO_INTERACTABLES):
		atril_ordenamiento.add_to_group(SignalBus.GRUPO_INTERACTABLES)


func _conectar_senales_museo() -> void:
	if not SignalBus.podio_museo_inspeccionado.is_connected(_on_podio_museo_inspeccionado):
		SignalBus.podio_museo_inspeccionado.connect(_on_podio_museo_inspeccionado)
	if boton_alternar_orden_hud != null and not boton_alternar_orden_hud.pressed.is_connected(_on_boton_alternar_orden_pressed):
		boton_alternar_orden_hud.pressed.connect(_on_boton_alternar_orden_pressed)
	if boton_demo_vacio_hud != null and not boton_demo_vacio_hud.pressed.is_connected(_on_boton_demo_pressed):
		boton_demo_vacio_hud.pressed.connect(_on_boton_demo_pressed)
	if boton_volver_menu_hud != null and not boton_volver_menu_hud.pressed.is_connected(_on_boton_volver_menu_pressed):
		boton_volver_menu_hud.pressed.connect(_on_boton_volver_menu_pressed)
	if boton_cerrar_panel != null and not boton_cerrar_panel.pressed.is_connected(_on_boton_cerrar_panel_pressed):
		boton_cerrar_panel.pressed.connect(_on_boton_cerrar_panel_pressed)


func _asegurar_jugador_sin_enemigos() -> void:
	for candidato: Node in get_tree().get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if candidato is PlayerBase and not candidato.is_queued_for_deletion():
			var existente: PlayerBase = candidato
			jugador_instanciado = existente
			return

	var clase_activa: String = GameManager.clase_actual if not GameManager.clase_actual.is_empty() else "Caballero"
	jugador_instanciado = PlayerBase.instanciar_jugador_segun_clase(clase_activa)
	if jugador_instanciado == null:
		return

	add_child(jugador_instanciado)
	if punto_spawn_jugador != null:
		jugador_instanciado.global_transform = punto_spawn_jugador.global_transform
	else:
		jugador_instanciado.global_position = Vector3(0.0, 0.2, 0.0)

	jugador_instanciado.sincronizar_desde_game_manager(true)


func _instanciar_podio_individual() -> MuseumPodium:
	if _escena_podio != null:
		var inst: Node = _escena_podio.instantiate()
		if inst is MuseumPodium:
			var p: MuseumPodium = inst
			return p
	var respaldo: MuseumPodium = MuseumPodium.new()
	return respaldo


func _limpiar_podios_existentes() -> void:
	if contenedor_podios != null:
		for hijo: Node in contenedor_podios.get_children():
			contenedor_podios.remove_child(hijo)
			hijo.queue_free()
	podios_instanciados.clear()


func _on_podio_museo_inspeccionado(datos_partida: Dictionary) -> void:
	mostrar_panel_inspeccion(datos_partida)


func _on_podio_proximidad_cambiada(podio: MuseumPodium, jugador_cerca: bool) -> void:
	if jugador_cerca:
		_podio_cercano_actual = podio
	elif _podio_cercano_actual == podio:
		_podio_cercano_actual = null
	_actualizar_aviso_proximidad_hud()


func _on_boton_alternar_orden_pressed() -> void:
	alternar_modo_ordenamiento()


func _on_boton_demo_pressed() -> void:
	generar_partidas_demostracion_temporal()


func _on_boton_volver_menu_pressed() -> void:
	volver_al_menu_principal()


func volver_al_menu_principal() -> void:
	_aplicar_modo_raton_seguro(Input.MOUSE_MODE_VISIBLE)
	if get_tree() != null:
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")


func _on_boton_cerrar_panel_pressed() -> void:
	cerrar_panel_inspeccion()


func _actualizar_textos_modo_ordenamiento(cantidad_partidas: int) -> void:
	var descripcion_orden: String = (
		"Puntuación / XP Máxima (Descendente)"
		if ordenar_por_xp
		else "Fecha / Orden Cronológico"
	)
	if etiqueta_atril_3d != null:
		etiqueta_atril_3d.text = "ATRIL DE REGISTROS (%d)\nOrden actual: %s\n[E] Alternar ordenamiento" % [
			cantidad_partidas,
			descripcion_orden,
		]
	if etiqueta_modo_orden_hud != null:
		etiqueta_modo_orden_hud.text = "Salón de la Fama (%d incursiones) | Orden: %s" % [
			cantidad_partidas,
			descripcion_orden,
		]


func _actualizar_aviso_proximidad_hud() -> void:
	if etiqueta_aviso_proximidad == null:
		return
	var mostrar: bool = (
		not panel_inspeccion_abierto
		and _podio_cercano_actual != null
		and is_instance_valid(_podio_cercano_actual)
	)
	etiqueta_aviso_proximidad.visible = mostrar
	if mostrar:
		var id_podio: String = str(_podio_cercano_actual.datos_partida.get("id_partida", "run"))
		etiqueta_aviso_proximidad.text = "[E] Inspeccionar incursión #%s" % id_podio


func _aplicar_modo_raton_seguro(modo: Input.MouseMode) -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("headless"):
		return
	Input.set_mouse_mode(modo)


func _crear_material_piedra(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = 0.94
	return mat


func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:
	var valor_raw: Variant = contenedor.get(llave, {})
	if valor_raw is Dictionary:
		var d: Dictionary = valor_raw
		return d
	return {}


func _formatear_nombre_mapa(mapa: String) -> String:
	match mapa:
		"Montanas":
			return "Montañas"
		"Volcan":
			return "Volcán"
		_:
			return mapa


func _formatear_nombre_dificultad(dificultad: String) -> String:
	match dificultad:
		"Facil":
			return "Fácil"
		_:
			return dificultad


func _formatear_nombre_clase(clase: String) -> String:
	match clase:
		"Barbaro":
			return "Bárbaro"
		_:
			return clase
