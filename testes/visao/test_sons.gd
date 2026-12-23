extends GdUnitTestSuite
## Os sons finais (T106): cheios, sem estalo, e os golpes comuns nunca iguais duas vezes seguidas.


## Le o arquivo original: o importado vem comprimido.
func _amostras(som: AudioStreamWAV) -> PackedFloat32Array:
	var bytes := AudioStreamWAV.load_from_file(som.resource_path).data
	var tudo := PackedFloat32Array()
	tudo.resize(bytes.size() / 2)
	for i in tudo.size():
		tudo[i] = bytes.decode_s16(i * 2) / 32768.0
	return tudo


func test_nenhum_som_mudo_estourado_ou_com_estalo_nas_pontas() -> void:
	var som: SomLuta = auto_free(SomLuta.new())
	add_child(som)
	for nome: String in SomLuta.NOMES:
		for versao: AudioStreamWAV in som.versoes(nome):
			var a := _amostras(versao)
			var pico := 0.0
			for x in a:
				pico = maxf(pico, absf(x))
			assert_float(pico).override_failure_message("%s com pico %.2f" % [nome, pico]).is_between(0.3, 0.97)
			assert_float(absf(a[0]) + absf(a[-1])).override_failure_message("%s estala na ponta" % nome).is_less(0.03)


func test_golpes_comuns_tem_variacoes_diferentes() -> void:
	var som: SomLuta = auto_free(SomLuta.new())
	add_child(som)
	for nome: String in ["impacto_leve", "impacto_pesado", "vento", "defesa", "tirinho", "spray"]:
		var versoes := som.versoes(nome)
		assert_int(versoes.size()).is_greater_equal(3)
		assert_bool(versoes[0].data == versoes[1].data).is_false()


func test_a_mesma_variacao_nunca_toca_duas_vezes_seguidas() -> void:
	var som: SomLuta = auto_free(SomLuta.new())
	add_child(som)
	var antes := som.sortear("impacto_leve")
	for i in 60:
		var agora := som.sortear("impacto_leve")
		assert_object(agora).is_not_same(antes)
		antes = agora
	assert_object(som.sortear("gongo")).is_not_null()
