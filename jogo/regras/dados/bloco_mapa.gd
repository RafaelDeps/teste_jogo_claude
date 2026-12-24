class_name BlocoMapa
extends Resource
## Uma coisa solida do mapa: da para pisar em cima e bater dos lados. Caixa, ou cilindro se `redondo`.

## Meio da base.
@export var centro := Vector3.ZERO
@export var tamanho := Vector3.ONE
## Em radianos, em volta da vertical.
@export var giro := 0.0
@export var redondo := false
## Quanto o lado +x e mais alto que o -x. Para telhado inclinado.
@export var rampa := 0.0
## Gira sozinho, em radianos por segundo, e leva quem esta em cima.
@export var gira := 0.0
## Vai e volta por este vetor, a partir do centro, em `periodo` passos.
@export var balanca := Vector3.ZERO
@export var periodo := 0

## Do centro ate o canto mais longe, balanco incluido. Para descartar depressa quem esta longe.
var alcance := 0.0


func preparar() -> void:
	alcance = (tamanho.x / 2.0 if redondo else Vector2(tamanho.x, tamanho.z).length() / 2.0) + Vector2(balanca.x, balanca.z).length()


func mexe() -> bool:
	return periodo > 0 or gira != 0.0


func longe_de(onde: Vector3, folga: float) -> bool:
	var a := alcance + folga
	return absf(onde.x - centro.x) > a or absf(onde.z - centro.z) > a


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if tamanho.x <= 0.0 or tamanho.y <= 0.0 or tamanho.z <= 0.0:
		p.append("bloco sem tamanho")
	if balanca != Vector3.ZERO and periodo < 60:
		p.append("bloco que balanca precisa de periodo")
	if redondo and rampa != 0.0:
		p.append("cilindro nao tem rampa")
	return p
