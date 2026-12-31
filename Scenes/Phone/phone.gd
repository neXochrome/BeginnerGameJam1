extends StaticBody3D
# Nodes References
@onready var ringing: AudioStreamPlayer3D = $Ringing
@onready var pickup: AudioStreamPlayer3D = $Pickup

# variables
@export var sentences: Array[String] = [
	"Hello, My Friend (Space to continue...)",
	"How are you (Space to continue...)",
	"Goodbye (Space to continue...)"
]

var step := 0
var answered

# Functions
func _ready() -> void:
	GameManager.task_manager.finished.connect(_on_tasks_finished)

func Aim():
	if GameManager.task_manager.is_in_progress("phone"):
		GameManager.crosshair.Display()
	else:
		GameManager.crosshair.NotDisplay()

func NotAim():
	GameManager.crosshair.NotDisplay()

func Interact():
	if answered or not GameManager.task_manager.is_in_progress("phone"):
		return
	answered = true      
	ringing.stop()
	pickup.play()
	NotAim()
	GameManager.dialogue.StartDialogue(sentences)
	GameManager.task_manager.objective.text = "Answer the phone (1/1)"

	await GameManager.dialogue.ended
	GameManager.task_manager.to_do("phone")
	
func _on_tasks_finished():
	step += 1
	if step == 1:
		ringing.play()
		GameManager.task_manager.set_tasks([
			{"action": "phone", "text": "Answer the phone", "total": 1}
		])
		
	
