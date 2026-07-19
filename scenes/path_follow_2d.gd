class_name Monkey extends PathFollow2D

@export var p1: PlayerCharacter2D
@export var p2: PlayerCharacter2D

var playing: bool

func _ready() -> void:
	$Monke.play("default")
	$AnimationPlayer.play("Running")
	loop = false
	SignalBus.game_over.connect(monkey_win)
	SignalBus.game_win.connect(monkey_lose)

func monkey_win() -> void:
	playing = false
	$Monke.play("default")
	$AnimationPlayer.play("Win")

func monkey_lose() -> void:
	playing = false
	$Monke.play("new_animation")
	$AnimationPlayer.play("Die")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 3225 vs -279
	if not playing: return
	var p1_approximate_progress: float = (p1.position.y + 280) / (3225 + 280)
	var p2_approximate_progress: float = (p2.position.y + 280) / (3225 + 280)
	var p_progress = max(p1_approximate_progress, p2_approximate_progress)
	
	var speed = 160
	if p_progress > progress_ratio:
		speed = 220
	progress += speed * delta
