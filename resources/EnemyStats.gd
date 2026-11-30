class_name EnemyStats
extends Resource
## Recurso de datos con las estadísticas base y propiedades tácticas de cada criatura del Bestiario.

@export var id: String = ""
@export var nombre: String = ""
@export_enum("Bosque", "Montanas", "Volcan") var bioma: String = "Bosque"
@export_range(1, 4) var categoria: int = 1
@export var vida_base: float = 30.0
@export var dano_base: float = 18.0
@export var velocidad_movimiento: float = 4.0
@export var xp_base: int = 25
@export var resistencia_parry: float = 0.0
@export var costo_agarre_energia: float = 15.0
@export var inmune_agarre: bool = false
@export var ataque_es_pesado: bool = false
@export var rol: String = "melee"
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	parametros_especiales = {}
