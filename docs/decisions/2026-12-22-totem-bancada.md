# Totem de plantação refeito — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Como se consegue | Receita da bancada de trabalho: 20 madeira + 15 pedra + 5 cobre | Escolha do usuário; o cobre faz o totem vir depois da primeira ida à caverna | a economia de materiais for balanceada |
| Mesa da cabana | Passa a dar só as 9 sementes (o totem saiu dela) | O totem agora é feito, não ganho | — |
| Tamanho do campo | 5x5: totem no meio e 24 lotes (`FarmTotem.RADIUS = 2`) | Escolha do usuário; era 3x3 com 8 lotes | se 5x5 deixar a fazenda pequena demais |
| Colocar pela barra | Com o totem escolhido na barra, o botão direito (ou F) mostra a área 5x5 no mouse; o segundo finca | Escolha do usuário ("direito mostra e finca") | — |
| Cancelar | Esc, ou trocar de espaço na barra | O botão direito agora finca, então deixou de cancelar | — |
| "Usar" na mochila | Continua, com a mesma mira (botão direito finca) | Não tira um caminho que já existia | — |
| Fincar à frente (`place_totem`) | O meio do campo vai 3 células à frente do jogador | Com 5x5, a 2 células a área cairia em cima dele | — |
| Rubi | Igual a antes (planta, rega e colhe conforme o elemento) | Escolha do usuário | — |

## Em aberto / adiado
- A opção temporária `test_start_items` (totem ao escolher o inicial) continua em `scenes/main.tscn`.
- Totens fincados num jogo salvo antes desta mudança passam a ter o campo 5x5 ao carregar (o campo é refeito pelo totem).
