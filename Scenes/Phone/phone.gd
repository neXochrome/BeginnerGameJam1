extends StaticBody3D

# Nodes References
@export var sentences: Array[String] = [
	"Hello, My Friend (Space to continue...)",
	"How are you (Space to continue...)",
	"Goodbye (Space to continue...)"
]

func Aim():
	GameManager.crosshair.Display()

func NotAim():
	GameManager.crosshair.NotDisplay()

# Functions
func Interact():
	if GameManager.task_manager.is_in_progress("phone"):
		GameManager.task_manager.to_do("phone")
		NotAim()
	
	GameManager.dialogue.StartDialogue(sentences)
