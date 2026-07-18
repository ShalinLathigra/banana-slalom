class_name PlayerCharacter2D extends Node2D

signal hit_something

enum PID {
	GREEN,
	PINK
}

enum State {
	Idle,
	Lead,
	Follow,
	Tumble
}

@export var id: PID
var frame1: Texture2D
var frame2: Texture2D

var state: State = State.Idle
@export var is_frame_1: bool = true

var velocity: Vector2
var target_position: Vector2

@onready var sprite: Sprite2D = $Sprite2D as Sprite2D

const MAX_SIDE_VEL: float = 96
const MAX_ROT_DEG: float = 24
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(id == PID.GREEN or id == PID.PINK, "invalid PID")
	var tex_id = "green"
	if id == PID.PINK:
		tex_id = "pink"
	frame1 = load("res://assets/" + tex_id + "1.png") as CompressedTexture2D
	frame2 = load("res://assets/" + tex_id + "2.png") as CompressedTexture2D
	update_frame()
	$AnimationPlayer.play("Idle")

func update_frame() -> void:
	sprite.texture = frame1 if is_frame_1 else frame2

func _process(delta: float) -> void:
	update_frame()
	match state:
		State.Lead:
			translate(velocity * delta)
			sprite.rotation = get_angle_to(position + velocity) - PI/2
		State.Follow:
			modulate.a = 0.8
			var frame_end_offset = position - lerp(position, target_position, 0.05)
			position = lerp(position, target_position, 0.05)
			sprite.rotation = get_angle_to(position + frame_end_offset) + PI/2
		State.Tumble:
			modulate.a = 1.0
			velocity = lerp(velocity, Vector2.ZERO, 0.01)
			translate(velocity * delta)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if state == State.Lead:
		hit_something.emit()
		state = State.Tumble
		$AnimationPlayer.play("Death")
