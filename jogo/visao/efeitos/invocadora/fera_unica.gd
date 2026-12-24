extends EfeitoVisao
## A fera do especial: cruza o lugar galopando, com neve e raio atras.

const SOME := 0.22

var _bicho := Bicho.new("unica")
var _idade := 0.0
var _saindo := 0.0


func montar() -> void:
	add_child(_bicho)


func nascer(e: Efeito, _cor: Color) -> void:
	_idade = 0.0
	_saindo = 0.0
	position = e.posicao
	rotation.y = atan2(-e.direcao.x, -e.direcao.z)
	_bicho.pedir({ "inclina": 0.05, "queixo": 0.7, "cabeca": 0.05, "rabo": 0.2 })
	casa.baforadas.estourar(16, e.posicao + Vector3.UP * 0.6, Vector3.UP * 0.3 - e.direcao * 0.4, 1.0, 9.0, Color.WHITE, Color(0.6, 0.85, 1.0), 0.36, 0.4)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	_idade += delta
	position = onde
	_bicho.scale = Vector3.ONE * minf(1.0, 0.35 + _idade / 0.1)
	_bicho.andar(e.velocidade.length() * 0.55, delta)
	_rastro(e.direcao)


func sair(delta: float) -> bool:
	if _saindo == 0.0:
		casa.baforadas.estourar(18, _bicho.peito(), -_bicho.global_basis.z * 0.8 + Vector3.UP * 0.3, 0.9, 12.0, Color(1.0, 0.98, 0.75), Color(0.55, 0.8, 1.0), 0.42, 0.45)
	_saindo += delta
	_bicho.scale = Vector3.ONE * maxf(0.02, 1.0 - _saindo / SOME)
	return _saindo < SOME


func _rastro(rumo: Vector3) -> void:
	var b := casa.baforadas
	var lado := rumo.cross(Vector3.UP)
	for i in 3:
		var onde := position - rumo * randf_range(0.2, 2.2) + lado * randf_range(-0.8, 0.8)
		b.soltar(onde + Vector3.UP * 0.15, Vector3.UP * 1.6 - rumo * 2.0, Color.WHITE, Color(0.65, 0.88, 1.0), 0.5, 0.1, 0.5)
		b.soltar(onde + Vector3.UP * randf_range(0.6, 2.4), lado * randf_range(-3, 3), Color(1.0, 0.98, 0.75), Color(1.0, 0.8, 0.15), 0.2, 0.03, 0.25)
