extends SceneTree
## Validacao automatizada da Etapa V1 (sem interface grafica).
##
## Confere:
## 1. Paleta central (scripts/art/palette.gd): tokens obrigatorios por
##    categoria, valores validos, aliases e ausencia de duplicatas nao
##    documentadas.
## 2. Tema compartilhado (scripts/ui/ui_theme.gd): build_theme/shared, estilos
##    de botao/cartao/barra de vida/painel 9-patch e helpers.
## 3. Tipografia: tamanhos, contornos e LabelSettings por papel.
## 4. Pipeline procedural: gerador consome a paleta e nao tem literais inline;
##    MONSTER_ART intacta.
## 5. Scripts de UI: usam Palette/UiTheme e nao tem Color(...) literal.
## 6. Tema aplicado em tempo de execucao nas raizes de UI de game_ui.tscn.
## 7. Auditoria de paleta (tools/audit_palette.gd): FAIL=0 e criterios V1.
##
## Uso: godot --headless --path . --script res://tools/validate_v1.gd

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const AuditCore := preload("res://tools/audit_palette_core.gd")

const GAME_UI_SCENE := "res://scenes/ui/game_ui.tscn"
const GENERATOR_PATH := "res://tools/generate_pixel_art.gd"
const EXPECTED_UI_PANELS := ["HUD", "InventoryPanel", "SellPanel", "MonsterSelection", "SoulInventoryPanel"]
const OPAQUE_EXCEPTIONS := ["CURSOR_GLOW", "UI_SCRIM"]
## 173 -> 177 e 151 -> 155 em 2026-12-19: HUD_PAPER_LIGHT/PAPER/PAPER_SHADE e
## HUD_INK (plaquinhas da HUD do mundo).
## 177 -> 195 e 155 -> 173 em 2026-12-20: 18 cores TITLE_* da tela inicial
## (ceu de crepusculo, aurora, montanhas, lago e botoes; tools/title_art.gd).
## 195 -> 211 e 173 -> 189 em 2026-12-21: 11 tons das pedras V2 (tools/rock_art.gd)
## e 5 dos minerios (tools/generate_ores.gd).
## 211 -> 225 e 189 -> 203 em 2026-12-21: 14 cores SHOP_* dos interiores da
## cidade (tools/interior_art.gd e tools/civic_art.gd).
## 225 -> 230 e 203 -> 208 em 2026-12-21: 5 tons CLIFF_* dos paredoes
## (tools/cliff_art.gd).
## 231 -> 371 e 209 -> 348 em 2026-12-27: 140 tons HERO_* do protagonista (5 por
## opcao da criacao de personagem), um deles igual a SHOP_FLOOR_DARK.
const EXPECTED_TOKEN_COUNT := 371
const EXPECTED_CANONICAL_COUNT := 348
const EXPECTED_ALIAS_COUNT := 23
const EXPECTED_DUPLICATE_GROUPS := 11
## 251 -> 250 em 2026-12-19: o redesenho do protagonista (sem chapeu) usa uma
## cor a menos nos PNGs. 250 -> 251 no mesmo dia: a cabana da fazenda
## (tools/cabin_art.gd) usa um token da paleta que nenhum PNG usava ainda.
## 251 -> 249 em 2026-12-19: o capim alto da floresta passou a usar a rampa
## LEAF_* (ja usada nos PNGs) no lugar de FOREST_BLADE_*/SHADOW_CANOPY.
## 249 -> 220 em 2026-12-19: icones do catalogo refeitos no estilo V5
## (tools/v5_icon.gd); as criaturas compartilham mais cores com o resto do jogo.
## 220 -> 223 em 2026-12-19: sementes e totem de plantacao (tools/generate_totem_art.gd)
## usam 3 tokens da paleta que nenhum PNG usava (sem hex novo).
## 223 -> 242 em 2026-12-20: as 18 cores TITLE_* da tela inicial + 1 tom dos
## brilhos semitransparentes do rubi e da lanterna.
## 242 -> 238 em 2026-12-20: arvores V2 (tools/tree_art.gd) so' com tokens; as
## arvores antigas usavam 4 tons que nenhum outro PNG usava.
## 238 -> 251 em 2026-12-21: 11 tons das pedras V2, 5 dos minerios, tokens que
## nenhum PNG usava, menos 4 tons da porteira da floresta (fora de uso). Chegou ao teto de audit_palette_core.gd (KNOWN_BASELINE_COLORS).
## 251 -> 265 em 2026-12-21: as 14 cores SHOP_*; o usuario aprovou ate 20 a
## mais (teto 271).
## 265 -> 270 em 2026-12-21: os 5 tons CLIFF_* (dentro do teto aprovado de 271).
## 270 -> 271 em 2026-12-21: CLOTH_PURPLE (colchas e estofados roxos dos moveis).
## 271 -> 268 em 2026-12-27: a arte antiga da tela inicial saiu de assets/ (agora em art/ui/title/).
const EXPECTED_BASELINE_COLORS := 268
## 36 -> 42 em 2026-12-19: cabana, cama, mesa, bau, tapete e cabin_atlas.png.
## 42 -> 43 em 2026-12-19: cliff_atlas.png (parede de terra da fazenda V2).
## 43 -> 46 em 2026-12-19: seeds_carrot.png, farm_totem_icon.png e farm_totem.png.
## 46 -> 66 em 2026-12-20: cidade (venda, hospital, 3 casas, poco, balcoes,
## prateleiras, vaso), pocao e as 7 folhas dos moradores.
## 66 -> 68 em 2026-12-20: grama V3 em PNG por cima da terra (farm_grass.png e
## town_grass.png, so' cores que ja' existiam).
## 68 -> 70 em 2026-12-20: grama V3 da floresta (forest_grass.png, com musgo e
## folhas secas) e o capim alto das manchas (forest_tall_grass.png).
## 72 desde 2026-12-20: centro de pesquisa (lab.png) e a pesquisadora (iara_sheet.png).
## 73 desde 2026-12-20: + icone de trofeu das conquistas (assets/ui/trophy.png).
## 75 desde 2026-12-20: + icones de madeira e pedra (assets/items/wood.png, stone.png).
## 76 desde 2026-12-20: + folha de golpe do protagonista (player_swing_sheet.png).
## 95 desde 2026-12-20: + 19 PNGs da tela inicial (assets/ui/title/: camadas do
## cenario, nuvens, rubi, brilhos, logotipo, botoes, icones e a seta).
## 102 desde 2026-12-20: + 7 arvores por estacao (assets/environment/trees/).
## 105 desde 2026-12-20: + icones do machado, da picareta e do regador.
## 135 desde 2026-12-21: + 32 pedras V2 (assets/environment/rocks/), - rock.png e
## rock_mossy.png.
## 153 desde 2026-12-21: + 18 minerios das cavernas (assets/environment/ores/).
## 204 desde 2026-12-21: venda, ferraria, hospital e centro de pesquisa novos.
## 205 no mesmo dia: farm_cliffs.png e town_cliffs.png no lugar de cliff_atlas.png.
## 277 no mesmo dia: 34 moveis (desenho + icone), a loja de moveis (fachada, sala
## e balcao) e a Lena.
## 302 desde 2026-12-21: + fonte, poste, calcamento da praca, semente, muda,
## 5 baus e 5 bancadas (com icones).
## 321 desde 2026-12-21: + 14 folhas de estilo do protagonista (penteados e
## jardineira) e a cidade grande da abertura (cenario e onibus).
## 324 no mesmo dia: + paredao e grama da trilha da montanha e a escada.
## 345 no mesmo dia: + caverna (17 pecas de parede, chao, escadas e chave).
## 354 no mesmo dia: + reforma da casa (2 fachadas, quarto, cozinha), marcenaria
## (fachada, sala, bancada, estante de tabuas) e a folha da marceneira Dalva.
## 354 -> 335 em 2026-12-27: a arte antiga da tela inicial saiu de assets/ (agora em art/ui/title/).
const EXPECTED_PNG_COUNT := 335
## Cores unicas fora das criaturas (ambiente/personagem/UI); +1 com a cabana.
## 131 -> 129 em 2026-12-19: capim alto com a rampa LEAF_* (ver acima).
## 129 -> 132 em 2026-12-19: arte do totem e das sementes (ver acima).
## 132 -> 133 em 2026-12-20: a arte da cidade usa uma cor que antes so' as
## criaturas usavam (o total continua 223, sem hex novo).
## 133 -> 152 em 2026-12-20: tela inicial (18 cores TITLE_* + 1 cor que antes
## so' as criaturas usavam).
## 152 -> 149 em 2026-12-20: arvores V2 (ver EXPECTED_BASELINE_COLORS).
## 149 -> 163 em 2026-12-21: pedras V2 e minerios (ver EXPECTED_BASELINE_COLORS).
## 163 -> 178 em 2026-12-21: 14 cores SHOP_* + 1 que antes so' as criaturas usavam.
## 178 -> 183 no mesmo dia: os 5 tons CLIFF_*.
## 183 -> 184 no mesmo dia: CLOTH_PURPLE dos moveis.
## 184 -> 181 em 2026-12-27: a arte antiga da tela inicial saiu de assets/ (agora em art/ui/title/).
const EXPECTED_OTHER_PNG_COLORS := 181
## Cores unicas nos 14 icones de assets/monsters/. 120 -> 133 em 2026-12-19 com
## os icones V5 (rampas V2 das criaturas + tokens da paleta, sem hex novo).
const EXPECTED_MONSTER_PNG_COLORS := 133

