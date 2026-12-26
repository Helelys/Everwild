extends SceneTree
## Etapa 53 (2026-12-26): personagens em pixel fino e retrato na conversa.
##   godot --headless --path . --script res://tools/validate_stage53.gd

const FRAMES := "res://art/beach/anselmo_frames.tres"
const NPC_DIR := "res://assets/characters/npc/"
const PEOPLE: Array[String] = [NPC_DIR + "lauro", NPC_DIR + "bras", NPC_DIR + "clara", NPC_DIR + "lena", NPC_DIR + "dalva",
	NPC_DIR + "rosa", NPC_DIR + "tito", NPC_DIR + "iara", NPC_DIR + "lia", NPC_DIR + "joca", "res://art/tavern/nilo",
	"res://art/ranch/tiao", "res://art/village/mascate", "res://art/heart/aurora", "res://assets/characters/player/player"]

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_frames()
	_check_people()
	_check_player_colors()
	await _check_game()
	print("TODOS OS TESTES PASSARAM" if _failures == 0 else "%d TESTES FALHARAM" % _failures)
	quit(mini(_failures, 1))


func _check_frames() -> void:
	var frames := load(FRAMES) as SpriteFrames
	_check(FineSprite.is_fine(frames), "a folha do Anselmo é de pixel fino")
	var complete := true
	for prefix: String in ["idle_", "walk_", "sit_"]:
		for direction: String in ["down", "left", "right", "up"]:
			var anim := StringName(prefix + direction)
			complete = complete and frames.has_animation(anim) and _solid(frames, anim)
	_check(complete and _solid(frames, &"fish_down"), "parado, andando, sentado (4 lados) e pescando, sem quadro vazio")
	var standing := true
	for direction: String in ["down", "left", "right", "up"]:
		for i in 2:
			var used := frames.get_frame_texture("idle_" + direction, i).get_image().get_used_rect()
			standing = standing and absf(used.end.y - 34.0 + (frames.get_meta(FineSprite.META_OFFSET) as Vector2).y) <= 1.0
	_check(standing, "os pés ficam no chão nos quatro lados")

	var sprite := AnimatedSprite2D.new()
	FineSprite.dress(sprite, frames)
	_check(sprite.scale == Vector2(0.5, 0.5), "folha nova: 2 pixels por pixel do mundo")
	FineSprite.dress(sprite, load("res://assets/characters/npc/bento_frames.tres"))
	_check(sprite.scale == Vector2.ONE and sprite.offset == Vector2(0, -12), "folha antiga continua como era")
	sprite.free()


## Todos os moradores e o protagonista: folha fina, poses completas, pes no chao.
func _check_people() -> void:
	for path in PEOPLE:
		var frames := load(path + "_frames.tres") as SpriteFrames
		var ok := FineSprite.is_fine(frames)
		for prefix: String in ["idle_", "walk_", "sit_"]:
			for direction: String in ["down", "left", "right", "up"]:
				var anim := StringName(prefix + direction)
				ok = ok and frames.has_animation(anim) and _solid(frames, anim)
				if ok and prefix == "idle_":
					var used := frames.get_frame_texture(anim, 0).get_image().get_used_rect()
					ok = absi(used.end.y - 66) <= 1
		_check(ok, "%s em pixel fino, com todas as poses e os pés no chão" % path.get_file())


## A troca de cores e' exata: cada tom de PlayerLook tem de estar na arte.
func _check_player_colors() -> void:
	var tones: Array[Color] = []
	for group in PlayerLook.COLOR_GROUPS:
		tones.append_array(PlayerLook.ramp((PlayerLook.OPTIONS[group] as Array)[0][1]))
	var unique := {}
	for tone in tones:
		unique[tone.to_html(false)] = true
	_check(unique.size() == 16, "pele, cabelo, camiseta e calça têm 16 tons diferentes")
	for body in PlayerLook.BODY_IDS.size():
		for hair in PlayerLook.HAIR_IDS.size():
			for swing: bool in [false, true]:
				var img := (load(PlayerLook.sheet_path(hair, body, swing)) as Texture2D).get_image()
				var found := {}
				for y in img.get_height():
					for x in img.get_width():
						found[img.get_pixel(x, y).to_html(false)] = true
				var missing := unique.keys().filter(func(tone: String) -> bool: return not found.has(tone))
				_check(missing.is_empty(), "%s: as cores trocáveis estão na arte %s" % [PlayerLook.sheet_path(hair, body, swing).get_file(), missing])


func _solid(frames: SpriteFrames, anim: StringName) -> bool:
	for i in frames.get_frame_count(anim):
		if frames.get_frame_texture(anim, i).get_image().get_used_rect().size.y < 40:
			return false
	return frames.get_frame_count(anim) > 0


func _check_game() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var box := (main.get("_ui") as Node).call("get_dialog_box") as Control
	regions.change_region(RegionCatalog.BEACH_ID, &"from_boat")
	await _physics(6)
	var beach := regions.get_current_instance()
	var fisher := beach.find_child("Npc_Anselmo", true, false) as Npc
	var rod := beach.find_child("FishingRod", true, false) as CanvasItem
	var sprite := fisher.get_node("Sprite") as AnimatedSprite2D
	_check(fisher.is_working() and sprite.animation == &"fish_down" and rod.visible, "no pier ele fica pescando, com a vara na água")
	regions.get_player().global_position = fisher.global_position + Vector2(0, -22)
	await _physics(2)
	fisher.talk()
	await _physics(3)
	_check(box.call("is_open") and sprite.animation == &"idle_up" and not rod.visible, "na conversa ele recolhe a vara e olha para o jogador")
	_check(box.call("has_portrait"), "o retrato do Anselmo aparece na conversa")
	var painted := true
	for art: Texture2D in Portraits.BY_SPEAKER.values():
		painted = painted and art.get_size() == Portraits.SIZE * 4.0 and art.get_image().has_mipmaps()
	_check(painted, "todo retrato é uma pintura em alta resolução, com redução suave")
	var portrait := box.find_child("PortraitFrame", true, false) as Control
	var screen := Rect2(Vector2.ZERO, Vector2(640, 360))
	_check(screen.encloses(portrait.get_global_rect()) and not portrait.get_global_rect().intersects(
		(box.get_node("Frame") as Control).get_global_rect()), "o retrato cabe na tela e não cobre as falas")
	var hint := main.find_child("HintPlate", true, false) as Control
	_check(not hint.is_visible_in_tree(), "a lista de teclas some durante a conversa")
	box.call("close")
	await _physics(3)
	_check(hint.is_visible_in_tree(), "e volta depois dela")
	_check(sprite.animation == &"fish_down" and rod.visible, "depois da conversa ele volta a pescar")
	for speaker: String in ["Professora Iara", "Seu Lauro", "Mestre Bras", "Enfermeira Clara", "Lia",
			"Moveleira Lena", "Marceneira Dalva", "Dona Rosa", "Tito", "Seu Joca", "Taverneiro Nilo", "Fazendeiro Tião", "Mascate Zuri", "Aurora"]:
		box.call("open", speaker, PackedStringArray(["Olá!"]))
		_check(box.call("has_portrait"), "o retrato aparece na conversa: " + speaker)
		box.call("close")
	box.call("open", MainQuest.VOICE_NAME, PackedStringArray(["Oi!"]))
	_check(not box.call("has_portrait"), "quem não tem retrato (a Voz da árvore) conversa sem ele")
	box.call("close")
	main.queue_free()
	await _physics(2)


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
