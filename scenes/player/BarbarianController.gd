class_name BarbarianController
extends PlayerBase
## Subclase Bárbaro: medidor de Rabia, Modo Berserker, martillo con stun, combo de dos hachas, tomahawks y agarre de enemigos.

const DURACION_BASE_BERSERKER: float = 10.0
const DURACION_STUN_MARTILLO: float = 1.5

const BONUS_POR_GOLPE_DOS_HACHAS: float = 0.05
const MAX_STACKS_DOS_HACHAS: int = 8
const EXPIRACION_COMBO_DOS_HACHAS: float = 2.5

var combo_dos_hachas: int = 0
var tiempo_combo_dos_hachas: float = 0.0

var enemigo_sujetado: Node3D = null


func _ready() -> void:
	if not GameManager.partida_en_curso and GameManager.clase_actual != "Barbaro":
		GameManager.clase_actual = "Barbaro"
		GameManager._inicializar_valores_por_defecto("Barbaro")
	super._ready()


func obtener_dano_arma_activa() -> float:
	var dano: float = super.obtener_dano_arma_activa()
	if arma_activa != null and arma_activa.id == "dos_hachas" and combo_dos_hachas > 0:
		var mult_combo: float = 1.0 + BONUS_POR_GOLPE_DOS_HACHAS * float(combo_dos_hachas)
		dano *= mult_combo
	return dano


func _obtener_velocidad_ataque_efectiva() -> float:
	var vel: float = super._obtener_velocidad_ataque_efectiva()
	if arma_activa != null and arma_activa.id == "dos_hachas" and combo_dos_hachas > 0:
		var mult_combo: float = 1.0 + BONUS_POR_GOLPE_DOS_HACHAS * float(combo_dos_hachas)
		vel *= mult_combo
	return vel


func activar_modo_berserker() -> void:
	if modo_berserker_activo:
		return
	var extra_segundos: float = float(GameManager.estadisticas_jugador.get("duracion_berserker_extra", 0.0))
	duracion_total_berserker_actual = DURACION_BASE_BERSERKER + extra_segundos
	tiempo_restante_berserker = duracion_total_berserker_actual
	modo_berserker_activo = true
	recurso_especial_actual = recurso_especial_max
	AudioManager.reproducir_sfx("barbarian_berserker_roar")
	SignalBus.recurso_especial_cambiado.emit(recurso_especial_actual, recurso_especial_max, tipo_recurso_especial)
	SignalBus.modo_berserker_estado.emit(true, duracion_total_berserker_actual)


func _al_matar_enemigo(_stats: EnemyStats) -> void:
	if modo_berserker_activo:
		return
	modificar_recurso_especial(RABIA_POR_BAJA_ENEMIGA)
	if recurso_especial_actual >= 100.0:
		activar_modo_berserker()


func _procesar_accion_tecla_e_sin_interactuable() -> void:
	# Los hechizos están estrictamente inhabilitados en el Bárbaro; permite activar Berserker si la barra está llena
	if not modo_berserker_activo and recurso_especial_actual >= 100.0:
		activar_modo_berserker()


func _al_cambiar_arma_activa() -> void:
	super._al_cambiar_arma_activa()
	if arma_activa == null or arma_activa.id != "dos_hachas":
		combo_dos_hachas = 0
		tiempo_combo_dos_hachas = 0.0
	if (arma_activa == null or arma_activa.id != "manos_agarre") and enemigo_sujetado != null:
		_soltar_enemigo_sin_lanzar()


func _procesar_habilidad_clase(delta: float) -> void:
	if tiempo_combo_dos_hachas > 0.0:
		tiempo_combo_dos_hachas = maxf(0.0, tiempo_combo_dos_hachas - delta)
		if tiempo_combo_dos_hachas <= 0.0:
			combo_dos_hachas = 0

	if enemigo_sujetado != null:
		if not is_instance_valid(enemigo_sujetado) or ElementalProcessor._objetivo_esta_muerto(enemigo_sujetado):
			enemigo_sujetado = null
		else:
			var punto_sujecion: Vector3 = obtener_origen_disparo() + obtener_direccion_apuntado_camara() * 1.15
			enemigo_sujetado.global_position = punto_sujecion


