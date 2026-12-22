extends SceneTree
## Gera a arte definitiva do Lote 1 da Reforma Visual V2: Nerith, Sylvarn,
## Kaedron e Thalassor (folhas 96x96, SpriteFrames e previas em tools/_preview/).
##
## Mesmo contrato de tools/generate_ref_creatures.gd: o desenho vive em
## tools/<id>_art.gd (so' dados + pixels); aqui so' ha' gravacao. Os arquivos vao
## para res://art/<id>/ (fora de res://assets/), entao a auditoria V1 continua
## vendo 36 PNGs / 251 cores e o Varkhan (art/varkhan/, 32x32 do catalogo)
## fica exatamente como foi aprovado. Uso:
##   godot --headless --path . --script res://tools/generate_creature_sheets.gd
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_creature_sheets.gd
## Na primeira execucao os .tres ainda nao podem ser gravados (o PNG precisa ser
## importado para virar Texture2D); o script avisa quais faltam e sai com 0.

const Palette := preload("res://scripts/art/palette.gd")
const PREVIEW_BACKDROP_SCALE := 2
## Ordem de entrega do lote (tambem a ordem das previas e dos relatorios).
## Nerith, Sylvarn e Kaedron sairam daqui em 2026-12-19: a arte deles agora e'
## o V5 "chibi" (tools/generate_v5_lot1.gd). Rodar este gerador com eles de
## volta sobrescreveria res://art/<id>/ com o V2.
## Thalassor saiu tambem (Lote 2 do V5, tools/generate_v5_lot1.gd): a lista
## ficou vazia de proposito - o gerador nao grava mais nada.
const CREATURES: Array[Dictionary] = []


func _initialize() -> void:
	var pending: Array[String] = []
	for entry: Dictionary in CREATURES:
		_generate_one(String(entry["label"]), entry["art"] as GDScript, pending)
	if pending.is_empty():
		print("Arte do Lote 1 gerada com sucesso.")
	else:
		print("Faltam importar: %s. Rode '--import' e execute este gerador de novo." % ", ".join(PackedStringArray(pending)))
	quit(0)


func _generate_one(label: String, art: GDScript, pending: Array[String]) -> void:
	var image: Image = art.sheet()
	_save_png(image, String(art.SHEET_PATH))
	_save_previews(art)
	_report_bounds(label, art)
	var texture: Texture2D = _load_sheet_texture(String(art.SHEET_PATH))
	if texture == null:
		pending.append(label)
		return
	_save_resource(_build_frames(art, texture), String(art.FRAMES_PATH))
	print("Arte do %s gerada (folha %dx%d, %d animações)." % [label,
		image.get_width(), image.get_height(), (art.ANIMATIONS as Array).size()])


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


func _load_sheet_texture(res_path: String) -> Texture2D:
	if not ResourceLoader.exists(res_path, "Texture2D"):
		return null
	return ResourceLoader.load(res_path) as Texture2D


# ------------------------------------------------------------ SpriteFrames

func _build_frames(art: GDScript, sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var frame_size: int = int(art.FRAME_SIZE)
	var animations: Array = art.ANIMATIONS
	for index in animations.size():
		var info: Dictionary = animations[index]
		var anim_name: StringName = info["name"]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(info["fps"]))
		frames.set_animation_loop(anim_name, bool(info["loop"]))
		for frame_index in int(info["frames"]):
			frames.add_frame(anim_name, _atlas_texture(sheet, frame_size, int(info["row"]), frame_index), 1.0)
	return frames


func _atlas_texture(sheet: Texture2D, frame_size: int, row: int, column: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(column * frame_size, row * frame_size, frame_size, frame_size)
	return atlas


# ---------------------------------------------------------------- medidas

## Caixa de conteudo (pixels opacos) somando todos os quadros: alimenta a
## conferencia de limites do painel (a mesma ideia de tools/_preview/bounds.gd).
func _report_bounds(label: String, art: GDScript) -> void:
	var frame_size: int = int(art.FRAME_SIZE)
	var min_x: int = frame_size
	var min_y: int = frame_size
	var max_x: int = -1
	var max_y: int = -1
	var animations: Array = art.ANIMATIONS
	for a in animations.size():
		for f in int(art.frame_count(a)):
			var img: Image = art.frame(a, f)
			for y in frame_size:
				for x in frame_size:
					if img.get_pixel(x, y).a > 0.0:
						min_x = mini(min_x, x)
						min_y = mini(min_y, y)
						max_x = maxi(max_x, x)
						max_y = maxi(max_y, y)
	print("  %s: conteúdo x %d..%d, y %d..%d no quadro %dx%d" % [label, min_x, max_x, min_y, max_y,
		frame_size, frame_size])


# ---------------------------------------------------------------- previas

func _save_previews(art: GDScript) -> void:
	var dir_path: String = ProjectSettings.globalize_path(String(art.PREVIEW_DIR))
	DirAccess.make_dir_recursive_absolute(dir_path)
	var prefix: String = String(art.MONSTER_ID)
	_save_backdrop_preview(art.sheet(), dir_path.path_join("%s_sheet_preview.png" % prefix), 1)
	var animations: Array = art.ANIMATIONS
	for index in animations.size():
		var anim_name: String = String(animations[index]["name"])
		_save_backdrop_preview(art.strip(index), dir_path.path_join("%s_%s_preview.png" % [prefix, anim_name]),
			PREVIEW_BACKDROP_SCALE)


func _save_backdrop_preview(image: Image, absolute_path: String, scale: int) -> void:
	var backdrop := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	backdrop.fill(Palette.UI_FILL)
	backdrop.blend_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(0, 0))
	var scaled: Image = backdrop.duplicate() as Image
	if scale > 1:
		scaled.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	scaled.save_png(absolute_path)

