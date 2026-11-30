// ABOUTME: Steamtle street puddles with expanding 3x3 capillary rain rings and warm cafe reflection.
// ABOUTME: Adapted from liquids/lib/14_rain_rings_on_a_pond for lightweight 2D mobile rendering.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform vec4 water_color : source_color = vec4(0.424, 0.529, 0.651, 0.52);
uniform vec4 reflect_color : source_color = vec4(0.949, 0.784, 0.4, 0.55);
uniform vec4 chalk_color : source_color = vec4(0.953, 0.902, 0.784, 0.5);
uniform float seed = 1.0;
uniform float morning : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float shape_warp = ab_fbm2(q * 2.4 + vec2(seed * 3.1, seed * 1.7)) - 0.5;
	float dist = length(q * vec2(1.0, 1.45)) + shape_warp * 0.24;
	float puddle = 1.0 - smoothstep(0.72, 0.94, dist);
	if (puddle <= 0.001) {
		discard;
	}

	vec2 p = q * vec2(2.6, 1.9) + vec2(seed * 5.7, seed * 2.3);
	vec2 slope = vec2(0.0);
	float ripple_crest = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 id = floor(p) + vec2(float(i), float(j));
			float tick = 0.55 * TIME + ab_hash(id + seed * 9.7);
			vec2 event_id = id + floor(tick) * 13.37;
			float t = fract(tick);
			vec2 delta = p - id - 0.15 - 0.7 * ab_hash2(event_id + 1.1);
			float r = length(delta);
			float wave = r - 1.18 * t;
			float width = 0.085 + 0.07 * t;
			float packet = exp(-((wave + 0.08) / width) * ((wave + 0.08) / width));
			float phase = (42.0 + 10.0 * ab_hash(event_id)) * wave;
			float life = smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.50, 0.96, t));
			vec2 dir = delta / max(r, 0.001);
			float amp = life * packet * cos(phase);
			slope += dir * amp * 0.18;
			ripple_crest = max(ripple_crest, life * packet * smoothstep(0.35, 0.95, cos(phase)));
		}
	}

	// Warm cafe/streetlamp reflection band distorted by rain rings.
	vec2 refl_uv = q + slope;
	float refl = exp(-dot(refl_uv * vec2(1.4, 2.5) - vec2(0.0, -0.1), refl_uv * vec2(1.4, 2.5) - vec2(0.0, -0.1)) * 2.6);
	float rim = smoothstep(0.55, 0.88, dist) * puddle;

	vec3 col = mix(water_color.rgb * 0.85, water_color.rgb, 0.5 + 0.5 * shape_warp);
	col = mix(col, reflect_color.rgb, clamp(refl * (0.55 + 0.35 * morning), 0.0, 0.85));
	col = mix(col, chalk_color.rgb, clamp(ripple_crest * 0.42 + rim * 0.25, 0.0, 0.7));
	float alpha = puddle * water_color.a * (0.75 + 0.25 * (1.0 - morning * 0.25));
	COLOR = vec4(col, alpha);
}
