extends Resource
class_name WeaponData

@export var name: String = "Arma sin nombre"

# Tipo de daño físico
@export_enum("cut", "blunt", "arrow", "shot")
var damage_type: String = "cut"

@export var base_attack: int = 10

# Tiempo entre ataques del jugador con esta arma (en segundos)
@export var attack_interval: float = 2.0

# Elemento del arma
@export_enum("none", "fire", "water", "ice", "earth", "thunder", "dragon", "poison", "air")
var element: String = "none"

@export var element_power: int = 0

func is_ranged() -> bool:
	return damage_type == "arrow" or damage_type == "shot"
