class_name RunRecord
extends Resource
## Estructura tipada que encapsula el estado o registro histórico de una incursión para JSON y Museo.

@export var id_partida: String = ""
@export var resultado: String = "EN_CURSO"
@export var ronda_alcanzada: int = 1
@export var mapa: String = "Bosque"
@export var dificultad: String = "Facil"
@export var multiplicador_xp_dificultad: float = 1.0
@export var tiempo_partida_segundos: int = 0
@export var tiempo_formateado: String = "00:00"
@export var personaje: Dictionary = {}
@export var equipamiento: Dictionary = {}
@export var hechizos_obtenidos: Array[String] = []


func _init() -> void:
	personaje = {}
	equipamiento = {}
	hechizos_obtenidos = []


func to_dict() -> Dictionary:
	var lista_hechizos: Array[String] = []
	for hechizo_id: String in hechizos_obtenidos:
		lista_hechizos.append(hechizo_id)

	return {
		"id_partida": id_partida,
		"resultado": resultado,
		"ronda_alcanzada": ronda_alcanzada,
		"mapa": mapa,
		"dificultad": dificultad,
		"multiplicador_xp_dificultad": multiplicador_xp_dificultad,
		"tiempo_partida_segundos": tiempo_partida_segundos,
		"tiempo_formateado": tiempo_formateado,
		"personaje": personaje.duplicate(true),
		"equipamiento": equipamiento.duplicate(true),
		"hechizos_obtenidos": lista_hechizos,
	}


static func from_dict(data: Dictionary) -> RunRecord:
	var registro: RunRecord = RunRecord.new()
	registro.id_partida = str(data.get("id_partida", ""))
	registro.resultado = str(data.get("resultado", "EN_CURSO"))
	registro.ronda_alcanzada = maxi(1, int(data.get("ronda_alcanzada", 1)))
	registro.mapa = str(data.get("mapa", "Bosque"))
	registro.dificultad = str(data.get("dificultad", "Facil"))
	registro.multiplicador_xp_dificultad = float(data.get("multiplicador_xp_dificultad", 1.0))
	registro.tiempo_partida_segundos = maxi(0, int(data.get("tiempo_partida_segundos", 0)))
	registro.tiempo_formateado = str(data.get("tiempo_formateado", "00:00"))

	var personaje_raw: Variant = data.get("personaje", {})
	if personaje_raw is Dictionary:
		var dict_personaje: Dictionary = personaje_raw
		registro.personaje = dict_personaje.duplicate(true)

	var equipamiento_raw: Variant = data.get("equipamiento", {})
	if equipamiento_raw is Dictionary:
		var dict_equipamiento: Dictionary = equipamiento_raw
		registro.equipamiento = dict_equipamiento.duplicate(true)

	var hechizos_raw: Variant = data.get("hechizos_obtenidos", [])
	var lista_tipada: Array[String] = []
	if hechizos_raw is Array:
		var arreglo_hechizos: Array = hechizos_raw
		for item: Variant in arreglo_hechizos:
			lista_tipada.append(str(item))
	registro.hechizos_obtenidos = lista_tipada

	return registro
