class_name SorcererController
extends PlayerBase
## Subclase Hechicero: combate mágico puro sin parry/bloqueo, bastón, varita con 5to impacto potenciado, libro mágico y piroquinesis.

const DANO_PESADO_BASTON_VARITA: float = 55.0
const COSTO_MANA_PESADO_BASTON_VARITA: float = 20.0
const RADIO_PESADO_BASTON_VARITA: float = 3.5

const IMPACTOS_REQUERIDOS_VARITA: int = 5
const DANO_ESPECIAL_VARITA: float = 40.0

const DANO_LIBRO_MAGICO: float = 85.0
const COSTO_MANA_LIBRO_MAGICO: float = 25.0
const RADIO_LIBRO_MAGICO: float = 5.0

const PIROQUINESIS_DPS: float = 18.0
const PIROQUINESIS_MANA_POR_SEG: float = 12.0
const PIROQUINESIS_ALCANCE_M: float = 5.0
const PIROQUINESIS_COS_ANGULO: float = 0.78
const INTERVALO_TICK_PIROQUINESIS: float = 0.25

var impactos_varita: int = 0
var canalizando_piroquinesis: bool = false
var _acumulador_tick_piro: float = 0.0
var _malla_cono_piro: MeshInstance3D = null


func _ready() -> void:
	if not GameManager.partida_en_curso and GameManager.clase_actual != "Hechicero":
		GameManager.clase_actual = "Hechicero"
		GameManager._inicializar_valores_por_defecto("Hechicero")
	super._ready()
	_crear_vfx_cono_piroquinesis()


func _al_cambiar_arma_activa() -> void:
	super._al_cambiar_arma_activa()
	_detener_piroquinesis()


func _procesar_combate_primario(delta: float = 0.016) -> void:
	if arma_activa != null and arma_activa.id == "manos_piroquinesis":
		# La canalización continua se procesa unificada en _procesar_habilidad_clase
		return
	super._procesar_combate_primario(delta)


func _ejecutar_ataque_primario() -> void:
	if arma_activa == null or cooldown_ataque_restante > 0.0:
		return

	match arma_activa.id:
		"baston_magico":
			_disparar_magia_ligera(20.0, 5.0, false)
		"varita":
			_disparar_magia_ligera(12.0, 3.0, true)
		"libro_magico":
			_disparar_magia_pesada_area(DANO_LIBRO_MAGICO, COSTO_MANA_LIBRO_MAGICO, RADIO_LIBRO_MAGICO)
		"manos_piroquinesis":
			pass
		_:
			_disparar_magia_ligera(arma_activa.dano_base, arma_activa.costo_recurso, false)


@warning_ignore("unused_parameter")
func _ejecutar_accion_secundaria_clase(delta: float) -> void:
	if arma_activa == null:
		return
	if arma_activa.id == "manos_piroquinesis":
		return
	if cooldown_ataque_restante > 0.0:
		return

	match arma_activa.id:
		"libro_magico":
			_disparar_magia_pesada_area(DANO_LIBRO_MAGICO, COSTO_MANA_LIBRO_MAGICO, RADIO_LIBRO_MAGICO)
		_:
			# Bastón mágico y Varita comparten ataque pesado en área de 55 dmg / 20 Maná en clic derecho
			_disparar_magia_pesada_area(DANO_PESADO_BASTON_VARITA, COSTO_MANA_PESADO_BASTON_VARITA, RADIO_PESADO_BASTON_VARITA)


func _procesar_habilidad_clase(delta: float) -> void:
	if arma_activa == null or arma_activa.id != "manos_piroquinesis":
		_detener_piroquinesis()
		return

	var quiere_canalizar: bool = Input.is_action_pressed("attack_primary") or Input.is_action_pressed("action_secondary")
	if not quiere_canalizar or esta_muerto:
		_detener_piroquinesis()
		return

	var costo_frame: float = PIROQUINESIS_MANA_POR_SEG * delta
	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()
	if not ignorar_gasto_debug and recurso_especial_actual < costo_frame:
		_detener_piroquinesis()
		return

	cancelar_invisibilidad()
	canalizando_piroquinesis = true
	if _malla_cono_piro != null:
		_malla_cono_piro.visible = true

	if not ignorar_gasto_debug:
		modificar_recurso_especial(-costo_frame)
	_acumulador_tick_piro += delta

	if _acumulador_tick_piro >= INTERVALO_TICK_PIROQUINESIS:
		var dt_tick: float = _acumulador_tick_piro
		_acumulador_tick_piro = 0.0
		_aplicar_pulso_piroquinesis(dt_tick)


