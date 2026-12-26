# Diretrizes de Arte — FarmRPG (Godot 4.8)

> Documento de referência para produção e revisão de arte.
> **Versão 1.1** — v1.0 produzida na **Etapa V0** (auditoria somente leitura); v1.1 registra a **Etapa V1**
> (tokens centralizados em `scripts/art/palette.gd`, tema em `scripts/ui/ui_theme.gd`, padrão tipográfico e
> `tools/audit_palette.gd`), sem repintar nenhum asset (36 PNGs com SHA256 idêntico ao da V0).
> Documento irmão: [`docs/ART_AUDIT.md`](docs/ART_AUDIT.md) — inventário medido, defeitos (`D-xx`), plano V1–V6 e §15 (resultado da V1).

## 0. Como usar este documento

- As diretrizes descrevem o **alvo** (o que a arte deve ser a partir de V1).
- Onde o estado atual diverge, o desvio está registrado como defeito `D-xx` em `docs/ART_AUDIT.md`.
- Cada regra tem identificador (`GR-01`, `PX-03`, ...) para ser citada no plano de etapa, no PR e nas validações.
- `MUST` = obrigatório; `SHOULD` = recomendado (desvio precisa de justificativa registrada).

> **Estilo novo (2026-12-26): pixel fino.** A arte está sendo refeita com 2 pixels por pixel do mundo.
> Para o que já foi refeito, vale [`docs/decisions/2026-12-26-pixel-fino-e-retratos.md`](docs/decisions/2026-12-26-pixel-fino-e-retratos.md),
> que substitui GR-03, GR-08 e PX-09 (escala 0,5) e a grade de 16×24. O resto da arte segue este documento até ser refeito.

## 1. Fonte de verdade da arte

Toda a arte do projeto é **gerada por código** (nenhum PNG é editado à mão):

| Arte | Gerador | Saída |
|---|---|---|
| Personagem, tiles, props, agricultura, UI, monstros | `tools/generate_pixel_art.gd` | 36 PNGs em `assets/**` |
| `.tres` de monstro, `SpriteFrames`, tilesets, cenas de mundo | `tools/generate_resources.gd` | `assets/**/*.tres`, `scenes/world/**` |

Comandos (Godot 4.8; no Windows usar o executável `*_console.exe`):

```powershell
godot --headless --path . --script res://tools/generate_pixel_art.gd
godot --headless --path . --script res://tools/generate_resources.gd
foreach ($s in 1..7) { godot --headless --path . --script "res://tools/validate_stage$s.gd" }
godot --script res://tools/audit_v0_capture.gd      # capturas de referência (precisa de janela)
```

As prévias ampliadas (4x/8x) ficam em `tools/_preview/`.

- **PR-01 (MUST)** — toda mudança de arte é feita no gerador; nunca editar PNG/`.tscn` gerados à mão.
- **PR-02 (MUST)** — a etapa só é entregue com validadores 1–7 verdes **e** `tools/audit_palette.gd` (criado em V1) sem novas violações.
- **PR-03 (MUST)** — a etapa entrega capturas novas em `docs/audit_v0/captures/` (padrão `vN_*.png`) cobrindo cada item do escopo.

## 2. Pilares visuais

| # | Pilar | Implicação prática |
|---|---|---|
| A | **Leitura top-down antes do detalhe** | silhueta e contraste de valor primeiro; detalhe interno só quando não compete com a leitura |
| B | **Fazenda acolhedora, floresta fria e densa** | fazenda = verdes quentes (`#57964a`) + terra clara (`#b98f63`); floresta = verdes frios/escuros (`#3f7d49`, `#1f4529`) |
| C | **Palette-locked** | toda cor nova entra por token (`scripts/art/palette.gd`); alvo: ≤ 128 cores únicas no projeto. **Medição correta (V1): 251** cores únicas nos 36 PNGs — 131 em ambiente/personagem/UI + 120 nas 14 criaturas. O 112 da V0 estava subestimado (`D-16`) |
| D | **Grade de 16 px** | tile 16; personagem 16×24; criatura 32×32; UI em pixels de tela múltiplos de 4/8 |
| E | **Feedback curto e legível** | todo evento do jogador tem retorno visual ≤ 0,7 s e que não cobre o ator |
| F | **Zero anti-alias** | nearest filter (já ativo), sem filtro, sem escala fracionária |

## 3. Grade, resolução e câmera

Medido em `project.godot` e `scenes/characters/player.tscn`:

| Item | Valor atual | Regra |
|---|---|---|
| Viewport lógico | 640×360 | **GR-01 (MUST)** todo layout de UI é projetado para 640×360 |
| Janela | 1280×720 (`window_*_override`) | **GR-02** |
| Stretch | `mode="viewport"` | **GR-03 (MUST)** nenhum nó com escala fracionária |
| Filtro de textura | `default_texture_filter=0` (nearest) | **PX-01 (MUST)** não sobrescrever com linear/mipmap |
| Snap 2D | `snap_2d_transforms_to_pixel` e `snap_2d_vertices_to_pixel` = true | **GR-04 (MUST)** posições de mundo inteiras |
| Câmera | `Camera2D` com `zoom = Vector2(2, 2)`, `position_smoothing_enabled = true` (speed 6) | **GR-05** |
| Área visível | 320×180 px de mundo = **20 × 11,25 tiles** | **GR-06 (MUST)** a composição precisa ler nessa janela |
| Escala final | 4×4 px de tela por texel em 1280×720 | **GR-07 (MUST)** 1 px de detalhe é visível; ruído de 1 px é proibido em áreas chapadas |

- **GR-08 (MUST)** — personagem ocupa 1 tile de largura (16×24); criatura 2×2 tiles (32×32); prop de cenário tem base de 1 tile (16 px) ou 2 tiles (32 px).
- **GR-09 (SHOULD)** — UI nunca é escalada; margens e espaçamentos em múltiplos de 4 (preferência 8).
- **GR-10 (MUST)** — limites de câmera vêm de `RegionBase.apply_camera_limits(camera)`; toda região nova declara seu `Rect2i` de mapa.
- **GR-11 (SHOULD)** — `position_smoothing` só é mantido se a captura em movimento não mostrar degraus visíveis de 1 px de mundo (4 px de tela); caso contrário, desligar em V6.

## 4. Pixel, contorno e sombreamento

