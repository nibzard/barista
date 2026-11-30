# ABOUTME: WindGust computes coherent damped-spring wind gusts with recoil and spatial wave lag.
# ABOUTME: Pure static helpers from common/wind.glsl for fog, leaves, and swaying props.
class_name WindGust
extends RefCounted


static func spring_harmonic(phase: float, harmonic: float) -> float:
	# Steady periodic response of a damped spring to cos(n * phase).
	var ratio := harmonic / 3.35
	var real_part := 1.0 - ratio * ratio
	var loss := 2.0 * 0.24 * ratio
	return (
		(real_part * cos(harmonic * phase) + loss * sin(harmonic * phase))
		/ (real_part * real_part + loss * loss)
	)


static func response(
	seconds: float, period: float, intensity: float, flutter_phase := 0.0
) -> Vector3:
	# Returns Vector3(bend, roll, flutter) in dimensionless units / radians.
	var strength := clampf(intensity, 0.0, 1.0)
	if strength <= 0.0 or period <= 0.0:
		return Vector3.ZERO
	var phase := TAU * (fposmod(seconds, period) / period)
	var gust := 0.5 - 0.5 * cos(phase)
	gust *= gust
	gust *= gust
	var bend := (
		(
			35.0
			- 56.0 * spring_harmonic(phase, 1.0)
			+ 28.0 * spring_harmonic(phase, 2.0)
			- 8.0 * spring_harmonic(phase, 3.0)
			+ spring_harmonic(phase, 4.0)
		)
		/ 128.0
	)
	var load := strength * gust
	var flutter := smoothstep(0.18, 0.76, load)
	return Vector3(
		strength * bend,
		0.16 * load + 0.43 * flutter * sin(8.0 * phase + flutter_phase - 0.55),
		flutter * sin(8.0 * phase + flutter_phase - 1.18)
	)


static func trait_value(persistent_id: int, stream: int) -> float:
	# Deterministic [0, 1) variate derived from an integer ID and stream index.
	var x: int = ((persistent_id * 747796405) + (stream * 2891336453) + 1) & 0xFFFFFFFF
	x = ((x ^ (x >> 16)) * 2246822519) & 0xFFFFFFFF
	x = ((x ^ (x >> 13)) * 3266489917) & 0xFFFFFFFF
	x = (x ^ (x >> 16)) & 0xFFFFFFFF
	return float(x >> 8) / 16777216.0


static func sample_at(
	seconds: float,
	world_pos: Vector2,
	period: float,
	intensity: float,
	wave_vector: Vector2,
	persistent_id: int
) -> Vector3:
	# Spatial wave lag across world positions plus per-instance trait variation.
	if period <= 0.0 or intensity <= 0.0:
		return Vector3.ZERO
	var cycles := fposmod(seconds, 3.0 * period) / period - world_pos.dot(wave_vector)
	var envelope := 0.84 + 0.16 * cos(2.09439510239 * cycles)
	var lag := 0.035 * (trait_value(persistent_id, 0) - 0.5)
	var flutter_phase := TAU * trait_value(persistent_id, 1)
	var sample := response(
		(cycles - lag) * period, period, clampf(intensity, 0.0, 1.0) * envelope, flutter_phase
	)
	var scale_yz := lerpf(0.75, 1.25, trait_value(persistent_id, 3))
	sample.x *= lerpf(0.82, 1.18, trait_value(persistent_id, 2))
	sample.y *= scale_yz
	sample.z *= scale_yz
	return sample
