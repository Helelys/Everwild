# Desafio da semana

Os oito jovens da vila (os da amizade) desafiam o jogador para uma luta com os três Lumons deles.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Frequência | Um desafio por semana **com cada um** (**assumido**: o pedido não dizia se era um por pessoa ou um no total) | O prêmio é um coração "com aquele NPC" | os corações subirem depressa demais |
| Equipe | Três Lumons fixos por pessoa, em `assets/data/villagers/*.tres` | Pedido do usuário | — |
| Nível | Cada um copia o nível de um Lumon sorteado da equipe do jogador | Pedido do usuário | — |
| Vitória | Um coração inteiro (100 pontos) | Pedido do usuário | — |
| Coração além da próxima cena | Fica guardado e entra quando a cena for vivida | A história não é pulada e o prêmio não se perde | — |
| Derrota ou desistência | Nada muda: a vida da equipe volta ao que era antes, sem hospital. O desafio da semana foi usado | Pedido do usuário ("ao perder, nada acontece") | — |
| XP | A dos três Lumons, só na vitória (**assumido**); sem rubi de alma | Toda batalha do jogo dá XP; os Lumons têm dono | a equipe subir depressa demais |
| Tamanho da equipe do jogador | Até 6, contra 3 | O usuário escolheu manter, sabendo que com 6 do mesmo nível quase sempre se vence | os desafios ficarem fáceis demais |
| Convite | Na conversa, a partir da segunda; recusar não gasta o desafio | Dá para se preparar e voltar | — |
| Onde luta | Ao ar livre; dentro de casa, usa o cenário e a luz da cidade | Não há cenário de interior | — |
| Banco do adversário | Dentro do `BattleManager`: `reserves`, `is_opponent_switching()` e `send_next_opponent()` | Rejeitado encadear três batalhas: vida, trocas e resultado passariam de uma cena para outra | o adversário precisar trocar por estratégia |
| Texto do golpe no botão | "Defesa + (5t)" no botão; por extenso na ficha e ao passar o mouse | "Defesa + (5 turnos)" não cabia em nenhum golpe desse tipo | — |

## Medição

Simulação com todos no mesmo nível (10 e 30), 60 lutas por caso, os dois lados com a mesma IA:

| Lumons do jogador | Vitórias |
|---|---|
| 1 | 0 a 18% |
| 2 | 5 a 66% |
| 3 | 46 a 98% |
| 6 | 100% |
