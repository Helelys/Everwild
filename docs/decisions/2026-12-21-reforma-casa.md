# Reforma da casa, marcenaria e mira do totem — decisoes (2026-12-21)

| Decisao | Escolha | Por que | Rever quando |
|---|---|---|---|
| Niveis | Cabana -> Casa -> Casarao | Resposta do usuario (2 niveis) | a regra de verdade da reforma existir |
| Interior | Comodos novos ligados por corredor: quarto a leste (nivel 1), cozinha a oeste (nivel 2) | Resposta do usuario; os moveis da sala nao saem do lugar | quiser comodos no andar de cima |
| Fachada | Casa 128x104 e Casarao 128x128, na mesma base e com a porta no mesmo lugar | Resposta do usuario ("um pouco maior"); cabe na area ja' limpa da fazenda | a fazenda mudar em volta da casa |
| Marceneira | Nova moradora, Dalva, numa marcenaria propria na vila (entre o poco e a pesquisa) | Resposta do usuario; a Lena virou "Moveleira Lena" para nao confundir | — |
| Preco | 1a reforma gratis e na hora (TEMPORARIO, pedido do usuario); 2a: **assumido** 5000 moedas, tambem na hora | O usuario vai definir a regra original depois | criar a regra original (preco, materiais, dias) |
| Dados | `HouseUpgradeConfig` em `assets/data/house_upgrades.tres` (nomes, textos, precos) | Valores fora do codigo, editaveis no Inspector | — |
| Estado | `GameState.get/set_house_level` (so' em memoria, como o resto do progresso) | O jogo ainda nao salva em disco | existir save |
| Avisar a casa | Grupo `house_views` + `call_group("refresh_house")`; alternativa rejeitada: sinal no GameState (classe estatica sem sinais) | Fachada e interior moram em regioes diferentes, que nem sempre estao carregadas | GameState virar autoload com sinais |
| Montar os comodos | Em tempo de jogo (`scripts/home/cabin_interior.gd`), por cima da sala gerada; alternativa rejeitada: uma cena de interior por nivel | Os moveis do jogador ficam na mesma regiao, sem copiar entre cenas | — |
| Casa fora da tela | A reforma so' remonta o interior quando ele volta a aparecer | Paredes novas nao podem colidir enquanto o jogador esta' em outra regiao | — |
| Moveis nos comodos | `FurniturePlacer.home_areas / in_home`: o piso de cada comodo conta; a frente dos corredores fica livre | Nao deixar um movel trancar a passagem | — |
| Totem | "Usar" na mochila liga a mira: area 3x3 no mouse, verde/vermelha; clique finca, botao direito ou Esc cancela. **Assumido:** sem limite de distancia | Pedido do usuario; as regras de onde cabe sao as de antes | o usuario quiser alcance limitado |

## Open / deferred
- Regra original da reforma (preco, materiais, tempo de obra) — o usuario vai definir.
- 2a reforma a 5000 moedas e instantanea — **assumido**.
- A mira do totem nao tem limite de distancia — **assumido**.
