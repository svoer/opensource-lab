// Halo atmosphérique : coque autour de la planète.
// L'opacité dépend de la distance minimale entre le rayon du regard
// et le centre de la planète : elle retombe progressivement et atteint
// exactement 0 au bord extérieur. Vu du sol (caméra sous la coque),
// le script met la force à 0 : c'est le ciel qui fait le travail.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec3 sun_dir = vec3(-0.6, 0.2, -0.75);
uniform vec3 cam_pos = vec3(0.0, 0.0, 3000.0);
uniform float force = 1.0;
uniform float rayon_interieur = 1000.0;
uniform float rayon_exterieur = 1095.0;

varying vec3 mondo;

void vertex() {
	mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 rd = normalize(mondo - cam_pos);
	// distance minimale entre le rayon du regard et le centre de la planète
	float tca = -dot(cam_pos, rd);
	float dmin;
	if (tca < 0.0) {
		dmin = length(cam_pos);          // la planète est derrière nous
	} else {
		dmin = length(cam_pos + rd * tca);
	}
	// l'opacité tombe à exactement 0 au bord extérieur
	float lisiere = 1.0 - smoothstep(rayon_exterieur - 260.0, rayon_exterieur, dmin);
	// lueur concentrée sur le bord de la sphère (least de griffu)
	vec3 n = normalize(mondo);
	float bord = clamp(1.0 - abs(dot(rd, n)), 0.0, 1.0);
	float lueur = pow(bord, 2.2);
	float eclaire = clamp(dot(n, normalize(sun_dir)) * 0.5 + 0.5, 0.0, 1.0);
	vec3 col = mix(vec3(1.0, 0.45, 0.20), vec3(0.38, 0.64, 0.95), smoothstep(0.25, 0.65, eclaire));
	float intensite = lueur * lisiere * force * (0.25 + 0.75 * eclaire);
	ALBEDO = col;
	ALPHA = clamp(intensite, 0.0, 1.0);
}