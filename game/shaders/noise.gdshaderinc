// ABOUTME: Shared sine-free noise, FBM, Voronoi, and damped-spring wind helpers for shaders.
// ABOUTME: Include it with #include; it holds functions only, no uniforms.

float ab_hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.11369, 0.13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y) * q.z);
}

vec2 ab_hash2(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

mat2 ab_rot(float a) {
	float c = cos(a);
	float s = sin(a);
	return mat2(vec2(c, s), vec2(-s, c));
}

float ab_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	vec2 curve = local * local * (3.0 - 2.0 * local);
	float bottom = mix(ab_hash(cell), ab_hash(cell + vec2(1.0, 0.0)), curve.x);
	float top = mix(ab_hash(cell + vec2(0.0, 1.0)), ab_hash(cell + vec2(1.0, 1.0)), curve.x);
	return mix(bottom, top, curve.y);
}

float ab_fbm2(vec2 p) {
	mat2 twist = mat2(vec2(1.68, 1.20), vec2(-1.20, 1.68));
	return 0.65 * ab_noise(p) + 0.35 * ab_noise(twist * p + vec2(3.2, 7.1));
}

float ab_fbm4(vec2 p) {
	mat2 twist = mat2(vec2(1.68, 1.20), vec2(-1.20, 1.68));
	float sum = 0.0;
	float amp = 0.53;
	for (int i = 0; i < 4; i++) {
		sum += amp * ab_noise(p);
		p = twist * p + vec2(3.2, 7.1);
		amp *= 0.5;
	}
	return sum;
}

vec2 ab_voronoi(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	float best_dist = 8.0;
	float best_id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 offset = vec2(float(x), float(y));
			vec2 id = cell + offset;
			vec2 jitter = ab_hash2(id);
			vec2 delta = offset + 0.15 + 0.7 * jitter - local;
			float d = dot(delta, delta);
			if (d < best_dist) {
				best_dist = d;
				best_id = jitter.x;
			}
		}
	}
	return vec2(sqrt(best_dist), best_id);
}

float ab_wind_spring(float phase, float n) {
	float ratio = n / 3.35;
	float real_part = 1.0 - ratio * ratio;
	float loss = 2.0 * 0.24 * ratio;
	return (real_part * cos(n * phase) + loss * sin(n * phase))
		/ (real_part * real_part + loss * loss);
}

vec3 ab_wind_response(float seconds, float period, float intensity, float flutter_phase) {
	float strength = clamp(intensity, 0.0, 1.0);
	if (strength <= 0.0 || period <= 0.0) {
		return vec3(0.0);
	}
	float phase = 6.28318530718 * (mod(seconds, period) / period);
	float gust = 0.5 - 0.5 * cos(phase);
	gust *= gust;
	gust *= gust;
	float bend = (35.0
		- 56.0 * ab_wind_spring(phase, 1.0)
		+ 28.0 * ab_wind_spring(phase, 2.0)
		- 8.0 * ab_wind_spring(phase, 3.0)
		+ ab_wind_spring(phase, 4.0)) / 128.0;
	float load = strength * gust;
	float flutter = smoothstep(0.18, 0.76, load);
	return vec3(
		strength * bend,
		0.16 * load + 0.43 * flutter * sin(8.0 * phase + flutter_phase - 0.55),
		flutter * sin(8.0 * phase + flutter_phase - 1.18)
	);
}
