# Auditoria de Arte — Etapa V0 (FarmRPG / Godot 4.8)

> **Tipo:** auditoria técnica e visual, **somente leitura**.
> **Data:** 18/12/2026 · **Escopo:** todos os 36 PNGs de `assets/`, os geradores, as cenas de UI/mundo e os scripts que aplicam cor/estilo.
> **Regra de ouro:** nenhum arquivo funcional foi criado, editado ou removido. Artefatos da V0: `tools/audit_v0_capture.gd`, `docs/audit_v0/**`, `docs/ART_AUDIT.md`, `ART_GUIDELINES.md`.
> **Documento de diretrizes:** [`ART_GUIDELINES.md`](../ART_GUIDELINES.md) (regras `PR-*`, `GR-*`, `PX-*`, `PAL-*`, `CH-*`, `MO-*`, `EN-*`, `UI-*`, `FX-*`).

---

## 1. Sumário executivo

O jogo tem uma **base de arte coerente e 100% procedural** (um único gerador de pixel art, `tools/generate_pixel_art.gd`, + um gerador de recursos, `tools/generate_resources.gd`), com paleta controlada: **112 cores únicas em 36 PNGs**, tile de 16 px, personagem 16×24, criaturas 32×32, UI em 9-patch de madeira. Os sete validadores de etapa passam e a cena principal sobe limpa.

O que falta é **acabamento e sistema**, não redesenho:

| # | Achado (defeito) | Severidade | Impacto visual |
|---|---|---|---|
| D-01 | Paleta de UI duplicada em 5 scripts (66 literais `Color(`), com deriva (`#6b6258`, `#f0d072`) | **Alta** | inconsistência entre telas e custo de manutenção |
| D-02 | Silhuetas de criatura repetidas: **Varkhan = Ravok** em forma; 8/14 corpos `round`; só 4 tipos de corpo | **Alta** | catálogo parece “recolorido”; seleção inicial sem variedade |
| D-04 | **Sem sombra de ator** e sem iluminação em lugar nenhum; sombra de copa só na floresta (572) | **Alta** | atores “flutuando” sobre o chão |
| D-05 | Chão chapado: 4 variantes de grama em mapas de 60×42 e 90×70; clareira de ~18 tiles com 4,5% de decoração | **Média-Alta** | áreas grandes e repetitivas, principalmente no panorama da floresta |
| D-09 | HUD com 20 px de altura e 9-patch de margem 8 → faixa central de 4 px; texto de 7–8 px com outline 2 | **Média** | moldura comprimida e texto “grosso” |
| D-06 | Tipografia padrão do engine em 7/8/9/10 px, sem fonte pixel; contador de item (7 px) sobre o ícone | **Média** | texto borrado/ilegível na escala final 4× |
| D-07 | Botões/cartões/barra de HP em `StyleBoxFlat` chapado (raio 2, borda 1) convivendo com painéis 9-patch de madeira | **Média** | duas linguagens visuais na mesma tela |
| D-08 | Feedback de colheita é só um Tween de fade com o **mesmo** `harvest_carrot.png` para qualquer cultura | **Média** | colheita pouco legível e incorreta para novas culturas |
| D-03 | Elemento secundário nunca é codificado na cor (Elarion água+fogo, Draeven fogo+água); Nymbryalis lavanda sem leitura de água | **Baixa-Média** | leitura de elemento depende só do chip de UI |
| D-10 | Assets de UI usados fora da dimensão projetada (painel 24×24 → altura 20; slot 20×20 → 22×22) | **Baixa** | molduras deformadas por 1–2 px |
| D-11 | Ausência total de VFX/transições (0 `AnimationPlayer`, 0 partículas, 1 único `modulate`) | **Média** | combate e colheita sem “peso” |
| D-12 | Custo/estrutura: `forest.tscn` com 10.647 linhas, 2.382 nós e 572 sprites de sombra | **Baixa** (técnica) | tempo de carregamento/edição; candidato a otimização em V6 |
| D-13 | Paleta **não tokenizada na fonte**: `generate_pixel_art.gd` tem 74 literais `Color("hex")` inline fora dos blocos `const` e de `MONSTER_ART` (48 cores distintas, ~41 fora da paleta declarada) | **Média** (governança) | artes novas nascem fora do padrão; `PAL-01` impossível de auditar só lendo tokens |
| D-14 | Arte de cultura acoplada à cenoura (`crop_stages.png` desenha cenoura; `harvest_carrot.png` como feedback e ícone) com `CropData` genérico; 1 quadro por estágio (crescimento sem animação) | **Baixa** (hoje) / **Média** ao adicionar culturas | 2ª cultura exigiria arte nova e ramificação de código |
| D-15 | 9-patch de `panel.png` (24×24, margem 8 → centro 8×8) esticado em painéis de até 608 px: o dither do centro aparece como **faixas/traços horizontais** (visível em `v0_12`, `v0_13`; suspeita de traço no chip do HUD em `v0_02`) | **Média** | “sujeira” visual em todo painel grande; agrava D-09 |
| D-16 | **Medição de paleta da V0 subestimada**: `assets_palette_total.txt` registra 112 cores únicas, mas a leitura exata dos 36 PNGs feita na V1 (`tools/audit_palette.gd`) mostra **251** (131 em ambiente/personagem/UI + 120 nas 14 criaturas). O orçamento de 128 (`PAL-01`) já estava excedido na V0 | **Alta** (orçamento) | número-base corrigido na V1; reduzir exige V2 (rampas das criaturas) e V3 (ambiente) — ver §15.8 |

**Conclusão:** o veredito é **reaproveitar a fundação e evoluir**, não refazer. V1–V6 atacam, nessa ordem: tokens e tipografia (base), criaturas, sombras/cenário, HUD/painéis, VFX e polimento/otimização.

---

## 2. Escopo, método e rastreabilidade

| Passo | Ferramenta / comando | Resultado |
|---|---|---|
| 1. Congelar o estado | `Get-FileHash` sobre 342 arquivos (fora `.godot/` e `docs/audit_v0/`) | `docs/audit_v0/manifest_before.txt` (SHA256) |
| 2. Validadores 1–7 | `godot --headless --path . --script res://tools/validate_stageN.gd` | 7× exit 0, `TODAS AS VERIFICACOES PASSARAM`; OK = 61/69/139/196/91/194/136, **FAIL = 0** (`logs/validate_stage1..7.log`) |
| 3. Boot da cena principal | `godot --headless --path . --quit-after 180` | exit 0, sem erro (`logs/boot_main_scene.log`) |
| 4. Capturas de referência | `godot --path . --script res://tools/audit_v0_capture.gd` (não-headless) | 14 PNGs em `docs/audit_v0/captures/`, log `logs/audit_capture.log` |
| 5. Coleta de dados | greps salvos em `docs/audit_v0/logs/_*.txt` | cores de UI, elementos, assets, dimensões, paleta total, câmera, contagem de nós/cenas, sombra, VFX, layout de UI |
| 6. Integridade | novo hash + `diff` contra `manifest_before.txt` | ver seção 12 |

Ruído benigno conhecido dos logs: mensagens de validação negativa (`Inventario: item invalido` na etapa 3, `RegionManager: regiao 'nao_existe'` na etapa 4) — são testes de caminho de erro, não falhas.

Observação de ambiente: o projeto **não é um repositório git** (não há `.git/`), por isso a integridade é provada por hash + lista de arquivos novos, não por `git status`.

---

## 3. Configuração de render, câmera e grade (medido)

| Parâmetro | Valor | Fonte |
|---|---|---|
| `viewport_width` × `viewport_height` | 640 × 360 | `project.godot` |
| `window_width_override` × `window_height_override` | 1280 × 720 | `project.godot` |
| `stretch/mode` | `viewport` | `project.godot` |
| `rendering/textures/canvas_textures/default_texture_filter` | 0 (nearest) | `project.godot` |
| `rendering/2d/snap/snap_2d_transforms_to_pixel` / `..._vertices_...` | true / true | `project.godot` |
| Renderer | `gl_compatibility` (4.8) | `project.godot` |
| Cena principal | `res://scenes/main.tscn` | `project.godot` |
| `Camera2D` | único, em `scenes/characters/player.tscn`: `zoom = Vector2(2, 2)`, `position_smoothing_enabled = true`, `position_smoothing_speed = 6.0`, sem `offset`; `AnimatedSprite2D` com `offset = (0, -12)`; `CollisionShape2D` 10×6 em `(0, -3)`; **sem nó de sombra** | `_player_camera.txt`, `scenes/characters/player.tscn` |
| Limites de câmera | `region_base.gd:43-52` (`apply_camera_limits`) | `_player_camera.txt` |
| Área visível de mundo | 320 × 180 px = 20 × 11,25 tiles | derivado |
| Escala final de texel | 4 × 4 px de tela (1280×720 / 640×360 × zoom 2) | derivado |

Consequência: a câmera em zoom 2 sobre um viewport 640×360 **já** amplia 4× no monitor; qualquer pixel art desenhada com detalhe de 1 px aparece com 4 px de lado. Isso é bom para leitura (PX-07 é fácil de cumprir) e ruim para ruído: transparência parcial, dithering e `outline_size = 2` ficam visivelmente grossos (ver D-06/D-09).

Câmera com `position_smoothing` em zoom 2 significa que o mundo anda em sub-passos de até 0,5 px de mundo = 2 px de tela. Com `snap_2d_transforms_to_pixel` ligado, os sprites são “snapados”, mas a câmera não; em movimento isso pode gerar jitter de 1 px entre o chão (TileMapLayer já em pixels inteiros) e os sprites. **Não observado nas capturas estáticas**; fica como verificação obrigatória em V6 (`GR-11`).

---

## 4. Inventário de assets (36 PNGs, 112 cores únicas em V0 → **251** medidas na V1 — D-16)

Todos gerados por `tools/generate_pixel_art.gd`; todos com `.import` de filtro nearest herdado do projeto. Coluna “Builder” = função do gerador que desenha o asset.