## Contrato de tokens por categoria (nomes separados por espaco). Precisa
## bater exatamente com Palette.grouped_tokens() e com a ordem de
## Palette.CATEGORY_ORDER.
const REQUIRED_TOKENS := {
	"Contorno": "INK_DARK",
	"Grama e vegetação": "GRASS_BASE GRASS_LIGHT GRASS_DARK LEAF_OUTLINE LEAF_DARK LEAF_MID LEAF_LIGHT LEAF_HIGHLIGHT BERRY STEM_GREEN TALL_GRASS_LIGHT TALL_GRASS_MID TALL_GRASS_DARK FLOWER_PINK FLOWER_PINK_CENTER FLOWER_YELLOW FLOWER_YELLOW_CENTER PETAL_WHITE FLOWER_WHITE_CENTER ELEM_GRASS FOREST_GRASS_BASE FOREST_GRASS_LIGHT FOREST_GRASS_DARK FOREST_MOSS_BASE FOREST_MOSS_LIGHT FOREST_MOSS_DARK FOREST_LITTER_BASE FOREST_LITTER_LIGHT FOREST_LITTER_DARK FOREST_LEAF_OUTLINE FOREST_LEAF_DEEP FOREST_LEAF_DARK FOREST_LEAF_MID FOREST_LEAF_LIGHT FOREST_LEAF_HIGHLIGHT FOREST_BLADE_LIGHT FOREST_BLADE_MID FOREST_BLADE_DARK FOREST_BLADE_HIGHLIGHT PINE_DEEP PINE_DARK PINE_MID PINE_LIGHT PINE_HIGHLIGHT PINE_OUTLINE MOSS MOSS_LIGHT MOSS_DARK BLUEBELL_MID BLUEBELL_LIGHT BLUEBELL_DARK BUSH_BERRY_LIGHT LITTER_LEAF_GOLD LITTER_LEAF_RUST LITTER_LEAF_BROWN MUSHROOM_STEM MUSHROOM_STEM_SHADE MUSHROOM_CAP_LIGHT MUSHROOM_CAP_BROWN MUSHROOM_CAP_BROWN_LIGHT",
	"Terra e madeira": "DIRT_BASE DIRT_LIGHT DIRT_DARK DIRT_SHADOW SOIL_UNPREPARED SOIL_UNPREPARED_LIGHT SOIL_UNPREPARED_DARK SOIL_EDGE SOIL_DRY SOIL_DRY_RIDGE SOIL_DRY_FURROW SOIL_WET SOIL_WET_RIDGE SOIL_WET_FURROW SOIL_WET_SHEEN SEED SEED_DARK WOOD_LIGHT WOOD_MID WOOD_SHADE WOOD_DEEP WOOD_MOSS_LIGHT WOOD_MOSS_MID WOOD_MOSS_SHADE WOOD_MOSS_DEEP SHOP_PLUM SHOP_WOOD_DEEP SHOP_WOOD_DARK SHOP_WOOD_MID SHOP_WOOD_LIGHT SHOP_FLOOR_DARK SHOP_FLOOR_MID SHOP_FLOOR_LIGHT SHOP_FLOOR_SUN SHOP_WINE SHOP_WINE_DARK SHOP_ROSE SHOP_RUG SHOP_RUG_DARK CLOTH_PURPLE TRUNK TRUNK_LIGHT TRUNK_DARK FOREST_TRUNK FOREST_TRUNK_LIGHT FOREST_TRUNK_DARK BARK_BROWN",
	"Colheita": "CARROT_ORANGE CARROT_LIGHT CARROT_DARK",
	"Pedra": "ROCK_MID ROCK_LIGHT ROCK_DARK ROCK_OUTLINE PEBBLE PEBBLE_TILE_MID PEBBLE_TILE_LIGHT PEBBLE_TILE_DARK ELEM_NORMAL ROCK_WARM_MID ROCK_WARM_LIGHT ROCK_SAND_DARK ROCK_SAND_LIGHT ROCK_VIOLET_DEEP ROCK_VIOLET_DARK ROCK_VIOLET_MID ROCK_VIOLET_LIGHT ROCK_SLATE_DEEP ROCK_RUST_DARK ROCK_RUST_MID ORE_EMERALD_DARK ORE_EMERALD_MID ORE_EMERALD_LIGHT ORE_VIOLET_DARK ORE_VIOLET_MID CLIFF_OUTLINE CLIFF_DEEP CLIFF_DARK CLIFF_MID CLIFF_LIGHT",
	"Água": "WET_GLINT ELEM_WATER",
	"Fogo": "ELEM_FIRE",
	"Destaques": "GOLD_BRIGHT GOLD GOLD_SHADE GOLD_LIGHT GOLD_AMBER CURSOR_BRIGHT CURSOR_DARK CURSOR_OUTLINE CURSOR_GLOW RUBY_BODY RUBY_LIGHT RUBY_HIGHLIGHT RUBY_SHADE",
	"Interface": "UI_FRAME_DARK UI_FRAME UI_FRAME_LIGHT UI_FRAME_SHADE UI_FILL UI_FILL_DITHER UI_GOLD UI_SLOT_BG UI_SLOT_BEVEL_DARK UI_SLOT_BEVEL_LIGHT UI_SCRIM UI_BACKDROP UI_BACKDROP_GROUND HUD_PAPER_LIGHT HUD_PAPER HUD_PAPER_SHADE HUD_INK",
	"Texto": "TEXT_LIGHT TEXT_GOLD TEXT_DIM TEXT_DANGER TEXT_DISABLED TEXT_OUTLINE",
	"Estados de interação": "BUTTON_NORMAL BUTTON_HOVER BUTTON_PRESSED BUTTON_DISABLED BUTTON_BORDER CARD_BG CARD_BG_HOVER CARD_BG_SELECTED CARD_BORDER CARD_BORDER_SELECTED HP_BG HP_BORDER HP_HIGH HP_MID HP_LOW",
	"Efeitos visuais": "SHADOW_CANOPY SHADOW_CANOPY_TINT",
	"Personagem": "C_OUTLINE C_EYE C_STRAW_LIGHT C_STRAW C_STRAW_DARK C_BAND C_HAIR C_HAIR_DARK C_SKIN C_SKIN_SHADE C_SHIRT C_OVERALL C_OVERALL_SHADE C_OVERALL_LIGHT C_BOOT C_BOOT_DARK "
		+ "HERO_SKIN_CLARA_1 HERO_SKIN_CLARA_2 HERO_SKIN_CLARA_3 HERO_SKIN_CLARA_4 HERO_SKIN_CLARA_5 "
		+ "HERO_SKIN_MORENA_CLARA_1 HERO_SKIN_MORENA_CLARA_2 HERO_SKIN_MORENA_CLARA_3 HERO_SKIN_MORENA_CLARA_4 HERO_SKIN_MORENA_CLARA_5 "
		+ "HERO_SKIN_MORENA_1 HERO_SKIN_MORENA_2 HERO_SKIN_MORENA_3 HERO_SKIN_MORENA_4 HERO_SKIN_MORENA_5 "
		+ "HERO_SKIN_ESCURA_1 HERO_SKIN_ESCURA_2 HERO_SKIN_ESCURA_3 HERO_SKIN_ESCURA_4 HERO_SKIN_ESCURA_5 "
		+ "HERO_SKIN_RETINTA_1 HERO_SKIN_RETINTA_2 HERO_SKIN_RETINTA_3 HERO_SKIN_RETINTA_4 HERO_SKIN_RETINTA_5 "
		+ "HERO_HAIR_CASTANHO_1 HERO_HAIR_CASTANHO_2 HERO_HAIR_CASTANHO_3 HERO_HAIR_CASTANHO_4 HERO_HAIR_CASTANHO_5 "
		+ "HERO_HAIR_PRETO_1 HERO_HAIR_PRETO_2 HERO_HAIR_PRETO_3 HERO_HAIR_PRETO_4 HERO_HAIR_PRETO_5 "
		+ "HERO_HAIR_LOIRO_1 HERO_HAIR_LOIRO_2 HERO_HAIR_LOIRO_3 HERO_HAIR_LOIRO_4 HERO_HAIR_LOIRO_5 "
		+ "HERO_HAIR_RUIVO_1 HERO_HAIR_RUIVO_2 HERO_HAIR_RUIVO_3 HERO_HAIR_RUIVO_4 HERO_HAIR_RUIVO_5 "
		+ "HERO_HAIR_GRISALHO_1 HERO_HAIR_GRISALHO_2 HERO_HAIR_GRISALHO_3 HERO_HAIR_GRISALHO_4 HERO_HAIR_GRISALHO_5 "
		+ "HERO_HAIR_ROSA_1 HERO_HAIR_ROSA_2 HERO_HAIR_ROSA_3 HERO_HAIR_ROSA_4 HERO_HAIR_ROSA_5 "
		+ "HERO_HAIR_AZUL_1 HERO_HAIR_AZUL_2 HERO_HAIR_AZUL_3 HERO_HAIR_AZUL_4 HERO_HAIR_AZUL_5 "
		+ "HERO_HAIR_ROXO_1 HERO_HAIR_ROXO_2 HERO_HAIR_ROXO_3 HERO_HAIR_ROXO_4 HERO_HAIR_ROXO_5 "
		+ "HERO_SHIRT_VERMELHA_1 HERO_SHIRT_VERMELHA_2 HERO_SHIRT_VERMELHA_3 HERO_SHIRT_VERMELHA_4 HERO_SHIRT_VERMELHA_5 "
		+ "HERO_SHIRT_VERDE_1 HERO_SHIRT_VERDE_2 HERO_SHIRT_VERDE_3 HERO_SHIRT_VERDE_4 HERO_SHIRT_VERDE_5 "
		+ "HERO_SHIRT_AMARELA_1 HERO_SHIRT_AMARELA_2 HERO_SHIRT_AMARELA_3 HERO_SHIRT_AMARELA_4 HERO_SHIRT_AMARELA_5 "
		+ "HERO_SHIRT_AZUL_1 HERO_SHIRT_AZUL_2 HERO_SHIRT_AZUL_3 HERO_SHIRT_AZUL_4 HERO_SHIRT_AZUL_5 "
		+ "HERO_SHIRT_BRANCA_1 HERO_SHIRT_BRANCA_2 HERO_SHIRT_BRANCA_3 HERO_SHIRT_BRANCA_4 HERO_SHIRT_BRANCA_5 "
		+ "HERO_SHIRT_ROSA_1 HERO_SHIRT_ROSA_2 HERO_SHIRT_ROSA_3 HERO_SHIRT_ROSA_4 HERO_SHIRT_ROSA_5 "
		+ "HERO_SHIRT_LARANJA_1 HERO_SHIRT_LARANJA_2 HERO_SHIRT_LARANJA_3 HERO_SHIRT_LARANJA_4 HERO_SHIRT_LARANJA_5 "
		+ "HERO_SHIRT_ROXA_1 HERO_SHIRT_ROXA_2 HERO_SHIRT_ROXA_3 HERO_SHIRT_ROXA_4 HERO_SHIRT_ROXA_5 "
		+ "HERO_PANTS_JEANS_1 HERO_PANTS_JEANS_2 HERO_PANTS_JEANS_3 HERO_PANTS_JEANS_4 HERO_PANTS_JEANS_5 "
		+ "HERO_PANTS_MARROM_1 HERO_PANTS_MARROM_2 HERO_PANTS_MARROM_3 HERO_PANTS_MARROM_4 HERO_PANTS_MARROM_5 "
		+ "HERO_PANTS_VERDE_1 HERO_PANTS_VERDE_2 HERO_PANTS_VERDE_3 HERO_PANTS_VERDE_4 HERO_PANTS_VERDE_5 "
		+ "HERO_PANTS_CINZA_1 HERO_PANTS_CINZA_2 HERO_PANTS_CINZA_3 HERO_PANTS_CINZA_4 HERO_PANTS_CINZA_5 "
		+ "HERO_PANTS_GRAFITE_1 HERO_PANTS_GRAFITE_2 HERO_PANTS_GRAFITE_3 HERO_PANTS_GRAFITE_4 HERO_PANTS_GRAFITE_5 "
		+ "HERO_PANTS_VERMELHA_1 HERO_PANTS_VERMELHA_2 HERO_PANTS_VERMELHA_3 HERO_PANTS_VERMELHA_4 HERO_PANTS_VERMELHA_5 "
		+ "HERO_PANTS_ROXA_1 HERO_PANTS_ROXA_2 HERO_PANTS_ROXA_3 HERO_PANTS_ROXA_4 HERO_PANTS_ROXA_5",
	"Tela inicial": "TITLE_SKY_TOP TITLE_SKY_HIGH TITLE_SKY_MID TITLE_SKY_LOW TITLE_HORIZON TITLE_HORIZON_GLOW TITLE_AURORA TITLE_AURORA_DIM TITLE_MOUNT_FAR TITLE_MOUNT_FAR_LIGHT TITLE_SNOW TITLE_MOUNT_MID TITLE_MOUNT_MID_LIGHT TITLE_WATER TITLE_WATER_DARK TITLE_BUTTON TITLE_BUTTON_HOVER TITLE_BUTTON_EDGE",
}