- **PX-01 (MUST)** — nearest filter; **PX-02 (MUST)** — pixel art de cenário/personagem/criatura usa alpha 0 ou 1 (sem transparência parcial); UI 9-patch e sombras podem usar alpha.
- **PX-03 (MUST)** — contorno externo de 1 px na cor mais escura da família: `#2b1f1a` (personagem/UI), `outline` do próprio monstro, `#1f3320` (folhagem da fazenda), `#142a1a` (folhagem da floresta).
- **PX-04 (MUST)** — rampa de 5 a 7 tons por material (outline → deep → dark → mid → light → highlight); dithering pontilhado **só** em painéis de UI (`UI_FILL_DITHER`, padrão `x % 4 == 1 and y % 4 == 1`).
- **PX-05 (MUST)** — luz de cima-esquerda: bevel claro em topo/esquerda, escuro em base/direita (padrão já usado em `_build_ui_panel`).
- **PX-06 (SHOULD)** — sem outline interno duro; usar 1 tom da rampa.
- **PX-07 (MUST)** — nenhum píxel órfão (1 px isolado) em área chapada; ruído de grama só em padrão de 2+ px.
- **PX-08 (SHOULD)** — sombra de ator: elipse 16×6 (personagem) ou 24×8 (criatura), alpha ≈ 64/255, cor `#1c2819`, sem outline.
- **PX-09 (MUST)** — sprites nunca são rotacionados nem escalados em tempo de execução; variação vem de `flip_h` (padrão já usado nos props).

## 5. Paleta mestre (tokens verbatim de `tools/generate_pixel_art.gd`)

**PAL-01 (MUST)** — nenhuma cor hex fora das tabelas abaixo (exceto as derivadas explicitamente citadas em 5.6). Cores novas entram primeiro na tabela e no gerador.

> **Nota de estado (V1, `D-13` resolvido)** — as tabelas 5.1–5.7 e as cores de 5.8 agora existem como constantes em
> **`scripts/art/palette.gd`** (fonte única de verdade: 173 tokens = 151 cores canônicas + 22 aliases, em 13 categorias;
> ver 5.9). O gerador `tools/generate_pixel_art.gd` consome `Palette.*` e tem **0 literais `Color("hex")` inline**;
> a única tabela de cores que permanece no gerador é `MONSTER_ART` (126 literais, rampas das 14 criaturas — escopo da V2).
> As tabelas abaixo são mantidas como referência de valores (os hex são os mesmos; a V1 não repintou nenhum pixel:
> 36 PNGs com SHA256 idêntico ao baseline da V0). Ferramenta de verificação: `tools/audit_palette.gd`.

### 5.1 Personagem (`C_*`, linhas 53–68 do gerador)

| Token | Hex | Uso |
|---|---|---|
| `C_OUTLINE` / `C_EYE` | `#2b1f1a` | contorno e olho |
| `C_STRAW_LIGHT` / `C_STRAW` / `C_STRAW_DARK` | `#f0d072` / `#d9ae4c` / `#b18533` | chapéu de palha |
| `C_BAND` | `#a34e2c` | fita do chapéu |
| `C_HAIR` / `C_HAIR_DARK` | `#6d4527` / `#52321c` | cabelo |
| `C_SKIN` / `C_SKIN_SHADE` | `#f3cba3` / `#d8a67c` | pele |
| `C_SHIRT` | `#7bb0e0` | camisa |
| `C_OVERALL_LIGHT` / `C_OVERALL` / `C_OVERALL_SHADE` | `#6f9bd6` / `#3d68a8` / `#2f5088` | macacão |
| `C_BOOT` / `C_BOOT_DARK` | `#6b4527` / `#48301b` | botas |

### 5.2 Cenário da fazenda (linhas 71–91)

| Token | Hex | Token | Hex |
|---|---|---|---|
| `GRASS_BASE` | `#57964a` | `DIRT_BASE` | `#b98f63` |
| `GRASS_LIGHT` | `#69ab59` | `DIRT_LIGHT` | `#cba277` |
| `GRASS_DARK` | `#498240` | `DIRT_DARK` | `#9e7550` |
| `PEBBLE` | `#9a948c` | `DIRT_SHADOW` | `#8a6444` |
| `LEAF_OUTLINE` | `#1f3320` | `LEAF_MID` | `#3f7f3c` |
| `LEAF_DARK` | `#2b5a30` | `LEAF_LIGHT` | `#57a04b` |
| `LEAF_HIGHLIGHT` | `#74bd5c` | `BERRY` | `#c8403c` |
| `TRUNK` | `#6b4a2f` | `TRUNK_LIGHT` | `#855e3b` |
| `TRUNK_DARK` | `#4f3520` | `ROCK_MID` | `#8d939b` |
| `ROCK_LIGHT` | `#b0b6bd` | `ROCK_DARK` | `#6d737b` |
| `ROCK_OUTLINE` | `#34383d` | | |

### 5.3 Agricultura (linhas 94–112)

| Token | Hex | Token | Hex |
|---|---|---|---|
| `SOIL_UNPREPARED` | `#a37b53` | `SOIL_DRY` | `#7d5535` |
| `SOIL_UNPREPARED_LIGHT` | `#b28a60` | `SOIL_DRY_RIDGE` | `#946948` |
| `SOIL_UNPREPARED_DARK` | `#8f6944` | `SOIL_DRY_FURROW` | `#5f3f28` |
| `SOIL_EDGE` | `#684628` | `SOIL_WET_SHEEN` | `#7b9bad` |
| `SOIL_WET` | `#4f3626` | `SOIL_WET_RIDGE` | `#624631` |
| `SOIL_WET_FURROW` | `#3a281c` | | |
| `SEED` / `SEED_DARK` | `#f0dca0` / `#b99a5c` | | |
| `CARROT_ORANGE` / `CARROT_LIGHT` / `CARROT_DARK` | `#e58a2e` / `#f7b45a` / `#b9641f` | | |
| `CURSOR_BRIGHT` / `CURSOR_DARK` / `CURSOR_OUTLINE` | `#ffe680` / `#d9a83e` / `#3a2a12` | | |

### 5.4 Interface — imagens (linhas 115–124)

| Token | Hex | Uso |
|---|---|---|
| `UI_FRAME_DARK` | `#2b1f1a` | contorno do painel e linha interna |
| `UI_FRAME` | `#7a5432` | aro de madeira |
| `UI_FRAME_LIGHT` | `#b18533` | bevel topo/esquerda |
| `UI_FRAME_SHADE` | `#5b3c22` | bevel base/direita |
| `UI_FILL` | `#33261a` | fundo do painel |
| `UI_FILL_DITHER` | `#2c2116` | dither pontilhado do fundo |
| `UI_GOLD` | `#d9ae4c` | tachas de canto |
| `UI_SLOT_BG` | `#241a12` | fundo do slot |
| `UI_SLOT_BEVEL_DARK` | `#17100b` | bevel escuro do slot |
| `UI_SLOT_BEVEL_LIGHT` | `#4a3624` | bevel claro do slot |

