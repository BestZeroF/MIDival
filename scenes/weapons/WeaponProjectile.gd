class_name WeaponProjectile
extends Area3D
## Proyectil 3D polivalente compatible con gl_compatibility para flechas, hachas, bombas, magia, meteoritos y enemigos arrojados.

@warning_ignore("unused_signal")
signal impacto_enemigo_confirmado(objetivo: Node, modo_proyectil: int)

enum ModoProyectil {
	FLECHA_ARCO,
	VIROTE_BALLESTA,
	TOMAHAWK,
	MAGIA_LIGERA,
	MAGIA_POTENCIADA,
	BOMBA,
	MAGIA_PESADA_AREA,
	METEORITO,
	TOMAHAWK_CADENA,
	ENEMIGO_ARROJADO,
}

const TIEMPO_VIDA_MAXIMO: float = 6.0
const RADIO_IMPACTO_ARROJADO: float = 2.8
const RADIO_EXPLOSION_CADAVER_ELEMENTAL: float = 5.0
const DURACION_STUN_CADENA: float = 1.0
const VULNERABILIDAD_CADENA_PCT: float = 0.25
const DURACION_STUN_ARROJADO: float = 1.5

@onready var colision_proyectil: CollisionShape3D = $CollisionShape3D
@onready var malla_proyectil: MeshInstance3D = $MeshInstance3D

var modo: ModoProyectil = ModoProyectil.FLECHA_ARCO
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = 28.0
var gravedad_proyectil: float = 0.0
var dano_impacto: float = 20.0
var radio_explosion: float = 0.0
var tiempo_vida_restante: float = TIEMPO_VIDA_MAXIMO

var atacante: Node3D = null
var arma_origen: WeaponData = null
var arma_secundaria_explosion: WeaponData = null
var enemigo_arrojado: Node3D = null

var _velocidad_actual: Vector3 = Vector3.ZERO
var _ya_impacto: bool = false


func _ready() -> void:
	monitoring = true
	monitorable = false
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	_aplicar_apariencia_segun_modo()


func configurar_proyectil(
	nuevo_modo: ModoProyectil,
	origen_global: Vector3,
	direccion: Vector3,
	dano: float,
	nodo_atacante: Node3D,
	arma_ref: WeaponData = null,
	radio_area_opcional: float = 0.0
) -> void:
	modo = nuevo_modo
	global_position = origen_global
	direccion_vuelo = direccion.normalized() if direccion.length_squared() > 0.0001 else Vector3.FORWARD
	dano_impacto = dano
	atacante = nodo_atacante
	arma_origen = arma_ref
	radio_explosion = radio_area_opcional

	match modo:
		ModoProyectil.FLECHA_ARCO:
			velocidad_lineal = 36.0
			gravedad_proyectil = 3.2
		ModoProyectil.VIROTE_BALLESTA:
			velocidad_lineal = 44.0
			gravedad_proyectil = 1.0
		ModoProyectil.TOMAHAWK:
			velocidad_lineal = 28.0
			gravedad_proyectil = 6.5
		ModoProyectil.MAGIA_LIGERA:
			velocidad_lineal = 34.0
			gravedad_proyectil = 0.0
		ModoProyectil.MAGIA_POTENCIADA:
			velocidad_lineal = 40.0
			gravedad_proyectil = 0.0
		ModoProyectil.BOMBA:
			velocidad_lineal = 20.0
			gravedad_proyectil = 13.0
			if radio_explosion <= 0.0:
				radio_explosion = 4.0
		ModoProyectil.MAGIA_PESADA_AREA:
			velocidad_lineal = 24.0
			gravedad_proyectil = 1.5
			if radio_explosion <= 0.0:
				radio_explosion = 3.5
		ModoProyectil.METEORITO:
			velocidad_lineal = 28.0
			gravedad_proyectil = 8.0
			if radio_explosion <= 0.0:
				radio_explosion = 3.5
		ModoProyectil.TOMAHAWK_CADENA:
			velocidad_lineal = 38.0
			gravedad_proyectil = 0.0
			tiempo_vida_restante = 0.55
		ModoProyectil.ENEMIGO_ARROJADO:
			velocidad_lineal = 24.0
			gravedad_proyectil = 9.5
			if radio_explosion <= 0.0:
				radio_explosion = RADIO_IMPACTO_ARROJADO

	_velocidad_actual = direccion_vuelo * velocidad_lineal
	if direccion_vuelo.length_squared() > 0.001 and absf(direccion_vuelo.dot(Vector3.UP)) < 0.98:
		look_at(origen_global + direccion_vuelo, Vector3.UP)

	if is_node_ready():
		_aplicar_apariencia_segun_modo()


