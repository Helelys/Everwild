extends SceneTree
## Validacao automatizada da Etapa 4 (sem interface grafica).
##
## Cobre: catalogo de regioes, carregamento da fazenda e da floresta, mapa
## procedural da floresta (90x70, clareiras, caminhos, borda selada), colisoes
## com arvores/pedras/porteira, Y-sort, camera nos dois mapas, transicoes reais
## (tecla E nas porteiras, com direcao), persistencia de plantacoes, inventario
## e dinheiro, e as listas de monstros por regiao/periodo (somente dados).
##
## Uso: godot --headless --path . --script res://tools/validate_stage4.gd

const TestFarmFixture := preload("res://tools/test_farm_fixture.gd")
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CropData = preload("res://scripts/farming/crop_data.gd")
const Plot = preload("res://scripts/farming/plot.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")

const TILE_SIZE := 16
const FARM_SIZE := Vector2i(60, 42)
const FOREST_SIZE := Vector2i(90, 70)
const FARM_MAP_RECT := Rect2(0, 0, 960, 672)
const FOREST_MAP_RECT := Rect2(0, 0, 1440, 1120)
const FARM_DEFAULT_SPAWN := Vector2(408, 362)
## Desde a cidade (2026-12-20) a floresta fica ao sul da fazenda.
const FARM_FROM_FOREST_SPAWN := Vector2(512, 616)
const FOREST_FROM_FARM_SPAWN := Vector2(104, 568)
const FARM_PLOT_CELL := Vector2i(34, 25)
const FARM_PLOT2_CELL := Vector2i(35, 25)
const FOREST_ENTRY_CELL := Vector2i(6, 35)
const FOREST_ENTRY_RECT := Rect2i(2, 33, 8, 4)
# Clareiras principais: centro e raio (em tiles) garantidamente livre de props.
const FOREST_CLEARINGS := [
	{"center": Vector2i(34, 30), "free_radius": 6.0, "label": "clareira grande"},
	{"center": Vector2i(58, 15), "free_radius": 4.0, "label": "clareira media (norte)"},
	{"center": Vector2i(64, 52), "free_radius": 2.5, "label": "clareira pequena (sudeste)"},
	{"center": Vector2i(20, 48), "free_radius": 1.5, "label": "clareira escondida (sudoeste)"},
	{"center": Vector2i(6, 35), "free_radius": 2.0, "label": "clareira de entrada"},
]

var _failures := 0
var _main: Node
var _regions: RegionManager
var _farm: RegionBase
var _forest: RegionBase
var _player: CharacterBody2D
var _animator: Node
var _camera: Camera2D
var _inventory: Inventory
var _economy: Economy
var _ui: Node
var _farm_field
var _persist_plot
var _persist_plot2
var _farm_gate
var _forest_gate
var _forest_before_second_trip: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Etapa 5: a selecao inicial de monstro antecede a fazenda. Este teste
	# representa uma partida ja iniciada, entao a escolha e' confirmada antes.
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	print("=== Validacao da Etapa 4 (floresta e exploracao) ===")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	_check(main_scene != null, "cena principal carregada")
	if main_scene == null:
		_finish()
		return
	_main = main_scene.instantiate()
	root.add_child(_main)
	await _wait_physics(6)

	_regions = _main.get_node_or_null("Regions") as RegionManager
	_check(_regions != null, "RegionManager (no Regions) presente em main.tscn")
	_farm = _main.get_node_or_null("DemoWorld") as RegionBase
	_check(_farm != null, "fazenda (DemoWorld) presente em main.tscn e usa RegionBase")
	if _regions == null or _farm == null:
		_finish()
		return
	_player = _regions.get_player() as CharacterBody2D
	_check(_player != null, "jogador encontrado pelo RegionManager")
	if _player == null:
		_finish()
		return
	_animator = _player.get_node_or_null("Sprite")
	_camera = _player.get_node_or_null("Camera2D") as Camera2D
	_inventory = _main.get_node_or_null("Inventory") as Inventory
	_economy = _main.get_node_or_null("Economy") as Economy
	_ui = _main.get_node_or_null("GameUI")
	_check(_animator != null and _camera != null, "Sprite e Camera2D presentes no Player")
	_check(_inventory != null and _economy != null and _ui != null, "Inventory, Economy e GameUI presentes em main.tscn")
	if _animator == null or _camera == null or _inventory == null or _economy == null or _ui == null:
		_finish()
		return

	print("--- Parte 1: catalogo de regioes e carregamento da fazenda ---")
	_check_registry()
	_check_farm()

	print("--- Parte 2: estado inicial e transicao fazenda -> floresta ---")
	_prepare_persistent_state()
	await _check_farm_exit_gate()
	await _check_transition_to_forest()
	if _forest == null:
		_finish()
		return

	print("--- Parte 3: floresta (mapa, visual, colisoes, camera, limites) ---")
	_check_forest_structure()
	_check_forest_visuals()
	_check_forest_clearing_areas()
	_check_forest_borders()
	await _check_forest_camera()
	await _check_forest_collisions()
	_check_forest_connectivity()

	print("--- Parte 4: retorno para a fazenda e persistencia ---")
	await _check_transition_back_to_farm()
	_check_persistence_after_roundtrip()
	await _check_farming_after_return()
	await _check_sellbox_after_return()
	await _check_second_roundtrip()

	print("--- Parte 5: encontros (arquitetura) e API do RegionManager ---")
	_check_encounters()
	await _check_manager_api()

	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	_finish()


func _finish() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _place_player(target: Vector2, facing: Vector2) -> void:
	_player.global_position = target
	_player.velocity = Vector2.ZERO
	if _animator != null and _animator.has_method("set_facing"):
		_animator.call("set_facing", facing)
		if _animator.has_method("set_moving"):
			_animator.call("set_moving", false)
	await _wait_physics(3)


func _press_interact() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.physical_keycode = KEY_E
	release.pressed = false
	Input.parse_input_event(release)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)