### 5.5 Floresta (linhas 127–152 — verdes mais frios e escuros que a fazenda)

| Token | Hex | Token | Hex |
|---|---|---|---|
| `FOREST_GRASS_BASE` | `#3f7d49` | `FOREST_GRASS_LIGHT` | `#4f9157` |
| `FOREST_GRASS_DARK` | `#356b40` | `FOREST_MOSS_BASE` | `#35684a` |
| `FOREST_MOSS_LIGHT` | `#437d57` | `FOREST_MOSS_DARK` | `#2b5740` |
| `FOREST_LITTER_BASE` | `#647a45` | `FOREST_LITTER_LIGHT` | `#7a8c52` |
| `FOREST_LITTER_DARK` | `#50643a` | `FOREST_TRUNK` | `#5a3f2a` |
| `FOREST_TRUNK_LIGHT` | `#74553a` | `FOREST_TRUNK_DARK` | `#3f2b1c` |
| `FOREST_LEAF_OUTLINE` | `#142a1a` | `FOREST_LEAF_DEEP` | `#1f4529` |
| `FOREST_LEAF_DARK` | `#2a5e35` | `FOREST_LEAF_MID` | `#377a42` |
| `FOREST_LEAF_LIGHT` | `#4f9a52` | `FOREST_LEAF_HIGHLIGHT` | `#74b968` |
| `PINE_DEEP` | `#143a31` | `PINE_DARK` | `#1d5044` |
| `PINE_MID` | `#286b58` | `PINE_LIGHT` | `#3a8a6e` |
| `PINE_HIGHLIGHT` | `#57a98a` | `MOSS` | `#4d8a3f` |
| `MOSS_LIGHT` | `#66a84f` | `MOSS_DARK` | `#376b30` |

### 5.6 Interface — tokens semânticos (hoje espalhados em 4–6 scripts; ver `D-01`)

| Token | Hex | Origem atual |
|---|---|---|
| `TEXT_LIGHT` | `#f5e6c8` | `battle_scene.gd:19`, `monster_selection.gd:18`, `sell_panel.gd:16`, `soul_inventory_panel.gd:14` |
| `TEXT_GOLD` | `#ffe680` | mesmos 4 scripts; `hud.tscn` (Label), `inventory_panel.tscn` |
| `TEXT_DIM` | `#b8aa90` | mesmos 4 scripts; `inventory_panel.tscn` |
| `TEXT_DANGER` | `#ff8a7a` | `battle_scene.gd:22` |
| `TEXT_DISABLED` | `#6b6258` | inline em 5 scripts (`font_disabled_color`) |
| `BUTTON_NORMAL` | `#7a5432` | `battle_scene`, `monster_selection`, `sell_panel`, `soul_inventory_panel`, `battle_test` |
| `BUTTON_HOVER` | `#96703f` | idem |
| `BUTTON_PRESSED` | `#5b3c22` | idem |
| `BUTTON_DISABLED` | `#4a3a2a` | idem |
| `BUTTON_BORDER` | `#2b1f1a` | idem |
| `HP_BG` / `HP_BORDER` | `#2b1f1a` / `#1c130f` | `battle_scene.gd:28-29` |
| `HP_HIGH` / `HP_MID` / `HP_LOW` | `#6fbf4a` / `#e0b84a` / `#d9534f` | `battle_scene.gd:30-32` |
| `CARD_BG` / `CARD_BG_HOVER` / `CARD_BG_SELECTED` | `#4a3728` / `#5c4429` / `#6b4f33` | `monster_selection.gd:26-28` |
| `CARD_BORDER` / `CARD_BORDER_SELECTED` | `#2b1f1a` / `#ffe680` | `monster_selection.gd:29-30` |
| `ELEM_FIRE` | `#ff9a6b` | `battle_scene.gd:35`, `monster_selection.gd:32` |
| `ELEM_GRASS` | `#9be07a` | idem |
| `ELEM_WATER` | `#7cc8ff` | idem |
| `ELEM_NORMAL` | `#d9cbb0` | idem |
| `HUD_HINT` (derivada — **não** é token de texto) | `#f0d072` (= `C_STRAW_LIGHT`) | `hud.tscn:88` |

- **PAL-02 (MUST)** — em V1 esses tokens passam a existir em **um único** arquivo de tema; nenhum script pode conter literal `Color("...")` de UI. `TEXT_DISABLED` vira token e `HUD_HINT` é substituído por `TEXT_DIM` ou `TEXT_GOLD`.
  - **Estado V1:** cumprido. Os tokens de UI vivem em `scripts/art/palette.gd` (categorias `Interface`, `Texto`, `Estados de interação`, `Destaques`) e os estilos em `scripts/ui/ui_theme.gd`. **0** literais `Color(...)` em `scripts/**` fora de `palette.gd`. `TEXT_DISABLED` = `#6b6258`; `HUD_HINT` (`#f0d072`, `hud.tscn:88`) = `GOLD_LIGHT` (alias `C_STRAW_LIGHT`) — o override do `.tscn` só migra para o tema na V4. `UI_SCRIM`, `UI_BACKDROP` e `UI_BACKDROP_GROUND` ficam reservados para essa migração (hoje literais em `.tscn`).
- **PAL-03 (MUST)** — `BATTLE_TEST` (`scripts/combat/battle_test.gd`) usa os mesmos tokens; nenhuma paleta paralela.

### 5.7 Monstros — âncoras de elemento

Cada criatura tem rampa própria de 7 tons (`outline`, `deep`, `dark`, `mid`, `light`, `highlight`) + `belly`, `eye`, `accent`, definida em `MONSTER_ART` (`tools/generate_pixel_art.gd:160-259`). A família de matiz é fixada pelo elemento primário:

| Elemento | Matiz da rampa | `mi`/`light` típicos | Acento |
|---|---|---|---|
| FIRE | vermelho → laranja | `#e8632a` / `#f79a3c` (Varkhan) | `#ffd166` |
| WATER | azul / ciano | `#3f93da` / `#6cc0f0` (Nerith) | `#9be07a` ou `#f5e6a0` |
| GRASS | verde | `#5fb254` / `#86cf68` (Sylvarn) | `#e8a4a4` |
| NORMAL | areia / pedra | `#d2b083` / `#ecd3a8` (Kaedron) | `#d99a86` |

