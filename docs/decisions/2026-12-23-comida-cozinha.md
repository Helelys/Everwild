# Comida e cozinha (fase 3) — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Onde cozinhar | Fogão da sala: 8 pratos simples desde o começo. Cozinha do Casarão: também os 8 fortes (XP e atributo) | Escolha do usuário | — |
| Quem come | O jogador (energia) ou um Lumon da equipe (vida, XP, atributo), escolhido na tela "quem come?" | Escolha do usuário | — |
| Bônus de atributo | +10% até dormir; um prato por atributo (HP, ATK, ATK SP, DEF, DEF SP, SPD) | Escolha do usuário | as batalhas de chefe forem equilibradas |
| Receitas | Descobertas misturando 2 ou 3 ingredientes; a que dá certo fica anotada no caderno | Escolha do usuário (não a recomendada, que era mostrar todas) | — |
| Dados | Uma tabela em `assets/data/cooking.tres` (`CookingConfig`); regras em `Cooking`; receitas e favoritos descobertos no `GameState` (chaves `receitas` e `favoritos`) | Mesmo jeito da bancada; tudo se ajusta num arquivo | os pratos passarem de umas dezenas |
| Alternativa descartada | Pôr os pratos nas receitas da bancada | Ela mostra tudo de início; aqui a receita é descoberta | — |

## Pratos
- **Simples:** batata assada, sopa de legumes, omelete, milho na brasa, vitamina de morango, salada verde, doce de coco, salada de frutas.
- **Do Casarão, XP:** bolo de cenoura (40), torta de abóbora (90).
- **Do Casarão, atributo:** creme de milho (HP), lasanha de berinjela (ATK), torta de uva (ATK SP), gratinado de batata (DEF), ensopado roxo (DEF SP), sorvete de melão (SPD).

## Assumido (o usuário pode mudar)
- **assumido:** mistura errada gasta os ingredientes e vira gororoba (energia 8, vida 4). "Foi quase" aparece quando 2 dos 3 ingredientes de um prato estão certos.
- **assumido:** um prato forte no fogão simples avisa que pede o Casarão e não gasta nada.
- **assumido:** o prato favorito rende 50% a mais (cura, XP e bônus). Começa como "???" na ficha e aparece quando o Lumon come o prato.
- **assumido:** só um bônus por Lumon de cada vez; um prato novo troca o anterior.
- **assumido:** comida não é gasta se não fizer efeito, e não pode ser usada durante a batalha (lá continua só a poção).
- **assumido:** cada prato é vendido por mais do que a soma dos ingredientes.
- **assumido:** o coco agora também cura Lumons (8) e abre a mesma tela.
- Haxe e Terrabell já têm favorito nos dados, mas não entram na equipe, então ainda não comem.
- **Temporário (teste):** ao abrir o jogo, o baú da casa é completado até 20 de cada um dos 15 ingredientes, também numa partida salva. Para tirar, apagar `test_chest_food` de `scenes/main.tscn`.
