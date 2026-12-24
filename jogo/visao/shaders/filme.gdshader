shader_type spatial;
// O filme velho do telao do drive-in, inventado por contas: contagem, duelo ao por do sol, monstro na cidade, perseguicao e fim.
// Tudo em silhueta, com a tela passando do cinza ao sepia, riscos e pulos de pelicula.
render_mode unshaded, shadows_disabled, fog_disabled;

uniform float forca = 1.25;
// Largura dividida pela altura da tela.
uniform float formato = 2.0;

const vec3 PRETO = vec3(0.035, 0.025, 0.03);
const vec3 PAPEL = vec3(0.90, 0.80, 0.60);
const vec3 MEIO = vec3(0.50, 0.40, 0.30);
const vec3 SANGUE = vec3(0.72, 0.13, 0.09);

float sorte(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float ruido(float x) {
	return mix(sorte(vec2(floor(x), 1.0)), sorte(vec2(floor(x) + 1.0, 1.0)), smoothstep(0.0, 1.0, fract(x)));
}

float bola(vec2 p, vec2 c, float r) {
	return length(p - c) - r;
}

float risca(vec2 p, vec2 a, vec2 b, float r) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)) - r;
}

float quadra(vec2 p, vec2 c, vec2 t) {
	vec2 d = abs(p - c) - t;
	return max(d.x, d.y);
}

vec2 vira(vec2 p, float a) {
	return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a));
}

float corte(float d) {
	return 1.0 - smoothstep(0.0, 0.012, d);
}

// Lutador de chapeu e casaco. `soco` e `chute` de 0 a 1; olha para +x.
float lutador(vec2 p, float soco, float chute, float ginga, float chapeu) {
	p.y -= ginga * 0.03;
	float d = bola(p, vec2(0.02, 0.36), 0.075);
	d = min(d, risca(p, vec2(0.0, 0.24), vec2(-0.03, 0.0), 0.075));
	d = min(d, risca(p, vec2(-0.05, 0.02), mix(vec2(-0.14, -0.20), vec2(-0.05, -0.20), chute), 0.042));
	d = min(d, risca(p, mix(vec2(-0.14, -0.20), vec2(-0.05, -0.20), chute), vec2(-0.20, -0.42), 0.034));
	vec2 joelho = mix(vec2(0.12, -0.16), vec2(0.22, 0.10), chute);
	d = min(d, risca(p, vec2(0.0, 0.0), joelho, 0.042));
	d = min(d, risca(p, joelho, mix(vec2(0.12, -0.42), vec2(0.50, 0.22), chute), 0.034));
	vec2 mao = mix(vec2(0.17, 0.27), vec2(0.42, 0.25), soco);
	d = min(d, risca(p, vec2(0.02, 0.22), mix(vec2(0.10, 0.12), vec2(0.22, 0.24), soco), 0.03));
	d = min(d, risca(p, mix(vec2(0.10, 0.12), vec2(0.22, 0.24), soco), mao, 0.026));
	d = min(d, risca(p, vec2(0.0, 0.22), vec2(0.14, 0.17), 0.028));
	float aba = min(quadra(p, vec2(0.02, 0.405), vec2(0.15, 0.012)), quadra(p, vec2(0.02, 0.45), vec2(0.07, 0.05)));
	float faixa = min(risca(p, vec2(-0.05, 0.38), vec2(-0.24, 0.42 + 0.03 * sin(TIME * 9.0)), 0.014), risca(p, vec2(-0.05, 0.37), vec2(-0.20, 0.33 + 0.03 * sin(TIME * 8.0)), 0.012));
	return min(d, mix(faixa, aba, step(0.5, chapeu)));
}

