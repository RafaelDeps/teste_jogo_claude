extends GdUnitTestSuite
## Troca de armas da mecanica (001, T128): o que esta na mao sai das costas e volta para la.

const A := Comando.Acao
const ARMAS: Array[String] = ["escopeta", "marreta", "torreta"]

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["arsenal", "elementos"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, 4)
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -4)
	_passar(6)


func test_parada_ela_carrega_as_tres_nas_costas() -> void:
	for arma in ARMAS:
		assert_float(_nas_costas(arma)).override_failure_message(arma).is_equal_approx(1.0, 0.01)
	assert_str(_armas().na_mao(0)).is_empty()


func test_a_arma_do_golpe_sai_das_costas_e_as_outras_ficam(acao: Comando.Acao, arma: String, test_parameters := [[A.PODER_1, "escopeta"], [A.PODER_2, "marreta"]]) -> void:
	_cena.passo(AjudaLuta.pedir(acao), AjudaLuta.pedir())
	_passar(8)
	assert_str(_armas().na_mao(0)).is_equal(arma)
	for outra in ARMAS:
		assert_float(_nas_costas(outra)).override_failure_message(outra).is_equal_approx(0.0 if outra == arma else 1.0, 0.02)
	_passar(150)
	assert_str(_armas().na_mao(0)).is_empty()
	assert_float(_nas_costas(arma)).is_equal_approx(1.0, 0.01)


func test_a_torreta_so_volta_para_as_costas_quando_a_do_chao_acaba() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(90)
	assert_bool(_tem_torreta()).is_true()
	assert_float(_nas_costas("torreta")).is_equal_approx(0.0, 0.02)
	var voltas := 0
	while _tem_torreta() and voltas < 80:
		_passar(10)
		voltas += 1
	_passar(40)
	assert_float(_nas_costas("torreta")).is_equal_approx(1.0, 0.01)


func test_a_arma_da_mao_e_a_mesma_das_costas_so_que_maior() -> void:
	for nome: String in ["escopeta", "marreta", "torreta_base", "torreta_cabeca"]:
		var malha := ArsenalVisao.malha(nome)
		assert_object(malha).override_failure_message(nome).is_not_null()
		assert_int(malha.get_faces().size() / 3).is_between(100, 5000)
	assert_object(ArsenalVisao.novo_material().get_shader_parameter("cor")).is_same(load("res://arte/texturas/lutadores/arsenal_cor.png"))
	# O cano e o cabo apontam para onde o punho aponta: -Y.
	for nome: String in ["escopeta", "marreta"]:
		var caixa := ArsenalVisao.malha(nome).get_aabb()
		assert_float(-caixa.position.y).is_between(0.7, 1.4)
		assert_float(caixa.end.y).is_between(0.1, 0.6)
	assert_float(ArsenalVisao.malha("torreta_base").get_aabb().position.y).is_equal_approx(0.0, 0.03)


func test_quem_rouba_o_especial_nao_mexe_nas_proprias_costas() -> void:
	# O adversario nao tem armas guardadas: pedir uma arma dele nao quebra nada.
	_cena.bonecos[1].corpo.guardar("escopeta", 0.0)
	_passar(2)
	assert_float(_cena.bonecos[1].corpo.guardada("escopeta")).is_equal(0.0)


func _armas() -> ArsenalVisao:
	return _cena.poderes._kits[&"arsenal"]


func _nas_costas(arma: String) -> float:
	return _cena.bonecos[0].corpo.guardada(arma)


func _tem_torreta() -> bool:
	return _cena.luta.efeitos.any(func(e: Efeito) -> bool: return e.golpe.nome == &"torreta")


func _passar(passos: int) -> void:
	for i in passos:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
