extends Node3D

@export var player: CharacterBody3D
@export var offset_xzy: Vector3
@export var speed: float
@export var max_y: float = 4.0

@export var back: bool = false

func _process(delta: float) -> void:
	if !player == null:
		global_position.x = lerp(global_position.x, player.global_position.x, delta * speed)
		global_position.z = lerp(global_position.z, player.global_position.z, delta * speed)
		if player.global_position.y > max_y:
			global_position.y = lerp(global_position.y, player.global_position.y, delta)
		else:
			global_position.y = lerp(global_position.y,0.0, delta)
		#moves the camera to the player 
		
		if back:
			global_rotation.y = lerp(global_rotation.y, 0.0, delta)
		else:
			global_rotation.y = lerp(global_rotation.y, -PI, delta)
		#for cool rotation effects
