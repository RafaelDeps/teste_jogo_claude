extends GdUnitTestSuite
## A mesma semente da a mesma luta de quando foi gravada, passo a passo (FR-006 da 009).
## Se a mudanca foi de proposito, grave de novo com ferramentas/gravar_partidas.gd.


func test_as_lutas_gravadas_acabam_iguais() -> void:
	var lutadores := {}
	var nomes := Array(DirAccess.get_files_at(PartidasGravadas.PASTA)).filter(func(n: String) -> bool: return n.ends_with(".json"))
	assert_int(nomes.size()).is_greater_equal(8)
	for nome: String in nomes:
		var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PartidasGravadas.PASTA.path_join(nome)))
		var agora := PartidasGravadas.jogar(g.lutadores, g.formato, g.mapa, int(g.semente), int(g.passos))
		var mudou := -1
		for i in maxi(agora.size(), g.resumos.size()):
			if mudou < 0 and (i >= agora.size() or i >= g.resumos.size() or agora[i] != int(g.resumos[i])):
				mudou = i
		assert_int(mudou).override_failure_message("%s mudou a partir do segundo %d" % [nome, mudou]).is_equal(-1)
		for l: String in g.lutadores:
			lutadores[l] = true
	assert_array(Escolha.LUTADORES.filter(func(l: String) -> bool: return not lutadores.has(l))).is_empty()
