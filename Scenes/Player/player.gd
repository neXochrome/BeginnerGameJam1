extends CharacterBody3D

# Nodes References
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

# Variables
var SPEED: float = 0.0
var direction = Vector3.ZERO
var input_direction := Vector2.ZERO

var SENSITIVITY = 0.002

# Toggles
var mouse_captured := true

# FOV
var FOV = 75.0
var FOV_CHANGE = 5.0

# Movement Speeds
var WALK_SPEED = 2.5
var SPRINT_SPEED = 5.0
var AIR_SPEED = 2.0

# Headbob
const frequency = 2.0
const amplitude = 0.08

var timeBob = 0.0
var camera_base_position: Vector3

# Movement States
enum StateMovement {
	idle,
	walk,
	run,
	air
}

var state = StateMovement.idle


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	camera_base_position = camera.position
	camera.fov = FOV


func _unhandled_input(event: InputEvent) -> void:

	# Toggle mouse capture with ESC
	if event.is_action_pressed("ui_cancel"):
		mouse_captured = !mouse_captured

		if mouse_captured:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

		return

	# Capture mouse again when clicking
	if event is InputEventMouseButton:
		if event.pressed and not mouse_captured:
			mouse_captured = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	# Mouse Look
	if GameManager.dialogue.is_active():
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
	if GameManager.dialogue.is_active() or not mouse_captured:
		return
	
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
	
	# Movement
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
	
	camera.fov = lerp(
		camera.fov,
		target_FOV,
		delta * 8.0
	)
	
	# Headbob
	timeBob += delta * ground_velocity * float(is_on_floor())
	
	camera.position = camera_base_position + _headbob(timeBob)
	
	# Apply Movement
	move_and_slide()


func StateHandler() -> void:
	if not is_on_floor():
		state = StateMovement.air
		
	elif input_direction.length() < 0.01:
		state = StateMovement.idle
		
	elif Input.is_action_pressed("Sprint") and input_direction.y < -0.1:
		state = StateMovement.run
		
	else:
		state = StateMovement.walk


func _headbob(time: float) -> Vector3:
	var pos = Vector3.ZERO
	
	pos.y = sin(time * frequency) * amplitude
	pos.x = cos(time * frequency / 2) * amplitude
	
	return pos
