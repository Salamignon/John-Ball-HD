extends StaticBody3D
#are you really looking at every script?
#this one doesn't have much tho

@export var bonus: float = 4.0

func hit(killer):
	if !killer == null:
		killer.boost_value += bonus
	print("destroyed, ", "gave this: ", bonus)
	queue_free()
