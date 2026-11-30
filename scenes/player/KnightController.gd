class_name KnightController
extends PlayerBase
## Subclase Caballero: dominio de escudos (inicial, mágico, madera), claymore, esgrima, arco cargado, ballesta y bombas.

const TIEMPO_CARGA_MAX_ARCO: float = 1.2
const DANO_MIN_ARCO: float = 15.0
const DANO_MAX_ARCO: float = 45.0
const COSTO_MANA_ARCO: float = 10.0

const BLOQUEOS_REQUERIDOS_ESCUDO_MAGICO: int = 5
const BONUS_DANO_ESCUDO_MAGICO: float = 1.30
const DURACION_BUFF_ESCUDO_MAGICO: float = 6.0

const TAMANO_HITBOX_ESTANDAR: Vector3 = Vector3(1.6, 1.4, 2.2)
const TAMANO_HITBOX_CLAYMORE: Vector3 = Vector3(3.0, 1.5, 2.5)

var bloqueos_escudo_magico: int = 0
var tiempo_buff_escudo_magico: float = 0.0

var tensando_arco: bool = false
var tiempo_carga_arco: float = 0.0


func _ready() -> void:
	if not GameManager.partida_en_curso and GameManager.clase_actual != "Caballero":
		GameManager.clase_actual = "Caballero"
		GameManager._inicializar_valores_por_defecto("Caballero")
	super._ready()
	_actualizar_escala_hitbox_claymore()


func obtener_multiplicador_dano_global() -> float:
	var base: float = super.obtener_multiplicador_dano_global()
	if tiempo_buff_escudo_magico > 0.0:
		base *= BONUS_DANO_ESCUDO_MAGICO
	return base


func _obtener_arma_defensiva_bloqueo() -> WeaponData:
	if arma_activa == null or arma_activa.id == "claymore":
		return null
	if bool(arma_activa.parametros_especiales.get("deshabilita_escudo", false)):
		return null
	if arma_activa.usa_escudo or arma_activa.id in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]:
		return arma_activa
	return null


func _al_bloquear_impacto(es_ataque_pesado: bool, _atacante: Node) -> void:
	var escudo: WeaponData = _obtener_arma_defensiva_bloqueo()
	if escudo == null:
		return
	if escudo.id == "escudo_magico" and not es_ataque_pesado:
		bloqueos_escudo_magico += 1
		if bloqueos_escudo_magico >= BLOQUEOS_REQUERIDOS_ESCUDO_MAGICO:
			bloqueos_escudo_magico = 0
			tiempo_buff_escudo_magico = DURACION_BUFF_ESCUDO_MAGICO
			AudioManager.reproducir_sfx("knight_magic_shield_buff")


func _al_acertar_golpe_melee(objetivo: Node, _dano_infligido: float) -> void:
	if arma_activa != null and arma_activa.id == "claymore" and objetivo is CharacterBody3D:
		var cuerpo: CharacterBody3D = objetivo as CharacterBody3D
		var dir_emp: Vector3 = Vector3(cuerpo.global_position.x - global_position.x, 0.0, cuerpo.global_position.z - global_position.z)
		if dir_emp.length_squared() > 0.0001:
			cuerpo.velocity += dir_emp.normalized() * 3.5


func _al_cambiar_arma_activa() -> void:
	super._al_cambiar_arma_activa()
	tensando_arco = false
	tiempo_carga_arco = 0.0
	_actualizar_escala_hitbox_claymore()


func _actualizar_arcos_visuales(factor_carga: float, mostrar_flecha: bool) -> void:
	for anclaje: Node3D in [anclaje_mano_izq_1p, anclaje_mano_izq_3p]:
		if anclaje == null or not is_instance_valid(anclaje):
			continue
		var cuerda_nodo: Node = anclaje.find_child("BowString", true, false)
		var nodo_arco: Node3D = cuerda_nodo.get_parent() as Node3D if cuerda_nodo != null else null
		if nodo_arco != null:
			LowPolyModelFactory.actualizar_tension_arco_visual(nodo_arco, factor_carga, mostrar_flecha)


func _procesar_habilidad_clase(delta: float) -> void:
	if tiempo_buff_escudo_magico > 0.0:
		tiempo_buff_escudo_magico = maxf(0.0, tiempo_buff_escudo_magico - delta)

	# Gestión del tensado continuo del arco normal (1.2 s máx) y cuerda articulada en mano izquierda 1P/3P
	if arma_activa != null and arma_activa.id == "arco_normal":
		var mostrar_flecha: bool = not (cooldown_ataque_restante > 0.15)
		if esta_bloqueando or ventana_parry_activa:
			tensando_arco = false
			tiempo_carga_arco = 0.0
			_actualizar_arcos_visuales(0.0, mostrar_flecha)
			return

		if Input.is_action_pressed("attack_primary") and cooldown_ataque_restante <= 0.0:
			if not tensando_arco:
				if recurso_especial_actual >= COSTO_MANA_ARCO or GameManager.debe_ignorar_gasto_recursos_debug():
					tensando_arco = true
					tiempo_carga_arco = 0.0
					reproducir_animacion_arma("bow_draw", 0.10)
					AudioManager.reproducir_sfx("knight_bow_draw")
			else:
				tiempo_carga_arco = minf(TIEMPO_CARGA_MAX_ARCO, tiempo_carga_arco + delta)
		elif tensando_arco:
			_disparar_arco_cargado()
			return

		var factor_tension: float = clampf(tiempo_carga_arco / TIEMPO_CARGA_MAX_ARCO, 0.0, 1.0) if tensando_arco else 0.0
		_actualizar_arcos_visuales(factor_tension, mostrar_flecha)


