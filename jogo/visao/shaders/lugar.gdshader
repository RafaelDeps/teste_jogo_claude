shader_type spatial;
// Cenario dos mapas: cor chapada em tres tons com o desenho do material feito por conta.
// As medidas saem do vertice do proprio modelo, entao o que gira ou balanca leva o desenho junto.

uniform vec3 cor : source_color = vec3(1.0);
uniform vec3 cor2 : source_color = vec3(0.5);
// 0 liso, 1 concreto, 2 tijolo, 3 telha, 4 tabua, 5 ondulado, 6 asfalto, 7 areia, 8 janelas, 9 mato, 10 listras, 11 grade
uniform int padrao = 0;
uniform float escala = 1.0;
uniform float brilho = 0.0;
// Liga e desliga: 0 aceso direto, 1 pisca de vez em quando, 2 falhando.
uniform float pisca = 0.0;
uniform float sorteio = 0.0;
uniform float molhado = 0.0;
uniform vec3 luz_a : source_color = vec3(1.0, 0.1, 0.55);
uniform vec3 luz_b : source_color = vec3(0.05, 0.85, 1.0);
uniform sampler2D arte : source_color, filter_linear_mipmap_anisotropic;
uniform float com_arte = 0.0;
// Transito ao longe: cada peca anda por este vetor por segundo e volta ao comeco. UV.x diz de onde ela parte.
uniform vec3 anda = vec3(0.0);
uniform float volta = 100.0;
// Roda-gigante: gira em volta deste ponto, no plano x-y. Com `em_pe` a peca acompanha sem tombar, e UV diz onde ela pendura.
uniform vec3 roda = vec3(0.0);
uniform float roda_ritmo = 0.0;
uniform float em_pe = 0.0;

varying vec3 lugar;
varying vec3 face;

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

float mancha(vec2 p) {
	return ruido(p) * 0.6 + ruido(p * 2.7 + 7.0) * 0.27 + ruido(p * 6.1 + 3.0) * 0.13;
}

// Risco de largura `larga` nas bordas de cada casa de lado 1. De longe some em vez de tremer.
float risco(float x, float larga) {
	float f = fwidth(x);
	float d = min(fract(x), 1.0 - fract(x));
	return (1.0 - smoothstep(larga, larga + f * 1.2, d)) * clamp(1.4 - f * 5.0, 0.0, 1.0);
}

float rachadura(vec2 p) {
	float n = abs(mancha(p) - 0.5);
	return (1.0 - smoothstep(0.004, 0.004 + fwidth(n) * 1.2, n)) * step(0.52, ruido(p * 0.45 + 20.0));
}

void vertex() {
	lugar = VERTEX;
	face = NORMAL;
	if (dot(anda, anda) > 0.0) {
		float v = length(anda);
		VERTEX += anda / v * (mod(UV.x * volta + TIME * v, volta) - volta * 0.5);
	}
	if (roda_ritmo != 0.0) {
		float a = TIME * roda_ritmo;
		mat2 vira = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		if (em_pe > 0.5) {
			vec2 onde = vec2(UV.x, 1.0 - UV.y);
			VERTEX.xy += vira * onde - onde;
		} else {
			VERTEX.xy = roda.xy + vira * (VERTEX.xy - roda.xy);
			NORMAL.xy = vira * NORMAL.xy;
		}
	}
}

