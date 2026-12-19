extends SceneTree
## Grava a arte V5 "chibi" dos Lotes 1 a 3 (todas as criaturas menos o
## Varkhan, que tem gerador proprio): folha 640x400
## (8 colunas x 5 linhas de quadros 80x80) e SpriteFrames em res://art/<id>/.
## O desenho vive em tools/lot1_v5_art.gd, lot2_v5_art.gd, lot3_v5_art.gd e
## tools/chibi_anim.gd. Ids depois de `--` limitam a geracao a essas criaturas. Uso (igual ao
## generate_ref_creatures.gd: o .tres so' sai depois do PNG importado):
##   godot --headless --path . --script res://tools/generate_v5_lot1.gd
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_v5_lot1.gd

const Anim := preload("res://tools/chibi_anim.gd")


const RefArt := preload("res://tools/ref_creature_anim.gd")


func _initialize() -> void:
	var pending: Array[String] = []
	var only: PackedStringArray = OS.get_cmdline_user_args()
	for id: StringName in Anim.IDS:
		if not only.is_empty() and not only.has(String(id)):
			continue
		# Criaturas refeitas a partir da arte de referencia do usuario saem de
		# tools/generate_ref_creatures.gd; gravar a folha V5 apagaria a arte nova.
		if RefArt.CREATURES.has(id):
			continue
		var sheet_path: String = Anim.sheet_path(id)
		var image: Image = Anim.sheet(id)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sheet_path).get_base_dir())
		image.save_png(ProjectSettings.globalize_path(sheet_path))
		print("Gerado: ", sheet_path)
		if not ResourceLoader.exists(sheet_path, "Texture2D"):
			pending.append(String(id))
			continue
		var texture := ResourceLoader.load(sheet_path, "Texture2D", ResourceLoader.CACHE_MODE_REPLACE) as Texture2D
		var err := ResourceSaver.save(_build_frames(texture), Anim.frames_path(id))
		if err == OK:
			print("Gerado: ", Anim.frames_path(id))
		else:
			push_error("Falha ao salvar %s (erro %d)" % [Anim.frames_path(id), err])
	if pending.is_empty():
		print("Arte V5 gerada com sucesso.")
	else:
		print("Faltam importar: %s. Rode '--import' e execute de novo." % ", ".join(PackedStringArray(pending)))
	quit(0)


func _build_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var fs: int = Anim.FRAME_SIZE
	for info: Dictionary in Anim.ANIMATIONS:
		var anim_name: StringName = info["name"]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(info["fps"]))
		frames.set_animation_loop(anim_name, bool(info["loop"]))
		for f in int(info["frames"]):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(f * fs, int(info["row"]) * fs, fs, fs)
			frames.add_frame(anim_name, atlas, 1.0)
	return frames
