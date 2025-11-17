# res://Scripts/VillageScene.gd
extends Control

@onready var monster_filter: OptionButton = $MarginContainer/VBoxContainer/TopRow/MonsterFilter

@onready var missions_list: VBoxContainer = $MarginContainer/VBoxContainer/MiddleRow/MissionsScroll/MissionsList
@onready var mission_title: Label = $MarginContainer/VBoxContainer/MiddleRow/DetailPanel/MissionTitle
@onready var mission_monster: Label = $MarginContainer/VBoxContainer/MiddleRow/DetailPanel/MissionMonster
@onready var mission_rank: Label = $MarginContainer/VBoxContainer/MiddleRow/DetailPanel/MissionRank
@onready var mission_rewards: Label = $MarginContainer/VBoxContainer/MiddleRow/DetailPanel/MissionRewards
@onready var add_to_queue_button: Button = $MarginContainer/VBoxContainer/MiddleRow/DetailPanel/AddToQueueButton
@onready var inventory_button: Button = $MarginContainer/VBoxContainer/BottomRow/InventoryButton

@onready var queue_info_label: Label = $MarginContainer/VBoxContainer/BottomRow/QueueInfoLabel
@onready var start_hunt_button: Button = $MarginContainer/VBoxContainer/BottomRow/StartHuntButton

const MISSION_ENTRY_SCENE: PackedScene = preload("res://Scenes/UI/MissionEntry.tscn")

var current_filtered_missions: Array[HuntMissionData] = []
var current_selected_mission: HuntMissionData = null

# 0 = todos; en OptionButton guardamos en metadata el id del monstruo
var current_filter_monster_id: StringName = &""


func _ready() -> void:
	monster_filter.item_selected.connect(_on_monster_filter_selected)
	add_to_queue_button.pressed.connect(_on_add_to_queue_pressed)
	start_hunt_button.pressed.connect(_on_start_hunt_pressed)
	inventory_button.pressed.connect(_on_inventory_pressed)

	_refresh_filter_options()
	_refresh_mission_list()
	_refresh_queue_info()
	_clear_detail_panel()


# ------------ FILTRO POR MONSTRUO ------------

func _refresh_filter_options() -> void:
	monster_filter.clear()
	monster_filter.add_item("Todos los monstruos", 0)

	var available: Array[HuntMissionData] = GameState1.get_available_missions()
	var monster_ids: Array[StringName] = []
	var monster_names: Array[String] = []

	for mission: HuntMissionData in available:
		var mid: StringName = mission.monster.id
		if not monster_ids.has(mid):
			monster_ids.append(mid)
			monster_names.append(mission.monster.display_name)

	for i in range(monster_ids.size()):
		var name: String = monster_names[i]
		var id_value: int = i + 1
		monster_filter.add_item(name, id_value)
		monster_filter.set_item_metadata(id_value, monster_ids[i])

	current_filter_monster_id = &""


func _on_monster_filter_selected(index: int) -> void:
	var meta: Variant = monster_filter.get_item_metadata(index)
	if meta == null:
		current_filter_monster_id = &""
	else:
		current_filter_monster_id = meta as StringName

	_refresh_mission_list()
	_clear_detail_panel()


# ------------ LISTA DE MISIONES ------------

func _refresh_mission_list() -> void:
	for child in missions_list.get_children():
		child.queue_free()

	current_filtered_missions.clear()

	var available: Array[HuntMissionData] = GameState1.get_available_missions()

	for mission: HuntMissionData in available:
		if current_filter_monster_id != &"" and mission.monster.id != current_filter_monster_id:
			continue

		current_filtered_missions.append(mission)

		var entry: MissionEntry = MISSION_ENTRY_SCENE.instantiate() as MissionEntry
		entry.mission = mission
		entry.mission_selected.connect(_on_mission_selected)
		missions_list.add_child(entry)


func _on_mission_selected(mission: HuntMissionData) -> void:
	current_selected_mission = mission
	_update_detail_panel(mission)


# ------------ PANEL DETALLE ------------

func _clear_detail_panel() -> void:
	mission_title.text = "Selecciona una misión"
	mission_monster.text = ""
	mission_rank.text = ""
	mission_rewards.text = ""


func _update_detail_panel(mission: HuntMissionData) -> void:
	if mission == null:
		_clear_detail_panel()
		return

	mission_title.text = mission.display_name
	mission_monster.text = "Monstruo: %s" % mission.monster.display_name
	mission_rank.text = "Rango requerido: %d" % mission.min_hunter_rank

	var reward_text: String = "Recompensas:\n"
	reward_text += "- Dinero base: %d\n" % mission.base_money_reward
	reward_text += "- Mult. materiales: x%.1f" % mission.rewards_multiplier
	mission_rewards.text = reward_text


# ------------ COLA ------------

func _on_add_to_queue_pressed() -> void:
	if current_selected_mission == null:
		return

	GameState1.add_mission_to_queue(current_selected_mission)
	_refresh_queue_info()


func _refresh_queue_info() -> void:
	var queue_size: int = GameState1.get_mission_queue_size()
	queue_info_label.text = "Misiones en cola: %d" % queue_size


func _on_start_hunt_pressed() -> void:
	if GameState1.get_mission_queue_size() == 0:
		return
		
	# Nueva run => limpiamos resumen de recompensas
	GameState1.last_run_money = 0
	GameState1.last_run_loot.clear()
	GameState1.current_player_hp = -1.0
	
	GameState1.start_next_mission()
	get_tree().change_scene_to_file("res://Scenes/HuntScene.tscn")

func _on_inventory_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/InventoryScene.tscn")
