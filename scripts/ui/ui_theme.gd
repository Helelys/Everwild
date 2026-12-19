extends RefCounted
## Tema visual compartilhado do FarmRPG (Etapa V1).
##
## Fonte unica dos estilos de interface: cores (via scripts/art/palette.gd),
## tipografia (tamanhos, contorno e papeis) e caixas de estilo (botoes,
## cartoes, barra de vida, painel 9-patch). Os scripts de UI nao declaram mais
## `Color("hex")` nem repetem tabelas de estilo: chamam os helpers daqui.
##
## Uso:
##   const UiTheme := preload("res://scripts/ui/ui_theme.gd")
##   theme = UiTheme.shared()                                   # raiz de UI
##   UiTheme.style_button(button, 9, UiTheme.BUTTON_RADIUS_ROUNDED)
##
## O que a V1 NAO muda (ver docs/ART_AUDIT.md §11 V1): nenhuma dimensao,
## posicao, cor efetiva nem layout das telas existentes muda — os helpers
## reproduzem exatamente os valores que cada script ja aplicava, agora vindos
## dos tokens. A padronizacao visual (contorno 1, fonte pixel, botoes 9-patch)
## e' escopo da V4 (D-06/D-07).

const Palette := preload("res://scripts/art/palette.gd")

# --- Arte de interface (9-patch) ---
const PANEL_TEXTURE_PATH := "res://assets/ui/panel.png"
const PANEL_MARGIN := 8
const SLOT_TEXTURE_PATH := "res://assets/ui/slot.png"
const SLOT_MARGIN := 5

# --- Tipografia (padrao V1; ver ART_GUIDELINES.md secao 10.1) ---
## Titulo de tela cheia (menu principal); tamanho 16 previsto em UI-03.
const FONT_SIZE_DISPLAY := 16
## Logotipo do menu principal (excecao de tamanho: e' marca, nao texto corrido).
const FONT_SIZE_LOGO := 32
const FONT_SIZE_TITLE := 10
const FONT_SIZE_SECTION := 9
const FONT_SIZE_BODY := 8
const FONT_SIZE_SMALL := 7
const OUTLINE_ON_PANEL := 0
const OUTLINE_OVER_WORLD := 1
## Contorno 2 px das telas atuais (D-06); some na V4.
const OUTLINE_LEGACY := 2

const ROLE_TITLE := "title"
const ROLE_SECTION := "section"
const ROLE_BODY := "body"
const ROLE_SMALL := "small"
const ROLE_HUD := "hud"

# --- Raio de canto dos botoes ---
## Botoes das telas de venda e almas (hoje sem canto arredondado).
const BUTTON_RADIUS_FLAT := 0
## Botoes de batalha e selecao (hoje com canto 2 px; some na V4 — D-07).
const BUTTON_RADIUS_ROUNDED := 2

static var _shared_theme: Theme = null


## Tema compartilhado (instancia unica), aplicado as raizes de UI.
static func shared() -> Theme:
	if _shared_theme == null:
		_shared_theme = build_theme()
	return _shared_theme


## Constroi o tema com os estilos padrao da interface.
static func build_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = FONT_SIZE_BODY
	# Botoes: 4 estados visuais + foco invisivel (UI-07).
	theme.set_font_size("font_size", "Button", FONT_SIZE_BODY)
	theme.set_color("font_color", "Button", Palette.TEXT_LIGHT)
	theme.set_color("font_hover_color", "Button", Palette.TEXT_GOLD)
	theme.set_color("font_pressed_color", "Button", Palette.TEXT_GOLD)
	theme.set_color("font_focus_color", "Button", Palette.TEXT_LIGHT)
	theme.set_color("font_hover_pressed_color", "Button", Palette.TEXT_GOLD)
	theme.set_color("font_disabled_color", "Button", Palette.TEXT_DISABLED)
	theme.set_stylebox("normal", "Button", make_button_box(Palette.BUTTON_NORMAL))
	theme.set_stylebox("hover", "Button", make_button_box(Palette.BUTTON_HOVER))
	theme.set_stylebox("pressed", "Button", make_button_box(Palette.BUTTON_PRESSED))
	theme.set_stylebox("disabled", "Button", make_button_box(Palette.BUTTON_DISABLED))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	# Texto: corpo claro sobre painel escuro, sem contorno (UI-03/UI-04).
	theme.set_font_size("font_size", "Label", FONT_SIZE_BODY)
	theme.set_color("font_color", "Label", Palette.TEXT_LIGHT)
	theme.set_color("font_outline_color", "Label", Palette.TEXT_OUTLINE)
	theme.set_constant("outline_size", "Label", OUTLINE_ON_PANEL)
	# Painel 9-patch (mesma arte e margens dos NinePatchRect das cenas).
	var panel_box := panel_stylebox()
	if panel_box != null:
		theme.set_stylebox("panel", "PanelContainer", panel_box)
		theme.set_stylebox("panel", "Panel", panel_box)
	# Barra de vida (UI-09).
	theme.set_stylebox("background", "ProgressBar", hp_background())
	theme.set_stylebox("fill", "ProgressBar", hp_fill(1.0))
	return theme


