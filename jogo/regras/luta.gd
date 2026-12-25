class_name Luta
extends RefCounted
## A simulacao inteira. So `avancar` muda o estado. Ver contracts/regras.md.

var config: ConfigLuta
var gerais: DadosGerais
var lutadores: Array[Lutador] = []
var partida: Partida
var eventos: Array[Evento] = []
## O que os poderes deixaram na arena.
var efeitos: Array[Efeito] = []
## Por onde cada um passou nos ultimos passos. So com DJ na luta: ver KitDj.
var rastro: Array[PackedVector3Array] = []
var passo := 0
## Passos que faltam da pausa de impacto.
var pausa := 0
var rng := RandomNumberGenerator.new()


func _init(c: ConfigLuta, semente: int) -> void:
	config = c
	gerais = c.gerais
	rng.seed = semente
	for i in c.lutadores.size():
		var l := Lutador.new()
		l.indice = i
		l.time = c.times[i] if i < c.times.size() else i
		l.dados = c.lutadores[i]
		lutadores.append(l)
	if config.mapa:
		config.mapa.preparar()
	partida = Partida.new()
	partida.preparar_round(self)


## Atalho do duelo.
func avancar(a: Comando, b: Comando) -> void:
	avancar_todos([a, b])


func avancar_todos(comandos: Array[Comando]) -> void:
	passo += 1
	eventos = []
	for l in lutadores:
		Alvo.escolher(self, l, comandos[l.indice])
	var lutando := partida.fase == Partida.Fase.LUTANDO
	if lutando:
		for i in lutadores.size():
			Combate.guardar(self, lutadores[i], comandos[i])
	if pausa > 0:
		pausa -= 1
		return
	for l in lutadores:
		Combos.segurar(self, l)
	for i in lutadores.size():
		Combate.contar(self, lutadores[i])
	var ordem := _ordem()
	for i in ordem:
		Combate.decidir(self, lutadores[i], comandos[i] if lutando else Comando.new())
	for i in lutadores.size():
		Movimento.mover(self, lutadores[i], comandos[i] if lutando else Comando.new())
	Arena.limitar(self)
	if lutando:
		KitDj.gravar(self)
		KitEntregadora.avancar(self)
		for i in ordem:
			Poder.agir(self, lutadores[i])
		Efeitos.avancar(self)
		Combate.acertar(self)
		KitCampea.plateia(self)
		for l in lutadores:
			Combate.queimar(self, l)
			Condicoes.avancar(self, l)
	partida.avancar(self)


## Quem comeca alterna a cada passo, para a ordem nao dar vantagem. Dois especiais juntos: sorteio.
func _ordem() -> PackedInt32Array:
	var n := lutadores.size()
	var pedindo := 0
	for l in lutadores:
		pedindo += 1 if l.comando_guardado == Comando.Acao.ESPECIAL else 0
	var primeiro := rng.randi_range(0, n - 1) if pedindo > 1 else passo % n
	var ordem := PackedInt32Array()
	for i in n:
		ordem.append((primeiro + i) % n)
	return ordem


## Quem `l` mira agora.
func inimigo_de(l: Lutador) -> Lutador:
	return lutadores[l.alvo]


func hostis(a: Lutador, b: Lutador) -> bool:
	return a.time != b.time


## Todos os inimigos de pe, do mais perto ao mais longe.
func inimigos_de(l: Lutador) -> Array[Lutador]:
	return inimigos_perto(l, l.posicao)


func inimigos_perto(l: Lutador, onde: Vector3) -> Array[Lutador]:
	var lista: Array[Lutador] = []
	for x in lutadores:
		if hostis(l, x) and x.estado != Lutador.Estado.DERROTADO:
			lista.append(x)
	if lista.size() > 1:
		lista.sort_custom(func(a: Lutador, b: Lutador) -> bool:
			var da := a.posicao.distance_squared_to(onde)
			var db := b.posicao.distance_squared_to(onde)
			return da < db or (da == db and a.indice < b.indice))
	return lista


## Um efeito pode ferir `l`?
func ameaca(e: Efeito, l: Lutador) -> bool:
	return hostis(lutadores[e.dono], l)


func quantos_times() -> int:
	var maior := 0
	for l in lutadores:
		maior = maxi(maior, l.time)
	return maior + 1


func avisar(tipo: Evento.Tipo, quem: int, posicao := Vector3.ZERO, forca := 0.0, nome := &"", em := -1) -> void:
	eventos.append(Evento.new(tipo, quem, posicao, forca, nome, em))


func resumo() -> int:
	return hash([passo, pausa, rng.state, partida.resumo(), lutadores.map(func(l: Lutador) -> int: return l.resumo()),
			efeitos.map(func(e: Efeito) -> int: return e.resumo())])
