# Medições: Duelo na Arena

## 2026-12-22, luta crua (T050)

RTX 3050 6 GB, tela cheia 1920x1080, tela de 144 Hz, bonecos e arena provisórios.
Ferramenta: `ferramentas/medir_quadros.gd`.

| Medida | Mediana | 99% | Pior | Meta |
|---|---|---|---|---|
| Quadro, luta normal (15 s) | 3,2 ms | 5,6 ms | 22,1 ms | 99% até 16,7 ms |
| Quadro, estresse (15 s) | 3,4 ms | 7,0 ms | 19,6 ms | 99% até 16,7 ms |
| Reação ao golpe | 16,0 ms | 24,5 ms | 24,5 ms | até 50 ms |
| Reação ao pulo | 12,0 ms | 18,6 ms | 18,6 ms | até 50 ms |
| Reação ao dash | 18,2 ms | 25,9 ms | 25,9 ms | até 50 ms |

- 1 quadro passou de 16,7 ms em cada partida medida (de 4472 e de 4091).
- São 8 medidas por ação. A reação vai do aperto simulado até a pose nova ser desenhada: não conta o
  atraso do teclado, do controle nem da própria tela.
- O estresse repete impactos fortes sem parar. Os especiais ainda não existem; repetir quando entrarem.

Round entre bots médios (SC-005, meta de 30 a 75 s): média de 38,6 s em 48 rounds, de 21,4 a 55,7 s.

## Porta da sensação (T051)

2026-12-22: o usuário jogou a luta crua e aprovou ("cara ta muito legal"), sem pedir ajustes. O número de
partidas jogadas não foi informado.

## 2026-12-22, final arena and screens (T056)

Fullscreen 1080p, vsync off, screen locked, new arena with outline, shadows and see-through walls.

| Measure | Median | 99% | Worst | Over 16.7 ms |
|---|---|---|---|---|
| Frame, normal fight (15 s) | 3.5 ms | 5.0 ms | 15.7 ms | 0 of 4189 |
| Frame, stress (15 s) | 3.8 ms | 7.2 ms | 11.4 ms | 0 of 3708 |

T057 (user confirms the whole story): **pending**, work continues with the user's permission for this night only.

## História 2: Elementos (2026-12-22)

Janela de 1920x1080, sem sincronia, depois de 2 s de aquecimento.

| Modo | Mediana | 99% | Pior | Acima de 16,7 ms |
|---|---|---|---|---|
| Luta entre bots | 3,81 ms | 6,69 ms | 8,22 ms | 0 de 3759 |
| Estresse, os dois com especial cheio e sem recarga | 4,50 ms | 7,79 ms | 10,54 ms | 0 de 3143 |

Capturas em docs/capturas/us2. T074 (o usuário jogar e aprovar) está pendente.
