extends Node

# 全局游戏状态（唯一状态源，Godot 4 / GDScript 4）

signal state_changed
signal hp_changed(hp, hp_max)
signal mp_changed(mp, mp_max)
signal exp_gained(amount)
signal level_up(new_realm)

var realm: int = 0
var sub_realm: int = 0
var cultivation_exp: int = 0

var player_hp: int = 100
var player_hp_max: int = 100
var player_mp: int = 50
var player_mp_max: int = 50

var ling_power: float = 100.0
var blood_power: float = 0.0

var identity_level: int = 0
var morality: int = 100

var steps_moved: int = 0
var current_location: String = "seven_mysteries"
var time_of_day: String = "day"

var spirit_stones: int = 500

const REALM_NAMES := ["炼气", "筑基", "金丹", "元婴", "化神", "炼虚"]

func get_realm_name() -> String:
	var idx := clampi(realm, 0, REALM_NAMES.size() - 1)
	return REALM_NAMES[idx] + "期·" + str(sub_realm + 1) + "层"

func set_realm(new_realm: int, new_sub: int) -> void:
	realm = new_realm
	sub_realm = new_sub
	state_changed.emit()
	level_up.emit(realm)

func set_identity(level: int) -> void:
	identity_level = level
	state_changed.emit()

func set_morality(value: int) -> void:
	morality = clampi(value, 0, 100)
	state_changed.emit()

func add_exp(amount: int) -> void:
	cultivation_exp += amount
	exp_gained.emit(amount)
	state_changed.emit()

func set_hp(value: int) -> void:
	player_hp = clampi(value, 0, player_hp_max)
	hp_changed.emit(player_hp, player_hp_max)

func set_mp(value: int) -> void:
	player_mp = clampi(value, 0, player_mp_max)
	mp_changed.emit(player_mp, player_mp_max)

func to_dict() -> Dictionary:
	return {
		"realm": realm,
		"sub_realm": sub_realm,
		"exp": cultivation_exp,
		"player_hp": player_hp,
		"player_hp_max": player_hp_max,
		"player_mp": player_mp,
		"player_mp_max": player_mp_max,
		"ling_power": ling_power,
		"blood_power": blood_power,
		"identity_level": identity_level,
		"morality": morality,
		"steps_moved": steps_moved,
		"current_location": current_location,
		"time_of_day": time_of_day,
		"spirit_stones": spirit_stones,
	}

func from_dict(data: Dictionary) -> void:
	realm = int(data.get("realm", 0))
	sub_realm = int(data.get("sub_realm", 0))
	cultivation_exp = int(data.get("exp", 0))
	player_hp_max = int(data.get("player_hp_max", 100))
	player_hp = int(data.get("player_hp", player_hp_max))
	player_mp_max = int(data.get("player_mp_max", 50))
	player_mp = int(data.get("player_mp", player_mp_max))
	ling_power = float(data.get("ling_power", 100.0))
	blood_power = float(data.get("blood_power", 0.0))
	identity_level = int(data.get("identity_level", 0))
	morality = int(data.get("morality", 100))
	steps_moved = int(data.get("steps_moved", 0))
	current_location = str(data.get("current_location", "seven_mysteries"))
	time_of_day = str(data.get("time_of_day", "day"))
	spirit_stones = int(data.get("spirit_stones", 500))
	state_changed.emit()
