@tool
extends EditorScript

# GLB LOCATION
const SOURCE_SCENE = "res://Scenes/Props/Items/KitchenProps/sketchfab_model.tscn"

# WHERE EXTRACTED SCENES WILL BE SAVED
const OUTPUT_DIR = "res://Scenes/Props/Items/KitchenProps/"



func _run():

	print("Starting asset extraction...")

	# Load original GLB
	var packed_source = load(SOURCE_SCENE) as PackedScene

	if packed_source == null:
		push_error("Could not load GLB!")
		return

	var source_root = packed_source.instantiate()

	# Create output directory
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)

	var count = 0

	# Extract every top-level object
	for branch in source_root.get_children():

		var asset_name = str(branch.name).to_lower()
		asset_name = asset_name.replace(" ", "_")
		asset_name = asset_name.replace("-", "_")

		var output_path = OUTPUT_DIR.path_join(
			asset_name + ".tscn"
		)

		# Make the extracted branch its own scene root
		# Reset the asset's position, rotation and scale
		if branch is Node3D:
			branch.transform = Transform3D.IDENTITY

		branch.owner = null

		# Assign ownership to all descendants
		_set_owner_recursive(branch, branch)

		# Create independent scene
		var new_scene = PackedScene.new()

		var pack_error = new_scene.pack(branch)

		if pack_error != OK:
			push_error("Failed to pack: " + asset_name)
			continue

		# Save scene
		var save_error = ResourceSaver.save(
			new_scene,
			output_path
		)

		if save_error == OK:
			print("Extracted: ", asset_name)
			count += 1
		else:
			push_error("Failed to save: " + asset_name)

	source_root.free()

	# Refresh Godot filesystem
	EditorInterface.get_resource_filesystem().scan()

	print("--------------------------------")
	print("EXTRACTION COMPLETE!")
	print("Total assets extracted: ", count)
	print("--------------------------------")


func _set_owner_recursive(node: Node, scene_root: Node):

	for child in node.get_children():

		child.owner = scene_root

		_set_owner_recursive(child, scene_root)
