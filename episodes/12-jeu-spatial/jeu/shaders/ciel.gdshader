// Ciel : dégradé science-fiction 70s, étoiles, nébuleuse, soleil.
// Dôme suivant la caméra ; l'atmosphère (halo orangé) dépend du trajet
// visuel vers la planète, donc le passage espace <-> ciel est progressif.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform vec3 sun_dir = vec3(-0.6, 0.2, -0.75);
uniform vec3 cam_pos = vec3(0.0, 0.0, 3000.0);
uniform float time = 0.0;
uniform float effort = 1.0;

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
	float n000 = hash13(i);
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
		mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float a = 0.5;
	float s = 0.0;
	for (int k = 0; k < 4; k++) {
		s += a * bruit3(p);
		p *= 2.13;
		a *= 0.5;
	}
	return s;
}

float etoiles(vec3 rd) {
	float acc = 0.0;
	for (int k = 0; k < 2; k++) {
		float echelle = 170.0 + float(k) * 260.0;
		vec3 p = rd * echelle;
		vec3 id = floor(p);
		vec3 f = fract(p);
		float h = hash13(id + float(k) * 71.0);
		if (h > 0.984) {
			vec3 centre = vec3(hash13(id + 1.7), hash13(id + 3.1), hash13(id + 5.3));
			float dist = length(f - centre);
			acc += smoothstep(0.11, 0.0, dist) * (0.35 + 0.65 * hash13(id + 9.0));
		}
	}
	return acc;
}

void fragment() {
	vec3 rd = normalize(mondo - cam_pos);
	vec3 haut = normalize(cam_pos);

	// trajet atmosphérique : distance minimale du rayon au centre de la planète
	float tca = max(-dot(cam_pos, rd), 0.0);
	float dmin = length(cam_pos + rd * tca);
	float atmo = exp(-max(dmin - 1000.0, 0.0) / 110.0);
	atmo *= smoothstep(0.0, 400.0, tca + 500.0);
	atmo = clamp(atmo * effort, 0.0, 1.0);

	// espace profond
	vec3 col = vec3(0.006, 0.008, 0.018);
	col += vec3(0.85, 0.90, 1.0) * etoiles(rd);
	float nb = fbm(rd * 2.2 + vec3(11.0, 3.0, 7.0));
	float nb2 = fbm(rd * 4.7 - vec3(4.0, 9.0, 2.0));
	vec3 neb = mix(vec3(0.50, 0.12, 0.45), vec3(0.10, 0.38, 0.52), smoothstep(0.3, 0.7, nb2));
	col += neb * smoothstep(0.48, 0.92, nb) * 0.40;

	// soleil : disque + halo
	float s = dot(rd, normalize(sun_dir));
	col += vec3(1.0, 0.82, 0.55) *
		(smoothstep(0.99972, 0.99992, s) * 9.0 + pow(max(s, 0.0), 200.0) * 0.9 + pow(max(s, 0.0), 18.0) * 0.10);

	// ciel vu de près du sol : horizon orange -> turquoise -> indigo
	float updot = dot(rd, haut);
	vec3 ciel = mix(vec3(1.0, 0.46, 0.19), vec3(0.17, 0.44, 0.52), smoothstep(-0.02, 0.24, updot));
	ciel = mix(ciel, vec3(0.05, 0.13, 0.30), smoothstep(0.24, 0.80, updot));
	ciel += vec3(1.0, 0.55, 0.25) * pow(max(s, 0.0), 6.0) * 0.32 * (1.0 - abs(updot));
	ciel += vec3(1.0, 0.78, 0.48) * exp(-abs(updot) * 16.0) * 0.30;

	col = mix(col, ciel, atmo);
	ALBEDO = col;
}