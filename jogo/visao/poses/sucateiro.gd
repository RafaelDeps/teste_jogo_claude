class_name PosesSucateiro
extends RefCounted
## Poses do Sucateiro. Como ler cada uma: poses.gd.

## Peso de ferro: o ima e um martelo, a outra mao da tapa, e a barriga tambem bate.
const COMUNS := {
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.08), "tronco": Vector3(0, -1.05, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.75, 1.1, 0.4), "mao_e": Vector3(-0.25, 1.2, -0.5), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.28) },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.2), "tronco": Vector3(-0.25, 0.8, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(0.0, 1.25, -1.15), "mao_e": Vector3(-0.55, 1.0, 0.25),
			"pe_e": Vector3(-0.3, 0.12, -0.5), "pe_d": Vector3(0.32, 0.12, 0.38) }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(0.05, 1.0, 0), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.8, 1.45, 0.3), "mao_d": Vector3(0.35, 1.0, -0.4), "pe_e": Vector3(-0.3, 0.12, 0.25), "pe_d": Vector3(0.3, 0.12, -0.2), "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.2), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.5, 0), "mao_e": Vector3(0.12, 1.3, -1.12), "mao_d": Vector3(0.6, 0.95, 0.2),
			"pe_d": Vector3(0.3, 0.12, -0.42), "pe_e": Vector3(-0.32, 0.12, 0.36), "dedos_e": -0.4 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.32, 0.05), "tronco": Vector3(-0.35, -0.7, 0), "cabeca": Vector3(0.3, 0.4, 0), "mao_d": Vector3(0.5, 0.55, 0.2), "mao_e": Vector3(-0.35, 1.2, -0.45), "pe_e": Vector3(-0.3, 0.12, -0.25), "pe_d": Vector3(0.32, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, 0.06, -0.18), "tronco": Vector3(0.3, 0.55, 0), "cabeca": Vector3(0.25, -0.3, 0), "mao_d": Vector3(0.1, 1.85, -0.8), "mao_e": Vector3(-0.6, 0.95, 0.2),
			"pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.3, 0.25, 0.2) }],
	},
	# Barrigada: bracos para tras, a barriga vai na frente.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.25), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_e": Vector3(-0.55, 1.05, -0.35), "mao_d": Vector3(0.55, 1.05, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.32, 0.12, 0.35) },
		"acerto": [{ "quadril": Vector3(0, 0.0, -0.55), "tronco": Vector3(0.6, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_e": Vector3(-0.8, 1.15, 0.15), "mao_d": Vector3(0.8, 1.15, 0.15),
			"pe_e": Vector3(-0.3, 0.12, -0.45), "pe_d": Vector3(0.32, 0.3, 0.1), "dedos_e": 1.0 }],
	},
	# O ima sobe com o corpo inteiro e desce como um bate-estaca.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.0, 0.14), "tronco": Vector3(0.4, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.35, 2.0, 0.3), "mao_e": Vector3(-0.4, 1.35, -0.45), "pe_e": Vector3(-0.3, 0.4, -0.35), "pe_d": Vector3(0.32, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, -0.38, -0.28), "tronco": Vector3(-0.75, 0.45, 0), "cabeca": Vector3(0.35, -0.3, 0), "mao_d": Vector3(0.05, 0.75, -1.2), "mao_e": Vector3(-0.7, 1.1, 0.35),
			"pe_e": Vector3(-0.34, 0.12, -0.62), "pe_d": Vector3(0.34, 0.12, 0.46) }],
	},
	&"aereo": {
		"preparo": { "tronco": Vector3(0.3, -0.5, 0), "cabeca": Vector3(-0.2, 0.3, 0), "mao_d": Vector3(0.4, 1.95, 0.15), "mao_e": Vector3(-0.65, 1.35, -0.1), "pe_d": Vector3(0.24, 0.55, 0.15), "pe_e": Vector3(-0.24, 0.5, 0.0) },
		"acerto": [{ "corpo": Vector3(-0.45, 0, 0), "tronco": Vector3(-0.5, 0.5, 0), "cabeca": Vector3(0.45, -0.3, 0), "mao_d": Vector3(0.05, 0.7, -0.85), "mao_e": Vector3(-0.85, 1.4, 0.25),
			"pe_d": Vector3(0.32, 0.5, 0.25), "pe_e": Vector3(-0.32, 0.6, 0.15) }],
	},
	# O ima vem de lado, como um taco.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.14, 0.12), "tronco": Vector3(0.05, -1.1, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.9, 1.35, 0.35), "mao_e": Vector3(-0.2, 1.2, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.34) },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.26), "tronco": Vector3(-0.3, 0.95, 0), "cabeca": Vector3(0.05, -0.6, 0), "mao_d": Vector3(-0.15, 1.3, -1.1), "mao_e": Vector3(-0.7, 1.05, 0.3), "pe_e": Vector3(-0.32, 0.12, -0.56), "pe_d": Vector3(0.34, 0.12, 0.46) }],
	},
	# Volta com as costas do ima.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.1), "tronco": Vector3(0, 0.95, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(-0.35, 1.1, -0.45), "mao_e": Vector3(-0.65, 1.1, 0.3), "pe_e": Vector3(-0.32, 0.12, 0.2), "pe_d": Vector3(0.32, 0.12, -0.2) },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.26), "tronco": Vector3(-0.2, -0.8, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.6, 1.4, -0.95), "mao_e": Vector3(-0.6, 1, 0.1), "pe_d": Vector3(0.34, 0.12, -0.52), "pe_e": Vector3(-0.34, 0.12, 0.42) }],
	},
}

