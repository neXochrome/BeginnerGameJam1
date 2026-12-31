extends CSGBox3D

@onready var audio: AudioStreamPlayer3D = $Audio
var busy := false

func Aim():
	if GameManager.task_manager.is_in_progress("Clean"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if busy or not GameManager.task_manager.is_in_progress("Clean"):
		return
	busy = true
	NotAim()
	GameManager.player_locked = true
	await GameManager.fill_bar(1.5)      
	GameManager.player_locked = false
	GameManager.task_manager.to_do("Clean")
	hide()
	use_collision = false
	audio.play()
	await audio.finished
	queue_free()
