shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Bola de fogo ou de energia em faixas de cor, com cauda para +Z que treme.

uniform vec3 miolo : source_color = vec3(1.0, 0.97, 0.75);
uniform vec3 meio : source_color = vec3(1.0, 0.62, 0.1);
uniform vec3 fora : source_color = vec3(0.88, 0.2, 0.06);
uniform float cauda = 1.6;

void vertex() {
	float tras = smoothstep(-0.2, 1.0, VERTEX.z);
	float onda = sin(VERTEX.x * 9.0 + TIME * 31.0) * sin(VERTEX.y * 8.0 - TIME * 27.0);
	VERTEX *= 1.0 + 0.1 * onda;
	VERTEX.xy *= 1.0 - 0.75 * tras;
	VERTEX.xy += vec2(sin(TIME * 24.0 - VERTEX.z * 5.0), cos(TIME * 21.0 - VERTEX.z * 4.0)) * 0.16 * tras;
	VERTEX.z += tras * cauda;
}

void fragment() {
	float f = dot(NORMAL, VIEW);
	vec3 c = f > 0.82 ? miolo : (f > 0.45 ? meio : fora);
	ALBEDO = c * 1.25;
}
