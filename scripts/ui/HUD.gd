extends Control

# 主世界 HUD：境界 / 气血 / 灵力 / 灵石 / 道德 / 目标 / 交互提示

@onready var name_label: Label = $TopLeft/NameLabel
@onready var realm_label: Label = $TopLeft/RealmLabel
@onready var hp_bar: ProgressBar = $TopLeft/HPBar
@onready var mp_bar: ProgressBar = $TopLeft/MPBar
@onready var stones_label: Label = $TopRight/StonesLabel
@onready var morality_label: Label = $TopRight/MoralityLabel
@onready var objective_label: Label = $ObjectiveLabel
@onready var prompt_label: Label = $PromptLabel

var _objective_timer: float = 0.0

func _ready() -> void:
	var gs := get_node("/root/GameState")
	gs.state_changed.connect(_refresh)
	gs.hp_changed.connect(_on_hp_changed)
	gs.mp_changed.connect(_on_mp_changed)
	prompt_label.text = ""
	_refresh()

func _process(delta: float) -> void:
	if _objective_timer > 0.0:
		_objective_timer -= delta
		if _objective_timer <= 0.0:
			var tw := create_tween()
			tw.tween_property(objective_label, "modulate:a", 0.0, 1.2)

func show_objective(text: String, seconds: float = 8.0) -> void:
	objective_label.text = text
	objective_label.modulate.a = 1.0
	_objective_timer = seconds

func clear_objective() -> void:
	objective_label.text = ""
	objective_label.modulate.a = 0.0

func set_prompt(text: String) -> void:
	prompt_label.text = text

func _refresh() -> void:
	var gs := get_node("/root/GameState")
	realm_label.text = gs.get_realm_name()
	hp_bar.max_value = gs.player_hp_max
	hp_bar.value = gs.player_hp
	mp_bar.max_value = gs.player_mp_max
	mp_bar.value = gs.player_mp
	stones_label.text = "灵石 %d" % gs.spirit_stones
	morality_label.text = "道德 %d · %s" % [gs.morality, _morality_tier(gs.morality)]

func _on_hp_changed(hp: int, hp_max: int) -> void:
	hp_bar.max_value = hp_max
	hp_bar.value = hp

func _on_mp_changed(mp: int, mp_max: int) -> void:
	mp_bar.max_value = mp_max
	mp_bar.value = mp

func _morality_tier(value: int) -> String:
	if value >= 80:
		return "纯善"
	if value >= 60:
		return "善良"
	if value >= 40:
		return "中立"
	if value >= 20:
		return "邪修"
	return "魔修"
