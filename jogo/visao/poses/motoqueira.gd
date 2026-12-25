class_name PosesMotoqueira
extends RefCounted
## Poses da Motoqueira. Como ler cada uma: poses.gd.

## Sentada, com os pes nas pedaleiras e as maos no guidao alto.
const NA_MOTO := { "quadril": Vector3(0, -0.155, 0.3), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(0.12, 0, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34),
	"pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.2, 0.28, -0.24), "dedos_d": 1.0, "dedos_e": 1.0 }
## De pe nas pedaleiras, com o corpo para tras.
const EM_PE_NA_MOTO := { "quadril": Vector3(0, 0.02, 0.16), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34),
	"pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.2, 0.28, -0.24), "dedos_d": 1.0, "dedos_e": 1.0 }
## Abaixada no tanque.
const DEITADA_NA_MOTO := { "quadril": Vector3(0, -0.13, 0.34), "tronco": Vector3(-0.72, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34),
	"pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.2, 0.28, -0.24), "dedos_d": 1.0, "dedos_e": 1.0 }

## Pesada e firme: soco com a corrente enrolada, cotovelo, bota.
const COMUNS := {
	# Direto com a mao da corrente.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.06), "tronco": Vector3(-0.1, -0.95, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.5, 1.22, 0.32), "mao_e": Vector3(-0.22, 1.32, -0.45), "pe_e": Vector3(-0.26, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.2), "tronco": Vector3(-0.3, 0.8, 0), "cabeca": Vector3(0.15, -0.55, 0), "mao_d": Vector3(0.0, 1.28, -1.25), "mao_e": Vector3(-0.38, 1.22, 0.0), "pe_e": Vector3(-0.28, 0.12, -0.52), "pe_d": Vector3(0.3, 0.12, 0.42), "punho_d": 1.4, "dedos_d": 1.0, "dedos_e": 0.8 }],
	},
	# Gancho curto na costela.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.28, 0.02), "tronco": Vector3(-0.35, 0.95, 0.1), "cabeca": Vector3(0.2, -0.6, 0), "mao_e": Vector3(-0.62, 0.85, 0.2), "mao_d": Vector3(0.2, 1.3, -0.4), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.3), "dedos_e": 1.0, "dedos_d": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.24), "tronco": Vector3(-0.2, -0.85, -0.08), "cabeca": Vector3(0.1, 0.55, 0), "mao_e": Vector3(0.05, 1.15, -1.2), "mao_d": Vector3(0.42, 1.25, 0.05), "pe_d": Vector3(0.28, 0.12, -0.42), "pe_e": Vector3(-0.3, 0.12, 0.36), "punho_e": 1.4, "dedos_e": 1.0, "dedos_d": 0.8 }],
	},
	# Cotovelo da ombreira, entrando com o corpo.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.1), "corpo": Vector3(0, -0.5, 0), "tronco": Vector3(-0.15, -0.6, 0), "cabeca": Vector3(0.05, 0.8, 0), "mao_e": Vector3(-0.1, 1.3, -0.3), "mao_d": Vector3(0.5, 0.95, 0.2), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.4), "corpo": Vector3(0, -1.1, 0), "tronco": Vector3(-0.2, -0.3, 0.25), "cabeca": Vector3(0.1, 1.1, 0), "mao_e": Vector3(0.12, 1.32, -0.5), "mao_d": Vector3(0.4, 0.85, 0.35), "pe_e": Vector3(-0.5, 0.12, -0.1), "pe_d": Vector3(0.45, 0.12, 0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	# Sola de lado, como quem derruba uma porta.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.08), "corpo": Vector3(0, 0.9, 0), "tronco": Vector3(0.05, 0.2, 0), "cabeca": Vector3(0, -0.9, 0), "pe_d": Vector3(0.3, 0.75, -0.05), "mao_e": Vector3(-0.35, 1.2, -0.35), "mao_d": Vector3(0.35, 1.25, -0.25), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.02, -0.08), "corpo": Vector3(0, 1.3, 0), "tronco": Vector3(0.1, 0.1, 0.45), "cabeca": Vector3(0, -1.0, -0.25), "pe_d": Vector3(1.05, 1.08, -0.15), "pe_e": Vector3(-0.08, 0.12, 0.05), "mao_e": Vector3(-0.5, 1.1, -0.3), "mao_d": Vector3(0.45, 0.95, 0.25), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	# Esperou: gira o pulso, a corrente assobia, e vem o soco de martelo.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, 0.0, 0.08), "tronco": Vector3(0.2, -0.5, 0), "cabeca": Vector3(0.05, 0.4, 0), "mao_d": Vector3(0.42, 1.95, 0.05), "mao_e": Vector3(-0.35, 1.0, -0.35), "pe_e": Vector3(-0.25, 0.25, -0.3), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.22), "tronco": Vector3(-0.7, 0.45, 0), "cabeca": Vector3(0.4, -0.3, 0), "mao_d": Vector3(0.05, 0.95, -1.05), "mao_e": Vector3(-0.6, 1.05, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.55), "pe_d": Vector3(0.32, 0.12, 0.42), "punho_d": 1.5, "dedos_d": 1.0, "dedos_e": 0.8 }],
	},
	# Cruzado aberto, de quem tem todo o tempo do mundo.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.18), "tronco": Vector3(0.1, -1.35, 0.1), "cabeca": Vector3(0.05, 1.0, 0), "mao_d": Vector3(0.9, 1.15, 0.5), "mao_e": Vector3(-0.2, 1.3, -0.5), "pe_e": Vector3(-0.32, 0.12, -0.32), "pe_d": Vector3(0.36, 0.12, 0.36), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.26, -0.32), "tronco": Vector3(-0.35, 1.1, -0.12), "cabeca": Vector3(0.2, -0.8, 0), "mao_d": Vector3(-0.12, 1.3, -1.22), "mao_e": Vector3(-0.55, 1.15, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.6), "pe_d": Vector3(0.34, 0.2, 0.48), "punho_d": 1.7, "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Ombro da chapa de cromo.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.18), "corpo": Vector3(0, -0.6, 0), "tronco": Vector3(-0.3, -0.2, 0), "cabeca": Vector3(0.15, 0.7, 0), "mao_e": Vector3(-0.3, 0.9, -0.15), "mao_d": Vector3(0.42, 0.95, 0.15), "pe_e": Vector3(-0.35, 0.12, -0.2), "pe_d": Vector3(0.38, 0.12, 0.3), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.5), "corpo": Vector3(0, -1.0, 0), "tronco": Vector3(-0.35, 0, 0.45), "cabeca": Vector3(0.2, 0.9, 0), "mao_e": Vector3(-0.35, 0.8, -0.1), "mao_d": Vector3(0.45, 1.0, 0.3), "pe_e": Vector3(-0.55, 0.12, -0.1), "pe_d": Vector3(0.6, 0.18, 0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	# As duas maos juntas, de baixo para cima.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.36, 0.05), "tronco": Vector3(-0.4, -1.0, 0), "cabeca": Vector3(0.3, 0.7, 0), "mao_d": Vector3(0.62, 0.6, 0.25), "mao_e": Vector3(0.4, 0.62, 0.12), "pe_e": Vector3(-0.32, 0.12, -0.32), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.0, -0.25), "tronco": Vector3(0.15, 0.6, 0), "cabeca": Vector3(0.15, -0.4, 0), "mao_d": Vector3(-0.05, 1.55, -1.0), "mao_e": Vector3(-0.2, 1.48, -0.98), "pe_e": Vector3(-0.28, 0.12, -0.5), "pe_d": Vector3(0.3, 0.3, 0.35), "punho_d": 1.4, "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0.15, -0.9, 0), "cabeca": Vector3(-0.1, 0.6, 0), "mao_d": Vector3(0.6, 1.75, 0.3), "mao_e": Vector3(-0.35, 1.25, -0.4), "pe_d": Vector3(0.2, 0.5, 0.3), "pe_e": Vector3(-0.2, 0.55, -0.05), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.3, 0, 0), "tronco": Vector3(-0.35, 0.85, 0), "cabeca": Vector3(0.35, -0.5, 0), "mao_d": Vector3(0.0, 0.95, -1.05), "mao_e": Vector3(-0.6, 1.4, 0.2), "pe_d": Vector3(0.22, 0.45, 0.4), "pe_e": Vector3(-0.22, 0.6, 0.0), "punho_d": 1.4, "dedos_d": 1.0 }],
	},
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.1, 0.4, 0), "tronco": Vector3(0, 0.7, 0), "cabeca": Vector3(0, -0.6, 0), "mao_e": Vector3(-0.15, 1.5, -0.35), "mao_d": Vector3(0.45, 1.2, 0.0), "pe_d": Vector3(0.2, 0.55, 0.1), "pe_e": Vector3(-0.2, 0.45, 0.2), "dedos_e": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.2, -0.4, 0), "tronco": Vector3(-0.3, -0.8, 0), "cabeca": Vector3(0.3, 0.6, 0), "mao_e": Vector3(-0.3, 1.05, -1.0), "mao_d": Vector3(0.6, 1.3, 0.3), "pe_d": Vector3(0.22, 0.6, 0.0), "pe_e": Vector3(-0.22, 0.4, 0.4), "punho_e": 1.4, "dedos_e": 1.0 }],
	},
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.45, 0, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "pe_d": Vector3(0.14, 0.85, -0.2), "pe_e": Vector3(-0.14, 0.85, -0.2), "mao_e": Vector3(-0.55, 1.35, 0.1), "mao_d": Vector3(0.55, 1.35, 0.1), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(0.7, 0, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.12, 0.45, -0.95), "pe_e": Vector3(-0.12, 0.5, -0.95), "mao_e": Vector3(-0.7, 1.3, 0.35), "mao_d": Vector3(0.7, 1.3, 0.35), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
}

