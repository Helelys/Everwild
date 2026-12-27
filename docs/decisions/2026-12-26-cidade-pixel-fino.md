# Cidade da abertura em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Cenário | Continua uma imagem só (`art/city/city.png`, 800x360), do mesmo tamanho no mapa | A cidade só aparece na abertura, sem colisão. Rejeitado: tiles e prédios separados, que custam mais e não mudam nada na cena | o jogador puder visitar a cidade |
| Movimento | Letreiro do cinema (2 quadros) e vapor do bueiro (6 quadros), em `AnimatedSprite2D` | Dão vida sem script | — |
| Ônibus | Desenho novo com o mesmo tamanho; o passo `prop` da cena aceita `fine` | Os pontos da cena não mudam | houver outro objeto de cena |

`tools/generate_city.gd` gera a arte **antiga** em `assets/world/city/`, que o jogo não usa mais.
A arte nova sai de `art_src/scenery/city.mjs`.

## Verificação

- `tools/validate_stage64.gd`; fotos de `tools/capture_city_fine.gd` em
  `production/qa/evidence/2026-12-26-cidade-1.png`.

## Em aberto

- Ícones da mochila e Lumons ainda usam a arte antiga.