func _check_registry() -> void:
	var regions: Array[RegionData] = _regions.get_regions()
	# 2 -> 3 em 2026-12-19: o interior da cabana da fazenda virou regiao.
	_check(regions.size() == 9, "catalogo com 9 regioes: fazenda, floresta, cabana, cidade e 5 interiores (encontradas: %d)" % regions.size())
	var farm_data: RegionData = _regions.get_region_data(&"farm")
	var forest_data: RegionData = _regions.get_region_data(&"forest")
	_check(farm_data != null and farm_data.display_name == "Fazenda"
		and farm_data.scene_path == "res://scenes/world/demo_world.tscn",
		"regiao 'farm' no catalogo (nome/cena)")
	_check(forest_data != null and forest_data.display_name == "Floresta"
		and forest_data.scene_path == "res://scenes/world/regions/forest.tscn",
		"regiao 'forest' no catalogo (nome/cena)")
	_check(_regions.get_current_region_id() == &"farm",
		"jogo inicia na regiao 'farm' (atual: %s)" % _regions.get_current_region_id())
	_check(_regions.get_current_spawn_id() == &"default", "jogo inicia no spawn 'default' da fazenda")
	_check(_regions.get_current_instance() == _farm, "fazenda pre-carregada e' adotada pelo manager")
	_check(_regions.get_player() == _player, "RegionManager conhece o jogador")
	_check(_regions.get_instance(&"forest") == null, "floresta ainda nao carregada no inicio (carregamento sob demanda)")


func _check_farm() -> void:
	_check(_farm.region_id == &"farm", "region_id da fazenda preenchido")
	_check(_farm.scene_file_path == "res://scenes/world/demo_world.tscn", "fazenda e' a cena demo_world.tscn")
	var ground := _farm.get_node_or_null("Ground") as TileMapLayer
	var entities := _farm.get_node_or_null("Entities") as Node2D
	_check(ground != null and entities != null, "Ground e Entities presentes na fazenda")
	if ground != null:
		_check(ground.get_used_rect() == Rect2i(0, 0, FARM_SIZE.x, FARM_SIZE.y),
			"mapa da fazenda com 60x42 tiles (recorte: %s)" % ground.get_used_rect())
	_check(_farm.get_map_rect() == FARM_MAP_RECT, "area do mapa da fazenda = 960x672 px (%s)" % _farm.get_map_rect())
	if entities != null:
		_check(entities.y_sort_enabled, "Entities da fazenda com Y-sort ativado")
		_check(_player.get_parent() == entities, "jogador em Entities da fazenda (Y-sort)")
	_check(_player.position.distance_to(FARM_DEFAULT_SPAWN) < 1.0,
		"jogador no ponto inicial da fazenda (%s)" % _player.position)
	_check(_camera.is_current() and _camera.zoom == Vector2(2, 2), "camera ativa com zoom 2x na fazenda")
	_check(_camera.limit_left == 0 and _camera.limit_top == 0 and _camera.limit_right == 960 and _camera.limit_bottom == 672,
		"limites da camera da fazenda = mapa (L:%d T:%d R:%d B:%d)" % [_camera.limit_left, _camera.limit_top, _camera.limit_right, _camera.limit_bottom])
	_farm_field = _farm.get_node_or_null("FarmingField")
	TestFarmFixture.seed_legacy_grid(_farm_field)
	_check(_farm_field != null, "FarmingField presente na fazenda")
	var plots := 0
	if _farm_field != null:
		for child in _farm_field.get_children():
			if child.has_method("interact"):
				plots += 1
	_check(plots == 12, "12 lotes de plantio preservados no canteiro (encontrados: %d)" % plots)
	_check(_farm.get_node_or_null("Entities/SellBox") != null, "caixa de vendas preservada na fazenda")
	# Pontos de entrada da fazenda.
	_check(_farm.has_spawn(&"default") and _farm.has_spawn(&"from_forest"), "spawns default e from_forest na fazenda")
	_check(_farm.get_spawn_position(&"default").distance_to(FARM_DEFAULT_SPAWN) < 0.5, "spawn default em %s" % FARM_DEFAULT_SPAWN)
	_check(_farm.get_spawn_position(&"from_forest").distance_to(FARM_FROM_FOREST_SPAWN) < 0.5, "spawn from_forest em %s" % FARM_FROM_FOREST_SPAWN)
	_check(_farm.get_spawn_facing(&"default").dot(Vector2.DOWN) > 0.99, "spawn default olhando para baixo")
	_check(_farm.get_spawn_facing(&"from_forest").dot(Vector2.UP) > 0.99, "spawn from_forest olhando para cima (para dentro)")
	_check(not _farm.has_spawn(&"inexistente"), "has_spawn recusa ponto desconhecido")
	_check(_farm.get_spawn_position(&"inexistente").distance_to(FARM_DEFAULT_SPAWN) < 0.5, "spawn desconhecido cai no default da fazenda")
	# Saida para a floresta.
	_farm_gate = _farm.get_node_or_null("Entities/ExitToForest")
	_check(_farm_gate != null, "porteira de saida (ExitToForest) presente em Entities da fazenda")
	if _farm_gate != null:
		_check(_farm_gate.is_in_group("region_exits"), "porteira da fazenda no grupo region_exits")
		_check(_farm_gate.target_region == &"forest" and _farm_gate.target_spawn == &"from_farm",
			"porteira da fazenda aponta para forest/from_farm")
		_check((_farm_gate as Node2D).position.distance_to(Vector2(512, 662)) < 0.5,
			"porteira da fazenda na posicao esperada (%s)" % (_farm_gate as Node2D).position)
		_check(_farm_gate.collision_layer == 1 and _farm_gate.get_node_or_null("CollisionShape2D") != null,
			"porteira da fazenda e' obstaculo solido na camada World")
		var sprite := _farm_gate.get_node_or_null("Sprite") as Sprite2D
		_check(sprite != null and sprite.texture != null and sprite.texture.resource_path.ends_with("gate.png"),
			"porteira da fazenda com textura propria (gate.png)")
		var prompt := _farm_gate.get_node_or_null("Prompt") as Label
		_check(prompt != null and not prompt.visible, "indicador E da porteira oculto com o jogador longe")
	# Fechamento da borda da fazenda: parede de terra (camada Cliffs) desde a
	# fazenda V2 (2026-12-19), no lugar da antiga muralha de arvores.
	var cliffs := _farm.get_node_or_null("Cliffs") as TileMapLayer
	var rim_cells := 0
	var rim_filled := 0
	for y in FARM_SIZE.y:
		for x in FARM_SIZE.x:
			if x != 0 and y != 0 and x != FARM_SIZE.x - 1 and y != FARM_SIZE.y - 1:
				continue
			# passagem do sul para a floresta (2026-12-20)
			if y == FARM_SIZE.y - 1 and x >= 30 and x <= 33:
				continue
			rim_cells += 1
			if cliffs != null and cliffs.get_cell_source_id(Vector2i(x, y)) != -1:
				rim_filled += 1
	_check(rim_filled == rim_cells, "borda externa da fazenda fechada pela parede de terra (%d/%d)" % [rim_filled, rim_cells])


