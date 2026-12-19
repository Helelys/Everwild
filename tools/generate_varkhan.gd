extends SceneTree
## Gera a arte definitiva do Varkhan: folha 640x400 (8 colunas x 5 linhas de
## quadros 80x80), o SpriteFrames (varkhan_frames.tres) e previas em tools/_preview/.
##
## Desde 2026-12-19 o desenho e' o V5 "chibi" (tools/varkhan_v5_anim.gd, que
## monta as poses de tools/varkhan_v5_art.gd); o V2 em tools/varkhan_art.gd
## continua como fonte do PAL e das ANIMATIONS. Aqui so' ha' gravacao. Os arquivos vao para res://art/varkhan/ (fora de res://assets/),
## entao a auditoria V1 continua vendo 36 PNGs / 251 cores. Uso:
##   godot --headless --path . --script res://tools/generate_varkhan.gd
##   godot --headless --path . --import          (importa o PNG novo)
##   godot --headless --path . --script res://tools/generate_varkhan.gd
## Na primeira execucao o .tres ainda nao pode ser gravado (o PNG precisa ser
## importado para virar Texture2D); o script avisa e sai com codigo 0. Na
## segunda, gera o SpriteFrames.

const VarkhanArt := preload("res://tools/varkhan_v5_anim.gd")
const Palette := preload("res://scripts/art/palette.gd")
const PREVIEW_BACKDROP_SCALE := 2


func _initialize() -> void:
	var image: Image = VarkhanArt.sheet()
	_save_png(image, VarkhanArt.SHEET_PATH)
	_save_previews()
	var texture: Texture2D = _load_sheet_texture()
	if texture == null:
		print("varkhan_sheet.png gravado. Rode '--import' e execute este gerador de novo para gravar varkhan_frames.tres.")
		quit(0)
		return
	_save_resource(_build_frames(texture), VarkhanArt.FRAMES_PATH)
	print("Arte do Varkhan gerada com sucesso.")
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
	var absolute: String = ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	var err := ResourceSaver.save(resource, res_path)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [res_path, err])
	else:
		print("Gerado: ", res_path)


func _load_sheet_texture() -> Texture2D:
	if not ResourceLoader.exists(VarkhanArt.SHEET_PATH, "Texture2D"):
		return null
	return ResourceLoader.load(VarkhanArt.SHEET_PATH) as Texture2D


# ------------------------------------------------------------ SpriteFrames

func _build_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for index in VarkhanArt.ANIMATIONS.size():
		var info: Dictionary = VarkhanArt.ANIMATIONS[index]
		var anim_name: StringName = info["name"]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(info["fps"]))
		frames.set_animation_loop(anim_name, bool(info["loop"]))
		for frame_index in int(info["frames"]):
			frames.add_frame(anim_name, _atlas_texture(sheet, int(info["row"]), frame_index), 1.0)
	return frames


func _atlas_texture(sheet: Texture2D, row: int, column: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(column * VarkhanArt.FRAME_SIZE, row * VarkhanArt.FRAME_SIZE,
		VarkhanArt.FRAME_SIZE, VarkhanArt.FRAME_SIZE)
	return atlas


# ---------------------------------------------------------------- previas

## Previas ampliadas sobre o fundo do painel de batalha (tools/_preview/,
## ignorado pelo git). A folha inteira e uma faixa por animacao.
func _save_previews() -> void:
	var dir_path: String = ProjectSettings.globalize_path(VarkhanArt.PREVIEW_DIR)
	DirAccess.make_dir_recursive_absolute(dir_path)
	_save_backdrop_preview(VarkhanArt.sheet(), dir_path.path_join("varkhan_sheet_preview.png"), 1)
	for index in VarkhanArt.ANIMATIONS.size():
		var anim_name: String = String(VarkhanArt.ANIMATIONS[index]["name"])
		var file_name: String = "varkhan_%s_preview.png" % anim_name
		_save_backdrop_preview(VarkhanArt.strip(index), dir_path.path_join(file_name), PREVIEW_BACKDROP_SCALE)


func _save_backdrop_preview(image: Image, absolute_path: String, scale: int) -> void:
	var backdrop := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	backdrop.fill(Palette.UI_FILL)
	backdrop.blend_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(0, 0))
	var scaled: Image = backdrop.duplicate() as Image
	if scale > 1:
		scaled.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	scaled.save_png(absolute_path)
