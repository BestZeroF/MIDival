class_name SpellCaster
extends Node
## Componente gestor de cooldowns individuales y ejecución de los 9 hechizos temporales del GDD.

const RUTA_ESCENA_PROYECTIL: String = "res://scenes/weapons/WeaponProjectile.tscn"
const DESCUENTO_HECHICERO: float = 0.30
const DISTANCIA_OBJETIVO_METEORITOS: float = 14.0
const ALTURA_ORIGEN_METEORITOS: float = 14.0

var cooldowns_activos: Dictionary = {}
var _escena_proyectil: PackedScene = null


func _ready() -> void:
	if ResourceLoader.exists(RUTA_ESCENA_PROYECTIL):
		var recurso: Resource = ResourceLoader.load(RUTA_ESCENA_PROYECTIL)
		if recurso is PackedScene:
			_escena_proyectil = recurso


func _process(delta: float) -> void:
	if cooldowns_activos.is_empty():
		return

	var claves: Array = cooldowns_activos.keys()
	for clave_var: Variant in claves:
		var clave: String = str(clave_var)
		var restante: float = float(cooldowns_activos.get(clave, 0.0)) - delta
		if restante <= 0.0:
			cooldowns_activos.erase(clave)
		else:
			cooldowns_activos[clave] = restante


func obtener_cooldown_restante(id_hechizo: String) -> float:
	return maxf(0.0, float(cooldowns_activos.get(id_hechizo, 0.0)))


func intentar_lanzar_hechizo(lanzador: CharacterBody3D, indice_seleccionado: int) -> bool:
	if lanzador == null or not is_instance_valid(lanzador):
		return false

	var clase_lanzador: String = str(lanzador.get("clase_actual"))
	if clase_lanzador == "Barbaro":
		return false

	var tipo_recurso: String = str(lanzador.get("tipo_recurso_especial"))
	if tipo_recurso != "Mana":
		return false

	var total_hechizos: int = GameManager.hechizos_obtenidos.size()
	if total_hechizos <= 0:
		return false

	var idx: int = clampi(indice_seleccionado, 0, total_hechizos - 1)
	var id_hechizo: String = GameManager.hechizos_obtenidos[idx]
	if obtener_cooldown_restante(id_hechizo) > 0.0:
		return false

	var datos_hechizo: SpellData = CombatDatabase.obtener_hechizo(id_hechizo)
	if datos_hechizo.id.is_empty():
		return false

	var descuento: float = DESCUENTO_HECHICERO if clase_lanzador == "Hechicero" else float(lanzador.get("descuento_mana_hechizos"))
	var costo_efectivo: float = datos_hechizo.calcular_costo_mana_efectivo(descuento)
	var mana_disponible: float = float(lanzador.get("recurso_especial_actual"))
	var ignorar_gasto_debug: bool = GameManager.debe_ignorar_gasto_recursos_debug()
	if not ignorar_gasto_debug and mana_disponible < costo_efectivo:
		return false

	if not ignorar_gasto_debug and lanzador.has_method("modificar_recurso_especial"):
		lanzador.call("modificar_recurso_especial", -costo_efectivo)

	cooldowns_activos[id_hechizo] = datos_hechizo.cooldown
	_ejecutar_efecto_hechizo(lanzador, datos_hechizo)
	SignalBus.hechizo_lanzado.emit(datos_hechizo, datos_hechizo.cooldown)
	return true


