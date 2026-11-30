class_name WeaponUpgradeNode
extends StaticBody3D
## Nodo interactuable de mundo: Material de mejora de arma (+35 XP base y mejora), Baya curativa (+10 HP) o Pedestal de arma (arsenal intercambiable con herencia de progresión).

@warning_ignore("unused_signal")
signal mejora_arma_pendiente(nodo: WeaponUpgradeNode)
@warning_ignore("unused_signal")
signal mejora_arma_aplicada(es_principal: bool, tipo_mejora: String)

const CURACION_BAYA_HP: float = 10.0
const XP_BASE_MATERIAL_ARMA: int = 35
const OPCIONES_MEJORA_VALIDAS: Array[String] = [
	"velocidad",
	"dano",
	"elemental_aleatorio",
]

const TIEMPO_RESPAWN_BAYA_SEG: float = 20.0
const TIEMPO_RESPAWN_MATERIAL_SEG: float = 30.0
const TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG: float = 45.0
const RONDA_MINIMA_PEDESTAL_ARMA: int = 4
const PROBABILIDAD_APARICION_PEDESTAL_RONDA: float = 0.25
const TIEMPO_REUBICACION_SIN_RECOLECTAR: float = 40.0

@export_enum("MATERIAL_ARMA", "BAYA_CURATIVA", "PEDESTAL_ARMA") var tipo_nodo: String = "MATERIAL_ARMA"
@export_enum("Bosque", "Montanas", "Volcan") var bioma_visual: String = "Bosque"
@export var aplicar_mejora_automatica_sin_ui: bool = true
@export var reaparecer_habilitado: bool = true
@export var tiempo_reaparicion_personalizado: float = 0.0
@export var reaparecer_al_iniciar_ronda: bool = true
@export var id_arma_pedestal: String = ""
@export var forzar_disponible_inicial: bool = false

@onready var colision_nodo: CollisionShape3D = $CollisionShape3D
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_nucleo: MeshInstance3D = $VisualRoot/CoreMesh

var proveedor_posicion_aleatoria: Callable
var _temporizador_reubicacion: float = 0.0

var tiempo_restante_reaparicion: float = 0.0
var _recolectado: bool = false
var _mejora_aplicada: bool = false

var _base_agotada_visual: MeshInstance3D = null
var _columna_pedestal_visual: MeshInstance3D = null
var _montura_arma_pedestal: Node3D = null
var _etiqueta_pedestal_3d: Label3D = null
var _arma_pedestal_data: WeaponData = null

var _cluster_baya_visual: Node3D = null
var _cluster_material_visual: Node3D = null
var _bioma_cluster_construido: String = ""
var _bioma_agotado_construido: String = ""
var _tipo_agotado_construido: String = ""
var _charco_savia_visual: MeshInstance3D = null
var _gotas_savia_visual: Array[MeshInstance3D] = []
var _particulas_savia_visual: CPUParticles3D = null
var _tiempo_pulso_savia: float = 0.0
var _pivote_orbita_cristal_azul: Node3D = null
var _halo_suelo_cristal_azul: MeshInstance3D = null
var _particulas_cristal_azul: CPUParticles3D = null
var _tiempo_pulso_cristal_azul: float = 0.0
var _halo_suelo_meteorito_volcan: MeshInstance3D = null
var _particulas_meteorito_volcan: CPUParticles3D = null
var _tiempo_pulso_meteorito_volcan: float = 0.0


func _ready() -> void:
	if not is_in_group(SignalBus.GRUPO_INTERACTABLES):
		add_to_group(SignalBus.GRUPO_INTERACTABLES)
	if not is_in_group(&"nodos_mejora"):
		add_to_group(&"nodos_mejora")

	if tipo_nodo == "BAYA_CURATIVA":
		if not is_in_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES):
			add_to_group(EnemyBase.GRUPO_ARBUSTOS_NO_BLOQUEANTES)

	_construir_base_agotada_visual()

	if not SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_reaparicion):
		SignalBus.ronda_iniciada.connect(_on_ronda_iniciada_reaparicion)

	_actualizar_apariencia_segun_tipo()
	if tipo_nodo == "PEDESTAL_ARMA":
		var tenia_arma_fijada: bool = not id_arma_pedestal.is_empty()
		_asegurar_arma_pedestal()
		if not forzar_disponible_inicial and not tenia_arma_fijada and GameManager.ronda_actual < RONDA_MINIMA_PEDESTAL_ARMA:
			desactivar_pedestal()


func _exit_tree() -> void:
	if SignalBus.ronda_iniciada.is_connected(_on_ronda_iniciada_reaparicion):
		SignalBus.ronda_iniciada.disconnect(_on_ronda_iniciada_reaparicion)


func _process(delta: float) -> void:
	if tiempo_restante_reaparicion > 0.0:
		tiempo_restante_reaparicion = maxf(0.0, tiempo_restante_reaparicion - delta)
		if tiempo_restante_reaparicion <= 0.0:
			reaparecer_ahora()

	if esta_disponible():
		_temporizador_reubicacion += delta
		if _temporizador_reubicacion >= TIEMPO_REUBICACION_SIN_RECOLECTAR:
			_temporizador_reubicacion = 0.0
			reubicar_en_posicion_aleatoria()

	if tipo_nodo == "PEDESTAL_ARMA" and _montura_arma_pedestal != null and _montura_arma_pedestal.visible:
		_montura_arma_pedestal.rotate_y(1.5 * delta)

	if tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Bosque" and not _recolectado:
		_tiempo_pulso_savia += delta * 2.8
		var pulso: float = sin(_tiempo_pulso_savia)
		if _charco_savia_visual != null and is_instance_valid(_charco_savia_visual):
			var esc_xz: float = 1.0 + pulso * 0.05
			_charco_savia_visual.scale = Vector3(esc_xz, 1.0, esc_xz)
		for idx_g: int in range(_gotas_savia_visual.size()):
			var gota: MeshInstance3D = _gotas_savia_visual[idx_g]
			if gota != null and is_instance_valid(gota):
				var esc_g: float = 1.0 + sin(_tiempo_pulso_savia * 1.4 + float(idx_g) * 1.6) * 0.12
				gota.scale = Vector3(esc_g, esc_g, esc_g)

	if tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Montanas" and not _recolectado:
		_tiempo_pulso_cristal_azul += delta * 2.4
		if _pivote_orbita_cristal_azul != null and is_instance_valid(_pivote_orbita_cristal_azul):
			_pivote_orbita_cristal_azul.rotate_y(1.4 * delta)
		if _halo_suelo_cristal_azul != null and is_instance_valid(_halo_suelo_cristal_azul):
			var esc_halo: float = 1.0 + sin(_tiempo_pulso_cristal_azul) * 0.08
			_halo_suelo_cristal_azul.scale = Vector3(esc_halo, 1.0, esc_halo)

	if tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Volcan" and not _recolectado:
		_tiempo_pulso_meteorito_volcan += delta * 3.0
		if _halo_suelo_meteorito_volcan != null and is_instance_valid(_halo_suelo_meteorito_volcan):
			var esc_halo_m: float = 1.0 + sin(_tiempo_pulso_meteorito_volcan) * 0.07
			_halo_suelo_meteorito_volcan.scale = Vector3(esc_halo_m, 1.0, esc_halo_m)


func reubicar_en_posicion_aleatoria() -> void:
	_temporizador_reubicacion = 0.0
	if tipo_nodo == "PEDESTAL_ARMA":
		return
	if proveedor_posicion_aleatoria.is_valid():
		var nueva_pos: Variant = proveedor_posicion_aleatoria.call()
		if nueva_pos is Vector3:
			global_position = nueva_pos
	else:
		var x_azar: float = GameManager.rng_mapa.randf_range(-38.0, 38.0)
		var z_azar: float = GameManager.rng_mapa.randf_range(-38.0, 38.0)
		global_position = Vector3(x_azar, 0.2, z_azar)


func desactivar_pedestal() -> void:
	_recolectado = true
	tiempo_restante_reaparicion = 0.0
	if colision_nodo != null:
		colision_nodo.set_deferred("disabled", true)
	if _montura_arma_pedestal != null:
		_montura_arma_pedestal.visible = false
	if _etiqueta_pedestal_3d != null:
		_etiqueta_pedestal_3d.visible = false


func esta_disponible() -> bool:
	return not _recolectado and tiempo_restante_reaparicion <= 0.0


func obtener_tiempo_reaparicion_objetivo() -> float:
	if tiempo_reaparicion_personalizado > 0.0:
		return tiempo_reaparicion_personalizado

	match tipo_nodo:
		"BAYA_CURATIVA":
			return TIEMPO_RESPAWN_BAYA_SEG
		"MATERIAL_ARMA":
			return TIEMPO_RESPAWN_MATERIAL_SEG
		"PEDESTAL_ARMA":
			return TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG
		_:
			return 30.0


func reaparecer_ahora() -> void:
	tiempo_restante_reaparicion = 0.0
	_recolectado = false
	_mejora_aplicada = false
	_temporizador_reubicacion = 0.0

	reubicar_en_posicion_aleatoria()

	if colision_nodo != null:
		colision_nodo.set_deferred("disabled", false)
	if raiz_visual != null:
		raiz_visual.visible = true
	if _base_agotada_visual != null:
		_base_agotada_visual.visible = false
	if _particulas_savia_visual != null and is_instance_valid(_particulas_savia_visual):
		_particulas_savia_visual.emitting = true
	if _particulas_cristal_azul != null and is_instance_valid(_particulas_cristal_azul):
		_particulas_cristal_azul.emitting = true
	if _particulas_meteorito_volcan != null and is_instance_valid(_particulas_meteorito_volcan):
		_particulas_meteorito_volcan.emitting = true

	if tipo_nodo == "PEDESTAL_ARMA":
		if _etiqueta_pedestal_3d != null:
			_etiqueta_pedestal_3d.visible = true
		if _montura_arma_pedestal != null:
			_montura_arma_pedestal.visible = true
		_asegurar_arma_pedestal()


