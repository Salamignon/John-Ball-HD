extends Node3D

@export var INTENSITY: float = 8.0

#can be reused for other explosions
func _ready() -> void:
	for piece: RigidBody3D in self.get_children():
		piece.apply_impulse(piece.get_child(0).position * INTENSITY, self.global_position)
	await get_tree().create_timer(5.0).timeout
	queue_free()
