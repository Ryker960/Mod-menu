extends Node3D
## Wrist-mounted owner panel. In multiplayer, scene authority must be assigned by the server.
const ModLoader = preload("res://scripts/mod_loader.gd")

@export var left_hand: Node3D
@export var right_hand: Node3D
@export var player_body: CharacterBody3D
@export var owner_enabled: bool = true
@export var menu_button_action: StringName = &"menu"
@export var interact_action: StringName = &"xr_right_trigger"
@export var touch_distance: float = 0.09

var menu_open := true
var no_clip_enabled := false
var fly_enabled := false
var _mods_page := false
var _selected_mod_index := 0
var _menu_root: Node3D
var _status: Label3D
var _buttons: Array[Dictionary] = []
var _right_was_pressed := false
var _picker: FileDialog

func _ready() -> void:
	if left_hand == null:
		left_hand = get_parent() as Node3D
	if right_hand == null and get_parent() != null and get_parent().get_parent() != null:
		right_hand = get_parent().get_parent().get_node_or_null("RightHand") as Node3D
	if player_body == null:
		player_body = get_node_or_null("../../..") as CharacterBody3D
	_build_menu()
	_set_menu_visible(_is_owner() and menu_open)
	_apply_movement_modes()

func _is_owner() -> bool:
	if not owner_enabled:
		return false
	if multiplayer.has_multiplayer_peer():
		return is_multiplayer_authority()
	return true

func _process(_delta: float) -> void:
	if not _is_owner():
		_set_menu_visible(false)
		return
	if InputMap.has_action(menu_button_action) and Input.is_action_just_pressed(menu_button_action):
		menu_open = not menu_open
		_set_menu_visible(menu_open)
	if menu_open and right_hand != null:
		_check_right_hand_press()

func _build_menu() -> void:
	if is_instance_valid(_menu_root):
		_menu_root.queue_free()
	_buttons.clear()
	_menu_root = Node3D.new()
	_menu_root.name = "WristMenu"
	add_child(_menu_root)
	var panel_mesh_instance := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.34, 0.40, 0.012)
	panel_mesh_instance.mesh = panel_mesh
	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color(0.025, 0.045, 0.075, 0.97)
	panel_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel_mesh_instance.material_override = panel_material
	_menu_root.add_child(panel_mesh_instance)
	if _mods_page:
		_add_button("PREVIOUS MOD", Vector3(0, 0.075, -0.012), "prev_mod")
		_add_button("NEXT MOD", Vector3(0, 0.025, -0.012), "next_mod")
		_add_button("ENABLE / DISABLE", Vector3(0, -0.025, -0.012), "toggle_mod")
		_add_button("UNINSTALL MOD", Vector3(0, -0.075, -0.012), "uninstall_mod")
		_add_button("BACK", Vector3(0, -0.125, -0.012), "back")
	else:
		_add_button("NO CLIP", Vector3(0, 0.075, -0.012), "noclip")
		_add_button("FLY", Vector3(0, 0.025, -0.012), "fly")
		_add_button("IMPORT .PCK", Vector3(0, -0.025, -0.012), "import")
		_add_button("PREVIOUS MODEL", Vector3(0, -0.075, -0.012), "previous_model")
		_add_button("NEXT MODEL", Vector3(0, -0.125, -0.012), "next_model")
		_add_button("INSTALLED MODS", Vector3(0, -0.175, -0.012), "mods")
	_status = Label3D.new()
	_status.text = "GILLA OWNER PANEL"
	_status.font_size = 18
	_status.position = Vector3(0, 0.145, -0.012)
	_status.pixel_size = 0.00065
	_status.modulate = Color(0.5, 0.9, 1.0)
	_menu_root.add_child(_status)
	if _mods_page:
		_refresh_mod_status()
	else:
		_refresh_status()

func _add_button(caption: String, at: Vector3, action: String) -> void:
	var button := Area3D.new()
	button.name = action.capitalize() + "Button"
	button.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.29, 0.042, 0.04)
	collision.shape = shape
	button.add_child(collision)
	_menu_root.add_child(button)
	var label := Label3D.new()
	label.text = caption
	label.font_size = 19
	label.position = Vector3(0, 0, -0.023)
	label.pixel_size = 0.0006
	button.add_child(label)
	_buttons.append({"area": button, "action": action})

