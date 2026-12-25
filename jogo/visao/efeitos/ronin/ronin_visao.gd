class_name RoninVisao
extends KitVisao
## A espada partida com lamina de luz: na mao, na bainha, os rastros dos cortes e a noite dos mil cortes.

## Boca da bainha a partir do osso do quadril, e o rumo dela. Saem de leve.py.
const BOCA := Vector3(-0.162, 0.216, -0.275)
const RUMO := Vector3(-0.24, -0.45, 0.86)
## Do meio do punho ate a guarda, com a espada na medida da mao.
const PUNHO := 0.16
const SACA := 16.0
## Angulo entre o antebraco e a lamina: em guarda ela sobe, no corte ela estica.
const EM_GUARDA := 1.25
const NO_CORTE := 0.25
## Rumo da ponta, no corpo dele, quando a espada serve de escudo.
const NA_POSTURA := Vector3(-0.94, 0.3, -0.16)
const NA_DEFESA := Vector3(-0.5, 0.84, -0.2)
## Nos combos: para onde a ponta olha no preparo, e no golpe.
const NO_COMBO := {
	&"ronin_silencio": [Vector3(0.05, 1.0, 0.15), Vector3.ZERO], &"ronin_estocada": [Vector3(0, 0.05, -1), Vector3(0, 0, -1)],
	&"ronin_ponta": [Vector3(0, -1, -0.12), Vector3(0, -1, -0.12)],
}
## Quando ele ja guardou a espada depois do saque do combo, na volta do golpe.
const GUARDOU := 0.45
const VIRA := 22.0
const BRILHO := 1.0
const BRILHO_DO_FIO := 2.4
const RISCOS := 20
const ESCURO := 0.72
## O mundo abaixa um pouco antes do corte que pede silencio.
const SILENCIO := 0.42
## Quantos cortes aparecem na linha dos mil cortes.
const MIL := 14
## Por golpe comum: giro do arco em volta da frente, se vem ao contrario, altura e raio.
const ARCOS := {
	&"leve_1": [-0.45, false, 1.15, 1.75], &"leve_2": [-0.12, true, 1.15, 1.75], &"leve_3": [-1.35, false, 1.15, 1.7], &"leve_4": [0.05, true, 1.0, 2.1],
	&"pesado_abre": [0.95, false, 1.15, 2.0], &"pesado": [1.45, false, 1.15, 2.1], &"aereo": [0.9, false, 0.95, 1.8], &"crescente": [-0.6, false, 1.1, 1.6],
}


class Mao:
	extends RefCounted
	var espada: MeshInstance3D
	var lamina: MeshInstance3D
	var guardada := 0.0
	var angulo := EM_GUARDA
	var forca := BRILHO
	## Quanto a lamina obedece a um rumo do corpo em vez do antebraco, e qual.
	var firme := 0.0
	var rumo := NA_POSTURA
	var cortou := false
	var antes: DadosGolpe


var _maos: Array[Mao] = []
var _riscos: Array[CorteLuz] = []
var _vez := 0
var _noite := MeshInstance3D.new()
var _mat_noite := ShaderMaterial.new()
var _alfa := 0.0


func espada(quem: int) -> MeshInstance3D:
	return _maos[quem].espada


func lamina(quem: int) -> MeshInstance3D:
	return _maos[quem].lamina


## 0 na mao, 1 na bainha.
func guardada(quem: int) -> float:
	return _maos[quem].guardada


func forca(quem: int) -> float:
	return _maos[quem].forca


func escuro() -> float:
	return _alfa