func _procesar_combate_primario(delta: float = 0.016) -> void:
	if esta_bloqueando or ventana_parry_activa:
		_cancelar_carga_melee()
		return
	if arma_activa != null and arma_activa.id == "arco_normal":
		# El arco normal se gestiona por carga y liberación en _procesar_habilidad_clase
		return
	super._procesar_combate_primario(delta)


func _ejecutar_ataque_primario() -> void:
	if arma_activa == null or cooldown_ataque_restante > 0.0:
		return

	match arma_activa.id:
		"ballesta":
			_disparar_ballesta()
		"bombas":
			_lanzar_bomba()
		_:
			super._ejecutar_ataque_primario()


func _disparar_arco_cargado() -> void:
	var carga_acumulada: float = tiempo_carga_arco
	tensando_arco = false
	tiempo_carga_arco = 0.0

	if arma_activa == null or (recurso_especial_actual < COSTO_MANA_ARCO and not GameManager.debe_ignorar_gasto_recursos_debug()):
		_actualizar_arcos_visuales(0.0, true)
		reproducir_animacion_arma("reset", 0.1)
		return

	cancelar_invisibilidad()
	_actualizar_arcos_visuales(0.0, false)
	reproducir_animacion_arma("ranged_shoot", 0.20)
	AudioManager.reproducir_sfx("knight_bow_release")
	modificar_recurso_especial(-COSTO_MANA_ARCO)

	var factor_carga: float = clampf(carga_acumulada / TIEMPO_CARGA_MAX_ARCO, 0.0, 1.0)
	aplicar_sacudida_camara(lerpf(0.08, 0.14, factor_carga))
	var dano_interpolado: float = lerpf(DANO_MIN_ARCO, DANO_MAX_ARCO, factor_carga)
	var mult_mejora_arma: float = 1.0 + float(arma_activa.bonus_dano_pct) / 100.0
	var dano_final: float = dano_interpolado * mult_mejora_arma * obtener_multiplicador_dano_global()

	var vel_recuperacion: float = maxf(0.1, arma_activa.obtener_velocidad_actual())
	cooldown_ataque_restante = 0.25 / vel_recuperacion

	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(40.0) - origen).normalized()
	instanciar_proyectil(WeaponProjectile.ModoProyectil.FLECHA_ARCO, origen, direccion, dano_final, arma_activa, 0.0)


func _disparar_ballesta() -> void:
	if not _consumir_recurso_arma(arma_activa):
		return

	cancelar_invisibilidad()
	reproducir_animacion_arma("throw", 0.20)
	AudioManager.reproducir_sfx("knight_crossbow_shoot")
	var cadencia: float = maxf(0.1, arma_activa.obtener_velocidad_actual())
	cooldown_ataque_restante = 1.0 / cadencia

	var dano_final: float = obtener_dano_arma_activa()
	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(45.0) - origen).normalized()
	instanciar_proyectil(WeaponProjectile.ModoProyectil.VIROTE_BALLESTA, origen, direccion, dano_final, arma_activa, 0.0)


func _lanzar_bomba() -> void:
	if not _consumir_recurso_arma(arma_activa):
		return

	cancelar_invisibilidad()
	reproducir_animacion_arma("throw", 0.20)
	AudioManager.reproducir_sfx("knight_bomb_throw")
	var cadencia: float = maxf(0.1, arma_activa.obtener_velocidad_actual())
	cooldown_ataque_restante = 1.0 / cadencia

	var dano_final: float = obtener_dano_arma_activa()
	var radio_bomba: float = float(arma_activa.parametros_especiales.get("radio_area_m", 4.0))
	var origen: Vector3 = obtener_origen_disparo()
	var dir_apuntado: Vector3 = obtener_direccion_apuntado_camara()
	var dir_parabola: Vector3 = (dir_apuntado + Vector3(0.0, 0.22, 0.0)).normalized()
	instanciar_proyectil(WeaponProjectile.ModoProyectil.BOMBA, origen, dir_parabola, dano_final, arma_activa, radio_bomba)


func _actualizar_escala_hitbox_claymore() -> void:
	if hitbox_melee == null:
		return
	var nodo_shape: Node = hitbox_melee.get_node_or_null("HitboxShape")
	if not (nodo_shape is CollisionShape3D):
		return
	var col_shape: CollisionShape3D = nodo_shape
	if col_shape.shape is BoxShape3D:
		var caja: BoxShape3D = col_shape.shape
		if arma_activa != null and arma_activa.id == "claymore":
			caja.size = TAMANO_HITBOX_CLAYMORE
		else:
			caja.size = TAMANO_HITBOX_ESTANDAR
