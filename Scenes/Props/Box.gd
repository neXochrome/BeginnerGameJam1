extends CSGBox3D

func Aim():
	GameManager.crosshair.Display()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if GameManager.task_manager.is_in_progress("trash"):
			GameManager.task_manager.to_do("trash")
			NotAim()
			queue_free()