## Trechos que cada script de UI precisa conter (além de preload de ui_theme).
const UI_SCRIPT_SNIPPETS := {
	"res://scripts/combat/battle_scene.gd": [
		"preload(\"res://scripts/art/palette.gd\")", "UiTheme.style_button(",
		"UiTheme.hp_background(", "UiTheme.hp_fill(",
	],
	"res://scripts/combat/battle_test.gd": ["UiTheme.style_button(", "UiTheme.shared()"],
	"res://scripts/ui/game_ui.gd": ["UiTheme.shared()", "panel.theme = shared"],
	"res://scripts/ui/inventory_panel.gd": ["UiTheme.style_slot_count(", "UiTheme.SLOT_MARGIN", "BackpackUi.build_frame("],
	"res://scripts/ui/sell_panel.gd": [
		"preload(\"res://scripts/art/palette.gd\")", "UiTheme.style_button(",
	],
	"res://scripts/ui/soul_inventory_panel.gd": [
		"preload(\"res://scripts/art/palette.gd\")", "BackpackUi.build_frame(",
	],
	"res://scripts/ui/monster_selection.gd": [
		"preload(\"res://scripts/art/palette.gd\")", "UiTheme.style_button(", "UiTheme.card_box(",
	],
}

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa V1 ===")
	_check_palette()
	_check_theme()
	_check_typography()
	_check_generator_integration()
	_check_ui_scripts()
	await _check_theme_applied()
	_check_palette_audit()
	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _check_palette() -> void:
	print("--- Parte 1: paleta central (scripts/art/palette.gd) ---")
	var tokens: Dictionary = Palette.tokens()
	var grouped: Dictionary = Palette.grouped_tokens()
	var expected_order: Array = REQUIRED_TOKENS.keys()
	_check(Palette.CATEGORY_ORDER == expected_order,
		"CATEGORY_ORDER tem as %d categorias esperadas" % expected_order.size())
	var expected_names := {}
	for category_name: String in expected_order:
		var declared: PackedStringArray = String(REQUIRED_TOKENS[category_name]).split(" ", false)
		var group: Dictionary = grouped.get(category_name, {})
		var missing: Array[String] = []
		for token_name: String in declared:
			expected_names[token_name] = category_name
			if not tokens.has(token_name):
				missing.append(token_name)
		var ok: bool = missing.is_empty() and group.size() == declared.size()
		_check(ok, "categoria '%s': %d tokens obrigatórios presentes" % [category_name, declared.size()])
		if not missing.is_empty():
			print("    faltando: ", ", ".join(PackedStringArray(missing)))
	_check(tokens.size() == expected_names.size(),
		"nenhum token fora do contrato (%d tokens)" % tokens.size())

	var invalid: Array[String] = []
	for token_name: String in tokens:
		var value: Variant = tokens[token_name]
		if not (value is Color):
			invalid.append(token_name)
			continue
		var color: Color = value
		if color.r < 0.0 or color.g < 0.0 or color.b < 0.0 or color.a < 0.0 \
				or color.r > 1.0 or color.g > 1.0 or color.b > 1.0 or color.a > 1.0:
			invalid.append(token_name)
		elif not OPAQUE_EXCEPTIONS.has(token_name) and not is_equal_approx(color.a, 1.0):
			invalid.append(token_name)
		elif Palette.hex_of(color).length() != 8:
			invalid.append(token_name)
	_check(invalid.is_empty(), "todos os %d tokens são Color válidas (alpha 1, exceto %s)" % [
		tokens.size(), ", ".join(PackedStringArray(OPAQUE_EXCEPTIONS))])
	if not invalid.is_empty():
		print("    inválidos: ", ", ".join(PackedStringArray(invalid)))

	var bad_aliases: Array[String] = []
	for alias_name: String in Palette.ALIASES:
		var target := String(Palette.ALIASES[alias_name])
		if not tokens.has(alias_name) or not tokens.has(target) or Palette.ALIASES.has(target):
			bad_aliases.append(alias_name)
		elif Palette.hex_of(tokens[alias_name]) != Palette.hex_of(tokens[target]):
			bad_aliases.append(alias_name)
	_check(Palette.ALIASES.size() == EXPECTED_ALIAS_COUNT and bad_aliases.is_empty(),
		"%d aliases apontam para canônicas com o mesmo valor" % Palette.ALIASES.size())
	if not bad_aliases.is_empty():
		print("    aliases inválidos: ", ", ".join(PackedStringArray(bad_aliases)))

	var groups: Dictionary = Palette.duplicates_by_value()
	_check(groups.size() == EXPECTED_DUPLICATE_GROUPS,
		"%d grupos de valor repetido (1 canônica + aliases documentados)" % groups.size())
	_check(Palette.undocumented_duplicates().is_empty(),
		"nenhuma duplicata de valor fora de ALIASES")
	_check(tokens.size() == EXPECTED_TOKEN_COUNT,
		"%d tokens no total (canônicos + aliases)" % EXPECTED_TOKEN_COUNT)
	_check(tokens.size() - Palette.ALIASES.size() == EXPECTED_CANONICAL_COUNT,
		"%d cores canônicas distintas" % EXPECTED_CANONICAL_COUNT)

	# Valores preservados da arte atual (V1 nao repinta).
	_check(Palette.GRASS_BASE == Color("57964a"), "GRASS_BASE preserva 57964a")
	_check(Palette.INK_DARK == Color("2b1f1a"), "INK_DARK preserva 2b1f1a")
	_check(Palette.C_OUTLINE == Palette.UI_FRAME_DARK and Palette.C_OUTLINE == Palette.INK_DARK,
		"C_OUTLINE/UI_FRAME_DARK são aliases de INK_DARK")
	_check(Palette.TEXT_GOLD == Palette.GOLD_BRIGHT and Palette.CURSOR_BRIGHT == Palette.GOLD_BRIGHT,
		"TEXT_GOLD/CURSOR_BRIGHT são aliases de GOLD_BRIGHT")
	_check(Palette.BUTTON_NORMAL == Palette.WOOD_MID and Palette.BUTTON_HOVER == Palette.WOOD_LIGHT \
			and Palette.BUTTON_PRESSED == Palette.WOOD_SHADE,
		"BUTTON_* saem da rampa de madeira")
	_check(Palette.C_STRAW_LIGHT == Palette.GOLD_LIGHT and Palette.C_STRAW == Palette.GOLD \
			and Palette.C_STRAW_DARK == Palette.GOLD_SHADE,
		"C_STRAW* são aliases da rampa de ouro")
	_check(Palette.C_BOOT == Palette.BARK_BROWN, "C_BOOT é alias de BARK_BROWN")
	_check(Palette.STEM_GREEN == Color("3f7a35") and Palette.RUBY_BODY == Color("c8324a") \
			and Palette.SHADOW_CANOPY == Color("244a2c"),
		"tokens promovidos de 5.8 preservam o hex original")
	_check(Palette.TEXT_DISABLED == Color("6b6258") and Palette.ELEM_FIRE == Color("ff9a6b") \
			and Palette.ELEM_WATER == Color("7cc8ff") and Palette.ELEM_NORMAL == Color("d9cbb0"),
		"TEXT_DISABLED e ELEM_* existem com o valor esperado")
	_check(Palette.CURSOR_GLOW == Color(1.0, 0.95, 0.6, 0.10),
		"CURSOR_GLOW preserva o preenchimento translúcido do cursor")
	_check(Palette.SHADOW_CANOPY_TINT == Color(0.04, 0.10, 0.06, 1.0),
		"SHADOW_CANOPY_TINT preserva a tinta da sombra de copa")