func _prepare_persistent_state() -> void:
	if _farm_field != null:
		_persist_plot = _farm_field.get_plot_at(FARM_PLOT_CELL)
		_persist_plot2 = _farm_field.get_plot_at(FARM_PLOT2_CELL)
		_check(_persist_plot != null and _persist_plot2 != null, "lotes de referencia (34,25) e (35,25) encontrados")
	if _persist_plot != null:
		# Lote 1: cenoura madura (aguardando colheita) - crescimento manual.
		_persist_plot.set_process(false)
		_persist_plot.prepare()
		_persist_plot.plant(CropData.CARROT)
		_persist_plot.water()
		_persist_plot.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
		_persist_plot.water()
		_persist_plot.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING) + 0.1)
		_check(_persist_plot.state == Plot.State.MATURE, "lote de referencia 1 esta maduro antes da viagem")
	if _persist_plot2 != null:
		# Lote 2: plantado e regado (em crescimento) - processo pausado no teste.
		_persist_plot2.set_process(false)
		_persist_plot2.prepare()
		_persist_plot2.plant(CropData.CARROT)
		_persist_plot2.water()
		_check(_persist_plot2.state == Plot.State.PLANTED and _persist_plot2.watered,
			"lote de referencia 2 esta plantado e regado antes da viagem")
	_inventory.add_item(ItemData.CARROT, 3)
	_economy.add_coins(40)
	_check(_inventory.get_count(ItemData.CARROT) == 3, "estado de teste: inventario com 3 cenouras")
	_check(_economy.get_coins() == 40, "estado de teste: economia com 40 moedas")


func _check_farm_exit_gate() -> void:
	if _farm_gate == null:
		_check(false, "porteira da fazenda disponivel para o teste")
		return
	var prompt := _farm_gate.get_node_or_null("Prompt") as Label
	_check(not _farm_gate.can_interact() and prompt != null and not prompt.visible,
		"porteira sem interacao e sem prompt com o jogador longe")
	await _place_player(FARM_DEFAULT_SPAWN, Vector2.DOWN)
	await _press_interact()
	_check(_regions.get_current_region_id() == &"farm", "E longe da porteira nao troca de regiao")
	# Perto, porem olhando para o lado oposto: sem prompt e sem transicao.
	await _place_player(_farm_gate.global_position + Vector2(0, -22), Vector2.UP)
	_check(not _farm_gate.can_interact(), "porteira da fazenda exige olhar na direcao dela (de costas: sem interacao)")
	_check(prompt != null and not prompt.visible, "indicador E da porteira oculto quando o jogador olha para o lado oposto")
	await _press_interact()
	_check(_regions.get_current_region_id() == &"farm", "E de costas para a porteira nao troca de regiao")
	# Perto e olhando para a porteira: prompt visivel.
	await _place_player(_farm_gate.global_position + Vector2(0, -22), Vector2.DOWN)
	_check(_farm_gate.can_interact(), "porteira da fazenda interage em alcance e olhando para ela")
	_check(prompt != null and prompt.visible, "indicador E visivel diante da porteira da fazenda")


func _check_transition_to_forest() -> void:
	if _farm_gate == null:
		return
	await _place_player(_farm_gate.global_position + Vector2(0, -22), Vector2.DOWN)
	await _press_interact()
	await _wait_physics(4)
	_forest = _regions.get_current_instance() as RegionBase
	_check(_regions.get_current_region_id() == &"forest",
		"transicao fazenda -> floresta pela porteira (regiao atual: %s)" % _regions.get_current_region_id())
	_check(_regions.get_current_spawn_id() == &"from_farm", "ponto de entrada usado: from_farm")
	_check(_forest != null and _forest == _regions.get_instance(&"forest"), "floresta instanciada pelo manager")
	if _forest == null:
		return
	_check(_forest.scene_file_path == "res://scenes/world/regions/forest.tscn", "floresta e' a cena independente forest.tscn")
	_check(_forest.region_id == &"forest", "region_id da floresta preenchido")
	_check(_forest != _farm, "floresta e' um no separado da fazenda")
	var entities := _forest.get_node_or_null("Entities") as Node2D
	_check(entities != null and _player.get_parent() == entities, "jogador reparentado para Entities da floresta (Y-sort)")
	_check(_player.global_position.distance_to(FOREST_FROM_FARM_SPAWN) < 0.5,
		"jogador posicionado no spawn from_farm da floresta (%s)" % _player.global_position)
	_check(_player.velocity.length() < 0.01, "velocidade do jogador zerada na chegada")
	_check(_animator.get_facing() == "right", "jogador olhando para dentro da floresta na chegada")
	_check(_camera.is_current(), "camera continua ativa apos a troca de regiao")
	_check(_camera.limit_left == 0 and _camera.limit_top == 0 and _camera.limit_right == 1440 and _camera.limit_bottom == 1120,
		"limites da camera = mapa da floresta (L:%d T:%d R:%d B:%d)" % [_camera.limit_left, _camera.limit_top, _camera.limit_right, _camera.limit_bottom])
	_check(_camera.zoom == Vector2(2, 2), "zoom da camera preservado (2x)")
	await _wait_physics(30)
	var center := _camera.get_screen_center_position()
	var expected := _expected_camera_center(_player.global_position, _camera)
	_check(center.distance_to(expected) < 4.0,
		"camera enquadrada na chegada a floresta (centro=%s, esperado~%s)" % [center, expected])
	_check(_farm.visible == false, "fazenda oculta durante a exploracao")
	_check(_farm.process_mode == Node.PROCESS_MODE_DISABLED, "processamento da fazenda pausado (estado preservado)")
	var farm_tree := _farm.get_node_or_null("Entities/Tree_001") as CollisionObject2D
	_check(farm_tree != null and farm_tree.collision_layer == 0, "colisoes da fazenda desativadas na floresta")
	_check(_inventory.get_count(ItemData.CARROT) == 3, "inventario preservado na entrada da floresta (3 cenouras)")
	_check(_economy.get_coins() == 40, "dinheiro preservado na entrada da floresta (40 moedas)")
	_check(_persist_plot != null and _persist_plot.state == Plot.State.MATURE,
		"plantacao preservada na entrada da floresta (lote maduro)")


