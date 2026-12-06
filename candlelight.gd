extends OmniLight3D
var time = 0.0
var noise = FastNoiseLite.new()

func _ready():
	noise.frequency = 2.5

func _process(delta):
	time += delta

	var flicker = noise.get_noise_1d(time)
	var small_flicker = noise.get_noise_1d(time * 4)

	light_energy = 2.5 + flicker * 0.8 + small_flicker * 0.3
