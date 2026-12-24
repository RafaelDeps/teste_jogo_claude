extends GdUnitTestSuite
## Valida os arquivos de equilibrio de verdade, em dados/.


func test_todos_os_arquivos_sao_validos() -> void:
	var problemas: Array[String] = []
	var total := 0
	for pasta: String in ["res://dados", "res://dados/golpes", "res://dados/lutadores"]:
		for arquivo in DirAccess.get_files_at(pasta):
			if not arquivo.ends_with(".tres"):
				continue
			total += 1
			var r := load(pasta + "/" + arquivo)
			assert_object(r).is_not_null()
			for p: String in r.validar():
				problemas.append(arquivo + ": " + p)
	assert_int(total).is_greater_equal(8)
	assert_array(problemas).is_empty()


func test_validacao_acusa_golpe_sem_tempo() -> void:
	var g := DadosGolpe.new()
	g.preparo = 0
	assert_array(Array(g.validar())).is_not_empty()


func test_so_lutador_de_treino_pode_nao_ter_poderes() -> void:
	var l: DadosLutador = load("res://dados/lutadores/boneco.tres").duplicate()
	assert_array(Array(l.validar())).is_empty()
	l.treino = false
	assert_array(Array(l.validar())).is_not_empty()


func test_combo_de_4_leves_encaixa_com_os_tempos_reais() -> void:
	var l: DadosLutador = load("res://dados/lutadores/boneco.tres")
	assert_int(l.leves.size()).is_equal(4)
	for i in 3:
		var atual := l.leves[i]
		var chegada := (atual.ativo - 1) + l.leves[i + 1].preparo + 1
		assert_int(chegada).is_less(atual.atordoamento)


func test_corrente_do_apostador_segue_o_contrato() -> void:
	var c: DadosCorrente = (load("res://dados/lutadores/apostador.tres") as DadosLutador).corrente
	var g: DadosGerais = load("res://dados/geral.tres")
	assert_object(c).is_not_null()
	assert_array(Array(c.validar())).is_empty()
	assert_float(c.passos_lado * c.velocidade_lado).is_greater(g.dash_passos * g.dash_velocidade)


func test_validacao_acusa_corrente_sem_forca() -> void:
	assert_array(Array(DadosCorrente.new().validar())).is_not_empty()
	var l: DadosLutador = load("res://dados/lutadores/apostador.tres").duplicate()
	l.corrente = DadosCorrente.new()
	assert_array(Array(l.validar())).is_not_empty()


func test_dado_do_apostador_segue_o_contrato() -> void:
	var g: DadosGerais = load("res://dados/geral.tres")
	var p: DadosDado = load("res://dados/golpes/dado.tres")
	assert_array(Array(p.validar())).is_empty()
	assert_int(p.cargas).is_equal(3)
	assert_bool(p.leque.aparavel).is_true()
	assert_bool(p.explosao.aparavel or p.buraco.aparavel).is_false()
	# O buraco nunca puxa mais do que se anda, e um dash da beirada dele tira do alcance.
	assert_float(p.buraco.velocidade_tiro).is_less(g.velocidade)
	var dash := g.dash_passos * g.dash_velocidade / 60.0
	assert_float(p.buraco.raio + g.raio_corpo + dash).is_greater(p.buraco.distancia)
	# Da tempo de sair andando do meio da explosao.
	assert_float(p.explosao.preparo * g.velocidade / 60.0).is_greater(p.explosao.raio + g.raio_corpo + 1.0)


func test_validacao_acusa_dado_que_nao_da_para_ler_ou_incompleto() -> void:
	for campo: Array in [["passos_mostrando", 23], ["leque", null], ["explosao", null], ["buraco", null], ["cargas", 0], ["pressa_fator", 1.0], ["cura", 0.0]]:
		var p: DadosDado = load("res://dados/golpes/dado.tres").duplicate()
		p.set(campo[0], campo[1])
		assert_array(Array(p.validar())).override_failure_message("aceitou %s" % [campo]).is_not_empty()
	var q: DadosDado = load("res://dados/golpes/dado.tres").duplicate()
	q.explosao = q.leque
	assert_array(Array(q.validar())).is_not_empty()


func test_validacao_acusa_parry_e_defesa_impossiveis() -> void:
	for caso: Array in [["parry_janela", 0], ["parry_erro", -1], ["defesa_passa_poder", 1.2], ["defesa_passa_comum", -0.1]]:
		var g := AjudaLuta.gerais()
		var antes := g.validar().size()
		g.set(caso[0], caso[1])
		assert_int(g.validar().size()).override_failure_message(caso[0]).is_equal(antes + 1)
