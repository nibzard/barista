// ABOUTME: Rising microfoam bubble lattice for FoamWatchView, adapted from foams/10.
// ABOUTME: Animates simmering Voronoi bubbles and pulses danger tint when foam hits the rim.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float foam : hint_range(0.0, 1.0) = 0.0;
uniform float at_rim : hint_range(0.0, 1.0) = 0.0;
uniform vec4 foam_color : source_color = vec4(0.90, 0.85, 0.70, 0.96);
uniform vec4 crema_color : source_color = vec4(0.788, 0.557, 0.322, 1.0);
uniform vec4 danger_color : source_color = vec4(0.85, 0.35, 0.30, 0.96);

void fragment() {
	if (foam <= 0.005) {
		discard;
	}
	vec2 q = UV * vec2(8.0, 4.0) + vec2(0.0, TIME * (0.4 + 1.4 * foam));
	vec2 vor = ab_voronoi(q);
	float cell_edge = smoothstep(0.28, 0.52, vor.x);
	float highlight = exp(-pow(vor.x / 0.22, 2.0)) * smoothstep(0.3, 0.8, vor.y);
	float pulse = 0.5 + 0.5 * sin(TIME * 14.0);
	vec3 base = mix(foam_color.rgb, crema_color.rgb, cell_edge * 0.45);
	base = mix(base, vec3(1.0, 0.98, 0.92), highlight * 0.5);
	base = mix(base, danger_color.rgb, at_rim * (0.55 + 0.35 * pulse));
	// Soft frothy top meniscus.
	float meniscus = smoothstep(0.0, 0.14, UV.y);
	COLOR = vec4(base, meniscus * foam_color.a);
}
