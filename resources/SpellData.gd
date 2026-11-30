class_name SpellData
extends Resource
## Recurso de datos que define un hechizo temporal obtenible durante una incursión.

@export var id: String = ""
@export var nombre: String = ""
@export var costo_mana: float = 30.0
@export var cooldown: float = 15.0
@export var duracion: float = 0.0
@export var radio: float = 0.0
@export var valor_efecto: float = 0.0
@export var descripcion: String = ""
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	parametros_especiales = {}


func calcular_costo_mana_efectivo(descuento_pct: float = 0.0) -> float:
	var factor: float = clampf(1.0 - descuento_pct, 0.0, 1.0)
	return costo_mana * factor