vec3 duelo(vec2 p, float t) {
	vec3 c = mix(PAPEL, MEIO, smoothstep(0.2, 1.0, p.y) * 0.6);
	float sol = bola(p, vec2(0.0, -0.05), 0.62);
	c = mix(c, SANGUE, corte(sol) * step(0.2 + 0.35 * clamp(0.3 - p.y, 0.0, 1.0), fract(p.y * 9.0)));
	// Montanhas de topo chato e o chao.
	float x = p.x + t * 0.02;
	float topo = -0.36 + 0.26 * step(0.5, sin(x * 3.1 + 1.0)) * smoothstep(0.0, 0.3, abs(sin(x * 3.1 + 1.0)) - 0.3);
	c = mix(c, MEIO * 0.7, step(p.y, topo));
	c = mix(c, PRETO, step(p.y, -0.56));
	float ritmo = fract(t * 0.8);
	float bate = smoothstep(0.35, 0.45, ritmo) * (1.0 - smoothstep(0.6, 0.75, ritmo));
	float vez = step(0.5, fract(t * 0.4));
	float perto = 0.30 - 0.07 * bate;
	float recua = 0.07 * smoothstep(0.42, 0.5, ritmo) * (1.0 - smoothstep(0.7, 0.95, ritmo));
	vec2 a = p - vec2(-perto - recua * vez, -0.14);
	vec2 b = vec2(-(p.x - perto - recua * (1.0 - vez)), p.y + 0.14);
	float d = min(lutador(a, bate * (1.0 - vez), 0.0, sin(t * 7.0), 1.0), lutador(b, 0.0, bate * vez, sin(t * 7.0 + 2.0), 0.0));
	c = mix(c, PRETO, corte(d));
	vec2 onde = p - vec2(vez > 0.5 ? -0.12 : 0.16, 0.12);
	float ang = atan(onde.y, onde.x);
	float estrela = length(onde) - 0.13 * (0.6 + 0.4 * step(0.0, sin(ang * 8.0)));
	return mix(c, vec3(1.0, 0.95, 0.8), corte(estrela) * step(0.42, ritmo) * step(ritmo, 0.52));
}

vec3 monstro(vec2 p, float t) {
	vec3 c = mix(MEIO * 0.55, PAPEL, smoothstep(0.9, -0.5, p.y));
	// Holofotes cruzando o ceu.
	for (int i = 0; i < 3; i++) {
		float a = 0.5 * sin(t * (0.7 + 0.2 * float(i)) + float(i) * 2.0);
		vec2 q = vira(p - vec2(-1.2 + 1.2 * float(i), -0.8), a);
		c = mix(c, vec3(1.0, 0.95, 0.78), 0.35 * step(abs(q.x), 0.03 + 0.10 * q.y) * step(0.0, q.y));
	}
	float anda = mix(-1.5, 0.25, clamp(t / 7.0, 0.0, 1.0));
	float passo = sin(t * 3.4);
	vec2 q = p - vec2(anda, -0.12 + 0.03 * abs(passo));
	float d = risca(q, vec2(-0.02, 0.16), vec2(-0.06, -0.28), 0.24);
	d = min(d, risca(q, vec2(0.02, 0.36), vec2(0.16, 0.55), 0.13));
	float boca = 0.10 + 0.08 * step(0.55, fract(t * 0.35));
	d = min(d, risca(q, vec2(0.16, 0.60), vec2(0.40, 0.60 + boca * 0.5), 0.065));
	d = min(d, risca(q, vec2(0.16, 0.52), vec2(0.36, 0.53 - boca * 0.5), 0.045));
	d = min(d, risca(q, vec2(0.16, 0.16), vec2(0.36, 0.12 + 0.06 * passo), 0.05));
	d = min(d, risca(q, vec2(-0.14, -0.30), vec2(-0.12 + 0.10 * passo, -0.80), 0.12));
	d = min(d, risca(q, vec2(0.06, -0.30), vec2(0.08 - 0.10 * passo, -0.80), 0.12));
	for (int i = 0; i < 6; i++) {
		float k = float(i) / 5.0;
		vec2 onde = mix(vec2(0.04, 0.68), vec2(-0.36, -0.28), k);
		d = min(d, abs(q.x - onde.x) * 1.2 + abs(q.y - onde.y) - (0.10 + 0.09 * sin(k * 3.14)));
		vec2 rabo = mix(vec2(-0.26, -0.30), vec2(-0.95, -0.52 + 0.14 * sin(t * 2.0 + k * 3.0)), k);
		d = min(d, bola(q, rabo, 0.15 * (1.0 - k) + 0.02));
	}
	c = mix(c, PRETO, corte(d));
	c = mix(c, SANGUE * 1.3, corte(bola(q, vec2(0.17, 0.62), 0.026)));
	// Predios: os que ele ja pisou ficam em pe pela metade, com fogo.
	float n = floor(p.x / 0.19);
	float s = sorte(vec2(n, 4.0));
	float caiu = step(n * 0.19 + 0.1, anda + 0.2) * step(0.35, s);
	float alto = -0.62 + 0.62 * s * (1.0 - 0.6 * caiu) + caiu * 0.04 * sin(p.x * 60.0);
	float fogo = caiu * step(p.y, alto + 0.16 * abs(sin(p.x * 34.0 + t * 7.0)) * ruido(t * 6.0 + n));
	c = mix(c, vec3(0.95, 0.45, 0.15), fogo);
	c = mix(c, PRETO, step(p.y, alto));
	vec2 j = vec2(fract(p.x / 0.19 * 3.0), fract(p.y * 13.0));
	float janela = step(0.3, j.x) * step(j.x, 0.7) * step(0.35, j.y) * step(j.y, 0.75) * step(0.55, sorte(vec2(floor(p.x / 0.19 * 3.0), floor(p.y * 13.0))));
	c = mix(c, PAPEL, janela * step(p.y, alto - 0.04) * (1.0 - caiu));
	// O bafo dele.
	float raio = step(0.55, fract(t * 0.35)) * step(abs(q.y - 0.57 - (q.x - 0.36) * -0.45), 0.03 + 0.02 * sin(q.x * 40.0 - t * 50.0) + 0.04 * max(0.0, q.x - 0.36)) * step(0.38, q.x);
	return mix(c, vec3(1.0, 0.97, 0.85), raio);
}

