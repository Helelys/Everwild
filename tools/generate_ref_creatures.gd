extends SceneTree
## Gera a arte das criaturas feitas a partir das artes de referencia do usuario
## (tools/ref_creature_anim.gd): para cada uma, duas folhas de 8 colunas x 5
## linhas (frente = adversario, costas = criatura do jogador), os SpriteFrames,
## o retrato da escolha de inicial e previas em tools/_preview/.
## Os arquivos vao para res://art/<id>/ (fora de res://assets/), entao a
## auditoria V1 nao muda. Uso (sem ids = todas as de CREATURES):
##   godot --headless --path . --script res://tools/generate_ref_creatures.gd [-- nerith varkhan]
##   godot --headless --path . --import          (importa os PNGs novos)
##   godot --headless --path . --script res://tools/generate_ref_creatures.gd [-- ...]
## Na primeira execucao os .tres ainda nao podem ser gravados (o PNG precisa ser
## importado para virar Texture2D); o script avisa e sai com codigo 0.

const RefArt := preload("res://tools/ref_creature_anim.gd")
const Palette := preload("res://scripts/art/palette.gd")
const PREVIEW_BACKDROP_SCALE := 2
const SIDES: Array[StringName] = [&"front", &"back"]


func _initialize() -> void:
	var ids: Array = []
	for arg in OS.get_cmdline_user_args():
		ids.append(StringName(arg))
	if ids.is_empty():
		ids = RefArt.CREATURES.keys()
	# Os de pixel fino sao feitos por art_src/lumons/folha.mjs.
	ids = ids.filter(func(id: StringName) -> bool: return not id in LumonArt.FINE)
	var pending := false
	for id: StringName in ids:
		if not RefArt.CREATURES.has(id):
			push_error("Criatura sem arte de referência: %s" % id)
			continue
		for side in SIDES:
			_save_png(RefArt.sheet(id, side), RefArt.sheet_path(id, side))
			var texture: Texture2D = _load_sheet_texture(RefArt.sheet_path(id, side))
			if texture == null:
				pending = true
				continue
			_save_resource(_build_frames(id, texture), RefArt.frames_path(id, side))
		_save_png(RefArt.portrait(id), RefArt.portrait_path(id))
		_save_previews(id)
	if pending:
		print("Folhas gravadas. Rode '--import' e execute este gerador de novo para gravar os SpriteFrames.")
	else:
		print("Arte gerada com sucesso: ", ids)
	quit(0)


# ------------------------------------------------------------------- gravacao

func _save_png(image: Image, res_path: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [res_path, err])
	else:
		print("Gerado: ", res_path)


func _save_resource(resource: Resource, res_path: String) -> void:
	var err := ResourceSaver.save(resource, res_path)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [res_path, err])
	else:
		print("Gerado: ", res_path)


func _load_sheet_texture(sheet_path: String) -> Texture2D:
	if not ResourceLoader.exists(sheet_path, "Texture2D"):
		return null
	return ResourceLoader.load(sheet_path, "Texture2D", ResourceLoader.CACHE_MODE_REPLACE) as Texture2D


# ------------------------------------------------------------ SpriteFrames

func _build_frames(id: StringName, sheet: Texture2D) -> SpriteFrames:
	var size: int = RefArt.frame_size(id)
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for info: Dictionary in RefArt.ANIMATIONS:
		var anim_name: StringName = info["name"]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(info["fps"]))
		frames.set_animation_loop(anim_name, bool(info["loop"]))
		for column in int(info["frames"]):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(column * size, int(info["row"]) * size, size, size)
			frames.add_frame(anim_name, atlas, 1.0)
	return frames


# ---------------------------------------------------------------- previas

## Previas sobre o fundo do painel de batalha (tools/_preview/, fora do git).
func _save_previews(id: StringName) -> void:
	var dir_path: String = ProjectSettings.globalize_path(RefArt.PREVIEW_DIR)
	DirAccess.make_dir_recursive_absolute(dir_path)
	for side in SIDES:
		_save_backdrop(RefArt.sheet(id, side), dir_path.path_join("%s_%s_sheet_preview.png" % [id, side]), 1)
		for index in RefArt.ANIMATIONS.size():
			var anim_name: String = String(RefArt.ANIMATIONS[index]["name"])
			_save_backdrop(RefArt.strip(id, side, index),
				dir_path.path_join("%s_%s_%s_preview.png" % [id, side, anim_name]), PREVIEW_BACKDROP_SCALE)


func _save_backdrop(image: Image, absolute_path: String, scale: int) -> void:
	var backdrop := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	backdrop.fill(Palette.UI_FILL)
	backdrop.blend_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(0, 0))
	if scale > 1:
		backdrop.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	backdrop.save_png(absolute_path)
