extends Control

@onready var dash_meter = $dash_progress
@onready var boost_meter = $boost_progress

@export var player: CharacterBody3D
#yeah, pretty simple

func _process(_delta: float) -> void:
	if player == null:
		return
	dash_meter.max_value = player.max_dash_timer
	dash_meter.value = player.dash_timer
	boost_meter.max_value = player.max_boost
	boost_meter.value = player.boost_value
