extends Sprite2D

signal finished

var t: float = 0
var playing: bool
var add: bool

@onready var mat: ShaderMaterial = material as ShaderMaterial

func _ready() -> void:
	visible = false

func animate_up() -> void:
	t = 1.0
	visible = true
	add = false
	playing = true
func animate_down() -> void:
	t = 0.0
	visible = true
	add = true
	playing = true

func _process(delta: float) -> void:
	if not playing: return
	if add:
		t = min(t + delta, 1.2)
	else:
		t = max(t - delta, -0.2)
	mat.set_shader_parameter("t", t);
	
	if playing and (t < 0 or t > 1):
		finished.emit()
		playing = false
	
