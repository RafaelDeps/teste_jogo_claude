shader_type spatial;
// Cor chapada em tres tons, com pedras desenhadas, e um buraco entre a camera e os lutadores.

uniform vec3 cor : source_color = vec3(1.0);
uniform float pedras = 0.0;
uniform float brilho = 0.0;
uniform vec3 camera_em = vec3(0.0, 100.0, 0.0);
uniform vec3 alvo_a = vec3(0.0, 100.0, 0.0);
uniform vec3 alvo_b = vec3(0.0, 100.0, 0.0);
uniform float buraco = 1.5;
// Arte pintada no muro, no lugar da cor.
uniform sampler2D arte : source_color, filter_linear_mipmap_anisotropic;
uniform float com_arte = 0.0;

varying vec3 mundo;

float sorte(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Distancia ate a linha da camera ao alvo, so no trecho antes dele.
float da_linha(vec3 alvo) {
	vec3 d = alvo - camera_em;
	float t = clamp(dot(mundo - camera_em, d) / max(dot(d, d), 0.01), 0.0, 1.0);
	// O que esta ao lado ou atras do lutador nao tampa nada.
	if ((1.0 - t) * length(d) < 0.35) {
		return 1000.0;
	}
	return distance(mundo, camera_em + d * t);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (!IN_SHADOW_PASS && min(da_linha(alvo_a), da_linha(alvo_b)) < buraco) {
		discard;
	}
	vec3 c = cor;
	if (com_arte > 0.0) {
		vec4 tinta = texture(arte, UV);
		if (tinta.a < 0.5) {
			discard;
		}
		c = tinta.rgb;
	}
	if (pedras > 0.0) {
		float r = length(mundo.xz);
		float fiada = floor(mundo.y / 0.6 + 0.02) + floor(r - 0.6) * 7.0;
		float volta = (atan(mundo.z, mundo.x) / TAU + 0.5) * floor(r * TAU / 1.7) + sorte(vec2(fiada, 3.0));
		float junta = min(fract(volta), 1.0 - fract(volta));
		float larga = fwidth(volta);
		c *= 1.0 + (sorte(vec2(floor(volta), fiada)) - 0.5) * 0.22 * pedras;
		c *= 1.0 - (1.0 - smoothstep(0.012, 0.012 + larga, junta)) * 0.45 * pedras * clamp(1.0 - larga * 6.0, 0.0, 1.0);
	}
	ALBEDO = c;
	EMISSION = cor * brilho;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	float faixa = d > 0.45 ? 1.0 : (d > 0.08 ? 0.6 : 0.1);
	DIFFUSE_LIGHT += faixa * LIGHT_COLOR / PI;
}
