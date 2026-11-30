class_name BossIceGolem
extends EnemyBase
## Jefe de Ronda 10 de Montañas (Golem de Hielo): espinas emergentes (8 m), rocas con charcos resbaladizos (10 s), lanzamiento de esbirros y embestida rodatoria (15 m/s).

const CANTIDAD_ESPINAS_GOLPE: int = 4
const LONGITUD_LINEA_ESPINAS_M: float = 8.0
const RADIO_IMPACTO_ESPINA_M: float = 1.65
const DURACION_ESPINA_ACTIVA_S: float = 1.35

const INTERVALO_ROCA_HIELO_S: float = 9.0
const DISTANCIA_MIN_LANZAR_ROCA_M: float = 5.0
const RADIO_IMPACTO_ROCA_M: float = 3.5
const VELOCIDAD_VUELO_ROCA_M_S: float = 16.0
const ALTURA_ARCO_ROCA_M: float = 4.2

const RADIO_CHARCO_RESBALADIZO_M: float = 4.0
const DURACION_CHARCO_RESBALADIZO_S: float = 10.0
const VELOCIDAD_MIN_RESBALON_CHARCO: float = 4.6

const COOLDOWN_LANZAR_UNIDAD_S: float = 11.0
const RADIO_AGARRE_UNIDAD_MENOR_M: float = 4.5
const VELOCIDAD_UNIDAD_ARROJADA_M_S: float = 18.0
const RADIO_IMPACTO_UNIDAD_ARROJADA_M: float = 2.6

const INTERVALO_EMBESTIDA_ROCA_S: float = 14.0
const DURACION_EMBESTIDA_ROCA_S: float = 3.5
const VELOCIDAD_EMBESTIDA_ROCA_M_S: float = 15.0
const RADIO_ARROLLAMIENTO_EMBESTIDA_M: float = 2.6
const DISTANCIA_AUDIO_JEFE: float = 64.0


class IceSpikeHazard extends Area3D:
	var dano_espina: float = 55.0
	var radio_impacto: float = RADIO_IMPACTO_ESPINA_M
	var duracion_restante: float = DURACION_ESPINA_ACTIVA_S
	var emisor: Node3D = null
	var registro_golpeados_rafaga: Dictionary = {}

	var _malla_espina: MeshInstance3D = null
	var _progreso_emergencia: float = 0.0

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var cil_col: CylinderShape3D = CylinderShape3D.new()
		cil_col.radius = radio_impacto * 0.65
		cil_col.height = 2.4
		col.shape = cil_col
		col.position = Vector3(0.0, 1.2, 0.0)
		add_child(col)

		_malla_espina = MeshInstance3D.new()
		_malla_espina.name = "IceSpikeMesh"
		var cono_hielo: CylinderMesh = CylinderMesh.new()
		cono_hielo.top_radius = 0.05
		cono_hielo.bottom_radius = 0.62
		cono_hielo.height = 2.4
		cono_hielo.radial_segments = 6
		var mat_espina: StandardMaterial3D = StandardMaterial3D.new()
		mat_espina.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_espina.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat_espina.albedo_color = Color(0.55, 0.90, 1.0, 0.92)
		mat_espina.roughness = 0.18
		cono_hielo.material = mat_espina
		_malla_espina.mesh = cono_hielo
		_malla_espina.position = Vector3(0.0, 0.35, 0.0)
		add_child(_malla_espina)

		_aplicar_dano_emergente()

	func _physics_process(delta: float) -> void:
		duracion_restante -= delta
		if duracion_restante <= 0.0:
			queue_free()
			return

		if _progreso_emergencia < 1.0:
			_progreso_emergencia = minf(1.0, _progreso_emergencia + delta * 6.5)
			if _malla_espina != null:
				_malla_espina.position.y = lerpf(0.25, 1.20, _progreso_emergencia)

		_aplicar_dano_emergente()

	func _aplicar_dano_emergente() -> void:
		var arbol: SceneTree = get_tree()
		if arbol == null or dano_espina <= 0.0:
			return

		var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
		if not (jugador is Node3D) or not is_instance_valid(jugador):
			return

		var j3d: Node3D = jugador
		var id_jugador: int = j3d.get_instance_id()
		if registro_golpeados_rafaga.has(id_jugador):
			return

		var dist_xz_sq: float = Vector2(
			j3d.global_position.x - global_position.x,
			j3d.global_position.z - global_position.z
		).length_squared()
		if dist_xz_sq <= radio_impacto * radio_impacto and absf(j3d.global_position.y - global_position.y) <= 2.6:
			registro_golpeados_rafaga[id_jugador] = true
			if j3d.has_method("recibir_dano"):
				j3d.call("recibir_dano", dano_espina, true, emisor)
			if j3d.has_method("aplicar_efecto_estado_jefe"):
				var tipo_ef: String = "hielo"
				var asc: int = 1
				if emisor != null:
					var ef_cand: Variant = emisor.get("efecto_dano_jefe_actual")
					if ef_cand is String and not str(ef_cand).is_empty():
						tipo_ef = str(ef_cand)
					asc = int(emisor.get("nivel_ascension_jefe"))
				j3d.call("aplicar_efecto_estado_jefe", tipo_ef, 3.0, 5.0 + float(asc) * 2.0)


