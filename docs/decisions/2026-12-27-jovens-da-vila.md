# Jovens da vila, etapa 1: no jogo — decisões

Elenco, histórias e as 5 etapas: `design/personagens/jovens-da-vila.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Dados de cada pessoa | Resource `VillagerData`, um `.tres` por pessoa em `assets/data/villagers/` | falas e posições editáveis no Inspector, sem mexer em código | a etapa 2 trouxer cenas com escolhas |
| Entrada nas regiões | `YouthYard.refresh()` cria pessoas e lugares ao entrar, como `VillageYard` | não regrava as cenas da cidade e dos interiores. Rejeitado: `tools/generate_town.gd`, que reescreveria as cenas | as cenas forem refeitas no estilo novo |
| Rotina | as mesmas tabelas `HOMES` e `DAYS` de `NpcSchedule` | o `TownLife` já cuida de andar, sentar e sumir pela porta | — |
| Casa fora da cidade | `town_door()` e `exit_spawn()`: Martim chega pela estrada da praia, Caíque pela da fazenda | a floresta não tem saída direta para a cidade | houver estrada floresta-cidade |
| Falas | apresentação uma vez; depois uma conversa por dia, em rodízio; outra lista na mesa da taverna | dá vida sem adiantar as histórias pesadas | a amizade existir (etapa 2) |
| Quem já se conhece | `GameState.has_met()` / `meet()`, salvo em `conhecidos` | a etapa 2 parte daqui; jogo salvo antigo abre com ninguém conhecido | a amizade guardar pontos |

## Combinado provisório
- Jheny e Valentim ficavam hospedados na taverna até o ateliê existir. Desde a etapa 3 moram nele
  (`2026-12-27-atelie-e-historias.md`).
- Alana não vai à taverna à noite: o barulho não combina com ela.

## Arte
- Folhas: `FOLHAS=1 node art_src/characters/novo/jovens_vistas.mjs <pasta> [nome...]`.
- Retratos: `node art_src/portraits/novo/jovens.mjs <pasta> [nome...]`.

Teste: `tools/validate_stage75.gd`. Fotos: `production/qa/evidence/2026-12-27-jovens-*.png`
(`tools/capture_youth.gd`).
