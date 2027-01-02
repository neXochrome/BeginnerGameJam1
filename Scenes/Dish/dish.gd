extends StaticBody3D

# Nodes References
@onready var not_dished: Node3D = $NotDished
@onready var dished: Node3D = $Dished
@onready var dish_timer: Timer = $DishTimer

# Variables
var step := 0
var dishes := false

# Functions
func _ready() -> void:
	not_dished.visible = true
	dished.visible = false
	GameManager.task_manager.finished.connect(_on_tasks_finished)

func Aim():
	if GameManager.task_manager.is_in_progress("dish"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if dishes or not GameManager.task_manager.is_in_progress("dish"):
		return
	dishes = true 
	NotAim()
	GameManager.player_locked = true
	GameManager.task_manager.objective.text = "Clear out the plates on sale (1/1)"
	dish_timer.start()
	GameManager.fill_bar(dish_timer.wait_time)
	
func _on_tasks_finished():
	step += 1
	if step == 3:
		GameManager.task_manager.set_tasks([
			{"action": "dish", "text": "Clear out the plates on sale", "total": 1}
		])

func _on_timer_timeout() -> void:
	GameManager.player_locked = false 
	GameManager.task_manager.to_do("dish")
	NotAim()
	_clear_dishes()
	
func _clear_dishes():
	not_dished.visible = false
	dished.visible = true
