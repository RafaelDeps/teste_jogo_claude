class_name AjudaLuta
extends RefCounted
## Monta lutas para os testes com valores proprios, para que ajustar dados/ nao quebre regra.


static func gerais() -> DadosGerais:
	var g := DadosGerais.new()
	g.vida = 1000.0
	g.velocidade = 8.0
	g.passos_aceleracao = 6
	g.passos_aceleracao_ar = 12
	g.gravidade = 32.0
	g.gravidade_golpeando = 0.4
	g.forca_pulo = 11.5
	g.dash_passos = 14
	g.dash_velocidade = 20.0
	g.dash_imune = 6
	g.dash_cargas = 2
	g.dash_recarga = 45
	g.dash_cancela = 8
	g.guarda_comando = 8
	g.defesa_passa_poder = 0.3
	g.defesa_passa_comum = 0.0
	g.parry_janela = 15
	g.parry_erro = 15
	g.parry_especial = 10.0
	g.defesa_presa = 8
	g.exposto = 30
	g.muro_dano = 40.0
	g.muro_volta = 0.4
	g.muro_subida = 7.0
	g.altura_maxima = 8.0
	g.combo_livre = 2
	g.combo_queda = 0.1
	g.combo_minimo = 0.3
	g.combo_max_acertos = 15
	g.combo_max_passos = 150
	g.levantar = 20
	g.raio_arena = 12.0
	g.raio_corpo = 0.5
	g.altura_corpo = 1.8
	g.passos_round = 5400
	g.passos_abertura = 0
	g.passos_fim_round = 10
	g.rounds_para_vencer = 2
	g.vida_desempate = 200.0
	g.distancia_inicial = 6.0
	g.provocar_passos = 60
	g.provocar_especial = 15.0
	return g


static func golpe(nome: StringName, p: int, a: int, r: int, dano: float, preso: int) -> DadosGolpe:
	var g := DadosGolpe.new()
	g.nome = nome
	g.preparo = p
	g.ativo = a
	g.recuperacao = r
	g.dano = dano
	g.atordoamento = preso
	g.alcance = 1.2
	g.altura = 1.1
	g.raio = 0.9
	g.avanco = 0.0
	return g


static func lutador() -> DadosLutador:
	var tudo := _flags([Comando.Acao.LEVE, Comando.Acao.PESADO, Comando.Acao.DASH, Comando.Acao.PULO])
	var saida := _flags([Comando.Acao.DASH, Comando.Acao.PULO])
	var l := DadosLutador.new()
	l.nome = "teste"
	l.treino = true
	l.pulos = 2
	for i in 3:
		var g := golpe("leve_%d" % (i + 1), 5, 3, 10, 30.0, 20)
		g.cancela_em = tudo
		l.leves.append(g)
	var fim := golpe("leve_4", 9, 4, 20, 70.0, 0)
	fim.arremesso = Vector2(14, 7)
	fim.cancela_em = saida
	l.leves.append(fim)
	l.pesado = golpe("pesado", 14, 4, 22, 110.0, 0)
	l.pesado.arremesso = Vector2(18, 8)
	l.pesado.cancela_em = saida
	l.aereo = golpe("aereo", 6, 4, 12, 45.0, 24)
	l.aereo.levanta = 4.0
	l.aereo.cancela_em = saida
	return l


static func luta(distancia := 6.0, semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais()
	c.gerais.distancia_inicial = distancia
	c.lutadores = [lutador(), lutador()]
	return Luta.new(c, semente)


## Poderes de dados/, com status comuns: cada regra e conferida sem o peso de cada um.
static func de_verdade(nome: String) -> DadosLutador:
	var d: DadosLutador = load("res://dados/lutadores/%s.tres" % nome).duplicate()
	for campo: StringName in DadosLutador.FAIXAS:
		d.set(campo, 1.0)
	return d


## Luta com um lutador de verdade contra o de teste. Os poderes vem de dados/.
static func luta_com(nome: String, distancia := 4.0, semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais()
	c.gerais.distancia_inicial = distancia
	c.lutadores = [de_verdade(nome), lutador()]
	return Luta.new(c, semente)


## Lutadores de teste, um por item de `times`.
static func luta_de(times: Array) -> Luta:
	return luta_com_todos([], times)


## Vazio na lista e o lutador de teste.
static func luta_com_todos(nomes: Array, times: Array, semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais()
	c.times = PackedInt32Array(times)
	for i in times.size():
		var nome: String = nomes[i] if i < nomes.size() else ""
		c.lutadores.append(de_verdade(nome) if nome else lutador())
	return Luta.new(c, semente)


static func travado(em: int, acao := Comando.Acao.NENHUMA) -> Comando:
	var c := Comando.new()
	c.alvo = em
	c.apertar(acao)
	return c


static func solto(olhar: Vector3) -> Comando:
	var c := Comando.new()
	c.alvo = Comando.SOLTO
	c.olhar = olhar
	return c


## Como `passar`, para qualquer numero de lutadores. `comandos` vai do indice ao comando dele.
static func passar_todos(l: Luta, n: int, comandos := {}) -> void:
	for passo in n:
		var c: Array[Comando] = []
		for i in l.lutadores.size():
			c.append(comandos.get(i, Comando.new()))
		l.avancar_todos(c)


static func pedir(acao := Comando.Acao.NENHUMA, mover := Vector2.ZERO, defender := false) -> Comando:
	var c := Comando.new()
	c.mover = mover
	c.defender = defender
	c.apertar(acao)
	return c


## Avanca n passos com os dois parados (ou repetindo os comandos dados, sem reapertar acoes).
static func passar(l: Luta, n: int, a: Comando = null, b: Comando = null) -> void:
	for i in n:
		l.avancar(a if a else Comando.new(), b if b else Comando.new())


## Aperta o parry e espera, `n` passos ao todo.
static func aparar(l: Luta, n: int, quem := 1) -> void:
	l.avancar(pedir(Comando.Acao.APARAR if quem == 0 else Comando.Acao.NENHUMA), pedir(Comando.Acao.APARAR if quem == 1 else Comando.Acao.NENHUMA))
	passar(l, n - 1)


## Avanca ate a condicao valer. Devolve quantos passos levou, ou -1.
static func ate(l: Luta, limite: int, condicao: Callable, a: Comando = null, b: Comando = null) -> int:
	for i in limite:
		if condicao.call():
			return i
		passar(l, 1, a, b)
	return limite if condicao.call() else -1


static func teve(l: Luta, tipo: Evento.Tipo) -> bool:
	return l.eventos.any(func(e: Evento) -> bool: return e.tipo == tipo)


static func _flags(acoes: Array) -> int:
	var f := 0
	for a: int in acoes:
		f |= Comando.bit(a)
	return f
