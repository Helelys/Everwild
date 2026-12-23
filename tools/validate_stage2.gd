extends SceneTree
## Validacao automatizada da Etapa 2 (sistema de agricultura, sem interface).
##
## Carrega a cena principal e confere: estrutura do canteiro, selecao do lote a
## frente do jogador, interacao pela tecla E (cultivar, plantar, regar, colher),
## regras/chaves de bloqueio, crescimento (manual e em tempo real), caminhada
## sobre os lotes (sem colisao, ajuste da Etapa 3), independencia entre lotes e
## reutilizacao apos a colheita.
##
## Uso: godot --headless --path . --script res://tools/validate_stage2.gd

const TestFarmFixture := preload("res://tools/test_farm_fixture.gd")
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CropData = preload("res://scripts/farming/crop_data.gd")
const Plot = preload("res://scripts/farming/plot.gd")

const TILE_SIZE := 16
const FARM_ORIGIN := Vector2i(33, 25)
const FARM_COLUMNS := 4
const FARM_ROWS := 3
# Deslocamento do jogador em relacao ao lote para olhar na direcao desejada.
const AIM_OFFSETS := {
	"down": Vector2(0, -14),
	"up": Vector2(0, 14),
	"left": Vector2(14, 0),
	"right": Vector2(-14, 0),
}

var _failures := 0
var _world: Node
var _field: Node2D
var _player: CharacterBody2D
var _cursor: Sprite2D
var _plots: Array[Node2D] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	# Etapa 5: a selecao inicial de monstro antecede a fazenda. Este teste
	# representa uma partida ja iniciada, entao a escolha e' confirmada antes.
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	print("=== Validação da Etapa 2 (agricultura) ===")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	_check(main_scene != null, "cena principal carregada")
	if main_scene == null:
		_finish()
		return
	var main := main_scene.instantiate()
	root.add_child(main)
	await _wait_physics(6)

	_world = main.get_node_or_null("DemoWorld")
	_check(_world != null, "DemoWorld presente em main.tscn")
	if _world == null:
		_finish()
		return
	_check_structure()
	if _field == null or _player == null or _cursor == null:
		_finish()
		return
	# O crescimento e' testado manualmente (advance_time) para ser deterministico.
	for plot in _plots:
		plot.set_process(false)
	_check_input_map()
	await _check_selection()
	await _check_interact_key_flow()
	_check_plot_api()
	_check_growth_requires_water()
	await _check_realtime_growth()
	await _check_plot_walk_over()
	_check_independence()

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


func _check_structure() -> void:
	_field = _world.get_node_or_null("FarmingField") as Node2D
	TestFarmFixture.seed_legacy_grid(_field)
	_check(_field != null, "FarmingField presente em DemoWorld")
	if _field == null:
		return
	var entities := _world.get_node_or_null("Entities") as Node2D
	_check(entities != null and _field.get_index() < entities.get_index(),
		"FarmingField desenhado antes de Entities (abaixo das props/jogador)")

	_cursor = _field.get_node_or_null("Cursor") as Sprite2D
	_check(_cursor != null and _cursor.texture != null, "indicador de seleção (Cursor) com textura")
	_check(_cursor != null and not _cursor.visible, "indicador começa oculto")

	for child in _field.get_children():
		if child is StaticBody2D:
			_plots.append(child)
	_check(_plots.size() == FARM_COLUMNS * FARM_ROWS,
		"%d lotes no canteiro (encontrados: %d)" % [FARM_COLUMNS * FARM_ROWS, _plots.size()])

	var all_cells_ok := true
	for row in FARM_ROWS:
		for column in FARM_COLUMNS:
			var cell := FARM_ORIGIN + Vector2i(column, row)
			var plot := _field.get_plot_at(cell) as Node2D
			var expected := Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)
			if plot == null or plot.global_position != expected:
				all_cells_ok = false
	_check(all_cells_ok, "lotes posicionados nas células da grade %dx%d a partir de %s" % [FARM_COLUMNS, FARM_ROWS, FARM_ORIGIN])

	var plot_ok := true
	for plot in _plots:
		var soil := plot.get_node_or_null("Soil") as Sprite2D
		var crop := plot.get_node_or_null("Crop") as Sprite2D
		if soil == null or crop == null or soil.texture == null or crop.texture == null:
			plot_ok = false
			continue
		if soil.hframes != 3 or crop.hframes != 3 or soil.frame != 0 or crop.visible:
			plot_ok = false
		if _plot_has_collision(plot):
			plot_ok = false
	_check(plot_ok, "lotes com 3 quadros de solo/cultura, sem colisão (caminháveis) e visual inicial")

	_player = _world.find_child("Player", true, false) as CharacterBody2D
	_check(_player != null, "Player encontrado no cenário")
