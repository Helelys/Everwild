extends SceneTree
## Etapa 77 (2026-12-27): atelie do Valentim (porta, sala, quem mora la'), roupas
## do protagonista (folhas, compra, troca, jogo salvo) e o provador.
##   godot --headless --path . --script res://tools/validate_stage77.gd

const NEW_BODIES: Array[StringName] = [&"jacket", &"dress", &"sweater", &"vest", &"coat", &"poncho"]
const COINS := 10000

var _failures := 0
var _main: Node
var _ui: Node
var _regions: RegionManager
var _clock: DayClock
var _box: Control


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_catalog()
	_check_wardrobe()
	GameState.reset_progress()
	PlayerProfile.reset()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_ui = _main.get("_ui")
	_regions = _main.get_node("Regions")
	_clock = _main.call("get_day_clock") as DayClock
	_box = _ui.call("get_dialog_box")
	await _check_place()
	await _check_panel()
	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)


func _check_catalog() -> void:
	print("--- Roupas ---")
	var config := OutfitConfig.shared()
	_check(config.outfits.map(func(entry: Dictionary) -> StringName: return entry["id"]) == Array(Wardrobe.ids()), "uma roupa por corpo, na mesma ordem")
	_check(config.outfits.all(func(entry: Dictionary) -> bool:
		return ["name", "text", "top", "bottom"].all(func(key: String) -> bool: return not String(entry[key]).is_empty())), "todas têm nome, texto e peças")
	for id in NEW_BODIES:
		var body := PlayerLook.BODY_IDS.find(id)
		var ready := body >= PlayerLook.STARTER_BODIES and range(PlayerLook.HAIR_IDS.size()).all(func(hair: int) -> bool:
			return ResourceLoader.exists(PlayerLook.sheet_path(hair, body, false)) and ResourceLoader.exists(PlayerLook.sheet_path(hair, body, true)))
		_check(ready and Wardrobe.price(id) > 0, "%s: folhas de todos os penteados e preço" % id)
	var look := PlayerLook.new()
	var seen := {}
	for i in 12:
		look.cycle(&"style_body", 1)
		seen[look.body] = true
	_check(seen.size() == PlayerLook.STARTER_BODIES and seen.keys().max() < PlayerLook.STARTER_BODIES, "criar personagem só oferece as duas primeiras")


func _check_wardrobe() -> void:
	print("--- Comprar e vestir ---")
	var economy := Economy.new()
	_check(Wardrobe.owns(&"overall") and Wardrobe.owns(&"skirt") and not Wardrobe.owns(&"coat"), "as do começo já são do jogador")
	economy.remove_coins(economy.get_coins())
	_check(not Wardrobe.buy(&"coat", economy)["performed"] and not Wardrobe.owns(&"coat"), "sem moedas não compra")
	economy.add_coins(COINS)
	_check(Wardrobe.buy(&"coat", economy)["performed"] and Wardrobe.owns(&"coat") and economy.get_coins() == COINS - Wardrobe.price(&"coat"), "comprar tira o preço")
	_check(not Wardrobe.buy(&"coat", economy)["performed"] and economy.get_coins() == COINS - Wardrobe.price(&"coat"), "não cobra duas vezes")
	_check(not Wardrobe.buy(&"nada", economy)["performed"], "roupa que não existe é recusada")
	var trial := PlayerLook.new()
	trial.body = PlayerLook.BODY_IDS.find(&"poncho")
	_check(not Wardrobe.wear(trial) and PlayerProfile.look.body == 0, "não veste o que não comprou")
	trial.body = PlayerLook.BODY_IDS.find(&"coat")
	trial.colors[&"shirt"] = 3
	trial.colors[&"hair"] = 2
	_check(Wardrobe.wear(trial) and PlayerProfile.look.body == trial.body and PlayerProfile.look.colors[&"shirt"] == 3
		and PlayerProfile.look.colors[&"hair"] == 0, "vestir troca roupa e cor, sem mexer no cabelo")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	_check(not Wardrobe.owns(&"coat"), "jogo novo começa sem as compradas")
	GameState.load_save(saved)
	_check(Wardrobe.owns(&"coat") and not Wardrobe.owns(&"vest"), "as compradas voltam do jogo salvo")
	saved.erase("roupas")
	GameState.load_save(saved)
	_check(not Wardrobe.owns(&"coat") and Wardrobe.owns(&"overall"), "um jogo salvo antigo abre sem roupas compradas")
	economy.free()


