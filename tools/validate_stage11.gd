extends SceneTree
## Validacao automatizada da Etapa 11: energia do jogador e som do capim alto.
##
## Cobre: regras da energia (gastar, recuperar, limite, desmaio, sem gastar
## alem do que tem) vindas de assets/data/energy.tres; a barra da HUD mostra a
## energia e muda de cor; andar e correr nao gastam energia; dormir enche a
## barra e desmaiar devolve metade; o capim alto toca o farfalhar enquanto o
## jogador anda nele e fica em silencio quando ele para ou sai.
##
## Uso: godot --headless --path . --script res://tools/validate_stage11.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const Palette := preload("res://scripts/art/palette.gd")
const ENERGY_CONFIG := "res://assets/data/energy.tres"

var _failures := 0
var _main: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 11 (energia e som do capim) ===")
	_check_energy_rules()
	await _check_main()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d FALHA(S)" % _failures)
	for action: StringName in [&"move_right", &"run"]:
		Input.action_release(action)
	if _main != null:
		_main.queue_free()
	await process_frame
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _check_energy_rules() -> void:
	print("--- Regras da energia ---")
	var cfg := load(ENERGY_CONFIG) as EnergyConfig
	_check(cfg != null and cfg.max_energy == 100 and cfg.starting_energy == 100,
		"energy.tres: maximo 100, comeca cheia")
	var energy := PlayerEnergy.new()
	var seen: Array = []
	energy.energy_changed.connect(func(current: int, maximum: int) -> void: seen.append([current, maximum]))
	_check(energy.get_energy() == 100 and energy.get_max() == 100 and is_equal_approx(energy.get_ratio(), 1.0),
		"energia nova: 100/100")
	_check(energy.spend(30) and energy.get_energy() == 70 and seen == [[70, 100]], "gastar 30 -> 70 e avisa a HUD")
	_check(not energy.spend(80) and energy.get_energy() == 70, "sem energia suficiente nao gasta nada")
	_check(not energy.spend(-5) and energy.get_energy() == 70, "gasto negativo e' recusado")
	energy.restore(50)
	_check(energy.get_energy() == 100, "recuperar nao passa do maximo")
	energy.set_energy(-10)
	_check(energy.get_energy() == 0 and energy.is_exhausted() and energy.can_spend(0), "energia nao fica negativa")
	energy.restore_after_pass_out()
	_check(energy.get_energy() == 50, "desmaio devolve metade da energia (50)")
	energy.refill()
	_check(energy.get_energy() == 100, "dormir enche a barra")
	var count := seen.size()
	energy.refill()
	_check(seen.size() == count, "sem mudanca, sem aviso repetido")
	energy.free()


