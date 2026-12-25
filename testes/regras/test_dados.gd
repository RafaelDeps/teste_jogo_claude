extends GdUnitTestSuite
## Valida os arquivos de equilibrio de verdade, em dados/.


func test_todos_os_arquivos_sao_validos() -> void:
	var problemas: Array[String] = []
	var total := 0
	var pastas: Array[String] = ["res://dados", "res://dados/golpes", "res://dados/lutadores"]
	for sub in DirAccess.get_directories_at("res://dados/golpes/combos"):
		pastas.append("res://dados/golpes/combos/" + sub)
	for pasta in pastas:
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


func test_validacao_da_lista_de_combos() -> void:
	var certa := ["L L L L", "L ... L L", "L L P", "L L ... P", "L P", "ar: L L L", "ar: L ... P"]
	assert_array(Array(_lista(certa).validar())).is_empty()
	var sete := _lista(certa)
	sete.combos.pop_back()
	assert_array(Array(sete.validar())).is_not_empty()
	assert_array(Array(_lista(["L L L L", "L L L L", "L L P", "L L ... P", "L P", "ar: L L L", "ar: L ... P"]).validar())).is_not_empty()
	assert_array(Array(_lista(["L L L L", "L P P", "L L P", "P P", "L P", "ar: L L L", "ar: L P"]).validar())).is_not_empty()
	assert_array(Array(_lista(["L ... L L", "L P P", "L L P", "P P", "L P", "ar: L P L", "ar: L P"]).validar())).is_not_empty()


func test_validacao_acusa_o_que_falta_em_cada_lista() -> void:
	var certa := ["L L L L", "L ... L L", "L L P", "L L ... P", "L P", "ar: L L L", "ar: L ... P"]
	for campo: StringName in [&"leve_ritmo", &"aereo_2"]:
		var l := _lista(certa)
		l.set(campo, null)
		assert_array(Array(l.validar())).override_failure_message(campo).is_not_empty()
	var sem_subida := _lista(certa)
	sem_subida.combos[4].papel = DadosCombo.Papel.NENHUM
	assert_array(Array(sem_subida.validar())).is_not_empty()
	var sem_jeito := _lista(certa)
	sem_jeito.jeito = ""
	assert_array(Array(sem_jeito.validar())).is_not_empty()
	var comprido := _lista(certa)
	comprido.combos[0].titulo = "UM NOME COMPRIDO DEMAIS"
	assert_array(Array(comprido.validar())).is_not_empty()


func test_golpe_no_meio_de_outro_comando_nao_pode_arremessar() -> void:
	var l := _lista(["P P", "P P ... P", "L L L", "L P P", "L P", "ar: L L", "ar: P P"])
	assert_array(Array(l.validar())).is_not_empty()
	l.combos[0].golpe.arremesso = Vector2.ZERO
	l.combos[0].golpe.atordoamento = 26
	l.combos[4].golpe.arremesso = Vector2.ZERO
	l.combos[4].golpe.atordoamento = 26
	assert_array(Array(l.validar())).is_empty()


func test_validacao_da_assinatura() -> void:
	assert_array(Array(AjudaLuta.assinatura("x").validar())).is_empty()
	for caso: Array in [[&"preparo", 7], [&"recarga", 60], [&"corpo_a_corpo", false], [&"nome", &""]]:
		var g := AjudaLuta.assinatura("x")
		g.set(caso[0], caso[1])
		assert_array(Array(g.validar())).override_failure_message(str(caso)).is_not_empty()
	var mao := AjudaLuta.assinatura("x")
	mao.lugar = DadosAssinatura.Lugar.NO_CHAO
	mao.distancia = 4.0
	assert_array(Array(mao.validar())).is_not_empty()
	mao.aparavel = false
	assert_array(Array(mao.validar())).is_empty()


## O quinto comando joga para cima e o ultimo derruba, como nas listas de verdade.
func _lista(comandos: Array) -> DadosLutador:
	var l := AjudaLuta.com_combos(comandos)
	l.jeito = "Luta de teste."
	l.combos[4].papel = DadosCombo.Papel.SOBE
	l.combos[-1].papel = DadosCombo.Papel.DESCE
	return l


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
