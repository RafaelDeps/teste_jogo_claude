class_name Abertura
extends Node3D
## Apresentacao dos dois antes da primeira luta: um de cada vez, com camera e letreiro proprios.
## So imagem: a simulacao espera.

signal acabou

const CADA := 1.75
const DURACAO := CADA * 2.0
## Com mais gente cada um aparece por menos tempo.
const CADA_DE_MUITOS := 1.3

var ativa := false
var tempo := 0.0
var cena: LutaVisao
var _camera := Camera3D.new()


func _ready() -> void:
	_camera.fov = 42.0
	add_child(_camera)


func comecar() -> void:
	ativa = true
	tempo = 0.0
	cena.painel.hide()
	_camera.make_current()
	_encenar()


func pular() -> void:
	if not ativa:
		return
	ativa = false
	for b in cena.bonecos:
		b.encenar(&"", 0.0)
		b.show()
	cena.letreiros.apresentar("", "", Color.WHITE, 0)
	cena.painel.show()
	cena.camera.make_current()
	acabou.emit()


func passar(delta: float) -> void:
	tempo += delta
	if tempo >= _cada() * cena.bonecos.size():
		pular()
	else:
		_encenar()


## Onde o boneco `i` aparece agora.
func lugar(i: int) -> Vector3:
	return cena.luta.lutadores[i].posicao + Vector3.UP * Cenas.altura(cena.bonecos[i].kit, Cenas.ENTRADA, _tempo_de(i))


func _tempo_de(i: int) -> float:
	return tempo - i * _cada()


func _cada() -> float:
	return CADA if cena.bonecos.size() == 2 else CADA_DE_MUITOS


func _encenar() -> void:
	var vez := mini(cena.bonecos.size() - 1, int(tempo / _cada()))
	for i in cena.bonecos.size():
		var t := _tempo_de(i)
		cena.bonecos[i].encenar(Cenas.ENTRADA, t)
		cena.som.entrar(cena.bonecos[i])
		cena.bonecos[i].visible = Cenas.aparece(cena.bonecos[i].kit, Cenas.ENTRADA, t)
	var l := cena.luta.lutadores[vez]
	var t := _tempo_de(vez)
	cena.letreiros.apresentar(l.dados.nome.to_upper(), Cenas.FRASES.get(cena.bonecos[vez].kit, ""), cena.painel.cores[vez], vez % 2)
	# De frente e de baixo, chegando devagar.
	var lado := l.direcao.cross(Vector3.UP) * (0.9 if vez % 2 == 0 else -0.9)
	var de := l.posicao + l.direcao * (3.9 - 0.45 * t) + lado * (1.0 - 0.35 * t) + Vector3.UP * 0.55
	_camera.look_at_from_position(de, l.posicao + Vector3.UP * 1.15)
