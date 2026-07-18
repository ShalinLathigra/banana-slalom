extends Node2D

func _ready() -> void:
	print(randi())
	if randi() % 2 == 0:
		$PathA/PathFollow2D.playing = true
	else:
		$PathA2/PathFollow2D.playing = true
