extends Node3D

var player: CharacterBody3D
var vehicle: RigidBody3D
var camera: Camera3D
var hud: CanvasLayer
var menu: CanvasLayer
var started := false
var in_vehicle := false
var camera_yaw := 0.0
var camera_pitch := -20.0
var marker: Node3D
var sun: DirectionalLight3D

func _ready() -> void:
	_setup_input()
	_build_world()
	_build_player()
	_build_vehicle()
	_build_camera()
	_build_lighting()
	_build_hud()
	_build_menu()

func _setup_input() -> void:
	var bindings := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"run": KEY_SHIFT,
		"jump": KEY_SPACE,
		"interact": KEY_E,
		"accelerate": KEY_W,
		"brake": KEY_S,
		"steer_left": KEY_A,
		"steer_right": KEY_D
	}
	for action: String in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = bindings[action]
		InputMap.action_add_event(action, event)

func _build_world() -> void:
	_create_static_box(Vector3(0, -0.5, 0), Vector3(120, 1, 120), Color(0.16, 0.22, 0.18))
	_create_static_box(Vector3(0, 0.02, 0), Vector3(16, 0.06, 120), Color(0.10, 0.11, 0.13))
	_create_static_box(Vector3(0, 0.03, 0), Vector3(120, 0.06, 16), Color(0.10, 0.11, 0.13))
	for z in range(-50, 51, 20):
		_create_static_box(Vector3(-8, 0.08, z), Vector3(0.12, 0.02, 120), Color(0.9, 0.9, 0.75))
		_create_static_box(Vector3(8, 0.08, z), Vector3(0.12, 0.02, 120), Color(0.9, 0.9, 0.75))

	_create_building(Vector3(-24, 10, -25), Vector3(18, 20, 18), Color(0.12, 0.18, 0.25), "SAJID CORPORATE")
	_create_building(Vector3(26, 7, -30), Vector3(16, 14, 16), Color(0.18, 0.23, 0.29), "SAJID BANK")
	_create_building(Vector3(-34, 5, 24), Vector3(14, 10, 12), Color(0.24, 0.24, 0.22), "LUXURY SHOP")
	_create_building(Vector3(32, 6, 28), Vector3(16, 12, 14), Color(0.20, 0.25, 0.30), "RESIDENCE")
	_create_building(Vector3(0, 6, 42), Vector3(20, 12, 14), Color(0.16, 0.20, 0.24), "CEO CLUB")

	for x in [-48, -20, 20, 48]:
		for z in [-48, -10, 22, 48]:
			_create_lamp(Vector3(x, 0, z))

	marker = Node3D.new()
	marker.name = "MissionMarker"
	marker.position = Vector3(-24, 8, -25)
	add_child(marker)
	var beam := MeshInstance3D.new()
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 2.0
	beam_mesh.bottom_radius = 2.0
	beam_mesh.height = 16.0
	beam.mesh = beam_mesh
	beam.position.y = 0.0
	beam.material_override = _material(Color(1, 0.76, 0.18, 0.28), true)
	marker.add_child(beam)

	for i in range(8):
		_create_npc(Vector3(float(-35 + i * 10), 1.0, float(-5 + (i % 3) * 10)))

func _create_static_box(position: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = position
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)
	add_child(body)
	return body

func _create_building(position: Vector3, size: Vector3, color: Color, label: String) -> void:
	_create_static_box(position, size, color)
	var sign := Label3D.new()
	sign.text = label
	sign.position = Vector3(position.x, position.y + size.y * 0.5 - 1.0, position.z - size.z * 0.5 - 0.05)
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign.font_size = 38
	sign.modulate = Color(1, 0.82, 0.32)
	add_child(sign)

func _create_lamp(position: Vector3) -> void:
	_create_static_box(position + Vector3(0, 2.5, 0), Vector3(0.12, 5.0, 0.12), Color(0.12, 0.12, 0.12))
	var light := OmniLight3D.new()
	light.position = position + Vector3(0, 5.2, 0)
	light.light_energy = 0.45
	light.omni_range = 12.0
	light.shadow_enabled = false
	add_child(light)

