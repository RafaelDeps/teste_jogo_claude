class_name CapoeiristaCombo
extends DesenhoCombo
## Golpes de combo do Capoeirista: cada chute puxa uma corda acesa pelo ar, na ordem das cores da graduacao.

const CORES := CapoeiristaVisao.CORES
const VERDE := CapoeiristaVisao.VERDE
const OURO := CapoeiristaVisao.OURO
const AZUL := CapoeiristaVisao.AZUL
const PO := CapoeiristaVisao.PO
const PO_FUNDO := CapoeiristaVisao.PO_FUNDO


func _montar() -> void:
	for i in 3:
		nova_peca("corda%d" % i, aro(0.06), aceso(Color(CORES[i], 0.9)))


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var reto := Basis.looking_at(frente)
	match curto:
		"giros":
			if batida >= 0 and volta < 0.3:
				_corda(batida, Basis(Vector3.UP, n * 0.4) * Basis(Vector3.RIGHT, 0.3 if batida == 0 else -0.35), l.posicao + Vector3.UP * 1.1, 1.25)
			if nova:
				arco(-0.3 if batida == 0 else 0.35, batida == 1, 1.15, 1.8, CORES[batida], 0.32)
				_poeira(8, l.posicao)
		"volta":
			if n > g.preparo and volta < 0.35:
				var abre := smoothstep(0.0, 0.08, passou)
				for i in 2:
					_corda(i, reto * Basis(Vector3.BACK, 0.35) * Basis(Vector3.UP, n * 0.5), l.posicao + Vector3.UP * (0.95 + 0.12 * i), (1.7 - 0.35 * i) * abre)
			if nova:
				# A volta inteira: um arco na frente e outro atras.
				arco(0.35, false, 1.0, 2.2, VERDE, 0.4)
				arco(0.3, false, 1.0, 1.8, OURO, 0.34, 0.03)
				riscar(Transform3D((base() * Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.35)).scaled_local(Vector3.ONE * 2.0), pe() + Vector3.UP * 0.95), true, VERDE, 0.3)
				_poeira(20, l.posicao)
		"pes":
			if n > g.preparo and volta < 0.4:
				for i in 2:
					_corda(i, reto * Basis(Vector3.RIGHT, PI / 2), alvo() + frente * (0.2 + 1.6 * passou * (i + 1)), 0.45 + 2.2 * passou * (2 - i))
			if nova:
				for lado: float in [-0.13, 0.13]:
					var de := l.posicao + Vector3.UP * 1.1 + base().x * lado
					reta(de + frente * 0.3, de + frente * 2.9, 0.2, OURO if lado < 0.0 else VERDE, 0.28)
				_poeira(18, l.posicao - frente * 0.6)
				estourar(14, alvo() + frente * 0.4, frente, 0.6, 10.0, Color.WHITE, OURO, 0.16, 0.35)
		"mortal":
			if ida > 0.6 and volta < 0.3:
				_corda(0, reto * Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, n * 0.4), pe() + Vector3.UP * 1.2, 1.05)
				_corda(1, reto * Basis(Vector3.BACK, PI / 2 + 0.25) * Basis(Vector3.UP, -n * 0.4), pe() + Vector3.UP * 1.2, 0.8)
			if nova:
				arco_por_cima(false, 1.1, 1.8, OURO, 0.42)
				arco_por_cima(false, 1.05, 1.4, VERDE, 0.34)
			if n == g.preparo + g.ativo and l.passos_no_estado > 0:
				_poeira(3, l.posicao + frente * g.alcance)
			if volta > 0.0 and volta < 0.12:
				estourar(5, l.posicao + frente * g.alcance + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.3, 7.0, PO, PO_FUNDO, 0.32, 0.45)
		"bananeira":
			if n > g.preparo and volta < 0.5:
				for i in 3:
					var t := clampf(passou / 0.18 - 0.25 * i, 0.0, 1.0)
					if t > 0.0:
						_corda(i, Basis(Vector3.RIGHT, 0.2 * (i - 1)), l.posicao + frente * 0.4 + Vector3.UP * (0.3 + 2.4 * t), 0.75 - 0.1 * i)
			if nova:
				arco(-PI / 2 + 0.12, false, 1.25, 1.9, VERDE, 0.4)
				arco(-PI / 2 - 0.12, false, 1.25, 1.9, OURO, 0.4, 0.02)
				_poeira(14, l.posicao)
		"parafuso":
			if ida > 0.4 and volta < 0.4:
				_corda(maxi(batida, 0), reto * Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.UP, n * 0.8), pe() + Vector3.UP * 0.95, 1.15)
			if nova:
				arco([0.6, -0.6, 1.2][batida], batida == 1, 1.0, 1.75, CORES[batida], 0.34)
				estourar(8, alvo(), frente * 0.6, 0.8, 8.0, Color.WHITE, CORES[batida], 0.13, 0.3)
		"calcanhar":
			var caindo := n > g.preparo and l.no_ar()
			if nova:
				arco(PI / 2, false, 1.1, 1.9, OURO, 0.36)
				arco(PI / 2 + 0.1, false, 1.05, 1.5, AZUL, 0.3, 0.03)
			if caindo:
				_corda(1, Basis(), osso("pe_d").origin, 0.4)
				soltar(70.0, osso("pe_d").origin, 0.12, Vector3.UP * 4.0, Color.WHITE, OURO, 0.1, 0.3)
			if pousou:
				onda(l.posicao + frente * 0.5, 2.0, OURO)
				_poeira(28, l.posicao + frente * 0.5)


func _corda(qual: int, gira: Basis, onde: Vector3, tamanho: float) -> void:
	por("corda%d" % qual, Transform3D(gira, onde), tamanho, 13.0)


func _poeira(quantas: int, onde: Vector3) -> void:
	estourar(quantas, onde + Vector3.UP * 0.1, Vector3.UP * 0.12, 1.4, 6.5, PO, PO_FUNDO, 0.3, 0.45)
