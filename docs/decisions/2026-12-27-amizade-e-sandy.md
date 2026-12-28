# Amizade, presentes e a história da Sandy (etapa 2) — decisões

Roteiro: `design/personagens/jovens-da-vila.md`. Os números ficam em `assets/data/friendship.tres`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Regras | `Friendship` estático, com o progresso em `GameState` (`"amizades"` no jogo salvo) | Cada morador existe em mais de uma cena; um nó por morador perderia o progresso | houver amizade com os moradores antigos |
| Dados | Gostos, respostas, falas, cenas e fim no `.tres` de cada um (`VillagerData`) | Um arquivo por pessoa, fácil de revisar | as cenas ficarem grandes demais para o arquivo |
| Escolhas | A caixa de diálogo atual ganhou botões; `open(..., choices, required)` e `get_choice()` | Rejeitado addon de diálogo: já temos caixa, retratos e cutscenes | uma conversa precisar de ramos longos |
| Conversa | `FriendTalk` conduz cena, presente, fala do dia e escolha final | Tira de `main.gd` um fluxo com várias caixas seguidas | |
| Cenas | Passos do `CutscenePlayer`, com `choice` e `music` novos | Uma forma só de contar cenas | |
| Presente | Falar segurando o item; o jogo pergunta antes | Ninguém perde um item sem querer | |
| Portão da história | A amizade para no nível da próxima cena (2, 4, 6, 8, 10); presente nem é oferecido enquanto espera | Presentes não pulam a história e não são desperdiçados | |
| Piso | A amizade não desce do nível da última cena vivida | Uma cena vivida não se desfaz | |
| Fim | Pergunta obrigatória (Esc não pula), mesmo pulando a cena; amizade pode virar namoro depois | O jogador nunca fica sem resposta | |
| Vários namoros | Permitidos; quem namora ganha uma fala sobre isso | Pedido do usuário | |
| Itens | 13 presentes novos, vendidos pelo Lauro; a lista da loja rola acima de 9 linhas | Faltavam discos, café e outros itens do roteiro | o ateliê e outros lojistas venderem parte deles |
| Música | `sandy_song`, composta para a última cena | A cena é sobre a primeira música dela | |

## Cuidados da história da Sandy
- O vício só aparece em conversa. O jogo não mostra bebida nem cigarro na cena, e nenhuma escolha fecha o caminho.
- O jogador não a "conserta": ele fica por perto, e é ela quem pede ajuda ao pai e à Clara.
- Ela agora também fica ao lado da taverna das 20h às 21h, a hora do movimento.

## Em aberto
- Os outros sete ganham pontos e reagem a presentes, mas param no nível 2 até as cenas deles (etapas 3 e 4).
- O ritmo (cerca de 150 pontos por semana com conversa diária e dois presentes amados) é estimativa; falta testar jogando.

Teste: `tools/validate_stage76.gd`. Fotos: `production/qa/evidence/2026-12-27-amizade-*.png` (`tools/capture_friendship.gd`).
