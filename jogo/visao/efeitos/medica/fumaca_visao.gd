class_name FumacaVisao
extends EfeitoVisao
## Fumaca baixa em volta de onde o frasco quebrou. O aro diz ate onde ela pega e quanto ainda dura.

const POR_SEGUNDO := 52.0
const AVISA := 0.045

var _aro := AvisoChao.new()


func aviso() -> AvisoChao:
	return _aro


func montar() -> void:
	add_child(_aro)
	_aro.position = Vector3.UP * AVISA


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_aro.marcar(e.raio, cor)
	for i in 26:
		var a := TAU * i / 26.0
		casa.baforadas.soltar(e.posicao + Vector3.UP * 0.3, Vector3(cos(a), 0.12, sin(a)) * e.raio * 2.4, MedicaVisao.CLARO, MedicaVisao.REMEDIO, 0.42, 0.12, 0.5)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	_aro.encher(1.0 - float(e.idade) / maxf(1.0, e.golpe.efeito_passos))
	if EfeitosPoder.as_vezes(POR_SEGUNDO, delta):
		var a := randf() * TAU
		var r := sqrt(randf()) * e.raio * 0.95
		# Gira devagar em volta do meio; mais alta no centro do que na beira.
		var fora := Vector3(cos(a), 0, sin(a))
		var alto := randf_range(0.1, 0.35 + 0.9 * (1.0 - r / e.raio))
		casa.baforadas.soltar(onde + fora * r + Vector3.UP * alto, Vector3(-fora.z, 0.35, fora.x) * 0.7, MedicaVisao.CLARO.lerp(MedicaVisao.REMEDIO, randf()), MedicaVisao.FUNDO, randf_range(0.2, 0.38), 0.06, randf_range(0.6, 1.0), -0.4)


func sair(_delta: float) -> bool:
	return false
