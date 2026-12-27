# Luz do horário nas batalhas (2026-12-27)

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Quem calcula | `BattleLight.at()`, chamado por `main.gd` quando a luta começa | Classe sem estado de cena, fácil de testar | A hora passar a correr durante a luta |
| Como pinta | Shader `battle_light.gdshader` no cenário e `modulate` nos Lumons | Painéis e golpes ficam claros. Rejeitado: `CanvasModulate`, que escureceria a tela toda, e `PointLight2D`, que exigiria um nó de luz por cenário | Golpes precisarem iluminar o chão |
| Intensidade | Cores próprias da batalha em `day_cycle.tres` (`battle_night`, `battle_lava_night`) | A noite do mundo é escura demais para lutar | Ajuste de gosto: só mudar o `.tres` |
| Lugares | Ao ar livre: floresta, fazenda, montanha, praia e vulcão | Caverna, gruta e casas não veem o céu | - |

Só visual: níveis, encontros e regras da noite não mudaram.