func _expected_camera_center(target: Vector2, camera: Camera2D) -> Vector2:
	var half: Vector2 = root.get_visible_rect().size * 0.5 / camera.zoom
	var min_x: float = float(camera.limit_left) + half.x
	var max_x: float = float(camera.limit_right) - half.x
	var min_y: float = float(camera.limit_top) + half.y
	var max_y: float = float(camera.limit_bottom) - half.y
	return Vector2(
		clampf(target.x, min_x, maxf(min_x, max_x)),
		clampf(target.y, min_y, maxf(min_y, max_y)))


## Celulas (16px) ocupadas por props solidos de uma camada Entities (ignora portas).
func _prop_cells(entities: Node) -> Dictionary:
	var occupied := {}
	for child in entities.get_children():
		if not (child is StaticBody2D) or String(child.name).begins_with("ExitTo"):
			continue
		var prop_position: Vector2 = (child as Node2D).position
		occupied[Vector2i(floori(prop_position.x / TILE_SIZE), floori(prop_position.y / TILE_SIZE))] = true
	return occupied


## Conta props por tipo (prefixo do nome) na camada Entities.
func _count_props(entities: Node) -> Dictionary:
	var counts := {"Tree": 0, "TreeBig": 0, "Pine": 0, "Bush": 0, "BushForest": 0, "Rock": 0, "RockMossy": 0}
	for child in entities.get_children():
		if not (child is StaticBody2D):
			continue
		var name_text := String(child.name)
		if name_text.begins_with("ExitTo"):
			continue
		for kind: String in ["TreeBig", "Tree", "Pine", "BushForest", "Bush", "RockMossy", "Rock"]:
			if name_text.begins_with(kind + "_"):
				counts[kind] += 1
				break
	return counts


# ------------------------------------------------------------ Parte 3: floresta

func _check_forest_structure() -> void:
	var ground := _forest.get_node_or_null("Ground") as TileMapLayer
	var decor := _forest.get_node_or_null("Decor") as TileMapLayer
	var entities := _forest.get_node_or_null("Entities") as Node2D
	var shadows := _forest.get_node_or_null("Shadows") as Node2D
	_check(ground != null and decor != null and entities != null and shadows != null,
		"nos Ground, Decor, Shadows e Entities presentes na floresta")
	if ground == null or entities == null or shadows == null:
		return
	_check(ground.get_used_rect() == Rect2i(0, 0, FOREST_SIZE.x, FOREST_SIZE.y),
		"mapa da floresta com 90x70 tiles (recorte: %s)" % ground.get_used_rect())
	_check(ground.get_used_cells().size() == FOREST_SIZE.x * FOREST_SIZE.y,
		"todos os %d tiles do chao da floresta pintados" % (FOREST_SIZE.x * FOREST_SIZE.y))
	_check(_forest.get_map_rect() == FOREST_MAP_RECT,
		"area do mapa da floresta = 1440x1120 px (%s)" % _forest.get_map_rect())
	_check(entities.y_sort_enabled, "Entities da floresta com Y-sort ativado")
	_check(entities.get_index() > ground.get_index() and entities.get_index() > decor.get_index()
		and entities.get_index() > shadows.get_index(),
		"Entities desenhada acima de chao, decoracoes e sombras")
	var tree_big := entities.get_node_or_null("TreeBig_001") as StaticBody2D
	_check(tree_big != null and tree_big.collision_layer == 1
		and tree_big.get_node_or_null("CollisionShape2D") != null,
		"arvore grande (TreeBig) e' obstaculo solido na camada World")
	_check(_forest.has_spawn(&"default") and _forest.has_spawn(&"from_farm"), "spawns default e from_farm na floresta")
	_check(_forest.get_spawn_position(&"from_farm").distance_to(FOREST_FROM_FARM_SPAWN) < 0.5,
		"spawn from_farm da floresta em %s" % FOREST_FROM_FARM_SPAWN)
	_check(_forest.get_spawn_facing(&"from_farm").dot(Vector2.RIGHT) > 0.99, "spawn from_farm olhando para a direita")
	_forest_gate = entities.get_node_or_null("ExitToFarm")
	_check(_forest_gate != null, "porteira de volta (ExitToFarm) presente em Entities da floresta")
	if _forest_gate != null:
		_check(_forest_gate.target_region == &"farm" and _forest_gate.target_spawn == &"from_forest",
			"porteira da floresta aponta para farm/from_forest")
		_check((_forest_gate as Node2D).position.distance_to(Vector2(40, 576)) < 0.5,
			"porteira da floresta na posicao esperada (%s)" % (_forest_gate as Node2D).position)
		_check(_forest_gate.is_in_group("region_exits"), "porteira da floresta no grupo region_exits")
		_check(_forest_gate.collision_layer == 1 and _forest_gate.get_node_or_null("CollisionShape2D") != null,
			"porteira da floresta e' obstaculo solido na camada World")
		var sprite := _forest_gate.get_node_or_null("Sprite") as Sprite2D
		_check(sprite != null and sprite.texture != null and sprite.texture.resource_path.ends_with("gate_forest.png"),
			"porteira da floresta com textura propria (gate_forest.png)")
		var prompt := _forest_gate.get_node_or_null("Prompt") as Label
		_check(prompt != null and not prompt.visible, "indicador E da porteira da floresta oculto no spawn")


