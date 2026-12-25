# Bugs: como corrigir e os que já apareceram

## Método

1. **Repetir.** Mesma semente, mesmo lutador, mesmo mapa. Com `bagunca.gd` a semente já vem na mensagem.
2. **Achar a causa medindo.** Imprimir números, comparar com uma cópia da versão antiga, desligar uma parte de cada vez.
3. **Teste que falha** com o código atual.
4. **Menor conserto** que resolve a causa, só no lugar certo.
5. Teste passa, suíte passa, e as partidas gravadas ficam iguais se a regra não devia mudar.
6. Procurar o mesmo erro nos outros lutadores. Quase sempre há irmãos.
7. Anotar aqui.

Se o conserto não mudou nada, desfazer: a causa era outra.

## Na luta

| O que se via | Causa | Conserto |
|---|---|---|
| Corrente do Sombra não saía para o lado | dash e pulo juntos perdiam o pulo | tolerância de poucos passos entre os dois |
| K.O. por veneno mostrava o caído errado e "TEMPO!" | nesse evento quem sofre vem em `quem` | escolher quem está com vida zero |
| Tela quebrava quando alguém morria soltando o especial | `golpe_atual` nulo no mesmo passo | conferir antes de usar |
| Overdose da Médica envenenava de novo ao estourar | o veneno estava no próprio golpe | veneno passou para o gás |
| Pisão da Campeã não saía do lugar | atacar no chão zera a velocidade | exceção só para o pisão |
| Mergulho da Tinta saía fora do muro | não olhava onde ia sair | procurar ponto livre |
| Entrega expressa acabava dentro de um contêiner | o mesmo | parar do outro lado ou antes |
| Mil cortes do Ronin parava em cima do vão | o mesmo | parar na beirada |
| Quase todas as quedas eram de gente arremessada | não recuperavam o controle | controle volta abaixo da beira |
| Lutador preso em fresta do mapa | espaço menor que o corpo | bloco invisível |
| Mira se soltava entre os rounds | alvo caído era esquecido | trava continua |
| Câmera congelava | lista sem tipo dava erro no meio | `.assign()` |
| Marreta sobrava ao recomeçar | faltava limpar | `limpar()` no kit |

## No visual

| O que se via | Causa | Conserto |
|---|---|---|
| Modelo inteiro estourado e brilhante | saiu sem cor de vértice | marcar a cor para render |
| Lascas saindo da cintura | faixa com peso da mão | tirar ossos do braço |
| Buraco preto ou pele atravessando no ombro | pele apagada de mais ou de menos | escolher pele pelo peso do braço |
| Pintura velha depois de gravar | `valid=false` no `.import` | apagar a linha e importar de novo |
| Rastro com quadrado branco | brilho alto no pedaço que nasce | reduzir no shader |
| Contorno sumido | quadro descartado por estar de costas | `cull_disabled` |

## Travas e barulho

Tudo em [desempenho.md](desempenho.md).

## Nas ferramentas

| O que se via | Causa | Conserto |
|---|---|---|
| Medidor mostrava 0 W | `nvidia-smi -f` só grava no fim | `stdbuf -oL` com saída para arquivo |
| Fotos de antes e depois diferentes | a câmera da ferramenta ficou ativa | usar a câmera da cena |
| Resultado estranho em teste longo | arquivos mudaram no meio | rodar numa cópia |
| Janela da Godot congelada | tela bloqueada com sincronia vertical | `--disable-vsync` |
| Peças que se mexem apareciam no meio do mapa na foto | `ver_mapa.gd` mexia antes de a cena ficar pronta | esperar um quadro |

## Conhecidos e aceitos

- "Dentro da parede" na bagunça: quem pousa encostado em algo só é empurrado no passo seguinte. Um passo não se vê; a ferramenta pede dois seguidos.
- Round que acaba por tempo no meio do golpe final da Campeã: quem ela segura fica preso um quadro a mais. Não aparece no jogo; a bagunça só confere durante a luta.
- Quatro quadros atrasados em 29 minutos de jogo, por milésimos. Causa não encontrada.