func _procesar_combate_primario(delta: float = 0.016) -> void:
	if esta_bloqueando or ventana_parry_activa:
		_cancelar_carga_melee()
		return
	if arma_activa != null and arma_activa.id == "manos_agarre" and enemigo_sujetado != null and is_instance_valid(enemigo_sujetado):
		if Input.is_action_just_pressed("attack_primary") and cooldown_ataque_restante <= 0.0:
			_ejecutar_agarre_o_lanzamiento()
		return
	super._procesar_combate_primario(delta)


func _ejecutar_ataque_primario() -> void:
	if arma_activa == null or cooldown_ataque_restante > 0.0:
		return

	match arma_activa.id:
		"tomahawk_arrojadizo":
			_lanzar_tomahawk(WeaponProjectile.ModoProyectil.TOMAHAWK)
		"tomahawk_cadena":
			_lanzar_tomahawk(WeaponProjectile.ModoProyectil.TOMAHAWK_CADENA)
		"manos_agarre":
			if _multiplicador_golpe_cargado_activo > 1.05:
				super._ejecutar_ataque_primario()
			else:
				_ejecutar_agarre_o_lanzamiento()
		_:
			super._ejecutar_ataque_primario()


func _al_acertar_golpe_melee(objetivo: Node, _dano_infligido: float) -> void:
	if arma_activa == null:
		return

	if arma_activa.id == "martillo_dos_manos":
		if objetivo.has_method("aplicar_stun"):
			objetivo.call("aplicar_stun", DURACION_STUN_MARTILLO)
		if objetivo is CharacterBody3D:
			var cuerpo_m: CharacterBody3D = objetivo as CharacterBody3D
			var dir_m: Vector3 = Vector3(cuerpo_m.global_position.x - global_position.x, 0.0, cuerpo_m.global_position.z - global_position.z)
			if dir_m.length_squared() > 0.0001:
				cuerpo_m.velocity += dir_m.normalized() * 4.5
		if objetivo is Node3D and is_instance_valid(objetivo):
			instanciar_vfx_chispas_combate((objetivo as Node3D).global_position + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.78, 0.28, 1.0), 12, true)
		aplicar_sacudida_camara(0.16)
	elif arma_activa.id == "hacha_doble_filo":
		aplicar_sacudida_camara(0.14)
	elif arma_activa.id == "dos_hachas":
		combo_dos_hachas = mini(combo_dos_hachas + 1, MAX_STACKS_DOS_HACHAS)
		tiempo_combo_dos_hachas = EXPIRACION_COMBO_DOS_HACHAS
		aplicar_sacudida_camara(0.08)


func _lanzar_tomahawk(modo_proyectil: WeaponProjectile.ModoProyectil) -> void:
	if not _consumir_recurso_arma(arma_activa):
		return

	cancelar_invisibilidad()
	reproducir_animacion_arma("throw", 0.24)
	var sfx_tomahawk: String = "barbarian_chain_throw" if modo_proyectil == WeaponProjectile.ModoProyectil.TOMAHAWK_CADENA else "barbarian_tomahawk_throw"
	AudioManager.reproducir_sfx(sfx_tomahawk)
	var cadencia: float = maxf(0.1, _obtener_velocidad_ataque_efectiva())
	cooldown_ataque_restante = 1.0 / cadencia

	var dano_final: float = obtener_dano_arma_activa()
	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(35.0) - origen).normalized()
	instanciar_proyectil(modo_proyectil, origen, direccion, dano_final, arma_activa, 0.0)


