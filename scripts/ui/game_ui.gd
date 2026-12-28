extends CanvasLayer
## Interface do jogo: HUD de moedas, painel de inventario, painel de venda,
## painel de rubis de almas, painel do bau e tela de selecao inicial do monstro.
##
## Faz a ponte entre a interface e os sistemas: escuta o saldo de economy.gd e
## o bau de almas (SoulInventory), mostra/oculta os paineis (I ou Esc abrem o
## inventario, com as abas; R abre os rubis de almas; Esc fecha paineis) e abre a
## venda quando a caixa de vendas pede (sinal interaction_requested). A
## selecao inicial e' aberta por main.gd em uma nova partida: enquanto ela
## esta aberta, o teclado do mundo fica bloqueado e o sinal monster_selected
## avisa main.gd para liberar o jogador. Nenhuma regra de venda/estoque vive
## aqui: o painel apenas chama economy.sell. A recompensa de batalha e' apenas
## exibida (aviso no HUD + mensagem no painel de almas).

## Reemitido quando o jogador confirma o monstro inicial (ver monster_selection).
signal monster_selected(monster_id: StringName)
## "Usar" num item da mochila (main.gd decide o que fazer; ex.: fincar o totem).
signal item_use_requested(item_id: StringName)
## Pedido do painel do totem para arranca-lo do chao (main.gd).
signal totem_pull_requested(totem: FarmTotem)

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Palette := preload("res://scripts/art/palette.gd")
const ChestPanelScript := preload("res://scripts/ui/chest_panel.gd")
const TotemPanelScript := preload("res://scripts/ui/totem_panel.gd")
const DialogBoxScript := preload("res://scripts/ui/dialog_box.gd")
const SmithPanelScript := preload("res://scripts/ui/smith_panel.gd")
const WardrobePanelScript := preload("res://scripts/ui/wardrobe_panel.gd")
const RecipePanelScript := preload("res://scripts/ui/recipe_panel.gd")
const LumonBoardPanelScript := preload("res://scripts/ui/lumon_board_panel.gd")
const ProjectsPanelScript := preload("res://scripts/ui/projects_panel.gd")
const DiaryPanelScript := preload("res://scripts/ui/diary_panel.gd")
const MapPanelScript := preload("res://scripts/ui/map_panel.gd")
const FriendsPanelScript := preload("res://scripts/ui/friends_panel.gd")
const RancherPanelScript := preload("res://scripts/ui/rancher_panel.gd")
const HousePanelScript := preload("res://scripts/ui/house_upgrade_panel.gd")
const CookPanelScript := preload("res://scripts/ui/cook_panel.gd")
const SalesPanelScript := preload("res://scripts/ui/sales_panel.gd")
const FeedPanelScript := preload("res://scripts/ui/feed_panel.gd")
const ComputerPanelScript := preload("res://scripts/ui/lumon_computer_panel.gd")
const AwakenPanelScript := preload("res://scripts/ui/awaken_panel.gd")
const ElevatorPanelScript := preload("res://scripts/ui/elevator_panel.gd")
const ConfirmPanelScript := preload("res://scripts/ui/confirm_panel.gd")
const ShopPanelScript := preload("res://scripts/ui/shop_panel.gd")
const AchievementsPanelScript := preload("res://scripts/ui/achievements_panel.gd")
const LumonarioPanelScript := preload("res://scripts/ui/lumonario_panel.gd")
const CraftPanelScript := preload("res://scripts/ui/craft_panel.gd")
const SystemPanelScript := preload("res://scripts/ui/system_panel.gd")
const PLAYER_GROUP: StringName = &"player"
const TOGGLE_INVENTORY_ACTION: StringName = &"toggle_inventory"
const TOGGLE_SOULS_ACTION: StringName = &"toggle_souls"
const TOGGLE_DIARY_ACTION: StringName = &"toggle_diary"
const TOGGLE_MAP_ACTION: StringName = &"toggle_map"
const TOGGLE_FRIENDS_ACTION: StringName = &"toggle_friends"
const CANCEL_ACTION: StringName = &"ui_cancel"
const INTERACT_ACTION: StringName = &"interact"

@onready var _hud: Control = $HUD
@onready var _inventory_panel: Control = $InventoryPanel
@onready var _sell_panel: Control = $SellPanel
@onready var _monster_selection: Control = $MonsterSelection
@onready var _soul_panel: Control = $SoulInventoryPanel

