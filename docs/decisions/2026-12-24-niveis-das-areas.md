# Niveis das areas — decisions

Pedido (2026-12-24): o inicial no nivel 1 perdia para um Ravok nivel 4 na floresta.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Lumon inicial | Nivel 5 (`starter_level`) | Escolha do usuario | — |
| Floresta | 2-4 de dia, 4-6 de noite | Usuario: no maximo 6. **Assumido** o minimo e a divisao dia/noite | — |
| Praia | 6-10 (antes, igual a' floresta) | Escolha do usuario | — |
| Caverna | 11-20: Rokthar 11-15, Draknid 17-20, Veydrak 11-20 (`cave_config.gd`) | Escolha do usuario | — |
| Vulcao | 20-30 (antes 38-46) | Escolha do usuario | — |
| Areas futuras | 30+ | Escolha do usuario; nivel maximo continua 50 | area nova |
| Guardioes | Verdaryn 8, Thalassor 12, Rokthar 22, Draeven 30 (eram 12/20/32/46) | **Assumido**: sem isto seria preciso repetir lutas fracas ate' o 46 | — |
| Rubi despertado | Nivel 5 (era 1); com a pesquisa da Iara, 10 | **Assumido**: um Lumon nivel 1 nao teria onde lutar | — |
| Nerith | Ataque especial 8 -> 10 e ataque fisico 4 -> 2 (a soma dos cinco atributos segue 35) | Pedido do usuario; com 8 vencia 80/60/20/0%. Rejeitado: tirar da defesa especial ou da velocidade, que piorava contra nivel 5-6 | — |
| Jogos salvos | Lumons abaixo do nivel 5 sobem ao 5 ao carregar | Vale para o jogo em andamento | — |

Faixas em `assets/data/progression.tres` (`region_levels`); caverna em `cave_config.gd`.

## Simulacao: inicial nivel 5 na floresta (sozinho, vida cheia, golpe mais forte)

| Inicial | contra Nv 2 | Nv 3 | Nv 4 | Nv 6 |
|---|---|---|---|---|
| Varkhan | 100% | 80% | 60% | 40% |
| Nerith (ataque especial 10; era 8) | 100% | 100% | 100% | 40% |
| Sylvarn | 100% | 100% | 80% | 60% |
| Kaedron | 100% | 100% | 100% | 100% |

## Simulacao dos Guardioes (40 lutas): 3 Lumons no nivel do chefe
Verdaryn 70%, Thalassor 82%, Rokthar 65%, Draeven 75%. Com 1 Lumon so': 0 a 25%.

## Open / deferred
- Varkhan perde quase todas as lutas da praia (Fogo contra Agua): e' preciso levar outro Lumon.
