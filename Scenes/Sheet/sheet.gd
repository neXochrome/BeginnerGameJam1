extends CSGBox3D

# Variables
var step := 0
var reading := false

# Functions
func _ready() -> void:
	GameManager.task_manager.finished.connect(_on_tasks_finished)

func Aim():
	if GameManager.task_manager.is_in_progress("read"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if reading or not GameManager.task_manager.is_in_progress("read"):
		return
	reading = true 
	NotAim()
	GameManager.player_locked = true
	GameManager.task_manager.objective.text = "Read the note (1/1)"
	GameManager.paper.Display()
	
func _process(_delta: float) -> void:
	if reading and Input.is_action_just_pressed("Backspace"):
		GameManager.paper.NotDisplay()
		GameManager.player_locked = false
		reading = false
		GameManager.task_manager.to_do("read")
	
func _on_tasks_finished():
	step += 1
	if step == 4:
		GameManager.task_manager.set_tasks([
			{"action": "read", "text": "Read the note", "total": 1}
		])
		
