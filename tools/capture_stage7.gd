extends SceneTree
## Gera capturas de tela da Etapa 7 (catalogo, capim alto, batalha selvagem e almas).
## Executar SEM --headless: godot --path . --script res://tools/capture_stage7.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const FOREST_SCENE_PATH := "res://scenes/world/regions/forest.tscn"
const OUTPUT_DIR := "res://tools/_preview"
## Celula central de um dos capins altos da floresta.
const PATCH_CELL := Vector2i(30, 27)
const TILE_SIZE := 16.0
const GRASS_ZOOM := Vector2(2.5, 2.5)
const DAY_CHANCE := 1.0
## Almas extras usadas apenas para mostrar o bau cheio (5/5) no painel.
const DEMO_SOUL_IDS := [
	MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID,
	MonsterCatalog.ZARVETH_ID, MonsterCatalog.DRAEVEN_ID,
]

var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _hud
var _panel: Control
var _grass: GrassEncounter


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	print("=== Capturas da Etapa 7 (catálogo, capim alto, almas e recompensas) ===")
	await _capture_catalog()
	await _capture_forest()
	await _capture_main_flow()
	_finish()


func _finish() -> void:
	Input.action_release("move_right")
	if _ui != null and is_instance_valid(_ui):
		_ui.close_panels()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.clear_selection()
	print("Capturas da Etapa 7 concluídas em ", OUTPUT_DIR)
	quit(0)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name)


func _patch_center() -> Vector2:
	return Vector2(PATCH_CELL.x, PATCH_CELL.y) * TILE_SIZE + Vector2(TILE_SIZE, TILE_SIZE) * 0.5


