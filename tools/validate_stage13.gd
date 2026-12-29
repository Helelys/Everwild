extends SceneTree
## Validacao da Etapa 13: a cidade a leste da fazenda.
## Confere: catalogo (cidade + 7 interiores); porteiras da fazenda (leste =
## cidade, sul = floresta) e da cidade; portas dos predios e volta para a rua;
## a vida do monstro entre batalhas (comeca com a vida guardada, termina
## gravando, desmaiado nao luta); pocoes na batalha ("Itens", gasta a vez) e
## fora dela (nao gasta com vida cheia); a venda (moedas, falta de moedas,
## mochila cheia); o hospital (cura gratis); e a conversa com os moradores
## (abrir, avancar, fechar, servico em seguida).
## Uso: godot --headless --path . --script res://tools/validate_stage13.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const INTERIORS: Array[StringName] = [&"shop", &"smithy", &"hospital", &"furniture_shop", &"house_a", &"house_b", &"house_c", &"atelier"]
const BUILDINGS := {&"shop": "Shop", &"smithy": "Smithy", &"hospital": "Hospital", &"furniture_shop": "FurnitureShop", &"house_a": "HouseA", &"house_b": "HouseB",
	&"house_c": "HouseC", &"atelier": "Atelier"}

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _inventory: Inventory
var _economy: Economy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa 13 (cidade) ===")
	_check_catalog()
	_check_items()
	await _check_game()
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
	print("--- Catálogo ---")
	var ids := {}
	for data in RegionCatalog.build_all():
		ids[data.id] = data
	_check(ids.has(RegionCatalog.TOWN_ID) and ResourceLoader.exists(ids[RegionCatalog.TOWN_ID].scene_path),
		"cidade no catálogo, com cena")
	for id in INTERIORS:
		_check(ids.has(id) and ResourceLoader.exists(ids[id].scene_path), "interior %s no catálogo, com cena" % id)


func _check_items() -> void:
	print("--- Itens ---")
	_check(ItemData.icon(ItemData.POTION) != null and ItemData.is_usable(ItemData.POTION),
		"poção no catálogo, com ícone, usável")
	_check(ItemData.buy_price(ItemData.POTION) == 30 and ItemData.heal_amount(ItemData.POTION) == 20,
		"poção custa 30 e cura 20")
	_check(ItemData.buy_price(ItemData.CARROT_SEEDS) == 10, "sementes de cenoura custam 10")


func _check_game() -> void:
	print("--- Na partida ---")
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_inventory = _main.get_node("Inventory") as Inventory
	_economy = _main.get_node("Economy") as Economy
	_player = _regions.get_player() as Player
	_ui.open_monster_selection()
	var selection = _ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _wait_physics(6)
	await _check_gates()
	await _check_buildings()
	await _check_hp_and_potions()
	await _check_shop()
	await _check_dialog()


