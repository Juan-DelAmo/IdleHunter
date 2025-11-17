# res://Scripts/InventoryScene.gd
extends Control

@onready var items_grid: GridContainer = $MarginContainer/VBoxContainer/LeftPanel/BoxBackground/ItemsGrid

@onready var item_name_label: Label = $MarginContainer/VBoxContainer/RightPanel/ItemNameLabel
@onready var item_icon: TextureRect = $MarginContainer/VBoxContainer/RightPanel/ItemIcon
@onready var item_description_label: Label = $MarginContainer/VBoxContainer/RightPanel/ItemDescriptionLabel
@onready var item_owned_label: Label = $MarginContainer/VBoxContainer/RightPanel/ItemOwnedLabel
@onready var item_value_label: Label = $MarginContainer/VBoxContainer/RightPanel/ItemValueLabel
@onready var sell_button: Button = $MarginContainer/VBoxContainer/RightPanel/SellButton
@onready var back_button: Button = $MarginContainer/VBoxContainer/RightPanel/BackButton
@onready var money_label: Label = $MarginContainer/VBoxContainer/RightPanel/MoneyLabel

@onready var sell_dialog: AcceptDialog = $SellDialog
@onready var sell_info_label: Label = $SellDialog/VBoxContainer/SellInfoLabel
@onready var sell_slider: HSlider = $SellDialog/VBoxContainer/SellSlider
@onready var one_button: Button = $SellDialog/VBoxContainer/HBoxContainer/OneButton
@onready var max_button: Button = $SellDialog/VBoxContainer/HBoxContainer/MaxButton
@onready var sell_spin: SpinBox = $SellDialog/VBoxContainer/HBoxContainer2/SellSpin

var selected_slot_index: int = -1
var player_data: PlayerData

func _ready() -> void:
	if GameState1.player_data != null:
		player_data = GameState1.player_data

	_build_grid()
	_clear_item_panel()
	_update_money_label()   # <- añade esto

	sell_button.disabled = true

	sell_button.pressed.connect(_on_sell_button_pressed)
	sell_dialog.confirmed.connect(_on_sell_confirmed)
	sell_slider.value_changed.connect(_on_slider_changed)
	sell_spin.value_changed.connect(_on_spin_changed)
	one_button.pressed.connect(_on_one_button_pressed)
	max_button.pressed.connect(_on_max_button_pressed)
	back_button.pressed.connect(_on_back_pressed)

func _get_inventory() -> Array[InventorySlot]:
	if GameState1.player_data == null:
		return []
	return GameState1.player_data.inventory


# -------- GRID DE ITEMS --------

func _build_grid() -> void:
	# Limpiar grid
	for c in items_grid.get_children():
		c.queue_free()

	var inventory := _get_inventory()
	print("Slots de inventario:", inventory.size())

	# Creamos un botón por slot
	for i in range(inventory.size()):
		var slot: InventorySlot = inventory[i]
		if slot == null or slot.item == null:
			continue

		print(" - Slot", i, "| item:", slot.item.display_name, "| qty:", slot.quantity, "| icon:", slot.item.icon)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(64, 64)
		btn.focus_mode = Control.FOCUS_NONE
		btn.name = "Slot_%d" % i

		# Mostrar icono
		if slot.item.icon != null:
			btn.icon = slot.item.icon
			btn.expand_icon = true

		# --------------------------
		# CANTIDAD COMO LABEL SUPERPUESTO
		# --------------------------
		var qty_label := Label.new()
		qty_label.text = str(slot.quantity)
		qty_label.add_theme_color_override("font_color", Color.WHITE)
		qty_label.add_theme_color_override("font_outline_color", Color.BLACK)
		qty_label.add_theme_constant_override("outline_size", 3)
		qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		qty_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		qty_label.anchor_right = 1.0
		qty_label.anchor_bottom = 1.0
		qty_label.offset_left = -8
		qty_label.offset_top = -8

		btn.add_child(qty_label)

		btn.pressed.connect(_on_item_button_pressed.bind(i))

		items_grid.add_child(btn)


func _on_item_button_pressed(index: int) -> void:
	selected_slot_index = index
	_update_item_panel(index)


# -------- PANEL DE INFORMACIÓN --------

func _clear_item_panel() -> void:
	item_name_label.text = "Selecciona un objeto"
	item_icon.texture = null
	item_description_label.text = ""
	item_owned_label.text = ""
	item_value_label.text = ""
	sell_button.disabled = true


func _update_item_panel(index: int) -> void:
	var inventory := _get_inventory()
	if index < 0 or index >= inventory.size():
		_clear_item_panel()
		return

	var slot: InventorySlot = inventory[index]
	if slot == null or slot.item == null:
		_clear_item_panel()
		return

	var item: ItemData = slot.item

	item_name_label.text = item.display_name
	item_icon.texture = item.icon
	item_description_label.text = item.description
	item_owned_label.text = "Tienes: %d" % slot.quantity
	item_value_label.text = "Valor de venta: %d z" % item.sell_value  # ajusta nombre de propiedad si hace falta

	sell_button.disabled = slot.quantity <= 0


# -------- VENDER ITEMS (DIALOGO) --------

func _on_sell_button_pressed() -> void:
	var inventory := _get_inventory()
	if selected_slot_index < 0 or selected_slot_index >= inventory.size():
		return

	var slot: InventorySlot = inventory[selected_slot_index]
	if slot == null or slot.item == null or slot.quantity <= 0:
		return

	var max_q: int = slot.quantity

	sell_slider.min_value = 1
	sell_slider.max_value = max_q
	sell_slider.step = 1
	sell_slider.value = max_q

	sell_spin.min_value = 1
	sell_spin.max_value = max_q
	sell_spin.step = 1
	sell_spin.value = max_q

	sell_info_label.text = "¿Cuántos '%s' quieres vender?" % slot.item.display_name

	sell_dialog.popup_centered()


func _on_slider_changed(value: float) -> void:
	if int(value) != int(sell_spin.value):
		sell_spin.value = int(value)


func _on_spin_changed(value: float) -> void:
	if int(value) != int(sell_slider.value):
		sell_slider.value = int(value)


func _on_one_button_pressed() -> void:
	sell_slider.value = 1  # esto actualiza también el SpinBox por los signals


func _on_max_button_pressed() -> void:
	sell_slider.value = sell_slider.max_value


func _on_sell_confirmed() -> void:
	var inventory := _get_inventory()
	if selected_slot_index < 0 or selected_slot_index >= inventory.size():
		return

	var slot: InventorySlot = inventory[selected_slot_index]
	if slot == null or slot.item == null:
		return

	var amount: int = int(sell_slider.value)
	if amount <= 0:
		return
	if amount > slot.quantity:
		amount = slot.quantity

	var item: ItemData = slot.item

	# 1) Quitar del inventario
	GameState1.player_data.remove_item(item, amount)

	# 2) Dar dinero
	var total_value: int = amount * item.sell_value
	GameState1.player_data.add_money(total_value)

	# 3) Refrescar UI
	_build_grid()
	_update_item_panel(selected_slot_index)
	_update_money_label()   # ← IMPORTANTE


func _update_money_label() -> void:
	if player_data == null:
		return
	money_label.text = "Dinero: %d" % player_data.money

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/VillageScene.tscn")
