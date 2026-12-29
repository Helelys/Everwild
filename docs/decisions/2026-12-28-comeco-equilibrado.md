# Começo do jogo equilibrado

Com o inicial de Fogo o começo era fácil demais; com o de Água, quase impossível. A causa era a floresta: 79% dos encontros
de dia eram de Grama. Em Pokémon FireRed e Black, a primeira rota só tem Normais fracos e o jogo dá cedo um parceiro que
cobre a fraqueza do inicial.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Entrada da floresta | Capim até a coluna 45: só Ravok e Morvane, níveis 2 e 3, de dia e de noite | Nenhum inicial começa com vantagem de elemento | a entrada ficar monótona |
| Fundo da floresta | Como era (Grama e Normal; 2-4 de dia, 4-6 de noite) | Rejeitado pôr Fogo e Água: desfaz a regra de 2026-12-22 | — |
| Como é feito | `RegionData.edge_encounters` + `GrassEncounter.edge_until_x`; nível em `region_levels["forest_edge"]` | Rejeitado criar outra região: exigiria outra cena e outra passagem | outra área precisar de mais de duas partes |
| Kaedron | Ataque 7 → 10, defesa 11 → 8 (a soma continua 35) | Os outros iniciais têm 10 no ataque principal | — |
| Segundo Lumon | A Iara chama depois de 3 vitórias na floresta (**assumido** o número); nível 5 | Dá tempo de aprender a lutar antes | — |
| Quem recebe o quê | Varkhan → Sylvanin; Nerith → Caldrak; Sylvarn → Tidepuff; Kaedron escolhe entre os três | Vence o elemento que vence o inicial; entre os candidatos simulados, sem deixar um só ganhar tudo (o Zarveth deixava) | — |
| Aviso | Enquanto ela espera, a missão na tela e o mapa apontam para ela; depois voltam à história | Um aviso que some seria perdido | — |
| Jogos salvos | Também recebem, contando 3 vitórias a partir de agora | Simples, e nível 5 não desequilibra | — |

Números em `assets/data/progression.tres` (`gift_*`); regras em `scripts/quest/second_lumon.gd`; teste na etapa 89.

## Medição

Lutas seguidas sem curar, com a vida cheia no começo (nível 5; o inicial no 6 quando já tem o presente; sem contar os
níveis ganhos no caminho):

| Inicial | Entrada | Fundo, sozinho | Fundo, com o presente |
|---|---|---|---|
| Varkhan | 5,8 | 10,6 | 22,6 |
| Nerith | 3,6 | 0,6 | 8,5 |
| Sylvarn | 3,4 | 4,4 | 11,9 |
| Kaedron | 3,4 | 4,5 | 13,0 (com o Caldrak) |

## Em aberto / adiado

- De noite o fundo continua difícil para todos no nível 5 (39% a 66% de vitórias sozinho, antes da mudança).
- O Varkhan ainda é o melhor na floresta; em troca, sofre na praia.
