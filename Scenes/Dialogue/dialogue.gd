extends Control

# Node References
@onready var text: Label = $Text
@onready var timer: Timer = $Timer

# Variables
var dialogue_array : Array = [
	""
]
var dialogue_index : int = 0:
	set(value):
		dialogue_index = value
		
		text.visible_characters = -1

# Functions
func _ready() -> void:
	text.text = ""
	timer.timeout.connect(_animate_label)
	
func _animate_label():
	if dialogue_index >= dialogue_array.size():
		text.text = ""
		return
	
	text.text = dialogue_array[dialogue_index]
	text.visible_characters += 1
	
	if text.visible_ratio == 1:
		dialogue_index += 1
	else:
		timer.start()
	
func _input(event) -> void:
	if Input.is_action_just_pressed("Continue"):
		_animate_label()
