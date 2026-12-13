extends Node2D

var alpha_speed: float = 0.1

var intro_text: Dictionary = {
	"level 1": "It was a calm and starry night;
When a marble fell down the sky;
It was far, very far from its light;
As it had fallen from very high;",
	"level 2": "After quite a bit of travelling;
Our little marble found something;
Another world, froze in a burning cold night;
So get ready, for a spectacular sight;"
}

func _ready() -> void:
	$Label.visible_characters = 0
	$Transition.show()
	$Transition/AnimationPlayer.play("fade_out")
	await $Transition/AnimationPlayer.animation_finished
	$Transition.hide()

func _process(delta: float) -> void:
	if $Title.modulate.a < 1:
		$Title.modulate.a += delta * alpha_speed

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_play_pressed() -> void: #was supposed to be 1 level only, so the button has this name
	Global.current_level = 1
	$Play.disabled = true
	$Level2.disabled = true
	$Quit.disabled = true
	$Title.hide()
	$Play.hide()
	$Level2.hide()
	$Quit.hide()
	$Label.text = intro_text["level 1"]
	Global._write($Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$Transition/AnimationPlayer.play("fade_in")
	await get_tree().create_timer(0.01).timeout
	$Transition.show()
	await $Transition/AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")


func _on_level_2_pressed() -> void:
	Global.current_level = 2
	$Play.disabled = true
	$Level2.disabled = true
	$Quit.disabled = true
	$Title.hide()
	$Play.hide()
	$Level2.hide()
	$Quit.hide()
	$Label.text = intro_text["level 2"]
	Global._write($Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$Transition/AnimationPlayer.play("fade_in")
	await get_tree().create_timer(0.01).timeout
	$Transition.show()
	await $Transition/AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://Scenes/level_2.tscn")
