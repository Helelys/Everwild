extends SceneTree
## Etapa 81 (2026-12-28): descartar rubis de alma na aba Lumons.
##   godot --headless --path . --script res://tools/validate_stage81.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const PanelScript := preload("res://scripts/ui/soul_inventory_panel.gd")
const LumonarioPanelScript := preload("res://scripts/ui/lumonario_panel.gd")
const OUT := "res://production/qa/evidence/rubi_descartar_%s.png"
const FULL: Array[StringName] = [&"sylvanin", &"verdaryn", &"thalassor", &"ravok", &"elarion"]

var _failures := 0
var _panel: Control


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print(("[ OK ] " if ok else "[FALHA] ") + text)
	if not ok:
		_failures += 1


func _run() -> void:
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var bag := GameState.get_soul_inventory()
	for id in FULL:
		bag.add_soul(id)
	_panel = PanelScript.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_panel)
	_panel.bind(bag)
	_panel.open()
	await process_frame
	var frame: Control = _panel._frame
	var discard: Button = frame.get_node("DiscardButton")
	var yes: Button = frame.get_node("DiscardYesButton")
	var no: Button = frame.get_node("DiscardNoButton")

	_panel.select_team(0)
	_check(not discard.visible and not _panel.ask_discard(), "Lumon da equipe não tem Descartar")
	_check(not _panel.confirm_discard() and bag.count() == 5, "sem a pergunta, nada é descartado")
	_panel.select_slot(0)
	_check(discard.visible and not yes.visible, "rubi selecionado mostra Descartar")
	await _photo("botao")
	discard.pressed.emit()
	_check(yes.visible and no.visible and not discard.visible and bag.count() == 5, "Descartar pergunta antes")
	_check(not _panel.get_discard_text().contains("Cuidado"), "Lumon comum: pergunta simples")
	await _photo("pergunta")
	no.pressed.emit()
	_check(not _panel.is_asking_discard() and bag.count() == 5 and discard.visible, "Cancelar mantém o rubi")
	discard.pressed.emit()
	_panel.select_slot(1)
	_check(not _panel.is_asking_discard(), "escolher outro rubi desfaz a pergunta")
	discard.pressed.emit()
	_panel.close()
	_panel.open()
	_check(not _panel.is_asking_discard() and bag.count() == 5, "fechar a aba desfaz a pergunta")

	_panel.select_slot(2)
	discard.pressed.emit()
	_check(_panel.get_discard_text().contains("Cuidado: Thalassor"), "Thalassor, só da missão: aviso extra")
	await _photo("aviso")
	no.pressed.emit()
	GameState.add_lumon(LumonInstance.create(&"thalassor", 12))
	_check(not PanelScript.discard_question(bag.get_soul(2)).contains("Cuidado"), "se já tem um desperto, sem aviso extra")
	_check(LumonarioPanelScript.is_wild(&"sylvanin") and LumonarioPanelScript.is_wild(&"rokthar") \
		and not LumonarioPanelScript.is_wild(&"thalassor"), "quem aparece na natureza")

	var rewards := SoulRewardManager.new()
	var full: Dictionary = rewards.resolve_reward(&"sylvarn", bag, 5, 0.0)
	_check(full["reason"] == SoulRewardManager.RESULT_FULL and String(full["message"]).contains("Descarte"),
		"baú cheio: o aviso diz para descartar um")
	_panel.select_slot(0)
	discard.pressed.emit()
	yes.pressed.emit()
	_check(bag.count() == 4 and not bag.has_soul(&"sylvanin") and _panel.get_capacity_text() == "4/5", "Sim: o rubi some e o espaço fica livre")
	_check(_panel.get_message_text().contains("Sylvanin descartado"), "a aba avisa o que foi descartado")
	await _photo("depois")
	_check(bool(rewards.resolve_reward(&"sylvarn", bag, 5, 0.0)["found"]) and bag.has_soul(&"sylvarn"), "com espaço, o rubi novo entra")
	for i in 5:
		_panel.select_slot(0)
		_panel.ask_discard()
		_panel.confirm_discard()
	_check(bag.is_empty() and not discard.visible and not yes.visible, "dá para esvaziar o baú; sem rubi, sem botão")

	GameState.clear_souls()
	GameState.reset_progress()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _photo(tag: String) -> void:
	if not "foto" in OS.get_cmdline_user_args():
		return
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT % tag))
