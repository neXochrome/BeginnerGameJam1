class_name player
extends CharacterBody3D


var SPEED = 0.0
var SENSITIVITY = 0.005
const SPRINT_SPEED = 8.0
const WALK_SPEED = 2.5

const frequency = 2.0
const amplitude = 0.08
var timeBob = 0.0

@onready var head: Node3D = $Head
@onready var camera_3d: Camera3D = $Head/Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	if Dialogue.is_active():
		return
		
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera_3d.rotate_x(-event.relative.y * SENSITIVITY)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-40), deg_to_rad(60))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var input_dir = Vector2.ZERO
	if not Dialogue.is_active():
		input_dir = Input.get_vector("Left", "Right", "Forward", "Back")
	var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = 0
		velocity.z = 0
		
	# Sprint
	if Input.is_action_pressed("Sprint"):
		SPEED = SPRINT_SPEED
	else :
		SPEED = WALK_SPEED
		
	#Headbob
	timeBob += delta * velocity.length() * float(is_on_floor())
	camera_3d.transform.origin = _headbob(timeBob)

	move_and_slide()
	
func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * frequency) * amplitude
	pos.x = cos(time * frequency / 2) * amplitude
	return pos
	
func _stoping_movement():
	SPEED = 0
	SENSITIVITY = 0
	
