extends Node

# 音频管理：命名播放 + BGM 循环

const BGM_MAIN := "res://assets/audio/bgm_main.wav"
const SFX_MAP := {
	"click": "res://assets/audio/sfx_click.wav",
	"attack": "res://assets/audio/sfx_attack.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
}

var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var _cache: Dictionary = {}

func _ready() -> void:
	_ensure_players()

func _ensure_players() -> void:
	if bgm_player != null and sfx_player != null:
		return
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Master"
	bgm_player.volume_db = -12.0
	add_child(bgm_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.volume_db = -6.0
	add_child(sfx_player)

func play_bgm_main() -> void:
	_ensure_players()
	var stream := _load_stream(BGM_MAIN)
	if stream == null:
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if stream.data.size() > 0:
			stream.loop_end = stream.data.size() / 2
	bgm_player.stream = stream
	bgm_player.play()

func stop_bgm() -> void:
	bgm_player.stop()

func play_sfx_name(sfx_name: String) -> void:
	_ensure_players()
	if not SFX_MAP.has(sfx_name):
		return
	var stream := _load_stream(str(SFX_MAP[sfx_name]))
	if stream == null:
		return
	sfx_player.stream = stream
	sfx_player.play()

func _load_stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream != null:
		_cache[path] = stream
	return stream
