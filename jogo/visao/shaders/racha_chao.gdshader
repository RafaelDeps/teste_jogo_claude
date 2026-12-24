shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Chao rachado: fendas tortas que saem do meio, quentes no comeco, e o aro da pancada na frente.

uniform vec3 cor : source_color = vec3(1.0, 0.7, 0.15);
uniform float passou = 1.0;
uniform float resta = 1.0;
uniform float sorteio = 0.0;

float fenda(float a, float r, float n, float s) {
	float torta = a * n + sin(r * 9.0 + s) * 0.55 + sin(r * 23.0 + s * 2.7) * 0.22;
	return abs(sin(torta)) * r;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) + sorteio;
	float ate = passou * 0.98;
	float grossa = step(fenda(a, r, 3.5, sorteio), 0.035 * (1.0 - r * 0.7));
	float fina = step(fenda(a, r, 6.5, sorteio + 2.0), 0.022 * (1.0 - r)) * step(0.18, r);
	float racha = max(grossa, fina) * step(r, ate * 0.96) * smoothstep(0.0, 0.35, resta);
	float aro = smoothstep(ate - 0.16, ate, r) * step(r, ate) * (1.0 - passou * 0.35) * smoothstep(0.75, 1.0, resta);
	float meio = smoothstep(0.55, 0.0, r) * smoothstep(0.7, 1.0, resta) * 0.6;
	float alfa = max(max(racha * 0.95, aro * 0.9), meio);
	if (alfa <= 0.01) {
		discard;
	}
	vec3 quente = mix(vec3(0.07, 0.045, 0.04), cor * 1.5, smoothstep(0.55, 1.0, resta));
	ALBEDO = mix(mix(cor, vec3(1.0, 0.97, 0.85), aro * 0.6), quente, racha);
	ALPHA = alfa;
}
