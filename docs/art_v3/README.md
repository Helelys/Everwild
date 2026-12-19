# Arte V3 — piloto do Varkhan

Piloto do novo estilo de criaturas, **ainda não integrado ao jogo**. Nenhum arquivo
de `scripts/`, `scenes/`, `assets/` ou `art/` foi alterado; o jogo segue com o Varkhan V2.

## Arquivos

| Caminho | O que é |
|---|---|
| `tools/varkhan_v3_art.gd` | compositor do Varkhan V3 (64×64 nativo, 5 animações, 30 quadros; reaproveita as poses do V2) |
| `tools/preview_varkhan_v3.gd` | gera as prévias abaixo (`--headless`) |
| `tools/capture_varkhan_v3.gd` | captura a batalha real com o V3 injetado em memória (rodar **sem** `--headless`) |
| `varkhan_v3_sheet.png` | folha 512×320 (8 × 5 quadros de 64×64) |
| `varkhan_v3_compare.png` | protagonista · Varkhan V2 como aparece na batalha · Varkhan V3 (4×) |
| `varkhan_v3_idle_8x.png`, `varkhan_v3_states.png`, `varkhan_v3_sheet_3x.png` | inspeção ampliada |
| `battle_v2_idle.png`, `battle_v3_*.png`, `battle_v3_panel_2x.png` | tela de batalha real (640×360), V2 × V3 |

## Regras do estilo (base para as outras 13 criaturas)

Referência de *princípios* (não de personagens): pixel art aconchegante de jogo de
fazenda + leitura imediata de criatura colecionável.

1. **Desenhar no tamanho em que aparece.** A batalha mostra as V2 (96×96) em escala
   0,6667 com nearest, o que descarta 1 de cada 3 linhas de pixel (contraria PX-09).
   V3 = 64×64 com escala 1,0, ocupando o mesmo espaço no painel.
2. **Silhueta de 3 massas**: cabeça grande (~45% da altura), corpo compacto e um
   traço do elemento bem visível (aqui: a chama da testa e a cauda com a chama na ponta).
3. **3 tons por material** (escuro, base, claro) e luz de cima-esquerda (PX-05); o tom
   *deep* serve só como linha de separação entre partes do mesmo material (PX-06).
4. **Idioma do protagonista**: contorno externo `INK_DARK`; olho escuro com brilho no
   alto-esquerda; bochecha `FLOWER_PINK`; creme sombreado com `C_SKIN`/`C_SKIN_SHADE`;
   marrom com `C_HAIR`/`C_HAIR_DARK` (patas, pontas das orelhas).
5. **Contraste entre materiais**: o pelo laranja, a barriga creme, as extremidades marrons e
   a chama amarela nunca usam a mesma rampa; elemento (chama) sem contorno preto (usa o *deep*).
6. **Nenhuma cor nova** (PAL-01): só `VarkhanArt.PAL` (já auditada na V2) e tokens de
   `scripts/art/palette.gd`.

## Para integrar (só depois da aprovação)

- gravar a folha em `art/varkhan/` e gerar `varkhan_frames.tres` com quadros de 64×64;
- em `scripts/combat/battle_scene.gd`, dar ao Varkhan `scale: 1.0` no `ANIM_LAYOUT`;
- rodar os validadores 1–7 + `validate_v1` + `audit_palette` e refazer as capturas.

Estado do piloto: `validate_v1` deu 129 OK e 0 falhas; `audit_palette` deu FAIL=0 e
ALERTAS=1 (mesmo resultado de antes).
