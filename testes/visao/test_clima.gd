extends GdUnitTestSuite
## O que cai do ceu em cada mapa (005, 012).


func test_confete_tem_varias_cores_e_nenhuma_e_o_azul_do_parry() -> void:
	var cores: Array = ClimaVisao.FOLHAS.confete.cores
	assert_int(cores.size()).is_greater_equal(4)
	for c: Color in cores:
		assert_bool(c.b > 0.8 and c.r < 0.3 and c.g < 0.6).is_false()
	var clima := ClimaVisao.new()
	clima.tipo = "confete"
	add_child(clima)
	var p: GPUParticles3D = clima.get_child(0)
	var m: ParticleProcessMaterial = p.process_material
	assert_object(m.color_initial_ramp).is_not_null()
	assert_bool((((p.draw_pass_1 as QuadMesh).material) as StandardMaterial3D).vertex_color_use_as_albedo).is_true()
	clima.free()


func test_as_outras_folhas_continuam_de_uma_cor() -> void:
	for tipo: String in ["petalas", "poeira", "cinzas", "neve"]:
		var clima := ClimaVisao.new()
		clima.tipo = tipo
		add_child(clima)
		assert_object(((clima.get_child(0) as GPUParticles3D).process_material as ParticleProcessMaterial).color_initial_ramp).is_null()
		clima.free()
