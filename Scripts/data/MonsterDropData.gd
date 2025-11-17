# res://scripts/MonsterDropData.gd
extends Resource
class_name MonsterDropData

@export var item: ItemData

# Peso para sorteo (como probabilidad relativa).
# 1.0 = normal, 5.0 = muy frecuente, 0.5 = raro, etc.
@export var weight: float = 1.0

# Cantidad mínima y máxima por “roll”
@export var min_quantity: int = 1
@export var max_quantity: int = 1
