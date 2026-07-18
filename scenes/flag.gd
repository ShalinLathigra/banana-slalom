class_name Point extends Node2D

func _on_area_2d_area_entered(area: Area2D) -> void:
	var parent = area.get_parent()
	if parent is PlayerCharacter2D:
		if parent.state == PlayerCharacter2D.State.Lead: 
			SignalBus.hit_point.emit()
			$AnimationPlayer.play("Pass")
