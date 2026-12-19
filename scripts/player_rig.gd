extends CharacterBody3D
## Basic tracked XR player rig. Movement uses controller thumbsticks when available
## and keyboard fallback for desktop testing.

@export var xr_origin: XROrigin3D
@export var head_camera: XRCamera3D
@export var left_controller: XRController3D
@export var right_controller: XRController3D
@export var move_speed: float = 3.5
@export var fly_speed: float = 3.0
@export var gravity: float = 9.8

var fly_enabled := false
var noclip_enabled := false

func _ready() -> void:
	if xr_origin == null:
		xr_origin = get_node_or_null("XROrigin3D") as XROrigin3D
	if head_camera == null and xr_origin != null:
		head_camera = xr_origin.get_node_or_null("XRCamera3D") as XRCamera3D
	if left_controller == null and xr_origin != null:
		left_controller = xr_origin.get_node_or_null("LeftHand") as XRController3D
	if right_controller == null and xr_origin != null:
		right_controller = xr_origin.get_node_or_null("RightHand") as XRController3D

func _physics_process(delta: float) -> void:
	fly_enabled = bool(get_meta("gilla_fly_enabled", false))
	noclip_enabled = bool(get_meta("gilla_noclip_enabled", false))

	var stick := Vector2.ZERO
	if left_controller != null and left_controller.get_is_active():
		stick = left_controller.get_vector2("primary")
	if stick.length() < 0.15:
		stick = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var basis_source := head_camera.global_basis if head_camera != null else global_basis
	var forward := -basis_source.z
	var right := basis_source.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var wish := (right * stick.x) + (forward * -stick.y)
	if wish.length() > 1.0:
		wish = wish.normalized()

	if fly_enabled:
		var vertical := 0.0
		if right_controller != null and right_controller.get_is_active():
			var right_stick := right_controller.get_vector2("primary")
			vertical = right_stick.y
		velocity = wish * move_speed + Vector3.UP * vertical * fly_speed
	elif noclip_enabled:
		velocity = wish * move_speed
	else:
		velocity.x = wish.x * move_speed
		velocity.z = wish.z * move_speed
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = 0.0

	if noclip_enabled or fly_enabled:
		global_position += velocity * delta
	else:
		move_and_slide()
