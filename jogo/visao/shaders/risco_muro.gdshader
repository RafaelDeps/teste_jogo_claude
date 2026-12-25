shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Aviso do muro da morte: o risco no meio, as duas bordas de onde a gente sai e setas que correm para dentro.
// UV.x vai de um lado ao outro, UV.y ao longo do risco.

uniform vec3 cor : source_color = vec3(0.9, 0.08, 0.12);
uniform vec3 osso : source_color = vec3(1.0, 0.93, 0.8);
uniform float cheio = 0.0;
uniform float forca = 1.0;
uniform vec2 medida = vec2(16.0, 7.0);

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * medida * 0.5;
	vec2 meia = medida * 0.5;
	float torto = 0.09 * sin(p.y * 5.0) + 0.05 * sin(p.y * 13.0);
	float risco = step(abs(p.x + torto), 0.13);
	float lado = step(meia.x - 0.14, abs(p.x)) + step(meia.y - 0.1, abs(p.y));
	// Setas para o meio, cada vez mais perto conforme o tempo acaba.
	float anda = abs(p.x) + cheio * 6.0;
	float bico = fract((anda - abs(fract(p.y / 1.75) - 0.5) * 1.2) / 2.0);
	float seta = step(bico, 0.24) * step(0.5, abs(p.x)) * step(meia.x * (1.0 - cheio), abs(p.x));
	float alfa = max(max(risco * 0.95, min(lado, 1.0) * 0.8), max(seta * 0.7, 0.12)) * forca;
	ALBEDO = mix(cor, osso, risco) * 1.15;
	ALPHA = alfa;
}
