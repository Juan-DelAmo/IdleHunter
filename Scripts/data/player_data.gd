extends Resource
class_name PlayerData

@export var name: String = "Cazador"

@export var max_hp: int = 100
@export var base_attack: int = 10
@export var base_defense: int = 5

# Esquiva base (0.0 = 0%, 0.25 = 25%, etc.)
@export_range(0.0, 0.9, 0.01)
var base_dodge: float = 0.05

@export var hunter_rank: int = 1

# Equipo
@export var equipped_weapon: WeaponData

# Bonos de armadura (muy simplificados por ahora)
@export var armor_attack_speed_mult: float = 1.0
@export var armor_dodge_bonus: float = 0.0
@export var armor_defense_bonus: int = 0

# Conocimiento por monstruo: { "ranamagon": 3, "otro_monstruo": 1 }
@export var knowledge_per_monster: Dictionary = {}

# Formato: [ InventorySlot, InventorySlot, ... ]
@export var inventory: Array[InventorySlot] = []

@export var money: int = 0


func add_money(amount: int) -> void:
	money = max(money + amount, 0)


func add_item(item: ItemData, amount: int = 1) -> void:
	if amount <= 0 or item == null:
		return

	# Buscamos si ya hay un slot con este item
	for slot: InventorySlot in inventory:
		if slot != null and slot.item == item:
			slot.quantity += amount
			return

	# Si no existe, creamos un nuevo slot
	var new_slot := InventorySlot.new()
	new_slot.item = item
	new_slot.quantity = amount
	inventory.append(new_slot)


func remove_item(item: ItemData, amount: int = 1) -> void:
	if amount <= 0 or item == null:
		return

	var remaining := amount

	# Recorremos de atrás hacia delante por si hay que borrar slots
	for i in range(inventory.size() - 1, -1, -1):
		var slot: InventorySlot = inventory[i]
		if slot == null or slot.item != item:
			continue
		var to_remove: int = min(slot.quantity, remaining)
		slot.quantity -= to_remove
		remaining -= to_remove

		if slot.quantity <= 0:
			inventory.remove_at(i)

		if remaining <= 0:
			break
