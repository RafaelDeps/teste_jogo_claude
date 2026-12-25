extends GdUnitTestSuite
## O aviso de que a pausa valeu (011, historia 1): um brilho curto e quente, so para quem joga, que nunca parece parry.

const QUADRO := 1.0 / 60.0

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["apostador", "apostador"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO


func test_brilha_na_hora_da_pausa_e_apaga_em_um_decimo() -> void:
	for quem in 2:
		var aceso := _abrir(quem)
		if quem == 1:
			assert_int(aceso).override_failure_message("o do adversario nao acende").is_equal(0)
		else:
			assert_int(aceso).is_between(4, 8)
			assert_float(_clarao(0)).is_equal_approx(0.0, 0.01)


func test_a_cor_e_quente_e_nunca_azul() -> void:
	var cor := LutadorVisao.RITMO
	assert_float(cor.r).is_greater(cor.b)
	assert_float(cor.r).is_greater_equal(cor.g)


func test_o_parry_aparece_por_cima() -> void:
	var l := _cena.luta.lutadores[0]
	_cena.bonecos[0].brilhar(0.7, LutadorVisao.RITMO)
	l.mudar(Lutador.Estado.APARANDO)
	l.janela_parry = 9
	_cena.bonecos[0].mostrar(l, l.posicao, false, QUADRO)
	var cor: Color = _cena.bonecos[0].material().get_shader_parameter("cor_clarao")
	assert_float(cor.b).is_greater(cor.r + 0.5)


## Quantos quadros o corpo ficou claro depois do aviso.
func _abrir(quem: int) -> int:
	_cena.luta.avisar(Evento.Tipo.RITMO_ABRIU, quem, Vector3.ZERO)
	var aceso := 0
	for e in _cena.luta.eventos:
		_cena._reagir(e)
	for i in 20:
		_cena.bonecos[quem].mostrar(_cena.luta.lutadores[quem], _cena.luta.lutadores[quem].posicao, false, QUADRO)
		aceso += 1 if _clarao(quem) > 0.1 else 0
	return aceso


func _clarao(quem: int) -> float:
	return _cena.bonecos[quem].material().get_shader_parameter("clarao")
