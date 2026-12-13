shader_type spatial;
render_mode unshaded, blend_add, cull_disabled;
// Lueur douce : alpha maximum face à la caméra, fondu vers le contour,
// pour un halo sans boule dure même traversée par la caméra.
uniform float intensite : hint_range(0.0, 1.0) = 0.0;
uniform vec4 couleur : source_color = vec4(1.0, 0.45, 0.12, 1.0);
void fragment() {
	float d = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float a = intensite * pow(d, 1.5) * 0.85;
	ALBEDO = couleur.rgb;
	ALPHA = a;
}