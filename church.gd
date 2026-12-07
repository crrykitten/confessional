@tool
extends Node3D

@export var wood: Material

var stone := finish("#9f8c73")
var trim := finish("#cbb89a")
var paving := finish("#655c53")
var carpet := finish("#762936")
var gold := finish("#b68a47")
var glass := ShaderMaterial.new()

func _ready() -> void:
	glass.shader = preload("res://church_glass.gdshader")
	# The west wall meets the existing booth facade at both ends.
	block(Vector3(0, -0.001, -4.35), Vector3(8.6, 0.1, 12.3), paving, true)
	block(Vector3(-5.5, 2.61, -0.575), Vector3(2.5, 0.12, 3.65), wood)
	block(Vector3(-4.3, 2.1, -6.45), Vector3(0.1, 4.2, 8.1), stone, true)
	block(Vector3(-4.3, 2.1, 1.525), Vector3(0.1, 4.2, 0.55), stone, true)
	block(Vector3(-4.3, 3.375, -0.575), Vector3(0.1, 1.65, 3.65), stone)
	# Stone facing on the nave side only, cut around both door openings.
	block(Vector3(-4.248, 2.40, -0.575), Vector3(0.004, 0.54, 3.65), stone)
	block(Vector3(-4.248, 1.09, -2.32), Vector3(0.004, 2.08, 0.16), stone)
	block(Vector3(-4.248, 1.09, -0.545), Vector3(0.004, 2.08, 1.59), stone)
	block(Vector3(-4.248, 1.09, 1.20), Vector3(0.004, 2.08, 0.10), stone)
	block(Vector3(4.3, 2.1, -4.35), Vector3(0.1, 4.2, 12.3), stone, true)
	for doorway in [0.70, -1.79]:
		for offset in [-0.48, 0.48]:
			block(Vector3(-4.22, 1.11, doorway + offset), Vector3(0.07, 2.12, 0.06), wood)
		block(Vector3(-4.22, 2.18, doorway), Vector3(0.08, 0.10, 1.06), wood)
	for end in [-10.5, 1.8]:
		block(Vector3(0, 3.1, end), Vector3(8.7, 6.2, 0.16), stone, true)
	for side in [-1, 1]:
		var roof_angle: float = -side * atan2(1.9, 4.3)
		block(Vector3(side * 2.15, 5.15, -4.35), Vector3(4.78, 0.14, 12.3), wood).rotation.z = roof_angle
		for bay in range(4):
			var z := 0.25 - bay * 3.05
			if side == -1 and bay == 1:
				z = -3.25
			if side == 1 or bay > 0:
				window(Vector3(side * 4.235, 2.52, z), -side * PI / 2.0)
			block(Vector3(side * 2.15, 4.99, z - 1.45), Vector3(4.76, 0.20, 0.16), wood).rotation.z = roof_angle
		for row in range(5):
			pew(Vector3(side * 1.88, 0.05, -0.53 - row * 1.12))
		block(Vector3(side * 0.73, 0.056, -2.61), Vector3(0.024, 0.01, 7.42), gold)
		window(Vector3(side * 2.1, 2.8, -10.4), 0)
		window(Vector3(side * 2.1, 2.55, 1.70), PI)
	block(Vector3(0, 0.054, -2.61), Vector3(1.44, 0.01, 7.42), carpet)
	sanctuary()
	for z in [0.3, -4.0, -8.4]:
		for side in [-1, 1]:
			var light := OmniLight3D.new()
			light.position = Vector3(side * 1.85, 3.3, z)
			light.light_color = Color("#ffd4a2")
			light.light_energy = 3.4
			light.omni_range = 5.5
			light.shadow_enabled = true
			add_child(light)

func pew(center: Vector3) -> void:
	block(center + Vector3(0, 0.44, 0), Vector3(1.84, 0.08, 0.46), wood, true)
	block(center + Vector3(0, 0.69, 0.21), Vector3(1.84, 0.5, 0.07), wood)
	block(center + Vector3(0, 0.96, 0.21), Vector3(1.94, 0.055, 0.11), wood)
	for side in [-1, 1]:
		block(center + Vector3(0.9 * side, 0.35, 0), Vector3(0.09, 0.7, 0.51), wood)

func sanctuary() -> void:
	# Three shallow treads lead to the raised altar. A continuous slope lets
	# the character walk up and down without catching on each riser.
	block(Vector3(0, 0.26, -8.94), Vector3(8.5, 0.42, 3.14), wood, true)
	for step in range(3):
		var height := 0.14 * (step + 1)
		var z := -6.495 - 0.35 * step
		block(Vector3(0, 0.05 + height / 2, z), Vector3(8.5, height, 0.35), wood)
		block(Vector3(0, 0.05 + height, z + 0.15), Vector3(8.5, 0.012, 0.045), trim)
	var slope := StaticBody3D.new()
	var shape := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for x in [-4.25, 4.25]:
		points.append(Vector3(x, 0.049, -6.32))
		points.append(Vector3(x, 0.049, -7.37))
		points.append(Vector3(x, 0.47, -7.37))
	shape.points = points
	var collider := CollisionShape3D.new()
	collider.shape = shape
	slope.add_child(collider)
	add_child(slope)
	block(Vector3(0, 0.97, -8.82), Vector3(2.75, 1, 0.85), trim, true)
	block(Vector3(0, 1.50, -8.82), Vector3(3.1, 0.1, 1.04), stone)
	block(Vector3(0, 1.06, -8.38), Vector3(0.07, 0.55, 0.04), gold)
	block(Vector3(0, 1.18, -8.38), Vector3(0.35, 0.07, 0.04), gold)
	var cross := preload("res://crucifix.tscn").instantiate() as Node3D
	cross.position = Vector3(0, 3.25, -10.25)
	cross.rotation.y = PI
	cross.scale = Vector3.ONE * 4.5
	add_child(cross)
	for side in [-1, 1]:
		var candle := Node3D.new()
		candle.set_script(preload("res://candle.gd"))
		candle.position = Vector3(side * 1.14, 1.55, -8.82)
		add_child(candle)

func window(center: Vector3, angle: float) -> void:
	var panel := MeshInstance3D.new()
	var pane := QuadMesh.new()
	pane.size = Vector2(1.22, 2.44)
	panel.mesh = pane
	panel.material_override = glass
	panel.position = center
	panel.rotation.y = angle
	add_child(panel)

func block(center: Vector3, size: Vector3, material: Material, solid := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var part := MeshInstance3D.new()
	part.position = center
	part.mesh = mesh
	add_child(part)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
		part.add_child(body)
	return part

func finish(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.86
	return material