class SlipperyWaterPuddle extends Area3D:
	var radio_charco: float = RADIO_CHARCO_RESBALADIZO_M
	var duracion_restante: float = DURACION_CHARCO_RESBALADIZO_S
	var _velocidades_previas_xz: Dictionary = {}

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var cil_col: CylinderShape3D = CylinderShape3D.new()
		cil_col.radius = radio_charco
		cil_col.height = 0.8
		col.shape = cil_col
		col.position = Vector3(0.0, 0.25, 0.0)
		add_child(col)

		var malla: MeshInstance3D = MeshInstance3D.new()
		malla.name = "SlipperyPuddleMesh"
		var disco: CylinderMesh = CylinderMesh.new()
		disco.top_radius = radio_charco
		disco.bottom_radius = radio_charco
		disco.height = 0.05
		disco.radial_segments = 14
		disco.rings = 1
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.42, 0.82, 0.98, 0.68)
		mat.roughness = 0.08
		disco.material = mat
		malla.mesh = disco
		malla.position = Vector3(0.0, 0.03, 0.0)
		add_child(malla)

	func _physics_process(delta: float) -> void:
		duracion_restante -= delta
		if duracion_restante <= 0.0:
			queue_free()
			return

		var arbol: SceneTree = get_tree()
		if arbol == null:
			return

		var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
		if jugador is CharacterBody3D and is_instance_valid(jugador):
			var cuerpo_jugador: CharacterBody3D = jugador
			var dist_xz_sq: float = Vector2(
				cuerpo_jugador.global_position.x - global_position.x,
				cuerpo_jugador.global_position.z - global_position.z
			).length_squared()
			var en_superficie: bool = (
				dist_xz_sq <= radio_charco * radio_charco
				and absf(cuerpo_jugador.global_position.y - global_position.y) <= 1.2
			)
			if en_superficie:
				aplicar_deslizamiento_a_cuerpo(cuerpo_jugador, delta)
			else:
				_velocidades_previas_xz.erase(cuerpo_jugador.get_instance_id())

	func aplicar_deslizamiento_a_cuerpo(cuerpo: CharacterBody3D, delta: float) -> void:
		if cuerpo == null or not is_instance_valid(cuerpo):
			return

		var id_cuerpo: int = cuerpo.get_instance_id()
		var vel_actual_xz: Vector3 = Vector3(cuerpo.velocity.x, 0.0, cuerpo.velocity.z)
		var vel_previa_xz: Vector3 = vel_actual_xz
		if _velocidades_previas_xz.has(id_cuerpo):
			var guardada: Variant = _velocidades_previas_xz[id_cuerpo]
			if guardada is Vector3:
				vel_previa_xz = guardada

		var dir_resbalon: Vector3 = vel_previa_xz
		if dir_resbalon.length_squared() < 0.05:
			dir_resbalon = vel_actual_xz
		if dir_resbalon.length_squared() < 0.05:
			dir_resbalon = -cuerpo.global_transform.basis.z
			dir_resbalon.y = 0.0
		if dir_resbalon.length_squared() < 0.001:
			dir_resbalon = Vector3.FORWARD
		else:
			dir_resbalon = dir_resbalon.normalized()

		# Conserva la inercia horizontal previa reduciendo drásticamente el frenado, o aplica impulso de resbalón
		var rapidez_conservada: float = maxf(
			VELOCIDAD_MIN_RESBALON_CHARCO,
			maxf(vel_actual_xz.length(), vel_previa_xz.length() * exp(-0.75 * maxf(0.016, delta)))
		)
		var nueva_vel_xz: Vector3 = vel_actual_xz.lerp(dir_resbalon * rapidez_conservada, 0.85)
		if nueva_vel_xz.length() < VELOCIDAD_MIN_RESBALON_CHARCO:
			nueva_vel_xz = dir_resbalon * VELOCIDAD_MIN_RESBALON_CHARCO

		cuerpo.velocity.x = nueva_vel_xz.x
		cuerpo.velocity.z = nueva_vel_xz.z
		_velocidades_previas_xz[id_cuerpo] = nueva_vel_xz


class GiantIceRockProjectile extends Area3D:
	var posicion_origen: Vector3 = Vector3.ZERO
	var posicion_destino: Vector3 = Vector3.ZERO
	var dano_impacto: float = 55.0
	var radio_impacto: float = RADIO_IMPACTO_ROCA_M
	var duracion_vuelo_total: float = 0.85
	var emisor: Node3D = null

	var _tiempo_vuelo: float = 0.0
	var _impactado: bool = false
	var _malla_roca: MeshInstance3D = null

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.85
		col.shape = esfera_col
		add_child(col)

		_malla_roca = MeshInstance3D.new()
		_malla_roca.name = "GiantIceRockMesh"
		var esfera_roca: SphereMesh = SphereMesh.new()
		esfera_roca.radius = 0.85
		esfera_roca.height = 1.70
		esfera_roca.radial_segments = 8
		esfera_roca.rings = 5
		var mat_roca: StandardMaterial3D = StandardMaterial3D.new()
		mat_roca.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat_roca.albedo_color = Color(0.62, 0.90, 1.0, 1.0)
		mat_roca.roughness = 0.28
		esfera_roca.material = mat_roca
		_malla_roca.mesh = esfera_roca
		add_child(_malla_roca)

		var dist_horizontal: float = Vector2(
			posicion_destino.x - posicion_origen.x,
			posicion_destino.z - posicion_origen.z
		).length()
		duracion_vuelo_total = clampf(dist_horizontal / VELOCIDAD_VUELO_ROCA_M_S, 0.35, 1.85)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return

		_tiempo_vuelo += delta
		var t: float = clampf(_tiempo_vuelo / maxf(0.1, duracion_vuelo_total), 0.0, 1.0)
		var pos_interpolada: Vector3 = posicion_origen.lerp(posicion_destino, t)
		pos_interpolada.y += sin(t * PI) * ALTURA_ARCO_ROCA_M
		global_position = pos_interpolada

		if _malla_roca != null:
			_malla_roca.rotate_x(5.5 * delta)
			_malla_roca.rotate_z(3.2 * delta)

		if t >= 1.0:
			detonar_en_suelo()

	func detonar_en_suelo() -> SlipperyWaterPuddle:
		if _impactado:
			return null
		_impactado = true

		var punto_impacto: Vector3 = Vector3(posicion_destino.x, posicion_destino.y, posicion_destino.z)
		var arbol: SceneTree = get_tree()
		if arbol != null:
			var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
			if jugador is Node3D and is_instance_valid(jugador):
				var j3d: Node3D = jugador
				var dist_sq: float = Vector2(
					j3d.global_position.x - punto_impacto.x,
					j3d.global_position.z - punto_impacto.z
				).length_squared()
				if dist_sq <= radio_impacto * radio_impacto and absf(j3d.global_position.y - punto_impacto.y) <= 2.8:
					if j3d.has_method("recibir_dano"):
						j3d.call("recibir_dano", dano_impacto, true, emisor)
					if j3d.has_method("aplicar_efecto_estado_jefe"):
						var tipo_ef: String = "hielo"
						var asc: int = 1
						if emisor != null:
							var ef_cand: Variant = emisor.get("efecto_dano_jefe_actual")
							if ef_cand is String and not str(ef_cand).is_empty():
								tipo_ef = str(ef_cand)
							asc = int(emisor.get("nivel_ascension_jefe"))
						j3d.call("aplicar_efecto_estado_jefe", tipo_ef, 3.0, 5.0 + float(asc) * 2.0)

		var padre_charco: Node = get_parent()
		if padre_charco == null and arbol != null:
			padre_charco = arbol.current_scene if arbol.current_scene != null else arbol.root

		var charco: SlipperyWaterPuddle = null
		if padre_charco != null:
			charco = SlipperyWaterPuddle.new()
			charco.name = "SlipperyWaterPuddle_%d" % get_instance_id()
			charco.radio_charco = RADIO_CHARCO_RESBALADIZO_M
			charco.duracion_restante = DURACION_CHARCO_RESBALADIZO_S
			padre_charco.add_child(charco)
			charco.global_position = punto_impacto

		AudioManager.reproducir_sfx_3d("boss_golem_rock_shatter", punto_impacto, 0.5, 0.05, DISTANCIA_AUDIO_JEFE)
		queue_free()
		return charco


