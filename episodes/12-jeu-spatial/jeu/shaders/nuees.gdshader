// Couche de nuages : coque translucide en 3D, éclairée par le soleil.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform float time = 0.0;
uniform vec3 sun_dir = vec3(-0.6, 0.2, -0.75);

varying vec3 mondo;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float bruit3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}

float fbm(vec3 p) {
	float a = 0.5;
	float s = 0.0;
	for (int k = 0; k < 4; k++) {
		s += a * bruit3(p);
		p *= 2.17;
		a *= 0.5;
	}
	return s;
}

void fragment() {
	vec3 d = normalize(mondo);
	vec3 p = d * 2.6 + vec3(time * 0.0035, time * 0.001, -time * 0.005);
	float nb = fbm(p);
	float nb2 = fbm(p * 3.1 + vec3(9.0, 2.0, 5.0));
	float couverture = smoothstep(0.52, 0.76, nb);
	couverture *= 0.35 + 0.65 * smoothstep(0.30, 0.75, nb2);
	float alpha = clamp(couverture, 0.0, 1.0) * 0.85;
	float jour = clamp(dot(d, normalize(sun_dir)) * 0.5 + 0.5, 0.0, 1.0);
	vec3 col = mix(vec3(0.30, 0.34, 0.46), vec3(1.0, 0.93, 0.82), smoothstep(0.55, 0.95, nb2));
	col *= mix(0.28, 1.15, jour);
	ALBEDO = col;
	ALPHA = alpha;
}