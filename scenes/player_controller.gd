extends Node

@export var player_1: PlayerCharacter2D
@export var player_2: PlayerCharacter2D 
@export var camera: Camera2D
@export var scroll_speed: float

var active_player_1: bool
var movement_input: Vector2

const MAX_SIDE_VEL: float = 96
const SIDE_ACC: float = 256
func _ready() -> void:
	set_active_player(1)
	SignalBus.hit_point.connect(add_speed_boost)
	SignalBus.did_jump.connect(add_speed_boost)

func set_active_player(p: int) -> void:
	active_player_1 = p == 1
	player_1.state = PlayerCharacter2D.State.Lead
	player_2.state = PlayerCharacter2D.State.Follow

func get_leader() -> PlayerCharacter2D:
	return player_1 if active_player_1 else player_2
	
func get_follower() -> PlayerCharacter2D:
	return player_2 if active_player_1 else player_1


var temp_speed_boost: float = 0.0
func add_speed_boost() -> void:
	temp_speed_boost = min(temp_speed_boost + 32, 70)

var elapsed: float
func _process(delta: float) -> void:
	elapsed += delta
	# Find frame flags
	var side_input = Vector2.ZERO
	var speeding = false
	var try_jump = false
	var try_swap = false
	if Input.is_action_pressed("Left"):
		side_input += Vector2.LEFT
	if Input.is_action_pressed("Right"):
		side_input += Vector2.RIGHT
	if Input.is_action_pressed("Forward"):
		speeding = true
	if Input.is_action_pressed("Hop"):
		try_jump = true
	if Input.is_action_just_pressed("Swap"):
		try_swap = true
	
	var leader: PlayerCharacter2D = get_leader()
	var follower:  PlayerCharacter2D = get_follower()
	
	# Apply Leader updates
	# Calculate direction + speed for camera regardless of rest
	var frame_acc: Vector2 = side_input * SIDE_ACC
	var frame_vel: Vector2 = leader.velocity + frame_acc * delta
	if leader.state == PlayerCharacter2D.State.Lead and not leader.jumping:
		frame_vel.x = clamp(frame_vel.x, -MAX_SIDE_VEL, MAX_SIDE_VEL)
		frame_vel.y = scroll_speed + temp_speed_boost
		leader.velocity = frame_vel # Ignored when in swap mode
	if try_jump:
		leader.try_jump()
	temp_speed_boost = max(0, temp_speed_boost - delta * 8)
		
	# Apply follower updates
	var lead_dir = leader.velocity.normalized()
	var arm_offset = -lead_dir * (28 + 4 * cos(elapsed)) + \
		lead_dir.normalized().rotated(PI/2) * (cos(-1.2 * elapsed + 3) - sin(2.9 * elapsed))
	# vary target position per frame by a small amount of side to side movement
	# based on time
	# Will be a slightly random rate based on sin(time),\cos\left(-1.2x+3\right)-\sin\left(2.9x\right)
	follower.target_position = leader.position + arm_offset
	
	# Apply State changes (Swapping stuff)
	# always lerp camera position to be 
	if elapsed > 1.5:
		var cam_target = leader.position + Vector2(frame_vel.x * 0.25, 128)
		camera.position = lerp(camera.position, cam_target, 0.05)

	# Apply Camera Movement
"""

This thing is responsible for routing player action information to the two characters
The players each have a "lead" and a "follow" mode. When "leading", they'll
have movement inputs applied directly

When "following", they'll try to stay behind the active player, and will be slightly
lower opacity to indicate they're invulnerable

This element will also handle coordinating switching

"""
