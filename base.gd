extends Node2D

var speed = 300
var direction = Vector2(1, 0)
var bounds = Rect2i()
var window_size = Vector2(128, 64)
var window_position = Vector2()
var label: Label
var velocity_y := 0.0
var gravity := 1800.0
var jump_speed := 900.0
var dragging := false
var drag_offset := Vector2.ZERO
var hurt_speed := 1200.0
var hurt_time := 0.6
var hurt_timer := 0.0

func _ready():
	bounds = DisplayServer.screen_get_usable_rect(0)
	for i in range(1, DisplayServer.get_screen_count()):
		bounds = bounds.merge(DisplayServer.screen_get_usable_rect(i))
	window_position = Vector2(DisplayServer.window_get_position())
	DisplayServer.window_set_size(Vector2i(window_size))
	label = Label.new()
	label.text = "hi im\nblobby"
	label.size = Vector2(32, 16)
	label.position = Vector2(-32, -15)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 3)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.visible = false
	add_child(label)

func get_floor_y() -> float:
	var center_x = window_position.x + window_size.x / 2
	for i in range(DisplayServer.get_screen_count()):
		var rect = DisplayServer.screen_get_usable_rect(i)
		if center_x >= rect.position.x and center_x < rect.end.x:
			return rect.end.y - window_size.y
	return bounds.end.y - window_size.y

func _physics_process(delta: float) -> void:
	var floor_y = get_floor_y()

	if dragging:
		var old_x = window_position.x
		window_position = Vector2(DisplayServer.mouse_get_position()) - drag_offset
		velocity_y = 0.0
		hurt_timer = 0.0
		var dx = window_position.x - old_x
		if abs(dx) > 1:
			$AnimatedSprite2D.play("left")
			$AnimatedSprite2D.flip_h = dx > 0
	else:
		$AnimatedSprite2D.flip_h = false
		velocity_y += gravity * delta
		window_position.y += velocity_y * delta
		if hurt_timer > 0:
			hurt_timer -= delta
			$AnimatedSprite2D.play("hurt")
		else:
			$AnimatedSprite2D.play("default")

	if window_position.y >= floor_y:
		if velocity_y > hurt_speed:
			hurt_timer = hurt_time
		window_position.y = floor_y
		velocity_y = 0.0
	if window_position.y <= bounds.position.y:
		window_position.y = bounds.position.y
		velocity_y = 0.0

	window_position.x = clamp(window_position.x, bounds.position.x, bounds.end.x - window_size.x)

	DisplayServer.window_set_position(Vector2i(window_position))

	var mouse = Vector2(DisplayServer.mouse_get_position())
	label.visible = Rect2(window_position, window_size).has_point(mouse) and not dragging

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = Vector2(DisplayServer.mouse_get_position()) - window_position
		else:
			dragging = false
			velocity_y = -jump_speed
