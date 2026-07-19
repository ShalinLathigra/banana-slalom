extends AnimatedSprite2D

@export var isA: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if isA:
		play("default")
	else:
		play("new_animation")
