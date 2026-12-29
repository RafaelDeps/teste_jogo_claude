# Comandos e jeito de trabalhar

## Dia a dia

| Quero | Comando |
|---|---|
| Jogar | `godot --path .` |
| Abrir direto numa luta | `godot --path . -s ferramentas/experimentar.gd -- sombra elementos facil` |
| Importar depois de criar arquivo | `godot --headless --path . --import` |
| Fotos do jogo | `godot --path . --disable-vsync --windowed --resolution 960x540 -s ferramentas/capturar.gd -- build/cap lutador <id>` |
| Fotos iguais, para antes e depois | `ferramentas/fotografar.gd` (com `poses`, `feras` ou `volta`, que dá a volta em cada mapa) |
| Juntar antes e depois numa imagem | `python3 -I ferramentas/lado_a_lado.py ANTES DEPOIS NOME SAIDA.jpg [corpo, rosto, poses ou fera]` |
| Diferença em número | `aprendizado/scripts/cmpfotos.py pasta_a pasta_b` |

Cada ferramenta explica o próprio uso nas primeiras linhas do arquivo.

## Scripts desta pasta (`scripts/`)

| Script | Para quê |
|---|---|
| `suite.sh` | todos os testes, em partes ao mesmo tempo |
| `copiar.sh PASTA` | cópia do jogo para medir enquanto o projeto muda |
| `tabela.py`, `status.py` | equilíbrio |
| `foto.py`, `monta.sh` | fotos do modelo no Blender |
| `ver_pose.sh`, `ver_pose.gd` | poses soltas no jogo |
| `mapa.sh` | gera, importa e fotografa um mapa |
| `cmpfotos.py` | diferença entre duas pastas de fotos |

## Cuidados

- **Não mexer em arquivo do projeto enquanto um teste ou torneio longo roda nele.** Usar uma cópia. Já perdi 2.500 partidas assim.
- `./testar.sh` recebe o caminho simples (`testes/visao/test_peso.gd`). Com `res://` na frente roda 0 testes.
- Não rodar Blender gravando textura junto com a Godot importando.
- Medição de energia e de quadros roda sozinha.
- Com a tela apagada ou bloqueada, a Godot congela com sincronia vertical: usar `--disable-vsync`.
- `percorrer.gd` **não** combina com `--fixed-fps`.
- Comando acima de 2 minutos vai para segundo plano, com limite de tempo folgado. Limite curto já matou torneio e suíte no meio. O `passeio.gd -- todos` precisa de uns 30 minutos.
- A pasta temporária some quando o notebook reinicia. O que vale a pena guardar vai para o projeto.
- `git stash` esquecido parece trabalho perdido: conferir `git stash list`.
- Pasta com arquivo que a Godot não deve ler leva `.gdignore`.
- Script não apaga com `rm "$pasta"/*`: se a variável vier vazia, apaga o que não devia, e o comando inteiro é barrado. Gravar por cima resolve.

## Imagens de conceito

- Feitas com o Antigravity: `agy -p "pedido" --mode accept-edits --output-format json`. Só imagem: não faz 3D nem som.
- Tem limite por hora. Quando acaba, volta em uma hora ou mais.
- Guardar o pedido usado e anotar em `docs/CREDITOS.md`.

## Com o usuário

- Português do Brasil, palavras simples, poucas mensagens e curtas. Responder primeiro o que ele perguntou.
- Pedir ok antes de commit, push, apagar ou instalar.
- Quem escreve ou pede spec é ele. Os documentos do speckit ficam em inglês.
- Dizer o que foi conferido e o que não foi. Resultado que ainda está rodando não é resultado.

## Baixar e abrir num computador limpo (28/12/2026)

- Clone raso: cerca de 1 GB. Depois de preparado, a pasta fica com 2,3 GB.
- O primeiro `godot --headless --path . --import` leva de 6 a 7 minutos. Abrir o jogo antes de ele acabar dá milhares de erros de arquivo faltando: não é defeito, é o preparo pela metade.
- As fotos do README ficam em `docs/leiame/`.
