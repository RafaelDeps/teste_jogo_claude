shader_type spatial;
render_mode unshaded, shadows_disabled;
// Lamina feita de luz: miolo branco, borda de cor, com uma onda que corre do punho a ponta.

uniform vec3 cor : source_color = vec3(0.55, 0.95, 1.0);
/// 1 em repouso; com o fio aceso passa de 2.
uniform float forca = 1.0;

varying float ao_longo;

void vertex() {
	ao_longo = -VERTEX.z;
}

void fragment() {
	float onda = 0.5 + 0.5 * sin(ao_longo * 14.0 - TIME * (6.0 + 6.0 * forca));
	float frente = abs(dot(NORMAL, VIEW));
	vec3 c = mix(cor * 0.85, vec3(1.0), clamp(smoothstep(0.35, 0.95, frente) * 0.55 + (forca - 1.0) * 0.35 + onda * 0.15, 0.0, 1.0));
	ALBEDO = c * (0.9 + 0.35 * forca);
}