## Rastros a vista.
func acesos() -> int:
	return _riscos.filter(func(r: CorteLuz) -> bool: return r.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var m := Mao.new()
		m.espada = Objetos.peca("ronin", "espada")
		m.lamina = Objetos.peca("ronin", "lamina")
		m.lamina.material_override = _de_luz()
		m.espada.top_level = true
		m.espada.hide()
		m.espada.add_child(m.lamina)
		em.add_child(m.espada)
		_maos.append(m)
	for i in RISCOS:
		_riscos.append(CorteLuz.new())
		em.add_child(_riscos[i])
	_mat_noite.shader = load("res://jogo/visao/shaders/apaga_mundo.gdshader")
	_mat_noite.render_priority = CorteLuz.NA_FRENTE - 1
	var folha := QuadMesh.new()
	_noite.mesh = folha
	_noite.material_override = _mat_noite
	_noite.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	_noite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_noite.hide()
	em.add_child(_noite)


func limpar() -> void:
	for m in _maos:
		m.espada.hide()
		m.guardada = 0.0
		m.cortou = false
	for r in _riscos:
		r.hide()
	_alfa = 0.0
	_noite.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome in [&"saque", &"contra_corte", &"mil_cortes"]:
				_passar_cortando(luta.lutadores[e.quem], e)
		Evento.Tipo.DEFESA_PERFEITA:
			if luta.lutadores[e.quem].dados.passiva == &"fio":
				b.estourar(16, casa.bonecos[e.quem].mao(true), Vector3.UP * 0.6, 1.0, 7.0, Color.WHITE, casa.cores[e.quem], 0.1, 0.4)
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"contra_corte":
				b.estourar(18, e.posicao + Vector3.UP * 1.3, Vector3.UP * 0.2, 1.3, 11.0, Color.WHITE, casa.cores[e.quem], 0.18, 0.3)
		Evento.Tipo.ACERTO:
			if e.nome in [&"saque", &"contra_corte", &"mil_cortes", &"crescente"]:
				var rumo := luta.lutadores[e.quem].direcao
				b.estourar(16, e.posicao, rumo * 0.6 + Vector3.UP * 0.2, 0.7, 12.0, Color.WHITE, casa.cores[e.quem], 0.2, 0.3)


func acompanhar(l: Lutador, luta: Luta, _tempo: float, delta: float) -> void:
	if l.indice == 0:
		for r in _riscos:
			r.passar(delta)
		_escurecer(luta, delta)
	if l.dados.passiva != &"fio":
		_maos[l.indice].espada.hide()
		return
	var m := _maos[l.indice]
	var boneco := casa.bonecos[l.indice]
	_empunhar(l, m, boneco, delta)
	_riscar_golpe(l, m, boneco)
	if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.25)
		casa.baforadas.estourar(24, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 7.0, Color(0.95, 0.9, 0.8), Color(0.6, 0.55, 0.5), 0.4, 0.6)
	if boneco.passou(Cenas.ENTRADA, 1.05):
		_novo().riscar(_na_frente(boneco, 0.05, true, 1.2, 1.3), casa.cores[l.indice], true, 0.08, 0.3)


