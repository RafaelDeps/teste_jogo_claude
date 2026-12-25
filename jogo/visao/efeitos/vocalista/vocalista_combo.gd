class_name VocalistaCombo
extends DesenhoCombo
## Golpes de combo dele: cabelo, voz, microfone no cabo e o pedestal de martelo e de gancho.

const OSSO := VocalistaVisao.OSSO
const SANGUE := VocalistaVisao.SANGUE
const FUNDO := VocalistaVisao.FUNDO
const PO := VocalistaVisao.PO
const PO_FUNDO := VocalistaVisao.PO_FUNDO

var _cabo := Cabo.new(Color(0.32, 0.03, 0.06), 0.017)


func _montar() -> void:
	guardar("microfone", Objetos.peca("vocalista", "microfone", "pedestal"))
	add_child(_cabo)


func limpar() -> void:
	super()
	_cabo.hide()


func _sempre() -> void:
	if curto not in ["cabo", "cabo_solto"] or volta > 0.55:
		_cabo.hide()


func _desenhar() -> void:
	var frente := l.direcao
	match curto:
		"bate_cabeca":
			if nova:
				var onde := alvo()
				arco_por_cima(false, 1.15, 1.25, OSSO if batida == 2 else SANGUE, 0.2)
				_voz().gritar(onde, frente, 0.35, 0.15, 0.75 + 0.15 * batida, 0.24)
				estourar(12, onde, frente * 0.5 + Vector3.UP * 0.2, 0.9, 9.0, OSSO, SANGUE, 0.2, 0.35, 4.0)
		"refrao":
			if batendo:
				soltar(60.0, _boca(), 0.05, frente * 9.0 + Vector3(randf_range(-3, 3), randf_range(-1, 2), randf_range(-3, 3)), OSSO, SANGUE, 0.14, 0.26)
			if nova:
				_voz().gritar(_boca(), frente + Vector3.DOWN * 0.12, g.alcance + 0.9, 0.12, g.raio * 0.95, 0.3)
				_voz().gritar(_boca(), frente + Vector3.DOWN * 0.12, g.alcance * 0.6, 0.08, g.raio * 0.5, 0.24)
				if batida == g.batidas - 1:
					arco(0.0, false, 1.1, g.alcance + g.raio, OSSO, 0.28)
		"cabo":
			_rodar(1.15, g.raio)
			if nova:
				arco(0.05 * (batida - 1), batida % 2 == 1, 1.1 + 0.1 * batida, g.raio, SANGUE if batida < 2 else OSSO, 0.26)
		"cabo_solto":
			_atirar(frente)
		"breakdown":
			if nova:
				var chao := pe() + frente * g.alcance
				arco_por_cima(false, 1.0, 2.0, OSSO, 0.26)
				onda(chao, g.raio * 1.15, SANGUE)
				_voz().gritar(chao + Vector3.UP * 0.15, Vector3.UP, 0.0, 0.3, g.raio, 0.34)
				estourar(30, chao + Vector3.UP * 0.1, Vector3.UP * 0.6, 1.3, 9.0, PO, PO_FUNDO, 0.4, 0.6)
				estourar(18, chao + Vector3.UP * 0.2, Vector3.UP, 0.9, 12.0, OSSO, SANGUE, 0.2, 0.45, 9.0)
		"gancho":
			if nova:
				arco_por_cima(true, 1.15, 1.75, OSSO, 0.28)
				arco_por_cima(true, 1.0, 1.4, SANGUE, 0.3)
				estourar(16, alvo(), Vector3.UP + frente * 0.3, 0.6, 12.0, OSSO, SANGUE, 0.18, 0.4, 7.0)
		"palco":
			if n > g.preparo and l.no_ar():
				soltar(120.0, l.posicao + Vector3.UP * 0.7, 0.5, Vector3.UP * 6.0, SANGUE, FUNDO, 0.24, 0.35)
			if nova:
				reta(l.posicao + Vector3.UP * 3.0, l.posicao + Vector3.UP * 0.5, 0.45, SANGUE, 0.24)
			if pousou:
				var onde := l.posicao + frente * 0.3
				onda(onde, 2.2, SANGUE)
				_voz().gritar(onde + Vector3.UP * 0.2, Vector3.UP, 0.0, 0.3, 1.8, 0.36)
				estourar(30, onde + Vector3.UP * 0.1, Vector3.UP * 0.4, 1.4, 8.0, PO, PO_FUNDO, 0.42, 0.65)
				estourar(16, onde + Vector3.UP * 0.3, Vector3.UP, 1.0, 10.0, OSSO, SANGUE, 0.2, 0.45, 8.0)


## O microfone roda em volta dele, com o cabo atrasado.
func _rodar(alto: float, raio: float) -> void:
	if volta > 0.55:
		return
	var mao := osso("mao_d").origin
	var estica := smoothstep(0.1, 0.9, ida) * (1.0 - smoothstep(0.1, 0.55, volta))
	var a := -PI / 2 + 0.5 * minf(n, g.preparo) + 0.95 * maxf(0.0, n - g.preparo)
	var meio := pe() + Vector3.UP * alto
	_cabo.estender(func(t: float) -> Vector3:
		var b := a - 1.0 * t * t
		return mao.lerp(meio + Vector3(cos(b), 0.05 * sin(n * 0.7), sin(b)) * raio * (0.25 + 0.75 * t) * estica, smoothstep(0.0, 0.35, t)))
	_na_ponta(1.9)
	soltar(80.0, _cabo.ponta, 0.08, Vector3.UP * 0.5, OSSO, SANGUE, 0.16, 0.28)


## No ar: vai reto na cara dele e volta, duas vezes.
func _atirar(frente: Vector3) -> void:
	if volta > 0.5:
		return
	var mao := osso("mao_d").origin
	var ate := 0.25
	if batendo:
		var k := float((n - g.preparo - 1) % g.intervalo) / g.intervalo
		ate = 1.0 - absf(k - 0.3) * 1.1
	var alvo_dele := l.posicao + frente * (g.alcance + 0.7) + Vector3.UP * (g.altura - 0.1)
	var fim := mao.lerp(alvo_dele, ate) if batendo else mao + (Vector3.DOWN * 0.35 + frente * 0.15)
	_cabo.estender(func(t: float) -> Vector3: return mao.lerp(fim, t) + Vector3.UP * sin(PI * t) * 0.12 * sin(n * 0.9))
	_na_ponta(1.9)
	if nova:
		reta(mao, alvo_dele, 0.16, OSSO, 0.2)
		_voz().gritar(alvo_dele, frente, 0.3, 0.12, 0.8, 0.22)
		estourar(9, alvo_dele, frente * 0.4 + Vector3.DOWN * 0.3, 0.9, 8.0, OSSO, SANGUE, 0.16, 0.3, 5.0)


func _na_ponta(tamanho: float) -> void:
	ja("microfone", VocalistaVisao._em_pe(_cabo.ponta, _cabo.rumo, base().x), tamanho)


func _voz() -> AneisVoz:
	return (casa._kits["vocalista"] as VocalistaVisao).voz()


func _boca() -> Vector3:
	return osso("cabeca").origin + Vector3.UP * 0.04 + l.direcao * 0.2
