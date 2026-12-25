# Testes

## Rodar

- Um arquivo ou pasta: `./testar.sh testes/regras/test_dj.gd`
- Tudo, em partes ao mesmo tempo, cerca de 2 minutos: `aprendizado/scripts/suite.sh`
- Só vale se cada parte disser `TUDO PASSOU`. "Faltou rodar teste" também é falha.
- Mensagem completa: `find reports -name results.xml -mmin -5 | xargs grep -h -A6 "<failure"`

## Escrever

- Teste antes do código. **Ver falhar pelo motivo certo**: erro de compilação não conta.
- Bug corrigido ganha teste que falha com o código antigo. Já aconteceu de o teste passar sem a correção, porque a luta de teste era curta demais.
- Valores próprios de `testes/apoio/ajuda.gd`, para ajuste de equilíbrio não quebrar regra. `AjudaLuta.de_verdade` quando precisar dos dados do jogo.
- Nome de arquivo único no projeto inteiro: os resultados são guardados pelo nome.
- `test_parameters` em **uma linha só**, senão a contagem erra.
- Nunca apagar, pular ou afrouxar teste só para passar. Limite só muda com motivo escrito.

## Teste que falha por culpa dele mesmo

| Sintoma | Causa |
|---|---|
| Faltam ou sobram poucos passos | pausa de impacto; dar folga |
| O adversário bate antes | mandar o outro esperar |
| Tiro devolvido de perto não acerta | aumentar a distância |
| Golpe não chega em quem foge | o fugitivo bateu no corpo do outro; fugir de lado |
| Falso alarme em mapa | o ponto de partida estava dentro da parede |
| "0 testes rodados" | outra importação ao mesmo tempo; rodar sozinho |
| Rodam menos do que os escritos | erro no meio do arquivo, ou nome de arquivo repetido |
| O teste para no meio sem mensagem | o nó foi apagado com `free()` durante um `await`; usar `queue_free()` |

## Além dos testes

| Ferramenta | Procura |
|---|---|
| `bagunca.gd` | aperta tudo ao acaso e confere o que nunca pode acontecer nas regras |
| `bagunca_tela.gd` | o mesmo na cena completa, atrás de `SCRIPT ERROR` |
| `maratona.gd` | sobra de nós entre partidas |
| `percorrer.gd` | o caminho inteiro com teclas; tem que dizer "FLUXO INTEIRO CERTO" |
| `test_partidas_gravadas.gd` | se as regras mudaram sem querer |

`percorrer.gd` ficou quebrado desde a tela de carregamento, porque esperava um tempo fixo e ninguém rodou depois. Esperar por acontecimento (`_ate`), nunca por segundos, e rodar no fim de cada spec.

"HOUVE FALHA" sem nenhum teste vermelho é nó solto na memória: rodar o arquivo direto e procurar "orphan".

Teste que solta muito golpe que avança precisa pôr os lutadores de volta no lugar a cada um, senão eles se encontram no meio e se acertam.

O `percorrer.gd` joga contra um bot de verdade: ele pode acertar o jogador bem na hora da tecla. Passo que aperta tecla espera o lutador ficar livre e tenta de novo.

A bagunça já achou lutador dentro da parede e poder que quebrava quando o dono morria. Vale rodar depois de todo lutador ou mapa novo.
Regra mudou de propósito: gravar de novo com `ferramentas/gravar_partidas.gd`.

**Não dá para testar sozinho:** sensação da luta, som ouvido e controle físico. Dizer isso no relato.

- No teste de regra, `passos_fim_round` é curto: para medir algo depois do nocaute, aumentar esse número antes, senão o round recomeça no meio.
- `print` dentro de teste não aparece no resumo do `testar.sh`; gravar em arquivo dentro de `build/`.
