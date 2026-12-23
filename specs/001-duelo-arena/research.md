# Pesquisa: Duelo na Arena

Itens marcados com **medido** foram testados nesta máquina em 2026-12-22.

## 1. Onde vivem as regras da luta

- **Decision**: simulação própria em GDScript tipado, feita só de objetos de dados, sem nós da engine,
  avançando em passos fixos de 60 por segundo. A Godot apenas desenha, toca som e lê o controle.
- **Rationale**: permite testar tudo sem janela, repetir uma luta igual e simular centenas de lutas. A
  arena é um círculo plano sem obstáculos, então colisão se resolve com contas simples.
- **Medido**: um esboço com 2 lutadores, 6 testes de acerto e 40 poças por passo custa cerca de 13 µs
  por passo (0,1% do tempo de um quadro) e 0,05 s por luta de 60 s. Duas execuções com a mesma semente
  deram resultado idêntico. O jogo real será mais pesado; com 10 vezes o custo ainda há folga.
- **Alternatives considered**: `CharacterBody3D` com `Area3D` (resultado depende da engine, difícil de
  testar e repetir); C++ (complexidade sem necessidade, dado o custo medido).
- **Limite**: a repetição igual vale para a mesma máquina e a mesma versão. Online exigiria reavaliar.

## 2. Imagem suave sem atraso perceptível

- **Decision**: a camada visual guarda o estado anterior e o atual e desenha uma mistura dos dois. A
  câmera é calculada a cada quadro desenhado. A interpolação automática da engine fica desligada.
- **Rationale**: a documentação da Godot avisa que a interpolação mostra um estado levemente atrasado,
  o que pode ser notado em jogos rápidos. Fazendo na nossa camada, ações podem reagir já no primeiro
  passo e teleportes (Mergulho) não deixam rastro.
- **Orçamento de resposta**: até 1 passo para ler o comando (16,7 ms), até 1 para misturar (16,7 ms) e
  até 1 para exibir (16,7 ms) = 50 ms no pior caso, igual ao limite do SC-002. Por isso toda ação MUST
  mudar a pose já no primeiro passo em que é aceita. O atraso do monitor e do controle não entra.
- **Alternatives considered**: interpolação da engine; regras a 120 passos por segundo (menos atraso,
  mas contraria a constituição e dobra o custo; fica como saída se 60 parecer lento).

## 3. Pausa de impacto

- **Decision**: a pausa nos golpes fortes faz parte das regras: a luta inteira congela por alguns
  passos, inclusive o relógio. Comandos apertados durante a pausa são guardados.
- **Rationale**: se fosse só visual, imagem e regra sairiam de sincronia.
- **Alternatives considered**: `Engine.time_scale` (afeta tudo, inclusive testes e som).

## 4. Valores de equilíbrio

- **Decision**: arquivos `.tres` (recursos tipados da Godot), um por golpe e um por lutador. Tempos em
  passos, distâncias em metros.
- **Rationale**: são texto, aparecem no git e podem ser editados no painel da Godot sem mexer em código.
- **Alternatives considered**: JSON (sem tipos nem edição no painel); números no código (proibido pela
  constituição).

## 5. Bot

- **Decision**: o bot produz os mesmos comandos de um jogador e enxerga a luta com atraso. A dificuldade
  muda só atraso, taxa de erro e repertório. A escolha é por pontuação de ações conforme a situação.
- **Rationale**: garante "mesmas regras do jogador" por construção e serve para o torneio de equilíbrio.
- **Alternatives considered**: ler o comando do jogador no mesmo passo (injusto); aprendizado de máquina
  (caro e difícil de ajustar).

## 6. Contorno e estilo cartoon

- **Decision**: cenário com contorno calculado na tela (profundidade e direção das faces), como no
  protótipo. Lutadores com contorno próprio, feito por uma casca escura maior que o corpo.
- **Rationale**: o contorno do lutador precisa ser estável e mais grosso que o do fundo, para a leitura.
- **Medido**: o contorno de tela funciona na 4.8 com `cull_disabled`; sem isso o quadro é descartado. No
  protótipo ele falha nos anéis do chão, porque são degraus de 2 cm. Os anéis passam a ser pintura.
- **A medir**: custo a 1080p com efeitos. Entra como tarefa em cada história visual.

## 7. Animação dos lutadores

- **Decision**: a história 1 usa bonecos simples com poses feitas por código. A partir da história 2,
  esqueleto humanoide único e animações da Universal Animation Library 1 e 2 (Quaternius), ajustadas no
  Blender em tempo e exagero.
- **Rationale**: as duas são CC0 (uso comercial livre), em glTF, com esqueleto comum. A segunda traz
  combos corpo a corpo separados em golpe e recuperação.
- **Risco**: a versão gratuita traz só parte do pacote. A lista exata de golpes MUST ser conferida antes
  de depender dela. O download precisa do ok do usuário.
- **Alternatives considered**: Mixamo (exige conta Adobe e licença menos simples); animar tudo por
  script (tende a ficar duro).

**Revisto em 2026-12-22**: o usuário pediu que lutadores e golpes marcantes sejam feitos do zero ("não quero
que vire asset flip"). As animações da Quaternius saem do plano. No lugar: modelo próprio em partes, com
braços e pernas resolvidos por duas juntas (IK) e poses próprias por golpe em jogo/visao/poses.gd, no tempo
exato das regras. O elástico e o exagero viram estilo, sem depender de download.

## 8. Som

- **Decision**: na história 1, sons de impacto gerados por script. A trilha e os sons finais entram na
  história 5, originais ou licenciados, com origem anotada.
- **Rationale**: o impacto precisa de som já na primeira aprovação, sem depender de download.

## 9. Equilíbrio entre lutadores

- **Decision**: ferramenta que roda 300 lutas por confronto entre bots, com sementes fixas e lados
  trocados, dividida em processos paralelos.
- **Rationale**: atende ao SC-006. Bots não jogam como gente: o resultado é um alarme, e a palavra final
  é jogando.

## Fontes

- https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/physics_interpolation_introduction.html
- https://quaternius.com/packs/universalanimationlibrary.html
- https://quaternius.com/packs/universalanimationlibrary2.html
