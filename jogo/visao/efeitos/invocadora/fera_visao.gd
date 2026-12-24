extends EfeitoVisao
## Lobo de raio ou urso de gelo: nasce de dentro da coleira, corre, avisa o bote e se desfaz.

const RAIO := Color(1.0, 0.86, 0.25)
const RAIO_CLARO := Color(1.0, 0.98, 0.75)
const GELO := Color(0.62, 0.88, 1.0)
const NEVE := Color(0.95, 0.99, 1.0)
## Quanto tempo leva para sair da coleira, em segundos.
const NASCE := 0.28
const SOME := 0.3
const POSES := {
	"lobo": {
		KitInvocadora.AVISO: { "inclina": -0.16, "desce": 0.24, "cabeca": 0.30, "queixo": 0.45, "rabo": 0.5, "frente": 0.35, "tras": 0.55, "dobra": 0.75 },
		KitInvocadora.BOTE: { "inclina": 0.10, "desce": -0.28, "cabeca": 0.05, "queixo": 0.75, "rabo": -0.2, "frente": 1.0, "tras": -0.95, "dobra": 0.1 },
		KitInvocadora.DESCANSO: { "inclina": -0.05, "desce": 0.05, "cabeca": -0.35, "queixo": 0.35, "rabo": -0.3 },
		KitInvocadora.SALTO: { "inclina": 0.18, "desce": -0.15, "queixo": 0.2, "frente": 0.9, "tras": -0.8, "dobra": 0.2 },
	},
	"urso": {
		KitInvocadora.AVISO: { "inclina": 0.95, "desce": -0.34, "cabeca": -0.25, "queixo": 0.65, "frente": 1.35, "tras": 0.05, "dobra": 0.55 },
		KitInvocadora.BOTE: { "inclina": -0.18, "desce": 0.10, "cabeca": 0.10, "queixo": 0.55, "frente": 0.35, "tras": -0.2, "dobra": 0.0 },
		KitInvocadora.DESCANSO: { "inclina": -0.06, "desce": 0.04, "cabeca": -0.3, "queixo": 0.3 },
		KitInvocadora.SALTO: { "inclina": 0.12, "desce": -0.1, "frente": 0.7, "tras": -0.6, "dobra": 0.3 },
	},
}

var _bicho: Bicho
var _aro := AvisoChao.new()
var _alcance := AvisoChao.new()
var _idade := 0.0
var _vida := 0.0
var _clarao := 0.0
var _antes := Vector3.ZERO
var _rapidez := 0.0
var _fase := 0
var _saindo := 0.0
var _raio := false


func montar() -> void:
	var nome := String(get_meta("nome"))
	_raio = nome == "lobo"
	_bicho = Bicho.new(nome)
	add_child(_bicho)
	add_child(_aro)
	add_child(_alcance)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_antes = e.posicao
	_idade = 0.0
	_vida = e.vida
	_clarao = 1.0
	_rapidez = 0.0
	_saindo = 0.0
	_fase = KitInvocadora.ANDANDO
	rotation.y = atan2(-e.direcao.x, -e.direcao.z)
	_bicho.pedir({})
	_bicho.show()
	_bicho.scale = Vector3.ONE * 0.05
	_aro.marcar(e.raio + 0.2, cor)
	_aro.show()
	_alcance.hide()
	var b := casa.baforadas
	b.estourar(26, e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.7, 1.0, 9.0, _claro(), _cor(), 0.34, 0.5)
	for i in 14:
		var a := TAU * i / 14.0
		b.soltar(e.posicao + Vector3(cos(a), 0.1, sin(a)) * 0.4, Vector3(cos(a), 0.15, sin(a)) * 7.0, _cor(), _claro(), 0.26, 0.04, 0.4)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	_idade += delta
	if e.fase in [KitInvocadora.ANDANDO, KitInvocadora.BOTE, KitInvocadora.SALTO]:
		onde = _antes.lerp(e.posicao, 1.0 - exp(-40.0 * delta))
	else:
		onde = e.posicao if _antes.distance_to(e.posicao) < 0.02 else _antes.lerp(e.posicao, 1.0 - exp(-40.0 * delta))
	var andou := _plano(onde - _antes).length() / maxf(delta, 0.0001)
	_antes = onde
	position = onde
	_rapidez = lerpf(_rapidez, minf(andou, 14.0), 1.0 - exp(-12.0 * delta))
	rotation.y = lerp_angle(rotation.y, atan2(-e.direcao.x, -e.direcao.z), 1.0 - exp(-(30.0 if e.fase == KitInvocadora.BOTE else 13.0) * delta))
	if e.fase != _fase:
		_trocar(e)
	_bicho.andar(0.0 if e.fase in [KitInvocadora.AVISO, KitInvocadora.DESCANSO, KitInvocadora.SALTO] or (_raio and e.fase == KitInvocadora.BOTE) else _rapidez, delta, 30.0 if e.fase == KitInvocadora.BOTE else 14.0)
	var abre := minf(1.0, _idade / NASCE)
	_bicho.scale = Vector3.ONE * maxf(0.05, abre * (1.0 + 0.25 * exp(-_idade * 8.0) * sin(_idade * 26.0)))
	if e.vida < _vida:
		_vida = e.vida
		_clarao = 1.0
	_clarao = maxf(0.0, _clarao - delta * 5.0)
	_bicho.material.set_shader_parameter("clarao", _clarao)
	_aro.encher(e.vida / e.golpe.efeito_vida)
	if e.fase == KitInvocadora.AVISO:
		_alcance.encher(float(e.na_fase) / e.golpe.filho.preparo)
	_soltar_faisca(e, delta)


