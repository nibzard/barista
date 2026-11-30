# ABOUTME: WakeBurst is the short pop of light when coffee wakes a sleepwalker.
# ABOUTME: Presentation only: drives a single GPU splash quad for a fixed time, then frees itself.
class_name WakeBurst
extends Node2D

const DURATION := 0.55
const BUTTER := Color("#F2C866")
const ESPRESSO := Color("#3B2418")
const CHALK := Color("#F4F0E6")
const SPLASH_SHADER_PATH := "res://shaders/wake_splash.gdshader"
const QUAD_SIZE := Vector2(140.0, 140.0)

# The tower bloom reuses the burst at a larger scale and a longer time.
var duration := DURATION
# How hard the burst bumps the camera when it appears.
var kick_strength := 0.22

var _age := 0.0
var _quad_material: ShaderMaterial = null


func _ready() -> void:
	CameraShake.kick_in(get_viewport(), kick_strength)
	_build_splash_quad()


func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
		return
	if _quad_material != null:
		_quad_material.set_shader_parameter("progress", progress())


func progress() -> float:
	return clampf(_age / duration, 0.0, 1.0)


func _build_splash_quad() -> void:
	if not ResourceLoader.exists(SPLASH_SHADER_PATH):
		return
	var quad := ColorRect.new()
	quad.name = "SplashQuad"
	quad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quad.size = QUAD_SIZE
	quad.position = -QUAD_SIZE * 0.5
	var mat := ShaderMaterial.new()
	mat.shader = load(SPLASH_SHADER_PATH) as Shader
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("butter_color", BUTTER)
	mat.set_shader_parameter("espresso_color", ESPRESSO)
	mat.set_shader_parameter("chalk_color", CHALK)
	mat.set_shader_parameter("seed", fposmod(position.x * 0.13 + position.y * 0.07 + 1.0, 17.0))
	quad.material = mat
	add_child(quad)
	_quad_material = mat
