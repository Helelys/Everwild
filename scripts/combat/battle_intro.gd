class_name BattleIntro
extends Control
## Entrada da batalha (2026-12-24), so' visual: dois clarões sobre o mapa,
## losangos que fecham a tela, e a batalha se abre com cada Lumon entrando
## pelo seu lado e a HUD deslizando. Chefe ganha uma faixa com o nome.
##
## A batalha ja' existe (e as regras ja' comecaram) por baixo; esta camada
## segura os cliques ate' acabar. Clique, E ou Enter pulam.

## A tela foi coberta e a batalha apareceu.
signal revealed
## Um Lumon chegou ao lugar (o no do painel dele).
signal landed(panel: Control)
## Terminou (ou foi pulada).
signal finished

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const FLASH_TIME := 0.36
const CLOSE_TIME := 0.34
const OPEN_TIME := 0.36
const SLIDE_TIME := 0.42
## Momento em que a batalha aparece (tela toda coberta).
const REVEAL_AT := FLASH_TIME + CLOSE_TIME + 0.05
const TOTAL := REVEAL_AT + 0.75
const BOSS_EXTRA := 0.9
## Antes disto um clique nao pula (evita pular sem querer).
const SKIP_AFTER := 0.25
const FLASH_ALPHA := 0.55
const CELL := 32
## Quanto a varredura atrasa de um lado ao outro da tela.
const SPREAD := 0.9
## Faixa do chefe: abaixo dos Lumons, some antes dos comandos chegarem.
const BAND := Rect2(0, 244, 640, 44)

var _time := 0.0
var _covered: Array[CanvasItem] = []
var _slides: Array[Dictionary] = []
var _revealed := false
var _done := false
var _banner: Label


## `covered`: nos escondidos ate' a tela fechar. `slides`: [{"node", "from"
## (deslocamento inicial), "delay", "lumon"}]. `boss_name` vazio = batalha comum.
func play(covered: Array[CanvasItem], slides: Array[Dictionary], boss_name: String = "") -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_covered = covered
	for item in _covered:
		item.modulate.a = 0.0
	for slide in slides:
		var node := slide["node"] as Control
		_slides.append({"node": node, "home": node.position, "from": slide["from"],
			"delay": float(slide.get("delay", 0.0)), "lumon": bool(slide.get("lumon", false)), "there": false})
	if boss_name != "":
		_banner = Label.new()
		_banner.text = boss_name
		_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_banner.position = BAND.position
		_banner.size = BAND.size
		_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_banner.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_LOGO)
		_banner.add_theme_color_override("font_color", Palette.TEXT_GOLD)
		_banner.add_theme_color_override("font_outline_color", Palette.INK_DARK)
		_banner.add_theme_constant_override("outline_size", 6)
		_banner.visible = false
		add_child(_banner)


func is_revealed() -> bool:
	return _revealed


func total_time() -> float:
	return TOTAL + (BOSS_EXTRA if _banner != null else 0.0)


## Vai direto ao fim: tudo no lugar.
func skip() -> void:
	if _done:
		return
	_done = true
	_reveal()
	for slide in _slides:
		_arrive(slide)
	finished.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if _done or _time < SKIP_AFTER:
		return
	var click: bool = event is InputEventMouseButton and event.pressed \
		and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	if click or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		skip()


func _process(delta: float) -> void:
	# Um quadro lento (carregar a arte) nao pula a animacao.
	_time += minf(delta, 0.05)
	if _time >= REVEAL_AT:
		_reveal()
		for slide in _slides:
			_move(slide, _time - REVEAL_AT)
	if _time >= total_time():
		skip()
		return
	if _banner != null:
		_banner.visible = _time >= REVEAL_AT + 0.45 and _time < total_time() - 0.42
	queue_redraw()


func _reveal() -> void:
	if _revealed:
		return
	_revealed = true
	for item in _covered:
		if is_instance_valid(item):
			item.modulate.a = 1.0
	revealed.emit()


func _move(slide: Dictionary, time: float) -> void:
	if slide["there"]:
		return
	var t := clampf((time - float(slide["delay"])) / SLIDE_TIME, 0.0, 1.0)
	if t >= 1.0:
		_arrive(slide)
		return
	(slide["node"] as Control).position = ((slide["home"] as Vector2) + (slide["from"] as Vector2) * pow(1.0 - t, 3.0)).round()


func _arrive(slide: Dictionary) -> void:
	if slide["there"]:
		return
	slide["there"] = true
	(slide["node"] as Control).position = slide["home"]
	if slide["lumon"]:
		landed.emit(slide["node"])


func _draw() -> void:
	if _time < FLASH_TIME:
		# Dois clarões que apagam depressa.
		var t := fmod(_time, FLASH_TIME * 0.5) / (FLASH_TIME * 0.5)
		draw_rect(Rect2(Vector2.ZERO, size), Color(Color.WHITE, FLASH_ALPHA * (1.0 - t)))
	elif _time < REVEAL_AT:
		_draw_wipe((_time - FLASH_TIME) / CLOSE_TIME, false)
	elif _time < REVEAL_AT + OPEN_TIME:
		_draw_wipe((_time - REVEAL_AT) / OPEN_TIME, true)
	if _banner != null and _banner.visible:
		draw_rect(BAND, Color(Palette.INK_DARK, 0.85))
		draw_rect(Rect2(BAND.position, Vector2(BAND.size.x, 2)), Palette.GOLD)
		draw_rect(Rect2(BAND.position + Vector2(0, BAND.size.y - 2), Vector2(BAND.size.x, 2)), Palette.GOLD)


## Losangos que crescem (fechar) ou encolhem (abrir), da esquerda para a direita.
func _draw_wipe(progress: float, opening: bool) -> void:
	var p := clampf(progress, 0.0, 1.0) * (1.0 + SPREAD)
	for y in range(0, int(size.y) + CELL, CELL):
		for x in range(0, int(size.x) + CELL, CELL):
			var local := clampf(p - SPREAD * float(x) / maxf(1.0, size.x), 0.0, 1.0)
			var half := roundf(float(CELL) * ((1.0 - local) if opening else local))
			if half < 1.0:
				continue
			var c := Vector2(x, y)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -half), c + Vector2(half, 0),
				c + Vector2(0, half), c + Vector2(-half, 0)]), Palette.INK_DARK)
