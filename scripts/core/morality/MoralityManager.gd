extends Reference

var morality = 100
signal morality_changed(new_value)

func add_morality(delta):
    morality = clamp(morality + delta, 0, 100)
    emit_signal("morality_changed", morality)

func get_morality_level():
    if morality >= 80: return "纯善"
    if morality >= 60: return "善良"
    if morality >= 40: return "中立"
    if morality >= 20: return "邪修"
    return "魔修"