func _disparar_magia_ligera(dano_base_hechizo: float, costo_mana: float, es_varita: bool) -> void:
	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()
	if not ignorar_gasto_debug and recurso_especial_actual < costo_mana:
		return

	cancelar_invisibilidad()
	reproducir_animacion_arma("cast", 0.22)
	AudioManager.reproducir_sfx("sorcerer_wand_shoot" if es_varita else "sorcerer_staff_light")
	if not ignorar_gasto_debug:
		modificar_recurso_especial(-costo_mana)

	var cadencia: float = maxf(0.1, arma_activa.obtener_velocidad_actual())
	cooldown_ataque_restante = 1.0 / cadencia

	var mult_arma: float = 1.0 + float(arma_activa.bonus_dano_pct) / 100.0
	var dano_total: float = dano_base_hechizo * mult_arma * obtener_multiplicador_dano_global()

	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(45.0) - origen).normalized()
	var proyectil: WeaponProjectile = instanciar_proyectil(
		WeaponProjectile.ModoProyectil.MAGIA_LIGERA,
		origen,
		direccion,
		dano_total,
		arma_activa,
		0.0
	)
	if es_varita and proyectil != null:
		proyectil.impacto_enemigo_confirmado.connect(_on_impacto_varita_confirmado)


func _on_impacto_varita_confirmado(_objetivo: Node, _modo_proyectil: int) -> void:
	if usando_arma_principal and tipo_recurso_especial == "Mana":
		modificar_recurso_especial(MANA_POR_GOLPE_BASICO)

	impactos_varita += 1
	if impactos_varita >= IMPACTOS_REQUERIDOS_VARITA:
		impactos_varita = 0
		_disparar_proyectil_potenciado_varita()


func _disparar_proyectil_potenciado_varita() -> void:
	AudioManager.reproducir_sfx("sorcerer_wand_empowered")
	var bonus_pct: int = arma_activa.bonus_dano_pct if arma_activa != null else 0
	var mult_arma: float = 1.0 + float(bonus_pct) / 100.0
	var dano_potenciado: float = DANO_ESPECIAL_VARITA * mult_arma * obtener_multiplicador_dano_global()

	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(45.0) - origen).normalized()
	instanciar_proyectil(
		WeaponProjectile.ModoProyectil.MAGIA_POTENCIADA,
		origen,
		direccion,
		dano_potenciado,
		arma_activa,
		0.0
	)


func _disparar_magia_pesada_area(dano_base_area: float, costo_mana: float, radio: float) -> void:
	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()
	if not ignorar_gasto_debug and recurso_especial_actual < costo_mana:
		return

	cancelar_invisibilidad()
	reproducir_animacion_arma("cast", 0.22)
	var sfx_pesado_magia: String = "sorcerer_book_heavy" if (arma_activa != null and arma_activa.id == "libro_magico") else "sorcerer_staff_heavy"
	AudioManager.reproducir_sfx(sfx_pesado_magia)
	if not ignorar_gasto_debug:
		modificar_recurso_especial(-costo_mana)

	var vel_base: float = arma_activa.obtener_velocidad_actual() if arma_activa != null else 0.8
	if arma_activa != null and arma_activa.id != "libro_magico":
		vel_base = minf(vel_base, 1.0)
	cooldown_ataque_restante = 1.0 / maxf(0.2, vel_base)

	var bonus_pct: int = arma_activa.bonus_dano_pct if arma_activa != null else 0
	var mult_arma: float = 1.0 + float(bonus_pct) / 100.0
	var dano_total: float = dano_base_area * mult_arma * obtener_multiplicador_dano_global()

	var origen: Vector3 = obtener_origen_disparo()
	var direccion: Vector3 = (obtener_punto_apuntado_mundo(35.0) - origen).normalized()
	instanciar_proyectil(
		WeaponProjectile.ModoProyectil.MAGIA_PESADA_AREA,
		origen,
		direccion,
		dano_total,
		arma_activa,
		radio
	)


