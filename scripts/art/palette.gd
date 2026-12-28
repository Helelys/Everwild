extends RefCounted
## Paleta central do FarmRPG (Etapa V1 — fonte unica de verdade para cor).
##
## Uso:
##   const Palette := preload("res://scripts/art/palette.gd")
##   var cor := Palette.GRASS_BASE
##
## Regras (ver ART_GUIDELINES.md, PAL-01/PAL-02):
## - Nenhum script pode declarar `Color("hex")` fora deste arquivo. A unica
##   excecao e' a tabela MONSTER_ART em tools/generate_pixel_art.gd (ficha de
##   cada criatura, reformulada na V2).
## - Cada cor distinta e' definida UMA vez (constante canonica). Papeis
##   semanticos que compartilham exatamente o mesmo valor sao aliases
##   (`const ALIAS := CANONICO`) e aparecem em ALIASES; nao existe cor
##   canonica repetida (verificado por tools/validate_v1.gd).
## - Nao existe `class_name` de proposito: o modulo e' consumido por preload,
##   o que funciona em `--headless --script` sem depender do cache de classes
##   globais do editor.
## - Os valores sao preservados verbatim da arte atual (V1 nao repinta nada).
##   As ferramentas tools/audit_palette.gd e tools/validate_v1.gd leem este
##   arquivo para conferir orcamento de cores e literais inline.
##
## Organizacao: uma secao por categoria (CATEGORY_ORDER) + helpers no fim.

# =====================================================================
# Contorno universal (PX-03): a tinta mais escura do jogo.
# =====================================================================
const INK_DARK := Color("2b1f1a")

# =====================================================================
# Grama e vegetacao (fazenda, floresta, flores, capim, cogumelos)
# =====================================================================
const GRASS_BASE := Color("57964a")
const GRASS_LIGHT := Color("69ab59")
const GRASS_DARK := Color("498240")
const LEAF_OUTLINE := Color("1f3320")
const LEAF_DARK := Color("2b5a30")
const LEAF_MID := Color("3f7f3c")
const LEAF_LIGHT := Color("57a04b")
const LEAF_HIGHLIGHT := Color("74bd5c")
const BERRY := Color("c8403c")
# Caule das flores do campo e dos brotos da cultura (promovido de §5.8).
const STEM_GREEN := Color("3f7a35")
# Capim alto decorativo do atlas da fazenda (linha 2, colunas 3-4).
const TALL_GRASS_LIGHT := Color("6fb35a")
const TALL_GRASS_MID := Color("4f9146")
const TALL_GRASS_DARK := Color("3f7a38")
# Flores do campo (linha 2, colunas 0-2) e petala branca suave (flor + pinta
# de cogumelo).
const FLOWER_PINK := Color("e87ba6")
const FLOWER_PINK_CENTER := Color("ffd95e")
const FLOWER_YELLOW := Color("f5d75c")
const FLOWER_YELLOW_CENTER := Color("e08a2c")
const PETAL_WHITE := Color("f5f2e6")
const FLOWER_WHITE_CENTER := Color("f2cf5b")
# Fazenda/floresta: o chip de elemento GRASS pertence a esta familia (MO-01).
const ELEM_GRASS := Color("9be07a")
# Floresta: verdes mais frios e escuros que a fazenda.
const FOREST_GRASS_BASE := Color("3f7d49")
const FOREST_GRASS_LIGHT := Color("4f9157")
const FOREST_GRASS_DARK := Color("356b40")
const FOREST_MOSS_BASE := Color("35684a")
const FOREST_MOSS_LIGHT := Color("437d57")
const FOREST_MOSS_DARK := Color("2b5740")
const FOREST_LITTER_BASE := Color("647a45")
const FOREST_LITTER_LIGHT := Color("7a8c52")
const FOREST_LITTER_DARK := Color("50643a")
const FOREST_LEAF_OUTLINE := Color("142a1a")
const FOREST_LEAF_DEEP := Color("1f4529")
const FOREST_LEAF_DARK := Color("2a5e35")
const FOREST_LEAF_MID := Color("377a42")
const FOREST_LEAF_LIGHT := Color("4f9a52")
const FOREST_LEAF_HIGHLIGHT := Color("74b968")
# Laminas do capim alto/fechado da floresta (linhas 2, colunas 4-5 e 8-15).
const FOREST_BLADE_LIGHT := Color("3f7a46")
const FOREST_BLADE_MID := Color("2f6238")
const FOREST_BLADE_DARK := Color("27522f")
const FOREST_BLADE_HIGHLIGHT := Color("4a8a50")
# Pinheiros: verdes azulados proprios.
const PINE_DEEP := Color("143a31")
const PINE_DARK := Color("1d5044")
const PINE_MID := Color("286b58")
const PINE_LIGHT := Color("3a8a6e")
const PINE_HIGHLIGHT := Color("57a98a")
const PINE_OUTLINE := Color("0f2a24")
# Musgo das pedras da floresta.
const MOSS := Color("4d8a3f")
const MOSS_LIGHT := Color("66a84f")
const MOSS_DARK := Color("376b30")
# Campainha azul e frutinhas azuladas do arbusto da floresta.
const BLUEBELL_MID := Color("7f8fe0")
const BLUEBELL_LIGHT := Color("aebbf5")
const BLUEBELL_DARK := Color("5c6bb8")
const BUSH_BERRY_LIGHT := Color("8f9ce8")
# Folhas secas do folhico da floresta.
const LITTER_LEAF_GOLD := Color("9a8442")
const LITTER_LEAF_RUST := Color("b06a38")
const LITTER_LEAF_BROWN := Color("7d5f30")
# Cogumelos da floresta (o chapeu vermelho usa BERRY e a pinta usa PETAL_WHITE).
const MUSHROOM_STEM := Color("e9e2cf")
const MUSHROOM_STEM_SHADE := Color("b9ad94")
const MUSHROOM_CAP_LIGHT := Color("e86a5c")
const MUSHROOM_CAP_BROWN := Color("8a5a34")
const MUSHROOM_CAP_BROWN_LIGHT := Color("ab7748")

# =====================================================================
# Terra e madeira (chao, canteiro, sementes, madeira das estruturas)
# =====================================================================
const DIRT_BASE := Color("b98f63")
const DIRT_LIGHT := Color("cba277")
const DIRT_DARK := Color("9e7550")
const DIRT_SHADOW := Color("8a6444")
const SOIL_UNPREPARED := Color("a37b53")
const SOIL_UNPREPARED_LIGHT := Color("b28a60")
const SOIL_UNPREPARED_DARK := Color("8f6944")
const SOIL_EDGE := Color("684628")
const SOIL_DRY := Color("7d5535")
const SOIL_DRY_RIDGE := Color("946948")
const SOIL_DRY_FURROW := Color("5f3f28")
const SOIL_WET := Color("4f3626")
const SOIL_WET_RIDGE := Color("624631")
const SOIL_WET_FURROW := Color("3a281c")
const SOIL_WET_SHEEN := Color("7b9bad")
const SEED := Color("f0dca0")
const SEED_DARK := Color("b99a5c")
# Rampa de madeira das estruturas (graveto, caixote de venda, porteira) e do
# aro do painel: UI_FRAME/UI_FRAME_SHADE e BUTTON_NORMAL/BUTTON_PRESSED sao
# aliases desta rampa.
const WOOD_LIGHT := Color("96703f")
const WOOD_MID := Color("7a5432")
const WOOD_SHADE := Color("5b3c22")
const WOOD_DEEP := Color("46301c")
# Variante envelhecida/com musgo da porteira da floresta.
const WOOD_MOSS_LIGHT := Color("75603f")
const WOOD_MOSS_MID := Color("5a4630")
const WOOD_MOSS_SHADE := Color("42331f")
const WOOD_MOSS_DEEP := Color("2f2416")
# Venda e casa do Lauro (2026-12-21): madeira avermelhada, piso claro, lambril
# vinho e tapete. Usadas por tools/interior_art.gd.
const SHOP_PLUM := Color("3a2238")
const SHOP_WOOD_DEEP := Color("5c2c34")
const SHOP_WOOD_DARK := Color("7d4038")
const SHOP_WOOD_MID := Color("a05a3c")
const SHOP_WOOD_LIGHT := Color("c07c48")
const SHOP_FLOOR_DARK := Color("a56e48")
const SHOP_FLOOR_MID := Color("b98350")
const SHOP_FLOOR_LIGHT := Color("d2a05c")
const SHOP_FLOOR_SUN := Color("e6bd74")
const SHOP_WINE := Color("a34a56")
const SHOP_WINE_DARK := Color("74324a")
const SHOP_ROSE := Color("c98a8a")
const SHOP_RUG := Color("b83c55")
const SHOP_RUG_DARK := Color("8a2c4a")
## Tecido roxo das camas e do trono (2026-12-21).
const CLOTH_PURPLE := Color("5c3488")
const TRUNK := Color("6b4a2f")
const TRUNK_LIGHT := Color("855e3b")
const TRUNK_DARK := Color("4f3520")
const FOREST_TRUNK := Color("5a3f2a")
const FOREST_TRUNK_LIGHT := Color("74553a")
const FOREST_TRUNK_DARK := Color("3f2b1c")
# Marrom de casca/couro: botas do personagem (C_BOOT) e base do cogumelo.
const BARK_BROWN := Color("6b4527")