var _inventory: Inventory
var _economy: Economy
var _soul_inventory: SoulInventory
var _last_reward: Dictionary = {}
## Dia mostrado no resumo da mochila (vem de show_clock).
var _day := 1
## Painel do bau da cabana (montado por codigo em _ready).
var _chest_panel: Control
## Painel do totem de plantacao (montado por codigo em _ready).
var _totem_panel: Control
## Caixa de dialogo dos moradores e painel da venda/hospital (por codigo).
var _dialog_box: Control
var _shop_panel: Control
var _smith_panel: Control
var _wardrobe_panel: Control
## Reforma da casa (marceneira Dalva, 2026-12-21).
var _house_panel: Control
var _rancher_panel: Control
var _recipe_panel: Control
var _projects_panel: Control
var _lumon_board_panel: Control
## Diario de Aurora: a missao principal (2026-12-23).
var _diary_panel: Control
var _map_panel: Control
var _friends_panel: Control
## Despertar de rubis com a Iara (2026-12-22).
var _awaken_panel: Control
var _computer_panel: Control
## Fogao e "quem come?" (2026-12-23).
var _cook_panel: Control
var _sales_panel: Control
var _feed_panel: Control
var _elevator_panel: Control
## Pergunta de sim ou nao (alerta de missao).
var _confirm_panel: Control
## Aba de conquistas da mochila (por codigo).
var _achievements_panel: Control
## Aba Lumonario (2026-12-22).
var _lumonario_panel: Control
## Abas de craft (tambem usada pela bancada) e do menu (por codigo).
var _craft_panel: Control
var _system_panel: Control
## Cutscene (2026-12-21): faixas pretas, letreiro e aviso de pular.
var _cutscene_mode: bool = false
var _letterbox: Control
var _card: Label
var _skip_hint: Label
## Sons das telas (ver _process e _play_coins).
const QUIET_FRAMES := 10
var _panel_was_open := false
var _chest_was_open := false
var _coins_heard := 0
var _bound_frame := 0


func _ready() -> void:
	_apply_theme()
	_inventory_panel.visible = false
	_sell_panel.visible = false
	_monster_selection.visible = false
	_soul_panel.visible = false
	_monster_selection.connect(&"monster_confirmed", _on_monster_confirmed)
	_inventory_panel.connect(&"tab_requested", _on_tab_requested)
	_soul_panel.connect(&"tab_requested", _on_tab_requested)
	_chest_panel = ChestPanelScript.new()
	_chest_panel.name = "ChestPanel"
	add_child(_chest_panel)
	_totem_panel = TotemPanelScript.new()
	_totem_panel.name = "TotemPanel"
	add_child(_totem_panel)
	_totem_panel.connect(&"pull_requested", func(totem: FarmTotem) -> void: totem_pull_requested.emit(totem))
	_inventory_panel.connect(&"use_requested", func(item_id: StringName) -> void: item_use_requested.emit(item_id))
	_shop_panel = ShopPanelScript.new()
	_shop_panel.name = "ShopPanel"
	add_child(_shop_panel)
	_smith_panel = SmithPanelScript.new()
	_smith_panel.name = "SmithPanel"
	add_child(_smith_panel)
	_wardrobe_panel = WardrobePanelScript.new()
	_wardrobe_panel.name = "WardrobePanel"
	add_child(_wardrobe_panel)
	_wardrobe_panel.connect(&"look_changed", func() -> void: _inventory_panel.refresh_look())
	_house_panel = HousePanelScript.new()
	_house_panel.name = "HouseUpgradePanel"
	add_child(_house_panel)
	_rancher_panel = RancherPanelScript.new()
	_rancher_panel.name = "RancherPanel"
	add_child(_rancher_panel)
	_recipe_panel = RecipePanelScript.new()
	_recipe_panel.name = "RecipePanel"
	add_child(_recipe_panel)
	_projects_panel = ProjectsPanelScript.new()
	_projects_panel.name = "ProjectsPanel"
	add_child(_projects_panel)
	_lumon_board_panel = LumonBoardPanelScript.new()
	_lumon_board_panel.name = "LumonBoardPanel"
	add_child(_lumon_board_panel)
	_diary_panel = DiaryPanelScript.new()
	_diary_panel.name = "DiaryPanel"
	add_child(_diary_panel)
	_map_panel = MapPanelScript.new()
	_map_panel.name = "MapPanel"
	add_child(_map_panel)
	_friends_panel = FriendsPanelScript.new()
	_friends_panel.name = "FriendsPanel"
	add_child(_friends_panel)
	_awaken_panel = AwakenPanelScript.new()
	_awaken_panel.name = "AwakenPanel"
	add_child(_awaken_panel)
	_cook_panel = CookPanelScript.new()
	_cook_panel.name = "CookPanel"
	add_child(_cook_panel)
	_sales_panel = SalesPanelScript.new()
	_sales_panel.name = "SalesPanel"
	add_child(_sales_panel)
	_feed_panel = FeedPanelScript.new()
	_feed_panel.name = "FeedPanel"
	add_child(_feed_panel)
	_computer_panel = ComputerPanelScript.new()
	_computer_panel.name = "LumonComputerPanel"
	add_child(_computer_panel)
	_elevator_panel = ElevatorPanelScript.new()
	_elevator_panel.name = "ElevatorPanel"
	add_child(_elevator_panel)
	_confirm_panel = ConfirmPanelScript.new()
	_confirm_panel.name = "ConfirmPanel"
	add_child(_confirm_panel)
	_achievements_panel = AchievementsPanelScript.new()
	_achievements_panel.name = "AchievementsPanel"
	add_child(_achievements_panel)
	_achievements_panel.connect(&"tab_requested", _on_tab_requested)
	_lumonario_panel = LumonarioPanelScript.new()
	_lumonario_panel.name = "LumonarioPanel"
	add_child(_lumonario_panel)
	_lumonario_panel.connect(&"tab_requested", _on_tab_requested)
	_craft_panel = CraftPanelScript.new()
	_craft_panel.name = "CraftPanel"
	add_child(_craft_panel)
	_craft_panel.connect(&"tab_requested", _on_tab_requested)
	_system_panel = SystemPanelScript.new()
	_system_panel.name = "SystemPanel"
	add_child(_system_panel)
	_system_panel.connect(&"tab_requested", _on_tab_requested)
	_build_cutscene_overlay()
	_dialog_box = DialogBoxScript.new()
	_dialog_box.name = "DialogBox"
	add_child(_dialog_box)
	# A lista de teclas apareceria por tras do retrato.
	_dialog_box.visibility_changed.connect(func() -> void:
		(_hud.get_node("HintPlate") as Control).visible = not _dialog_box.visible)