| # | Arquivo (`assets/…`) | Dimensões | Bytes | Builder |
|---|---|---|---|---|
| 1 | `characters/player/player_sheet.png` | 96×96 (6×4 de 16×24) | 2157 | `_build_character_sheet` (:291) |
| 2 | `environment/tileset_atlas.png` | 256×48 (16×3 de 16×16) | 4761 | `_build_tileset_atlas` |
| 3 | `environment/forest_atlas.png` | 256×48 (16×3 de 16×16) | 6969 | `_build_forest_atlas` |
| 4 | `environment/props/tree.png` | 32×48 | 767 | `_build_tree` |
| 5 | `environment/props/tree_big.png` | 40×56 | 1061 | `_build_tree_big` |
| 6 | `environment/props/pine.png` | 32×56 | 1290 | `_build_pine` |
| 7 | `environment/props/bush.png` | 16×14 | 259 | `_build_bush` |
| 8 | `environment/props/bush_forest.png` | 18×16 | 341 | `_build_bush_forest` |
| 9 | `environment/props/rock.png` | 16×14 | 242 | `_build_rock` |
| 10 | `environment/props/rock_mossy.png` | 16×14 | 334 | `_build_rock_mossy` |
| 11 | `environment/props/canopy_shadow.png` | 48×26 | 426 | `_build_canopy_shadow` |
| 12 | `farming/plot_tiles.png` | 48×16 (3 tiles de 16×16) | 781 | `_build_plot_tiles` |
| 13 | `farming/crop_stages.png` | 48×24 (3 blocos de 16×24) | 566 | `_build_crop_stages` |
| 14 | `farming/plot_cursor.png` | 16×16 | 174 | `_build_plot_cursor` |
| 15 | `farming/harvest_carrot.png` | 16×16 | 277 | `_build_harvest_carrot` |
| 16 | `objects/gate.png` | 32×32 | 479 | `_build_gates` → `_build_gate(path, mossy=false)` (:1487) |
| 17 | `objects/gate_forest.png` | 32×32 | 581 | `_build_gate(path, mossy=true)` (:1492) |
| 18 | `objects/sell_box.png` | 16×24 | 423 | `_build_sell_box` |
| 19 | `ui/panel.png` | 24×24 (9-patch, margem 8) | 232 | `_build_ui_panel` |
| 20 | `ui/slot.png` | 20×20 (9-patch, margem 5) | 149 | `_build_ui_slot` |
| 21 | `ui/coin.png` | 12×12 | 214 | `_build_ui_coin` (:1029) |
| 22 | `ui/ruby.png` | 12×12 | 219 | `_build_ui_ruby` (:1043) |
| 23–36 | `monsters/{varkhan,nerith,sylvarn,kaedron,thalassor,nymbryalis,zarveth,caldrak,verdaryn,elarion,morvane,ravok,myrthalis,draeven}.png` | 32×32 (14 arquivos, 549–694 B cada) | — | `_build_monsters` (:1557) → `_draw_monster(art)` (:1565) |

**Leitura da tabela:** não existe um “asset grande” nem folha de animação para além do personagem. O custo visual do jogo está em **dois atlas de chão** e **14 sprites de criatura paramétricos** — ou seja, quase toda a evolução de arte de V1–V6 cabe em dois arquivos-fonte (`generate_pixel_art.gd`, `generate_resources.gd`), sem tocar em arte externa.

Distribuição de bytes: 36 PNGs somam **31.140 B (30,4 KB)**; o maior é `forest_atlas.png` (6,9 KB). Não há pressão de peso; a restrição é **qualidade percebida**, não tamanho.

Estrutura do gerador (medido, `docs/audit_v0/logs/_gen_art_funcs.txt`): `generate_pixel_art.gd` tem **77 funções** — 23 builders `_build_*`, 53 helpers de desenho (`_plot`, `_rect`, `_frame`, `_ellipse`, `_add_outline`, `_hash`, `_blit_tile`, `_fringe`, `_grass_tile`, ...) e 1 `_initialize`. Criaturas são desenhadas por composição: 4 corpos (`_draw_body_round` :1730, `_draw_body_drop` :1748, `_draw_body_serpent` :1782, `_draw_body_moth` :1810) + `_draw_monster_ears` (:1618) + `_draw_monster_crest` (:1654) + `_draw_monster_tail` (:1588) + `_draw_monster_face` (:1838).

---

## 5. Inventário de criaturas (14 sprites 32×32)

Fonte: `MONSTER_ART` (`tools/generate_pixel_art.gd:160-259`) e specs de elemento em `tools/generate_resources.gd:43-219`. “Forma” = `body / ears / crest / tail / cheeks`.

| id | elemento | forma | outline | mid → light → highlight | belly | accent |
|---|---|---|---|---|---|---|
| varkhan ★ | fogo | round / pointy / flame / flame / — | `3a120c` | `e8632a`→`f79a3c`→`ffd166` | `fff3b0` | `ffd166` |
| nerith ★ | água+grama | drop / none / none / fin / — | `102a4a` | `3f93da`→`6cc0f0`→`bdeaff` | `e2f7ff` | `9be07a` |
| sylvarn ★ | grama | round / none / leaves / none / ✔ | `14300f` | `5fb254`→`86cf68`→`b8e888` | `eaf5c4` | `e8a4a4` |
| kaedron ★ | normal | round / round / none / curve / ✔ | `3a2a1c` | `d2b083`→`ecd3a8`→`fbf0d8` | `fff6e6` | `d99a86` |
| thalassor | água | serpent / none / fin / none / — | `0e2440` | `2f84b8`→`58b0d8`→`a8e0f5` | `dff5ff` | `ffd166` |
| nymbryalis | normal+água | moth / none / antennae / none / — | `241c3a` | `8f7fc0`→`b7a9e0`→`e0d8ff` | `f5f0ff` | `7cc8ff` |
| zarveth | grama | round / pointy / spines / curve / — | `1a2e10` | `7a9c38`→`9fbe55`→`c8dd7c` | `eaf0c0` | `e0b84a` |
| caldrak | fogo | round / horns / flame / flame / — | `2f0f0a` | `d64a24`→`f07a34`→`ffc45c` | `ffe9a8` | `ffd166` |
| verdaryn | grama | round / round / leaves / curve / ✔ | `122a14` | `528c48`→`74ad5e`→`a3cf84` | `d9ecc0` | `8fd0a0` |
| elarion | água+fogo | drop / none / halo / fin / — | `0f2a44` | `3a8cc4`→`62b4e4`→`b8ecff` | `eafaff` | `f5e6a0` |
| morvane | normal | round / horns / spines / curve / — | `2a1c18` | `937468`→`b89c8c`→`dcc6b6` | `efdfd2` | `c85a4a` |
| ravok | fogo | round / pointy / flame / flame / — | `3a1c10` | `d07a38`→`efa055`→`ffcf7a` | `ffebb8` | `ff8a4a` |
| myrthalis | água+grama | drop / none / flower / fin / — | `102a2a` | `3a938a`→`62b8a8`→`b0e8d8` | `e8fff4` | `f0a8c0` |
| draeven | fogo+água | serpent / horns / fin / flame / — | `2b1010` | `c84a3e`→`e8735a`→`ffae80` | `ffdcc0` | `ffd166` |

★ = selecionável na escolha inicial (`STARTER_IDS`, `monster_catalog.gd:47`); os demais são selvagens (`WILD_IDS`, linha 50).

**Estatística de forma (calculada sobre a tabela):**

| Eixo | Distribuição | Leitura |
|---|---|---|
| body | round **8** (57%), drop 3, serpent 2, moth 1 | 1 corpo domina o catálogo; `moth` é único |
| ears | none 7, horns 3, pointy 2, round 2 | metade sem orelha — o eixo não diferencia |
| crest | flame 3, fin 3, leaves 2, spines 2, antennae 1, halo 1, flower 1, none 1 | boa variedade, **se** a crista for grande o bastante para ler a 32 px |
| tail | none 5, flame 3, fin 3, curve 3 | cauda é o eixo mais “apagado” |
| cheeks | true 3, false 11 | detalhe quase sempre ausente |

**Colisões de silhueta:**
- **Varkhan ≡ Ravok** — mesma tupla completa (`round/pointy/flame/flame/—`); ambos FOGO; a única diferença é a paleta (laranja avermelhado vs. laranja amarronzado). Um é starter e o outro é selvagem: o jogador vê os dois em contextos diferentes e pode não distinguir.
- **Caldrak ≈ Varkhan** — difere só pelas orelhas (`horns` vs `pointy`), mesmo `flame/flame`.
- **Kaedron ≈ Verdaryn** — diferem só pela crista (`none` vs `leaves`); mesmas orelhas redondas, mesma cauda curva, mesmas bochechas.
- **Morvane** compartilha `horns` com Caldrak e `spines` com Zarveth — o conjunto ainda é distinto, mas o catálogo sofre de “variação por troca de um adjetivo”.

**Elemento × cor:** o elemento **primário** é sempre legível (fogo = vermelho/laranja; água = azul; grama = verde/oliva; normal = areia/madeira). O elemento **secundário** quase nunca: `nerith` tem acento verde (✔), `nymbryalis` tem acento `7cc8ff` (água ✔ no acento, corpo lavanda ✖), **`elarion` (água+fogo) não tem nada de fogo** (`f5e6a0` é creme) e **`draeven` (fogo+água) não tem nada de água**. Como o chip de elemento na UI só usa a cor do elemento primário, o segundo elemento só aparece no painel de almas (captura `v0_11_soul_panel.png`).

---

## 6. Inventário de interface

Não existe **tema** (`Theme`) em lugar nenhum: zero ocorrências de `theme = ` / `font_name` nos `.tscn`. Tudo é `theme_override_*` por nó, repetido em cada cena.

