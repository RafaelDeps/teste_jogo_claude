class_name EfeitosPoder
extends Node3D
## Desenha os poderes: o que vive na arena e o que sai do corpo de quem luta. So le a luta.

## Desenho de cada efeito das regras, pelo nome do poder.
const DESENHOS := {
	&"fogo": preload("res://jogo/visao/efeitos/elementos/tiro_fogo.gd"),
	&"terra": preload("res://jogo/visao/efeitos/elementos/pedra_subindo.gd"),
}
const PRONTOS := 2

var baforadas := Baforadas.new()
var bonecos: Array[LutadorVisao] = []
var cores: Array[Color] = []
var _livres := {}
var _ativos := {}
var _saindo: Array[EfeitoVisao] = []
var _kits := { &"elementos": ElementosVisao.new() }
var _tempo := 0.0


func _ready() -> void:
	add_child(baforadas)
	for nome: StringName in DESENHOS:
		_livres[nome] = []
		for i in PRONTOS:
			_livres[nome].append(_fabricar(nome))
	for kit: KitVisao in _kits.values():
		kit.montar(self)


func limpar() -> void:
	for e: Efeito in _ativos.keys():
		_guardar(_ativos[e])
	_ativos.clear()
	for v in _saindo:
		_guardar(v)
	_saindo.clear()


func reagir(e: Evento, luta: Luta) -> void:
	for kit: KitVisao in _kits.values():
		kit.reagir(e, luta)


## Uma vez por quadro. `parte` e a fracao entre o passo anterior e o atual.
func acompanhar(luta: Luta, parte: float, delta: float) -> void:
	_tempo += delta
	baforadas.passar(delta)
	for e in luta.efeitos:
		if not _ativos.has(e) and DESENHOS.has(e.golpe.nome):
			_ativos[e] = _pegar(e.golpe.nome)
			_ativos[e].show()
			_ativos[e].nascer(e, cores[e.dono])
	for e: Efeito in _ativos.keys():
		var v: EfeitoVisao = _ativos[e]
		if e in luta.efeitos:
			v.viver(e, e.posicao - e.velocidade / 60.0 * (1.0 - parte), delta)
		else:
			_ativos.erase(e)
			_saindo.append(v)
	for v: EfeitoVisao in _saindo.duplicate():
		if not v.sair(delta):
			_saindo.erase(v)
			_guardar(v)
	for l in luta.lutadores:
		for kit: KitVisao in _kits.values():
			kit.acompanhar(l, luta, _tempo, delta)


## Verdadeiro `por_segundo` vezes por segundo, em media.
static func as_vezes(por_segundo: float, delta: float) -> bool:
	return randf() < por_segundo * delta


func _pegar(nome: StringName) -> EfeitoVisao:
	return _livres[nome].pop_back() if not _livres[nome].is_empty() else _fabricar(nome)


func _guardar(v: EfeitoVisao) -> void:
	v.hide()
	_livres[v.get_meta("nome")].append(v)


func _fabricar(nome: StringName) -> EfeitoVisao:
	var v: EfeitoVisao = DESENHOS[nome].new()
	v.casa = self
	v.set_meta("nome", nome)
	add_child(v)
	v.montar()
	v.hide()
	return v
