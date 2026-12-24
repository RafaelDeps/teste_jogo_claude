class_name SeringaVisao
extends EfeitoVisao
## A seringa arremessada: voa de ponta, pingando remedio.

const TAMANHO := 1.5

var _peca: MeshInstance3D
var _antes := Vector3.ZERO


func montar() -> void:
	_peca = Objetos.peca("medica", "seringa")
	_peca.scale = Vector3.ONE * TAMANHO
	add_child(_peca)


func nascer(e: Efeito, _cor: Color) -> void:
	_antes = e.posicao


func viver(e: Efeito, onde: Vector3, _delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		var rumo := e.velocidade.normalized()
		basis = Basis.looking_at(rumo, Vector3.UP if absf(rumo.y) < 0.95 else Vector3.RIGHT)
	for k in 2:
		casa.baforadas.soltar(_antes.lerp(onde, k / 2.0), Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.6, MedicaVisao.CLARO, MedicaVisao.REMEDIO, 0.1, 0.015, 0.26)
	_antes = onde


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(12, position, Vector3.UP * 0.2, 1.1, 6.0, MedicaVisao.CLARO, MedicaVisao.REMEDIO, 0.11, 0.3, 4.0)
	return false
