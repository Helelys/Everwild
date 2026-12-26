extends SceneTree
## Validacao do nivel 50, dos ataques redistribuidos, da cura ao dormir e do
## desmaio que leva ao hospital (2026-12-23).
## Uso: godot --headless --path . --script res://tools/validate_stage46.gd
## Com uma pasta depois de "--" (e janela), salva as capturas do desmaio nela.

const LEARN_LEVELS := [1, 1, 4, 9, 16, 25, 35, 45]
const MAX_TURNS := 40

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_levels()
	_check_old_save()
	GameState.clear_selection()
	GameState.reset_progress()
	LumonProgression.config().starter_max_level = false
	LumonProgression.config().starter_level = 1
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_player = get_first_node_in_group(&"player") as Player
	while GameState.get_team_size() < GameState.TEAM_SIZE:
		GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 5))
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.KAEDRON_ID, 5))
	await _check_sleep(false)
	await _check_sleep(true)
	await _check_defeat()
	await _check_boss_defeat()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_levels() -> void:
	print("--- Nivel 50 e ataques ---")
	_check(LumonProgression.max_level() == 50, "nível máximo 50")
	var bad: Array = []
	for id: StringName in MoveCatalog.LUMON_LEARNSETS:
		var levels: Array = []
		var strongest := 0
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[id]:
			levels.append(int(entry[0]))
			var power := MoveCatalog.move_power(entry[1])
			if int(entry[0]) >= 25:
				if power < strongest:
					bad.append([id, entry])
			strongest = maxi(strongest, power)
		if levels != LEARN_LEVELS:
			bad.append([id, levels])
	_check(bad.is_empty(), "todos aprendem do 1 ao 45 e, do 25 em diante, sempre algo tão forte quanto antes %s" % [bad])
	var lumon := LumonInstance.create(MonsterCatalog.VARKHAN_ID, 1)
	var steps: Array = []
	while lumon.level < 50:
		var result := lumon.add_xp(lumon.xp_to_next())
		if not (result["learned"] as Array).is_empty():
			steps.append(result["level"])
	_check(steps == LEARN_LEVELS.slice(2) and lumon.known_moves().size() == 8, "subindo de 1 a 50 aprende nos níveis certos %s" % [steps])


func _check_old_save() -> void:
	print("--- Jogo salvo antigo ---")
	# Nerith nivel 16 da lista antiga: sabia o Maremoto (15) e nao a Carapaca (20).
	var old := ["wave", "tidal", "pincer", "mist", "surge", "water_jet", "sting"]
	var lumon := LumonInstance.from_save({"especie": "nerith", "nivel": 16, "xp": 3, "vida": -1, "ataques": old})
	var known := lumon.known_moves()
	_check(known.slice(0, 7) == Array(old, TYPE_STRING_NAME, &"", null) and known.size() == 8 and known[7] == &"shell",
		"mantém os ataques e a ordem; o que faltava entra na reserva")


func _check_sleep(passed_out: bool) -> void:
	print("--- %s ---" % ("Desmaio das 2:00" if passed_out else "Dormir"))
	_hurt_all()
	await _main.call("pass_out" if passed_out else "sleep")
	_check(_all_healed(), "todos curados: equipe e computador")
	_main.get("_ui").call("close_panels")
	await _wait(3)


func _check_defeat() -> void:
	print("--- Derrota ---")
	_regions.change_region(&"forest", &"default")
	await _wait(4)
	var coins: int = _main.get("_economy").call("get_coins")
	var time := [_clock.day, _clock.minute]
	_hurt_all()
	_main.call("_on_wild_encounter_requested", MonsterCatalog.KAEDRON_ID, 50)
	await _wait(4)
	var battle := _main.get("_battle") as Control
	_check(battle != null, "a batalha começou")
	if battle == null:
		return
	battle.call("set_action_delay", 0.0)
	var manager := battle.call("get_manager") as BattleManager
	for turn in MAX_TURNS:
		if manager.is_finished():
			break
		if manager.can_act(BattleManager.SIDE_PLAYER):
			manager.player_defend()
		else:
			for i in GameState.TEAM_SIZE:
				if bool(manager.player_switch(i).get("performed", false)):
					break
		if manager.can_act(BattleManager.SIDE_OPPONENT):
			manager.enemy_take_turn()
		await _wait(1)
	await _wait(10)
	_check(manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT and GameState.is_team_fainted(),
		"perdeu com a equipe toda sem forças")
	battle.emit_signal("return_requested", manager.get_outcome())
	await create_timer(0.38).timeout
	_check(_player.get_animator().rotation > 0.3 and not _player.is_control_enabled(), "o personagem cai, sem controle")
	_shot("faint_fall")
	await _until_awake()
	_check(_regions.get_current_region_id() == RegionCatalog.HOSPITAL_ID, "acorda no hospital")
	_check(_player.global_position.distance_to(_spawn_position()) < 4.0, "ao lado da cama")
	_check(is_zero_approx(_player.get_animator().rotation) and _player.is_control_enabled(), "de pé e com controle")
	_check(_all_healed(), "com todos os Lumons curados")
	_check(int(_main.get("_economy").call("get_coins")) == coins and time == [_clock.day, _clock.minute], "sem perder moedas nem tempo")
	_shot("faint_hospital")
	var from := _player.global_position
	Input.action_press(&"move_down")
	await create_timer(0.8).timeout
	Input.action_release(&"move_down")
	_check(_player.global_position.y > from.y + 36.0, "o caminho até a saída está livre")


func _check_boss_defeat() -> void:
	print("--- Derrota do chefe e fuga ---")
	_regions.change_region(RegionCatalog.TIDAL_GROTTO_ID, &"from_boat")
	await _wait(4)
	_main.set("_pending_boss", ThalassorQuest.BOSS)
	_main.call("_on_wild_encounter_requested", MonsterCatalog.THALASSOR_ID, 20)
	await _wait(4)
	for lumon in GameState.get_team():
		lumon.set_hp(0)
	(_main.get("_battle") as Control).emit_signal("return_requested", BattleManager.Outcome.PLAYER_DEFEAT)
	await _until_awake()
	_check(_regions.get_current_region_id() == RegionCatalog.HOSPITAL_ID and _all_healed(), "perder do chefe também leva ao hospital")
	_regions.change_region(&"forest", &"default")
	await _wait(4)
	_main.call("_on_wild_encounter_requested", MonsterCatalog.KAEDRON_ID, 5)
	await _wait(4)
	(_main.get("_battle") as Control).emit_signal("return_requested", BattleManager.Outcome.FLED)
	await _wait(10)
	_check(_regions.get_current_region_id() == &"forest" and not bool(_main.call("is_sleeping")), "fugir não faz desmaiar")


func _until_awake() -> void:
	for i in 600:
		if not bool(_main.call("is_sleeping")):
			break
		await process_frame
	await _wait(3)


func _spawn_position() -> Vector2:
	return (_regions.get_current_instance().get_node("Spawns/from_faint") as Marker2D).global_position


func _hurt_all() -> void:
	for lumon in GameState.get_team() + GameState.get_reserve():
		lumon.set_hp(1)


func _all_healed() -> bool:
	var everyone := GameState.get_team() + GameState.get_reserve()
	return everyone.size() > GameState.TEAM_SIZE and everyone.all(func(l: LumonInstance) -> bool: return l.is_hp_full())


func _shot(title: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	root.get_texture().get_image().save_png(args[0].path_join(title + ".png"))


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["[ OK ]" if ok else "[FALHA]", what])
	if not ok:
		_failures += 1
