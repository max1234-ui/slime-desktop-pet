extends Node2D

var speed = 300
var direction = Vector2(1, 0)
var screen_size = Vector2()
var window_size = Vector2(500, 500)
var window_position = Vector2() # Added missing variable

func _ready():
	screen_size = Vector2(DisplayServer.screen_get_size())
	# Initialize position with the current window position
	window_position = Vector2(DisplayServer.window_get_position())
	# Optional: force the window to match your window_size variable
	DisplayServer.window_set_size(Vector2i(window_size))

func _physics_process(delta: float) -> void:
	window_position += direction * speed * delta
	window_position.x = clamp(window_position.x, 0, screen_size.x - window_size.x)
	window_position.y = clamp(window_position.y, 0, screen_size.y - window_size.y)
	DisplayServer.window_set_position(Vector2i(window_position))

	if window_position.x <= 0 or window_position.x >= screen_size.x - window_size.x:
		direction.x *= -1
	if window_position.y <= 0 or window_position.y >= screen_size.y - window_size.y:
		direction.y *= -1
