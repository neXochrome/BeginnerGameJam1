extends StaticBody3D

# Nodes References
@export var sentences: Array[String] = [
	"Hello, My Friend (Space to continue...)",
	"How are you (Space to continue...)",
	"Goodbye (Space to continue...)"
]

# Functions
func interact():
	GameManager.dialogue.StartDialogue(sentences)
