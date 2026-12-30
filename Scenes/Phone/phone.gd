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
	if not GameManager.task_manager.is_in_progress("phone"):
		return
	ringing.stop()
	pickup.play()
	NotAim()
	GameManager.task_manager.to_do("phone")
	GameManager.dialogue.StartDialogue(sentences)
	
func _on_tasks_finished():
	step += 1
	if step == 1:
		ringing.play()
		GameManager.task_manager.set_tasks([
			{"action": "phone", "text": "Answer the phone", "total": 1}
		])
		
	