## Aplica o tema compartilhado (Etapa V1) as raizes de UI. O tema cobre o que
## cada no nao sobrescreve; os estilos por no continuam vindo de UiTheme.
func _apply_theme() -> void:
	var shared: Theme = UiTheme.shared()
	for panel: Control in [_hud, _inventory_panel, _sell_panel, _monster_selection, _soul_panel]:
		if panel != null:
			panel.theme = shared


## Liga a interface aos sistemas (chamado por main.gd). O bau de almas e' o de
## GameState por padrao (fonte unica da partida).
func bind(inventory: Inventory, economy: Economy, soul_inventory: SoulInventory = null) -> void:
	_inventory = inventory
	_economy = economy
	_inventory_panel.bind(_inventory)
	_sell_panel.bind(_inventory, _economy)
	_chest_panel.bind(_inventory)
	_soul_inventory = soul_inventory if soul_inventory != null else GameState.get_soul_inventory()
	_totem_panel.bind(_inventory, _soul_inventory)
	_shop_panel.bind(_inventory, _economy)
	_craft_panel.bind(_inventory)
	_cook_panel.bind(_inventory)
	_feed_panel.bind(_inventory)
	_projects_panel.bind(_inventory, _economy)
	_lumon_board_panel.bind(_inventory)
	_diary_panel.bind(_inventory)
	if _soul_panel.has_method("bind_items"):
		_soul_panel.call("bind_items", _inventory)
	if not _soul_inventory.changed.is_connected(_on_souls_changed):
		_soul_inventory.changed.connect(_on_souls_changed)
	if _soul_panel.has_method("bind"):
		_soul_panel.call("bind", _soul_inventory)
	if not _economy.coins_changed.is_connected(_on_coins_changed):
		_economy.coins_changed.connect(_on_coins_changed)
	_hud.show_coins(_economy.get_coins())
	_coins_heard = _economy.get_coins()
	_bound_frame = Engine.get_process_frames()
	_refresh_souls()


## Abre a interface de venda (chamada pela caixa de vendas ao pressionar E).
func open_sell_panel() -> void:
	if _sell_panel == null or _sell_panel.is_open():
		return
	_inventory_panel.close()
	_soul_panel.close()
	_sell_panel.open()


## Abre o painel do bau (chamado pelo bau ao pressionar E).
func open_chest_panel(chest: Chest) -> void:
	if _chest_panel == null or _chest_panel.is_open():
		return
	_inventory_panel.close()
	_sell_panel.close()
	_soul_panel.close()
	_chest_panel.open(chest)


## Abre o painel do totem (chamado pelo totem ao pressionar E).
func open_totem_panel(totem: FarmTotem) -> void:
	if _totem_panel == null or _totem_panel.is_open():
		return
	_inventory_panel.close()
	_sell_panel.close()
	_soul_panel.close()
	_chest_panel.close()
	_totem_panel.open(totem)


