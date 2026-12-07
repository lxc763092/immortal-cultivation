extends Node

# 身份管理器（Godot 4）

const HUMAN := 0
const BLOOD_AWAKENED := 1
const HALF_VAMPIRE := 2
const HALF_ZOMBIE_KING := 3
const UNDEAD_IMMORTAL := 4
const DOOMSDAY_WARRIOR := 5

func get_level() -> int:
	return int(get_node("/root/GameState").identity_level)

func set_level(level: int) -> void:
	get_node("/root/GameState").set_identity(level)

func get_ling_power_ratio() -> float:
	match get_level():
		HUMAN:
			return 1.0
		BLOOD_AWAKENED:
			return 0.9
		HALF_VAMPIRE:
			return 0.7
		HALF_ZOMBIE_KING:
			return 0.5
		UNDEAD_IMMORTAL:
			return 0.3
		DOOMSDAY_WARRIOR:
			return 0.2
	return 1.0

func get_blood_power_ratio() -> float:
	return 1.0 - get_ling_power_ratio()

func get_weaknesses() -> Array:
	match get_level():
		BLOOD_AWAKENED:
			return ["sunlight"]
		HALF_VAMPIRE:
			return ["sunlight", "silver"]
		HALF_ZOMBIE_KING:
			return ["lightning", "sunlight"]
	return []
