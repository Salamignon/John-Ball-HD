extends Node3D
#I took it from a previous game
var speed: float = 20.0


func _physics_process(delta: float) -> void:
	global_position += -global_basis.z * delta * speed #goes forward
	
	if $RayCast3D.is_colliding(): #kills player or gets destroyed on a wall
		var collider = $RayCast3D.get_collider()
		if !collider == null and collider.is_in_group("player"):
			if !collider.is_dashing: #player can dash through bullets
				collider.die()
			else:
				return
		queue_free()

func _on_timer_timeout() -> void:
	queue_free()
