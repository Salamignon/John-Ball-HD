extends Node
#really cool script, I recommend it, 10/10

var checkpoint: Vector3 = Vector3.ZERO
var previous_checkpoint: Node = null
var current_level: int

var player_awoken: bool = false

var player_pos: Vector3

var max_enemies: int = 0
var enemies_killed: int = 0
var deaths: int = 0
var time: float = 0.0

signal finished_writing

func _write(label: Label): #I put that here because it's easier to use this way
	var letter_index: int = 0
	var text = label.text
	
	for letter in text.length():
		label.visible_characters += 1
		letter_index += 1
		
		if letter_index >= text.length():
			finished_writing.emit()
			return
		
		match text[letter_index - 1]:
			",":
				await get_tree().create_timer(0.4).timeout
			";",".","!","?":
				await get_tree().create_timer(1.5).timeout
			_:
				await get_tree().create_timer(0.02).timeout
