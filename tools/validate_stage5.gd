extends SceneTree
## Validacao automatizada da Etapa 5 (sem interface grafica).
##
## Cobre: catalogo central de monstros (17 criaturas, 4 iniciais, ids unicos,
## recursos e sprites carregados, atributos positivos), GameState (confirmacao,
## persistencia em memoria, limpeza), tela de selecao inicial (4 cartoes com
## sprite/nome/elemento/descricao/atributos, destaque, clique, hover e
## confirmacao em dois passos), bloqueio do jogador e do teclado enquanto a
## selecao esta aberta, liberacao do jogo apos confirmar, permanencia da
## escolha ao trocar de regiao e ao recarregar a cena, listas de encontros por
## regiao/periodo (somente dados) e ausencia de combate/spawns.
##
## Uso: godot --headless --path . --script res://tools/validate_stage5.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _inventory: Inventory
var _economy: Economy
var _selection
var _emitted_ids: Array[StringName] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	print("=== Validação da Etapa 5 (monstros e seleção inicial) ===")
	_check_catalog()
	_check_game_state()

	print("--- Parte 1: nova partida sem Lumon; a pesquisadora abre a seleção ---")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	_check(main_scene != null, "cena principal carregada")
	if main_scene == null:
		_finish()
		return
	_main = main_scene.instantiate()
	root.add_child(_main)
	await _wait_physics(6)

	_regions = _main.get_node_or_null("Regions") as RegionManager
	_inventory = _main.get_node_or_null("Inventory") as Inventory
	_economy = _main.get_node_or_null("Economy") as Economy
	_ui = _main.get_node_or_null("GameUI")
	_check(_regions != null and _inventory != null and _economy != null and _ui != null,
		"Regions, Inventory, Economy e GameUI presentes em main.tscn")
	if _regions == null or _inventory == null or _economy == null or _ui == null:
		_finish()
		return
	_player = _regions.get_player() as Player
	_check(_player != null, "jogador encontrado pelo RegionManager")
	if _player == null:
		_finish()
		return
	_selection = _ui.get_monster_selection()
	_check(_selection != null, "tela de seleção de monstro presente em game_ui.tscn")
	if _selection == null:
		_finish()
		return
	_ui.monster_selected.connect(_on_ui_monster_selected)

	_check(not GameState.is_selection_confirmed(), "nova partida começa sem monstro confirmado")
	_check(GameState.get_selected_monster_id().is_empty() and GameState.get_selected_monster() == null,
		"GameState sem escolha antes da confirmação")
	# Desde 2026-12-20 a selecao nao abre sozinha: a primeira missao manda
	# falar com a Professora Iara, no centro de pesquisa da cidade.
	_check(not _ui.is_monster_selection_open(), "nova partida não abre a seleção sozinha")
	_check(_player.is_control_enabled(), "jogador livre para ir até a cidade")
	_check(bool(_main.call("is_first_quest_active"))
		and not String(_ui.get_hud().call("get_quest_text")).is_empty(), "primeira missão ativa na HUD")
	await _talk_to_researcher()
	_check(_ui.is_monster_selection_open() and _selection.is_open(),
		"conversar com a pesquisadora abre a seleção inicial")
	_check(not _player.is_control_enabled(), "jogador bloqueado enquanto a seleção está aberta")
	_check(not _ui.is_inventory_open() and not _ui.is_sell_panel_open(),
		"inventário e venda fechados durante a seleção")

	print("--- Parte 2: cartões, destaque e navegação ---")
	_check_selection_options()

	print("--- Parte 3: bloqueio do mundo durante a seleção ---")
	await _check_world_blocked()

	print("--- Parte 4: confirmação em dois passos ---")
	_check_confirmation_flow()

	print("--- Parte 5: jogo liberado após confirmar ---")
	await _check_after_confirmation()

	print("--- Parte 6: troca de região e listas de encontros ---")
	await _check_regions_and_encounters()

	print("--- Parte 7: estado permanece em uma nova carga da cena ---")
	await _check_reload_keeps_selection()

	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	_finish()


