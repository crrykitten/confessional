extends Node3D

const BOUNDS := AABB(Vector3(-0.052, 0, -0.071), Vector3(0.104, 0.03, 0.142))
const REACH := 1.6
const WATCH_HALF_SIZE := Vector2(0.052, 0.071)
const FACE_HEIGHT := 0.024

@export var desk: MeshInstance3D

var watch: Node3D
var prompt: Label
var held := false
var face_up := true
var flip_motion: Tween

func _ready() -> void:
	watch = Node3D.new()
	add_child(watch)
	build_watch()

	var layer := CanvasLayer.new()
	add_child(layer)
	prompt = Label.new()
	layer.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -180
	prompt.offset_right = 180
	prompt.offset_top = 81
	prompt.offset_bottom = 107
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_color_override("font_outline_color", Color("#21160f"))
	prompt.add_theme_constant_override("outline_size", 5)
	prompt.hide()

func _process(_delta: float) -> void:
	var available := can_use_watch(get_viewport().get_camera_3d())
	prompt.visible = available or (held and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	if held:
		prompt.text = "F  Put down watch  ·  Scroll to flip" if available else "Aim at a clear spot on the desk  ·  Scroll to flip"
	else:
		prompt.text = "F  Pick up pocket watch"

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if held and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			flip_watch()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("use_pocket_watch"):
		var camera := get_viewport().get_camera_3d()
		if held:
			var spot = find_desk_spot(camera)
			if spot != null:
				put_down(spot)
				get_viewport().set_input_as_handled()
		elif can_use_watch(camera):
			get_viewport().set_input_as_handled()
			pick_up(camera)

func can_use_watch(camera: Camera3D) -> bool:
	if not camera or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	if held:
		return find_desk_spot(camera) != null
	if not is_on_booth_side(desk.to_local(camera.global_position)):
		return false
	var center := get_viewport().get_visible_rect().get_center()
	var origin := camera.project_ray_origin(center)
	var endpoint := origin + camera.project_ray_normal(center) * REACH
	return BOUNDS.intersects_segment(to_local(origin), to_local(endpoint)) != null

func find_desk_spot(camera: Camera3D) -> Variant:
	var center := get_viewport().get_visible_rect().get_center()
	var origin := desk.to_local(camera.project_ray_origin(center))
	var direction := desk.global_basis.inverse() * camera.project_ray_normal(center)
	var surface := desk.get_aabb()
	if direction.y >= 0.0 or not is_on_booth_side(origin):
		return null
	var distance := (surface.end.y - origin.y) / direction.y
	if distance < 0.0 or distance > REACH:
		return null
	var point := origin + direction * distance
	var tabletop := Rect2(Vector2(surface.position.x, surface.position.z),
		Vector2(surface.size.x, surface.size.z))
	var target := Vector2(point.x, point.z)
	if not tabletop.has_point(target):
		return null
	target = target.clamp(tabletop.position + WATCH_HALF_SIZE, tabletop.end - WATCH_HALF_SIZE)
	var spot := desk.to_global(Vector3(target.x, surface.end.y, target.y))
	if is_clear(spot):
		return spot
	return null

func is_on_booth_side(local_camera: Vector3) -> bool:
	var surface := desk.get_aabb()
	return local_camera.z > 0.0 and local_camera.x > surface.position.x and local_camera.x < surface.end.x

func is_clear(spot: Vector3) -> bool:
	var footprint := AABB(spot + BOUNDS.position, BOUNDS.size)
	for prop in get_tree().get_nodes_in_group("desk_props"):
		for part in prop.find_children("*", "MeshInstance3D", true, false):
			if part.is_visible_in_tree() and footprint.intersects(part.global_transform * part.get_aabb()):
				return false
	return true

func pick_up(camera: Camera3D) -> void:
	held = true
	watch.reparent(camera, false)
	watch.position = Vector3(0.12, -0.092, -0.39)
	watch.rotation = Vector3(PI / 2.0, 0.0 if face_up else PI, -0.12)

func flip_watch() -> void:
	face_up = not face_up
	if flip_motion:
		flip_motion.kill()
	var angle := 0.0 if face_up else PI
	flip_motion = create_tween().set_trans(Tween.TRANS_SINE)
	flip_motion.tween_property(watch, "rotation:y", angle, 0.22)

func put_down(spot: Vector3) -> void:
	held = false
	if flip_motion:
		flip_motion.kill()
	global_position = spot
	watch.reparent(self, false)
	watch.transform = Transform3D.IDENTITY
	if not face_up:
		watch.rotation.x = PI
		watch.position.y = FACE_HEIGHT

func build_watch() -> void:
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("#bc8750")
	brass.metallic = 0.38
	brass.roughness = 0.36
	var enamel := StandardMaterial3D.new()
	enamel.albedo_color = Color("#e8d5ac")
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color("#272523")

	add_disc(0.047, 0.016, Vector3(0, 0.008, 0), brass)
	add_disc(0.040, 0.003, Vector3(0, 0.017, 0), enamel)
	add_disc(0.009, 0.008, Vector3(0, 0.008, -0.052), brass).rotation.x = PI / 2.0
	var bow := TorusMesh.new()
	bow.inner_radius = 0.007
	bow.outer_radius = 0.010
	bow.rings = 16
	bow.ring_segments = 8
	add_part(bow, Vector3(0, 0.006, -0.061), brass)

	for index in range(12):
		var angle := index * TAU / 12.0
		var length := 0.007 if index % 3 == 0 else 0.004
		add_mark(length, 0.033, 0.019, angle, ink)
	add_mark(0.020, 0.010, 0.021, PI / 3.0, ink)
	add_mark(0.028, 0.014, 0.021, -PI / 3.0, ink)
	add_disc(0.003, 0.002, Vector3(0, 0.022, 0), brass)

func add_mark(length: float, radius: float, height: float, angle: float, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.0016, 0.001, length)
	var center := Vector3(-sin(angle) * radius, height, -cos(angle) * radius)
	add_part(box, center, material).rotation.y = angle

func add_disc(radius: float, height: float, center: Vector3, material: Material) -> MeshInstance3D:
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = height
	return add_part(disc, center, material)

func add_part(mesh: Mesh, center: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = center
	watch.add_child(part)
	return part
