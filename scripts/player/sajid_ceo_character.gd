class_name SajidCEOCharacter
extends Node3D

signal vehicle_transition_finished(entering: bool)

const OUTFITS: Array[String] = ["signature_ceo", "black_luxe_casual", "formal_business"]
var skeleton: Skeleton3D
var current_outfit := "signature_ceo"
var motion_state := "idle"
var motion_speed := 0.0
var animation_clock := 0.0
var is_transitioning := false
var transition_entering := false
var transition_time := 0.0

var suit_material: StandardMaterial3D
var shirt_material: StandardMaterial3D
var tie_material: StandardMaterial3D
var tie_node: Node3D
var crown_node: Node3D
var outfit_index := 0
var bone_indices: Dictionary = {}

func _ready() -> void:
	_build_skeleton()
	_build_character()
	set_outfit("signature_ceo")

func set_motion_state(state: String, speed: float = 0.0) -> void:
	if not is_transitioning:
		motion_state = state
	motion_speed = clampf(speed, 0.0, 1.0)

func set_outfit(outfit_id: String) -> void:
	if not OUTFITS.has(outfit_id):
		return
	current_outfit = outfit_id
	outfit_index = OUTFITS.find(outfit_id)
	match outfit_id:
		"signature_ceo":
			suit_material.albedo_color = Color(0.018, 0.020, 0.027)
			shirt_material.albedo_color = Color(0.025, 0.027, 0.033)
			tie_material.albedo_color = Color(0.045, 0.047, 0.052)
			tie_node.visible = true
			crown_node.visible = true
		"black_luxe_casual":
			suit_material.albedo_color = Color(0.055, 0.060, 0.070)
			shirt_material.albedo_color = Color(0.018, 0.020, 0.025)
			tie_node.visible = false
			crown_node.visible = true
		"formal_business":
			suit_material.albedo_color = Color(0.025, 0.045, 0.080)
			shirt_material.albedo_color = Color(0.78, 0.80, 0.82)
			tie_material.albedo_color = Color(0.09, 0.13, 0.20)
			tie_node.visible = true
			crown_node.visible = true

func cycle_outfit() -> String:
	outfit_index = (outfit_index + 1) % OUTFITS.size()
	set_outfit(OUTFITS[outfit_index])
	return current_outfit

func play_vehicle_entry() -> bool:
	return _begin_vehicle_transition(true)

func play_vehicle_exit() -> bool:
	return _begin_vehicle_transition(false)

func _begin_vehicle_transition(entering: bool) -> bool:
	if is_transitioning:
		return false
	is_transitioning = true
	transition_entering = entering
	transition_time = 0.0
	motion_state = "vehicle_entry" if entering else "vehicle_exit"
	return true

func _process(delta: float) -> void:
	animation_clock += delta
	if is_transitioning:
		transition_time += delta
		var phase := clampf(transition_time / 0.58, 0.0, 1.0)
		_apply_vehicle_transition(phase)
		if phase >= 1.0:
			is_transitioning = false
			motion_state = "idle"
			vehicle_transition_finished.emit(transition_entering)
		return
	_apply_motion_pose()

