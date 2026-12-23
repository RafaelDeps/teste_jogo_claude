shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;
// Bolota de fogo, agua, tinta ou fumaca. Tudo vem pronto do nascimento, guardado na matriz da
// instancia: coluna 0 velocidade; coluna 1 (nasceu, dura, peso); coluna 2 (tamanho, tamanho no fim, sorte).

uniform float agora = 0.0;

varying float vida;
varying float sorteio;
varying flat vec4 cor_fim;

void vertex() {
	vec3 dados = MODEL_MATRIX[1].xyz;
	vec3 forma = MODEL_MATRIX[2].xyz;
	float passou = agora - dados.x;
	vida = passou / max(dados.y, 0.001);
	sorteio = forma.z;
	cor_fim = INSTANCE_CUSTOM;
	float vivo = step(0.0, vida) * step(vida, 1.0);
	vec3 onde = MODEL_MATRIX[3].xyz + MODEL_MATRIX[0].xyz * (1.0 - exp(-3.0 * passou)) / 3.0;
	onde.y -= 0.5 * dados.z * passou * passou;
	onde.y = dados.z > 0.0 ? max(onde.y, 0.05) : onde.y;
	float t = mix(forma.x, forma.y, vida) * min(1.0, vida * 9.0 + 0.35) * vivo;
	float a = sorteio * TAU + vida * (sorteio - 0.5) * 5.0;
	vec2 canto = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	VERTEX = (VIEW_MATRIX * vec4(onde, 1.0)).xyz + vec3(canto * t, 0.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = atan(p.y, p.x);
	float borda = 0.78 + 0.13 * sin(a * 3.0 + sorteio * 40.0) + 0.08 * sin(a * 7.0 - sorteio * 23.0);
	float r = length(p) / borda;
	// No fim ela abre um buraco e some, em vez de ficar transparente.
	float furo = length(p - vec2(0.3, 0.25) * (sorteio * 2.0 - 1.0)) / 1.3;
	if (r > 1.0 || furo < smoothstep(0.45, 1.0, vida) * 1.05) {
		discard;
	}
	vec3 c = mix(COLOR.rgb, cor_fim.rgb, smoothstep(0.1, 0.75, vida));
	c = r < 0.55 ? mix(c, vec3(1.0, 1.0, 0.9), 0.35 * (1.0 - vida)) : c;
	c = r > 0.9 ? c * 0.3 : c;
	ALBEDO = c * 1.15;
}