func _check_theme() -> void:
	print("--- Parte 2: tema compartilhado (scripts/ui/ui_theme.gd) ---")
	var theme: Theme = UiTheme.build_theme()
	_check(theme != null, "build_theme() devolve um Theme")
	_check(UiTheme.shared() == UiTheme.shared() and UiTheme.shared() is Theme,
		"shared() devolve a mesma instancia de Theme")
	_check(theme.default_font_size == UiTheme.FONT_SIZE_BODY,
		"default_font_size = %d" % UiTheme.FONT_SIZE_BODY)

	# Botao: 4 estados visuais + foco invisivel (UI-07).
	_check(theme.get_font_size("font_size", "Button") == 8, "Button usa corpo 8 px")
	_check(theme.get_color("font_color", "Button") == Palette.TEXT_LIGHT,
		"Button normal usa TEXT_LIGHT")
	_check(theme.get_color("font_hover_color", "Button") == Palette.TEXT_GOLD \
			and theme.get_color("font_pressed_color", "Button") == Palette.TEXT_GOLD,
		"Button hover/pressed usa TEXT_GOLD")
	_check(theme.get_color("font_disabled_color", "Button") == Palette.TEXT_DIM,
		"Button desabilitado usa TEXT_DISABLED")
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var state_box := theme.get_stylebox(state, "Button") as FineBox
		_check(state_box != null and FineBox.texture(state_box.piece) != null \
				and String(state_box.piece) == ("button" if state == "normal" else "button_" + state),
			"botão %s usa a peça de madeira do estado" % state)
	_check(theme.get_stylebox("focus", "Button") is StyleBoxEmpty, "foco invisível (StyleBoxEmpty)")

	# Texto padrao sobre painel escuro.
	_check(theme.get_font_size("font_size", "Label") == 8 \
			and theme.get_color("font_color", "Label") == Palette.TEXT_LIGHT,
		"Label padrão: 8 px TEXT_LIGHT")
	_check(theme.get_constant("outline_size", "Label") == UiTheme.OUTLINE_ON_PANEL \
			and theme.get_color("font_outline_color", "Label") == Palette.TEXT_OUTLINE,
		"Label padrão sem contorno (cor = TEXT_OUTLINE)")

	# Painel (UI-01).
	for type: String in ["PanelContainer", "Panel"]:
		var panel_box := theme.get_stylebox("panel", type) as FineBox
		_check(panel_box != null and panel_box.piece == UiTheme.PANEL_PIECE and panel_box.content_margin_left == 8.0,
			"%s usa o painel de madeira, margem 8" % type)

	# Barra de vida (UI-09).
	_check((theme.get_stylebox("background", "ProgressBar") as FineBox).piece == &"bar_back" \
			and (theme.get_stylebox("fill", "ProgressBar") as FineBox).piece == &"bar_high",
		"ProgressBar: fundo escuro e preenchimento cheio verde")

	# Helpers de estilo.
	var box: FineBox = UiTheme.make_button_box(UiTheme.BUTTON_NORMAL)
	_check(box.content_margin_left == 2.0 and box.content_margin_top == 1.0, "make_button_box: margens 2/1")

	var button := Button.new()
	UiTheme.style_button(button, 9)
	_check(button.focus_mode == Control.FOCUS_NONE, "style_button: foco invisível")
	_check(button.get_theme_font_size("font_size") == 9, "style_button: tamanho 9 aplicado")
	_check(button.get_theme_color("font_color") == Palette.TEXT_LIGHT \
			and button.get_theme_color("font_hover_color") == Palette.TEXT_GOLD \
			and button.get_theme_color("font_disabled_color") == Palette.TEXT_DIM,
		"style_button: cores de texto dos estados")
	_check((button.get_theme_stylebox("normal") as FineBox).piece == UiTheme.BUTTON_NORMAL,
		"style_button: normal = tábua de madeira")
	_check(button.get_theme_stylebox("focus") is StyleBoxEmpty, "style_button: focus = StyleBoxEmpty")
	button.free()

	_check(UiTheme.card_box(true, false).piece == &"card_dark_on" and UiTheme.card_box(false, true).piece == &"card_dark_hover" \
			and UiTheme.card_box(false, false).piece == &"card_dark", "card_box: normal, com o mouse e escolhido")

	_check(UiTheme.hp_color(1.0) == Palette.HP_HIGH and UiTheme.hp_color(0.5) == Palette.HP_MID \
			and UiTheme.hp_color(0.25) == Palette.HP_LOW,
		"faixas da barra de vida (UI-09)")
	_check(UiTheme.hp_fill(0.1).piece == &"bar_low" and UiTheme.hp_fill(0.4).piece == &"bar_mid" \
			and UiTheme.hp_fill(0.9).piece == &"bar_high", "hp_fill segue a faixa de vida")

	var count_label := Label.new()
	UiTheme.style_slot_count(count_label)
	_check(count_label.get_theme_font_size("font_size") == UiTheme.FONT_SIZE_SMALL \
			and count_label.get_theme_color("font_color") == Palette.TEXT_GOLD \
			and count_label.get_theme_constant("outline_size") == UiTheme.OUTLINE_LEGACY,
		"style_slot_count: 7 px, TEXT_GOLD, contorno legado 2 px")
	count_label.free()


