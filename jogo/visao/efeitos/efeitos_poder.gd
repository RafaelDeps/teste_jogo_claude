class_name EfeitosPoder
extends Node3D
## Desenha os poderes: o que vive na arena e o que sai do corpo de quem luta. So le a luta.

## Desenho de cada efeito das regras, pelo nome do poder.
const DESENHOS := {
	&"fogo": preload("res://jogo/visao/efeitos/elementos/tiro_fogo.gd"),
	&"terra": preload("res://jogo/visao/efeitos/elementos/pedra_subindo.gd"),
	&"rajada": preload("res://jogo/visao/efeitos/tinta/tiro_tinta.gd"),
	&"lata": preload("res://jogo/visao/efeitos/tinta/lata.gd"),
	&"torreta": preload("res://jogo/visao/efeitos/arsenal/torreta.gd"),
	&"tiro_torreta": preload("res://jogo/visao/efeitos/arsenal/bala.gd"),
	&"cartas": preload("res://jogo/visao/efeitos/apostador/carta.gd"),
	&"corte": preload("res://jogo/visao/efeitos/apostador/corte.gd"),
	&"dado": preload("res://jogo/visao/efeitos/apostador/dado.gd"),
	&"leque_dado": preload("res://jogo/visao/efeitos/apostador/carta.gd"),
	&"explosao_sombra": preload("res://jogo/visao/efeitos/apostador/explosao_sombra.gd"),
	&"buraco_negro": preload("res://jogo/visao/efeitos/apostador/buraco_negro.gd"),
	&"lanca_osso": preload("res://jogo/visao/efeitos/invocadora/lanca_visao.gd"),
	&"lobo": preload("res://jogo/visao/efeitos/invocadora/fera_visao.gd"),
	&"urso": preload("res://jogo/visao/efeitos/invocadora/fera_visao.gd"),
	&"fera_unica": preload("res://jogo/visao/efeitos/invocadora/fera_unica.gd"),
	&"grave": preload("res://jogo/visao/efeitos/dj/anel_som.gd"),
	&"batida_caixa": preload("res://jogo/visao/efeitos/dj/anel_som.gd"),
	&"drop": preload("res://jogo/visao/efeitos/dj/anel_som.gd"),
	&"scratch": preload("res://jogo/visao/efeitos/dj/eco_visao.gd"),
	&"crescente": preload("res://jogo/visao/efeitos/ronin/crescente_visao.gd"),
	&"caixa_som": preload("res://jogo/visao/efeitos/dj/caixa_visao.gd"),
	&"encomenda": preload("res://jogo/visao/efeitos/entregadora/encomenda_visao.gd"),
	&"atalho": preload("res://jogo/visao/efeitos/entregadora/atalho_visao.gd"),
	&"seringa": preload("res://jogo/visao/efeitos/medica/seringa_visao.gd"),
	&"frasco": preload("res://jogo/visao/efeitos/medica/frasco_visao.gd"),
	&"fumaca": preload("res://jogo/visao/efeitos/medica/fumaca_visao.gd"),
	&"porta": preload("res://jogo/visao/efeitos/sucateiro/sucata_visao.gd"),
	&"prensa": preload("res://jogo/visao/efeitos/sucateiro/prensa_visao.gd"),
	&"roda": preload("res://jogo/visao/efeitos/capoeirista/roda_visao.gd"),
	&"rasgo": preload("res://jogo/visao/efeitos/maldita/rasgo_visao.gd"),
	&"uivo": preload("res://jogo/visao/efeitos/maldita/uivo_visao.gd"),
	&"fome": preload("res://jogo/visao/efeitos/maldita/boca_visao.gd"),
	&"globo": preload("res://jogo/visao/efeitos/motoqueira/globo_visao.gd"),
	&"pedestal": preload("res://jogo/visao/efeitos/vocalista/pedestal_visao.gd"),
	&"muro": preload("res://jogo/visao/efeitos/vocalista/muro_visao.gd"),
}
## Quem desenha os golpes de combo de cada lutador. Sombra e Arsenal tem os seus dentro do proprio kit.
const COMBOS := {
	&"ronin": preload("res://jogo/visao/efeitos/ronin/ronin_combo.gd"),
	&"campea": preload("res://jogo/visao/efeitos/campea/campea_combo.gd"),
	&"sucateiro": preload("res://jogo/visao/efeitos/sucateiro/sucateiro_combo.gd"),
	&"elementos": preload("res://jogo/visao/efeitos/elementos/elementos_combo.gd"),
	&"tinta": preload("res://jogo/visao/efeitos/tinta/tinta_combo.gd"),
	&"invocadora": preload("res://jogo/visao/efeitos/invocadora/invocadora_combo.gd"),
	&"dj": preload("res://jogo/visao/efeitos/dj/dj_combo.gd"),
	&"entregadora": preload("res://jogo/visao/efeitos/entregadora/entregadora_combo.gd"),
	&"medica": preload("res://jogo/visao/efeitos/medica/medica_combo.gd"),
	&"capoeirista": preload("res://jogo/visao/efeitos/capoeirista/capoeirista_combo.gd"),
	&"maldita": preload("res://jogo/visao/efeitos/maldita/maldita_combo.gd"),
	&"motoqueira": preload("res://jogo/visao/efeitos/motoqueira/motoqueira_combo.gd"),
	&"vocalista": preload("res://jogo/visao/efeitos/vocalista/vocalista_combo.gd"),
}
## Quantos de cada ja nascem prontos, para nada travar no meio da luta.
const PRONTOS := 2
## Dos dados, o bastante para seis deles darem o mesmo resultado.
const PRONTOS_DE := { &"rajada": 12, &"tiro_torreta": 12, &"cartas": 12, &"dado": 9, &"leque_dado": 72, &"explosao_sombra": 6, &"buraco_negro": 6,
		&"lobo": 1, &"urso": 1, &"fera_unica": 1, &"drop": 3, &"porta": 6 }
