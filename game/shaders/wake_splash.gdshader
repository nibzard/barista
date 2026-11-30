// ABOUTME: Cel-shaded coffee splash crown and chalk starburst for WakeBurst and tower blooms.
// ABOUTME: Driven by progress (0..1) on a single quad, replacing per-frame CPU polygon redraws.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 butter_color : source_color = vec4(0.949, 0.784, 0.4, 1.0);
uniform vec4 espresso_color : source_color = vec4(0.231, 0.141, 0.094, 1.0);
uniform vec4 chalk_color : source_color = vec4(0.957, 0.941, 0.902, 1.0);
uniform float seed = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float ease = 1.0 - pow(1.0 - clamp(progress, 0.0, 1.0), 3.0);
	float fade = 1.0 - clamp(progress, 0.0, 1.0);
	if (fade <= 0.001) {
		discard;
	}

	// Expanding buttery ring with cel-stepped ink crown droplets.
	float ring_r = mix(0.14, 0.72, ease);
	float ring_w = mix(0.07, 0.025, progress);
	float lobe = 0.08 * sin(a * 9.0 + seed * 2.1) + 0.05 * cos(a * 5.0 - seed);
	float crown_d = abs(r - (ring_r + lobe * (1.0 - 0.5 * ease)));
	float crown_fill = 1.0 - smoothstep(ring_w * 0.7, ring_w * 1.1, crown_d);
	float crown_ink = (1.0 - smoothstep(ring_w * 1.1, ring_w * 1.45, crown_d)) * (1.0 - crown_fill);

	// Soft inner butter wash.
	float inner_disc = (1.0 - smoothstep(ring_r * 0.65, ring_r * 0.85, r)) * 0.22;

	// Nine radial sparks shooting outward.
	float sector = fract((a + 0.3) / 6.2831853 * 9.0) - 0.5;
	float spark_ang = exp(-pow(sector / 0.09, 2.0));
	float spark_len = smoothstep(max(ease - 0.25, 0.0) * 0.85, ease * 0.88, r)
		* (1.0 - smoothstep(ease * 0.88, ease * 0.95, r));
	float sparks = spark_ang * spark_len;

	// Rising 5-point chalk star overhead (matches WakeBurst silhouette).
	vec2 star_p = p - vec2(0.0, -0.52 - 0.16 * ease);
	float sr = length(star_p);
	float sa = atan(star_p.y, star_p.x) + 1.5708;
	float star_shape = mix(0.055, 0.14, 0.5 + 0.5 * cos(sa * 5.0)) * (0.65 + 0.55 * ease);
	float star = 1.0 - smoothstep(star_shape - 0.015, star_shape + 0.015, sr);

	vec3 col = mix(butter_color.rgb, chalk_color.rgb, clamp(star * 0.65 + sparks * 0.4, 0.0, 1.0));
	col = mix(col, espresso_color.rgb, crown_ink);

	float alpha = clamp(max(max(crown_fill, crown_ink * 0.85), max(max(sparks, star), inner_disc)), 0.0, 1.0) * fade;
	COLOR = vec4(col, alpha);
}
