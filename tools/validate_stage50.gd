extends SceneTree
## Validacao dos sons e da musica variada (2026-12-24): arquivos, tabelas,
## rodizio das musicas, passos por tipo de chao e os sons das acoes.
## Uso: godot --headless --path . --script res://tools/validate_stage50.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const FRAME := 0.5

var _failures := 0
var _main: Node
var _regions: RegionManager
var _ui: Node
var _player: Player
var _sfx: SfxPlayer
var _music: MusicPlayer
var _heard: Array[StringName] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_sfx = root.get_node("Sfx") as SfxPlayer
	_music = root.get_node("Music") as MusicPlayer
	_sfx.played.connect(func(id: StringName) -> void: _heard.append(id))
	_check_files()
	_check_tables()
	await _check_player()
	_check_rotation()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(14)
	_regions = _main.get("_regions")
	_ui = _main.get("_ui")
	_player = get_first_node_in_group(&"player") as Player
	(_main.get("_clock") as DayClock).paused = true
	(_main.get("_clock") as DayClock).set_time(1, 600)
	await _check_places()
	await _check_steps()
	await _check_actions()
	await _check_screens()
	await _check_battle()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_files() -> void:
	print("--- Arquivos ---")
	var bad: Array = []
	var listed := {}
	for id: StringName in SfxPlayer.SOUNDS:
		for variant in range(1, int(SfxPlayer.SOUNDS[id]) + 1):
			var path := SfxPlayer.path_of(id, variant)
			listed[path.get_file()] = true
			var stream := load(path) as AudioStreamWAV if ResourceLoader.exists(path) else null
			if stream == null or stream.loop_mode != AudioStreamWAV.LOOP_DISABLED or stream.get_length() > 4.0:
				bad.append(path)
	_check(bad.is_empty(), "todo efeito existe, e' curto e nao fica em loop %s" % [bad])
	var extra: Array = []
	for file in DirAccess.get_files_at(SfxPlayer.DIR):
		if file.ends_with(".wav") and not listed.has(file) and not file.begins_with("grass_rustle"):
			extra.append(file)
	_check(extra.is_empty(), "nenhum arquivo de som sobrando %s" % [extra])
	bad.clear()
	for track: StringName in MusicPlayer.TRACKS:
		var stream := load(MusicPlayer.TRACKS[track]["path"]) as AudioStreamWAV
		if stream == null or stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or stream.get_length() < 20.0:
			bad.append(track)
	_check(bad.is_empty(), "toda musica existe e toca em loop %s" % [bad])


func _check_tables() -> void:
	print("--- Trilha por lugar ---")
	var missing: Array = []
	var single: Array = []
	var used := {}
	for region: RegionData in RegionCatalog.build_all():
		if Soundscape.songs(region.id, false).is_empty():
			missing.append(region.id)
	for place: StringName in Soundscape.PLACES:
		for night: bool in [false, true]:
			var songs := Soundscape.songs(place, night)
			if songs.size() < 2:
				single.append(place)
			for song: StringName in songs:
				used[song] = true
				if not MusicPlayer.TRACKS.has(song):
					missing.append(song)
			var bed := Soundscape.ambience(place, night)
			if bed != &"":
				var stream := load("%s%s.wav" % [MusicPlayer.AMBIENCE_DIR, bed]) as AudioStreamWAV
				if stream == null or stream.loop_mode != AudioStreamWAV.LOOP_FORWARD:
					missing.append(bed)
	_check(missing.is_empty(), "toda regiao tem musicas e ambientes validos %s" % [missing])
	_check(single.is_empty(), "nenhum lugar com uma musica so' %s" % [single])
	for song: StringName in Soundscape.BATTLES:
		used[song] = true
	_check(used.size() == MusicPlayer.TRACKS.size() - 3, "nenhuma musica esquecida (fora menu, chefe e a cena da Sandy)")


func _check_player() -> void:
	print("--- Tocador de efeitos ---")
	var repeats := 0
	var last := 0
	for i in 60:
		var variant := int(_sfx.call("_pick_variant", &"axe_hit"))
		if variant == last or variant < 1 or variant > 4:
			repeats += 1
		last = variant
	_check(repeats == 0, "a mesma variante nunca toca duas vezes seguidas")
	_check(SfxPlayer.play(&"coin") and not SfxPlayer.play(&"coin"), "o mesmo som colado no anterior e' ignorado")
	for id: StringName in SfxPlayer.SOUNDS:
		SfxPlayer.play(id)
	_check(_heard.size() >= SfxPlayer.SOUNDS.size(), "mais sons que tocadores nao trava nada")
	var button := Button.new()
	root.add_child(button)
	await process_frame
	# Espera em tempo real: o intervalo minimo do som nao usa o relogio do jogo.
	OS.delay_msec(80)
	_heard.clear()
	button.pressed.emit()
	_check(_heard == ([&"ui_click"] as Array[StringName]), "todo botao novo ganha o clique sozinho %s" % [_heard])
	button.queue_free()
	var one := StringName()
	var same := 0
	for i in 12:
		MusicPlayer.request_battle(_music, 0.0)
		if _music.get_current_track() == one:
			same += 1
		one = _music.get_current_track()
	_check(same == 0, "duas batalhas seguidas nunca usam o mesmo tema")


