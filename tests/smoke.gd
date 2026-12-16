extends SceneTree

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var state: Node = get_root().get_node_or_null("/root/GameState")
	assert(state != null)
	state.call("reset")
	assert(state.get("money") == 1000)
	assert(state.call("complete_mission") == true)
	assert(state.get("money") == 1250)
	assert(state.get("mission_index") == 1)

	var scene: PackedScene = load("res://scenes/main/main.tscn")
	assert(scene != null)
	var root: Node = scene.instantiate()
	get_root().add_child(root)
	await process_frame
	await process_frame
	assert(root.get_node_or_null("SajidCEO") != null)
	assert(root.get_node_or_null("LuxurySedan") != null)
	var actor := root.get_node("SajidCEO") as CharacterBody3D
	actor.set_physics_process(false)
	var character := actor.get_node("Visual") as SajidCEOCharacter
	var skeleton := character.get_node("Skeleton3D") as Skeleton3D
	assert(skeleton.get_bone_count() >= 20)
	assert(skeleton.find_bone("Head") >= 0)
	assert(character.current_outfit == "signature_ceo")
	await process_frame
	var arm_attachment := skeleton.get_node("LeftUpperArmAttachment") as BoneAttachment3D
	var initial_arm_basis := arm_attachment.global_basis

	character.set_motion_state("idle")
	await create_timer(0.14).timeout
	assert(absf(skeleton.get_bone_pose_position(skeleton.find_bone("Hips")).y) > 0.001)

	for motion in ["walk", "run", "jump", "turn"]:
		character.set_motion_state(motion, 1.0)
		await create_timer(0.12).timeout
		var arm_rotation := skeleton.get_bone_pose_rotation(skeleton.find_bone("LeftUpperArm"))
		assert(not arm_rotation.is_equal_approx(Quaternion.IDENTITY))
	assert(not arm_attachment.global_basis.is_equal_approx(initial_arm_basis))

	assert(character.cycle_outfit() == "black_luxe_casual")
	assert(character.cycle_outfit() == "formal_business")
	character.set_outfit("signature_ceo")
	assert(character.play_vehicle_entry())
	await create_timer(0.65).timeout
	assert(not character.is_transitioning)
	assert(character.play_vehicle_exit())
	await create_timer(0.65).timeout
	assert(not character.is_transitioning)

	var vehicle := root.get_node("LuxurySedan") as RigidBody3D
	actor.global_position = vehicle.global_position + Vector3(-3.0, -1.0, 0.0)
	root.call("_toggle_vehicle")
	await create_timer(0.70).timeout
	assert(root.get("in_vehicle") == true)
	assert(not actor.visible)
	root.call("_toggle_vehicle")
	await create_timer(0.70).timeout
	assert(root.get("in_vehicle") == false)
	assert(actor.visible)
	print("SMOKE_TEST_PASS")
	root.queue_free()
	await process_frame
	quit(0)
