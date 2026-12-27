extends Control
## HUD discreto: moedas do jogador, rubis de almas, relogio (dia, hora e
## sol/lua, no canto de cima a direita), lembrete das teclas e um aviso
## temporario de recompensa (Etapa 7).
##
## Visual (reforma da HUD, 2026-12-19): cada bloco e' uma plaquinha
## (scripts/ui/hud_plate.gd) - pergaminho para moedas e almas, madeira escura
## para o aviso e a dica de teclas. O aviso cresce na largura do texto e fica
## centrado no alto da tela.

## Tempo (segundos) que o aviso de recompensa fica na tela.
const NOTICE_DURATION: float = 3.5
## Folga horizontal (px) entre o texto do aviso e a borda da plaquinha.
const NOTICE_PADDING: int = 12
## Largura minima e maxima da plaquinha do aviso.
const NOTICE_MIN_WIDTH: int = 80
const NOTICE_MAX_WIDTH: int = 400

@onready var _coins_label: Label = $WalletPanel/CoinsLabel
@onready var _souls_label: Label = $SoulsPanel/SoulsLabel
@onready var _notice_label: Label = $NoticeLabel
@onready var _notice_plate: Control = $NoticePlate
@onready var _day_label: Label = $ClockPanel/DayLabel
@onready var _time_label: Label = $ClockPanel/TimeLabel
@onready var _clock_icon: Control = $ClockPanel/ClockIcon

var _notice_remaining: float = 0.0
## Barra de energia (canto de baixo a direita), criada em _ready.
var _energy_bar: Control
var _energy_text: String = ""

const EnergyBarScript := preload("res://scripts/ui/energy_bar.gd")
## Tamanho e posicao da barra (coordenadas da tela base 640x360).
const ENERGY_BAR_SIZE := Vector2(146, 13)
const ENERGY_BAR_POSITION := Vector2(6, 32)
const HudPlateScript := preload("res://scripts/ui/hud_plate.gd")
const Palette := preload("res://scripts/art/palette.gd")
## Placa da missao atual, embaixo do relogio (tela base 640x360).
## Barra de equipamentos (hotbar.gd), centralizada embaixo da tela.
const HOTBAR_MARGIN := 4
var _hotbar: Hotbar

const QUEST_RECT := Rect2(452, 34, 182, 38)

var _quest_plate: Control
var _quest_label: Label
## Aviso de conquista (2026-12-20): placa escura com o trofeu, logo abaixo do
## aviso comum, no alto da tela. Varias conquistas seguidas fazem fila.
const ACHIEVEMENT_RECT := Rect2(220, 32, 200, 30)
const ACHIEVEMENT_DURATION: float = 4.0
const TROPHY_ICON := preload("res://art/ui/fine/trophy.png")
var _achievement_plate: Control
var _achievement_name: Label
var _achievement_queue: Array[String] = []
var _achievement_remaining: float = 0.0


func _ready() -> void:
	for icon: String in ["WalletPanel/CoinIcon", "SoulsPanel/RubyIcon"]:
		FineBox.dress(get_node(icon) as CanvasItem)
	_coins_label.text = "0"
	_souls_label.text = "0/%d" % SoulInventory.CAPACITY
	_notice_label.text = ""
	_set_notice_visible(false)
	set_process(false)
	_energy_bar = EnergyBarScript.new()
	_energy_bar.name = "EnergyBar"
	_energy_bar.size = ENERGY_BAR_SIZE
	_energy_bar.position = ENERGY_BAR_POSITION
	add_child(_energy_bar)
	_hotbar = Hotbar.new()
	_hotbar.name = "Hotbar"
	add_child(_hotbar)
	_hotbar.position = Vector2(roundf((640.0 - _hotbar.size.x) / 2.0), 360.0 - _hotbar.size.y - HOTBAR_MARGIN)
	_build_quest_plate()
	_build_achievement_plate()
	# Opcoes > Jogo > "Mostrar dicas de teclas" liga/desliga a placa de dicas.
	var settings := GameSettings.instance(self)
	if settings != null:
		_apply_hints(bool(settings.get_value(&"show_hints")))
		settings.setting_changed.connect(func(key: StringName, value: Variant) -> void:
			if key == &"show_hints":
				_apply_hints(bool(value)))


