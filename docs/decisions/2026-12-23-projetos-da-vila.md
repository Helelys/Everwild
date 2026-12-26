# Projetos da vila (fase 6)

Pedido: "Pode começar", sobre a proposta de quatro projetos entregues aos poucos
num quadro na praça.

## O que foi aprovado

- Quadro na praça; entregas parciais, guardadas no jogo salvo; sem prazo.
- Os dois primeiros abertos; terminar os dois abre os outros dois.
- A obra fica pronta na manhã seguinte à última entrega.

## Quantidades e valores (escolhidos por mim, para ajustar)

| Projeto | Entregas | Libera |
|---|---|---|
| Reformar a ponte da praia | 60 madeiras, 40 pedras, 500 moedas | Píer com os peixes da praia mais atum (95), peixe-leão (150, de dia) e arraia-lua (220, à noite) |
| Estufa da vila | 20 colheitas de prata ou ouro, 5 de ouro | 40 lotes para qualquer cultura em qualquer estação; o Lauro vende sementes de todas |
| Ampliar o centro de pesquisa | 10 esmeraldas, 10 obsidianas, 3 rubis de alma | Lumons despertados no nível 10 (antes, 1) |
| Festival na praça | 5 pratos, 8 peixes, 20 colheitas | Praça enfeitada e a Mascate Zuri: cobre 40, esmeralda 120, obsidiana 120, totem 600, irrigador de obsidiana 1500 |

Tudo em `assets/data/village_projects.tres`, menos os preços (`item_data.gd` e
`placeable_catalog.gd`) e os peixes (`fishing.tres`).

## Decisões técnicas

| Decisão | Escolha | Rejeitado | Por quê | Rever quando |
|---|---|---|---|---|
| Dados | Um `.tres` com os projetos (`VillageConfig`) | Constantes no código | Mesmo padrão da comida e da pesca | houver dezenas de projetos |
| Regras | `VillageProjects`, estático; progresso em `GameState` | Um nó por projeto | O quadro, o mapa e o save leem o mesmo estado | projetos tiverem etapas |
| Mapa | `VillageYard` cria os objetos ao entrar na região | Refazer `town.tscn` e `beach.tscn` | As cenas não mudam conforme o progresso | a vila passar a ser salva |
| Estufa | Região própria com `FarmingField.any_season` | Canteiro ao ar livre na vila | Reusa plantio, rega e save da fazenda | – |
| Píer | Água própria (`pier`), recortada do mar | Peixes raros em toda a praia | Só o píer dá os raros | – |

## Detalhes

- Itens saem da qualidade mais baixa para a mais alta, e o quadro mostra qual vai.
  O rubi é escolhido pelo jogador (botão Trocar): nenhum some sem aviso.
- A mistura que deu errado não vale como prato.
- Na estufa entram baús, bancadas e irrigadores; totem, caminho, muda e prédio não.
- A estufa cresce e é salva mesmo sem o jogador entrar nela naquele dia.
- O alcance do quadro é curto (20 px) porque há um banco ao lado que usa o E.

## Conferência

`tools/validate_stage48.gd`; telas em `production/qa/evidence/village_*.png`.
