# res://Scripts/CombatController.gd
extends Node2D

var mission: HuntMissionData
var monster_effective_attack: float

@export var player_data: PlayerData
@export var monster_data: MonsterData

# Multiplicador general de velocidad del combate (1.0 = normal, 0.5 = más lento, 2.0 = más rápido)
@export_range(0.1, 5.0, 0.1)
var combat_speed: float = 0.5

@export var drops_per_hunt: int = 3

@onready var player_sprite: Node = $PlayerSprite
@onready var monster_sprite: Node = $MonsterSprite
@onready var mission_label: Label = $MissionLabel

@onready var player_hp_bar: ProgressBar = $CanvasLayer/PlayerHPBar
@onready var monster_hp_bar: ProgressBar = $CanvasLayer/MonsterHPBar

var player_hp: float
var monster_hp: float

var player_attack_interval: float
var monster_attack_interval: float

var player_attack_timer: float = 0.0
var monster_attack_timer: float = 0.0

var combat_running: bool = false


func _ready() -> void:
	# Coger datos desde GameState si existen
	var missionActual: HuntMissionData = GameState1.current_mission
	if missionActual != null:
		var index := GameState1.current_mission_index
		var total := GameState1.mission_queue.size()
		var pos_text := ""
		if index >= 0 and total > 0:
			pos_text = " (%d de %d)" % [index + 1, total]
		mission_label.text = "Misión actual: %s%s" % [missionActual.display_name, pos_text]
	else:
		mission_label.text = "Misión actual: —"
	
	if GameState1.player_data != null:
		player_data = GameState1.player_data

	# Asegurarnos de que hay misión actual:
	if GameState1.current_mission == null:
		if not GameState1.start_next_mission():
			get_tree().call_deferred("change_scene_to_file", "res://Scenes/VillageScene.tscn")
			return

	mission = GameState1.current_mission
	monster_data = mission.monster

	# ---- Vida del jugador: NO curar entre misiones ----
	if GameState1.current_player_hp < 0.0:
		# Primera misión del run: empieza a tope
		player_hp = float(player_data.max_hp)
	else:
		# Siguientes misiones: seguimos con la vida que quedaba
		player_hp = GameState1.current_player_hp

	# Vida del monstruo escalada por la misión
	monster_hp = float(monster_data.base_hp) * mission.hp_multiplier
	monster_effective_attack = float(monster_data.base_attack) * mission.attack_multiplier

	# Intervalos de ataque
	player_attack_interval = player_data.equipped_weapon.attack_interval / player_data.armor_attack_speed_mult
	monster_attack_interval = monster_data.attack_interval
	if player_data.equipped_weapon.is_ranged():
		monster_attack_interval += 0.5

	# Barras de vida
	if is_instance_valid(player_hp_bar):
		player_hp_bar.max_value = player_data.max_hp
		player_hp_bar.value = player_hp
	if is_instance_valid(monster_hp_bar):
		monster_hp_bar.max_value = monster_hp
		monster_hp_bar.value = monster_hp

	combat_running = true

	_play_anim(player_sprite, "idle")
	_play_anim(monster_sprite, "idle")

	_print_start_debug()

func _process(delta: float) -> void:
	if not combat_running:
		return

	var scaled_delta: float = delta * combat_speed

	player_attack_timer += scaled_delta
	monster_attack_timer += scaled_delta

	# Turno del jugador
	if player_attack_timer >= player_attack_interval:
		player_attack_timer -= player_attack_interval
		_do_player_attack()

	# Turno del monstruo
	if monster_attack_timer >= monster_attack_interval:
		monster_attack_timer -= monster_attack_interval
		_do_monster_attack()


# ---------------- ATAQUES ----------------

func _do_player_attack() -> void:
	if not combat_running:
		return

	player_sprite.play("attack")

	var part: MonsterPartData = _choose_target_part()
	if part == null:
		return

	var base_damage: float = player_data.base_attack + player_data.equipped_weapon.base_attack

	# Tipo físico
	var type: String = player_data.equipped_weapon.damage_type
	var type_mult: float = 1.0
	if part.damage_multipliers.has(type):
		type_mult = float(part.damage_multipliers[type])

	# Elemento (por ahora simplito, 1.0 siempre; ya lo mejoraremos si quieres)
	var elem_mult: float = 1.0

	# Parte débil o no
	var weak_mult: float = 1.2 if part.is_weak_spot else 0.8

	var damage: float = base_damage * type_mult * elem_mult * weak_mult

	monster_hp -= damage
	_update_hp_bars()  # ← importante

	monster_sprite.play("hit")

	if monster_hp <= 0.0:
		_end_combat(true)

func _do_monster_attack() -> void:
	if not combat_running:
		return

	var dodge: float = _calculate_dodge_chance()
	if randf() < dodge:
		player_sprite.play("dodge")
		return

	monster_sprite.play("attack")
	
	var raw: float = monster_effective_attack
	if player_data.equipped_weapon.is_ranged():
		raw *= 1.3

	var defense: float = player_data.base_defense + player_data.armor_defense_bonus
	var damage: float = raw * (100.0 / (100.0 + defense))

	player_hp -= damage
	_update_hp_bars()  # ← importante

	player_sprite.play("hit")

	if player_hp <= 0.0:
		_end_combat(false)

# --------------- ELECCIÓN DE PARTE ---------------

func _choose_target_part() -> MonsterPartData:
	# Ejemplo sencillo: priorizar partes débiles si existen
	var weak_parts: Array[MonsterPartData] = monster_data.get_weak_parts()
	if not weak_parts.is_empty():
		return weak_parts[randi() % weak_parts.size()]

	# Si no hay partes marcadas como weak, usar aleatoria
	return monster_data.get_random_part()


# --------------- ESQUIVA Y ELEMENTOS ---------------