- **MO-01 (MUST)** — o elemento primário é legível pela matiz da rampa + 1 traço de silhueta; a cor do chip de UI (`ELEM_*`) deve pertencer à mesma família.
- **MO-02 (SHOULD)** — `NORMAL` deixa de ser “qualquer cor”: areia/pedra (`#d2b083`, Kaedron) ou terra/madeira (`#937468`, Morvane). Criaturas cujo elemento inclui água precisam de âncora visível de água: `nymbryalis` (normal+água) hoje é lavanda `#8f7fc0` sem nenhuma leitura de água (`D-03`).

### 5.8 Cores inline herdadas (legado do gerador — promover a token em V1, `D-13`)

Cores que hoje só existem como literal dentro de funções de `tools/generate_pixel_art.gd`. **Não são liberadas para uso novo por literal**; quando a arte que as usa for tocada, criar token `const` com nome semântico no bloco da família (5.2 ou 5.5) e substituir todas as ocorrências.

| Família | Hex (literais) | Onde nasce (linhas) |
|---|---|---|
| Flores e caules do campo | `3f7a35` (caule), `e87ba6`, `ffd95e`, `f5d75c`, `e08a2c`, `f5f2e6`, `f2cf5b` | 656-676 |
| Capim alto | `6fb35a`, `4f9146`, `3f7a38` | 691 |
| Pedra de piso/placa | `99948c`, `b9b4ab`, `736e67` | 715-717 |
| Madeira (estruturas, painel, portão) | `7a5432`, `96703f`, `5b3c22`, `46301c`, `5a4630`, `75603f`, `42331f`, `2f2416` | 737-739, 945-948, 1496-1499 |
| Reflexo de solo molhado | `a9c7d6` | 815-817 |
| Folhiço / serapilheira | `9a8442`, `b06a38`, `7d5f30` | 1160-1162, 1317-1319 |
| Cogumelos | `e9e2cf`, `b9ad94`, `c8403c`, `e86a5c`, `f5f2e6`, `6b4527`, `8a5a34`, `ab7748` | 1204-1230 |
| Copas / mato / sombra de copa | `3f7a46`, `2f6238`, `27522f`, `4a8a50`, `244a2c` (sombra), `0f2a24` (contorno de pinheiro) | 1237-1294, 1389 |
| Campânula (flor azul) | `7f8fe0`, `aebbf5`, `5c6bb8`, `8f9ce8` | 1295-1297, 1439-1440 |
| Rubi (ícone de UI) | `c8324a`, `ff6b7a`, `ffd0d8`, `7e1c36` | 1048-1051 |

Notas: `57a04b` = `LEAF_LIGHT`, `c8403c` = `BERRY`, `6b4527` = `C_BOOT`, `6b4a2f` = `TRUNK` — duplicações que já têm token e podem ser substituídas direto, sem token novo. `7a5432`/`96703f`/`5b3c22` = `UI_FRAME`/`UI_FRAME_LIGHT`/`UI_FRAME_SHADE`. A sombra de copa (`244a2c`) é a única sombra do jogo e deve virar token `SHADOW_CANOPY` em V1/V3.

> **Estado V1:** as 48 cores distintas desta tabela foram **promovidas a tokens** em `scripts/art/palette.gd`
> (0 literais inline restantes; 48/48 confirmados por `tools/audit_palette.gd`, critério `f`). A tabela fica como
> histórico do legado. Mapa resumido: flores/caules → `STEM_GREEN`, `FLOWER_*`, `PETAL_WHITE`; capim alto →
> `TALL_GRASS_*`; pedrinhas → `PEBBLE_TILE_*`; madeira → `WOOD_*`/`WOOD_MOSS_*`; reflexo molhado → `WET_GLINT`;
> folhiço → `LITTER_LEAF_*`; cogumelos → `MUSHROOM_*` (chapéu vermelho reusa `BERRY`); copas/mato →
> `FOREST_BLADE_*`, `SHADOW_CANOPY`, `PINE_OUTLINE`; campânula → `BLUEBELL_*`/`BUSH_BERRY_LIGHT`; rubi → `RUBY_*`.

### 5.9 Onde vivem os tokens (V1) e regras de manutenção

Arquivo único: **`scripts/art/palette.gd`** (`extends RefCounted`, sem `class_name` — consumido por `preload`, o que
funciona em `--headless --script`). Estrutura:

| Grupo de categorias (`Palette.CATEGORY_ORDER`) | Conteúdo |
|---|---|
| `Contorno` | `INK_DARK` (tinta `#2b1f1a`: contorno de personagem, painel, borda de botão/cartão, fundo de HP) |
| `Grama e vegetação` | fazenda (60 tokens: grama, folhas, flores, capim, frutinha), floresta (grama, musgo, folhiço, copas, pinheiro, lâminas, campânula, cogumelos) e `ELEM_GRASS` |
| `Terra e madeira` | `DIRT_*`, `SOIL_*`, `SEED*`, `WOOD_*`, `WOOD_MOSS_*`, `TRUNK*`, `FOREST_TRUNK*`, `BARK_BROWN` |
| `Colheita` | `CARROT_*` |
| `Pedra` | `ROCK_*`, `PEBBLE`, `PEBBLE_TILE_*`, `ELEM_NORMAL` |
| `Água` / `Fogo` | `WET_GLINT`, `ELEM_WATER` / `ELEM_FIRE` (rampas de criaturas de fogo/água ficam em `MONSTER_ART` até a V2) |
| `Destaques` | rampa de ouro (`GOLD*`), cursor de plantio (`CURSOR_*`), rubi (`RUBY_*`) |
| `Interface` | `UI_FRAME*`, `UI_FILL*`, `UI_GOLD`, `UI_SLOT_*`, `UI_SCRIM`, `UI_BACKDROP*` |
| `Texto` | `TEXT_LIGHT`, `TEXT_GOLD`, `TEXT_DIM`, `TEXT_DANGER`, `TEXT_DISABLED`, `TEXT_OUTLINE` |
| `Estados de interação` | `BUTTON_*`, `CARD_*`, `HP_*` |
| `Efeitos visuais` | `SHADOW_CANOPY` (faixa opaca), `SHADOW_CANOPY_TINT` (tinta da sombra de copa) |
| `Personagem` | `C_*` (16 tokens; chapéu sai da rampa de ouro, botas de `BARK_BROWN`) |

