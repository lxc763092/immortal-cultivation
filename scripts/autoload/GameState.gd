extends Node

var realm = 0
var sub_realm = 0
var identity_level = 0
var morality = 100
var ling_power = 100.0
var blood_power = 0.0
var steps_moved = 0
var current_location = "seven_mysteries"
var time_of_day = "day"

signal state_changed

func set_realm(new_realm, new_sub):
    realm = new_realm
    sub_realm = new_sub
    emit_signal("state_changed")

func set_identity(level):
    identity_level = level
    emit_signal("state_changed")

func set_morality(value):
    morality = clamp(value, 0, 100)
    emit_signal("state_changed")
