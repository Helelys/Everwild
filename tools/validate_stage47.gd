extends SceneTree
## Validacao dos Lumons novos de 2026-12-23: Marinix, Aquarion e Tidepuff (Agua,
## praia) e Sylvanin (Grama, floresta) - dados, arte, ataques, onde vivem, batalha e Lumonario.
## Uso: godot --headless --path . --script res://tools/validate_stage47.gd
## Com uma pasta depois de "--" (e janela), salva as capturas nela.

const BEACH: Array[StringName] = [&"marinix", &"aquarion", &"tidepuff"]
const IDS: Array[StringName] = [&"marinix", &"aquarion", &"tidepuff", &"sylvanin"]

var _failures := 0
var _main: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_data()
	_check_art()
	_check_beach()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	(_main.get("_clock") as DayClock).paused = true
	for i in IDS.size():
		await _check_battle(IDS[i], IDS[(i + 1) % IDS.size()])
	await _check_dex()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Dados ---")
	for id in IDS:
		var monster := MonsterCatalog.get_monster(id)
		var element := MonsterData.Element.WATER if id in BEACH else MonsterData.Element.GRASS
		_check(monster != null and monster.id == id and monster.element == element and not monster.is_dual_element(),
			"%s no catálogo, só de %s" % [id, "Água" if id in BEACH else "Grama"])
		var own := false
		for entry: Array in MoveCatalog.LUMON_LEARNSETS.get(id, []):
			own = own or MoveCatalog.move_element(entry[1]) == element
		_check(own and LumonProgression.known_moves_at(monster, 50).size() == 8, "%s aprende 8 ataques até o 45" % id)
	var puffed := BattleMonster.from_monster_data(MonsterCatalog.get_monster(&"tidepuff"), 9)
	_check(&"inflate" in puffed.moves and MoveCatalog.move_kind(&"inflate") == MoveCatalog.Kind.FORTIFY, "Tidepuff infla para se defender")


func _check_art() -> void:
	print("--- Arte ---")
	for id in IDS:
		var bad: Array = []
		var colors := {}
		for side: String in ["", "back_"]:
			var frames := load("res://art/%s/%s_%sframes.tres" % [id, id, side]) as SpriteFrames
			for anim: StringName in [&"idle", &"attack", &"hit", &"defeat", &"entrance"]:
				if frames == null or not frames.has_animation(anim):
					bad.append(side + String(anim))
			var image := (load("res://art/%s/%s_%ssheet.png" % [id, id, side]) as Texture2D).get_image()
			for y in image.get_height():
				for x in image.get_width():
					var c := image.get_pixel(x, y)
					if c.a > 0.0:
						colors[c.to_rgba32()] = true
						if c.a < 1.0:
							bad.append("alfa")
		# Arte antiga: paleta de 16. Pixel fino (2026-12-27): ate' 128 (o modelo aprovado, Varkhan, tem 116).
		var limit := 128 if StringName(id) in LumonArt.FINE else 16
		_check(bad.is_empty() and colors.size() <= limit, "%s: 5 animações de frente e de costas, %d cores, sem meio-transparente %s" % [id, colors.size(), bad.slice(0, 3)])


func _check_beach() -> void:
	print("--- Praia ---")
	var config := RegionCatalog.get_encounter_config(RegionCatalog.BEACH_ID)
	_check(config.total_weight(false) == 100 and config.total_weight(true) == 100, "pesos somam 100 de dia e de noite")
	for id in BEACH:
		_check(id in config.get_monster_ids(false) and id in config.get_monster_ids(true), "%s vive nas poças da praia" % id)
	var forest := RegionCatalog.get_encounter_config(RegionCatalog.FOREST_ID)
	_check(&"sylvanin" in forest.get_monster_ids(false) and not (&"sylvanin" in forest.get_monster_ids(true)) \
		and forest.total_weight(false) == 100, "Sylvanin vive na floresta, só de dia, e os pesos somam 100")


func _check_battle(foe: StringName, ally: StringName) -> void:
	print("--- Batalha: %s contra %s ---" % [ally, foe])
	GameState.confirm_monster_selection(ally)
	_main.call("_on_wild_encounter_requested", foe, 10)
	await create_timer(1.2).timeout
	var battle := _main.get("_battle") as Control
	_check(battle != null, "a batalha abre")
	if battle == null:
		return
	var shown: Array = []
	for node in battle.find_children("*", "AnimatedSprite2D", true, false):
		var sprite := node as AnimatedSprite2D
		if sprite.is_visible_in_tree() and sprite.sprite_frames != null:
			shown.append(sprite.sprite_frames.resource_path)
	_check("res://art/%s/%s_frames.tres" % [foe, foe] in shown and "res://art/%s/%s_frames.tres" % [ally, ally] in shown,
		"os dois aparecem animados no campo")
	await _shot(("beach_lumon_%s" if foe in BEACH else "forest_lumon_%s") % foe)
	battle.emit_signal("return_requested", BattleManager.Outcome.FLED)
	await _wait(5)


func _check_dex() -> void:
	print("--- Lumonário ---")
	var panel := (_main.get("_ui") as Node).get_node_or_null(^"LumonarioPanel") as Control
	_check(panel != null, "painel do Lumonário existe")
	if panel == null:
		return
	panel.call("open")
	panel.call("select", MonsterCatalog.monster_ids().find(&"tidepuff"))
	await _wait(5)
	var habitat := panel.get("_habitat_label") as Label
	_check(habitat != null and habitat.text.contains("Praia"), "diz que o Tidepuff vive na praia (%s)" % (habitat.text if habitat != null else ""))
	var frame := panel.get("_frame") as Control
	var grid := panel.get("_grid") as Control
	var fits := true
	for slot in grid.get_children():
		fits = fits and frame.get_global_rect().encloses((slot as Control).get_global_rect())
	_check(grid.get_child_count() >= 25 and fits, "os 25 espaços cabem no painel")
	await _shot("beach_lumon_lumonario")


func _shot(title: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0].path_join(title + ".png"))


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["[ OK ]" if ok else "[FALHA]", what])
	if not ok:
		_failures += 1