- **PAL-04 (MUST)** — cada cor distinta é declarada **uma vez** (constante canônica). Papéis semânticos que usam
  exatamente o mesmo valor são **aliases** (`const ALIAS := CANONICO`) listados em `Palette.ALIASES`, e
  `Palette.undocumented_duplicates()` deve devolver vazio. Estado V1: 151 canônicas + 22 aliases em 10 grupos
  (`#2b1f1a` → `INK_DARK` + 7 aliases; `#ffe680` → `GOLD_BRIGHT` + 3; `#7a5432` → `WOOD_MID` + 2; `#96703f`, `#5b3c22`,
  `#d9ae4c`, `#b18533`, `#f0d072`, `#d9a83e`, `#6b4527` → 1 alias cada).
- **PAL-05 (MUST)** — valores são preservados verbatim: V1 só renomeia. Mudar um hex é mudança de arte (V2+), nunca
  refatoração.
- **PAL-06 (SHOULD)** — cores "quase iguais" (ex.: `PEBBLE` `#9a948c` × `PEBBLE_TILE_MID` `#99948c`) **não** são
  unificadas sem decisão de arte; ficam documentadas para revisão em V3.
- **PAL-07 (MUST)** — `scripts/art/palette.gd` não pode conter literais fora de linhas `const` (critério `g` do auditor).

## 6. Tamanhos e âncoras (medidos em `assets/**`, 36 PNGs)

| Categoria | Arquivo(s) | Tamanho | Âncora / regra |
|---|---|---|---|
| Personagem | `characters/player/player_sheet.png` | 96×96 = 6 col × 4 lin × 16×24 | pés na base do quadro; 1 tile de largura (**CH-01**) |
| Tiles | `environment/tileset_atlas.png`, `forest_atlas.png` | 256×48 = 16×3 tiles de 16×16 | grade fixa; sem bleed |
| Props grandes | `tree.png` 32×48, `tree_big.png` 40×56, `pine.png` 32×56 | base 16 ou 32 px | âncora na base do tronco; `y` ordenado pelo pé |
| Props pequenos | `bush.png` 16×14, `bush_forest.png` 18×16 | 1 tile | centro na base |
| Pedras V2 | `environment/rocks/rock_<linha>_<coluna>.png` (32), de 12×11 a 68×45, geradas por `tools/generate_rocks.gd` | 1 a 4 tiles | centro na base |
| Sombra | `props/canopy_shadow.png` | 48×26 | decalique sob copa; alpha; sem outline |
| Agricultura | `farming/plot_tiles.png` 48×16 (3 tiles), `crop_stages.png` 48×24 (3 × 16×24), `plot_cursor.png` 16×16, `harvest_carrot.png` 16×16 | 16 px | `plot_tiles` = não preparado / seco / úmido (**EN-06**) |
| Objetos | `objects/gate.png` 32×32, `gate_forest.png` 32×32, `sell_box.png` 16×24 | 1–2 tiles | base alinhada ao tile |
| Criaturas | `monsters/<id>.png` (14) | 32×32 | 2×2 tiles; base em `y = 30`; margem transparente ≥ 2 px (**MO-03**) |
| UI | `ui/panel.png` 24×24 (9-patch, margem 8), `slot.png` 20×20 (margem 5), `coin.png` 12×12, `ruby.png` 12×12 | px de tela | nunca escalar (**UI-01**) |

- **EN-01 (MUST)** — todo asset novo de mundo precisa de âncora declarada na base (pivô no centro-inferior) e footprint de 1 ou 2 tiles.
- **EN-02 (MUST)** — sombra projetada não entra no footprint de colisão.
- **MO-03 (MUST)** — criatura usa no máximo 28×28 do quadro 32×32 (2 px livres para o contorno e respiro); nada de recorte em borda.

## 7. Personagem (`player_sheet.png`)

- **CH-01 (MUST)** — 16×24 por quadro, folha 6×4: linhas `down/left/right/up` (`ROW_DOWN=0`, `LEFT=1`, `RIGHT=2`, `UP=3`); colunas 0–1 idle (respiração de 1 px), 2–5 caminhada (`leg_phase` ±1, `arm_swing` ±1, `body_dy` 0/−1). Ver `POSES` em `generate_pixel_art.gd:43-50`.
- **CH-02 (SHOULD)** — a silhueta precisa funcionar sem cor: cabelo espetado como marca principal (o chapéu de palha saiu no redesenho de 2026-12-19, a pedido do usuário), camiseta e mochila como massa média, tênis escuros como base. Desenho em `tools/player_art.gd`. Regra do teste do contorno: preencher o sprite de preto e ainda reconhecer direção e pose.
- **CH-03 (MUST)** — 2 quadros de idle (fps 2) e 4 de caminhada (fps 8), como hoje (`assets/characters/player/player_frames.tres`); não reduzir.
- **CH-04 (SHOULD)** — sombra de ator (PX-08) sempre presente e fora do quadro do sprite (nó separado), para não “queimar” a arte.
- **CH-05 (SHOULD)** — contraste do personagem contra grama da fazenda (`#57964a`) e da floresta (`#3f7d49`): o valor médio do personagem deve ser ≥ 15% mais claro ou mais escuro que o chão (a camiseta vermelha `BERRY #c8403c`, a calça jeans `#3d68a8` e a pele `#f3cba3` garantem leitura contra a grama e a terra).

## 8. Criaturas (14 monstros, 32×32)

- **MO-04 (MUST)** — nenhum par de criaturas pode compartilhar a mesma tupla `(body, ears, crest, tail)`; hoje **Varkhan e Ravok** são idênticos nesses quatro campos (ver `D-02`).
- **MO-05 (MUST)** — distribuição de corpos: nenhum tipo de corpo em mais de 40% do catálogo. Hoje: `round` = 8/14 (57%) — reprovado (`D-02`).
- **MO-06 (MUST)** — cada criatura tem 1 traço de silhueta próprio (chifre, crista, cauda, asa, antena…) que a distingue a 1× (32 px) e em miniatura de 16 px (catálogo/ícone).
- **MO-07 (SHOULD)** — criaturas do mesmo elemento diferem em pelo menos 2 dos 4 eixos de forma (não só na paleta).
- **MO-08 (MUST)** — nada de recolor puro: se duas criaturas usam a mesma geometria, uma delas é redesenhada.
- **MO-09 (SHOULD)** — o retrato de batalha e o sprite de mundo usam a mesma arte 32×32; se houver versão de retrato, ela é derivada do mesmo gerador (`_draw_monster`).

## 9. Cenário (fazenda e floresta)

Estrutura atual dos atlas (ambos 16×3 tiles de 16×16):

