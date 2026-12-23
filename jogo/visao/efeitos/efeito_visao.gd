class_name EfeitoVisao
extends Node3D
## Desenho de um efeito que vive na arena. Sai de um estoque e volta para ele.

var casa: EfeitosPoder


## Uma vez so, ao entrar no estoque.
func montar() -> void:
	pass


func nascer(_e: Efeito, _cor: Color) -> void:
	pass


func viver(_e: Efeito, _onde: Vector3, _delta: float) -> void:
	pass


## O efeito acabou nas regras. Devolve verdadeiro enquanto ainda ha algo para mostrar.
func sair(_delta: float) -> bool:
	return false
