shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Muralha do uivo: linguas de fogo tortas em volta de um circulo. UV.x da a volta, UV.y vai de cima a baixo.

uniform vec3 clara : source_color = vec3(1.0, 0.8, 0.4);
uniform vec3 brasa : source_color = vec3(1.0, 0.3, 0.04);
uniform vec3 fundo : source_color = vec3(0.42, 0.03, 0.09);
uniform float forca = 1.0;
uniform float momento = 0.0;

void fragment() {
	float a = UV.x * TAU;
	float y = 1.0 - UV.y;
	// Os dentes se inclinam para o lado conforme sobem.
	float u = a * 14.0 + y * 1.6 - momento * 3.0;
	float dente = abs(fract(u / TAU * 2.0) - 0.5) * 2.0;
	float alto = 0.28 + 0.5 * dente + 0.2 * sin(a * 5.0 + momento * 8.0) * sin(a * 9.0 - momento * 5.0);
	float dentro = step(y, alto);
	float parte = clamp(y / max(alto, 0.05), 0.0, 1.0);
	float base = step(y, 0.08);
	float alfa = max(dentro * mix(0.95, 0.75, parte), base) * forca * smoothstep(2.0, 5.5, -VERTEX.z);
	if (alfa < 0.02) {
		discard;
	}
	vec3 c = mix(clara, brasa, smoothstep(0.05, 0.4, parte));
	c = mix(c, fundo, smoothstep(0.55, 0.95, parte));
	ALBEDO = mix(c, clara, base * 0.7) * 1.25;
	ALPHA = alfa;
}
