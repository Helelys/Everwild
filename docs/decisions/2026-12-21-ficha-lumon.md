# Ficha tecnica do Lumon e ataques — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| "Habilidades" | Sao os proprios ataques | Resposta do usuario | surgir um sistema de passivas |
| Ataques por Lumon | 8 (niveis 1, 1, 3, 5, 8, 10, 15, 20; trocados em 2026-12-23, ver nivel-50-e-desmaio), 4 na batalha | Recomendado e aceito | balanceamento |
| Escolha dos 4 | Ordem da ficha: os 4 de cima vao para a batalha | Pedido do usuario (mudar a ordem) | — |
| Inicial no maximo | Temporario, opcao `starter_max_level` em assets/data/progression.tres | Recomendado e aceito | desligar para o jogo normal |
| Grafico | Hexagono (radar) dos 6 atributos | Recomendado e aceito | — |

## Open / deferred
- Nada e' esquecido — **assumido**: ao aprender com a batalha cheia, o novo entra no lugar do mais fraco (mesma regra de antes) e o que saiu vai para a reserva; se for mais fraco, ele vai direto para a reserva.
- Ataques novos — **assumido** 3 por Lumon (niveis 3, 8 e 20), quase todos do catalogo existente; um golpe novo: Impacto Total (Normal, fisico 200).
- Forma do hexagono — **assumido** relativa ao maior valor base de cada atributo entre todos os Lumons; os numeros mostram o valor no nivel atual.
- Ficha so' do parceiro — **assumido**: as almas capturadas seguem com a ficha curta (elas nao tem nivel nem ataques proprios).
- Lumons selvagens de nivel alto — com mais golpes, os de status (Fumaca, Nevoa...) saem da batalha deles por volta do nivel 10 (regra do mais fraco sai).
- A ordem dos ataques, como o resto do progresso, fica so' na memoria.