func _check_main() -> void:
	print("--- Partida real ---")
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _physics(6)
	var regions := _main.get_node("Regions") as RegionManager
	var ui = _main.get_node("GameUI")
	var hud: Control = ui.get_hud()
	var energy := _main.call("get_energy") as PlayerEnergy
	var bar: Control = hud.call("get_energy_bar")
	_check(energy != null and energy.get_energy() == 100, "partida comeca com a energia cheia")
	_check(bar != null and bar.visible and String(hud.call("get_displayed_energy")) == "100/100",
		"barra de energia na HUD: 100/100")
	_check(bar.size.x > bar.size.y * 5.0 and bar.position.y + bar.size.y < 60, "barra horizontal no topo da tela")
	for other_name: String in ["WalletPanel", "SoulsPanel", "NoticePlate"]:
		var other := hud.get_node(other_name) as Control
		_check(not bar.get_rect().intersects(other.get_rect()), "barra nao cobre %s" % other_name)
	energy.spend(60)
	_check(String(hud.call("get_displayed_energy")) == "40/100" and is_equal_approx(float(bar.get("ratio")), 0.4),
		"gastar 60 atualiza a barra (40/100)")
	_check(bar.call("get_fill_color") == Palette.FLOWER_YELLOW, "40% de energia: barra amarela")
	energy.set_energy(10)
	_check(bar.call("get_fill_color") == Palette.BERRY, "10% de energia: barra vermelha")
	energy.refill()
	_check(bar.call("get_fill_color") == Palette.LEAF_LIGHT, "cheia: barra verde")

	# Andar e correr nao gastam energia.
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(4)
	var player := regions.get_player() as Node2D
	var start := player.global_position
	Input.action_press(&"move_right")
	Input.action_press(&"run")
	await _physics(40)
	Input.action_release(&"run")
	Input.action_release(&"move_right")
	_check(player.global_position.x > start.x + 20.0, "jogador correu pela fazenda")
	_check(energy.get_energy() == 100, "correr nao gasta energia")

	# Dormir enche, desmaiar devolve metade.
	energy.set_energy(15)
	regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(2)
	_main.call("sleep")
	await _wait_sleep()
	_check(energy.get_energy() == 100 and String(hud.call("get_displayed_energy")) == "100/100",
		"dormir na cama enche a energia")
	energy.set_energy(15)
	_main.call("pass_out")
	await _wait_sleep()
	_check(energy.get_energy() == 50, "desmaiar acorda com metade da energia")

	# Som do capim alto.
	regions.change_region(RegionCatalog.FOREST_ID)
	await _physics(4)
	var grass := regions.get_current_instance().get_node("GrassEncounters") as GrassEncounter
	grass.encounter_chance = 0.0
	_check(grass.rustle_sounds.size() == 3 and grass.rustle_sounds.all(func(s): return s is AudioStream),
		"tres variacoes de farfalhar carregadas")
	var rustle := grass.get_node_or_null("RustlePlayer") as AudioStreamPlayer
	_check(rustle != null and rustle.bus == &"SFX", "farfalhar toca no barramento de efeitos (SFX)")
	player = regions.get_player() as Node2D
	# Comeca na celula (e direcao) com a fileira de capim mais comprida:
	# andando 0.5 s o jogador nao pode sair da moita antes do segundo passo.
	var cells: Array = grass.get_patch_cells()
	var cell: Vector2 = cells[0]
	var walk_dir := Vector2.RIGHT
	var best := -1
	for candidate in cells:
		for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
			var run := 0
			while cells.has(Vector2(candidate) + dir * (run + 1)):
				run += 1
			if run > best:
				best = run
				cell = candidate
				walk_dir = dir
	var walk_action: StringName = {Vector2.RIGHT: &"move_right", Vector2.LEFT: &"move_left",
		Vector2.DOWN: &"move_down", Vector2.UP: &"move_up"}[walk_dir]
	var tile := float(grass.tile_size)
	player.global_position = grass.to_global(cell * tile + Vector2(tile, tile) * 0.5)
	await _physics(4)
	var before := grass.get_rustle_count()
	_check(before == 0, "parado no capim: sem som")
	Input.action_press(walk_action)
	await _physics(4)
	var first := grass.get_rustle_count()
	# O farfalhar conta tempo de quadro (_process): espera 0.5 s dele, e nao
	# 30 quadros de fisica, que sem janela podem passar em menos tempo.
	var elapsed := 0.0
	while elapsed < 0.5:
		await process_frame
		elapsed += root.get_process_delta_time()
	Input.action_release(&"move_right")
	var walking := grass.get_rustle_count()
	_check(first >= 1, "comecou a andar no capim: farfalhar na hora")
	_check(walking >= 2 and walking <= 4, "andando 0.5 s no capim: um farfalhar a cada passo (%d)" % walking)
	await _physics(20)
	var stopped := grass.get_rustle_count()
	await _physics(30)
	_check(grass.get_rustle_count() == stopped, "parou de andar: o som para")
	player.global_position = Vector2(-500, -500)
	await _physics(30)
	_check(grass.get_rustle_count() == stopped, "fora do capim: sem som")
	_check(energy.get_energy() == 50, "andar no capim nao gasta energia")


func _wait_sleep() -> void:
	await _physics(2)
	var guard := 0
	while bool(_main.call("is_sleeping")) and guard < 600:
		await process_frame
		guard += 1
	await _physics(2)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
