extends StaticBody3D

@onready var pivot: Node3D = get_parent()

var is_opened = false

func Aim():
	GameManager.crosshair.Display()

func NotAim():
	GameManager.crosshair.NotDisplay()
	
func Interact():
	is_opened = not is_opened
	var angle := deg_to_rad(90) if is_opened else 0.0
	create_tween().tween_property(pivot, "rotation:y", angle, 0.5)
	
	if GameManager.task_manager.is_in_progress("door"):
		GameManager.task_manager.to_do("door")
		NotAim()
	
