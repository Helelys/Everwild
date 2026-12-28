# Pixel fino e retratos: decisões

> Tamanho, quadros e cores dos personagens: substituidos em 2026-12-27 por
> `2026-12-27-personagens-76px.md`. Os retratos pintados foram trocados em `2026-12-27-retratos-pixel-art.md`. O cenario continua valendo.

O usuário decidiu refazer toda a parte gráfica em pixel fino, aos poucos, começando pelo Anselmo.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Tamanho do pixel | 2 pixels de arte por pixel do mundo (escala 0,5) | Guarda o detalhe do desenho aprovado e cai em pixel inteiro em 1280x720 e 1920x1080 | A câmera deixar de usar zoom 2 |
| Altura dos adultos | Cerca de 57 pixels finos (28 do mundo) | Cabe nas portas atuais | As casas forem refeitas |
| Como o jogo sabe que a folha é fina | Metadado `fine_offset` no `SpriteFrames`, lido por `FineSprite.dress` | Folhas antigas e novas convivem durante a troca. Rejeitado: uma opção em cada cena, porque as cutscenes também criam personagens pela folha | Toda a arte estiver refeita |
| Quadro e folha | 52x68, 8 colunas x 5 linhas (parado 2, andando 6, sentado, trabalho) | Mesmo formato para todos os moradores | Alguém precisar de um gesto maior |
| Trabalho do morador | `work_animation` e `work_prop` no `Npc` | O Anselmo pesca e recolhe a vara para conversar; serve para o ferreiro, o taverneiro e outros | |
| Retrato | Pintura digital de 480x576 mostrada em 120x144, busto sobre pergaminho, com suavização | O usuário testou e recusou o retrato em pixel art com cenário e pediu este estilo | Houver expressões diferentes por fala |
| Como pintar | Pincel próprio por código (`paint.mjs`: mechas, manchas macias, acabamento) | Todos os retratos saem com o mesmo traço, luz e fundo | O usuário preferir arte feita por um ilustrador |
| Quem tem retrato | Tabela `Portraits.BY_SPEAKER`, pelo nome de quem fala | Conversas e cutscenes passam pela mesma caixa e já informam o nome. Rejeitado: retrato em cada cena de morador, que não cobriria as cutscenes | Houver nomes repetidos |
| Molde dos personagens | Boneco articulado por código (`boneco.mjs`) e uma ficha por pessoa: corpo, cabelo, roupa, objeto | Todos andam, sentam e golpeiam com a mesma animação, e mudar o molde muda todos. Rejeitado: desenhar cada folha à mão, por ser lento e desigual | Um personagem pedir gesto só dele |
| Cores do protagonista | 4 tons por grupo, calculados por `PlayerLook.ramp` a partir da paleta; o desenho usa a mesma conta | A criação de personagem continua igual e nenhuma cor nova entrou na paleta. São 16 trocas, o máximo do shader | Houver um quinto grupo de cores |
| Golpes | Quadro de 112x136, 6 quadros, impacto no quadro 4 como antes | O ritmo do jogo não muda | |

## Fontes
- Personagem: `art_src/characters/anselmo.px.js` e `tools/generate_fine_characters.gd`
- Moradores: `povo.mjs`; protagonista: `protagonista.mjs`; molde: `boneco.mjs` (em `art_src/characters/`)
- Fotos no jogo: `tools/capture_people.gd`
- Retratos prontos: os 15 moradores, um `<nome>.mjs` para cada, em `art_src/portraits/painted/`
- `rosto.mjs`, na mesma pasta: olhos, nariz, orelhas, rugas e óculos comuns; `busto.mjs`: tronco, roupas, barba, trança e chapéu

## Em aberto
- Cenário, objetos e Lumons.
- As folhas antigas de 16x24 (moradores e protagonista) continuam no projeto, sem uso no jogo.
- Retrato do protagonista (muda com o criador de personagem) e da Voz da árvore, que fica sem rosto de propósito.
- Expressões no retrato (bravo, contente).