## O corpo se desfaz em faisca ou neve; a coleira cai vazia.
func sair(delta: float) -> bool:
	if _saindo == 0.0:
		var b := casa.baforadas
		b.estourar(34, _bicho.peito(), Vector3.UP * 0.4, 1.0, 8.0, _claro(), _cor(), 0.42, 0.6, 3.0 if not _raio else 0.0)
		_aro.hide()
		_alcance.hide()
	_saindo += delta
	_bicho.scale = Vector3.ONE * maxf(0.02, 1.0 - _saindo / SOME)
	_bicho.material.set_shader_parameter("clarao", 1.0)
	return _saindo < SOME


func _trocar(e: Efeito) -> void:
	_fase = e.fase
	_bicho.pedir(POSES[_bicho.qual].get(e.fase, {}))
	_alcance.visible = e.fase == KitInvocadora.AVISO
	var bote := e.golpe.filho
	if e.fase == KitInvocadora.AVISO:
		_alcance.marcar(bote.raio + 0.25, _cor())
		_alcance.position = Vector3(0, 0.05, -(bote.alcance if not _raio else bote.distancia * 0.6))
	elif e.fase == KitInvocadora.BOTE and not _raio:
		var onde := e.posicao + e.direcao * bote.alcance + Vector3.UP * 0.1
		casa.baforadas.estourar(30, onde, Vector3.UP * 0.6, 1.1, 9.0, NEVE, GELO, 0.4, 0.55, 8.0)
		for i in 16:
			var a := TAU * i / 16.0
			casa.baforadas.soltar(onde, Vector3(cos(a), 0.1, sin(a)) * 9.0, GELO, NEVE, 0.3, 0.05, 0.35)


func _soltar_faisca(e: Efeito, delta: float) -> void:
	var b := casa.baforadas
	var solto := _bicho.peito() + Vector3(randf_range(-0.3, 0.3), randf_range(-0.4, 0.4), randf_range(-0.6, 0.6))
	if _raio:
		# Correndo, deixa um risco quebrado atras; no bote, uma linha cheia.
		var quantas := 70.0 if e.fase == KitInvocadora.BOTE else (26.0 if e.fase == KitInvocadora.AVISO else 5.0 + _rapidez * 1.6)
		for i in 2:
			if EfeitosPoder.as_vezes(quantas, delta):
				b.soltar(solto, Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 3.0 - e.direcao * _rapidez * 0.2, RAIO_CLARO, RAIO, 0.13, 0.02, 0.2)
	else:
		if EfeitosPoder.as_vezes(10.0, delta):
			b.soltar(solto + Vector3.DOWN * 0.3, Vector3(randf_range(-0.5, 0.5), -0.3, randf_range(-0.5, 0.5)), NEVE, GELO, 0.12, 0.03, 0.7, 1.0)
		if _rapidez > 1.0 and EfeitosPoder.as_vezes(12.0, delta):
			b.soltar(e.posicao + Vector3(randf_range(-0.4, 0.4), 0.08, randf_range(-0.5, 0.5)), Vector3.UP * 0.8, NEVE, GELO, 0.24, 0.05, 0.4)


func _cor() -> Color:
	return RAIO if _raio else GELO


func _claro() -> Color:
	return RAIO_CLARO if _raio else NEVE


static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)