## Placa "Missao" (escondida enquanto nao ha missao ativa).
func _build_quest_plate() -> void:
	_quest_plate = HudPlateScript.new()
	_quest_plate.name = "QuestPlate"
	_quest_plate.position = QUEST_RECT.position
	_quest_plate.size = QUEST_RECT.size
	add_child(_quest_plate)
	var title := Label.new()
	title.name = "QuestTitle"
	title.text = "Missão"
	title.position = Vector2(7, 3)
	title.size = Vector2(QUEST_RECT.size.x - 14, 10)
	title.add_theme_font_size_override("font_size", 7)
	title.add_theme_color_override("font_color", Palette.WOOD_SHADE)
	title.add_theme_constant_override("outline_size", 0)
	_quest_plate.add_child(title)
	_quest_label = Label.new()
	_quest_label.name = "QuestLabel"
	_quest_label.position = Vector2(7, 13)
	_quest_label.size = Vector2(QUEST_RECT.size.x - 14, 22)
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.add_theme_font_size_override("font_size", 7)
	_quest_label.add_theme_color_override("font_color", Palette.HUD_INK)
	_quest_label.add_theme_constant_override("outline_size", 0)
	_quest_label.add_theme_constant_override("line_spacing", -2)
	_quest_plate.add_child(_quest_label)
	_quest_plate.visible = false


func _build_achievement_plate() -> void:
	_achievement_plate = HudPlateScript.new()
	_achievement_plate.name = "AchievementPlate"
	_achievement_plate.set("style", 1)
	_achievement_plate.position = ACHIEVEMENT_RECT.position
	_achievement_plate.size = ACHIEVEMENT_RECT.size
	add_child(_achievement_plate)
	var icon := TextureRect.new()
	icon.name = "Trophy"
	ItemIcon.dress(icon)
	icon.texture = TROPHY_ICON
	icon.position = Vector2(6, 7)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_achievement_plate.add_child(icon)
	var caption := Label.new()
	caption.name = "Caption"
	caption.text = "Conquista desbloqueada!"
	caption.position = Vector2(26, 3)
	caption.size = Vector2(ACHIEVEMENT_RECT.size.x - 32, 11)
	caption.add_theme_font_size_override("font_size", 7)
	caption.add_theme_color_override("font_color", Palette.GOLD)
	caption.add_theme_constant_override("outline_size", 0)
	_achievement_plate.add_child(caption)
	_achievement_name = Label.new()
	_achievement_name.name = "AchievementName"
	_achievement_name.position = Vector2(26, 14)
	_achievement_name.size = Vector2(ACHIEVEMENT_RECT.size.x - 32, 13)
	_achievement_name.add_theme_font_size_override("font_size", 8)
	_achievement_name.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	_achievement_name.add_theme_constant_override("outline_size", 0)
	_achievement_plate.add_child(_achievement_name)
	_achievement_plate.visible = false


## Mostra (ou poe na fila) o aviso de uma conquista nova.
func show_achievement(title: String) -> void:
	_achievement_queue.append(title)
	if not _achievement_plate.visible:
		_next_achievement()
	set_process(true)


## Titulo da conquista no aviso agora ("" sem aviso).
func get_achievement_text() -> String:
	return _achievement_name.text if _achievement_plate.visible else ""


func _next_achievement() -> void:
	if _achievement_queue.is_empty():
		_achievement_plate.visible = false
		return
	_achievement_name.text = _achievement_queue.pop_front()
	SfxPlayer.play(&"achievement")
	_achievement_remaining = ACHIEVEMENT_DURATION
	_achievement_plate.visible = true


## Mostra o objetivo da missao atual; texto vazio esconde a placa.
func get_hotbar() -> Hotbar:
	return _hotbar


func show_quest(text: String) -> void:
	_quest_label.text = text
	_quest_plate.visible = not text.is_empty()


## Objetivo mostrado agora ("" sem missao).
func get_quest_text() -> String:
	return _quest_label.text if _quest_plate.visible else ""


