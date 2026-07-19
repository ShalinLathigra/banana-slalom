extends Node2D

var playing: bool
func _ready() -> void:
	if randi() % 2 == 0:
		$PathA/PathFollow2D.playing = true
	else:
		$PathA2/PathFollow2D.playing = true
	SignalBus.game_win.connect(win)
	SignalBus.game_over.connect(lose)
	$AnimationPlayer.play("Enter")

func win() -> void:
	playing = false
	$AnimationPlayer.play("Win")

func lose() -> void:
	playing = false
	$AnimationPlayer.play("Lose")

func _on_end_area_area_entered(area: Area2D) -> void:
	SignalBus.game_win.emit()

func _on_end_area_body_entered(body: Node2D) -> void:
	if body.get_parent() is Monkey and playing:
		SignalBus.game_over.emit()

func to_menu() -> void:
	print("going to menu")
	get_tree().change_scene_to_file("res://scenes/test.tscn")
