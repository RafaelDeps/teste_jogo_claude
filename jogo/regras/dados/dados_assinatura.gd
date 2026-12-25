class_name DadosAssinatura
extends DadosPoder
## Golpe proprio no fim de um combo. Bate pela area, sem recarga, e passa pela defesa como habilidade.

## Onde fica a area: na frente dele, em volta dele, ou no chao embaixo do inimigo.
enum Lugar { FRENTE, EM_VOLTA, NO_CHAO }

@export_group("Assinatura")
## Arma que aparece na mao e conta para a troca quente.
@export var arma := &""
@export var lugar := Lugar.FRENTE
## Cai junto com o inimigo.
@export var puxa := false
## Puxa quem estiver na frente ate esta distancia, em metros, enquanto prepara.
@export var chama := 0.0
## Dano da ultima batida. Zero e igual as outras.
@export var dano_final := 0.0


func _init() -> void:
	corpo_a_corpo = true


## Dano da batida `i`, contando de zero.
func da_batida(i: int) -> float:
	return dano_final if dano_final > 0.0 and i == batidas - 1 else dano


func total() -> float:
	return dano * (batidas - 1) + da_batida(batidas - 1)


func validar() -> PackedStringArray:
	# O bot nao escolhe golpe de combo pela distancia: a faixa de uso nao vale aqui.
	var p := PackedStringArray()
	for problema in super():
		if problema != "faixa de uso do bot vazia":
			p.append(problema)
	if nome.is_empty():
		p.append("golpe proprio sem nome")
	if recarga != 0:
		p.append("golpe proprio nao tem recarga")
	if not corpo_a_corpo:
		p.append("golpe proprio bate pela area")
	if batidas > 1 and ativo < (batidas - 1) * intervalo + 1:
		p.append("ativo curto para as batidas")
	if batidas > 1 and atordoamento < intervalo + 4:
		p.append("as primeiras batidas precisam segurar ate a seguinte")
	if chama > 0.0 and preparo < KitSucateiro.PASSOS_ARRASTO:
		p.append("o puxao precisa acabar antes de o golpe valer")
	if (efeito_passos > 0) != (efeito_raio > 0.0):
		p.append("a tinta deixada precisa de tempo e raio")
	if lugar == Lugar.NO_CHAO and (aparavel or distancia <= 0.0):
		p.append("golpe do chao precisa de distancia e nao pode ser aparado")
	return p
