extends SceneTree
## Etapa 82 (2026-12-28): libertar Lumons, na aba Lumons e no computador.
##   godot --headless --path . --script res://tools/validate_stage82.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const TabScript := preload("res://scripts/ui/soul_inventory_panel.gd")
const ComputerScript := preload("res://scripts/ui/lumon_computer_panel.gd")
const OUT := "res://production/qa/evidence/libertar_%s.png"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print(("[ OK ] " if ok else "[FALHA] ") + text)
	if not ok:
		_failures += 1


func _run() -> void:
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	await _check_tab()
	await _check_computer()
	GameState.reset_progress()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_tab() -> void:
	print("--- Aba Lumons ---")
	var panel: Control = TabScript.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(panel)
	panel.bind(GameState.get_soul_inventory())
	panel.open()
	panel.select_team(0)
	await process_frame
	var frame: Control = panel._frame
	var release: Button = frame.get_node("ReleaseButton")
	var yes: Button = frame.get_node("DiscardYesButton")
	var no: Button = frame.get_node("DiscardNoButton")
	_check(release.visible and release.disabled and not panel.ask_release(), "o último da equipe não pode ser libertado")
	for id: StringName in [&"sylvanin", &"thalassor", &"ravok"]:
		GameState.add_lumon(LumonInstance.create(id, 7))
	panel.select_team(1)
	_check(not release.disabled and not panel.confirm_release() and GameState.get_team_size() == 4, "sem a pergunta, ninguém sai")
	await _photo("aba")
	release.pressed.emit()
	_check(panel.is_asking_release() and yes.text == "Sim, libertar" and GameState.get_team_size() == 4
		and not panel.get_discard_text().contains("Cuidado"), "Libertar pergunta antes")
	await _photo("aba_pergunta")
	no.pressed.emit()
	_check(not panel.is_asking_release() and GameState.get_team_size() == 4 and release.visible, "Cancelar mantém o Lumon")
	release.pressed.emit()
	panel.select_team(2)
	_check(not panel.is_asking_release(), "escolher outro desfaz a pergunta")
	release.pressed.emit()
	_check(panel.get_discard_text().contains("Cuidado: Thalassor"), "Thalassor: aviso extra")
	await _photo("aba_aviso")
	panel.close()
	panel.open()
	_check(not panel.is_asking_release() and GameState.get_team_size() == 4, "fechar a aba desfaz a pergunta")
	panel.select_team(1)
	release.pressed.emit()
	yes.pressed.emit()
	_check(GameState.count_owned(&"sylvanin") == 0 and panel.get_team_names() == ["Varkhan", "Thalassor", "Ravok"],
		"Sim: só o escolhido vai embora")
	_check(panel.get_message_text().contains("Sylvanin foi embora") and GameState.is_awakened(&"sylvanin"),
		"a aba avisa, e o Lumonário não esquece")
	await _photo("aba_depois")
	panel.select_team(0)
	release.pressed.emit()
	yes.pressed.emit()
	_check(GameState.get_lead().species_id == &"thalassor", "libertar o parceiro: o segundo assume")
	GameState.get_soul_inventory().add_soul(&"elarion")
	panel.select_slot(0)
	panel.ask_discard()
	_check(yes.text == "Sim, descartar" and not release.visible, "o rubi continua com Descartar")
	yes.pressed.emit()
	_check(GameState.get_soul_inventory().is_empty() and GameState.get_team_size() == 2, "descartar rubi não mexe na equipe")
	panel.queue_free()
	await process_frame


func _check_computer() -> void:
	print("--- Computador ---")
	for id: StringName in [&"verdaryn", &"elarion", &"elarion", &"sylvarn"]:
		GameState.add_lumon(LumonInstance.create(id, 4))
	for level: int in [3, 9]:
		GameState.add_lumon(LumonInstance.create(&"marinix", level))
	var panel: Control = ComputerScript.new()
	root.add_child(panel)
	panel.open()
	await process_frame
	var release: Button = panel._frame.get_node("ReleaseButton")
	var move: Button = panel._frame.get_node("MoveButton")
	_check(not release.visible and not panel.ask_release(), "sem ninguém escolhido, sem botão")
	panel.select_stored(1)
	_check(release.visible and move.text == "Trocar", "guardado: Trocar e Libertar")
	await _photo("pc")
	release.pressed.emit()
	_check(panel.is_asking_release() and move.text == "Sim, libertar" and release.text == "Cancelar", "o computador também pergunta")
	await _photo("pc_pergunta")
	release.pressed.emit()
	_check(not panel.is_asking_release() and GameState.get_reserve().size() == 2 and move.text == "Trocar", "Cancelar mantém")
	release.pressed.emit()
	move.pressed.emit()
	_check(GameState.get_reserve().size() == 1 and GameState.get_reserve_member(0).level == 3 and GameState.get_team_size() == 6,
		"com dois iguais, sai só o escolhido")
	panel.select_stored(0)
	move.pressed.emit()
	_check(panel.is_swapping() and not release.visible and not panel.ask_release(), "no meio de uma troca não dá para libertar")
	move.pressed.emit()
	panel.select_team(0)
	release.pressed.emit()
	_check(panel._info_label.text.contains("talvez"), "Thalassor: aviso no computador")
	await _photo("pc_aviso")
	move.pressed.emit()
	_check(GameState.get_team_size() == 5 and GameState.count_owned(&"thalassor") == 0, "dá para libertar da equipe")
	while GameState.get_team_size() > 1:
		GameState.release_lumon(GameState.get_team_member(0))
	panel.select_team(0)
	_check(release.disabled and not panel.ask_release() and not GameState.release_lumon(GameState.get_lead()),
		"o último da equipe fica")
	panel.queue_free()


func _photo(tag: String) -> void:
	if not "foto" in OS.get_cmdline_user_args():
		return
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT % tag))