## Vai ao centro de pesquisa e conversa com a Professora Iara ate o fim.
func _talk_to_researcher() -> void:
	_regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _wait_physics(3)
	var iara := _regions.get_current_instance().find_child("Npc_Iara", true, false) as Npc
	_check(iara != null and iara.service == Npc.SERVICE_RESEARCH, "Professora Iara no centro de pesquisa")
	if iara == null:
		return
	_main.call("_on_npc_talk_requested", iara)
	var box: Control = _ui.get_dialog_box()
	var guard := 0
	while box.is_open() and guard < 40:
		box.advance()
		guard += 1
	await _wait_physics(2)


func _finish() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	GameState.clear_selection()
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


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _send_action(action: StringName, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _on_ui_monster_selected(monster_id: StringName) -> void:
	_emitted_ids.append(monster_id)


func _check_catalog() -> void:
	var ids: Array[StringName] = MonsterCatalog.monster_ids()
	var starter_ids: Array[StringName] = MonsterCatalog.starter_ids()
	_check(ids.size() == 36, "catálogo com 36 monstros cadastrados (3 da caverna, 3 da praia, 7 do cemitério e 8 versões Dark inclusos)")
	_check(starter_ids.size() == 4, "seleção inicial oferece 4 monstros")
	var unique := {}
	for id in ids:
		unique[id] = true
	_check(unique.size() == ids.size(), "ids do catálogo são únicos")
	_check(starter_ids == ids.slice(0, 4), "os 4 iniciais abrem a ordem do catálogo")
	var starter_monsters: Array[MonsterData] = MonsterCatalog.starter_monsters()
	_check(starter_monsters.size() == 4, "starter_monsters devolve os 4 recursos")
	_check(MonsterCatalog.wild_ids().size() == 11 and MonsterCatalog.wild_monsters().size() == 11,
		"wild_ids/wild_monsters devolvem as 11 criaturas selvagens")
	_check(not MonsterCatalog.has_monster(&"inexistente"), "id desconhecido não existe no catálogo")
	_check(MonsterCatalog.get_monster(&"inexistente") == null, "get_monster desconhecido devolve null")

	var all_ok := true
	var seen_names := {}
	for monster: MonsterData in MonsterCatalog.get_all():
		# As versoes Dark (DarkForms) sao montadas em codigo: nao tem .tres.
		if monster == null or (monster.resource_path.is_empty() and not DarkForms.is_dark(monster.id)):
			all_ok = false
			continue
		if monster.id.is_empty() or not MonsterCatalog.has_monster(monster.id):
			all_ok = false
		if monster.display_name.strip_edges().is_empty() or seen_names.has(monster.display_name):
			all_ok = false
		seen_names[monster.display_name] = true
		if monster.description.strip_edges().is_empty():
			all_ok = false
		if monster.sprite == null or monster.sprite.get_width() <= 0 or monster.sprite.get_height() <= 0:
			all_ok = false
		if monster.base_hp <= 0 or monster.base_attack <= 0 or monster.base_defense <= 0 or monster.base_speed <= 0:
			all_ok = false
	_check(all_ok, "monstros com id válido, nome único, descrição, sprite e atributos positivos")
	_check(MonsterCatalog.get_all().size() == 36, "get_all devolve os 36 monstros")

	var varkhan := MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID)
	var sylvarn := MonsterCatalog.get_monster(MonsterCatalog.SYLVARN_ID)
	var nerith := MonsterCatalog.get_monster(MonsterCatalog.NERITH_ID)
	var kaedron := MonsterCatalog.get_monster(MonsterCatalog.KAEDRON_ID)
	_check(varkhan != null and varkhan.display_name == "Varkhan"
		and varkhan.element == MonsterData.Element.FIRE and varkhan.get_element_name() == "Fogo"
		and not varkhan.is_dual_element()
		and varkhan.base_hp == 20 and varkhan.base_attack == 5 and varkhan.base_sp_attack == 10 and varkhan.base_defense == 5
		and varkhan.base_sp_defense == 6 and varkhan.base_speed == 9,
		"Varkhan (varkhan): Fogo, HP 20 / ATK 5 / ATK SP 10 / DEF 5 / DEF SP 6 / SPD 9")
	_check(sylvarn != null and sylvarn.display_name == "Sylvarn"
		and sylvarn.element == MonsterData.Element.GRASS and sylvarn.get_element_name() == "Grama"
		and not sylvarn.is_dual_element()
		and sylvarn.base_hp == 22 and sylvarn.base_attack == 10 and sylvarn.base_sp_attack == 4 and sylvarn.base_defense == 7
		and sylvarn.base_sp_defense == 5 and sylvarn.base_speed == 9,
		"Sylvarn (sylvarn): Grama, HP 22 / ATK 10 / ATK SP 4 / DEF 7 / DEF SP 5 / SPD 9")
	_check(nerith != null and nerith.display_name == "Nerith"
		and nerith.element == MonsterData.Element.WATER and nerith.get_element_name() == "Água"
		and not nerith.is_dual_element() and not nerith.has_secondary_element
		and nerith.base_hp == 22 and nerith.base_attack == 2 and nerith.base_sp_attack == 10 and nerith.base_defense == 6
		and nerith.base_sp_defense == 9 and nerith.base_speed == 8,
		"Nerith (nerith): Água, HP 22 / ATK 4 / ATK SP 8 / DEF 6 / DEF SP 9 / SPD 8")
	_check(kaedron != null and kaedron.display_name == "Kaedron"
		and kaedron.element == MonsterData.Element.NORMAL and kaedron.get_element_name() == "Normal"
		and not kaedron.is_dual_element()
		and kaedron.base_hp == 28 and kaedron.base_attack == 10 and kaedron.base_sp_attack == 3 and kaedron.base_defense == 8
		and kaedron.base_sp_defense == 9 and kaedron.base_speed == 5,
		"Kaedron (kaedron): Normal, HP 28 / ATK 10 / ATK SP 3 / DEF 8 / DEF SP 9 / SPD 5")
	_check(MonsterData.element_name(MonsterData.Element.NORMAL) == "Normal",
		"element_name() traduz os elementos")


