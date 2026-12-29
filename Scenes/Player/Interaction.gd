extends RayCast3D

var hit = null

func _physics_process(_delta):
	if GameManager.dialogue.is_active():
		return
		
	if is_colliding() and get_collider().is_in_group("Interaction"):
		hit = get_collider()
		hit.Aim()
	elif is_instance_valid(hit):
		hit.NotAim()
		hit = null
		
	if Input.is_action_just_pressed("Action") and is_instance_valid(hit):
		if get_collider().is_in_group("Usable"):
			hit.Interact()