class UnidadArrojadaGolemProjectile extends Area3D:
	var unidad_arrojada: Node3D = null
	var posicion_origen: Vector3 = Vector3.ZERO
	var posicion_destino: Vector3 = Vector3.ZERO
	var dano_impacto: float = 55.0
	var duracion_vuelo_total: float = 0.65
	var emisor: Node3D = null

	var _tiempo_vuelo: float = 0.0
	var _impactado: bool = false

	func _ready() -> void:
		monitoring = true
		monitorable = false

		var col: CollisionShape3D = CollisionShape3D.new()
		var esfera_col: SphereShape3D = SphereShape3D.new()
		esfera_col.radius = 0.65
		col.shape = esfera_col
		add_child(col)

		var dist_xz: float = Vector2(
			posicion_destino.x - posicion_origen.x,
			posicion_destino.z - posicion_origen.z
		).length()
		duracion_vuelo_total = clampf(dist_xz / VELOCIDAD_UNIDAD_ARROJADA_M_S, 0.25, 1.50)
		body_entered.connect(_on_body_entered)

	func _physics_process(delta: float) -> void:
		if _impactado:
			return

		_tiempo_vuelo += delta
		var t: float = clampf(_tiempo_vuelo / maxf(0.1, duracion_vuelo_total), 0.0, 1.0)
		var pos_vuelo: Vector3 = posicion_origen.lerp(posicion_destino, t)
		pos_vuelo.y += sin(t * PI) * 2.8
		global_position = pos_vuelo

		if unidad_arrojada != null and is_instance_valid(unidad_arrojada):
			unidad_arrojada.global_position = pos_vuelo

		if t >= 1.0:
			resolver_choque_unidad()

	func _on_body_entered(body: Node3D) -> void:
		if _impactado or body == null or body == emisor or body == unidad_arrojada:
			return
		if body.is_in_group(SignalBus.GRUPO_PLAYER):
			resolver_choque_unidad()

	func resolver_choque_unidad() -> void:
		if _impactado:
			return
		_impactado = true

		var punto_aterrizaje: Vector3 = Vector3(global_position.x, posicion_destino.y, global_position.z)
		var arbol: SceneTree = get_tree()
		if arbol != null:
			var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
			if jugador is Node3D and is_instance_valid(jugador):
				var j3d: Node3D = jugador
				var dist_sq: float = j3d.global_position.distance_squared_to(punto_aterrizaje)
				if dist_sq <= RADIO_IMPACTO_UNIDAD_ARROJADA_M * RADIO_IMPACTO_UNIDAD_ARROJADA_M:
					if j3d.has_method("recibir_dano"):
						j3d.call("recibir_dano", dano_impacto, true, emisor)
					if j3d.has_method("aplicar_efecto_estado_jefe"):
						var tipo_ef: String = "hielo"
						var asc: int = 1
						if emisor != null:
							var ef_cand: Variant = emisor.get("efecto_dano_jefe_actual")
							if ef_cand is String and not str(ef_cand).is_empty():
								tipo_ef = str(ef_cand)
							asc = int(emisor.get("nivel_ascension_jefe"))
						j3d.call("aplicar_efecto_estado_jefe", tipo_ef, 3.0, 5.0 + float(asc) * 2.0)

		if unidad_arrojada != null and is_instance_valid(unidad_arrojada):
			unidad_arrojada.global_position = punto_aterrizaje
			if unidad_arrojada.has_method("notificar_agarre"):
				unidad_arrojada.call("notificar_agarre", false)
			if unidad_arrojada.has_method("recibir_dano"):
				unidad_arrojada.call("recibir_dano", dano_impacto * 0.65, "arrojado_por_golem", emisor)
			if not (unidad_arrojada.has_method("esta_muerto_enemigo") and bool(unidad_arrojada.call("esta_muerto_enemigo"))):
				if unidad_arrojada.has_method("aplicar_stun"):
					unidad_arrojada.call("aplicar_stun", 1.5)

		AudioManager.reproducir_sfx_3d("boss_golem_minion_impact", punto_aterrizaje, 0.0, 0.05, DISTANCIA_AUDIO_JEFE)
		queue_free()


var en_forma_roca_rodante: bool = false
var tiempo_restante_embestida: float = 0.0
var direccion_embestida_xz: Vector3 = Vector3.FORWARD

var temporizador_roca_hielo: float = INTERVALO_ROCA_HIELO_S
var cooldown_lanzar_unidad: float = COOLDOWN_LANZAR_UNIDAD_S
var temporizador_embestida_roca: float = INTERVALO_EMBESTIDA_ROCA_S

var _altura_suelo_referencia: float = 0.0
var _malla_roca_rodante: MeshInstance3D = null
var _pivote_torso_humanoide: Node3D = null
var _objetivos_arrollados_embestida: Dictionary = {}
var _silueta_golem_construida: bool = false

var _rig_golem_root: Node3D = null
var _pivote_piernas_golem: Node3D = null
var _rig_pierna_izq_pivot: Node3D = null
var _rig_pierna_der_pivot: Node3D = null
var _rig_torso_pivot: Node3D = null
var _rig_cabeza_pivot: Node3D = null
var _rig_brazo_izq_pivot: Node3D = null
var _rig_brazo_der_pivot: Node3D = null
var _fase_anim_golem: float = 0.0
var _tiempo_anim_ataque_golem: float = 0.0


func _ready() -> void:
	enemy_id = "golem_hielo"
	super._ready()
	_altura_suelo_referencia = global_position.y
	_construir_silueta_golem_hielo()
	if not esta_muerto:
		AudioManager.reproducir_sfx_3d("boss_golem_roar", global_position, 1.5, 0.25, DISTANCIA_AUDIO_JEFE)


func _obtener_sfx_muerte_enemigo() -> String:
	return "boss_golem_death"


func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:
	super.establecer_posicion_spawn(posicion_mundo)
	_altura_suelo_referencia = posicion_mundo.y


func _usar_ia_terrestre_estandar() -> bool:
	return not en_forma_roca_rodante


func _obtener_duracion_destello_parry() -> float:
	return DURACION_DESTELLO_PARRY


@warning_ignore("unused_parameter")
func notificar_agarre(_agarrado: bool) -> void:
	# Jefe Categoría 4: estrictamente inmune al agarre del Bárbaro
	return


func _procesar_comportamiento_especial(delta: float) -> void:
	if esta_muerto or estado_ia == EstadoIA.MUERTO:
		return

	if temporizador_roca_hielo > 0.0:
		temporizador_roca_hielo = maxf(0.0, temporizador_roca_hielo - delta)
	if cooldown_lanzar_unidad > 0.0:
		cooldown_lanzar_unidad = maxf(0.0, cooldown_lanzar_unidad - delta)
	if temporizador_embestida_roca > 0.0 and not en_forma_roca_rodante:
		temporizador_embestida_roca = maxf(0.0, temporizador_embestida_roca - delta)

	if en_forma_roca_rodante:
		_procesar_embestida_rodatoria(delta)
		return

	_animar_rig_golem_hielo(delta)

	if estado_ia == EstadoIA.ATURDIDO or estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
		return

	var jugador: Node3D = _obtener_jugador_detectable()
	if jugador == null:
		return

	# 1. Transformación en roca y embestida rodatoria cada 14.0 s
	if temporizador_embestida_roca <= 0.0:
		var dir_carga: Vector3 = jugador.global_position - global_position
		dir_carga.y = 0.0
		iniciar_embestida_rodatoria(dir_carga)
		return

	# 2. Agarre y lanzamiento de unidades enemigas menores (Categoría 1 o 2 a < 4.5 m, cooldown 11.0 s)
	if cooldown_lanzar_unidad <= 0.0:
		var unidad_menor: Node3D = _buscar_unidad_menor_cercana(RADIO_AGARRE_UNIDAD_MENOR_M)
		if unidad_menor != null:
			var destino_unidad: Vector3 = Vector3(
				jugador.global_position.x,
				_altura_suelo_referencia,
				jugador.global_position.z
			)
			lanzar_unidad_menor_hacia_jugador(unidad_menor, destino_unidad)
			return

	# 3. Lanzamiento de roca gigante de hielo cada 9.0 s a media/larga distancia
	if temporizador_roca_hielo <= 0.0:
		var dist_jugador: float = Vector2(
			jugador.global_position.x - global_position.x,
			jugador.global_position.z - global_position.z
		).length()
		if dist_jugador >= DISTANCIA_MIN_LANZAR_ROCA_M:
			var destino_roca: Vector3 = Vector3(
				jugador.global_position.x,
				_altura_suelo_referencia,
				jugador.global_position.z
			)
			lanzar_roca_gigante_hacia(destino_roca)


