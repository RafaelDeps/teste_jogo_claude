shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_always;
// Imagem de fita velha: listras correndo, cor partida em duas e falhas que puxam para o lado.

uniform vec3 cor_a : source_color = vec3(1.0, 0.16, 0.55);
uniform vec3 cor_b : source_color = vec3(0.12, 0.92, 0.84);
uniform float forca = 1.0;
uniform float falha = 0.0;

varying vec3 mundo;

float sorte(float x) {
	return fract(sin(x * 57.3) * 9341.7);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float faixa = floor(mundo.y * 9.0 + TIME * 6.0);
	float puxa = step(0.78, sorte(faixa + floor(TIME * 20.0))) * (0.05 + falha * 0.22);
	VERTEX.x += puxa * (sorte(faixa) - 0.5) * 2.0;
}

void fragment() {
	float borda = 1.0 - max(dot(NORMAL, VIEW), 0.0);
	float listra = step(0.45, fract(mundo.y * 22.0 - TIME * 3.0));
	vec3 c = mix(cor_b, cor_a, smoothstep(0.25, 0.75, borda + 0.25 * sin(mundo.y * 3.0 + TIME * 5.0)));
	ALBEDO = mix(c, vec3(1.0), pow(borda, 3.0) * 0.8) * 1.2;
	ALPHA = clamp((0.5 + 0.35 * listra + borda * 0.4) * forca, 0.0, 0.96);
}