func _check_typography() -> void:
	print("--- Parte 3: tipografia ---")
	_check(UiTheme.FONT_SIZE_TITLE == 10 and UiTheme.FONT_SIZE_SECTION == 9 \
			and UiTheme.FONT_SIZE_BODY == 8 and UiTheme.FONT_SIZE_SMALL == 7,
		"tamanhos 10/9/8/7 definidos")
	_check(UiTheme.FONT_SIZE_TITLE > UiTheme.FONT_SIZE_SECTION \
			and UiTheme.FONT_SIZE_SECTION > UiTheme.FONT_SIZE_BODY \
			and UiTheme.FONT_SIZE_BODY > UiTheme.FONT_SIZE_SMALL,
		"hierarquia de tamanhos decrescente (título > seção > corpo > pequeno)")
	_check(UiTheme.OUTLINE_ON_PANEL == 0 and UiTheme.OUTLINE_OVER_WORLD == 1 \
			and UiTheme.OUTLINE_LEGACY == 2,
		"contornos: 0 sobre painel, 1 sobre o mundo, 2 legado")
	var title: LabelSettings = UiTheme.label_settings(UiTheme.ROLE_TITLE)
	var section: LabelSettings = UiTheme.label_settings(UiTheme.ROLE_SECTION)
	var body: LabelSettings = UiTheme.label_settings(UiTheme.ROLE_BODY)
	var small: LabelSettings = UiTheme.label_settings(UiTheme.ROLE_SMALL)
	var hud: LabelSettings = UiTheme.label_settings(UiTheme.ROLE_HUD)
	_check(title != null and title.font_size == 10 and title.font_color == Palette.TEXT_GOLD \
			and title.outline_size == 1 and title.outline_color == Palette.TEXT_OUTLINE,
		"papel title: 10 px, TEXT_GOLD, contorno 1 px")
	_check(section != null and section.font_size == 9 and section.font_color == Palette.TEXT_GOLD \
			and section.outline_size == 0,
		"papel section: 9 px, TEXT_GOLD, sem contorno")
	_check(body != null and body.font_size == 8 and body.font_color == Palette.TEXT_LIGHT \
			and body.outline_size == 0,
		"papel body: 8 px, TEXT_LIGHT, sem contorno")
	_check(small != null and small.font_size == 7 and small.font_color == Palette.TEXT_DIM \
			and small.outline_size == 0,
		"papel small: 7 px, TEXT_DIM, sem contorno")
	_check(hud != null and hud.font_size == 8 and hud.font_color == Palette.TEXT_GOLD \
			and hud.outline_size == 1,
		"papel hud: 8 px, TEXT_GOLD, contorno 1 px (texto sobre o mundo)")
	_check(UiTheme.label_settings("inexistente") == null, "papel desconhecido devolve null")
	_check(title.font == null and body.font == null,
		"fonte: embutida do engine (nenhum arquivo de fonte no projeto nesta etapa)")


