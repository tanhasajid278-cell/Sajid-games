extends Node

const SAVE_PATH := "user://sajid_life_save.json"

func save_game(player_position: Vector3, vehicle_position: Vector3) -> bool:
	var data := {
		"version": 1,
		"money": GameState.money,
		"health": GameState.health,
		"mission_index": GameState.mission_index,
		"mission_progress": GameState.mission_progress,
		"owned_vehicles": GameState.owned_vehicles,
		"owned_properties": GameState.owned_properties,
		"owned_businesses": GameState.owned_businesses,
		"outfit": GameState.outfit,
		"game_time": GameState.game_time,
		"player_position": [player_position.x, player_position.y, player_position.z],
		"vehicle_position": [vehicle_position.x, vehicle_position.y, vehicle_position.z]
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("version", -1)) != 1:
		return false
	var data: Dictionary = parsed
	GameState.money = int(data.get("money", 1000))
	GameState.health = int(data.get("health", 100))
	GameState.mission_index = int(data.get("mission_index", 0))
	GameState.mission_progress = float(data.get("mission_progress", 0.0))
	GameState.owned_vehicles = data.get("owned_vehicles", ["luxury_sedan"])
	GameState.owned_properties = data.get("owned_properties", [])
	GameState.owned_businesses = data.get("owned_businesses", [])
	GameState.outfit = str(data.get("outfit", "signature_ceo"))
	GameState.game_time = float(data.get("game_time", 10.0))
	var pp: Array = data.get("player_position", [0, 1, 0])
	var vp: Array = data.get("vehicle_position", [8, 1, 0])
	GameState.player_position = Vector3(float(pp[0]), float(pp[1]), float(pp[2]))
	GameState.vehicle_position = Vector3(float(vp[0]), float(vp[1]), float(vp[2]))
	return true
