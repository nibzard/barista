# ABOUTME: CityLookStage wires one CityLook into the live city: dusk light, weather, paper grain.
# ABOUTME: The tower switch-off brings the morning: the dusk lifts over the whole city.
class_name CityLookStage
extends Node2D

# The style lab sunrise beat, section 19 step 9: the switch is the reward.
const SUNRISE_SECONDS := 2.4
# The paper grain overlay sits above the interface, so the whole screen reads
# as one sheet of paper, ART_DIRECTION sections 3 and 14.
const PAPER_LAYER := 8
const FOG_BAND_Y := 60.0
const PAPER_TOOTH_PATH := "res://assets/art/textures/paper_tooth.png"
const RAIN_PUDDLE_SHADER_PATH := "res://shaders/rain_puddle.gdshader"
const PUDDLE_SPACING := 420.0
const PUDDLE_SIZE := Vector2(132.0, 56.0)
const WIND_PERIOD := 5.2
const WIND_INTENSITY := 0.65

var _look: CityLook
var _modulate: CanvasModulate
var _weather: CPUParticles2D
var _paper: ColorRect
var _morning := false
var _fog_banks: Array[Sprite2D] = []
var _fog_base_x: Array[float] = []
var _puddle_materials: Array[ShaderMaterial] = []
var _puddle_count := 0
var _wind_time := 0.0


func setup(look: CityLook, world_size: Vector2) -> void:
	# One stage per city build. A city without a look stays plain.
	if look == null:
		return
	_look = look
	_modulate = CanvasModulate.new()
	_modulate.name = "DuskLight"
	_modulate.color = look.dusk_light
	add_child(_modulate)
	_build_weather(world_size)
	_build_paper()


func bring_morning(instant := false) -> void:
	# The city wakes: the dusk lifts and the morning light floods in.
	if _look == null or _morning:
		return
	_morning = true
	if instant or SUNRISE_SECONDS <= 0.0:
		_modulate.color = _look.morning_light
		_set_puddle_morning(1.0)
		return
	var sunrise := create_tween().set_parallel()
	sunrise.tween_property(_modulate, "color", _look.morning_light, SUNRISE_SECONDS)
	for mat: ShaderMaterial in _puddle_materials:
		sunrise.tween_property(mat, "shader_parameter/morning", 1.0, SUNRISE_SECONDS)


func _process(delta: float) -> void:
	if _look == null:
		return
	_wind_time += delta
	if not _fog_banks.is_empty():
		for i: int in range(_fog_banks.size()):
			var gust := WindGust.sample_at(
				_wind_time,
				Vector2(_fog_base_x[i], FOG_BAND_Y),
				WIND_PERIOD,
				WIND_INTENSITY,
				Vector2(0.0012, 0.0),
				i + 1
			)
			_fog_banks[i].position.x = _fog_base_x[i] + gust.x * 38.0
	if _weather != null and _look.weather == CityLook.Weather.FALLING_LEAVES:
		var gust := WindGust.response(_wind_time, WIND_PERIOD, WIND_INTENSITY)
		_weather.gravity = Vector2(-28.0 * gust.x + 8.0 * gust.z, 4.0)


func puddle_count() -> int:
	return _puddle_count


func _set_puddle_morning(value: float) -> void:
	for mat: ShaderMaterial in _puddle_materials:
		mat.set_shader_parameter("morning", value)


func is_morning() -> bool:
	return _morning


func weather_kind() -> int:
	return _look.weather if _look != null else -1


func dusk_color() -> Color:
	return _modulate.color if _modulate != null else Color.WHITE


