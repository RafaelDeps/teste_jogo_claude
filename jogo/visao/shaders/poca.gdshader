shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Poca de tinta: mancha com pingos, borda escura e brilho. Dados da instancia: (nasceu, acaba, sorteio, raio).

uniform float agora = 0.0;

varying flat vec4 dados;

void vertex() {
	dados = INSTANCE_CUSTOM;
}

float mancha(vec2 p, float s) {
	float a = atan(p.y, p.x);
	float r = length(p);
	float borda = 0.7 + 0.07 * sin(a * 3.0 + s * 17.0) + 0.06 * sin(a * 5.0 - s * 31.0) + 0.1 * pow(abs(sin(a * 4.0 + s * 9.0)), 6.0);
	float d = r / borda;
	for (int i = 0; i < 5; i++) {
		float b = float(i) * 1.256 + s * 6.0;
		float longe = 0.82 + 0.1 * fract(s * 13.0 + float(i) * 0.37);
		d = min(d, distance(p, vec2(cos(b), sin(b)) * longe) / (0.07 + 0.05 * fract(s * 7.0 + float(i) * 0.61)));
	}
	return d;
}

void fragment() {
	float idade = agora - dados.x;
	float cresce = 1.0 - pow(1.0 - clamp(idade / 0.22, 0.0, 1.0), 3.0);
	float seca = smoothstep(0.0, 0.8, dados.y - agora);
	float t = max(cresce * seca, 0.001);
	vec2 p = (UV * 2.0 - 1.0) / t;
	float d = mancha(p, dados.z);
	if (d > 1.0) {
		discard;
	}
	vec3 c = COLOR.rgb;
	float luz = mancha(p * 1.35 + vec2(0.12, 0.14), dados.z);
	c = d > 0.9 ? c * 0.45 : (luz < 0.55 && mancha(p * 1.5 + vec2(-0.02, 0.0), dados.z) > 0.62 ? mix(c, vec3(1.0), 0.45) : c);
	ALBEDO = c;
	EMISSION = c * 0.18;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	DIFFUSE_LIGHT += (d > 0.3 ? 1.0 : 0.45) * LIGHT_COLOR / PI;
}
