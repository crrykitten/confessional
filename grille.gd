extends Node3D
func _ready():
	var material = StandardMaterial3D.new()
	material.albedo_color = Color("#382116")
	material.roughness = 0.85

	for direction in [-1, 1]:
		for i in range(-9, 10):
			var offset = i * 0.18
			var start = max(-0.9, -0.505 - offset)
			var end = min(0.9, 0.505 - offset)

			if start >= end:
				continue

			var bar = MeshInstance3D.new()
			var box = BoxMesh.new()

			var length = (end - start) * sqrt(2.0)

			box.size = Vector3(length, 0.028, 0.025)
			bar.mesh = box
			bar.material_override = material

			var centre = (start + end) / 2.0

			bar.position = Vector3(
				centre,
				direction * (centre + offset),
				direction * 0.0125
			)

			bar.rotation.z = direction * PI / 4.0
			add_child(bar)