# =====================================================================
# Colheita (cenoura: unica cultura do prototipo)
# =====================================================================
const CARROT_ORANGE := Color("e58a2e")
const CARROT_LIGHT := Color("f7b45a")
const CARROT_DARK := Color("b9641f")

# =====================================================================
# Pedra (rochas, pedrinhas do chao; areia/pedra = ancora NORMAL, MO-02)
# =====================================================================
const ROCK_MID := Color("8d939b")
const ROCK_LIGHT := Color("b0b6bd")
const ROCK_DARK := Color("6d737b")
const ROCK_OUTLINE := Color("34383d")
# Pedras V2 (2026-12-21): tons da imagem de referencia (tools/rock_art.gd).
const ROCK_WARM_MID := Color("857c7e")
const ROCK_WARM_LIGHT := Color("aca3a0")
const ROCK_SAND_DARK := Color("917666")
const ROCK_SAND_LIGHT := Color("d3b59c")
const ROCK_VIOLET_DEEP := Color("514055")
const ROCK_VIOLET_DARK := Color("715d73")
const ROCK_VIOLET_MID := Color("937c91")
const ROCK_VIOLET_LIGHT := Color("bba6b5")
const ROCK_SLATE_DEEP := Color("424c60")
const ROCK_RUST_DARK := Color("875c4d")
const ROCK_RUST_MID := Color("b07f65")
# Minerios das cavernas (2026-12-21): tons vivos da esmeralda e da obsidiana.
const ORE_EMERALD_DARK := Color("0b8251")
const ORE_EMERALD_MID := Color("0cb258")
const ORE_EMERALD_LIGHT := Color("34dc79")
const ORE_VIOLET_DARK := Color("5124a3")
const ORE_VIOLET_MID := Color("8b47e8")
# Paredoes da fazenda e da cidade (2026-12-21): tons da imagem de referencia
# (tools/cliff_art.gd).
const CLIFF_OUTLINE := Color("0b0e1c")
const CLIFF_DEEP := Color("1b2643")
const CLIFF_DARK := Color("394263")
const CLIFF_MID := Color("555c79")
const CLIFF_LIGHT := Color("757a90")
const PEBBLE := Color("9a948c")
# Pedrinhas decorativas do atlas da fazenda (linha 2, colunas 5-6). Valores
# proximos de PEBBLE (diferem em 1/255): preservados, nao unificar na V1.
const PEBBLE_TILE_MID := Color("99948c")
const PEBBLE_TILE_LIGHT := Color("b9b4ab")
const PEBBLE_TILE_DARK := Color("736e67")
# Chip de elemento NORMAL (areia/pedra).
const ELEM_NORMAL := Color("d9cbb0")

# =====================================================================
# Agua (brilho de solo molhado e chip de elemento WATER)
# =====================================================================
const WET_GLINT := Color("a9c7d6")
const ELEM_WATER := Color("7cc8ff")

# =====================================================================
# Fogo (chip de elemento FIRE; rampas das criaturas de fogo ficam em
# MONSTER_ART no gerador ate a V2)
# =====================================================================
const ELEM_FIRE := Color("ff9a6b")

# =====================================================================
# Destaques (rampa de ouro, cursor de plantio, rubi de alma, moeda)
# =====================================================================
const GOLD_BRIGHT := Color("ffe680")
const GOLD := Color("d9ae4c")
const GOLD_SHADE := Color("b18533")
const GOLD_LIGHT := Color("f0d072")
const GOLD_AMBER := Color("d9a83e")
const CURSOR_BRIGHT := GOLD_BRIGHT
const CURSOR_DARK := GOLD_AMBER
const CURSOR_OUTLINE := Color("3a2a12")
# Preenchimento translucido do cursor do canteiro (alpha 0.10).
const CURSOR_GLOW := Color(1.0, 0.95, 0.6, 0.10)
const RUBY_BODY := Color("c8324a")
const RUBY_LIGHT := Color("ff6b7a")
const RUBY_HIGHLIGHT := Color("ffd0d8")
const RUBY_SHADE := Color("7e1c36")

# =====================================================================
# Interface (imagens 9-patch, icones, fundos de cena)
# =====================================================================
const UI_FRAME_DARK := INK_DARK
const UI_FRAME := WOOD_MID
const UI_FRAME_LIGHT := GOLD_SHADE
const UI_FRAME_SHADE := WOOD_SHADE
const UI_FILL := Color("33261a")
const UI_FILL_DITHER := Color("2c2116")
const UI_GOLD := GOLD
const UI_SLOT_BG := Color("241a12")
const UI_SLOT_BEVEL_DARK := Color("17100b")
const UI_SLOT_BEVEL_LIGHT := Color("4a3624")
# Fundos de cena e vinheta das telas sobrepostas. Hoje vivem como literal nos
# .tscn (monster_selection, battle_scene, battle_test); migram para o tema na V4.
const UI_SCRIM := Color(0.07, 0.10, 0.08, 0.94)
const UI_BACKDROP := Color(0.0627451, 0.0901961, 0.0705882, 1.0)
const UI_BACKDROP_GROUND := Color(0.109804, 0.160784, 0.101961, 1.0)
# HUD do mundo (reforma da HUD, 2026-12-19): plaquinhas de pergaminho com
# moldura de madeira. Papel claro + texto marrom escuro = contraste alto sobre
# a grama, sem contorno no texto.
const HUD_PAPER_LIGHT := Color("fff3d6")
const HUD_PAPER := Color("f2dfb4")
const HUD_PAPER_SHADE := Color("d9bf8c")
const HUD_INK := Color("4a2f1c")

# =====================================================================
# Texto
# =====================================================================
const TEXT_LIGHT := Color("f5e6c8")
const TEXT_GOLD := GOLD_BRIGHT
const TEXT_DIM := Color("b8aa90")
const TEXT_DANGER := Color("ff8a7a")
const TEXT_DISABLED := Color("6b6258")
const TEXT_OUTLINE := INK_DARK