func _ejecutar_efecto_hechizo(lanzador: CharacterBody3D, hechizo: SpellData) -> void:
	var mult_buff_dano: float = 1.40 if float(lanzador.get("tiempo_buff_boost_dano")) > 0.0 else 1.0

	match hechizo.id:
		"curacion":
			var vida_max_jugador: float = float(lanzador.get("salud_max"))
			if lanzador.has_method("modificar_salud"):
				lanzador.call("modificar_salud", vida_max_jugador * 0.35)
			AudioManager.reproducir_sfx("spell_cast_buff")
		"velocidad_interminable":
			if lanzador.has_method("activar_buff_hechizo"):
				lanzador.call("activar_buff_hechizo", "velocidad_interminable", 8.0)
			AudioManager.reproducir_sfx("spell_cast_buff")
		"boost_dano":
			if lanzador.has_method("activar_buff_hechizo"):
				lanzador.call("activar_buff_hechizo", "boost_dano", 8.0)
			AudioManager.reproducir_sfx("spell_cast_buff")
		"congelar_enemigos":
			_aplicar_congelacion_area(lanzador.global_position, 8.0, 4.0)
			AudioManager.reproducir_sfx("spell_freeze")
		"invisibilidad":
			if lanzador.has_method("activar_buff_hechizo"):
				lanzador.call("activar_buff_hechizo", "invisibilidad", 5.0)
			_notificar_invisibilidad_a_enemigos()
			AudioManager.reproducir_sfx("spell_cast_buff")
		"efecto_aleatorio":
			_aplicar_efecto_aleatorio_area(lanzador, 6.0, 20.0 * mult_buff_dano)
			AudioManager.reproducir_sfx("spell_cast_buff")
		"debilitar_enemigos":
			_aplicar_debilitar_area(lanzador.global_position, 8.0, 0.30, 8.0)
			AudioManager.reproducir_sfx("spell_cast_buff")
		"lluvia_meteoritos":
			_invocar_lluvia_meteoritos(lanzador, 5, 60.0 * mult_buff_dano)
			AudioManager.reproducir_sfx("spell_meteor_fall")
		"caida_rayos":
			_ejecutar_caida_rayos(lanzador, 3, 80.0 * mult_buff_dano, 1.5)
			AudioManager.reproducir_sfx("spell_lightning")


