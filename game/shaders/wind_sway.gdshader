// ABOUTME: Wind sway vertex shader using damped-spring harmonics and spatial wave lag.
// ABOUTME: Keeps sprite or foliage bases anchored while upper vertices recoil in coherent gusts.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float period = 4.2;
uniform float intensity : hint_range(0.0, 1.0) = 0.6;
uniform float sway_pixels = 10.0;
uniform vec2 wave_vector = vec2(0.0022, 0.0008);
uniform float instance_seed = 0.0;

void vertex() {
	vec2 world_anchor = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float lag = dot(world_anchor, wave_vector) * period;
	vec3 wind = ab_wind_response(TIME - lag, period, intensity, instance_seed * 6.2831853);
	float weight = clamp(1.0 - UV.y, 0.0, 1.0);
	VERTEX.x += (wind.x * sway_pixels + wind.z * sway_pixels * 0.18) * weight;
	VERTEX.y += abs(wind.x) * sway_pixels * 0.12 * weight;
}
