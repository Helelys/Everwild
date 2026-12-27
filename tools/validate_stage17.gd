extends SceneTree
## Etapa 17 (2026-12-20): conquistas. Catalogo, registro (Achievements), cada
## evento do jogo que desbloqueia uma conquista, o aviso dourado da HUD e a
## aba "Conquistas" da mochila.
##   godot --headless --path . --script res://tools/validate_stage17.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const TILE := 16
const STAND_CELL := Vector2i(33, 23)
const REWARD_SEED := 20261220

var _failures := 0
var _main: Node
var _regions: RegionManager
var _ui
var _hud
var _inventory: Inventory
var _economy: Economy
var _player: Player
var _heard: Array[StringName] = []


func _initialize() -> void:
	# Estes testes sao do jogo normal: parceiro comeca no nivel 1 (a opcao
	# temporaria de comecar no maximo, de 2026-12-21, fica desligada).
	LumonProgression.config().starter_max_level = false
	LumonProgression.config().starter_level = 1
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 17 (conquistas) ===")
	_check_catalog()
	_check_registry()
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	Achievements.add_listener(_on_heard)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_hud = _ui.get_hud()
	_inventory = _main.get_node("Inventory") as Inventory
	_economy = _main.get_node("Economy") as Economy
	_player = _regions.get_player() as Player
	_check(Achievements.unlocked_count() == 0, "partida nova sem conquistas")
	await _check_first_lumon()
	await _check_farm_events()
	await _check_town_events()
	await _check_battle_events()
	await _check_sleep()
	await _check_panel()
	_finish()


func _on_heard(id: StringName) -> void:
	_heard.append(id)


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
	Achievements.remove_listener(_on_heard)
	Achievements.reset()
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
	print("--- Catálogo ---")
	_check(Achievements.total() >= 10, "pelo menos 10 conquistas (%d)" % Achievements.total())
	var seen := {}
	var complete := true
	for id: StringName in Achievements.ORDER:
		if seen.has(id) or Achievements.title(id).is_empty() or Achievements.description(id).is_empty():
			complete = false
		seen[id] = true
	_check(complete and seen.size() == Achievements.CATALOG.size(),
		"cada conquista tem id único, título e descrição, e todas estão na lista")
	_check(ResourceLoader.exists("res://art/ui/fine/trophy.png"), "ícone de troféu")


func _check_registry() -> void:
	print("--- Registro ---")
	Achievements.reset()
	var calls: Array[StringName] = []
	var listener := func(id: StringName) -> void: calls.append(id)
	Achievements.add_listener(listener)
	_check(Achievements.unlock(&"first_sale") and Achievements.is_unlocked(&"first_sale"), "desbloqueia na primeira vez")
	_check(not Achievements.unlock(&"first_sale"), "a mesma conquista não desbloqueia duas vezes")
	_check(not Achievements.unlock(&"nao_existe"), "id desconhecido é recusado")
	_check(calls.size() == 1 and calls[0] == &"first_sale", "o ouvinte é avisado uma vez")
	Achievements.remove_listener(listener)
	Achievements.reset()
	_check(Achievements.unlocked_count() == 0, "reset zera o registro")


