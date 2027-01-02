extends StaticBody3D

@export var open_angle := 90.0

@onready var pivot: Node3D = get_parent()
@onready var open: AudioStreamPlayer3D = $Open
@onready var close: AudioStreamPlayer3D = $Close

var is_opened := false
var closed_angle := 0.0

func _ready() -> void:
	closed_angle = pivot.rotation.y

func Aim():
	GameManager.crosshair.Display()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	is_opened = not is_opened
	var angle := closed_angle
	if is_opened:
		angle = closed_angle + deg_to_rad(open_angle)
		open.play()
	else:
		close.play()
	create_tween().tween_property(pivot, "rotation:y", angle, 0.5)

	if GameManager.task_manager.is_in_progress("door"):
		GameManager.task_manager.to_do("door")
		NotAim()
		