func _ejecutar_agarre_o_lanzamiento() -> void:
	cancelar_invisibilidad()

	# Si ya tiene un enemigo sujetado, el segundo clic lo arroja como proyectil viviente
	if enemigo_sujetado != null and is_instance_valid(enemigo_sujetado):
		reproducir_animacion_arma("throw", 0.22)
		AudioManager.reproducir_sfx("barbarian_throw_enemy")
		var objetivo_lanzado: Node3D = enemigo_sujetado
		enemigo_sujetado = null

		var dano_lanzamiento: float = obtener_dano_arma_activa()
		var origen_tiro: Vector3 = objetivo_lanzado.global_position
		var direccion_tiro: Vector3 = (obtener_punto_apuntado_mundo(30.0) - origen_tiro).normalized()
		var arma_sec_elemental: WeaponData = _obtener_arma_secundaria_para_explosion()

		var proyectil_enemigo: WeaponProjectile = instanciar_proyectil(
			WeaponProjectile.ModoProyectil.ENEMIGO_ARROJADO,
			origen_tiro,
			direccion_tiro,
			dano_lanzamiento,
			arma_activa,
			2.8
		)
		if proyectil_enemigo != null:
			proyectil_enemigo.asignar_datos_enemigo_arrojado(objetivo_lanzado, arma_sec_elemental)

		cooldown_ataque_restante = 0.45
		temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
		return

	# Primer clic: buscar enemigo cercano frente al Bárbaro para sujetarlo
	var candidato: Node3D = _buscar_enemigo_para_agarre()
	if candidato == null:
		super._ejecutar_ataque_primario()
		return

	var stats_enemigo: EnemyStats = _obtener_stats_de_enemigo(candidato)
	if stats_enemigo != null and (stats_enemigo.inmune_agarre or stats_enemigo.categoria == 4):
		super._ejecutar_ataque_primario()
		return

	var costo_base_agarre: float = stats_enemigo.costo_agarre_energia if stats_enemigo != null else 15.0
	var costo_efectivo: float = _obtener_costo_energia_ajustado(costo_base_agarre)
	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()
	if not ignorar_gasto_debug and energia_actual < costo_efectivo:
		super._ejecutar_ataque_primario()
		return

	if not ignorar_gasto_debug:
		modificar_energia(-costo_efectivo)
		temporizador_espera_regen_energia = DELAY_REGEN_ENERGIA
	enemigo_sujetado = candidato
	reproducir_animacion_arma("melee_heavy", 0.24)

	if enemigo_sujetado.has_method("notificar_agarre"):
		enemigo_sujetado.call("notificar_agarre", true)
	if enemigo_sujetado.has_method("aplicar_stun"):
		enemigo_sujetado.call("aplicar_stun", 6.0)

	AudioManager.reproducir_sfx("barbarian_grab")
	cooldown_ataque_restante = 0.20


func _buscar_enemigo_para_agarre() -> Node3D:
	if rayo_interaccion != null:
		rayo_interaccion.force_raycast_update()
		if rayo_interaccion.is_colliding():
			var col: Object = rayo_interaccion.get_collider()
			if col is Node3D:
				var nodo_col: Node3D = col
				if nodo_col.is_in_group(SignalBus.GRUPO_ENEMIES):
					return nodo_col
				var padre_col: Node = nodo_col.get_parent()
				if padre_col is Node3D and padre_col.is_in_group(SignalBus.GRUPO_ENEMIES):
					var padre_3d: Node3D = padre_col
					return padre_3d

	var objetivos: Array[Node] = _obtener_objetivos_en_hitbox_melee()
	var mejor: Node3D = null
	var menor_dist_sq: float = INF
	for obj: Node in objetivos:
		if obj is Node3D and obj.is_in_group(SignalBus.GRUPO_ENEMIES) and not ElementalProcessor._objetivo_esta_muerto(obj):
			var nodo_3d: Node3D = obj
			var dist_sq: float = global_position.distance_squared_to(nodo_3d.global_position)
			if dist_sq < menor_dist_sq:
				menor_dist_sq = dist_sq
				mejor = nodo_3d
	return mejor


func _obtener_stats_de_enemigo(enemigo: Node) -> EnemyStats:
	if enemigo.has_method("obtener_enemy_stats"):
		var res: Variant = enemigo.call("obtener_enemy_stats")
		if res is EnemyStats:
			return res
	var prop: Variant = enemigo.get("stats")
	if prop is EnemyStats:
		return prop
	return null


func _obtener_arma_secundaria_para_explosion() -> WeaponData:
	if arma_secundaria_reserva != null and arma_secundaria_reserva.id != "manos_agarre":
		return arma_secundaria_reserva
	if GameManager.arma_secundaria_equipada != null:
		return GameManager.arma_secundaria_equipada
	return arma_activa


func _soltar_enemigo_sin_lanzar() -> void:
	if enemigo_sujetado != null and is_instance_valid(enemigo_sujetado):
		if enemigo_sujetado.has_method("notificar_agarre"):
			enemigo_sujetado.call("notificar_agarre", false)
	enemigo_sujetado = null
