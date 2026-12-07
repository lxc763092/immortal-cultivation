extends Node

var bgm_player
var sfx_player

func _ready():
    bgm_player = AudioStreamPlayer.new()
    sfx_player = AudioStreamPlayer.new()
    add_child(bgm_player)
    add_child(sfx_player)

func play_bgm(stream):
    bgm_player.stream = stream
    bgm_player.play()

func play_sfx(stream):
    sfx_player.stream = stream
    sfx_player.play()

func stop_bgm():
    bgm_player.stop()