func _make_label(text: String, font_size: int, color: Color, position: Vector2,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.position = position
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## 1) Catalogo completo: 14 criaturas, elementos (duais em destaque) e chance de alma.
func _capture_catalog() -> void:
	var board := Control.new()
	board.size = Vector2(640, 360)
	var bg := ColorRect.new()
	bg.color = Color("14201a")
	bg.size = Vector2(640, 360)
	board.add_child(bg)
	board.add_child(_make_label("Catálogo da Etapa 7 - 14 criaturas (5 com dois elementos)",
		12, Color("e8f5d0"), Vector2(12, 8)))
	var grid := GridContainer.new()
	grid.columns = 7
	grid.position = Vector2(17, 32)
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	var dual_count := 0
	for monster: MonsterData in MonsterCatalog.get_all():
		if monster.has_secondary_element:
			dual_count += 1
		grid.add_child(_make_monster_card(monster))
	board.add_child(grid)
	board.add_child(_make_label("Rubi com alma: chance base no nível 1 (+5% por nível, máximo 95%)",
		9, Color("9fc2a6"), Vector2(12, 340)))
	root.add_child(board)
	await _wait_frames(3)
	print("Catálogo: %d criaturas | %d com dois elementos" % [
		MonsterCatalog.get_all().size(), dual_count])
	await _capture("stage7_01_catalog_14_creatures.png")
	board.queue_free()
	await _wait_frames(2)


func _make_monster_card(monster: MonsterData) -> PanelContainer:
	var dual: bool = monster.has_secondary_element
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(82, 140)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("33301a") if dual else Color("1d2e22")
	style.border_color = Color("e8b64c") if dual else Color("3d5a45")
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
	box.add_child(_make_label(monster.display_name, 9, Color("f2f7e7"),
		Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_make_label(monster.get_element_name(), 8,
		Color("ffd479") if dual else Color("9fc2a6"), Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_make_label("alma %d%%" % monster.soul_chance, 8, Color("c9b3e8"),
		Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_make_label("2 elementos" if dual else " ", 7,
		Color("ffd479"), Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER))
	return card


## 2) Floresta com a camera ampliada em cima de um capim alto (5 manchas, 70 celulas).
func _capture_forest() -> void:
	var packed: PackedScene = load(FOREST_SCENE_PATH) as PackedScene
	var forest := packed.instantiate() as Node2D
	root.add_child(forest)
	var camera := Camera2D.new()
	camera.zoom = GRASS_ZOOM
	camera.position = _patch_center()
	forest.add_child(camera)
	camera.make_current()
	await _wait_frames(4)
	print("Floresta: câmera no capim alto em ", _patch_center())
	await _capture("stage7_02_forest_high_grass.png")
	forest.queue_free()
	await _wait_frames(3)


## 3) Partida real: floresta com HUD, capim que abre a WildBattle, vitoria e almas.
func _capture_main_flow() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var packed: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_player = _regions.get_player() as Player
	_hud = _ui.get_node("HUD") as Control
	_panel = _ui.get_soul_panel()
	print("Partida: HUD em ", _hud.get_displayed_souls(), " | regiao=",
		_regions.get_current_region_id())
	_regions.change_region(RegionCatalog.FOREST_ID)
	await _wait_physics(6)
	var forest := _regions.get_current_instance()
	_grass = forest.get_node("GrassEncounters") as GrassEncounter
	_grass.encounter_chance = DAY_CHANCE
	_grass.check_interval = 0.1
	_grass.set_night(false)
	_grass.set_rng_seed(123)
	_player.global_position = _patch_center() + Vector2(-24, 0)
	# A camera segue o jogador com suavizacao: forca o enquadramento apos o teleporte.
	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
		camera.force_update_scroll()
	await _wait_physics(4)
	print("Floresta na partida: regiao=", _regions.get_current_region_id(),
		" | capim em ", _grass.position, " | jogador=", _player.global_position)
	await _capture("stage7_03_forest_with_hud.png")
	await _capture_wild_battle()


func _capture_wild_battle() -> void:
	Input.action_press("move_right")
	var battle: Control = await _wait_for_wild_battle(400)
	Input.action_release("move_right")
	if battle == null:
		push_error("Capim alto não abriu a batalha selvagem")
		return
	battle.set_action_delay(0.45)
	var manager: BattleManager = battle.get_manager()
	var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
	var return_button := battle.get_node("ActionPanel/ReturnButton") as Button
	var result_label := battle.get_node("ActionPanel/ResultLabel") as Label
	var opponent_id: StringName = battle.get(&"opponent_id")
	var monster: MonsterData = MonsterCatalog.get_monster(opponent_id)
	var reward_manager: SoulRewardManager = _main.get_reward_manager()
	var chance: int = reward_manager.effective_chance(monster, GameState.get_player_level())
	reward_manager.set_seed(_find_reward_seed(chance))
	print("Batalha selvagem: ", manager.get_player().display_name, " x ",
		manager.get_opponent().display_name, " (", monster.get_element_name(), ") | HP ",
		manager.get_player().hp, " vs ", manager.get_opponent().hp,
		" | chance de alma=", chance)
	await _wait_frames(3)
	await _capture("stage7_04_wild_battle_start.png")
	await _wait_for_player_turn(battle, manager)
	attack_button.pressed.emit()
	await _wait_frames(2)
	await _capture("stage7_05_wild_battle_attack.png")
	await _wait_for_player_turn(battle, manager)
	battle.set_action_delay(0.03)
	var rounds := 1
	while not manager.is_finished() and rounds < 80:
		await _wait_for_player_turn(battle, manager)
		if manager.is_finished():
			break
		rounds += 1
		attack_button.pressed.emit()
		await _wait_for_player_turn(battle, manager)
	await _wait_frames(4)
	print("Fim da batalha: ", result_label.text, " | golpes=", rounds,
		" | HP ", manager.get_player().hp, " | retorno visivel=", return_button.visible)
	await _capture("stage7_06_wild_battle_victory.png")
	return_button.pressed.emit()
	await _wait_frames(4)
	print("Depois da vitória: HUD=", _hud.get_displayed_souls(), " | aviso=",
		_hud.get_notice_text(), " | XP=", GameState.get_player_xp())
	await _capture("stage7_07_hud_soul_reward.png")
	_ui.open_soul_panel()
	await _wait_frames(3)
	print("Painel de almas: ", _panel.get_capacity_text(), " | espacos=",
		_panel.get_slot_names())
	await _capture("stage7_08_soul_panel_one.png")
	for id: StringName in DEMO_SOUL_IDS:
		GameState.get_soul_inventory().add_soul(id)
	await _wait_frames(3)
	print("Baú cheio de exemplo: HUD=", _hud.get_displayed_souls(), " | espacos=",
		_panel.get_slot_names())
	await _capture("stage7_09_soul_panel_full.png")
	_ui.close_soul_panel()
	await _wait_frames(2)


func _wait_for_wild_battle(max_frames: int) -> Control:
	for i in max_frames:
		var battle: Control = _main.get_active_battle()
		if battle != null:
			return battle
		await process_frame
	return null


func _wait_for_player_turn(battle: Control, manager: BattleManager, max_frames: int = 1200) -> void:
	for i in max_frames:
		if manager.is_finished():
			return
		if manager.is_player_turn() and not battle.is_resolving():
			return
		await process_frame


func _find_reward_seed(chance: int) -> int:
	for candidate in range(1, 5000):
		var rng := RandomNumberGenerator.new()
		rng.seed = candidate
		if rng.randf() * 100.0 < float(chance):
			return candidate
	return 0
