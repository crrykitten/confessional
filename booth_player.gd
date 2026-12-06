extends CharacterBody3D

const WALK_SPEED := 1.65
const STANDING_EYE_HEIGHT := 1.52
const SEATED_EYE_HEIGHT := 1.19
const SIT_REACH := 0.85

@export var chair: Node3D
@export var grille: Node3D

@onready var camera: Camera3D = $Camera3D
@onready var prompt: Label = $Controls/SeatPrompt

var seated := false

func _physics_process(delta: float) -> void:
	prompt.visible = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and (seated or can_sit())
	prompt.text = "E  Stand up" if seated else "E  Sit down"
	if seated:
		return

	var move_input := Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		move_input = Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_back")
	var direction := basis * Vector3(move_input.x, 0.0, move_input.y)
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	velocity += get_gravity() * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and event.is_action_pressed("use_chair"):
		if seated or can_sit():
			toggle_seat()
			get_viewport().set_input_as_handled()

func can_sit() -> bool:
	return global_position.distance_to(chair.global_position) <= SIT_REACH

func toggle_seat() -> void:
	seated = not seated
	velocity = Vector3.ZERO
	if seated:
		global_position = chair.global_position
		var target := grille.global_position
		look_at(Vector3(target.x, global_position.y, target.z))
		camera.position.y = SEATED_EYE_HEIGHT
		camera.rotation.x = atan2(target.y - camera.global_position.y,
			Vector2(target.x - global_position.x, target.z - global_position.z).length())
	else:
		global_position = chair.to_global(Vector3(0.56, 0.0, 0.0))
		camera.position.y = STANDING_EYE_HEIGHT