# =====================================================================
# Estados de interacao (botoes, cartoes, barra de vida — UI-06/UI-07/UI-09)
# =====================================================================
const BUTTON_NORMAL := WOOD_MID
const BUTTON_HOVER := WOOD_LIGHT
const BUTTON_PRESSED := WOOD_SHADE
const BUTTON_DISABLED := Color("4a3a2a")
const BUTTON_BORDER := INK_DARK
const CARD_BG := Color("4a3728")
const CARD_BG_HOVER := Color("5c4429")
const CARD_BG_SELECTED := Color("6b4f33")
const CARD_BORDER := INK_DARK
const CARD_BORDER_SELECTED := GOLD_BRIGHT
const HP_BG := INK_DARK
const HP_BORDER := Color("1c130f")
const HP_HIGH := Color("6fbf4a")
const HP_MID := Color("e0b84a")
const HP_LOW := Color("d9534f")

# =====================================================================
# Efeitos visuais (sombras; VFX novos entram aqui a partir da V5)
# =====================================================================
# Faixa de sombra opaca na base do capim fechado da floresta.
const SHADOW_CANOPY := Color("244a2c")
# Tinta da sombra de copa (canopy_shadow.png); o alpha varia por pixel.
const SHADOW_CANOPY_TINT := Color(0.04, 0.10, 0.06, 1.0)

# =====================================================================
# Personagem (C_*; chapéu de palha usa a rampa de ouro e as botas BARK_BROWN)
# =====================================================================
const C_OUTLINE := INK_DARK
const C_EYE := INK_DARK
const C_STRAW_LIGHT := GOLD_LIGHT
const C_STRAW := GOLD
const C_STRAW_DARK := GOLD_SHADE
const C_BAND := Color("a34e2c")
const C_HAIR := Color("6d4527")
const C_HAIR_DARK := Color("52321c")
const C_SKIN := Color("f3cba3")
const C_SKIN_SHADE := Color("d8a67c")
const C_SHIRT := Color("7bb0e0")
const C_OVERALL := Color("3d68a8")
const C_OVERALL_SHADE := Color("2f5088")
const C_OVERALL_LIGHT := Color("6f9bd6")
const C_BOOT := BARK_BROWN
const C_BOOT_DARK := Color("48301b")

# --- Protagonista (2026-12-27): 5 tons por opcao da criacao de personagem, do
# escuro (_1) ao claro (_5), iguais a OPCOES de art_src/characters/novo/
# protagonista.mjs. A primeira opcao de cada grupo esta' pintada nas folhas e o
# shader palette_swap troca os tons um a um (PlayerLook.OPTIONS).
const HERO_SKIN_CLARA_1 := Color("7d3f49")
const HERO_SKIN_CLARA_2 := Color("96504f")
const HERO_SKIN_CLARA_3 := Color("b7645a")
const HERO_SKIN_CLARA_4 := Color("d98f69")
const HERO_SKIN_CLARA_5 := Color("efb484")
const HERO_SKIN_MORENA_CLARA_1 := Color("673543")
const HERO_SKIN_MORENA_CLARA_2 := Color("844644")
const HERO_SKIN_MORENA_CLARA_3 := Color("9c5850")
const HERO_SKIN_MORENA_CLARA_4 := Color("c17d59")
const HERO_SKIN_MORENA_CLARA_5 := Color("dda06f")
const HERO_SKIN_MORENA_1 := Color("52293a")
const HERO_SKIN_MORENA_2 := Color("6b3538")
const HERO_SKIN_MORENA_3 := Color("7f4641")
const HERO_SKIN_MORENA_4 := Color("a66549")
const HERO_SKIN_MORENA_5 := Color("c58458")
const HERO_SKIN_ESCURA_1 := Color("3d2230")
const HERO_SKIN_ESCURA_2 := Color("4f2831")
const HERO_SKIN_ESCURA_3 := Color("613739")
const HERO_SKIN_ESCURA_4 := Color("825042")
const HERO_SKIN_ESCURA_5 := Color("a06b50")
const HERO_SKIN_RETINTA_1 := Color("2c1a2a")
const HERO_SKIN_RETINTA_2 := Color("3a1f2c")
const HERO_SKIN_RETINTA_3 := Color("472833")
const HERO_SKIN_RETINTA_4 := Color("623a38")
const HERO_SKIN_RETINTA_5 := Color("7d4f42")
const HERO_HAIR_CASTANHO_1 := Color("2a1524")
const HERO_HAIR_CASTANHO_2 := Color("3b1f2c")
const HERO_HAIR_CASTANHO_3 := Color("6a3231")
const HERO_HAIR_CASTANHO_4 := Color("944936")
const HERO_HAIR_CASTANHO_5 := Color("bd6d42")
const HERO_HAIR_PRETO_1 := Color("14111d")
const HERO_HAIR_PRETO_2 := Color("1f1b2b")
const HERO_HAIR_PRETO_3 := Color("2e2a3c")
const HERO_HAIR_PRETO_4 := Color("433f54")
const HERO_HAIR_PRETO_5 := Color("625f74")
const HERO_HAIR_LOIRO_1 := Color("5f3b2c")
const HERO_HAIR_LOIRO_2 := Color("94683a")
const HERO_HAIR_LOIRO_3 := Color("bf9450")
const HERO_HAIR_LOIRO_4 := Color("dbb972")
const HERO_HAIR_LOIRO_5 := Color("f0dca4")
const HERO_HAIR_RUIVO_1 := Color("5a2826")
const HERO_HAIR_RUIVO_2 := Color("8f452d")
const HERO_HAIR_RUIVO_3 := Color("bd6a38")
const HERO_HAIR_RUIVO_4 := Color("db9050")
const HERO_HAIR_RUIVO_5 := Color("efb878")
const HERO_HAIR_GRISALHO_1 := Color("454a5e")
const HERO_HAIR_GRISALHO_2 := Color("6b7186")
const HERO_HAIR_GRISALHO_3 := Color("949bab")
const HERO_HAIR_GRISALHO_4 := Color("b8bec8")
const HERO_HAIR_GRISALHO_5 := Color("dadddd")
const HERO_HAIR_ROSA_1 := Color("4d2140")
const HERO_HAIR_ROSA_2 := Color("7d3557")
const HERO_HAIR_ROSA_3 := Color("a94f70")
const HERO_HAIR_ROSA_4 := Color("cc7089")
const HERO_HAIR_ROSA_5 := Color("e59aa4")
const HERO_HAIR_AZUL_1 := Color("1f2a4a")
const HERO_HAIR_AZUL_2 := Color("304a73")
const HERO_HAIR_AZUL_3 := Color("466a92")
const HERO_HAIR_AZUL_4 := Color("6690ae")
const HERO_HAIR_AZUL_5 := Color("94b6c4")
const HERO_HAIR_ROXO_1 := Color("2f2247")
const HERO_HAIR_ROXO_2 := Color("4b3766")
const HERO_HAIR_ROXO_3 := Color("6a5187")
const HERO_HAIR_ROXO_4 := Color("8b71a3")
const HERO_HAIR_ROXO_5 := Color("b19bbd")
const HERO_SHIRT_VERMELHA_1 := Color("442734")
const HERO_SHIRT_VERMELHA_2 := Color("6c3942")
const HERO_SHIRT_VERMELHA_3 := Color("904645")
const HERO_SHIRT_VERMELHA_4 := Color("ad4c44")
const HERO_SHIRT_VERMELHA_5 := Color("b6726b")
const HERO_SHIRT_VERDE_1 := Color("30363b")
const HERO_SHIRT_VERDE_2 := Color("455550")
const HERO_SHIRT_VERDE_3 := Color("55715b")
const HERO_SHIRT_VERDE_4 := Color("5f8560")
const HERO_SHIRT_VERDE_5 := Color("7c9d80")
const HERO_SHIRT_AMARELA_1 := Color("4d3d36")
const HERO_SHIRT_AMARELA_2 := Color("7d6246")
const HERO_SHIRT_AMARELA_3 := Color("aa854c")
const HERO_SHIRT_AMARELA_4 := Color("cf9f4c")
const HERO_SHIRT_AMARELA_5 := Color("cfb071")
const HERO_SHIRT_AZUL_1 := Color("2f344b")
const HERO_SHIRT_AZUL_2 := Color("44526e")
const HERO_SHIRT_AZUL_3 := Color("536c88")
const HERO_SHIRT_AZUL_4 := Color("5d7f9c")
const HERO_SHIRT_AZUL_5 := Color("7b98ac")
const HERO_SHIRT_BRANCA_1 := Color("4f4a55")
const HERO_SHIRT_BRANCA_2 := Color("827c82")
const HERO_SHIRT_BRANCA_3 := Color("b1aba7")
const HERO_SHIRT_BRANCA_4 := Color("d9d2c4")
const HERO_SHIRT_BRANCA_5 := Color("d4d9cf")
const HERO_SHIRT_ROSA_1 := Color("493345")
const HERO_SHIRT_ROSA_2 := Color("765064")
const HERO_SHIRT_ROSA_3 := Color("a06879")
const HERO_SHIRT_ROSA_4 := Color("c27a88")
const HERO_SHIRT_ROSA_5 := Color("c5959d")
const HERO_SHIRT_LARANJA_1 := Color("4b3535")
const HERO_SHIRT_LARANJA_2 := Color("7a5344")
const HERO_SHIRT_LARANJA_3 := SHOP_FLOOR_DARK
const HERO_SHIRT_LARANJA_4 := Color("c98148")
const HERO_SHIRT_LARANJA_5 := Color("cb9a6e")
const HERO_SHIRT_ROXA_1 := Color("382e4a")
const HERO_SHIRT_ROXA_2 := Color("55466d")
const HERO_SHIRT_ROXA_3 := Color("6d5986")
const HERO_SHIRT_ROXA_4 := Color("7f6699")
const HERO_SHIRT_ROXA_5 := Color("9486aa")
const HERO_PANTS_JEANS_1 := Color("2c2f45")
const HERO_PANTS_JEANS_2 := Color("3d4963")
const HERO_PANTS_JEANS_3 := Color("495e78")
const HERO_PANTS_JEANS_4 := Color("506c86")
const HERO_PANTS_JEANS_5 := Color("718a9c")
const HERO_PANTS_MARROM_1 := Color("372b35")
const HERO_PANTS_MARROM_2 := Color("544144")
const HERO_PANTS_MARROM_3 := Color("6b5248")
const HERO_PANTS_MARROM_4 := Color("7d5c48")
const HERO_PANTS_MARROM_5 := Color("927e6e")
const HERO_PANTS_VERDE_1 := Color("2d3139")
const HERO_PANTS_VERDE_2 := Color("404c4c")
const HERO_PANTS_VERDE_3 := Color("4d6255")
const HERO_PANTS_VERDE_4 := Color("557258")
const HERO_PANTS_VERDE_5 := Color("758f7a")
const HERO_PANTS_CINZA_1 := Color("393749")
const HERO_PANTS_CINZA_2 := Color("57586b")
const HERO_PANTS_CINZA_3 := Color("707584")
const HERO_PANTS_CINZA_4 := Color("838a96")
const HERO_PANTS_CINZA_5 := Color("97a0a8")
const HERO_PANTS_GRAFITE_1 := Color("2b293c")
const HERO_PANTS_GRAFITE_2 := Color("3b3c52")
const HERO_PANTS_GRAFITE_3 := Color("464a5e")
const HERO_PANTS_GRAFITE_4 := Color("4c5264")
const HERO_PANTS_GRAFITE_5 := Color("6e7783")
const HERO_PANTS_VERMELHA_1 := Color("3d2635")
const HERO_PANTS_VERMELHA_2 := Color("5f3645")
const HERO_PANTS_VERMELHA_3 := Color("7d424a")
const HERO_PANTS_VERMELHA_4 := Color("94474a")
const HERO_PANTS_VERMELHA_5 := Color("a36f6f")
const HERO_PANTS_ROXA_1 := Color("332944")
const HERO_PANTS_ROXA_2 := Color("4a3d62")
const HERO_PANTS_ROXA_3 := Color("5d4c75")
const HERO_PANTS_ROXA_4 := Color("6a5583")
const HERO_PANTS_ROXA_5 := Color("84799a")