## Passa o tempo do tocador a mao, em passos de FRAME segundos.
func _advance(seconds: float) -> Dictionary:
	var songs: Array[StringName] = []
	var silent := 0.0
	var t := 0.0
	while t < seconds:
		_music.call("_process", FRAME)
		t += FRAME
		var now := _music.get_current_track()
		if now == &"":
			silent += FRAME
		elif songs.is_empty() or songs.back() != now:
			songs.append(now)
	return {"songs": songs, "silent": silent}


func _check_rotation() -> void:
	print("--- Rodizio das musicas ---")
	_music.stop(0.0)
	_music.set("_memory", {})
	_check(_music.play_place(&"farm", false, 0.0) and _music.get_current_track() == &"farm_morning", "a fazenda comeca com a musica da manha")
	_check(_music.get_ambience() == &"birds", "de dia, passarinhos por baixo")
	var run := _advance(900.0)
	var songs: Array = run["songs"]
	_check(songs.slice(0, 4) == [&"farm_morning", &"farm", &"farm_afternoon", &"farm_morning"], "15 min na fazenda passam por tres musicas %s" % [songs])
	_check(float(run["silent"]) > 60.0 and float(run["silent"]) < 200.0, "ha respiros entre as musicas (%d s de 900)" % run["silent"])
	while _music.get_current_track() == &"":
		_music.call("_process", FRAME)
	var before := _music.get_current_track()
	_music.play(&"battle", 0.0)
	_check(_music.get_ambience() == &"" and _music.get_place() == "", "a batalha cala o ambiente")
	_music.play_place(&"farm", false, 0.0)
	_check(_music.get_current_track() == before, "depois da batalha a mesma musica continua")
	_music.play_place(&"farm", true, 0.0)
	_check(_music.get_current_track() in Soundscape.NIGHT and _music.get_ambience() == &"crickets", "a noite troca a musica e entram os grilos")
	_check(not _music.play_place(&"lugar_nenhum", false), "lugar desconhecido nao mexe na trilha")


func _check_places() -> void:
	print("--- Lugares ---")
	_check(_music.get_place() == "%s/day" % _regions.get_current_region_id(), "o jogo pede a trilha do lugar (%s)" % _music.get_place())
	_regions.change_region(&"town")
	await _wait(4)
	_check(_music.get_place() == "town/day" and _music.get_current_track() == &"town_day", "a vila tem a propria musica")
	(_main.get("_clock") as DayClock).set_time(1, 21 * 60)
	await _wait(2)
	_check(_music.get_place() == "town/night", "anoitecer troca a trilha na hora")
	(_main.get("_clock") as DayClock).set_time(1, 600)
	_heard.clear()
	_regions.change_region(&"cabin")
	await _wait(4)
	_check(_heard.has(&"door_open"), "entrar em casa faz som de porta")


func _surface(region_id: StringName, at: Vector2) -> StringName:
	return StepSurface.at(_regions.get_current_instance(), region_id, at)


func _check_steps() -> void:
	print("--- Passos ---")
	_check(_surface(&"cabin", _player.global_position) == StepSurface.WOOD, "dentro de casa o passo e' de madeira")
	_regions.change_region(&"town")
	await _wait(4)
	_check(_surface(&"town", Vector2(400, 270)) == StepSurface.STONE, "na praca, de pedra")
	_regions.change_region(&"beach")
	await _wait(4)
	_check(_surface(&"beach", Vector2(400, 420)) == StepSurface.SAND, "na praia, de areia (%s)" % _surface(&"beach", Vector2(400, 420)))
	_check(_surface(&"beach", Vector2(180, 545)) == StepSurface.WOOD, "no pier, de madeira (%s)" % _surface(&"beach", Vector2(180, 545)))
	_regions.change_region(&"farm")
	await _wait(4)
	var kinds := {}
	var began := Time.get_ticks_usec()
	for x in range(40, 1000, 40):
		for y in range(40, 700, 40):
			var kind := _surface(&"farm", Vector2(x, y))
			kinds[kind] = int(kinds.get(kind, 0)) + 1
	var cost := (Time.get_ticks_usec() - began) / 408.0
	_check(kinds.has(StepSurface.GRASS) and kinds.has(StepSurface.DIRT), "na fazenda, grama e terra %s" % [kinds])
	_check(cost < 500.0, "descobrir o chao custa pouco (%.0f us)" % cost)
	_heard.clear()
	var from := _player.global_position
	Input.action_press(&"move_down")
	await _pause(1.6)
	Input.action_release(&"move_down")
	var steps := _heard.filter(func(id: StringName) -> bool: return String(id).begins_with("step_")).size()
	var walked := from.distance_to(_player.global_position)
	_check(steps >= 2 and absf(steps - walked / Footsteps.WALK_STRIDE) <= 2.0, "%d passos em %d px andados" % [steps, walked])
	await _pause(0.3)
	_heard.clear()
	await _pause(0.4)
	_check(_heard.is_empty(), "parado, silencio %s" % [_heard])


