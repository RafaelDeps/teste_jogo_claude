class_name BocaVisao
extends EfeitoVisao
## A fome: marca no chao, dentes que brotam em volta, e a boca que fecha como armadilha quando o tempo acaba.

const FUNDO := 0.5
const ABERTA := -0.12
## Nao fecha ate o fim: de pe, os dentes ficariam virados para longe de quem olha.
const FECHADA := 1.12
## Passos antes da mordida em que ela ja vem fechando.
const VEM := 5
const FECHA := 0.05
const SEGURA := 0.34
const AFUNDA := 0.3

var _aviso := AvisoChao.new()
var _mandibulas: Array[MeshInstance3D] = []
var _fechada := 0.0
var _depois := 0.0
var _raio := 1.0
var _mordeu := false


func aviso() -> AvisoChao:
	return _aviso


func fechada() -> float:
	return _fechada


func montar() -> void:
	add_child(_aviso)
	for i in 2:
		var m := MeshInstance3D.new()
		m.mesh = Objetos.malha("mandibula")
		m.material_override = Objetos.material()
		_mandibulas.append(m)
		add_child(m)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_raio = e.raio
	_fechada = 0.0
	_depois = 0.0
	_mordeu = false
	_aviso.marcar(_raio, cor)
	_por(0.0)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	var quanto := 1.0 - float(e.passos_restantes) / e.golpe.estopim
	_aviso.encher(quanto)
	_fechada = 0.35 * clampf(1.0 - float(e.passos_restantes) / VEM, 0.0, 1.0)
	_por(smoothstep(0.1, 0.85, quanto))
	if EfeitosPoder.as_vezes(30.0 * quanto, delta):
		var a := randf() * TAU
		casa.baforadas.soltar(onde + Vector3(cos(a), 0.05, sin(a)) * _raio * 0.9, Vector3.UP * randf_range(1.0, 2.6), MalditaVisao.CLARA, MalditaVisao.BRASA, 0.11, 0.02, 0.5, -1.0)


func sair(delta: float) -> bool:
	_depois += delta
	_aviso.hide()
	_fechada = maxf(_fechada, clampf(_depois / FECHA, 0.0, 1.0))
	if not _mordeu:
		_mordeu = true
		var meio := position + Vector3.UP * _raio * 0.55
		casa.baforadas.estourar(30, meio, Vector3.UP * 0.2, 1.4, 12.0, MalditaVisao.CLARA, MalditaVisao.BRASA, 0.2, 0.45, 9.0)
		casa.baforadas.estourar(22, position + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.4, 8.0, MalditaVisao.PO, MalditaVisao.PO_FUNDO, 0.42, 0.6)
	_por(1.0 - smoothstep(SEGURA, SEGURA + AFUNDA, _depois))
	return _depois < SEGURA + AFUNDA


## `fora`: quanto dela ja saiu do chao.
func _por(fora: float) -> void:
	var giro := lerpf(ABERTA, FECHADA, _fechada)
	var desce := (1.0 - fora) * (FUNDO + 1.0 * _fechada) * _raio
	for i in 2:
		_mandibulas[i].visible = fora > 0.01
		_mandibulas[i].transform = Transform3D((Basis(Vector3.UP, PI * i) * Basis(Vector3.RIGHT, giro)).scaled_local(Vector3.ONE * _raio), Vector3.DOWN * desce)