# --- Tela inicial (2026-12-20): ceu de crepusculo, aurora, montanhas, lago e
# os botoes do menu. Usadas so' pela arte da tela inicial (art_src/scenery/title.mjs).
const TITLE_SKY_TOP := Color("121838")
const TITLE_SKY_HIGH := Color("1c2655")
const TITLE_SKY_MID := Color("2b3b78")
const TITLE_SKY_LOW := Color("46559a")
const TITLE_HORIZON := Color("8670b4")
const TITLE_HORIZON_GLOW := Color("e3a3c0")
const TITLE_AURORA := Color("66e6c8")
const TITLE_AURORA_DIM := Color("3a9c9e")
const TITLE_MOUNT_FAR := Color("363a72")
const TITLE_MOUNT_FAR_LIGHT := Color("595ea0")
const TITLE_SNOW := Color("c8d3f4")
const TITLE_MOUNT_MID := Color("233a63")
const TITLE_MOUNT_MID_LIGHT := Color("33547e")
const TITLE_WATER := Color("3d6aad")
const TITLE_WATER_DARK := Color("243f78")
const TITLE_BUTTON := Color("1b2246")
const TITLE_BUTTON_HOVER := Color("2b3a73")
const TITLE_BUTTON_EDGE := Color("0d1128")

# =====================================================================
# Metadados e helpers (leitura; usados por tools/audit_palette.gd e
# tools/validate_v1.gd)
# =====================================================================

## Ordem das categorias (usada no relatorio de auditoria).
const CATEGORY_ORDER: Array[String] = [
	"Contorno",
	"Grama e vegetação",
	"Terra e madeira",
	"Colheita",
	"Pedra",
	"Água",
	"Fogo",
	"Destaques",
	"Interface",
	"Texto",
	"Estados de interação",
	"Efeitos visuais",
	"Personagem",
	"Tela inicial",
]

## Aliases semanticos: nome do alias -> nome da constante canonica. Cada alias
## tem exatamente o mesmo valor da canonica; nao ha duas canonicas com o mesmo
## valor (verificado por tools/validate_v1.gd).
const ALIASES: Dictionary = {
	"HERO_SHIRT_LARANJA_3": "SHOP_FLOOR_DARK",
	"UI_FRAME_DARK": "INK_DARK",
	"UI_FRAME": "WOOD_MID",
	"UI_FRAME_LIGHT": "GOLD_SHADE",
	"UI_FRAME_SHADE": "WOOD_SHADE",
	"UI_GOLD": "GOLD",
	"TEXT_GOLD": "GOLD_BRIGHT",
	"TEXT_OUTLINE": "INK_DARK",
	"BUTTON_NORMAL": "WOOD_MID",
	"BUTTON_HOVER": "WOOD_LIGHT",
	"BUTTON_PRESSED": "WOOD_SHADE",
	"BUTTON_BORDER": "INK_DARK",
	"CARD_BORDER": "INK_DARK",
	"CARD_BORDER_SELECTED": "GOLD_BRIGHT",
	"HP_BG": "INK_DARK",
	"CURSOR_BRIGHT": "GOLD_BRIGHT",
	"CURSOR_DARK": "GOLD_AMBER",
	"C_OUTLINE": "INK_DARK",
	"C_EYE": "INK_DARK",
	"C_STRAW_LIGHT": "GOLD_LIGHT",
	"C_STRAW": "GOLD",
	"C_STRAW_DARK": "GOLD_SHADE",
	"C_BOOT": "BARK_BROWN",
}

static var _flat_tokens: Dictionary = {}