func _create_npc(position: Vector3) -> void:
	var npc := CharacterBody3D.new()
	npc.position = position
	npc.collision_layer = 4
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.6
	capsule.radius = 0.35
	shape.shape = capsule
	npc.add_child(shape)
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.height = 1.8
	mesh.radius = 0.35
	body.mesh = mesh
	body.position.y = 0.9
	body.material_override = _material(Color(0.25, 0.32, 0.52))
	npc.add_child(body)
	npc.set_script(load("res://scripts/npc/pedestrian.gd"))
	add_child(npc)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "SajidCEO"
	player.position = GameState.player_position if not GameState.player_position.is_zero_approx() else Vector3(0, 1.2, 18)
	player.set_script(load("res://scripts/player/third_person_controller.gd"))
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	player.add_child(collision)
	var visual := Node3D.new()
	visual.name = "Visual"
	var suit := MeshInstance3D.new()
	var suit_mesh := BoxMesh.new()
	suit_mesh.size = Vector3(0.8, 1.2, 0.38)
	suit.mesh = suit_mesh
	suit.position.y = 1.0
	suit.material_override = _material(Color(0.025, 0.028, 0.035))
	visual.add_child(suit)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.68
	head.mesh = head_mesh
	head.position.y = 2.05
	head.material_override = _material(Color(0.62, 0.43, 0.31))
	visual.add_child(head)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.355
	hair_mesh.height = 0.22
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 2.34, -0.02)
	hair.material_override = _material(Color(0.018, 0.018, 0.022))
	visual.add_child(hair)
	var emblem := MeshInstance3D.new()
	var emblem_mesh := BoxMesh.new()
	emblem_mesh.size = Vector3(0.12, 0.12, 0.02)
	emblem.mesh = emblem_mesh
	emblem.position = Vector3(0.18, 1.35, -0.201)
	emblem.material_override = _material(Color(1, 0.72, 0.08), true)
	visual.add_child(emblem)
	player.add_child(visual)
	add_child(player)

func _build_vehicle() -> void:
	vehicle = RigidBody3D.new()
	vehicle.name = "LuxurySedan"
	vehicle.position = GameState.vehicle_position
	vehicle.set_script(load("res://scripts/vehicles/luxury_sedan.gd"))
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.7, 4.2)
	collision.shape = shape
	collision.position.y = 0.55
	vehicle.add_child(collision)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 0.7, 4.2)
	body.mesh = mesh
	body.position.y = 0.55
	body.material_override = _material(Color(0.02, 0.08, 0.16), true)
	vehicle.add_child(body)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.7, 0.5, 2.2)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 1.15, 0.2)
	roof.material_override = _material(Color(0.05, 0.12, 0.20), true)
	vehicle.add_child(roof)
	add_child(vehicle)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.current = true
	camera.near = 0.1
	camera.far = 300.0
	add_child(camera)

func _build_lighting() -> void:
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -25, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.42, 0.64, 0.82)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.50, 0.56, 0.62)
	environment.ambient_light_energy = 0.7
	world_environment.environment = environment
	add_child(world_environment)

func _build_hud() -> void:
	hud = load("res://scripts/ui/mobile_hud.gd").new()
	hud.visible = false
	hud.jump_pressed.connect(func(): player.jump())
	hud.interact_pressed.connect(_toggle_vehicle)
	hud.save_pressed.connect(_toggle_pause_menu)
	hud.run_changed.connect(func(value: bool): player.set_running(value))
	add_child(hud)

