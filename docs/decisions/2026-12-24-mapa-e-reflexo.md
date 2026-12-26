# Mapa do vale e reflexo na poça — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Formato do mapa | Tela na tecla M, com o vale inteiro e cada região de perto | Mostra caminhos, objetivo e nomes; não ocupa a tela enquanto se joga | pedirem um minimapa fixo na HUD |
| Desenho | Fotos das próprias cenas, reduzidas (`tools/generate_world_map.gd` → `art/map/`) | Bate com o que se vê ao andar. Rejeitado: ilustração à mão (envelhece a cada mudança) e `SubViewport` ao vivo (carregaria todas as regiões) | o cenário de uma região mudar: rodar a ferramenta de novo |
| Dados | `WorldMap` (estático, como `RegionCatalog`); a tela é só `MapPanel` | Os testes conferem os lugares com as cenas. Rejeitado: ler as saídas das cenas ao abrir (nem todas estão carregadas) | surgir uma região nova |
| Objetivo | Alfinete "!" calculado da etapa da missão | Mesmo estado da placa da HUD | houver mais de uma missão ativa |
| Lugares não alcançados | Topo da Montanha e Gruta das Marés aparecem como "???" | Guarda a surpresa sem esconder que existe algo | — |
| Gente no mapa | Só na região em que o jogador está | As outras regiões não têm moradores andando | — |

## Reflexo

- **Causa:** o reflexo copiava o quadro do jogador, mas não o material que troca
  as cores escolhidas na criação do personagem; aparecia a roupa original.
- **Correção:** `Puddle` copia as trocas de cor para `reflection.gdshader`, que também
  ondula as linhas (1 px) e apaga o reflexo com a distância dos pés.

## Fora desta etapa

- As fotos são da fazenda como ela começa: lotes, enfeites e construções do
  jogador não aparecem no desenho. Galinheiro, celeiro e estufa entram como marcadores com nome.

Testes: `tools/validate_stage52.gd` e `validate_stage31.gd`. Telas: `production/qa/evidence/2026-12-24-mapa-*.png` e `2026-12-24-reflexo.png`.
