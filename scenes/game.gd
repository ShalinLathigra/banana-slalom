extends Node2D

var playing: bool
func _ready() -> void:
	if randi() % 2 == 0:
		$PathA/PathFollow2D.playing = true
	else:
		$PathA2/PathFollow2D.playing = true
	SignalBus.game_win.connect(stop_monitoring)
	SignalBus.game_over.connect(stop_monitoring)

func stop_monitoring() -> void:
	playing = false

func _on_end_area_area_entered(area: Area2D) -> void:
	if area.get_parent() is PlayerCharacter2D and playing:
		SignalBus.game_win.emit()

func _on_end_area_body_entered(body: Node2D) -> void:
	if body.get_parent() is Monkey and playing:
		SignalBus.game_over.emit()
