class_name BotCombos
extends RefCounted
## Escolhe um comando da lista e diz qual e o proximo toque, no tempo de quem aperta com o dedo.

## Uma parte das pausas vai ate a segunda metade, para pegar quem se solta sem se proteger.
const CHANCE_DE_ISCA := 0.15
## Vontade de erguer o inimigo quando da para pular atras.
const CHANCE_DE_ERGUER := 0.35
## O pesado abre mais devagar: usa menos do que a lista pediria.
const PARTE_NO_PESADO := 0.6

## Onde o comando escolhido acaba, e em que passo da espera sai o toque depois da pausa.
var _meta := -1
var _de := -1
var _aperta_em := 0
var _proximo := Comando.Acao.NENHUMA


## O primeiro golpe. Quem tem comandos que comecam no pesado abre com ele de vez em quando.
func abrir(eu: Lutador, d: DadosBot, rng: RandomNumberGenerator) -> Comando.Acao:
	if d.repertorio == DadosBot.Repertorio.LEVES:
		return Comando.Acao.LEVE
	var daqui := 0
	var no_pesado := 0
	for c in eu.dados.combos:
		if DadosCombo.no_ar(c.comando) == eu.no_ar():
			daqui += 1
			no_pesado += 1 if c.comando.trim_prefix("ar: ").begins_with("P") else 0
	if no_pesado == 0:
		return Comando.Acao.LEVE
	return Comando.Acao.PESADO if rng.randf() < PARTE_NO_PESADO * no_pesado / daqui else Comando.Acao.LEVE


## O golpe pegou: o toque que vem agora, ou NENHUMA. Se for toque com pausa, `esperar` o solta na hora.
func seguir(luta: Luta, eu: Lutador, d: DadosBot, rng: RandomNumberGenerator) -> Comando.Acao:
	_de = -1
	var arvore := eu.dados.arvore()
	var no := arvore.nos[eu.combo_no]
	if d.repertorio == DadosBot.Repertorio.LEVES:
		return Comando.Acao.LEVE if no.toques < d.combo and no.so_leves and not no.no_ar and arvore.depois(eu.combo_no, Comando.Acao.LEVE, false) >= 0 else Comando.Acao.NENHUMA
	# Combo novo, escolha nova: sem isto ele repetiria o mesmo a luta inteira.
	if no.toques == 1:
		_meta = -1
	var passos := _caminho(arvore, eu.combo_no, _meta)
	if passos.is_empty():
		_meta = _escolher(luta, eu, arvore, d, rng)
		passos = _caminho(arvore, eu.combo_no, _meta)
	if passos.is_empty():
		return Comando.Acao.NENHUMA
	var toque: int = passos[0]
	if toque < ArvoreCombos.COM_PAUSA:
		return toque as Comando.Acao
	_proximo = (toque - ArvoreCombos.COM_PAUSA) as Comando.Acao
	_de = eu.combo_no
	var g := luta.gerais
	var meio := g.ritmo_pausa / 2
	_aperta_em = g.ritmo_folga + (rng.randi_range(meio + 2, g.ritmo_pausa - 2) if rng.randf() < CHANCE_DE_ISCA else rng.randi_range(2, meio - 1))
	return Comando.Acao.NENHUMA


## Esta no meio de uma pausa que ele mesmo escolheu fazer?
func pausando(eu: Lutador) -> bool:
	return _de > 0 and eu.combo_no == _de and eu.estado in [Lutador.Estado.LIVRE, Lutador.Estado.ATACANDO]


## A pausa esta aberta e ele nao escolheu usa-la: um golpe agora sairia trocado.
func fora_do_ritmo(luta: Luta, eu: Lutador) -> bool:
	return Combos.esperando(eu) and eu.combo_espera >= luta.gerais.ritmo_folga


## O toque da pausa, no passo certo; antes dele, NENHUMA.
func esperar(eu: Lutador) -> Comando.Acao:
	if eu.estado != Lutador.Estado.LIVRE or eu.combo_espera < _aperta_em:
		return Comando.Acao.NENHUMA
	_de = -1
	return _proximo


## Fim de comando ao alcance daqui, por sorteio. Erguer so interessa a quem ainda pode pular.
func _escolher(luta: Luta, eu: Lutador, arvore: ArvoreCombos, d: DadosBot, rng: RandomNumberGenerator) -> int:
	var metas: Array[int] = []
	var chance := CHANCE_DE_ERGUER if not (d.le_pausa and BotPoderes.boca_pronta(luta, eu)) else 1.0
	var ergue := -1
	for i in arvore.nos.size():
		if not arvore.nos[i].fim or i == eu.combo_no:
			continue
		var passos := _caminho(arvore, eu.combo_no, i)
		if passos.is_empty() or (d.repertorio != DadosBot.Repertorio.TUDO and passos.any(func(t: int) -> bool: return t >= ArvoreCombos.COM_PAUSA)):
			continue
		if sobe(eu, i):
			ergue = i
		else:
			metas.append(i)
	if ergue >= 0 and eu.pulos_restantes > 0 and (metas.is_empty() or rng.randf() < chance):
		return ergue
	return metas[rng.randi_range(0, metas.size() - 1)] if not metas.is_empty() else -1


static func sobe(eu: Lutador, no: int) -> bool:
	var golpe := eu.dados.arvore().nos[no].golpe
	return eu.dados.combos.any(func(c: DadosCombo) -> bool: return c.golpe == golpe and c.papel == DadosCombo.Papel.SOBE)


## Toques que levam de um no ao outro, ou vazio.
static func _caminho(arvore: ArvoreCombos, de: int, ate: int) -> Array[int]:
	if ate < 0:
		return []
	for toque: int in arvore.nos[de].filhos:
		var filho: int = arvore.nos[de].filhos[toque]
		if filho == ate:
			return [toque]
		var resto := _caminho(arvore, filho, ate)
		if not resto.is_empty():
			resto.push_front(toque)
			return resto
	return []