func _build_skeleton() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	_add_bone("Root", "", Vector3.ZERO)
	_add_bone("Hips", "Root", Vector3(0.0, 0.94, 0.0))
	_add_bone("Spine", "Hips", Vector3(0.0, 0.21, 0.0))
	_add_bone("Chest", "Spine", Vector3(0.0, 0.32, 0.0))
	_add_bone("Neck", "Chest", Vector3(0.0, 0.35, 0.0))
	_add_bone("Head", "Neck", Vector3(0.0, 0.12, 0.0))
	_add_bone("LeftShoulder", "Chest", Vector3(-0.28, 0.18, 0.0))
	_add_bone("LeftUpperArm", "LeftShoulder", Vector3(-0.05, -0.08, 0.0))
	_add_bone("LeftLowerArm", "LeftUpperArm", Vector3(0.0, -0.32, 0.0))
	_add_bone("LeftHand", "LeftLowerArm", Vector3(0.0, -0.27, 0.0))
	_add_bone("RightShoulder", "Chest", Vector3(0.28, 0.18, 0.0))
	_add_bone("RightUpperArm", "RightShoulder", Vector3(0.05, -0.08, 0.0))
	_add_bone("RightLowerArm", "RightUpperArm", Vector3(0.0, -0.32, 0.0))
	_add_bone("RightHand", "RightLowerArm", Vector3(0.0, -0.27, 0.0))
	_add_bone("LeftUpperLeg", "Hips", Vector3(-0.14, -0.10, 0.0))
	_add_bone("LeftLowerLeg", "LeftUpperLeg", Vector3(0.0, -0.38, 0.0))
	_add_bone("LeftFoot", "LeftLowerLeg", Vector3(0.0, -0.38, 0.0))
	_add_bone("RightUpperLeg", "Hips", Vector3(0.14, -0.10, 0.0))
	_add_bone("RightLowerLeg", "RightUpperLeg", Vector3(0.0, -0.38, 0.0))
	_add_bone("RightFoot", "RightLowerLeg", Vector3(0.0, -0.38, 0.0))
	skeleton.reset_bone_poses()

func _add_bone(bone_name: String, parent_name: String, rest_position: Vector3) -> void:
	var bone_index := skeleton.get_bone_count()
	skeleton.add_bone(bone_name)
	bone_indices[bone_name] = bone_index
	if not parent_name.is_empty():
		skeleton.set_bone_parent(bone_index, int(bone_indices[parent_name]))
	skeleton.set_bone_rest(bone_index, Transform3D(Basis.IDENTITY, rest_position))

