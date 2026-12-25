class_name Poses
extends RefCounted
## Poses do corpo por acao, feitas a mao. Cada uma so diz o que muda em relacao ao descanso.
## Medidas a partir do pe do lutador; frente em -Z, direita em +X. Angulos em radianos.
##
## quadril: deslocamento do quadril. corpo: giro do corpo inteiro. tronco: inclina e torce so o tronco.
## cabeca: para onde olha. mao_*, pe_*: alvo de punho e tornozelo. punho_*: tamanho do punho.
## boca: 0 fechada, 1 aberta; so vale para quem tem o queixo solto.
## dedos_*: 0 aberta, 1 fechada; punho grande fecha a mao, e valor negativo a mantem aberta.

const DESCANSO := {
	"quadril": Vector3(0, -0.07, 0), "corpo": Vector3.ZERO, "tronco": Vector3(-0.14, -0.4, 0), "cabeca": Vector3(-0.05, 0, 0),
	"mao_e": Vector3(-0.27, 1.17, -0.4), "mao_d": Vector3(0.3, 1.05, -0.2),
	"pe_e": Vector3(-0.2, 0.12, -0.24), "pe_d": Vector3(0.24, 0.12, 0.24), "punho_e": 1.0, "punho_d": 1.0,
	"dedos_e": 0.35, "dedos_d": 0.35, "boca": 0.0,
}

## Por golpe: `preparo`, uma pose por batida em `acerto`, e `volta` se a recuperacao tiver gesto proprio.
const BASE := {
	&"leve_1": {
		"preparo": { "tronco": Vector3(-0.05, -0.95, 0), "mao_d": Vector3(0.45, 1.15, 0.4), "mao_e": Vector3(-0.2, 1.2, -0.5) },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.16), "tronco": Vector3(-0.3, 0.75, 0), "mao_d": Vector3(0.02, 1.24, -1.25),
			"mao_e": Vector3(-0.4, 1.0, 0.2), "pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.45 }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(-0.05, 0.85, 0), "mao_e": Vector3(-0.5, 1.1, 0.4), "mao_d": Vector3(0.25, 1.2, -0.45) },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.2), "tronco": Vector3(-0.28, -0.85, 0.1), "mao_e": Vector3(0.0, 1.2, -1.3),
			"mao_d": Vector3(0.42, 1.0, 0.2), "pe_d": Vector3(0.22, 0.12, -0.4), "pe_e": Vector3(-0.24, 0.12, 0.35), "punho_e": 1.5 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.26, 0), "tronco": Vector3(-0.35, -0.8, 0), "mao_d": Vector3(0.4, 0.6, 0.25) },
		"acerto": [{ "quadril": Vector3(0, 0.1, -0.15), "tronco": Vector3(0.25, 0.7, 0), "cabeca": Vector3(0.3, 0, 0),
			"mao_d": Vector3(0.05, 1.9, -0.85), "mao_e": Vector3(-0.45, 0.9, 0.2), "pe_d": Vector3(0.2, 0.3, 0.1), "punho_d": 1.55 }],
	},
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 1.0, 0), "tronco": Vector3(-0.2, 0.5, 0), "pe_d": Vector3(0.3, 0.55, 0.35),
			"mao_e": Vector3(-0.5, 1.2, 0.2), "mao_d": Vector3(0.5, 1.2, 0.1) },
		"acerto": [{ "corpo": Vector3(0.15, -0.35, 0), "tronco": Vector3(0.4, -0.5, 0), "pe_d": Vector3(0.05, 1.2, -1.15),
			"mao_e": Vector3(-0.55, 1.1, 0.35), "mao_d": Vector3(0.5, 0.95, 0.4), "quadril": Vector3(0, 0.03, -0.1) }],
	},
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.03, 0.12), "tronco": Vector3(0.5, 0, 0), "cabeca": Vector3(0.1, 0, 0),
			"mao_e": Vector3(-0.13, 1.95, 0.4), "mao_d": Vector3(0.13, 1.95, 0.4), "pe_e": Vector3(-0.22, 0.4, -0.35),
			"punho_e": 1.3, "punho_d": 1.3 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.25), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(-0.2, 0, 0),
			"mao_e": Vector3(-0.13, 0.75, -1.2), "mao_d": Vector3(0.13, 0.75, -1.2), "pe_e": Vector3(-0.25, 0.12, -0.6),
			"pe_d": Vector3(0.25, 0.12, 0.45), "punho_e": 1.8, "punho_d": 1.8 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.5, 0, 0), "pe_d": Vector3(0.18, 0.7, 0.1), "pe_e": Vector3(-0.18, 0.6, 0.1) },
		"acerto": [{ "corpo": Vector3(0.45, 0.2, 0.2), "tronco": Vector3(-0.3, 0.3, 0), "pe_d": Vector3(0.05, 0.1, -0.75),
			"pe_e": Vector3(-0.2, 0.55, 0.05), "mao_e": Vector3(-0.6, 1.4, 0.2), "mao_d": Vector3(0.55, 1.45, 0.3) }],
	},
}

