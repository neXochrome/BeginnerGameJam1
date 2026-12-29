@tool
extends EditorNode3DGizmoPlugin

var settings: Dictionary
var undo_redo: EditorUndoRedoManager

const GIZMO_PIXEL_SIZE: float = 100.0

var starting_positions: Dictionary = {}


# --------------------------------------------------
# INITIALIZATION
# --------------------------------------------------

func _init(
	shared_settings: Dictionary,
	editor_undo_redo: EditorUndoRedoManager
) -> void:

	settings = shared_settings
	undo_redo = editor_undo_redo

	create_material("x_axis", Color.RED)
	create_material("y_axis", Color.GREEN)
	create_material("z_axis", Color.BLUE)

	create_handle_material("handles")


func _get_gizmo_name() -> String:
	return "AxisSnap"


func _has_gizmo(node: Node3D) -> bool:
	return true


func _get_priority() -> int:
	return -2


# --------------------------------------------------
# CONSTANT SCREEN SIZE
# --------------------------------------------------

func get_gizmo_world_size(
	camera: Camera3D,
	position: Vector3
) -> float:

	var viewport_height := camera.get_viewport().get_visible_rect().size.y

	if viewport_height <= 0.0:
		return 1.0

	if camera.projection == Camera3D.PROJECTION_PERSPECTIVE:
		var distance := camera.global_position.distance_to(position)

		var visible_height := (
			2.0
			* distance
			* tan(deg_to_rad(camera.fov) * 0.5)
		)

		return visible_height * GIZMO_PIXEL_SIZE / viewport_height

	return camera.size * GIZMO_PIXEL_SIZE / viewport_height


# --------------------------------------------------
# DRAW GIZMO
# --------------------------------------------------

func _redraw(gizmo: EditorNode3DGizmo) -> void:

	gizmo.clear()

	if not gizmo.is_selected():
		return

	var node := gizmo.get_node_3d()

	var camera := EditorInterface.get_editor_viewport_3d(0).get_camera_3d()

	if camera == null:
		return

	var handle_length := get_gizmo_world_size(
		camera,
		node.global_position
	)

	var inverse_basis := node.global_basis.inverse()

	var x_axis := inverse_basis * Vector3.RIGHT * handle_length
	var y_axis := inverse_basis * Vector3.UP * handle_length
	var z_axis := inverse_basis * Vector3.BACK * handle_length

	gizmo.add_lines(
		PackedVector3Array([Vector3.ZERO, x_axis]),
		get_material("x_axis", gizmo)
	)

	gizmo.add_lines(
		PackedVector3Array([Vector3.ZERO, y_axis]),
		get_material("y_axis", gizmo)
	)

	gizmo.add_lines(
		PackedVector3Array([Vector3.ZERO, z_axis]),
		get_material("z_axis", gizmo)
	)

	gizmo.add_handles(
		PackedVector3Array([x_axis, y_axis, z_axis]),
		get_material("handles", gizmo),
		PackedInt32Array([0, 1, 2])
	)


# --------------------------------------------------
# HANDLE INFORMATION
# --------------------------------------------------

func _get_handle_name(
	gizmo: EditorNode3DGizmo,
	handle_id: int,
	secondary: bool
) -> String:

	match handle_id:
		0:
			return "Move X"
		1:
			return "Move Y"
		2:
			return "Move Z"

	return "Unknown"


func _get_handle_value(
	gizmo: EditorNode3DGizmo,
	handle_id: int,
	secondary: bool
) -> Variant:

	return gizmo.get_node_3d().global_position


# --------------------------------------------------
# BEGIN DRAGGING
# --------------------------------------------------

func _begin_handle_action(
	gizmo: EditorNode3DGizmo,
	handle_id: int,
	secondary: bool
) -> void:

	var node := gizmo.get_node_3d()

	starting_positions[node.get_instance_id()] = node.global_position


# --------------------------------------------------
# DRAG HANDLE
# --------------------------------------------------

func _set_handle(
	gizmo: EditorNode3DGizmo,
	handle_id: int,
	secondary: bool,
	camera: Camera3D,
	screen_pos: Vector2
) -> void:

	var node := gizmo.get_node_3d()
	var instance_id := node.get_instance_id()

	if not starting_positions.has(instance_id):
		return

	var initial_position: Vector3 = starting_positions[instance_id]

	var axis := Vector3.ZERO

	match handle_id:
		0:
			axis = Vector3.RIGHT
		1:
			axis = Vector3.UP
		2:
			axis = Vector3.BACK
		_:
			return

	var ray_origin := camera.project_ray_origin(screen_pos)
	var ray_direction := camera.project_ray_normal(screen_pos)

	var w := ray_origin - initial_position

	var a := axis.dot(axis)
	var b := axis.dot(ray_direction)
	var c := ray_direction.dot(ray_direction)
	var d := axis.dot(w)
	var e := ray_direction.dot(w)

	var denominator := a * c - b * b

	if absf(denominator) < 0.00001:
		return

	var axis_distance := (c * d - b * e) / denominator

	var handle_length := get_gizmo_world_size(
		camera,
		initial_position
	)

	var movement := axis_distance - handle_length

	# Independent relative snapping.

	var step := 1.0

	match handle_id:
		0:
			step = settings["snap_x"]
		1:
			step = settings["snap_y"]
		2:
			step = settings["snap_z"]

	if settings["snap_enabled"] and step > 0.0:
		movement = snappedf(movement, step)

	node.global_position = initial_position + axis * movement


# --------------------------------------------------
# UNDO / REDO
# --------------------------------------------------

func _commit_handle(
	gizmo: EditorNode3DGizmo,
	handle_id: int,
	secondary: bool,
	restore: Variant,
	cancel: bool
) -> void:

	var node := gizmo.get_node_3d()

	var old_position: Vector3 = restore
	var new_position := node.global_position

	if cancel:
		node.global_position = old_position
		starting_positions.erase(node.get_instance_id())
		return

	if old_position.is_equal_approx(new_position):
		starting_positions.erase(node.get_instance_id())
		return

	undo_redo.create_action("AxisSnap Move")

	undo_redo.add_do_property(
		node,
		"global_position",
		new_position
	)

	undo_redo.add_undo_property(
		node,
		"global_position",
		old_position
	)

	undo_redo.commit_action()

	starting_positions.erase(node.get_instance_id())
