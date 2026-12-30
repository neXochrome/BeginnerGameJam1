extends StaticBody3D


@onready var window = get_parent().get_parent()

func Aim():
	window.Aim()

func NotAim():
	window.NotAim()

func Interact():
	window.Interact()