## Microssegundos por quadro para encher o estoque.
const FABRICA_POR_QUADRO := 1500

var baforadas := Baforadas.new()
var condicoes := CondicoesVisao.new()
var tinta := TintaNoChao.new()
var bonecos: Array[LutadorVisao] = []:
	set(quem):
		bonecos = quem
		_acordar()
var cores: Array[Color] = []
var _livres := {}
## O que ainda falta para o estoque.
var _a_fazer: Array[StringName] = []
var _ativos := {}
var _saindo: Array[EfeitoVisao] = []
var _kits := { &"elementos": ElementosVisao.new(), &"tinta": TintaVisao.new(), &"arsenal": ArsenalVisao.new(), &"apostador": ApostadorVisao.new(),
		&"invocadora": InvocadoraVisao.new(), &"dj": DjVisao.new(), &"ronin": RoninVisao.new(), &"campea": CampeaVisao.new(),
		&"entregadora": EntregadoraVisao.new(), &"medica": MedicaVisao.new(), &"sucateiro": SucateiroVisao.new(), &"capoeirista": CapoeiristaVisao.new(),
		&"maldita": MalditaVisao.new(), &"motoqueira": MotoqueiraVisao.new(), &"vocalista": VocalistaVisao.new(), &"condicoes": condicoes }
## So os de quem esta na luta: o poder roubado tambem vem de alguem dela.
var _acordados: Array[KitVisao] = []
## Um por lutador da luta que tenha desenho de combo.
var _desenhos: Array[DesenhoCombo] = []
var _tempo := 0.0
var _luta: Luta


func _ready() -> void:
	add_child(baforadas)
	add_child(tinta)
	for nome: StringName in DESENHOS:
		_livres[nome] = []
		for i: int in PRONTOS_DE.get(nome, PRONTOS):
			_a_fazer.append(nome)
	for kit: KitVisao in _kits.values():
		kit.montar(self)


## Aos poucos, para a tela que esta entrando nao travar. Quem for usado antes da sua vez nasce na hora.
func _process(_delta: float) -> void:
	var ate := Time.get_ticks_usec() + FABRICA_POR_QUADRO
	while not _a_fazer.is_empty() and Time.get_ticks_usec() < ate:
		var nome: StringName = _a_fazer.pop_back()
		_livres[nome].append(_fabricar(nome))


func _acordar() -> void:
	_acordados = [condicoes]
	for b in bonecos:
		var kit: KitVisao = _kits.get(StringName(b.kit))
		if kit and not kit in _acordados:
			_acordados.append(kit)
	for d in _desenhos:
		d.queue_free()
	_desenhos.clear()
	for i in bonecos.size():
		if COMBOS.has(StringName(bonecos[i].kit)):
			var d: DesenhoCombo = COMBOS[StringName(bonecos[i].kit)].new()
			add_child(d)
			d.preparar(self, i)
			_desenhos.append(d)


func acordados() -> Array:
	return _acordados.map(func(k: KitVisao) -> StringName: return _kits.find_key(k))


func limpar() -> void:
	tinta.limpar()
	for e: Efeito in _ativos.keys():
		_guardar(_ativos[e])
	_ativos.clear()
	for v in _saindo:
		_guardar(v)
	_saindo.clear()
	baforadas.limpar()
	for kit: KitVisao in _kits.values():
		kit.limpar()
	for d in _desenhos:
		d.limpar()


func reagir(e: Evento, luta: Luta) -> void:
	for kit in _acordados:
		kit.reagir(e, luta)


## Uma vez por quadro. `parte` e a fracao entre o passo anterior e o atual.
func acompanhar(luta: Luta, parte: float, delta: float) -> void:
	_tempo += delta
	_luta = luta
	baforadas.passar(delta)
	tinta.acompanhar(luta, cores, delta)
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.POCA and not _ativos.has(e) and DESENHOS.has(e.golpe.nome):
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
		for kit in _acordados:
			kit.acompanhar(l, luta, _tempo, delta)
	# Depois dos kits: a espada e o resto que a mao segura ja estao no lugar.
	for d in _desenhos:
		d.seguir(luta.lutadores[d.quem], delta)


## Para onde a camera olha quando quer ver este lutador: no globo e o meio dele, senao ela subiria e desceria a cada volta.
func foco(quem: int, onde: Vector3) -> Vector3:
	for e in _luta.efeitos:
		if e.tipo == Efeito.Tipo.GLOBO and e.fase == KitMotoqueira.Globo.FECHADO and (e.dono == quem or quem in e.feridos):
			return e.posicao + Vector3.UP * KitMotoqueira.VOLTA * 0.5
	return onde


func passo() -> int:
	return _luta.passo


## Onde aparece o inimigo mais perto de um efeito.
func inimigo_perto(e: Efeito) -> Vector3:
	var perto := _luta.inimigos_perto(_luta.lutadores[e.dono], e.posicao)
	return bonecos[perto[0].indice].global_position if not perto.is_empty() else e.posicao + Vector3.FORWARD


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
