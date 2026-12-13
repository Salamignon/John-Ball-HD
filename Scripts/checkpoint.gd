extends Area3D
#

func _ready() -> void:
	_update()

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if !Global.previous_checkpoint == self:
			$AudioStreamPlayer.play()
		Global.checkpoint = global_position
		if Global.previous_checkpoint:
			Global.previous_checkpoint._update()
		Global.previous_checkpoint = self
		_update()

func _update():
	if global_position == Global.checkpoint:
		$Cylinder.position.y = -1.0
	else:
		$Cylinder.position.y = 0.5
