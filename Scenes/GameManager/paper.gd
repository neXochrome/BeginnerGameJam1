extends Control

@onready var image: Sprite2D = $Image


func _ready() -> void:
	NotDisplay()
	
func Display():
	image.visible = true
	
func NotDisplay():
	image.visible = false
