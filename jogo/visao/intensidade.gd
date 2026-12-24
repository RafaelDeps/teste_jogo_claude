class_name Intensidade
extends RefCounted
## Quanto a trilha deve apertar: 0 no comeco, 1 quando alguem esta por um fio.

const POR_UM_FIO := 0.3


static func da_luta(luta: Luta) -> float:
	for l in luta.lutadores:
		if l.vida <= l.vida_cheia(luta.gerais) * POR_UM_FIO:
			return 1.0
	return 0.0