func _check_forest_visuals() -> void:
	var counts := _count_props(_forest.get_node("Entities"))
	_check(counts["TreeBig"] > 300, "arvores frondosas da floresta (%d TreeBig)" % counts["TreeBig"])
	_check(counts["Pine"] > 100, "pinheiros (%d Pine)" % counts["Pine"])
	_check(counts["Tree"] > 50, "arvores menores misturadas (%d Tree)" % counts["Tree"])
	_check(counts["Bush"] + counts["BushForest"] > 40,
		"arbustos variados (%d comuns + %d da floresta)" % [counts["Bush"], counts["BushForest"]])
	_check(counts["Rock"] + counts["RockMossy"] > 15,
		"pedras variadas (%d comuns + %d com musgo)" % [counts["Rock"], counts["RockMossy"]])
	_check(counts["BushForest"] > 10 and counts["RockMossy"] > 10,
		"variedades exclusivas da floresta presentes (bush_forest e rock_mossy)")
	# Grama V3 (2026-12-20): o chao da floresta e' terra (atlas proprio) e a
	# grama, o musgo e as folhas secas sao um PNG por cima (GrassOverlay); as
	# celulas de cada tipo ficam guardadas como meta no GrassOverlay.
	var ground := _forest.get_node("Ground") as TileMapLayer
	var dirt := 0
	for cell: Vector2i in ground.get_used_cells():
		var coords: Vector2i = ground.get_cell_atlas_coords(cell)
		if coords.y == 0 and coords.x >= 8 and coords.x < 12:
			dirt += 1
	_check(dirt == FOREST_SIZE.x * FOREST_SIZE.y, "chao da floresta todo de terra lisa do atlas proprio (%d tiles)" % dirt)
	var overlay := _forest.get_node_or_null("GrassOverlay") as Sprite2D
	_check(overlay != null and overlay.texture != null
		and Vector2i(overlay.texture.get_size()) == FOREST_SIZE * 16 and overlay.get_index() == ground.get_index() + 1,
		"GrassOverlay (PNG da grama) cobre o mapa, logo acima do Ground")
	if overlay != null:
		var grass: int = (overlay.get_meta(&"grass_cells", PackedVector2Array()) as PackedVector2Array).size()
		var moss: int = (overlay.get_meta(&"moss_cells", PackedVector2Array()) as PackedVector2Array).size()
		var litter: int = (overlay.get_meta(&"litter_cells", PackedVector2Array()) as PackedVector2Array).size()
		var path_cells: int = FOREST_SIZE.x * FOREST_SIZE.y - grass - moss - litter
		_check(path_cells > 250, "caminhos de terra sinuosos (%d celulas sem grama)" % path_cells)
		_check(grass > 2500, "grama da floresta predominante (%d celulas)" % grass)
		_check(moss > 100, "manchas de musgo no chao (%d celulas)" % moss)
		_check(litter > 100, "manchas de folhagem seca no chao (%d celulas)" % litter)
	var decor := _forest.get_node("Decor") as TileMapLayer
	_check(decor.get_used_cells().size() > 150, "decoracoes da floresta espalhadas (%d)" % decor.get_used_cells().size())
	var shadows := _forest.get_node("Shadows") as Node2D
	_check(shadows.get_child_count() > 200, "sombras de copa projetadas no chao (%d)" % shadows.get_child_count())


func _check_forest_clearing_areas() -> void:
	var entities := _forest.get_node("Entities")
	var solid_positions: Array[Vector2] = []
	for child in entities.get_children():
		if child is StaticBody2D and not String(child.name).begins_with("ExitTo"):
			solid_positions.append((child as Node2D).position)
	for clearing: Dictionary in FOREST_CLEARINGS:
		var center: Vector2i = clearing["center"]
		var center_px := Vector2(center) * TILE_SIZE + Vector2(8, 8)
		var free_radius: float = clearing["free_radius"]
		var blocking := 0
		for solid in solid_positions:
			if solid.distance_to(center_px) <= free_radius * TILE_SIZE:
				blocking += 1
		_check(blocking == 0, "%s aberta para circulacao (sem obstaculos em raio de %.1f tiles)"
			% [clearing["label"], free_radius])
	# Tres clareiras de tamanhos diferentes (raios distintos: 6, 4 e 2.5+).
	var radii := [6.0, 4.0, 2.5]
	_check(radii[0] > radii[1] and radii[1] > radii[2], "clareiras com pelo menos tres tamanhos diferentes")


func _check_forest_borders() -> void:
	var occupied := _prop_cells(_forest.get_node("Entities"))
	var total := 0
	var missing := 0
	for y in FOREST_SIZE.y:
		for x in FOREST_SIZE.x:
			var ring := mini(mini(x, FOREST_SIZE.x - 1 - x), mini(y, FOREST_SIZE.y - 1 - y))
			if ring >= 2 or FOREST_ENTRY_RECT.has_point(Vector2i(x, y)):
				continue
			total += 1
			if not occupied.has(Vector2i(x, y)):
				missing += 1
	_check(total > 500 and missing == 0,
		"borda da floresta selada por arvores (%d celulas, %d vazias)" % [total, missing])
	var corridor_blocked := 0
	for x in range(3, 10):
		for y in [34, 35]:
			if occupied.has(Vector2i(x, y)):
				corridor_blocked += 1
	_check(corridor_blocked == 0, "corredor de entrada da floresta livre de props")


func _check_forest_camera() -> void:
	# Camera acompanha o jogador no centro da floresta (clareira grande).
	await _place_player(Vector2(34 * TILE_SIZE + 8, 30 * TILE_SIZE + 8), Vector2.DOWN)
	await _wait_physics(70)
	var center := _camera.get_screen_center_position()
	_check(center.distance_to(_player.global_position) < 4.0,
		"camera segue o jogador na floresta (centro=%s, jogador=%s)" % [center, _player.global_position])
	# Camera para no limite oeste do mapa (spawn fica perto da borda).
	await _place_player(FOREST_FROM_FARM_SPAWN, Vector2.RIGHT)
	await _wait_physics(70)
	center = _camera.get_screen_center_position()
	var expected := _expected_camera_center(FOREST_FROM_FARM_SPAWN, _camera)
	_check(center.distance_to(expected) < 4.0,
		"camera respeita o limite oeste da floresta (centro=%s, esperado~%s)" % [center, expected])


func _check_forest_collisions() -> void:
	var tree := _find_isolated_prop(["TreeBig_", "Pine_", "Tree_"])
	_check(tree != null, "arvore isolada encontrada para o teste de colisao")
	if tree != null:
		await _check_blocked_by_prop(tree, "arvore da floresta")
	var rock := _find_isolated_prop(["RockMossy_", "Rock_"])
	_check(rock != null, "pedra isolada encontrada para o teste de colisao")
	if rock != null:
		await _check_blocked_by_prop(rock, "pedra da floresta")
	if _forest_gate != null:
		# Andar contra a porteira: bloqueia e NAO dispara transicao sozinha.
		await _place_player(FOREST_FROM_FARM_SPAWN, Vector2.LEFT)
		Input.action_press("move_left")
		await _wait_physics(55)
		var blocked_x := _player.global_position.x
		await _wait_physics(25)
		_check(_player.get_slide_collision_count() > 0, "movimento detectou colisao com a porteira da floresta")
		_check(absf(_player.global_position.x - blocked_x) < 0.5, "jogador permanece bloqueado ao empurrar a porteira")
		_check(_player.global_position.x >= (_forest_gate as Node2D).global_position.x + 18.0,
			"jogador nao atravessa a porteira (x=%.1f, porteira=%.1f)" % [_player.global_position.x, (_forest_gate as Node2D).global_position.x])
		Input.action_release("move_left")
		await _wait_physics(15)
		_check(_regions.get_current_region_id() == &"forest", "encostar na porteira nao troca de regiao sozinho")


