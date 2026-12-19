extends SceneTree
## Capturas de referencia das etapas de arte (V1 em diante) - somente leitura.
##
## Mesma sequencia de cenas do audit_v0_capture.gd (que segue intocado como
## referencia da V0): instancia as cenas atuais, posiciona camera/jogador e
## salva os PNGs em docs/art_<tag>/captures. Nao altera arquivo funcional
## algum e nao sobrescreve tools/_preview.
##
## Uso (SEM --headless, precisa de janela):
##   godot --path . --script res://tools/capture_art.gd
##   godot --path . --script res://tools/capture_art.gd -- --tag=v2 --out=res://docs/art_v2/captures
##
## Rodar antes e depois de cada etapa: as capturas "antes" sao a referencia de
## regressao visual (para a V1, docs/audit_v0/captures).

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const DEFAULT_OUTPUT_DIR := "res://docs/art_v1/captures"
const DEFAULT_TAG := "v1"
const CropData = preload("res://scripts/farming/crop_data.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")
## Celula central de um dos capins altos da floresta (mesma da Etapa 7).
const PATCH_CELL := Vector2i(30, 27)
const TILE_SIZE := 16.0
## Celulas usadas para mostrar os estados do canteiro (mesmas da Etapa 3).
const PLOT_CELLS := [Vector2i(34, 25), Vector2i(35, 25), Vector2i(34, 26), Vector2i(35, 26)]
## Espaco livre abaixo do canteiro onde o jogador fica de frente para ele.
const FIELD_STAND_CELL := Vector2i(35, 27)
## Almas usadas apenas para ilustrar o painel de rubis.
const DEMO_SOUL_IDS := [
	MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID, MonsterCatalog.ZARVETH_ID,
]

var _main: Node
var _world: Node
var _regions: RegionManager
var _player: Player
var _camera: Camera2D
var _ui
var _field: Node2D
var _selection
var _battle: Control
var _manager: BattleManager
var _output_dir: String = DEFAULT_OUTPUT_DIR
var _tag: String = DEFAULT_TAG


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--tag="):
			_tag = arg.substr(6)
		elif arg.begins_with("--out="):
			_output_dir = arg.substr(6)
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_output_dir))
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	print("=== Capturas de arte - tag ", _tag, " em ", _output_dir, " ===")
	# 1) Nova partida: a selecao inicial do monstro aparece sozinha.
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(14)
	_regions = _main.get_node("Regions") as RegionManager
	_world = _main.get_node("DemoWorld")
	_ui = _main.get_node("GameUI")
	_player = _regions.get_player() as Player
	_camera = _player.get_node_or_null("Camera2D") as Camera2D
	_field = _world.get_node("FarmingField") as Node2D
	_selection = _ui.get_monster_selection()
	for child in _field.get_children():
		if child.has_method("advance_time"):
			child.set_process(false)
	await _capture(_name("01_monster_selection.png"))

	# 2) Confirma (Varkhan: pedir confirmacao + confirmar) e observa a fazenda.
	print("Confirmacao: pedido=", _selection.request_confirmation(),
		" | confirmado=", _selection.confirm_selection(),
		" | selecao aberta=", _selection.is_open())
	await _wait_physics(30)
	await _capture(_name("02_farm_overview.png"))

	# 3) Personagem em movimento, camera ampliada (zoom 4) para ler o sprite.
	_set_zoom(4.0)
	Input.action_press("move_right")
	await _wait_physics(10)
	await _capture(_name("03_player_walk_closeup.png"))
	Input.action_release("move_right")
	await _wait_physics(6)
	Input.action_press("move_down")
	await _wait_physics(10)
	await _capture(_name("04_player_walk_down_closeup.png"))
	Input.action_release("move_down")
	await _wait_physics(4)

	# 4) Canteiro com os quatro estados + indicador de selecao.
	_showcase_plots()
	_set_zoom(2.5)
	_place_player(FIELD_STAND_CELL)
	await _wait_physics(2)
	Input.action_press("move_up")
	await _wait_physics(2)
	Input.action_release("move_up")
	await _wait_physics(6)
	print("Alvo do canteiro: ", _field.get_target_plot() != null)
	await _capture(_name("05_farm_field_states.png"))

	# 5) Feedback de colheita (unico VFX hoje: sprite subindo e sumindo).
	await _press_interact()
	await _wait_physics(6)
	await _capture(_name("06_farm_harvest_feedback.png"))
	await _wait_physics(50)

	# 6) Inventario com itens.
	_inventory_node().add_item(ItemData.CARROT, 3)
	_ui.toggle_inventory()
	await _wait_frames(4)
	await _capture(_name("07_inventory.png"))
	_ui.toggle_inventory()
	await _wait_frames(3)

	# 7) Painel de venda.
	_ui.open_sell_panel()
	await _wait_frames(4)
	await _capture(_name("08_sell_panel.png"))
	_ui.close_panels()
	await _wait_frames(3)

	# 8) Floresta: vista geral na camera padrao.
	_set_zoom(2.0)
	_regions.change_region(RegionCatalog.FOREST_ID)
	await _wait_physics(20)
	_reset_camera()
	await _wait_physics(4)
	await _capture(_name("09_forest_overview.png"))

	# 9) Capim alto da floresta em zoom 2.5.
	_set_zoom(2.5)
	var patch_center := Vector2(PATCH_CELL.x, PATCH_CELL.y) * TILE_SIZE + Vector2(TILE_SIZE, TILE_SIZE) * 0.5
	_player.global_position = patch_center + Vector2(-20, 0)
	_reset_camera()
	await _wait_physics(6)
	await _capture(_name("10_forest_high_grass.png"))

	# 10) Painel de rubis de almas com 3 espacos ocupados.
	for id: StringName in DEMO_SOUL_IDS:
		GameState.get_soul_inventory().add_soul(id)
	_ui.open_soul_panel()
	await _wait_frames(4)
	await _capture(_name("11_soul_panel.png"))
	_ui.close_panels()
	await _wait_frames(3)

	# 11) Batalha (cena propria): inicio e rodada apos ataque.
	_main.queue_free()
	await _wait_frames(6)
	await _capture_battle()

	# 12) Prancha com as 14 criaturas do catalogo.
	await _capture_catalog()
	_finish()


