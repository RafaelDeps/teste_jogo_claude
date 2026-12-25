class_name DadosLutador
extends Resource

@export var nome := ""
## Lutador de treino nao tem poderes e nao aparece na tela de escolha.
@export var treino := false
## Ainda sendo experimentado: aparece com uma etiqueta. Nao muda regra nenhuma.
@export var em_teste := false
@export var cor := Color.WHITE
@export var cor_alternativa := Color.BLACK
@export var pulos := 2
@export_group("Status")
## Multiplicam os valores gerais: 1 e o comum. No dash, menor recarrega mais rapido.
@export var fator_vida := 1.0
@export var fator_velocidade := 1.0
@export var fator_dano := 1.0
@export var fator_dash := 1.0
@export_group("Golpes")
@export var leves: Array[DadosGolpe] = []
@export var pesado: DadosGolpe
@export var aereo: DadosGolpe
@export_group("Combos")
## Sete comandos proprios. Vazio, luta com a sequencia comum de quatro leves.
@export var combos: Array[DadosCombo] = []
## Como ele luta, em uma linha.
@export var jeito := ""
## Golpes comuns no meio dos comandos: leve depois de uma pausa, pesado que abre, pesado no meio, segundo e terceiro no ar.
@export var leve_ritmo: DadosGolpe
@export var pesado_abre: DadosGolpe
@export var pesado_meio: DadosGolpe
@export var aereo_2: DadosGolpe
@export var aereo_3: DadosGolpe
@export_group("Kit")
@export var poderes: Array[DadosPoder] = []
@export var passiva: StringName
@export var especial: DadosPoder
## Terceiro pulo que puxa. So quem tem, usa.
@export var corrente: DadosCorrente
## A outra forma de quem muda de corpo no meio da luta.
@export var outra: DadosLutador


const FAIXAS := { &"fator_vida": Vector2(0.7, 1.4), &"fator_velocidade": Vector2(0.85, 1.25), &"fator_dano": Vector2(0.7, 1.4),
	&"fator_dash": Vector2(0.5, 1.5) }
## Quanto o fator muda por marca na ficha. No dash, menos e melhor.
const POR_MARCA := { &"fator_vida": 0.15, &"fator_velocidade": 0.1, &"fator_dano": 0.15, &"fator_dash": -0.2 }


const COMBOS := 7
const LETRAS_DO_JEITO := 48

var _arvore: ArvoreCombos


func arvore() -> ArvoreCombos:
	if _arvore == null:
		_arvore = ArvoreCombos.new(self)
	return _arvore


## Vida, velocidade, dano e dash, de 1 a 5, para a ficha. O comum e 3.
func marcas() -> Array[int]:
	var saida: Array[int] = []
	for campo: StringName in POR_MARCA:
		saida.append(clampi(roundi(3.0 + (get(campo) - 1.0) / POR_MARCA[campo]), 1, 5))
	return saida


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if cor == cor_alternativa:
		p.append("as duas cores sao iguais")
	if leves.size() < 4 or leves.size() > 5 or pesado == null or aereo == null:
		p.append("faltam golpes comuns")
	if pulos < 1:
		p.append("precisa de pelo menos 1 pulo")
	if not treino and (poderes.size() != 3 or passiva.is_empty() or especial == null):
		p.append("precisa de 3 poderes, 1 passiva e 1 especial")
	for campo: StringName in FAIXAS:
		var faixa: Vector2 = FAIXAS[campo]
		if get(campo) < faixa.x - 0.001 or get(campo) > faixa.y + 0.001:
			p.append("%s fora da faixa" % campo)
	if not combos.is_empty():
		p.append_array(_validar_combos())
	if corrente:
		p.append_array(corrente.validar())
	if outra:
		p.append_array(outra.validar())
		for campo: String in ["fator_vida", "fator_dash", "pulos", "passiva", "especial"]:
			if get(campo) != outra.get(campo):
				p.append("as duas formas tem %s diferente" % campo)
		if (poderes + outra.poderes).any(func(x: DadosPoder) -> bool: return x.cargas > 1):
			p.append("quem muda de corpo nao guarda usos")
	return p


func _validar_combos() -> PackedStringArray:
	var p := PackedStringArray()
	for c in combos:
		if c == null:
			return ["combo vazio"]
		p.append_array(c.validar())
	if not p.is_empty():
		return p
	if combos.size() != COMBOS:
		p.append("a lista precisa de %d combos" % COMBOS)
	if jeito.is_empty() or jeito.length() > LETRAS_DO_JEITO:
		p.append("jeito vazio ou comprido")
	var comandos := {}
	var titulos := {}
	var papeis := [0, 0, 0]
	var facil := false
	var com_pausa := false
	for c in combos:
		comandos[c.comando] = true
		titulos[c.titulo] = true
		papeis[c.papel] += 1
		var pausa := DadosCombo.PAUSA in c.comando
		com_pausa = com_pausa or pausa
		facil = facil or not (pausa or "P" in c.comando or DadosCombo.no_ar(c.comando))
	if comandos.size() != combos.size() or titulos.size() != combos.size():
		p.append("combo repetido")
	if not facil or not com_pausa:
		p.append("falta um combo so de leves ou um com pausa")
	if papeis[DadosCombo.Papel.SOBE] != 1 or papeis[DadosCombo.Papel.DESCE] != 1:
		p.append("precisa de um que joga para cima e um que derruba")
	for no in ArvoreCombos.new(self).nos.slice(2):
		if no.golpe == null:
			p.append("falta o golpe comum de um lugar da lista")
		elif not no.filhos.is_empty() and (no.golpe.arremessa() or no.golpe.atordoamento <= 0):
			p.append("%s esta no meio de um comando e nao segura o inimigo" % no.golpe.nome)
	return p
