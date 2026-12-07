extends Reference

const HUMAN = 0
const BLOOD_AWAKENED = 1
const HALF_VAMPIRE = 2
const HALF_ZOMBIE_KING = 3
const UNDEAD_IMMORTAL = 4
const DOOMSDAY_WARRIOR = 5

var current_level = HUMAN
var morality = 100

func get_ling_power_ratio():
    match current_level:
        HUMAN: return 1.0
        BLOOD_AWAKENED: return 0.9
        HALF_VAMPIRE: return 0.7
        HALF_ZOMBIE_KING: return 0.5
        UNDEAD_IMMORTAL: return 0.3
        DOOMSDAY_WARRIOR: return 0.2
    return 1.0

func get_blood_power_ratio():
    return 1.0 - get_ling_power_ratio()

func get_weaknesses():
    match current_level:
        HUMAN: return []
        BLOOD_AWAKENED: return ["sunlight"]
        HALF_VAMPIRE: return ["sunlight", "silver"]
        HALF_ZOMBIE_KING: return ["lightning", "sunlight"]
        UNDEAD_IMMORTAL: return []
        DOOMSDAY_WARRIOR: return []
    return []
