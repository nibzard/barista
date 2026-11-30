// ABOUTME: Hand-drawn look: 8 FPS line boil, paper-tooth 45-degree graphite hatching, and painterly wake fill.
// ABOUTME: fill 0 shows a hatched lavender pencil sketch; fill 1 floods full color with a warm pigment rim.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float fill : hint_range(0.0, 1.0) = 1.0;
uniform vec2 fill_origin = vec2(0.0, 0.0);
uniform float fill_radius = 400.0;
uniform float fill_edge = 50.0;
uniform float boil_strength = 1.2;
uniform float boil_fps = 8.0;
uniform float boil_scale = 0.05;
uniform float grain_strength = 0.14;
uniform vec4 paper : source_color = vec4(0.953, 0.902, 0.784, 1.0);
uniform vec4 graphite : source_color = vec4(0.42, 0.39, 0.45, 1.0);
uniform vec4 sleep_tint : source_color = vec4(0.663, 0.608, 0.769, 1.0);
uniform float sleep_tint_amount : hint_range(0.0, 1.0) = 0.35;
uniform sampler2D paper_tex : repeat_enable, filter_linear;
uniform float use_paper_tex = 0.0;
uniform float paper_tile_size = 320.0;
uniform float hatch_strength : hint_range(0.0, 1.0) = 0.55;
uniform float hatch_spacing = 6.0;
uniform float wake_rim_strength : hint_range(0.0, 1.0) = 0.65;
uniform vec4 wake_rim_color : source_color = vec4(0.949, 0.784, 0.4, 1.0);

varying vec2 world_pos;

float ab_pencil_pass(vec2 q, float tilt, float spacing, float pressure, float seed) {
	vec2 v = ab_rot(tilt) * q;
	float row = floor(v.y / max(spacing, 1.0));
	float wobble = 0.24 * sin(v.x * 0.11 + 0.54 * row) + 0.21 * ab_noise(vec2(v.x * 0.22, row + seed));
	float lane = abs(fract(v.y / max(spacing, 1.0) + wobble) - 0.5);
	float load = ab_noise(vec2(v.x * 0.09, row + seed));
	return (1.0 - smoothstep(0.08, 0.45, lane)) * (0.28 + 0.72 * load) * pressure;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	// Line boil: the shape moves a little, but only on whole boil frames, like a redrawn cel.
	float frame = floor(TIME * boil_fps);
	vec2 seed = world_pos * boil_scale + vec2(frame * 7.13, frame * 3.71);
	vec2 wobble = vec2(ab_noise(seed), ab_noise(seed + 19.3)) - 0.5;
	VERTEX += wobble * 2.0 * boil_strength;
}

void fragment() {
	vec4 base = COLOR;
	float tooth = 0.5;
	float fiber = 0.0;
	if (use_paper_tex > 0.5) {
		vec3 tex = texture(paper_tex, FRAGCOORD.xy / max(paper_tile_size, 1.0)).rgb;
		tooth = tex.r;
		fiber = tex.g;
	} else {
		tooth = ab_noise(FRAGCOORD.xy * 0.9) * 0.6 + ab_noise(FRAGCOORD.xy * 0.21 + 3.1) * 0.4;
		fiber = ab_noise(vec2(FRAGCOORD.xy.x * 0.02, FRAGCOORD.xy.y * 0.45));
	}

	float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	float tone = clamp(1.0 - smoothstep(0.18, 0.88, lum), 0.0, 1.0);
	float marks = ab_pencil_pass(world_pos, -0.7854, hatch_spacing, tone, 7.0)
		+ ab_pencil_pass(world_pos, 0.7854, hatch_spacing * 1.15, smoothstep(0.45, 0.9, tone) * 0.85, 19.0);
	float pickup = smoothstep(0.24 - 0.14 * tone, 0.68 - 0.12 * tone, tooth + 0.12 * marks);
	float hatch_tone = clamp(mix(tone, 1.0 - exp(-(tone * 0.75 + marks * 1.65) * pickup), hatch_strength), 0.0, 1.0);

	vec3 sketch = mix(paper.rgb, graphite.rgb, hatch_tone);
	sketch = mix(sketch, sleep_tint.rgb, sleep_tint_amount);

	// The wake front: domain-warped watercolor edge with capillary fiber bleed and drying rim.
	float flow = ab_fbm2(world_pos * 0.03);
	float ragged = flow * fill_edge + (tooth - 0.5) * 6.0 - fiber * 4.0;
	float reach = fill * (fill_radius + fill_edge * 2.0);
	float dist = distance(world_pos, fill_origin) + ragged;
	float awake = 1.0 - smoothstep(reach - fill_edge, reach, dist);
	awake = fill >= 1.0 ? 1.0 : (fill <= 0.0 ? 0.0 : awake);

	vec3 rgb = mix(sketch, base.rgb, awake);
	if (fill > 0.001 && fill < 0.999) {
		float rim = exp(-abs(dist - reach) / max(fill_edge * 0.28, 1.0));
		rgb = mix(rgb, wake_rim_color.rgb, clamp(rim * wake_rim_strength * (0.7 + 0.3 * flow), 0.0, 0.85));
	}

	// Uneven pigment: the paper tooth shows through every flat color.
	rgb *= 1.0 - grain_strength * (1.0 - tooth);
	COLOR = vec4(rgb, base.a);
}
