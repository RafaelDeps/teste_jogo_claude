class_name SomLuta
extends Node
## Sons e tremor de camera a partir dos eventos.

const VOZES := 14
const NOMES := ["impacto_leve", "impacto_pesado", "defesa", "defesa_perfeita", "muro", "dash", "pulo", "vento", "gongo"]

var _sons := {}
var _vozes: Array[AudioStreamPlayer] = []
var _vez := 0


func _ready() -> void:
	for nome: String in NOMES:
		_sons[nome] = load("res://arte/sons/%s.wav" % nome)
	for i in VOZES:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_vozes.append(v)


func reagir(e: Evento, camera: CameraLuta) -> void:
	match e.tipo:
		Evento.Tipo.ACERTO:
			var forte := e.forca >= 50.0
			_tocar("impacto_pesado" if forte else "impacto_leve", 0.0 if forte else -4.0)
			camera.tremer(clampf(0.25 + e.forca / 160.0, 0.0, 0.95))
		Evento.Tipo.DEFENDIDO:
			_tocar("defesa", -5.0)
			camera.tremer(0.2)
		Evento.Tipo.DEFESA_PERFEITA:
			_tocar("defesa_perfeita", 2.0)
			_tocar("impacto_pesado", -5.0)
			camera.tremer(0.75)
		Evento.Tipo.BATEU_NO_MURO:
			_tocar("muro", 1.0)
			camera.tremer(1.0)
		Evento.Tipo.DASH:
			_tocar("dash", -6.0)
		Evento.Tipo.PULO:
			_tocar("pulo", -10.0)
		Evento.Tipo.GOLPE_INICIOU:
			_tocar("vento", -9.0)
		Evento.Tipo.ROUND_COMECOU, Evento.Tipo.ROUND_ACABOU:
			_tocar("gongo", -2.0)


func _tocar(nome: String, volume: float) -> void:
	var v := _vozes[_vez]
	_vez = (_vez + 1) % VOZES
	v.stream = _sons[nome]
	v.volume_db = volume
	v.pitch_scale = randf_range(0.93, 1.08)
	v.play()
