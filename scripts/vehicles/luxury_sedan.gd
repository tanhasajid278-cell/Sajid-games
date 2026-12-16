extends RigidBody3D

var occupied := false
var mobile_move := Vector2.ZERO
var brake_input := false

func set_mobile_move(value: Vector2) -> void:
	mobile_move = value

func set_brake(value: bool) -> void:
	brake_input = value

func _ready() -> void:
	mass = 1500.0
	linear_damp = 0.12
	angular_damp = 1.2

func _physics_process(delta: float) -> void:
	if not occupied:
		return

	var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	var steering := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	if mobile_move.length() > 0.05:
		throttle = -mobile_move.y
		steering = mobile_move.x
	if brake_input:
		throttle = -1.0

	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	if throttle != 0.0:
		apply_central_force(forward * throttle * 16000.0)
	var speed_forward := linear_velocity.dot(forward)
	var steer_scale := clampf(1.0 - absf(speed_forward) / 42.0, 0.25, 1.0)
	apply_torque(Vector3.UP * steering * 3500.0 * steer_scale)
	linear_velocity = linear_velocity.limit_length(28.0)