func close_totem_panel() -> void:
	_totem_panel.close()


func is_totem_panel_open() -> bool:
	return _totem_panel != null and _totem_panel.is_open()


func get_totem_panel() -> Control:
	return _totem_panel


func get_inventory_panel() -> Control:
	return _inventory_panel


## Conversa com um morador (main.gd). O sinal `finished` da caixa avisa o fim.
# ---------------------------------------------------------------- cutscene

const LETTERBOX_HEIGHT := 22.0


func _build_cutscene_overlay() -> void:
	_letterbox = Control.new()
	_letterbox.name = "Letterbox"
	_letterbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	_letterbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letterbox.visible = false
	add_child(_letterbox)
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.name = "Top" if top else "Bottom"
		bar.color = Palette.INK_DARK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top:
			bar.offset_bottom = LETTERBOX_HEIGHT
		else:
			bar.offset_top = -LETTERBOX_HEIGHT
		_letterbox.add_child(bar)
	_skip_hint = Label.new()
	_skip_hint.name = "SkipHint"
	_skip_hint.text = "Segure Esc para pular"
	_skip_hint.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_skip_hint.add_theme_color_override("font_color", Palette.TEXT_DIM)
	_skip_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_hint.offset_left = -130
	_skip_hint.offset_top = -17
	_skip_hint.offset_right = -8
	_skip_hint.offset_bottom = -5
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_letterbox.add_child(_skip_hint)
	_card = Label.new()
	_card.name = "CutsceneCard"
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_card.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_DISPLAY)
	_card.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.visible = false
	add_child(_card)


## Liga/desliga o modo cutscene: esconde a HUD, mostra as faixas pretas e
## bloqueia o teclado (menos a caixa de dialogo).
func set_cutscene_mode(on: bool) -> void:
	_cutscene_mode = on
	close_panels()
	_hud.visible = not on
	_letterbox.visible = on
	if not on:
		hide_card()
		set_skip_progress(0.0)


func is_cutscene_mode() -> bool:
	return _cutscene_mode


## Letreiro no meio da tela, por cima de tudo (inclusive do escurecer).
func show_card(text: String) -> void:
	_card.text = text
	_card.visible = true
	move_child(_card, get_child_count() - 1)


func hide_card() -> void:
	_card.visible = false


func get_card_text() -> String:
	return _card.text if _card.visible else ""


## Aviso "Segure Esc para pular": aparece mais forte enquanto Esc e' segurado.
func set_skip_progress(ratio: float) -> void:
	if _skip_hint == null:
		return
	var r := clampf(ratio, 0.0, 1.0)
	_skip_hint.add_theme_color_override("font_color", Palette.TEXT_GOLD if r > 0.0 else Palette.TEXT_DIM)
	_skip_hint.text = "Segure Esc para pular" if r <= 0.0 else "Pulando... %d%%" % int(r * 100.0)


## `choices` e `required`: ver dialog_box.gd.
func open_dialog(speaker: String, lines: PackedStringArray, choices: PackedStringArray = PackedStringArray(), required: bool = false) -> void:
	close_panels()
	_dialog_box.open(speaker, lines, choices, required)


func is_dialog_open() -> bool:
	return _dialog_box != null and _dialog_box.is_open()


func get_dialog_box() -> Control:
	return _dialog_box


## Venda ou hospital (depois da conversa com o balconista).
func open_shop_panel(title: String, stock: Array[StringName], hospital: bool = false) -> void:
	close_panels()
	_shop_panel.open(title, stock, hospital)


func is_shop_panel_open() -> bool:
	return _shop_panel != null and _shop_panel.is_open()


## Melhorias do ferreiro (depois da conversa com ele).
func open_smith_panel(title: String) -> void:
	close_panels()
	_smith_panel.open(title)


func get_smith_panel() -> Control:
	return _smith_panel


## Provador do atelie (depois da conversa com o Valentim).
func open_wardrobe_panel(title: String) -> void:
	close_panels()
	_wardrobe_panel.open(title)


func get_wardrobe_panel() -> Control:
	return _wardrobe_panel


## Reforma da casa (depois da conversa com a marceneira).
func open_house_panel(title: String) -> void:
	close_panels()
	_house_panel.open(title)


func get_house_panel() -> Control:
	return _house_panel


## Lumons de criacao a' venda (depois da conversa com o fazendeiro).
func open_rancher_panel(title: String) -> void:
	close_panels()
	_rancher_panel.open(title)


