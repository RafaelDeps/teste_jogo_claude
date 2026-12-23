class_name DadosLutador
extends Resource

@export var nome := ""
## Lutador de treino nao tem poderes e nao aparece na tela de escolha.
@export var treino := false
## Ainda sendo experimentado: aparece com uma etiqueta. Nao muda regra nenhuma.
@export var em_teste := false
@export var cor := Color.WHITE
@export var cor_alternativa := Color.BLACK
@export var pulos := 2
@export_group("Golpes")
@export var leves: Array[DadosGolpe] = []
@export var pesado: DadosGolpe
@export var aereo: DadosGolpe
@export_group("Kit")
@export var poderes: Array[DadosPoder] = []
@export var passiva: StringName
@export var especial: DadosPoder
## Terceiro pulo que puxa. So quem tem, usa.
@export var corrente: DadosCorrente


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if cor == cor_alternativa:
		p.append("as duas cores sao iguais")
	if leves.size() != 4 or pesado == null or aereo == null:
		p.append("faltam golpes comuns")
	if pulos < 1:
		p.append("precisa de pelo menos 1 pulo")
	if not treino and (poderes.size() != 3 or passiva.is_empty() or especial == null):
		p.append("precisa de 3 poderes, 1 passiva e 1 especial")
	if corrente:
		p.append_array(corrente.validar())
	return p