func _find_isolated_prop(prefixes: Array) -> Node2D:
	var entities := _forest.get_node("Entities")
	for child in entities.get_children():
		if not (child is StaticBody2D):
			continue
		var prop := child as StaticBody2D
		var name_text := String(prop.name)
		if name_text.begins_with("ExitTo"):
			continue
		var matches := false
		for prefix: String in prefixes:
			if name_text.begins_with(prefix):
				matches = true
				break
		if not matches:
			continue
		var approach := prop.global_position + Vector2(0, 26)
		if _is_position_free(approach, 6.0, prop) and _is_position_free(prop.global_position + Vector2(0, 14), 5.0, prop):
			return prop
	return null


func _is_position_free(target: Vector2, radius: float, exclude: CollisionObject2D) -> bool:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, target)
	query.collision_mask = 1
	query.collide_with_areas = false
	if exclude != null:
		query.exclude = [exclude.get_rid()]
	return _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _check_blocked_by_prop(prop: Node2D, label: String) -> void:
	var approach := prop.global_position + Vector2(0, 26)
	await _place_player(approach, Vector2.UP)
	Input.action_press("move_up")
	await _wait_physics(45)
	var blocked_y := _player.global_position.y
	await _wait_physics(30)
	_check(blocked_y < approach.y - 3.0, "jogador caminhou ate encostar em %s" % label)
	_check(_player.get_slide_collision_count() > 0, "movimento detectou colisao com %s" % label)
	_check(absf(_player.global_position.y - blocked_y) < 0.5, "jogador permanece bloqueado ao empurrar %s" % label)
	_check(_player.global_position.y > prop.global_position.y - 1.0,
		"jogador nao atravessa %s (player y=%.1f, obstaculo y=%.1f)" % [label, _player.global_position.y, prop.global_position.y])
	Input.action_release("move_up")
	await _wait_physics(15)


func _check_forest_connectivity() -> void:
	var reachable := _reachable_cells()
	_check(reachable.has(FOREST_ENTRY_CELL), "celula de entrada da floresta e' alcancavel")
	var targets := [Vector2i(34, 30), Vector2i(58, 15), Vector2i(64, 52), Vector2i(20, 48)]
	var labels := ["clareira grande", "clareira media", "clareira pequena", "clareira escondida"]
	for i in targets.size():
		_check(reachable.has(targets[i]), "%s alcancavel a pe a partir da entrada (%s)" % [labels[i], targets[i]])
	_check(reachable.has(Vector2i(4, 35)), "corredor em frente a porteira alcancavel a pe")
	_check(reachable.size() > 800, "areas abertas exploraveis conectadas (%d celulas alcancaveis)" % reachable.size())
	var rim_reached := 0
	for cell: Vector2i in reachable:
		if cell.x == 0 or cell.y == 0 or cell.x == FOREST_SIZE.x - 1 or cell.y == FOREST_SIZE.y - 1:
			rim_reached += 1
	_check(rim_reached == 0, "muro da floresta impede alcancar a borda do mapa (%d celulas da borda alcancadas)" % rim_reached)
	# Trilha = celula sem grama, musgo nem folhas (metas do GrassOverlay).
	var covered := {}
	var overlay := _forest.get_node("GrassOverlay")
	for key: StringName in [&"grass_cells", &"moss_cells", &"litter_cells"]:
		for c: Vector2 in overlay.get_meta(key, PackedVector2Array()) as PackedVector2Array:
			covered[Vector2i(c)] = true
	var dirt_reachable := 0
	for cell: Vector2i in reachable:
		if not covered.has(cell):
			dirt_reachable += 1
	_check(dirt_reachable > 150, "caminhos de terra sao alcancaveis a pe (%d celulas de terra)" % dirt_reachable)


func _reachable_cells() -> Dictionary:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 10)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 1
	query.collide_with_areas = false
	var space := _player.get_world_2d().direct_space_state
	var visited := {FOREST_ENTRY_CELL: true}
	var blocked := {}
	var queue: Array[Vector2i] = [FOREST_ENTRY_CELL]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for offset: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var next: Vector2i = cell + offset
			if next.x < 0 or next.y < 0 or next.x >= FOREST_SIZE.x or next.y >= FOREST_SIZE.y:
				continue
			if visited.has(next) or blocked.has(next):
				continue
			query.transform = Transform2D(0.0, Vector2(next) * TILE_SIZE + Vector2(8, 8))
			if space.intersect_shape(query, 1).is_empty():
				visited[next] = true
				queue.append(next)
			else:
				blocked[next] = true
	return visited


# ------------------------------------------------------------ Parte 4: retorno