| Cena | Nó / elemento | Geometria (640×360) | Tipografia |
|---|---|---|---|
| `scenes/ui/hud.tscn` | `WalletPanel` (NinePatch `panel.png`, margem 8) | 90×20 em (6,6) | contador 8 px, outline 2 |
| | `CoinIcon` / `CoinsLabel` | ícone 12×12 em (11,10); rótulo 21..84 × 2..18 | — |
| | `SoulsPanel` (idem) | 64×20 em (100,6) | contador 8 px, outline 2 |
| | `RubyIcon` / `SoulsLabel` | 12×12 em (105,10); rótulo 21..58 × 2..18 | — |
| | `HintLabel` | 8..150 × 28..42 | **7 px**, `#f0d072`, outline 2 |
| | aviso central | 160..480 × 28..44 | 8 px, centralizado, outline 2 |
| `scenes/ui/inventory_panel.tscn` | `Frame` (NinePatch) | 192×132 centrado (−96..96, −66..66) | — |
| | título | 10..182 × 8..22 | **9 px**, outline 2 |
| | `ItemsGrid` | 14..178 × 26..100 (164×74) | — |
| | `EmptyLabel` | 10..182 × 54..70 | 8 px |
| | dica de rodapé | 10..182 × 108..122 | **7 px** |
| | slot (criado em código) | 22×22, 9-patch `slot.png` margem 5 | contador **7 px**, outline 2, em (2,7) 19×13 |
| `scenes/ui/sell_panel.tscn` | `Frame` | 300×136 centrado | título 9 px; rodapé |
| `scenes/ui/soul_panel.tscn` | `Frame` | 300×164 | 5 espaços (ruby + nome + elementos), vazio = “vazio” |
| `scenes/ui/monster_selection.tscn` | `Frame` | 600×332 centrado | título **10 px** |
| | `OptionsPanel` (HBox) | 16..584 × 28..264, separação 8, centralizado | — |
| | `MessageLabel` | 20..580 × 268..286 | 8 px, `Color(0.960784, 0.901961, 0.784314)` = `#f5e6c8` |
| | `ConfirmButton` / `ConfirmYesButton` / `ConfirmNoButton` | 100×20 em y 292..312 (x 250..350 / 199..299 / 311..411; “Sim/Não” ocultos até confirmar) | 8 px |
| `scenes/combat/battle_scene.tscn` | `LogPanel` + `ActionPanel` (NinePatch) | ActionPanel 16..624 × 274..348 (608×74) | `LogTitle` 7 px; `MessageLabel` 8 px; `TurnLabel` 8 px; `ResultLabel` 9 px |
| | `AttackButton` / `DefendButton` | 110×26 cada, em (24,25) e (146,25) do ActionPanel | — |
| | `ReturnButton` | 120×24 em (384,40) | — |
| `scenes/combat/battle_test.tscn` | `Frame` | 380×160 centrado | título 10 px; corpo 8 px; rodapé 7 px |
| `scenes/world/sell_box.tscn`, `region_exit.tscn` | rótulos no mundo | — | outline 2 |

**Tamanhos de fonte em uso:** 7, 8, 9 e 10 px — todos com a fonte padrão do Godot, nenhum múltiplo de 8. `outline_size = 2` aparece em **9 cenas / 14 nós** (`_grep_ui_text.txt`), sempre com o mesmo literal `Color(0.168627, 0.121569, 0.101961)` (= `#2b1f1a`).

**Paleta de UI (duplicada, `_ui_colors_raw.txt`, 66 literais `Color(`):**

| Token | Hex | Onde é declarado hoje |
|---|---|---|
| `TEXT_LIGHT` | `f5e6c8` | `battle_scene.gd:19`, `monster_selection.gd:18`, `sell_panel.gd:16`, `soul_inventory_panel.gd:14`, `battle_test.gd:89` (inline) |
| `TEXT_GOLD` | `ffe680` | os mesmos 4 + `battle_test.gd:90-91`, `inventory_panel.gd:111`, `.tscn` (`Color(1, 0.902, 0.502, 1)`) |
| `TEXT_DIM` | `b8aa90` | os mesmos 4 |
| `TEXT_DANGER` | `ff8a7a` | `battle_scene.gd:22` |
| `TEXT_DISABLED` | `6b6258` | inline em **5** arquivos (`battle_scene.gd:313`, `battle_test.gd:92`, `monster_selection.gd:327`, `sell_panel.gd:258`, `soul_inventory_panel.gd:221`) |
| `BUTTON_NORMAL/HOVER/PRESSED/DISABLED/BORDER` | `7a5432` / `96703f` / `5b3c22` / `4a3a2a` / `2b1f1a` | 4 arquivos × 8 constantes = 32 linhas (`battle_scene` 23-27, `monster_selection` 21-25, `sell_panel` 11-15, `soul_inventory_panel` 9-13) + `battle_test` inline 93-96 |
| `HP_BG` / `HP_BORDER` / `HP_HIGH` / `HP_MID` / `HP_LOW` | `2b1f1a` / `1c130f` / `6fbf4a` / `e0b84a` / `d9534f` | só `battle_scene.gd:28-32` |
| `CARD_BG/HOVER/SELECTED`, `CARD_BORDER/SELECTED` | `4a3728` / `5c4429` / `6b4f33` / `2b1f1a` / `ffe680` | só `monster_selection.gd:26-30` |
| `ELEM_FIRE/GRASS/WATER/NORMAL` | `ff9a6b` / `9be07a` / `7cc8ff` / `d9cbb0` | `battle_scene.gd:35-38` **e** `monster_selection.gd:32-35` |
| (deriva) dica do HUD | `f0d072` | `hud.tscn` — igual a `C_STRAW_LIGHT`, não é token de texto |

Contagem: `BUTTON_*` + `TEXT_LIGHT/GOLD/DIM` são redeclarados em **4 arquivos `.gd`** (mais `battle_test.gd` inline) = 5 cópias da mesma tabela; `ELEM_*` em 2; `2b1f1a` aparece como literal em `.gd` **e** como `Color(...)` em 9 `.tscn`.

---

## 7. Como a arte chega à tela (pipeline verificado)

```
tools/generate_pixel_art.gd  ──(_save_png :1861)──►  assets/**/*.png   (36 arquivos)
        │  _initialize() :262
        │  _save_preview() :1871 → tools/_preview/*.png (prévias 4×/8×)
        ▼
tools/generate_resources.gd ──►  assets/monsters/*.tres (MonsterData: 14)
                                 assets/characters/player/player_frames.tres (SpriteFrames)
                                 scenes/world/demo_world.tscn   (fazenda, 148.855 B)
                                 scenes/world/regions/forest.tscn (floresta, 513.465 B)
                                 scenes/world/props/*.tscn (7 props)
```

Pontos de amarração relevantes para arte:

| O que | Onde | Observação |
|---|---|---|
| Fazenda: chão | `_ground_atlas_coords` (:561) | grama = `hash % 4` (linha 0, cols 0–3); terra = máscara de 4 vizinhos (linha 1) ou canto (cols 8–11) |
| Fazenda: decoração | `_paint_decor` (:804); `DECOR_CHANCE_PATH_SIDE := 0.18` e `DECOR_CHANCE_OPEN := 0.07` (:371-372) | 18% ao lado de trilha, **7% em campo aberto** |
| Fazenda: canteiro | `_place_farm` (:639) | 4×3 lotes em `FARM_ORIGIN (33,25)` + 1 tile de margem de grama |
| Floresta: chão | `_forest_*_tile` (grama/musgo/folhiço) + `_dirt_tile` reutilizado | 4 variantes de grama, 2 de musgo, 2 de folhiço |
| Floresta: clareiras | `FOREST_CLEARINGS` (:310) | raios 9 / 6 / 4,5 / 3 / 3,5 tiles; decoração em campo aberto **4,5%** |
| Floresta: sombras | `FOREST_SHADOW_CHANCE := 0.5` (:321) | 572 sprites `Shadow_00N` (filhos de `Shadows`) em `forest.tscn` |
| Floresta: capim de encontro | `_paint_forest_grass_patches` (:1282) | 8 variantes de capim fechado (linha 2, cols 8–15) |
| Retratos de batalha | `MonsterData.sprite` → `assets/monsters/<id>.png` | carregado em código; `battle_scene.tscn` não referencia textura de monstro |

Não foi reexecutado nenhum gerador em V0 (para não alterar PNGs). Os geradores usam `_hash`/`_cell_hash`/`_forest_hash` e RNG com **semente fixa** (`MAP_SEED := 20240617` em `generate_resources.gd:234`, `FOREST_MAP_SEED := 20240823` em :287, aplicadas em :390 e :396); a determinação byte-a-byte será verificada em V1 (regenerar e comparar hashes).

---

## 8. Análise técnica

### 8.1 Paleta e orçamento de cores

| Métrica | Valor | Meta |
|---|---|---|
| Cores únicas somando os 36 PNGs (`assets_palette_total.txt`) | **112** (V0) → **251** (V1, leitura exata — `D-16`) | ≤ 128 (PAL-01) |
| Assets que declaram paleta própria | 6 blocos (`C_*`, fazenda, agricultura, UI, floresta, monstros) | 1 módulo de tokens (V1) |
| Cores de UI fora de PNG (constantes em `.gd` + literais em `.tscn`) | 24 distintas, **66 linhas** `Color(` em scripts | 1 arquivo (`ui_theme.gd`) |
| Deriva de token | `#6b6258` usado como texto desabilitado sem token; `#f0d072` na dica do HUD (é `C_STRAW_LIGHT`, não token de texto) | 0 |
| Literais `Color("hex")` **no próprio gerador** (fora de `const` e de `MONSTER_ART`) | **74 ocorrências / 48 cores distintas** (~41 fora dos tokens) — `D-13`; famílias em `ART_GUIDELINES.md` §5.8 | 0 (promover em V1) |

O total de 112 está **dentro** do orçamento; o problema não é excesso, é **governança**: não há onde consultar a paleta além do gerador, e a UI tem uma segunda paleta paralela em `.gd`/`.tscn`. Em V1, um `tools/audit_palette.gd` passa a medir (a) cores únicas por PNG, (b) cores únicas totais, (c) literais de cor em scripts/`.tscn` fora do módulo de tokens.

> **Correção (V1, `D-16`)** — a leitura de 112 veio de `docs/audit_v0/logs/assets_palette_total.txt` e está **errada**
> (os contadores por arquivo também estavam 1–7 cores abaixo; ex.: `panel.png` = 7 cores, não 6). A leitura exata
> (pixel a pixel, alpha > 0, RGB) feita por `tools/audit_palette.gd` na V1 dá **251 cores únicas nos 36 PNGs**:
> **131** em ambiente/personagem/agricultura/objetos/UI + **120** nas 14 criaturas (interseção 0). As tabelas de §4
> e de `ART_GUIDELINES.md` §6 que citam 112 ficam corrigidas pela V1 (ver §15.8). O problema de governança continua
> sendo o principal; o de orçamento (251 > 128) é real e passa a ser dívida rastreada até V2/V3.

### 8.2 Duplicação de estilo e ausência de tema (D-01 / D-07)

