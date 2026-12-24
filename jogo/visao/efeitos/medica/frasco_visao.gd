class_name FrascoVisao
extends EfeitoVisao
## O frasco girando no ar. Quando acaba, vira caco e borrifo.

const TAMANHO := 1.7
const VIDRO := Color(0.82, 0.97, 0.92)

var _peca: MeshInstance3D
var _tempo := 0.0


func montar() -> void:
	_peca = Objetos.peca("medica", "frasco")
	_peca.scale = Vector3.ONE * TAMANHO
	add_child(_peca)


func nascer(_e: Efeito, _cor: Color) -> void:
	_tempo = 0.0


func viver(_e: Efeito, onde: Vector3, delta: float) -> void:
	_tempo += delta
	position = onde
	_peca.rotation = Vector3(_tempo * 11.0, _tempo * 3.0, 0.3)
	casa.baforadas.soltar(onde, Vector3.UP * 0.4, MedicaVisao.CLARO, MedicaVisao.REMEDIO, 0.12, 0.03, 0.35, -0.5)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(18, position, Vector3.UP * 0.7, 1.0, 8.0, Color.WHITE, VIDRO, 0.07, 0.6, 14.0)
	casa.baforadas.estourar(16, position, Vector3.UP * 0.4, 1.3, 6.0, MedicaVisao.CLARO, MedicaVisao.REMEDIO, 0.24, 0.4, 3.0)
	return false