func _on_ronda_iniciada_reaparicion(numero_ronda: int, _total_enemigos: int) -> void:
	if not reaparecer_habilitado or not reaparecer_al_iniciar_ronda:
		return

	if tipo_nodo == "PEDESTAL_ARMA":
		if not esta_disponible():
			if tiempo_restante_reaparicion > 0.0:
				tiempo_restante_reaparicion = maxf(0.0, tiempo_restante_reaparicion - (TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG * 0.5))
				if tiempo_restante_reaparicion <= 0.0:
					if numero_ronda >= RONDA_MINIMA_PEDESTAL_ARMA or forzar_disponible_inicial:
						reaparecer_ahora()
					else:
						desactivar_pedestal()
			elif numero_ronda >= RONDA_MINIMA_PEDESTAL_ARMA:
				if GameManager.rng_progresion.randf() <= PROBABILIDAD_APARICION_PEDESTAL_RONDA:
					reubicar_en_posicion_aleatoria()
					reaparecer_ahora()
		return

	# Para BAYA_CURATIVA y MATERIAL_ARMA
	if not esta_disponible():
		reubicar_en_posicion_aleatoria()
		reaparecer_ahora()


func interactuar(jugador: Node) -> void:
	if not esta_disponible():
		return

	_recolectado = true
	if colision_nodo != null:
		colision_nodo.set_deferred("disabled", true)
	if raiz_visual != null:
		raiz_visual.visible = false
	if _particulas_savia_visual != null and is_instance_valid(_particulas_savia_visual):
		_particulas_savia_visual.emitting = false
	if _particulas_cristal_azul != null and is_instance_valid(_particulas_cristal_azul):
		_particulas_cristal_azul.emitting = false
	if _particulas_meteorito_volcan != null and is_instance_valid(_particulas_meteorito_volcan):
		_particulas_meteorito_volcan.emitting = false
	if _montura_arma_pedestal != null:
		_montura_arma_pedestal.visible = false
	if _etiqueta_pedestal_3d != null:
		_etiqueta_pedestal_3d.visible = false

	if reaparecer_habilitado:
		if _base_agotada_visual != null:
			_base_agotada_visual.visible = true
		tiempo_restante_reaparicion = obtener_tiempo_reaparicion_objetivo()

	if tipo_nodo == "BAYA_CURATIVA":
		if jugador != null and jugador.has_method("modificar_salud"):
			jugador.call("modificar_salud", CURACION_BAYA_HP)
		AudioManager.reproducir_sfx_3d("sfx_berry_heal", global_position)
		if not reaparecer_habilitado:
			queue_free()
		return

	if tipo_nodo == "MATERIAL_ARMA":
		GameManager.ganar_experiencia_directa(XP_BASE_MATERIAL_ARMA)
		AudioManager.reproducir_sfx_3d("sfx_weapon_material", global_position)
		SignalBus.material_arma_recolectado.emit()
		mejora_arma_pendiente.emit(self)

		if aplicar_mejora_automatica_sin_ui and mejora_arma_pendiente.get_connections().is_empty():
			var es_principal: bool = true
			if jugador != null:
				var prop_principal: Variant = jugador.get("usando_arma_principal")
				if prop_principal is bool:
					es_principal = bool(prop_principal)
			var opcion_aleatoria: String = OPCIONES_MEJORA_VALIDAS[GameManager.rng_progresion.randi() % OPCIONES_MEJORA_VALIDAS.size()]
			aplicar_opcion_mejora_arma(es_principal, opcion_aleatoria)

		if not reaparecer_habilitado:
			queue_free()
		return

	if tipo_nodo == "PEDESTAL_ARMA":
		_entregar_arma_pedestal(jugador)
		if not reaparecer_habilitado:
			queue_free()
		return


func _entregar_arma_pedestal(jugador: Node) -> void:
	if _arma_pedestal_data == null:
		_asegurar_arma_pedestal()
	if _arma_pedestal_data == null:
		return

	var nueva_arma: WeaponData = _arma_pedestal_data
	var arma_reemplazada: WeaponData = null
	var slot_destino: String = "Principal"

	if GameManager.clase_actual == "Hechicero":
		arma_reemplazada = GameManager.arma_principal_equipada
		slot_destino = "Principal"
	elif jugador != null and jugador.get("usando_arma_principal") is bool and not bool(jugador.get("usando_arma_principal")) and GameManager.arma_secundaria_equipada != null:
		arma_reemplazada = GameManager.arma_secundaria_equipada
		slot_destino = "Secundaria"
	else:
		arma_reemplazada = GameManager.arma_principal_equipada
		slot_destino = "Principal"

	# Transferencia estricta de progresión: nivel, bonus de daño/velocidad y stacks elementales
	if arma_reemplazada != null:
		nueva_arma.nivel = arma_reemplazada.nivel
		nueva_arma.bonus_dano_pct = arma_reemplazada.bonus_dano_pct
		nueva_arma.bonus_velocidad_pct = arma_reemplazada.bonus_velocidad_pct
		nueva_arma.efectos_elementales = arma_reemplazada.efectos_elementales.duplicate(true)

	nueva_arma.slot = slot_destino
	if slot_destino == "Principal":
		GameManager.arma_principal_equipada = nueva_arma
		if GameManager.clase_actual == "Hechicero":
			GameManager.arma_secundaria_equipada = null
	else:
		GameManager.arma_secundaria_equipada = nueva_arma

	SignalBus.arma_cambiada.emit(GameManager.arma_principal_equipada, GameManager.arma_secundaria_equipada)

	if jugador != null and jugador.has_method("sincronizar_desde_game_manager"):
		jugador.call("sincronizar_desde_game_manager", false)

	AudioManager.reproducir_sfx_3d("sfx_weapon_material", global_position)


func aplicar_opcion_mejora_arma(es_principal: bool, tipo_mejora: String) -> void:
	if _mejora_aplicada:
		return
	if not OPCIONES_MEJORA_VALIDAS.has(tipo_mejora):
		push_warning("WeaponUpgradeNode: Tipo de mejora de arma inválido: %s" % tipo_mejora)
		return

	_mejora_aplicada = true
	GameManager.aplicar_mejora_arma(es_principal, tipo_mejora)
	mejora_arma_aplicada.emit(es_principal, tipo_mejora)

	if _recolectado and is_inside_tree() and not reaparecer_habilitado:
		queue_free()


