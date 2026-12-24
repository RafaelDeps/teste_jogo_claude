shader_type spatial;
// Facho de luz de projetor ou de holofote: UV.y vai da lampada (0) ate onde ele chega (1).
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 cor : source_color = vec3(1.0, 0.9, 0.7);
uniform float forca = 0.10;
uniform float treme = 0.0;

float sorte(float x) {
	return fract(sin(x * 91.7) * 4357.3);
}

void fragment() {
	float longe = 1.0 - UV.y;
	float tira = step(0.5, sorte(floor(UV.x * 9.0) + floor(TIME * 2.0) * treme));
	float borda = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x);
	ALBEDO = cor * forca * (0.35 + 0.65 * longe) * (0.75 + 0.25 * tira) * borda * (1.0 - 0.2 * treme * sorte(floor(TIME * 18.0)));
}
