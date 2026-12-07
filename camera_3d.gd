extends Camera3D
@export var sensitivity = 0.002
var interface_open := false

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if interface_open:
		return

	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			get_parent().rotate_y(-event.relative.x * sensitivity)
			rotation.x -= event.relative.y * sensitivity
			rotation.x = clamp(
				rotation.x,
				deg_to_rad(-75),
				deg_to_rad(75)
			)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()

func set_interface_open(open: bool) -> void:
	interface_open = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