float carro(vec2 p) {
	float d = quadra(p, vec2(0.0, 0.0), vec2(0.30, 0.055));
	d = min(d, max(quadra(p, vec2(-0.03, 0.09), vec2(0.17, 0.06)), dot(p - vec2(0.09, 0.10), normalize(vec2(1.0, 0.9))) - 0.03));
	d = min(d, max(quadra(p, vec2(-0.29, 0.07), vec2(0.05, 0.05)), dot(p - vec2(-0.29, 0.07), normalize(vec2(1.0, 0.8)))));
	return min(d, min(bola(p, vec2(-0.18, -0.06), 0.062), bola(p, vec2(0.19, -0.06), 0.062)));
}

vec3 fuga(vec2 p, float t) {
	vec3 c = mix(PAPEL, vec3(0.86, 0.55, 0.34), smoothstep(-0.2, 0.9, p.y));
	c = mix(c, PAPEL * 1.08, corte(bola(p, vec2(0.75, 0.42), 0.20)));
	for (int i = 0; i < 3; i++) {
		float v = 0.12 + 0.30 * float(i);
		float x = p.x * (1.4 - 0.3 * float(i)) + t * v + float(i) * 5.0;
		float h = -0.02 - 0.16 * float(i) + 0.15 * abs(sin(x * 2.1)) * (0.5 + 0.5 * ruido(x * 1.3));
		c = mix(c, mix(MEIO, PRETO, float(i) * 0.33), step(p.y, h));
	}
	c = mix(c, MEIO * 0.8, step(p.y, -0.50));
	c = mix(c, PAPEL, step(abs(p.y + 0.72), 0.018) * step(0.5, fract(p.x * 1.6 + t * 4.5)));
	// Postes passando.
	float poste = abs(fract(p.x * 0.45 + t * 1.5) - 0.5) / 0.45;
	c = mix(c, PRETO, step(poste, 0.02) * step(-0.52, p.y) + step(abs(p.y - 0.60), 0.012) * step(poste, 0.18));
	float pula = 0.012 * sin(t * 31.0);
	vec2 a = p - vec2(0.55 + 0.12 * sin(t * 0.9), -0.50 + pula);
	vec2 b = p - vec2(-0.55 + 0.20 * sin(t * 0.7 + 1.0), -0.53 - pula);
	float poeira = 0.0;
	for (int i = 0; i < 7; i++) {
		float k = fract(t * 1.7 + float(i) / 7.0);
		poeira = max(poeira, corte(bola(a, vec2(-0.34 - k * 0.75, -0.08 + 0.12 * k * sorte(vec2(float(i), 2.0))), 0.04 + 0.12 * k)) * (1.0 - k));
	}
	c = mix(c, PAPEL, poeira * 0.8);
	c = mix(c, PRETO, corte(carro(a)));
	c = mix(c, PRETO, corte(min(carro(b), quadra(b, vec2(-0.02, 0.17), vec2(0.05, 0.02)))));
	c = mix(c, SANGUE * 1.5, corte(quadra(b, vec2(-0.02, 0.175), vec2(0.045, 0.018))) * step(0.5, fract(t * 4.0)));
	return mix(c, vec3(1.0, 0.95, 0.7), corte(bola(b, vec2(0.33, 0.02), 0.035 + 0.02 * step(0.7, fract(t * 6.0)))));
}

