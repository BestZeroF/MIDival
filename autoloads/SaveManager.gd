extends Node
## Gestor de persistencia portable en JSON para la partida activa y el historial del Museo.

const FILE_NAME: String = "midival_data.json"

var ultima_ruta_guardado_efectiva: String = ""

var _datos: Dictionary = {
	"partida_activa": null,
	"partidas_museo": [],
	"controles_usuario": {},
}


func _ready() -> void:
	cargar_datos()


func obtener_ruta_usuario_fallback() -> String:
	return "user://" + FILE_NAME


func resolver_ruta_guardado_para_directorio(dir_base: String, es_editor: bool) -> String:
	if not es_editor and not dir_base.is_empty() and DirAccess.dir_exists_absolute(dir_base):
		var ruta_portable: String = dir_base.path_join(FILE_NAME)
		if FileAccess.file_exists(ruta_portable):
			var archivo_existente: FileAccess = FileAccess.open(ruta_portable, FileAccess.READ_WRITE)
			if archivo_existente != null:
				archivo_existente.close()
				return ruta_portable
		else:
			var ruta_prueba: String = dir_base.path_join(".midival_perm_check.tmp")
			var archivo_prueba: FileAccess = FileAccess.open(ruta_prueba, FileAccess.WRITE)
			if archivo_prueba != null:
				archivo_prueba.close()
				DirAccess.remove_absolute(ruta_prueba)
				return ruta_portable

	return obtener_ruta_usuario_fallback()


func obtener_ruta_guardado() -> String:
	var dir_ejecutable: String = OS.get_executable_path().get_base_dir()
	return resolver_ruta_guardado_para_directorio(dir_ejecutable, OS.has_feature("editor"))


func _leer_texto_desde_ruta(ruta_origen: String) -> String:
	if ruta_origen.is_empty() or not FileAccess.file_exists(ruta_origen):
		return ""
	var lector: FileAccess = FileAccess.open(ruta_origen, FileAccess.READ)
	if lector == null:
		return ""
	var contenido: String = lector.get_as_text()
	lector.close()
	return contenido


func _escribir_texto_en_ruta(ruta_destino: String, contenido: String) -> bool:
	if ruta_destino.is_empty():
		return false
	var archivo: FileAccess = FileAccess.open(ruta_destino, FileAccess.WRITE)
	if archivo == null:
		return false
	archivo.store_string(contenido)
	archivo.flush()
	var error_escritura: Error = archivo.get_error()
	archivo.close()
	return error_escritura == OK


func cargar_datos() -> void:
	_datos = _crear_estructura_vacia()
	var ruta: String = obtener_ruta_guardado()
	var ruta_fallback: String = obtener_ruta_usuario_fallback()
	var ruta_leida: String = ruta
	var contenido: String = _leer_texto_desde_ruta(ruta)

	if contenido.strip_edges().is_empty() and ruta != ruta_fallback and FileAccess.file_exists(ruta_fallback):
		var contenido_fallback: String = _leer_texto_desde_ruta(ruta_fallback)
		if not contenido_fallback.strip_edges().is_empty():
			contenido = contenido_fallback
			ruta_leida = ruta_fallback

	ultima_ruta_guardado_efectiva = ruta_leida

	if contenido.strip_edges().is_empty():
		_asegurar_llaves_raiz()
		UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
		UIKit.aplicar_preferencias_visuales_guardadas(obtener_preferencias_visuales())
		return

	var parseado: Variant = JSON.parse_string(contenido)
	if not (parseado is Dictionary):
		push_warning("SaveManager: Formato JSON inválido en %s. Se restauró estructura base." % ruta_leida)
		_asegurar_llaves_raiz()
		UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
		UIKit.aplicar_preferencias_visuales_guardadas(obtener_preferencias_visuales())
		return

	var dict_leido: Dictionary = parseado
	var activa_raw: Variant = dict_leido.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		_datos["partida_activa"] = dict_activa.duplicate(true)
	else:
		_datos["partida_activa"] = null

	var museo_limpio: Array[Dictionary] = []
	var museo_raw: Variant = dict_leido.get("partidas_museo", [])
	if museo_raw is Array:
		var arreglo_museo: Array = museo_raw
		for entrada: Variant in arreglo_museo:
			if entrada is Dictionary:
				var dict_entrada: Dictionary = entrada
				museo_limpio.append(dict_entrada.duplicate(true))
	_datos["partidas_museo"] = museo_limpio

	var controles_raw: Variant = dict_leido.get("controles_usuario", {})
	if controles_raw is Dictionary:
		var dict_controles: Dictionary = controles_raw
		_datos["controles_usuario"] = dict_controles.duplicate(true)
	else:
		_datos["controles_usuario"] = {}

	var prefs_vis_raw: Variant = dict_leido.get("preferencias_visuales", null)
	if prefs_vis_raw is Dictionary:
		var dict_prefs_vis: Dictionary = prefs_vis_raw
		_datos["preferencias_visuales"] = dict_prefs_vis.duplicate(true)

	_asegurar_llaves_raiz()
	UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
	UIKit.aplicar_preferencias_visuales_guardadas(obtener_preferencias_visuales())


