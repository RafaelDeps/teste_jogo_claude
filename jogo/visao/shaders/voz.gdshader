shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Anel de voz: uma coroa de dentes tortos, sangue por dentro e osso na ponta. UV.x da a volta, UV.y vai de dentro para fora.

uniform vec3 osso : source_color = vec3(1.0, 0.93, 0.8);
uniform vec3 sangue : source_color = vec3(0.86, 0.05, 0.1);
uniform vec3 fundo : source_color = vec3(0.26, 0.0, 0.05);
uniform float forca = 1.0;
uniform float momento = 0.0;

void fragment() {
	float a = UV.x * TAU;
	float grito = abs(sin(a * 7.0 + momento * 11.0)) * 0.55 + abs(sin(a * 16.0 - momento * 17.0)) * 0.45;
	float fora = 0.46 + 0.5 * grito * grito;
	float dentro = 0.2 + 0.14 * sin(a * 5.0 - momento * 7.0);
	float y = UV.y;
	float cheio = step(dentro, y) * step(y, fora);
	float alfa = cheio * forca * smoothstep(1.6, 4.0, -VERTEX.z);
	if (alfa < 0.02) {
		discard;
	}
	float parte = (y - dentro) / max(0.05, fora - dentro);
	vec3 c = mix(fundo, sangue, smoothstep(0.1, 0.6, parte));
	c = mix(c, osso, step(fora - 0.075, y));
	ALBEDO = c * 1.2;
	ALPHA = alfa;
}
