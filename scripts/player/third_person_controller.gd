extends CharacterBody3D

const SPEED := 6.0
const RUN_SPEED := 10.0
const JUMP_VELOCITY := 7.0

var mobile_move := Vector2.ZERO
var is_running := false
var controls_enabled := true

@onready var visual := $Visual

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1

func set_mobile_move(value: Vector2) -> void:
	mobile_move = value

func set_running(value: bool) -> void:
	is_running = value

func set_controls_enabled(value: bool) -> void:
	controls_enabled = value

func jump() -> void:
	if controls_enabled and is_on_floor():
		velocity.y = JUMP_VELOCITY

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * delta

	var input_dir := Vector2.ZERO
	if controls_enabled:
		input_dir = Vector2(
			Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
			Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
		)
		if input_dir.length() < 0.05:
			input_dir = mobile_move
	input_dir = input_dir.limit_length(1.0)

	var camera := get_viewport().get_camera_3d()
	var flat_forward := Vector3.FORWARD
	var flat_right := Vector3.RIGHT
	if camera:
		flat_forward = -camera.global_transform.basis.z
		flat_forward.y = 0.0
		flat_forward = flat_forward.normalized()
		flat_right = camera.global_transform.basis.x
		flat_right.y = 0.0
		flat_right = flat_right.normalized()

	var direction := (flat_forward * input_dir.y + flat_right * input_dir.x).normalized()
	var speed := RUN_SPEED if (is_running or Input.is_action_pressed("run")) else SPEED
	velocity.x = move_toward(velocity.x, direction.x * speed, 18.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 18.0 * delta)
	move_and_slide()

	var animation_state := "idle"
	if direction.length() > 0.1:
		var target_yaw := atan2(direction.x, direction.z)
		var turn_amount := absf(angle_difference(visual.rotation.y, target_yaw))
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, 10.0 * delta)
		animation_state = "turn" if turn_amount > 0.70 else "walk"
		if is_running or Input.is_action_pressed("run"):
			animation_state = "run"
	elif not is_on_floor():
		animation_state = "jump"
	if visual.has_method("set_motion_state"):
		visual.call("set_motion_state", animation_state, input_dir.length())