func _aplicar_pulso_piroquinesis(dt_tick: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	AudioManager.reproducir_sfx("sorcerer_pyro_flame", 0.0, 0.22)
	var bonus_pct: int = arma_activa.bonus_dano_pct if arma_activa != null else 0
	var mult_arma: float = 1.0 + float(bonus_pct) / 100.0
	var dano_tick: float = PIROQUINESIS_DPS * dt_tick * mult_arma * obtener_multiplicador_dano_global()

	var efectos_combinados: Dictionary = _construir_efectos_piroquinesis()
	var origen_cono: Vector3 = obtener_origen_disparo()
	var dir_cono: Vector3 = obtener_direccion_apuntado_camara()
	var alcance_sq: float = PIROQUINESIS_ALCANCE_M * PIROQUINESIS_ALCANCE_M

	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or ElementalProcessor._objetivo_esta_muerto(nodo):
			continue
		var enemigo_3d: Node3D = nodo
		var hacia_enemigo: Vector3 = enemigo_3d.global_position + Vector3(0.0, 0.8, 0.0) - origen_cono
		var dist_sq: float = hacia_enemigo.length_squared()
		if dist_sq > alcance_sq:
			continue
		if dist_sq > 0.05:
			var coseno: float = dir_cono.dot(hacia_enemigo.normalized())
			if coseno < PIROQUINESIS_COS_ANGULO:
				continue

		ElementalProcessor.infligir_dano_contrato(enemigo_3d, dano_tick, "piroquinesis", self)
		if is_instance_valid(enemigo_3d) and not ElementalProcessor._objetivo_esta_muerto(enemigo_3d):
			ElementalProcessor.aplicar_diccionario_elemental(enemigo_3d, efectos_combinados, dano_tick, arbol, self)


func _construir_efectos_piroquinesis() -> Dictionary:
	var resultado: Dictionary = {
		"fuego": 1,
		"sangrado": 0,
		"veneno": 0,
		"electricidad": 0,
	}
	var fuente_arma: WeaponData = arma_activa if arma_activa != null else GameManager.arma_principal_equipada
	if fuente_arma != null:
		resultado["fuego"] = maxi(1, int(fuente_arma.efectos_elementales.get("fuego", 0)))
		resultado["sangrado"] = int(fuente_arma.efectos_elementales.get("sangrado", 0))
		resultado["veneno"] = int(fuente_arma.efectos_elementales.get("veneno", 0))
		resultado["electricidad"] = int(fuente_arma.efectos_elementales.get("electricidad", 0))
	return resultado


func _detener_piroquinesis() -> void:
	canalizando_piroquinesis = false
	_acumulador_tick_piro = 0.0
	if _malla_cono_piro != null:
		_malla_cono_piro.visible = false


func _crear_vfx_cono_piroquinesis() -> void:
	if pivote_cabeza == null:
		return
	_malla_cono_piro = MeshInstance3D.new()
	_malla_cono_piro.name = "PyroFlameConeVFX"
	var cilindro: CylinderMesh = CylinderMesh.new()
	cilindro.top_radius = 0.12
	cilindro.bottom_radius = 1.15
	cilindro.height = 4.6
	cilindro.radial_segments = 8
	cilindro.rings = 1

	var mat_fuego: StandardMaterial3D = StandardMaterial3D.new()
	mat_fuego.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_fuego.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_fuego.albedo_color = Color(1.0, 0.42, 0.08, 0.36)
	mat_fuego.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	cilindro.material = mat_fuego

	_malla_cono_piro.mesh = cilindro
	_malla_cono_piro.rotation.x = deg_to_rad(90.0)
	_malla_cono_piro.position = Vector3(0.15, -0.15, -2.5)
	_malla_cono_piro.visible = false
	pivote_cabeza.add_child(_malla_cono_piro)
