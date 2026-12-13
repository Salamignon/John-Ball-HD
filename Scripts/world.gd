extends Node3D

@onready var player = preload("res://Scenes/Player.tscn")
@onready var teapot = preload("res://Scenes/teapot.tscn")
var instance

@export_group("audio")
@export var player_die: AudioStreamPlayer
@export var music: AudioStreamPlayer

@export_group("text")
@export var title: Label
@export var subtitle: Label
@export var tutorial: bool

@export_group("level")
@export var enemies: Node
@export var teapots: Node
@export var start: Area3D
@export var level_end: Area3D
@export var deathzone: Area3D

var teapots_list: Array[Node] = []
var teapots_pos: Array[Vector3] = []

var time: float = 0.0
var minutes: float = 0
var seconds: float = 0
var milli_seconds: float = 0

var tutorial_text: Dictionary = {
	"move" : "Move around with WASD and jump with SPACE",
	"slam" : "Destroy objects by slamming onto them with CTRL",
	"dash" : "Dash forward with SHIFT",
	"boost" : "Hold E and select one of your stats to crank it up",
	"beware" : "Beware of your energy going down"
}


func _ready() -> void:
	Global.checkpoint = Vector3.ZERO
	Global.previous_checkpoint = null
	Global.player_awoken = false
	#ensures we reset everything, also the 3 last variables will be used for the end
	Global.enemies_killed = 0
	Global.deaths = 0
	Global.time = 0.0
	
	start.connect("body_entered", _on_start_trigger_body_entered)
	level_end.connect("body_entered", _on_level_end_body_entered)
	deathzone.connect("body_entered", _on_deathzone_body_entered)
	
	$Transition/AnimationPlayer.play("fade_out")
	for i in teapots.get_children(): #we get all teapots so they respawn when the player dies
		teapots_list.push_front(i)
		teapots_pos.push_front(i.global_position)
	for i in enemies.get_children():
		Global.max_enemies += 1 #counts the enmies for the end of the level
	if tutorial: #only for the 1st level, hopefully this won't affect the other
		await get_tree().create_timer(3.0).timeout
		$tutorial/Label.text = tutorial_text["move"]
		$tutorial.show()
		Global._write($tutorial/Label)
		await Global.finished_writing
		await get_tree().create_timer(1.0).timeout
		$tutorial.hide()

func _process(delta: float) -> void:
	time += delta
	milli_seconds = fmod(time, 1) * 100
	seconds = fmod(time, 60)
	minutes = fmod(time, 3600) / 60
	$Control/Minute.text = "%02d:" % minutes
	$Control/Second.text = "%02d." % seconds
	$Control/MilliSecond.text = "%03d" % milli_seconds

func _on_deathzone_body_entered(body: Node3D) -> void: #this is the death zone, I forgot to change the name
	if body.is_in_group("player"):
		body.die()


func _on_player_respawn() -> void:
	print("respawning him")
	await get_tree().create_timer(1.0).timeout
	instance = player.instantiate()
	add_child(instance)
	instance.camera = $camera_pole/Camera3D
	instance.global_position = Global.checkpoint
	$camera_pole.player = instance
	$camera_pole/Camera3D/GUI.player = instance
	
	var pos_in_list: int = 0
	for i in teapots_list:
		if i == null:
			instance = teapot.instantiate()
			add_child(instance)
			instance.global_position = teapots_pos.get(pos_in_list)
		pos_in_list += 1
	print(teapots_list)
	print(teapots_pos)
	if Global.current_level == 1:
		var tween = create_tween()
		tween.tween_property($"LevelGround/Ground 4", "position", Vector3(-248,3.5,96.78), 5.0)

func _on_player_died() -> void:
	Global.deaths += 1
	player_die.play()
	

func _on_start_trigger_body_entered(_body: Node3D) -> void: #this one's big
	if Global.current_level == 1:
		Global.checkpoint = $checkpoints/CHECKPOINT3.global_position
		$LevelGround/Ground.queue_free()
	start.queue_free()
	Global._write(title)
	await Global.finished_writing
	await get_tree().create_timer(0.5).timeout
	Global._write(subtitle)
	if Global.current_level == 1:
		$AnimationPlayer.play("start")
	await Global.finished_writing
	music.play()
	await get_tree().create_timer(2.0).timeout
	title.hide()
	subtitle.hide()
	#that's extremely messy, but atp I just want to finish the game
	#If I continue this project, things will be way more organized
	#I promise it (PS: I actually cleaned it up a bit so it'snot that terrible)


func _on_trap_trigger_body_entered(_body: Node3D) -> void: #only for level 1
	var tween = create_tween()
	tween.tween_property($"LevelGround/Ground 4", "position", Vector3(-248,-9.0,96.78), 4.0)

func _on_tutorial_1_body_entered(_body: Node3D) -> void: #only for level 1
	$tutorial1.queue_free()
	$tutorial/Label.visible_characters = 0
	$tutorial/Label.text = tutorial_text["slam"]
	$tutorial.show()
	Global._write($tutorial/Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$tutorial.hide()

func _on_tutorial_2_body_entered(_body: Node3D) -> void: #only for level 1
	$tutorial2.queue_free()
	$tutorial/Label.visible_characters = 0
	$tutorial/Label.text = tutorial_text["dash"]
	$tutorial.show()
	Global._write($tutorial/Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$tutorial.hide()

func _on_tutorial_3_body_entered(_body: Node3D) -> void: #only for level 1
	$tutorial3.queue_free()
	$tutorial/Label.visible_characters = 0
	$tutorial/Label.text = tutorial_text["boost"]
	$tutorial.show()
	Global._write($tutorial/Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$tutorial.hide()

func _on_tutorial_4_body_entered(_body: Node3D) -> void: #only for level 1
	#I could have made them in one function only but it's too late now
	$tutorial4.queue_free()
	$tutorial/Label.visible_characters = 0
	$tutorial/Label.text = tutorial_text["beware"]
	$tutorial.show()
	Global._write($tutorial/Label)
	await Global.finished_writing
	await get_tree().create_timer(1.0).timeout
	$tutorial.hide()

func _on_camera_reverse_body_entered(body: Node3D) -> void: #only for level 1
	if body.is_in_group("player"):
		$camera_pole.back = true

func _on_camera_forward_body_entered(body: Node3D) -> void: #only for level 1
	if body.is_in_group("player"):
		$camera_pole.back = false

func _on_level_end_body_entered(body: Node3D) -> void: 
	if body.is_in_group("player"):
		call_deferred("end_level") #so the engine won't have any error

func end_level():
	set_process(false)
	Global.time = time
	get_tree().change_scene_to_file("res://Scenes/end_of_level.tscn")
