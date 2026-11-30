// ABOUTME: Dry-brush bristle-skip shader for Line2D projectile trails and chalk strokes.
// ABOUTME: Adapted from print/lib/10_dry_brush_bristle_skips with 8 FPS hand-drawn boil.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float boil_fps = 8.0;
uniform float bristle_density = 18.0;
uniform float skip_threshold = 0.28;

void fragment() {
	float t = clamp(UV.x, 0.0, 1.0);
	float v = UV.y * 2.0 - 1.0;
	float frame = floor(TIME * boil_fps);
	float taper = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.15, 1.0, abs(v) * (1.15 - 0.55 * t)));
	float fan = v * bristle_density + 1.5 * sin(5.0 * t + 2.0 * v);
	float hair = ab_noise(vec2(t * 7.0 + frame * 1.37, fan));
	float tooth = ab_noise(FRAGCOORD.xy * 0.45);
	float wet = 0.58 * hair + 0.42 * tooth + 0.32 * t - 0.18 * abs(v);
	float mask = taper * smoothstep(skip_threshold, skip_threshold + 0.34, wet);
	COLOR = vec4(COLOR.rgb, COLOR.a * mask);
}
