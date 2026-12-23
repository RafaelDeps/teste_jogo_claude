class_name DadosGolpe
extends Resource
## Valores de um golpe. Tempos em passos (60 por segundo), distancias em metros.

@export var nome: StringName
@export_group("Tempos")
@export var preparo := 1
@export var ativo := 1
@export var recuperacao := 1
@export_group("Efeito no alvo")
@export var dano := 0.0
@export var atordoamento := 0
## x = para longe, y = para cima, em m/s. Zero e golpe comum.
@export var arremesso := Vector2.ZERO
@export var empurrao := 0.0
## Velocidade para cima dada a um alvo que ja esta no ar.
@export var levanta := 0.0
@export var pausa_impacto := 0
## Golpes de area, do chao e especiais nao podem ser aparados.
@export var aparavel := true
@export_group("Area de acerto")
@export var alcance := 1.0
@export var altura := 1.0
@export var raio := 0.5
@export_group("Quem bate")
@export var avanco := 0.0
## Acoes aceitas depois de acertar.
@export_flags("Leve", "Pesado", "Pulo", "Dash", "Provocar", "Poder 1", "Poder 2", "Poder 3", "Especial")
var cancela_em := 0


func duracao() -> int:
	return preparo + ativo + recuperacao


func arremessa() -> bool:
	return arremesso != Vector2.ZERO


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if preparo < 1 or ativo < 1 or recuperacao < 1:
		p.append("todo tempo deve ser pelo menos 1")
	if dano < 0 or atordoamento < 0 or empurrao < 0 or avanco < 0 or pausa_impacto < 0:
		p.append("valor negativo")
	if raio <= 0:
		p.append("raio deve ser maior que zero")
	return p