func _build_menu() -> void:
	menu = CanvasLayer.new()
	menu.name = "Menu"
	menu.layer = 20
	add_child(menu)
	var panel := Control.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(panel)
	var background := ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.025, 0.035, 0.055, 0.96)
	panel.add_child(background)
	var title := Label.new()
	title.text = "SAJID LIFE\nOPEN WORLD"
	title.position = Vector2(60, 80)
	title.size = Vector2(600, 180)
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color(1, 0.76, 0.22))
	panel.add_child(title)
	var edition := Label.new()
	edition.text = "THE CEO EDITION"
	edition.position = Vector2(64, 250)
	edition.size = Vector2(400, 40)
	edition.add_theme_font_size_override("font_size", 26)
	panel.add_child(edition)
	var new_button := Button.new()
	new_button.text = "NEW GAME"
	new_button.position = Vector2(64, 330)
	new_button.size = Vector2(280, 64)
	new_button.pressed.connect(_start_new)
	panel.add_child(new_button)
	var continue_button := Button.new()
	continue_button.text = "CONTINUE"
	continue_button.position = Vector2(64, 410)
	continue_button.size = Vector2(280, 64)
	continue_button.pressed.connect(_start_continue)
	panel.add_child(continue_button)
	var save_button := Button.new()
	save_button.text = "SAVE GAME"
	save_button.position = Vector2(64, 490)
	save_button.size = Vector2(280, 64)
	save_button.pressed.connect(_manual_save)
	panel.add_child(save_button)

func _start_new() -> void:
	GameState.reset()
	player.position = Vector3(0, 1.2, 18)
	vehicle.position = GameState.vehicle_position
	_start_game()

func _start_continue() -> void:
	SaveManager.load_game()
	player.position = GameState.player_position
	vehicle.position = GameState.vehicle_position
	_start_game()

func _manual_save() -> bool:
	var vp := vehicle.position
	var ok := SaveManager.save_game(player.position, vp)
	return ok

func _start_game() -> void:
	started = true
	menu.visible = false
	hud.visible = true
	hud.update_money(GameState.money)
	_update_objective()

func _toggle_pause_menu() -> void:
	menu.visible = not menu.visible
	hud.visible = not menu.visible
	started = not menu.visible

func _toggle_vehicle() -> void:
	if in_vehicle:
		player.visible = true
		player.position = vehicle.position + vehicle.global_transform.basis.x * 3.0
		vehicle.occupied = false
		in_vehicle = false
		hud.set_driving(false)
		return
	if player.global_position.distance_to(vehicle.global_position) < 5.0:
		player.visible = false
		vehicle.occupied = true
		in_vehicle = true
		hud.set_driving(true)

func _update_objective() -> void:
	if GameState.mission_index < GameState.missions.size():
		var mission: Dictionary = GameState.missions[GameState.mission_index]
		hud.update_objective(str(mission["title"]), str(mission["objective"]))

func _process(delta: float) -> void:
	if not started:
		return
	player.set_mobile_move(hud.get_movement())
	if in_vehicle:
		vehicle.set_mobile_move(hud.get_movement())
		vehicle.set_brake(hud.is_braking())

	if Input.is_action_just_pressed("interact"):
		_toggle_vehicle()
	if Input.is_action_just_pressed("jump") and not in_vehicle:
		player.jump()
	if Input.is_action_just_pressed("ui_cancel"):
		_toggle_pause_menu()

	if in_vehicle:
		_update_camera(vehicle.position, 7.0, delta)
	else:
		_update_camera(player.position + Vector3(0, 1.2, 0), 6.0, delta)

	if not in_vehicle and GameState.mission_index == 0:
		if player.global_position.distance_to(Vector3(-24, 1, -25)) < 7.0:
			GameState.complete_mission()
			hud.update_money(GameState.money)
			_update_objective()
			SaveManager.save_game(player.position, vehicle.position)

	GameState.game_time = fmod(GameState.game_time + delta * 0.02, 24.0)
	hud.update_money(GameState.money)

func _update_camera(target: Vector3, distance: float, delta: float) -> void:
	camera_pitch = clampf(camera_pitch, -65.0, 20.0)
	var offset := Vector3(
		sin(camera_yaw) * cos(deg_to_rad(camera_pitch)) * distance,
		sin(deg_to_rad(camera_pitch)) * distance + 2.0,
		cos(camera_yaw) * cos(deg_to_rad(camera_pitch)) * distance
	)
	var desired := target + offset
	camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-8.0 * delta))
	camera.look_at(target + Vector3(0, 1.0, 0), Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.004
		camera_pitch -= event.relative.y * 0.004
	if event is InputEventScreenDrag:
		camera_yaw -= event.relative.x * 0.004
		camera_pitch -= event.relative.y * 0.004

func _material(color: Color, metallic := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.35
	material.metallic = 0.25 if metallic else 0.0
	return material