func _empunhar(l: Lutador, m: Mao, boneco: LutadorVisao, delta: float) -> void:
	var g := l.golpe_atual
	var n := l.passos_no_estado
	var batendo := g != null and n > g.preparo and n <= g.preparo + g.ativo
	var em_postura := g != null and g.nome == &"postura" and n <= g.preparo + g.ativo
	var na_bainha := Cenas.na_bainha(boneco.cena, boneco.tempo_cena)
	if g != null and g.nome == &"saque":
		na_bainha = n <= g.preparo
	elif g != null and g.nome == &"mil_cortes":
		na_bainha = n <= g.preparo or n > g.preparo + (g as DadosPoder).intervalo - 14
	elif g != null and g.nome == &"ronin_relampago":
		na_bainha = n <= g.preparo or n > g.preparo + g.ativo + g.recuperacao * GUARDOU
	# Sai de uma vez, no corte; para guardar ele tem calma.
	m.guardada = move_toward(m.guardada, 1.0 if na_bainha else 0.0, delta * (SACA if na_bainha else 60.0))
	m.angulo = lerpf(m.angulo, NO_CORTE if batendo and not em_postura else EM_GUARDA, 1.0 - exp(-VIRA * delta))
	var escudo := em_postura or l.estado == Lutador.Estado.DEFENDENDO or l.aparando()
	if escudo:
		m.rumo = NA_POSTURA if em_postura or l.aparando() else NA_DEFESA
	elif g != null and NO_COMBO.has(g.nome):
		var rumo: Vector3 = NO_COMBO[g.nome][0 if n <= g.preparo else 1]
		escudo = rumo != Vector3.ZERO
		if escudo:
			m.rumo = rumo.normalized()
	m.firme = lerpf(m.firme, 1.0 if escudo else 0.0, 1.0 - exp(-VIRA * delta))
	var na_mao := _na_mao(boneco, m)
	var preso := _presa(boneco)
	var k := smoothstep(0.0, 1.0, m.guardada)
	m.espada.visible = boneco.visible
	m.espada.global_transform = Transform3D(Basis(Quaternion(na_mao.basis).slerp(Quaternion(preso.basis), k)), na_mao.origin.lerp(preso.origin, k))
	# A luz so existe fora da bainha.
	m.lamina.visible = m.guardada < 0.5
	m.lamina.scale = Vector3(1, 1, maxf(0.05, 1.0 - m.guardada * 2.0))
	var quer := BRILHO_DO_FIO if l.fio > 0 else (BRILHO * 1.35 if g is DadosPoder else BRILHO)
	m.forca = lerpf(m.forca, quer, 1.0 - exp(-10.0 * delta))
	var luz := m.lamina.material_override as ShaderMaterial
	luz.set_shader_parameter("forca", m.forca)
	luz.set_shader_parameter("cor", casa.cores[l.indice])
	(luz.next_pass as ShaderMaterial).set_shader_parameter("cor", casa.cores[l.indice].darkened(0.45))
	(luz.next_pass as ShaderMaterial).set_shader_parameter("espessura", 0.005 + 0.005 * m.forca)
	if l.fio > 0 and m.lamina.visible and EfeitosPoder.as_vezes(22.0, delta):
		casa.baforadas.soltar(m.espada.global_transform * Vector3(0, 0, -randf_range(0.2, 1.0)), Vector3.UP * randf_range(0.8, 1.8), Color.WHITE, casa.cores[l.indice], 0.045, 0.01, 0.4)
	if em_postura and batendo and EfeitosPoder.as_vezes(16.0, delta):
		casa.baforadas.soltar(m.espada.global_transform * Vector3(0, 0, -randf_range(0.2, 1.0)), Vector3.UP * 0.3, Color.WHITE, casa.cores[l.indice], 0.06, 0.01, 0.25)


static func _de_luz() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://jogo/visao/shaders/lamina_luz.gdshader")
	m.next_pass = ShaderMaterial.new()
	(m.next_pass as ShaderMaterial).shader = load("res://jogo/visao/shaders/casca.gdshader")
	return m


## A lamina sai do punho entre o rumo do antebraco e o do polegar.
func _na_mao(boneco: LutadorVisao, m: Mao) -> Transform3D:
	var mao := boneco.arma_na_mao(true)
	var braco := -mao.basis.y
	var polegar := -mao.basis.z
	var ponta := (braco * cos(m.angulo) + polegar * sin(m.angulo)).normalized()
	ponta = ponta.lerp(boneco.global_basis.orthonormalized() * m.rumo, m.firme).normalized()
	var dorso := polegar * cos(m.angulo) - braco * sin(m.angulo)
	dorso = (dorso - ponta * dorso.dot(ponta)).normalized()
	return Transform3D(Basis(dorso.cross(-ponta), dorso, -ponta), mao.origin)


func _presa(boneco: LutadorVisao) -> Transform3D:
	var q := boneco._onde("quadril").orthonormalized()
	var rumo := RUMO.normalized()
	return Transform3D(q.basis * Basis.looking_at(rumo), q * (BOCA - rumo * PUNHO))


