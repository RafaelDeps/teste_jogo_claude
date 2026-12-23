shader_type spatial;
// Chao de pedra com aneis e estouros pintados. Tudo e conta: nitido de perto e sem relevo.

uniform vec3 pedra : source_color = vec3(0.80, 0.70, 0.56);
uniform vec3 azul : source_color = vec3(0.10, 0.66, 0.64);
uniform vec3 amarela : source_color = vec3(0.98, 0.68, 0.12);
uniform vec3 rosa : source_color = vec3(0.92, 0.22, 0.42);
uniform vec3 branca : source_color = vec3(0.95, 0.92, 0.84);

varying vec3 mundo;

float sorte(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}

float cobre(float d) {
	float w = fwidth(d);
	return 1.0 - smoothstep(-w, w, d);
}

float anel(float r, float centro, float meia) {
	return cobre(abs(r - centro) - meia);
}

float estouro(vec2 p, vec2 onde, float pontas, float tamanho, float giro) {
	vec2 q = p - onde;
	float a = (atan(q.y, q.x) + giro) / TAU * pontas;
	float ponta = abs(fract(a) - 0.5) * 2.0;
	float t = tamanho * mix(0.42, 0.75 + 0.5 * sorte(vec2(mod(floor(a), pontas), giro)), pow(ponta, 1.6));
	return length(q) - t;
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mundo.xz;
	float r = length(p);
	// Lajes em voltas, desencontradas.
	float volta = floor(r / 1.5);
	float lajes = max(1.0, floor(volta * 4.5));
	float a = (atan(p.y, p.x) / TAU + 0.5) * lajes + sorte(vec2(volta, 9.0));
	float metros = max(r, 0.3) * TAU / lajes;
	float junta = min(min(fract(a), 1.0 - fract(a)) * metros, min(fract(r / 1.5), 1.0 - fract(r / 1.5)) * 1.5);
	junta += (ruido(p * 3.0) - 0.5) * 0.05;
	float tom = sorte(vec2(floor(a), volta));
	vec3 c = pedra * (0.94 + 0.10 * tom);
	c = mix(c, pedra * 0.82, step(0.72, ruido(p * 0.9 + 4.0)) * 0.5);

	float gasta = step(0.24, ruido(p * 5.0 + 20.0) * 0.6 + ruido(p * 14.0) * 0.4);
	c = mix(c, azul, cobre(estouro(p, vec2(5.4, 5.2), 11.0, 3.3, 0.4)) * gasta * 0.9);
	c = mix(c, branca, cobre(estouro(p, vec2(5.4, 5.2), 11.0, 1.9, 0.4)) * gasta * 0.9);
	c = mix(c, rosa, cobre(estouro(p, vec2(-6.2, 4.3), 9.0, 2.6, 1.7)) * gasta * 0.9);
	c = mix(c, amarela, cobre(estouro(p, vec2(-6.2, 4.3), 9.0, 1.4, 1.7)) * gasta * 0.9);
	c = mix(c, amarela, cobre(estouro(p, vec2(0.8, -7.4), 13.0, 3.0, 2.6)) * gasta * 0.9);
	c = mix(c, rosa, cobre(estouro(p, vec2(0.8, -7.4), 13.0, 1.6, 2.6)) * gasta * 0.9);

	c = mix(c, azul, anel(r, 2.8, 0.2) * gasta);
	c = mix(c, amarela, anel(r, 6.4, 0.2) * gasta);
	c = mix(c, azul, anel(r, 10.1, 0.16) * gasta);
	c = mix(c, amarela, anel(r, 10.55, 0.07) * gasta);

	float w = fwidth(junta);
	c *= 1.0 - (1.0 - smoothstep(0.02, 0.02 + w, junta)) * 0.38 * clamp(1.0 - w * 4.0, 0.0, 1.0);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	DIFFUSE_LIGHT += (d > 0.3 ? 1.0 : 0.12) * LIGHT_COLOR / PI;
}
