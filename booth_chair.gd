@tool
extends Node3D

func _ready() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#573522")
	wood.roughness = 0.83

	add_part(Vector3(0, 0.43, 0), Vector3(0.44, 0.065, 0.44), wood)
	for x in [-0.18, 0.18]:
		add_part(Vector3(x, 0.2, -0.17), Vector3(0.05, 0.4, 0.05), wood)
		add_part(Vector3(x, 0.44, 0.18), Vector3(0.055, 0.88, 0.055), wood)
	add_part(Vector3(0, 0.79, 0.18), Vector3(0.37, 0.16, 0.045), wood)
	add_part(Vector3(0, 0.58, 0.18), Vector3(0.37, 0.055, 0.04), wood)

func add_part(center: Vector3, size: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var part := MeshInstance3D.new()
	part.mesh = box
	part.position = center
	add_child(part)
