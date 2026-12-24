class_name SucataVisao
extends EfeitoVisao
## Uma peca de sucata: voa girando, cai batendo no chao, espera, e volta pelo ar quando o ima chama.

const PORTA := "porta"
const CHAPA := "chapa"
const TAMANHO := { PORTA: 1.15, CHAPA: 1.35 }
const GIRA := 13.0
const DEITA := 0.32
## Altura da peca deitada, e onde ela fica no corpo de quem a joga.
const RENTE := 0.09
const NASCE_ALTO := 0.9
const DE_PORTA := 1.6

var _pecas := {}
var _qual := PORTA
var _tempo := 0.0
var _fase := -1
var _aro := AvisoChao.new()
var _giro := 0.0
var _de := Vector3.ZERO


func qual() -> String:
	return _qual


func peca() -> MeshInstance3D:
	return _pecas[_qual]


func montar() -> void:
	for nome: String in [PORTA, CHAPA]:
		_pecas[nome] = Objetos.peca("sucateiro", nome)
		_pecas[nome].scale = Vector3.ONE * TAMANHO[nome]
		add_child(_pecas[nome])
	add_child(_aro)


func nascer(e: Efeito, cor: Color) -> void:
	_fase = -1
	_qual = PORTA
	_giro = randf() * TAU
	if e.fase == KitSucateiro.Sucata.NO_CHAO and not _era_porta(e):
		_qual = CHAPA
	for nome: String in _pecas:
		_pecas[nome].visible = nome == _qual
	_aro.marcar(0.6, cor)
	_aro.hide()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	if e.fase != _fase:
		_fase = e.fase
		_tempo = 0.0
		_de = peca().rotation
	_tempo += delta
	position = onde
	_aro.visible = _fase == KitSucateiro.Sucata.NO_CHAO
	match _fase:
		KitSucateiro.Sucata.NO_CHAO:
			_deitar(e)
		KitSucateiro.Sucata.VOANDO:
			_rodar(e)
			casa.baforadas.soltar(onde, Vector3(randf() - 0.5, randf(), randf() - 0.5), SucateiroVisao.FAISCA, SucateiroVisao.BRASA, 0.07, 0.01, 0.25, 5.0)
		KitSucateiro.Sucata.VOLTANDO:
			_rodar(e)
			casa.baforadas.soltar(onde, -e.velocidade * 0.1, SucateiroVisao.FAISCA, SucateiroVisao.LARANJA, 0.13, 0.02, 0.22)


func sair(_delta: float) -> bool:
	if _fase != KitSucateiro.Sucata.NO_CHAO:
		casa.baforadas.estourar(10, position, Vector3.UP * 0.5, 1.1, 6.0, SucateiroVisao.FAISCA, SucateiroVisao.BRASA, 0.08, 0.35, 9.0)
	return false


## De pe, girando como um disco na direcao do voo.
func _rodar(e: Efeito) -> void:
	var rumo := Alvo.plano(e.velocidade)
	peca().position = Vector3.ZERO
	peca().rotation = Vector3(PI / 2 + 0.25 * sin(_tempo * 9.0), (atan2(-rumo.x, -rumo.z) if rumo.length() > 0.1 else 0.0) + _tempo * GIRA, 0.0)


## Bate, quica uma vez e fica de face para cima. O aro no chao diz de quem ela e e quanto ainda dura.
func _deitar(e: Efeito) -> void:
	var k := clampf(_tempo / DEITA, 0.0, 1.0)
	var quica := absf(cos(k * PI * 1.5)) * (1.0 - k)
	peca().position = Vector3.UP * (RENTE + NASCE_ALTO * 0.6 * quica)
	peca().rotation = Vector3(PI / 2 + 0.5 * quica, _giro, 0.35 * quica)
	_aro.position.y = 0.04
	_aro.encher(float(e.passos_restantes) / KitSucateiro.DURA)
	if _tempo <= 0.02:
		casa.baforadas.estourar(8, position + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.3, 4.0, SucateiroVisao.PO, SucateiroVisao.PO_FUNDO, 0.22, 0.4)


## A peca que acabou de cair e a porta que vinha voando para ca?
func _era_porta(e: Efeito) -> bool:
	for outro: Efeito in casa._ativos:
		var v := casa._ativos[outro] as SucataVisao
		if v and v != self and outro.dono == e.dono and v._qual == PORTA and v._fase != KitSucateiro.Sucata.NO_CHAO \
				and Alvo.plano(outro.posicao - e.posicao).length() < DE_PORTA:
			return true
	return false