- 5 arquivos `.gd` repetem a mesma tabela `BUTTON_*` + `TEXT_*`; 2 repetem `ELEM_*`; `TEXT_DISABLED` é literal em 5 pontos; `#2b1f1a` aparece como `Color(0.168627, 0.121569, 0.101961, 1)` em 9 `.tscn`.
- Nenhum `Theme`: a mesma decisão (cor de fonte, tamanho, outline, estilo de botão) é reescrita por nó. Qualquer ajuste de arte de UI em V4 exige tocar ~10 arquivos.
- **Duas linguagens visuais convivem:** painéis e slots são 9-patch de madeira pixel art (`panel.png`, `slot.png`); botões, cartões e a barra de HP são `StyleBoxFlat` chapado com `corner_radius = 2` e `border_width = 1` (`battle_scene.gd:321-341`). Raio 2 com filtro nearest desenha cantos “mordidos” de 1 px que não existem na arte do painel; o resultado (visível em `v0_01`, `v0_12`, `v0_13`) é um botão que parece de outro jogo.

### 8.3 Tipografia (D-06)

- Fonte padrão do Godot (sem `font_name`/`Theme`), tamanhos 7, 8, 9 e 10 px, e `outline_size = 2` em 14 nós de 9 cenas.
- A 4× de escala final, um glifo de 7 px com contorno de 2 px tem 28 px de altura com 8 px de contorno — o contorno “come” os contrafortes do glifo. É o problema mais visível nas capturas de texto pequeno (`v0_07_inventory.png`, rodapé de `v0_01`, HUD de `v0_02`).
- O contador de item é um `Label` de 7 px, com outline 2, posicionado em `(2, 7)` com tamanho `19×13` dentro de um slot de 22×22 cujo ícone mede 16×16 em `(3, 3)`: o número **sobrepõe o canto inferior direito do ícone** (visível em `v0_07_inventory.png`).

### 8.4 Sombra e iluminação (D-04)

- **Nenhum script de cena usa `Light2D`, `CanvasModulate`, `AnimationPlayer`, partículas, shader ou `modulate`** (`_grep_fx.txt` = 1 linha: o fade do feedback de colheita).
- A única sombra do projeto é `canopy_shadow.png` (48×26), instanciada 572 vezes em `forest.tscn` sob `Shadows` (`FOREST_SHADOW_CHANCE := 0.5`). `demo_world.tscn` (fazenda) tem **0** ocorrências de `Shadow`.
- **O personagem não tem sombra** em nenhuma cena (`player.tscn`: `Sprite2D` + `Camera2D` + `AnimationPlayer`? — não, o `player.tscn` tem 1.093 B e apenas sprite/câmera/colisão; ver `_player_camera.txt`), nem os props pequenos, nem os monstros no combate. As capturas `v0_02`, `v0_03`, `v0_04` mostram o chapéu/pés do jogador diretamente sobre a grama, sem contato.
- Efeito colateral da assimetria: a floresta tem profundidade (copas escuras + sombra), a fazenda é plana. Andar entre as duas regiões parece trocar de jogo.

### 8.5 VFX, animação e transições (D-08 / D-11)

- Animações existentes: `player_frames.tres` (idle 2 quadros, caminhada 4, por direção) e `crop_stages.png` (3 estágios — semente, crescendo, madura — **1 quadro cada**, 48×24 = 3 × 16×24).
- Colheita: `farming_field.gd:28-31` usa `HARVEST_FEEDBACK_TEXTURE = harvest_carrot.png` para **qualquer** cultura e apenas faz `tween.tween_property(feedback, "modulate:a", 0.0, 0.7)` (subindo 10 px a partir de `(0, -6)`). Captura `v0_06` mostra o cenourinha flutuando.
- Batalha: sem animação de ataque; o feedback é textual (`ResultLabel`) + mudança de barra de HP + espera `set_action_delay(0.20)` no teste.
- Transição mundo→batalha: sem fade/flash (troca de cena direta).
- Capim de encontro: apesar de existir `scripts/world/grass_encounter.gd`, não há realce visual do capim (só os 8 tiles de capim fechado).

### 8.6 Custo e estrutura (D-12)

| Cena | Linhas | Nós | Composição |
|---|---|---|---|
| `scenes/world/demo_world.tscn` (fazenda) | 2.722 | 605 | 2 `TileMapLayer` + Tree 534, Rock 28, Bush 19, Plot 12 |
| `scenes/world/regions/forest.tscn` | 10.647 | 2.382 | TreeBig 797, Pine 474, Tree 252, BushForest 96, Bush 78, RockMossy 59, Rock 44, `Shadow_00N` 572 |

`forest.tscn` tem 513 KB de texto e 2.382 nós por causa de props e sombras instanciados um a um. Não é um bloqueio (a cena abre em ~1 s no boot headless), mas 572 sprites de sombra poderiam ser um único `TileMapLayer`/`MultiMesh` ou `Sprite2D` com textura repetida — candidato a V6 se V3/V5 adicionarem mais camadas (sombras de ator, partículas, realces de capim).

---

## 9. Evidência visual nas 14 capturas

Todas em `docs/audit_v0/captures/` (640×360, viewport 1×). Legenda de defeitos: `D-xx` (§1).

| Captura | O que se vê | Defeitos observados |
|---|---|---|
| `v0_01_monster_selection.png` | 4 cartões (Varkhan/Fogo, Nerith/Água / Grama, Sylvarn/Grama, Kaedron/Normal), título, botão “Escolher”. Cartões são retângulos chapados com borda de 1 px e canto raio 2 dentro de um painel 9-patch de madeira; **blocos escuros retangulares** (dither esticado) em cada cartão; secundário só no texto | D-07, D-15, D-03 |
| `v0_02_farm_overview.png` | HUD (moeda 0, rubi 0/5, “Fazenda (1,1)” em 7–8 px). Praça de terra enorme e uniforme, grama em 4 variantes, árvores/rochas esparsas, jogador **sem sombra** no centro | D-04, D-05, D-09, D-06 |
| `v0_03_player_walk_closeup.png` | Close do jogador andando (lado): chapéu, macacão; contorno escuro consistente; sem sombra de contato | D-04 |
| `v0_04_player_walk_down_closeup.png` | Close andando para baixo; pés encostam na grama sem marcar contato | D-04 |
| `v0_05_farm_field_states.png` | 12 canteiros (4×3); semente = 3–4 px de verde, crescendo = 6–8 px, maduro = cenoura; a diferença entre semente e crescendo é de poucos pixels | D-14 (legibilidade de estágio) |
| `v0_06_farm_harvest_feedback.png` | Colheita: cenoura 16×24 flutuando com faíscas sobre o canteiro, fade em 0,7 s; mesmo sprite para qualquer cultura | D-08, D-11 |
| `v0_07_inventory.png` | Painel “Inventário” com 4 slots 22×22; cenoura no primeiro slot com contador **“4” sobre o canto do ícone**; rodapé “I / Esc fechar” em 7 px com outline 2 | D-06, D-10 |
| `v0_08_sell_panel.png` | “Caixa de Vendas”: linha da cenoura (20 moedas cada), botões “- 1 +” e “Vender / Vender tudo / Fechar” chapados; **3 blocos escuros** no miolo do painel | D-07, D-15, D-06 |
| `v0_09_forest_overview.png` | Floresta: trilha de terra larga e lisa (sem variação), manchas de musgo/folhiço, copas redondas e pinheiros com sombra de copa; jogador **sem sombra** | D-05, D-04 |
| `v0_10_forest_high_grass.png` | Capim de encontro em **grade regular** de tufos escuros (5×7 visível), sem qualquer realce; contraste alto contra a grama em volta | D-05 (leitura), D-11 |
| `v0_11_soul_panel.png` | “Rubis de Almas” 3/5: 5 linhas com rubi + sprite + nome + elemento; 2 linhas “vazio”; **3 blocos escuros** no painel | D-15, D-03, D-06 |
| `v0_12_battle_start.png` | 3 painéis 9-patch (adversário, jogador, “Mensagens”) + barra de ação: botões “Atacar/Defender” **desabilitados** em `StyleBoxFlat` (marrom chapado, raio 2); barra de HP = retângulo verde liso; **blocos e traços escuros** por todo painel; texto branco 9 px | D-07, D-15, D-06, D-11 |
| `v0_13_battle_after_attack.png` | Turno do jogador: botões habilitados, HP 19/22 e 16/20, 4 linhas de log; mesmos blocos/traços; sem animação de golpe entre `v0_12` e `v0_13` | D-07, D-15, D-11 |
| `v0_14_monster_catalog.png` | 14 sprites 32×32 com nome+elemento: Varkhan≈Caldrak (raposas laranja), Sylvarn≈Verdaryn (verdes com broto), Nerith≈Thalassor (azuis), Kaedron/Morvane (bege) | D-02, D-03 |

### 9.1 Matriz defeito → evidência

| Defeito | Evidência principal | Outras evidências |
|---|---|---|
| D-01 | `_ui_colors_raw.txt`, 66 linhas `Color(` em `.gd` | `ART_GUIDELINES.md` §5.6 |
| D-02 | `v0_14`, `v0_01` | §5 (forma × 14 criaturas) |
| D-03 | `v0_01` (Nerith), `v0_11` (Elarion), `v0_14` (Elarion/Draeven/Nymbryalis) | `_grep_elements.txt` |
| D-04 | `v0_02`, `v0_03`, `v0_04`, `v0_09` | `_grep_shadow_usage.txt` (572 só em `forest.tscn`) |
| D-05 | `v0_02` (praça), `v0_09` (trilha), `v0_10` (grade de capim) | `_grep_world_areas.txt` (60×42, 90×70; 4 variantes) |
| D-06 | `v0_07` (contador sobre ícone), rodapés de `v0_02`/`v0_12` | `_grep_ui_text.txt` (tamanhos 7/8/9/10, outline 2 em 14 nós) |
| D-07 | `v0_12`, `v0_13`, `v0_01`, `v0_08` | `battle_scene.gd:307-341` |
| D-08 | `v0_06` | `farming_field.gd:28-31` |
| D-09 | `v0_02` (chips de 20 px) | `hud.tscn` (altura 20, margem 8) |
| D-10 | `v0_07` (slot 22×22 com textura 20×20) | `inventory_panel.tscn` |
| D-11 | `v0_12` vs `v0_13` (sem frame intermediário) | `_grep_fx.txt` (1 `modulate`) |
| D-12 | — (não visual) | `_forest_nodes.txt`, `_scene_counts.txt` |
| D-13 | — (fonte) | contagem de literais em `generate_pixel_art.gd`; `ART_GUIDELINES.md` §5.8 |
| D-14 | `v0_05`, `v0_06` | `crop_data.gd` (1 cultura), `crop_stages.png` 48×24 |
| D-15 | `v0_12`, `v0_13`, `v0_08`, `v0_11`, `v0_01` | `panel.png` 24×24, margem 8 |

