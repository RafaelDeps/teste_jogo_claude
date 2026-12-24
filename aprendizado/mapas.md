# Criar um mapa

Cada mapa é um script em `arte/modelos/mapas/<nome>.py`, feito com `oficina.py`. O mesmo comando cria o **desenho e a parede das regras**, para ninguém bater no que não vê.

- Gerar, importar e fotografar: `aprendizado/scripts/mapa.sh <nome>`
- O script escreve o modelo, as tintas, `dados/mapas/<nome>.tres` e `jogo/visao/mapas/<nome>.tscn`. Não editar esses à mão.
- Medidas do jogo: x para a direita, y para cima, z para trás, em metros.
- Mapa novo entra em `Mapas.ORDEM` (`jogo/telas/mapas.gd`) e precisa de foto para o cartão (`ver_mapa.gd` com dois pontos no fim).

## Tamanhos que importam

| Coisa | Medida |
|---|---|
| Corpo | raio 0,5 m, altura 1,8 m |
| Pulo / pulo duplo | 2,07 m / 4,1 m |
| Dash | 4,7 m |
| Degrau que se sobe andando | 0,45 m |
| Velocidade comum | 8 m por segundo |

## O que deu certo

- Bastante coisa se mexendo: roda-gigante, carrossel, guindaste, telão, chuva, pétalas. Peça móvel usa `m.no = "movel%d"`, no bloco de mesmo número.
- Lugares de começo longe uns dos outros e justos. Conferir com `ferramentas/torneio_grupo.sh`: cada canto deve vencer perto de 25%.
- Quem cai no vão perde um pouco de vida e volta. Meta: menos de 1 queda por minuto para cada lutador.
- Mapa recusado: trem em movimento.

## O que deu errado

- **Frestas:** entre um objeto e a borda, ou entre dois blocos, sobrava espaço menor que o corpo, e alguém ficava preso. Preencher com bloco invisível (`m.bloco`). `test_mapas_da_noite.gd` procura isso.
- **Vãos:** poder que anda, golpe no ar e bot distraído acabavam caindo. Poder que desloca tem que parar na beirada.
- **Rampa:** o corpo parecia no ar por arredondamento, porque `Vector3` guarda 32 bits e `float` guarda 64. Depois de pousar, usar `l.chao = l.posicao.y`.
- **Travas:** testar todos os blocos a cada passo ficou caro. Uma grade que só olha os vizinhos resolveu (99% dos quadros: de 17 para 12 ms).
- Céu nunca no modo "quality": sozinho era o maior gasto da placa ([desempenho.md](desempenho.md)).
- Ruído, água e outros sons de fundo são gerados em `ferramentas/gerar_ambiente.py`.
