# res://Scripts/GameState.gd
extends Node
class_name GameState

const MISSION_FOLDER := "res://Data/Misiones"

@export var initial_player_data: PlayerData
@export var initial_missions: Array[HuntMissionData] = []

var player_data: PlayerData

var all_missions: Array[HuntMissionData] = []
var mission_queue: Array[HuntMissionData] = []
var current_mission_index: int = -1
var current_mission: HuntMissionData = null

var current_player_hp: float = -1.0

var last_run_money: int = 0
var last_run_loot: Dictionary = {} # ItemData -> int


func _ready() -> void:
	if player_data == null and initial_player_data != null:
		player_data = initial_player_data

	_load_missions_from_folder(MISSION_FOLDER)

	for m in initial_missions:
		if m != null and not all_missions.has(m):
			all_missions.append(m)

	print("[GameState] Player:", player_data)
	print("[GameState] Misiones totales:", all_missions.size())
	for m in all_missions:
		print("  -", m.display_name)


func _load_missions_from_folder(path: String) -> void:
	all_missions.clear()
	var files := DirAccess.get_files_at(path)
	for file_name in files:
		if not (file_name.ends_with(".tres") or file_name.ends_with(".res")):
			continue
		var res_path := path + "/" + file_name
		var res := ResourceLoader.load(res_path)
		if res is HuntMissionData:
			all_missions.append(res)
		else:
			print("Archivo en carpeta de misiones pero NO es HuntMissionData:", res_path)


func get_available_missions() -> Array[HuntMissionData]:
	var result: Array[HuntMissionData] = []
	if player_data == null:
		return result

	for m: HuntMissionData in all_missions:
		if m.min_hunter_rank <= player_data.hunter_rank:
			result.append(m)

	return result


func add_mission_to_queue(mission: HuntMissionData) -> void:
	mission_queue.append(mission)


func get_mission_queue_size() -> int:
	return mission_queue.size()


func start_next_mission() -> bool:
	if mission_queue.is_empty():
		current_mission = null
		current_mission_index = -1
		return false

	if current_mission_index == -1:
		current_mission_index = 0
	else:
		current_mission_index += 1

	if current_mission_index >= mission_queue.size():
		current_mission = null
		current_mission_index = -1
		return false

	current_mission = mission_queue[current_mission_index]
	return true


# ---- manejo de la run ----

func clear_run_progress() -> void:
	# Progreso de combate / cola, pero NO el resumen de loot
	current_mission = null
	current_mission_index = -1
	mission_queue.clear()
	current_player_hp = -1.0


func clear_run_summary() -> void:
	# Limpia el resumen que enseña HuntResultsScene
	last_run_money = 0
	last_run_loot.clear()


func reset_run() -> void:
	# TODO: llamar a esto al volver a la aldea desde la pantalla de resultados
	clear_run_progress()
	clear_run_summary()


func add_run_loot(item: ItemData, amount: int) -> void:
	if amount <= 0:
		return
	if not last_run_loot.has(item):
		last_run_loot[item] = 0
	last_run_loot[item] += amount


func add_run_money(amount: int) -> void:
	if amount <= 0:
		return
	last_run_money += amount
