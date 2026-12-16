extends Node

const SAVE_VERSION := 1

var money := 1000
var health := 100
var mission_index := 0
var mission_progress := 0.0
var owned_vehicles := ["luxury_sedan"]
var owned_properties: Array[String] = []
var owned_businesses: Array[String] = []
var outfit := "signature_ceo"
var game_time := 10.0
var player_position := Vector3.ZERO
var vehicle_position := Vector3(8, 1, 0)

var missions := [
	{"title": "FIRST DAY", "objective": "Reach SAJID Corporate Headquarters", "reward": 250},
	{"title": "FIRST JOB", "objective": "Complete the city delivery task", "reward": 400},
	{"title": "FIRST CAR", "objective": "Keep the luxury sedan", "reward": 0},
	{"title": "BUSINESS OPPORTUNITY", "objective": "Visit the vehicle district shop", "reward": 600},
	{"title": "THE CEO", "objective": "Use the CEO dashboard", "reward": 1000}
]

func reset() -> void:
	money = 1000
	health = 100
	mission_index = 0
	mission_progress = 0.0
	owned_vehicles = ["luxury_sedan"]
	owned_properties = []
	owned_businesses = []
	outfit = "signature_ceo"
	game_time = 10.0
	player_position = Vector3.ZERO
	vehicle_position = Vector3(8, 1, 0)

func purchase(cost: int, item_id: String, collection: Array) -> bool:
	if money < cost or item_id in collection:
		return false
	money -= cost
	collection.append(item_id)
	return true

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)

func complete_mission() -> bool:
	if mission_index >= missions.size():
		return false
	add_money(int(missions[mission_index]["reward"]))
	mission_index += 1
	mission_progress = 0.0
	return true