| Linha | `tileset_atlas.png` (fazenda) | `forest_atlas.png` |
|---|---|---|
| 0 | 0–3 grama · 4–7 terra central · 8–11 canto arredondado | 0–3 grama · 4–5 musgo · 6–7 folhiço · 8–11 terra central · 12–15 cantos |
| 1 | 0–15 terra com borda de grama (máscara dos 4 vizinhos) | 0–15 idem, com a grama da floresta |
| 2 | 0–2 flores (rosa/amarela/branca) · 3–4 capim alto · 5–6 pedrinhas · 7 graveto | 0–1 samambaia · 2–3 cogumelo · 4–5 capim alto · 6 campainha · 7 folhas · 8–15 capim fechado (8 variantes) |

- **EN-03 (MUST)** — o chão usa a máscara de 16 vizinhos para toda borda grama/terra; canto arredondado só onde a máscara não cobre ( células 8–11/12–15 da linha 0).
- **EN-04 (MUST)** — nenhuma área aberta maior que ~6×6 tiles pode ser sustentada por 4 variantes de grama/terra. Medido no V0: fazenda 60×42 tiles (960×672 px) e floresta 90×70 tiles (1440×1120 px), ambas com `GRASS_VARIANTS = 4`; a clareira principal da floresta tem raio 9 (≈18 tiles de diâmetro = 288 px, quase a largura visível de 320 px). Alvo: ≥ 8 variantes de grama (como o capim fechado, `FOREST_DENSE_GRASS_VARIANTS = 8`) ou camadas de variação (manchas de grama/musgo, sombra de copa, decoração) — ver `D-05`.
- **EN-05 (SHOULD)** — densidade de decoração: ≥ 12% das células abertas com decoração (V0: 7% na fazenda — `DECOR_CHANCE_OPEN = 0.07`; 4,5% na floresta — `FOREST_DECOR_OPEN_CHANCE = 0.045`), distribuída em tufos, nunca em píxel isolado.
- **EN-06 (MUST)** — o canteiro tem 3 leituras distintas e imediatas: não preparado (claro), arado seco (`#7d5535`), arado úmido (`#4f3626` + brilho `#7b9bad`). O cursor (`plot_cursor.png`, cantos `#ffe680`) é o elemento mais claro da cena quando ativo.
- **EN-07 (SHOULD)** — valor do chão entre 40–60% de luminância; props e copas podem descer até ~15% (dão profundidade), mas nunca abaixo do ator.
- **EN-08 (MUST)** — objeto interativo (canteiro, caixa de venda, porteira, capim de encontro) tem contraste local maior que o cenário ao redor; se o contraste não existe, entra um realce (borda clara, contorno, sombra de contato).
- **EN-09 (MUST)** — sombra de copa é decalique sob a árvore e não substitui a sombra de ator (PX-08). Fazenda e floresta seguem a mesma regra (`D-04`: fazenda hoje não tem sombra alguma; floresta tem 572 decaliques e nenhuma sombra de ator).
- **EN-10 (SHOULD)** — o “capim fechado” dos encontros (linha 2, colunas 8–15 do atlas da floresta) tem de ser lido como “aqui tem encontro” mesmo sem UI: densidade e altura maiores que o capim decorativo (colunas 4–5), e um leve balanço/realce quando o jogador entra (V5, FX-04).
- **EN-11 (MUST)** — a porteira (`gate.png`, `gate_forest.png`, 32×32) é o único ponto de saída: precisa de leitura de “passagem” (dobradiça/abertura) e nunca ficar sobreposta por props gerados.

## 10. Interface (UI)

Layout atual (medido nas cenas, 640×360):

| Elemento | Cena | Tamanho / posição | Observação |
|---|---|---|---|
| HUD carteira | `scenes/ui/hud.tscn` | 90×20 em (6,6), 9-patch `panel.png` margem 8 | margem 8+8 em 20 px de altura = faixa central de 4 px (`D-10`) |
| HUD almas | `hud.tscn` | 64×20 em (100,6) | idem |
| HUD dica | `hud.tscn` | 7 px, outline 2, cor `#f0d072` | `D-01`, `D-06` |
| HUD aviso | `hud.tscn` | 8 px, centralizado, x 160–480 | |
| Inventário | `inventory_panel.tscn` | 192×132 centrado; grade 5 col, slot 22×22, sep. 4 | 5·22+4·4 = 126 de 164 px úteis |
| Venda | `sell_panel.tscn` | 300×136 | |
| Almas | `soul_panel.tscn` | 300×164 (5 espaços) | |
| Seleção inicial | `monster_selection.tscn` | 600×332; cartões em grade | |
| Batalha | `scenes/combat/battle_scene.tscn` | botoes `StyleBoxFlat` rádio 2 / borda 1 | ver `D-07` |

- **UI-01 (MUST)** — nada de escala em UI; 9-patch sempre com as margens do asset (8 px em `panel.png`, 5 px em `slot.png`).
- **UI-02 (MUST)** — grade de 4/8 px para margens, paddings e separação; painel nunca menor que 24 px em nenhuma dimensão (para caber 8+8 de margem sem esmagar o miolo).
- **UI-03 (MUST)** — tipografia: fonte pixel (bitmap ou TTF pixel), sem anti-alias, tamanhos 8 e 16 apenas; `outline_size` 0 em texto claro sobre painel escuro e no máximo 1 quando o texto fica sobre o mundo. Hoje: fonte padrão do engine + 7/8/9 px + outline 2 (`D-06`).
- **UI-04 (MUST)** — hierarquia de texto: `TEXT_GOLD` para título/valor, `TEXT_LIGHT` para corpo, `TEXT_DIM` para secundário, `TEXT_DANGER` para alerta; nunca mais de 2 cores de texto no mesmo painel.
- **UI-05 (MUST)** — contraste mínimo 4,5:1 entre texto e fundo (`#f5e6c8` sobre `#33261a` ≈ 10:1; `#b8aa90` sobre `#33261a` ≈ 6:1; `#6b6258` desabilitado é isento).
- **UI-06 (MUST)** — botões e cartões usam a mesma linguagem do painel (madeira `#7a5432` + bevel `#b18533`/`#5b3c22` + contorno `#2b1f1a`), em 9-patch ou `StyleBoxFlat` coerente; os dois estilos não convivem na mesma tela (`D-07`).
- **UI-07 (MUST)** — todo botão tem 4 estados visuais (normal, hover, pressionado, desabilitado) + foco invisível (`FOCUS_NONE`), como hoje.
- **UI-08 (SHOULD)** — espaço vazio tem uso declarado: estado vazio com ícone/rótulo, ou grade dimensionada para o máximo real (inventário hoje: 126 px usados de 164).
- **UI-09 (MUST)** — barra de vida: fundo `#2b1f1a`, borda `#1c130f`, preenchimento por faixa (`#6fbf4a` > 50%, `#e0b84a` 25–50%, `#d9534f` ≤ 25%) + rótulo numérico sempre visível.
- **UI-10 (MUST)** — chip de elemento usa `ELEM_*` e, a partir de V2, também um ícone (4 glifos) para não depender só da cor.
- **UI-11 (SHOULD)** — painéis de inventário/almas são 2×3 “cartões” quando houver conteúdo; não abrir painel maior que o conteúdo (ou preencher o vazio com informação útil).

