extends Resource
class_name HuntMissionData

@export var id: StringName
@export var display_name: String
@export var description: String = ""

@export var monster: MonsterData                # el bicho de la misión
@export var min_hunter_rank: int = 1            # rango mínimo para aceptarla

# Modificadores de dificultad
@export var hp_multiplier: float = 1.0          # 1.5 = +50% vida
@export var attack_multiplier: float = 1.0      # 1.3 = +30% ataque

# Recompensas
@export var rewards_multiplier: float = 1.0     # 2.0 = doble de materiales
@export var base_money_reward: int = 0          # Moner
