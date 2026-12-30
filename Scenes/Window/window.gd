extends Node3D

var is_opened = false
@onready var swinging_door_right_pivot: Node3D = $Swinging_Door_Right_pivot
@onready var swinging_door_left_pivot: Node3D = $Swinging_Door_Left_pivot
@onready var open: AudioStreamPlayer3D = $Open
@onready var close: AudioStreamPlayer3D = $Close

# Functions
func _ready() -> void:
	pass

func Aim():
	GameManager.crosshair.Display()

func NotAim():
	GameManager.crosshair.NotDisplay()
	
func Interact():
	is_opened = not is_opened
	var angle := deg_to_rad(90) if is_opened else 0.0
	create_tween().tween_property(swinging_door_right_pivot, "rotation:y", angle, 0.5)
	create_tween().tween_property(swinging_door_left_pivot, "rotation:y", -angle, 0.5)
	open.play()
	
	if not is_opened:
		close.play()
	
func _on_tasks_finished():
	pass
