shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Onda de som em pe: barras de volume lado a lado, em volta de um circulo. UV.x da a volta, UV.y vai de cima a baixo.

uniform vec3 cor_a : source_color = vec3(1.0, 0.16, 0.55);
uniform vec3 cor_b : source_color = vec3(0.12, 0.92, 0.84);
uniform float barras = 72.0;
uniform float forca = 1.0;
uniform float momento = 0.0;

float sorte(float x) {
	return fract(sin(x * 91.7) * 4375.5);
}

void fragment() {
	float u = UV.x * barras;
	float q = floor(u);
	float alto = 0.35 + 0.65 * abs(sin(q * 0.9 + momento * 9.0) * 0.6 + (sorte(q + floor(momento * 14.0)) - 0.5) * 0.8);
	float y = 1.0 - UV.y;
	float vao = step(0.16, fract(u)) * step(fract(u), 0.84);
	float gomo = step(0.22, fract(y * 7.0));
	float base = step(y, 0.09);
	float cheio = max(vao * gomo * step(y, alto), base);
	// Perto da camera ela some: ninguem luta atras de uma grade.
	float alfa = cheio * forca * mix(1.0, 0.55, y) * smoothstep(2.0, 5.5, -VERTEX.z);
	if (alfa < 0.02) {
		discard;
	}
	vec3 c = mix(cor_b, cor_a, smoothstep(0.25, 0.8, y / alto));
	ALBEDO = mix(c, vec3(1.0), base * 0.6) * 1.25;
	ALPHA = alfa;
}
