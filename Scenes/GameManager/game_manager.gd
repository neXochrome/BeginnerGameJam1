extends Node

@onready var dialogue: Control = $DialogueManager
@onready var task_manager: Control = $TaskManager
@onready var crosshair: Control = $Crosshair

var player_locked := false