func _check_generator_integration() -> void:
	print("--- Parte 4: pipeline procedural (tools/generate_pixel_art.gd) ---")
	var generator_script := load(GENERATOR_PATH) as GDScript
	_check(generator_script != null and generator_script.can_instantiate(),
		"generate_pixel_art.gd carrega como GDScript")
	if generator_script != null:
		var constants: Dictionary = generator_script.get_script_constant_map()
		var palette_const: Variant = constants.get("Palette", null)
		_check(palette_const != null and palette_const is GDScript \
				and (palette_const as GDScript).resource_path == "res://scripts/art/palette.gd",
			"gerador consome scripts/art/palette.gd via preload")
		_check(not constants.has("GRASS_BASE") and not constants.has("C_OUTLINE") \
				and not constants.has("UI_FRAME"),
			"gerador não redeclara tokens de cor")
		var monster_art: Array = constants.get("MONSTER_ART", [])
		_check(monster_art.size() == 14, "MONSTER_ART mantem as 14 criaturas")
		var art_ok: bool = monster_art.size() == 14
		for entry: Dictionary in monster_art:
			for key: String in ["outline", "deep", "dark", "mid", "light", "highlight", "belly", "eye", "accent"]:
				if not entry.has(key) or not (entry[key] is Color):
					art_ok = false
		_check(art_ok, "rampas de MONSTER_ART intactas (9 cores por criatura)")
	var analysis: Dictionary = AuditCore.analyze_generator()
	_check((analysis["inline"] as Array).is_empty(), "gerador sem literais Color(...) inline")
	_check((analysis["const_literals"] as Array).is_empty(),
		"gerador sem constantes de cor próprias (fora de MONSTER_ART)")
	_check((analysis["monster_literals"] as Array).size() == 126,
		"MONSTER_ART com 126 literais de cor (14 x 9)")
	# A folha do protagonista saiu do gerador para tools/player_art.gd (2 fills).
	var player_fills: int = FileAccess.get_file_as_string("res://tools/player_art.gd").count("Color(0, 0, 0, 0)")
	_check(int(analysis["transparent"]) + player_fills == 22,
		"22 preenchimentos transparentes Color(0, 0, 0, 0) preservados (gerador + player_art.gd)")
	var palette_scan: Dictionary = AuditCore.analyze_palette_file()
	_check((palette_scan["inline"] as Array).is_empty(), "palette.gd sem literais fora de const")
	_check((palette_scan["definitions"] as Array).size() == EXPECTED_CANONICAL_COUNT,
		"palette.gd declara as %d cores canônicas" % EXPECTED_CANONICAL_COUNT)


