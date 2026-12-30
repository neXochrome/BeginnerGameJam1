extends CSGBox3D

@onready var audio: AudioStreamPlayer3D = $Audio

func Aim():
	if GameManager.task_manager.is_in_progress("trash"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if GameManager.task_manager.is_in_progress("trash"):
			GameManager.task_manager.to_do("trash")
			NotAim()
			hide()                
			use_collision = false
			audio.play()
			await audio.finished  
			queue_free()
