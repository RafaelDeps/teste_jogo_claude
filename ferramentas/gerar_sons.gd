extends SceneTree
## Gera os sons provisorios da luta. Pancadas feitas como bateria: bumbo, caixa e prato.
## Uso: godot --headless --path . -s ferramentas/gerar_sons.gd

const TAXA := 44100
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.seed = 7
	_salvar("impacto_leve", 0.16, func(t: float) -> float: return _bumbo(t, 190, 70, 26) * 0.7 + _ruido(t, 45) * 0.5)
	_salvar("impacto_pesado", 0.42, func(t: float) -> float: return _bumbo(t, 150, 38, 9) * 1.0 + _ruido(t, 16) * 0.55)
	_salvar("defesa", 0.18, func(t: float) -> float: return _sino(t, 420, 24) * 0.5 + _ruido(t, 60) * 0.35)
	_salvar("defesa_perfeita", 0.7, func(t: float) -> float: return _sino(t, 1180, 6) * 0.5 + _sino(t, 1770, 8) * 0.35 + _ruido(t, 50) * 0.3)
	_salvar("muro", 0.6, func(t: float) -> float: return _bumbo(t, 110, 30, 6) * 1.0 + _ruido(t, 9) * 0.5)
	_salvar("dash", 0.22, func(t: float) -> float: return _ruido(t, 0) * sin(PI * t / 0.22) * 0.32)
	_salvar("pulo", 0.14, func(t: float) -> float: return sin(TAU * (260.0 * t + 900.0 * t * t)) * exp(-t * 18.0) * 0.35)
	_salvar("vento", 0.13, func(t: float) -> float: return _ruido(t, 0) * pow(sin(PI * t / 0.13), 2.0) * 0.2)
	_salvar("gongo", 1.1, func(t: float) -> float: return _sino(t, 196, 3) * 0.6 + _sino(t, 294, 4) * 0.4 + _bumbo(t, 120, 40, 10) * 0.6)
	_salvar("fogo", 0.5, func(t: float) -> float: return _ruido(t, 7) * (0.45 + 0.2 * sin(TAU * 38 * t)) + _bumbo(t, 220, 60, 9) * 0.6)
	_salvar("agua", 0.45, func(t: float) -> float: return _ruido(t, 0) * sin(PI * t / 0.45) * 0.22 + sin(TAU * (420.0 * t - 380.0 * t * t)) * sin(TAU * 11 * t) * exp(-t * 6.0) * 0.4)
	_salvar("terra", 0.7, func(t: float) -> float: return _bumbo(t, 90, 28, 5) * 0.95 + _ruido(t, 7) * 0.5 * (0.6 + 0.4 * sin(TAU * 27 * t)))
	_salvar("especial", 1.0, func(t: float) -> float: return sin(TAU * (110.0 * t + 260.0 * t * t)) * t * 0.35 + _sino(t, 660, 4) * 0.4 + _ruido(t, 0) * t * 0.12)
	_salvar("negado", 0.12, func(t: float) -> float: return signf(sin(TAU * 130 * t)) * exp(-t * 22.0) * 0.22)
	_salvar("spray", 0.16, func(t: float) -> float: return _ruido(t, 14) * 0.4 + sin(TAU * (700.0 * t - 1500.0 * t * t)) * exp(-t * 26.0) * 0.25)
	_salvar("estouro", 0.6, func(t: float) -> float: return _bumbo(t, 170, 45, 8) * 0.9 + _ruido(t, 12) * 0.5 + sin(TAU * 16 * t) * _ruido(t, 7) * 0.25)
	_salvar("mergulho", 0.4, func(t: float) -> float: return sin(TAU * (520.0 * t - 520.0 * t * t)) * sin(TAU * 17 * t) * exp(-t * 7.0) * 0.5 + _ruido(t, 14) * 0.25)
	_salvar("tiro", 0.5, func(t: float) -> float: return _ruido(t, 13) * 0.85 + _bumbo(t, 200, 40, 11) * 0.8)
	_salvar("jato", 0.45, func(t: float) -> float: return _ruido(t, 3) * 0.4 * minf(1.0, t * 20) + sin(TAU * (90.0 * t + 240.0 * t * t)) * exp(-t * 5.0) * 0.4)
	_salvar("engate", 0.22, func(t: float) -> float: return _sino(t, 900, 34) * 0.4 + (_sino(t - 0.09, 1300, 30) * 0.45 if t > 0.09 else 0.0) + _ruido(t, 60) * 0.4)
	_salvar("tirinho", 0.12, func(t: float) -> float: return _ruido(t, 45) * 0.4 + _bumbo(t, 420, 160, 34) * 0.4)
	_salvar("carregou", 0.45, func(t: float) -> float: return sin(TAU * (380.0 * t + 700.0 * t * t)) * minf(1.0, t * 30) * exp(-t * 4.0) * 0.45 + _sino(t, 1200, 8) * 0.25)
	print("sons gerados em arte/sons")
	quit()


func _bumbo(t: float, de: float, ate: float, cai: float) -> float:
	var fase := TAU * (ate * t + (de - ate) * (1.0 - exp(-t * 30.0)) / 30.0)
	return sin(fase) * exp(-t * cai)


func _ruido(t: float, cai: float) -> float:
	return _rng.randf_range(-1, 1) * exp(-t * cai)


func _sino(t: float, f: float, cai: float) -> float:
	return (sin(TAU * f * t) + 0.5 * sin(TAU * f * 2.76 * t)) * 0.66 * exp(-t * cai)


func _salvar(nome: String, dura: float, onda: Callable) -> void:
	var dados := PackedByteArray()
	var total := int(dura * TAXA)
	dados.resize(total * 2)
	for i in total:
		var t := float(i) / TAXA
		var pontas := minf(1.0, minf(t / 0.001, (dura - t) / 0.01))
		dados.encode_s16(i * 2, int(clampf(tanh(onda.call(t) * 1.4) * pontas, -1, 1) * 30000))
	var som := AudioStreamWAV.new()
	som.format = AudioStreamWAV.FORMAT_16_BITS
	som.mix_rate = TAXA
	som.data = dados
	som.save_to_wav("res://arte/sons/%s.wav" % nome)
