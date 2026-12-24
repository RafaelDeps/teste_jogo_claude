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
## Onde cada um comeca. Os dois primeiros sao os do duelo.
@export var lugares := PackedVector3Array()

var tem_moveis := false


func preparar() -> void:
	tem_moveis = false
	for b in blocos:
		b.preparar()
		tem_moveis = tem_moveis or b.mexe()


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
