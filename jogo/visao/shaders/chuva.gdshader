shader_type spatial;
// Riscos de chuva num tubo em volta da camera.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 cor : source_color = vec3(0.62, 0.72, 0.95);
uniform float forca = 0.4;
uniform float colunas = 90.0;
uniform float ritmo = 2.6;

float sorte(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 p = vec2(UV.x * colunas + UV.y * 1.6, UV.y * 2.2);
	float coluna = floor(p.x);
	float s = sorte(vec2(coluna, 1.0));
	float y = p.y - TIME * ritmo * (0.8 + 0.4 * s) + s * 9.0;
	float gota = floor(y);
	float ha = step(0.25, sorte(vec2(coluna, gota)));
	float f = 1.0 - fract(y);
	float larga = 0.016 + 0.012 * s;
	float risco = step(abs(fract(p.x) - 0.5), larga) * step(0.62, f);
	ALBEDO = cor;
	ALPHA = risco * ha * forca * smoothstep(0.0, 0.15, UV.y) * smoothstep(1.0, 0.85, UV.y);
}
