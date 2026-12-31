extends StaticBody3D

var busy := false

func Aim():
	if GameManager.task_manager.is_in_progress("trash"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()
	
func Interact():
	if busy or not GameManager.task_manager.is_in_progress("trash"):
		return
	busy = true
	NotAim()
	GameManager.player_locked = true
	await GameManager.fill_bar(3.0)
	GameManager.player_locked = false
	GameManager.task_manager.to_do("trash")