### 10.1 Tipografia — padrão V1 (contrato em `scripts/ui/ui_theme.gd`)

| Papel | Constante | Tamanho | Contorno | Cor | Uso hoje |
|---|---|---|---|---|---|
| Título | `ROLE_TITLE` / `FONT_SIZE_TITLE` | 10 | 1 px (`OUTLINE_OVER_WORLD`) | `TEXT_GOLD` | título de cena, nome do monstro no cartão (10) |
| Seção | `ROLE_SECTION` / `FONT_SIZE_SECTION` | 9 | 0 (`OUTLINE_ON_PANEL`) | `TEXT_GOLD` | título de painel (inventário/venda/almas) e botões de ação da batalha (9) |
| Corpo | `ROLE_BODY` / `FONT_SIZE_BODY` | 8 | 0 | `TEXT_LIGHT` | texto comum, valores, botões padrão, contadores do HUD (8) |
| Pequeno | `ROLE_SMALL` / `FONT_SIZE_SMALL` | 7 | 0 | `TEXT_DIM` | descrição, rótulos densos, rodapé (7) |
| HUD | `ROLE_HUD` | 8 | 1 px | `TEXT_GOLD` | texto sobre o mundo (avisos/prompts) |
| Contador de slot | — (`style_slot_count`) | 7 | 2 px (legado `OUTLINE_LEGACY`) | `TEXT_GOLD` | número no slot do inventário (D-06: sai do contorno 2 na V4) |

- **UI-12 (MUST)** — tamanhos só via `UiTheme.FONT_SIZE_*`; nenhum script de UI novo volta a escrever `7/8/9/10` mágico.
- **UI-13 (MUST)** — `outline_size`: `0` sobre painel (`OUTLINE_ON_PANEL`), `1` sobre o mundo (`OUTLINE_OVER_WORLD`),
  `2` **apenas** como legado das cenas atuais (`OUTLINE_LEGACY`, D-06 — some na V4). Cor do contorno = `TEXT_OUTLINE`.
- **UI-14 (MUST)** — fonte: a V1 mantém a **fonte embutida do engine** (Godot 4.8 → `OpenSans_SemiBold.woff2`, sem arquivo
  de fonte no projeto público). A troca por fonte pixel (bitmap ou TTF, licença OFL-1.1 ou CC0, com origem/licença
  documentadas) é entrega da V4 junto com `UI-03`. A V1 fixa tamanhos/contorno/papéis para que a troca não mexa em layout.
- **UI-15 (SHOULD)** — texto que vive sobre o mundo (HUD, avisos, prompts de porteira/caixa) usa contorno 1, não 2.

### 10.2 Tema compartilhado — API de `scripts/ui/ui_theme.gd` (V1)

Todo estilo de interface sai daqui (nada de tabela local repetida em 5 scripts):

| Helper | Para que serve |
|---|---|
| `shared() -> Theme` | instância única do tema; aplicada às raízes de UI (`game_ui.gd::_apply_theme`, `battle_scene.gd`, `battle_test.gd`) |
| `build_theme() -> Theme` | `Button` (4 estados + foco invisível, 8 px), `Label` (8 px, `TEXT_LIGHT`, contorno 0), `PanelContainer`/`Panel` (9-patch `panel.png` margem 8), `ProgressBar` (HP) |
| `style_button(button, font_size, corner_radius)` | aplica os 4 estados + foco invisível (substitui os `_style_button`/`_make_box` locais) |
| `make_button_box(color, corner_radius)` | `StyleBoxFlat` madeira + borda 1 px (`BUTTON_BORDER`), canto 0 (`BUTTON_RADIUS_FLAT`) ou 2 (`BUTTON_RADIUS_ROUNDED`, legado) |
| `card_box(selected, hovered)` | cartão da seleção de monstro (3 fundos + borda 2 px `CARD_BORDER_SELECTED`) |
| `hp_background()` / `hp_fill(ratio)` / `hp_color(ratio)` | barra de vida `HP_*` (UI-09) |
| `style_slot_count(label)` | contador do slot do inventário |
| `panel_stylebox()` | `StyleBoxTexture` do painel 9-patch (margem 8) |
| `label_settings(role)` | `LabelSettings` por papel tipográfico (tabela 10.1) |

- **UI-16 (MUST)** — nenhum script de UI declara `Color("hex")`; cor vem de `Palette`, estilo de `UiTheme`.
- **UI-17 (SHOULD)** — na V1 o tema **não** muda aparência: os helpers reproduzem exatamente os valores anteriores (cantos 0/2
  preservados por tela; contorno 2 preservado). Unificar cantos e contornos é V4 (`D-07`/`D-06`).

## 11. Efeitos visuais (VFX)

Estado V0: **não existe VFX de verdade** — a única animação visual é o Tween de colheita (`farming_field.gd:93`, `modulate:a → 0`, 0,7 s) e o único “efeito” é o mesmo `harvest_carrot.png` para qualquer cultura. Não há `Light2D`, `CanvasModulate`, `AnimationPlayer`, partículas, shader, ou `modulate` em nenhum outro lugar do projeto.

