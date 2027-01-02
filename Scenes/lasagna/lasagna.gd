extends StaticBody3D

# Nodes References
@onready var eat_timer: Timer = $EatTimer
@onready var pizza_slice: Node3D = $"Node3D/Pizza Slice"

# Variables
var step := 0
var eating := false

# Functions
func _ready() -> void:
	pizza_slice.visible = true
	GameManager.task_manager.finished.connect(_on_tasks_finished)

func Aim():
	if GameManager.task_manager.is_in_progress("eat"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if eating or not GameManager.task_manager.is_in_progress("eat"):
		return
	eating = true 
	NotAim()
	GameManager.player_locked = true
	GameManager.task_manager.objective.text = "Eat the food on the table (1/1)"
	eat_timer.start()
	GameManager.fill_bar(eat_timer.wait_time)
	
func _on_tasks_finished():
	step += 1
	if step == 2:
		GameManager.task_manager.set_tasks([
			{"action": "eat", "text": "Eat the food on the table", "total": 1}
		])

func _on_timer_timeout() -> void:
	GameManager.player_locked = false 
	GameManager.task_manager.to_do("eat")
	NotAim()
	pizza_slice.visible = false
