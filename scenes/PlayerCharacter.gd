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
@export var jumping: bool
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
	$MoveAnim.play("Idle")
	SignalBus.did_jump.connect(play_happy)
	SignalBus.hit_point.connect(play_happy)
	SignalBus.hit_wall.connect(play_sad)

func play_happy() -> void:
	if state == State.Follow:
		$EmoteDisplay.show_random_happy_frame()

func play_sad() -> void:
	if state == State.Follow:
		$EmoteDisplay.show_random_sad_frame()

func update_frame() -> void:
	sprite.texture = frame1 if is_frame_1 else frame2

func try_jump() -> void:
	if jumping or state != State.Lead: return
	$MoveAnim.play("SmallJump")
	SignalBus.did_jump.emit()

func _process(delta: float) -> void:
	update_frame()
	match state:
		State.Lead:
			translate(velocity * delta)
			sprite.rotation = get_angle_to(position + velocity) - PI/2
		State.Follow:
			#modulate.a = 0.8
			var frame_end_offset = position - lerp(position, target_position, 0.05)
			position = lerp(position, target_position, 0.05)
			sprite.rotation = get_angle_to(position + frame_end_offset) + PI/2
		State.Tumble:
			#modulate.a = 1.0
			velocity = lerp(velocity, Vector2.ZERO, 0.01)
			translate(velocity * delta)

func _on_area_2d_body_entered(body) -> void:
	if state == State.Lead and not jumping:
		hit_something.emit()
		state = State.Tumble
		SignalBus.hit_wall.emit()
		$MoveAnim.play("Death")

func _on_area_2d_area_entered(area: Area2D) -> void:
	prints("here", area.get_groups(), area.get_parent().name)
	if area.is_in_group("Jump") and state == State.Lead:
		$MoveAnim.play("BigJump")
		SignalBus.did_jump.emit()

func continue_movement() -> void:
	$MoveAnim.play("Idle")