func _check_ui_scripts() -> void:
	print("--- Parte 5: scripts de UI usam Palette/UiTheme ---")
	for path: String in UI_SCRIPT_SNIPPETS:
		var file_name: String = path.get_file()
		_check(AuditCore.literals_in_file(path).is_empty(), "%s sem literais Color(...)" % file_name)
		var source := FileAccess.get_file_as_string(path)
		_check(source.contains("preload(\"res://scripts/ui/ui_theme.gd\")"),
			"%s importa ui_theme.gd" % file_name)
		var missing: Array[String] = []
		for snippet: String in UI_SCRIPT_SNIPPETS[path]:
			if not source.contains(snippet):
				missing.append(snippet)
		_check(missing.is_empty(), "%s usa os helpers/tokens esperados" % file_name)
		if not missing.is_empty():
			print("    faltando: ", ", ".join(PackedStringArray(missing)))
	var generator_source := FileAccess.get_file_as_string(GENERATOR_PATH)
	_check(generator_source.contains("preload(\"res://scripts/art/palette.gd\")"),
		"gerador importa palette.gd")


func _check_theme_applied() -> void:
	print("--- Parte 6: tema aplicado em tempo de execução (game_ui.tscn) ---")
	var packed := load(GAME_UI_SCENE) as PackedScene
	_check(packed != null, "game_ui.tscn carrega")
	if packed == null:
		return
	var ui := packed.instantiate()
	root.add_child(ui)
	await _wait_frames(2)
	for panel_name: String in EXPECTED_UI_PANELS:
		var panel := ui.get_node_or_null(panel_name) as Control
		_check(panel != null and panel.theme == UiTheme.shared(),
			"%s recebe o tema compartilhado" % panel_name)
	var hud_panel := ui.get_node_or_null("HUD") as Control
	_check(hud_panel != null and hud_panel.theme != null \
			and hud_panel.theme.default_font_size == UiTheme.FONT_SIZE_BODY,
		"tema aplicado tem corpo padrão %d px" % UiTheme.FONT_SIZE_BODY)
	ui.queue_free()
	await _wait_frames(2)


