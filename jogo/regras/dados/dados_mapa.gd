class_name DadosMapa
extends Resource
## Onde se pisa, onde se bate e o que acontece com quem cai. Gerado junto com o modelo, em arte/modelos/mapas/.

@export var nome := ""
@export_file("*.tscn") var cena := ""
@export var blocos: Array[BlocoMapa] = []
## Chao na altura 0 em toda parte. Sem ele, fora dos blocos e queda.
@export var tem_chao := true
## Meia largura (x) e meia profundidade (z) do lugar todo. A borda e parede.
@export var limite := Vector2(20, 20)
@export var altura_maxima := 12.0
@export var queda_altura := -7.0
@export var queda_dano := 60.0
## Onde cada um comeca. Os dois primeiros sao os do duelo; se houver mais quatro, sao os das lutas maiores, em roda.
@export var lugares := PackedVector3Array()

var tem_moveis := false
## Lado de cada casa da grade, e quanto um bloco passa da borda dela e ainda conta. Nenhuma folga usada em Mapa passa disto.
const CASA := 4.0
const SOBRA := 1.2
const NENHUM: Array[BlocoMapa] = []
var _grade := {}


func preparar() -> void:
	tem_moveis = false
	for b in blocos:
		b.preparar()
		tem_moveis = tem_moveis or b.mexe()
	_grade.clear()
	for b in blocos:
		var a := b.alcance + SOBRA
		var m := b.meio()
		for x in range(floori((m.x - a) / CASA), floori((m.x + a) / CASA) + 1):
			for z in range(floori((m.z - a) / CASA), floori((m.z + a) / CASA) + 1):
				var casa := Vector2i(x, z)
				if not _grade.has(casa):
					_grade[casa] = [] as Array[BlocoMapa]
				_grade[casa].append(b)


## So os blocos que podem tocar nesse ponto.
func perto(onde: Vector3) -> Array[BlocoMapa]:
	return _grade.get(Vector2i(floori(onde.x / CASA), floori(onde.z / CASA)), NENHUM)


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if nome.is_empty():
		p.append("sem nome")
	if lugares.size() < 4:
		p.append("precisa de 4 lugares de comeco")
	if not tem_chao and blocos.is_empty():
		p.append("sem chao e sem blocos")
	for b in blocos:
		p.append_array(b.validar())
	return p
