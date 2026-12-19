# Etapa V1 — fundação visual (capturas, logs e integridade)

Esta pasta guarda a evidência da **V1** (tokens de paleta, tema compartilhado, tipografia e auditoria de paleta).
O resultado detalhado está em `docs/ART_AUDIT.md` §15; as regras novas em `ART_GUIDELINES.md` (v1.1).

## Conteúdo

| Caminho | O que é |
|---|---|
| `captures/v1_*.png` | 14 capturas de referência (`tools/capture_art.gd`, tag `v1`), mesma sequência das `v0_*` em `docs/audit_v0/captures/` |
| `logs/audit_palette_detail.log` | auditoria de paleta completa (`tools/audit_palette.gd -- --detail`) |
| `logs/audit_palette_summary.log` | auditoria de paleta resumida (`-- --summary`) — **FAIL=0, ALERTAS=1** (`D-16`) |
| `logs/validate_v1.log` | validador da V1 (`tools/validate_v1.gd`) — 129 `[ OK ]`, 0 falhas |
| `logs/validate_stage1..7.log` | validadores das etapas 1–7 (sem alteração no código de teste) — 886 `[ OK ]`, 0 falhas |
| `logs/generate_art.log` | reexecução do gerador procedural (36 PNGs idênticos ao baseline) |
| `logs/capture_art.log` | execução das 14 capturas |
| `logs/boot_main_scene.log` | boot headless da cena principal (`--quit-after 120`), sem erros |
| `logs/integrity_v1.txt` | diff de integridade contra `docs/audit_v0/manifest_before.txt` + hashes dos entregáveis |

Arte nova (Varkhan 96×96 animado, ver a seção própria abaixo):

| Caminho | O que é |
|---|---|
| `captures/varkhan_1_entrance.png` … `captures/varkhan_5_defeat.png` | 5 capturas da animação em jogo (`tools/capture_varkhan.gd`): entrada, idle, ataque, dano e derrota |
| `logs/varkhan_generate.log` | reexecução de `tools/generate_varkhan.gd` (folha + `SpriteFrames`) |
| `logs/varkhan_capture.log` | execução de `tools/capture_varkhan.gd` (inclui o autoteste do quadro final da derrota) |
| `logs/varkhan_audit_summary.log`, `logs/varkhan_audit_detail.log` | auditoria de paleta resumida e completa depois da integração — **FAIL=0, ALERTAS=1**, 36 PNGs / 251 cores (igual à V1) |
| `logs/varkhan_regression.log` | validadores 1–7 + `validate_v1` + boot headless depois da integração — 886 e 129 `[ OK ]`, 0 falhas |
| `logs/integrity_varkhan.txt` | o que mudou desde a V1 (só `battle_scene.gd`, `battle_scene.tscn` e este README) e hashes dos entregáveis novos |

## Varkhan animado (sprite 96×96)

Conjunto definitivo do Varkhan em pixel art procedural, fora de `res://assets/`:

- `art/varkhan/varkhan_sheet.png` — folha 8×5 de quadros 96×96 (30 quadros usados).
- `art/varkhan/varkhan_frames.tres` — `SpriteFrames` com 30 `AtlasTexture` em 5 animações
  (`idle`, `attack`, `hit`, `defeat`, `entrance`).
- `tools/varkhan_art.gd` — compositor + rampas de cor (17 cores da `PAL`); `tools/generate_varkhan.gd` — gera folha e `.tres`.

Na batalha (`scenes/combat/battle_scene.tscn`), `EnemyPanel/EnemyAnim` e `PlayerPanel/PlayerAnim`
(`AnimatedSprite2D`, `scale = 0.6667`, filtro nearest) cobrem o slot do Varkhan; o PNG 32×32 do
catálogo continua no `TextureRect` (só com `modulate.a = 0`, contrato da Etapa 6). Os outros 13
monstros seguem exatamente o caminho anterior. A animação é **só visual** — regras, catálogo e
validadores não foram tocados.

- Capturas em jogo: `captures/varkhan_1_entrance.png` … `captures/varkhan_5_defeat.png`
  (`tools/capture_varkhan.gd`, batalha Varkhan × Kaedron com `action_delay = 0.6`).
- Quadro de conteúdo medido com `tools/_preview/bounds.gd`: x 7..93, y 0..90 dentro do quadro 96×96 →
  a escala 0.6667 (≈64 px) cabe no painel sem encostar nos rótulos.
- Lado adversário: mesma trilha — `tools/capture_stage6.gd` (Nerith × Varkhan; em `stage6_07_battle_defeat.png` o painel
  superior mostra o Varkhan animado) e a conferência headless `tools/_preview/check_enemy_defeat.gd`
  (entrada → ataque → `defeat` parada no quadro 5/5).
- Resultado: `validate_stage1..7` = 886 `[ OK ]`, `validate_v1` = 129 `[ OK ]`, auditoria
  `FAIL=0 | ALERTAS=1` — tudo igual à V1 (ver `logs/varkhan_regression.log` e `logs/varkhan_audit_summary.log`).

## Comparação antes/depois (V0 → V1)

- 36 PNGs de `assets/**`: SHA256 **idêntico** ao `manifest_before.txt` (0 diferentes).
- Capturas: **12/14 byte a byte iguais** às `v0_*`; `v1_06` difere em ~93 px com delta ≤ 1/255 (fase do Tween de colheita)
  e `v1_14` difere só na linha de legenda (texto neutro). `v1_06` e `v1_10` dependem da fase de animação (Tween de fade e
  idle do personagem) e podem variar alguns pixels entre execuções — o conjunto entregue foi escolhido com fase igual à V0.
  Detalhes em `docs/ART_AUDIT.md` §15.6.

## Reproduzir

```powershell
$godot = "C:\Users\Tallys\Documents\Godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tools/audit_palette.gd -- --summary
& $godot --headless --path . --script res://tools/audit_palette.gd -- --detail
& $godot --headless --path . --script res://tools/validate_v1.gd
foreach ($s in 1..7) { & $godot --headless --path . --script "res://tools/validate_stage$s.gd" }
& $godot --headless --path . --script res://tools/generate_pixel_art.gd
& $godot --path . --script res://tools/capture_art.gd -- --tag=v1 --out=res://docs/art_v1/captures
```

Varkhan 96×96 animado:

```powershell
& $godot --headless --path . --script res://tools/generate_varkhan.gd          # folha + SpriteFrames
& $godot --path . --script res://tools/capture_varkhan.gd                     # 5 capturas (precisa de janela, sem --headless)
```

Notas:

- `generate_pixel_art.gd` reescreve os 36 PNGs (determinístico) e `tools/_preview/*`; comparar SHA256 antes/depois.
- O Godot gerou `*.uid` para os 6 scripts novos e `*.png.import` para as capturas `v1_*` ao rodar os scripts; são artefatos
  de import (sem lógica) e aparecem listados como novos em `logs/integrity_v1.txt`.
- O mesmo vale para o Varkhan: `tools/generate_varkhan.gd.uid`, `tools/varkhan_art.gd.uid`,
  `tools/capture_varkhan.gd.uid`, `art/varkhan/varkhan_sheet.png.import` e os `captures/varkhan_*.png.import`
  (gerados por `--import`); estão em `logs/integrity_varkhan.txt`.
- `capture_varkhan.gd` precisa de janela (`--path .` sem `--headless`) porque lê o viewport; `tools/_preview/` é rascunho
  (fora do controle de versão) e guarda `bounds.gd`, `crop.gd` e a tira ampliada `varkhan_states_zoom.png`.