func _build_character() -> void:
	var skin := _material(Color(0.48, 0.31, 0.23), 0.78)
	var skin_light := _material(Color(0.64, 0.44, 0.34), 0.68)
	var hair := _material(Color(0.012, 0.014, 0.018), 0.30)
	var beard := _material(Color(0.035, 0.027, 0.024), 0.72)
	var eye_white := _material(Color(0.91, 0.88, 0.82), 0.22)
	var iris := _material(Color(0.20, 0.105, 0.055), 0.25)
	var pupil := _material(Color(0.012, 0.009, 0.008), 0.18)
	var gold := _material(Color(0.88, 0.58, 0.12), 0.28, 0.72)
	var silver := _material(Color(0.66, 0.70, 0.75), 0.24, 0.82)
	var shoe_material := _material(Color(0.018, 0.020, 0.025), 0.24, 0.18)
	suit_material = _material(Color(0.018, 0.020, 0.027), 0.32, 0.08)
	shirt_material = _material(Color(0.025, 0.027, 0.033), 0.44)
	tie_material = _material(Color(0.045, 0.047, 0.052), 0.34)

	var pelvis := _attachment("Hips")
	_add_box(pelvis, Vector3(0.47, 0.28, 0.30), suit_material, Vector3(0.0, 0.0, 0.0))
	_add_box(pelvis, Vector3(0.11, 0.045, 0.026), silver, Vector3(0.0, -0.02, -0.16))

	var chest := _attachment("Chest")
	_add_capsule(chest, 0.29, 0.78, suit_material, Vector3(0.0, 0.015, 0.0))
	_add_box(chest, Vector3(0.17, 0.49, 0.026), shirt_material, Vector3(0.0, -0.01, -0.300))
	_add_box(chest, Vector3(0.075, 0.31, 0.022), tie_material, Vector3(0.0, -0.07, -0.322))
	tie_node = chest.get_child(chest.get_child_count() - 1)
	var lapel_material := _material(Color(0.045, 0.048, 0.055), 0.30)
	_add_box(chest, Vector3(0.095, 0.39, 0.025), lapel_material, Vector3(-0.105, 0.09, -0.322), Vector3(0.0, 0.0, -0.28))
	_add_box(chest, Vector3(0.095, 0.39, 0.025), lapel_material, Vector3(0.105, 0.09, -0.322), Vector3(0.0, 0.0, 0.28))
	crown_node = Node3D.new()
	crown_node.name = "GoldenCrownEmblem"
	crown_node.position = Vector3(-0.15, -0.045, -0.350)
	chest.add_child(crown_node)
	_add_box(crown_node, Vector3(0.105, 0.018, 0.012), gold, Vector3(0.0, -0.012, 0.0))
	for x in [-0.037, 0.0, 0.037]:
		_add_sphere(crown_node, 0.018, gold, Vector3(x, 0.012, 0.0), Vector3(0.72, 0.85, 0.45))
	_add_box(chest, Vector3(0.11, 0.055, 0.025), shirt_material, Vector3(0.0, 0.20, -0.316), Vector3(0.0, 0.0, PI * 0.25))
	_add_box(chest, Vector3(0.11, 0.055, 0.025), shirt_material, Vector3(0.0, 0.20, -0.316), Vector3(0.0, 0.0, -PI * 0.25))

	var neck := _attachment("Neck")
	_add_capsule(neck, 0.105, 0.25, skin, Vector3(0.0, 0.0, 0.0))

	var head := _attachment("Head")
	_add_sphere(head, 0.5, skin_light, Vector3(0.0, 0.005, 0.0), Vector3(0.43, 0.60, 0.40))
	_add_sphere(head, 0.22, beard, Vector3(0.0, -0.145, -0.105), Vector3(0.88, 0.56, 0.45))
	for side in [-1.0, 1.0]:
		_add_sphere(head, 0.085, skin_light, Vector3(side * 0.205, -0.005, 0.0), Vector3(0.55, 0.80, 0.50))
		_add_sphere(head, 0.052, eye_white, Vector3(side * 0.081, 0.060, -0.186), Vector3(0.92, 0.65, 0.60))
		_add_sphere(head, 0.025, iris, Vector3(side * 0.081, 0.060, -0.219), Vector3(0.88, 1.0, 0.55))
		_add_sphere(head, 0.013, pupil, Vector3(side * 0.081, 0.060, -0.232), Vector3(0.9, 1.0, 0.60))
		_add_capsule(head, 0.018, 0.115, hair, Vector3(side * 0.082, 0.120, -0.164), Vector3(0.0, 0.0, PI * 0.5))
		_add_capsule(head, 0.022, 0.13, beard, Vector3(side * 0.045, -0.075, -0.195), Vector3(0.0, 0.0, PI * 0.5))
		_add_sphere(head, 0.06, hair, Vector3(side * 0.22, 0.02, 0.015), Vector3(0.72, 1.55, 0.75))
	_add_sphere(head, 0.5, skin, Vector3(0.0, -0.012, -0.178), Vector3(0.09, 0.14, 0.13))
	_add_box(head, Vector3(0.075, 0.012, 0.012), beard, Vector3(0.0, -0.132, -0.198))
	_add_sphere(head, 0.5, hair, Vector3(0.0, 0.205, 0.035), Vector3(0.47, 0.45, 0.42))
	_add_capsule(head, 0.080, 0.34, hair, Vector3(-0.115, 0.105, -0.140), Vector3(0.0, 0.0, -0.48))
	_add_capsule(head, 0.080, 0.34, hair, Vector3(0.115, 0.105, -0.140), Vector3(0.0, 0.0, 0.48))
	_add_capsule(head, 0.07, 0.52, hair, Vector3(-0.19, -0.18, 0.04))
	_add_capsule(head, 0.07, 0.52, hair, Vector3(0.19, -0.18, 0.04))

	for bone_name in ["LeftUpperArm", "RightUpperArm"]:
		var upper_arm := _attachment(bone_name)
		_add_capsule(upper_arm, 0.105, 0.39, suit_material, Vector3(0.0, -0.16, 0.0))
		var shoulder_name := "LeftShoulder" if bone_name.begins_with("Left") else "RightShoulder"
		var shoulder := _attachment(shoulder_name)
		_add_sphere(shoulder, 0.12, suit_material, Vector3.ZERO, Vector3(0.92, 0.90, 0.92))
		var forearm_name := "LeftLowerArm" if bone_name.begins_with("Left") else "RightLowerArm"
		var forearm := _attachment(forearm_name)
		_add_capsule(forearm, 0.078, 0.37, suit_material, Vector3(0.0, -0.15, 0.0))
		_add_box(forearm, Vector3(0.17, 0.055, 0.17), shirt_material, Vector3(0.0, -0.31, 0.0))
		var hand_name := "LeftHand" if bone_name.begins_with("Left") else "RightHand"
		var hand := _attachment(hand_name)
		_add_sphere(hand, 0.085, skin_light, Vector3(0.0, -0.04, -0.005), Vector3(0.78, 1.08, 0.58))
		_add_capsule(hand, 0.025, 0.09, skin_light, Vector3(0.055, -0.065, -0.025), Vector3(0.0, 0.0, -0.70))
		if hand_name == "LeftHand":
			_add_box(hand, Vector3(0.085, 0.042, 0.105), silver, Vector3(0.0, 0.035, -0.048))
			_add_sphere(hand, 0.045, silver, Vector3(0.0, 0.035, -0.105), Vector3(0.80, 0.80, 0.34))

	for bone_name in ["LeftUpperLeg", "RightUpperLeg"]:
		var thigh := _attachment(bone_name)
		_add_capsule(thigh, 0.125, 0.45, suit_material, Vector3(0.0, -0.19, 0.0))
		var side := -1.0 if bone_name.begins_with("Left") else 1.0
		var shin := _attachment("LeftLowerLeg" if side < 0.0 else "RightLowerLeg")
		_add_capsule(shin, 0.092, 0.43, suit_material, Vector3(0.0, -0.18, 0.0))
		var foot := _attachment("LeftFoot" if side < 0.0 else "RightFoot")
		_add_box(foot, Vector3(0.19, 0.12, 0.34), shoe_material, Vector3(0.0, -0.03, -0.08))
		_add_box(foot, Vector3(0.20, 0.035, 0.35), _material(Color(0.07, 0.07, 0.08), 0.5), Vector3(0.0, -0.085, -0.08))