func _ejecutar_ataque_especial() -> void:
	# Golpe cuerpo a cuerpo pesado: levanta una hilera de 4 espinas emergentes en 8.0 m hacia el frente
	_tiempo_anim_ataque_golem = 0.45
	generar_hilera_espinas_hielo()


# ============================================================================
# HABILIDADES DEL JEFE GOLEM DE HIELO
# ============================================================================

func generar_hilera_espinas_hielo() -> Array[IceSpikeHazard]:
	var espinas_creadas: Array[IceSpikeHazard] = []
	var contenedor: Node = _obtener_contenedor_efectos_mundo()
	if contenedor == null:
		return espinas_creadas

	var frente_base: Vector3 = -global_transform.basis.z
	frente_base.y = 0.0
	if frente_base.length_squared() < 0.001:
		frente_base = Vector3.FORWARD
	else:
		frente_base = frente_base.normalized()

	var separacion: float = LONGITUD_LINEA_ESPINAS_M / float(CANTIDAD_ESPINAS_GOLPE)
	var dano_pesado: float = obtener_dano_efectivo()
	var registro_rafaga: Dictionary = {}

	var abanicos_rad: Array[float] = [0.0]
	if nivel_ascension_jefe >= 2:
		abanicos_rad = [0.0, deg_to_rad(-24.0), deg_to_rad(24.0)]

	for angulo: float in abanicos_rad:
		var frente: Vector3 = frente_base.rotated(Vector3.UP, angulo).normalized()
		for idx: int in range(CANTIDAD_ESPINAS_GOLPE):
			var distancia_paso: float = separacion * float(idx + 1)
			var pos_espina: Vector3 = global_position + frente * distancia_paso
			pos_espina.y = _altura_suelo_referencia

			var espina: IceSpikeHazard = IceSpikeHazard.new()
			espina.name = "IceSpikeHazard_%d_%d_%d" % [get_instance_id(), int(rad_to_deg(angulo)), idx + 1]
			espina.dano_espina = dano_pesado
			espina.radio_impacto = RADIO_IMPACTO_ESPINA_M
			espina.duracion_restante = DURACION_ESPINA_ACTIVA_S
			espina.emisor = self
			espina.registro_golpeados_rafaga = registro_rafaga

			contenedor.add_child(espina)
			espina.global_position = pos_espina
			espinas_creadas.append(espina)

	AudioManager.reproducir_sfx_3d("boss_golem_ice_spikes", global_position + frente_base * 2.0, 0.5, 0.05, DISTANCIA_AUDIO_JEFE)
	return espinas_creadas


func _al_configurar_ascension_jefe(_ciclo: int) -> void:
	efecto_dano_jefe_actual = "hielo"
	if nivel_ascension_jefe >= 2:
		fijar_escala_base_visual(Vector3(1.90, 2.05, 1.90) * (1.0 + 0.10 * float(mini(nivel_ascension_jefe - 1, 3))))


func lanzar_roca_gigante_hacia(destino_suelo: Vector3) -> GiantIceRockProjectile:
	var contenedor: Node = _obtener_contenedor_efectos_mundo()
	if contenedor == null:
		return null

	temporizador_roca_hielo = maxf(4.0, INTERVALO_ROCA_HIELO_S / multiplicador_agresividad_jefe)
	var origen_tiro: Vector3 = global_position + Vector3(0.0, 2.6, 0.0)

	var roca: GiantIceRockProjectile = GiantIceRockProjectile.new()
	roca.name = "GiantIceRock_%d" % get_instance_id()
	roca.posicion_origen = origen_tiro
	roca.posicion_destino = destino_suelo
	roca.dano_impacto = obtener_dano_efectivo()
	roca.radio_impacto = RADIO_IMPACTO_ROCA_M
	roca.emisor = self

	contenedor.add_child(roca)
	roca.global_position = origen_tiro
	_tiempo_anim_ataque_golem = 0.42
	AudioManager.reproducir_sfx_3d("boss_golem_rock_throw", origen_tiro, 0.0, 0.05, DISTANCIA_AUDIO_JEFE)
	return roca


func lanzar_unidad_menor_hacia_jugador(unidad: Node3D, destino_suelo: Vector3) -> UnidadArrojadaGolemProjectile:
	if unidad == null or not is_instance_valid(unidad):
		return null

	var contenedor: Node = _obtener_contenedor_efectos_mundo()
	if contenedor == null:
		return null

	cooldown_lanzar_unidad = maxf(5.0, COOLDOWN_LANZAR_UNIDAD_S / multiplicador_agresividad_jefe)
	if unidad.has_method("notificar_agarre"):
		unidad.call("notificar_agarre", true)

	var origen_agarre: Vector3 = global_position + Vector3(0.0, 2.2, 0.0)
	unidad.global_position = origen_agarre

	var proyectil_unidad: UnidadArrojadaGolemProjectile = UnidadArrojadaGolemProjectile.new()
	proyectil_unidad.name = "ThrownMinion_%d" % unidad.get_instance_id()
	proyectil_unidad.unidad_arrojada = unidad
	proyectil_unidad.posicion_origen = origen_agarre
	proyectil_unidad.posicion_destino = destino_suelo
	proyectil_unidad.dano_impacto = obtener_dano_efectivo()
	proyectil_unidad.emisor = self

	contenedor.add_child(proyectil_unidad)
	proyectil_unidad.global_position = origen_agarre
	_tiempo_anim_ataque_golem = 0.42
	AudioManager.reproducir_sfx_3d("boss_golem_minion_throw", origen_agarre, 0.0, 0.05, DISTANCIA_AUDIO_JEFE)
	return proyectil_unidad


