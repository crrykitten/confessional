extends Node3D

const LEAF_BOUNDS := AABB(Vector3(0.0, 0.0, -0.09), Vector3(0.90, 2.08, 0.18))
const REACH := 2.2

@onready var leaf: AnimatableBody3D = $Leaf
@onready var prompt: Label = $Controls/Prompt

var is_open := false
var swing: Tween

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	prompt.visible = is_aimed_at(camera)
	if prompt.visible:
		if is_swing_blocked(camera.get_parent()):
			prompt.text = "Step back to move the door"
		else:
			prompt.text = "Click to close door" if is_open else "Click to open door"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var camera := get_viewport().get_camera_3d()
		if is_aimed_at(camera):
			get_viewport().set_input_as_handled()
			if not is_swing_blocked(camera.get_parent()):
				toggle_door()

func is_aimed_at(camera: Camera3D) -> bool:
	if not camera or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	var center := get_viewport().get_visible_rect().get_center()
	var origin := camera.project_ray_origin(center)
	var endpoint := origin + camera.project_ray_normal(center) * REACH
	return LEAF_BOUNDS.intersects_segment(leaf.to_local(origin), leaf.to_local(endpoint)) != null

func is_swing_blocked(player: Node3D) -> bool:
	var position_in_door := to_local(player.global_position)
	return (position_in_door.x > -0.20 and position_in_door.z < 0.20
		and Vector2(position_in_door.x, position_in_door.z).length() < 1.10)

func toggle_door() -> void:
	is_open = not is_open
	if swing:
		swing.kill()
	swing = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	swing.tween_property(leaf, "rotation:y", PI / 2.0 if is_open else 0.0, 0.45)
