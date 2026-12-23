class_name DadosPoder
extends DadosGolpe
## Golpe proprio de um lutador, com recarga.

const AVISO_MINIMO := 8

@export_group("Poder")
@export var recarga := 0
@export var efeito: StringName


func validar() -> PackedStringArray:
	var p := super()
	if recarga < 0:
		p.append("recarga negativa")
	if preparo < AVISO_MINIMO:
		p.append("aviso menor que %d passos" % AVISO_MINIMO)
	return p
