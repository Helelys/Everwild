extends SceneTree
## Gera capturas de tela da Etapa 6 (batalha por turnos).
## Executar SEM --headless: godot --path . --script res://tools/capture_stage6.gd

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const BATTLE_TEST_SCENE_PATH := "res://scenes/combat/battle_test.tscn"
const OUTPUT_DIR := "res://tools/_preview"

var _battle
var _manager: BattleManager


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	print("=== Capturas da Etapa 6 (combate por turnos) ===")
	await _capture_victory_battle()
	await _capture_defeat_battle()
	await _capture_battle_test_hub()
	quit(0)


## Instancia a cena de batalha real (monstro do jogador vem de GameState).
func _spawn_battle(player_id: StringName, opponent_id: StringName, delay: float):
	GameState.clear_selection()
	GameState.confirm_monster_selection(player_id)
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	var battle = packed.instantiate()
	battle.set("opponent_id", opponent_id)
	battle.set_action_delay(delay)
	root.add_child(battle)
	await _wait_frames(3)
	return battle


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name)


## Batalha 1 (vitoria do jogador): Varkhan x Nerith (adversario mais rapido).
func _capture_victory_battle() -> void:
	_battle = await _spawn_battle(MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID, 0.35)
	_manager = _battle.get_manager()
	var attack_button := _battle.get_node("ActionPanel/AttackButton") as Button
	var defend_button := _battle.get_node("ActionPanel/DefendButton") as Button
	print("Batalha 1: ", _manager.get_player().display_name, " x ", _manager.get_opponent().display_name,
		" | comeca=", _manager.get_current_side(),
		" | HP ", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" vs ", _manager.get_opponent().hp, "/", _manager.get_opponent().max_hp)
	# 1) Inicio: adversario mais rapido (VEL 8 x 7) comeca; botoes bloqueados.
	await _capture("stage6_01_battle_initial.png")

	# 2) Apos o primeiro turno automatico do adversario: vez do jogador.
	await _wait_until_idle()
	await _wait_frames(3)
	print("Apos turno do adversario: HP jogador=", _manager.get_player().hp,
		" | botoes habilitados=", not attack_button.disabled and not defend_button.disabled)
	await _capture("stage6_02_player_turn.png")

	# 3) Rodada completa de ataque (jogador ataca, adversario responde).
	attack_button.pressed.emit()
	await _wait_until_idle()
	await _wait_frames(3)
	print("Apos atacar: HP jogador=", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" | HP adversario=", _manager.get_opponent().hp, "/", _manager.get_opponent().max_hp,
		" | turnos=", _manager.get_turn_count())
	await _capture("stage6_03_after_attack_round.png")

	# 4) Defender: efeito ativo aguardando o ataque do adversario.
	defend_button.pressed.emit()
	await _wait_frames(2)
	print("Defendendo: efeito ativo=", _manager.get_player().defending,
		" | botoes desabilitados=", attack_button.disabled and defend_button.disabled)
	await _capture("stage6_04_player_defending.png")

	# 5) Apos o ataque do adversario contra a defesa (dano reduzido em 50%).
	await _wait_until_idle()
	await _wait_frames(3)
	print("Apos defender: HP jogador=", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" | defesa consumida=", not _manager.get_player().defending)
	await _capture("stage6_05_after_defend_round.png")

	# 6) Continua atacando ate a vitoria.
	var guard := 0
	while not _manager.is_finished() and guard < 80:
		guard += 1
		if not _battle.is_resolving() and not attack_button.disabled:
			attack_button.pressed.emit()
		await _wait_frames(1)
		await _wait_until_idle()
	await _wait_frames(4)
	var result_label := _battle.get_node("ActionPanel/ResultLabel") as Label
	var return_button := _battle.get_node("ActionPanel/ReturnButton") as Button
	print("Resultado batalha 1: ", result_label.text, " | turnos=", _manager.get_turn_count(),
		" | HP jogador=", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" | HP adversario=", _manager.get_opponent().hp, "/", _manager.get_opponent().max_hp,
		" | retorno visivel=", return_button.visible)
	await _capture("stage6_06_battle_victory.png")
	_battle.queue_free()
	await _wait_frames(4)

## Batalha 2 (derrota do jogador): Nerith x Varkhan.
func _capture_defeat_battle() -> void:
	_battle = await _spawn_battle(MonsterCatalog.NERITH_ID, MonsterCatalog.VARKHAN_ID, 0.08)
	_manager = _battle.get_manager()
	var attack_button := _battle.get_node("ActionPanel/AttackButton") as Button
	print("Batalha 2: ", _manager.get_player().display_name, " x ", _manager.get_opponent().display_name,
		" | comeca=", _manager.get_current_side())
	var guard := 0
	while not _manager.is_finished() and guard < 80:
		guard += 1
		if not _battle.is_resolving() and not attack_button.disabled:
			attack_button.pressed.emit()
		await _wait_frames(1)
		await _wait_until_idle()
	await _wait_frames(4)
	var result_label := _battle.get_node("ActionPanel/ResultLabel") as Label
	var return_button := _battle.get_node("ActionPanel/ReturnButton") as Button
	print("Resultado batalha 2: ", result_label.text, " | turnos=", _manager.get_turn_count(),
		" | HP jogador=", _manager.get_player().hp, "/", _manager.get_player().max_hp,
		" | HP adversario=", _manager.get_opponent().hp, "/", _manager.get_opponent().max_hp,
		" | retorno visivel=", return_button.visible)
	await _capture("stage6_07_battle_defeat.png")
	_battle.queue_free()
	await _wait_frames(4)
	_battle = null


## Cena temporaria de teste (acesso controlado a batalha, fora do fluxo normal).
func _capture_battle_test_hub() -> void:
	GameState.clear_selection()
	var packed: PackedScene = load(BATTLE_TEST_SCENE_PATH) as PackedScene
	var hub = packed.instantiate()
	root.add_child(hub)
	await _wait_frames(4)
	var info := hub.get_node_or_null("Frame/InfoLabel") as Label
	print("Hub de teste: escolha controlada=", GameState.get_selected_monster_id(),
		" | info=", info.text.replace("\n", " / ") if info != null else "")
	await _capture("stage6_08_battle_test_hub.png")
	hub.queue_free()
	await _wait_frames(3)


func _wait_until_idle(max_frames: int = 900) -> void:
	var frames := 0
	while _battle != null and is_instance_valid(_battle) and _battle.is_resolving() and frames < max_frames:
		await process_frame
		frames += 1

