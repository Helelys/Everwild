extends SceneTree
## Validacao dos Lumons do cemiterio e dos tipos Fantasma e Dark (2026-12-27):
## tabela de vantagens inteira, dados, golpes, arte, as duas aparencias do
## Spectrion (batalha -> rubi -> equipe -> jogo salvo -> totem -> Lumonario).
## Uso: godot --headless --path . --script res://tools/validate_stage71.gd

const E := MonsterData.Element
## A tabela pedida pelo usuario: quem vence quem. Todo o resto e' neutro.
const WINS := [[E.FIRE, E.GRASS], [E.GRASS, E.WATER], [E.WATER, E.FIRE], [E.STONE, E.FIRE],
	[E.WATER, E.STONE], [E.GRASS, E.STONE], [E.GHOST, E.NORMAL], [E.NORMAL, E.DARK], [E.DARK, E.GHOST]]
const ELEMENT_OF := {&"spectrion": E.GHOST, &"umbrax": E.DARK, &"marionyx": E.GHOST, &"noctalis": E.GHOST,
	&"corvrax": E.DARK, &"varkoth": E.DARK, &"nyxune": E.DARK}

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_table()
	_check_data()
	_check_art()
	_check_variant_data()
	await _check_flow()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_table() -> void:
	print("--- Vantagens ---")
	var wrong: Array = []
	for attack: E in E.values():
		for target: E in E.values():
			var expected := 2.0 if [attack, target] in WINS else (0.5 if [target, attack] in WINS else 1.0)
			if not is_equal_approx(LumonProgression.effectiveness(attack, [target]), expected):
				wrong.append("%s contra %s" % [MonsterData.element_name(attack), MonsterData.element_name(target)])
	_check(wrong.is_empty(), "os 49 pares seguem a tabela pedida %s" % [wrong])
	_check(MonsterData.element_name(E.GHOST) == "Fantasma" and MonsterData.element_name(E.DARK) == "Dark"
		and E.STONE == 4 and E.GHOST == 5, "nomes dos tipos novos; os números dos antigos não mudaram")
	for colors: Dictionary in [load("res://scripts/combat/battle_scene.gd").ELEMENT_COLORS,
			load("res://scripts/ui/monster_selection.gd").ELEMENT_COLORS, FarmTotem.ELEMENT_COLORS]:
		_check(colors.size() == E.size(), "todo tipo tem cor na tela")
	_check(BattleSounds.CASTS.size() == E.size() and SfxPlayer.SOUNDS.has(&"cast_ghost") and SfxPlayer.SOUNDS.has(&"cast_dark")
		and ResourceLoader.exists("res://assets/audio/sfx/cast_ghost_2.wav") and ResourceLoader.exists("res://assets/audio/sfx/cast_dark_2.wav"),
		"todo tipo tem o seu som de golpe")


func _check_data() -> void:
	print("--- Dados ---")
	_check(MonsterCatalog.GRAVEYARD_IDS.size() == 7, "sete Lumons do cemitério")
	for id: StringName in ELEMENT_OF:
		var monster := MonsterCatalog.get_monster(id)
		_check(monster != null and monster.element == ELEMENT_OF[id] and not monster.is_dual_element(), "%s é só do tipo %s" % [id, MonsterData.element_name(ELEMENT_OF[id])])
		var own := 0
		var strongest := 0
		for entry: Array in MoveCatalog.LUMON_LEARNSETS.get(id, []):
			_check(MoveCatalog.has_move(entry[1]), "%s: golpe %s existe" % [id, entry[1]])
			if MoveCatalog.move_element(entry[1]) == monster.element:
				own += 1
				strongest = maxi(strongest, MoveCatalog.move_power(entry[1]))
		_check(own >= 5 and strongest == 200, "%s: %d golpes do próprio tipo, o último com poder 200" % [id, own])
		_check(LumonProgression.known_moves_at(monster, 50).size() == 8 and LumonProgression.known_moves_at(monster, 1).size() == 2, "%s: 2 golpes no nível 1 e 8 no 50" % id)
		_check(CookingConfig.shared().favorite_of(id) != &"", "%s tem prato favorito" % id)
		var lives: Array = []
		for region: RegionData in RegionCatalog.build_all():
			if region != null and region.encounters != null and (region.encounters.has_monster(id, false) or region.encounters.has_monster(id, true)):
				lives.append(region.id)
		_check(lives == [RegionCatalog.CEMETERY_ID], "%s só aparece no cemitério %s" % [id, lives])


func _check_art() -> void:
	print("--- Arte ---")
	for id: StringName in [&"spectrion", &"spectrion_b", &"umbrax", &"marionyx", &"noctalis",
			&"corvrax", &"varkoth", &"nyxune"]:
		var bad: Array = []
		for side: String in ["", "back_"]:
			var frames := load("res://art/%s/%s_%sframes.tres" % [id, id, side]) as SpriteFrames
			for anim: StringName in [&"idle", &"attack", &"hit", &"defeat", &"entrance"]:
				if frames == null or not frames.has_animation(anim):
					bad.append(side + String(anim))
			if not FineSprite.is_fine(frames):
				bad.append(side + "não é pixel fino")
			var image := (load("res://art/%s/%s_%ssheet.png" % [id, id, side]) as Texture2D).get_image()
			var colors := {}
			for y in image.get_height():
				for x in image.get_width():
					var c := image.get_pixel(x, y)
					if c.a > 0.0:
						colors[c.to_rgba32()] = true
						if c.a < 1.0:
							bad.append("alfa")
			if colors.size() > 128:
				bad.append("%d cores" % colors.size())
			# A pose parada cabe no quadro, sem encostar na borda.
			for f in 6:
				var used := image.get_region(Rect2i(f * 256, 0, 256, 256)).get_used_rect()
				if used.position.x < 2 or used.position.y < 2 or used.end.x > 254:
					bad.append("encosta na borda")
		_check(bad.is_empty() and id in LumonArt.FINE, "%s: 5 animações dos dois lados em pixel fino %s" % [id, bad.slice(0, 4)])


