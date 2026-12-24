shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Rastro de lamina. UV.x vai do comeco ao fim do corte, UV.y do fio (0) para dentro (1).

uniform vec3 cor : source_color = vec3(0.55, 0.95, 1.0);
/// 0 ninguem viu, 1 o corte inteiro passou.
uniform float passou = 1.0;
/// 1 inteiro, 0 sumiu.
uniform float resta = 1.0;

void fragment() {
	// A cabeca do corte corre na frente; a cauda some primeiro.
	float cabeca = passou * 1.15;
	float cauda = 1.0 - resta;
	float dentro = smoothstep(cabeca, cabeca - 0.08, UV.x) * smoothstep(cauda - 0.05, cauda + 0.45, UV.x + 0.05);
	float ponta = smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.93, UV.x);
	float fio = 1.0 - UV.y;
	// Riscos ao longo do corte, como pincel seco.
	float risco = 0.72 + 0.28 * sin(UV.y * 34.0 + sin(UV.x * 5.0) * 1.5);
	float corpo = pow(fio, 1.6) * risco;
	float alfa = dentro * ponta * clamp(corpo + smoothstep(0.8, 1.0, fio), 0.0, 1.0) * (0.35 + 0.65 * resta);
	if (alfa < 0.02) {
		discard;
	}
	ALBEDO = mix(cor, vec3(1.0), smoothstep(0.72, 0.95, fio)) * 1.35;
	ALPHA = alfa;
}
