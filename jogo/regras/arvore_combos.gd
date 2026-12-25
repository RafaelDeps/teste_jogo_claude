class_name ArvoreCombos
extends RefCounted
## A lista de comandos em forma de arvore: cada toque leva a um no, e cada no tem o golpe que sai.

const CHAO := 0
const AR := 1
const COM_PAUSA := 16

class No:
	extends RefCounted
	var golpe: DadosGolpe
	var filhos := {}
	var tem_pausa := false
	## Acaba um comando da lista.
	var fim := false
	var no_ar := false
	## Quantos toques ate aqui, e se foram todos leves.
	var toques := 0
	var so_leves := true
	var titulo := ""

var nos: Array[No] = [No.new(), No.new()]


func _init(d: DadosLutador) -> void:
	nos[AR].no_ar = true
	for c in d.combos:
		_por(d, c)
	if d.combos.is_empty():
		var no := CHAO
		for g in d.leves:
			no = _filho(no, Comando.Acao.LEVE, false, g)
	for raiz: int in [CHAO, AR]:
		if depois(raiz, Comando.Acao.LEVE, false) < 0:
			_filho(raiz, Comando.Acao.LEVE, false, d.aereo if raiz == AR else d.leves[0])
		if depois(raiz, Comando.Acao.PESADO, false) < 0:
			_filho(raiz, Comando.Acao.PESADO, false, d.pesado)


## O no de um toque a partir de outro, ou -1.
func depois(no: int, acao: Comando.Acao, pausa: bool) -> int:
	return nos[no].filhos.get(acao + (COM_PAUSA if pausa else 0), -1)


func _por(d: DadosLutador, c: DadosCombo) -> void:
	var no := AR if DadosCombo.no_ar(c.comando) else CHAO
	var toques := c.toques()
	for i in toques.size():
		var acao: Comando.Acao = toques[i][0]
		var pausa: bool = toques[i][1]
		var ja := depois(no, acao, pausa)
		no = ja if ja >= 0 else _filho(no, acao, pausa, _comum(d, nos[no], acao, pausa))
	nos[no].golpe = c.golpe
	nos[no].fim = true
	nos[no].titulo = c.titulo


func _filho(pai: int, acao: Comando.Acao, pausa: bool, golpe: DadosGolpe) -> int:
	var no := No.new()
	no.golpe = golpe
	no.no_ar = nos[pai].no_ar
	no.toques = nos[pai].toques + 1
	no.so_leves = nos[pai].so_leves and acao == Comando.Acao.LEVE
	nos.append(no)
	nos[pai].filhos[acao + (COM_PAUSA if pausa else 0)] = nos.size() - 1
	nos[pai].tem_pausa = nos[pai].tem_pausa or pausa
	return nos.size() - 1


## Golpe de quem ainda esta no meio de um comando.
static func _comum(d: DadosLutador, pai: No, acao: Comando.Acao, pausa: bool) -> DadosGolpe:
	if acao == Comando.Acao.PESADO:
		return d.pesado_abre if pai.toques == 0 and not pai.no_ar else d.pesado_meio
	if pai.no_ar:
		return [d.aereo, d.aereo_2, d.aereo_3, d.aereo_2][mini(pai.toques, 3)]
	return d.leve_ritmo if pausa else d.leves[mini(pai.toques, d.leves.size() - 1)]