const GOLPES := {
	&"arrancada": {
		"preparo": NA_MOTO,
		"acerto": [DEITADA_NA_MOTO],
		"volta": { "quadril": Vector3(0, -0.3, 0.1), "tronco": Vector3(0.15, 0.3, 0), "cabeca": Vector3(0, -0.2, 0), "mao_d": Vector3(0.6, 1.2, -0.1), "mao_e": Vector3(-0.6, 1.2, -0.2), "pe_e": Vector3(-0.32, 0.12, -0.45), "pe_d": Vector3(0.34, 0.12, 0.3) },
	},
	# Uma bota sai da pedaleira e risca o chao.
	&"cavalo_de_pau": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.3), "tronco": Vector3(-0.25, 0.35, 0.1), "cabeca": Vector3(0.1, 0.3, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.55, 0.16, -0.2), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.16, 0.3), "tronco": Vector3(-0.2, 0.4, 0.15), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.65, 0.14, -0.1), "dedos_d": 1.0, "dedos_e": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.24, 0.05), "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(0.1, 0.2, 0), "mao_d": Vector3(0.4, 0.95, -0.15), "mao_e": Vector3(-0.6, 1.15, -0.1), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.3) },
	},
	# Gira o laco no alto; depois joga e puxa com o corpo todo.
	&"laco": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.06), "tronco": Vector3(0.12, -0.4, 0.05), "cabeca": Vector3(0.05, 0.3, 0), "mao_d": Vector3(0.32, 2.02, 0.0), "mao_e": Vector3(-0.4, 1.05, -0.4), "pe_e": Vector3(-0.28, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.26), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.28), "tronco": Vector3(-0.4, 0.75, 0), "cabeca": Vector3(0.25, -0.5, 0), "mao_d": Vector3(0.05, 1.3, -1.2), "mao_e": Vector3(-0.65, 1.05, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.6), "pe_d": Vector3(0.32, 0.12, 0.45), "dedos_d": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.3, 0.2), "tronco": Vector3(0.35, -0.9, 0.1), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.6, 1.05, 0.35), "mao_e": Vector3(0.1, 1.05, -0.2), "pe_e": Vector3(-0.32, 0.12, -0.45), "pe_d": Vector3(0.36, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 },
	},
	&"empinada": {
		"preparo": EM_PE_NA_MOTO,
		"acerto": [EM_PE_NA_MOTO],
		"momentos": [[0.85, NA_MOTO]],
		"volta": { "quadril": Vector3(0, -0.34, 0.05), "tronco": Vector3(-0.35, 0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.45, 0.95, -0.35), "mao_e": Vector3(-0.45, 0.95, -0.35), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.3) },
	},
	# Esquenta o pneu olhando para o alto, e depois so segura firme.
	&"globo": {
		"preparo": { "quadril": Vector3(0, -0.155, 0.3), "tronco": Vector3(-0.1, 0.1, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.35, 2.0, 0.1), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.42, 0.14, -0.1), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [DEITADA_NA_MOTO],
		"volta": { "quadril": Vector3(0, -0.4, 0.05), "tronco": Vector3(-0.3, 0.4, 0), "cabeca": Vector3(0.25, -0.2, 0), "mao_d": Vector3(0.6, 0.6, -0.1), "mao_e": Vector3(-0.35, 0.2, -0.45), "pe_e": Vector3(-0.4, 0.12, -0.35), "pe_d": Vector3(0.4, 0.12, 0.35), "dedos_e": -0.4 },
	},
	# Tres voltas de corrente, com o corpo indo junto.
	&"motoqueira_roda": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(0.05, -1.1, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.7, 1.6, 0.25), "mao_e": Vector3(-0.35, 1.05, -0.3), "pe_e": Vector3(-0.32, 0.12, -0.28), "pe_d": Vector3(0.34, 0.12, 0.28), "dedos_d": 1.0 },
		"acerto": [
			{ "quadril": Vector3(0, -0.2, -0.05), "tronco": Vector3(-0.1, 0.8, 0), "cabeca": Vector3(0.05, -0.5, 0), "mao_d": Vector3(-0.2, 1.75, -0.6), "mao_e": Vector3(-0.6, 1.0, 0.2), "pe_e": Vector3(-0.38, 0.12, -0.32), "pe_d": Vector3(0.38, 0.12, 0.3), "dedos_d": 1.0 },
			{ "quadril": Vector3(0, -0.22, -0.05), "tronco": Vector3(0.05, 0.2, 0.15), "cabeca": Vector3(0.05, 0, -0.1), "mao_d": Vector3(-0.35, 1.95, 0.15), "mao_e": Vector3(-0.65, 1.0, 0.1), "pe_e": Vector3(-0.4, 0.12, -0.3), "pe_d": Vector3(0.4, 0.12, 0.28), "dedos_d": 1.0 },
			{ "quadril": Vector3(0, -0.26, -0.15), "tronco": Vector3(-0.3, 0.95, 0), "cabeca": Vector3(0.15, -0.7, 0), "mao_d": Vector3(-0.1, 1.25, -1.0), "mao_e": Vector3(-0.65, 1.1, 0.35), "pe_e": Vector3(-0.36, 0.12, -0.5), "pe_d": Vector3(0.38, 0.12, 0.4), "dedos_d": 1.0 },
		],
	},
	# Empurra o pneu rodando com as duas maos, tremendo.
	&"motoqueira_pneu": {
		"preparo": { "quadril": Vector3(0, -0.24, 0.12), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.05, 0, 0), "mao_d": Vector3(0.24, 1.1, -0.2), "mao_e": Vector3(-0.24, 1.1, -0.2), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.32, 0.12, 0.32), "dedos_d": 0.7, "dedos_e": 0.7 },
		"acerto": [
			{ "quadril": Vector3(0, -0.24, -0.25), "tronco": Vector3(-0.45, 0.06, 0), "cabeca": Vector3(0.3, 0, 0.05), "mao_d": Vector3(0.24, 1.2, -0.72), "mao_e": Vector3(-0.24, 1.2, -0.72), "pe_e": Vector3(-0.32, 0.12, -0.55), "pe_d": Vector3(0.34, 0.12, 0.45), "dedos_d": 0.7, "dedos_e": 0.7 },
			{ "quadril": Vector3(0, -0.27, -0.28), "tronco": Vector3(-0.5, -0.06, 0), "cabeca": Vector3(0.35, 0, -0.05), "mao_d": Vector3(0.24, 1.26, -0.78), "mao_e": Vector3(-0.24, 1.26, -0.78), "pe_e": Vector3(-0.32, 0.12, -0.55), "pe_d": Vector3(0.34, 0.12, 0.45), "dedos_d": 0.7, "dedos_e": 0.7 },
		],
	},
	# O guidao de taco: tacada inteira, com o quadril.
	&"motoqueira_guidao": {
		"preparo": { "quadril": Vector3(0, -0.14, 0.14), "corpo": Vector3(0, -0.35, 0), "tronco": Vector3(0.05, -1.1, 0), "cabeca": Vector3(0, 1.1, 0), "mao_d": Vector3(0.6, 1.3, 0.3), "mao_e": Vector3(0.42, 1.18, 0.18), "pe_e": Vector3(-0.3, 0.3, -0.25), "pe_d": Vector3(0.32, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.25), "corpo": Vector3(0, 0.35, 0), "tronco": Vector3(-0.25, 0.8, 0), "cabeca": Vector3(0.15, -0.9, 0), "mao_d": Vector3(-0.1, 1.15, -0.85), "mao_e": Vector3(-0.28, 1.08, -0.75), "pe_e": Vector3(-0.36, 0.12, -0.52), "pe_d": Vector3(0.36, 0.18, 0.4), "dedos_d": 1.0, "dedos_e": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.2, -0.15), "corpo": Vector3(0, 0.55, 0), "tronco": Vector3(0, 1.1, 0), "cabeca": Vector3(0.05, -1.2, 0), "mao_d": Vector3(-0.65, 1.35, -0.1), "mao_e": Vector3(-0.72, 1.25, 0.1), "pe_e": Vector3(-0.36, 0.12, -0.45), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": 1.0, "dedos_e": 1.0 },
	},
	# Corrente dos dois lados da cabeca, e o corpo dobra junto com a pancada.
	&"motoqueira_correntada": {
		"preparo": { "quadril": Vector3(0, 0.05, 0.12), "tronco": Vector3(0.5, -0.35, 0), "cabeca": Vector3(0.05, 0.25, 0), "mao_d": Vector3(0.3, 2.0, 0.42), "mao_e": Vector3(-0.35, 1.55, -0.35), "pe_e": Vector3(-0.26, 0.45, -0.35), "pe_d": Vector3(0.28, 0.12, 0.2), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.46, -0.28), "tronco": Vector3(-1.0, 0.25, 0), "cabeca": Vector3(0.6, -0.1, 0), "mao_d": Vector3(0.05, 0.42, -0.95), "mao_e": Vector3(-0.65, 0.95, 0.4), "pe_e": Vector3(-0.34, 0.12, -0.62), "pe_d": Vector3(0.38, 0.12, 0.5), "dedos_d": 1.0, "dedos_e": 0.8 }],
	},
	# O cano apoiado no quadril, apontado para o queixo dele.
	&"motoqueira_escapamento": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.08), "tronco": Vector3(-0.15, -0.75, 0.1), "cabeca": Vector3(0.2, 0.6, 0), "mao_d": Vector3(0.45, 0.8, 0.0), "mao_e": Vector3(0.05, 1.0, -0.35), "pe_e": Vector3(-0.32, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": 1.0, "dedos_e": 0.7 },
		"acerto": [{ "quadril": Vector3(0, -0.12, 0.02), "tronco": Vector3(0.3, 0.2, 0), "cabeca": Vector3(0.3, -0.1, 0), "mao_d": Vector3(0.12, 1.35, -0.6), "mao_e": Vector3(-0.1, 1.2, -0.62), "pe_e": Vector3(-0.32, 0.12, -0.45), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": 1.0, "dedos_e": 0.7 }],
	},
	&"motoqueira_helice": {
		"preparo": { "corpo": Vector3(0.1, -0.6, 0), "tronco": Vector3(0.1, -0.7, 0), "cabeca": Vector3(-0.2, 0.6, 0), "mao_d": Vector3(0.75, 1.35, 0.2), "mao_e": Vector3(-0.6, 1.5, -0.1), "pe_d": Vector3(0.24, 0.6, 0.2), "pe_e": Vector3(-0.24, 0.6, 0.1), "dedos_d": 1.0 },
		"acerto": [
			{ "corpo": Vector3(-0.15, 0.5, 0), "tronco": Vector3(-0.25, 0.7, 0), "cabeca": Vector3(0.2, -0.6, 0), "mao_d": Vector3(0.15, 1.1, -0.95), "mao_e": Vector3(-0.75, 1.45, 0.2), "pe_d": Vector3(0.28, 0.55, 0.3), "pe_e": Vector3(-0.26, 0.7, 0.0), "dedos_d": 1.0 },
			{ "corpo": Vector3(-0.15, -0.5, 0), "tronco": Vector3(-0.25, -0.5, 0), "cabeca": Vector3(0.2, 0.5, 0), "mao_d": Vector3(0.55, 1.05, -0.75), "mao_e": Vector3(-0.7, 1.55, 0.15), "pe_d": Vector3(0.26, 0.7, 0.0), "pe_e": Vector3(-0.28, 0.55, 0.3), "dedos_d": 1.0 },
		],
	},
	&"motoqueira_do_ceu": {
		"preparo": NA_MOTO,
		"acerto": [EM_PE_NA_MOTO],
		"volta": { "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-0.5, -0.3, 0), "cabeca": Vector3(0.5, 0.2, 0), "mao_d": Vector3(0.3, 0.14, -0.45), "mao_e": Vector3(-0.75, 1.0, 0.25), "pe_e": Vector3(-0.36, 0.12, -0.4), "pe_d": Vector3(0.42, 0.12, 0.35), "dedos_d": -0.3 },
	},
}