func _check_place() -> void:
	print("--- Ateliê ---")
	_regions.change_region(&"town", &"from_atelier")
	await _wait(4)
	var town := _regions.get_current_instance() as RegionBase
	_check(town.get_node_or_null("Entities/Atelier") != null and town.has_spawn(&"from_atelier"), "o ateliê está na cidade, com saída")
	var grid := WalkGrid.build(town)
	_check(not grid.path(town.get_spawn_position(&"from_farm"), town.get_spawn_position(&"from_atelier")).is_empty(), "dá para chegar andando até a porta")
	await _enter(700)
	var room := _regions.get_current_instance() as RegionBase
	var inside := WalkGrid.build(room)
	for id: String in ["Valentim", "Jheny"]:
		var npc := room.find_child("Npc_%s" % id, true, false) as Npc
		_check(npc != null and npc.is_present(), "%s está no ateliê às 11:40" % id)
	var valentim := _valentim()
	_check(valentim.service == Npc.SERVICE_TAILOR, "o Valentim atende")
	var cell := inside.path(room.get_spawn_position(&"from_town"), valentim.home_position + Vector2(0, 40))
	_check(not cell.is_empty() and cell[-1].distance_to(valentim.home_position) <= valentim.talk_range + 8.0, "dá para falar com ele pelo balcão")
	for minute: int in [540, 1200]:
		_check(not NpcSchedule.entry_at(&"jheny", minute).is_empty() and not NpcSchedule.entry_at(&"valentim", minute).is_empty(), "os dois têm rotina às %d" % (minute / 60))


func _check_panel() -> void:
	print("--- Provador ---")
	var economy := _main.get("_economy") as Economy
	economy.add_coins(COINS)
	var before := economy.get_coins()
	var valentim := _valentim()
	valentim.talk()
	for i in 40:
		if not _box.is_open():
			break
		_box.advance()
	await _wait(4)
	var panel := _ui.call("get_wardrobe_panel") as Control
	_check(panel.visible and _ui.call("is_panel_open"), "depois da conversa abre o provador")
	var dress := PlayerLook.BODY_IDS.find(&"dress")
	panel.try_on(dress)
	panel.pick_color(&"shirt", 4)
	_check(panel.get_trial().body == dress and PlayerProfile.look.body == 0 and economy.get_coins() == before, "provar não custa nem veste")
	panel.confirm()
	_check(Wardrobe.owns(&"dress") and economy.get_coins() == before - Wardrobe.price(&"dress"), "o botão compra")
	if PlayerProfile.look.body != dress:
		panel.confirm()
	_check(PlayerProfile.look.body == dress and PlayerProfile.look.colors[&"shirt"] == 4 and economy.get_coins() == before - Wardrobe.price(&"dress"), "e veste, com a cor escolhida")
	var texts: Array = panel.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	_check(texts.any(func(text: String) -> bool: return text.begins_with("Cor do vestido: ")), "a cor diz de que peça é")
	_ui.call("close_panels")
	await _wait(4)
	_check(not panel.visible and (get_first_node_in_group(&"player") as Player).is_control_enabled(), "fechar devolve o controle")


func _enter(minute: int) -> void:
	_clock.set_time(5, minute)
	_regions.change_region(&"atelier", &"from_town")
	await _wait(4)
	_clock.set_time(5, minute)
	_main.get("_town_life").call("snap")
	await _wait(3)


func _valentim() -> Npc:
	return _regions.get_current_instance().find_child("Npc_Valentim", true, false) as Npc


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check(ok: bool, text: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", text])
	if not ok:
		_failures += 1