## Tokens agrupados por categoria: { categoria: { NOME: Color } }.
static func grouped_tokens() -> Dictionary:
	return {
		"Contorno": {
			"INK_DARK": INK_DARK,
		},
		"Grama e vegetação": {
			"GRASS_BASE": GRASS_BASE,
			"GRASS_LIGHT": GRASS_LIGHT,
			"GRASS_DARK": GRASS_DARK,
			"LEAF_OUTLINE": LEAF_OUTLINE,
			"LEAF_DARK": LEAF_DARK,
			"LEAF_MID": LEAF_MID,
			"LEAF_LIGHT": LEAF_LIGHT,
			"LEAF_HIGHLIGHT": LEAF_HIGHLIGHT,
			"BERRY": BERRY,
			"STEM_GREEN": STEM_GREEN,
			"TALL_GRASS_LIGHT": TALL_GRASS_LIGHT,
			"TALL_GRASS_MID": TALL_GRASS_MID,
			"TALL_GRASS_DARK": TALL_GRASS_DARK,
			"FLOWER_PINK": FLOWER_PINK,
			"FLOWER_PINK_CENTER": FLOWER_PINK_CENTER,
			"FLOWER_YELLOW": FLOWER_YELLOW,
			"FLOWER_YELLOW_CENTER": FLOWER_YELLOW_CENTER,
			"PETAL_WHITE": PETAL_WHITE,
			"FLOWER_WHITE_CENTER": FLOWER_WHITE_CENTER,
			"ELEM_GRASS": ELEM_GRASS,
			"FOREST_GRASS_BASE": FOREST_GRASS_BASE,
			"FOREST_GRASS_LIGHT": FOREST_GRASS_LIGHT,
			"FOREST_GRASS_DARK": FOREST_GRASS_DARK,
			"FOREST_MOSS_BASE": FOREST_MOSS_BASE,
			"FOREST_MOSS_LIGHT": FOREST_MOSS_LIGHT,
			"FOREST_MOSS_DARK": FOREST_MOSS_DARK,
			"FOREST_LITTER_BASE": FOREST_LITTER_BASE,
			"FOREST_LITTER_LIGHT": FOREST_LITTER_LIGHT,
			"FOREST_LITTER_DARK": FOREST_LITTER_DARK,
			"FOREST_LEAF_OUTLINE": FOREST_LEAF_OUTLINE,
			"FOREST_LEAF_DEEP": FOREST_LEAF_DEEP,
			"FOREST_LEAF_DARK": FOREST_LEAF_DARK,
			"FOREST_LEAF_MID": FOREST_LEAF_MID,
			"FOREST_LEAF_LIGHT": FOREST_LEAF_LIGHT,
			"FOREST_LEAF_HIGHLIGHT": FOREST_LEAF_HIGHLIGHT,
			"FOREST_BLADE_LIGHT": FOREST_BLADE_LIGHT,
			"FOREST_BLADE_MID": FOREST_BLADE_MID,
			"FOREST_BLADE_DARK": FOREST_BLADE_DARK,
			"FOREST_BLADE_HIGHLIGHT": FOREST_BLADE_HIGHLIGHT,
			"PINE_DEEP": PINE_DEEP,
			"PINE_DARK": PINE_DARK,
			"PINE_MID": PINE_MID,
			"PINE_LIGHT": PINE_LIGHT,
			"PINE_HIGHLIGHT": PINE_HIGHLIGHT,
			"PINE_OUTLINE": PINE_OUTLINE,
			"MOSS": MOSS,
			"MOSS_LIGHT": MOSS_LIGHT,
			"MOSS_DARK": MOSS_DARK,
			"BLUEBELL_MID": BLUEBELL_MID,
			"BLUEBELL_LIGHT": BLUEBELL_LIGHT,
			"BLUEBELL_DARK": BLUEBELL_DARK,
			"BUSH_BERRY_LIGHT": BUSH_BERRY_LIGHT,
			"LITTER_LEAF_GOLD": LITTER_LEAF_GOLD,
			"LITTER_LEAF_RUST": LITTER_LEAF_RUST,
			"LITTER_LEAF_BROWN": LITTER_LEAF_BROWN,
			"MUSHROOM_STEM": MUSHROOM_STEM,
			"MUSHROOM_STEM_SHADE": MUSHROOM_STEM_SHADE,
			"MUSHROOM_CAP_LIGHT": MUSHROOM_CAP_LIGHT,
			"MUSHROOM_CAP_BROWN": MUSHROOM_CAP_BROWN,
			"MUSHROOM_CAP_BROWN_LIGHT": MUSHROOM_CAP_BROWN_LIGHT,
		},
		"Terra e madeira": {
			"DIRT_BASE": DIRT_BASE,
			"DIRT_LIGHT": DIRT_LIGHT,
			"DIRT_DARK": DIRT_DARK,
			"DIRT_SHADOW": DIRT_SHADOW,
			"SOIL_UNPREPARED": SOIL_UNPREPARED,
			"SOIL_UNPREPARED_LIGHT": SOIL_UNPREPARED_LIGHT,
			"SOIL_UNPREPARED_DARK": SOIL_UNPREPARED_DARK,
			"SOIL_EDGE": SOIL_EDGE,
			"SOIL_DRY": SOIL_DRY,
			"SOIL_DRY_RIDGE": SOIL_DRY_RIDGE,
			"SOIL_DRY_FURROW": SOIL_DRY_FURROW,
			"SOIL_WET": SOIL_WET,
			"SOIL_WET_RIDGE": SOIL_WET_RIDGE,
			"SOIL_WET_FURROW": SOIL_WET_FURROW,
			"SOIL_WET_SHEEN": SOIL_WET_SHEEN,
			"SEED": SEED,
			"SEED_DARK": SEED_DARK,
			"WOOD_LIGHT": WOOD_LIGHT,
			"WOOD_MID": WOOD_MID,
			"WOOD_SHADE": WOOD_SHADE,
			"WOOD_DEEP": WOOD_DEEP,
			"WOOD_MOSS_LIGHT": WOOD_MOSS_LIGHT,
			"WOOD_MOSS_MID": WOOD_MOSS_MID,
			"WOOD_MOSS_SHADE": WOOD_MOSS_SHADE,
			"WOOD_MOSS_DEEP": WOOD_MOSS_DEEP,
			"SHOP_PLUM": SHOP_PLUM,
			"SHOP_WOOD_DEEP": SHOP_WOOD_DEEP,
			"SHOP_WOOD_DARK": SHOP_WOOD_DARK,
			"SHOP_WOOD_MID": SHOP_WOOD_MID,
			"SHOP_WOOD_LIGHT": SHOP_WOOD_LIGHT,
			"SHOP_FLOOR_DARK": SHOP_FLOOR_DARK,
			"SHOP_FLOOR_MID": SHOP_FLOOR_MID,
			"SHOP_FLOOR_LIGHT": SHOP_FLOOR_LIGHT,
			"SHOP_FLOOR_SUN": SHOP_FLOOR_SUN,
			"SHOP_WINE": SHOP_WINE,
			"SHOP_WINE_DARK": SHOP_WINE_DARK,
			"SHOP_ROSE": SHOP_ROSE,
			"SHOP_RUG": SHOP_RUG,
			"SHOP_RUG_DARK": SHOP_RUG_DARK,
			"CLOTH_PURPLE": CLOTH_PURPLE,
			"TRUNK": TRUNK,
			"TRUNK_LIGHT": TRUNK_LIGHT,
			"TRUNK_DARK": TRUNK_DARK,
			"FOREST_TRUNK": FOREST_TRUNK,
			"FOREST_TRUNK_LIGHT": FOREST_TRUNK_LIGHT,
			"FOREST_TRUNK_DARK": FOREST_TRUNK_DARK,
			"BARK_BROWN": BARK_BROWN,
		},
		"Colheita": {
			"CARROT_ORANGE": CARROT_ORANGE,
			"CARROT_LIGHT": CARROT_LIGHT,
			"CARROT_DARK": CARROT_DARK,
		},
		"Pedra": {
			"ROCK_MID": ROCK_MID,
			"ROCK_LIGHT": ROCK_LIGHT,
			"ROCK_DARK": ROCK_DARK,
			"ROCK_OUTLINE": ROCK_OUTLINE,
			"ROCK_WARM_MID": ROCK_WARM_MID,
			"ROCK_WARM_LIGHT": ROCK_WARM_LIGHT,
			"ROCK_SAND_DARK": ROCK_SAND_DARK,
			"ROCK_SAND_LIGHT": ROCK_SAND_LIGHT,
			"ROCK_VIOLET_DEEP": ROCK_VIOLET_DEEP,
			"ROCK_VIOLET_DARK": ROCK_VIOLET_DARK,
			"ROCK_VIOLET_MID": ROCK_VIOLET_MID,
			"ROCK_VIOLET_LIGHT": ROCK_VIOLET_LIGHT,
			"ROCK_SLATE_DEEP": ROCK_SLATE_DEEP,
			"ROCK_RUST_DARK": ROCK_RUST_DARK,
			"ROCK_RUST_MID": ROCK_RUST_MID,
			"ORE_EMERALD_DARK": ORE_EMERALD_DARK,
			"ORE_EMERALD_MID": ORE_EMERALD_MID,
			"ORE_EMERALD_LIGHT": ORE_EMERALD_LIGHT,
			"ORE_VIOLET_DARK": ORE_VIOLET_DARK,
			"ORE_VIOLET_MID": ORE_VIOLET_MID,
			"CLIFF_OUTLINE": CLIFF_OUTLINE,
			"CLIFF_DEEP": CLIFF_DEEP,
			"CLIFF_DARK": CLIFF_DARK,
			"CLIFF_MID": CLIFF_MID,
			"CLIFF_LIGHT": CLIFF_LIGHT,
			"PEBBLE": PEBBLE,
			"PEBBLE_TILE_MID": PEBBLE_TILE_MID,
			"PEBBLE_TILE_LIGHT": PEBBLE_TILE_LIGHT,
			"PEBBLE_TILE_DARK": PEBBLE_TILE_DARK,
			"ELEM_NORMAL": ELEM_NORMAL,
		},
		"Água": {
			"WET_GLINT": WET_GLINT,
			"ELEM_WATER": ELEM_WATER,
		},
		"Fogo": {
			"ELEM_FIRE": ELEM_FIRE,
		},
		"Destaques": {
			"GOLD_BRIGHT": GOLD_BRIGHT,
			"GOLD": GOLD,
			"GOLD_SHADE": GOLD_SHADE,
			"GOLD_LIGHT": GOLD_LIGHT,
			"GOLD_AMBER": GOLD_AMBER,
			"CURSOR_BRIGHT": CURSOR_BRIGHT,
			"CURSOR_DARK": CURSOR_DARK,
			"CURSOR_OUTLINE": CURSOR_OUTLINE,
			"CURSOR_GLOW": CURSOR_GLOW,
			"RUBY_BODY": RUBY_BODY,
			"RUBY_LIGHT": RUBY_LIGHT,
			"RUBY_HIGHLIGHT": RUBY_HIGHLIGHT,
			"RUBY_SHADE": RUBY_SHADE,
		},
		"Interface": {
			"UI_FRAME_DARK": UI_FRAME_DARK,
			"UI_FRAME": UI_FRAME,
			"UI_FRAME_LIGHT": UI_FRAME_LIGHT,
			"UI_FRAME_SHADE": UI_FRAME_SHADE,
			"UI_FILL": UI_FILL,
			"UI_FILL_DITHER": UI_FILL_DITHER,
			"UI_GOLD": UI_GOLD,
			"UI_SLOT_BG": UI_SLOT_BG,
			"UI_SLOT_BEVEL_DARK": UI_SLOT_BEVEL_DARK,
			"UI_SLOT_BEVEL_LIGHT": UI_SLOT_BEVEL_LIGHT,
			"UI_SCRIM": UI_SCRIM,
			"UI_BACKDROP": UI_BACKDROP,
			"UI_BACKDROP_GROUND": UI_BACKDROP_GROUND,
			"HUD_PAPER_LIGHT": HUD_PAPER_LIGHT,
			"HUD_PAPER": HUD_PAPER,
			"HUD_PAPER_SHADE": HUD_PAPER_SHADE,
			"HUD_INK": HUD_INK,
		},
		"Texto": {
			"TEXT_LIGHT": TEXT_LIGHT,
			"TEXT_GOLD": TEXT_GOLD,
			"TEXT_DIM": TEXT_DIM,
			"TEXT_DANGER": TEXT_DANGER,
			"TEXT_DISABLED": TEXT_DISABLED,
			"TEXT_OUTLINE": TEXT_OUTLINE,
		},
		"Estados de interação": {
			"BUTTON_NORMAL": BUTTON_NORMAL,
			"BUTTON_HOVER": BUTTON_HOVER,
			"BUTTON_PRESSED": BUTTON_PRESSED,
			"BUTTON_DISABLED": BUTTON_DISABLED,
			"BUTTON_BORDER": BUTTON_BORDER,
			"CARD_BG": CARD_BG,
			"CARD_BG_HOVER": CARD_BG_HOVER,
			"CARD_BG_SELECTED": CARD_BG_SELECTED,
			"CARD_BORDER": CARD_BORDER,
			"CARD_BORDER_SELECTED": CARD_BORDER_SELECTED,
			"HP_BG": HP_BG,
			"HP_BORDER": HP_BORDER,
			"HP_HIGH": HP_HIGH,
			"HP_MID": HP_MID,
			"HP_LOW": HP_LOW,
		},
		"Efeitos visuais": {
			"SHADOW_CANOPY": SHADOW_CANOPY,
			"SHADOW_CANOPY_TINT": SHADOW_CANOPY_TINT,
		},
		"Personagem": {
			"C_OUTLINE": C_OUTLINE,
			"C_EYE": C_EYE,
			"C_STRAW_LIGHT": C_STRAW_LIGHT,
			"C_STRAW": C_STRAW,
			"C_STRAW_DARK": C_STRAW_DARK,
			"C_BAND": C_BAND,
			"C_HAIR": C_HAIR,
			"C_HAIR_DARK": C_HAIR_DARK,
			"C_SKIN": C_SKIN,
			"C_SKIN_SHADE": C_SKIN_SHADE,
			"C_SHIRT": C_SHIRT,
			"C_OVERALL": C_OVERALL,
			"C_OVERALL_SHADE": C_OVERALL_SHADE,
			"C_OVERALL_LIGHT": C_OVERALL_LIGHT,
			"C_BOOT": C_BOOT,
			"C_BOOT_DARK": C_BOOT_DARK,
			"HERO_SKIN_CLARA_1": HERO_SKIN_CLARA_1,
			"HERO_SKIN_CLARA_2": HERO_SKIN_CLARA_2,
			"HERO_SKIN_CLARA_3": HERO_SKIN_CLARA_3,
			"HERO_SKIN_CLARA_4": HERO_SKIN_CLARA_4,
			"HERO_SKIN_CLARA_5": HERO_SKIN_CLARA_5,
			"HERO_SKIN_MORENA_CLARA_1": HERO_SKIN_MORENA_CLARA_1,
			"HERO_SKIN_MORENA_CLARA_2": HERO_SKIN_MORENA_CLARA_2,
			"HERO_SKIN_MORENA_CLARA_3": HERO_SKIN_MORENA_CLARA_3,
			"HERO_SKIN_MORENA_CLARA_4": HERO_SKIN_MORENA_CLARA_4,
			"HERO_SKIN_MORENA_CLARA_5": HERO_SKIN_MORENA_CLARA_5,
			"HERO_SKIN_MORENA_1": HERO_SKIN_MORENA_1,
			"HERO_SKIN_MORENA_2": HERO_SKIN_MORENA_2,
			"HERO_SKIN_MORENA_3": HERO_SKIN_MORENA_3,
			"HERO_SKIN_MORENA_4": HERO_SKIN_MORENA_4,
			"HERO_SKIN_MORENA_5": HERO_SKIN_MORENA_5,
			"HERO_SKIN_ESCURA_1": HERO_SKIN_ESCURA_1,
			"HERO_SKIN_ESCURA_2": HERO_SKIN_ESCURA_2,
			"HERO_SKIN_ESCURA_3": HERO_SKIN_ESCURA_3,
			"HERO_SKIN_ESCURA_4": HERO_SKIN_ESCURA_4,
			"HERO_SKIN_ESCURA_5": HERO_SKIN_ESCURA_5,
			"HERO_SKIN_RETINTA_1": HERO_SKIN_RETINTA_1,
			"HERO_SKIN_RETINTA_2": HERO_SKIN_RETINTA_2,
			"HERO_SKIN_RETINTA_3": HERO_SKIN_RETINTA_3,
			"HERO_SKIN_RETINTA_4": HERO_SKIN_RETINTA_4,
			"HERO_SKIN_RETINTA_5": HERO_SKIN_RETINTA_5,
			"HERO_HAIR_CASTANHO_1": HERO_HAIR_CASTANHO_1,
			"HERO_HAIR_CASTANHO_2": HERO_HAIR_CASTANHO_2,
			"HERO_HAIR_CASTANHO_3": HERO_HAIR_CASTANHO_3,
			"HERO_HAIR_CASTANHO_4": HERO_HAIR_CASTANHO_4,
			"HERO_HAIR_CASTANHO_5": HERO_HAIR_CASTANHO_5,
			"HERO_HAIR_PRETO_1": HERO_HAIR_PRETO_1,
			"HERO_HAIR_PRETO_2": HERO_HAIR_PRETO_2,
			"HERO_HAIR_PRETO_3": HERO_HAIR_PRETO_3,
			"HERO_HAIR_PRETO_4": HERO_HAIR_PRETO_4,
			"HERO_HAIR_PRETO_5": HERO_HAIR_PRETO_5,
			"HERO_HAIR_LOIRO_1": HERO_HAIR_LOIRO_1,
			"HERO_HAIR_LOIRO_2": HERO_HAIR_LOIRO_2,
			"HERO_HAIR_LOIRO_3": HERO_HAIR_LOIRO_3,
			"HERO_HAIR_LOIRO_4": HERO_HAIR_LOIRO_4,
			"HERO_HAIR_LOIRO_5": HERO_HAIR_LOIRO_5,
			"HERO_HAIR_RUIVO_1": HERO_HAIR_RUIVO_1,
			"HERO_HAIR_RUIVO_2": HERO_HAIR_RUIVO_2,
			"HERO_HAIR_RUIVO_3": HERO_HAIR_RUIVO_3,
			"HERO_HAIR_RUIVO_4": HERO_HAIR_RUIVO_4,
			"HERO_HAIR_RUIVO_5": HERO_HAIR_RUIVO_5,
			"HERO_HAIR_GRISALHO_1": HERO_HAIR_GRISALHO_1,
			"HERO_HAIR_GRISALHO_2": HERO_HAIR_GRISALHO_2,
			"HERO_HAIR_GRISALHO_3": HERO_HAIR_GRISALHO_3,
			"HERO_HAIR_GRISALHO_4": HERO_HAIR_GRISALHO_4,
			"HERO_HAIR_GRISALHO_5": HERO_HAIR_GRISALHO_5,
			"HERO_HAIR_ROSA_1": HERO_HAIR_ROSA_1,
			"HERO_HAIR_ROSA_2": HERO_HAIR_ROSA_2,
			"HERO_HAIR_ROSA_3": HERO_HAIR_ROSA_3,
			"HERO_HAIR_ROSA_4": HERO_HAIR_ROSA_4,
			"HERO_HAIR_ROSA_5": HERO_HAIR_ROSA_5,
			"HERO_HAIR_AZUL_1": HERO_HAIR_AZUL_1,
			"HERO_HAIR_AZUL_2": HERO_HAIR_AZUL_2,
			"HERO_HAIR_AZUL_3": HERO_HAIR_AZUL_3,
			"HERO_HAIR_AZUL_4": HERO_HAIR_AZUL_4,
			"HERO_HAIR_AZUL_5": HERO_HAIR_AZUL_5,
			"HERO_HAIR_ROXO_1": HERO_HAIR_ROXO_1,
			"HERO_HAIR_ROXO_2": HERO_HAIR_ROXO_2,
			"HERO_HAIR_ROXO_3": HERO_HAIR_ROXO_3,
			"HERO_HAIR_ROXO_4": HERO_HAIR_ROXO_4,
			"HERO_HAIR_ROXO_5": HERO_HAIR_ROXO_5,
			"HERO_SHIRT_VERMELHA_1": HERO_SHIRT_VERMELHA_1,
			"HERO_SHIRT_VERMELHA_2": HERO_SHIRT_VERMELHA_2,
			"HERO_SHIRT_VERMELHA_3": HERO_SHIRT_VERMELHA_3,
			"HERO_SHIRT_VERMELHA_4": HERO_SHIRT_VERMELHA_4,
			"HERO_SHIRT_VERMELHA_5": HERO_SHIRT_VERMELHA_5,
			"HERO_SHIRT_VERDE_1": HERO_SHIRT_VERDE_1,
			"HERO_SHIRT_VERDE_2": HERO_SHIRT_VERDE_2,
			"HERO_SHIRT_VERDE_3": HERO_SHIRT_VERDE_3,
			"HERO_SHIRT_VERDE_4": HERO_SHIRT_VERDE_4,
			"HERO_SHIRT_VERDE_5": HERO_SHIRT_VERDE_5,
			"HERO_SHIRT_AMARELA_1": HERO_SHIRT_AMARELA_1,
			"HERO_SHIRT_AMARELA_2": HERO_SHIRT_AMARELA_2,
			"HERO_SHIRT_AMARELA_3": HERO_SHIRT_AMARELA_3,
			"HERO_SHIRT_AMARELA_4": HERO_SHIRT_AMARELA_4,
			"HERO_SHIRT_AMARELA_5": HERO_SHIRT_AMARELA_5,
			"HERO_SHIRT_AZUL_1": HERO_SHIRT_AZUL_1,
			"HERO_SHIRT_AZUL_2": HERO_SHIRT_AZUL_2,
			"HERO_SHIRT_AZUL_3": HERO_SHIRT_AZUL_3,
			"HERO_SHIRT_AZUL_4": HERO_SHIRT_AZUL_4,
			"HERO_SHIRT_AZUL_5": HERO_SHIRT_AZUL_5,
			"HERO_SHIRT_BRANCA_1": HERO_SHIRT_BRANCA_1,
			"HERO_SHIRT_BRANCA_2": HERO_SHIRT_BRANCA_2,
			"HERO_SHIRT_BRANCA_3": HERO_SHIRT_BRANCA_3,
			"HERO_SHIRT_BRANCA_4": HERO_SHIRT_BRANCA_4,
			"HERO_SHIRT_BRANCA_5": HERO_SHIRT_BRANCA_5,
			"HERO_SHIRT_ROSA_1": HERO_SHIRT_ROSA_1,
			"HERO_SHIRT_ROSA_2": HERO_SHIRT_ROSA_2,
			"HERO_SHIRT_ROSA_3": HERO_SHIRT_ROSA_3,
			"HERO_SHIRT_ROSA_4": HERO_SHIRT_ROSA_4,
			"HERO_SHIRT_ROSA_5": HERO_SHIRT_ROSA_5,
			"HERO_SHIRT_LARANJA_1": HERO_SHIRT_LARANJA_1,
			"HERO_SHIRT_LARANJA_2": HERO_SHIRT_LARANJA_2,
			"HERO_SHIRT_LARANJA_3": HERO_SHIRT_LARANJA_3,
			"HERO_SHIRT_LARANJA_4": HERO_SHIRT_LARANJA_4,
			"HERO_SHIRT_LARANJA_5": HERO_SHIRT_LARANJA_5,
			"HERO_SHIRT_ROXA_1": HERO_SHIRT_ROXA_1,
			"HERO_SHIRT_ROXA_2": HERO_SHIRT_ROXA_2,
			"HERO_SHIRT_ROXA_3": HERO_SHIRT_ROXA_3,
			"HERO_SHIRT_ROXA_4": HERO_SHIRT_ROXA_4,
			"HERO_SHIRT_ROXA_5": HERO_SHIRT_ROXA_5,
			"HERO_PANTS_JEANS_1": HERO_PANTS_JEANS_1,
			"HERO_PANTS_JEANS_2": HERO_PANTS_JEANS_2,
			"HERO_PANTS_JEANS_3": HERO_PANTS_JEANS_3,
			"HERO_PANTS_JEANS_4": HERO_PANTS_JEANS_4,
			"HERO_PANTS_JEANS_5": HERO_PANTS_JEANS_5,
			"HERO_PANTS_MARROM_1": HERO_PANTS_MARROM_1,
			"HERO_PANTS_MARROM_2": HERO_PANTS_MARROM_2,
			"HERO_PANTS_MARROM_3": HERO_PANTS_MARROM_3,
			"HERO_PANTS_MARROM_4": HERO_PANTS_MARROM_4,
			"HERO_PANTS_MARROM_5": HERO_PANTS_MARROM_5,
			"HERO_PANTS_VERDE_1": HERO_PANTS_VERDE_1,
			"HERO_PANTS_VERDE_2": HERO_PANTS_VERDE_2,
			"HERO_PANTS_VERDE_3": HERO_PANTS_VERDE_3,
			"HERO_PANTS_VERDE_4": HERO_PANTS_VERDE_4,
			"HERO_PANTS_VERDE_5": HERO_PANTS_VERDE_5,
			"HERO_PANTS_CINZA_1": HERO_PANTS_CINZA_1,
			"HERO_PANTS_CINZA_2": HERO_PANTS_CINZA_2,
			"HERO_PANTS_CINZA_3": HERO_PANTS_CINZA_3,
			"HERO_PANTS_CINZA_4": HERO_PANTS_CINZA_4,
			"HERO_PANTS_CINZA_5": HERO_PANTS_CINZA_5,
			"HERO_PANTS_GRAFITE_1": HERO_PANTS_GRAFITE_1,
			"HERO_PANTS_GRAFITE_2": HERO_PANTS_GRAFITE_2,
			"HERO_PANTS_GRAFITE_3": HERO_PANTS_GRAFITE_3,
			"HERO_PANTS_GRAFITE_4": HERO_PANTS_GRAFITE_4,
			"HERO_PANTS_GRAFITE_5": HERO_PANTS_GRAFITE_5,
			"HERO_PANTS_VERMELHA_1": HERO_PANTS_VERMELHA_1,
			"HERO_PANTS_VERMELHA_2": HERO_PANTS_VERMELHA_2,
			"HERO_PANTS_VERMELHA_3": HERO_PANTS_VERMELHA_3,
			"HERO_PANTS_VERMELHA_4": HERO_PANTS_VERMELHA_4,
			"HERO_PANTS_VERMELHA_5": HERO_PANTS_VERMELHA_5,
			"HERO_PANTS_ROXA_1": HERO_PANTS_ROXA_1,
			"HERO_PANTS_ROXA_2": HERO_PANTS_ROXA_2,
			"HERO_PANTS_ROXA_3": HERO_PANTS_ROXA_3,
			"HERO_PANTS_ROXA_4": HERO_PANTS_ROXA_4,
			"HERO_PANTS_ROXA_5": HERO_PANTS_ROXA_5,
		},
		"Tela inicial": {
			"TITLE_SKY_TOP": TITLE_SKY_TOP,
			"TITLE_SKY_HIGH": TITLE_SKY_HIGH,
			"TITLE_SKY_MID": TITLE_SKY_MID,
			"TITLE_SKY_LOW": TITLE_SKY_LOW,
			"TITLE_HORIZON": TITLE_HORIZON,
			"TITLE_HORIZON_GLOW": TITLE_HORIZON_GLOW,
			"TITLE_AURORA": TITLE_AURORA,
			"TITLE_AURORA_DIM": TITLE_AURORA_DIM,
			"TITLE_MOUNT_FAR": TITLE_MOUNT_FAR,
			"TITLE_MOUNT_FAR_LIGHT": TITLE_MOUNT_FAR_LIGHT,
			"TITLE_SNOW": TITLE_SNOW,
			"TITLE_MOUNT_MID": TITLE_MOUNT_MID,
			"TITLE_MOUNT_MID_LIGHT": TITLE_MOUNT_MID_LIGHT,
			"TITLE_WATER": TITLE_WATER,
			"TITLE_WATER_DARK": TITLE_WATER_DARK,
			"TITLE_BUTTON": TITLE_BUTTON,
			"TITLE_BUTTON_HOVER": TITLE_BUTTON_HOVER,
			"TITLE_BUTTON_EDGE": TITLE_BUTTON_EDGE,
		},
	}