func _check_gates() -> void:
	print("--- Porteiras ---")
	var farm := _regions.get_instance(RegionCatalog.FARM_ID)
	var east := farm.get_node_or_null("Entities/ExitToTown")
	var south := farm.get_node_or_null("Entities/ExitToForest")
	_check(east != null and east.target_region == RegionCatalog.TOWN_ID and east.target_spawn == &"from_farm",
		"porteira leste da fazenda leva a cidade")
	_check(south != null and south.target_region == RegionCatalog.FOREST_ID and south.target_spawn == &"from_farm",
		"porteira sul da fazenda leva a floresta")
	_check(south != null and south.global_position.y > 600.0, "a porteira da floresta fica embaixo do mapa")
	_check(farm.has_spawn(&"from_town") and farm.has_spawn(&"from_forest"), "spawns from_town e from_forest na fazenda")
	_check(_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm"), "fazenda -> cidade")
	await _wait_physics(3)
	var town := _regions.get_current_instance()
	_check(_regions.get_current_region_id() == RegionCatalog.TOWN_ID, "jogador está na cidade")
	var back := town.get_node_or_null("Entities/ExitToFarm")
	_check(back != null and back.target_region == RegionCatalog.FARM_ID and back.target_spawn == &"from_town",
		"porteira da cidade volta para a fazenda (from_town)")
	var cliffs := town.get_node_or_null("Cliffs") as TileMapLayer
	_check(cliffs != null and cliffs.get_cell_source_id(Vector2i(0, 10)) != -1
		and cliffs.get_cell_source_id(Vector2i(1, 21)) == -1, "cidade cercada por rocha, com passagem a oeste")
	var npcs := 0
	for node in get_nodes_in_group(Npc.GROUP):
		if town.is_ancestor_of(node):
			npcs += 1
	_check(npcs >= 2, "moradores andando na rua (%d)" % npcs)


func _check_buildings() -> void:
	print("--- Prédios ---")
	var town := _regions.get_instance(RegionCatalog.TOWN_ID)
	for id: StringName in INTERIORS:
		var building := town.get_node_or_null("Entities/%s" % BUILDINGS[id])
		var door := building.get_node_or_null("Door") if building != null else null
		_check(door != null and door.target_region == id and door.target_spawn == &"from_town",
			"porta de %s leva ao interior" % BUILDINGS[id])
		_check(town.has_spawn(StringName("from_%s" % id)), "saída de %s na rua" % BUILDINGS[id])
		_regions.change_region(id, &"from_town")
		await _wait_physics(3)
		var inside := _regions.get_current_instance()
		var exit := inside.get_node_or_null("Entities/ExitToTown")
		var resident := 0
		for node in get_nodes_in_group(Npc.GROUP):
			if inside.is_ancestor_of(node):
				resident += 1
		_check(_regions.get_current_region_id() == id and exit != null
			and exit.target_spawn == StringName("from_%s" % id), "interior %s com a porta de volta" % id)
		var expected := NpcSchedule.HOMES.values().count(id)
		_check(resident == expected, "%d morador(es) dentro de %s" % [resident, id])
		_regions.change_region(RegionCatalog.TOWN_ID, StringName("from_%s" % id))
		await _wait_physics(2)
	var shop := _regions.get_instance(&"shop")
	var lauro := shop.find_child("Npc_Lauro", true, false) as Npc
	_check(lauro != null and lauro.service == Npc.SERVICE_SHOP and lauro.stock.has(ItemData.CARROT_SEEDS),
		"o vendedor vende sementes de cenoura")
	var clara := _regions.get_instance(&"hospital").find_child("Npc_Clara", true, false) as Npc
	_check(clara != null and clara.service == Npc.SERVICE_HOSPITAL and clara.stock.has(ItemData.POTION),
		"a enfermeira cura e vende poções")


func _check_hp_and_potions() -> void:
	print("--- Vida e poções ---")
	_check(GameState.get_monster_hp() == GameState.get_monster_max_hp() and GameState.get_monster_max_hp() > 0,
		"o monstro começa com a vida cheia")
	# Fora da batalha: com vida cheia a pocao nao e' gasta.
	_inventory.add_item(ItemData.POTION, 2)
	var full := PartnerCare.use_potion(_inventory)
	_check(not full["performed"] and _inventory.get_count(ItemData.POTION) == 2, "vida cheia: poção não é gasta")
	GameState.set_monster_hp(5)
	var used := PartnerCare.use_potion(_inventory)
	_check(used["performed"] and GameState.get_monster_hp() == mini(25, GameState.get_monster_max_hp())
		and _inventory.get_count(ItemData.POTION) == 1, "poção fora da batalha cura 20 e é gasta")

	# Batalha comeca com a vida guardada.
	GameState.set_monster_hp(6)
	var battle := (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	battle.set("inventory", _inventory)
	root.add_child(battle)
	battle.set_action_delay(0.0)
	await _wait_physics(2)
	var other := MonsterCatalog.get_monster(MonsterCatalog.KAEDRON_ID)
	battle.call("start_battle", MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID), other, 6)
	battle.set("_uses_game_state", true)
	var manager: BattleManager = battle.get_manager()
	_check(manager.get_player().hp == 6, "a batalha começa com a vida guardada (6)")
	var item_button := battle.find_child("ItemButton", true, false) as Button
	_check(item_button != null and item_button.visible and not item_button.disabled
		and item_button.text.contains("1"), "botão Itens com a contagem de poções")
	var turn_before := manager.get_turn_count()
	var ok: bool = await battle.use_potion()
	await _wait_physics(3)
	_check(ok and _inventory.get_count(ItemData.POTION) == 0, "Itens: a poção é gasta na batalha")
	_check(manager.get_turn_count() > turn_before, "usar poção gasta a vez")
	_check(manager.get_player().hp > 6 or manager.is_finished(), "a poção curou na batalha")
	# Fim de batalha grava a vida no GameState.
	manager.get_opponent().hp = 1
	if manager.is_player_turn():
		manager.player_attack()
	await _wait_physics(3)
	_check(manager.is_finished() and GameState.get_monster_hp() == manager.get_player().hp,
		"o fim da batalha grava a vida que sobrou (%d)" % GameState.get_monster_hp())
	battle.queue_free()
	await _wait_physics(2)

	# Desmaiado nao luta.
	GameState.set_monster_hp(0)
	_check(GameState.is_monster_fainted(), "vida 0 = desmaiado")
	_check(not bool(_main.call("_can_start_wild_battle", MonsterCatalog.VERDARYN_ID)),
		"desmaiado não entra em batalha selvagem")
	var blocked := (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(blocked)
	await _wait_physics(2)
	_check(not bool(blocked.call("start_from_game_state")), "a tela de batalha recusa monstro desmaiado")
	blocked.queue_free()

	# Hospital cura.
	var healed := PartnerCare.heal_at_hospital()
	_check(healed["performed"] and GameState.is_monster_hp_full(), "hospital cura por completo")
	_check(not PartnerCare.heal_at_hospital()["performed"], "hospital: vida cheia, nada a curar")
	# Parceiro inteiro e os outros feridos: o botao continua aceso e cura todos.
	var before: Dictionary = GameState.to_save()
	for i in GameState.TEAM_SIZE:
		GameState.add_lumon(LumonInstance.create(MonsterCatalog.VERDARYN_ID, 5))
	var others := GameState.get_team().slice(1) + GameState.get_reserve()
	for member: LumonInstance in others:
		member.set_hp(0)
	var stock: Array[StringName] = [ItemData.POTION]
	_ui.open_shop_panel("Hospital", stock, true)
	var panel = _ui.get_shop_panel()
	await _wait_physics(2)
	var button := panel.find_child("HealButton", true, false) as Button
	_check(GameState.is_monster_hp_full() and not GameState.get_reserve().is_empty() and not button.disabled,
		"parceiro inteiro, outros feridos: dá para curar")
	if OS.get_cmdline_user_args().has("foto"):
		for i in 20:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://production/qa/evidence/hospital_curar_todos.png")
	button.pressed.emit()
	_check(others.all(func(m: LumonInstance) -> bool: return m.is_hp_full()) and button.disabled, "cura a equipe toda e os guardados no computador")
	panel.close()
	GameState.load_save(before)


func _check_shop() -> void:
	print("--- Venda ---")
	var panel = _ui.get_shop_panel()
	var stock: Array[StringName] = [ItemData.CARROT_SEEDS]
	_ui.open_shop_panel("Venda do Lauro", stock)
	await _wait_physics(2)
	_check(panel.is_open() and not panel.is_hospital(), "painel da venda abre")
	_economy.remove_coins(_economy.get_coins())  # independe do saldo inicial
	_economy.add_coins(100)
	var seeds_before := _inventory.get_count(ItemData.CARROT_SEEDS)
	var bought: Dictionary = panel.buy(ItemData.CARROT_SEEDS, 5)
	_check(bought["performed"] and _economy.get_coins() == 50
		and _inventory.get_count(ItemData.CARROT_SEEDS) == seeds_before + 5, "comprar 5 sementes custa 50 moedas")
	_economy.remove_coins(_economy.get_coins() - 5)
	var poor: Dictionary = panel.buy(ItemData.CARROT_SEEDS, 1)
	_check(not poor["performed"] and _economy.get_coins() == 5, "sem moedas suficientes, nada é comprado")
	var not_sold: Dictionary = panel.buy(ItemData.POTION, 1)
	_check(not not_sold["performed"], "a venda não vende poção")
	# Mochila cheia: so' o que cabe.
	_economy.add_coins(5000)
	for i in 30:
		_inventory.add_item(ItemData.CARROT, 99)
	var full: Dictionary = panel.buy(ItemData.FARM_TOTEM, 1)
	_check(not full["performed"], "item fora do estoque recusado")
	var space := _inventory.space_for(ItemData.CARROT_SEEDS)
	var coins_before := _economy.get_coins()
	var crowded: Dictionary = panel.buy(ItemData.CARROT_SEEDS, space + 5)
	_check(_economy.get_coins() == coins_before - space * 10, "mochila cheia: só paga o que cabe (%d)" % space)
	_check(space > 0 or not crowded["performed"], "mochila cheia sem espaco: nada comprado")
	_inventory.remove_item(ItemData.CARROT, _inventory.get_count(ItemData.CARROT))
	panel.close()
	await _wait_physics(2)
	_check(not panel.is_open(), "painel da venda fecha")
	_ui.open_shop_panel("Hospital da Vila", [ItemData.POTION] as Array[StringName], true)
	await _wait_physics(2)
	_check(panel.is_hospital() and panel.find_child("HealButton", true, false) != null, "painel do hospital tem 'Curar'")
	var potions_before := _inventory.get_count(ItemData.POTION)
	panel.buy(ItemData.POTION, 1)
	_check(_inventory.get_count(ItemData.POTION) == potions_before + 1, "hospital vende poção")
	panel.close()
	await _wait_physics(2)


func _check_dialog() -> void:
	print("--- Conversa ---")
	_regions.change_region(&"shop", &"from_town")
	await _wait_physics(4)
	var lauro := _regions.get_current_instance().find_child("Npc_Lauro", true, false) as Npc
	_player.global_position = lauro.global_position + Vector2(0, 40)
	_player.velocity = Vector2.ZERO
	var animator := _player.get_node_or_null("Sprite")
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", Vector2.UP)
	await _wait_physics(4)
	_check(lauro.can_talk(), "de frente para o balcão, da para falar com o vendedor")
	var far := _player.global_position
	_player.global_position = lauro.global_position + Vector2(0, 120)
	await _wait_physics(3)
	_check(not lauro.can_talk(), "longe do vendedor, não da para falar")
	_player.global_position = far
	await _wait_physics(3)
	lauro.talk()
	await _wait_physics(2)
	var box = _ui.get_dialog_box()
	_check(box.is_open() and box.get_speaker() == "Seu Lauro" and box.get_line_index() == 0,
		"conversa abre com o nome e a primeira fala")
	_check(not bool(_player.call("is_control_enabled")) if _player.has_method("is_control_enabled") else true,
		"o jogador para durante a conversa")
	box.advance()
	_check(box.is_line_complete(), "E com a fala pela metade mostra a fala inteira")
	box.advance()
	_check(box.get_line_index() == 1, "E avança para a próxima fala")
	# Cada fala pede dois avancos: completar o texto e passar adiante.
	for i in (lauro.lines.size() - 1) * 2:
		box.advance()
	await _wait_physics(2)
	_check(not box.is_open(), "a conversa fecha no fim")
	var panel = _ui.get_shop_panel()
	_check(panel.is_open() and panel.get_stock().has(ItemData.CARROT_SEEDS), "depois da conversa abre a venda")
	panel.close()
	await _wait_physics(2)
	_check(not lauro.is_talking() and _main.call("get_talking_npc") == null, "fechar a venda encerra a conversa")
	_check(not _ui.is_panel_open(), "nenhum painel aberto depois")