---

## 10. Reusar × ajustar × substituir (por grupo de asset)

Veredito por grupo; “pixels em V0–V6” = o que muda de fato na arte.

| # | Grupo | Arquivos | Veredito | Ação e etapa |
|---|---|---|---|---|
| 1 | Jogador | `player_sheet.png` (96×96, 4 direções × idle 2 + andar 4), `player_frames.tres` | **REUSAR** | Nenhuma mudança de pixel em V1–V6. Sombras entram como asset separado (`shadow_contact.png`) em V3, sem tocar a folha |
| 2 | Monstros | 14 × `assets/monsters/*.png` (32×32) | **AJUSTAR (4) / REUSAR (10)** | V2: redesenhar **Caldrak** (hoje ≈ Varkhan), **Verdaryn** (≈ Sylvarn), **Thalassor** (≈ Nerith) e revisar **Morvane** (≈ Kaedron); os outros 10 mantêm pixels. Elemento secundário passa a ser codificado por realce de 2–4 px na âncora do primário (V2) |
| 3 | Atlas de terreno | `tileset_atlas.png` (256×48), `forest_atlas.png` (256×48), `ground_tileset.tres`, `forest_tileset.tres` | **REUSAR base + ADICIONAR** | V3: +2/+4 variantes de grama em `tileset_atlas` (4 → 6–8) e +1 variante de terra; manter célula 16×16 e o contrato de índices do `TileSet` (atualizar `_ground_atlas_coords` e `_GS` juntos) |
| 4 | Props de cenário | `tree`, `tree_big`, `pine`, `bush`, `bush_forest`, `rock`, `rock_mossy`, `canopy_shadow` | **REUSAR** | Sem mudança de pixel. V6: opcionalmente instanciar sombras via `TileMapLayer`/`MultiMesh` em vez de 572 nós |
| 5 | Agricultura | `plot_tiles.png` (48×16 = 3 × 16×16), `plot_cursor.png`, `crop_stages.png` (48×24), `harvest_carrot.png` | **AJUSTAR** | V5: `crop_stages_<crop>.png` por cultura (cenoura primeiro), 3 estágios com contraste maior entre semente e broto; `harvest_<crop>.png` por item; `plot_tiles` reutilizado |
| 6 | Objetos | `gate.png`, `gate_forest.png`, `sell_box.png` (16×24) | **REUSAR** | Sem mudança de pixel; `sell_box` fica pequeno (16×24) para 3 chars de HUD — aceitável |
| 7 | UI — imagens | `panel.png` (24×24), `slot.png` (20×20), `coin.png`, `ruby.png` | **SUBSTITUIR 2 / REUSAR 2** | V4: `panel.png` → 9-patch **32×32 com centro liso** (margem 8, sem dither no centro — resolve `D-15`) ou `32×32` margem 12; `slot.png` → **24×24** desenhado com a moldura de 1 px (resolve `D-10`, margem 5 → 1 px de respiro); `coin`/`ruby` mantidos |
| 8 | UI — estilo | `StyleBoxFlat` inline em 4–5 scripts; 66 literais `Color(`; `outline_size = 2` em 14 nós | **SUBSTITUIR** | V1: `scripts/ui/ui_theme.gd` + `Theme` (fonte, tamanhos, botão 9-patch, `font_outline_size = 1`); V4: aplicar em todas as cenas |
| 9 | Tokens de arte | `const` espalhados + 74 literais inline em `generate_pixel_art.gd` | **CRIAR** | V1: promover os 48 hex de `ART_GUIDELINES.md` §5.8 a tokens; um único bloco de paleta referenciado pela arte e pela UI |
| 10 | VFX | — (não existe) | **CRIAR** | V5: `fx_harvest_*.png`, realce de capim, flash de transição de batalha, números de dano |

---

## 11. Plano V1–V6

Regras do plano: (a) cada etapa é **fechada e validável** (arte + código de estilo juntos, validadores 1–7 verdes, capturas novas); (b) nenhum gerador é rodado sem antes salvar hashes dos PNGs; (c) toda decisão nova entra primeiro em `ART_GUIDELINES.md`; (d) o jogo continua jogável ao fim de cada etapa.

### V1 — Tokens, tema base e tipografia (governança) — prioridade máxima

- **Objetivo:** uma fonte de verdade para cor e tipografia; zerar literais inline; medir paleta automaticamente (`D-01`, `D-13`, `D-06`).
- **Arquivos:** `tools/generate_pixel_art.gd` (promover os 48 hex de `ART_GUIDELINES.md` §5.8 a `const` por família e trocar usos); **novo** `scripts/ui/ui_theme.gd` (tokens de UI de §5.6 + `build_theme() -> Theme` com botão 9-patch, `LabelSettings`/tamanhos 8/9/10, `font_outline_size = 1`, `font_disabled_color` = token); **novo** `tools/audit_palette.gd` (somente leitura: cores únicas por PNG e totais, literais `Color(` fora de tokens em `.gd`/`.tscn`, retorna `FAIL` se > 128 cores ou literal ilegal); `tools/validate_stage*.gd` (sem mudança, se a paleta não mudar de valor).
- **Depende de:** nada.
- **Riscos:** regenerar reescreve os 36 PNGs de `generate_pixel_art.gd` — salvar SHA256 antes e comparar depois (esperado **0 PNG diferente**; se algum mudar, é bug de substituição); trocar valor por engano durante a tokenização; a única mudança permitida em V1 é nomear, não pintar.
- **Validação:** `audit_palette` FAIL=0 com critérios: (a) **0** literal inline no gerador fora de `const`/`MONSTER_ART`; (b) ≤ 128 cores únicas; (c) relatório de literais de UI em `.gd`/`.tscn` (informativo em V1; a exigência de zero nesses arquivos é de V4). `validate_stage1..7` FAIL=0; boot headless sem erro; SHA256 dos 36 PNGs idêntico ao `manifest_before.txt`.
- **Capturas:** `v1_01_inventory.png`, `v1_02_battle_start.png`, `v1_03_monster_selection.png` (esperado: **idênticas** às `v0_07`, `v0_12`, `v0_01`; qualquer diferença é regressão).
- **Status (V1 — executada):** ver **§15**. Resultado: `audit_palette` **FAIL=0** (1 alerta de orçamento, `D-16`), `validate_v1`
  129/129, validadores 1–7 = 886/886, 36 PNGs com SHA256 idêntico ao baseline, 12/14 capturas byte a byte iguais às da V0
  e as 2 restantes com diferença medida e explicada (legenda nova no catálogo; 93 px a 1/255 por timing do Tween de colheita).

### V2 — Criaturas: silhueta e leitura de elemento

- **Objetivo:** eliminar colisões de silhueta e tornar o elemento secundário visível (`D-02`, `D-03`).
- **Arquivos:** `tools/generate_pixel_art.gd` (`MONSTER_ART`, `_draw_body_*` :1730-1837, `_draw_monster_*` :1565-1660); `assets/monsters/caldrak.png`, `verdaryn.png`, `thalassor.png`, `morvane.png` (regenerados); `scripts/ui/monster_selection.gd` + `monster_selection.tscn` (chip do secundário opcional); **novo** `tools/audit_creatures.gd` (IoU da máscara alfa entre todos os 28 pares; `FAIL` se IoU > 0,80; presença de pixels de acento quando `secondary != ""`).
- **Depende de:** V1 (tokens e `audit_palette`).
- **Riscos:** `_draw_body_round` é usado por 8/14 criaturas — mexer no corpo compartilhado altera as 8 (preferir mudar apêndices/orelhas/cauda/faces); `_draw_monster_face` posiciona olhos em razão do corpo — validar as 14 no catálogo; `MonsterData.sprite` aponta para caminho fixo (não renomear arquivo); 32×32 é contrato com `monster_selection` e `battle_scene`.
- **Validação:** `audit_creatures` FAIL=0; `audit_palette` FAIL=0; `validate_stage6`/`stage7` (catálogo/combate) FAIL=0; revisão visual das 14 no catálogo e nas 4 posições de cartão.
- **Capturas:** `v2_01_monster_catalog.png` (substitui `v0_14`), `v2_02_monster_selection.png`, `v2_03_battle_start.png`.

### V3 — Sombra, chão e densidade

- **Objetivo:** atores com sombra de contato, chão com mais variantes, clareiras menos vazias (`D-04`, `D-05`).
- **Arquivos:** `tools/generate_pixel_art.gd` (novo `_build_shadow_contact()` → `assets/environment/props/shadow_contact.png` 16×8; variantes extras em `_build_tileset_atlas()`/`_build_forest_atlas()`); `tools/generate_resources.gd` (`GRASS_VARIANTS`, `_ground_atlas_coords` :561, `DECOR_CHANCE_OPEN` :372, `FOREST_DECOR_OPEN_CHANCE`, `_paint_decor` :804, `_paint_forest_decor` :1211, `_place_*`); `scenes/characters/player.tscn` (+ nó `Shadow`), `scripts/characters/player.gd` ou `player_animator.gd`; `scenes/world/demo_world.tscn`, `scenes/world/regions/forest.tscn`, `ground_tileset.tres`, `forest_tileset.tres` (regenerados).
- **Depende de:** V1.
- **Riscos (altos, documentados):** (1) os validadores fixam células — `ROCK_CELL (16,20)` em `validate_stage1`/`stage3`, `TREE_CELL (36,20)` em `validate_stage3`, `FARM_ORIGIN (33,25)`, `FARM_SIZE (60,42)` e `FOREST_SIZE (90,70)` em `validate_stage4` — mudar `DECOR_CHANCE_*` ou a ordem de consumo do RNG **desloca props** e quebra validações. Mitigação: não alterar o RNG existente; acrescentar uma 2ª passada de decoração com RNG próprio **depois** das atuais, e novas variantes de grama anexadas ao fim do bloco (sem reindexar as 4 atuais). (2) `shadow_contact` sob o player exige `z_index`/ordem (atrás do sprite, à frente do chão). (3) `forest.tscn` pode passar de 2.500 nós se a densidade subir — medir e, se passar, antecipar a otimização de V6.
- **Validação:** `validate_stage1..4` FAIL=0 (células e tamanhos intactos); contagem de nós de `forest.tscn` registrada; `audit_palette` FAIL=0.
- **Capturas:** `v3_01_farm_overview.png`, `v3_02_player_closeup.png` (sombra visível), `v3_03_forest_overview.png`, `v3_04_forest_high_grass.png`.

