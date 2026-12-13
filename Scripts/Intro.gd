extends Node2D
# had some bugs to fix, which is crazy since it's just an intro

func _process(delta: float) -> void:
	if $Salamignon.modulate.a < 1:
		$Salamignon.modulate.a += delta
	else:
		await get_tree().create_timer(1.0).timeout
		$Transition/AnimationPlayer.play("fade_in")
		set_process(false)


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
