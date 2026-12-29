@tool
extends EditorPlugin

const AxisSnapGizmo = preload("res://addons/axis_snap/axis_snap_gizmo.gd")

var previous_rotations: Dictionary = {}
var previous_camera_state: Dictionary = {}

var gizmo_plugin: EditorNode3DGizmoPlugin
var dock: EditorDock

var settings := {
	"snap_enabled": true,
	"snap_x": 0.5,
	"snap_y": 0.5,
	"snap_z": 1.0
}


func _enter_tree() -> void:
	_create_settings_dock()

	gizmo_plugin = AxisSnapGizmo.new(settings, get_undo_redo())
	add_node_3d_gizmo_plugin(gizmo_plugin)

	set_process(true)


func _exit_tree() -> void:
	set_process(false)

	previous_camera_state.clear()
	previous_rotations.clear()

	if gizmo_plugin:
		remove_node_3d_gizmo_plugin(gizmo_plugin)
		gizmo_plugin = null

	if dock:
		remove_dock(dock)
		dock.queue_free()
		dock = null


# --------------------------------------------------
# SETTINGS DOCK
# --------------------------------------------------

func _create_settings_dock() -> void:
	dock = EditorDock.new()
	dock.title = "AxisSnap Settings"
	dock.default_slot = EditorDock.DOCK_SLOT_RIGHT_UL

	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(220, 200)
	dock.add_child(panel)

	var title := Label.new()
	title.text = "AXISSNAP SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(title)

	panel.add_child(HSeparator.new())

	var toggle := CheckBox.new()
	toggle.text = "Enable Custom Snapping"
	toggle.button_pressed = settings["snap_enabled"]

	toggle.toggled.connect(func(enabled: bool):
		settings["snap_enabled"] = enabled
	)

	panel.add_child(toggle)
	panel.add_child(HSeparator.new())

	_add_axis_setting(panel, "X Axis", "snap_x")
	_add_axis_setting(panel, "Y Axis", "snap_y")
	_add_axis_setting(panel, "Z Axis", "snap_z")

	panel.add_child(HSeparator.new())

	var info := Label.new()
	info.text = "Global grid increments (metres)"
	panel.add_child(info)

	add_dock(dock)
	dock.make_visible()


func _add_axis_setting(
	parent: VBoxContainer,
	axis_name: String,
	setting_name: String
) -> void:
	var container := VBoxContainer.new()

	var label := Label.new()
	label.text = axis_name
	container.add_child(label)

	var spin := SpinBox.new()
	spin.min_value = 0.001
	spin.max_value = 1000.0
	spin.step = 0.001
	spin.value = settings[setting_name]
	spin.allow_greater = true

	spin.value_changed.connect(func(value: float):
		settings[setting_name] = value
	)

	container.add_child(spin)
	parent.add_child(container)


# --------------------------------------------------
# EDITOR REFRESH
# --------------------------------------------------

func _process(_delta: float) -> void:
	_refresh_object_rotation()
	_refresh_camera()


# --------------------------------------------------
# OBJECT ROTATION REFRESH
# --------------------------------------------------

func _refresh_object_rotation() -> void:
	var selected_nodes := get_editor_interface().get_selection().get_selected_nodes()

	for node in selected_nodes:
		if not node is Node3D:
			continue

		var id := node.get_instance_id()

		var current_rotation: Quaternion = (
			node.global_basis
			.orthonormalized()
			.get_rotation_quaternion()
		)

		if not previous_rotations.has(id):
			previous_rotations[id] = current_rotation
			continue

		var previous: Quaternion = previous_rotations[id]

		if not previous.is_equal_approx(current_rotation):
			node.update_gizmos()
			previous_rotations[id] = current_rotation

	for id in previous_rotations.keys():
		var still_selected := false

		for node in selected_nodes:
			if node is Node3D and node.get_instance_id() == id:
				still_selected = true
				break

		if not still_selected:
			previous_rotations.erase(id)


# --------------------------------------------------
# CAMERA / VIEWPORT REFRESH
# --------------------------------------------------

func _refresh_camera() -> void:
	var viewport := EditorInterface.get_editor_viewport_3d(0)

	if viewport == null:
		return

	var camera := viewport.get_camera_3d()

	if camera == null:
		return

	var current_state := {
		"transform": camera.global_transform,
		"fov": camera.fov,
		"size": camera.size,
		"projection": camera.projection,
		"viewport_size": viewport.get_visible_rect().size
	}

	if current_state == previous_camera_state:
		return

	previous_camera_state = current_state.duplicate(true)

	var selected_nodes := get_editor_interface().get_selection().get_selected_nodes()

	for node in selected_nodes:
		if node is Node3D:
			node.update_gizmos()