func asignar_datos_enemigo_arrojado(objetivo_arrojado: Node3D, arma_secundaria_barbaro: WeaponData) -> void:
	enemigo_arrojado = objetivo_arrojado
	arma_secundaria_explosion = arma_secundaria_barbaro
	if malla_proyectil != null:
		malla_proyectil.visible = false


func _physics_process(delta: float) -> void:
	if _ya_impacto:
		return

	tiempo_vida_restante -= delta
	if tiempo_vida_restante <= 0.0:
		if modo == ModoProyectil.ENEMIGO_ARROJADO:
			_resolver_choque_enemigo_arrojado(null)
		queue_free()
		return

	if gravedad_proyectil != 0.0:
		_velocidad_actual.y -= gravedad_proyectil * delta

	global_position += _velocidad_actual * delta

	if modo == ModoProyectil.TOMAHAWK and malla_proyectil != null:
		malla_proyectil.rotate_x(-16.0 * delta)

	if modo == ModoProyectil.ENEMIGO_ARROJADO:
		if enemigo_arrojado != null and is_instance_valid(enemigo_arrojado):
			enemigo_arrojado.global_position = global_position
		else:
			queue_free()


func _on_body_entered(body: Node3D) -> void:
	if _ya_impacto or body == null:
		return
	if body == atacante or body.is_in_group(SignalBus.GRUPO_PLAYER):
		return
	if modo == ModoProyectil.ENEMIGO_ARROJADO and body == enemigo_arrojado:
		return

	_procesar_colision_contra_nodo(body)


func _on_area_entered(area: Area3D) -> void:
	if _ya_impacto or area == null or area == self:
		return

	var candidato: Node = area
	if not candidato.is_in_group(SignalBus.GRUPO_ENEMIES) and candidato.get_parent() != null and candidato.get_parent().is_in_group(SignalBus.GRUPO_ENEMIES):
		candidato = candidato.get_parent()

	if candidato == atacante or candidato.is_in_group(SignalBus.GRUPO_PLAYER):
		return
	if modo == ModoProyectil.ENEMIGO_ARROJADO and candidato == enemigo_arrojado:
		return
	if not candidato.is_in_group(SignalBus.GRUPO_ENEMIES) and not candidato.is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS):
		return

	_procesar_colision_contra_nodo(candidato)


func _procesar_colision_contra_nodo(objetivo: Node) -> void:
	if _ya_impacto:
		return
	_ya_impacto = true

	match modo:
		ModoProyectil.FLECHA_ARCO, ModoProyectil.VIROTE_BALLESTA, ModoProyectil.TOMAHAWK, ModoProyectil.MAGIA_LIGERA, ModoProyectil.MAGIA_POTENCIADA:
			_resolver_impacto_directo(objetivo)
		ModoProyectil.BOMBA, ModoProyectil.MAGIA_PESADA_AREA, ModoProyectil.METEORITO:
			_resolver_explosion_area()
		ModoProyectil.TOMAHAWK_CADENA:
			_resolver_impacto_tomahawk_cadena(objetivo)
		ModoProyectil.ENEMIGO_ARROJADO:
			_resolver_choque_enemigo_arrojado(objetivo)

	queue_free()


func _resolver_impacto_directo(objetivo: Node) -> void:
	var es_enemigo: bool = objetivo.is_in_group(SignalBus.GRUPO_ENEMIES)
	var es_plataforma: bool = objetivo.is_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
	if not es_enemigo and not es_plataforma:
		return

	ElementalProcessor.infligir_dano_contrato(objetivo, dano_impacto, "proyectil", atacante)
	if es_enemigo:
		if arma_origen != null and get_tree() != null:
			ElementalProcessor.aplicar_efectos_arma(objetivo, arma_origen, dano_impacto, get_tree(), atacante)
		impacto_enemigo_confirmado.emit(objetivo, int(modo))


