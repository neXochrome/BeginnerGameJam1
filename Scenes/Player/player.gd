extends CharacterBody3D

# Nodes References
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

# Variables
var SPEED
var direction = Vector3.ZERO
var input_direction := Vector2.ZERO
var SENSITIVITY = 0.002
var FOV = 75.0
var FOV_CHANGE = 5.0
var WALK_SPEED = 2.5
var SPRINT_SPEED = 5
var AIR_SPEED = 2

const frequency = 2.0
const amplitude = 0.08
var timeBob = 0.0

enum StateMovement {
	idle,
	walk,
	run,
	air
}

var state = StateMovement.idle

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _unhandled_input(event: InputEvent) -> void:
	if GameManager.dialogue.is_active():
		return
	
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-40), deg_to_rad(60))

func _physics_process(delta: float) -> void:
	if GameManager.dialogue.is_active():
		return
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	match state:
		StateMovement.idle:
			SPEED = 0.0
		StateMovement.walk:
			SPEED = WALK_SPEED
		StateMovement.run:
			SPEED = SPRINT_SPEED
		StateMovement.air:
			SPEED = AIR_SPEED

	if not GameManager.dialogue.is_active():
		input_direction = Input.get_vector("Left", "Right", "Forward", "Back")
		
	direction = (head.transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()
	if is_on_floor():
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = lerp(velocity.x, direction.x * SPEED, delta * 7.0)
			velocity.z = lerp(velocity.z, direction.z * SPEED, delta * 7.0)
	else :
		velocity.x = lerp(velocity.x, direction.x * SPEED, delta * 3.0)
		velocity.z = lerp(velocity.z, direction.z * SPEED, delta * 3.0)
	
	var ground_velocity = velocity.length()
	var fov_clamp = clamp(ground_velocity - WALK_SPEED, 0.0, SPRINT_SPEED - WALK_SPEED)
	var target_FOV = FOV + FOV_CHANGE * fov_clamp
	camera.fov = lerp(camera.fov, target_FOV, delta * 8.0)
	
	timeBob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(timeBob)
		
	StateHandler()
	move_and_slide()
	
func StateHandler():
	if direction.length() <= 0.01:
		state = StateMovement.idle
	if direction.length() >= 0.01 and !Input.is_action_pressed("Sprint"):
		state = StateMovement.walk
	if direction.length() >= 0.01 and Input.is_action_pressed("Sprint") and Input.is_action_pressed("Forward"):
		state = StateMovement.run
	if !is_on_floor():
		state = StateMovement.air
		
func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * frequency) * amplitude
	pos.x = cos(time * frequency / 2) * amplitude
	return pos
