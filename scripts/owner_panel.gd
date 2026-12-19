extends Node3D
## Wrist-mounted owner menu scaffold for Godot 4.
const ModLoader = preload("res://scripts/mod_loader.gd")

@export var left_hand: Node3D
@export var right_hand: Node3D
@export var player_body: CharacterBody3D
@export var owner_enabled: bool = true
@export var menu_button_action: StringName = &"menu"

var menu_open := true
var no_clip_enabled := false
var fly_enabled := false
var _menu_root: Node3D
var _status: Label3D
var _buttons: Array[Dictionary] = []
var _right_was_pressed := false

func _ready() -> void:
	if left_hand == null:
		left_hand = get_parent() as Node3D
	if right_hand == null and get_parent() != null:
		right_hand = get_parent().get_parent().get_node_or_null("RightHand") as Node3D
	if player_body == null:
		player_body = get_node_or_null("../../..") as CharacterBody3D
	_build_menu()
	_set_menu_visible(menu_open)

func _process(_delta: float) -> void:
	if not owner_enabled:
		_set_menu_visible(false)
		return
	if left_hand != null and left_hand != get_parent():
		global_transform = left_hand.global_transform
		global_position += -global_basis.z * 0.12 + global_basis.y * 0.04
	if InputMap.has_action(menu_button_action) and Input.is_action_just_pressed(menu_button_action):
		menu_open = not menu_open
		_set_menu_visible(menu_open)
	if menu_open and right_hand != null:
		_check_right_hand_press()

func _build_menu() -> void:
	_menu_root = Node3D.new()
	_menu_root.name = "WristMenu"
	add_child(_menu_root)

	var panel_mesh_instance := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.28, 0.34, 0.012)
	panel_mesh_instance.mesh = panel_mesh
	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color(0.035, 0.055, 0.09, 0.96)
	panel_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel_mesh_instance.material_override = panel_material
	_menu_root.add_child(panel_mesh_instance)

	_add_button("NO CLIP", Vector3(0, 0.065, -0.012), "noclip")
	_add_button("FLY", Vector3(0, 0.015, -0.012), "fly")
	_add_button("IMPORT .PCK MOD", Vector3(0, -0.035, -0.012), "import")
	_add_button("PREVIOUS PLAYER", Vector3(0, -0.085, -0.012), "previous_model")
	_add_button("NEXT PLAYER", Vector3(0, -0.135, -0.012), "next_model")
	_add_button("INSTALLED MODS", Vector3(0, -0.185, -0.012), "mods")

	_status = Label3D.new()
	_status.text = "GILLA OWNER PANEL"
	_status.font_size = 24
	_status.position = Vector3(0, 0.105, -0.012)
	_status.pixel_size = 0.0007
	_menu_root.add_child(_status)
	_refresh_status()

func _add_button(caption: String, at: Vector3, action: String) -> void:
	var button := Area3D.new()
	button.name = action.capitalize() + "Button"
	button.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.25, 0.04, 0.035)
	collision.shape = shape
	button.add_child(collision)
	_menu_root.add_child(button)

	var label := Label3D.new()
	label.text = caption
	label.font_size = 22
	label.position = Vector3(0, 0, -0.022)
	label.pixel_size = 0.00065
	button.add_child(label)
	_buttons.append({"area": button, "action": action})

func _check_right_hand_press() -> void:
	var pressed := (InputMap.has_action("xr_right_trigger") and Input.is_action_pressed("xr_right_trigger")) or (InputMap.has_action("interact") and Input.is_action_pressed("interact"))
	if pressed and not _right_was_pressed:
		for item in _buttons:
			var area: Area3D = item["area"]
			if right_hand.global_position.distance_to(area.global_position) < 0.075:
				_run_action(String(item["action"]))
				break
	_right_was_pressed = pressed

func _run_action(action: String) -> void:
	match action:
		"noclip":
			no_clip_enabled = not no_clip_enabled
			_apply_movement_modes()
		"fly":
			fly_enabled = not fly_enabled
			_apply_movement_modes()
		"import":
			_open_mod_picker()
		"previous_model":
			if player_body != null and player_body.has_method("cycle_player_model"):
				_status.text = player_body.cycle_player_model(-1)
			else:
				_status.text = "PLAYER MODEL SYSTEM NOT FOUND"
		"next_model":
			if player_body != null and player_body.has_method("cycle_player_model"):
				_status.text = player_body.cycle_player_model(1)
			else:
				_status.text = "PLAYER MODEL SYSTEM NOT FOUND"
		"mods":
			_status.text = "MODS: " + ", ".join(ModLoader.get_installed_mod_names())
	if action != "mods" and action != "previous_model" and action != "next_model":
		_refresh_status()

func _apply_movement_modes() -> void:
	if player_body == null:
		_status.text = "ASSIGN PLAYER BODY IN INSPECTOR"
		return
	if no_clip_enabled:
		player_body.collision_layer = 0
		player_body.collision_mask = 0
	else:
		player_body.collision_layer = 1
		player_body.collision_mask = 1
	player_body.set_meta("gilla_fly_enabled", fly_enabled)
	player_body.set_meta("gilla_noclip_enabled", no_clip_enabled)

func _open_mod_picker() -> void:
	var picker := FileDialog.new()
	picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	picker.access = FileDialog.ACCESS_FILESYSTEM
	picker.add_filter("*.pck", "Godot resource pack")
	picker.file_selected.connect(_install_mod)
	add_child(picker)
	picker.popup_centered_ratio(0.75)

func _install_mod(path: String) -> void:
	_status.text = ModLoader.install_pck(path)

func _refresh_status() -> void:
	if _status == null:
		return
	_status.text = "GILLA OWNER PANEL\nNO CLIP: %s   FLY: %s\nUSE PREVIOUS/NEXT PLAYER TO SWITCH AVATAR" % [
		"ON" if no_clip_enabled else "OFF",
		"ON" if fly_enabled else "OFF"
	]

func _set_menu_visible(visible: bool) -> void:
	if _menu_root != null:
		_menu_root.visible = visible
