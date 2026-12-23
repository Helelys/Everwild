# Construir os prédios e comprar os Lumons de criação — decisões

Roteiro: `docs/decisions/2026-12-22-roteiro-fazenda-lumons.md`, fase 7. Substitui o que era só de teste em `2026-12-22-galinheiro.md` e `2026-12-22-celeiro-terrabell.md`: prédios prontos e 3 animais de graça.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Quem constrói | Marceneira Dalva, no mesmo painel da reforma | Pedido do usuário | — |
| Lugar | O jogador escolhe na fazenda, com a grade de quadrados: verde pode, vermelho bloqueado | Escolha do usuário | — |
| Custo | Galinheiro: 1.500 moedas, 60 madeiras, 20 pedras. Celeiro: 4.000, 120 e 60 | Escolha do usuário | o equilíbrio de moedas for revisto |
| Tempo | Canteiro de obra no dia, pronto na manhã seguinte | Escolha do usuário | — |
| Quem vende os animais | Fazendeiro Tião, num sítio na floresta. Haxe 400, Terrabell 1.200, até 3 por prédio, só com o prédio pronto | Escolha do usuário | — |
| Como colocar | A Dalva entrega uma planta (item); o `PlaceablePlacer`, que já coloca baús, mostra a grade | Mesma grade e mesmas regras do resto do jogo | — |
| Alternativa descartada | Uma mira própria para prédios, como a do totem | Repetiria as regras de onde cabe | — |
| Estado | `GameState` guarda etapa, lugar, moradores e produtos (chave `criacao`); `RanchYard` monta o prédio na fazenda | A Dalva, o Tião e a sala leem o mesmo dado, mesmo longe da fazenda | houver mais de um prédio do mesmo tipo |

## Assumido (o usuário pode mudar)
- **assumido:** um galinheiro e um celeiro por fazenda.
- **assumido:** a fileira na frente da porta também precisa estar livre.
- **assumido:** não dá para fechar o caminho até as saídas da fazenda com um prédio.
- **assumido:** no mesmo dia, clicar na obra a desfaz e devolve a planta; depois de pronto, o prédio não sai do lugar.
- **assumido:** o animal comprado já está no prédio, e produz a partir da manhã seguinte.
- **assumido:** o Tião fica no sítio dia e noite.
- Um jogo salvo da versão de teste abre sem os prédios e sem os animais. Ovos e leites da mochila continuam.
- As árvores e a pedra tiradas para os prédios de teste voltaram ao lugar.
- **assumido:** o sítio fica na borda norte da clareira grande da floresta; saíram dali 3 árvores e 1 arbusto. O meio da clareira continua livre.
