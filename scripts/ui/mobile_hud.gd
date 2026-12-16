extends CanvasLayer

signal jump_pressed
signal interact_pressed
signal save_pressed
signal run_changed(value: bool)
signal outfit_pressed

var joystick_base: Control
var joystick_knob: Control
var joystick_touch_index := -1
var joystick_value := Vector2.ZERO
var steer_mode := false
var accelerate_button: Button
var brake_button: Button
var money_label: Label
var objective_label: Label

func _ready() -> void:
	layer = 10
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var money := Label.new()
	money.name = "Money"
	money.text = "$1,000"
	money.position = Vector2(24, 18)
	money.add_theme_font_size_override("font_size", 28)
	money.add_theme_color_override("font_color", Color(1, 0.82, 0.28))
	root.add_child(money)
	money_label = money

	var objective := Label.new()
	objective.name = "Objective"
	objective.text = "FIRST DAY\nReach SAJID Corporate Headquarters"
	objective.position = Vector2(24, 58)
	objective.size = Vector2(420, 70)
	objective.add_theme_font_size_override("font_size", 20)
	root.add_child(objective)
	objective_label = objective

	var menu := Button.new()
	menu.text = "PAUSE"
	menu.position = Vector2(1150, 18)
	menu.size = Vector2(100, 54)
	menu.pressed.connect(save_pressed.emit)
	root.add_child(menu)

	joystick_base = Control.new()
	joystick_base.position = Vector2(55, 500)
	joystick_base.size = Vector2(180, 180)
	joystick_base.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick_base.draw.connect(_draw_joystick)
	joystick_base.gui_input.connect(_joystick_input)
	root.add_child(joystick_base)

	joystick_knob = Control.new()
	joystick_knob.position = Vector2(65, 575)
	joystick_knob.size = Vector2(80, 80)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_knob.draw.connect(_draw_knob)
	root.add_child(joystick_knob)

	_add_action_button(root, "JUMP", Vector2(1120, 500), Vector2(120, 90), func(): jump_pressed.emit())
	_add_action_button(root, "ACTION", Vector2(990, 590), Vector2(120, 70), func(): interact_pressed.emit())
	var run_button := _add_action_button(root, "RUN", Vector2(990, 500), Vector2(120, 70), func(): pass)
	run_button.button_down.connect(func(): run_changed.emit(true))
	run_button.button_up.connect(func(): run_changed.emit(false))
	_add_action_button(root, "OUTFIT", Vector2(1150, 84), Vector2(100, 54), func(): outfit_pressed.emit())

	accelerate_button = _add_action_button(root, "GO", Vector2(1120, 500), Vector2(120, 90), func(): pass)
	brake_button = _add_action_button(root, "BRAKE", Vector2(990, 590), Vector2(120, 70), func(): pass)
	accelerate_button.visible = false
	brake_button.visible = false

func _add_action_button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func set_driving(value: bool) -> void:
	steer_mode = value
	accelerate_button.visible = value
	brake_button.visible = value

func get_movement() -> Vector2:
	return joystick_value

func is_braking() -> bool:
	return brake_button.button_pressed

func update_money(value: int) -> void:
	money_label.text = "$%s" % value

func update_objective(title: String, objective: String) -> void:
	objective_label.text = "%s\n%s" % [title, objective]

func _draw_joystick() -> void:
	joystick_base.draw_circle(Vector2(90, 90), 88, Color(0.08, 0.10, 0.14, 0.72))
	joystick_base.draw_arc(Vector2(90, 90), 88, 0, TAU, 32, Color(1, 1, 1, 0.35), 3.0)

func _draw_knob() -> void:
	joystick_knob.draw_circle(Vector2(40, 40), 38, Color(0.86, 0.75, 0.38, 0.95))

func _joystick_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			joystick_touch_index = event.index
		elif event.index == joystick_touch_index:
			joystick_touch_index = -1
			joystick_value = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch_index:
		var local: Vector2 = joystick_base.get_global_transform().inverse() * event.position
		var drag_delta: Vector2 = local - Vector2(90, 90)
		joystick_value = drag_delta.limit_length(75.0) / 75.0
		joystick_knob.position = joystick_base.position + Vector2(90, 90) + joystick_value * 75.0 - Vector2(40, 40)
