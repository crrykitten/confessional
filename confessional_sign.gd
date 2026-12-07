extends Node3D

const BOUNDS := AABB(Vector3(-0.34, -0.15, -0.02), Vector3(0.68, 0.30, 0.19))
@export var priest_door: AnimatableBody3D

var board := Node3D.new()
var prompt := Label.new()
var is_open := true
var motion: Tween

func _ready() -> void:
	add_child(board)
	panel(board, Vector3(0.66, 0.27, 0.028), Color("#bb9055"))
	for front in [true, false]:
		var face := Node3D.new()
		board.add_child(face)
		face.rotation.x = 0.0 if front else PI
		face.position.z = 0.015 if front else -0.015
		panel(face, Vector3(0.635, 0.245, 0.004), Color("#163e32") if front else Color("#682832"))
		lettering(face, "CONFESSIONAL", 0.060, 29)
		lettering(face, "OPEN" if front else "CLOSED", -0.035, 60)

	var plaque := Node3D.new()
	priest_door.add_child(plaque)
	plaque.position = Vector3(0.45, 1.48, -0.047)
	plaque.rotation.y = PI
	panel(plaque, Vector3(0.55, 0.17, 0.016), Color("#51321c"))
	lettering(plaque, "PRIEST ACCESS ONLY", 0.0, 29)

	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -150
	prompt.offset_right = 150
	prompt.offset_top = 24
	prompt.offset_bottom = 50
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_constant_override("outline_size", 5)
	prompt.text = "Click to flip sign"
	prompt.hide()

func panel(parent: Node3D, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	parent.add_child(part)

func lettering(parent: Node3D, words: String, height: float, size: int) -> void:
	var label := Label3D.new()
	label.text = words
	label.position = Vector3(0, height, 0.009)
	label.pixel_size = 0.0015
	label.font_size = size
	label.modulate = Color("#ffdf9d")
	label.double_sided = false
	label.outline_size = 0
	parent.add_child(label)

func _process(_delta: float) -> void:
	prompt.visible = aimed_at()

func aimed_at() -> bool:
	var camera := get_viewport().get_camera_3d()
	if not camera or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or (motion and motion.is_running()):
		return false
	var origin := to_local(camera.global_position)
	var endpoint := to_local(camera.global_position - camera.global_basis.z * 2.0)
	return origin.z > 0.0 and BOUNDS.intersects_segment(origin, endpoint) != null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if aimed_at():
			get_viewport().set_input_as_handled()
			flip()

func flip() -> void:
	is_open = not is_open
	motion = create_tween().set_trans(Tween.TRANS_SINE)
	# Pull the board clear of the wall before turning it over.
	motion.tween_property(board, "position:z", 0.15, 0.12)
	motion.tween_property(board, "rotation:x", 0.0 if is_open else PI, 0.32)
	motion.tween_property(board, "position:z", 0.0, 0.12)