func _calculate_dodge_chance() -> float:
	var dodge: float = player_data.base_dodge + player_data.armor_dodge_bonus

	# Bonus por conocimiento del monstruo
	if player_data.knowledge_per_monster.has(monster_data.id):
		var knowledge_level: int = int(player_data.knowledge_per_monster[monster_data.id])
		dodge += float(knowledge_level) * 0.02

	# Pequeño bonus por rango del cazador (opcional)
	if player_data.hunter_rank > 1:
		dodge += float(player_data.hunter_rank - 1) * 0.01

	return clampf(dodge, 0.0, 0.8)


func _weapon_element_to_monster_element(weapon_element: String) -> MonsterData.Element:
	match weapon_element:
		"earth":
			return MonsterData.Element.EARTH
		"water":
			return MonsterData.Element.WATER
		"ice":
			return MonsterData.Element.ICE
		"fire":
			return MonsterData.Element.FIRE
		"thunder":
			return MonsterData.Element.THUNDER
		"dragon":
			return MonsterData.Element.DRAGON
		"poison":
			return MonsterData.Element.POSION
		"air":
			return MonsterData.Element.AIR
		_:
			return MonsterData.Element.NONE


# --------------- FIN DE COMBATE Y ANIMACIONES ---------------

func _end_combat(player_won: bool) -> void:
	if not combat_running:
		return

	combat_running = false
	GameState1.current_player_hp = player_hp

	if player_won:
		_play_anim(player_sprite, "victory")
		_play_anim(monster_sprite, "dead")
		_grant_monster_rewards(mission)

		if GameState1.start_next_mission():
			get_tree().change_scene_to_file("res://Scenes/HuntScene.tscn")
		else:
			GameState1.current_mission = null
			get_tree().change_scene_to_file("res://Scenes/HuntResultsScene.tscn")
	else:
		_play_anim(player_sprite, "dead")
		_play_anim(monster_sprite, "idle")

		# OJO: aquí ya NO reseteamos el resumen de loot
		GameState1.clear_run_progress()
		get_tree().change_scene_to_file("res://Scenes/HuntResultsScene.tscn")

func _play_anim(target: Node, anim_name: String) -> void:
	# Helper seguro: si el nodo es un AnimatedSprite2D o AnimationPlayer, reproducimos;
	# si es un Label/Node2D de placeholder, no pasa nada.
	if target is AnimatedSprite2D:
		var spr := target as AnimatedSprite2D
		if spr.sprite_frames != null and spr.sprite_frames.has_animation(anim_name):
			spr.play(anim_name)
	elif target is AnimationPlayer:
		var anim_player := target as AnimationPlayer
		if anim_player.has_animation(anim_name):
			anim_player.play(anim_name)
	# Si es un Label u otro nodo, lo ignoramos por ahora.


func _print_start_debug() -> void:
	print("---------------- COMBATE INICIADO ----------------")
	print("Cazador: %s | HP: %.1f | ATK base: %d | DEF base: %d" %
		[player_data.name, player_hp, player_data.base_attack, player_data.base_defense])
	print("Monstruo: %s | HP: %.1f | ATK base: %d | DEF base: %d" %
		[monster_data.display_name, monster_hp, monster_data.base_attack, monster_data.base_defense])
	print("Intervalo jugador: %.2f s | Intervalo monstruo: %.2f s" %
		[player_attack_interval, monster_attack_interval])
	print("--------------------------------------------------")

func _update_hp_bars() -> void:
	if is_instance_valid(player_hp_bar):
		player_hp_bar.value = max(player_hp, 0.0)
	if is_instance_valid(monster_hp_bar):
		monster_hp_bar.value = max(monster_hp, 0.0)

func _grant_monster_rewards(m: HuntMissionData) -> void:
	var rolls: int = drops_per_hunt

	if monster_data.drop_table.is_empty():
		print("El monstruo ", monster_data.display_name, " no tiene drop_table configurada.")
		return

	for i in range(rolls):
		var drop_entry: MonsterDropData = _pick_random_drop(monster_data)
		if drop_entry == null or drop_entry.item == null:
			continue

		var min_q: int = max(drop_entry.min_quantity, 1)
		var max_q: int = max(drop_entry.max_quantity, min_q)
		var range_q: int = max_q - min_q + 1

		var qty: int = min_q
		if range_q > 1:
			qty += randi() % range_q

		qty = max(1, int(round(float(qty) * m.rewards_multiplier)))

		# 1) Dar objetos al jugador
		player_data.add_item(drop_entry.item, qty)

		# 2) Guardar en el resumen de la run
		GameState1.add_run_loot(drop_entry.item, qty)

		print("Recompensa obtenida: ", drop_entry.item.display_name, " x", qty)

	# Dinero base de la misión
	if m.base_money_reward > 0:
		player_data.add_money(m.base_money_reward)
		GameState1.add_run_money(m.base_money_reward)
		print("Dinero obtenido: ", m.base_money_reward)

	# Debug útil:
	print("Resumen de loot de la run:", GameState1.last_run_loot)


func _pick_random_drop(monster: MonsterData) -> MonsterDropData:
	var table: Array[MonsterDropData] = monster.drop_table
	if table.is_empty():
		return null

	var total_weight: float = 0.0
	for entry in table:
		if entry.weight > 0.0:
			total_weight += entry.weight

	if total_weight <= 0.0:
		# Si todos los pesos son 0 o negativos, devolvemos el primero por si acaso
		return table[0]

	var roll: float = randf() * total_weight
	var accum: float = 0.0

	for entry in table:
		if entry.weight <= 0.0:
			continue
		accum += entry.weight
		if roll <= accum:
			return entry

	# Fallback raro, pero por seguridad
	return table[table.size() - 1]
