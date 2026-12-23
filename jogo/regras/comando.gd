class_name Comando
extends RefCounted
## O que um lutador pede em um passo. Jogador e bot usam o mesmo.

## Em ordem crescente de importancia: apertadas juntas, vale a maior.
enum Acao { NENHUMA, LEVE, PESADO, PULO, DASH, PROVOCAR, PODER_1, PODER_2, PODER_3, ESPECIAL }

## Direcao no plano da arena (x, z), de tamanho ate 1.
var mover := Vector2.ZERO:
	set(v):
		mover = v.limit_length(1.0)
## Segurado, e nao apertado.
var defender := false
var acao := Acao.NENHUMA


func apertar(nova: Acao) -> void:
	acao = maxi(acao, nova) as Acao


static func bit(a: Acao) -> int:
	return 1 << (a - 1) if a > 0 else 0
