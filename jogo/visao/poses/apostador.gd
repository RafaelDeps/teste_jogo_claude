class_name PosesApostador
extends RefCounted
## Poses do Sombra. Como ler cada uma: poses.gd.

## Mao aberta, corpo baixo, tudo saindo de tras da capa.
const COMUNS := {
	# Tapa de garra, rente, saindo de baixo da capa.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.06), "tronco": Vector3(-0.2, -0.9, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.32, 0.78, 0.38), "mao_e": Vector3(-0.12, 1.32, -0.42), "dedos_d": 0.1 },
		"acerto": [
			{ "quadril": Vector3(0, -0.2, -0.2), "tronco": Vector3(-0.28, 0.85, 0.08), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.06, 1.22, -1.24), "mao_e": Vector3(-0.42, 0.86, 0.38), "pe_d": Vector3(0.26, 0.12, 0.42), "pe_e": Vector3(-0.2, 0.12, -0.52), "dedos_d": 0.55, "punho_d": 1.2 },
		],
	},
	# Costas da mao esquerda, abrindo a capa.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.18, 0), "tronco": Vector3(-0.25, 0.95, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(0.3, 0.9, 0.2), "mao_e": Vector3(0.3, 1.2, -0.4), "dedos_e": 0.2 },
		"acerto": [
			{ "quadril": Vector3(0, -0.16, -0.16), "tronco": Vector3(0.05, -0.95, -0.1), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.42, 0.8, 0.35), "mao_e": Vector3(-0.12, 1.34, -1.24), "pe_d": Vector3(0.22, 0.12, -0.35), "pe_e": Vector3(-0.24, 0.12, 0.38), "dedos_e": 0.3, "punho_e": 1.25 },
		],
	},
	# Agacha e varre com a perna de tras.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.05), "corpo": Vector3(0, 0.7, 0), "tronco": Vector3(-0.45, 0.3, 0), "cabeca": Vector3(0.2, -0.4, 0), "mao_d": Vector3(0.4, 0.7, -0.1), "mao_e": Vector3(-0.4, 0.75, -0.3), "pe_d": Vector3(0.3, 0.3, 0.35) },
		"acerto": [
			{ "quadril": Vector3(0, -0.36, -0.05), "corpo": Vector3(0, -0.45, 0.1), "tronco": Vector3(0.1, -0.3, 0.15), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.55, 0.75, 0.35), "mao_e": Vector3(-0.45, 0.55, 0.15), "pe_d": Vector3(0.05, 0.75, -1.2), "pe_e": Vector3(-0.2, 0.12, 0.1) },
		],
	},
	# Depois da pausa: some no proprio peito e sai com a palma no queixo.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, -0.36, 0.12), "tronco": Vector3(-0.65, -0.5, 0), "cabeca": Vector3(-0.3, 0.3, 0), "mao_d": Vector3(0.12, 0.85, -0.15), "mao_e": Vector3(-0.14, 0.9, -0.18), "pe_d": Vector3(0.24, 0.12, 0.3), "pe_e": Vector3(-0.24, 0.12, -0.25), "dedos_d": 0.0 },
		"acerto": [
			{ "quadril": Vector3(0, -0.02, -0.26), "tronco": Vector3(0.18, 0.6, 0), "cabeca": Vector3(0.25, -0.3, 0), "mao_d": Vector3(0.02, 1.66, -1.02), "mao_e": Vector3(-0.5, 0.7, 0.35), "pe_d": Vector3(0.22, 0.28, 0.45), "pe_e": Vector3(-0.2, 0.12, -0.5), "dedos_d": -0.4, "punho_d": 1.3 },
		],
	},
	# As duas garras do alto, rasgando em X.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.05, 0.1), "tronco": Vector3(0.42, 0, 0), "cabeca": Vector3(0.05, 0, 0), "mao_d": Vector3(0.62, 1.92, 0.25), "mao_e": Vector3(-0.62, 1.92, 0.25), "pe_d": Vector3(0.24, 0.12, 0.25), "pe_e": Vector3(-0.2, 0.38, -0.3), "dedos_d": -0.3, "dedos_e": -0.3, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [
			{ "quadril": Vector3(0, -0.3, -0.28), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(-0.3, 0.82, -1.12), "mao_e": Vector3(0.3, 0.9, -1.08), "pe_d": Vector3(0.28, 0.12, 0.48), "pe_e": Vector3(-0.26, 0.12, -0.62), "dedos_d": 0.5, "dedos_e": 0.5, "punho_d": 1.6, "punho_e": 1.6 },
		],
	},
	# Giro de capa, com o calcanhar.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 1.2, 0), "tronco": Vector3(-0.2, 0.4, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(0.35, 1.2, -0.3), "mao_e": Vector3(-0.35, 1.25, -0.3), "pe_d": Vector3(0.2, 0.75, 0.2), "pe_e": Vector3(-0.18, 0.65, 0.05) },
		"acerto": [
			{ "corpo": Vector3(0.3, -0.5, 0.25), "tronco": Vector3(-0.1, -0.3, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.62, 1.3, 0.35), "mao_e": Vector3(-0.65, 1.35, 0.05), "pe_d": Vector3(0.08, 0.35, -1), "pe_e": Vector3(-0.2, 0.62, 0.1) },
		],
	},
	# Garra de cima para baixo.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.15, 0, 0), "tronco": Vector3(0.3, -0.6, 0), "cabeca": Vector3(-0.1, 0.3, 0), "mao_d": Vector3(0.4, 1.95, 0.25), "mao_e": Vector3(-0.4, 1.3, -0.3), "pe_d": Vector3(0.18, 0.6, 0.15), "pe_e": Vector3(-0.18, 0.5, -0.1), "dedos_d": -0.2 },
		"acerto": [
			{ "corpo": Vector3(-0.35, 0, 0), "tronco": Vector3(-0.5, 0.7, 0), "cabeca": Vector3(0.3, -0.3, 0), "mao_d": Vector3(0, 0.85, -1.05), "mao_e": Vector3(-0.6, 1.35, 0.3), "pe_d": Vector3(0.2, 0.55, 0.35), "pe_e": Vector3(-0.18, 0.7, 0), "dedos_d": 0.5, "punho_d": 1.4 },
		],
	},
}
const GOLPES := {
	# Mao aberta para o outro; no fim arranca para tras com o corpo todo.
	&"roubo": {
		"preparo": { "quadril": Vector3(0, -0.12, -0.12), "tronco": Vector3(-0.2, 0.75, 0), "cabeca": Vector3(0.1, -0.35, 0), "mao_d": Vector3(0.1, 1.5, -1.1),
			"mao_e": Vector3(-0.5, 0.95, 0.35), "pe_e": Vector3(-0.22, 0.12, -0.4), "pe_d": Vector3(0.25, 0.12, 0.4), "punho_d": 1.7, "dedos_d": -1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.05, 0.15), "tronco": Vector3(0.25, -0.9, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.55, 1.75, 0.35),
			"mao_e": Vector3(-0.4, 1.3, -0.6), "pe_e": Vector3(-0.22, 0.12, -0.35), "pe_d": Vector3(0.25, 0.12, 0.35), "punho_d": 1.9 }],
	},
	# Sacode o dado junto da orelha e solta por baixo, de leve.
	&"dado": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.05), "tronco": Vector3(0.1, -0.7, 0), "cabeca": Vector3(0, 0.35, 0.15), "mao_d": Vector3(0.42, 1.75, 0.1),
			"mao_e": Vector3(-0.3, 1.0, -0.2), "punho_d": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.1), "tronco": Vector3(-0.3, 0.55, 0), "mao_d": Vector3(0.12, 1.0, -1.05),
			"mao_e": Vector3(-0.45, 1.0, 0.3), "pe_e": Vector3(-0.22, 0.12, -0.4), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.3 }],
	},
	# Braco cruzado com o leque a mostra; depois abre de uma vez.
	&"cartas": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.1), "tronco": Vector3(0.05, 0.85, 0), "cabeca": Vector3(0, -0.3, 0), "mao_d": Vector3(-0.42, 1.5, -0.35),
			"mao_e": Vector3(-0.35, 0.9, 0.3), "punho_d": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.15), "tronco": Vector3(-0.25, -0.75, 0), "mao_d": Vector3(0.65, 1.3, -0.95),
			"mao_e": Vector3(-0.5, 1.0, 0.35), "pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.4 }],
	},
	# Mao la atras e no alto; depois varre a frente inteira.
	&"corte": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.2), "tronco": Vector3(0.2, -1.15, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.7, 1.7, 0.45),
			"mao_e": Vector3(-0.1, 1.25, -0.6), "pe_d": Vector3(0.3, 0.12, 0.5), "punho_d": 1.4 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.3), "tronco": Vector3(-0.45, 1.1, 0), "mao_d": Vector3(-0.6, 1.0, -0.85),
			"mao_e": Vector3(-0.55, 1.1, 0.4), "pe_e": Vector3(-0.28, 0.12, -0.6), "pe_d": Vector3(0.28, 0.2, 0.55), "punho_d": 1.6 }],
	},
	# Soco fundo; ele ja esta indo embora quando a sombra repete.
	&"apostador_eco": {
		"preparo": { "quadril": Vector3(0, -0.24, 0.18), "tronco": Vector3(0.05, -1.2, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.6, 1.2, 0.5), "mao_e": Vector3(-0.15, 1.3, -0.55), "pe_d": Vector3(0.26, 0.12, 0.4), "pe_e": Vector3(-0.24, 0.12, -0.2), "punho_d": 1.3 },
		"acerto": [
			{ "quadril": Vector3(0, -0.26, -0.36), "tronco": Vector3(-0.45, 1.05, 0), "cabeca": Vector3(0.1, -0.5, 0), "mao_d": Vector3(0.02, 1.22, -1.3), "mao_e": Vector3(-0.55, 0.85, 0.45), "pe_d": Vector3(0.28, 0.16, 0.62), "pe_e": Vector3(-0.24, 0.12, -0.66), "punho_d": 1.7 },
			{ "quadril": Vector3(0, -0.08, 0.24), "corpo": Vector3(0, 0.35, 0), "tronco": Vector3(0.22, -0.75, 0), "cabeca": Vector3(-0.05, 0.55, 0.12), "mao_d": Vector3(0.5, 0.82, 0.3), "mao_e": Vector3(-0.45, 1.5, -0.55), "pe_d": Vector3(0.26, 0.12, 0.34), "pe_e": Vector3(-0.2, 0.12, -0.2), "dedos_e": -0.4 },
		],
	},
	# O punho some atras do corpo, aceso; depois ele passa por dentro do outro.
	&"apostador_punho": {
		"preparo": { "quadril": Vector3(0, -0.4, 0.2), "tronco": Vector3(-0.3, -1.25, 0), "cabeca": Vector3(0.1, 0.8, 0), "mao_d": Vector3(0.42, 0.7, 0.62), "mao_e": Vector3(0.1, 1.05, -0.5), "pe_d": Vector3(0.3, 0.12, 0.5), "pe_e": Vector3(-0.26, 0.12, -0.2), "punho_d": 1.6 },
		"acerto": [
			{ "quadril": Vector3(0, -0.34, -0.3), "corpo": Vector3(-0.25, 0, 0), "tronco": Vector3(-0.55, 1.05, 0), "cabeca": Vector3(0.45, -0.5, 0), "mao_d": Vector3(0, 1.12, -1.32), "mao_e": Vector3(-0.6, 1.05, 0.6), "pe_d": Vector3(0.2, 0.35, 0.75), "pe_e": Vector3(-0.2, 0.12, -0.55), "punho_d": 2.1 },
		],
		"volta": { "quadril": Vector3(0, -0.3, -0.05), "tronco": Vector3(-0.25, 0.4, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.45, 0.75, -0.35), "mao_e": Vector3(-0.55, 1, 0.45), "pe_d": Vector3(0.26, 0.12, 0.45), "pe_e": Vector3(-0.26, 0.12, -0.5), "punho_d": 1.7 },
	},
	# Mostra a mao aberta e enfia ela na propria sombra.
	&"apostador_garra": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.05), "tronco": Vector3(0.3, 0.5, 0), "cabeca": Vector3(-0.15, -0.3, 0), "mao_d": Vector3(0.4, 0.95, 0.2), "mao_e": Vector3(-0.3, 2.02, -0.15), "pe_d": Vector3(0.26, 0.12, 0.22), "pe_e": Vector3(-0.22, 0.3, -0.25), "dedos_e": -0.6, "punho_e": 1.3 },
		"acerto": [
			{ "quadril": Vector3(0, -0.52, -0.12), "tronco": Vector3(-0.85, -0.25, 0), "cabeca": Vector3(0.75, 0.1, 0), "mao_d": Vector3(0.62, 0.95, 0.42), "mao_e": Vector3(-0.12, 0.14, -0.62), "pe_d": Vector3(0.3, 0.12, 0.5), "pe_e": Vector3(-0.32, 0.12, -0.3), "dedos_e": -0.5, "punho_e": 1.6 },
		],
	},
	# O corpo inteiro torce para tras puxando um braco que nao cabe nele.
	&"apostador_braco": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.3), "corpo": Vector3(0, -0.35, 0), "tronco": Vector3(0.35, -1.3, 0.12), "cabeca": Vector3(0, 0.95, 0), "mao_d": Vector3(0.75, 1.75, 0.6), "mao_e": Vector3(-0.1, 1.1, -0.6), "pe_d": Vector3(0.36, 0.12, 0.6), "pe_e": Vector3(-0.28, 0.12, -0.15), "dedos_d": -0.5, "punho_d": 1.5 },
		"acerto": [
			{ "quadril": Vector3(0, -0.42, -0.38), "tronco": Vector3(-0.6, 1.2, -0.1), "cabeca": Vector3(0.3, -0.6, 0), "mao_d": Vector3(-0.12, 1.05, -1.28), "mao_e": Vector3(-0.75, 1.2, 0.5), "pe_d": Vector3(0.32, 0.2, 0.75), "pe_e": Vector3(-0.34, 0.12, -0.75), "dedos_d": 0.2, "punho_d": 2.0 },
		],
		"volta": { "quadril": Vector3(0, -0.34, -0.2), "tronco": Vector3(-0.45, 0.8, 0), "cabeca": Vector3(0.1, -0.3, 0), "mao_d": Vector3(-0.45, 0.7, -0.8), "mao_e": Vector3(-0.65, 1, 0.35), "pe_d": Vector3(0.3, 0.12, 0.55), "pe_e": Vector3(-0.3, 0.12, -0.6) },
	},
	# Gancho de baixo; a sombra sobe junto.
	&"apostador_gancho": {
		"preparo": { "quadril": Vector3(0, -0.44, 0.02), "tronco": Vector3(-0.5, -0.8, 0), "cabeca": Vector3(0.35, 0.4, 0), "mao_d": Vector3(0.42, 0.45, 0.2), "mao_e": Vector3(-0.25, 1.15, -0.45), "pe_d": Vector3(0.28, 0.12, 0.3), "pe_e": Vector3(-0.26, 0.12, -0.3), "punho_d": 1.4 },
		"acerto": [
			{ "quadril": Vector3(0, 0.18, -0.18), "corpo": Vector3(0.12, 0, 0), "tronco": Vector3(0.3, 0.7, 0), "cabeca": Vector3(0.4, -0.3, 0), "mao_d": Vector3(0.08, 2.12, -0.62), "mao_e": Vector3(-0.45, 0.75, 0.3), "pe_d": Vector3(0.18, 0.5, -0.35), "pe_e": Vector3(-0.16, 0.1, 0.12), "punho_d": 1.8 },
		],
	},
	# Tres cartas entre os dedos: um corte para cada lado, e as duas maos no fim.
	&"apostador_baralho": {
		"preparo": { "corpo": Vector3(0.1, 0.4, 0), "tronco": Vector3(0, 0.9, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(-0.45, 1.5, -0.35), "mao_e": Vector3(-0.3, 1.1, 0.2), "pe_d": Vector3(0.2, 0.6, 0.2), "pe_e": Vector3(-0.18, 0.5, -0.1), "dedos_d": 0.7 },
		"acerto": [
			{ "corpo": Vector3(-0.1, -0.3, 0), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.72, 1.35, -0.85), "mao_e": Vector3(-0.45, 1.1, 0.25), "pe_d": Vector3(0.2, 0.55, 0.35), "pe_e": Vector3(-0.18, 0.6, -0.15), "dedos_d": 0.7 },
			{ "corpo": Vector3(-0.1, 0.35, 0), "tronco": Vector3(-0.2, 0.95, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.6, 1.05, -0.88), "mao_e": Vector3(-0.6, 1.4, 0.25), "pe_d": Vector3(0.2, 0.6, 0.3), "pe_e": Vector3(-0.18, 0.45, 0.1), "dedos_d": 0.7 },
			{ "corpo": Vector3(-0.3, 0, 0), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.32, 0.9, -1.08), "mao_e": Vector3(-0.32, 0.9, -1.08), "pe_d": Vector3(0.24, 0.65, 0.4), "pe_e": Vector3(-0.24, 0.65, 0.4), "dedos_d": 0.7, "dedos_e": 0.7, "punho_d": 1.3, "punho_e": 1.3 },
		],
	},
	# Fecha a capa e cai de joelhos, com o punho na frente.
	&"apostador_mergulho": {
		"preparo": { "quadril": Vector3(0, 0.12, 0), "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(-0.4, 0, 0), "mao_d": Vector3(-0.15, 1.35, -0.35), "mao_e": Vector3(0.15, 1.4, -0.35), "pe_d": Vector3(0.18, 0.75, -0.15), "pe_e": Vector3(-0.18, 0.8, -0.1) },
		"acerto": [
			{ "quadril": Vector3(0, -0.1, 0), "corpo": Vector3(-0.55, 0, 0), "tronco": Vector3(-0.35, 0.4, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.05, 0.3, -0.85), "mao_e": Vector3(-0.6, 1.75, 0.35), "pe_d": Vector3(0.2, 0.75, 0.3), "pe_e": Vector3(-0.2, 0.55, -0.1), "punho_d": 1.8 },
		],
		"volta": { "quadril": Vector3(0, -0.52, -0.1), "tronco": Vector3(-0.6, 0.3, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.12, 0.16, -0.6), "mao_e": Vector3(-0.65, 1.1, 0.4), "pe_d": Vector3(0.34, 0.12, 0.4), "pe_e": Vector3(-0.32, 0.12, -0.42), "punho_d": 1.6 },
	},
}
