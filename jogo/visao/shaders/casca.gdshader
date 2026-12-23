shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// Contorno do lutador: uma casca escura, com espessura quase constante na tela.

uniform vec3 cor : source_color = vec3(0.07, 0.04, 0.08);
uniform float espessura = 0.014;

void vertex() {
	vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float longe = distance(mundo, CAMERA_POSITION_WORLD);
	VERTEX += NORMAL * espessura * clamp(longe / 6.0, 0.6, 2.2);
}

void fragment() {
	ALBEDO = cor;
}
