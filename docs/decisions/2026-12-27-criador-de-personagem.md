# Tela de criar personagem refeita — 2026-12-27

Pedido: "Agora refaça a tela de criar personagem, quero algo similar a isso", com a
imagem de uma tela de "Nueva partida" de outro jogo. A imagem serviu só de referência
de composição: toda a arte é nossa, gerada por código.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Composição | Dois painéis sobre uma paisagem: quem é (esquerda), cores e prévia (direita) | É o que a referência tem de mais marcante | — |
| Fundo | Sítio de dia, próprio desta tela (`creator_backdrop.gd`) | O menu principal continua noturno | O menu mudar de estilo |
| Cores | Amostras clicáveis no lugar de "< valor >"; o nome da cor fica embaixo | Mostra todas as opções; o nome ajuda quem confunde cores | Um grupo passar de 8 cores |
| Roupa e penteado | Continuam com setas | São 2 e 4 opções, com nome próprio | Entrarem muitas opções |
| Fora | Mapa, tamanho do mundo, mascote, sexo e cor dos olhos | O jogo não tem esses sistemas; o pronome já ajusta as falas | O sistema existir |
| Peças | `sunny_*` em `FineBox` | Rejeitado: trocar as peças gerais, que mudaria todas as telas | O estilo claro ir para outras telas |

## Onde está

- Arte: `art_src/scenery/creator.mjs` (fundo) e `creator_ui.mjs` (peças).
- Tela: `scripts/ui/character_creator.gd`; fundo: `scripts/ui/creator_backdrop.gd`.
- Teste: `tools/validate_stage26.gd` (cliques de verdade nas amostras, no pronome e nas setas).
- Fotos: `production/qa/evidence/2026-12-27-criador-novo*.png`.
