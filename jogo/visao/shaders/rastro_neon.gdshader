shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Rastro dos patins: dois riscos de luz no chao, a faixa que queima em volta e uma labareda baixa em pe.
// Dados da instancia: (idade em segundos, quanto resta de 0 a 1, sorteio, comprimento em metros). UV2.x: 0 chao, 1 em pe.

varying flat vec4 dados;
varying vec3 mundo;

void vertex() {
	dados = INSTANCE_CUSTOM;
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float lingua(float p) {
	return 0.55 + 0.25 * sin(p * 7.0 + TIME * 11.0) + 0.2 * sin(p * 17.0 - TIME * 17.0);
}

void fragment() {
	float vivo = smoothstep(0.0, 0.18, dados.y);
	float novo = 1.0 - smoothstep(0.0, 0.18, dados.x);
	float anda = mundo.x + mundo.z;
	float luz;
	float alfa;
	if (UV2.x < 0.5) {
		float d = abs(UV.x);
		float risco = smoothstep(0.085, 0.03, abs(d - 0.2));
		float faixa = (1.0 - d) * 0.42 * (0.75 + 0.25 * sin(anda * 5.0 - TIME * 9.0));
		float beira = smoothstep(0.06, 0.0, abs(d - 0.93)) * 0.5;
		alfa = max(max(risco, faixa), beira);
		luz = risco;
	} else {
		float topo = lingua(anda) * (0.45 + 0.55 * vivo);
		float h = 1.0 - UV.y;
		alfa = smoothstep(topo, topo * 0.2, h) * 0.75;
		luz = smoothstep(0.35, 0.0, h) * 0.8;
	}
	alfa *= vivo;
	if (alfa < 0.01) {
		discard;
	}
	ALBEDO = mix(COLOR.rgb, vec3(1.0), clamp(luz * 0.75 + novo * 0.4, 0.0, 1.0)) * 1.3;
	ALPHA = clamp(alfa, 0.0, 1.0);
}
