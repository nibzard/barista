// ABOUTME: Pour-over coffee bed shader: blooming crema, CO2 Voronoi bubbles, and excess water sheen.
// ABOUTME: Adapted from food/06 and granular/08 for PourBloomView.
shader_type canvas_item;

#include "res://shaders/noise.gdshaderinc"

uniform float fill : hint_range(0.0, 1.0) = 0.0;
uniform float excess : hint_range(0.0, 1.0) = 0.0;
uniform float pour_rate : hint_range(0.0, 1.0) = 0.0;
uniform vec4 coffee_dark : source_color = vec4(0.231, 0.141, 0.094, 1.0);
uniform vec4 coffee_mid : source_color = vec4(0.420, 0.255, 0.149, 1.0);
uniform vec4 crema_color : source_color = vec4(0.788, 0.557, 0.322, 1.0);
uniform vec4 water_color : source_color = vec4(0.55, 0.72, 0.85, 0.72);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float mask = 1.0 - smoothstep(0.95, 1.0, r);
	if (mask <= 0.001) {
		discard;
	}

	float a = atan(p.y, p.x);
	float swirl = a + pour_rate * 2.4 * (1.0 - r) + TIME * (0.25 + 0.9 * pour_rate);
	vec2 flow_p = vec2(cos(swirl), sin(swirl)) * r;

	// Roasted grounds granularity + expanding bloom crema ring.
	float grounds = ab_fbm2(p * 14.0);
	float bloom = clamp(fill, 0.0, 1.0);
	float crema_front = 1.0 - smoothstep(0.18, 0.42 + 0.55 * bloom, r + 0.12 * (grounds - 0.5));
	vec3 col = mix(coffee_dark.rgb, coffee_mid.rgb, 0.3 + 0.5 * bloom + 0.25 * grounds);
	col = mix(col, crema_color.rgb, crema_front * (0.35 + 0.55 * bloom));

	// Voronoi CO2 degassing micro-bubbles proportional to bloom.
	vec2 vor = ab_voronoi(flow_p * 7.5 + vec2(TIME * 0.15, 0.0));
	float bubble = (1.0 - smoothstep(0.18, 0.34, vor.x)) * smoothstep(0.25, 0.75, vor.y) * bloom;
	col = mix(col, crema_color.rgb * 1.15, bubble * 0.55);

	// Excess pooling water on top of the bed.
	if (excess > 0.001) {
		float puddle_r = clamp(excess, 0.0, 1.0) * 0.78;
		float puddle = 1.0 - smoothstep(puddle_r - 0.08, puddle_r, r + 0.05 * (ab_noise(p * 6.0 + TIME) - 0.5));
		float rim = exp(-pow((r - puddle_r) / 0.04, 2.0)) * clamp(excess * 3.0, 0.0, 1.0);
		col = mix(col, water_color.rgb, puddle * water_color.a);
		col = mix(col, vec3(1.0, 0.97, 0.9), rim * 0.55);
	}

	COLOR = vec4(col, mask * 0.92);
}
