extends Node

@export var player_1: PlayerCharacter2D
@export var player_2: PlayerCharacter2D 
@export var camera: Camera2D
@export var scroll_speed: float

var active_player_1: bool
var movement_input: Vector2

const MAX_SIDE_VEL: float = 128
const SIDE_ACC: float = 256
const MAX_SWAP_SPEED_BOOST: float = 96

func _ready() -> void:
	set_active_player(1)
	get_follower().target_position = get_leader().position
	SignalBus.hit_point.connect(add_speed_boost)
	SignalBus.did_jump.connect(add_speed_boost)
	SignalBus.hit_wall.connect(handle_hit_wall)
	
func handle_hit_wall() -> void:
	var leader = get_leader()
	var follower = get_follower()
	
	if leader.state == PlayerCharacter2D.State.Tumble and \
		follower.state == PlayerCharacter2D.State.Tumble:
			SignalBus.game_over.emit()
			print("game_over")
	else:
		active_player_1 = !active_player_1
		follower.state = PlayerCharacter2D.State.Lead
		follower.set_iframes(1500)
		temp_speed_boost = MAX_SWAP_SPEED_BOOST
	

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
	if temp_speed_boost > 70:
		temp_speed_boost += 8;
	else:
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
	if elapsed < 1.5: # Hack to make character scroll into view on start
		side_input = Vector2.ZERO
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
	# vary target position per frame by a small amount
	follower.target_position = leader.position + arm_offset
	
	# Apply State changes (Swapping stuff)
	# always lerp camera position to be 
	if elapsed > 1.5:
		var cam_target = leader.position + Vector2(frame_vel.x * 0.25, 128)
		camera.position = lerp(camera.position, cam_target, 0.05)

	if try_swap:
		# if the follower is following and leader is leading, then you're able to swap
		if not (leader.state == PlayerCharacter2D.State.Lead \
			and follower.state == PlayerCharacter2D.State.Follow):
			return
		# otherwise, we're clear to start the swap action
		# Set follower state to 'swapping'
		follower.state = PlayerCharacter2D.State.Lead
		leader.to_tumble()
		follower.set_iframes(1500)
		temp_speed_boost = MAX_SWAP_SPEED_BOOST
		active_player_1 = !active_player_1
		
"""

This thing is responsible for routing player action information to the two characters
The players each have a "lead" and a "follow" mode. When "leading", they'll
have movement inputs applied directly

When "following", they'll try to stay behind the active player, and will be slightly
lower opacity to indicate they're invulnerable

This element will also handle coordinating switching

"""