## Quem tem golpes comuns so seus, pela passiva.
const DE_QUEM := { &"no_ritmo": PosesDj.COMUNS, &"ar": PosesElementos.COMUNS, &"tinta_fresca": PosesTinta.COMUNS, &"coleira": PosesInvocadora.COMUNS, &"corrente": PosesApostador.COMUNS, &"troca_quente": PosesArsenal.COMUNS, &"fio": PosesRonin.COMUNS, &"plateia": PosesCampea.COMUNS, &"embalo": PosesEntregadora.COMUNS, &"diagnostico": PosesMedica.COMUNS, &"ferro_velho": PosesSucateiro.COMUNS, &"ginga": PosesCapoeirista.COMUNS, &"maldicao": PosesMaldita.COMUNS, &"gasolina": PosesMotoqueira.COMUNS, &"sangue_na_voz": PosesVocalista.COMUNS }
## Todos os golpes com nome, de todos: o roubo do Sombra faz o especial de qualquer um.
static var GOLPES := _juntar()

## Preso na mao de alguem: atravessado no alto da cabeca, dobrado no ombro, ou de cabeca para baixo.
const NO_ALTO := { "corpo": Vector3(1.5, PI / 2, 0), "quadril": Vector3(0, -0.52, 0), "tronco": Vector3(0.25, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_e": Vector3(-0.55, 1.75, 0.35), "mao_d": Vector3(0.6, 1.6, 0.3),
	"pe_e": Vector3(-0.2, 0.3, 0.3), "pe_d": Vector3(0.22, 0.2, -0.15), "dedos_e": -0.6, "dedos_d": -0.6 }
const NO_OMBRO := { "corpo": Vector3(-0.35, 0, 0), "quadril": Vector3(0, 0.22, 0.05), "tronco": Vector3(-1.1, 0, 0), "cabeca": Vector3(0.2, 0, 0.1), "mao_e": Vector3(-0.35, 0.95, -0.75), "mao_d": Vector3(0.35, 1.0, -0.75),
	"pe_e": Vector3(-0.2, 0.3, -0.45), "pe_d": Vector3(0.2, 0.22, -0.3), "dedos_e": -0.6, "dedos_d": -0.6 }
const DE_CABECA := { "corpo": Vector3(PI, 0, 0), "quadril": Vector3(0, 0.12, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.55, 1.5, -0.1), "mao_d": Vector3(0.55, 1.6, 0.1),
	"pe_e": Vector3(-0.25, 0.25, 0.25), "pe_d": Vector3(0.25, 0.2, -0.2), "dedos_e": -0.6, "dedos_d": -0.6 }

## As duas pontas da ginga: perna direita atras, perna esquerda atras.
const GINGA_E := { "quadril": Vector3(-0.15, -0.24, 0), "tronco": Vector3(-0.35, 0.5, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_e": Vector3(-0.15, 1.25, -0.5), "mao_d": Vector3(0.7, 0.95, 0.3), "pe_e": Vector3(-0.32, 0.12, -0.1), "pe_d": Vector3(0.25, 0.12, 0.62) }
const GINGA_D := { "quadril": Vector3(0.15, -0.24, 0), "tronco": Vector3(-0.35, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.15, 1.25, -0.5), "mao_e": Vector3(-0.7, 0.95, 0.3), "pe_d": Vector3(0.32, 0.12, -0.1), "pe_e": Vector3(-0.25, 0.12, 0.62) }

const DASH := { "quadril": Vector3(0, -0.2, 0), "corpo": Vector3(-0.75, 0, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.2, 0, 0),
	"mao_e": Vector3(-0.42, 0.95, 0.5), "mao_d": Vector3(0.42, 0.95, 0.5), "pe_e": Vector3(-0.15, 0.2, 0.25), "pe_d": Vector3(0.15, 0.35, 0.05) }
## Pendurado na corrente, com o corpo esticado atras da mao. De lado, o corpo inteiro deita no rumo.
const PUXADO := { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.12, 0.5, 0), "cabeca": Vector3(0.45, 0, 0),
	"mao_d": Vector3(0.12, 2.15, -0.05), "mao_e": Vector3(-0.5, 0.75, 0.3), "pe_e": Vector3(-0.12, 0.0, 0.3), "pe_d": Vector3(0.14, 0.3, 0.1), "punho_d": 1.35 }
const PUXADO_DE_LADO := { "corpo": Vector3(-1.2, 0, 0), "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.1, 0.5, 0), "cabeca": Vector3(0.6, 0, 0),
	"mao_d": Vector3(0.1, 2.15, 0.05), "mao_e": Vector3(-0.55, 0.8, 0.25), "pe_e": Vector3(-0.14, 0.0, 0.25), "pe_d": Vector3(0.16, 0.35, 0.3), "punho_d": 1.35 }
const GUARDA := { "quadril": Vector3(0, -0.2, 0.08), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(-0.3, 0, 0),
	"mao_e": Vector3(-0.13, 1.28, -0.4), "mao_d": Vector3(0.13, 1.18, -0.44), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.3) }
const ATORDOADO := { "quadril": Vector3(0, -0.08, 0.15), "tronco": Vector3(0.6, 0.25, 0), "cabeca": Vector3(0.7, 0.2, 0.2),
	"mao_e": Vector3(-0.6, 1.2, -0.3), "mao_d": Vector3(0.6, 1.05, -0.35), "pe_e": Vector3(-0.2, 0.2, -0.35) }
const VOANDO := { "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.75, 1.5, -0.1), "mao_d": Vector3(0.75, 1.4, -0.1),
	"pe_e": Vector3(-0.35, 0.3, -0.35), "pe_d": Vector3(0.35, 0.2, -0.2) }
const EXPOSTO := { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(-0.45, 0, 0),
	"mao_e": Vector3(-0.35, 0.62, -0.15), "mao_d": Vector3(0.35, 0.62, -0.15) }
const CAIDO := { "mao_e": Vector3(-0.75, 1.2, 0), "mao_d": Vector3(0.75, 1.3, 0), "pe_e": Vector3(-0.25, 0.12, 0), "pe_d": Vector3(0.28, 0.15, 0) }
const SUBINDO := { "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.15, 0, 0), "mao_e": Vector3(-0.55, 1.45, 0.05), "mao_d": Vector3(0.55, 1.45, 0.05),
	"pe_e": Vector3(-0.17, 0.5, -0.25), "pe_d": Vector3(0.17, 0.2, 0.25) }
const DESCENDO := { "tronco": Vector3(-0.25, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_e": Vector3(-0.7, 1.6, 0.0), "mao_d": Vector3(0.7, 1.6, 0.0),
	"pe_e": Vector3(-0.2, 0.25, -0.15), "pe_d": Vector3(0.2, 0.35, 0.15) }
## Palma aberta na frente e o corpo de lado: nada parecido com a guarda fechada.
const PARRY := { "quadril": Vector3(0, -0.12, 0), "tronco": Vector3(0.05, 0.5, 0), "cabeca": Vector3(0, -0.4, 0),
	"mao_d": Vector3(0.34, 1.22, -0.72), "mao_e": Vector3(-0.62, 0.95, 0.3), "pe_e": Vector3(-0.3, 0.12, 0.34), "pe_d": Vector3(0.28, 0.12, -0.36) }
## Errou: o corpo passa do ponto e os bracos caem.
const PARRY_ERROU := { "quadril": Vector3(0, -0.2, -0.05), "tronco": Vector3(-0.85, 0.3, 0.12), "cabeca": Vector3(-0.4, 0, 0.15),
	"mao_d": Vector3(0.3, 0.45, -0.62), "mao_e": Vector3(-0.6, 0.72, 0.3), "pe_e": Vector3(-0.28, 0.12, 0.34), "pe_d": Vector3(0.26, 0.12, -0.4) }
const APARANDO := { "tronco": Vector3(0.1, -0.9, 0), "mao_d": Vector3(0.8, 1.6, -0.5), "mao_e": Vector3(-0.35, 0.85, 0.35), "punho_d": 1.5 }
const VITORIA := { "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.3, 2.05, 0), "mao_e": Vector3(-0.42, 0.95, -0.1),
	"punho_d": 1.3 }


static func _juntar() -> Dictionary:
	var tudo := BASE.duplicate()
	for dele: Dictionary in [PosesElementos.GOLPES, PosesTinta.GOLPES, PosesInvocadora.GOLPES, PosesDj.GOLPES, PosesRonin.GOLPES, PosesCampea.GOLPES, PosesMedica.GOLPES, PosesCapoeirista.GOLPES, PosesSucateiro.GOLPES, PosesEntregadora.GOLPES, PosesApostador.GOLPES, PosesArsenal.GOLPES, PosesMaldita.GOLPES, PosesFera.GOLPES, PosesMotoqueira.GOLPES, PosesVocalista.GOLPES]:
		tudo.merge(dele)
	return tudo


## Pose completa: o descanso com as mudancas por cima.
static func completa(mudancas: Dictionary) -> Dictionary:
	return DESCANSO.merged(mudancas, true)


static func golpe(l: Lutador) -> Dictionary:
	var g := l.golpe_atual
	var comuns: Dictionary = PosesFera.COMUNS if l.fera() else DE_QUEM.get(l.dados.passiva, {})
	var tabela: Dictionary = comuns.get(g.nome, GOLPES.get(g.nome, GOLPES[&"pesado"]))
	var n := l.passos_no_estado
	if n <= g.preparo:
		return completa(tabela.preparo)
	var batidas: Array = tabela.acerto
	var p := g as DadosPoder
	var i := 0
	if p and p.intervalo > 0:
		i = (n - g.preparo - 1) / p.intervalo
		# Quando ha menos poses do que batidas, elas se alternam.
		i = i % batidas.size() if p.batidas > batidas.size() else mini(i, batidas.size() - 1)
	var acerto := completa(batidas[i])
	for m: Array in tabela.get("momentos", []):
		if float(n - g.preparo) / g.ativo >= m[0]:
			acerto = completa(m[1])
	if tabela.has("corre") and n <= g.preparo + g.ativo:
		var s := sin(n * 0.62)
		acerto.pe_e = Vector3(-0.2, 0.12 + 0.3 * maxf(0.0, cos(n * 0.62)), -0.55 * s)
		acerto.pe_d = Vector3(0.2, 0.12 + 0.3 * maxf(0.0, -cos(n * 0.62)), 0.55 * s)
	var volta := clampf(float(n - g.preparo - g.ativo) / g.recuperacao, 0.0, 1.0)
	if tabela.has("gira") and volta <= 0.0:
		var t := float(n - g.preparo) / g.ativo
		acerto.corpo += tabela.gira * t
		acerto.quadril += Vector3.UP * tabela.sobe * sin(PI * t)
	if volta <= 0.0:
		return acerto
	if tabela.has("volta"):
		return misturar(completa(tabela.volta), DESCANSO, smoothstep(0.5, 1.0, volta))
	return misturar(acerto, DESCANSO, volta * volta)


static func misturar(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var m := {}
	for chave: String in a:
		m[chave] = lerp(a[chave], b[chave], k)
	return m


## O passo da ginga: o peso vai de um lado para o outro, uma perna recua e o braco do lado dela protege o rosto. `s` vai de -1 a 1.
static func ginga(s: float) -> Dictionary:
	var para := smoothstep(-0.7, 0.7, s)
	var p := misturar(completa(GINGA_E), completa(GINGA_D), para)
	var troca := 1.0 - absf(s)
	p.quadril += Vector3(0, 0.08 * troca, 0)
	p.pe_d += Vector3(0, 0.09 * troca, 0) if s < 0.0 else Vector3.ZERO
	p.pe_e += Vector3(0, 0.09 * troca, 0) if s >= 0.0 else Vector3.ZERO
	return p
