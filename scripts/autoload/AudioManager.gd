extends Node

# Audio Manager (Godot 4): AudioBus + multiple BGM + volume persistence + crossfade

signal volume_changed(bus, volume_db)

# BGM paths
const BGM_PATHS = {
	"menu": "res://assets/audio/bgm_menu.wav",
	"world": "res://assets/audio/bgm_world.wav",
	"battle": "res://assets/audio/bgm_battle.wav",
}

# SFX paths
const SFX_PATHS = {
	"click": "res://assets/audio/sfx_click.wav",
	"attack": "res://assets/audio/sfx_attack.wav",
	"hit": "res://assets/audio/sfx_hit.wav",
	"death": "res://assets/audio/sfx_death.wav",
	"pickup": "res://assets/audio/sfx_pickup.wav",
	"levelup": "res://assets/audio/sfx_levelup.wav",
	"ui_open": "res://assets/audio/sfx_ui_open.wav",
	"ui_close": "res://assets/audio/sfx_ui_close.wav",
	"page_turn": "res://assets/audio/sfx_page_turn.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"fail": "res://assets/audio/sfx_fail.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
	"heal": "res://assets/audio/sfx_heal.wav",
	"spirit": "res://assets/audio/sfx_spirit.wav",
	"blood": "res://assets/audio/sfx_blood.wav",
}

var _bgm_players = []
var _current_bgm_key = ""
var _sfx_pool = []
const SFX_POOL_SIZE = 8

# Volume settings (linear 0~1, saved)
var music_volume = 0.7
var sfx_volume = 0.8
var master_volume = 1.0

func _ready() -> void:
	_load_settings()
	_ensure_players()
	_apply_volumes()

func _ensure_players() -> void:
	# BGM players: 2 for crossfade
	for i in range(2):
		var p = AudioStreamPlayer.new()
		p.bus = "Music"
		p.autoplay = false
		add_child(p)
		_bgm_players.append(p)
	# SFX pool
	for i in range(SFX_POOL_SIZE):
		var p = AudioStreamPlayer.new()
		p.bus = "SFX"
		p.autoplay = false
		add_child(p)
		_sfx_pool.append(p)

func _apply_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_volume))
	volume_changed.emit( "Master", master_volume)
	volume_changed.emit( "Music", music_volume)
	volume_changed.emit( "SFX", sfx_volume)

func _load_settings() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("get_audio_settings"):
		var s = sm.get_audio_settings()
		music_volume = s.get("music", 0.7)
		sfx_volume = s.get("sfx", 0.8)
		master_volume = s.get("master", 1.0)

func _save_settings() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("set_audio_settings"):
		sm.set_audio_settings({"master": master_volume, "music": music_volume, "sfx": sfx_volume})

# ===== BGM =====

func play_bgm(key, crossfade_time = 1.5) -> void:
	if not BGM_PATHS.has(key):
		push_error("Unknown BGM key: " + key)
		return
	if _current_bgm_key == key and _bgm_players[0].playing:
		return
	
	var new_idx = 0 if _bgm_players[1].playing else 1
	var old_idx = 1 - new_idx
	var new_player = _bgm_players[new_idx]
	var old_player = _bgm_players[old_idx]
	
	var stream = _load_stream(BGM_PATHS[key])
	if stream == null:
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if stream.data.size() > 0:
			stream.loop_end = stream.data.size() / 2
	
	new_player.stream = stream
	new_player.volume_db = 0.0
	new_player.play()
	
	if old_player.playing:
		var tw = create_tween()
		tw.tween_property(old_player, "volume_db", -80.0, crossfade_time)
		tw.tween_callback(old_player.stop.bind())
		tw.tween_property(new_player, "volume_db", 0.0, crossfade_time).set_delay(0.1)
	else:
		new_player.volume_db = 0.0
	
	_current_bgm_key = key

func stop_bgm(fade_time = 1.0) -> void:
	for p in _bgm_players:
		if p.playing:
			var tw = create_tween()
			tw.tween_property(p, "volume_db", -80.0, fade_time)
			tw.tween_callback(p.stop.bind())
	_current_bgm_key = ""

func set_music_volume(v) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func set_sfx_volume(v) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func set_master_volume(v) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func get_volumes() -> Dictionary:
	return {"master": master_volume, "music": music_volume, "sfx": sfx_volume}

# ===== SFX =====

func play_sfx(key, pitch_variance = 0.0) -> void:
	if not SFX_PATHS.has(key):
		return
	var stream = _load_stream(SFX_PATHS[key])
	if stream == null:
		return
	
	var player = null
	for p in _sfx_pool:
		if not p.playing:
			player = p
			break
	if player == null:
		player = _sfx_pool[0]
	
	player.stream = stream
	if pitch_variance > 0:
		player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	else:
		player.pitch_scale = 1.0
	player.play()

func play_sfx_name(sfx_name) -> void:
	play_sfx(sfx_name)

func _load_stream(path) -> AudioStream:
	return load(path) as AudioStream

# ===== Utils =====

func linear_to_db(linear) -> float:
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)

func db_to_linear(db) -> float:
	return pow(10.0, db / 20.0)
