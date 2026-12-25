shader_type spatial;
// Traco escuro do cenario, calculado na tela onde a profundidade ou a direcao da face muda (014).
// O lutador e pintado, nao riscado: dentro dele nao ha traco. So pinta o traco, para nao cobrir os efeitos da luta.
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, shadows_disabled;

uniform sampler2D profundidade : hint_depth_texture, filter_nearest;
uniform sampler2D direcao : hint_normal_roughness_texture, filter_nearest;
uniform vec3 tinta : source_color = vec3(0.10, 0.06, 0.11);

/// Aspereza gravada por quem e pintado.
const float PINTADO = 0.5;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float longe(vec2 uv, mat4 inversa) {
	vec4 v = inversa * vec4(uv * 2.0 - 1.0, texture(profundidade, uv).r, 1.0);
	return -v.z / v.w;
}

void fragment() {
	// Grossura presa a altura da tela: mesmo traco em qualquer resolucao.
	vec2 passo = vec2(VIEWPORT_SIZE.y / 1080.0 * 1.4) / VIEWPORT_SIZE;
	float c = longe(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec4 aqui = texture(direcao, SCREEN_UV);
	vec3 n = aqui.xyz * 2.0 - 1.0;
	float traco = 0.0;
	vec2 lados[4] = {vec2(1, 0), vec2(-1, 0), vec2(0, 1), vec2(0, -1)};
	for (int i = 0; i < 4; i++) {
		vec2 uv = SCREEN_UV + lados[i] * passo;
		vec4 ali = texture(direcao, uv);
		float d = longe(uv, INV_PROJECTION_MATRIX);
		float cenario = step(PINTADO, aqui.a) * step(PINTADO, ali.a);
		traco = max(traco, cenario * step(0.07 * c, d - c));
		traco = max(traco, cenario * step(0.35, 1.0 - dot(n, ali.xyz * 2.0 - 1.0)));
	}
	ALBEDO = tinta;
	// Some aos poucos com a distancia, para o fundo nao brigar com a luta.
	ALPHA = traco * mix(0.95, 0.45, smoothstep(14.0, 38.0, c)) * step(c, 200.0);
}
