class_name UivoVisao
extends AnelSom
## O uivo: uma muralha baixa de linguas de brasa que corre rente ao chao.


func montar() -> void:
	super()
	_mat.shader = load("res://jogo/visao/shaders/uivo.gdshader")


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao + Vector3.UP * 0.04
	_tempo = randf() * 5.0
	_some = SOME
	_mat.set_shader_parameter("forca", 1.0)
	_mat_risco.albedo_color = Color(MalditaVisao.CLARA, 0.9)
	_medir(e)
	casa.baforadas.estourar(10, e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.2, 1.4, 9.0, MalditaVisao.BRASA, MalditaVisao.VINHO, 0.24, 0.4)