- **FX-01 (MUST)** — todo VFX é pixel art, sem alpha parcial em sprites (>0,5 s), duração ≤ 0,7 s, e nunca cobre o rosto/corpo do ator.
- **FX-02 (MUST)** — VFX de colheita usa o **ícone real do item** colhido (hoje `harvest_carrot.png` fixo — `D-08`); o texto flutuante usa `TEXT_GOLD` com outline 1.
- **FX-03 (MUST)** — planta tem estados de crescimento inequívocos em `crop_stages.png`; o formato atual é **3 estágios × 1 quadro de 16×24** (48×24): semente, crescendo e madura. A passagem para “maduro” acrescenta o fruto com `CARROT_ORANGE` e um realce de 2 px (`CURSOR_BRIGHT`) para leitura a 1×. Se animação de crescimento for aprovada em V5, expandir para N quadros por estágio mantendo 16×24 por quadro e 3 estágios (sem mudar a largura do quadro).
- **FX-04 (SHOULD)** — capim de encontro reage ao jogador (balanço de 1–2 px ou realce) antes de disparar a transição de batalha; dá aviso sem UI.
- **FX-05 (SHOULD)** — transição para batalha: 0,2–0,3 s de “flash” ou `CanvasModulate` breve + fade; nunca corte seco.
- **FX-06 (SHOULD)** — golpes em batalha têm 3 tempos curtos (antecipação 60 ms, impacto 80 ms com tremor de 1–2 px, retorno 120 ms); dano aparece como número flutuante na cor do elemento ou `TEXT_DANGER` para fraqueza.
- **FX-07 (MUST)** — nenhum VFX pode introduzir cor fora da paleta; brilho/“glow” é feito com quadros desenhados (halo de 1 px), não com `modulate` aditivo nem shader.
- **FX-08 (SHOULD)** — sombra de ator e de props é o `PX-08`; `Light2D` só entra se o `CanvasModulate` escurecer a cena (ciclo dia/noite, V6), e nesse caso as luzes também são pixel art.

## 12. Checklist de aceite por etapa (art review)

Rodar em toda etapa V1–V6 e anexar o resultado ao PR:

1. **Paleta** — `tools/audit_palette.gd`: 0 cores fora dos tokens (toda cor de PNG coberta por token ou `MONSTER_ART`);
   total de cores únicas ≤ 128 (alvo) e **nunca acima do baseline vigente** (V1: 251 — `D-16`; o gate da V1 bloqueia
   regressão, não a dívida herdada).
2. **Tokens** — `grep -n 'Color("' scripts/` fora de `ui_theme.gd`/tokens: 0 linhas.
3. **Tamanhos** — todo PNG novo/alterado confere com a tabela da seção 6 (dimensão exata, sem bleed).
4. **Grade** — nenhum nó com `scale != (1,1)` em UI; nenhuma posição fracionária em TileMapLayer.
5. **Contorno** — 3 amostras de sprite ampliadas 4× conferindo PX-03/PX-04.
6. **Leitura** — captura 1× (tela cheia 1280×720) e em miniatura 50%: personagem, criatura e objeto interativo reconhecíveis.
7. **Validadores** — `validate_stage1..7` verdes, exit 0, `FAIL=0`.
8. **Capturas** — `tools/capture_art.gd -- --tag=vN --out=res://docs/art_vN/captures` rodado sem erro, com as 14 cenas
   salvas em `docs/art_vN/captures/` (o `tools/audit_v0_capture.gd` fica como referência congelada da V0).

## 13. Não fazer (anti-padrões)

- ❌ Editar PNG direto no editor ou no Photoshop.
- ❌ Recolorir uma criatura e chamar de nova (MO-08).
- ❌ Introduzir cor nova sem token (PAL-01).
- ❌ `Color("...")` literal em script de UI (PAL-02).
- ❌ Fonte padrão do Godot com tamanho 7/8/9 px e outline 2 (UI-03) — legado aceito na V1 como `OUTLINE_LEGACY`, mas nenhuma arte nova pode adotar.
- ❌ Misturar botão “chapado” (`StyleBoxFlat`) com painel 9-patch na mesma tela (UI-06).
- ❌ Escalar, rotacionar ou aplicar `flip_h` em UI (PX-09/UI-01).
- ❌ Dithering em sprite de mundo (PX-04) ou gradiente suave (proibido em pixel art).
- ❌ Antialiasing, mipmap, blend aditivo ou glow suave (PX-01/FX-07).
- ❌ Deixar a franja do painel comprimida: painel com menos de 16 px de altura (UI-02).
- ❌ Somente o cenário “desenhado” e o resto vazio: assimetria de densidade entre fazenda e floresta (EN-09).

## 14. Referências internas

| Onde | O que contém |
|---|---|
| `scripts/art/palette.gd` | **fonte única de cor (V1)**: 173 tokens (151 canônicos + 22 aliases) em 13 categorias, `CATEGORY_ORDER`, `ALIASES`, `tokens()`, `duplicates_by_value()`, `undocumented_duplicates()` |
| `scripts/ui/ui_theme.gd` | tema compartilhado: `build_theme()`/`shared()`, `style_button`, `make_button_box`, `card_box`, `hp_*`, `style_slot_count`, `panel_stylebox`, `label_settings(role)` e constantes `FONT_SIZE_*`/`OUTLINE_*`/`ROLE_*` |
| `tools/generate_pixel_art.gd` | `POSES` (43–50), `const Palette` (56), `MONSTER_ART` (65–164 — única tabela de cor fora da paleta, V2), `_initialize` (167), builders `_build_*` (196+), `_draw_monster` (1470+) |
| `tools/audit_palette.gd` | CLI da auditoria de paleta (somente leitura; `-- --summary` / `-- --detail`; exit 1 se `FAIL>0`); lógica em `tools/audit_palette_core.gd` |
| `tools/validate_v1.gd` | validador da V1 (129 checagens): paleta, tema, tipografia, pipeline, scripts de UI, tema aplicado e auditoria |
| `tools/capture_art.gd` | capturas de referência por tag (`-- --tag=vN --out=res://docs/art_vN/captures`); o `tools/audit_v0_capture.gd` fica congelado como baseline V0 |
| `docs/art_v1/` | `captures/` (14 PNGs `v1_*`), `logs/` (auditoria, validadores 1–7 + V1, boot, geração, captura, integridade) e `README.md` |
| `tools/generate_resources.gd` | `FOREST_CLEARINGS` (310–316), `FARM_ORIGIN/COLUMNS/ROWS` (376–378), `GRASS_VARIANTS` (245) |
| `scripts/combat/battle_scene.gd` | tokens de UI da batalha (19–38), `_style_button` (307), `_make_button_box` (321) |
| `scripts/ui/monster_selection.gd` | tokens de cartão (18–32) |
| `scenes/ui/hud.tscn` | HUD e `HintLabel` (`#f0d072`, 7 px) |
| `docs/ART_AUDIT.md` | inventário medido, defeitos `D-01`…`D-10`, plano V1–V6 |
| `docs/audit_v0/` | `manifest_before.txt`, `logs/`, `captures/` da auditoria V0 |

— *Fim de `ART_GUIDELINES.md` (v1.1).*







