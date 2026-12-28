# Dano dos Lumons como no Pokémon Black & White

Substitui os números de `2026-12-27-dano-de-vantagem.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Conta | `(2 × nível / 5 + 2) × poder × ataque / defesa / 50 + 2` | Pedido do usuário. Antes era ataque **menos** defesa: contra um Lumon de Pedra (defesa alta) sobrava 1, e a vantagem multiplicava quase nada (Sylvarn × Rokthar, nível 5: 3 de 33; agora 18) | — |
| Golpe do próprio elemento | × 1,5 | Igual ao original | — |
| Vantagem / desvantagem | × 2 / × 0,5 | Igual ao original (era 2,5) | — |
| Sorteio | 85% a 100% do dano | Igual ao original | — |
| Crítico | 1 em 16, × 2, com aviso "Golpe crítico!" | Igual ao original. Aqui ele não ignora defesa aumentada | — |
| Poder dos golpes | 30 + poder do catálogo ÷ 4 (120 → 60, 200 → 80, 240 → 90) | Mesma escala do original sem reescrever a lista; com ÷ 2, as lutas do nível 30 em diante acabavam em um golpe | — |
| Níveis a mais com vantagem | +10% por nível, até +50% (era +25% e +125%) | O Varkhan nível 5 continua vencendo qualquer Grama nível 2 em um golpe, mesmo no pior sorteio | — |
| Guardiões | Mais vida; os dois últimos com ataque menor e defesa maior | Com o dano novo cairiam em 4 turnos. Agora, no nível deles, as equipes de teste vencem de 67% a 93% das lutas, em 6 a 7 turnos | alguém achar fácil ou difícil demais |

Mesmo nível, em média: com vantagem 1 a 2 golpes vencem; sem ela, 3 no começo e 2 no fim.

Números em `assets/data/progression.tres`; conta em `BattleManager.move_damage`; testes na etapa 14.
