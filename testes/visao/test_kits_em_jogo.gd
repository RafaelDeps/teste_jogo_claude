extends GdUnitTestSuite
## So trabalham os efeitos de quem esta na luta, mais os sinais que servem a todos.


func test_so_os_kits_de_quem_luta_ficam_acordados() -> void:
	LutaVisao.escolhidos = ["ronin", "apostador"]
	LutaVisao.formato = Formatos.DUELO
	LutaVisao.mapa = ""
	var cena: LutaVisao = auto_free(load("res://jogo/telas/luta.tscn").instantiate())
	cena.manual = true
	add_child(cena)
	assert_array(cena.poderes.acordados()).contains_exactly_in_any_order([&"ronin", &"apostador", &"condicoes"])
	LutaVisao.escolhidos = ["tinta", "tinta"]
	cena.comecar(2)
	assert_array(cena.poderes.acordados()).contains_exactly_in_any_order([&"tinta", &"condicoes"])
