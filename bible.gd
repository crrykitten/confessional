extends Node3D

const CLOSED_BOUNDS = AABB(Vector3(-0.01, 0.0, -0.14), Vector3(0.20, 0.055, 0.28))
const LEFT_PAGE_BOUNDS = AABB(Vector3(-0.19, 0.0, -0.14), Vector3(0.19, 0.055, 0.28))

var cover_hinge: Node3D
var left_page: Node3D
var prompt: Label
var is_open := false
var cover_motion: Tween

func _ready() -> void:
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color("#351e18")
	leather.roughness = 0.9

	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("#e4cca0")
	paper.roughness = 0.95

	add_box(self, Vector3(0.09, 0.005, 0), Vector3(0.18, 0.01, 0.27), leather)
	add_box(self, Vector3(0.09, 0.025, 0), Vector3(0.166, 0.031, 0.253), paper)
	add_box(self, Vector3(0.0, 0.025, 0), Vector3(0.015, 0.045, 0.27), leather)
	add_text(self, Vector3(0.09, 0.041, 0), "He maketh me\nto lie down in\ngreen pastures:\nhe leadeth me beside\nthe still waters.", 18, 0.00085, Color("#382619"))

	cover_hinge = Node3D.new()
	cover_hinge.position.y = 0.046
	add_child(cover_hinge)
	add_box(cover_hinge, Vector3(0.09, 0, 0), Vector3(0.18, 0.009, 0.27), leather)
	add_text(cover_hinge, Vector3(0.09, 0.005, -0.02), "HOLY\nBIBLE", 36, 0.0015, Color("#e4bd70"))

	left_page = Node3D.new()
	add_child(left_page)
	add_box(left_page, Vector3(-0.09, 0.025, 0), Vector3(0.166, 0.031, 0.253), paper)
	add_text(left_page, Vector3(-0.09, 0.041, 0), "PSALM 23\n\nThe LORD is\nmy shepherd;\nI shall not want.", 18, 0.00085, Color("#382619"))
	left_page.hide()

	var interface := CanvasLayer.new()
	add_child(interface)
	prompt = Label.new()
	interface.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	prompt.offset_left = -120
	prompt.offset_right = 120
	prompt.offset_top = 24
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_color_override("font_outline_color", Color("#21160f"))
	prompt.add_theme_constant_override("outline_size", 5)
	prompt.hide()

func _process(_delta: float) -> void:
	prompt.visible = is_aimed_at()
	prompt.text = "Click to close Bible" if is_open else "Click to open Bible"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_aimed_at():
			get_viewport().set_input_as_handled()
			toggle_cover()

func is_aimed_at() -> bool:
	var camera := get_viewport().get_camera_3d()
	if not camera or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false

	var center := camera.get_viewport().get_visible_rect().get_center()
	var origin := camera.project_ray_origin(center)
	var endpoint := origin + camera.project_ray_normal(center) * 2.0
	var local_origin := to_local(origin)
	var local_endpoint := to_local(endpoint)
	return (CLOSED_BOUNDS.intersects_segment(local_origin, local_endpoint) != null
		or (is_open and LEFT_PAGE_BOUNDS.intersects_segment(local_origin, local_endpoint) != null))

func toggle_cover() -> void:
	is_open = not is_open
	if cover_motion:
		cover_motion.kill()
	left_page.hide()

	cover_motion = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	cover_motion.tween_property(cover_hinge, "rotation:z", PI if is_open else 0.0, 0.36)
	cover_motion.tween_property(cover_hinge, "position:y", 0.006 if is_open else 0.046, 0.36)
	if is_open:
		cover_motion.chain().tween_callback(left_page.show)

func add_box(parent: Node3D, center: Vector3, size: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var part := MeshInstance3D.new()
	part.mesh = box
	part.position = center
	parent.add_child(part)

func add_text(parent: Node3D, center: Vector3, words: String, size: int, scale_per_pixel: float, ink: Color) -> void:
	var lettering := Label3D.new()
	lettering.text = words
	lettering.font_size = size
	lettering.pixel_size = scale_per_pixel
	lettering.modulate = ink
	lettering.outline_size = 0
	lettering.double_sided = false
	lettering.position = center
	lettering.rotation.x = -PI / 2.0
	parent.add_child(lettering)