func _check_palette_audit() -> void:
	print("--- Parte 7: auditoria de paleta (tools/audit_palette.gd) ---")
	var data: Dictionary = AuditCore.analyze()
	_check(int(data["failures"]) == 0, "audit_palette: FAIL=0 (falhas: %d)" % int(data["failures"]))
	var by_id := {}
	for c: Dictionary in data["criteria"]:
		by_id[String(c["id"])] = c
	_check(by_id.has("a") and bool(by_id["a"]["ok"]),
		"critério (a): 0 literais inline no gerador")
	_check(by_id.has("c") and bool(by_id["c"]["ok"]),
		"critério (c): 0 literais Color(...) em scripts .gd")
	_check(by_id.has("d") and bool(by_id["d"]["ok"]),
		"critério (d): toda cor de PNG coberta por token ou MONSTER_ART")
	_check(by_id.has("e") and bool(by_id["e"]["ok"]),
		"critério (e): duplicatas apenas como aliases documentados")
	_check(by_id.has("f") and bool(by_id["f"]["ok"]) \
			and (data["legacy58"]["mapped"] as Dictionary).size() == 48,
		"critério (f): 48 hexes de ART_GUIDELINES 5.8 promovidos a token")
	_check(by_id.has("g") and bool(by_id["g"]["ok"]),
		"critério (g): palette.gd só declara constantes")
	_check(by_id.has("h") and bool(by_id["h"]["ok"]),
		"critério (h): literais de cena tem token equivalente")
	var pngs: Dictionary = data["pngs"]
	_check((pngs["uncovered"] as Array).is_empty(), "0 cores de PNG sem classificação")
	_check((pngs["files"] as Dictionary).size() == EXPECTED_PNG_COUNT,
		"%d PNGs analisados em assets/** (encontrados: %d)" % [EXPECTED_PNG_COUNT, (pngs["files"] as Dictionary).size()])
	_check(by_id.has("b") and bool(by_id["b"]["ok"]) and bool(by_id["b"].get("warning", false)) \
			and int(pngs["unique_total"]) == EXPECTED_BASELINE_COLORS,
		"critério (b): baseline de %d cores sem regressão (alerta: alvo 128 — D-16)" % EXPECTED_BASELINE_COLORS)
	_check(int(pngs["other_png_total"]) == EXPECTED_OTHER_PNG_COLORS and int(pngs["monster_png_total"]) == EXPECTED_MONSTER_PNG_COLORS,
		"corte de cores: %d em ambiente/personagem/UI + %d nas criaturas (encontradas: %d + %d)" % [EXPECTED_OTHER_PNG_COLORS, EXPECTED_MONSTER_PNG_COLORS, int(pngs["other_png_total"]), int(pngs["monster_png_total"])])
	var summary := AuditCore.format_report(data, false)
	var detail := AuditCore.format_report(data, true)
	_check(summary.contains("FAIL=0") and detail.length() > summary.length(),
		"relatório resumido e detalhado gerados")
	_check(summary.contains("Modo: resumido") and detail.contains("Modo: detalhado"),
		"modos de saída distinguidos no relatório")
	_check(AuditCore.exit_code(data) == 0, "exit_code = 0 com FAIL=0")
