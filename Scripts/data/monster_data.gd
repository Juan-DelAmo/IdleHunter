# res://scripts/MonsterData.gd
extends Resource
class_name MonsterData

enum Element {
	NONE,
	EARTH,
	WATER,
	ICE,
	FIRE,
	THUNDER,
	DRAGON,
	POSION,
	BLAST,
	AIR
}

@export var id: StringName
@export var display_name: String
@export var description: String = ""

@export var base_hp: int = 100
@export var base_attack: int = 10
@export var attack_interval: float = 2.5
@export var base_defense: int = 5

@export var element: Element = Element.NONE
@export var element_weaknesses: Array[Element] = []   # Ej: [Element.WATER, Element.ICE]

@export var parts: Array[MonsterPartData] = []

@export var drop_table: Array[MonsterDropData] = []

# ---------- HELPERS  ----------

func get_part_by_id(part_id: StringName) -> MonsterPartData:
	for p in parts:
		if p.id == part_id:
			return p
	return null


func get_random_part() -> MonsterPartData:
	if parts.is_empty():
		return null
	return parts[randi() % parts.size()]


func get_weak_parts() -> Array[MonsterPartData]:
	var out: Array[MonsterPartData] = []
	for p in parts:
		if p.is_weak_spot:
			out.append(p)
	return out
