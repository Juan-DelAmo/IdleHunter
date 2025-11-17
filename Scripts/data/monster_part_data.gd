# res://scripts/MonsterPartData.gd
extends Resource
class_name MonsterPartData

@export var id: StringName           # "head", "front_legs", etc (para lógica interna)
@export var display_name: String     # "Cabeza", "Patas delanteras", etc.

@export var is_weak_spot: bool = false    # ¿Es una parte claramente débil?
@export var hp_ratio: float = 1.0         # Proporción de la vida total (por si quieres romper partes)
@export var base_hit_chance: float = 0.25 # Probabilidad base de impactar esta parte

# Aquí viene el diccionario importante:
@export var damage_multipliers: Dictionary = {
	"cut": 1.0,
	"blunt": 1.0,
	"arrow": 1.0,
	"shot": 1.0,
}