func _resolver_explosion_area() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var etiqueta_tipo: String = "explosion"
	var sfx_explosion: String = "weapon_bomb_explode"
	if modo == ModoProyectil.MAGIA_PESADA_AREA:
		etiqueta_tipo = "magia_pesada"
		sfx_explosion = "weapon_magic_explode"
	elif modo == ModoProyectil.METEORITO:
		etiqueta_tipo = "meteorito"
		sfx_explosion = "weapon_magic_explode"

	ElementalProcessor.instanciar_efecto_explosion_3d(arbol, global_position, radio_explosion, etiqueta_tipo)
	AudioManager.reproducir_sfx_3d(sfx_explosion, global_position)

	var radio_sq: float = radio_explosion * radio_explosion
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or nodo.is_queued_for_deletion():
			continue
		var enemigo_3d: Node3D = nodo
		if enemigo_3d.global_position.distance_squared_to(global_position) <= radio_sq:
			ElementalProcessor.infligir_dano_contrato(enemigo_3d, dano_impacto, etiqueta_tipo, atacante)
			if arma_origen != null:
				ElementalProcessor.aplicar_efectos_arma(enemigo_3d, arma_origen, dano_impacto, arbol, atacante)
			impacto_enemigo_confirmado.emit(enemigo_3d, int(modo))

	var plataformas: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_DESTRUCTIBLE_PLATFORMS)
	for plat: Node in plataformas:
		if not (plat is Node3D) or not is_instance_valid(plat):
			continue
		var plat_3d: Node3D = plat
		if plat_3d.global_position.distance_squared_to(global_position) <= radio_sq:
			ElementalProcessor.infligir_dano_contrato(plat_3d, dano_impacto, etiqueta_tipo, atacante)


func _resolver_impacto_tomahawk_cadena(objetivo: Node) -> void:
	if not objetivo.is_in_group(SignalBus.GRUPO_ENEMIES):
		return

	ElementalProcessor.infligir_dano_contrato(objetivo, dano_impacto, "proyectil", atacante)
	impacto_enemigo_confirmado.emit(objetivo, int(modo))

	if not is_instance_valid(objetivo) or ElementalProcessor._objetivo_esta_muerto(objetivo):
		AudioManager.reproducir_sfx_3d("barbarian_chain_pull", global_position)
		return

	if objetivo.has_method("aplicar_stun"):
		objetivo.call("aplicar_stun", DURACION_STUN_CADENA)

	if get_tree() != null:
		var efectos_cadena: Dictionary = {
			"fuego": 0,
			"sangrado": 1,
			"veneno": 0,
			"electricidad": 0,
		}
		if arma_origen != null:
			efectos_cadena["fuego"] = int(arma_origen.efectos_elementales.get("fuego", 0))
			efectos_cadena["sangrado"] = maxi(1, int(arma_origen.efectos_elementales.get("sangrado", 0)))
			efectos_cadena["veneno"] = int(arma_origen.efectos_elementales.get("veneno", 0))
			efectos_cadena["electricidad"] = int(arma_origen.efectos_elementales.get("electricidad", 0))
		ElementalProcessor.aplicar_diccionario_elemental(objetivo, efectos_cadena, dano_impacto, get_tree(), atacante)

	if is_instance_valid(objetivo) and not ElementalProcessor._objetivo_esta_muerto(objetivo):
		if objetivo.has_method("aplicar_vulnerabilidad_proximo_golpe"):
			objetivo.call("aplicar_vulnerabilidad_proximo_golpe", VULNERABILIDAD_CADENA_PCT)

	# Atracción física hacia la posición del Bárbaro
	if atacante != null and is_instance_valid(atacante) and objetivo is Node3D:
		var enemigo_3d: Node3D = objetivo
		var adelante_barbaro: Vector3 = -atacante.global_transform.basis.z
		adelante_barbaro.y = 0.0
		if adelante_barbaro.length_squared() > 0.001:
			adelante_barbaro = adelante_barbaro.normalized()
		else:
			adelante_barbaro = Vector3.FORWARD
		var destino_atraccion: Vector3 = atacante.global_position + adelante_barbaro * 1.6
		destino_atraccion.y = maxf(enemigo_3d.global_position.y, atacante.global_position.y)

		if enemigo_3d.has_method("atraer_hacia"):
			enemigo_3d.call("atraer_hacia", destino_atraccion)
		elif get_tree() != null:
			var tween: Tween = get_tree().create_tween()
			tween.tween_property(enemigo_3d, "global_position", destino_atraccion, 0.18)

	AudioManager.reproducir_sfx_3d("barbarian_chain_pull", global_position)
	impacto_enemigo_confirmado.emit(objetivo, int(modo))