const GOLPES := {
	# A porta gruda no ima atras do corpo, e o braco pesado roda com ela para a frente.
	&"porta": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.14), "tronco": Vector3(0.05, -1.15, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.78, 1.15, 0.42), "mao_e": Vector3(-0.3, 1.25, -0.6),
			"pe_e": Vector3(-0.28, 0.25, -0.35), "pe_d": Vector3(0.32, 0.12, 0.32), "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.25), "tronco": Vector3(-0.35, 0.95, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_d": Vector3(0.0, 1.2, -1.1), "mao_e": Vector3(-0.7, 1.05, 0.4),
			"pe_e": Vector3(-0.3, 0.12, -0.6), "pe_d": Vector3(0.32, 0.12, 0.5) }],
	},
	# Estica o ima, finca os pes e puxa com a barriga para tras.
	&"ima": {
		"preparo": { "quadril": Vector3(0, -0.14, 0), "tronco": Vector3(-0.2, 0.4, 0), "cabeca": Vector3(0.05, -0.3, 0), "mao_d": Vector3(0.16, 1.3, -1.0), "mao_e": Vector3(-0.15, 1.2, -0.45),
			"pe_e": Vector3(-0.32, 0.12, -0.4), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_e": 0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.28, 0.25), "tronco": Vector3(0.35, -0.25, 0), "cabeca": Vector3(-0.2, 0.2, 0), "mao_d": Vector3(0.32, 1.28, -0.75), "mao_e": Vector3(0.05, 1.15, -0.5),
			"pe_e": Vector3(-0.34, 0.12, -0.5), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_e": 0.9 }],
	},
	# Ima no alto, chamando; depois bate no peito, fechado.
	&"blindagem": {
		"preparo": { "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.2, -0.2, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.4, 1.95, -0.1), "mao_e": Vector3(-0.6, 1.0, 0.1),
			"pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.32, 0.12, 0.12) },
		"acerto": [{ "quadril": Vector3(0, -0.24, 0), "tronco": Vector3(-0.3, 0.1, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.12, 1.2, -0.66), "mao_e": Vector3(-0.4, 1.0, -0.5),
			"pe_e": Vector3(-0.38, 0.12, -0.2), "pe_d": Vector3(0.4, 0.12, 0.15), "dedos_e": 1.0 }],
	},
	# Assobia para o guindaste de braco erguido, e desce o braco: solta.
	&"prensa": {
		"preparo": { "quadril": Vector3(0, 0, 0), "tronco": Vector3(0.3, 0.1, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.45, 2.05, -0.15), "mao_e": Vector3(-0.1, 1.5, -0.42),
			"pe_e": Vector3(-0.28, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.1), "tronco": Vector3(-0.6, 0.35, 0), "cabeca": Vector3(0.45, -0.2, 0), "mao_d": Vector3(0.3, 0.7, -0.85), "mao_e": Vector3(-0.7, 1.15, 0.3),
			"pe_e": Vector3(-0.35, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_e": -0.4 }],
	},
	# Uma mao empurra a outra: o ima entra reto, com a barriga atras.
	&"sucateiro_fechado": {
		"preparo": { "quadril": Vector3(0, -0.26, 0.24), "tronco": Vector3(-0.1, -0.95, 0), "cabeca": Vector3(0.1, 0.7, 0), "mao_d": Vector3(0.55, 1, 0.45), "mao_e": Vector3(0.2, 1.05, -0.1), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.45) },
		"acerto": [{ "quadril": Vector3(0, -0.26, -0.4), "tronco": Vector3(-0.5, 0.55, 0), "cabeca": Vector3(0.3, -0.4, 0), "mao_d": Vector3(0.05, 1.2, -1.2), "mao_e": Vector3(-0.15, 1.15, -0.75), "pe_e": Vector3(-0.34, 0.12, -0.75), "pe_d": Vector3(0.34, 0.2, 0.6) }],
	},
	# Estica o ima, puxa pelo metal e recebe com a testa.
	&"sucateiro_cabecada": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.1), "tronco": Vector3(-0.1, 0.45, 0), "cabeca": Vector3(0.1, -0.3, 0), "mao_d": Vector3(0.18, 1.3, -1), "mao_e": Vector3(-0.2, 1.2, -0.45), "pe_e": Vector3(-0.34, 0.12, -0.45), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_e": 0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.1, -0.45), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.6, 1, 0.35), "mao_e": Vector3(-0.65, 1, 0.35), "pe_e": Vector3(-0.32, 0.12, -0.65), "pe_d": Vector3(0.34, 0.25, 0.5), "dedos_e": 1.0 }],
	},
	# Chapa de ferro nas duas maos, por cima da cabeca.
	&"sucateiro_sucata": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.15), "tronco": Vector3(0.4, -0.3, 0), "cabeca": Vector3(0.1, 0.2, 0), "mao_d": Vector3(0.35, 1.95, 0.2), "mao_e": Vector3(-0.3, 1.9, 0.2), "pe_e": Vector3(-0.3, 0.35, -0.3), "pe_d": Vector3(0.32, 0.12, 0.25), "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.26, -0.3), "tronco": Vector3(-0.65, 0.1, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.3, 1.25, -1), "mao_e": Vector3(-0.3, 1.25, -1), "pe_e": Vector3(-0.34, 0.12, -0.6), "pe_d": Vector3(0.34, 0.12, 0.48), "dedos_e": 0.8 }],
	},
	# O motor inteiro no alto, e o chao.
	&"sucateiro_motor": {
		"preparo": { "quadril": Vector3(0, 0.05, 0.08), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.3, 2.05, 0.1), "mao_e": Vector3(-0.35, 2, 0.1), "pe_e": Vector3(-0.36, 0.12, -0.15), "pe_d": Vector3(0.36, 0.12, 0.2), "dedos_e": -0.3, "punho_d": 1.1 },
		"acerto": [{ "quadril": Vector3(0, -0.5, -0.25), "tronco": Vector3(-1, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.3, 0.65, -0.95), "mao_e": Vector3(-0.35, 0.65, -0.9), "pe_e": Vector3(-0.4, 0.12, -0.55), "pe_d": Vector3(0.4, 0.12, 0.45), "dedos_e": -0.3 }],
	},
	# Chama o guindaste por baixo.
	&"sucateiro_guindaste": {
		"preparo": { "quadril": Vector3(0, -0.36, 0.08), "tronco": Vector3(-0.3, -0.9, 0), "cabeca": Vector3(0.35, 0.6, 0), "mao_d": Vector3(0.6, 0.5, 0.3), "mao_e": Vector3(-0.4, 1.2, -0.4), "pe_e": Vector3(-0.32, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3) },
		"acerto": [{ "quadril": Vector3(0, 0.08, -0.15), "tronco": Vector3(0.4, 0.4, 0), "cabeca": Vector3(0.5, -0.2, 0), "mao_d": Vector3(0.2, 2.1, -0.55), "mao_e": Vector3(-0.65, 1, 0.2), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.3, 0.25, 0.25) }],
	},
	# Tapa e volta com a calota.
	&"sucateiro_calota": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0, 0.9, 0), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.8, 1.5, 0.25), "mao_d": Vector3(0.4, 1.2, -0.3), "pe_d": Vector3(0.26, 0.55, 0.15), "pe_e": Vector3(-0.26, 0.5, 0), "dedos_e": 0.8 },
		"acerto": [
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.4, 0), "mao_e": Vector3(0.1, 1.4, -1.05), "mao_d": Vector3(0.7, 1.3, 0.2), "pe_d": Vector3(0.26, 0.65, 0), "pe_e": Vector3(-0.26, 0.45, 0.3), "dedos_e": 0.8 },
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.1, 0.7, 0), "cabeca": Vector3(0, -0.3, 0), "mao_e": Vector3(-0.8, 1.45, -0.75), "mao_d": Vector3(0.55, 1.2, -0.15), "pe_d": Vector3(0.28, 0.45, 0.3), "pe_e": Vector3(-0.26, 0.65, 0), "dedos_e": 0.8 },
		],
	},
	# Liga o ima virado para o chao, e ele puxa.
	&"sucateiro_queda": {
		"preparo": { "quadril": Vector3(0, 0.1, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.5, 0, 0), "mao_d": Vector3(0.15, 1.95, -0.1), "mao_e": Vector3(-0.6, 1.5, 0), "pe_d": Vector3(0.3, 0.6, 0.1), "pe_e": Vector3(-0.3, 0.55, 0.1) },
		"acerto": [{ "corpo": Vector3(-0.25, 0, 0), "tronco": Vector3(-0.5, 0.2, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.1, 0.5, -0.5), "mao_e": Vector3(-0.8, 1.6, 0.1), "pe_d": Vector3(0.34, 0.6, 0.3), "pe_e": Vector3(-0.34, 0.7, 0.2) }],
		"volta": { "quadril": Vector3(0, -0.52, 0), "tronco": Vector3(-0.75, 0.2, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.15, 0.3, -0.6), "mao_e": Vector3(-0.75, 0.9, 0.2), "pe_e": Vector3(-0.42, 0.12, -0.3), "pe_d": Vector3(0.42, 0.12, 0.35) },
	},
}
