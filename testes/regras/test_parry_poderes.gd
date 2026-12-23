extends GdUnitTestSuite
## specs/002-parry, historia 3.

const A := Comando.Acao


func test_tiro_aparado_volta_e_fere_quem_atirou() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	_aparar(l, A.PODER_1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_not_equal(Lutador.Estado.EXPOSTO)
	assert_int(l.efeitos[0].dono).is_equal(1)
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[0].vida).is_less_equal(1000.0 - l.lutadores[0].dados.poderes[0].dano)


## De longe: de perto quem atirou ainda esta preso na recuperacao.
func test_tiro_devolvido_pode_ser_aparado_de_novo() -> void:
	var l := AjudaLuta.luta_com("elementos", 7.0)
	_aparar(l, A.PODER_1)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	var esperar := func() -> bool: return l.efeitos.is_empty() or l.efeitos[0].posicao.z > 0.5
	AjudaLuta.ate(l, 40, esperar)
	AjudaLuta.ate(l, 8, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA), guarda)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)
	assert_int(l.efeitos[0].dono).is_equal(0)


func test_agua_aparada_expoe_quem_usou() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	_aparar(l, A.PODER_2)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_terra_nao_pode_ser_aparada() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	_aparar(l, A.PODER_3)
	assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_especial_nao_pode_ser_aparado() -> void:
	var l := AjudaLuta.luta_com("elementos", 4.0)
	l.lutadores[0].especial = 100.0
	_aparar(l, A.ESPECIAL)
	assert_float(l.lutadores[1].vida).is_less(1000.0)


## Usa o poder e aperta a defesa 3 passos antes do acerto, medido numa luta igual.
func _aparar(l: Luta, acao: Comando.Acao) -> void:
	var ensaio := Luta.new(l.config, 1)
	ensaio.lutadores[0].especial = l.lutadores[0].especial
	ensaio.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
	var quando := AjudaLuta.ate(ensaio, 80, func() -> bool: return ensaio.lutadores[1].vida < 1000.0)
	assert_int(quando).is_greater(3)
	l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
	AjudaLuta.passar(l, quando - 3)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 3, null, guarda)