func _check_input_map() -> void:
	_check(InputMap.has_action("interact"), "ação 'interact' registrada no InputMap")
	var has_key := false
	for event in InputMap.action_get_events("interact"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_E:
			has_key = true
	_check(has_key, "ação 'interact' vinculada a tecla E")
	var probe := InputEventKey.new()
	probe.physical_keycode = KEY_E
	_check(InputMap.event_is_action(probe, &"interact"), "InputMap reconhece a tecla E como 'interact'")


func _check_selection() -> void:
	# No inicio o jogador esta longe do canteiro.
	_check(_field.get_target_plot() == null and not _cursor.visible,
		"longe do canteiro: nada selecionado e indicador oculto")
	var cases := [
		{"cell": Vector2i(33, 25), "facing": "down", "label": "lote acima, olhando para baixo"},
		{"cell": Vector2i(36, 25), "facing": "left", "label": "lote a direita, olhando para a esquerda"},
		{"cell": Vector2i(33, 26), "facing": "right", "label": "lote a esquerda, olhando para a direita"},
		{"cell": Vector2i(33, 27), "facing": "up", "label": "lote abaixo, olhando para cima"},
	]
	for test_case in cases:
		var plot := _field.get_plot_at(test_case["cell"]) as Node2D
		await _aim(plot, test_case["facing"])
		_check(_field.get_target_plot() == plot, "%s: lote selecionado" % test_case["label"])
		_check(_cursor.visible and _cursor.global_position == plot.global_position,
			"%s: indicador posicionado sobre o lote" % test_case["label"])
	# Olhando para fora do canteiro a selecao some.
	var down_plot := _field.get_plot_at(Vector2i(33, 25)) as Node2D
	_player.global_position = down_plot.global_position + AIM_OFFSETS["down"]
	_player.velocity = Vector2.ZERO
	Input.action_press("move_up")
	await _wait_physics(3)
	Input.action_release("move_up")
	await _wait_physics(4)
	_check(_field.get_target_plot() == null and not _cursor.visible,
		"olhando para o lado oposto ao canteiro: seleção some")


func _check_interact_key_flow() -> void:
	var plot := _field.get_plot_at(Vector2i(33, 25)) as StaticBody2D
	var soil := plot.get_node("Soil") as Sprite2D
	var crop := plot.get_node("Crop") as Sprite2D
	plot.set_process(false)
	await _aim(plot, "down")
	_check(_field.get_target_plot() == plot, "posicionado acima do lote: selecionado")
	_check(plot.state == Plot.State.UNPREPARED and soil.frame == 0 and not crop.visible,
		"lote começa não cultivado (terra intacta, sem cultura)")

	# E: cultivar.
	await _press_interact()
	_check(plot.state == Plot.State.PREPARED and not plot.watered, "E em solo intacto cultiva o lote")
	_check(soil.frame == 1, "solo cultivado usa o quadro de terra arada seca")

	# E: plantar.
	await _press_interact()
	_check(plot.state == Plot.State.PLANTED and plot.growth_stage == CropData.Stage.SEED,
		"E em solo cultivado planta a semente")
	_check(crop.visible and crop.frame == 0, "cultura plantada visível (quadro de semente)")

	# E na cultura seca: nao rega mais (2026-12-20: so' o regador rega).
	await _press_interact()
	_check(not plot.watered and soil.frame == 1, "E na cultura plantada não rega (precisa do regador)")

	# Regador: rega o lote a frente (o que a tecla F faz com o regador na mao).
	_field.call("water_target")
	_check(plot.watered and soil.frame == 2, "regador rega o lote plantado (solo molhado)")

	# E com a cultura recem-regada: nada muda.
	await _press_interact()
	_check(plot.state == Plot.State.PLANTED and plot.watered and crop.frame == 0,
		"E com o solo molhado não repete ação")

	# Crescimento: semente -> em crescimento (so avanca regado).
	var seed_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED)
	var growing_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING)
	plot.advance_time(seed_time * 0.5)
	_check(plot.growth_stage == CropData.Stage.SEED and plot.watered, "meio do estágio: ainda é semente")
	plot.advance_time(seed_time * 0.5 + 0.1)
	_check(plot.growth_stage == CropData.Stage.GROWING and plot.state == Plot.State.PLANTED,
		"semente cresce para o estágio 'em crescimento'")
	_check(not plot.watered and soil.frame == 1, "solo seca ao concluir o estágio (precisa regar de novo)")
	_check(crop.frame == 1, "cultura usa o quadro de crescimento")

	# Colheita bloqueada antes de amadurecer.
	var early: Dictionary = plot.harvest()
	_check(not early["performed"] and plot.state == Plot.State.PLANTED,
		"colheita bloqueada antes da maturidade (\"%s\")" % early["message"])

	# Regador de novo e concluir o segundo estagio.
	_field.call("water_target")
	_check(plot.watered, "regador rega novamente a cultura seca")
	plot.advance_time(growing_time + 0.1)
	_check(plot.state == Plot.State.MATURE and plot.growth_stage == CropData.Stage.MATURE,
		"cultura amadurece após o segundo estágio regado")
	_check(plot.is_mature() and crop.frame == 2, "visual de cultura madura (cenoura)")

	# E: colher.
	await _press_interact()
	_check(plot.state == Plot.State.PREPARED and not plot.watered,
		"E colhe a cultura madura e deixa o lote preparado")
	_check(not crop.visible and soil.frame == 1, "após a colheita: cultura some, terra arada seca")
	_check(plot.growth_stage == CropData.Stage.SEED and plot.growth_elapsed == 0.0,
		"lote colhido zera o crescimento")
	var feedback := _field.get_node_or_null("HarvestFeedback") as Sprite2D
	_check(feedback != null and feedback.texture != null
		and feedback.global_position.y < plot.global_position.y,
		"colheita exibe o feedback visual do item sobre o lote")

	# Reutilizacao: o mesmo lote aceita novo plantio.
	await _press_interact()
	_check(plot.state == Plot.State.PLANTED and crop.visible and crop.frame == 0,
		"lote colhido pode ser replantado")
	await _wait_physics(55)
	_check(not is_instance_valid(feedback), "feedback da colheita desaparece sozinho")
