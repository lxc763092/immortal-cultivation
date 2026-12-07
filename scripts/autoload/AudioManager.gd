extends Node

var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready() -> void:
	bgm_player = AudioStreamPlayer.new()
	sfx_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	add_child(sfx_player)

func play_bgm(stream: AudioStream) -> void:
	bgm_player.stream = stream
	bgm_player.play()

func play_sfx(stream: AudioStream) -> void:
	sfx_player.stream = stream
	sfx_player.play()

func stop_bgm() -> void:
	bgm_player.stop()
