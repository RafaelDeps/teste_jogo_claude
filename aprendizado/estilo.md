# Estilo: o que agrada e o que foi recusado

## A direção

- Cartunesco com proporção de herói, como Overwatch, LoL e Deadlock: corpo adulto, formas angulosas, rosto marcante, couro, metal e tecido de verdade.
- Grind fiction é tempero do visual. Não manda nas mecânicas.
- Uma ideia forte por personagem, poucas cores, áreas vazias, rosto com personalidade.
- Referência serve para a vibe. Nunca copiar roupa, rosto ou nome.
- O jogo não pode virar asset flip: lutadores, armas, mapas, efeitos e telas são feitos do zero. Pronto só no que é secundário, com licença anotada em `docs/CREDITOS.md`.
- O coliseu é mapa de teste. Não amarrar história nem visual de personagem nele.

## O que já foi recusado

| Tentativa | O que ele disse | Lição |
|---|---|---|
| Bonecos arredondados | "genéricos" | nada de corpo de brinquedo |
| Seis conceitos com textura e proporção realistas | "tudo mega realista" | o exagero tem que aparecer |
| Quadrinho punk | gostou, "mas tá com muita cara de IA" | cortar respingo em tudo, fivela sem função, brilho, degradê, rosto de modelo, pose padrão |
| Personagem desenhado em vetor por código | "ficou muito feio" | não desenhar personagem por código |
| Máscara de chacal com cara de animal | queria a máscara da imagem dele | pedir a referência antes de interpretar um nome |
| Rosto da pintora achatado de propósito | "a cara dela é afundada" | seguir as medidas do desenho aprovado |
| Maquinista com a boca aberta e dentes | "muito feio" | em rosto feminino, boca fechada e sorriso de canto |
| Elementalista como monge ou com membros de elemento | "não gostei de nenhum dos dois" | ele prefere gente com história, não arquétipo |
| Boné vermelho, bigode e calça azul no Sucateiro | (percebi antes de mostrar) | conferir se as cores lembram alguém famoso |
| Primeiros treze modelos (até a 013) | "muito feios, cai tudo em um vale da estranheza, nada é muito realista, mas também não é cartoon" | não ficar no meio do caminho: cabeça maior, rosto desenhado, planos largos, cabelo em blocos, pintura limpa sem ruído de foto |
| Modelos da 014: cabeça feita por medidas, planos lisos, cabelo em blocos | "ficaram piores, vc só tirou os detalhes, e os rostos que eram feios ficaram mais feios ainda" | estilizado não é liso: LoL e Deadlock têm muito detalhe pintado. Rosto sai de um desenho, não de números (ver [modelar-lutadores.md](modelar-lutadores.md)) |

**Aprovado como padrão (25/12/2026): a Tinta da 021.** "Agora parece um rosto de verdade". Sem queixo de triângulo, sem bochecha afundada nem inchada, e cada lutador com um rosto só dele.

## Ordem que evita retrabalho

1. Conversar sobre quem é a pessoa: o que ela quer, do que tem medo, por que luta assim.
2. Desenho do conceito, um personagem por vez.
3. Modelo 3D parado. **Ele aprova antes de animar.**
4. Animar, pôr no jogo, ele joga e aprova.

## Leitura da luta

- Cada lutador tem que ser reconhecido só pela silhueta (`capturar.gd ... silhuetas`).
- Uma cor para cada coisa: azul no corpo é só parry; defesa é creme; dano que passou da defesa é laranja. A defesa azulada era parte da confusão com o parry.
- Efeito nunca tapa os lutadores: clarão, fumaça, anel e letreiro grandes demais já tiveram que diminuir várias vezes.
- Líquido e luz muito claros estouram para branco no jogo. Usar cor mais escura e saturada do que parece certo no Blender.
- Todo texto do jogo em português do Brasil. Já escapou português de Portugal ("Escolhe o teu lutador").

## Voltar um lutador ao modelo antigo (25/12/2026)

- O usuário preferiu os modelos de antes da 014 para quem ainda não foi refeito na 021. Eles estão no git em `6591764^`: `.glb`, `_armas.glb`, `_cor.png` e `_relevo.png`.
- Modelo antigo precisa da luz antiga. A lista `DE_ANTES` (`jogo/visao/corpo_ossos.gd`) liga o shader `heroi`, o ganho de 1,5 (Sombra 2,1) e o contorno grosso. Com a luz nova ele fica escuro e lavado.
- Ao refazer um deles: gravar pelo caminho da 021, tirar de `DE_ANTES`, pôr em `PINTADOS_A_MAO` e voltar o ganho para 1,1.
- A Maldita ficou com a versão da 021 (o usuário confirmou); a fera dela, que só tinha a da 014, voltou à de antes. As versões da 014 estão no commit `b969edb`.
- Motoqueira e Vocalista nasceram depois da 014: não existe versão antiga.
