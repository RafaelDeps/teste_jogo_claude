class_name Comando
extends RefCounted
## O que um lutador pede em um passo. Jogador e bot usam o mesmo.

## Em ordem crescente de importancia: apertadas juntas, vale a maior.
enum Acao { NENHUMA, LEVE, PESADO, PULO, DASH, PROVOCAR, PODER_1, PODER_2, PODER_3, ESPECIAL, APARAR }

## Em `alvo`: sem inimigo travado, ou deixando a luta escolher o mais perto.
const SOLTO := -1
const SOZINHO := -2

## Quem esta travado, pelo indice.
var alvo := SOZINHO
## Para onde a camera olha. So conta solto.
var olhar := Vector3.ZERO
## Direcao no plano da arena (x, z), de tamanho ate 1.
var mover := Vector2.ZERO:
	set(v):
		mover = v.limit_length(1.0)
## Segurado, e nao apertado.
var defender := false
var acao := Acao.NENHUMA


func apertar(nova: Acao) -> void:
	acao = maxi(acao, nova) as Acao


static func e_poder(a: Acao) -> bool:
	return a >= Acao.PODER_1 and a <= Acao.PODER_3


static func e_golpe(a: Acao) -> bool:
	return a == Acao.LEVE or a == Acao.PESADO


static func bit(a: Acao) -> int:
	return 1 << (a - 1) if a > 0 else 0
