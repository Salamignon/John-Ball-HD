extends CharacterBody3D
#everything here is 100% humand-made,
#Because I don't need AI to write bad code!

signal respawn
signal died

@onready var skin = $John_ball
@onready var slam_timer: Timer = $SlamTimer
@onready var coyote_timer: Timer = $CoyoteJump
@onready var world = $".."
@onready var fracture = preload("res://Scenes/Player_fracture.tscn")
var instance

@export var ap: AnimationPlayer
@export var camera: Camera3D
@export var slam_shape: ShapeCast3D

@export_group("Movement")
@export var speed: float = 10.0
@export var acceleration: float = 20.0
@export var gravity: float = 12.0
@export var jump_strength: float = 9.0
@export var rotation_speed: float = 6.0
@export var friction: float = 0.99
@export var dash_speed: float = 118.0
@export var slam_force: float = 124.0

@export_group("boost and other things")
@export var boost: float = 24.0
@export var normal_slam: Shape3D
@export var big_slam: Shape3D

@export_group("sounds")
@export var jump_sound: AudioStream
@export var dash_sound: AudioStream
@export var slam_sound: AudioStream
@export var walk_sound: AudioStream

var speed_boost: float = 0.0
var jump_boost: float = 0.0
var dash_boost: float = 0.0
var slam_boost: float = 0.0

var move: bool = true
#fuck it I'm adding a variable for everything now
var last_movement_direction: Vector3 = Vector3(0,0,-1)
var is_dashing: bool = false
var is_slamming: bool = false
var can_slam: bool = true
var can_jump: bool = true
var can_dash: bool = true

var has_damaged: bool = false
var cranked_up: bool = false
var coyote_active: bool = false
var played_walk_sound: bool = false

var max_dash_timer: float = 1.0
var dash_timer: float = 0.0
var slam_time: float = 0.5
var coyote_time:float = 0.2
var max_boost: float = 20.0
var boost_value: float = 0.0

func _ready() -> void: #for the animation when we enter the level
	if !Global.player_awoken:
		set_physics_process(false)
		await get_tree().create_timer(1.0).timeout
		ap.play("start")
		await ap.animation_finished
		set_physics_process(true)
		Global.player_awoken = true
		add_to_group("player")

func play(sound: AudioStream): #I was tired of writing the same two lines so I made this
	$AudioStreamPlayer.stream = sound
	$AudioStreamPlayer.playing = true

func _input(_event: InputEvent) -> void: #added thos inputs here because it's better
	if Input.is_action_just_pressed("dash") and can_dash: 
		is_dashing = true
		can_dash = false
		dash()
	if Input.is_action_just_pressed("crank_up") and Global.player_awoken:
		Engine.time_scale = 0.01
		move = false
	if Input.is_action_just_released("crank_up") and Global.player_awoken:
		Engine.time_scale = 1.0
		move = true

func dash():
	var previousY = velocity.y
	dash_timer = max_dash_timer
	velocity = skin.basis.z * (dash_speed + dash_boost)
	velocity.y = 0.0
	play(dash_sound)
	await get_tree().create_timer(0.15).timeout
	velocity.y = previousY #very subtle but it makes the dash easier
	is_dashing = false

func slam(delta): #that's kinda dumb I know
	$ShapeCast3D.shape = normal_slam
	if slam_boost > 0: $ShapeCast3D.shape = big_slam
	velocity.y = -gravity * delta * (slam_force + slam_boost)


