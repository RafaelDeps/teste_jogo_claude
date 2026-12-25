extends GdUnitTestSuite
## A lista de comandos de um lutador e a arvore que sai dela. Ver contracts/commands.md da 011.

const A := Comando.Acao


func test_le_o_comando_escrito() -> void:
	assert_array(DadosCombo.ler("L L ... P")).is_equal([[A.LEVE, false], [A.LEVE, false], [A.PESADO, true]])
	assert_array(DadosCombo.ler("ar: P ... L")).is_equal([[A.PESADO, false], [A.LEVE, true]])
	assert_bool(DadosCombo.no_ar("ar: L L")).is_true()
	assert_bool(DadosCombo.no_ar("L L")).is_false()


func test_recusa_comando_mal_escrito(texto: String, test_parameters := [[""], ["L"], ["... L L"], ["L L ..."], ["L ... ... L"], ["L X"], ["LL"], ["ar:"], ["L L L L L L L"]]) -> void:
	assert_array(DadosCombo.ler(texto)).is_empty()


func test_cada_toque_leva_a_um_no_com_golpe() -> void:
	var arvore := AjudaLuta.com_combos(["L L L", "L L ... P", "L ... L", "P ... P", "ar: L L", "ar: L ... P"]).arvore()
	var tres := _andar(arvore, "L L L")
	assert_bool(arvore.nos[tres].fim).is_true()
	assert_str(arvore.nos[tres].golpe.nome).is_equal("teste_0")
	assert_str(arvore.nos[_andar(arvore, "L L ... P")].golpe.nome).is_equal("teste_1")
	assert_str(arvore.nos[_andar(arvore, "ar: L ... P")].golpe.nome).is_equal("teste_5")
	assert_int(_andar(arvore, "L P")).is_equal(-1)
	assert_int(_andar(arvore, "L L P")).is_equal(-1)
	for no in arvore.nos.slice(2):
		assert_object(no.golpe).is_not_null()


func test_sabe_onde_existe_pausa() -> void:
	var arvore := AjudaLuta.com_combos(["L L L", "L L ... P", "ar: L L"]).arvore()
	assert_bool(arvore.nos[_andar(arvore, "L")].tem_pausa).is_false()
	assert_bool(arvore.nos[_andar(arvore, "L L")].tem_pausa).is_true()
	assert_bool(arvore.nos[_andar(arvore, "L L L")].tem_pausa).is_false()


func test_golpe_comum_de_cada_lugar() -> void:
	var d := AjudaLuta.com_combos(["L L L", "L ... L L", "L P L", "P ... P", "ar: L L L", "ar: P L"])
	var a := d.arvore()
	assert_object(a.nos[_andar(a, "L")].golpe).is_same(d.leves[0])
	assert_object(a.nos[_andar(a, "L L")].golpe).is_same(d.leves[1])
	assert_object(a.nos[_andar(a, "L ... L")].golpe).is_same(d.leve_ritmo)
	assert_object(a.nos[_andar(a, "L P")].golpe).is_same(d.pesado_meio)
	assert_object(a.nos[_andar(a, "P")].golpe).is_same(d.pesado_abre)
	assert_object(a.nos[_andar(a, "ar: L")].golpe).is_same(d.aereo)
	assert_object(a.nos[_andar(a, "ar: L L")].golpe).is_same(d.aereo_2)
	assert_object(a.nos[_andar(a, "ar: P")].golpe).is_same(d.pesado_meio)


func test_pesado_que_nao_abre_combo_e_o_de_hoje() -> void:
	var d := AjudaLuta.com_combos(["L L L", "ar: L L"])
	assert_object(d.arvore().nos[_andar(d.arvore(), "P")].golpe).is_same(d.pesado)
	assert_object(d.arvore().nos[_andar(d.arvore(), "ar: P")].golpe).is_same(d.pesado)


func test_comando_que_comeca_outro() -> void:
	var a := AjudaLuta.com_combos(["P P", "P P ... P", "L L"]).arvore()
	var meio := a.nos[_andar(a, "P P")]
	assert_bool(meio.fim).is_true()
	assert_bool(meio.tem_pausa).is_true()
	assert_str(a.nos[_andar(a, "P P ... P")].golpe.nome).is_equal("teste_1")


func test_sem_lista_e_a_sequencia_de_hoje() -> void:
	var d := AjudaLuta.lutador()
	var a := d.arvore()
	for i in 4:
		assert_object(a.nos[_andar(a, " ".join(["L", "L", "L", "L"].slice(0, i + 1)))].golpe).is_same(d.leves[i])
	assert_int(_andar(a, "L L L L L")).is_equal(-1)
	assert_object(a.nos[_andar(a, "P")].golpe).is_same(d.pesado)
	assert_object(a.nos[_andar(a, "ar: L")].golpe).is_same(d.aereo)
	assert_int(_andar(a, "ar: L L")).is_equal(-1)
	assert_object(d.arvore()).is_same(a)


func _andar(a: ArvoreCombos, texto: String) -> int:
	var no := ArvoreCombos.AR if DadosCombo.no_ar(texto) else ArvoreCombos.CHAO
	var partes := texto.trim_prefix("ar: ").split(" ")
	var pausa := false
	for p in partes:
		if p == "...":
			pausa = true
			continue
		no = a.depois(no, A.LEVE if p == "L" else A.PESADO, pausa)
		pausa = false
		if no < 0:
			return -1
	return no
