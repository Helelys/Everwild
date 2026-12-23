# Galinheiro — decisões

> Prédio pronto e animais de graça foram substituídos por compra: `2026-12-22-construir-e-comprar.md`.

Roteiro: `docs/decisions/2026-12-22-roteiro-fazenda-lumons.md`, fase 7 (parte adiantada para teste).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Formato | Casinha na fazenda, com interior | Escolha do usuário | — |
| Construção | Já pronta quando o jogo abre | Escolha do usuário; é um teste | a fase 7 fizer a Dalva construir |
| Moradores | 3 Haxes, soltos na sala | Escolha do usuário | a fase 7 trouxer o vendedor |
| Produto | Cada Haxe bota 1 ovo por manhã; sem ração | Escolha do usuário | a fase 7 trouxer a ração |
| Região | `coop`, uma região como a cabana (`RanchInterior`) | Portas, câmera e luz de dentro já funcionam assim; parada quando o jogador está fora | — |
| Alternativa descartada | Cercado aberto dentro da cena da fazenda | Os Haxes ficariam rodando o tempo todo e disputariam espaço com a plantação | — |
| Passeio | Linha reta entre pontos sorteados num retângulo sem móveis (`wander_area`) | Não há nada no meio da sala; descartado o cálculo de caminho (`AStarGrid2D`) | houver móveis no meio da sala |
| Ovos | Uma contagem em `GameState` (chave `criacao` do jogo salvo), regras em `Ranch`, valores em `assets/data/coop.tres` | A sala só mostra; dormir funciona mesmo sem ela aberta | houver produtos diferentes |

## Assumido (o usuário pode mudar)
- **assumido:** ele fica ao sul da estrada da vila; duas árvores da frente da porta saíram e o gramado aberto do meio ficou livre para plantar.
- **assumido:** o ovo vende por 25 moedas (a cenoura vende por 20).
- **assumido:** os ninhos guardam até 6 ovos; com eles cheios, os Haxes não botam.
- **assumido:** no primeiro dia já há 3 ovos, também num jogo salvo de antes.
- **assumido:** os Haxes não têm colisão, para nunca prender o jogador na sala.
- **assumido:** de noite eles dormem na palha.
- O Haxe continua fora do `MonsterCatalog`: não luta nem aparece no Lumonário.
- O galinheiro foi posto direto em `demo_world.tscn`; gerar a fazenda do zero (`generate_resources.gd`) o apagaria.
