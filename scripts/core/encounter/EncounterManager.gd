extends Reference

var encounter_table = []
var cooldown = 0.0

func _init():
    load_encounters()

func load_encounters():
    var file = FileAccess.open("res://data/encounters.json", FileAccess.READ)
    if file:
        var json = JSON.new()
        var err = json.parse(file.get_as_text())
        if err == OK:
            encounter_table = json.data
        file.close()

func check_encounter(steps_moved, location, time_of_day, blood_power):
    if cooldown > 0:
        cooldown -= 1
        return {}
    var chance = 0.05
    if location in ["cave", "ruins", "ancient_site"]:
        chance = 0.20
    if time_of_day == "night" and blood_power > 50:
        chance += 0.50
    if randf() < chance:
        cooldown = 10
        return pick_encounter(location, blood_power)
    return {}

func pick_encounter(location, blood_power):
    var valid = []
    for enc in encounter_table:
        if enc.get("trigger_conditions", {}).get("min_realm", 0) <= GameState.realm:
            if enc.get("trigger_conditions", {}).get("blood_power") != null:
                if blood_power >= enc.trigger_conditions.blood_power:
                    valid.append(enc)
            else:
                valid.append(enc)
    if valid.empty():
        return {}
    return valid[randi() % valid.size()]
