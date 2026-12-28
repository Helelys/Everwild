extends SceneTree
## Etapa 85 (2026-12-28): mouse preso na janela e pausa ao sair do foco.
##   godot --headless --path . --script res://tools/validate_stage85.gd
## Sem --headless e com "-- foto", grava a foto em production/qa/evidence/.

const TEST_PATH := "user://stage85_settings.cfg"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print(("[ OK ] " if ok else "[FALHA] ") + text)
	if not ok:
		_failures += 1


func _run() -> void:
	print("--- Mouse ---")
	var settings := GameSettings.new()
	settings.load_from(TEST_PATH)
	_check(settings.mouse_mode() == Input.MOUSE_MODE_CONFINED, "o mouse começa preso na janela")
	settings.set_mouse_free(true)
	_check(settings.mouse_mode() == Input.MOUSE_MODE_VISIBLE, "em pausa ele fica solto")
	settings.set_mouse_free(false)
	settings.set_value(&"confine_mouse", false)
	_check(settings.mouse_mode() == Input.MOUSE_MODE_VISIBLE, "a opção desliga")
	settings.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	_check(not GameSettings.owns_window(self), "nos testes a janela não prende o mouse de ninguém")

	print("--- Pausa ---")
	GameState.reset_progress()
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(12)
	main.get_node("GameUI").call("close_panels")
	(main.get_node("Regions") as RegionManager).change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _frames(12)
	var pause := main.get_node("FocusPause") as FocusPause
	var clock := main.get_node("DayClock") as DayClock
	var player := get_first_node_in_group(&"player") as Player
	var muted := AudioServer.is_bus_mute(0)
	_check(not pause.is_paused(), "com a janela em foco o jogo roda")
	var before := clock.get_time_text()
	pause.pause()
	pause.pause()
	_check(pause.is_paused() and Engine.time_scale == 0.0 and AudioServer.is_bus_mute(0), "sair da janela congela o tempo e cala o som")
	var place := player.global_position
	Input.action_press(&"move_down")
	var timer := create_timer(0.05)
	var fired := [false]
	timer.timeout.connect(func() -> void: fired[0] = true)
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 1500:
		await process_frame
	Input.action_release(&"move_down")
	_check(player.global_position == place and not fired[0], "ninguém anda e nenhum temporizador corre")
	_check(clock.get_time_text() == before, "o relógio não anda")
	if "foto" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://production/qa/evidence/pausa_foco.png"))
	var key := InputEventKey.new()
	key.physical_keycode = KEY_I
	key.keycode = KEY_I
	key.pressed = true
	root.push_input(key)
	await _frames(3)
	_check(not pause.is_paused() and Engine.time_scale == 1.0 and AudioServer.is_bus_mute(0) == muted, "uma tecla continua o jogo")
	_check(not main.get_node("GameUI").call("is_inventory_open"), "e essa tecla não abre a mochila")
	await create_timer(0.1).timeout
	_check(fired[0], "os temporizadores voltam a correr")
	pause.pause()
	main.queue_free()
	await _frames(3)
	_check(Engine.time_scale == 1.0 and AudioServer.is_bus_mute(0) == muted, "sair do jogo em pausa não deixa nada congelado")
	GameState.reset_progress()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
