class_name DadosPoder
extends DadosGolpe
## Golpe proprio de um lutador, com recarga. O que ele faz esta no kit, escolhido pelo `nome`.

const AVISO_MINIMO := 8

@export_group("Poder")
## Nome que aparece na tela.
@export var titulo := ""
@export var recarga := 0
## Vida que quem usa gasta quando o poder sai. Ver KitVocalista.
@export var custo := 0.0
## Acima de 1 o poder fica guardado, e a recarga e o tempo de cada um.
@export var cargas := 1
@export var efeito: StringName
## Acerta pela area de acerto comum, como um golpe normal.
@export var corpo_a_corpo := false
## Alcance maximo, em metros.
@export var distancia := 0.0
@export var velocidade_tiro := 0.0
## Quanto o tiro pega para cada lado do caminho dele, em metros. Zero e um tiro redondo.
@export var meia_largura := 0.0
## Quantos tiros da mesma salva podem ferir. Zero e todos.
@export var limite := 0
@export var batidas := 1
## Passos entre batidas.
@export var intervalo := 0
@export var dano_minimo := 0.0
## Metros que o golpe empurra quem usa. Negativo recua.
@export var impulso := 0.0
## Enquanto corre, passa por dentro dos corpos.
@export var atravessa := false
## Nao prende nem arremessa: so tira vida.
@export var continuo := false
## Passos entre sair da mao e explodir.
@export var estopim := 0
## Tiro disparado pelo que este poder deixa na arena.
@export var filho: DadosPoder
@export_group("Queimadura")
@export var queima_dano := 0.0
@export var queima_vezes := 0
@export var queima_intervalo := 0
@export_group("Condicoes")
@export var lento_passos := 0
@export_range(0.55, 1.0) var lento_fator := 1.0
@export var veneno_dano := 0.0
@export var veneno_vezes := 0
@export var veneno_intervalo := 0
@export var marca_passos := 0
@export_group("Remedio")
## Vida que devolve a quem e do time, e quanto a adrenalina acelera.
@export var cura := 0.0
@export var pressa_fator := 1.0
@export_group("Efeito deixado")
@export var efeito_passos := 0
@export var efeito_raio := 0.0
@export var efeito_vida := 0.0
@export_group("Dicas para o bot")
@export var bot_de := 0.0
@export var bot_ate := 0.0
@export var bot_combo := false

const QUENTE_PREPARO := 0.7
const QUENTE_DANO := 1.2

var _quente: DadosPoder


## Versao da troca quente: sai antes e bate mais forte.
func quente() -> DadosPoder:
	if _quente == null:
		_quente = duplicate()
		_quente.preparo = maxi(AVISO_MINIMO, floori(preparo * QUENTE_PREPARO))
		_quente.dano = dano * QUENTE_DANO
		_quente.dano_minimo = dano_minimo * QUENTE_DANO
	return _quente


func validar() -> PackedStringArray:
	var p := super()
	if recarga < 0:
		p.append("recarga negativa")
	if preparo < AVISO_MINIMO:
		p.append("aviso menor que %d passos" % AVISO_MINIMO)
	if batidas < 1 or (batidas > 1 and intervalo < 1):
		p.append("varias batidas precisam de intervalo")
	if meia_largura < 0.0 or limite < 0:
		p.append("meia_largura ou limite negativo")
	if custo < 0.0:
		p.append("custo negativo")
	if cargas < 1:
		p.append("cargas deve ser pelo menos 1")
	if bot_ate <= bot_de:
		p.append("faixa de uso do bot vazia")
	return p
