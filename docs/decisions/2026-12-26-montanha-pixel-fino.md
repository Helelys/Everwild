# Montanha em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Chão e trilha | `farm_ground.mjs` com o lugar `mountain` (pintura do tamanho do mapa, escala 0,5) | Mesma grama e terra das outras regiões; trilha no mesmo lugar. Rejeitado: um script só da montanha, que duplicaria o pintor | a montanha ganhar neve ou outro tipo de solo |
| Subida | Cada patamar é um pouco mais frio e acinzentado que o de baixo; a troca de cor fica escondida nos paredões | Dá a sensação de altura sem mudar o mapa | houver mais patamares |
| Paredões | `farm_cliffs.mjs` com o lugar `mountain`; a camada antiga `Cliffs` fica invisível e só com a colisão | Nenhuma parede mudou de lugar | o traçado mudar |
| Boca da caverna | Desenhada junto do paredão: arco de pedra, escoras de madeira, lampião e trilhos | A entrada (`CaveEntrance`) e a colisão continuam iguais | a caverna for refeita |
| Escadas | Um desenho novo (`mountain_stairs.mjs`), usado nas três | Mesmo tamanho da antiga | — |
| Clareiras soltas de terra | Fechadas com grama | Eram manchas sem função, como na vila | — |

## Verificação

- `tools/validate_stage59.gd`; fotos de `tools/capture_mountain_fine.gd` em
  `production/qa/evidence/2026-12-26-montanha-*.png`.
- Sem limite de quadros, na máquina de desenvolvimento: montanha 774 FPS, vila 912, praia 860,
  fazenda 735, floresta 358.

## Em aberto

- O lampião da boca da caverna é só desenho: não ilumina à noite.