vec3 desenho(vec2 p, vec3 n, out float acende) {
	acende = 0.0;
	vec3 c = cor;
	if (padrao == 1) {
		float m = mancha(p * 0.35);
		c = mix(c, cor2, step(0.56, m) * 0.75);
		c *= 1.0 - 0.45 * max(risco(p.x / 4.0, 0.006), risco(p.y / 4.0, 0.006));
		c *= 1.0 - 0.5 * rachadura(p * 0.8);
	} else if (padrao == 2) {
		float fila = floor(p.y / 0.24);
		float x = p.x / 0.62 + mod(fila, 2.0) * 0.5;
		c = mix(c, cor2, step(0.72, sorte(vec2(floor(x), fila))) * 0.7);
		c *= 0.93 + 0.14 * sorte(vec2(floor(x) + 3.0, fila));
		c = mix(c, c * 0.5, max(risco(x, 0.03), risco(p.y / 0.24, 0.07)));
	} else if (padrao == 3) {
		// Telha de barro: filas de canudos descendo o telhado, cada uma por cima da de baixo.
		vec2 desce = length(n.xz) > 0.05 ? normalize(n.xz) : vec2(1.0, 0.0);
		float v = dot(lugar.xz, desce) / 0.62;
		float u = dot(lugar.xz, vec2(-desce.y, desce.x)) / 0.44;
		float gomo = abs(fract(u) - 0.5) * 2.0;
		float longe = clamp(1.3 - fwidth(u) * 3.5, 0.0, 1.0);
		c = mix(c, cor2, step(0.8, sorte(floor(vec2(u, v)))) * 0.6);
		c *= mix(1.0, gomo > 0.62 ? 0.42 : (gomo < 0.24 ? 1.35 : 1.0), longe);
		c *= 1.0 - 0.55 * longe * step(fract(v), 0.14 + 0.1 * (1.0 - gomo));
	} else if (padrao == 4) {
		float t = floor(p.x / 0.34);
		float emenda = p.y / 2.6 + sorte(vec2(t, 1.0));
		c = mix(c, cor2, sorte(vec2(t, floor(emenda))) * 0.55);
		c *= 1.0 - 0.16 * step(0.62, ruido(vec2(p.x * 9.0, p.y * 0.7 + t * 5.0)));
		c *= 1.0 - 0.65 * max(risco(p.x / 0.34, 0.035), risco(emenda, 0.006));
	} else if (padrao == 5) {
		float u = p.x / 0.36;
		float longe = clamp(1.3 - fwidth(u) * 3.0, 0.0, 1.0);
		float g = fract(u);
		c *= mix(1.0, g < 0.18 ? 0.6 : (g < 0.5 ? 1.12 : (g < 0.68 ? 0.8 : 0.95)), longe);
		float ferrugem = mancha(vec2(p.x * 1.1, p.y * 0.5) + sorteio * 31.0);
		c = mix(c, cor2, step(0.62, ferrugem));
	} else if (padrao == 6) {
		c = mix(c, cor2, step(0.6, mancha(p * 0.22 + 4.0)) * 0.6);
		c *= 0.94 + 0.12 * step(0.55, ruido(p * 14.0));
		c *= 1.0 - 0.45 * rachadura(p * 0.55 + 9.0);
	} else if (padrao == 7) {
		float o = mancha(p * 0.16);
		c = mix(c, cor2, step(0.55, o) * 0.6);
		float onda = fract(p.y * 0.9 + mancha(p * 0.3) * 3.5);
		c *= 1.0 - 0.1 * step(0.8, onda) * clamp(1.3 - fwidth(p.y) * 5.0, 0.0, 1.0);
	} else if (padrao == 8) {
		vec2 j = p / vec2(1.7, 2.6) / escala;
		vec2 casa = floor(j);
		vec2 d = fract(j);
		float vidro = step(0.2, d.x) * step(d.x, 0.8) * step(0.26, d.y) * step(d.y, 0.8);
		float s = sorte(casa + sorteio * 17.0);
		float aceso = step(0.68, s) * step(0.35, sorte(vec2(casa.y * 0.37, sorteio + 2.0)));
		vec3 luz = s > 0.93 ? luz_a : (s > 0.86 ? luz_b : cor2);
		c = mix(c, mix(c * 0.45, luz, aceso), vidro);
		acende = vidro * aceso;
	} else if (padrao == 9) {
		c = mix(c, cor2, step(0.5, mancha(p * 0.5)) * 0.8);
		c *= 1.0 - 0.25 * step(0.72, ruido(p * vec2(7.0, 5.0)));
	} else if (padrao == 10) {
		c = mix(cor, cor2, step(0.5, fract((p.x + p.y) / (0.9 * escala))));
	} else if (padrao == 11) {
		float g = max(risco(p.x / 0.3, 0.12), risco(p.y / 0.3, 0.12));
		c = mix(cor2, cor, g);
	}
	return c;
}

// O que se veria refletido no chao molhado: faixas de letreiro em volta, conforme para onde o olho aponta.
vec3 letreiros(vec3 r) {
	float a = atan(r.z, r.x) * 4.0;
	float q = floor(a);
	float s = sorte(vec2(q, 3.0));
	float faixa = smoothstep(0.0, 0.25, fract(a)) * smoothstep(1.0, 0.7, fract(a));
	vec3 l = s > 0.6 ? luz_a : (s > 0.3 ? luz_b : cor2);
	return l * faixa * step(0.22, s) * smoothstep(0.75, 0.05, r.y);
}

void fragment() {
	vec3 n = normalize(face);
	vec2 p = abs(n.y) > 0.6 ? lugar.xz : (abs(n.x) > abs(n.z) ? lugar.zy : lugar.xy);
	float acende;
	vec3 c = desenho(p, n, acende);
	vec3 solta = vec3(0.0);
	if (com_arte > 0.0) {
		vec4 t = texture(arte, UV);
		if (t.a < 0.4) {
			discard;
		}
		c = t.rgb;
	}
	float liga = 1.0;
	if (pisca > 1.5) {
		liga = step(0.35, ruido(vec2(TIME * 9.0, sorteio * 50.0))) * 0.85 + 0.15;
	} else if (pisca > 0.5) {
		liga = step(0.12, fract(TIME * 0.37 + sorteio)) * 0.8 + 0.2;
	}
	if (molhado > 0.0 && n.y > 0.6) {
		vec3 olho = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
		float poca = smoothstep(0.5, 0.53, mancha(p * 0.28 + 11.0));
		vec2 casa = floor(p * 1.6);
		vec2 pingo = fract(p * 1.6) - 0.5 - (vec2(sorte(casa), sorte(casa + 9.0)) - 0.5) * 0.5;
		float vez = fract(TIME * 1.3 + sorte(casa + 4.0));
		float aro = step(abs(length(pingo) - vez * 0.32), 0.022) * (1.0 - vez) * clamp(1.4 - fwidth(p.x) * 9.0, 0.0, 1.0);
		vec3 r = reflect(olho, normalize(vec3((ruido(p * 3.0 + TIME) - 0.5) * 0.12, 1.0, (ruido(p * 3.0 - TIME) - 0.5) * 0.12)));
		float raso = pow(1.0 - clamp(-olho.y, 0.0, 1.0), 2.0);
		c *= mix(0.82, 0.5, poca);
		solta = letreiros(r) * mix(0.10, 0.75, poca) * mix(0.25, 1.0, raso) * molhado;
		solta += vec3(0.5, 0.6, 0.8) * aro * mix(0.0, 0.42, poca) * molhado;
	}
	ALBEDO = c;
	EMISSION = c * brilho * liga * (padrao == 8 ? acende : 1.0) + solta;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	float faixa = LIGHT_IS_DIRECTIONAL ? (d > 0.45 ? 1.0 : (d > 0.08 ? 0.6 : 0.1)) : smoothstep(0.02, 0.05, d) * 0.35 + smoothstep(0.2, 0.24, d) * 0.65;
	DIFFUSE_LIGHT += faixa * LIGHT_COLOR / PI;
}
