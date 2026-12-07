extends Node3D

const BOOK_BOUNDS := AABB(Vector3(-0.10, 0, -0.13), Vector3(0.20, 0.04, 0.26))
const NOTES_PATH := "user://journal_notes.cfg"

var notes := ConfigFile.new()
var screen: ColorRect
var prompt: Label
var tabs: TabContainer
var close_button: Button

func _ready() -> void:
	add_part(Vector3(0, 0.003, 0), Vector3(0.20, 0.006, 0.25), Color("#34534b"))
	add_part(Vector3(0.003, 0.018, 0), Vector3(0.184, 0.026, 0.236), Color("#e1c59b"))
	add_part(Vector3(0, 0.034, 0), Vector3(0.20, 0.006, 0.25), Color("#34534b"))
	add_part(Vector3(-0.094, 0.019, 0), Vector3(0.013, 0.032, 0.25), Color("#29433d"))
	var title := Label3D.new()
	title.text = "JOURNAL"
	title.font_size = 28
	title.pixel_size = 0.0012
	title.outline_size = 0
	title.modulate = Color("#e6c381")
	title.rotation.x = -PI / 2.0
	title.position.y = 0.038
	add_child(title)
	notes.load(NOTES_PATH)
	setup_screen()

func _process(_delta: float) -> void:
	prompt.visible = is_aimed_at()

func _input(event: InputEvent) -> void:
	if screen.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		set_screen_open(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_aimed_at():
			get_viewport().set_input_as_handled()
			set_screen_open(true)

func is_aimed_at() -> bool:
	var camera := get_viewport().get_camera_3d()
	if not camera or screen.visible or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	var center := get_viewport().get_visible_rect().get_center()
	var origin := camera.project_ray_origin(center)
	var endpoint := origin + camera.project_ray_normal(center) * 2.0
	return BOOK_BOUNDS.intersects_segment(to_local(origin), to_local(endpoint)) != null

func set_screen_open(open: bool) -> void:
	screen.visible = open
	get_viewport().get_camera_3d().set_interface_open(open)
	if open:
		prompt.hide()
		close_button.grab_focus()

func add_part(center: Vector3, size: Vector3, tint: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.85
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var part := MeshInstance3D.new()
	part.mesh = box
	part.position = center
	add_child(part)

func setup_screen() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	prompt = Label.new()
	layer.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -120
	prompt.offset_right = 120
	prompt.offset_top = 24
	prompt.offset_bottom = 48
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_color_override("font_outline_color", Color("#21160f"))
	prompt.add_theme_constant_override("outline_size", 5)
	prompt.text = "Click to open journal"
	prompt.hide()

	screen = ColorRect.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.color = Color("#120e0bd9")
	screen.hide()

	var margin := MarginContainer.new()
	screen.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	var panel := PanelContainer.new()
	margin.add_child(panel)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#282019")
	frame.border_color = Color("#856545")
	frame.set_border_width_all(1)
	frame.content_margin_left = 18
	frame.content_margin_right = 18
	frame.content_margin_top = 14
	frame.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", frame)

	var content := VBoxContainer.new()
	panel.add_child(content)
	content.add_theme_constant_override("separation", 12)
	var header := HBoxContainer.new()
	content.add_child(header)
	var heading := Label.new()
	heading.text = "Journal"
	heading.add_theme_font_size_override("font_size", 25)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	close_button = Button.new()
	close_button.text = "Close"
	header.add_child(close_button)
	close_button.pressed.connect(set_screen_open.bind(false))

	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(tabs)
	add_notes_tab("Confessions", "Write down what you hear in the confessional…")
	add_notes_tab("Clues", "Record details worth remembering…")
	var hint := RichTextLabel.new()
	hint.name = "Hint"
	hint.text = "Sit in the chair and look through the grille. The Bible on the desk also opens."
	tabs.add_child(hint)

func add_notes_tab(tab_name: String, placeholder: String) -> void:
	var page := TextEdit.new()
	page.name = tab_name
	page.placeholder_text = placeholder
	page.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var key := tab_name.to_lower()
	page.text = notes.get_value("journal", key, "")
	tabs.add_child(page)
	page.text_changed.connect(save_note.bind(page, key))

func save_note(page: TextEdit, key: String) -> void:
	notes.set_value("journal", key, page.text)
	var result := notes.save(NOTES_PATH)
	if result != OK:
		push_warning("Could not save journal notes: " + error_string(result))