func _physics_process(delta: float) -> void: #glorified default player controller
	Global.player_pos = global_position
	if dash_timer > 0:
		dash_timer -= delta
		if dash_timer < 0.1:
			can_dash = true
			dash_timer = 0.0
			print("can dash")
	
	boost_value = clamp(boost_value, 0.0, max_boost)
	if boost_value > 0 and cranked_up:
		boost_value -= delta
	
	var raw_input = Input.get_vector("left", "right", "up", "down")
	var forward = camera.global_basis.z
	var right = camera.global_basis.x
	
	var move_direction: Vector3 = forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	if !move:
		move_direction *= 0.2
	
	var velocity_y: float = velocity.y
	velocity.y = 0.0
	if !is_dashing:
		velocity = velocity.move_toward(move_direction * (speed + speed_boost), acceleration)
		velocity *= friction
		velocity.y = velocity_y - gravity * delta
	
	if is_on_floor():
		can_jump = true
		is_slamming = false
		velocity.y = 0.0
	else:
		if velocity.y < 0:
			gravity = 14.0
		else:
			gravity = 12.0
		if speed_boost > 0.0 and !is_dashing: #the speed boost is too overpowered so we are slower on air
			velocity.x *= 0.4
			velocity.z *= 0.4
		if can_jump and !coyote_active:
			coyote_active = true
			coyote_timer.wait_time = coyote_time
			coyote_timer.start()
		
		if Input.is_action_just_pressed("slam") and !is_slamming and can_slam:
			is_slamming = true
			slam(delta)
	#I put these 2 inputs here and I don't remember why
	if Input.is_action_just_pressed("jump") and can_jump:
		can_jump = false
		velocity.y = (jump_strength + jump_boost)
		play(jump_sound)
	
	
	if is_slamming:
		var collide = move_and_collide(velocity * delta)
		if slam_shape.is_colliding() and !has_damaged:
			for i in slam_shape.get_collision_count():
				if slam_shape.get_collider(i).is_in_group("entity") or slam_shape.get_collider(i).is_in_group("enemy"):
					if collide and slam_boost == 0.0:
						if collide.get_normal().y > 0.0: #needs to be sure you're above the collider
							slam_shape.get_collider(i).hit(self)
					else:
						slam_shape.get_collider(i).hit(self)
			has_damaged = true #it works so we don't change it for now
			$GPUParticles3D.emitting = true
		
		if collide:
			play(slam_sound)
			velocity = velocity.bounce(collide.get_normal()) * 0.2
			is_slamming = false
			can_slam = false
			slam_timer.wait_time = slam_time
			slam_timer.start()
			$GPUParticles3D.emitting = true
	else:
		move_and_slide()
	
	if move_direction.length() > 0.2:
		last_movement_direction = move_direction
	var target_angle = Vector3.BACK.signed_angle_to(last_movement_direction, Vector3.UP)
	skin.global_rotation.y = lerp_angle(skin.global_rotation.y, target_angle, rotation_speed * delta)
	
	animate(move_direction)
	
	if Input.is_action_just_pressed("dontpress"): #I mean, it's in the name
		die()

func animate(dir):
	if is_dashing:
		ap.play("dash")
		return
	if is_slamming:
		ap.play("slam")
		return
	if velocity.y > 0:
		ap.play("jump")
	elif velocity.y < 0:
		ap.play("fall")
	elif dir.length() > 0.2:
		ap.play("run")
		if !played_walk_sound:
			play(walk_sound)
			played_walk_sound = true
			$Walk_sound.start()
	else:
		ap.play("idle")

func _on_timer_timeout() -> void: #apparently, I forgot to name it
	can_slam = true
	has_damaged = false

func _on_coyote_jump_timeout() -> void:
	print("end of coyote time")
	can_jump = false
	coyote_active = false

func die():
	Engine.time_scale = 1.0
	if !respawn.is_connected(world._on_player_respawn):
		respawn.connect(world._on_player_respawn)
	if !died.is_connected(world._on_player_died):
		died.connect(world._on_player_died)
	respawn.emit()
	died.emit()
	instance = fracture.instantiate()
	get_parent().add_child(instance)
	instance.global_position = global_position + Vector3(0,1.75,0)
	queue_free()

func _on_walk_sound_timeout() -> void:
	played_walk_sound = false #last minute thing
