extends SceneTree
## Etapa 68 (2026-12-27): Lumons em pixel fino (LumonArt.FINE).
##   godot --headless --path . --script res://tools/validate_stage68.gd

const RANCHER_PANEL := preload("res://scripts/ui/rancher_panel.gd")
const Palette := preload("res://scripts/art/palette.gd")
const BATTLE := "res://scenes/combat/battle_scene.tscn"
const COUNTS := {&"idle": 6, &"attack": 8, &"hit": 4, &"defeat": 6, &"entrance": 6}
## Quem ainda tem a arte antiga serve de comparacao.
const OLD_ID := &"draeven"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	for id in LumonArt.FINE:
		_check_sheets(id)
		if MonsterCatalog.has_monster(id):
			await _check_battle(id)
	await _check_ranch()
	_check_backup()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_sheets(id: StringName) -> void:
	for side: String in ["", "_back"]:
		var frames := load("res://art/%s/%s%s_frames.tres" % [id, id, side]) as SpriteFrames
		var bad: Array[String] = []
		for anim: StringName in COUNTS:
			if not frames.has_animation(anim) or frames.get_frame_count(anim) != COUNTS[anim]:
				bad.append(anim)
				continue
			for f in COUNTS[anim]:
				var cell := frames.get_frame_texture(anim, f) as AtlasTexture
				var inside := Rect2(Vector2.ZERO, cell.atlas.get_size()).encloses(cell.region)
				if not inside or cell.get_image().get_used_rect().size.x < 8:
					bad.append("%s %d" % [anim, f])
		_check(FineSprite.is_fine(frames) and bad.is_empty(), "%s%s: 30 quadros em pixel fino %s" % [id, side, bad])
		var first := frames.get_frame_texture(&"idle", 0).get_image()
		var third := frames.get_frame_texture(&"idle", 3).get_image()
		_check(first.get_data() != third.get_data(), "%s%s se mexe parado" % [id, side])
	var portrait := load("res://art/%s/%s_portrait.png" % [id, id]) as Texture2D
	_check(LumonArt.is_fine(portrait) and LumonArt.size_of(portrait) == portrait.get_size() * 0.5, "%s: retrato pela metade" % id)


## Parte do retrato redondo coberta pelo Lumon (o resto e' papel): pega recorte fora do desenho.
func _filled(img: Image) -> float:
	var paper := Palette.HUD_PAPER_LIGHT.to_rgba32()
	var seen := 0
	var drawn := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				seen += 1
				drawn += int(c.to_rgba32() != paper)
	return float(drawn) / maxi(1, seen)


## Haxe e Terrabell andam no mapa: mesmo tamanho e pes no lugar, com o dobro do detalhe.
func _check_ranch() -> void:
	var panel := RANCHER_PANEL.new() as Control
	root.add_child(panel)
	await process_frame
	panel.call("open", "Teste")
	for house: StringName in Ranch.HOUSES:
		var icon := (panel.call("get_row", house) as Control).find_child("Icon", true, false) as TextureRect
		_check(icon.size.x <= RANCHER_PANEL.PICTURE.x and icon.size.y <= RANCHER_PANEL.PICTURE.y,
			"%s cabe no quadro do fazendeiro" % house)
	panel.queue_free()
	for house: StringName in Ranch.HOUSES:
		var config := Ranch.config(house)
		var fine := FineSprite.is_fine(config.lumon_frames)
		var id := StringName(config.lumon_name.to_lower())
		_check(fine == (id in LumonArt.FINE), "%s: a folha de andar segue o estilo escolhido" % id)
		var lumon := (load("res://scenes/ranch/ranch_lumon.tscn") as PackedScene).instantiate() as RanchLumon
		lumon.setup(Vector2.ZERO, config, 1)
		root.add_child(lumon)
		await process_frame
		var sprite := lumon.get_node("Sprite") as AnimatedSprite2D
		var height := config.lumon_frames.get_frame_texture(&"walk_side", 0).get_height()
		var feet := (sprite.offset.y + height * 0.5) * sprite.scale.y
		_check(is_equal_approx(feet, 1.0) and height * sprite.scale.y <= 32.0, "%s anda com os pés no chão" % id)
		lumon.queue_free()


## A arte antiga fica guardada para voltar atras (art_src/lumons/trocar.mjs).
## Os do cemiterio e as versoes Dark (2026-12-27) ja' nasceram em pixel fino: nao ha' o que guardar.
func _check_backup() -> void:
	var missing: Array[String] = []
	var old := LumonArt.FINE.filter(func(id: StringName) -> bool:
		return id != &"spectrion_b" and not id in MonsterCatalog.GRAVEYARD_IDS and not DarkForms.is_dark(id))
	for id: StringName in old:
		for part: String in ["sheet.png", "back_sheet.png", "portrait.png", "frames.tres", "back_frames.tres"]:
			var path := ProjectSettings.globalize_path("res://art_src/lumons_antigos/%s/%s_%s" % [id, id, part])
			if not FileAccess.file_exists(path):
				missing.append(path.get_file())
	_check(missing.is_empty(), "a arte antiga dos %d está guardada %s" % [old.size(), missing])


func _check_battle(id: StringName) -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(id)
	var battle := (load(BATTLE) as PackedScene).instantiate()
	battle.set("opponent_id", OLD_ID)
	root.add_child(battle)
	await create_timer(0.2).timeout
	var mine := battle.get("_player_anim") as AnimatedSprite2D
	var other := battle.get("_enemy_anim") as AnimatedSprite2D
	_check(mine.scale == Vector2(0.5, 0.5) and mine.material != null, "%s na batalha: meio tamanho e nítido" % id)
	if not OLD_ID in LumonArt.FINE:
		_check(other.scale == Vector2.ONE and other.material == null, "os antigos continuam iguais")
	var face := battle.get("_player_portrait") as TextureRect
	_check(face.texture.get_width() == int(face.size.x) * 2, "%s: rosto redondo no dobro do detalhe" % id)
	_check(_filled(face.texture.get_image()) > 0.4, "%s: o rosto aparece no retrato redondo" % id)
	battle.queue_free()
	await process_frame
