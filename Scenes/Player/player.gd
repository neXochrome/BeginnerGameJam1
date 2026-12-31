extends CharacterBody3D

# Nodes References
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

# Variables
## Movement Settings
var SPEED
var direction = Vector3.ZERO
var input_direction := Vector2.ZERO

var SENSITIVITY = 0.002
var WALK_SPEED = 2.5
var SPRINT_SPEED = 5.0
var AIR_SPEED = 2.0

## Camera Settings
var FOV = 75.0
var FOV_CHANGE = 5.0

## Headbob
const frequency = 2.0
const amplitude = 0.08

var timeBob = 0.0
var camera_base_position: Vector3

## Step
const MAX_STEP_HEIGHT = 0.5
var _snapped_to_stairs_last_frame := false
var _last_frame_was_on_floor = -INF

enum StateMovement {
	idle,
	walk,
	run,
	air
}

var state = StateMovement.idle

# Function
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	camera_base_position = camera.position
	camera.fov = FOV


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.player_locked or GameManager.dialogue.is_active():
		return

	if event is InputEventMouseMotion and mouse_captured:
		head.rotate_y(-event.relative.x * SENSITIVITY)

		camera.rotate_x(-event.relative.y * SENSITIVITY)

		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-40),
			deg_to_rad(60)
		)


func _physics_process(delta: float) -> void:
	if GameManager.player_locked or GameManager.dialogue.is_active():
		return
		
	if is_on_floor():
		_last_frame_was_on_floor = Engine.get_physics_frames()
	
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Input
	input_direction = Input.get_vector(
		"Left",
		"Right",
		"Forward",
		"Back"
	)
	
	# Movement Direction
	direction = (
		head.transform.basis *
		Vector3(input_direction.x, 0, input_direction.y)
	).normalized()
	
	# Update Movement State FIRST
	StateHandler()
	
	# Set Movement Speed
	match state:
		StateMovement.idle:
			SPEED = 0.0
			
		StateMovement.walk:
			SPEED = WALK_SPEED
			
		StateMovement.run:
			SPEED = SPRINT_SPEED
			
		StateMovement.air:
			SPEED = AIR_SPEED

	if not GameManager.player_locked and not GameManager.dialogue.is_active():
		input_direction = Input.get_vector("Left", "Right", "Forward", "Back")
		
	direction = (head.transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()
	if is_on_floor():
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = lerp(
				velocity.x,
				0.0,
				delta * 7.0
			)
			
			velocity.z = lerp(
				velocity.z,
				0.0,
				delta * 7.0
			)
	else:
		velocity.x = lerp(
			velocity.x,
			direction.x * SPEED,
			delta * 3.0
		)
		
		velocity.z = lerp(
			velocity.z,
			direction.z * SPEED,
			delta * 3.0
		)
	
	# Dynamic FOV
	var ground_velocity = Vector2(
		velocity.x,
		velocity.z
	).length()
	
	var fov_clamp = clamp(
		ground_velocity - WALK_SPEED,
		0.0,
		SPRINT_SPEED - WALK_SPEED
	)
	
	var target_FOV = FOV + FOV_CHANGE * fov_clamp
	
	timeBob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(timeBob)
	
	if not _snap_up_stairs_check(delta):
		StateHandler()
		move_and_slide()
		_snap_down_to_stairs_check()
	
func _snap_down_to_stairs_check() -> void:
	var did_snap := false
	var floor_below : bool = %StairsBelow.is_colliding() and not is_surface_too_step(%StairsBelow.get_collision_normal())
	var was_on_floor_last_frame = Engine.get_physics_frames() - _last_frame_was_on_floor == 1
	if not is_on_floor() and velocity.y <= 0 and (was_on_floor_last_frame or _snapped_to_stairs_last_frame) and floor_below:
		var body_test_result = PhysicsTestMotionResult3D.new()
		if _run_body_test_too_motion(self.global_transform, Vector3(0, -MAX_STEP_HEIGHT, 0), body_test_result):
			var translate_y = body_test_result.get_travel().y
			self.position.y += translate_y
			apply_floor_snap()
			did_snap = true
	_snapped_to_stairs_last_frame = did_snap

func _snap_up_stairs_check(delta) -> bool:
	if not is_on_floor() and not _snapped_to_stairs_last_frame: return false

	if self.velocity.y > 0 or (self.velocity * Vector3(1,0,1)).length() == 0: return false
	var expected_move_motion = self.velocity * Vector3(1,0,1) * delta
	var step_pos_with_clearance = self.global_transform.translated(expected_move_motion + Vector3(0, MAX_STEP_HEIGHT * 2, 0))

	var down_check_result = KinematicCollision3D.new()
	if (self.test_move(step_pos_with_clearance, Vector3(0,-MAX_STEP_HEIGHT*2,0), down_check_result)
	and (down_check_result.get_collider().is_class("StaticBody3D") or down_check_result.get_collider().is_class("CSGShape3D"))):
		var step_height = ((step_pos_with_clearance.origin + down_check_result.get_travel()) - self.global_position).y

		if step_height > MAX_STEP_HEIGHT or step_height <= 0.01 or (down_check_result.get_position() - self.global_position).y > MAX_STEP_HEIGHT: return false
		%StairsAhead.global_position = down_check_result.get_position() + Vector3(0,MAX_STEP_HEIGHT,0) + expected_move_motion.normalized() * 0.1
		%StairsAhead.force_raycast_update()
		if %StairsAhead.is_colliding() and not is_surface_too_step(%StairsAhead.get_collision_normal()):
			self.global_position = step_pos_with_clearance.origin + down_check_result.get_travel()
			apply_floor_snap()
			_snapped_to_stairs_last_frame = true
			return true
	return false

func StateHandler():
	if direction.length() <= 0.01:
		state = StateMovement.idle
	elif !is_on_floor():
		state = StateMovement.air
	elif direction.length() >= 0.01:
		var forward = -head.global_transform.basis.z
		var movement_direction = direction.normalized()

		if Input.is_action_pressed("Sprint") and movement_direction.dot(forward) > 0.99:
			state = StateMovement.run
		else:
			state = StateMovement.walk

func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	
	pos.y = sin(time * frequency) * amplitude
	pos.x = cos(time * frequency / 2) * amplitude
	
	return pos

func is_surface_too_step(normal : Vector3) -> bool:
	return normal.angle_to(Vector3.UP) > self.floor_max_angle

func _run_body_test_too_motion(from : Transform3D, motion : Vector3, result = null) -> bool:
	if not result: result = PhysicsTestMotionParameters3D.new()
	var params = PhysicsTestMotionParameters3D.new()
	params.from = from
	params.motion = motion
	return PhysicsServer3D.body_test_motion(self.get_rid(), params, result)
