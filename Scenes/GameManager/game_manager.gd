extends Node

@onready var dialogue: Control = $DialogueManager
@onready var task_manager: Control = $TaskManager
@onready var crosshair: Control = $Crosshair
@onready var progress: ProgressBar = $Progress
@onready var paper: Control = $Paper

var player_locked := false

func _ready() -> void:
	paper.image.hide()
	progress.hide()

func fill_bar(duration: float):
	progress.value = 0
	progress.show()
	var tween := create_tween()
	tween.tween_property(progress, "value", progress.max_value, duration)
	await tween.finished
	progress.hide()
