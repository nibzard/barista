// ABOUTME: Full-screen paper overlay: cold-press pulp tooth, fibers, relief, and warm vignette.
// ABOUTME: Uses a baked seamless paper texture when bound, with sine-free procedural fallback.
shader_type canvas_item;
render_mode blend_mul;

#include "res://shaders/noise.gdshaderinc"

uniform sampler2D paper_tex : repeat_enable, filter_linear;
uniform float use_paper_tex = 0.0;
uniform float tile_size = 384.0;
uniform float grain_strength = 0.09;
uniform float fiber_strength = 0.05;
uniform float relief_strength = 0.06;
uniform float vignette_strength = 0.1;
uniform vec4 paper_tint : source_color = vec4(1.0, 0.975, 0.93, 1.0);

void fragment() {
	vec2 pixel = FRAGCOORD.xy;
	float grain = 0.0;
	float fiber = 0.0;
	float relief = 0.0;
	if (use_paper_tex > 0.5) {
		vec3 tex = texture(paper_tex, pixel / max(tile_size, 1.0)).rgb;
		grain = 1.0 - tex.r;
		fiber = tex.g;
		relief = tex.b - 0.5;
	} else {
		grain = ab_noise(pixel * 0.8) * 0.6 + ab_noise(pixel * 0.23) * 0.4;
		fiber = ab_noise(vec2(pixel.x * 0.015, pixel.y * 0.55));
	}
	float vignette = smoothstep(0.35, 0.85, length(SCREEN_UV - 0.5));
	vec3 paper = paper_tint.rgb;
	paper *= 1.0 - grain_strength * grain - fiber_strength * fiber + relief_strength * relief;
	paper *= 1.0 - vignette_strength * vignette;
	COLOR = vec4(clamp(paper, vec3(0.0), vec3(1.0)), 1.0);
}