func _apply_hints(show: bool) -> void:
	var plate := get_node_or_null("HintPlate") as CanvasItem
	if plate != null:
		plate.visible = show


func _process(delta: float) -> void:
	if _achievement_plate != null and _achievement_plate.visible:
		_achievement_remaining -= delta
		if _achievement_remaining <= 0.0:
			_next_achievement()
	if _notice_remaining > 0.0:
		_notice_remaining = maxf(0.0, _notice_remaining - delta)
		if _notice_remaining <= 0.0:
			_set_notice_visible(false)
			_notice_label.text = ""
	if _notice_remaining <= 0.0 and (_achievement_plate == null or not _achievement_plate.visible):
		set_process(false)


## Atualiza o saldo exibido (chamado por game_ui.gd ao ouvir coins_changed).
func show_coins(coins: int) -> void:
	if _coins_label != null:
		_coins_label.text = str(maxi(0, coins))


func get_displayed_coins() -> String:
	return _coins_label.text if _coins_label != null else ""


## Atualiza o contador de almas ("2/5").
func show_souls(count: int, capacity: int) -> void:
	if _souls_label != null:
		_souls_label.text = "%d/%d" % [maxi(0, count), maxi(1, capacity)]


func get_displayed_souls() -> String:
	return _souls_label.text if _souls_label != null else ""


## Atualiza o relogio ("Dia 3", "18:40", lua quando `night`).
func show_clock(day: int, time_text: String, night: bool) -> void:
	if _day_label == null:
		return
	_day_label.text = Season.label(day)
	_time_label.text = time_text
	_clock_icon.set("night", night)


func get_displayed_clock() -> String:
	return "%s %s" % [_day_label.text, _time_label.text] if _day_label != null else ""


## Atualiza a barra de energia (main.gd liga ao sinal energy_changed).
func show_energy(current: int, maximum: int, mid_ratio: float = 0.5, low_ratio: float = 0.2) -> void:
	if _energy_bar == null:
		return
	var top := maxi(1, maximum)
	_energy_bar.set("mid_ratio", mid_ratio)
	_energy_bar.set("low_ratio", low_ratio)
	_energy_bar.set("ratio", float(clampi(current, 0, top)) / float(top))
	_energy_text = "%d/%d" % [clampi(current, 0, top), top]
	_energy_bar.tooltip_text = "Energia " + _energy_text


## Energia exibida ("80/100"); vazio antes do primeiro show_energy.
func get_displayed_energy() -> String:
	return _energy_text


func get_energy_bar() -> Control:
	return _energy_bar


## Exibe um aviso temporario (recompensa de batalha, por exemplo).
func show_notice(text: String, seconds: float = NOTICE_DURATION) -> void:
	if _notice_label == null:
		return
	_notice_label.text = text
	_layout_notice()
	_set_notice_visible(not text.is_empty())
	_notice_remaining = maxf(0.0, seconds)
	set_process(not _notice_label.text.is_empty())


func get_notice_text() -> String:
	if _notice_label == null or not _notice_label.visible:
		return ""
	return _notice_label.text


func _set_notice_visible(value: bool) -> void:
	_notice_label.visible = value
	if _notice_plate != null:
		_notice_plate.visible = value


## Ajusta a plaquinha (e o rotulo) a largura do texto, centrados na tela.
func _layout_notice() -> void:
	if _notice_plate == null:
		return
	var font: Font = _notice_label.get_theme_font(&"font")
	var font_size: int = _notice_label.get_theme_font_size(&"font_size")
	var text_width: int = 0
	if font != null:
		text_width = int(ceil(font.get_string_size(_notice_label.text, HORIZONTAL_ALIGNMENT_LEFT,
			-1, font_size).x))
	var width: int = clampi(text_width + NOTICE_PADDING * 2, NOTICE_MIN_WIDTH, NOTICE_MAX_WIDTH)
	var left: int = int((size.x - float(width)) * 0.5)
	_notice_plate.position = Vector2(left, _notice_plate.position.y)
	_notice_plate.size = Vector2(width, _notice_plate.size.y)
	_notice_label.position = Vector2(left, _notice_label.position.y)
	_notice_label.size = Vector2(width, _notice_label.size.y)