func _attachment(bone_name: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.name = "%sAttachment" % bone_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	return attachment

func _add_capsule(parent: Node3D, radius: float, height: float, material: StandardMaterial3D, offset: Vector3, rotation := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 4
	return _add_mesh(parent, mesh, material, offset, rotation)

func _add_sphere(parent: Node3D, radius: float, material: StandardMaterial3D, offset: Vector3, scale_value := Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	var mesh_instance := _add_mesh(parent, mesh, material, offset)
	mesh_instance.scale = scale_value
	return mesh_instance

func _add_box(parent: Node3D, size: Vector3, material: StandardMaterial3D, offset: Vector3, rotation := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(parent, mesh, material, offset, rotation)

func _add_mesh(parent: Node3D, mesh: Mesh, material: StandardMaterial3D, offset: Vector3, rotation := Vector3.ZERO) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = offset
	mesh_instance.rotation = rotation
	parent.add_child(mesh_instance)
	return mesh_instance

func _material(color: Color, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _apply_motion_pose() -> void:
	for index in range(skeleton.get_bone_count()):
		skeleton.set_bone_pose_rotation(index, Quaternion.IDENTITY)
		skeleton.set_bone_pose_position(index, Vector3.ZERO)

	var phase := animation_clock
	match motion_state:
		"walk":
			_animate_walk(phase, 0.48)
		"run":
			_animate_walk(phase, 0.82, 1.48)
		"jump":
			_animate_jump()
		"turn":
			_animate_turn(phase)
		_:
			_animate_idle(phase)

func _animate_idle(phase: float) -> void:
	_set_position("Hips", Vector3(0.0, sin(phase * 2.1) * 0.012, 0.0))
	_set_rotation("Spine", Vector3(sin(phase * 2.1) * 0.012, 0.0, 0.0))
	_set_rotation("Head", Vector3(0.0, sin(phase * 0.55) * 0.025, 0.0))

func _animate_walk(phase: float, amount: float, frequency := 1.0) -> void:
	var swing := sin(phase * 7.0 * frequency) * amount
	var lift := maxf(0.0, cos(phase * 7.0 * frequency)) * 0.075
	_set_rotation("LeftUpperArm", Vector3(swing, 0.0, -0.025))
	_set_rotation("RightUpperArm", Vector3(-swing, 0.0, 0.025))
	_set_rotation("LeftLowerArm", Vector3(-0.08 - maxf(0.0, -swing) * 0.20, 0.0, 0.0))
	_set_rotation("RightLowerArm", Vector3(-0.08 - maxf(0.0, swing) * 0.20, 0.0, 0.0))
	_set_rotation("LeftUpperLeg", Vector3(-swing * 0.72, 0.0, 0.0))
	_set_rotation("RightUpperLeg", Vector3(swing * 0.72, 0.0, 0.0))
	_set_rotation("LeftLowerLeg", Vector3(maxf(0.0, swing) * 0.62, 0.0, 0.0))
	_set_rotation("RightLowerLeg", Vector3(maxf(0.0, -swing) * 0.62, 0.0, 0.0))
	_set_position("Hips", Vector3(0.0, lift + absf(sin(phase * 7.0 * frequency)) * 0.025, 0.0))
	_set_rotation("Chest", Vector3(0.0, sin(phase * 7.0 * frequency) * 0.025, 0.0))

func _animate_jump() -> void:
	_set_rotation("LeftUpperArm", Vector3(-0.42, 0.0, -0.35))
	_set_rotation("RightUpperArm", Vector3(-0.42, 0.0, 0.35))
	_set_rotation("LeftLowerArm", Vector3(-0.32, 0.0, -0.1))
	_set_rotation("RightLowerArm", Vector3(-0.32, 0.0, 0.1))
	_set_rotation("LeftUpperLeg", Vector3(-0.32, 0.0, 0.0))
	_set_rotation("RightUpperLeg", Vector3(-0.32, 0.0, 0.0))
	_set_rotation("LeftLowerLeg", Vector3(0.58, 0.0, 0.0))
	_set_rotation("RightLowerLeg", Vector3(0.58, 0.0, 0.0))
	_set_rotation("Spine", Vector3(-0.12, 0.0, 0.0))

func _animate_turn(phase: float) -> void:
	var sway := sin(phase * 11.0) * 0.12
	_set_rotation("Spine", Vector3(0.0, sway, 0.0))
	_set_rotation("Head", Vector3(0.0, -sway * 0.7, 0.0))
	_set_rotation("LeftUpperArm", Vector3(0.0, 0.0, -0.12))
	_set_rotation("RightUpperArm", Vector3(0.0, 0.0, 0.12))

func _apply_vehicle_transition(phase: float) -> void:
	for index in range(skeleton.get_bone_count()):
		skeleton.set_bone_pose_rotation(index, Quaternion.IDENTITY)
		skeleton.set_bone_pose_position(index, Vector3.ZERO)
	var crouch := sin(phase * PI)
	var reach := sin(phase * PI * 0.75)
	_set_position("Hips", Vector3(0.0, -0.16 * crouch, 0.0))
	_set_rotation("Spine", Vector3(0.12 * crouch, 0.0, 0.12 * crouch))
	_set_rotation("LeftUpperArm", Vector3(-0.35 * reach, 0.0, -0.48 * reach))
	_set_rotation("RightUpperArm", Vector3(-0.35 * reach, 0.0, 0.48 * reach))
	_set_rotation("LeftLowerArm", Vector3(-0.25 * reach, 0.0, 0.0))
	_set_rotation("RightLowerArm", Vector3(-0.25 * reach, 0.0, 0.0))
	_set_rotation("LeftUpperLeg", Vector3(0.28 * crouch, 0.0, 0.0))
	_set_rotation("RightUpperLeg", Vector3(0.28 * crouch, 0.0, 0.0))
	_set_rotation("LeftLowerLeg", Vector3(-0.40 * crouch, 0.0, 0.0))
	_set_rotation("RightLowerLeg", Vector3(-0.40 * crouch, 0.0, 0.0))
	if not transition_entering:
		_set_rotation("Head", Vector3(-0.05 * crouch, 0.0, 0.0))

func _set_rotation(bone_name: String, euler: Vector3) -> void:
	skeleton.set_bone_pose_rotation(int(bone_indices[bone_name]), Quaternion.from_euler(euler))

func _set_position(bone_name: String, position_value: Vector3) -> void:
	skeleton.set_bone_pose_position(int(bone_indices[bone_name]), position_value)
