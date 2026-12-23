shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Aviso no chao: circulo que enche ate a hora do golpe, com rachaduras.

uniform vec3 cor : source_color = vec3(1.0, 0.3, 0.1);
uniform float cheio = 0.0;
uniform float sorteio = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) + sorteio;
	float dente = 0.03 * sin(a * 11.0) + 0.02 * sin(a * 23.0);
	float aro = step(0.84 + dente * 0.5, r) * step(r, 0.98);
	float disco = step(r, cheio * 0.86);
	float fenda = abs(sin(a * 3.5 + sin(r * 9.0 + sorteio) * 0.45));
	float racha = step(fenda, 0.09 / max(r, 0.12) * 0.35) * step(r, cheio * 0.95);
	float alfa = max(aro * 0.95, max(disco * 0.55, racha * 0.95));
	if (alfa <= 0.01) {
		discard;
	}
	ALBEDO = racha > 0.5 ? vec3(0.1, 0.05, 0.05) : mix(cor, vec3(1.0), aro * 0.25);
	ALPHA = alfa;
}