func iniciar_embestida_rodatoria(direccion_objetivo: Vector3 = Vector3.ZERO) -> void:
	_cancelar_ventana_parry()
	en_forma_roca_rodante = true
	tiempo_restante_embestida = DURACION_EMBESTIDA_ROCA_S
	temporizador_embestida_roca = maxf(6.0, INTERVALO_EMBESTIDA_ROCA_S / multiplicador_agresividad_jefe)
	_objetivos_arrollados_embestida.clear()

	var dir_xz: Vector3 = Vector3(direccion_objetivo.x, 0.0, direccion_objetivo.z)
	if dir_xz.length_squared() < 0.001:
		var jugador: Node3D = _obtener_nodo_jugador()
		if jugador != null:
			dir_xz = Vector3(
				jugador.global_position.x - global_position.x,
				0.0,
				jugador.global_position.z - global_position.z
			)
	if dir_xz.length_squared() < 0.001:
		dir_xz = -global_transform.basis.z
		dir_xz.y = 0.0
	if dir_xz.length_squared() < 0.001:
		dir_xz = Vector3.FORWARD

	direccion_embestida_xz = dir_xz.normalized()
	_orientar_hacia_direccion(direccion_embestida_xz, 1.0)

	var vel_embestida: float = VELOCIDAD_EMBESTIDA_ROCA_M_S * (1.25 if nivel_ascension_jefe >= 2 else 1.0)
	velocity.x = direccion_embestida_xz.x * vel_embestida
	velocity.z = direccion_embestida_xz.z * vel_embestida

	if malla_cuerpo != null:
		malla_cuerpo.visible = false
	if _rig_golem_root != null:
		_rig_golem_root.visible = false
	if _pivote_torso_humanoide != null:
		_pivote_torso_humanoide.visible = false
	if _malla_roca_rodante != null:
		_malla_roca_rodante.visible = true

	AudioManager.reproducir_sfx_3d("boss_golem_roll_start", global_position, 0.5, 0.10, DISTANCIA_AUDIO_JEFE)


func finalizar_embestida_rodatoria() -> void:
	en_forma_roca_rodante = false
	tiempo_restante_embestida = 0.0
	velocity.x = 0.0
	velocity.z = 0.0

	if malla_cuerpo != null:
		malla_cuerpo.visible = false
	if _rig_golem_root != null:
		_rig_golem_root.visible = true
	if _pivote_torso_humanoide != null:
		_pivote_torso_humanoide.visible = true
	if _malla_roca_rodante != null:
		_malla_roca_rodante.visible = false

	if not esta_muerto and estado_ia != EstadoIA.MUERTO:
		estado_ia = EstadoIA.PERSECUCION


func _procesar_embestida_rodatoria(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravedad * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	tiempo_restante_embestida -= delta
	if tiempo_restante_embestida <= 0.0:
		finalizar_embestida_rodatoria()
		return

	var vel_embestida: float = VELOCIDAD_EMBESTIDA_ROCA_M_S * (1.25 if nivel_ascension_jefe >= 2 else 1.0)
	velocity.x = direccion_embestida_xz.x * vel_embestida
	velocity.z = direccion_embestida_xz.z * vel_embestida

	if _malla_roca_rodante != null:
		_malla_roca_rodante.rotate_x(-9.5 * delta)

	AudioManager.reproducir_sfx_3d("boss_golem_roll_loop", global_position, 0.0, 0.36, DISTANCIA_AUDIO_JEFE)

	# Si choca cerca del borde de la arena de 80x80 m, rebota suavemente hacia el centro
	if absf(global_position.x) > 37.5 or absf(global_position.z) > 37.5:
		var hacia_centro: Vector3 = Vector3(-global_position.x, 0.0, -global_position.z)
		if hacia_centro.length_squared() > 0.01:
			direccion_embestida_xz = hacia_centro.normalized()
			_orientar_hacia_direccion(direccion_embestida_xz, 1.0)

	_aplicar_dano_arrollamiento_embestida()


func _aplicar_dano_arrollamiento_embestida() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var radio_sq: float = RADIO_ARROLLAMIENTO_EMBESTIDA_M * RADIO_ARROLLAMIENTO_EMBESTIDA_M
	var dano_pesado: float = obtener_dano_efectivo()

	var jugador: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	if jugador is Node3D and is_instance_valid(jugador):
		var j3d: Node3D = jugador
		var id_j: int = j3d.get_instance_id()
		if not _objetivos_arrollados_embestida.has(id_j):
			if global_position.distance_squared_to(j3d.global_position) <= radio_sq:
				_objetivos_arrollados_embestida[id_j] = true
				if j3d.has_method("recibir_dano"):
					j3d.call("recibir_dano", dano_pesado, true, self)
				if j3d.has_method("aplicar_efecto_estado_jefe"):
					j3d.call("aplicar_efecto_estado_jefe", efecto_dano_jefe_actual if not efecto_dano_jefe_actual.is_empty() else "hielo", 3.0, 5.0 + float(nivel_ascension_jefe) * 2.0)

	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		var otro_3d: Node3D = nodo
		var id_otro: int = otro_3d.get_instance_id()
		if _objetivos_arrollados_embestida.has(id_otro):
			continue
		if global_position.distance_squared_to(otro_3d.global_position) <= radio_sq:
			_objetivos_arrollados_embestida[id_otro] = true
			if otro_3d.has_method("recibir_dano"):
				otro_3d.call("recibir_dano", dano_pesado, "arrollamiento_golem", self)


func _buscar_unidad_menor_cercana(radio_max: float) -> Node3D:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null

	var mejor_unidad: Node3D = null
	var mejor_dist_sq: float = radio_max * radio_max

	for nodo: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES):
		if nodo == self or not (nodo is Node3D) or not is_instance_valid(nodo):
			continue
		if nodo.has_method("esta_muerto_enemigo") and bool(nodo.call("esta_muerto_enemigo")):
			continue
		if not nodo.has_method("obtener_enemy_stats"):
			continue

		var stats_raw: Variant = nodo.call("obtener_enemy_stats")
		if not (stats_raw is EnemyStats):
			continue

		var st_unidad: EnemyStats = stats_raw
		if st_unidad.categoria != 1 and st_unidad.categoria != 2:
			continue
		if st_unidad.inmune_agarre or bool(st_unidad.parametros_especiales.get("es_estructura", false)):
			continue

		var candidato_3d: Node3D = nodo
		var d_sq: float = global_position.distance_squared_to(candidato_3d.global_position)
		if d_sq < mejor_dist_sq:
			mejor_dist_sq = d_sq
			mejor_unidad = candidato_3d

	return mejor_unidad


func _obtener_contenedor_efectos_mundo() -> Node:
	var arbol: SceneTree = get_tree()
	if arbol != null:
		if arbol.current_scene != null:
			return arbol.current_scene
		if arbol.root != null:
			return arbol.root
	return get_parent()


