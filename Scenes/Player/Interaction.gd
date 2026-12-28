extends RayCast3D

func _physics_process(_delta):
	if GameManager.dialogue.is_active():
		return
		
	if is_colliding() and Input.is_action_just_pressed("Interact"):
		var hit = get_collider()
		if hit.is_in_group("Interactibles"):
			hit.interact()