float numero(vec2 p, int n) {
	float d = 9.0;
	if (n != 1) {
		d = min(risca(p, vec2(-0.13, 0.26), vec2(0.13, 0.26), 0.045), risca(p, vec2(-0.13, -0.26), vec2(0.13, -0.26), 0.045));
		d = min(d, risca(p, vec2(-0.09, 0.0), vec2(0.13, 0.0), 0.045));
		d = min(d, risca(p, vec2(0.13, 0.26), vec2(0.13, 0.0), 0.045));
		d = min(d, n == 3 ? risca(p, vec2(0.13, 0.0), vec2(0.13, -0.26), 0.045) : risca(p, vec2(-0.13, 0.0), vec2(-0.13, -0.26), 0.045));
	} else {
		d = min(risca(p, vec2(0.02, 0.27), vec2(0.02, -0.27), 0.05), risca(p, vec2(0.02, 0.27), vec2(-0.10, 0.17), 0.04));
	}
	return d;
}

vec3 contagem(vec2 p, float t) {
	float volta = fract(t);
	float a = fract(atan(p.x, p.y) / TAU + 1.0);
	vec3 c = mix(PAPEL, MEIO * 1.1, step(a, volta));
	c = mix(c, PRETO, corte(abs(length(p) - 0.72) - 0.012) + corte(abs(length(p) - 0.60) - 0.012));
	c = mix(c, PRETO, corte(min(abs(p.x), abs(p.y)) - 0.006));
	return mix(c, PRETO, corte(numero(p * 0.85, 3 - int(min(t, 2.99)))));
}

// "FIM" em letras grossas.
vec3 fim(vec2 p, float t) {
	vec3 c = mix(PRETO, SANGUE * 0.8, smoothstep(1.1, 0.0, length(p * vec2(0.7, 1.0))));
	p /= 0.7 + 0.08 * t;
	float d = min(risca(p, vec2(-0.72, 0.32), vec2(-0.72, -0.32), 0.07), min(risca(p, vec2(-0.72, 0.32), vec2(-0.36, 0.32), 0.07), risca(p, vec2(-0.72, 0.02), vec2(-0.44, 0.02), 0.07)));
	d = min(d, risca(p, vec2(-0.08, 0.32), vec2(-0.08, -0.32), 0.07));
	d = min(d, min(risca(p, vec2(0.24, 0.32), vec2(0.24, -0.32), 0.07), risca(p, vec2(0.80, 0.32), vec2(0.80, -0.32), 0.07)));
	d = min(d, min(risca(p, vec2(0.24, 0.32), vec2(0.52, -0.05), 0.06), risca(p, vec2(0.80, 0.32), vec2(0.52, -0.05), 0.06)));
	return mix(c, PAPEL, corte(d));
}

void fragment() {
	vec2 uv = UV;
	float quadro = floor(TIME * 18.0);
	// A pelicula treme, e de vez em quando pula.
	uv += (vec2(sorte(vec2(quadro, 1.0)), sorte(vec2(quadro, 2.0))) - 0.5) * 0.004;
	float pulo = step(0.985, sorte(vec2(floor(TIME * 3.0), 5.0)));
	uv.y = fract(uv.y + pulo * fract(TIME * 3.0) * 0.6);
	vec2 p = (uv - 0.5) * vec2(2.0 * formato, -2.0);
	float t = mod(TIME, 29.0);
	vec3 c;
	if (t < 3.0) {
		c = contagem(p, t);
	} else if (t < 11.0) {
		c = duelo(p, t - 3.0);
	} else if (t < 18.5) {
		c = monstro(p, t - 11.0);
	} else if (t < 25.5) {
		c = fuga(p, t - 18.5);
	} else {
		c = fim(p, t - 25.5);
	}
	float grao = sorte(floor(uv * vec2(320.0, 160.0)) + quadro);
	c *= 0.92 + 0.16 * grao;
	float x = floor(uv.x * 260.0);
	c = mix(c, PAPEL, 0.5 * step(0.994, sorte(vec2(x, floor(TIME * 6.0)))));
	c = mix(c, PRETO, 0.6 * step(0.9992, sorte(floor(uv * vec2(90.0, 45.0)) + quadro)));
	c *= 0.90 + 0.10 * sorte(vec2(quadro, 9.0));
	vec2 b = abs(uv - 0.5) * 2.0;
	c *= 1.0 - 0.45 * pow(max(b.x, b.y), 6.0);
	ALBEDO = c * forca;
}
