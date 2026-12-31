extends Control

@onready var cursor_empty: Sprite2D = $CursorEmpty
@onready var cursor_full: Sprite2D = $CursorFull
@onready var label: Label = $Label


func _ready() -> void:
	NotDisplay()
	
func Display():
	cursor_full.visible = true
	cursor_empty.visible = false
	label.visible = true
	
func NotDisplay():
	cursor_full.visible = false
	cursor_empty.visible = true
	label.visible = false