func _check_first_lumon() -> void:
	print("--- Primeiro Lumon ---")
	_ui.open_monster_selection()
	var selection = _ui.get_monster_selection()
	selection.select_option(MonsterCatalog.SYLVARN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _wait_physics(4)
	_check(Achievements.is_unlocked(&"first_lumon"), "receber o inicial: Parceiro de Jornada")
	_check(String(_hud.call("get_achievement_text")) == Achievements.title(&"first_lumon"),
		"aviso dourado na HUD com o nome da conquista")
	_check(bool(_hud.get_node("AchievementPlate").visible), "placa de conquista visível")


func _stand(cell: Vector2i, facing: Vector2) -> void:
	_player.global_position = Vector2(cell * TILE) + Vector2(8, 8)
	_player.velocity = Vector2.ZERO
	var animator := _player.get_node_or_null("Sprite")
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", facing)
	await _wait_physics(3)


func _check_farm_events() -> void:
	print("--- Fazenda ---")
	_inventory.add_item(ItemData.FARM_TOTEM, 1)
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(3)
	await _stand(STAND_CELL, Vector2.DOWN)
	var placed: Dictionary = _main.call("place_totem")
	_check(placed["performed"] and Achievements.is_unlocked(&"first_totem"), "fincar o totem: Raízes Firmes")
	var totem := placed.get("totem") as FarmTotem
	GameState.get_soul_inventory().add_soul(MonsterCatalog.VERDARYN_ID)
	if totem != null:
		_ui.open_totem_panel(totem)
		await _wait_physics(1)
		_ui.get_totem_panel().insert_soul(MonsterCatalog.VERDARYN_ID)
		_ui.close_totem_panel()
	_check(Achievements.is_unlocked(&"totem_keeper"), "rubi no totem: Guardião da Roca")
	_main.call("_on_harvested", ItemData.CARROT, 2)
	_check(Achievements.is_unlocked(&"first_harvest"), "colher: Primeira Colheita")
	var sold: Dictionary = _economy.ship(ItemData.CARROT, 1)
	_economy.settle()
	_check(bool(sold.get("performed", false)) and Achievements.is_unlocked(&"first_sale"), "vender: Primeira Venda")


func _check_town_events() -> void:
	print("--- Cidade ---")
	_economy.add_coins(200)
	_ui.open_shop_panel("Venda do Lauro", [ItemData.CARROT_SEEDS] as Array[StringName], false)
	await _wait_physics(1)
	var shop = _ui.get_shop_panel()
	var bought: Dictionary = shop.buy(ItemData.CARROT_SEEDS, 1)
	_check(bool(bought.get("performed", false)) and Achievements.is_unlocked(&"first_purchase"),
		"comprar na venda: Freguês da Vila")
	shop.close()
	GameState.set_monster_hp(3)
	_inventory.add_item(ItemData.POTION, 1)
	var used: Dictionary = PartnerCare.use_potion(_inventory)
	_check(bool(used.get("performed", false)) and Achievements.is_unlocked(&"first_potion"),
		"usar poção: Primeiros Socorros")
	GameState.set_monster_hp(3)
	_ui.open_shop_panel("Hospital da Vila", [ItemData.POTION] as Array[StringName], true)
	await _wait_physics(1)
	var healed: Dictionary = _ui.get_shop_panel().heal()
	_check(bool(healed.get("performed", false)) and Achievements.is_unlocked(&"hospital_heal"),
		"curar no hospital: Em Boas Mãos")
	_ui.get_shop_panel().close()
	await _wait_physics(1)


## Abre uma batalha selvagem e a encerra com `outcome`.
func _battle(outcome: int) -> void:
	GameState.heal_monster_full()
	_main.call("_on_wild_encounter_requested", MonsterCatalog.MORVANE_ID)
	await _wait_physics(2)
	var battle: Control = _main.call("get_active_battle")
	if battle == null:
		_check(false, "batalha aberta")
		return
	battle.emit_signal(&"return_requested", outcome)
	await _wait_physics(2)


func _check_battle_events() -> void:
	print("--- Batalhas ---")
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait_physics(3)
	_ui.close_panels()
	var clock: DayClock = _main.call("get_day_clock")
	clock.minute = 12 * 60
	await _battle(BattleManager.Outcome.FLED)
	_check(Achievements.is_unlocked(&"first_flee"), "fugir: Fuga Estratégica")
	await _battle(BattleManager.Outcome.PLAYER_VICTORY)
	_check(Achievements.is_unlocked(&"first_victory"), "vencer: Primeira Vitória")
	_check(not Achievements.is_unlocked(&"night_victory"), "vitória de dia não conta como noturna")
	clock.minute = 21 * 60
	await _battle(BattleManager.Outcome.PLAYER_VICTORY)
	_check(Achievements.is_unlocked(&"night_victory"), "vencer depois das 20:00: Cria da Noite")
	clock.minute = 12 * 60
	(_main.call("get_reward_manager") as SoulRewardManager).set_seed(REWARD_SEED)
	var tries := 0
	while not Achievements.is_unlocked(&"first_soul") and tries < 40:
		await _battle(BattleManager.Outcome.PLAYER_VICTORY)
		tries += 1
	_check(Achievements.is_unlocked(&"first_soul"), "ganhar um rubi: Caçador de Rubis (%d vitórias)" % tries)
	var souls := GameState.get_soul_inventory()
	for id: StringName in [MonsterCatalog.RAVOK_ID, MonsterCatalog.ZARVETH_ID, MonsterCatalog.THALASSOR_ID,
			MonsterCatalog.CALDRAK_ID, MonsterCatalog.ELARION_ID]:
		if not souls.is_full():
			souls.add_soul(id)
	await _battle(BattleManager.Outcome.PLAYER_VICTORY)
	_check(Achievements.is_unlocked(&"full_chest"), "baú com 5 rubis: Baú Cheio")
	GameState.add_monster_xp(100000)
	_check(GameState.get_monster_level() >= 5 and Achievements.is_unlocked(&"level_5"),
		"Lumon no nível 5: Crescendo Juntos")


func _check_sleep() -> void:
	print("--- Dormir ---")
	_check(not Achievements.is_unlocked(&"first_sleep"), "ainda não dormiu")
	await _main.call("sleep")
	await _wait_physics(4)
	_check(Achievements.is_unlocked(&"first_sleep"), "dormir na cama: Bons Sonhos")
	# As duas da missao principal sao cobertas pela etapa 49.
	Achievements.unlock(&"first_guardian")
	Achievements.unlock(&"valley_heart")
	Achievements.unlock(&"fifth_guardian")
	_check(Achievements.unlocked_count() == Achievements.total(),
		"todas as %d conquistas podem ser desbloqueadas (%d)" % [Achievements.total(), Achievements.unlocked_count()])
	_check(_heard.size() == Achievements.total(), "cada conquista avisou uma única vez (%d avisos)" % _heard.size())


func _check_panel() -> void:
	print("--- Aba de conquistas ---")
	_ui.toggle_inventory()
	await _wait_physics(1)
	var bag = _ui.get_inventory_panel()
	var tab := bag.find_child("Tab_achievements", true, false) as Button
	_check(tab != null, "aba de troféu na mochila")
	if tab != null:
		tab.pressed.emit()
	await _wait_physics(1)
	var panel = _ui.get_achievements_panel()
	_check(_ui.is_achievements_panel_open() and not bag.is_open(), "a aba abre a tela de conquistas")
	_check(String(panel.get_count_text()) == "%d/%d" % [Achievements.total(), Achievements.total()],
		"contador %s" % panel.get_count_text())
	var rows: Array = panel.get_rows()
	_check(rows.size() == Achievements.total(), "uma linha por conquista")
	var all_unlocked := true
	for row in rows:
		all_unlocked = all_unlocked and bool(row.get_meta(&"unlocked"))
	_check(all_unlocked, "linhas marcadas como desbloqueadas")
	Achievements.reset()
	panel.refresh()
	var locked := 0
	for row in panel.get_rows():
		if not bool(row.get_meta(&"unlocked")):
			locked += 1
	_check(locked == Achievements.total() and String(panel.get_count_text()) == "0/%d" % Achievements.total(),
		"sem conquistas: todas apagadas e 0/%d" % Achievements.total())
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	Input.flush_buffered_events()
	await _wait_physics(2)
	_check(not _ui.is_achievements_panel_open(), "Esc fecha a tela de conquistas")
