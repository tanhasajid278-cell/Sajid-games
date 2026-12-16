extends CharacterBody3D

var direction := Vector3.FORWARD
var origin := Vector3.ZERO
var timer := 0.0

func _ready() -> void:
	origin = global_position
	direction = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)

func _physics_process(delta: float) -> void:
	timer -= delta
	if timer <= 0.0:
		timer = randf_range(2.0, 5.0)
		direction = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	var target := origin + direction * 5.0
	var movement := (target - global_position)
	movement.y = 0.0
	if movement.length() > 0.5:
		velocity.x = movement.normalized().x * 1.2
		velocity.z = movement.normalized().z * 1.2
	else:
		origin = global_position
		direction = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	move_and_slide()