func get_rancher_panel() -> Control:
	return _rancher_panel


## Receitas do dia na taverna (depois da conversa com o taverneiro).
func open_recipe_panel(title: String, day: int) -> void:
	close_panels()
	_recipe_panel.open(title, day)


## Quadro dos projetos da vila.
func open_projects_panel() -> void:
	close_panels()
	_projects_panel.open()


## Diario da missao principal (at_tree: aberto na arvore, da' para entregar).
func open_diary_panel(at_tree: bool = false) -> void:
	close_panels()
	_diary_panel.open(at_tree)


func get_diary_panel() -> Control:
	return _diary_panel


## Mapa do vale (tecla M).
func open_map_panel() -> void:
	close_panels()
	_map_panel.open()


func get_map_panel() -> Control:
	return _map_panel


## Amizades com os jovens da vila (tecla K).
func open_friends_panel() -> void:
	close_panels()
	_friends_panel.open(Season.today)


func get_friends_panel() -> Control:
	return _friends_panel


## Quadro dos Lumons da fazenda (ajudantes e expedicoes).
func open_lumon_board() -> void:
	close_panels()
	_lumon_board_panel.open()


func get_lumon_board_panel() -> Control:
	return _lumon_board_panel


func get_projects_panel() -> Control:
	return _projects_panel


func get_recipe_panel() -> Control:
	return _recipe_panel


## Despertar de rubis (depois da conversa com a Iara).
func open_awaken_panel(title: String) -> void:
	close_panels()
	_awaken_panel.open(title)


func get_awaken_panel() -> Control:
	return _awaken_panel


## Computador dos Lumons (cabana e centro de pesquisa).
## Fogao: `kitchen` = o da cozinha do Casarao (todos os pratos).
func open_cook_panel(kitchen: bool) -> void:
	close_panels()
	_cook_panel.open(kitchen)


func get_cook_panel() -> Control:
	return _cook_panel


## Vendas de ontem, de manha (`report` = Economy.settle()).
func open_sales_panel(report: Dictionary) -> void:
	close_panels()
	_sales_panel.open(report)


func get_sales_panel() -> Control:
	return _sales_panel


## "Quem come?": voce ou um Lumon da equipe.
func open_feed_panel(item_id: StringName) -> void:
	close_panels()
	_feed_panel.open(item_id)


func get_feed_panel() -> Control:
	return _feed_panel


func open_computer_panel() -> void:
	close_panels()
	_computer_panel.open()


func get_computer_panel() -> Control:
	return _computer_panel


## Elevador da caverna (paradas 1, 5, 10, ...).
func open_elevator_panel(stops: Array[int]) -> void:
	close_panels()
	_elevator_panel.open(stops)


func get_elevator_panel() -> Control:
	return _elevator_panel


## Pergunta de sim ou nao; a resposta sai no sinal answered(yes) do painel.
func open_confirm(title: String, text: String, yes_text: String = "Sim", no_text: String = "Não",
		cancel_is_no: bool = true) -> void:
	_confirm_panel.open(title, text, yes_text, no_text, cancel_is_no)


func get_confirm_panel() -> Control:
	return _confirm_panel


func is_confirm_open() -> bool:
	return _confirm_panel != null and _confirm_panel.is_open()


func is_elevator_panel_open() -> bool:
	return _elevator_panel != null and _elevator_panel.is_open()


func get_shop_panel() -> Control:
	return _shop_panel


func is_chest_panel_open() -> bool:
	return _chest_panel != null and _chest_panel.is_open()


## Relogio da HUD (main.gd chama a cada passo do DayClock).
func show_clock(day: int, time_text: String, night: bool) -> void:
	_hud.show_clock(day, time_text, night)
	if day != _day:
		_day = day
		_refresh_summary()


## Barra de energia da HUD.
func show_energy(current: int, maximum: int, mid_ratio: float = 0.5, low_ratio: float = 0.2) -> void:
	_hud.show_energy(current, maximum, mid_ratio, low_ratio)


func get_hud() -> Control:
	return _hud


## Placa da missao atual na HUD ("" esconde).
func show_quest(text: String) -> void:
	_hud.show_quest(text)


## Aviso temporario no topo da HUD.
func show_notice(text: String, seconds: float = 3.5) -> void:
	_hud.show_notice(text, seconds)


func get_chest_panel() -> Control:
	return _chest_panel


func is_sell_panel_open() -> bool:
	return _sell_panel.is_open()


func is_inventory_open() -> bool:
	return _inventory_panel.is_open()


## Abre a selecao inicial do monstro (nova partida, chamada por main.gd).
func open_monster_selection() -> void:
	if _monster_selection == null:
		return
	_inventory_panel.close()
	_sell_panel.close()
	_soul_panel.close()
	_monster_selection.open()


