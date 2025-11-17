# res://Scripts/MissionEntry.gd
extends Button
class_name MissionEntry

signal mission_selected(mission: HuntMissionData)

@export var mission: HuntMissionData

func _ready() -> void:
	# Cuando se pulse el botón, avisamos a la aldea
	pressed.connect(_on_pressed)
	_refresh_text()

func _refresh_text() -> void:
	if mission == null:
		text = "Misión sin datos"
		return

	# Texto que aparecerá en el botón de la lista
	# Ajusta al gusto
	text = "%s — %s (Rango %d)" % [
		mission.display_name,
		mission.monster.display_name,
		mission.min_hunter_rank
	]

func _on_pressed() -> void:
	if mission == null:
		return
	emit_signal("mission_selected", mission)
