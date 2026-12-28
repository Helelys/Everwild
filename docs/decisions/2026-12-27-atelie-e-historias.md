# Jovens da vila, etapa 3: ateliê, roupas e três histórias — decisões

Elenco e regras: `design/personagens/jovens-da-vila.md`. Sistema de amizade: `2026-12-27-amizade-e-sandy.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Catálogo de roupas | Resource `OutfitConfig` em `assets/data/outfits.tres` | nome, texto e preço editáveis no Inspector | houver roupa com efeito no jogo |
| Roupas compradas | lista em `GameState`, salva em `roupas`; a vestida fica em `PlayerProfile.look` | Rejeitado: roupa como item da mochila, que ocuparia espaço e poderia ser vendida ou dada por engano | houver troca de roupa em casa |
| Desenho | cada roupa é um corpo de `PlayerLook.BODY_IDS`, com a troca de cor que já existia | sem camadas novas no sprite. Rejeitado: camada de roupa por cima, que multiplicaria o alinhamento | houver chapéus ou acessórios |
| Criar personagem | só macacão e saia (`STARTER_BODIES`) | as outras seis são o motivo de ir ao ateliê | — |
| Provador | abre depois de falar com o Valentim atrás do balcão; provar é de graça | mesma forma da loja do Lauro | — |
| Preços | suéter 600, vestido 800, colete 900, jaqueta 1000, poncho 1200, casaco 2000 | aparência pura, então o preço é meta e não custo obrigatório. Primeira estimativa | o teste mostrar moeda sobrando ou faltando |
| Começo da cena | só quando a pessoa já chegou ao lugar dela (`FriendTalk`) | a cena começava no meio da rua, longe dos figurantes | — |
| Figurantes | quem entra na cena some do lugar onde estava | a Alana aparecia duas vezes no desfile | — |

## Cuidados que as cenas seguem
- Emily: o jogador nunca recebe opção de tocar nela. Todo contato parte dela.
- Alana: o silêncio não é problema a resolver; ficar em silêncio é sempre uma resposta boa.
- Jheny: o que aconteceu só é contado em conversa, sem detalhes nem imagem.
- Nenhuma escolha fecha uma história, e ninguém é "consertado" pelo jogador.

## Limites conhecidos
- Trocar de roupa só dá no ateliê, enquanto o Valentim está no balcão.

## Arte
- Ateliê: `art_src/scenery/town_houses.mjs`, `town_rooms.mjs` e `town_furniture.mjs`.
- Roupas: `NOVAS=1 FOLHAS=1 node art_src/characters/novo/protagonista.mjs <pasta>`.
- Vestido do desfile: `FOLHAS=1 node art_src/characters/novo/jovens_vistas.mjs <pasta> jheny_desfile`.

Testes: `tools/validate_stage77.gd` (ateliê e roupas) e `validate_stage78.gd` (as 15 cenas). Fotos:
`production/qa/evidence/2026-12-27-atelie-*.png` e `2026-12-27-historia-*.png` (`tools/capture_atelier.gd`).
