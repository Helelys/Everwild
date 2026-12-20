extends SceneTree
## Etapa 16 (2026-12-20): primeira missao. A partida comeca sem Lumon; a
## casa do Seu Bento virou o Centro de Pesquisa da cidade, onde a Professora
## Iara entrega o inicial depois da conversa.
##   godot --headless --path . --script res://tools/validate_stage16.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"

var _failures := 0
var _main: Node
var _regions: RegionManager
var _ui: Node
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 16 (primeira missao) ===")
	_check_catalog()
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_player = _regions.get_player() as Player
	await _check_new_game()
	await _check_research_center()
	await _check_talk_and_choose()
	await _check_after_quest()
	_finish()


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _finish() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
		quit(1)


func _check_catalog() -> void:
	print("--- Catalogo ---")
	var names := {}
	for data in RegionCatalog.build_all():
		names[data.id] = data.display_name
	_check(String(names.get(RegionCatalog.HOUSE_C_ID, "")) == "Centro de Pesquisa",
		"a antiga casa do Seu Bento se chama Centro de Pesquisa")
	_check(ResourceLoader.exists("res://assets/town/lab.png"), "arte do centro de pesquisa")


func _check_new_game() -> void:
	print("--- Nova partida ---")
	_check(not GameState.is_selection_confirmed() and GameState.get_selected_monster() == null,
		"a partida comeca sem Lumon")
	_check(not _ui.is_monster_selection_open(), "a selecao do inicial nao abre sozinha")
	_check(_player.is_control_enabled(), "o jogador anda livre desde o inicio")
	_check(_regions.get_current_region_id() == RegionCatalog.CABIN_ID, "acorda dentro da cabana")
	var quest := String(_ui.get_hud().call("get_quest_text"))
	_check(bool(_main.call("is_first_quest_active")) and quest.contains("Iara") and quest.contains("Pesquisa"),
		"placa de missao: falar com a Professora Iara no Centro de Pesquisa")
	_check(String(_ui.get_hud().call("get_notice_text")).contains("missao"), "aviso de nova missao")
	_check(not bool(_main.call("_can_start_wild_battle", MonsterCatalog.MORVANE_ID)),
		"sem Lumon o capim alto nao abre batalha")
	_check(String(_ui.get_hud().call("get_notice_text")) == String(_main.get("NO_LUMON_NOTICE")),
		"aviso de que e' perigoso andar no capim sem Lumon")


func _check_research_center() -> void:
	print("--- Centro de pesquisa ---")
	_check(_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm"), "vai ate a cidade")
	await _wait_physics(3)
	var town := _regions.get_instance(RegionCatalog.TOWN_ID)
	var lab := town.get_node_or_null("Entities/HouseC")
	var door := lab.get_node_or_null("Door") if lab != null else null
	var sign := lab.get_node_or_null("SignLabel") as Label if lab != null else null
	_check(door != null and door.target_region == RegionCatalog.HOUSE_C_ID, "porta do centro de pesquisa na cidade")
	_check(sign != null and sign.text == "PESQUISA", "placa PESQUISA sobre a porta")
	_regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _wait_physics(3)
	var inside := _regions.get_current_instance()
	_check(inside.find_child("Npc_Bento", true, false) == null, "o Seu Bento nao mora mais la'")
	var iara := inside.find_child("Npc_Iara", true, false) as Npc
	_check(iara != null and iara.service == Npc.SERVICE_RESEARCH and iara.npc_name == "Professora Iara",
		"Professora Iara dentro do centro de pesquisa")
	_check(iara != null and not iara.lines_after.is_empty(), "ela tem falas para depois da escolha")
	_check(inside.find_child("ShelfLeft", true, false) != null and inside.find_child("Counter", true, false) != null,
		"estantes de livros e bancada")


func _talk(npc: Npc) -> PackedStringArray:
	var seen := PackedStringArray()
	_main.call("_on_npc_talk_requested", npc)
	var box: Control = _ui.get_dialog_box()
	var guard := 0
	while box.is_open() and guard < 40:
		var line := String(box.call("get_current_line"))
		if seen.is_empty() or seen[seen.size() - 1] != line:
			seen.append(line)
		box.advance()
		guard += 1
	await _wait_physics(2)
	return seen


func _check_talk_and_choose() -> void:
	print("--- Conversa e escolha ---")
	var iara := _regions.get_current_instance().find_child("Npc_Iara", true, false) as Npc
	if iara == null:
		_check(false, "Professora Iara encontrada")
		return
	var lines := await _talk(iara)
	_check(lines.size() == iara.lines.size() and lines[lines.size() - 1].contains("Escolha"),
		"ela se apresenta e pede para escolher um Lumon (%d falas)" % lines.size())
	_check(_ui.is_monster_selection_open(), "depois das falas abre a escolha dos 4 iniciais")
	var selection = _ui.get_monster_selection()
	_check(int(selection.call("get_option_count")) == 4, "4 iniciais para escolher")
	_check(not _player.is_control_enabled(), "o jogador fica parado durante a escolha")
	selection.select_option(MonsterCatalog.NERITH_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _wait_physics(4)
	_check(GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID, "Nerith escolhida como parceira")
	_check(not _ui.is_monster_selection_open() and _player.is_control_enabled(), "selecao fecha e o jogador anda")
	_check(_main.call("get_talking_npc") == null, "a conversa com a pesquisadora termina")
	_check(String(_ui.get_hud().call("get_notice_text")).contains("Missao cumprida"), "aviso de missao cumprida")
	_check(not bool(_main.call("is_first_quest_active"))
		and String(_ui.get_hud().call("get_quest_text")).is_empty(), "placa de missao some")


func _check_after_quest() -> void:
	print("--- Depois da missao ---")
	var iara := _regions.get_current_instance().find_child("Npc_Iara", true, false) as Npc
	if iara == null:
		return
	var lines := await _talk(iara)
	_check(lines.size() == iara.lines_after.size() and lines[0] == iara.lines_after[0],
		"na segunda conversa ela usa as falas de depois")
	_check(not _ui.is_monster_selection_open() and GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID,
		"a escolha nao abre de novo")
	_check(_player.is_control_enabled(), "o jogador fica livre depois da conversa")
	GameState.set_monster_hp(GameState.get_monster_max_hp())
	_check(bool(_main.call("_can_start_wild_battle", MonsterCatalog.MORVANE_ID)),
		"com o Lumon o capim alto volta a abrir batalha")