func _construir_base_agotada_visual() -> void:
	var necesita_reconstruir: bool = (
		_base_agotada_visual == null
		or not is_instance_valid(_base_agotada_visual)
		or _bioma_agotado_construido != bioma_visual
		or _tipo_agotado_construido != tipo_nodo
	)
	if not necesita_reconstruir:
		return

	var estaba_visible: bool = false
	if _base_agotada_visual != null and is_instance_valid(_base_agotada_visual):
		estaba_visible = _base_agotada_visual.visible
		remove_child(_base_agotada_visual)
		_base_agotada_visual.queue_free()
		_base_agotada_visual = null

	_bioma_agotado_construido = bioma_visual
	_tipo_agotado_construido = tipo_nodo

	_base_agotada_visual = MeshInstance3D.new()
	_base_agotada_visual.name = "ExhaustedBaseVisual"

	if tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Bosque":
		# Tocón seco de corteza oscura sin savia (visible únicamente mientras _recolectado == true)
		var mat_tocon: StandardMaterial3D = StandardMaterial3D.new()
		mat_tocon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_tocon.albedo_color = Color(0.24, 0.17, 0.12, 1.0)
		mat_tocon.roughness = 0.96

		var mat_interior: StandardMaterial3D = StandardMaterial3D.new()
		mat_interior.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_interior.albedo_color = Color(0.14, 0.10, 0.07, 1.0)
		mat_interior.roughness = 0.98

		var malla_tocon: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.86, 0.82, 0.62, 0.58, 0.58, 0.02)
		malla_tocon.surface_set_material(0, mat_tocon)
		_base_agotada_visual.mesh = malla_tocon
		_base_agotada_visual.set_surface_override_material(0, mat_tocon)
		_base_agotada_visual.position = Vector3(0.0, 0.29, 0.0)

		var corte_sup: MeshInstance3D = MeshInstance3D.new()
		corte_sup.name = "DryStumpCore"
		var cyl_corte: CylinderMesh = CylinderMesh.new()
		cyl_corte.radial_segments = 7
		cyl_corte.top_radius = 0.26
		cyl_corte.bottom_radius = 0.28
		cyl_corte.height = 0.04
		cyl_corte.material = mat_interior
		corte_sup.mesh = cyl_corte
		corte_sup.position = Vector3(0.0, 0.29, 0.0)
		_base_agotada_visual.add_child(corte_sup)

		for idx_rs: int in range(3):
			var ang_rs: float = float(idx_rs) * (TAU / 3.0) + 0.35
			var raiz_m: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.22, 0.34, 0.12, 0.18, 0.36, -0.06)
			LowPolyModelFactory.agregar_malla_custom(
				_base_agotada_visual,
				"DryStumpRoot_%d" % idx_rs,
				raiz_m,
				Vector3(cos(ang_rs) * 0.42, -0.14, sin(ang_rs) * 0.42),
				Vector3(0.0, -rad_to_deg(ang_rs), 24.0),
				mat_tocon
			)
	elif tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Montanas":
		# Zócalo oscuro de pizarra helada con alvéolos vacíos de cristal durante el cooldown
		var mat_pizarra_ag: StandardMaterial3D = StandardMaterial3D.new()
		mat_pizarra_ag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_pizarra_ag.albedo_color = Color(0.11, 0.14, 0.22, 1.0)
		mat_pizarra_ag.roughness = 0.92

		var mat_alveolo: StandardMaterial3D = StandardMaterial3D.new()
		mat_alveolo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_alveolo.albedo_color = Color(0.05, 0.08, 0.15, 1.0)
		mat_alveolo.roughness = 0.96

		var malla_base_ag: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.24, 1.20, 0.86, 0.82, 0.30, 0.01)
		malla_base_ag.surface_set_material(0, mat_pizarra_ag)
		_base_agotada_visual.mesh = malla_base_ag
		_base_agotada_visual.set_surface_override_material(0, mat_pizarra_ag)
		_base_agotada_visual.position = Vector3(0.0, 0.15, 0.0)

		var pos_alveolos: Array[Vector3] = [
			Vector3(0.0, 0.16, 0.0),
			Vector3(-0.24, 0.15, -0.14),
			Vector3(0.24, 0.15, -0.10),
			Vector3(0.02, 0.15, 0.24),
		]
		for idx_alv: int in range(pos_alveolos.size()):
			var alv_m: MeshInstance3D = MeshInstance3D.new()
			alv_m.name = "EmptyCrystalSocket_%d" % idx_alv
			var cyl_alv: CylinderMesh = CylinderMesh.new()
			cyl_alv.radial_segments = 6
			cyl_alv.top_radius = 0.15 if idx_alv == 0 else 0.10
			cyl_alv.bottom_radius = 0.18 if idx_alv == 0 else 0.12
			cyl_alv.height = 0.05
			cyl_alv.material = mat_alveolo
			alv_m.mesh = cyl_alv
			alv_m.position = pos_alveolos[idx_alv]
			_base_agotada_visual.add_child(alv_m)
	elif tipo_nodo == "MATERIAL_ARMA" and bioma_visual == "Volcan":
		# Cráter enfriado de ceniza y escoria gris oscura sin brillo ni partículas
		var mat_escoria_ag: StandardMaterial3D = StandardMaterial3D.new()
		mat_escoria_ag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_escoria_ag.albedo_color = Color(0.18, 0.17, 0.19, 1.0)
		mat_escoria_ag.roughness = 0.96

		var mat_ceniza_ag: StandardMaterial3D = StandardMaterial3D.new()
		mat_ceniza_ag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_ceniza_ag.albedo_color = Color(0.28, 0.27, 0.28, 1.0)
		mat_ceniza_ag.roughness = 0.98

		var malla_crater_ag: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.36, 1.32, 0.96, 0.92, 0.26, 0.0)
		malla_crater_ag.surface_set_material(0, mat_escoria_ag)
		_base_agotada_visual.mesh = malla_crater_ag
		_base_agotada_visual.set_surface_override_material(0, mat_escoria_ag)
		_base_agotada_visual.position = Vector3(0.0, 0.13, 0.0)

		var hueco_ceniza: MeshInstance3D = MeshInstance3D.new()
		hueco_ceniza.name = "CooledAshDepression"
		var cyl_cen: CylinderMesh = CylinderMesh.new()
		cyl_cen.radial_segments = 6
		cyl_cen.top_radius = 0.36
		cyl_cen.bottom_radius = 0.42
		cyl_cen.height = 0.04
		cyl_cen.material = mat_ceniza_ag
		hueco_ceniza.mesh = cyl_cen
		hueco_ceniza.position = Vector3(0.0, 0.14, 0.0)
		_base_agotada_visual.add_child(hueco_ceniza)

		for idx_sl: int in range(4):
			var ang_sl: float = float(idx_sl) * (TAU / 4.0) + 0.45
			LowPolyModelFactory.agregar_malla_custom(
				_base_agotada_visual,
				"CooledSlagChunk_%d" % idx_sl,
				LowPolyModelFactory.crear_prisma_trapezoidal(0.36, 0.28, 0.16, 0.14, 0.28, -0.04),
				Vector3(cos(ang_sl) * 0.56, 0.06, sin(ang_sl) * 0.56),
				Vector3(0.0, -rad_to_deg(ang_sl), 18.0),
				mat_escoria_ag
			)
	else:
		var malla_cil: CylinderMesh = CylinderMesh.new()
		malla_cil.top_radius = 0.28
		malla_cil.bottom_radius = 0.34
		malla_cil.height = 0.18
		malla_cil.radial_segments = 8

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color = Color(0.22, 0.22, 0.24, 1.0)
		mat.roughness = 0.95
		malla_cil.material = mat

		_base_agotada_visual.mesh = malla_cil
		_base_agotada_visual.position = Vector3(0.0, 0.09, 0.0)

	_base_agotada_visual.visible = estaba_visible
	add_child(_base_agotada_visual)


func _actualizar_apariencia_segun_tipo() -> void:
	_construir_base_agotada_visual()
	if tipo_nodo == "PEDESTAL_ARMA":
		_configurar_componentes_pedestal()
		if malla_nucleo != null:
			malla_nucleo.visible = false
		if _cluster_baya_visual != null:
			_cluster_baya_visual.visible = false
		if _cluster_material_visual != null:
			_cluster_material_visual.visible = false
		return

	if _columna_pedestal_visual != null:
		_columna_pedestal_visual.visible = false
	if _montura_arma_pedestal != null:
		_montura_arma_pedestal.visible = false
	if _etiqueta_pedestal_3d != null:
		_etiqueta_pedestal_3d.visible = false

	if malla_nucleo != null:
		malla_nucleo.visible = false

	if tipo_nodo == "BAYA_CURATIVA":
		if _cluster_material_visual != null:
			_cluster_material_visual.visible = false
		_construir_cluster_baya_curativa()
		if _cluster_baya_visual != null:
			_cluster_baya_visual.visible = true
	else:
		if _cluster_baya_visual != null:
			_cluster_baya_visual.visible = false
		_construir_cluster_material_arma()
		if _cluster_material_visual != null:
			_cluster_material_visual.visible = true


func _construir_cluster_baya_curativa() -> void:
	if _cluster_baya_visual != null and is_instance_valid(_cluster_baya_visual):
		return
	if raiz_visual == null:
		return

	_cluster_baya_visual = Node3D.new()
	_cluster_baya_visual.name = "BushVisualCluster"
	raiz_visual.add_child(_cluster_baya_visual)

	var mat_tallo: StandardMaterial3D = StandardMaterial3D.new()
	mat_tallo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_tallo.albedo_color = Color(0.35, 0.22, 0.12, 1.0)
	mat_tallo.roughness = 0.90

	# 2 tallos leñosos cilíndricos
	var tallo1: MeshInstance3D = MeshInstance3D.new()
	tallo1.name = "Stem1"
	var cil1: CylinderMesh = CylinderMesh.new()
	cil1.top_radius = 0.035
	cil1.bottom_radius = 0.045
	cil1.height = 0.45
	cil1.radial_segments = 6
	cil1.material = mat_tallo
	tallo1.mesh = cil1
	tallo1.position = Vector3(-0.06, 0.22, 0.04)
	tallo1.rotation = Vector3(0.08, 0.0, -0.14)
	_cluster_baya_visual.add_child(tallo1)

	var tallo2: MeshInstance3D = MeshInstance3D.new()
	tallo2.name = "Stem2"
	var cil2: CylinderMesh = CylinderMesh.new()
	cil2.top_radius = 0.03
	cil2.bottom_radius = 0.04
	cil2.height = 0.40
	cil2.radial_segments = 6
	cil2.material = mat_tallo
	tallo2.mesh = cil2
	tallo2.position = Vector3(0.07, 0.20, -0.05)
	tallo2.rotation = Vector3(-0.10, 0.0, 0.16)
	_cluster_baya_visual.add_child(tallo2)

	# 4 esferas de follaje
	var mat_follaje: StandardMaterial3D = StandardMaterial3D.new()
	mat_follaje.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_follaje.albedo_color = Color(0.18, 0.52, 0.22, 1.0)
	mat_follaje.roughness = 0.85

	var config_follaje: Array[Dictionary] = [
		{"pos": Vector3(0.0, 0.44, 0.0), "r": 0.28, "h": 0.54},
		{"pos": Vector3(-0.18, 0.36, 0.12), "r": 0.22, "h": 0.44},
		{"pos": Vector3(0.16, 0.38, -0.10), "r": 0.20, "h": 0.40},
		{"pos": Vector3(0.06, 0.48, 0.14), "r": 0.19, "h": 0.38},
	]
	for idx_f: int in range(config_follaje.size()):
		var info_f: Dictionary = config_follaje[idx_f]
		var follaje: MeshInstance3D = MeshInstance3D.new()
		follaje.name = "Foliage%d" % (idx_f + 1)
		var esf_f: SphereMesh = SphereMesh.new()
		esf_f.radius = float(info_f["r"])
		esf_f.height = float(info_f["h"])
		esf_f.radial_segments = 8
		esf_f.rings = 4
		esf_f.material = mat_follaje
		follaje.mesh = esf_f
		follaje.position = info_f["pos"] as Vector3
		_cluster_baya_visual.add_child(follaje)

	# 6 bayas esféricas brillantes con colores de bioma
	var mat_baya: StandardMaterial3D = StandardMaterial3D.new()
	mat_baya.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_baya.roughness = 0.22
	mat_baya.metallic = 0.15
	match bioma_visual:
		"Montanas":
			mat_baya.albedo_color = Color(0.40, 0.70, 1.0, 1.0)
			mat_baya.emission_enabled = true
			mat_baya.emission = Color(0.40, 0.70, 1.0) * 0.45
		"Volcan":
			mat_baya.albedo_color = Color(1.0, 0.45, 0.05, 1.0)
			mat_baya.emission_enabled = true
			mat_baya.emission = Color(1.0, 0.45, 0.05) * 0.75
		_:
			mat_baya.albedo_color = Color(0.85, 0.15, 0.25, 1.0)
			mat_baya.emission_enabled = true
			mat_baya.emission = Color(0.85, 0.15, 0.25) * 0.35

	var pos_bayas: Array[Vector3] = [
		Vector3(-0.16, 0.50, 0.22),
		Vector3(0.18, 0.46, 0.18),
		Vector3(-0.20, 0.40, -0.12),
		Vector3(0.12, 0.54, -0.16),
		Vector3(0.02, 0.62, 0.08),
		Vector3(-0.06, 0.34, 0.26),
	]
	for idx_b: int in range(pos_bayas.size()):
		var baya: MeshInstance3D = MeshInstance3D.new()
		baya.name = "Berry%d" % (idx_b + 1)
		var esf_b: SphereMesh = SphereMesh.new()
		esf_b.radius = 0.065
		esf_b.height = 0.13
		esf_b.radial_segments = 6
		esf_b.rings = 3
		esf_b.material = mat_baya
		baya.mesh = esf_b
		baya.position = pos_bayas[idx_b]
		_cluster_baya_visual.add_child(baya)