func _resolver_choque_enemigo_arrojado(nodo_colisionado: Node) -> void:
	var arbol: SceneTree = get_tree()
	var pos_choque: Vector3 = global_position

	# 1. Dañar y aturdir al enemigo arrojado
	var arrojado_murio: bool = false
	if enemigo_arrojado != null and is_instance_valid(enemigo_arrojado):
		pos_choque = enemigo_arrojado.global_position
		if enemigo_arrojado.has_method("notificar_agarre"):
			enemigo_arrojado.call("notificar_agarre", false)
		ElementalProcessor.infligir_dano_contrato(enemigo_arrojado, dano_impacto, "agarre_impacto", atacante)
		if is_instance_valid(enemigo_arrojado) and not ElementalProcessor._objetivo_esta_muerto(enemigo_arrojado):
			if enemigo_arrojado.has_method("aplicar_stun"):
				enemigo_arrojado.call("aplicar_stun", DURACION_STUN_ARROJADO)
			if ElementalProcessor.obtener_vida_actual_enemigo(enemigo_arrojado) <= 0.0:
				arrojado_murio = true
		else:
			arrojado_murio = true

	# 2. Dañar y aturdir a los enemigos cercanos que colisionen con el impacto
	if arbol != null:
		ElementalProcessor.instanciar_efecto_explosion_3d(arbol, pos_choque, maxf(2.0, radio_explosion), "agarre_impacto")
		var radio_sq: float = radio_explosion * radio_explosion
		var todos_enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
		for otro: Node in todos_enemigos:
			if otro == enemigo_arrojado or not (otro is Node3D) or not is_instance_valid(otro):
				continue
			var otro_3d: Node3D = otro
			var impacto_directo: bool = (otro == nodo_colisionado)
			if impacto_directo or otro_3d.global_position.distance_squared_to(pos_choque) <= radio_sq:
				ElementalProcessor.infligir_dano_contrato(otro_3d, dano_impacto, "agarre_impacto", atacante)
				if is_instance_valid(otro_3d) and otro_3d.has_method("aplicar_stun"):
					otro_3d.call("aplicar_stun", DURACION_STUN_ARROJADO)

		# 3. Si el enemigo arrojado murió por el choque, propaga los elementales del arma secundaria
		if arrojado_murio and arma_secundaria_explosion != null:
			ElementalProcessor.propagar_explosion_elemental(
				pos_choque,
				RADIO_EXPLOSION_CADAVER_ELEMENTAL,
				arma_secundaria_explosion,
				arbol,
				atacante
			)

	AudioManager.reproducir_sfx_3d("barbarian_thrown_enemy_impact", pos_choque)


func _aplicar_apariencia_segun_modo() -> void:
	if modo == ModoProyectil.ENEMIGO_ARROJADO:
		if malla_proyectil != null:
			malla_proyectil.visible = false
		_limpiar_vfx_elemental_proyectil()
		return

	if malla_proyectil != null:
		malla_proyectil.visible = true
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

		match modo:
			ModoProyectil.FLECHA_ARCO, ModoProyectil.VIROTE_BALLESTA:
				mat.albedo_color = Color(0.88, 0.78, 0.42, 1.0)
				malla_proyectil.scale = Vector3(0.35, 0.35, 1.8)
			ModoProyectil.TOMAHAWK, ModoProyectil.TOMAHAWK_CADENA:
				mat.albedo_color = Color(0.75, 0.78, 0.82, 1.0)
				malla_proyectil.scale = Vector3(0.75, 1.1, 0.35)
			ModoProyectil.MAGIA_LIGERA:
				mat.albedo_color = Color(0.32, 0.85, 1.0, 1.0)
				malla_proyectil.scale = Vector3(0.65, 0.65, 0.65)
			ModoProyectil.MAGIA_POTENCIADA:
				mat.albedo_color = Color(0.85, 0.42, 1.0, 1.0)
				malla_proyectil.scale = Vector3(1.15, 1.15, 1.15)
			ModoProyectil.BOMBA:
				mat.albedo_color = Color(0.22, 0.22, 0.25, 1.0)
				malla_proyectil.scale = Vector3(0.95, 0.95, 0.95)
			ModoProyectil.MAGIA_PESADA_AREA:
				mat.albedo_color = Color(0.58, 0.32, 1.0, 1.0)
				malla_proyectil.scale = Vector3(1.35, 1.35, 1.35)
			ModoProyectil.METEORITO:
				mat.albedo_color = Color(1.0, 0.38, 0.12, 1.0)
				malla_proyectil.scale = Vector3(1.8, 1.8, 1.8)
			_:
				mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
				malla_proyectil.scale = Vector3.ONE

		malla_proyectil.material_override = mat

	_actualizar_vfx_elemental_proyectil()


