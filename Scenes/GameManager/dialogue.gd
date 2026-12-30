extends Control

# Node References
@onready var text: Label = $Text
@onready var timer: Timer = $Timer
@onready var type_sound: AudioStreamPlayer3D = $TypeSound

signal ended

# Variables
var dialogue_array : Array = []
var dialogue_index : int = 0:
	set(value):
		dialogue_index = value
		
		text.visible_characters = -1

# Functions
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.text = ""
	timer.timeout.connect(_animate_label)
	
func _animate_label():
	if dialogue_index >= dialogue_array.size():
		text.text = ""
		ended.emit()
		return
	
	text.text = dialogue_array[dialogue_index]
	text.visible_characters += 1
	
	if text.visible_characters > 0:
		type_sound.pitch_scale = randf_range(0.9, 1.0)
		type_sound.play()
	
	if text.visible_ratio == 1:
		dialogue_index += 1
	else:
		timer.start()
	
func _input(_event) -> void:
	if Input.is_action_just_pressed("Continue"):
		_animate_label()
		
func StartDialogue(sentences: Array):
	timer.stop()
	text.text = ""
	dialogue_array = sentences
	dialogue_index = 0
	_animate_label()
	
func is_active() -> bool:
	return text.text != ""
