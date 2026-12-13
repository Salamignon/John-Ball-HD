extends Node2D

var kills: int = Global.enemies_killed
var deaths: int = Global.deaths
var time: float = Global.time

var minutes: float = 0
var seconds: float = 0
var milli_seconds: float = 0

var comment: Dictionary = {
	"level 1": "try to beat MY time: 01:27:079",
	"level 2": "Hey! Dev of the game here!
thanks for playing my jam entry, hope you liked it. It's still a bit rough
around the edges and the level design is not that good, but I had to do
everything by myself!
Also, try to beat MY time: 00:48.027"
}

func _ready() -> void:
	$Transition.show()
	print(time)
	$Transition/AnimationPlayer.play("fade_out")
	milli_seconds = fmod(time, 1) * 100 #i don't know how this works but it gives the time
	seconds = fmod(time, 60)
	minutes = fmod(time, 3600) / 60
	$Time/Minute.text = "%02d:" % minutes
	$Time/Second.text = "%02d." % seconds
	$Time/MilliSecond.text = "%03d" % milli_seconds
	
	$Deaths/count.text = "%01d" % deaths
	$KillCount/count.text = "%01d/" % kills
	$KillCount/total.text = "%01d" % Global.max_enemies
	await $Transition/AnimationPlayer.animation_finished
	$Transition.hide()
	
	await get_tree().create_timer(3.0).timeout
	if Global.current_level == 1:
		$Comment.text = comment["level 1"]
	elif Global.current_level == 2:
		$Comment.text = comment["level 2"]
	
	Global._write($Comment)
	await Global.finished_writing
	if Global.current_level == 2:
		$AnimationPlayer.play("stand_up")
	$Menu.show()
	$Menu.disabled = false

func _on_menu_pressed() -> void:
	$Menu.disabled = true
	$Transition/AnimationPlayer.play("fade_in")
	await get_tree().create_timer(0.01).timeout
	$Transition.show()
	await $Transition/AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
