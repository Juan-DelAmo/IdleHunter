# res://Scripts/ItemData.gd
extends Resource
class_name ItemData

enum ItemType {
	MATERIAL,
	CONSUMABLE,
	KEY_ITEM,   # tickets, informes, etc.
	OTHER       # por si quieres meter cosas raras luego
}

@export var id: StringName
@export var display_name: String
@export var description: String = ""

@export var item_type: ItemType = ItemType.MATERIAL

# Valor económico (para vender/comprar más adelante)
@export var buy_value: int = 0
@export var sell_value: int = 0

# icono para la UI
@export var icon: Texture2D

# --- Campos específicos de consumibles ---

# Curación en vida directa
@export var heal_amount: int = 0

# Bonus temporales sencillos (idea inicial)
@export var buff_attack_bonus: int = 0
@export var buff_defense_bonus: int = 0
@export var buff_dodge_bonus: float = 0.0
@export var buff_duration: float = 0.0  # en segundos
