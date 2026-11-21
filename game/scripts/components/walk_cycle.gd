# ABOUTME: WalkCycle turns a walking speed into the bob and sway of a sleepy shuffle.
# ABOUTME: Pure presentation math: the owner applies the numbers to its visual node.
class_name WalkCycle
extends RefCounted

# One step per this many pixels of travel, so a faster walker steps faster.
const STRIDE_PIXELS := 15.0
# The speed that gives the full bob and sway. Slower walkers shuffle softer.
const FULL_SPEED := 60.0
const BOB_PIXELS := 3.0
# The side-to-side lurch of a sleepwalker, as a skew in radians.
const SWAY_SKEW := 0.09
# How fast the gait fades in and out when the walker starts or stops.
const BLEND_PER_SECOND := 6.0
# A standing sleeper still breathes: one slow sway with no bob.
const IDLE_RATE := 1.6
const IDLE_SKEW := 0.025

# The owner can tune the gait: the awake barista walks faster and upright.
var full_speed := FULL_SPEED
var stride_pixels := STRIDE_PIXELS
var sway_skew := SWAY_SKEW
var phase := 0.0
var amount := 0.0
var _idle_phase := 0.0


func step(delta: float, speed: float) -> void:
	var target := clampf(speed / full_speed, 0.0, 1.0)
	amount = move_toward(amount, target, BLEND_PER_SECOND * delta)
	phase = fmod(phase + speed / stride_pixels * PI * delta, TAU)
	_idle_phase = fmod(_idle_phase + IDLE_RATE * delta, TAU)


func bob() -> float:
	# The body lifts on every step, twice per full cycle.
	return absf(sin(phase)) * BOB_PIXELS * amount


func sway() -> float:
	var walk := sin(phase) * sway_skew * amount
	var idle := sin(_idle_phase) * IDLE_SKEW * (1.0 - amount)
	return walk + idle
