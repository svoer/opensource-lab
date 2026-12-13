// Océan au niveau zéro : éclairage soleil calculé à la main,
// vagues simulées par perturbation de la normale, reflet spéculaire,
// fresnel vers le ciel.
shader_type spatial;
render_mode unshaded;

uniform vec3 sun_dir = vec3(-0.6, 0.2, -0.75);
uniform vec3 cam_pos = vec3(0.0, 0.0, 3000.0);
uniform float time = 0.0;

varying vec3 mondo;

void vertex() {
	mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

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

void fragment() {
	vec3 n = normalize(mondo);
	vec3 rd = normalize(mondo - cam_pos);
	vec3 lumiere = normalize(sun_dir);

	// vagues : on penche la normale avec le gradient de deux bruits
	vec3 tang1 = normalize(cross(n, abs(n.y) > 0.99 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
	vec3 tang2 = cross(n, tang1);
	vec3 p = mondo * 0.02 + vec3(time * 0.03, 0.0, time * 0.02);
	float h0 = bruit3(p);
	float hx = bruit3(p + tang1 * 0.35);
	float hz = bruit3(p + tang2 * 0.35);
	n = normalize(n + tang1 * (hx - h0) * 0.55 + tang2 * (hz - h0) * 0.55);

	float diff = clamp(dot(n, lumiere), 0.0, 1.0);
	vec3 col = mix(vec3(0.012, 0.10, 0.13), vec3(0.04, 0.30, 0.33), 0.35 + 0.30 * h0);
	col *= 0.22 + 0.95 * diff;

	// reflet du soleil
	vec3 h = normalize(lumiere - rd);
	float spec = pow(max(dot(n, h), 0.0), 240.0);
	col += vec3(1.0, 0.88, 0.65) * spec * 2.5;

	// fresnel : le ciel revient au ras
	float fres = pow(1.0 - max(dot(-rd, n), 0.0), 4.0);
	col = mix(col, vec3(0.55, 0.72, 0.78), fres * 0.45);

	ALBEDO = col;
}