## Caixa 9-patch do painel (panel.png, margem 8). null se a textura ainda nao
## estiver importada (execucao antes do primeiro import do projeto).
static func panel_stylebox() -> StyleBoxTexture:
	var texture := load(PANEL_TEXTURE_PATH) as Texture2D
	if texture == null:
		return null
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.texture_margin_left = PANEL_MARGIN
	box.texture_margin_top = PANEL_MARGIN
	box.texture_margin_right = PANEL_MARGIN
	box.texture_margin_bottom = PANEL_MARGIN
	return box


## LabelSettings de um papel tipografico (ROLE_*). null para papel desconhecido.
static func label_settings(role: String) -> LabelSettings:
	var settings := LabelSettings.new()
	match role:
		ROLE_TITLE:
			settings.font_size = FONT_SIZE_TITLE
			settings.font_color = Palette.TEXT_GOLD
			settings.outline_size = OUTLINE_OVER_WORLD
		ROLE_SECTION:
			settings.font_size = FONT_SIZE_SECTION
			settings.font_color = Palette.TEXT_GOLD
			settings.outline_size = OUTLINE_ON_PANEL
		ROLE_BODY:
			settings.font_size = FONT_SIZE_BODY
			settings.font_color = Palette.TEXT_LIGHT
			settings.outline_size = OUTLINE_ON_PANEL
		ROLE_SMALL:
			settings.font_size = FONT_SIZE_SMALL
			settings.font_color = Palette.TEXT_DIM
			settings.outline_size = OUTLINE_ON_PANEL
		ROLE_HUD:
			settings.font_size = FONT_SIZE_BODY
			settings.font_color = Palette.TEXT_GOLD
			settings.outline_size = OUTLINE_OVER_WORLD
		_:
			return null
	if settings.outline_size > 0:
		settings.outline_color = Palette.TEXT_OUTLINE
	return settings


## Caixa de botao: madeira do token + contorno de 1 px (UI-06/UI-07).
static func make_button_box(color: Color, corner_radius: int = BUTTON_RADIUS_FLAT) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = Palette.BUTTON_BORDER
	box.set_border_width_all(1)
	if corner_radius > 0:
		box.set_corner_radius_all(corner_radius)
	box.content_margin_left = 2.0
	box.content_margin_right = 2.0
	box.content_margin_top = 1.0
	box.content_margin_bottom = 1.0
	return box


## Aplica ao botao os 4 estados visuais + foco invisivel (substitui os antigos
## _style_button/_make_box repetidos em 5 scripts).
static func style_button(button: Button, font_size: int = FONT_SIZE_BODY,
		corner_radius: int = BUTTON_RADIUS_FLAT) -> void:
	if button == null:
		return
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	button.add_theme_color_override("font_hover_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_pressed_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_disabled_color", Palette.TEXT_DISABLED)
	button.add_theme_stylebox_override("normal", make_button_box(Palette.BUTTON_NORMAL, corner_radius))
	button.add_theme_stylebox_override("hover", make_button_box(Palette.BUTTON_HOVER, corner_radius))
	button.add_theme_stylebox_override("pressed", make_button_box(Palette.BUTTON_PRESSED, corner_radius))
	button.add_theme_stylebox_override("disabled", make_button_box(Palette.BUTTON_DISABLED, corner_radius))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


## Cartao da selecao de monstro: 3 fundos + borda de destaque (UI-06).
static func card_box(selected: bool, hovered: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	if selected:
		box.bg_color = Palette.CARD_BG_SELECTED
	elif hovered:
		box.bg_color = Palette.CARD_BG_HOVER
	else:
		box.bg_color = Palette.CARD_BG
	box.border_color = Palette.CARD_BORDER_SELECTED if selected else Palette.CARD_BORDER
	box.set_border_width_all(2 if selected else 1)
	box.set_corner_radius_all(2)
	return box


## Fundo da barra de vida (UI-09).
static func hp_background() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.HP_BG
	box.border_color = Palette.HP_BORDER
	box.set_border_width_all(1)
	box.set_corner_radius_all(2)
	return box


## Cor do preenchimento da barra de vida conforme a faixa (UI-09).
static func hp_color(ratio: float) -> Color:
	if ratio <= 0.25:
		return Palette.HP_LOW
	if ratio <= 0.5:
		return Palette.HP_MID
	return Palette.HP_HIGH


## Preenchimento da barra de vida na faixa correspondente.
static func hp_fill(ratio: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = hp_color(ratio)
	box.set_corner_radius_all(1)
	return box


## Contador numerico do slot de inventario (contorno 2 px legado — D-06).
static func style_slot_count(label: Label) -> void:
	if label == null:
		return
	label.add_theme_font_size_override("font_size", FONT_SIZE_SMALL)
	label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	label.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	label.add_theme_constant_override("outline_size", OUTLINE_LEGACY)
