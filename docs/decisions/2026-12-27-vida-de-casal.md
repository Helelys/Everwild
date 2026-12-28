# Jovens da vila, etapa 5: vida de casal — decisões

Elenco e regras: `design/personagens/jovens-da-vila.md`. Etapa anterior: `2026-12-27-historias-dos-rapazes.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Onde ficam as regras | classe estática `Couple` + dados em `VillagerData` (`dates`, `visits`) + números em `FriendshipConfig` | mesmo padrão da amizade. Rejeitado: um nó por personagem, que repetiria a lógica oito vezes | — |
| Convite | botão "Vamos sair juntos?" na conversa; a cena começa na hora | rejeitado: marcar dia e hora, porque faltar viraria punição, e o combinado é não ter punição | os encontros pedirem preparo |
| Frequência | um encontro por semana com cada par, das 8:00 às 21:30 | o mesmo ritmo dos presentes; vários namoros não competem entre si | a semana parecer cheia demais |
| Dois encontros por pessoa | um de dia, um a partir das 17:00; escolhe o menos repetido | dá variedade sem sorteio | houver mais encontros escritos |
| Efeito | passam 2 horas e voltam 40 de energia, mesmo pulando a cena | custa tempo do dia e devolve fôlego | — |
| Cenas ao ar livre à noite | passo `pass` com `to`: 1200 | convite às 17:00 mostraria estrelas com sol | — |
| Visitas | a cada 3 dias um par espera ao lado da cabana, das 6:00 às 9:00, com um presente | revezamento previsível, que o painel K consegue avisar. Rejeitado: sorteio | — |
| Mochila cheia | o presente espera até o fim da visita | nada se perde por descuido | — |
| Jogo salvo | chaves novas em `friend_record()`: `encontro`, `encontros`, `visita`, `visitas` | jogos salvos antigos continuam valendo | — |

## Cuidados
- Emily: todo toque parte dela; o jogador estende a mão e espera, ou responde com palavras.
- Alana: ficar em silêncio é sempre uma boa resposta.
- Ninguém reclama de o jogador sair com outra pessoa nem de não ter saído.

## Limites conhecidos
- Cada pessoa tem dois encontros e três visitas; depois disso, repetem em rodízio.
- Comida, livro e discos citados no texto não aparecem no desenho.

Arte: `node art_src/characters/novo/encontros.mjs <pasta>` (toalha e fogueira). O poste do lampião do cemitério, usado em
dois encontros, tinha um vão entre a haste e a lanterna; foi corrigido em `art_src/scenery/cemetery.mjs`.
Teste: `tools/validate_stage80.gd` (os 16 encontros e as visitas). Fotos: `production/qa/evidence/2026-12-27-casal-*.png`.