func _crear_mat_golem(
	color: Color,
	roughness_val: float = 0.30,
	metallic_val: float = 0.15,
	unshaded: bool = false
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = color
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func _crear_pivote_golem(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var piv: Node3D = Node3D.new()
	piv.name = nombre
	piv.position = pos
	padre.add_child(piv)
	return piv


func _agregar_trap_golem(
	padre: Node3D,
	nombre: String,
	ancho_inf: float,
	prof_inf: float,
	ancho_sup: float,
	prof_sup: float,
	alto: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material,
	desp_z: float = 0.0
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_prisma_trapezoidal(
		ancho_inf,
		prof_inf,
		ancho_sup,
		prof_sup,
		alto,
		desp_z
	)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _agregar_hoja_golem(
	padre: Node3D,
	nombre: String,
	ancho_base: float,
	ancho_punta: float,
	grosor: float,
	largo: float,
	largo_punta: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> MeshInstance3D:
	var malla: ArrayMesh = LowPolyModelFactory.crear_hoja_biselada(
		ancho_base,
		ancho_punta,
		grosor,
		largo,
		largo_punta
	)
	return LowPolyModelFactory.agregar_malla_custom(padre, nombre, malla, pos, rot_deg, mat)


func _crear_malla_roca_poliedrica(radio: float) -> ArrayMesh:
	var phi: float = (1.0 + sqrt(5.0)) * 0.5
	var verts_base: Array[Vector3] = [
		Vector3(-1.0, phi, 0.0), Vector3(1.0, phi, 0.0), Vector3(-1.0, -phi, 0.0), Vector3(1.0, -phi, 0.0),
		Vector3(0.0, -1.0, phi), Vector3(0.0, 1.0, phi), Vector3(0.0, -1.0, -phi), Vector3(0.0, 1.0, -phi),
		Vector3(phi, 0.0, -1.0), Vector3(phi, 0.0, 1.0), Vector3(-phi, 0.0, -1.0), Vector3(-phi, 0.0, 1.0),
	]
	var verts: Array[Vector3] = []
	for idx_v: int in range(verts_base.size()):
		var mod_r: float = radio * (0.94 + float(idx_v % 3) * 0.06)
		verts.append(verts_base[idx_v].normalized() * mod_r)

	var caras: Array[Array] = [
		[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
		[1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
	]

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cara: Array in caras:
		var a: Vector3 = verts[int(cara[0])]
		var b: Vector3 = verts[int(cara[1])]
		var c: Vector3 = verts[int(cara[2])]
		var normal: Vector3 = (c - a).cross(b - a)
		var centro_f: Vector3 = (a + b + c) / 3.0
		if normal.dot(centro_f) < 0.0:
			var tmp: Vector3 = b
			b = c
			c = tmp
			normal = -normal
		normal = normal.normalized()
		st.set_normal(normal)
		st.add_vertex(a)
		st.set_normal(normal)
		st.add_vertex(b)
		st.set_normal(normal)
		st.add_vertex(c)
	return st.commit()


func _construir_silueta_golem_hielo() -> void:
	if _silueta_golem_construida or raiz_visual == null:
		return
	_silueta_golem_construida = true

	fijar_escala_base_visual(Vector3(1.90, 2.05, 1.90))

	var mat_glacial: StandardMaterial3D = _crear_mat_golem(Color(0.28, 0.62, 0.88, 1.0), 0.26, 0.22)
	var mat_escarcha: StandardMaterial3D = _crear_mat_golem(Color(0.68, 0.91, 1.0, 1.0), 0.22, 0.14)
	var mat_roca_helada: StandardMaterial3D = _crear_mat_golem(Color(0.18, 0.25, 0.36, 1.0), 0.84, 0.12)
	var mat_runas: StandardMaterial3D = _crear_mat_golem(Color(0.22, 0.96, 1.0, 1.0), 0.10, 0.0, true)

	if malla_cuerpo != null:
		malla_cuerpo.material_override = mat_glacial
		malla_cuerpo.visible = false

	if vfx_destello_parry != null:
		vfx_destello_parry.scale = Vector3(1.65, 1.65, 1.65)

	_rig_golem_root = Node3D.new()
	_rig_golem_root.name = "IceGolemRigRoot"
	_rig_golem_root.position = Vector3.ZERO
	raiz_visual.add_child(_rig_golem_root)

	# 1. Piernas monolíticas hexagonales con rodilleras y pies masivos facetados (y = 0.0)
	_pivote_piernas_golem = _crear_pivote_golem(_rig_golem_root, "IceGolemLegsPivot", Vector3.ZERO)
	_rig_pierna_izq_pivot = _crear_pivote_golem(_pivote_piernas_golem, "GolemLegPivotL", Vector3(-0.34, 0.74, 0.0))
	_rig_pierna_der_pivot = _crear_pivote_golem(_pivote_piernas_golem, "GolemLegPivotR", Vector3(0.34, 0.74, 0.0))
	for piv_p: Node3D in [_rig_pierna_izq_pivot, _rig_pierna_der_pivot]:
		var cil_pilar: MeshInstance3D = MeshInstance3D.new()
		cil_pilar.name = "GolemHexLegPillar"
		var cm_p: CylinderMesh = CylinderMesh.new()
		cm_p.top_radius = 0.20
		cm_p.bottom_radius = 0.24
		cm_p.height = 0.62
		cm_p.radial_segments = 6
		cm_p.rings = 1
		cm_p.material = mat_roca_helada
		cil_pilar.mesh = cm_p
		cil_pilar.position = Vector3(0.0, -0.32, 0.0)
		piv_p.add_child(cil_pilar)

		_agregar_trap_golem(piv_p, "GolemKneePlate", 0.30, 0.14, 0.24, 0.12, 0.24, Vector3(0.0, -0.26, -0.20), Vector3(-12.0, 0.0, 0.0), mat_escarcha)
		_agregar_trap_golem(piv_p, "GolemMassiveFoot", 0.42, 0.56, 0.32, 0.42, 0.18, Vector3(0.0, -0.65, -0.08), Vector3.ZERO, mat_glacial, 0.04)

	# 2. IceGolemLimbsRoot (nombre exacto conservado para tests)
	_pivote_torso_humanoide = _crear_pivote_golem(_rig_golem_root, "IceGolemLimbsRoot", Vector3(0.0, 0.74, 0.0))

	# Torso monolítico hexagonal-trapezoidal, núcleo rúnico y 4 picos glaciares en la espalda
	_rig_torso_pivot = _crear_pivote_golem(_pivote_torso_humanoide, "GolemTorsoPivot", Vector3.ZERO)
	_agregar_trap_golem(_rig_torso_pivot, "GolemPelvisBlock", 0.68, 0.54, 0.84, 0.62, 0.34, Vector3(0.0, 0.16, 0.0), Vector3.ZERO, mat_roca_helada)
	_agregar_trap_golem(_rig_torso_pivot, "GolemChestMonolith", 0.86, 0.64, 1.24, 0.78, 0.78, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, mat_glacial, -0.06)
	_agregar_trap_golem(_rig_torso_pivot, "GolemChestBevelPlate", 0.64, 0.18, 0.88, 0.22, 0.54, Vector3(0.0, 0.72, -0.36), Vector3(-10.0, 0.0, 0.0), mat_escarcha)
	_agregar_trap_golem(_rig_torso_pivot, "GolemFrostCollar", 0.84, 0.52, 0.68, 0.44, 0.22, Vector3(0.0, 1.12, 0.06), Vector3(-12.0, 0.0, 0.0), mat_roca_helada)

	var core_rune: MeshInstance3D = _agregar_hoja_golem(
		_rig_torso_pivot,
		"GolemCoreRuneMesh",
		0.30,
		0.20,
		0.14,
		0.14,
		0.22,
		Vector3(0.0, 0.72, -0.46),
		Vector3.ZERO,
		mat_runas
	)
	_agregar_hoja_golem(core_rune, "GolemCoreRuneBottom", 0.30, 0.16, 0.14, 0.10, 0.18, Vector3.ZERO, Vector3(180.0, 0.0, 0.0), mat_runas)

	var picos_espalda: Array[Dictionary] = [
		{"pos": Vector3(-0.34, 1.00, 0.34), "rot": Vector3(30.0, -14.0, 22.0), "esc": 0.92},
		{"pos": Vector3(-0.12, 1.08, 0.38), "rot": Vector3(24.0, -6.0, 8.0), "esc": 1.15},
		{"pos": Vector3(0.12, 1.08, 0.38), "rot": Vector3(24.0, 6.0, -8.0), "esc": 1.15},
		{"pos": Vector3(0.34, 1.00, 0.34), "rot": Vector3(30.0, 14.0, -22.0), "esc": 0.92},
	]
	for idx_sp: int in range(picos_espalda.size()):
		var cfg_sp: Dictionary = picos_espalda[idx_sp]
		var s_sp: float = float(cfg_sp["esc"])
		_agregar_hoja_golem(
			_rig_torso_pivot,
			"GolemBackSpike_%d" % idx_sp,
			0.24 * s_sp,
			0.12 * s_sp,
			0.20 * s_sp,
			0.26 * s_sp,
			0.40 * s_sp,
			cfg_sp["pos"] as Vector3,
			cfg_sp["rot"] as Vector3,
			mat_escarcha
		)

	# 3. Cabeza de roca helada hundida, mandíbula angular, visera de ojos cian y corona de 5 cristales (GolemFrostCrownMesh)
	_rig_cabeza_pivot = _crear_pivote_golem(_rig_torso_pivot, "GolemHeadPivot", Vector3(0.0, 1.06, -0.16))
	_agregar_trap_golem(_rig_cabeza_pivot, "GolemHeadRockMesh", 0.42, 0.44, 0.38, 0.40, 0.40, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, mat_roca_helada)
	_agregar_trap_golem(_rig_cabeza_pivot, "GolemAngularJaw", 0.34, 0.24, 0.40, 0.28, 0.14, Vector3(0.0, 0.02, -0.14), Vector3(10.0, 0.0, 0.0), mat_glacial)
	_agregar_trap_golem(_rig_cabeza_pivot, "GolemBrowVisor", 0.46, 0.16, 0.40, 0.14, 0.12, Vector3(0.0, 0.30, -0.20), Vector3(14.0, 0.0, 0.0), mat_escarcha)
	var eye_l: MeshInstance3D = MeshInstance3D.new()
	eye_l.name = "GolemEyeL"
	var bm_el: BoxMesh = BoxMesh.new()
	bm_el.size = Vector3(0.11, 0.055, 0.05)
	bm_el.material = mat_runas
	eye_l.mesh = bm_el
	eye_l.position = Vector3(-0.11, 0.21, -0.22)
	eye_l.rotation_degrees = Vector3(0.0, 0.0, -12.0)
	_rig_cabeza_pivot.add_child(eye_l)

	var eye_r: MeshInstance3D = MeshInstance3D.new()
	eye_r.name = "GolemEyeR"
	var bm_er: BoxMesh = BoxMesh.new()
	bm_er.size = Vector3(0.11, 0.055, 0.05)
	bm_er.material = mat_runas
	eye_r.mesh = bm_er
	eye_r.position = Vector3(0.11, 0.21, -0.22)
	eye_r.rotation_degrees = Vector3(0.0, 0.0, 12.0)
	_rig_cabeza_pivot.add_child(eye_r)

	var corona: MeshInstance3D = _agregar_hoja_golem(
		_rig_cabeza_pivot,
		"GolemFrostCrownMesh",
		0.18,
		0.09,
		0.15,
		0.18,
		0.32,
		Vector3(0.0, 0.38, -0.02),
		Vector3(6.0, 0.0, 0.0),
		mat_runas
	)
	var puntas_corona: Array[Dictionary] = [
		{"pos": Vector3(-0.14, -0.02, -0.03), "rot": Vector3(-6.0, 0.0, 22.0), "esc": 0.78},
		{"pos": Vector3(0.14, -0.02, -0.03), "rot": Vector3(-6.0, 0.0, -22.0), "esc": 0.78},
		{"pos": Vector3(-0.20, -0.05, 0.06), "rot": Vector3(16.0, 0.0, 38.0), "esc": 0.64},
		{"pos": Vector3(0.20, -0.05, 0.06), "rot": Vector3(16.0, 0.0, -38.0), "esc": 0.64},
	]
	for idx_cc: int in range(puntas_corona.size()):
		var cfg_cc: Dictionary = puntas_corona[idx_cc]
		var s_cc: float = float(cfg_cc["esc"])
		_agregar_hoja_golem(
			corona,
			"GolemCrownCrystal_%d" % idx_cc,
			0.14 * s_cc,
			0.07 * s_cc,
			0.12 * s_cc,
			0.16 * s_cc,
			0.26 * s_cc,
			cfg_cc["pos"] as Vector3,
			cfg_cc["rot"] as Vector3,
			mat_escarcha
		)

	# 4. Brazos monolíticos (GolemArmPivotL/R con GolemPauldronL/R, GolemArmL/R y puños prismáticos)
	_rig_brazo_izq_pivot = _crear_pivote_golem(_rig_torso_pivot, "GolemArmPivotL", Vector3(-0.68, 0.92, -0.02))
	_rig_brazo_der_pivot = _crear_pivote_golem(_rig_torso_pivot, "GolemArmPivotR", Vector3(0.68, 0.92, -0.02))
	for piv_b: Node3D in [_rig_brazo_izq_pivot, _rig_brazo_der_pivot]:
		var es_izq: bool = (piv_b == _rig_brazo_izq_pivot)
		var signo_b: float = -1.0 if es_izq else 1.0
		var suf_b: String = "L" if es_izq else "R"

		var hombrera: MeshInstance3D = _agregar_trap_golem(
			piv_b,
			"GolemPauldron" + suf_b,
			0.48,
			0.54,
			0.34,
			0.38,
			0.38,
			Vector3(signo_b * 0.08, 0.14, 0.0),
			Vector3(0.0, 0.0, -signo_b * 22.0),
			mat_escarcha
		)
		_agregar_hoja_golem(hombrera, "GolemPauldronCrest_" + suf_b, 0.22, 0.10, 0.18, 0.18, 0.28, Vector3(signo_b * 0.06, 0.18, 0.04), Vector3(12.0, 0.0, -signo_b * 28.0), mat_glacial)

		var brazo: MeshInstance3D = _agregar_trap_golem(
			piv_b,
			"GolemArm" + suf_b,
			0.34,
			0.36,
			0.28,
			0.30,
			0.54,
			Vector3(signo_b * 0.10, -0.32, -0.02),
			Vector3(-6.0, 0.0, -signo_b * 6.0),
			mat_roca_helada
		)
		_agregar_trap_golem(brazo, "GolemForearmBlock_" + suf_b, 0.44, 0.46, 0.34, 0.36, 0.56, Vector3(signo_b * 0.04, -0.50, -0.08), Vector3(-12.0, 0.0, 0.0), mat_glacial)
		_agregar_trap_golem(brazo, "GolemPrismaticFist_" + suf_b, 0.50, 0.52, 0.42, 0.44, 0.34, Vector3(signo_b * 0.04, -0.86, -0.14), Vector3.ZERO, mat_escarcha)
		for idx_k: int in range(3):
			_agregar_hoja_golem(
				brazo,
				"GolemIceKnuckle_%s_%d" % [suf_b, idx_k],
				0.10,
				0.04,
				0.09,
				0.08,
				0.14,
				Vector3(signo_b * 0.04 + float(idx_k - 1) * 0.13, -0.96, -0.32),
				Vector3(-108.0, 0.0, 0.0),
				mat_runas
			)

	# 5. Roca rodante poliédrica con 6 crestas de hielo sobresalientes (RollingIceBoulderMesh)
	_malla_roca_rodante = LowPolyModelFactory.agregar_malla_custom(
		raiz_visual,
		"RollingIceBoulderMesh",
		_crear_malla_roca_poliedrica(0.95),
		Vector3(0.0, 0.95, 0.0),
		Vector3.ZERO,
		mat_glacial
	)
	var direcciones_crestas: Array[Vector3] = [
		Vector3(0.0, 1.0, 0.0),
		Vector3(0.0, -1.0, 0.0),
		Vector3(0.0, 0.0, -1.0),
		Vector3(0.0, 0.0, 1.0),
		Vector3(-1.0, 0.0, 0.0),
		Vector3(1.0, 0.0, 0.0),
	]
	var rotaciones_crestas: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(180.0, 0.0, 0.0),
		Vector3(-90.0, 0.0, 0.0),
		Vector3(90.0, 0.0, 0.0),
		Vector3(0.0, 0.0, 90.0),
		Vector3(0.0, 0.0, -90.0),
	]
	for idx_cr: int in range(direcciones_crestas.size()):
		var dir_c: Vector3 = direcciones_crestas[idx_cr]
		_agregar_hoja_golem(
			_malla_roca_rodante,
			"RollingBoulderCrest_%d" % idx_cr,
			0.44,
			0.22,
			0.38,
			0.24,
			0.42,
			dir_c * 0.78,
			rotaciones_crestas[idx_cr],
			mat_escarcha if (idx_cr % 2 == 0) else mat_runas
		)
	_malla_roca_rodante.visible = false

	registrar_mallas_feedback_dano(_rig_golem_root)
	_animar_rig_golem_hielo(0.0)


func _animar_rig_golem_hielo(delta: float) -> void:
	if _rig_golem_root == null or not is_instance_valid(_rig_golem_root):
		return

	var dt: float = maxf(0.0, delta)
	if _tiempo_anim_ataque_golem > 0.0:
		_tiempo_anim_ataque_golem = maxf(0.0, _tiempo_anim_ataque_golem - dt)

	var vel_xz: float = Vector2(velocity.x, velocity.z).length()
	var en_mov: bool = vel_xz > 0.15
	var peso_mov: float = clampf(vel_xz / maxf(1.0, velocidad_base), 0.0, 1.35) if en_mov else 0.0
	var tasa_fase: float = 3.6 if en_mov else 1.8
	_fase_anim_golem = fmod(_fase_anim_golem + dt * tasa_fase, TAU)

	var seno: float = sin(_fase_anim_golem)
	var coseno: float = cos(_fase_anim_golem)

	var torso_pos_y: float = 0.0
	var torso_rot: Vector3 = Vector3.ZERO
	var cabeza_rot: Vector3 = Vector3.ZERO
	var brazo_izq_rot: Vector3 = Vector3.ZERO
	var brazo_der_rot: Vector3 = Vector3.ZERO
	var pierna_izq_rot: Vector3 = Vector3.ZERO
	var pierna_der_rot: Vector3 = Vector3.ZERO

	if estado_ia == EstadoIA.ATURDIDO:
		torso_pos_y = -0.05
		torso_rot = Vector3(-0.18, 0.0, sin(_fase_anim_golem * 1.4) * 0.16)
		cabeza_rot = Vector3(-0.46, sin(_fase_anim_golem * 1.8) * 0.22, cos(_fase_anim_golem * 1.2) * 0.14)
		brazo_izq_rot = Vector3(0.22, 0.0, 0.28)
		brazo_der_rot = Vector3(0.22, 0.0, -0.28)
	elif estado_ia == EstadoIA.PREPARANDO_ATAQUE_PARRY:
		torso_pos_y = 0.06
		torso_rot = Vector3(0.22, 0.0, 0.0)
		cabeza_rot = Vector3(0.16, 0.0, 0.0)
		brazo_izq_rot = Vector3(2.28, 0.0, 0.20)
		brazo_der_rot = Vector3(2.28, 0.0, -0.20)
	elif estado_ia == EstadoIA.ATACANDO or _tiempo_anim_ataque_golem > 0.0:
		torso_pos_y = -0.09
		torso_rot = Vector3(-0.34, 0.0, 0.0)
		cabeza_rot = Vector3(0.14, 0.0, 0.0)
		brazo_izq_rot = Vector3(0.28, 0.0, 0.14)
		brazo_der_rot = Vector3(0.28, 0.0, -0.14)
	else:
		var amp_paso: float = 0.44 * peso_mov + 0.05
		torso_pos_y = absf(coseno) * (0.05 * peso_mov + 0.015)
		torso_rot = Vector3(-0.08 * peso_mov, seno * 0.10 * peso_mov, seno * (0.04 + 0.08 * peso_mov))
		cabeza_rot = Vector3(coseno * 0.05, -seno * 0.06, -seno * 0.04)
		pierna_izq_rot = Vector3(seno * amp_paso, 0.0, 0.0)
		pierna_der_rot = Vector3(-seno * amp_paso, 0.0, 0.0)
		brazo_izq_rot = Vector3(-seno * amp_paso * 1.05 + 0.14, 0.0, 0.14)
		brazo_der_rot = Vector3(seno * amp_paso * 1.05 + 0.14, 0.0, -0.14)

	if _rig_torso_pivot != null and is_instance_valid(_rig_torso_pivot):
		_rig_torso_pivot.position.y = torso_pos_y
		_rig_torso_pivot.rotation = torso_rot
	if _rig_cabeza_pivot != null and is_instance_valid(_rig_cabeza_pivot):
		_rig_cabeza_pivot.rotation = cabeza_rot
	if _rig_brazo_izq_pivot != null and is_instance_valid(_rig_brazo_izq_pivot):
		_rig_brazo_izq_pivot.rotation = brazo_izq_rot
	if _rig_brazo_der_pivot != null and is_instance_valid(_rig_brazo_der_pivot):
		_rig_brazo_der_pivot.rotation = brazo_der_rot
	if _rig_pierna_izq_pivot != null and is_instance_valid(_rig_pierna_izq_pivot):
		_rig_pierna_izq_pivot.rotation = pierna_izq_rot
	if _rig_pierna_der_pivot != null and is_instance_valid(_rig_pierna_der_pivot):
		_rig_pierna_der_pivot.rotation = pierna_der_rot
