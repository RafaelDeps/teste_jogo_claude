shader_type spatial;
// Lutador de malha unica: cor pintada em textura, relevo do modelo denso, luz macia de desenho e borda clara.
// Cor do vertice: R metal, G aspereza, B parte acesa, A quanto a cor do jogador muda (pele e olhos nao mudam).

uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec3 luz_borda : source_color = vec3(0.86, 0.80, 1.0);
/// Clarao do impacto, de 0 a 1.
uniform float clarao = 0.0;
uniform vec3 cor_clarao : source_color = vec3(1.0);
/// Gira as cores quando os dois lutadores sao iguais, em voltas.
uniform float giro_cor = 0.0;
/// A arena e bem iluminada; a textura foi pintada para estudio escuro.
uniform float ganho = 2.1;
/// Marca que acende: a textura de cor traz o desenho dela no alfa, de 1 (nada) a 0.2 (marca cheia).
uniform float acende = 0.0;
uniform vec3 cor_marca : source_color = vec3(1.0, 0.42, 0.06);

vec3 girar(vec3 c, float voltas) {
	const vec3 k = vec3(0.57735);
	float a = voltas * TAU;
	return max(c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a)), vec3(0.0));
}

varying float metal;
varying float aspereza;

void fragment() {
	vec4 tinta = texture(cor, UV);
	vec3 c = tinta.rgb * ganho;
	vec3 brasa = cor_marca;
	if (giro_cor != 0.0) {
		c = mix(c, girar(c, giro_cor), COLOR.a);
		brasa = girar(brasa, giro_cor);
	}
	float marca = clamp((1.0 - tinta.a) / 0.8, 0.0, 1.0) * acende;
	c = mix(c, brasa, marca);
	metal = COLOR.r;
	aspereza = COLOR.g;
	ALBEDO = mix(c, cor_clarao, clarao);
	NORMAL_MAP = texture(relevo, UV).rgb;
	NORMAL_MAP_DEPTH = 1.0;
	float borda = smoothstep(0.55, 0.85, 1.0 - max(dot(NORMAL, VIEW), 0.0));
	EMISSION = brasa * marca * 1.8 + c * COLOR.b * 2.2 + (c * 0.9 + 0.025) * luz_borda * borda * 0.8 + cor_clarao * clarao * 1.2;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT);
	// Passagem curta entre luz e sombra: forma de verdade, leitura de desenho.
	float claro = smoothstep(-0.12, 0.42, d) * ATTENUATION;
	DIFFUSE_LIGHT += mix(0.34, 1.0, claro) * LIGHT_COLOR / PI;
	float fio = mix(90.0, 10.0, aspereza);
	float b = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), fio) * claro;
	SPECULAR_LIGHT += b * LIGHT_COLOR * mix(vec3(0.10 * (1.0 - aspereza)), ALBEDO * 2.4, metal);
}