func is_monster_selection_open() -> bool:
	return _monster_selection != null and _monster_selection.is_open()


func get_monster_selection() -> Control:
	return _monster_selection


## True quando algum painel sobreposto (inventario/venda/almas) esta aberto.
func is_panel_open() -> bool:
	return is_inventory_open() or is_sell_panel_open() or is_soul_panel_open() or is_chest_panel_open() \
		or is_totem_panel_open() or is_dialog_open() or is_shop_panel_open() or _smith_panel.is_open() or _wardrobe_panel.is_open() or _house_panel.is_open() or _rancher_panel.is_open() or _recipe_panel.is_open() or _projects_panel.is_open() or _lumon_board_panel.is_open() or _diary_panel.is_open() or _map_panel.is_open() or _friends_panel.is_open() or _awaken_panel.is_open() or _computer_panel.is_open() or _cook_panel.is_open() or _feed_panel.is_open() or _sales_panel.is_open() or is_achievements_panel_open() or is_lumonario_panel_open() \
		or is_craft_panel_open() or is_system_panel_open() or is_elevator_panel_open() or is_confirm_open()


func toggle_inventory() -> void:
	if not _inventory_panel.is_open():
		_soul_panel.close()
		_achievements_panel.close()
		_lumonario_panel.close()
		_craft_panel.close()
		_system_panel.close()
		_refresh_summary()
	_inventory_panel.toggle()


## Abas da mochila: troca entre a mochila e os monstros capturados.
func _on_tab_requested(tab: StringName) -> void:
	if tab == &"achievements":
		open_achievements_panel()
	elif tab == &"craft":
		open_craft_panel()
	elif tab == &"system":
		open_system_panel()
	elif tab == &"monsters":
		open_soul_panel()
	elif tab == &"lumonario":
		open_lumonario_panel()
	elif not _inventory_panel.is_open():
		toggle_inventory()


## Resumo da parte de baixo da mochila (dia, moedas e monstros).
func _refresh_summary() -> void:
	if _economy == null or _soul_inventory == null:
		return
	_inventory_panel.set_summary(_day, _economy.get_coins(),
		"%d/%d" % [_soul_inventory.count(), _soul_inventory.get_capacity()])


## Painel de rubis de almas (tecla R).
func open_soul_panel() -> void:
	if _soul_panel == null or _soul_panel.is_open():
		return
	_inventory_panel.close()
	close_panels()
	_soul_panel.open()


func close_soul_panel() -> void:
	if _soul_panel != null:
		_soul_panel.close()


func toggle_soul_panel() -> void:
	if _soul_panel.is_open():
		close_soul_panel()
		return
	open_soul_panel()


func is_soul_panel_open() -> bool:
	return _soul_panel != null and _soul_panel.is_open()


func get_soul_panel() -> Control:
	return _soul_panel


## Aba de conquistas (pelas abas da mochila).
func open_achievements_panel() -> void:
	close_panels()
	_achievements_panel.open()


func is_achievements_panel_open() -> bool:
	return _achievements_panel != null and _achievements_panel.is_open()


func get_achievements_panel() -> Control:
	return _achievements_panel


## Aba Lumonario (pelas abas da mochila).
func open_lumonario_panel() -> void:
	close_panels()
	_lumonario_panel.open()


func is_lumonario_panel_open() -> bool:
	return _lumonario_panel != null and _lumonario_panel.is_open()


func get_lumonario_panel() -> Control:
	return _lumonario_panel


## Craft: a aba do menu ou, com `bench`, a bancada de trabalho.
func open_craft_panel(bench: Workbench = null) -> void:
	close_panels()
	_craft_panel.open(bench)


func is_craft_panel_open() -> bool:
	return _craft_panel != null and _craft_panel.is_open()


func get_craft_panel() -> Control:
	return _craft_panel


## Aba do menu (opcoes, tela inicial, sair).
func open_system_panel() -> void:
	close_panels()
	_system_panel.open()


func is_system_panel_open() -> bool:
	return _system_panel != null and _system_panel.is_open()


func get_system_panel() -> Control:
	return _system_panel


## Esc no mapa abre a mochila, menos quando o jogador esta' preso (batalha,
## dormindo, conversa).
func _can_open_menu() -> bool:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP)
	return player == null or not player.has_method("is_control_enabled") or bool(player.call("is_control_enabled"))


## Aviso de conquista nova na HUD.
func show_achievement(id: StringName) -> void:
	_hud.show_achievement(Achievements.title(id))
	if is_achievements_panel_open():
		_achievements_panel.refresh()