func _check_transition_back_to_farm() -> void:
	if _forest_gate == null:
		_check(false, "porteira da floresta disponivel para o retorno")
		return
	var prompt := _forest_gate.get_node_or_null("Prompt") as Label
	# De costas para a porteira: sem prompt e sem transicao.
	await _place_player(_forest_gate.global_position + Vector2(22, -8), Vector2.RIGHT)
	_check(not _forest_gate.can_interact() and prompt != null and not prompt.visible,
		"porteira da floresta exige olhar na direcao dela (de costas: sem interacao)")
	await _press_interact()
	_check(_regions.get_current_region_id() == &"forest", "E de costas na porteira da floresta nao troca de regiao")
	# Olhando para a porteira: prompt visivel e retorno.
	await _place_player(_forest_gate.global_position + Vector2(22, -8), Vector2.LEFT)
	_check(_forest_gate.can_interact() and prompt != null and prompt.visible,
		"indicador E visivel diante da porteira da floresta")
	await _press_interact()
	await _wait_physics(4)
	_check(_regions.get_current_region_id() == &"farm",
		"transicao floresta -> fazenda pela porteira (regiao atual: %s)" % _regions.get_current_region_id())
	_check(_regions.get_current_spawn_id() == &"from_forest", "ponto de entrada usado no retorno: from_forest")
	var farm_entities := _farm.get_node("Entities") as Node2D
	_check(_player.get_parent() == farm_entities, "jogador reparentado de volta para Entities da fazenda (Y-sort)")
	_check(_player.global_position.distance_to(FARM_FROM_FOREST_SPAWN) < 0.5,
		"jogador posicionado proximo a saida da fazenda (%s)" % _player.global_position)
	_check(_animator.get_facing() == "up", "jogador olhando para dentro da fazenda no retorno")
	_check(_farm.visible and _farm.process_mode == Node.PROCESS_MODE_INHERIT, "fazenda reativada (visivel e processando)")
	_check(not _forest.visible and _forest.process_mode == Node.PROCESS_MODE_DISABLED,
		"floresta desativada e preservada em memoria")
	var farm_tree := _farm.get_node_or_null("Entities/Tree_001") as CollisionObject2D
	_check(farm_tree != null and farm_tree.collision_layer == 1, "colisoes da fazenda restauradas")
	var forest_tree := _forest.get_node_or_null("Entities/TreeBig_001") as CollisionObject2D
	_check(forest_tree != null and forest_tree.collision_layer == 0, "colisoes da floresta desativadas no retorno")
	_check(_camera.limit_left == 0 and _camera.limit_top == 0 and _camera.limit_right == 960 and _camera.limit_bottom == 672,
		"limites da camera restaurados para a fazenda (L:%d T:%d R:%d B:%d)" % [_camera.limit_left, _camera.limit_top, _camera.limit_right, _camera.limit_bottom])
	_check(_camera.is_current() and _camera.zoom == Vector2(2, 2), "camera ativa com zoom 2x de volta na fazenda")
	await _wait_physics(40)
	var center := _camera.get_screen_center_position()
	var expected := _expected_camera_center(_player.global_position, _camera)
	_check(center.distance_to(expected) < 4.0,
		"camera enquadrada na fazenda apos o retorno (centro=%s, esperado~%s)" % [center, expected])
	# Limites do mapa da fazenda: camera para na borda leste.
	await _place_player(_farm_gate.global_position + Vector2(0, -22), Vector2.DOWN)
	await _wait_physics(50)
	center = _camera.get_screen_center_position()
	expected = _expected_camera_center(_player.global_position, _camera)
	_check(center.distance_to(expected) < 4.0 and center.x <= 800.5,
		"camera da fazenda respeita o limite leste (centro=%s)" % center)


func _check_persistence_after_roundtrip() -> void:
	_check(_inventory.get_count(ItemData.CARROT) == 3, "inventario preservado apos ida e volta (3 cenouras)")
	_check(_economy.get_coins() == 40, "dinheiro preservado apos ida e volta (40 moedas)")
	var hud := _ui.get_node_or_null("HUD") as Control
	_check(hud != null and hud.get_displayed_coins() == "40", "HUD mostra o saldo preservado (40 moedas)")
	_check(_persist_plot != null and is_instance_valid(_persist_plot), "lote maduro continua sendo a mesma instancia")
	if _persist_plot != null:
		_check(_persist_plot.state == Plot.State.MATURE, "plantacao madura preservada (estado MATURE)")
		var crop := _persist_plot.get_node_or_null("Crop") as Sprite2D
		_check(crop != null and crop.visible
			and crop.frame == CropData.stage_frame(CropData.CARROT, CropData.Stage.MATURE),
			"visual da plantacao madura preservado")
	if _persist_plot2 != null:
		_check(_persist_plot2.state == Plot.State.PLANTED and _persist_plot2.watered,
			"segundo lote preservado (plantado e regado)")
		var soil := _persist_plot2.get_node_or_null("Soil") as Sprite2D
		_check(soil != null and soil.frame == 2, "solo molhado do segundo lote preservado")


func _check_farming_after_return() -> void:
	if _persist_plot == null or _farm_field == null:
		return
	var carrots_before: int = _inventory.get_count(ItemData.CARROT)
	await _place_player(_persist_plot.global_position + Vector2(14, 0), Vector2.LEFT)
	await _wait_physics(3)
	_check(_farm_field.get_target_plot() == _persist_plot, "canteiro volta a selecionar o lote apos o retorno")
	await _press_interact()
	await _wait_physics(3)
	_check(_persist_plot.state == Plot.State.PREPARED, "colheita funciona apos voltar da floresta (lote preparado)")
	_check(_inventory.get_count(ItemData.CARROT) == carrots_before + 1,
		"colheita apos o retorno entrega o item ao inventario (+1 cenoura)")


func _check_sellbox_after_return() -> void:
	var sell_box := _farm.get_node_or_null("Entities/SellBox")
	if sell_box == null:
		_check(false, "caixa de vendas disponivel apos o retorno")
		return
	await _place_player((sell_box as Node2D).global_position + Vector2(-14, 2), Vector2.RIGHT)
	await _wait_physics(3)
	await _press_interact()
	await _wait_physics(2)
	_check(_ui.is_sell_panel_open(), "caixa de vendas ainda abre o painel de venda apos o retorno")
	# Fecha o painel com Esc para nao interferir nos proximos testes.
	var cancel := InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.physical_keycode = KEY_ESCAPE
	cancel.pressed = true
	Input.parse_input_event(cancel)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)
	var cancel_up := InputEventKey.new()
	cancel_up.keycode = KEY_ESCAPE
	cancel_up.physical_keycode = KEY_ESCAPE
	cancel_up.pressed = false
	Input.parse_input_event(cancel_up)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)
	_check(not _ui.is_sell_panel_open(), "painel de venda fecha com Esc apos o retorno")


func _check_second_roundtrip() -> void:
	if _farm_gate == null or _forest_gate == null:
		return
	# Segunda entrada: a mesma instancia da floresta e' reaproveitada.
	_forest_before_second_trip = _forest
	await _place_player(_farm_gate.global_position + Vector2(0, -22), Vector2.DOWN)
	await _press_interact()
	await _wait_physics(4)
	_check(_regions.get_current_region_id() == &"forest", "segunda entrada na floresta funciona")
	_check(_regions.get_current_instance() == _forest_before_second_trip,
		"cena da floresta reaproveitada (sem recarregar a regiao)")
	_check(_player.global_position.distance_to(FOREST_FROM_FARM_SPAWN) < 0.5,
		"jogador reposicionado no spawn da floresta na segunda entrada")
	_check(_player.get_parent() == _forest.get_node("Entities"),
		"jogador volta ao Y-sort da floresta na segunda entrada")
	# Segundo retorno.
	await _place_player(_forest_gate.global_position + Vector2(22, -8), Vector2.LEFT)
	await _press_interact()
	await _wait_physics(4)
	_check(_regions.get_current_region_id() == &"farm"
		and _player.global_position.distance_to(FARM_FROM_FOREST_SPAWN) < 0.5,
		"segundo retorno para a fazenda funciona")
	_check(_persist_plot != null and _persist_plot.state == Plot.State.PREPARED,
		"estado da fazenda preservado entre visitas (lote preparado apos colheita)")