## Um arco de luz no instante em que o golpe comeca a valer.
func _riscar_golpe(l: Lutador, m: Mao, boneco: LutadorVisao) -> void:
	var g := l.golpe_atual
	if g != m.antes or g == null or l.passos_no_estado <= g.preparo:
		m.antes = g
		m.cortou = false
	if g == null or m.cortou or l.passos_no_estado <= g.preparo or not ARCOS.has(g.nome):
		return
	m.cortou = true
	var a: Array = ARCOS[g.nome]
	_novo().riscar(_na_frente(boneco, a[0], a[1], a[2], a[3]), casa.cores[l.indice], true, 0.05, 0.2 if g.nome != &"pesado" else 0.28)


func _na_frente(boneco: LutadorVisao, giro: float, ao_contrario: bool, altura: float, raio: float) -> Transform3D:
	var base := boneco.global_basis.orthonormalized() * Basis(Vector3.BACK, giro)
	return Transform3D(base.scaled_local(Vector3(-raio if ao_contrario else raio, raio, raio)), boneco.global_position + Vector3.UP * altura)


## Um risco comprido por onde ele passou; nos mil cortes, a linha inteira se enche deles.
func _passar_cortando(l: Lutador, e: Evento) -> void:
	var meio := e.posicao + l.direcao * e.forca * 0.5 + Vector3.UP * 1.1
	var lado := l.direcao.cross(Vector3.UP)
	var cor := casa.cores[l.indice]
	var deitado := Basis(l.direcao, lado, l.direcao.cross(lado))
	_novo().riscar(Transform3D(deitado.scaled_local(Vector3(e.forca * 0.5 + 0.9, 0.28, 1.0)), meio), cor, false, 0.07, 0.3)
	_novo().riscar(Transform3D(Basis(l.direcao, Vector3.UP, lado).scaled_local(Vector3(e.forca * 0.5 + 0.6, 0.2, 1.0)), meio), cor, false, 0.07, 0.26)
	for i in 8:
		casa.baforadas.soltar(e.posicao + l.direcao * e.forca * randf() + lado * randf_range(-0.3, 0.3) + Vector3.UP * 0.1, Vector3.UP * randf_range(0.4, 1.4) - l.direcao * 2.0, Color(0.95, 0.92, 0.85), Color(0.6, 0.56, 0.5), randf_range(0.18, 0.36), 0.04, 0.4)
	var p := l.golpe_atual as DadosPoder
	if e.nome != &"mil_cortes" or p == null:
		return
	var tempo := p.intervalo / 60.0
	for i in MIL:
		var onde := e.posicao + l.direcao * e.forca * randf_range(0.1, 0.95) + lado * randf_range(-0.8, 0.8) + Vector3.UP * randf_range(0.5, 1.9)
		var rumo := (l.direcao * randf_range(-1, 1) + lado * randf_range(-1, 1) + Vector3.UP * randf_range(-0.7, 0.7)).normalized()
		var fino := rumo.cross(Vector3.UP).normalized()
		var espera := 0.12 + 0.4 * i / MIL
		_novo().riscar(Transform3D(Basis(rumo, fino.cross(rumo), fino).scaled_local(Vector3(randf_range(1.6, 2.8), 0.15, 1.0)), onde), cor, false, 0.05, maxf(0.1, tempo - espera + 0.12), espera)


func _escurecer(luta: Luta, delta: float) -> void:
	var quer := 0.0
	for l in luta.lutadores:
		var p := l.golpe_atual as DadosPoder
		if p and p.nome == &"mil_cortes" and l.passos_no_estado > p.preparo * 0.5 and l.passos_no_estado <= p.preparo + p.intervalo:
			quer = ESCURO
		elif l.golpe_atual and l.golpe_atual.nome == &"ronin_silencio" and l.estado == Lutador.Estado.ATACANDO and l.passos_no_estado <= l.golpe_atual.preparo + 3:
			quer = maxf(quer, SILENCIO)
	_alfa = move_toward(_alfa, quer, delta * (4.0 if quer > 0.0 else 6.0))
	_noite.visible = _alfa > 0.001
	_mat_noite.set_shader_parameter("cor", Color(0.02, 0.03, 0.08, _alfa))


func _novo() -> CorteLuz:
	_vez = (_vez + 1) % _riscos.size()
	return _riscos[_vez]