## Fecha todos os paineis sobrepostos (usado antes de iniciar uma batalha).
func close_panels() -> void:
	_inventory_panel.close()
	_sell_panel.close()
	close_soul_panel()
	_achievements_panel.close()
	_lumonario_panel.close()
	_craft_panel.close()
	_system_panel.close()
	_chest_panel.close()
	_totem_panel.close()
	if _shop_panel != null:
		_shop_panel.close()
	if _smith_panel != null:
		_smith_panel.close()
	if _wardrobe_panel != null:
		_wardrobe_panel.close()
	if _house_panel != null:
		_house_panel.close()
	if _rancher_panel != null:
		_rancher_panel.close()
	if _recipe_panel != null:
		_recipe_panel.close()
	if _projects_panel != null:
		_projects_panel.close()
	if _lumon_board_panel != null:
		_lumon_board_panel.close()
	if _diary_panel != null:
		_diary_panel.close()
	if _map_panel != null:
		_map_panel.close()
	if _friends_panel != null:
		_friends_panel.close()
	if _awaken_panel != null:
		_awaken_panel.close()
	if _computer_panel != null:
		_computer_panel.close()
	if _cook_panel != null:
		_cook_panel.close()
	if _sales_panel != null:
		_sales_panel.close()
	if _feed_panel != null:
		_feed_panel.close()
	if _elevator_panel != null:
		_elevator_panel.close()
	if _confirm_panel != null:
		_confirm_panel.close()


## Exibe a recompensa de uma batalha: mensagem no painel de almas e aviso
## temporario no HUD; o contador de almas e' atualizado pelo sinal changed.
func show_soul_reward(result: Dictionary) -> void:
	_last_reward = result.duplicate()
	var message: String = String(result.get("message", ""))
	var found: bool = bool(result.get("found", false))
	if _soul_panel.has_method("show_message"):
		_soul_panel.call("show_message", message, found)
	if not message.is_empty():
		_hud.show_notice(message)
	_refresh_souls()


func get_last_reward() -> Dictionary:
	return _last_reward


