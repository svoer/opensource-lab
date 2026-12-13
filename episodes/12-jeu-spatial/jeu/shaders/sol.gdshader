// Sol : couleur par sommet (COLOR) + grain de roche fin en trois plans
// à deux échelles, pour que le sol ne soit jamais lisse à hauteur d'homme,
// + brume colorée au loin quand on est près du sol.
shader_type spatial;

uniform vec3 cam_pos = vec3(0.0, 0.0, 3000.0);
uniform vec3 couleur_brouillard = vec3(0.99, 0.62, 0.38);
uniform float portee_brouillard = 2600.0;
uniform float rayon_planete = 1000.0;

varying vec3 mondo;
varying vec3 normale_mondo;

void vertex() {
	mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale_mondo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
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
			mix(hash13(i + vec3(1.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}

void fragment() {
	vec3 n = normalize(normale_mondo);
	// poids triplan : on mélange les trois projections selon la normale
	vec3 poids = abs(n);
	poids = poids / max(poids.x + poids.y + poids.z, 0.001);
	// grain de roche : deux échelles, en trois plans
	float g0 = bruit3(mondo.zxy * 0.35) * poids.x
		+ bruit3(mondo.yzx * 0.35) * poids.y
		+ bruit3(mondo.xzy * 0.35) * poids.z;
	float g1 = bruit3(mondo.zxy * 2.3) * poids.x
		+ bruit3(mondo.yzx * 2.3) * poids.y
		+ bruit3(mondo.xzy * 2.3) * poids.z;
	float grain = g0 * 0.62 + g1 * 0.38;
	vec3 base = COLOR.rgb * (0.80 + 0.40 * grain);
	// brume colorée au loin : seulement quand la caméra est près du sol
	float dist = distance(mondo, cam_pos);
	float altitude = max(length(cam_pos) - rayon_planete, 0.0);
	float force = 1.0 - smoothstep(120.0, 900.0, altitude);
	float brume = smoothstep(portee_brouillard * 0.2, portee_brouillard, dist) * force;
	vec3 col = mix(base, couleur_brouillard, clamp(brume, 0.0, 1.0) * 0.85);
	ALBEDO = col;
	ROUGHNESS = 0.95;
}