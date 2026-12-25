class_name Evento
extends RefCounted
## Algo que aconteceu em um passo. A camada visual le e reage.

enum Tipo {
	PULO, DASH, ATERRISSOU, GOLPE_INICIOU, ACERTO, DEFENDIDO, DEFESA_PERFEITA, DANO_CONTINUO,
	BATEU_NO_MURO, ESCAPOU_DO_COMBO, PODER_SAIU, PODER_NEGADO, ESPECIAL_SAIU, EFEITO_NASCEU,
	EFEITO_ACABOU, PROVOCOU, PROVOCACAO_FALHOU, ROUND_COMECOU, ROUND_ACABOU, PARTIDA_ACABOU,
	TROCA_QUENTE, CORRENTE, DADO_PAROU, DADO_RESOLVEU, CAIU, AGARROU, AGUENTOU, CUROU,
	PARRY_ABRIU, PARRY_ERROU, RITMO_ABRIU,
}

var tipo: Tipo
## Indice de quem causou. -1 quando nao e de ninguem, como num empate.
var quem: int
var posicao: Vector3
var forca: float
## Poder ou efeito envolvido, quando houver.
var nome := &""
## Quem sofreu, quando houver.
var em := -1


func _init(t: Tipo, q: int, p := Vector3.ZERO, f := 0.0, n := &"", sofreu := -1) -> void:
	tipo = t
	quem = q
	posicao = p
	forca = f
	nome = n
	em = sofreu