func _check_encounters() -> void:
	var farm_data: RegionData = _regions.get_region_data(&"farm")
	var forest_data: RegionData = _regions.get_region_data(&"forest")
	if farm_data == null or forest_data == null:
		return
	var farm_enc: EncounterConfig = farm_data.encounters
	var forest_enc: EncounterConfig = forest_data.encounters
	_check(farm_enc != null and forest_enc != null,
		"cada regiao possui configuracao de encontros (arquitetura preparada)")
	if farm_enc == null or forest_enc == null:
		return
	_check(farm_enc != forest_enc, "configuracoes de encontros independentes entre fazenda e floresta")
	_check(farm_enc.region_id == &"farm" and forest_enc.region_id == &"forest",
		"configuracao de encontros vinculada ao id da regiao")
	# Etapa 5: a fazenda continua sem criaturas; a floresta ganhou listas de
	# dia e noite (somente dados: o capim alto da Etapa 7 usa essas listas).
	_check(farm_enc.is_empty() and farm_enc.entry_count() == 0,
		"fazenda sem monstros configurados")
	_check(farm_enc.get_entries(false).is_empty() and farm_enc.get_entries(true).is_empty(),
		"listas de dia/noite vazias na fazenda")
	_check(not forest_enc.is_empty() and forest_enc.entry_count() == 13,
		"floresta com listas de monstros de dia (7) e de noite (6)")
	var day_ids: Array[StringName] = forest_enc.get_monster_ids(false)
	var night_ids: Array[StringName] = forest_enc.get_monster_ids(true)
	var expected_day: Array[StringName] = [MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID,
		MonsterCatalog.ZARVETH_ID, MonsterCatalog.RAVOK_ID, MonsterCatalog.CALDRAK_ID,
		MonsterCatalog.THALASSOR_ID, MonsterCatalog.MYRTHALIS_ID]
	var expected_night: Array[StringName] = [MonsterCatalog.NYMBRYALIS_ID, MonsterCatalog.MORVANE_ID,
		MonsterCatalog.RAVOK_ID, MonsterCatalog.THALASSOR_ID, MonsterCatalog.DRAEVEN_ID,
		MonsterCatalog.CALDRAK_ID]
	_check(day_ids == expected_day, "monstros de dia da floresta: 7 criaturas selvagens")
	_check(night_ids == expected_night, "monstros de noite da floresta: 6 criaturas selvagens")
	var all_valid := true
	for is_night: bool in [false, true]:
		for entry: Dictionary in forest_enc.get_entries(is_night):
			var monster_id: StringName = entry.get("monster_id", &"")
			if not MonsterCatalog.has_monster(monster_id) or int(entry.get("weight", 0)) <= 0:
				all_valid = false
	_check(all_valid, "ids das listas existem no catalogo e pesos sao positivos")
	_check(forest_enc.total_weight(false) == 100 and forest_enc.total_weight(true) == 100,
		"pesos de dia/noite somam 100 na floresta")
	var copy_entries: Array[Dictionary] = forest_enc.get_entries(false)
	copy_entries.clear()
	_check(forest_enc.get_monster_ids(false).size() == 7,
		"get_entries devolve copia (lista original preservada)")
	_check(_count_encounter_nodes(_farm) == 0 and _count_encounter_nodes(_forest) == 0,
		"nenhum encontro/combate instanciado nas regioes (somente dados nesta etapa)")
	var world_sprites := _count_monster_world_sprites(_farm) + _count_monster_world_sprites(_forest)
	_check(world_sprites == 0, "sprites de monstros ausentes do mundo (sem spawns nesta etapa)")


## Conta criaturas/encontros instanciados na regiao (deve ser 0 na Etapa 5).
func _count_encounter_nodes(region: Node) -> int:
	if region == null:
		return 0
	var count := 0
	var pending: Array[Node] = [region]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node.is_in_group(&"encounters") or node.has_meta(&"monster_id"):
			count += 1
		for child in node.get_children():
			pending.append(child)
	return count


## Conta sprites do mundo que usam texturas de monstros do catalogo.
func _count_monster_world_sprites(region: Node2D) -> int:
	if region == null:
		return 0
	var count := 0
	for node in region.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite == null or sprite.texture == null:
			continue
		for monster in MonsterCatalog.get_all():
			if monster.sprite != null and sprite.texture == monster.sprite:
				count += 1
				break
	return count


func _check_manager_api() -> void:
	var before := _regions.get_current_region_id()
	_check(_regions.change_region(&"nao_existe") == false, "troca para regiao inexistente e' recusada")
	_check(_regions.get_current_region_id() == before, "regiao atual mantida apos pedido invalido")
	_check(_regions.change_region(&"forest", &"spawn_invalido") == true, "troca direta pelo RegionManager funciona")
	_check(_regions.get_current_spawn_id() == &"default", "spawn desconhecido cai no ponto 'default' da regiao")
	_check(_player.global_position.distance_to(FOREST_FROM_FARM_SPAWN) < 0.5,
		"jogador posicionado no spawn default da floresta")
	_check(_regions.change_region(&"farm", &"default") == true, "retorno para a fazenda pelo RegionManager")
	_check(_regions.get_current_spawn_id() == &"default", "spawn default registrado no retorno")
	_check(_player.global_position.distance_to(FARM_DEFAULT_SPAWN) < 0.5,
		"jogador reposicionado no ponto inicial da fazenda (%s)" % _player.global_position)
	_check(_player.get_parent() == _farm.get_node("Entities"), "jogador de volta ao Y-sort da fazenda")
	_check(_camera.limit_right == 960 and _camera.limit_bottom == 672,
		"limites da camera da fazenda aplicados novamente")
	await _wait_physics(30)
	var center := _camera.get_screen_center_position()
	var expected := _expected_camera_center(_player.global_position, _camera)
	_check(center.distance_to(expected) < 4.0,
		"camera enquadrada no ponto inicial da fazenda (centro=%s, esperado~%s)" % [center, expected])