func guardar_datos() -> bool:
	_asegurar_llaves_raiz()
	var texto_json: String = JSON.stringify(_datos, "\t")
	var ruta: String = obtener_ruta_guardado()
	var ruta_fallback: String = obtener_ruta_usuario_fallback()

	if _escribir_texto_en_ruta(ruta, texto_json):
		ultima_ruta_guardado_efectiva = ruta
		return true

	if ruta != ruta_fallback and _escribir_texto_en_ruta(ruta_fallback, texto_json):
		ultima_ruta_guardado_efectiva = ruta_fallback
		return true

	push_error("SaveManager: No fue posible escribir el archivo de guardado en %s ni en %s." % [ruta, ruta_fallback])
	return false


func guardar_partida_activa(estado_partida: Dictionary) -> void:
	_asegurar_llaves_raiz()
	_datos["partida_activa"] = estado_partida.duplicate(true)
	guardar_datos()


func obtener_partida_activa() -> Variant:
	var activa_raw: Variant = _datos.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		return dict_activa.duplicate(true)
	return null


func hay_partida_activa() -> bool:
	var activa_raw: Variant = _datos.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		return not dict_activa.is_empty()
	return false


func limpiar_partida_activa() -> void:
	_asegurar_llaves_raiz()
	_datos["partida_activa"] = null
	guardar_datos()


func registrar_partida_museo(registro: Dictionary) -> void:
	_asegurar_llaves_raiz()
	var id_secuencial: String = _generar_siguiente_id_partida()
	registro["id_partida"] = id_secuencial

	var copia_registro: Dictionary = registro.duplicate(true)
	var lista_actual: Array[Dictionary] = obtener_partidas_museo(false)
	lista_actual.append(copia_registro)

	_datos["partidas_museo"] = lista_actual
	_datos["partida_activa"] = null
	guardar_datos()


func obtener_partidas_museo(ordenar_por_xp: bool = true) -> Array[Dictionary]:
	_asegurar_llaves_raiz()
	var resultado: Array[Dictionary] = []
	var museo_raw: Variant = _datos.get("partidas_museo", [])
	if museo_raw is Array:
		var arreglo_museo: Array = museo_raw
		for item: Variant in arreglo_museo:
			if item is Dictionary:
				var dict_item: Dictionary = item
				resultado.append(dict_item.duplicate(true))

	if ordenar_por_xp and resultado.size() > 1:
		resultado.sort_custom(_comparar_registros_por_xp)

	return resultado


func guardar_controles_usuario(mapa_controles: Dictionary) -> void:
	_asegurar_llaves_raiz()
	_datos["controles_usuario"] = mapa_controles.duplicate(true)
	guardar_datos()


func obtener_controles_usuario() -> Dictionary:
	_asegurar_llaves_raiz()
	var raw: Variant = _datos.get("controles_usuario", {})
	if raw is Dictionary:
		var dict_ctrl: Dictionary = raw
		return dict_ctrl.duplicate(true)
	return {}


func guardar_preferencias_visuales(prefs: Dictionary) -> void:
	_asegurar_llaves_raiz()
	_datos["preferencias_visuales"] = prefs.duplicate(true)
	guardar_datos()


func obtener_preferencias_visuales() -> Dictionary:
	_asegurar_llaves_raiz()
	var raw: Variant = _datos.get("preferencias_visuales", {})
	if raw is Dictionary:
		return (raw as Dictionary).duplicate(true)
	return {}


func _crear_estructura_vacia() -> Dictionary:
	var lista_vacia: Array[Dictionary] = []
	var controles_vacios: Dictionary = {}
	return {
		"partida_activa": null,
		"partidas_museo": lista_vacia,
		"controles_usuario": controles_vacios,
	}


func _asegurar_llaves_raiz() -> void:
	if not _datos.has("partida_activa"):
		_datos["partida_activa"] = null
	if not _datos.has("partidas_museo") or not (_datos["partidas_museo"] is Array):
		var lista_vacia: Array[Dictionary] = []
		_datos["partidas_museo"] = lista_vacia
	if not _datos.has("controles_usuario") or not (_datos["controles_usuario"] is Dictionary):
		var dict_vacio: Dictionary = {}
		_datos["controles_usuario"] = dict_vacio


func _generar_siguiente_id_partida() -> String:
	var lista_museo: Array[Dictionary] = obtener_partidas_museo(false)
	var maximo_indice: int = lista_museo.size()

	for entrada: Dictionary in lista_museo:
		var id_existente: String = str(entrada.get("id_partida", ""))
		if id_existente.begins_with("run_"):
			var sufijo: String = id_existente.trim_prefix("run_")
			if sufijo.is_valid_int():
				var valor_id: int = sufijo.to_int()
				if valor_id > maximo_indice:
					maximo_indice = valor_id

	return "run_%03d" % (maximo_indice + 1)


func _comparar_registros_por_xp(a: Dictionary, b: Dictionary) -> bool:
	var xp_a: int = _extraer_xp_total(a)
	var xp_b: int = _extraer_xp_total(b)
	if xp_a != xp_b:
		return xp_a > xp_b
	var ronda_a: int = int(a.get("ronda_alcanzada", 0))
	var ronda_b: int = int(b.get("ronda_alcanzada", 0))
	return ronda_a > ronda_b


func _extraer_xp_total(registro: Dictionary) -> int:
	var personaje_raw: Variant = registro.get("personaje", {})
	if personaje_raw is Dictionary:
		var dict_personaje: Dictionary = personaje_raw
		if dict_personaje.has("xp_total_acumulada"):
			return int(dict_personaje.get("xp_total_acumulada", 0))
		if dict_personaje.has("xp_total"):
			return int(dict_personaje.get("xp_total", 0))
	return int(registro.get("xp_total_acumulada", 0))
