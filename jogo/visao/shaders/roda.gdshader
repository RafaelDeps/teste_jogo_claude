shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Borda da roda: cordas de luz esticadas em volta de um circulo, que tremem quando o berimbau bate. UV.x da a volta, UV.y vai de cima a baixo.

uniform vec3 cor_a : source_color = vec3(0.25, 1.0, 0.55);
uniform vec3 cor_b : source_color = vec3(1.0, 0.8, 0.2);
uniform float forca = 1.0;
uniform float toque = 0.0;
uniform float momento = 0.0;

void fragment() {
	float y = 1.0 - UV.y;
	float a = UV.x * TAU;
	float brilho = 0.0;
	float cor = 0.0;
	for (int i = 0; i < 3; i++) {
		float f = float(i);
		// Cada corda da a volta ondulando; o toque faz todas tremerem.
		float alto = 0.16 + 0.24 * f + (0.05 + 0.05 * toque) * sin(a * (5.0 + 2.0 * f) + momento * (2.2 + f) * (mod(f, 2.0) * 2.0 - 1.0)) + 0.05 * toque * sin(a * 40.0 + momento * 60.0);
		float d = abs(y - alto);
		float fio = smoothstep(0.035 + 0.02 * toque, 0.0, d) + 0.35 * smoothstep(0.14, 0.0, d);
		brilho += fio;
		cor += fio * mod(f, 2.0);
	}
	float chao = smoothstep(0.10, 0.0, y);
	float veu = 0.16 * (1.0 - y);
	float alfa = clamp(brilho + chao + veu, 0.0, 1.0) * forca * smoothstep(1.0, 0.75, y);
	// Perto da camera ela some: ninguem luta atras de uma grade.
	alfa *= smoothstep(2.0, 5.5, -VERTEX.z);
	if (alfa < 0.02) {
		discard;
	}
	vec3 c = mix(cor_a, cor_b, clamp(cor / max(brilho, 0.01), 0.0, 1.0));
	ALBEDO = mix(c, vec3(1.0), 0.35 * toque + 0.4 * chao) * 1.2;
	ALPHA = alfa;
}