func _finish() -> void:
	Input.action_release("move_right")
	Input.action_release("move_down")
	Input.action_release("move_up")
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.clear_selection()
	print("Capturas da tag ", _tag, " concluidas em ", _output_dir)
	quit(0)


## --- Apoio ------------------------------------------------------------------

func _name(suffix: String) -> String:
	return "%s_%s" % [_tag, suffix]


func _inventory_node() -> Node:
	return _main.get_node("Inventory")


func _place_player(cell: Vector2i) -> void:
	_player.global_position = Vector2(cell.x, cell.y) * TILE_SIZE + Vector2(TILE_SIZE, TILE_SIZE) * 0.5
	_player.velocity = Vector2.ZERO
	_reset_camera()


func _set_zoom(value: float) -> void:
	if _camera != null:
		_camera.zoom = Vector2(value, value)


func _reset_camera() -> void:
	if _camera != null:
		_camera.reset_smoothing()
		_camera.force_update_scroll()


func _showcase_plots() -> void:
	var prepared: Node = _field.get_plot_at(PLOT_CELLS[0])
	prepared.prepare()
	var seeded: Node = _field.get_plot_at(PLOT_CELLS[1])
	seeded.prepare()
	seeded.plant(CropData.CARROT)
	seeded.water()
	var growing: Node = _field.get_plot_at(PLOT_CELLS[2])
	growing.prepare()
	growing.plant(CropData.CARROT)
	growing.water()
	growing.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	var mature: Node = _field.get_plot_at(PLOT_CELLS[3])
	mature.prepare()
	mature.plant(CropData.CARROT)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING) + 0.1)


func _capture_battle() -> void:
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	_battle = packed.instantiate() as Control
	_battle.set("opponent_id", MonsterCatalog.NERITH_ID)
	_battle.set_action_delay(0.20)
	root.add_child(_battle)
	await _wait_frames(4)
	_manager = _battle.get_manager()
	var attack_button := _battle.get_node("ActionPanel/AttackButton") as Button
	print("Batalha: ", _manager.get_player().display_name, " x ",
		_manager.get_opponent().display_name, " | comeca=", _manager.get_current_side())
	await _capture(_name("12_battle_start.png"))
	await _wait_until_idle()
	await _wait_frames(3)
	attack_button.pressed.emit()
	await _wait_until_idle()
	await _wait_frames(3)
	print("Batalha apos ataque: HP ", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" vs ", _manager.get_opponent().hp, "/", _manager.get_opponent().max_hp)
	await _capture(_name("13_battle_after_attack.png"))
	_battle.queue_free()
	await _wait_frames(4)
	_battle = null


func _capture_catalog() -> void:
	var board := Control.new()
	board.size = Vector2(640, 360)
	var bg := ColorRect.new()
	bg.color = Color("14201a")
	bg.size = Vector2(640, 360)
	board.add_child(bg)
	var title := Label.new()
	title.text = "14 criaturas do catalogo (sprite 32x32)"
	title.position = Vector2(12, 8)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("e8f5d0"))
	board.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 7
	grid.position = Vector2(17, 32)
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for monster: MonsterData in MonsterCatalog.get_all():
		grid.add_child(_make_monster_card(monster))
	board.add_child(grid)
	root.add_child(board)
	await _wait_frames(4)
	await _capture(_name("14_monster_catalog.png"))
	board.queue_free()
	await _wait_frames(2)


func _make_monster_card(monster: MonsterData) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(82, 140)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1d2e22")
	style.border_color = Color("3d5a45")
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	card.add_child(box)
	var view := TextureRect.new()
	view.texture = monster.sprite
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.custom_minimum_size = Vector2(72, 64)
	box.add_child(view)
	var name_label := Label.new()
	name_label.text = monster.display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 9)
	name_label.add_theme_color_override("font_color", Color("f2f7e7"))
	box.add_child(name_label)
	var element_label := Label.new()
	element_label.text = monster.get_element_name()
	element_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	element_label.add_theme_font_size_override("font_size", 8)
	element_label.add_theme_color_override("font_color", Color("ffd479"))
	box.add_child(element_label)
	return card


func _press_interact() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	await _wait_physics(2)
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.physical_keycode = KEY_E
	release.pressed = false
	Input.parse_input_event(release)
	await _wait_physics(2)


func _wait_until_idle(max_frames: int = 1200) -> void:
	var frames := 0
	while _battle != null and is_instance_valid(_battle) and _battle.is_resolving() and frames < max_frames:
		await process_frame
		frames += 1


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var absolute: String = ProjectSettings.globalize_path(_output_dir.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name)
