// ABOUTME: Stylized laminar-to-turbulent stove flame shader for FoamWatchView, adapted from thermal/04.
// ABOUTME: Renders layered chalk-and-butter flickering flame tongues scaled by pot heat.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float heat : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flame_color : source_color = vec4(0.95, 0.55, 0.25, 0.95);
uniform vec4 butter_color : source_color = vec4(0.949, 0.784, 0.400, 1.0);
uniform vec4 chalk_color : source_color = vec4(0.957, 0.941, 0.902, 1.0);

void fragment() {
	if (heat <= 0.01) {
		discard;
	}
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float sway = (ab_fbm2(vec2(p.x * 2.2, p.y * 2.5 - TIME * 4.5)) - 0.5) * 0.42 * p.y;
	float tongues = 0.0;
	for (int i = -1; i <= 1; i++) {
		float fi = float(i);
		float x = (p.x - fi * 0.42 + sway * (0.7 + 0.3 * abs(fi)));
		float h = clamp(heat * (0.95 - 0.16 * abs(fi)), 0.05, 1.0);
		float width = 0.34 * (1.0 - p.y / max(h, 0.05));
		float d = max(abs(x) - max(width, 0.0), p.y - h);
		tongues = max(tongues, 1.0 - smoothstep(-0.04, 0.06, d));
	}
	float core = smoothstep(0.55, 0.95, tongues) * (1.0 - smoothstep(0.0, 0.7, p.y));
	vec3 col = mix(flame_color.rgb, butter_color.rgb, smoothstep(0.25, 0.75, tongues));
	col = mix(col, chalk_color.rgb, core * 0.65);
	COLOR = vec4(col, tongues * flame_color.a);
}