## Aperto do botao direito do mouse.
static func is_right_click(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_RIGHT


func _input(event: InputEvent) -> void:
	# Cutscene: so' a caixa de dialogo recebe teclas (E avanca); o resto do
	# teclado nao abre paineis nem chega ao mundo. Esc e' lido pelo
	# CutscenePlayer (segurar para pular).
	if _cutscene_mode and event is InputEventKey:
		if _dialog_box.is_choosing():
			_dialog_box.handle_choice_key(event)
		elif _dialog_box.is_open() and (event.is_action_pressed(INTERACT_ACTION) or event.is_action_pressed(&"ui_accept")):
			_dialog_box.advance()
		get_viewport().set_input_as_handled()
		return
	# Selecao inicial do monstro: bloqueia teclado/acoes do mundo enquanto a
	# tela esta aberta, mas deixa passar o mouse (cartoes e botoes da selecao).
	if _monster_selection.is_open():
		if event is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	# Conversa: E/Enter/espaco avancam, Esc fecha; nada vaza para o mundo.
	if _dialog_box.is_open():
		if event.is_action_pressed(CANCEL_ACTION):
			_dialog_box.cancel()
			get_viewport().set_input_as_handled()
		elif _dialog_box.is_choosing() and event is InputEventKey:
			_dialog_box.handle_choice_key(event)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(INTERACT_ACTION) or event.is_action_pressed(&"ui_accept"):
			_dialog_box.advance()
			get_viewport().set_input_as_handled()
		elif is_right_click(event):
			# Botao direito avanca como o E, mas nao responde perguntas.
			if not _dialog_box.is_choosing():
				_dialog_box.advance()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _confirm_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION):
			_confirm_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION) \
				or event.is_action_pressed(INTERACT_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _elevator_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_elevator_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _diary_panel.is_open() and event.is_action_pressed(TOGGLE_DIARY_ACTION):
		_diary_panel.close()
		get_viewport().set_input_as_handled()
		return
	if _map_panel.is_open() and event.is_action_pressed(TOGGLE_MAP_ACTION):
		_map_panel.close()
		get_viewport().set_input_as_handled()
		return
	if _friends_panel.is_open() and event.is_action_pressed(TOGGLE_FRIENDS_ACTION):
		_friends_panel.close()
		get_viewport().set_input_as_handled()
		return
	for panel: Control in [_diary_panel, _map_panel, _friends_panel, _cook_panel, _feed_panel, _recipe_panel, _projects_panel, _lumon_board_panel]:
		if panel.is_open():
			if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
				panel.close()
				get_viewport().set_input_as_handled()
			elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
				get_viewport().set_input_as_handled()
			return
	if _computer_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_computer_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _awaken_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_awaken_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _rancher_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_rancher_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _house_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_house_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _sales_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_sales_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _wardrobe_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_wardrobe_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _smith_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_smith_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _shop_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_shop_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	# Tratado antes de qualquer _unhandled_input (lotes/caixa de vendas), para
	# que E/I/R/Esc nao escapem para o mundo enquanto a venda esta aberta.
	if _sell_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION):
			_sell_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(INTERACT_ACTION) or event.is_action_pressed(TOGGLE_INVENTORY_ACTION) \
				or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _totem_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_totem_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _chest_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(INTERACT_ACTION):
			_chest_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			get_viewport().set_input_as_handled()
		return
	# A tela de opcoes trata o proprio teclado; o resto nao vaza para o mundo.
	if is_system_panel_open() and _system_panel.is_options_open():
		if event.is_action_pressed(CANCEL_ACTION):
			(_system_panel.get_node("OptionsMenu") as OptionsMenu).close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION) \
				or event.is_action_pressed(INTERACT_ACTION):
			get_viewport().set_input_as_handled()
		return
	if is_craft_panel_open() and _craft_panel.is_at_table() and event.is_action_pressed(INTERACT_ACTION):
		_craft_panel.close()
		get_viewport().set_input_as_handled()
		return
	if _achievements_panel.is_open() or _lumonario_panel.is_open() or is_craft_panel_open() or is_system_panel_open():
		if event.is_action_pressed(CANCEL_ACTION):
			_achievements_panel.close()
			_lumonario_panel.close()
			_craft_panel.close()
			_system_panel.close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION):
			toggle_inventory()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_SOULS_ACTION):
			open_soul_panel()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(INTERACT_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _soul_panel.is_open():
		if event.is_action_pressed(CANCEL_ACTION) or event.is_action_pressed(TOGGLE_SOULS_ACTION):
			close_soul_panel()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(TOGGLE_INVENTORY_ACTION):
			# Como as abas: I troca direto para a mochila.
			toggle_inventory()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(INTERACT_ACTION):
			get_viewport().set_input_as_handled()
		return
	if _inventory_panel.is_open() and is_right_click(event):
		# Botao direito com a mochila aberta: "Usar" no item selecionado.
		_inventory_panel.call("use_selected")
		get_viewport().set_input_as_handled()
		return
	if _inventory_panel.is_open() and event.is_action_pressed(CANCEL_ACTION):
		_inventory_panel.close()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(TOGGLE_DIARY_ACTION) and not is_panel_open() and _can_open_menu():
		open_diary_panel()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(TOGGLE_FRIENDS_ACTION) and not is_panel_open() and _can_open_menu():
		open_friends_panel()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(TOGGLE_MAP_ACTION) and not is_panel_open() and _can_open_menu():
		open_map_panel()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(TOGGLE_SOULS_ACTION):
		toggle_soul_panel()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(TOGGLE_INVENTORY_ACTION) \
			or (event.is_action_pressed(CANCEL_ACTION) and not is_panel_open() and _can_open_menu()):
		toggle_inventory()
		get_viewport().set_input_as_handled()


## Som de abrir e fechar telas, num lugar so' (o bau tem o dele; a conversa, a
## voz de quem fala).
func _process(_delta: float) -> void:
	var chest := is_chest_panel_open()
	var open := not is_dialog_open() and is_panel_open()
	if open == _panel_was_open:
		return
	_panel_was_open = open
	if open:
		_chest_was_open = chest
		SfxPlayer.play(&"chest_open" if chest else &"ui_open")
	else:
		SfxPlayer.play(&"chest_close" if _chest_was_open else &"ui_close")


## Moedas entrando ou saindo (as do jogo salvo, ao carregar, nao contam).
func _play_coins(coins: int) -> void:
	var before := _coins_heard
	_coins_heard = coins
	if Engine.get_process_frames() - _bound_frame > QUIET_FRAMES and coins != before:
		SfxPlayer.play(&"coin" if coins > before else &"buy")


func _on_coins_changed(coins: int) -> void:
	_play_coins(coins)
	_hud.show_coins(coins)
	_refresh_summary()


func _on_souls_changed() -> void:
	_refresh_souls()


func _refresh_souls() -> void:
	if _soul_inventory == null:
		return
	_hud.show_souls(_soul_inventory.count(), _soul_inventory.get_capacity())
	_refresh_summary()


func _on_monster_confirmed(monster_id: StringName) -> void:
	monster_selected.emit(monster_id)