// ABOUTME: GPU broadcast beacon waves: draws three expanding Mug Red signal arcs over the tower.
// ABOUTME: Replaces per-frame CPU canvas redraws while the corporate tower broadcasts.
shader_type canvas_item;

uniform vec4 wave_color : source_color = vec4(0.839, 0.125, 0.165, 1.0);
uniform float cycle_seconds = 1.6;
uniform float inner_radius = 0.20;
uniform float outer_radius = 0.94;
uniform float ring_width = 0.036;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = mod(atan(p.y, p.x), 6.28318530718);
	// Match BroadcastTower upper arc (PI * 1.1 to PI * 1.9).
	float arc_mask = smoothstep(3.30, 3.48, angle) * (1.0 - smoothstep(5.92, 6.10, angle));
	float intensity = 0.0;
	for (int i = 0; i < 3; i++) {
		float phase = fract(TIME / max(cycle_seconds, 0.1) + float(i) / 3.0);
		float ring_r = mix(inner_radius, outer_radius, phase);
		float stroke = exp(-pow((r - ring_r) / ring_width, 2.0));
		intensity = max(intensity, stroke * (1.0 - phase) * 0.72);
	}
	float alpha = clamp(intensity * arc_mask, 0.0, 1.0);
	COLOR = vec4(wave_color.rgb, alpha * wave_color.a);
}
