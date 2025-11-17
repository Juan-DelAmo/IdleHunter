# res://Scripts/HuntResultsScene.gd
extends Control

@onready var money_label: Label = $MarginContainer/VBoxContainer/MoneyLabel
@onready var loot_list: VBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/LootList
@onready var back_button: Button = $MarginContainer/VBoxContainer/BackButton

func _ready() -> void:
	# Debug para comprobar que llega la info:
	print(">>> HuntResultsScene: last_run_money =", GameState1.last_run_money)
	print(">>> HuntResultsScene: last_run_loot =", GameState1.last_run_loot)

	# Dinero total
	money_label.text = "Dinero obtenido: %d" % GameState1.last_run_money

	# Limpiar lista por si acaso
	for c in loot_list.get_children():
		c.queue_free()

	# Mostrar loot de la run
	for item in GameState1.last_run_loot.keys():
		var qty: int = int(GameState1.last_run_loot[item])
		if item == null:
			continue

		var line := Label.new()
		line.text = "%s x%d" % [item.display_name, qty]
		loot_list.add_child(line)

		print("Mostrando línea de loot:", line.text)

	back_button.pressed.connect(_on_back_pressed)


func _on_back_pressed() -> void:
	GameState1.reset_run()
	get_tree().change_scene_to_file("res://Scenes/VillageScene.tscn")