### V4 — UI: 9-patch, geometria e tema aplicado

- **Objetivo:** acabar com `D-07`, `D-09`, `D-10`, `D-15`; texto sem outline grosso; contador fora do ícone.
- **Arquivos:** `tools/generate_pixel_art.gd` (`_build_ui_panel` → `panel.png` **32×32** com centro liso, sem dither; `_build_ui_slot` → `slot.png` **24×24** com moldura de 1 px e margem de 1 px para o ícone 16×16); `scripts/ui/ui_theme.gd` (aplicar `build_theme()`); `scenes/ui/hud.tscn` (chips 20 → **26–28 px** de altura), `inventory_panel.tscn`, `sell_panel.tscn`, `soul_panel.tscn`, `monster_selection.tscn`, `scenes/combat/battle_scene.tscn`, `battle_test.tscn`; `scripts/combat/battle_scene.gd` (:307 `_style_button`, :321 `_make_button_box`, :313 `Color("6b6258")`), `scripts/ui/{inventory_panel,sell_panel,soul_inventory_panel,monster_selection}.gd`, `scripts/ui/hud.gd`.
- **Depende de:** V1 (tokens e `ui_theme.gd`).
- **Riscos:** `patch_margin_*` dos `.tscn` têm de acompanhar o novo `panel.png`/`slot.png` (senão a moldura quebra); `inventory_panel` posiciona o contador em `(2,7)` 19×13 — mover para canto inferior direito **fora** do ícone (ícone 16×16 em `(3,3)` → contador em `(9,9)` 12×11 ou tarja inferior); validadores checam nós por caminho (`HUD` labels, `InventoryPanel`/slot counts, `ActionPanel`, `ResultLabel` em `battle_scene.gd`) — **não renomear nós**; trocar `outline_size` para 1 altera tamanho visual do texto, revisar cada painel; remover `Color(` de `.tscn` exige recarregar cenas no editor (risco de `uid`/formatação do arquivo).
- **Validação:** `audit_palette` com **0** literal `Color(` em `scripts/ui/**` (fora de `ui_theme.gd`) e em `.tscn`; todo `Label` com fonte ≥ 8 px e `outline_size ≤ 1`; `validate_stage1..7` FAIL=0; nenhuma ocorrência de `corner_radius = 2` em botão de UI.
- **Capturas:** `v4_01_hud_closeup.png`, `v4_02_inventory.png`, `v4_03_sell_panel.png`, `v4_04_soul_panel.png`, `v4_05_monster_selection.png`, `v4_06_battle_start.png`, `v4_07_battle_after_attack.png`.

### V5 — VFX, colheita e transições

- **Objetivo:** dar peso e leitura a colheita, crescimento, encontro e batalha (`D-08`, `D-11`, `D-14`).
- **Arquivos:** `tools/generate_pixel_art.gd` (novos `_build_fx_harvest()` 4 quadros 16×16, `_build_fx_sparkle()`, `_build_fx_damage_digits()` 10×16×16, `_build_fx_grass_glint()` 2 quadros; `_build_crop_stages` parametrizado por cultura → `crop_stages_carrot.png`; `_build_harvest_carrot` (:917) generalizado para `_build_harvest_item(crop_id, path)`, mantendo `harvest_carrot.png` no mesmo caminho); `scripts/farming/crop_data.gd` (campo `"stages_sprite"` / `"harvest_sprite"` por cultura); `scripts/farming/farming_field.gd` (:28-31 `HARVEST_FEEDBACK_TEXTURE_PATH`, `HARVEST_FEEDBACK_*`); `scripts/world/grass_encounter.gd`; `scripts/combat/battle_scene.gd` (sprite do monstro: tween de deslocamento 4 px + flash `modulate` 0,12 s; número de dano); `scripts/combat/battle_manager.gd` se precisar expor evento de dano; `scripts/ui/screen_fader.gd` ou equivalente para transição mundo→batalha.
- **Depende de:** V1 (tokens), V2 (sprites finais), V4 (ícones/contador de HUD).
- **Riscos:** validadores fixam contrato de feedback — `validate_stage2.gd:247-257` exige `HarvestFeedback` (`Sprite2D`, com `texture`, acima do lote, que **desaparece sozinho**) e `validate_stage3.gd:526` exige o nó existir → manter nome/tipo/comportamento; `capture_stage2.gd:82` fotografa a colheita; tempos de batalha (`set_action_delay(0.20)`) não podem mudar ou testes ficam lentos/instáveis; partículas e tweens com `modulate` já existem só uma vez — onde couber, prefira `Tween` a nós novos; `battle_test` também precisa continuar funcionando.
- **Validação:** `validate_stage1..7` FAIL=0 (em especial `stage2`/`stage3` para colheita e `stage6`/`stage7` para combate); `audit_palette` FAIL=0; `HarvestFeedback` continua sendo `Sprite2D` com textura e some sozinho; tempo total do combate de teste inalterado.
- **Capturas:** `v5_01_harvest_feedback.png` (4 quadros num contact sheet), `v5_02_field_stages.png`, `v5_03_grass_glint.png`, `v5_04_battle_hit.png`, `v5_05_battle_transition.png`.

### V6 — Polimento, câmera e custo de cena

- **Objetivo:** fechar `GR-11` (jitter de câmera), revisar coerência entre regiões e, se necessário, reduzir nós (`D-12`).
- **Arquivos:** `scenes/characters/player.tscn` (`position_smoothing_enabled` / `speed`), `tools/audit_v0_capture.gd` (adicionar captura em movimento: 2 quadros consecutivos andando para comparar deslocamento sub-pixel), `tools/generate_resources.gd` (sombras de copa: `TileMapLayer`/`MultiMesh` ou Sprite2D agrupado), `scenes/world/regions/forest.tscn`, `tools/validate_stage4.gd` (:402-415 e :476-477), `tools/generate_pixel_art.gd` (últimos ajustes), `ART_GUIDELINES.md` (registrar decisões finais), `docs/ART_AUDIT.md` (encerrar com resultado).
- **Depende de:** V1–V5.
- **Riscos:** `validate_stage4.gd:402` exige nó `Shadows` (`Node2D`) e `:476` exige `get_child_count() > 200` — otimizar sem atualizar esse validador quebra a etapa 4; reduzir sombras muda o visual da floresta (capturas `v0_09`/`v3_03`); desligar `position_smoothing` muda a “sensação” de câmera — decidir por evidência de captura em movimento.
- **Validação:** 2 capturas consecutivas em movimento sem degrau de 4 px; `validate_stage1..7` FAIL=0; contagem de nós de `forest.tscn` registrada em log; `audit_palette` e `audit_creatures` FAIL=0.
- **Capturas:** `v6_01_camera_walk_a.png` + `v6_02_camera_walk_b.png`, `v6_03_forest_overview.png`, `v6_04_farm_overview.png`, e um “contact sheet” final com as 14 criaturas.

## 12. Como validar e capturar (procedimento reproduzível)

Os comandos abaixo são os mesmos usados para produzir os logs em `docs/audit_v0/logs/`. `N` = 1..7.

| Passo | Comando | Resultado esperado |
|---|---|---|
| Arte procedural | `godot --headless --path . --script res://tools/generate_pixel_art.gd` | 36 PNGs; **todos os SHA256 idênticos** ao `manifest_before.txt` enquanto o gerador só for refatorado (V1) |
| Reimportar | `godot --headless --path . --import` | `.import` atualizados; nenhum PNG alterado |
| Recursos derivados | `godot --headless --path . --script res://tools/generate_resources.gd` | `.tres` (SpriteFrames/TileSets/14 monstros) e cenas derivadas regenerados |
| Validadores | `godot --headless --path . --script res://tools/validate_stageN.gd` | última linha `TODAS AS VERIFICACOES PASSARAM` (é o que este documento chama de **FAIL=0**); ver contagem na tabela seguinte |
| Capturas de etapa | `godot --path . --script res://tools/capture_stageN.gd` (**sem** `--headless`) | PNGs em `tools/_preview/` |
| Capturas da auditoria | `godot --path . --script res://tools/audit_v0_capture.gd` (**sem** `--headless`) | 14 PNGs 640×360 em `docs/audit_v0/captures/` + log `audit_capture.log` |
| Boot limpo | `godot --headless --path . --quit` | `boot_main_scene.log` sem erro nem aviso de script |
| Integridade | SHA256 de cada linha de `docs/audit_v0/manifest_before.txt` comparado ao arquivo atual; listar arquivos que não estão no manifesto (ignorando `.godot/`) | `changed: 0`, `missing: 0`, novos apenas em `docs/audit_v0/**`, `tools/audit_v0_capture.gd`, `docs/ART_AUDIT.md`, `ART_GUIDELINES.md` |

Verificações atuais dos validadores (logs `validate_stageN.log`):

