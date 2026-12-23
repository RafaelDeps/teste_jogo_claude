shader_type sky;
// Fim de tarde em cores chapadas.

uniform vec3 alto : source_color = vec3(0.16, 0.52, 0.56);
uniform vec3 meio : source_color = vec3(0.47, 0.74, 0.68);
uniform vec3 baixo : source_color = vec3(1.0, 0.77, 0.44);
uniform vec3 nuvem : source_color = vec3(1.0, 0.72, 0.42);
uniform vec3 nuvem_sombra : source_color = vec3(0.88, 0.48, 0.32);

float sorte(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}

float nuvens(vec2 p) {
	return ruido(p) * 0.55 + ruido(p * 2.3 + 5.0) * 0.28 + ruido(p * 5.1 + 9.0) * 0.17;
}

void sky() {
	float h = max(EYEDIR.y, 0.0);
	vec3 c = mix(baixo, meio, smoothstep(0.08, 0.32, h));
	c = mix(c, alto, smoothstep(0.3, 0.75, h));
	vec2 p = EYEDIR.xz / (h + 0.28) * vec2(1.5, 1.5);
	float n = nuvens(p);
	float borda = 0.006;
	c = mix(c, nuvem_sombra, smoothstep(0.56, 0.56 + borda, n));
	c = mix(c, nuvem, smoothstep(0.56, 0.56 + borda, nuvens(p + vec2(0.0, 0.10)) - 0.015) * step(0.56, n));
	COLOR = c;
}
