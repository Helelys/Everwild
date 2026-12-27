# Efeitos em pixel fino (2026-12-27)

Última parte da reforma gráfica: o que o código desenhava com quadradinhos lisos.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Desenho | Folhas em `art/effects/`, pintadas por `art_src/scenery/effects.mjs` | Mesmo processo do resto do cenário | - |
| Pincel | `FineFx`, chamado no `_draw` de `BattleFx`, `ToolFx` e `Fishing` | Mantém tempos, semente e sinais que os testes conferem. Rejeitado: `GPUParticles2D`, que não garante nada disso | Precisar de centenas de partículas ao mesmo tempo |
| Regras | Nenhuma mudou | É só visual | - |

`tools/audit_old_art.gd` visita todas as regiões e lista o que ainda aparece com arte antiga. Hoje sobram só os chãos-molde e a prévia ampliada do personagem. `tools/audit_old_ground.gd` confirma que os moldes não aparecem: na cabana, no galinheiro e no celeiro eles são apenas o fundo escuro liso em volta do cômodo.

## Em aberto
- À noite a luta continua com luz de dia.
- O altar tem tufos verdes também no vulcão.
