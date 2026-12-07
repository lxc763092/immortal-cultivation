extends Node

# 全局游戏状态（唯一状态源）

signal state_changed
signal hp_changed(hp, hp_max)
signal mp_changed(mp, mp_max)
signal exp_gained(amount)
signal level_up(new_realm)

# 修炼
var realm = 0
var sub_realm = 0
var cultivation_exp = 0

# 战力资源
var player_hp = 100
var player_hp_max = 100
var player_mp = 50
var player_mp_max = 50

# 双修互斥
var ling_power = 100.0
var blood_power = 0.0

# 身份与道德
var identity_level = 0
var morality = 100

# 世界
var steps_moved = 0
var current_location = "seven_mysteries"
var time_of_day = "day"

# 经济
var spirit_stones = 500

# 境界名称
const REALM_NAMES = ["炼气", "筑基", "金丹", "元婴", "化神", "炼虚"]

func get_realm_name():
    var idx = int(clamp(realm, 0, REALM_NAMES.size() - 1))
    return REALM_NAMES[idx] + "期·" + str(sub_realm + 1) + "层"

func set_realm(new_realm, new_sub):
    realm = int(new_realm)
    sub_realm = int(new_sub)
    emit_signal("state_changed")
    emit_signal("level_up", realm)

func set_identity(level):
    identity_level = int(level)
    emit_signal("state_changed")

func set_morality(value):
    morality = int(clamp(value, 0, 100))
    emit_signal("state_changed")

func add_exp(amount):
    cultivation_exp += int(amount)
    emit_signal("exp_gained", int(amount))
    emit_signal("state_changed")

func set_hp(value):
    player_hp = int(clamp(value, 0, player_hp_max))
    emit_signal("hp_changed", player_hp, player_hp_max)

func set_mp(value):
    player_mp = int(clamp(value, 0, player_mp_max))
    emit_signal("mp_changed", player_mp, player_mp_max)

func to_dict():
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
        "spirit_stones": spirit_stones
    }

func from_dict(data):
    realm = int(data.get("realm", 0))
    sub_realm = int(data.get("sub_realm", 0))
    cultivation_exp = int(data.get("exp", 0))
    player_hp = int(data.get("player_hp", 100))
    player_hp_max = int(data.get("player_hp_max", 100))
    player_mp = int(data.get("player_mp", 50))
    player_mp_max = int(data.get("player_mp_max", 50))
    ling_power = float(data.get("ling_power", 100.0))
    blood_power = float(data.get("blood_power", 0.0))
    identity_level = int(data.get("identity_level", 0))
    morality = int(data.get("morality", 100))
    steps_moved = int(data.get("steps_moved", 0))
    current_location = data.get("current_location", "seven_mysteries")
    time_of_day = data.get("time_of_day", "day")
    spirit_stones = int(data.get("spirit_stones", 500))
    emit_signal("state_changed")