func _construir_cluster_material_arma() -> void:
	if raiz_visual == null:
		return
	if _cluster_material_visual != null and is_instance_valid(_cluster_material_visual):
		if _bioma_cluster_construido == bioma_visual:
			return
		raiz_visual.remove_child(_cluster_material_visual)
		_cluster_material_visual.queue_free()
		_cluster_material_visual = null

	_bioma_cluster_construido = bioma_visual
	_charco_savia_visual = null
	_gotas_savia_visual.clear()
	_particulas_savia_visual = null
	_pivote_orbita_cristal_azul = null
	_halo_suelo_cristal_azul = null
	_particulas_cristal_azul = null
	_halo_suelo_meteorito_volcan = null
	_particulas_meteorito_volcan = null

	_cluster_material_visual = Node3D.new()
	_cluster_material_visual.name = "MaterialVisualCluster"
	raiz_visual.add_child(_cluster_material_visual)

	if bioma_visual == "Bosque":
		# Base terrosa/musgosa conservando el nombre RockBase por compatibilidad heredada
		var base_roca: MeshInstance3D = MeshInstance3D.new()
		base_roca.name = "RockBase"
		var cil_roca: CylinderMesh = CylinderMesh.new()
		cil_roca.top_radius = 0.62
		cil_roca.bottom_radius = 0.84
		cil_roca.height = 0.20
		cil_roca.radial_segments = 7
		var mat_tierra_musgo: StandardMaterial3D = StandardMaterial3D.new()
		mat_tierra_musgo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_tierra_musgo.albedo_color = Color(0.24, 0.30, 0.16, 1.0)
		mat_tierra_musgo.roughness = 0.94
		cil_roca.material = mat_tierra_musgo
		base_roca.mesh = cil_roca
		base_roca.position = Vector3(0.0, 0.10, 0.0)
		_cluster_material_visual.add_child(base_roca)

		var arbol_savia: Node3D = Node3D.new()
		arbol_savia.name = "GoldenSapTreeRoot"
		_cluster_material_visual.add_child(arbol_savia)

		var mat_corteza: StandardMaterial3D = StandardMaterial3D.new()
		mat_corteza.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_corteza.albedo_color = Color(0.31, 0.19, 0.11, 1.0)
		mat_corteza.roughness = 0.92

		var mat_corteza_osc: StandardMaterial3D = StandardMaterial3D.new()
		mat_corteza_osc.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_corteza_osc.albedo_color = Color(0.14, 0.09, 0.05, 1.0)
		mat_corteza_osc.roughness = 0.96

		var mat_savia: StandardMaterial3D = StandardMaterial3D.new()
		mat_savia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_savia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_savia.albedo_color = Color(1.0, 0.78, 0.14, 1.0)

		var mat_savia_clara: StandardMaterial3D = StandardMaterial3D.new()
		mat_savia_clara.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_savia_clara.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_savia_clara.albedo_color = Color(1.0, 0.90, 0.36, 1.0)

		var mat_hoja_verde: StandardMaterial3D = StandardMaterial3D.new()
		mat_hoja_verde.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_hoja_verde.albedo_color = Color(0.14, 0.42, 0.17, 1.0)
		mat_hoja_verde.roughness = 0.90

		var mat_hoja_oro: StandardMaterial3D = StandardMaterial3D.new()
		mat_hoja_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_hoja_oro.albedo_color = Color(0.92, 0.68, 0.16, 1.0)
		mat_hoja_oro.roughness = 0.84

		# 4 raíces facetadas ancladas en y = 0.0
		for idx_r: int in range(4):
			var ang_r: float = float(idx_r) * (TAU / 4.0) + 0.45
			var malla_raiz: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.28, 0.46, 0.14, 0.24, 0.66, -0.08)
			LowPolyModelFactory.agregar_malla_custom(
				arbol_savia,
				"SapTreeRoot_%d" % idx_r,
				malla_raiz,
				Vector3(cos(ang_r) * 0.48, 0.24, sin(ang_r) * 0.48),
				Vector3(0.0, -rad_to_deg(ang_r), 34.0),
				mat_corteza
			)

		# Tronco nudoso en 2 tramos facetados inclinados (~3.4 m)
		var malla_tronco_inf: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.84, 0.80, 0.56, 0.54, 1.85, -0.06)
		LowPolyModelFactory.agregar_malla_custom(
			arbol_savia,
			"SapTreeTrunkBase",
			malla_tronco_inf,
			Vector3(0.0, 0.92, 0.0),
			Vector3(3.0, 12.0, -2.5),
			mat_corteza
		)
		var malla_tronco_sup: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.56, 0.54, 0.36, 0.36, 1.65, 0.08)
		LowPolyModelFactory.agregar_malla_custom(
			arbol_savia,
			"SapTreeTrunkUpper",
			malla_tronco_sup,
			Vector3(0.06, 2.55, -0.04),
			Vector3(-4.0, -8.0, 4.0),
			mat_corteza
		)

		# Ramas diagonales altas
		var malla_rama: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.22, 0.22, 0.10, 0.10, 1.05)
		LowPolyModelFactory.agregar_malla_custom(arbol_savia, "SapTreeBranch_0", malla_rama, Vector3(-0.46, 2.85, -0.10), Vector3(8.0, 0.0, 42.0), mat_corteza)
		LowPolyModelFactory.agregar_malla_custom(arbol_savia, "SapTreeBranch_1", malla_rama, Vector3(0.48, 2.95, 0.14), Vector3(-10.0, 0.0, -38.0), mat_corteza)

		# Hendidura frontal en la corteza de donde brota la savia dorada
		var malla_hend: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.24, 0.14, 0.16, 0.10, 0.68)
		LowPolyModelFactory.agregar_malla_custom(arbol_savia, "SapBarkHollow", malla_hend, Vector3(0.0, 1.44, -0.32), Vector3(6.0, 0.0, 0.0), mat_corteza_osc)

		# 3 vetas/regueros luminosos de savia dorada bajando hasta el charco
		var vetas_cfg: Array[Dictionary] = [
			{"pos": Vector3(0.0, 0.84, -0.37), "rot": Vector3(12.0, 0.0, 0.0), "w_inf": 0.18, "w_sup": 0.11, "h": 1.32},
			{"pos": Vector3(-0.18, 0.72, -0.31), "rot": Vector3(14.0, 18.0, 10.0), "w_inf": 0.13, "w_sup": 0.07, "h": 1.12},
			{"pos": Vector3(0.17, 0.70, -0.30), "rot": Vector3(14.0, -18.0, -10.0), "w_inf": 0.13, "w_sup": 0.07, "h": 1.08},
		]
		for idx_v: int in range(vetas_cfg.size()):
			var vc: Dictionary = vetas_cfg[idx_v]
			var malla_veta: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
				float(vc["w_inf"]), 0.08, float(vc["w_sup"]), 0.06, float(vc["h"])
			)
			LowPolyModelFactory.agregar_malla_custom(
				arbol_savia,
				"GoldenSapVein_%d" % idx_v,
				malla_veta,
				vc["pos"] as Vector3,
				vc["rot"] as Vector3,
				mat_savia if idx_v != 0 else mat_savia_clara
			)

		# 3 gotas brillantes de ámbar dorado colgando en la hendidura y regueros
		var gotas_pos: Array[Vector3] = [
			Vector3(0.0, 1.24, -0.43),
			Vector3(-0.16, 0.88, -0.39),
			Vector3(0.15, 0.74, -0.38),
		]
		for idx_gd: int in range(gotas_pos.size()):
			var gota: MeshInstance3D = MeshInstance3D.new()
			gota.name = "GoldenSapDrop_%d" % idx_gd
			var pm_gota: PrismMesh = PrismMesh.new()
			pm_gota.size = Vector3(0.12, 0.22, 0.12)
			pm_gota.material = mat_savia_clara if (idx_gd == 0) else mat_savia
			gota.mesh = pm_gota
			gota.position = gotas_pos[idx_gd]
			gota.rotation_degrees = Vector3(180.0, float(idx_gd) * 40.0, 0.0)
			arbol_savia.add_child(gota)
			_gotas_savia_visual.append(gota)

		# Charco dorado luminoso facetado en la base (y = 0.04)
		var charco: MeshInstance3D = MeshInstance3D.new()
		charco.name = "GoldenSapPoolMesh"
		var cyl_charco: CylinderMesh = CylinderMesh.new()
		cyl_charco.radial_segments = 7
		cyl_charco.top_radius = 0.64
		cyl_charco.bottom_radius = 0.72
		cyl_charco.height = 0.05
		cyl_charco.material = mat_savia
		charco.mesh = cyl_charco
		charco.position = Vector3(0.0, 0.04, -0.30)
		arbol_savia.add_child(charco)
		_charco_savia_visual = charco

		# 4 volúmenes facetados de copa otoñal/esmeralda (y = 3.1 m a 4.4 m, sin colisionadores extra)
		var copas_cfg: Array[Dictionary] = [
			{"pos": Vector3(0.0, 3.65, 0.0), "rad": 1.12, "h": 1.35, "oro": false},
			{"pos": Vector3(-0.72, 3.30, -0.24), "rad": 0.82, "h": 1.05, "oro": true},
			{"pos": Vector3(0.74, 3.38, 0.22), "rad": 0.85, "h": 1.08, "oro": false},
			{"pos": Vector3(0.06, 4.18, -0.10), "rad": 0.68, "h": 0.92, "oro": true},
		]
		for idx_cp: int in range(copas_cfg.size()):
			var cc: Dictionary = copas_cfg[idx_cp]
			var copa_m: MeshInstance3D = MeshInstance3D.new()
			copa_m.name = "SapTreeCanopy_%d" % idx_cp
			var sph_cp: SphereMesh = SphereMesh.new()
			sph_cp.radial_segments = 6
			sph_cp.rings = 4
			sph_cp.radius = float(cc["rad"])
			sph_cp.height = float(cc["h"])
			sph_cp.material = mat_hoja_oro if bool(cc["oro"]) else mat_hoja_verde
			copa_m.mesh = sph_cp
			copa_m.position = cc["pos"] as Vector3
			copa_m.rotation_degrees = Vector3(float(idx_cp) * 7.0 - 6.0, float(idx_cp) * 48.0, float(idx_cp) * 5.0 - 5.0)
			arbol_savia.add_child(copa_m)

		# Partículas descendentes de savia dorada
		var part_savia: CPUParticles3D = CPUParticles3D.new()
		part_savia.name = "GoldenSapDripParticles"
		part_savia.amount = 8
		part_savia.lifetime = 0.9
		part_savia.local_coords = true
		part_savia.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		part_savia.emission_box_extents = Vector3(0.24, 0.12, 0.14)
		part_savia.direction = Vector3(0.0, -1.0, 0.0)
		part_savia.spread = 14.0
		part_savia.initial_velocity_min = 0.30
		part_savia.initial_velocity_max = 0.70
		part_savia.gravity = Vector3(0.0, -2.8, 0.0)
		var mesh_gota_p: BoxMesh = BoxMesh.new()
		mesh_gota_p.size = Vector3(0.075, 0.10, 0.075)
		mesh_gota_p.material = mat_savia_clara
		part_savia.mesh = mesh_gota_p
		part_savia.position = Vector3(0.0, 1.38, -0.38)
		part_savia.emitting = not _recolectado
		arbol_savia.add_child(part_savia)
		_particulas_savia_visual = part_savia

		# Etiqueta discreta 3D
		var etiq_savia: Label3D = Label3D.new()
		etiq_savia.name = "SapNodeLabel3D"
		etiq_savia.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		etiq_savia.no_depth_test = false
		etiq_savia.font_size = 20
		etiq_savia.outline_size = 6
		etiq_savia.outline_modulate = Color(0.08, 0.06, 0.02, 1.0)
		etiq_savia.text = "[E] Savia dorada"
		etiq_savia.modulate = Color(1.0, 0.86, 0.28, 1.0)
		etiq_savia.position = Vector3(0.0, 1.95, 0.0)
		arbol_savia.add_child(etiq_savia)
		return

	if bioma_visual == "Montanas":
		# Fase 16.1: Drusa monumental facetada de cristales azules zafiro-cian sobre pizarra oscura de contraste
		var mat_pizarra: StandardMaterial3D = StandardMaterial3D.new()
		mat_pizarra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_pizarra.albedo_color = Color(0.11, 0.14, 0.22, 1.0)
		mat_pizarra.roughness = 0.88
		mat_pizarra.metallic = 0.18

		var mat_pizarra_osc: StandardMaterial3D = StandardMaterial3D.new()
		mat_pizarra_osc.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_pizarra_osc.albedo_color = Color(0.07, 0.09, 0.16, 1.0)
		mat_pizarra_osc.roughness = 0.94

		var mat_zafiro: StandardMaterial3D = StandardMaterial3D.new()
		mat_zafiro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_zafiro.albedo_color = Color(0.14, 0.56, 1.0, 1.0)
		mat_zafiro.roughness = 0.18
		mat_zafiro.metallic = 0.25
		mat_zafiro.emission_enabled = true
		mat_zafiro.emission = Color(0.14, 0.56, 1.0, 1.0) * 0.72

		var mat_cian_unshaded: StandardMaterial3D = StandardMaterial3D.new()
		mat_cian_unshaded.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_cian_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_cian_unshaded.albedo_color = Color(0.42, 0.94, 1.0, 1.0)

		var mat_zafiro_unshaded: StandardMaterial3D = StandardMaterial3D.new()
		mat_zafiro_unshaded.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_zafiro_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_zafiro_unshaded.albedo_color = Color(0.18, 0.68, 1.0, 1.0)

		var mat_halo_suelo: StandardMaterial3D = StandardMaterial3D.new()
		mat_halo_suelo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_halo_suelo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_halo_suelo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_halo_suelo.albedo_color = Color(0.25, 0.84, 1.0, 0.34)

		var mat_haz_guia: StandardMaterial3D = StandardMaterial3D.new()
		mat_haz_guia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_haz_guia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_haz_guia.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_haz_guia.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat_haz_guia.albedo_color = Color(0.28, 0.85, 1.0, 0.15)

		# Zócalo oscuro de pizarra helada conservando el nombre exacto RockBase
		var malla_zocalo: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.38, 1.32, 0.96, 0.92, 0.36, 0.02)
		LowPolyModelFactory.agregar_malla_custom(
			_cluster_material_visual,
			"RockBase",
			malla_zocalo,
			Vector3(0.0, 0.18, 0.0),
			Vector3(0.0, 18.0, 0.0),
			mat_pizarra
		)

		# Prisma auxiliar directo bajo MaterialVisualCluster por compatibilidad con pruebas heredadas
		var malla_pr3: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.22, 0.14, 0.20, 0.32, 0.22)
		LowPolyModelFactory.agregar_malla_custom(
			_cluster_material_visual,
			"CrystalPrism3",
			malla_pr3,
			Vector3(0.32, 0.28, 0.26),
			Vector3(24.0, -35.0, -26.0),
			mat_zafiro
		)

		var nodo_cristal: Node3D = Node3D.new()
		nodo_cristal.name = "BlueCrystalNodeRoot"
		_cluster_material_visual.add_child(nodo_cristal)

		# 4 esquirlas oscuras perimetrales de pizarra enmarcando la drusa azul
		for idx_bs: int in range(4):
			var ang_bs: float = float(idx_bs) * (TAU / 4.0) + 0.55
			var malla_esquirla_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.46, 0.38, 0.18, 0.16, 0.58, -0.06)
			LowPolyModelFactory.agregar_malla_custom(
				nodo_cristal,
				"CrystalBaseShard_%d" % idx_bs,
				malla_esquirla_base,
				Vector3(cos(ang_bs) * 0.62, 0.24, sin(ang_bs) * 0.62),
				Vector3(sin(ang_bs) * 22.0, -rad_to_deg(ang_bs), -cos(ang_bs) * 22.0),
				mat_pizarra_osc if idx_bs % 2 == 0 else mat_pizarra
			)

		# Aguja monumental central (2.15 m) + punta biselada y núcleo cian brillante
		var malla_aguja_cuerpo: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.56, 0.54, 0.38, 0.36, 1.48)
		var aguja_principal: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			nodo_cristal,
			"BlueCrystalMainSpire",
			malla_aguja_cuerpo,
			Vector3(0.0, 0.98, 0.0),
			Vector3(0.0, 22.0, 0.0),
			mat_zafiro
		)
		var malla_aguja_punta: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.38, 0.26, 0.36, 0.18, 0.67)
		LowPolyModelFactory.agregar_malla_custom(
			aguja_principal,
			"BlueCrystalMainTip",
			malla_aguja_punta,
			Vector3(0.0, 0.72, 0.0),
			Vector3.ZERO,
			mat_zafiro_unshaded
		)
		var malla_nucleo_cian: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.24, 0.16, 0.22, 0.78, 0.68)
		LowPolyModelFactory.agregar_malla_custom(
			aguja_principal,
			"BlueCrystalCoreGlow",
			malla_nucleo_cian,
			Vector3(0.0, -0.18, 0.0),
			Vector3(0.0, 45.0, 0.0),
			mat_cian_unshaded
		)

		# 6 cristales secundarios divergentes inclinados entre 18° y 42°
		var racimo_cfg: Array[Dictionary] = [
			{"pos": Vector3(-0.36, 0.32, -0.22), "rot": Vector3(-24.0, 20.0, 28.0), "w": 0.28, "h_c": 0.78, "h_p": 0.42, "cian": false},
			{"pos": Vector3(0.38, 0.30, -0.18), "rot": Vector3(-20.0, -30.0, -34.0), "w": 0.26, "h_c": 0.70, "h_p": 0.38, "cian": true},
			{"pos": Vector3(-0.26, 0.28, 0.34), "rot": Vector3(30.0, 52.0, 22.0), "w": 0.25, "h_c": 0.64, "h_p": 0.34, "cian": true},
			{"pos": Vector3(0.28, 0.26, 0.32), "rot": Vector3(26.0, -48.0, -28.0), "w": 0.24, "h_c": 0.60, "h_p": 0.32, "cian": false},
			{"pos": Vector3(0.02, 0.30, -0.42), "rot": Vector3(-38.0, 8.0, -10.0), "w": 0.22, "h_c": 0.56, "h_p": 0.30, "cian": true},
			{"pos": Vector3(-0.46, 0.24, 0.06), "rot": Vector3(12.0, 14.0, 40.0), "w": 0.20, "h_c": 0.48, "h_p": 0.28, "cian": false},
		]
		for idx_cl: int in range(racimo_cfg.size()):
			var cc: Dictionary = racimo_cfg[idx_cl]
			var w_c: float = float(cc["w"])
			var malla_sec: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(w_c, w_c * 0.66, w_c * 0.92, float(cc["h_c"]), float(cc["h_p"]))
			LowPolyModelFactory.agregar_malla_custom(
				nodo_cristal,
				"BlueCrystalCluster_%d" % idx_cl,
				malla_sec,
				cc["pos"] as Vector3,
				cc["rot"] as Vector3,
				mat_cian_unshaded if bool(cc["cian"]) else mat_zafiro
			)

		# Halo rúnico octogonal plano en el suelo (y = 0.05, sin TorusMesh)
		var halo_suelo: MeshInstance3D = MeshInstance3D.new()
		halo_suelo.name = "BlueCrystalFloorGlowMesh"
		halo_suelo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cyl_halo: CylinderMesh = CylinderMesh.new()
		cyl_halo.radial_segments = 8
		cyl_halo.top_radius = 1.24
		cyl_halo.bottom_radius = 1.32
		cyl_halo.height = 0.025
		cyl_halo.material = mat_halo_suelo
		halo_suelo.mesh = cyl_halo
		halo_suelo.position = Vector3(0.0, 0.05, 0.0)
		nodo_cristal.add_child(halo_suelo)
		_halo_suelo_cristal_azul = halo_suelo

		# 2 esquirlas facetadas levitantes orbitando a y = 1.65 m
		_pivote_orbita_cristal_azul = Node3D.new()
		_pivote_orbita_cristal_azul.name = "BlueCrystalOrbitPivot"
		_pivote_orbita_cristal_azul.position = Vector3(0.0, 1.65, 0.0)
		nodo_cristal.add_child(_pivote_orbita_cristal_azul)
		for idx_orb: int in range(2):
			var signo_orb: float = -1.0 if idx_orb == 0 else 1.0
			var malla_orb: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.14, 0.09, 0.13, 0.14, 0.18)
			LowPolyModelFactory.agregar_malla_custom(
				_pivote_orbita_cristal_azul,
				"BlueCrystalOrbitShard_%d" % idx_orb,
				malla_orb,
				Vector3(signo_orb * 0.62, float(idx_orb) * 0.16 - 0.08, signo_orb * -0.18),
				Vector3(16.0 * signo_orb, float(idx_orb) * 180.0, -22.0 * signo_orb),
				mat_cian_unshaded
			)

		# Haz guía vertical translúcido sin sombras ni OmniLight3D
		var haz_guia: MeshInstance3D = MeshInstance3D.new()
		haz_guia.name = "BlueCrystalBeaconBeam"
		haz_guia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cyl_haz: CylinderMesh = CylinderMesh.new()
		cyl_haz.radial_segments = 8
		cyl_haz.top_radius = 0.14
		cyl_haz.bottom_radius = 0.26
		cyl_haz.height = 5.5
		cyl_haz.material = mat_haz_guia
		haz_guia.mesh = cyl_haz
		haz_guia.position = Vector3(0.0, 2.95, 0.0)
		nodo_cristal.add_child(haz_guia)

		# Partículas ascendentes azul eléctrico / blanco hielo
		var part_cristal: CPUParticles3D = CPUParticles3D.new()
		part_cristal.name = "BlueCrystalAuraParticles"
		part_cristal.amount = 10
		part_cristal.lifetime = 1.1
		part_cristal.local_coords = true
		part_cristal.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		part_cristal.emission_box_extents = Vector3(0.52, 0.35, 0.52)
		part_cristal.direction = Vector3(0.0, 1.0, 0.0)
		part_cristal.spread = 18.0
		part_cristal.initial_velocity_min = 0.45
		part_cristal.initial_velocity_max = 1.05
		part_cristal.gravity = Vector3(0.0, 0.25, 0.0)
		var mat_chispa_azul: StandardMaterial3D = StandardMaterial3D.new()
		mat_chispa_azul.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_chispa_azul.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_chispa_azul.albedo_color = Color(0.68, 0.96, 1.0, 1.0)
		var mesh_chispa: BoxMesh = BoxMesh.new()
		mesh_chispa.size = Vector3(0.075, 0.11, 0.075)
		mesh_chispa.material = mat_chispa_azul
		part_cristal.mesh = mesh_chispa
		part_cristal.position = Vector3(0.0, 0.95, 0.0)
		part_cristal.emitting = not _recolectado
		nodo_cristal.add_child(part_cristal)
		_particulas_cristal_azul = part_cristal

		# Etiqueta 3D legible
		var etiq_cristal: Label3D = Label3D.new()
		etiq_cristal.name = "CrystalNodeLabel3D"
		etiq_cristal.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		etiq_cristal.no_depth_test = false
		etiq_cristal.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		etiq_cristal.font_size = 20
		etiq_cristal.outline_size = 6
		etiq_cristal.outline_modulate = Color(0.04, 0.09, 0.18, 1.0)
		etiq_cristal.text = "[E] Cristal azul"
		etiq_cristal.modulate = Color(0.55, 0.95, 1.0, 1.0)
		etiq_cristal.position = Vector3(0.0, 2.55, 0.0)
		nodo_cristal.add_child(etiq_cristal)
		return

	if bioma_visual == "Volcan":
		# Rediseño monumental del meteorito de mejora de armas del Volcán (Fase 16.2)
		var mat_crater_obs: StandardMaterial3D = StandardMaterial3D.new()
		mat_crater_obs.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_crater_obs.albedo_color = Color(0.11, 0.09, 0.13, 1.0)
		mat_crater_obs.roughness = 0.88
		mat_crater_obs.metallic = 0.22

		var mat_hierro_met: StandardMaterial3D = StandardMaterial3D.new()
		mat_hierro_met.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_hierro_met.albedo_color = Color(0.16, 0.14, 0.18, 1.0)
		mat_hierro_met.roughness = 0.34
		mat_hierro_met.metallic = 0.58

		var mat_veta_oro_magma: StandardMaterial3D = StandardMaterial3D.new()
		mat_veta_oro_magma.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_veta_oro_magma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_veta_oro_magma.albedo_color = Color(1.0, 0.68, 0.14, 1.0)

		var mat_magma_naranja: StandardMaterial3D = StandardMaterial3D.new()
		mat_magma_naranja.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_magma_naranja.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_magma_naranja.albedo_color = Color(1.0, 0.38, 0.06, 1.0)

		var mat_halo_met: StandardMaterial3D = StandardMaterial3D.new()
		mat_halo_met.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_halo_met.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_halo_met.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_halo_met.albedo_color = Color(1.0, 0.54, 0.12, 0.36)

		var mat_haz_met: StandardMaterial3D = StandardMaterial3D.new()
		mat_haz_met.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_haz_met.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_haz_met.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_haz_met.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat_haz_met.albedo_color = Color(1.0, 0.56, 0.14, 0.16)

		# Base del cráter de impacto directamente bajo MaterialVisualCluster conservando el nombre RockBase
		var malla_crater_base: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(1.48, 1.44, 1.02, 0.98, 0.32, 0.02)
		LowPolyModelFactory.agregar_malla_custom(
			_cluster_material_visual,
			"RockBase",
			malla_crater_base,
			Vector3(0.0, 0.16, 0.0),
			Vector3(0.0, 15.0, 0.0),
			mat_crater_obs
		)

		# Fragmento ardiente auxiliar directo bajo MaterialVisualCluster por compatibilidad con pruebas heredadas
		var malla_pr3_v: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(0.22, 0.14, 0.18, 0.30, 0.24)
		LowPolyModelFactory.agregar_malla_custom(
			_cluster_material_visual,
			"CrystalPrism3",
			malla_pr3_v,
			Vector3(0.42, 0.26, 0.28),
			Vector3(24.0, -32.0, -24.0),
			mat_veta_oro_magma
		)

		var nodo_meteorito: Node3D = Node3D.new()
		nodo_meteorito.name = "VolcanicMeteorNodeRoot"
		_cluster_material_visual.add_child(nodo_meteorito)

		# Anillo hexagonal-facetado de fragmentos de obsidiana levantados por el impacto (MeteorCraterRim_0..5)
		for idx_rim: int in range(6):
			var ang_rim: float = float(idx_rim) * (TAU / 6.0) + 0.25
			var malla_rim: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.52, 0.34, 0.20, 0.16, 0.56, -0.10)
			LowPolyModelFactory.agregar_malla_custom(
				nodo_meteorito,
				"MeteorCraterRim_%d" % idx_rim,
				malla_rim,
				Vector3(cos(ang_rim) * 0.74, 0.24, sin(ang_rim) * 0.74),
				Vector3(sin(ang_rim) * 26.0, -rad_to_deg(ang_rim) + 90.0, -cos(ang_rim) * 26.0),
				mat_crater_obs
			)

		# Núcleo poliédrico de meteorito metálico-magmático semi-enterrado en ángulo diagonal (~1.55 m de alto)
		var malla_nucleo_met: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.84, 0.78, 0.52, 0.48, 1.18, 0.16)
		var nucleo_met: MeshInstance3D = LowPolyModelFactory.agregar_malla_custom(
			nodo_meteorito,
			"MeteorCoreMesh",
			malla_nucleo_met,
			Vector3(0.0, 0.78, 0.0),
			Vector3(14.0, 24.0, -18.0),
			mat_hierro_met
		)
		LowPolyModelFactory.agregar_malla_custom(
			nucleo_met,
			"MeteorCoreApex",
			LowPolyModelFactory.crear_hoja_biselada(0.54, 0.36, 0.48, 0.18, 0.42),
			Vector3(0.0, 0.58, 0.08),
			Vector3(6.0, 18.0, 0.0),
			mat_hierro_met
		)

		# 4 vetas incandescentes oro-naranja (SHADING_MODE_UNSHADED) surcando el meteorito
		var vetas_cfg: Array[Dictionary] = [
			{"pos": Vector3(0.0, 0.04, -0.34), "rot": Vector3(8.0, 0.0, 22.0), "w": 0.12, "h": 0.96, "oro": true},
			{"pos": Vector3(0.32, 0.08, 0.04), "rot": Vector3(-12.0, 90.0, -18.0), "w": 0.11, "h": 0.88, "oro": false},
			{"pos": Vector3(0.0, -0.02, 0.34), "rot": Vector3(-10.0, 180.0, 26.0), "w": 0.12, "h": 0.90, "oro": true},
			{"pos": Vector3(-0.32, 0.06, -0.02), "rot": Vector3(14.0, -90.0, -24.0), "w": 0.10, "h": 0.84, "oro": false},
		]
		for idx_vn: int in range(vetas_cfg.size()):
			var vc: Dictionary = vetas_cfg[idx_vn]
			var w_v: float = float(vc["w"])
			var h_v: float = float(vc["h"])
			LowPolyModelFactory.agregar_malla_custom(
				nucleo_met,
				"MeteorMoltenVein_%d" % idx_vn,
				LowPolyModelFactory.crear_prisma_trapezoidal(w_v, 0.08, w_v * 0.55, 0.08, h_v),
				vc["pos"] as Vector3,
				vc["rot"] as Vector3,
				mat_veta_oro_magma if bool(vc["oro"]) else mat_magma_naranja
			)

		# Fragmentos ardientes satélite alrededor del impacto
		for idx_sh: int in range(3):
			var ang_sh: float = float(idx_sh) * (TAU / 3.0) + 0.85
			LowPolyModelFactory.agregar_malla_custom(
				nodo_meteorito,
				"MeteorGlowingFragment_%d" % idx_sh,
				LowPolyModelFactory.crear_hoja_biselada(0.20, 0.12, 0.18, 0.18, 0.24),
				Vector3(cos(ang_sh) * 0.56, 0.28, sin(ang_sh) * 0.56),
				Vector3(18.0, -rad_to_deg(ang_sh), -22.0),
				mat_magma_naranja if (idx_sh % 2 == 0) else mat_veta_oro_magma
			)

		# Halo incandescente octogonal plano en el suelo (y = 0.05, sin TorusMesh)
		var halo_met: MeshInstance3D = MeshInstance3D.new()
		halo_met.name = "MeteorFloorGlowMesh"
		halo_met.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cyl_halo_m: CylinderMesh = CylinderMesh.new()
		cyl_halo_m.radial_segments = 8
		cyl_halo_m.top_radius = 1.28
		cyl_halo_m.bottom_radius = 1.36
		cyl_halo_m.height = 0.025
		cyl_halo_m.material = mat_halo_met
		halo_met.mesh = cyl_halo_m
		halo_met.position = Vector3(0.0, 0.05, 0.0)
		nodo_meteorito.add_child(halo_met)
		_halo_suelo_meteorito_volcan = halo_met

		# Haz guía vertical sutil sin sombras ni OmniLight3D
		var haz_met: MeshInstance3D = MeshInstance3D.new()
		haz_met.name = "MeteorBeaconBeam"
		haz_met.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cyl_haz_m: CylinderMesh = CylinderMesh.new()
		cyl_haz_m.radial_segments = 8
		cyl_haz_m.top_radius = 0.14
		cyl_haz_m.bottom_radius = 0.28
		cyl_haz_m.height = 5.5
		cyl_haz_m.material = mat_haz_met
		haz_met.mesh = cyl_haz_m
		haz_met.position = Vector3(0.0, 2.90, 0.0)
		nodo_meteorito.add_child(haz_met)

		# Partículas de brasas naranja-oro ascendentes (amount = 10, lifetime = 1.0, unshaded NEAREST)
		var part_met: CPUParticles3D = CPUParticles3D.new()
		part_met.name = "MeteorEmberParticles"
		part_met.amount = 10
		part_met.lifetime = 1.0
		part_met.local_coords = true
		part_met.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		part_met.emission_box_extents = Vector3(0.55, 0.30, 0.55)
		part_met.direction = Vector3(0.0, 1.0, 0.0)
		part_met.spread = 20.0
		part_met.initial_velocity_min = 0.55
		part_met.initial_velocity_max = 1.25
		part_met.gravity = Vector3(0.0, 0.35, 0.0)
		var mesh_brasa: BoxMesh = BoxMesh.new()
		mesh_brasa.size = Vector3(0.075, 0.10, 0.075)
		mesh_brasa.material = mat_veta_oro_magma
		part_met.mesh = mesh_brasa
		part_met.position = Vector3(0.0, 0.85, 0.0)
		part_met.emitting = not _recolectado
		nodo_meteorito.add_child(part_met)
		_particulas_meteorito_volcan = part_met

		# Etiqueta 3D legible
		var etiq_met: Label3D = Label3D.new()
		etiq_met.name = "MeteorNodeLabel3D"
		etiq_met.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		etiq_met.no_depth_test = false
		etiq_met.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		etiq_met.font_size = 20
		etiq_met.outline_size = 6
		etiq_met.outline_modulate = Color(0.18, 0.05, 0.02, 1.0)
		etiq_met.text = "[E] Meteorito ígneo"
		etiq_met.modulate = Color(1.0, 0.72, 0.28, 1.0)
		etiq_met.position = Vector3(0.0, 2.35, 0.0)
		nodo_meteorito.add_child(etiq_met)
		return

	# Montañas (roca nevada con cristales rúnicos cian) y Volcán (meteorito de obsidiana con vetas fundidas)
	var base_roca: MeshInstance3D = MeshInstance3D.new()
	base_roca.name = "RockBase"
	var cil_roca: CylinderMesh = CylinderMesh.new()
	cil_roca.top_radius = 0.36
	cil_roca.bottom_radius = 0.48
	cil_roca.height = 0.24
	cil_roca.radial_segments = 6
	var mat_roca: StandardMaterial3D = StandardMaterial3D.new()
	mat_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_roca.roughness = 0.90
	if bioma_visual == "Montanas":
		mat_roca.albedo_color = Color(0.56, 0.64, 0.74, 1.0)
	else:
		mat_roca.albedo_color = Color(0.11, 0.09, 0.14, 1.0)
		mat_roca.metallic = 0.30
		mat_roca.roughness = 0.38
	cil_roca.material = mat_roca
	base_roca.mesh = cil_roca
	base_roca.position = Vector3(0.0, 0.12, 0.0)
	_cluster_material_visual.add_child(base_roca)

	if bioma_visual == "Montanas":
		var mat_nieve: StandardMaterial3D = StandardMaterial3D.new()
		mat_nieve.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_nieve.albedo_color = Color(0.90, 0.95, 1.0, 1.0)
		mat_nieve.roughness = 0.88
		var tapa_nieve: MeshInstance3D = MeshInstance3D.new()
		tapa_nieve.name = "SnowCap"
		var cyl_n: CylinderMesh = CylinderMesh.new()
		cyl_n.top_radius = 0.32
		cyl_n.bottom_radius = 0.40
		cyl_n.height = 0.06
		cyl_n.radial_segments = 6
		cyl_n.material = mat_nieve
		tapa_nieve.mesh = cyl_n
		tapa_nieve.position = Vector3(0.0, 0.25, 0.0)
		_cluster_material_visual.add_child(tapa_nieve)
	else:
		var malla_met: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(0.58, 0.52, 0.36, 0.34, 0.52, 0.04)
		LowPolyModelFactory.agregar_malla_custom(_cluster_material_visual, "ObsidianMeteorCore", malla_met, Vector3(0.0, 0.34, 0.0), Vector3(8.0, 22.0, -6.0), mat_roca)

	var mat_cristal: StandardMaterial3D = StandardMaterial3D.new()
	mat_cristal.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_cristal.roughness = 0.20
	mat_cristal.metallic = 0.30
	mat_cristal.emission_enabled = true
	if bioma_visual == "Montanas":
		mat_cristal.albedo_color = Color(0.40, 0.88, 1.0, 1.0)
		mat_cristal.emission = Color(0.40, 0.88, 1.0) * 0.85
	else:
		mat_cristal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_cristal.albedo_color = Color(1.0, 0.52, 0.12, 1.0)
		mat_cristal.emission = Color(1.0, 0.52, 0.12) * 0.95

	var prismas_cfg: Array[Dictionary] = [
		{"name": "CrystalPrism1", "size": Vector3(0.16, 0.58, 0.16), "pos": Vector3(-0.10, 0.40, -0.05), "rot": Vector3(deg_to_rad(15.0), deg_to_rad(20.0), deg_to_rad(-18.0))},
		{"name": "CrystalPrism2", "size": Vector3(0.18, 0.74, 0.18), "pos": Vector3(0.06, 0.48, 0.04), "rot": Vector3(deg_to_rad(-12.0), deg_to_rad(-35.0), deg_to_rad(14.0))},
		{"name": "CrystalPrism3", "size": Vector3(0.14, 0.48, 0.14), "pos": Vector3(-0.02, 0.34, 0.14), "rot": Vector3(deg_to_rad(22.0), deg_to_rad(70.0), deg_to_rad(10.0))},
	]
	for cfg: Dictionary in prismas_cfg:
		var prisma: MeshInstance3D = MeshInstance3D.new()
		prisma.name = str(cfg["name"])
		var p_mesh: PrismMesh = PrismMesh.new()
		p_mesh.size = cfg["size"] as Vector3
		p_mesh.material = mat_cristal
		prisma.mesh = p_mesh
		prisma.position = cfg["pos"] as Vector3
		prisma.rotation = cfg["rot"] as Vector3
		_cluster_material_visual.add_child(prisma)


