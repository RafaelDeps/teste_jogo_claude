shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_add;
// Facho de luz de ringue: forte na lampada, some perto do chao e nas bordas do cone.

uniform vec3 cor : source_color = vec3(1.0, 0.9, 0.65);
uniform float forca = 1.0;

void fragment() {
	float borda = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6);
	float desce = mix(0.35, 1.0, pow(1.0 - UV.y, 1.5));
	float risco = 0.85 + 0.15 * sin(UV.x * 90.0 + TIME * 1.5);
	ALBEDO = cor * borda * desce * risco * forca * 0.22;
}