| Validador | Checagens `[ OK ]` | Falhas | Última linha |
|---|---:|---:|---|
| `validate_stage1` | 61 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage2` | 69 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage3` | 139 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage4` | 196 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage5` | 91 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage6` | 194 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| `validate_stage7` | 136 | 0 | `TODAS AS VERIFICACOES PASSARAM` |
| **Total** | **886** | **0** | — |

**Rotina obrigatória para cada etapa de arte (V1..V6):**
1. Registrar SHA256 do conjunto antes de editar (reusar o formato de `manifest_before.txt`).
2. Editar apenas os arquivos listados na etapa; regenerar arte e recursos na ordem da tabela.
3. Rodar `validate_stage1..7` → **886+ checagens, 0 falhas** (novas checagens podem ser adicionadas, nunca removidas).
4. Rodar capturas de etapa + `audit_v0_capture.gd` (o script deve ganhar as capturas `vN_*` de cada etapa) e comparar antes/depois.
5. Rodar o script `audit_palette` (V1) / `audit_creatures` (V2) → **FAIL=0**.
6. Salvar log + hashes depois; qualquer alteração fora dos arquivos listados é bloqueante.

## 13. Resultado de integridade (V0)

- Conjunto original: **342 arquivos** (`docs/audit_v0/manifest_before.txt`).
- Recomputação após toda a auditoria: **0 alterados, 0 ausentes**.
- Novos: **50 arquivos** — `ART_GUIDELINES.md`, `docs/ART_AUDIT.md`, `tools/audit_v0_capture.gd`, 14 capturas em `docs/audit_v0/captures/`, 32 logs em `docs/audit_v0/logs/` (inclui `integrity_after.txt`) e `docs/audit_v0/manifest_before.txt`.
- Nenhum arquivo em `assets/`, `scenes/`, `scripts/`, `project.godot`, `tools/generate_*.gd` ou `tools/validate_*.gd` foi tocado.
- Evidência completa em `docs/audit_v0/logs/integrity_after.txt`.

## 14. Riscos residuais e próximos passos

1. **Contratos de teste que a arte não pode quebrar** (levantados nesta auditoria): `HarvestFeedback` deve continuar `Sprite2D` com textura, acima do lote e auto-removível (`validate_stage2.gd:247-257`, `validate_stage3.gd:526`); `Shadows` deve continuar `Node2D` com `> 200` filhos na floresta (`validate_stage4.gd:402-415`, `:476-477`); nós de UI (`HUD`, `InventoryPanel`, `ActionPanel`, `ResultLabel`) não podem ser renomeados.
2. **D-13 (paleta não tokenizada)** é pré-requisito de V1 e a única mudança permitida naquela etapa: renomear cores, não repintar. A prova é o SHA256 dos 36 PNGs. **(Cumprido na V1 — §15.)**
3. **Sobras "provisórias" no texto**: o gerador e alguns docs ainda dizem "provisório" para arte que já é a arte do jogo; corrigir comentários junto de V1–V4.
4. **Passo a passo**: V1 concluída (§15). Aguardar autorização explícita para a V2 (criaturas); cada etapa segue a rotina da §12 e o selo de integridade. Decisão pendente do dono do projeto: manter o alvo de 128 cores (`D-16`) ou revisá-lo para um valor realista antes de V2/V3.

---

## 15. Resultado da V1 — fundação visual (implementada)

Data: 2026-12-18. Escopo autorizado: tokens de paleta, tema compartilhado, padrão tipográfico, auditoria de paleta e
testes — **sem repintar arte**. Tudo o que segue foi medido no estado final do projeto; logs em `docs/art_v1/logs/`.

### 15.1 Paleta central — `scripts/art/palette.gd` (novo)

| Métrica | V0 | V1 |
|---|---|---|
| Blocos de paleta no projeto | 6 (gerador) + 5 scripts de UI | **1** (`scripts/art/palette.gd`) + estilos em `ui_theme.gd` |
| Tokens em módulo único | 0 | **173** = **151 cores canônicas** + **22 aliases** em **13 categorias** |
| Literais `Color("hex")` inline no gerador | 74 (48 cores) | **0** |
| Literais `Color(...)` em `scripts/**` fora de `palette.gd` | 66 linhas | **0** |
| Constantes de cor no gerador | 92 (`C_*`…`MOSS_*`) | **0** (só `MONSTER_ART`, 126 literais das criaturas — V2) |
| `MONSTER_ART` alterada | — | **não** (14 criaturas × 9 cores intactas) |

- Categorias (`Palette.CATEGORY_ORDER`): Contorno (1) · Grama e vegetação (60) · Terra e madeira (32) · Colheita (3) ·
  Pedra (9) · Água (2) · Fogo (1) · Destaques (13) · Interface (13) · Texto (6) · Estados de interação (15) ·
  Efeitos visuais (2) · Personagem (16).
- Duplicatas de valor: **10 grupos**, sempre 1 canônica + aliases documentados em `Palette.ALIASES`
  (`#2b1f1a` → `INK_DARK` + `C_OUTLINE`, `C_EYE`, `UI_FRAME_DARK`, `BUTTON_BORDER`, `CARD_BORDER`, `HP_BG`, `TEXT_OUTLINE`;
  `#ffe680` → `GOLD_BRIGHT` + `TEXT_GOLD`, `CURSOR_BRIGHT`, `CARD_BORDER_SELECTED`; `#7a5432` → `WOOD_MID` + `UI_FRAME`,
  `BUTTON_NORMAL`; `#96703f` → `WOOD_LIGHT`/`BUTTON_HOVER`; `#5b3c22` → `WOOD_SHADE`/`UI_FRAME_SHADE`/`BUTTON_PRESSED`;
  `#d9ae4c` → `GOLD`/`UI_GOLD`/`C_STRAW`; `#b18533` → `GOLD_SHADE`/`C_STRAW_DARK`/`UI_FRAME_LIGHT`;
  `#f0d072` → `GOLD_LIGHT`/`C_STRAW_LIGHT`; `#d9a83e` → `GOLD_AMBER`/`CURSOR_DARK`; `#6b4527` → `BARK_BROWN`/`C_BOOT`).
  Duplicatas fora de `ALIASES`: **0**.
- 48/48 hexes de `ART_GUIDELINES.md` §5.8 promovidos a token; `57a04b`, `c8403c`, `6b4527`, `6b4a2f` reusam
  `LEAF_LIGHT`, `BERRY`, `BARK_BROWN`, `TRUNK`. Novos tokens não-hex: `CURSOR_GLOW` (`Color(1.0, 0.95, 0.6, 0.10)`) e
  `SHADOW_CANOPY_TINT` (`Color(0.04, 0.10, 0.06, 1.0)`), preservando os valores float originais.
- Exceção preservada: `MONSTER_ART` continua no gerador (126 `Color("hex")`) porque as rampas das 14 criaturas são o
  objeto da V2; o auditor trata esse bloco como tabela declarada, não como literal inline.
- **Prova de neutralidade:** o gerador foi reexecutado; os **36 PNGs** de `assets/**` têm SHA256 **idêntico** ao
  `manifest_before.txt` (0 diferentes) — a tokenização só renomeou.

### 15.2 Tema compartilhado — `scripts/ui/ui_theme.gd` (novo) e integração

- `build_theme() -> Theme`: `Button` (4 estados + `StyleBoxEmpty` de foco, 8 px, `TEXT_LIGHT`/`TEXT_GOLD`/`TEXT_DISABLED`),
  `Label` (8 px, `TEXT_LIGHT`, `outline_size = 0`, `font_outline_color = TEXT_OUTLINE`), `PanelContainer`/`Panel`
  (9-patch `panel.png`, margem 8), `ProgressBar` (`HP_BG`/`HP_BORDER`/`HP_HIGH`), `default_font_size = 8`.
- `shared()` (instância única) é aplicado em `game_ui.gd::_apply_theme()` às raízes `HUD`, `InventoryPanel`, `SellPanel`,
  `MonsterSelection`, `SoulInventoryPanel`; `battle_scene.gd` e `battle_test.gd` aplicam em si mesmos.
- Helpers que substituíram código duplicado: `style_button` (era `_style_button`+`_make_box`/`_make_button_box` em 5
  scripts), `card_box` (era `_make_card_box`), `hp_background`/`hp_fill`/`hp_color` (eram `_make_hp_*`), `style_slot_count`
  (era inline em `inventory_panel.gd`), `panel_stylebox`, `label_settings(role)`, `make_button_box`.
- **Neutralidade:** os helpers reproduzem exatamente os valores anteriores — canto 0 nas telas de venda/almas e canto 2 em
  batalha/seleção (`BUTTON_RADIUS_FLAT`/`BUTTON_RADIUS_ROUNDED`), borda 1 px, margens 2/1, contorno 2 legado no contador do
  slot. Nenhuma dimensão, posição, navegação ou animação foi tocada. Não foram migrados os overrides de cor/fonte dos
  `.tscn` (44 literais em 9 cenas, todos com token equivalente) — isso é a V4.

### 15.3 Tipografia — padrão V1

- Confirmado: **nenhum arquivo de fonte no projeto**; o texto usa a fonte embutida do engine (Godot 4.8 →
  `OpenSans_SemiBold.woff2`, parte do binário). **Nenhuma fonte nova foi adicionada** (licença/origem só entram na V4).
- Padrão fixado em `ui_theme.gd` (tabela em `ART_GUIDELINES.md` §10.1): `FONT_SIZE_TITLE 10` / `SECTION 9` / `BODY 8` /
  `SMALL 7`; `OUTLINE_ON_PANEL 0` / `OUTLINE_OVER_WORLD 1` / `OUTLINE_LEGACY 2`; papéis `ROLE_TITLE/SECTION/BODY/SMALL/HUD`
  via `label_settings(role)`.
- Scripts de UI passaram a usar `UiTheme.FONT_SIZE_*` nos pontos onde já havia 7/8/9/10 (mesmos valores, agora nomeados).
  A troca visual prometida por UI-03/UI-13 (fonte pixel, contorno 1, contador fora do ícone) continua sendo V4 (`D-06`).

### 15.4 Auditoria de paleta — `tools/audit_palette.gd` (+ `tools/audit_palette_core.gd`)

Somente leitura (nenhum arquivo é criado/alterado); `-- --summary` (padrão da CLI) ou `-- --detail`; exit 0 só com `FAIL=0`.
Separa: tokens centralizados, exceções de §5.8, literais por área (gerador inline/const/`MONSTER_ART`, scripts, cenas,
ferramentas, `project.godot`), paleta dos PNGs e critérios.

| Saída (estado V1, `docs/art_v1/logs/audit_palette_*.log`) | Valor |
|---|---|
| Tokens | 173 (151 canônicos + 22 aliases) em 13 categorias; 10 grupos repetidos; 0 não documentados |
| §5.8 | 48 de 48 hexes com token; 0 ausentes |
| Gerador | 0 inline · 0 const de cor · 126 em `MONSTER_ART` (linhas 65–164) · 24 transparentes |
| `palette.gd` | 151 declarações `const` · 0 literais inline |
| Scripts (`scripts/**` fora de `palette.gd`) | 0 literais · `ui_theme.gd` 0 |
| Cenas (`.tscn`) | 44 literais em 9 arquivos · 0 sem token equivalente (informativo na V1; migração na V4) |
| Ferramentas / `project.godot` | 19 literais em `tools/*.gd` (fora do orçamento de arte) · 1 clear color no engine |
| PNGs (`assets/**`) | 36 arquivos · **251 cores únicas** (`baseline 251` · alvo 128 · **ALERTA `D-16`**) · 133 por tokens · 118 por `MONSTER_ART` · **0 sem classificação** |
| Critérios | (a) OK · (b) **ALERTA** · (c) OK · (d) OK · (e) OK · (f) OK · (g) OK · (h) INFO · **FAIL=0** |

Critério (b) foi reescrito com honestidade: o gate bloqueia **regressão acima do baseline vigente** (251) em vez de fingir
que o alvo de 128 já foi atingido; o alvo continua visível como alerta.

### 15.5 Testes — `tools/validate_v1.gd` (novo) e regressão

`validate_v1.gd` (headless): **129 checagens, 0 falhas** (`docs/art_v1/logs/validate_v1.log`), em 7 partes:
paleta (categorias/tokens obrigatórios, validade das `Color`, aliases, duplicatas, valores preservados), tema
(`build_theme`/`shared`, botões, label, 9-patch, HP, helpers, `style_button`, `card_box`, `style_slot_count`), tipografia
(`FONT_SIZE_*`, `OUTLINE_*`, `LabelSettings` por papel, fonte = engine), pipeline procedural (gerador carrega, consome
`Palette`, `MONSTER_ART` 14×9 intacta, 0 literais), scripts de UI (0 `Color(...)`, imports e helpers esperados), tema
aplicado em execução (`game_ui.tscn`: 5 painéis + `default_font_size`), auditoria (`FAIL=0`, critérios e relatórios).

| Validador | `[ OK ]` | `[FALHA]` | Exit |
|---|---|---|---|
| `validate_stage1.gd` | 61 | 0 | 0 |
| `validate_stage2.gd` | 69 | 0 | 0 |
| `validate_stage3.gd` | 139 | 0 | 0 |
| `validate_stage4.gd` | 196 | 0 | 0 |
| `validate_stage5.gd` | 91 | 0 | 0 |
| `validate_stage6.gd` | 194 | 0 | 0 |
| `validate_stage7.gd` | 136 | 0 | 0 |
| **Total (1–7)** | **886** | **0** | 0 |
| `validate_v1.gd` (novo) | 129 | 0 | 0 |

Nenhum validador 1–7 foi editado. Boot headless (`--quit-after 120`): só a linha de versão, sem erros
(`docs/art_v1/logs/boot_main_scene.log`).

### 15.6 Comparação visual antes/depois

- `tools/capture_art.gd` (novo, derivado do `audit_v0_capture.gd`, que fica congelado) gerou as 14 capturas
  `docs/art_v1/captures/v1_*.png` na mesma sequência da V0 (`docs/art_v1/logs/capture_art.log`).
- **12 de 14 capturas são byte a byte iguais** às `v0_*` equivalentes (SHA256): `01`–`05`, `07`–`13`.
- `v1_06_farm_harvest_feedback.png` × `v0_06`: 93 px diferentes medidos pelo Godot (97 px incluindo alpha, em conferência
  .NET), **delta máximo 1/255**, caixa `[310,107]-[334,121]` (ícone de colheita). É o Tween de fade de 0,7 s capturado com
  ~2–3 ms de diferença de tempo; execuções sucessivas na mesma sessão podem dar 50, 93 ou 97 px — sempre ≤ 1/255. Não há
  mudança de cor de arte.
- `v1_14_monster_catalog.png` × `v0_14`: 1.966 px diferentes (delta máx. 213/255) **só** na caixa `[12,11]-[292,23]` — a linha
  de legenda, que passou de `Etapa V0 - 14 criaturas do catalogo (sprite 32x32)` para `14 criaturas do catalogo (sprite 32x32)`
  (texto neutro para valer em V1…V6). Os 14 sprites e o resto da prancha são idênticos.
- `v1_10_forest_high_grass.png`: sensível à fase do idle do personagem (2 quadros a 2 fps; respiração de 1 px). Em 3
  execuções, 2 saíram idênticas à V0 e 1 saiu com o quadro de respiração oposto (diferença restrita ao sprite do jogador).
  O conjunto entregue usa uma execução idêntica à V0. É o único captura com essa sensibilidade além de `06`.
- Os **36 PNGs de `assets/**`** têm SHA256 idêntico ao `manifest_before.txt` (0 de 36 diferentes), antes e depois de rodar
  o gerador e de rodar o jogo.
- Conclusão: a V1 **não** produziu alteração visual perceptível — o que era o critério da etapa. As duas fontes de
  não-determinismo das capturas (fase do Tween de colheita e fase do idle) não têm relação com cor/asset e ficam
  documentadas para as próximas etapas.

### 15.7 Integridade (V1)

- Baseline: **342 arquivos** (`docs/audit_v0/manifest_before.txt`), rehasheados no estado final.
- **Alterados: 8** — `tools/generate_pixel_art.gd` e os 7 scripts de UI (`scripts/ui/game_ui.gd`, `inventory_panel.gd`,
  `monster_selection.gd`, `sell_panel.gd`, `soul_inventory_panel.gd`, `scripts/combat/battle_scene.gd`,
  `scripts/combat/battle_test.gd`). **Ausentes: 0.**
- **Não** foram tocados: `assets/**` (36 PNGs com SHA256 idêntico), `scenes/**`, `scripts/art` existente (a pasta é nova),
  `project.godot`, `tools/generate_resources.gd`, `tools/validate_stage1..7.gd`, `tools/audit_v0_capture.gd`,
  `tools/_preview/**` — nenhuma mecânica, física, colisão, agricultura, inventário, economia, combate, encontro ou alma foi
  alterada (validadores 1–7 provam o comportamento: 886/886).
- Novos em relação ao baseline: **120** = 64 já existentes fora do manifesto (50 entregáveis da V0 + 14 `*.png.import`
  gerados pelo Godot para as capturas da V0) + **56 da V1**: 6 arquivos de código (`scripts/art/palette.gd`,
  `scripts/ui/ui_theme.gd`, `tools/audit_palette.gd`, `tools/audit_palette_core.gd`, `tools/validate_v1.gd`,
  `tools/capture_art.gd`), 7 `*.uid` gerados pelo Godot para scripts novos (`palette`, `ui_theme`, `audit_palette`,
  `audit_palette_core`, `validate_v1`, `capture_art` e o `audit_v0_capture.gd.uid` que faltava), 14 capturas em
  `docs/art_v1/captures/` (+ 14 `*.png.import` gerados pelo Godot), 13 logs em `docs/art_v1/logs/`, `integrity_v1.txt`,
  e `docs/art_v1/README.md`.
- Evidência completa (lista de novos, hashes dos entregáveis, contagem dos validadores):
  `docs/art_v1/logs/integrity_v1.txt`.

### 15.8 Achado `D-16` — orçamento de cores real e decisão pendente

- **O que foi descoberto:** a leitura da V0 (`112 cores`) estava subestimada. O `tools/audit_palette.gd` lê cada pixel
  dos 36 PNGs (`alpha > 0`, RGB) e encontra **251 cores únicas**: **131** em ambiente/personagem/agricultura/objetos/UI e
  **120** nas 14 criaturas, sem interseção. Conferência independente por arquivo confirma os números novos (ex.:
  `player_sheet.png` = 15 cores = os 15 tokens `C_*`; `panel.png` = 7; `forest_atlas.png` = 38; `tileset_atlas.png` = 25).
- **Consequência:** o orçamento `PAL-01` (≤ 128) **já estava excedido antes da V1**. A V1 não repinta (seria fora do
  escopo), então o gate da auditoria passou a bloquear **regressão** sobre o baseline de 251 e a expor o alvo como alerta.
- **Por que 251:** as 14 criaturas têm rampa própria de 9 tons quase sem repetição (120 cores distintas) — exatamente o que
  a V2 vai redesenhar (MO-04…MO-09, rampas por elemento). O ambiente/personagem/UI, com 131 cores, está a 3 do alvo.
- **Opções para o dono do projeto (nenhuma executada na V1):**
  1. **Manter 128** como meta: V2 compartilha rampas por elemento (4 rampas × 7 tons, reusando tokens onde houver
     equivalência) e V3 reduz o ambiente (quase-duplicatas como `PEBBLE` `#9a948c` × `PEBBLE_TILE_MID` `#99948c`, rampas
     redundantes de terra/madeira). Viável, porém exige disciplina forte nas duas etapas.
  2. **Revisar o orçamento** para um valor realista (ex.: ≤ 160 ou ≤ 192) e registrar a decisão em `ART_GUIDELINES` §2 C.
  3. **Separar o orçamento** em "mundo (sem criaturas): ≤ 128" e "criaturas: ≤ 4 rampas de 9 tons" — mantém a intenção
     original (coesão do cenário) sem punir o catálogo de criaturas.
- **Recomendação da auditoria:** opção 3 + continuar perseguindo 128 no mundo; a decisão é de direção de arte e fica
  registrada aqui para a V2 não começar com uma meta ambígua.

### 15.9 Riscos residuais da V1

1. **`MONSTER_ART` ainda é literal no gerador** (126 cores). É a exceção declarada; a V2 deve converter as rampas
   redesenhadas em tokens (ou em uma tabela própria documentada) e o auditor passa a cobrar 0 quando a V2 fechar.
2. **Overrides de cena em `.tscn`** (44 literais em 9 cenas) têm token equivalente mas seguem literais — migração é V4.
3. **`UI_SCRIM`/`UI_BACKDROP`/`UI_BACKDROP_GROUND`** foram criados como tokens, mas ainda não são usados por nenhum nó
   (vivem como literal nos `.tscn`); servem à migração de V4.
4. **`.uid` e `.import` novos** foram criados pelo próprio Godot ao rodar os scripts/capturas (7 `*.uid` de script + 14
   `*.png.import` das capturas `v1_*`); são artefatos de import, não têm lógica e aparecem listados como novos na integridade.
5. **Cantos de botão (0 e 2) e contorno 2** continuam convivendo por tela (por design da V1, preservação visual); unificar é
   V4 (`D-07`, `D-06`).