## Todos os tokens (canonicos + aliases) num dicionario plano { NOME: Color }.
static func tokens() -> Dictionary:
	if _flat_tokens.is_empty():
		var grouped := grouped_tokens()
		var flat := {}
		for category_name: String in CATEGORY_ORDER:
			var group: Dictionary = grouped.get(category_name, {})
			for token_name: String in group:
				flat[token_name] = group[token_name]
		_flat_tokens = flat
	return _flat_tokens


## Nome da constante canonica de um token (devolve o proprio nome se nao for alias).
static func canonical_name(token_name: String) -> String:
	return String(ALIASES.get(token_name, token_name))


## Valor do token em 8 bits por canal: "rrggbbaa" (mesma quantizacao do Godot).
static func hex_of(color: Color) -> String:
	return color.to_html(true)


## Grupos de tokens que compartilham o mesmo valor: { "rrggbbaa": [nomes...] }.
## Na paleta atual todo grupo e' formado por 1 canonica + seus aliases.
static func duplicates_by_value() -> Dictionary:
	var groups := {}
	var all := tokens()
	for token_name: String in all:
		var key := hex_of(all[token_name])
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(token_name)
	var repeated := {}
	for key: String in groups:
		if (groups[key] as Array).size() > 1:
			(groups[key] as Array).sort()
			repeated[key] = groups[key]
	return repeated


## Pares "ALIAS|CANONICA" de tokens que repetem valor sem estarem declarados em
## ALIASES ou apontando para a canonica errada. Deve ser vazio: toda repeticao
## de valor e' um alias documentado.
static func undocumented_duplicates() -> Array[String]:
	var problems: Array[String] = []
	var repeated := duplicates_by_value()
	for key: String in repeated:
		var names: Array = repeated[key]
		var canonical := ""
		for token_name: String in names:
			if not ALIASES.has(token_name):
				if canonical.is_empty():
					canonical = token_name
				else:
					problems.append("%s|%s" % [token_name, canonical])
		for token_name: String in names:
			if ALIASES.has(token_name) and String(ALIASES[token_name]) != canonical:
				problems.append("%s|%s" % [token_name, canonical])
	problems.sort()
	return problems
