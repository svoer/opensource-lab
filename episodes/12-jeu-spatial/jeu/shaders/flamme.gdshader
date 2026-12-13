shader_type spatial;
render_mode unshaded, blend_add, cull_disabled;
// Cône de flamme : chaud à la base (buse), rouge et fondu vers la pointe.
uniform float intensite : hint_range(0.0, 1.0) = 1.0;
varying float t;
void vertex() {
	t = clamp(POSITION.y + 0.5, 0.0, 1.0);
}
void fragment() {
	vec3 col = mix(vec3(1.0, 0.92, 0.60), vec3(1.0, 0.30, 0.05), t);
	float a = intensite * (1.0 - t) * (1.0 - t * 0.5) * 0.9;
	ALBEDO = col;
	ALPHA = a;
}