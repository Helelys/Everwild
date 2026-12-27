extends SceneTree
## Validacao das versoes Dark (2026-12-27, DarkForms): dados derivados, golpes,
## arte, so' de noite em cada area, pedras da caverna, jogo salvo e Lumonario.
## Uso: godot --headless --path . --script res://tools/validate_stage73.gd

const E := MonsterData.Element
## area -> Lumons com versao Dark na tabela da noite.
const AREAS := {
	&"forest": [&"ravok", &"elarion"], &"beach": [&"tidepuff", &"marinix"], &"volcano": [&"caldrak", &"zarveth"]}

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_data()
	_check_art()
	_check_places()
	await _check_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Dados ---")
	_check(DarkForms.ids().size() == 8 and MonsterCatalog.monster_ids().slice(-8) == DarkForms.ids(), "8 versões Dark, no fim do catálogo")
	for id in DarkForms.ids():
		var base := MonsterCatalog.get_monster(DarkForms.base_of(id))
		var dark := MonsterCatalog.get_monster(id)
		var stats: Array = []
		for data: MonsterData in [base, dark]:
			stats.append([data.base_hp, data.base_attack, data.base_sp_attack, data.base_defense, data.base_sp_defense, data.base_speed, data.soul_chance])
		_check(dark.id == id and dark.get_elements() == ([base.element, E.DARK] as Array[E]) and stats[0] == stats[1]
			and dark.description != base.description and dark.display_name == base.display_name + " Dark",
			"%s: %s, mesmos atributos" % [dark.display_name, dark.get_element_name()])
		_check(base.id == DarkForms.base_of(id) and not base.is_dual_element(), "%s: o original não mudou" % base.display_name)
		var own := 0
		var moves: Array = []
		var strongest := 0
		var rising := true
		for entry: Array in MoveCatalog.learnset(dark):
			own += 1 if MoveCatalog.move_element(entry[1]) == E.DARK else 0
			if not moves.has(entry[1]) and MoveCatalog.has_move(entry[1]):
				moves.append(entry[1])
			var power := MoveCatalog.move_power(entry[1])
			rising = rising and (int(entry[0]) < 25 or power >= strongest)
			strongest = maxi(strongest, power)
		_check(own == 3 and moves.size() == 8 and rising, "%s: 8 golpes diferentes, 3 Dark, sempre mais fortes" % id)
		_check(CookingConfig.shared().favorite_of(id) == CookingConfig.shared().favorite_of(base.id), "%s: mesmo prato favorito" % id)
	_check(DarkForms.id_of(&"varkhan") == &"" and DarkForms.base_of(&"varkhan_dark") == &"varkhan_dark"
		and not MonsterCatalog.has_monster(&"varkhan_dark"), "quem não tem versão Dark não ganha uma")


func _check_art() -> void:
	print("--- Arte ---")
	for id in DarkForms.ids():
		var ok := LumonArt.is_fine(MonsterCatalog.get_monster(id).sprite)
		for side: String in ["", "back_"]:
			var frames := load("res://art/%s/%s_%sframes.tres" % [id, id, side]) as SpriteFrames
			for anim: StringName in [&"idle", &"attack", &"hit", &"defeat", &"entrance"]:
				ok = ok and frames != null and frames.has_animation(anim)
			ok = ok and FineSprite.is_fine(frames)
		var own := (load("res://art/%s/%s_portrait.png" % [id, id]) as Texture2D).get_image()
		var base := (load("res://art/%s/%s_portrait.png" % [DarkForms.base_of(id), DarkForms.base_of(id)]) as Texture2D).get_image()
		_check(ok and own.get_size() == base.get_size() and _violet(own) > _violet(base) + 0.02, "%s: pixel fino completo e mais roxo que o original" % id)


## Quanto vermelho e azul passam do verde, em media: o roxo das versoes Dark.
func _violet(image: Image) -> float:
	var total := 0.0
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.a > 0.5:
				total += (c.r + c.b) / 2.0 - c.g
				count += 1
	return total / maxi(1, count)


func _check_places() -> void:
	print("--- Lugares ---")
	for region: RegionData in RegionCatalog.build_all():
		if region == null or region.encounters == null:
			continue
		var wanted: Array = AREAS.get(region.id, []).map(func(base: StringName) -> StringName: return DarkForms.id_of(base))
		var day := 0
		var night: Array = []
		var share := 0
		for id in DarkForms.ids():
			day += 1 if region.encounters.has_monster(id, false) else 0
			if region.encounters.has_monster(id, true):
				night.append(id)
		for entry: Dictionary in region.encounters.get_entries(true):
			share += int(entry["weight"]) if DarkForms.is_dark(entry["monster_id"]) else 0
		night.sort()
		wanted.sort()
		_check(day == 0 and night == wanted, "%s: nenhuma de dia, %d de noite" % [region.display_name, night.size()])
		if not wanted.is_empty():
			_check(region.encounters.total_weight(true) == 100 and share >= 20 and share <= 30, "%s: %d%% dos encontros da noite são Dark" % [region.display_name, share])


func _check_game() -> void:
	print("--- No jogo ---")
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame
	var clock: Object = main.get("_clock")
	(main.get("_wild_rng") as RandomNumberGenerator).seed = 7
	for hour: int in [12, 22]:
		clock.call("set_time", 1, hour * 60)
		var dark := 0
		for i in 400:
			dark += 1 if main.call("_sleeper_form", &"rokthar") == &"rokthar_dark" else 0
		if hour == 12:
			_check(not clock.call("is_night") and dark == 0, "de dia as pedras acordam sempre normais")
		else:
			_check(clock.call("is_night") and dark > 80 and dark < 160, "de noite cerca de 30%% acordam Dark (%d de 400)" % dark)
			_check(main.call("_sleeper_form", &"draknid") == &"draknid", "Draknid não tem versão Dark")
	# Rubi, equipe e jogo salvo tratam a versao como uma especie qualquer.
	var member := LumonInstance.create(&"veydrak_dark", 18)
	var copy := LumonInstance.from_save(member.to_save())
	_check(copy != null and copy.species_id == &"veydrak_dark" and copy.get_display_name() == "Veydrak Dark" and copy.level == 18,
		"volta do jogo salvo como Veydrak Dark")
	GameState.mark_awakened(&"ravok_dark")
	var panel := (main.get("_ui") as Node).get_node(^"LumonarioPanel") as Control
	panel.call("open")
	panel.call("select", MonsterCatalog.monster_ids().find(&"ravok_dark"))
	await process_frame
	_check(String(panel.call("get_selected_name")).ends_with("Ravok Dark") and "Floresta (à noite)" in String(panel.call("get_habitat_text")),
		"Lumonário: %s, %s" % [panel.call("get_selected_name"), panel.call("get_habitat_text")])
	var grid := panel.get("_grid") as Control
	var last := grid.get_child(grid.get_child_count() - 1) as Control
	var corner := grid.position + last.position + last.size
	_check(grid.get_child_count() == 36 and corner.y <= 206.0 and grid.position.x + 7 * 29 <= 222.0, "os 36 espaços cabem na página (%s)" % corner)
	main.queue_free()
	await process_frame


func _check(ok: bool, label: String) -> void:
	print("  %s %s" % ["[OK]" if ok else "[FALHA]", label])
	if not ok:
		_failures += 1
