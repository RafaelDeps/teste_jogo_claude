# Jogo de Arena Constitution

## Core Principles

### I. A Luta Vem Primeiro

- Controle, resposta e impacto dos golpes MUST ficar bons com bonecos simples antes de qualquer
  investimento em arte final, menus ou conteúdo novo.
- Toda ação do jogador MUST mostrar uma reação visível em até 3 quadros (50 ms) da entrada.
- Uma mudança que piora a sensação da luta MUST ser revertida ou ajustada, mesmo com todos os
  testes passando. Quem julga a sensação é o usuário, jogando.

Motivo: arena bonita com luta ruim não segura ninguém.

### II. Teste Antes do Código (INEGOCIÁVEL)

- Toda regra do jogo (dano, combo, recarga, estados, poderes, vitória, decisões do bot) MUST nascer
  de um teste que falha, seguido do código mínimo que o faz passar e da limpeza.
- As regras MUST ficar separadas de imagem, som e entrada, para serem testadas sem abrir janela.
- Todo bug corrigido MUST ganhar um teste que o reproduz.
- Teste MUST NOT ser apagado, pulado ou afrouxado só para passar.
- Visual, som e sensação não têm teste automático confiável: MUST ser conferidos rodando o jogo,
  com captura de tela ou partida, e isso MUST ser dito ao relatar o resultado.

Motivo: o ajuste fino de uma luta muda dezenas de números; sem testes, cada ajuste quebra outro.

### III. 60 Quadros, Sempre

- O jogo MUST manter 60 quadros por segundo a 1080p na máquina de referência (RTX 3050 de 6 GB,
  i5-13420H), inclusive com os dois lutadores usando especiais ao mesmo tempo.
- As regras MUST avançar em passo fixo de 60 por segundo e dar o mesmo resultado para as mesmas
  entradas e a mesma semente aleatória.
- Desempenho MUST ser medido, nunca presumido, antes de uma etapa visual ser dada como pronta.

Motivo: luta frenética depende de tempo exato, e um jogo que trava perde a graça.

### IV. Atitude em Tudo

- Cada lutador MUST ser reconhecível pela silhueta, pela cor e pelo jeito de se mexer.
- Animação, efeito, som e texto MUST ter exagero, humor e energia. Neutro é defeito.
- O estilo visual é cartoon de contorno grosso e cor forte. Grind fiction é tempero visual e
  MUST NOT ditar mecânicas.
- Exagero MUST NOT esconder a leitura da luta: o jogador sempre enxerga os dois lutadores e o golpe
  que está vindo.

Motivo: a identidade é o que separa este jogo de um protótipo genérico.

### V. Pouco e Excelente

- Uma etapa MUST estar jogável e aprovada pelo usuário antes de a próxima começar.
- Conteúdo fora da spec MUST NOT ser adicionado. Ideias novas viram outra spec.
- Entre mais conteúdo e mais acabamento, MUST vencer o acabamento.

Motivo: o objetivo é qualidade, não quantidade.

### VI. Nada Some, Nada Vaza

- Apagar ou substituir trabalho existente além do que foi pedido MUST ter o ok do usuário antes.
- Publicar, enviar para repositório remoto ou instalar programas MUST ter o ok do usuário.
- Pedidos de corte ou otimização MUST listar o que será removido antes de remover.
- As mudanças MUST ser pequenas e fáceis de desfazer. Senhas e chaves MUST NOT entrar no projeto.

Motivo: projetos feitos com IA já perderam cenários inteiros por um pedido mal interpretado.

### VII. Assets Limpos e Refazíveis

- Todo asset de terceiros MUST ter licença que permita uso comercial, com origem e licença anotadas
  em `docs/CREDITOS.md` no mesmo momento em que entra.
- Personagens, nomes, músicas e marcas de obras existentes MUST NOT ser copiados. Referência serve
  para a vibe, nunca para o conteúdo.
- Modelos feitos por script MUST manter o script no projeto. Imagens geradas por IA MUST ter o
  pedido usado anotado.

Motivo: o jogo precisa poder ser publicado sem susto.

### VIII. Aprender e Anotar

- Antes de começar uma tarefa, a página do assunto em `aprendizado/` MUST ser lida. O índice é
  `aprendizado/LEIA-ME.md`.
- Todo aprendizado novo (causa de um bug, técnica que funcionou, tentativa recusada, medição, armadilha
  de ferramenta, preferência do usuário) MUST ser anotado lá antes de a tarefa ser dada como pronta.
- Uma anotação errada ou velha MUST ser corrigida ou apagada assim que for percebida.
- Cada anotação MUST separar o que foi medido ou visto do que é palpite. Senhas e dados pessoais
  MUST NOT entrar.

Motivo: sem registro, o mesmo erro é cometido e corrigido de novo a cada lutador, mapa ou conversa.

## Restrições Técnicas

- Motor: Godot 4.8, com GDScript tipado. Testes: GdUnit4, executados por `./testar.sh`.
- Modelos: Blender 5.2 LTS por script, exportados em GLB. Imagens: Antigravity (`agy`).
- Plataforma da primeira versão: PC, com teclado e mouse ou controle.
- Valores de equilíbrio (dano, tempo, alcance, recarga) MUST ficar em arquivos de dados, fora da
  lógica, para serem ajustados sem mexer em código.
- Dependência nova MUST ser justificada no plano da etapa.

## Fluxo de Trabalho

1. Cada etapa segue: spec, esclarecimento, plano, tarefas, implementação.
2. Antes de planejar ou implementar, ler em `aprendizado/` as páginas dos assuntos envolvidos.
3. Uma tarefa de regra só está pronta com o teste escrito antes, a suíte inteira passando e o jogo
   abrindo sem erros.
4. Uma tarefa visual só está pronta depois de vista rodando na Godot.
5. O relato ao usuário MUST separar o que foi verificado do que não foi.
6. Uma tarefa só está concluída depois de o que ela ensinou estar em `aprendizado/`. Se não ensinou nada
   novo, nada é anotado.
7. A etapa termina quando o usuário joga e aprova.

## Governance

- Esta constituição vale acima de qualquer outra prática do projeto. Em conflito, ela vence.
- Emendas MUST ser propostas com motivo e impacto e aprovadas pelo usuário.
- Versão: MAJOR ao remover ou redefinir princípio; MINOR ao criar ou ampliar; PATCH ao esclarecer.
- Todo plano MUST conferir cada princípio. Exceções MUST ser escritas no plano com a justificativa e
  a alternativa mais simples que foi descartada.

**Version**: 1.1.0 | **Ratified**: 2026-12-22 | **Last Amended**: 2026-12-24
