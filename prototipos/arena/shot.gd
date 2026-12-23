extends SceneTree
## Carrega o GLB do Blender, aplica sombra cartoon + contorno e tira duas fotos.

const TOON := """
shader_type spatial;
uniform vec3 cor : source_color;
void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	float faixa = d > 0.45 ? 1.0 : (d > 0.08 ? 0.55 : 0.12);
	DIFFUSE_LIGHT += faixa * LIGHT_COLOR / PI;
}
void fragment() { ALBEDO = cor; ROUGHNESS = 1.0; SPECULAR = 0.0; }
"""

const OUTLINE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D prof : hint_depth_texture, filter_nearest;
uniform sampler2D nor : hint_normal_roughness_texture, filter_nearest;
uniform sampler2D tela : hint_screen_texture, filter_nearest;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
float dist(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(prof, uv).r, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 p = 1.5 / VIEWPORT_SIZE;
	float c = dist(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 n = texture(nor, SCREEN_UV).xyz * 2.0 - 1.0;
	float e = 0.0;
	vec2 dirs[4] = {vec2(1, 0), vec2(-1, 0), vec2(0, 1), vec2(0, -1)};
	for (int i = 0; i < 4; i++) {
		vec2 uv = SCREEN_UV + dirs[i] * p;
		e = max(e, step(0.06 * c, dist(uv, INV_PROJECTION_MATRIX) - c));
		e = max(e, step(0.35, 1.0 - dot(n, texture(nor, uv).xyz * 2.0 - 1.0)));
	}
	ALBEDO = mix(texture(tela, SCREEN_UV).rgb, vec3(0.03, 0.02, 0.03), e);
}
"""

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var world := Node3D.new()
	root.add_child(world)

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file("res://arena.glb", state)
	if err != OK:
		push_error("GLB falhou: %s" % err)
		quit(1)
		return
	var arena := doc.generate_scene(state)
	world.add_child(arena)

	var toon := Shader.new()
	toon.code = TOON
	var count := 0
	for mi: MeshInstance3D in arena.find_children("*", "MeshInstance3D", true, false):
		count += 1
		for s in mi.mesh.get_surface_count():
			var m := ShaderMaterial.new()
			m.shader = toon
			m.set_shader_parameter("cor", (mi.mesh.surface_get_material(s) as BaseMaterial3D).albedo_color)
			mi.set_surface_override_material(s, m)
	print("GODOT malhas=", count)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.66, 0.66)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.6, 0.65)
	env.ambient_light_energy = 0.4
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 55, 0)
	sun.light_color = Color(1.0, 0.86, 0.66)
	sun.light_energy = 0.85
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	RenderingServer.directional_shadow_atlas_set_size(8192, false)
	sun.directional_shadow_max_distance = 90
	world.add_child(sun)

	var cam := Camera3D.new()
	world.add_child(cam)
	var quad := MeshInstance3D.new()
	quad.mesh = QuadMesh.new()
	quad.extra_cull_margin = 16384
	var om := ShaderMaterial.new()
	om.shader = Shader.new()
	om.shader.code = OUTLINE
	quad.material_override = om
	cam.add_child(quad)
	quad.position.z = -1

	var views := {
		"vista_geral": [Vector3(0, 13, 21), Vector3(0, 1, -2), 65.0],
		"vista_luta": [Vector3(0, 2.6, 9), Vector3(0, 2.0, 0), 70.0],
	}
	for v: String in views:
		cam.fov = views[v][2]
		cam.look_at_from_position(views[v][0], views[v][1])
		for i in 8:
			await process_frame
		root.get_texture().get_image().save_png("res://%s.png" % v)
	quit()