func _limpiar_vfx_elemental_proyectil() -> void:
	var existente: Node = get_node_or_null("ProjectileElementalTrailVFX")
	if existente != null:
		remove_child(existente)
		existente.queue_free()


func _obtener_elemento_predominante_arma() -> String:
	if arma_origen == null:
		return ""
	var efectos: Dictionary = arma_origen.efectos_elementales
	var mejor_elem: String = ""
	var max_cargas: int = 0
	for clave: String in ["fuego", "electricidad", "veneno", "sangrado"]:
		var cargas: int = int(efectos.get(clave, 0))
		if cargas > max_cargas:
			max_cargas = cargas
			mejor_elem = clave
	return mejor_elem


func _actualizar_vfx_elemental_proyectil() -> void:
	_limpiar_vfx_elemental_proyectil()
	var elem: String = _obtener_elemento_predominante_arma()
	if elem.is_empty():
		return

	var color_elem: Color = Color(1.0, 0.48, 0.08, 0.92)
	var grav_elem: Vector3 = Vector3(0.0, 0.8, 0.0)
	match elem:
		"fuego":
			color_elem = Color(1.0, 0.48, 0.08, 0.92)
			grav_elem = Vector3(0.0, 1.1, 0.0)
		"veneno":
			color_elem = Color(0.24, 0.96, 0.30, 0.90)
			grav_elem = Vector3(0.0, -0.7, 0.0)
		"electricidad":
			color_elem = Color(0.35, 0.94, 1.0, 0.95)
			grav_elem = Vector3.ZERO
		"sangrado":
			color_elem = Color(0.86, 0.08, 0.14, 0.92)
			grav_elem = Vector3(0.0, -1.2, 0.0)

	var vfx_trail: Node3D = Node3D.new()
	vfx_trail.name = "ProjectileElementalTrailVFX"
	add_child(vfx_trail)

	var es_flecha_o_virote: bool = (modo == ModoProyectil.FLECHA_ARCO or modo == ModoProyectil.VIROTE_BALLESTA)
	var pos_punta: Vector3 = Vector3(0.0, 0.0, -0.34) if es_flecha_o_virote else Vector3.ZERO

	var halo: MeshInstance3D = MeshInstance3D.new()
	halo.name = "ElementalTipHalo"
	var pm_halo: PrismMesh = PrismMesh.new()
	pm_halo.size = Vector3(0.14, 0.24, 0.14) if es_flecha_o_virote else Vector3(0.22, 0.22, 0.22)
	var mat_halo: StandardMaterial3D = StandardMaterial3D.new()
	mat_halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_halo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_halo.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_halo.albedo_color = Color(color_elem.r, color_elem.g, color_elem.b, 0.78)
	pm_halo.material = mat_halo
	halo.mesh = pm_halo
	halo.position = pos_punta
	halo.rotation_degrees = Vector3(-90.0, 0.0, 0.0) if es_flecha_o_virote else Vector3.ZERO
	vfx_trail.add_child(halo)

	var particulas: CPUParticles3D = CPUParticles3D.new()
	particulas.name = "ElementalTrailParticles"
	particulas.amount = 8
	particulas.lifetime = 0.25
	particulas.local_coords = false
	particulas.gravity = grav_elem
	particulas.direction = Vector3(0.0, 0.0, 1.0)
	particulas.spread = 32.0
	particulas.initial_velocity_min = 0.4
	particulas.initial_velocity_max = 1.4
	particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particulas.emission_sphere_radius = 0.06 if es_flecha_o_virote else 0.10
	particulas.position = pos_punta

	var bm_part: BoxMesh = BoxMesh.new()
	bm_part.size = Vector3(0.045, 0.045, 0.045)
	var mat_part: StandardMaterial3D = StandardMaterial3D.new()
	mat_part.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_part.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_part.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_part.albedo_color = color_elem
	bm_part.material = mat_part
	particulas.mesh = bm_part
	particulas.emitting = true
	vfx_trail.add_child(particulas)