func _check_game_state() -> void:
	GameState.clear_selection()
	_check(not GameState.is_selection_confirmed() and GameState.get_selected_monster_id().is_empty()
		and GameState.get_selected_monster() == null, "clear_selection zera a escolha")
	_check(GameState.confirm_monster_selection(MonsterCatalog.SYLVARN_ID),
		"GameState aceita monstro do catálogo")
	_check(GameState.is_selection_confirmed()
		and GameState.get_selected_monster_id() == MonsterCatalog.SYLVARN_ID
		and GameState.get_selected_monster() == MonsterCatalog.get_monster(MonsterCatalog.SYLVARN_ID),
		"escolha confirmada fica disponível por id e por recurso")
	GameState.clear_selection()
	_check(not GameState.is_selection_confirmed() and GameState.get_selected_monster() == null,
		"clear_selection prepara uma nova partida")


func _check_selection_options() -> void:
	var starter_ids: Array[StringName] = MonsterCatalog.starter_ids()
	var option_ids: Array[StringName] = _selection.get_option_ids()
	_check(_selection.get_option_count() == 4, "seleção mostra 4 opções")
	_check(option_ids == starter_ids, "opções na ordem do catálogo (varkhan, nerith, sylvarn, kaedron)")
	var panel := _selection.get_node_or_null("Frame/OptionsPanel") as HBoxContainer
	_check(panel != null and panel.get_child_count() == 4, "4 cartões instanciados no painel de opções")
	if panel == null:
		return
	var cards_ok := true
	for monster: MonsterData in MonsterCatalog.starter_monsters():
		var card := panel.get_node_or_null("Option_" + String(monster.id)) as PanelContainer
		if card == null:
			cards_ok = false
			continue
		var sprite := card.get_node_or_null("Margin/Content/Sprite") as TextureRect
		var name_label := card.get_node_or_null("Margin/Content/NameLabel") as Label
		var element_label := card.get_node_or_null("Margin/Content/ElementLabel") as Label
		var desc_label := card.get_node_or_null("Margin/Content/DescriptionLabel") as Label
		var stats := card.get_node_or_null("Margin/Content/Stats") as GridContainer
		if sprite == null or sprite.texture == null or sprite.texture.resource_path != "res://art/ui/starters/%s.png" % monster.id:
			cards_ok = false
		if name_label == null or name_label.text != monster.display_name:
			cards_ok = false
		if element_label == null or element_label.text != monster.get_element_name():
			cards_ok = false
		if desc_label == null or desc_label.text != monster.description:
			cards_ok = false
		if stats == null or stats.get_child_count() != 12:
			cards_ok = false
			continue
		var expected := {
			"StatHPValue": str(monster.base_hp),
			"StatATKValue": str(monster.base_attack),
			"StatATKSPValue": str(monster.base_sp_attack),
			"StatDEFValue": str(monster.base_defense),
			"StatDEFSPValue": str(monster.base_sp_defense),
			"StatSPDValue": str(monster.base_speed),
		}
		for node_name: String in expected:
			var value_label := stats.get_node_or_null(node_name) as Label
			if value_label == null or value_label.text != expected[node_name]:
				cards_ok = false
	_check(cards_ok, "cada cartão mostra sprite, nome, elemento, descrição e os 6 atributos")

	_check(_selection.get_selected_monster_id() == starter_ids[0],
		"primeiro monstro (Varkhan) destacado ao abrir")
	var first_card := panel.get_node("Option_" + String(starter_ids[0])) as PanelContainer
	var second_card := panel.get_node("Option_" + String(starter_ids[1])) as PanelContainer
	_check(_card_is_highlighted(first_card) and not _card_is_highlighted(second_card),
		"apenas o cartão selecionado tem estilo de destaque")
	var message_label := _selection.get_node("Frame/MessageLabel") as Label
	_check(message_label != null and message_label.text.contains("Varkhan"),
		"mensagem indica o monstro selecionado")

	_check(_selection.select_option(MonsterCatalog.NERITH_ID), "select_option aceita monstro da lista")
	_check(_selection.get_selected_monster_id() == MonsterCatalog.NERITH_ID
		and _selection.get_selected_monster() == MonsterCatalog.get_monster(MonsterCatalog.NERITH_ID),
		"destaque vai para Nerith (nerith)")
	var nerith_card := panel.get_node("Option_nerith") as PanelContainer
	_check(_card_is_highlighted(nerith_card) and not _card_is_highlighted(first_card),
		"estilo de destaque acompanha a seleção")
	_check(not _selection.select_option(&"dragao"), "select_option ignora id fora da seleção")
	_check(_selection.get_selected_monster_id() == MonsterCatalog.NERITH_ID,
		"seleção permanece após tentativa inválida")

	var hover_card := panel.get_node("Option_sylvarn") as PanelContainer
	var base_bg := (hover_card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color
	hover_card.mouse_entered.emit()
	var hover_bg := (hover_card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color
	_check(hover_bg != base_bg, "hover destaca o cartão sob o mouse")
	hover_card.mouse_exited.emit()
	_check((hover_card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color == base_bg,
		"sair com o mouse devolve o estilo normal")

	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	first_card.gui_input.emit(click)
	_check(_selection.get_selected_monster_id() == starter_ids[0],
		"clique no cartão seleciona o monstro")
	_check(_card_is_highlighted(first_card) and not _card_is_highlighted(nerith_card),
		"clique move o destaque visual")


func _card_is_highlighted(card: Control) -> bool:
	if card == null:
		return false
	var box := card.get_theme_stylebox("panel") as StyleBoxFlat
	return box != null and box.border_width_left == 2


func _check_world_blocked() -> void:
	# Teclado do mundo bloqueado: I nao abre o inventario.
	_send_action(&"toggle_inventory", true)
	await _wait_frames(2)
	_send_action(&"toggle_inventory", false)
	await _wait_frames(1)
	_check(not _ui.is_inventory_open(), "atalho de inventário bloqueado durante a seleção")

	# Teclas da propria selecao: ui_accept pergunta, Esc volta.
	_send_action(&"ui_accept", true)
	await _wait_frames(2)
	_send_action(&"ui_accept", false)
	await _wait_frames(1)
	_check(_selection.is_confirmation_pending(), "tecla de confirmar (ui_accept) pede confirmação")
	_send_action(&"ui_cancel", true)
	await _wait_frames(2)
	_send_action(&"ui_cancel", false)
	await _wait_frames(1)
	_check(_selection.is_open() and not _selection.is_confirmation_pending(),
		"Esc cancela a pergunta sem fechar a seleção")

	# Jogador parado mesmo com direcao pressionada.
	var before := _player.global_position
	Input.action_press("move_right")
	await _wait_physics(12)
	Input.action_release("move_right")
	await _wait_physics(4)
	var moved := _player.global_position - before
	_check(absf(moved.x) < 1.0 and absf(moved.y) < 1.0,
		"jogador não se move enquanto a seleção está aberta")


func _check_confirmation_flow() -> void:
	var confirm_button := _selection.get_node_or_null("Frame/ConfirmButton") as Button
	var yes_button := _selection.get_node_or_null("Frame/ConfirmYesButton") as Button
	var no_button := _selection.get_node_or_null("Frame/ConfirmNoButton") as Button
	_check(confirm_button != null and yes_button != null and no_button != null,
		"botões 'Escolher', 'Sim, iniciar' e 'Voltar' presentes")
	if confirm_button == null or yes_button == null or no_button == null:
		return
	_check(confirm_button.visible and not confirm_button.disabled
		and not yes_button.visible and not no_button.visible,
		"estado inicial: apenas 'Escolher' visível e habilitado")

	confirm_button.pressed.emit()
	_check(_selection.is_confirmation_pending(), "clicar em 'Escolher' pede confirmação")
	_check(not confirm_button.visible and yes_button.visible and no_button.visible,
		"confirmação mostra 'Sim, iniciar' e 'Voltar'")
	var message_label := _selection.get_node("Frame/MessageLabel") as Label
	_check(message_label.text.contains("Confirmar") and message_label.text.contains("Varkhan"),
		"mensagem pergunta se confirma o monstro selecionado")
	_check(not GameState.is_selection_confirmed(), "pergunta ainda não confirma a escolha")

	no_button.pressed.emit()
	_check(not _selection.is_confirmation_pending() and confirm_button.visible
		and not yes_button.visible, "'Voltar' cancela a confirmação")
	_check(_selection.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID,
		"destaque mantido após voltar")

	confirm_button.pressed.emit()
	_check(_selection.select_option(MonsterCatalog.KAEDRON_ID) and not _selection.is_confirmation_pending(),
		"escolher outro cartão cancela a pergunta pendente")
	_check(_selection.get_selected_monster_id() == MonsterCatalog.KAEDRON_ID,
		"novo cartão fica selecionado")

	# Confirma de verdade: Varkhan (varkhan) via 'Escolher' -> 'Sim, iniciar'.
	_selection.select_option(MonsterCatalog.VARKHAN_ID)
	confirm_button.pressed.emit()
	yes_button.pressed.emit()
	_check(GameState.is_selection_confirmed(), "confirmar registra a escolha em GameState")
	_check(GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID
		and GameState.get_selected_monster() == MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID),
		"GameState guarda Varkhan (varkhan)")
	_check(_emitted_ids.size() == 1 and _emitted_ids[0] == MonsterCatalog.VARKHAN_ID,
		"sinal monster_selected emitido uma vez com o id escolhido")
	_check(not _selection.is_open() and not _ui.is_monster_selection_open(),
		"seleção fecha ao confirmar")
	_check(_player.is_control_enabled(), "jogador liberado ao confirmar")
	_check(_main.get_selected_monster() == MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID),
		"main expoe o monstro escolhido")
	_check(not _selection.request_confirmation() and not _selection.confirm_selection(),
		"seleção fechada não aceita nova confirmação")


func _check_after_confirmation() -> void:
	# UI da Etapa 3 continua funcionando: I abre, Esc fecha o inventario.
	_send_action(&"toggle_inventory", true)
	await _wait_frames(2)
	_send_action(&"toggle_inventory", false)
	await _wait_frames(1)
	_check(_ui.is_inventory_open(), "inventário abre normalmente após a seleção")
	_send_action(&"ui_cancel", true)
	await _wait_frames(2)
	_send_action(&"ui_cancel", false)
	await _wait_frames(1)
	_check(not _ui.is_inventory_open(), "Esc fecha o inventário (UI da Etapa 3 intacta)")

	# Movimento real do jogador.
	var before := _player.global_position
	Input.action_press("move_right")
	await _wait_physics(10)
	Input.action_release("move_right")
	var moved := _player.global_position - before
	_check(moved.x > 1.0, "jogador volta a se mover após confirmar")
	await _wait_physics(8)


func _check_regions_and_encounters() -> void:
	var farm_data: RegionData = _regions.get_region_data(RegionCatalog.FARM_ID)
	var forest_data: RegionData = _regions.get_region_data(RegionCatalog.FOREST_ID)
	_check(farm_data != null and forest_data != null, "fazenda e floresta no catálogo de regiões")
	_check(_regions.change_region(RegionCatalog.FOREST_ID), "transição fazenda -> floresta")
	await _wait_physics(4)
	_check(_regions.get_current_region_id() == RegionCatalog.FOREST_ID,
		"floresta ativa após a transição")
	_check(not _selection.is_open() and not _ui.is_monster_selection_open(),
		"trocar de região não reabre a seleção inicial")
	_check(GameState.is_selection_confirmed()
		and GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID,
		"escolha permanece em GameState após trocar de região")
	_check(_player.is_control_enabled(), "jogador continua livre na floresta")

	var farm := _regions.get_instance(RegionCatalog.FARM_ID)
	var forest := _regions.get_instance(RegionCatalog.FOREST_ID)
	_check(farm != null and forest != null, "instancias das duas regiões disponíveis")
	if farm_data != null and forest_data != null:
		var farm_enc: EncounterConfig = farm_data.encounters
		var forest_enc: EncounterConfig = forest_data.encounters
		_check(farm_enc != null and farm_enc.is_empty() and farm_enc.entry_count() == 0
			and farm_enc.get_entries(false).is_empty() and farm_enc.get_entries(true).is_empty(),
			"fazenda sem monstros configurados (dia e noite vazios)")
		_check(forest_enc != null and forest_enc.region_id == RegionCatalog.FOREST_ID,
			"configuração de encontros da floresta vinculada a região")
		if forest_enc != null:
			# 2026-12-22: so' Lumons de Grama e Normais na floresta.
			var expected_day: Array[StringName] = [MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID,
				MonsterCatalog.RAVOK_ID, MonsterCatalog.SYLVANIN_ID]
			var expected_night: Array[StringName] = [MonsterCatalog.MORVANE_ID, MonsterCatalog.RAVOK_ID, &"ravok_dark", &"elarion_dark"]
			var day_ids: Array[StringName] = forest_enc.get_monster_ids(false)
			var night_ids: Array[StringName] = forest_enc.get_monster_ids(true)
			_check(day_ids == expected_day, "floresta de dia: Verdaryn, Elarion, Ravok e Sylvanin")
			_check(night_ids == expected_night, "floresta de noite: Morvane, Ravok e as versões Dark de Ravok e Elarion")
			_check(forest_enc.has_monster(MonsterCatalog.VERDARYN_ID, false)
				and forest_enc.has_monster(MonsterCatalog.RAVOK_ID, false)
				and not forest_enc.has_monster(MonsterCatalog.MORVANE_ID, false),
				"has_monster() respeita o período (dia)")
			var valid := true
			for is_night: bool in [false, true]:
				for entry: Dictionary in forest_enc.get_entries(is_night):
					var mid: StringName = entry.get("monster_id", &"")
					if not MonsterCatalog.has_monster(mid) or int(entry.get("weight", 0)) <= 0:
						valid = false
			_check(valid, "ids das entradas existem no catálogo e pesos são positivos")
			_check(forest_enc.total_weight(false) == 100 and forest_enc.total_weight(true) == 100,
				"pesos de dia e de noite somam 100 na floresta")
	_check(_count_encounter_nodes(farm) == 0 and _count_encounter_nodes(forest) == 0,
		"nenhum encontro/combate instanciado nas regiões")
	_check(_count_monster_world_sprites(farm) + _count_monster_world_sprites(forest) == 0,
		"nenhum sprite de monstro no mundo (sem spawns nesta etapa)")

	_check(_regions.change_region(RegionCatalog.FARM_ID), "transição floresta -> fazenda")
	await _wait_physics(4)
	_check(_regions.get_current_region_id() == RegionCatalog.FARM_ID and not _selection.is_open(),
		"retorno a fazenda mantem a seleção fechada")
	_check(GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID,
		"escolha permanece em GameState no retorno a fazenda")


func _check_reload_keeps_selection() -> void:
	_main.queue_free()
	await _wait_frames(3)
	_check(GameState.is_selection_confirmed()
		and GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID,
		"GameState mantem a escolha entre cargas da cena")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	if main_scene == null:
		return
	_main = main_scene.instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	var regions := _main.get_node_or_null("Regions") as RegionManager
	var ui = _main.get_node_or_null("GameUI")
	_check(ui != null and not ui.is_monster_selection_open(),
		"com escolha confirmada, a seleção não reabre ao carregar a cena")
	var player: Player = null
	if regions != null:
		player = regions.get_player() as Player
	_check(player != null and player.is_control_enabled(),
		"jogador já começa liberado quando a escolha está confirmada")
	_check(_main.get_selected_monster() == MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID),
		"main devolve o monstro escolhido em GameState")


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
