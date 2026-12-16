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
	print("SMOKE_TEST_PASS")
	root.queue_free()
	quit(0)