func _configurar_componentes_pedestal() -> void:
	if _columna_pedestal_visual == null:
		_columna_pedestal_visual = MeshInstance3D.new()
		_columna_pedestal_visual.name = "PedestalColumn"
		var col_mesh: CylinderMesh = CylinderMesh.new()
		col_mesh.top_radius = 0.32
		col_mesh.bottom_radius = 0.38
		col_mesh.height = 0.85
		col_mesh.radial_segments = 8
		var col_mat: StandardMaterial3D = StandardMaterial3D.new()
		col_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		col_mat.albedo_color = Color(0.35, 0.36, 0.38, 1.0)
		col_mat.roughness = 0.92
		col_mesh.material = col_mat
		_columna_pedestal_visual.mesh = col_mesh
		_columna_pedestal_visual.position = Vector3(0.0, 0.425, 0.0)
		add_child(_columna_pedestal_visual)
	else:
		_columna_pedestal_visual.visible = true

	if _montura_arma_pedestal == null:
		_montura_arma_pedestal = Node3D.new()
		_montura_arma_pedestal.name = "WeaponMount"
		_montura_arma_pedestal.position = Vector3(0.0, 1.25, 0.0)
		add_child(_montura_arma_pedestal)
	else:
		_montura_arma_pedestal.visible = not _recolectado

	if _etiqueta_pedestal_3d == null:
		_etiqueta_pedestal_3d = Label3D.new()
		_etiqueta_pedestal_3d.name = "PedestalLabel"
		_etiqueta_pedestal_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_etiqueta_pedestal_3d.no_depth_test = true
		_etiqueta_pedestal_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_etiqueta_pedestal_3d.font_size = 26
		_etiqueta_pedestal_3d.outline_size = 6
		_etiqueta_pedestal_3d.outline_modulate = Color(0.08, 0.08, 0.08, 0.95)
		_etiqueta_pedestal_3d.modulate = Color(1.0, 0.92, 0.45, 1.0)
		_etiqueta_pedestal_3d.position = Vector3(0.0, 1.85, 0.0)
		add_child(_etiqueta_pedestal_3d)
	else:
		_etiqueta_pedestal_3d.visible = not _recolectado


