shader_type spatial;
render_mode unshaded, blend_add, cull_disabled;
// Ruban translucide : fondu de l'ancre (aile) vers l'arrière le long de l'axe
// du cylindre (POSITION.y de -0.5 à +0.5 avant mise à l'échelle).
uniform vec4 teinte : source_color = vec4(1.0, 0.86, 0.60, 0.45);
varying float t;
void vertex() {
	t = clamp(POSITION.y + 0.5, 0.0, 1.0);
}
void fragment() {
	float a = teinte.a * (1.0 - t) * (1.0 - t);
	ALBEDO = teinte.rgb;
	ALPHA = a;
}