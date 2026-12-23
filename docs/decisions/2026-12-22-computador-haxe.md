# Computador dos Lumons (fase 2) e Haxe — decisões

Roteiro: `docs/decisions/2026-12-22-roteiro-fazenda-lumons.md`, fase 2.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Lumons fora da equipe | Guardados num computador | O usuário trocou o santuário na fazenda por ele | — |
| Lugar | Um na cabana e um no centro de pesquisa, com os mesmos Lumons | Escolha do usuário | — |
| Ajuda na fazenda | Nenhuma: só ficam guardados | Escolha do usuário; quem trabalha é o totem e os irrigadores | — |
| Trocar a equipe | Só no computador; a aba Lumons muda a ordem e mostra quantos estão guardados | Escolha do usuário | — |
| Dados | A `reserva` de `GameState`, sem limite; mesma chave no jogo salvo | Jogos salvos continuam valendo | — |
| Objeto | Cena `scenes/town/lumon_computer.tscn` com `InteractSpot` (`kind = computer`), posta nas duas salas | Já existia o objeto de "E" (barco, pedestal) | — |
| Alternativa descartada | Computador criado por código ao entrar na sala | Não apareceria no editor | — |
| Haxe | Lumon Normal; arte e dados prontos, fora do `MonsterCatalog` | O usuário pediu para criar sem introduzir | a fase 7 (criação) abrir o galinheiro |

## Assumido (o usuário pode mudar)
- **assumido:** o computador já vem de graça e não sai do lugar.
- **assumido:** ficar guardado não cura; o hospital cura também os guardados.
- **assumido:** com a equipe cheia, "Trocar" pede quem da equipe fica no lugar.
- **assumido:** no centro de pesquisa, a planta ao lado da estante foi para perto da entrada.
