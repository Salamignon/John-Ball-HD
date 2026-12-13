extends StaticBody3D

@export var bonus: float = 6.0
@export var min_dist: float = 20.0
@export var timer_max: float = 3.0
var timer: float
@onready var bullet = preload("res://Scenes/bullet.tscn")

func _ready() -> void:
	timer = timer_max

func hit(killer): #classic, easy
	if !killer == null:
		killer.boost_value += bonus
	print("destroyed, ", "gave this: ", bonus)
	Global.enemies_killed += 1
	queue_free()

func _physics_process(delta: float) -> void:
	var dist_to_player = global_position.distance_to(Global.player_pos)
	
	if dist_to_player < min_dist:
		var rotation_xz = Vector2($Head_control.rotation.x, $Head_control.rotation.z)
		$Head_control.look_at(Global.player_pos)
		$Head_control.rotation.x = rotation_xz.x
		$Head_control.rotation.z = rotation_xz.y #so the head only rotates on the Y axis toward the player
		
		$player_dir.look_at(Global.player_pos) #to correctly aim
		$player_dir.rotation.x = clamp($player_dir.rotation.x, -PI/10, PI/10)
		if timer > 0:
			print(timer_max)
			timer -= delta
		else:
			print("gonna shoot")
			shoot()
			timer = timer_max + randi_range(0,4) #desyncs them or else they shoot at the same time
	else:
		$Head_control.rotation.y += delta

func shoot():
	print("shoot")
	var instance = bullet.instantiate()
	instance.position = global_position + Vector3(0,1.2,0)
	instance.transform.basis = $player_dir.global_transform.basis
	get_parent().add_child(instance)
	$AudioStreamPlayer3D.play()
