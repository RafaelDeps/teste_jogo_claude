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
var passo := 0
## Passos que faltam da pausa de impacto.
var pausa := 0
var rng := RandomNumberGenerator.new()


func _init(c: ConfigLuta, semente: int) -> void:
	config = c
	gerais = c.gerais
	rng.seed = semente
	for i in 2:
		var l := Lutador.new()
		l.indice = i
		l.dados = c.lutadores[i]
		lutadores.append(l)
	partida = Partida.new()
	partida.preparar_round(self)


func avancar(a: Comando, b: Comando) -> void:
	passo += 1
	eventos = []
	var comandos: Array[Comando] = [a, b]
	var lutando := partida.fase == Partida.Fase.LUTANDO
	if lutando:
		for i in 2:
			Combate.guardar(self, lutadores[i], comandos[i])
	if pausa > 0:
		pausa -= 1
		return
	for i in 2:
		Combate.contar(self, lutadores[i])
	var primeiro := _quem_decide_primeiro()
	for i: int in [primeiro, 1 - primeiro]:
		Combate.decidir(self, lutadores[i], comandos[i] if lutando else Comando.new())
	for i in 2:
		Movimento.mover(self, lutadores[i], comandos[i] if lutando else Comando.new())
	Arena.limitar(self)
	if lutando:
		for i: int in [primeiro, 1 - primeiro]:
			Poder.agir(self, lutadores[i])
		Efeitos.avancar(self)
		Combate.acertar(self)
		for l in lutadores:
			Combate.queimar(self, l)
	partida.avancar(self)


## Alterna a cada passo, para a ordem nao dar vantagem. Dois especiais juntos: sorteio.
func _quem_decide_primeiro() -> int:
	for l in lutadores:
		if l.comando_guardado != Comando.Acao.ESPECIAL:
			return passo % 2
	return rng.randi_range(0, 1)


func inimigo_de(l: Lutador) -> Lutador:
	return lutadores[1 - l.indice]


func avisar(tipo: Evento.Tipo, quem: int, posicao := Vector3.ZERO, forca := 0.0, nome := &"") -> void:
	eventos.append(Evento.new(tipo, quem, posicao, forca, nome))


func resumo() -> int:
	return hash([passo, pausa, rng.state, partida.resumo(), lutadores[0].resumo(), lutadores[1].resumo(),
			efeitos.map(func(e: Efeito) -> int: return e.resumo())])