func _check_plot_api() -> void:
	var plot := _field.get_plot_at(Vector2i(34, 25)) as StaticBody2D
	plot.set_process(false)

	# Bloqueios em solo nao cultivado.
	var result: Dictionary = plot.plant(CropData.CARROT)
	_check(not result["performed"] and plot.state == Plot.State.UNPREPARED,
		"plantar bloqueado em solo não cultivado (\"%s\")" % result["message"])
	result = plot.water()
	_check(not result["performed"] and not plot.watered,
		"regar bloqueado em solo não cultivado (\"%s\")" % result["message"])
	result = plot.harvest()
	_check(not result["performed"], "colher bloqueado em solo não cultivado")

	# Preparar.
	result = plot.prepare()
	_check(result["performed"] and result["action"] == &"prepare" and plot.state == Plot.State.PREPARED,
		"prepare() cultiva o solo e reporta a ação")
	result = plot.prepare()
	_check(not result["performed"], "preparar duas vezes é bloqueado")

	# Plantar.
	result = plot.plant(CropData.CARROT)
	_check(result["performed"] and result["action"] == &"plant" and plot.state == Plot.State.PLANTED,
		"plant() planta no solo cultivado")
	result = plot.plant(&"unknown_crop")
	_check(not result["performed"] and plot.crop_id == CropData.CARROT,
		"cultura desconhecida é rejeitada sem alterar o lote")
	result = plot.plant(CropData.CARROT)
	_check(not result["performed"], "plantar em lote já ocupado é bloqueado")
	result = plot.harvest()
	_check(not result["performed"] and plot.state == Plot.State.PLANTED,
		"colher antes da maturidade é bloqueado")

	# Regar e crescer.
	result = plot.water()
	_check(result["performed"] and result["action"] == &"water" and plot.watered,
		"water() rega o lote plantado")
	result = plot.water()
	_check(not result["performed"], "regar duas vezes seguidas é bloqueado")
	var seed_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED)
	var growing_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING)
	plot.advance_time(seed_time + 0.1)
	_check(plot.growth_stage == CropData.Stage.GROWING and not plot.watered,
		"crescimento consome a água e avança de estágio")
	var elapsed_before: float = plot.growth_elapsed
	plot.advance_time(100.0)
	_check(plot.growth_stage == CropData.Stage.GROWING and plot.growth_elapsed == elapsed_before,
		"crescimento para enquanto o solo está seco")
	plot.water()
	plot.advance_time(growing_time * 0.5)
	_check(plot.state == Plot.State.PLANTED and plot.growth_stage == CropData.Stage.GROWING,
		"meio do segundo estágio: ainda não madura")
	plot.advance_time(growing_time * 0.5 + 0.1)
	_check(plot.state == Plot.State.MATURE, "segundo estágio concluído: cultura madura")
	result = plot.harvest()
	_check(result["performed"] and result["action"] == &"harvest", "harvest() colhe a cultura madura")
	_check(result.get("item") == &"carrot" and result.get("amount") == 1,
		"colheita devolve o item (cenoura x1)")
	_check(plot.state == Plot.State.PREPARED
		and not (plot.get_node("Crop") as Sprite2D).visible
		and (plot.get_node("Soil") as Sprite2D).frame == 1,
		"lote volta a ficar preparado (reutilizável)")
	result = plot.plant(CropData.CARROT)
	_check(result["performed"] and plot.state == Plot.State.PLANTED,
		"lote colhido aceita novo plantio")