func _aplicar_congelacion_area(centro: Vector3, radio: float, duracion_stun: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var radio_sq: float = radio * radio
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or ElementalProcessor._objetivo_esta_muerto(nodo):
			continue
		var enemigo_3d: Node3D = nodo
		if enemigo_3d.global_position.distance_squared_to(centro) <= radio_sq:
			if enemigo_3d.has_method("aplicar_stun"):
				enemigo_3d.call("aplicar_stun", duracion_stun)
			if enemigo_3d.has_method("aplicar_congelacion"):
				enemigo_3d.call("aplicar_congelacion", duracion_stun)


func _notificar_invisibilidad_a_enemigos() -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if is_instance_valid(nodo) and nodo.has_method("perder_rastro_jugador"):
			nodo.call("perder_rastro_jugador")


func _aplicar_efecto_aleatorio_area(lanzador: CharacterBody3D, radio: float, dano_referencia: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var posibles: Array[String] = ["veneno", "fuego", "electricidad", "sangrado"]
	var elegido: String = posibles[randi() % posibles.size()]
	var dict_efecto: Dictionary = {
		"fuego": 1 if elegido == "fuego" else 0,
		"sangrado": 1 if elegido == "sangrado" else 0,
		"veneno": 1 if elegido == "veneno" else 0,
		"electricidad": 1 if elegido == "electricidad" else 0,
	}

	var radio_sq: float = radio * radio
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or ElementalProcessor._objetivo_esta_muerto(nodo):
			continue
		var enemigo_3d: Node3D = nodo
		if enemigo_3d.global_position.distance_squared_to(lanzador.global_position) <= radio_sq:
			ElementalProcessor.aplicar_diccionario_elemental(enemigo_3d, dict_efecto, dano_referencia, arbol, lanzador)
			if elegido == "sangrado":
				# Garantiza activación inmediata de los 3 impactos de sangrado en área
				ElementalProcessor.aplicar_diccionario_elemental(enemigo_3d, dict_efecto, 0.0, arbol, lanzador)
				ElementalProcessor.aplicar_diccionario_elemental(enemigo_3d, dict_efecto, 0.0, arbol, lanzador)


func _aplicar_debilitar_area(centro: Vector3, radio: float, reduccion_pct: float, duracion: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return
	var radio_sq: float = radio * radio
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not (nodo is Node3D) or not is_instance_valid(nodo) or ElementalProcessor._objetivo_esta_muerto(nodo):
			continue
		var enemigo_3d: Node3D = nodo
		if enemigo_3d.global_position.distance_squared_to(centro) <= radio_sq:
			if enemigo_3d.has_method("aplicar_debuff_defensa"):
				enemigo_3d.call("aplicar_debuff_defensa", reduccion_pct, duracion)
			if enemigo_3d.has_method("aplicar_debuff_dano"):
				enemigo_3d.call("aplicar_debuff_dano", reduccion_pct, duracion)
			if enemigo_3d.has_method("aplicar_debilitar"):
				enemigo_3d.call("aplicar_debilitar", reduccion_pct, duracion)


func _invocar_lluvia_meteoritos(lanzador: CharacterBody3D, cantidad: int, dano_meteorito: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null or _escena_proyectil == null:
		return

	var punto_objetivo: Vector3 = lanzador.global_position + (-lanzador.global_transform.basis.z * DISTANCIA_OBJETIVO_METEORITOS)
	if lanzador.has_method("obtener_punto_apuntado_mundo"):
		var resultado_punto: Variant = lanzador.call("obtener_punto_apuntado_mundo", 24.0)
		if resultado_punto is Vector3:
			punto_objetivo = resultado_punto

	var escena_raiz: Node = arbol.current_scene if arbol.current_scene != null else arbol.root

	for i: int in range(cantidad):
		var angulo: float = (TAU / float(maxi(1, cantidad))) * float(i)
		var radio_dispersion: float = 0.0 if i == 0 else randf_range(1.6, 3.6)
		var desplazamiento_xz: Vector3 = Vector3(cos(angulo) * radio_dispersion, 0.0, sin(angulo) * radio_dispersion)
		var destino_impacto: Vector3 = punto_objetivo + desplazamiento_xz
		var origen_cielo: Vector3 = destino_impacto + Vector3(randf_range(-1.5, 1.5), ALTURA_ORIGEN_METEORITOS + float(i) * 1.8, randf_range(-1.5, 1.5))
		var dir_caida: Vector3 = (destino_impacto - origen_cielo).normalized()

		var instancia: Node = _escena_proyectil.instantiate()
		if instancia is WeaponProjectile:
			var meteorito: WeaponProjectile = instancia
			escena_raiz.add_child(meteorito)
			meteorito.configurar_proyectil(
				WeaponProjectile.ModoProyectil.METEORITO,
				origen_cielo,
				dir_caida,
				dano_meteorito,
				lanzador,
				null,
				3.5
			)


func _ejecutar_caida_rayos(lanzador: CharacterBody3D, max_objetivos: int, dano_electrico: float, duracion_stun: float) -> void:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return

	var candidatos: Array[Dictionary] = []
	var enemigos: Array[Node] = arbol.get_nodes_in_group(SignalBus.GRUPO_ENEMIES)
	for nodo: Node in enemigos:
		if not is_instance_valid(nodo) or ElementalProcessor._objetivo_esta_muerto(nodo):
			continue
		var vida_actual: float = ElementalProcessor.obtener_vida_actual_enemigo(nodo)
		if vida_actual > 0.0:
			candidatos.append({
				"nodo": nodo,
				"vida": vida_actual,
			})

	candidatos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("vida", 0.0)) > float(b.get("vida", 0.0))
	)

	var total_golpeados: int = mini(max_objetivos, candidatos.size())
	for i: int in range(total_golpeados):
		var fila: Dictionary = candidatos[i]
		var objetivo_raw: Variant = fila.get("nodo", null)
		if objetivo_raw is Node:
			var objetivo: Node = objetivo_raw
			ElementalProcessor.infligir_dano_contrato(objetivo, dano_electrico, "rayo", lanzador)
			if is_instance_valid(objetivo) and not ElementalProcessor._objetivo_esta_muerto(objetivo):
				if objetivo.has_method("aplicar_stun"):
					objetivo.call("aplicar_stun", duracion_stun)