func _check_right_hand_press() -> void:
	var pressed := InputMap.has_action(interact_action) and Input.is_action_pressed(interact_action)
	if pressed and not _right_was_pressed:
		for item in _buttons:
			var area: Area3D = item["area"]
			var local_hand := area.to_local(right_hand.global_position)
			if absf(local_hand.x) <= 0.15 and absf(local_hand.y) <= 0.027 and absf(local_hand.z) <= touch_distance:
				_run_action(String(item["action"]))
				break
	_right_was_pressed = pressed

func _run_action(action: String) -> void:
	match action:
		"noclip":
			no_clip_enabled = not no_clip_enabled
			_apply_movement_modes()
			_refresh_status()
		"fly":
			fly_enabled = not fly_enabled
			_apply_movement_modes()
			_refresh_status()
		"import":
			_open_mod_picker()
		"previous_model":
			_cycle_model(-1)
		"next_model":
			_cycle_model(1)
		"mods":
			_mods_page = true
			_selected_mod_index = 0
			_build_menu()
		"prev_mod":
			_change_selected_mod(-1)
		"next_mod":
			_change_selected_mod(1)
		"toggle_mod":
			_toggle_selected_mod()
		"uninstall_mod":
			_uninstall_selected_mod()
		"back":
			_mods_page = false
			_build_menu()

func _cycle_model(direction: int) -> void:
	if player_body != null and player_body.has_method("cycle_player_model"):
		_status.text = player_body.cycle_player_model(direction)
	else:
		_status.text = "PLAYER MODEL SYSTEM NOT FOUND"

func _apply_movement_modes() -> void:
	if player_body == null:
		return
	player_body.set_meta("gilla_fly_enabled", fly_enabled)
	player_body.set_meta("gilla_noclip_enabled", no_clip_enabled)

func _open_mod_picker() -> void:
	if _picker == null:
		_picker = FileDialog.new()
		_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		_picker.access = FileDialog.ACCESS_FILESYSTEM
		_picker.add_filter("*.pck", "Godot resource pack")
		_picker.file_selected.connect(_install_mod)
		add_child(_picker)
	_picker.popup_centered_ratio(0.75)

func _install_mod(path: String) -> void:
	_status.text = ModLoader.install_pck(path)

func _change_selected_mod(direction: int) -> void:
	var entries := ModLoader.get_mod_entries()
	if entries.is_empty():
		_status.text = "NO MODS INSTALLED"
		return
	_selected_mod_index = posmod(_selected_mod_index + direction, entries.size())
	_refresh_mod_status()

func _toggle_selected_mod() -> void:
	var entries := ModLoader.get_mod_entries()
	if entries.is_empty():
		_status.text = "NO MODS INSTALLED"
		return
	var entry: Dictionary = entries[_selected_mod_index]
	_status.text = ModLoader.set_mod_enabled(String(entry["name"]), not bool(entry["enabled"]))
	_refresh_mod_status()

func _uninstall_selected_mod() -> void:
	var entries := ModLoader.get_mod_entries()
	if entries.is_empty():
		_status.text = "NO MODS INSTALLED"
		return
	var entry: Dictionary = entries[_selected_mod_index]
	_status.text = ModLoader.uninstall_mod(String(entry["name"]))
	_selected_mod_index = 0
	_refresh_mod_status()

func _refresh_mod_status() -> void:
	if _status == null:
		return
	var entries := ModLoader.get_mod_entries()
	if entries.is_empty():
		_status.text = "MOD MANAGER\nNO MODS INSTALLED"
		return
	_selected_mod_index = clampi(_selected_mod_index, 0, entries.size() - 1)
	var entry: Dictionary = entries[_selected_mod_index]
	_status.text = "MOD %d/%d\n%s\n%s" % [
		_selected_mod_index + 1,
		entries.size(),
		String(entry["name"]),
		"ENABLED" if bool(entry["enabled"]) else "DISABLED"
	]

func _refresh_status() -> void:
	if _status == null:
		return
	_status.text = "GILLA OWNER PANEL\nNO CLIP: %s   FLY: %s\nTOUCH BUTTON WITH RIGHT HAND" % [
		"ON" if no_clip_enabled else "OFF",
		"ON" if fly_enabled else "OFF"
	]

func _set_menu_visible(value: bool) -> void:
	if _menu_root != null:
		_menu_root.visible = value
