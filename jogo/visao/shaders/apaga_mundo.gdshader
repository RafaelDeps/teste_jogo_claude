shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
// Escurece a tela inteira por tras do que for desenhado depois.

uniform vec4 cor : source_color = vec4(0.02, 0.03, 0.08, 0.0);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	ALBEDO = cor.rgb;
	ALPHA = cor.a;
}
