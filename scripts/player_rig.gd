extends CharacterBody3D
## Simple XR player rig with avatar cycling and Fly / No Clip support.

@export var xr_origin: XROrigin3D
@export var head_camera: XRCamera3D
@export var left_controller: XRController3D
@export var right_controller: XRController3D
@export var model_container: Node3D
@export_dir var model_folder: String = "res://"
@export var move_speed: float = 3.5
@export var fly_speed: float = 3.0
@export var gravity: float = 9.8
@export var deadzone: float = 0.15

var fly_enabled := false
var noclip_enabled := false
var available_models: Array[String] = []
var selected_model_index := -1
var _active_model: Node3D
var _collision_shapes: Array[CollisionShape3D] = []
var _original_collision_states: Dictionary = {}

func _ready() -> void:
	if xr_origin == null:
		xr_origin = get_node_or_null("XROrigin3D") as XROrigin3D
	if head_camera == null and xr_origin != null:
		head_camera = xr_origin.get_node_or_null("XRCamera3D") as XRCamera3D
	if left_controller == null and xr_origin != null:
		left_controller = xr_origin.get_node_or_null("LeftHand") as XRController3D
	if right_controller == null and xr_origin != null:
		right_controller = xr_origin.get_node_or_null("RightHand") as XRController3D
	if model_container == null:
		model_container = get_node_or_null("PlayerModelSlot") as Node3D
	var body_shape := get_node_or_null("BodyCollision") as CollisionShape3D
	if body_shape != null:
		_collision_shapes.append(body_shape)
		_original_collision_states[body_shape.get_instance_id()] = body_shape.disabled
	_scan_player_models()
	if not available_models.is_empty():
		select_player_model(0)

func _collect_collision_shapes(node: Node) -> void:
	for child in node.get_children():
		if child is CollisionShape3D:
			var shape := child as CollisionShape3D
			_collision_shapes.append(shape)
			_original_collision_states[shape.get_instance_id()] = shape.disabled
		_collect_collision_shapes(child)

func _scan_player_models() -> void:
	available_models.clear()
	var dir := DirAccess.open(model_folder)
	if dir == null:
		push_warning("Cannot open avatar folder: " + model_folder)
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if not dir.current_is_dir() and entry.to_lower().ends_with(".glb"):
			available_models.append(model_folder.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()
	available_models.sort()

func select_player_model(index: int) -> void:
	if model_container == null or available_models.is_empty():
		return
	selected_model_index = posmod(index, available_models.size())
	var model_scene := load(available_models[selected_model_index]) as PackedScene
	if model_scene == null:
		push_warning("Could not load avatar: " + available_models[selected_model_index])
		return
	if is_instance_valid(_active_model):
		_active_model.queue_free()
	_active_model = model_scene.instantiate() as Node3D
	if _active_model != null:
		model_container.add_child(_active_model)
		_active_model.name = "ActivePlayerModel"

func cycle_player_model(direction: int) -> String:
	if available_models.is_empty():
		return "NO GLB MODELS FOUND IN " + model_folder
	select_player_model(selected_model_index + direction)
	return "PLAYER: " + available_models[selected_model_index].get_file()

func _physics_process(delta: float) -> void:
	fly_enabled = bool(get_meta("gilla_fly_enabled", false))
	noclip_enabled = bool(get_meta("gilla_noclip_enabled", false))
	_set_noclip_collision(noclip_enabled)

	var stick := Vector2.ZERO
	if left_controller != null and left_controller.get_is_active():
		stick = left_controller.get_vector2("primary")
	if stick.length() < deadzone:
		stick = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var vertical_input := 0.0
	if right_controller != null and right_controller.get_is_active():
		vertical_input = -right_controller.get_vector2("primary").y
	if absf(vertical_input) < deadzone:
		vertical_input = Input.get_axis("move_down", "move_up")

	var basis_source := head_camera.global_basis if head_camera != null else global_basis
	var forward := -basis_source.z
	var right := basis_source.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var wish := right * stick.x + forward * -stick.y
	if wish.length() > 1.0:
		wish = wish.normalized()

	if fly_enabled or noclip_enabled:
		velocity = wish * move_speed + Vector3.UP * vertical_input * fly_speed
		if noclip_enabled:
			global_position += velocity * delta
		else:
			move_and_slide()
	else:
		velocity.x = wish.x * move_speed
		velocity.z = wish.z * move_speed
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = 0.0
		move_and_slide()

func _set_noclip_collision(enabled: bool) -> void:
	for shape in _collision_shapes:
		if is_instance_valid(shape):
			var original_disabled: bool = _original_collision_states.get(shape.get_instance_id(), false)
			shape.disabled = true if enabled else original_disabled
