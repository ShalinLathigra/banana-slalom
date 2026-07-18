extends Node2D

func show_random_happy_frame() -> void:
	$Sprite2D.play("Happy", 0.0)
	$Sprite2D.set_frame_and_progress(randi_range(0, 8), 0)
	$AnimationPlayer.play("PopUp")

func show_random_sad_frame() -> void:
	$Sprite2D.play("Sad", 0.0)
	$Sprite2D.set_frame_and_progress(randi_range(0, 7), 0)
	$AnimationPlayer.play("PopUp")