func _check_variant_data() -> void:
	print("--- Aparências ---")
	var spectrion := MonsterCatalog.get_monster(MonsterCatalog.SPECTRION_ID)
	_check(spectrion.variant_count() == 2 and spectrion.art_id(0) == &"spectrion" and spectrion.art_id(1) == &"spectrion_b"
		and spectrion.art_id(9) == &"spectrion", "Spectrion tem duas aparências; número inválido vira a normal")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var seen := [0, 0]
	for i in 400:
		seen[spectrion.roll_variant(rng)] += 1
	_check(seen[0] > 150 and seen[1] > 150, "metade das vezes cada uma (%s em 400)" % [seen])
	var state := rng.state
	MonsterCatalog.get_monster(&"umbrax").roll_variant(rng)
	_check(rng.state == state, "quem só tem uma aparência não gasta sorteio")
	var a := BattleMonster.from_monster_data(spectrion, 20)
	var b := BattleMonster.from_monster_data(spectrion, 20, [], 1)
	var same := true
	for stat: String in ["display_name", "max_hp", "attack", "sp_attack", "defense", "sp_defense", "speed", "moves", "element"]:
		same = same and a.get(stat) == b.get(stat)
	_check(same and a.art_id != b.art_id, "mesmo nome, atributos e golpes; só o desenho muda")
	var portraits := load("res://scripts/ui/monster_selection.gd")
	_check(portraits.portrait_for(spectrion, 0) != portraits.portrait_for(spectrion, 1), "cada aparência tem o seu retrato")


func _check_flow() -> void:
	print("--- Da batalha ao jogo salvo ---")
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _wait(8)
	(main.get("_clock") as DayClock).paused = true
	var looks := {}
	for i in 12:
		main.call("_on_wild_encounter_requested", MonsterCatalog.SPECTRION_ID, 10)
		var battle := main.get("_battle") as Control
		if battle == null:
			break
		var look := int(battle.get("opponent_look"))
		if not looks.has(look):
			await create_timer(0.6).timeout
			var sprite := battle.get("_enemy_anim") as AnimatedSprite2D
			looks[look] = sprite.sprite_frames.resource_path if sprite.sprite_frames != null else ""
		battle.emit_signal("return_requested", BattleManager.Outcome.FLED)
		await _wait(3)
		if looks.size() == 2:
			break
	_check(looks.get(0, "") == "res://art/spectrion/spectrion_frames.tres" and looks.get(1, "") == "res://art/spectrion_b/spectrion_b_frames.tres",
		"o Spectrion selvagem aparece das duas formas %s" % [looks])
	GameState.clear_souls()
	var bag := GameState.get_soul_inventory()
	var result := SoulRewardManager.new(1).resolve_reward(MonsterCatalog.SPECTRION_ID, bag, 1, 0.0, 1)
	_check(bool(result["found"]) and bag.variant_of(MonsterCatalog.SPECTRION_ID) == 1, "o rubi guarda a aparência do que foi vencido")
	_check(not bag.add_soul(MonsterCatalog.SPECTRION_ID, 0), "as duas são a mesma espécie: um rubi só")
	var totem := FarmTotem.new()
	totem.set("_souls", bag)
	totem.set("_soul_id", MonsterCatalog.SPECTRION_ID)
	totem.set("_soul_look", 1)
	_check(int(totem.save_state()["rubi_aparencia"]) == 1, "o totem lembra a aparência do rubi")
	totem.free()
	GameState.load_save(JSON.parse_string(JSON.stringify(GameState.to_save())))
	_check(GameState.get_soul_inventory().variant_of(MonsterCatalog.SPECTRION_ID) == 1, "o rubi volta igual do jogo salvo")
	var awake := GameState.awaken_soul(0, 5)
	_check(bool(awake["performed"]) and (awake["lumon"] as LumonInstance).variant == 1, "quem desperta tem a aparência do rubi")
	GameState.load_save(JSON.parse_string(JSON.stringify(GameState.to_save())))
	var team := GameState.get_team()
	_check(team.size() == 2 and team[1].variant == 1 and team[0].variant == 0, "a equipe volta igual do jogo salvo")
	_check(LumonInstance.from_save({"especie": "spectrion", "nivel": 8}).variant == 0, "jogo salvo antigo: aparência normal")
	var panel := (main.get("_ui") as Node).get_node(^"LumonarioPanel") as Control
	panel.call("open")
	panel.call("select", MonsterCatalog.monster_ids().find(MonsterCatalog.SPECTRION_ID))
	await _wait(3)
	var portrait := panel.get("_portrait") as TextureRect
	var before := portrait.texture
	panel.call("next_look")
	var after := portrait.texture
	panel.call("next_look")
	_check(before != after and portrait.texture == before, "o Lumonário alterna entre as duas aparências")
	_check(String(panel.call("get_habitat_text")).contains("Cemitério"), "e diz que ele vive no cemitério")
	var frame := panel.get("_frame") as Control
	var card := panel.get("_card") as Control
	_check(card.get_global_rect().end.y <= frame.get_global_rect().end.y, "a ficha cabe no caderno")


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check(ok: bool, label: String) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALHA", label])
	if not ok:
		_failures += 1
