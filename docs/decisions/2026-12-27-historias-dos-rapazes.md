# Jovens da vila, etapa 4: Martim, Caíque, Davi e Ravi — decisões

Elenco e regras: `design/personagens/jovens-da-vila.md`. Etapa anterior: `2026-12-27-atelie-e-historias.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Formato | as mesmas listas de passos em `assets/data/villagers/*.tres` | nenhum sistema novo. Rejeitado: script por personagem, que espalharia texto no código | — |
| Barco do Martim | objeto de cena com o campo `drop` em vez da viagem à gruta | a viagem usa funções que um `.tres` não guarda | houver outra cena navegando |
| Haxe fugitiva | passo `lumon` aceita `anim` e usa a folha de andar | a folha de batalha ficava maior que as pessoas | — |
| Madrugada do Ravi | campo `alone` no passo `region`: a rua fica sem moradores | o relógio do jogo não muda durante a cena, e havia gente passeando | — |
| Confissão do Caíque | os dois se afastam do poço | o Martim fica no poço no mesmo horário, e ninguém pode ouvir | — |
| Violão do Ravi | fica pendurado na taverna depois da última cena (`YouthYard.hang_guitar`) | o final muda o lugar de verdade; vem de `scenes_lived`, sem dado novo no jogo salvo | — |

## Cuidados que as cenas seguem
- Martim: a morte do Téo só é contada em conversa. Pai e filho dividem a culpa e a soltam juntos.
- Caíque: a dislexia tem nome e método (régua, pular, tapar metade), e a piada dele nunca é sobre os outros.
- Davi: dizer "não" e descansar são a vitória; o choro vem com a mãe, não por causa do jogador.
- Ravi: o jogador espera, mas não segura; ele fica por escolha dele.
- Nenhuma escolha fecha uma história.

## Limites conhecidos
- Objetos citados no texto (rede, carta, caderno, mochila, pão) não aparecem no desenho.
- A mochila e o violão continuam nas costas do Ravi no sprite, mesmo com o violão na parede.

Arte: `node art_src/characters/novo/violao.mjs <pasta>`. Teste: `tools/validate_stage79.gd` (as 20 cenas).
Fotos: `production/qa/evidence/2026-12-27-historia-*.png`.
