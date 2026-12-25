shader_type spatial;
// Lutador com a pintura feita a mao por cima do modelo (021). A luz ja esta pintada: a da arena so inclina a figura
// para o claro ou para o escuro, sem apagar traco, costura nem dobra.
// Cor do vertice: R metal, G aspereza, B parte acesa, A quanto a cor do jogador muda (pele e olhos nao mudam).
// ROUGHNESS baixa marca o lutador para o traco do cenario nao riscar por dentro dele.

uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec3 luz_borda : source_color = vec3(1.0, 0.93, 0.84);
uniform vec3 tom_da_sombra : source_color = vec3(0.74, 0.66, 0.88);
/// Clarao do impacto, de 0 a 1.
uniform float clarao = 0.0;
uniform vec3 cor_clarao : source_color = vec3(1.0);
/// Gira as cores quando os dois lutadores sao iguais, em voltas.
uniform float giro_cor = 0.0;
/// Quanto a arena clareia a pintura.
uniform float ganho = 1.0;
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
	NORMAL_MAP_DEPTH = 0.7;
	float alto = clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y * 0.6 + 0.5, 0.0, 1.0);
	float borda = smoothstep(0.55, 0.95, 1.0 - max(dot(NORMAL, VIEW), 0.0)) * alto;
	EMISSION = brasa * marca * 1.8 + c * COLOR.b * 2.2 + (c * 0.8 + 0.02) * luz_borda * borda * 0.5 + cor_clarao * clarao * 1.2;
	ROUGHNESS = 0.3;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT);
	float claro = smoothstep(-0.35, 0.65, d) * mix(0.35, 1.0, ATTENUATION);
	DIFFUSE_LIGHT += mix(tom_da_sombra * 0.64, vec3(1.23), claro) * LIGHT_COLOR / PI;
	// Brilho macio, so no que e liso ou de metal.
	float h = max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0);
	float b = pow(h, mix(70.0, 14.0, aspereza)) * claro * ATTENUATION;
	SPECULAR_LIGHT += b * LIGHT_COLOR * mix(vec3(0.30 * (1.0 - aspereza) * (1.0 - aspereza)), ALBEDO * 0.9, metal);
}