func _seleccionar_arma_aleatoria_pedestal() -> String:
	var clase_ref: String = GameManager.clase_actual if not GameManager.clase_actual.is_empty() else "Caballero"
	var armas_clase: Array[String] = CombatDatabase.obtener_armas_por_clase(clase_ref)
	if armas_clase.is_empty():
		armas_clase = ["espada_corta", "hacha_doble", "claymore", "baston_fuego", "daga_rapida"]
	return armas_clase[GameManager.rng_progresion.randi() % armas_clase.size()]


func _asegurar_arma_pedestal() -> void:
	if _arma_pedestal_data == null:
		if not id_arma_pedestal.is_empty():
			_arma_pedestal_data = CombatDatabase.crear_arma(id_arma_pedestal)
		else:
			var id_sorteado: String = _seleccionar_arma_aleatoria_pedestal()
			_arma_pedestal_data = CombatDatabase.crear_arma(id_sorteado)
			id_arma_pedestal = id_sorteado

	if _etiqueta_pedestal_3d != null and _arma_pedestal_data != null:
		_etiqueta_pedestal_3d.text = "[E] Arma: %s" % _arma_pedestal_data.nombre

	_reconstruir_visual_arma_pedestal()


func _reconstruir_visual_arma_pedestal() -> void:
	if _montura_arma_pedestal == null or _arma_pedestal_data == null:
		return

	for hijo: Node in _montura_arma_pedestal.get_children():
		hijo.queue_free()

	var id_a: String = _arma_pedestal_data.id.to_lower()
	var mat_metal: StandardMaterial3D = StandardMaterial3D.new()
	mat_metal.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_metal.albedo_color = Color(0.85, 0.88, 0.92, 1.0)
	mat_metal.metallic = 0.85
	mat_metal.roughness = 0.25

	var mat_oro: StandardMaterial3D = StandardMaterial3D.new()
	mat_oro.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_oro.albedo_color = Color(0.95, 0.78, 0.22, 1.0)
	mat_oro.metallic = 0.80

	var mat_madera: StandardMaterial3D = StandardMaterial3D.new()
	mat_madera.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_madera.albedo_color = Color(0.48, 0.28, 0.14, 1.0)

	var mat_magia: StandardMaterial3D = StandardMaterial3D.new()
	mat_magia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_magia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_magia.albedo_color = Color(0.42, 0.85, 1.0, 1.0)

	var contenedor_malla: Node3D = Node3D.new()
	contenedor_malla.rotation_degrees = Vector3(25.0, 0.0, 18.0)
	_montura_arma_pedestal.add_child(contenedor_malla)

	if id_a.contains("baston") or id_a.contains("bastón") or id_a.contains("varita"):
		var vara: MeshInstance3D = MeshInstance3D.new()
		var m_vara: CylinderMesh = CylinderMesh.new()
		m_vara.top_radius = 0.025
		m_vara.bottom_radius = 0.035
		m_vara.height = 1.05
		m_vara.material = mat_madera
		vara.mesh = m_vara
		contenedor_malla.add_child(vara)

		var orbe: MeshInstance3D = MeshInstance3D.new()
		var m_orbe: SphereMesh = SphereMesh.new()
		m_orbe.radius = 0.12
		m_orbe.height = 0.24
		m_orbe.material = mat_magia
		orbe.mesh = m_orbe
		orbe.position = Vector3(0.0, 0.55, 0.0)
		contenedor_malla.add_child(orbe)
	elif id_a.contains("hacha") or id_a.contains("tomahawk"):
		var mango: MeshInstance3D = MeshInstance3D.new()
		var m_mango: CylinderMesh = CylinderMesh.new()
		m_mango.top_radius = 0.03
		m_mango.bottom_radius = 0.035
		m_mango.height = 0.75
		m_mango.material = mat_madera
		mango.mesh = m_mango
		contenedor_malla.add_child(mango)

		var hoja: MeshInstance3D = MeshInstance3D.new()
		var m_hoja: BoxMesh = BoxMesh.new()
		m_hoja.size = Vector3(0.32, 0.22, 0.04)
		m_hoja.material = mat_metal
		hoja.mesh = m_hoja
		hoja.position = Vector3(0.08, 0.26, 0.0)
		contenedor_malla.add_child(hoja)
	else:
		# Espada / Daga / Claymore / Por defecto
		var hoja_esp: MeshInstance3D = MeshInstance3D.new()
		var m_hoja_esp: BoxMesh = BoxMesh.new()
		m_hoja_esp.size = Vector3(0.08, 0.72, 0.03)
		m_hoja_esp.material = mat_metal
		hoja_esp.mesh = m_hoja_esp
		hoja_esp.position = Vector3(0.0, 0.22, 0.0)
		contenedor_malla.add_child(hoja_esp)

		var guarda: MeshInstance3D = MeshInstance3D.new()
		var m_guarda: BoxMesh = BoxMesh.new()
		m_guarda.size = Vector3(0.26, 0.04, 0.06)
		m_guarda.material = mat_oro
		guarda.mesh = m_guarda
		guarda.position = Vector3(0.0, -0.14, 0.0)
		contenedor_malla.add_child(guarda)

		var empunadura: MeshInstance3D = MeshInstance3D.new()
		var m_emp: CylinderMesh = CylinderMesh.new()
		m_emp.top_radius = 0.025
		m_emp.bottom_radius = 0.025
		m_emp.height = 0.18
		m_emp.material = mat_madera
		empunadura.mesh = m_emp
		empunadura.position = Vector3(0.0, -0.23, 0.0)
		contenedor_malla.add_child(empunadura)
