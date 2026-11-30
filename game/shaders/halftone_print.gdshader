// ABOUTME: Manufactured print overlay for Mug Roasters Co. and screens: halftone rosette, misregistration, gloss.
// ABOUTME: Contrasts sharp offset print against the hand-drawn world paper and pencil.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float dot_scale = 0.28;
uniform float halftone_strength : hint_range(0.0, 1.0) = 0.28;
uniform float misregister = 0.014;
uniform float gloss_strength : hint_range(0.0, 1.0) = 0.16;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 ink_dark : source_color = vec4(0.082, 0.067, 0.071, 1.0);
uniform vec4 print_cyan : source_color = vec4(0.18, 0.65, 0.78, 1.0);
uniform vec4 print_red : source_color = vec4(0.839, 0.125, 0.165, 1.0);

float ab_dot_screen(vec2 p, float angle, float coverage) {
	vec2 grid = ab_rot(angle) * p * dot_scale;
	float r = length(fract(grid) - 0.5);
	return 1.0 - smoothstep(-0.08, 0.08, r - sqrt(max(coverage, 0.001)) * 0.48);
}

void fragment() {
	vec2 px = FRAGCOORD.xy;
	float dot_k = ab_dot_screen(px, 0.7854, 0.36);
	float dot_r = ab_dot_screen(px + vec2(misregister * 140.0, -misregister * 80.0), 0.2618, 0.28);
	float dot_c = ab_dot_screen(px + vec2(-misregister * 120.0, misregister * 90.0), 1.309, 0.22);

	vec3 col = ink_dark.rgb;
	float alpha = dot_k * halftone_strength * 0.45;

	// Subtle misregistered cyan/red edge fringe near panel border.
	float edge = smoothstep(0.36, 0.5, max(abs(UV.x - 0.5), abs(UV.y - 0.5)));
	col = mix(col, print_red.rgb, dot_r * edge * 0.55);
	col = mix(col, print_cyan.rgb, dot_c * edge * 0.45);
	alpha = max(alpha, max(dot_r, dot_c) * edge * halftone_strength * 0.6);

	// Diagonal plastic print sheen.
	float diag = UV.x * 0.72 + UV.y * 0.68;
	float sheen = exp(-pow((diag - 0.42) / 0.11, 2.0)) * gloss_strength;
	col = mix(col, vec3(1.0), clamp(sheen * 2.5, 0.0, 1.0));
	alpha = clamp(alpha + sheen, 0.0, 0.65);

	// Optional CRT/LCD scanlines for TV and projector screens.
	if (scanline_strength > 0.001) {
		float line = 0.5 - 0.5 * cos(UV.y * 120.0);
		col = mix(col, ink_dark.rgb, line * 0.6);
		alpha = clamp(alpha + line * scanline_strength * 0.45, 0.0, 0.75);
	}

	COLOR = vec4(col, alpha);
}
