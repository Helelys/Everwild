extends SceneTree
## Validacao do inicio do jogo (2026-12-21, docs/decisions/2026-12-21-inicio-do-jogo.md):
## perfil (nome, fazenda, pronome, aparencia), tela de criacao, troca de cores
## e penteados no protagonista, cidade grande e a abertura (tocada e pulada).
## Uso: godot --headless --path . --script res://tools/validate_stage26.gd

const TEMP_PROFILE := "user://validate_stage26_profile.cfg"
const CREATOR_SCENE := "res://scenes/ui/character_creator.tscn"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_profile()
	_check_look()
	await _check_creator()
	_check_city()
	await _check_intro()
	PlayerProfile.reset()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_profile() -> void:
	PlayerProfile.reset()
	_check(PlayerProfile.clean_name("  João   da Conceição!!") == "João da Conceiçã", "nome: espacos e símbolos limpos, até 16 letras")
	_check(PlayerProfile.clean_name("Sítio Ação") == "Sítio Ação", "nome: acentos ficam no nome")
	_check(PlayerProfile.clean_name("@@@").is_empty(), "nome só de símbolos fica vazio")
	PlayerProfile.player_name = "Bia"
	PlayerProfile.farm_name = "Sítio Aurora"
	var line := "{nome} de {fazenda}: {cansado|cansada|cansade}"
	var expected := ["Bia de Sítio Aurora: cansado", "Bia de Sítio Aurora: cansada", "Bia de Sítio Aurora: cansade"]
	for p in 3:
		PlayerProfile.pronoun = p
		_check(PlayerProfile.fmt(line) == expected[p], "fala com pronome %s" % PlayerProfile.PRONOUN_NAMES[p])
	PlayerProfile.pronoun = PlayerProfile.PRONOUN_NEUTRAL
	PlayerProfile.look.hair = 3
	PlayerProfile.look.body = 1
	PlayerProfile.look.colors[&"shirt"] = 4
	_check(PlayerProfile.save_to(TEMP_PROFILE) == OK, "perfil salvo")
	PlayerProfile.reset()
	_check(PlayerProfile.load_from(TEMP_PROFILE), "perfil lido")
	_check(PlayerProfile.player_name == "Bia" and PlayerProfile.farm_name == "Sítio Aurora" \
		and PlayerProfile.pronoun == PlayerProfile.PRONOUN_NEUTRAL, "nome, fazenda e pronome voltam do arquivo")
	_check(PlayerProfile.look.hair == 3 and PlayerProfile.look.body == 1 and int(PlayerProfile.look.colors[&"shirt"]) == 4,
		"aparência volta do arquivo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PROFILE))
	PlayerProfile.reset()
	_check(not PlayerProfile.load_from(TEMP_PROFILE) and PlayerProfile.player_name == PlayerProfile.DEFAULT_NAME,
		"sem arquivo fica o perfil padrão")


func _check_look() -> void:
	var look := PlayerLook.new()
	_check(look.is_default() and look.make_material() == null, "visual padrão não troca nada")
	var missing := 0
	for b in PlayerLook.BODY_IDS.size():
		for h in PlayerLook.HAIR_IDS.size():
			for swing in [false, true]:
				if not ResourceLoader.exists(PlayerLook.sheet_path(h, b, swing)):
					missing += 1
	_check(missing == 0, "folhas de todos os penteados e corpos existem (andar e golpe)")
	look.colors[&"hair"] = 3
	look.colors[&"skin"] = 2
	_check(look.swap_pairs().size() == 10 and look.make_material() != null, "cabelo e pele trocam 10 cores no shader")
	look.hair = 1
	look.body = 1
	var base := load("res://assets/characters/player/player_frames.tres") as SpriteFrames
	if base == null:
		base = (load("res://scenes/characters/player.tscn").instantiate().get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
	var frames := look.build_frames(base)
	var tex := frames.get_frame_texture(&"walk_down", 0) as AtlasTexture
	_check(tex != null and tex.atlas.resource_path == PlayerLook.sheet_path(1, 1), "animação de andar usa a folha do penteado")
	look.cycle(&"style_hair", 1)
	_check(look.hair == 2, "trocar penteado avança")
	look.cycle(&"pants", -1)
	_check(int(look.colors[&"pants"]) == PlayerLook.option_count(&"pants") - 1, "cor volta ao fim da lista")


func _check_creator() -> void:
	var creator := (load(CREATOR_SCENE) as PackedScene).instantiate()
	root.add_child(creator)
	await process_frame
	creator.call("set_names", "", "Recanto")
	_check(not bool(creator.call("can_start")), "sem nome não começa")
	creator.call("set_names", "Ana", "Recanto")
	_check(bool(creator.call("can_start")), "com nome e fazenda pode começar")
	creator.call("set_pronoun", PlayerProfile.PRONOUN_SHE)
	_check(int(creator.call("get_pronoun")) == PlayerProfile.PRONOUN_SHE, "pronome escolhido")
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	creator.call("randomize_look", rng)
	var look := creator.call("get_look") as PlayerLook
	_check(look != null, "sortear visual devolve uma aparência")
	var body_before := look.body
	creator.call("cycle", &"style_body", 1)
	_check((creator.call("get_look") as PlayerLook).body != body_before, "trocar corpo muda o corpo")
	_check(creator.find_child("StartButton", true, false) != null and creator.find_child("NameEdit", true, false) != null,
		"botão Começar e campo de nome existem")
	for group: StringName in PlayerLook.COLOR_GROUPS:
		var last := PlayerLook.option_count(group) - 1
		creator.call("pick_color", group, 0)
		await _click(creator.find_child("Swatch_%s_%d" % [group, last], true, false) as Control)
		_check(int((creator.call("get_look") as PlayerLook).colors[group]) == last, "clicar na amostra escolhe a cor: %s" % group)
	await _click(creator.find_child("Pronoun2", true, false) as Control)
	_check(int(creator.call("get_pronoun")) == PlayerProfile.PRONOUN_NEUTRAL, "clicar no pronome escolhe")
	var hair_before := (creator.call("get_look") as PlayerLook).hair
	await _click(creator.find_child("Next_style_hair", true, false) as Control)
	_check((creator.call("get_look") as PlayerLook).hair == (hair_before + 1) % PlayerLook.HAIR_IDS.size(), "seta troca o penteado")
	creator.call("set_names", "", "Recanto")
	_check((creator.find_child("StartButton", true, false) as Button).disabled, "Começar fica apagado sem o nome")
	creator.queue_free()
	await process_frame


## Clique de verdade, no meio do controle: confere tambem que nada o cobre.
func _click(target: Control) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = target.get_global_rect().get_center()
		event.global_position = event.position
		root.push_input(event, true)
		await process_frame


func _check_city() -> void:
	var data: RegionData = null
	for region: RegionData in RegionCatalog.build_all():
		if region.id == RegionCatalog.CITY_ID:
			data = region
	_check(ResourceLoader.exists(RegionCatalog.CITY_SCENE_PATH), "cena da cidade grande existe")
	var city := (load(RegionCatalog.CITY_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	_check(city != null and city.get_map_rect().size == Vector2(400, 180), "cidade grande tem o tamanho do cenário")
	_check(city.get_node_or_null("Spawns/default") != null, "cidade grande tem o ponto de chegada")
	city.free()
	_check(ResourceLoader.exists(IntroCutscene.BUS_TEXTURE), "sprite do ônibus existe")
	_check(data != null and data.scene_path == RegionCatalog.CITY_SCENE_PATH, "cidade no catálogo de regiões")


func _check_intro() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	PlayerProfile.reset()
	PlayerProfile.player_name = "Bia"
	PlayerProfile.pronoun = PlayerProfile.PRONOUN_SHE
	PlayerProfile.intro_pending = true
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(20)
	var ui := main.get_node("GameUI")
	var regions := main.get_node("Regions") as RegionManager
	var cutscene := main.call("get_cutscene") as CutscenePlayer
	_check(cutscene != null and cutscene.is_running(), "abertura começa depois da criação")
	_check(not PlayerProfile.intro_pending, "abertura só toca uma vez")
	_check(bool(ui.call("is_cutscene_mode")) and not (ui.get_node("HUD") as Control).visible, "faixas pretas e HUD escondida")
	var player := regions.get_player() as Player
	_check(player != null and player.is_puppet() and not player.is_control_enabled(), "jogador sem controle na cena")
	# Anda ate' a primeira fala e confere o nome e o pronome.
	var waited := 0
	while not bool(ui.call("is_dialog_open")) and waited < 900:
		await process_frame
		waited += 1
	_check(regions.get_current_region_id() == RegionCatalog.CITY_ID, "abertura começa na cidade grande")
	var text: String = (ui.call("get_dialog_box") as Node).get_node("Frame/TextLabel").text
	(ui.call("get_dialog_box") as Node).call("advance")
	await process_frame
	text = (ui.call("get_dialog_box") as Node).get_node("Frame/TextLabel").text
	_check(not text.contains("{"), "falas sem marcadores")
	# Segura Esc por mais de 1 s: pula.
	var done := [false]
	cutscene.finished.connect(func(_s: bool) -> void: done[0] = true, CONNECT_ONE_SHOT)
	Input.action_press(CutscenePlayer.SKIP_ACTION)
	var t := 0.0
	while not cutscene.was_skipped() and t < 3.0:
		await process_frame
		t += 1.0 / 60.0
	Input.action_release(CutscenePlayer.SKIP_ACTION)
	_check(cutscene.was_skipped(), "segurar Esc pula a abertura")
	waited = 0
	while (cutscene.is_running() or bool(ui.call("is_cutscene_mode"))) and waited < 600:
		await process_frame
		waited += 1
	await _frames(30)
	var clock := main.call("get_day_clock") as DayClock
	_check(regions.get_current_region_id() == RegionCatalog.CABIN_ID, "pulada, termina na cabana")
	_check(clock.day == 1 and clock.minute == IntroCutscene.MORNING_MINUTE, "acorda as 6:00 do dia 1")
	player = regions.get_player() as Player
	_check(player.is_control_enabled() and not player.is_puppet() and player.visible, "controle volta ao jogador")
	_check(not bool(ui.call("is_cutscene_mode")) and (ui.get_node("HUD") as Control).visible, "HUD volta")
	main.queue_free()
	await process_frame


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
