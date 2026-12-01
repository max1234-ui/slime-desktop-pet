extends Node2D

var speed = 300
var direction = Vector2(1, 0)
var screen_size = Vector2()
var window_size = Vector2(128, 64)
var window_position = Vector2()

var velocity_y := 0.0
var gravity := 1800.0
var jump_speed := 900.0
var dragging := false
var drag_offset := Vector2.ZERO

func _ready():
	screen_size = Vector2(DisplayServer.screen_get_size())
	window_position = Vector2(DisplayServer.window_get_position())
	DisplayServer.window_set_size(Vector2i(window_size))

func _physics_process(delta: float) -> void:
	var floor_y = screen_size.y - window_size.y

	if dragging:
		var old_x = window_position.x
		window_position = Vector2(DisplayServer.mouse_get_position()) - drag_offset
		velocity_y = 0.0
		var dx = window_position.x - old_x
		if abs(dx) > 1:
			$AnimatedSprite2D.play("left" if dx < 0 else "right")
	else:
		window_position.x += direction.x * speed * delta
		velocity_y += gravity * delta
		window_position.y += velocity_y * delta

		if window_position.x <= 0 or window_position.x >= screen_size.x - window_size.x:
			direction.x *= -1
		$AnimatedSprite2D.play("left" if direction.x < 0 else "right")

	if window_position.y >= floor_y:
		window_position.y = floor_y
		velocity_y = 0.0
	if window_position.y <= 0:
		window_position.y = 0
		velocity_y = 0.0

	window_position.x = clamp(window_position.x, 0, screen_size.x - window_size.x)

	DisplayServer.window_set_position(Vector2i(window_position))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = Vector2(DisplayServer.mouse_get_position()) - window_position
		else:
			dragging = false
			velocity_y = -jump_speed
