# Pausa com telas, XP da equipe, encontros e entrada da batalha

Pedido depois de 5 dias de jogo (2026-12-24).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Parar o mundo com telas abertas | `get_tree().paused`, ligado num lugar só (`main.gd`, `_refresh_world_pause`); cena principal e interface `ALWAYS`, regiões `PAUSABLE` | jogador, moradores, animais e itens no chão param juntos, sem cada tela precisar lembrar de travar o jogador | houver modo em que o mundo deva andar com uma tela aberta |
| Alternativa rejeitada | travar só o controle do jogador em cada tela | são mais de 20 telas; esquecer uma traz o problema de volta, e o resto do mundo continuaria andando | — |
| Cutscenes | não pausam | conversam com os figurantes andando | — |
| XP | a equipe toda ganha a XP cheia, lutando ou não, desmaiada ou não; nada é dividido | pedido do usuário: nivelar a equipe junto | as áreas ficarem fáceis demais |
| Desmaiado que sobe de nível | continua com 0 de vida | subir de nível não deve reviver | — |
| Encontros no capim | 26% a cada 0,4 s andando (era 18%); parar ou sair do capim não zera mais o passo | tempo médio cai de 2,2 s para 1,5 s andando; manchas pequenas passam a contar | os encontros cansarem (`encounter_chance`) |
| Entrada da batalha | camada `BattleIntro` por cima da batalha já criada | as regras não mudam e os testes seguem síncronos; alternativa rejeitada: atrasar a criação da batalha até a transição acabar | — |
| Efeitos dos golpes | `BattleFx`, partículas desenhadas em `_draw` com cores da paleta | mesmo padrão do `ToolFx`, sem PNG novo; alternativa rejeitada: `GPUParticles2D` por elemento | houver arte própria por golpe |
| Pausa entre turnos | 0,7 s (era 0,45 s) | dá tempo de ver o golpe antes da resposta | o ritmo parecer lento |

Entrada: 1,5 s (2,4 s nos chefes, com o nome numa faixa). Clique, E ou Enter pulam.

Testes: `tools/validate_stage51.gd`. Capturas: `production/qa/evidence/2026-12-24-entrada-*.png`
e `2026-12-24-golpe-*.png` (`tools/capture_battle_intro.gd`).
