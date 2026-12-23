shader_type spatial;
// Lutador em dois tons com luz de borda. A cor vem dos vertices; alfa baixo e parte acesa.

uniform vec3 luz_borda : source_color = vec3(1.0, 0.86, 0.6);
/// Clarao do impacto, de 0 a 1.
uniform float clarao = 0.0;
uniform vec3 cor_clarao : source_color = vec3(1.0);
/// Gira as cores quando os dois lutadores sao iguais, em voltas.
uniform float giro_cor = 0.0;

vec3 girar(vec3 c, float voltas) {
	const vec3 k = vec3(0.57735);
	float a = voltas * TAU;
	return max(c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a)), vec3(0.0));
}

varying float aceso;

void fragment() {
	vec3 c = COLOR.rgb;
	if (giro_cor != 0.0) {
		// A pele fica como esta: so as roupas e os elementos mudam de cor.
		vec3 tom = c / max(max(c.r, c.g), max(c.b, 0.001));
		float pele = 1.0 - smoothstep(0.08, 0.14, distance(tom, vec3(1.0, 0.485, 0.235)));
		c = mix(girar(c, giro_cor), c, pele);
	}
	aceso = 1.0 - COLOR.a;
	ALBEDO = mix(c, cor_clarao, clarao);
	float borda = smoothstep(0.62, 0.7, 1.0 - dot(NORMAL, VIEW));
	EMISSION = c * aceso * 1.6 + c * luz_borda * borda * 0.45 + cor_clarao * clarao * 1.2;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	float faixa = d > 0.3 ? 1.0 : (d > 0.02 ? 0.55 : 0.22);
	DIFFUSE_LIGHT += faixa * LIGHT_COLOR / PI;
}
