extends Control
#burn it
#i don't even want to read it again

@export var player: CharacterBody3D
var selected_boost: int

func _process(_delta: float) -> void:
	$crank.look_at(get_global_mouse_position())
	
	if $speed.is_hovered():
		selected_boost = 1
	elif $jump.is_hovered():
		selected_boost = 2
	elif $dash.is_hovered():
		selected_boost = 3
	elif $slam.is_hovered():
		selected_boost = 4
	else: selected_boost = 0
	
	if Input.is_action_pressed("crank_up") and Global.player_awoken:
		visible = true
	else:
		visible = false
	
	if !player.boost_value > 0:
		player.cranked_up = false
		player.speed_boost = 0.0
		player.jump_boost = 0.0
		player.dash_boost = 0.0
		player.slam_boost = 0.0
	
	if Input.is_action_just_released("crank_up") and player.boost_value > 0:
		player.speed_boost = 0.0
		player.jump_boost = 0.0
		player.dash_boost = 0.0
		player.slam_boost = 0.0
		print(selected_boost)
		if selected_boost == 1:
			player.speed_boost = player.boost
		elif selected_boost == 2:
			player.jump_boost = player.boost / 4.0
		elif selected_boost == 3:
			player.dash_boost = player.boost * 4.0
		elif selected_boost == 4:
			player.slam_boost = player.boost
		else:
			player.cranked_up = false
			return
		player.cranked_up = true
