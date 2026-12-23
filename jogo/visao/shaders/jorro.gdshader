shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Jato que serpenteia de um ponto a outro. A malha e um cilindro de 0 a 1 em Z.

uniform vec3 de = vec3(0.0);
uniform vec3 ate = vec3(0.0, 0.0, -1.0);
uniform float grossura = 0.2;
uniform float onda = 0.35;
uniform vec3 claro : source_color = vec3(0.72, 0.93, 1.0);
uniform vec3 cor : source_color = vec3(0.16, 0.5, 0.9);
uniform vec3 escuro : source_color = vec3(0.07, 0.2, 0.5);

varying float ao_longo;
varying float volta;
varying float de_frente;

void vertex() {
	float t = VERTEX.z;
	ao_longo = t * distance(de, ate);
	volta = atan(VERTEX.y, VERTEX.x);
	vec3 eixo = normalize(ate - de + vec3(0.0001));
	vec3 lado = normalize(cross(eixo, vec3(0.0, 1.0, 0.0)));
	vec3 cima = cross(lado, eixo);
	float solto = sin(t * PI) * min(1.0, distance(de, ate) / 4.0);
	vec3 centro = mix(de, ate, t) + (lado * sin(ao_longo * 1.7 - TIME * 26.0) + cima * cos(ao_longo * 1.3 - TIME * 21.0)) * onda * solto;
	float r = grossura * (0.7 + 0.3 * solto + 0.22 * sin(ao_longo * 5.0 - TIME * 34.0)) * (1.0 + 0.9 * smoothstep(0.86, 0.97, t));
	r *= step(0.001, t) * step(t, 0.999);
	VERTEX = centro + (lado * VERTEX.x + cima * VERTEX.y) * r;
	NORMAL = normalize(lado * NORMAL.x + cima * NORMAL.y);
	// Mede a borda so em volta do jato: visto de tras, ao longo dele, tudo pareceria borda.
	vec3 olho = CAMERA_POSITION_WORLD - centro;
	de_frente = dot(NORMAL, normalize(olho - eixo * dot(olho, eixo) + vec3(0.0001)));
}

void fragment() {
	float faixa = sin(ao_longo * 4.0 - TIME * 40.0 + sin(volta * 2.0) * 1.2);
	vec3 c = faixa > 0.55 ? claro : cor;
	ALBEDO = (de_frente < 0.35 ? escuro : c) * 1.1;
}
