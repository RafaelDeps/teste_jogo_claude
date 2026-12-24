shader_type spatial;
// Fumaca chapada que sobe de uma chamine ou de um bueiro. A placa vira para a camera so em volta da vertical.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 cor : source_color = vec3(0.35, 0.28, 0.42);
uniform vec3 cor2 : source_color = vec3(0.22, 0.16, 0.30);
uniform float forca = 0.55;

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

void fragment() {
	vec2 p = UV * vec2(2.2, 3.2) - vec2(sin(TIME * 0.5) * 0.15, -TIME * 0.7);
	float n = ruido(p) * 0.65 + ruido(p * 2.3 + 3.0) * 0.35;
	float largo = mix(0.13, 0.42, UV.y);
	float forma = smoothstep(largo, largo * 0.3, abs(UV.x - 0.5)) * smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.45, UV.y);
	float a = step(0.32, n * forma);
	ALBEDO = mix(cor2, cor, step(0.45, n * forma));
	ALPHA = a * forca;
}
