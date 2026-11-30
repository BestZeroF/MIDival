class_name WeaponData
extends Resource
## Recurso de datos que define las estadísticas base, mejoras y efectos elementales de un arma.

@export var id: String = ""
@export var nombre: String = ""
@export_enum("Caballero", "Barbaro", "Hechicero") var clase_permitida: String = "Caballero"
@export_enum("Principal", "Secundaria", "Especial") var slot: String = "Principal"
@export var dano_base: float = 20.0
@export var velocidad_ataque: float = 1.0
@export var costo_recurso: float = 0.0
@export_enum("Ninguno", "Energia", "Mana", "PesoEnemigo") var tipo_recurso: String = "Energia"
@export var usa_escudo: bool = false
@export var mitigacion_bloqueo: float = 0.0
@export var enfriamiento_rotura_escudo: float = 4.0
@export var nivel: int = 1
@export var bonus_dano_pct: int = 0
@export var bonus_velocidad_pct: int = 0
@export var efectos_elementales: Dictionary = {
	"fuego": 0,
	"sangrado": 0,
	"veneno": 0,
	"electricidad": 0,
}
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	efectos_elementales = {
		"fuego": 0,
		"sangrado": 0,
		"veneno": 0,
		"electricidad": 0,
	}
	parametros_especiales = {}


func obtener_dano_actual() -> float:
	return dano_base * (1.0 + float(bonus_dano_pct) / 100.0)


func obtener_velocidad_actual() -> float:
	return velocidad_ataque * (1.0 + float(bonus_velocidad_pct) / 100.0)


func to_dict() -> Dictionary:
	return {
		"nombre": nombre,
		"nivel": nivel,
		"bonus_dano_pct": bonus_dano_pct,
		"bonus_velocidad_pct": bonus_velocidad_pct,
		"efectos_elementales": {
			"fuego": int(efectos_elementales.get("fuego", 0)),
			"sangrado": int(efectos_elementales.get("sangrado", 0)),
			"veneno": int(efectos_elementales.get("veneno", 0)),
			"electricidad": int(efectos_elementales.get("electricidad", 0)),
		},
	}


static func from_dict(data: Dictionary) -> WeaponData:
	var arma: WeaponData = WeaponData.new()
	arma.id = str(data.get("id", ""))
	arma.nombre = str(data.get("nombre", ""))
	arma.nivel = maxi(1, int(data.get("nivel", 1)))
	arma.bonus_dano_pct = int(data.get("bonus_dano_pct", 0))
	arma.bonus_velocidad_pct = int(data.get("bonus_velocidad_pct", 0))

	var efectos_raw: Variant = data.get("efectos_elementales", {})
	if efectos_raw is Dictionary:
		var dict_efectos: Dictionary = efectos_raw
		arma.efectos_elementales = {
			"fuego": int(dict_efectos.get("fuego", 0)),
			"sangrado": int(dict_efectos.get("sangrado", 0)),
			"veneno": int(dict_efectos.get("veneno", 0)),
			"electricidad": int(dict_efectos.get("electricidad", 0)),
		}
	return arma
