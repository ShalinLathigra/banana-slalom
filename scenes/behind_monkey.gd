extends Sprite2D

@export var p1: PlayerCharacter2D
@export var p2: PlayerCharacter2D
@export var m1: Monkey
@export var m2: Monkey

@onready var mat: ShaderMaterial = material as ShaderMaterial

func _ready() -> void:
	self_modulate.a = 0.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var monkey = m1 if m1.playing else m2
	
	var p1_approximate_progress: float = (p1.position.y + 280) / (3225 + 280)
	var p2_approximate_progress: float = (p2.position.y + 280) / (3225 + 280)
	var p_progress = max(p1_approximate_progress, p2_approximate_progress)
	
	# If monkey is far ahead, this will approach 1
	# Multiplying by 2 to make the delta larger
	mat.set_shader_parameter("t", max(0, (monkey.progress_ratio - p_progress) * 2.0))
	if monkey.progress_ratio > p_progress:
		self_modulate.a = min(self_modulate.a + delta, 1.0)
	else:
		self_modulate.a = max(self_modulate.a - delta, 0.0)
	# How far behind player matters?
