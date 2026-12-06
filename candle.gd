extends Node3D
var flame: MeshInstance3D
var time = 0.0

func _ready():
	# Brass holder
	cylinder(0.085, 0.085, 0.015, 0.0075, "#967039", true)
	cylinder(0.025, 0.045, 0.04, 0.035, "#967039", true)
	cylinder(0.055, 0.035, 0.02, 0.065, "#B58A42", true)

	# Ivory candle wax
	cylinder(0.04, 0.04, 0.2, 0.175, "#E8C998", false)

	# Wick
	cylinder(0.002, 0.002, 0.015, 0.2825, "#211711", false)

	# Glowing flame
	flame = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.012
	sphere.height = 0.055
	flame.mesh = sphere
	flame.position.y = 0.31

	var mat = StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color("#FFAB32")
	mat.emission_energy_multiplier = 5.0
	mat.albedo_color = Color("#FFF1A0")

	flame.material_override = mat
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flame)

func cylinder(top, bottom, height, y, colour, metal):
	var object = MeshInstance3D.new()
	var mesh = CylinderMesh.new()

	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height

	object.mesh = mesh
	object.position.y = y

	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(colour)
	mat.metallic = 0.65 if metal else 0.0
	mat.roughness = 0.35 if metal else 0.8

	object.material_override = mat
	add_child(object)

func _process(delta):
	time += delta

	flame.scale.y = 1.0 + sin(time * 7.0) * 0.12
	flame.scale.x = 1.0 + sin(time * 11.0) * 0.08
	flame.position.x = sin(time * 5.0) * 0.003
	flame.rotation.z = sin(time * 6.0) * 0.08
