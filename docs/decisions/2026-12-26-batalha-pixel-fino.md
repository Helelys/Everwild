# Cenários de batalha em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Como desenhar | Uma imagem pronta de 1280x720 por lugar | Permite árvores gigantes, sombras e luz sem custo no jogo. Rejeitado: continuar desenhando por código a cada quadro, que limitava o detalhe | os cenários mudarem com a estação ou a hora |
| Quais lugares | Floresta, praia, caverna, gruta e vulcão | São as regiões onde existe luta. Antes a praia usava a floresta, e a gruta e o vulcão usavam a caverna | uma região nova tiver Lumons |
| Movimento | Só a faixa de água ou lava troca de quadro (`BattleField.MOVING`) | Dá vida sem repetir a tela inteira em cada quadro | — |
| Escolha do cenário | `BattleField.style_for(região)` | A regra fica junto dos cenários, não em `main.gd` | — |
| Arte | `battle.mjs` reaproveita a arte das regiões e acrescenta peças grandes | A luta parece acontecer no lugar onde começou | a arte da região mudar: rodar `battle.mjs` de novo |

As posições das criaturas não mudaram. `PES` em `battle.mjs` repete
`ENEMY_SPOT` e `PLAYER_SPOT`: mudar os dois juntos.

## Verificação

- `tools/validate_stage63.gd`; fotos de `tools/capture_battle_fields.gd` em
  `production/qa/evidence/2026-12-26-batalha-*.png`.

## Em aberto

- À noite a luta continua com luz de dia, como antes.
- A cidade da cena de abertura, os ícones e os Lumons ainda usam a arte antiga.
