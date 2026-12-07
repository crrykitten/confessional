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
	add_rosary()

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

func add_rosary() -> void:
	var strand := Node3D.new()
	strand.name = "DeskRosary"
	strand.position.x = 0.20
	add_child(strand)

	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#7a3322")
	wood.roughness = 0.42
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("#be9154")
	brass.metallic = 0.55
	brass.roughness = 0.4

	var bead := SphereMesh.new()
	bead.radius = 0.0042
	bead.height = 0.0084
	bead.radial_segments = 10
	bead.rings = 5
	bead.material = wood

	var points := PackedVector3Array()
	for index in range(54):
		var angle := TAU * index / 54.0
		var x := 0.184 + sin(angle) * 0.067
		var z := 0.025 + cos(angle) * 0.093
		points.append(Vector3(x, 0.006, z))
		add_bead(strand, points[index], bead, 1.3 if index % 11 == 0 else 1.0)

	for index in range(points.size()):
		add_link(strand, points[index], points[(index + 1) % points.size()], brass)

	var previous := points[2]
	for index in range(1, 6):
		var progress := index / 5.0
		var x := lerpf(points[2].x, 0.303, progress)
		var point := Vector3(x, 0.006, lerpf(points[2].z, 0.164, progress))
		add_link(strand, previous, point, brass)
		add_bead(strand, point, bead, 1.25 if index == 1 or index == 5 else 1.0)
		previous = point

	add_link(strand, previous, Vector3(0.315, 0.004, 0.177), brass)
	add_box(strand, Vector3(0.315, 0.003, 0.191), Vector3(0.006, 0.006, 0.028), brass)
	add_box(strand, Vector3(0.315, 0.003, 0.185), Vector3(0.018, 0.006, 0.006), brass)

func add_bead(strand: Node3D, center: Vector3, mesh: SphereMesh, size: float) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = center
	part.scale = Vector3.ONE * size
	strand.add_child(part)

func add_link(strand: Node3D, start: Vector3, end: Vector3, material: Material) -> void:
	var cord := CylinderMesh.new()
	cord.top_radius = 0.001
	cord.bottom_radius = 0.001
	cord.height = start.distance_to(end)
	cord.radial_segments = 6
	cord.material = material
	var part := MeshInstance3D.new()
	part.mesh = cord
	part.position = (start + end) * 0.5
	part.quaternion = Quaternion(Vector3.UP, (end - start).normalized())
	strand.add_child(part)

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
