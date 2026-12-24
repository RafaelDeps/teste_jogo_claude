shader_type sky;
// Ceu dos mapas em cores chapadas: faixas, nuvens recortadas, estrelas e um astro grande.

uniform vec3 alto : source_color = vec3(0.02, 0.02, 0.07);
uniform vec3 meio : source_color = vec3(0.10, 0.04, 0.18);
uniform vec3 baixo : source_color = vec3(0.45, 0.08, 0.35);
uniform vec3 nuvem : source_color = vec3(0.22, 0.08, 0.28);
uniform vec3 nuvem_sombra : source_color = vec3(0.12, 0.04, 0.18);
uniform float nublado = 0.5;
uniform float estrelas = 0.0;
uniform vec3 astro_onde = vec3(0.0, 0.3, -1.0);
uniform float astro_raio = 0.0;
uniform vec3 astro_cor : source_color = vec3(1.0, 0.95, 0.8);
uniform vec3 astro_mancha : source_color = vec3(0.9, 0.8, 0.62);
// Sol de cartaz: faixas do ceu cortando a parte de baixo.
uniform float astro_faixas = 0.0;

float sorte(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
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
	vec3 c = mix(baixo, meio, smoothstep(0.02, 0.26, h));
	c = mix(c, alto, smoothstep(0.22, 0.7, h));
	if (estrelas > 0.0) {
		vec2 e = vec2(atan(EYEDIR.z, EYEDIR.x) * 40.0, EYEDIR.y * 60.0);
		vec2 casa = floor(e);
		float s = sorte(casa);
		float d = length(fract(e) - 0.5 - (vec2(sorte(casa + 3.0), sorte(casa + 8.0)) - 0.5) * 0.6);
		c += vec3(0.9, 0.9, 1.0) * step(0.86, s) * step(d, 0.05 + 0.07 * fract(s * 37.0)) * estrelas * smoothstep(0.1, 0.35, h);
	}
	if (astro_raio > 0.0) {
		vec3 a = normalize(astro_onde);
		vec3 dir = normalize(cross(vec3(0, 1, 0), a));
		vec3 cima = cross(a, dir);
		vec2 q = vec2(dot(EYEDIR, dir), dot(EYEDIR, cima)) / astro_raio;
		float frente = step(0.0, dot(EYEDIR, a));
		float r = length(q);
		c = mix(c, mix(c, astro_cor, 0.22), step(r, 1.35) * frente);
		c = mix(c, mix(c, astro_cor, 0.25), step(r, 1.16) * frente);
		float corta = astro_faixas * step(q.y, 0.05) * step(fract(q.y * 5.0), 0.12 + 0.4 * clamp(-q.y, 0.0, 1.0));
		vec3 disco = mix(astro_cor, astro_mancha, step(0.55, nuvens(q * 1.7 + 4.0)) * (1.0 - astro_faixas));
		c = mix(c, disco, step(r, 1.0) * frente * (1.0 - corta));
	}
	vec2 p = EYEDIR.xz / (h + 0.28) * 1.5 + TIME * 0.004;
	float corte = mix(0.75, 0.38, nublado);
	float n = nuvens(p);
	c = mix(c, nuvem_sombra, smoothstep(corte, corte + 0.006, n) * smoothstep(0.03, 0.12, h));
	c = mix(c, nuvem, smoothstep(corte, corte + 0.006, nuvens(p + vec2(0.0, 0.10)) - 0.015) * step(corte, n) * smoothstep(0.03, 0.12, h));
	COLOR = EYEDIR.y < 0.0 ? mix(baixo, baixo * 0.35, smoothstep(0.0, 0.25, -EYEDIR.y)) : c;
}
