extends StaticBody3D
# Nodes References
@onready var ringing: AudioStreamPlayer3D = $Ringing
@onready var pickup: AudioStreamPlayer3D = $Pickup
@onready var sm_psxh_phone_handset_2: Node3D = $SM_PSXH_Phone_Handset2

# variables
@export var sentences: Array[String] = [
	"You : Hello ! (Space to continue...)",
	"Mom : Son, I will be home late tonight",
	"Mom : So, I want you to do some chores",
	"Mom : First, Don't open the door to anyone else but me",
	"Mom : I would like to avoid what happened last time",
	"You : But you had told me not to open the door to anyone",
	"You : that’s what I did",
	"Mom : Anyways...",
	"Mom : Second, Clean the house and put the trash in the bin",
	"You : And when I am hungry",
	"Mom : You’re always hungry, aren’t you?",
	"Mom : I left a slice of pizza in the kitchen",
	"Mom : Once you’re finished, you can have it",
	"Mom : but before eating, clean the dirty plates",
	"You : Alright mom, love you",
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
	sm_psxh_phone_handset_2.visible = false
	NotAim()
	GameManager.dialogue.StartDialogue(sentences)
	GameManager.task_manager.objective.text = "Answer the phone (1/1)"

	await GameManager.dialogue.ended
	GameManager.task_manager.to_do("phone")
	pickup.play()
	sm_psxh_phone_handset_2.visible = true
	
func _on_tasks_finished():
	step += 1
	if step == 1:
		ringing.play()
		GameManager.task_manager.set_tasks([
			{"action": "phone", "text": "Answer the phone", "total": 1}
		])
		
	