func _check_growth_requires_water() -> void:
	var plot := _field.get_plot_at(Vector2i(36, 25)) as StaticBody2D
	plot.set_process(false)
	plot.prepare()
	plot.plant(CropData.CARROT)
	plot.advance_time(60.0)
	_check(plot.growth_stage == CropData.Stage.SEED and plot.growth_elapsed == 0.0
		and plot.state == Plot.State.PLANTED,
		"cultura sem água não cresce (60 s simulados)")


func _check_realtime_growth() -> void:
	var plot := _field.get_plot_at(Vector2i(33, 26)) as StaticBody2D
	plot.prepare()
	plot.plant(CropData.CARROT)
	plot.water()
	# 2026-12-19: o crescimento e' por dia (dormir) e nao mais em tempo real.
	plot.set_process(true)
	await _wait_physics(12)
	_check(plot.growth_elapsed == 0.0 and plot.watered and plot.growth_stage == CropData.Stage.SEED,
		"o tempo real não faz a planta crescer (%.2f)" % plot.growth_elapsed)
	plot.set_process(false)
	plot.advance_day()
	_check(plot.growth_stage == CropData.Stage.GROWING and not plot.watered,
		"uma noite com o solo regado faz a cenoura brotar e o solo amanhece seco")


func _check_plot_walk_over() -> void:
	# Ajuste da Etapa 3: os lotes nao bloqueiam mais o jogador (caminha sobre eles).
	var plot := _field.get_plot_at(Vector2i(33, 25)) as Node2D
	await _aim(plot, "down")
	var start_y: float = _player.position.y
	_check(_field.get_target_plot() == plot, "lote selecionado antes de caminhar sobre ele")
	Input.action_press("move_down")
	await _wait_physics(40)
	Input.action_release("move_down")
	await _wait_physics(10)
	_check(_player.position.y > plot.global_position.y + 20.0,
		"jogador caminha sobre o lote preparado/plantado (y %.1f -> %.1f, lote y=%.1f)"
		% [start_y, _player.position.y, plot.global_position.y])


func _plot_has_collision(plot: Node) -> bool:
	if plot.get_node_or_null("CollisionShape2D") != null:
		return true
	if plot is CollisionObject2D:
		var body := plot as CollisionObject2D
		for owner_id in body.get_shape_owners():
			if body.shape_owner_get_shape_count(owner_id) > 0:
				return true
	return false


func _check_independence() -> void:
	var untouched := _field.get_plot_at(Vector2i(35, 25)) as StaticBody2D
	_check(untouched.state == Plot.State.UNPREPARED and not untouched.watered
		and not (untouched.get_node("Crop") as Sprite2D).visible,
		"lote vizinho permanece intacto (estado independente por lote)")


func _aim(plot: Node2D, facing: String) -> void:
	# Posiciona o jogador ao lado do lote, olhando na direcao desejada.
	_player.global_position = plot.global_position + AIM_OFFSETS[facing]
	_player.velocity = Vector2.ZERO
	var action := "move_" + facing
	Input.action_press(action)
	await _wait_physics(3)
	Input.action_release(action)
	await _wait_physics(4)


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