func _build_weather(world_size: Vector2) -> void:
	# One light weather layer over the whole city, cheap for Android.
	match _look.weather:
		CityLook.Weather.DRIZZLE:
			_weather = _particles(world_size, 120, Vector2(0, 520), 1.4)
			_weather.texture = _rain_streak()
			_weather.scale_amount_min = 0.9
			_weather.scale_amount_max = 1.2
			_build_puddles(world_size)
		CityLook.Weather.FALLING_LEAVES:
			_weather = _particles(world_size, 22, Vector2(-30, 60), 12.5)
			_weather.texture = _soft_dot(14)
			_weather.scale_amount_min = 0.8
			_weather.scale_amount_max = 1.3
			_weather.angular_velocity_min = -90.0
			_weather.angular_velocity_max = 90.0
		CityLook.Weather.CLEAR_FOG:
			for side: int in 2:
				var fog := Sprite2D.new()
				fog.name = "FogBank%d" % side
				fog.texture = _soft_dot(256)
				var base_x := world_size.x * (0.25 + 0.5 * float(side))
				fog.position = Vector2(base_x, FOG_BAND_Y)
				fog.scale = Vector2(3.2, 1.1)
				fog.modulate = _look.weather_color
				add_child(fog)
				_fog_banks.append(fog)
				_fog_base_x.append(base_x)
	if _weather != null:
		add_child(_weather)


func _build_puddles(world_size: Vector2) -> void:
	if not ResourceLoader.exists(RAIN_PUDDLE_SHADER_PATH):
		return
	var shader := load(RAIN_PUDDLE_SHADER_PATH) as Shader
	var palette := ArtPalette.world()
	var container := Node2D.new()
	container.name = "RainPuddles"
	add_child(container)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var x := 210.0
	var idx := 0
	while x < world_size.x - 160.0:
		var puddle := ColorRect.new()
		puddle.name = "Puddle%d" % idx
		puddle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var size := PUDDLE_SIZE * rng.randf_range(0.85, 1.2)
		puddle.size = size
		puddle.position = Vector2(
			x - size.x * 0.5, world_size.y * rng.randf_range(0.81, 0.91) - size.y * 0.5
		)
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("seed", float(idx + 1) * 3.7)
		if palette != null:
			mat.set_shader_parameter("water_color", Color(palette.rain, 0.48))
			mat.set_shader_parameter("reflect_color", Color(palette.butter, 0.52))
			mat.set_shader_parameter("chalk_color", Color(palette.cream, 0.42))
		puddle.material = mat
		container.add_child(puddle)
		_puddle_materials.append(mat)
		_puddle_count += 1
		idx += 1
		x += PUDDLE_SPACING + rng.randf_range(-50.0, 60.0)


func _particles(
	world_size: Vector2, amount: int, velocity: Vector2, lifetime: float
) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.name = "Weather"
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.position = Vector2(world_size.x * 0.5, -20.0)
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(world_size.x * 0.6, 10.0)
	particles.direction = velocity.normalized()
	particles.spread = 4.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = velocity.length() * 0.85
	particles.initial_velocity_max = velocity.length() * 1.15
	particles.color = _look.weather_color
	return particles


func _build_paper() -> void:
	# The engine part of the style lab, now on the live screen: cream paper
	# grain over everything, so every scene shares one ground.
	var layer := CanvasLayer.new()
	layer.name = "PaperLayer"
	layer.layer = PAPER_LAYER
	add_child(layer)
	_paper = ColorRect.new()
	_paper.name = "PaperGrain"
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/paper_grain.gdshader")
	if ResourceLoader.exists(PAPER_TOOTH_PATH):
		material.set_shader_parameter("paper_tex", load(PAPER_TOOTH_PATH))
		material.set_shader_parameter("use_paper_tex", 1.0)
	_paper.material = material
	layer.add_child(_paper)


func _soft_dot(dot_size: int) -> GradientTexture2D:
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	var dot := GradientTexture2D.new()
	dot.gradient = fade
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = dot_size
	dot.height = dot_size
	return dot


func _rain_streak() -> GradientTexture2D:
	# Steamtle drizzle reads as chalk strokes, ART_DIRECTION section 6.
	var streak := _soft_dot(4)
	streak.fill = GradientTexture2D.FILL_LINEAR
	streak.fill_from = Vector2(0.5, 1.0)
	streak.fill_to = Vector2(0.5, 0.0)
	streak.width = 3
	streak.height = 24
	return streak
