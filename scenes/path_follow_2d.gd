class_name Monkey extends PathFollow2D

@export var p1: PlayerCharacter2D
@export var p2: PlayerCharacter2D

var playing: bool

func _ready() -> void:
	$Monke.play("default")
	$AnimationPlayer.play("Running")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 3225 vs -279
	if not playing: return
	var p1_approximate_progress: float = (p1.position.y + 280) / (3225 + 280)
	var p2_approximate_progress: float = (p2.position.y + 280) / (3225 + 280)
	var p_progress = max(p1_approximate_progress, p2_approximate_progress)
	
	var speed = 160
	if p_progress > progress_ratio:
		speed = 240
	progress += speed * delta