func _check_actions() -> void:
	print("--- Acoes ---")
	var inventory: Inventory = _main.get("_inventory")
	_heard.clear()
	_player.swing_tool(ToolSwing.TOOL_AXE, 0.3, func() -> void: pass)
	_check(_heard.has(&"swing"), "a ferramenta corta o ar")
	await _pause(0.5)
	var hit := {}
	for node in _regions.get_current_instance().get_node("Entities").get_children():
		var kind := Gathering.kind_of(node as Node2D) if node is Node2D else &""
		if kind != &"" and not hit.has(kind) and not Gathering.is_unbreakable(node, _main.get("_gathering")):
			hit[kind] = node
	_heard.clear()
	for kind: StringName in hit:
		_main.call("_on_tool_impact", hit[kind])
		await _pause(0.06)
	_check(_heard.has(&"axe_hit") and _heard.has(&"pick_hit"), "machado na arvore e picareta na pedra soam diferente %s" % [_heard])
	for i in 12:
		if is_instance_valid(hit.get(Gathering.KIND_WOOD)) and not _heard.has(&"tree_fall"):
			_main.call("_on_tool_impact", hit[Gathering.KIND_WOOD])
			await _pause(0.15)
	_check(_heard.has(&"tree_fall"), "a arvore cai com estrondo")
	_heard.clear()
	_main.call("_on_harvested", &"carrot", 1)
	(_main.get("_energy") as PlayerEnergy).spend(30)
	inventory.add_item(ItemData.COCONUT, 1)
	_main.call("eat_item", ItemData.COCONUT)
	_check(_heard.has(&"harvest") and _heard.has(&"eat"), "colher e comer tem som %s" % [_heard])
	_heard.clear()
	var economy: Economy = _main.get("_economy")
	economy.add_coins(10)
	await _pause(0.15)
	economy.remove_coins(10)
	_check(_heard == ([&"coin", &"buy"] as Array[StringName]), "ganhar e gastar moedas soam diferente %s" % [_heard])


func _check_screens() -> void:
	print("--- Telas ---")
	_heard.clear()
	_ui.call("open_system_panel")
	await _wait(3)
	_ui.call("close_panels")
	await _wait(3)
	_check(_heard.has(&"ui_open") and _heard.has(&"ui_close"), "abrir e fechar tela %s" % [_heard])
	_heard.clear()
	_ui.call("open_dialog", "Iara", PackedStringArray(["Uma fala comprida para ouvir a voz de quem esta falando com voce."]))
	await _pause(0.9)
	_check(_heard.count(&"voice") >= 4 and not _heard.has(&"ui_open"), "a conversa tem voz (%d)" % _heard.count(&"voice"))
	_check(not is_equal_approx(_ui.call("get_dialog_box").voice_pitch("Iara"), _ui.call("get_dialog_box").voice_pitch("Anselmo")), "cada morador tem a sua altura de voz")
	(_ui.call("get_dialog_box") as Control).call("close")
	await _wait(3)


func _check_battle() -> void:
	print("--- Batalha ---")
	_heard.clear()
	_main.call("_on_wild_encounter_requested", MonsterCatalog.VARKHAN_ID, 1)
	await _wait(2)
	_check(_heard.has(&"encounter") and _music.get_current_track() in Soundscape.BATTLES, "o encontro toca e a musica vira de batalha")
	var manager := (_main.call("get_active_battle") as Node).get("_manager") as BattleManager
	_check(manager != null, "a batalha abriu")
	for case: Array in [[2.0, false, &"hit_strong"], [1.0, false, &"hit"], [0.5, false, &"hit_weak"], [1.0, true, &"hit_weak"]]:
		_check(BattleSounds.hit_sound({"effectiveness": case[0], "defended": case[1]}) == case[2], "vantagem %.1f (defendeu: %s): %s" % case)
	_heard.clear()
	BattleSounds.play_result({"action": BattleManager.ACTION_ATTACK, "side": BattleManager.SIDE_PLAYER, "move": &"ember", "effectiveness": 2.0})
	await _pause(0.3)
	_check(_heard.has(&"cast_fire") and _heard.has(&"hit_strong"), "golpe de fogo: chama e pancada forte %s" % [_heard])
	_heard.clear()
	BattleSounds.play_outcome(BattleManager.Outcome.PLAYER_VICTORY)
	await _pause(BattleSounds.OUTCOME_DELAY + 0.1)
	_check(_heard.has(&"victory"), "a vitoria tem fanfarra")
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.FLED)
	await _wait(3)
	_check(_music.get_place() == "farm/day", "fim da batalha: volta a trilha do lugar")


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame
		await physics_frame


func _pause(seconds: float) -> void:
	await create_timer(seconds).timeout


func _check(ok: bool, text: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", text])
	if not ok:
		_failures += 1
