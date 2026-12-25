shader_type spatial;
render_mode unshaded, shadows_disabled;
// Gente da plateia feita de sombra: corpo escuro, contorno aceso e os pes que se desfazem. A cor da copia traz o pulo de cada um.

uniform vec3 osso : source_color = vec3(1.0, 0.9, 0.76);
uniform vec3 sangue : source_color = vec3(0.8, 0.04, 0.1);
uniform vec3 fundo : source_color = vec3(0.17, 0.02, 0.07);
uniform float forca = 1.0;
uniform float momento = 0.0;

varying float alto;
varying float sorte;

void vertex() {
	sorte = INSTANCE_CUSTOM.x;
	alto = VERTEX.y;
	float passo = momento * 15.0 + sorte * TAU;
	VERTEX.y += abs(sin(passo)) * 0.13;
	VERTEX.x += sin(passo) * 0.06 * alto;
}

void fragment() {
	float borda = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec3 c = mix(fundo, sangue, smoothstep(0.12, 0.5, borda));
	c = mix(c, osso, smoothstep(0.62, 0.74, borda));
	// Pontos que abrem buracos: some sem precisar de transparencia.
	float ponto = fract(sin(dot(floor(FRAGCOORD.xy / 3.0), vec2(12.9898, 78.233))) * 43758.5);
	float fica = forca * smoothstep(-0.05, 0.45, alto) * smoothstep(0.8, 2.6, -VERTEX.z);
	if (ponto > fica) {
		discard;
	}
	ALBEDO = c * 1.15;
}
