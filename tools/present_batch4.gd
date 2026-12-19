extends SceneTree
## Apresentacao visual do Lote 4 da Reforma Visual V2 (Ravok, Myrthalis e
## Draeven) - o lote que fecha o elenco (14 de 14 criaturas com SpriteFrames).
## Nao sobrescreve nada dos lotes anteriores: tudo sai com o prefixo `b4_` (ou
## `<id>_b4_`) em docs/art_v2/presentation/:
##   <id>_b4_idle.png                idle ampliado 4x
##   <id>_b4_states.png              os 5 estados em 2x (entrada, idle, ataque,
##                                   dano, derrota)
##   b4_silhouettes.png              as tres silhuetas pretas (ordem: Ravok,
##                                   Myrthalis, Draeven) sobre fundo claro
##   b4_silhouettes_cast.png         o elenco completo (14) em silhueta 2x
##   b4_lineup.png                   as tres: 2x e escala real de batalha
##   b4_lineup_cast.png              o elenco completo (14) em 2x
##   b4_attack_strips.png            todos os quadros do ataque das tres (2x)
##   b4_defeat_strips.png            todos os quadros da derrota das tres (2x)
##   b4_attack_defeat_art.png        ataque x derrota (quadro-chave) em 2x
##   b4_real_scale_lineup.png        as 14 criaturas animadas no encaixe real
##                                   do painel (1x, ANIM_LAYOUT)
##   b4_zoom2x_lineup.png            as tres do Lote 4 no painel, ampliadas 2x
## O encaixe e' lido de battle_scene.gd (ANIM_LAYOUT), entao a previa usa
## exatamente os numeros do jogo. Uso:
##   godot --headless --path . --script res://tools/present_batch4.gd

const Palette := preload("res://scripts/art/palette.gd")
const BattleScene := preload("res://scripts/combat/battle_scene.gd")
const OUT_DIR := "res://docs/art_v2/presentation"
const GAP := 8
const ZOOM := 2
const FRAME := 96
## Recorte do "campo de arte" do painel (acima do nome, que comeca em y 66).
const ART_WINDOW := Rect2i(72, 0, 96, 66)
const PANEL_SIZE := Vector2i(240, 126)
const STATE_ORDER: Array[StringName] = [&"entrance", &"idle", &"attack", &"hit", &"defeat"]
## As tres criaturas do Lote 4, na ordem de entrega.
const CREATURES: Array[Dictionary] = [
	{"id": &"ravok", "art": preload("res://tools/ravok_art.gd")},
	{"id": &"myrthalis", "art": preload("res://tools/myrthalis_art.gd")},
	{"id": &"draeven", "art": preload("res://tools/draeven_art.gd")},
]
## Todas as 14 criaturas animadas, na ordem de porte do ANIM_LAYOUT (Varkhan,
## que usa a escala do .tscn, entra no lugar que o comentario da tabela lhe da').
const ALL_CREATURES: Array[Dictionary] = [
	{"id": &"morvane", "art": preload("res://tools/morvane_art.gd")},
	{"id": &"caldrak", "art": preload("res://tools/caldrak_art.gd")},
	{"id": &"verdaryn", "art": preload("res://tools/verdaryn_art.gd")},
	{"id": &"ravok", "art": preload("res://tools/ravok_art.gd")},
	{"id": &"thalassor", "art": preload("res://tools/thalassor_art.gd")},
	{"id": &"sylvarn", "art": preload("res://tools/sylvarn_art.gd")},
	{"id": &"zarveth", "art": preload("res://tools/zarveth_art.gd")},
	{"id": &"elarion", "art": preload("res://tools/elarion_art.gd")},
	{"id": &"myrthalis", "art": preload("res://tools/myrthalis_art.gd")},
	{"id": &"nerith", "art": preload("res://tools/nerith_art.gd")},
	{"id": &"varkhan", "art": preload("res://tools/varkhan_art.gd")},
	{"id": &"draeven", "art": preload("res://tools/draeven_art.gd")},
	{"id": &"kaedron", "art": preload("res://tools/kaedron_art.gd")},
	{"id": &"nymbryalis", "art": preload("res://tools/nymbryalis_art.gd")},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for entry: Dictionary in CREATURES:
		_save_idle(entry)
		_save_states(entry)
	_save_silhouettes()
	_save_silhouettes_cast()
	_save_lineup()
	_save_lineup_cast()
	_save_attack_strips()
	_save_defeat_strips()
	_save_attack_defeat()
	_save_real_scale_lineup()
	_save_zoom_lineup()
	print("Apresentacao do Lote 4 gerada em ", OUT_DIR)
	quit(0)


# --------------------------------------------------------------- por criatura

func _save_idle(entry: Dictionary) -> void:
	var art: GDScript = entry["art"] as GDScript
	_save(_tile(_idle_frame(art), 4), "%s_b4_idle.png" % String(entry["id"]))


func _save_states(entry: Dictionary) -> void:
	var art: GDScript = entry["art"] as GDScript
	var row: Array = []
	for anim_name: StringName in STATE_ORDER:
		row.append(_tile(_state_frame(art, anim_name), ZOOM))
	_save(_grid([row], 6, 1), "%s_b4_states.png" % String(entry["id"]))


# ---------------------------------------------------------------- silhuetas

## Silhueta preta: todo pixel opaco vira tinta escura, sobre fundo claro.
func _silhouette(image: Image) -> Image:
	var out := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	var ink: Color = Palette.INK_DARK
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, ink)
	return out


func _silhouette_tile(image: Image, zoom: int, backdrop: Color) -> Image:
	var out := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(backdrop)
	var ink: Color = Palette.INK_DARK
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, ink)
	return _scale(out, zoom)


func _save_silhouettes() -> void:
	var row: Array = []
	for entry: Dictionary in CREATURES:
		row.append(_silhouette_tile(_idle_frame(entry["art"] as GDScript), 3, Palette.ROCK_LIGHT))
	_save(_grid([row], GAP, 1), "b4_silhouettes.png")


## O elenco completo (14) em silhueta 2x: leitura de porte de todos os lotes.
func _save_silhouettes_cast() -> void:
	var row: Array = []
	for entry: Dictionary in ALL_CREATURES:
		row.append(_silhouette_tile(_idle_frame(entry["art"] as GDScript), ZOOM, Palette.ROCK_LIGHT))
	_save(_grid([row], GAP, 1), "b4_silhouettes_cast.png")


# -------------------------------------------------------------------- lineups

func _save_lineup() -> void:
	var big: Array = []
	var small: Array = []
	for entry: Dictionary in CREATURES:
		big.append(_tile(_idle_frame(entry["art"] as GDScript), ZOOM))
		small.append(_panel_tile(entry["id"] as StringName, _idle_frame(entry["art"] as GDScript)))
	var row_a: Image = _grid([big], GAP, 1)
	var row_b: Image = _grid([small], GAP, 1)
	var width: int = maxi(row_a.get_width(), row_b.get_width())
	var height: int = row_a.get_height() + GAP * 2 + row_b.get_height()
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	canvas.blit_rect(row_a, Rect2i(0, 0, row_a.get_width(), row_a.get_height()), Vector2i(0, 0))
	canvas.blit_rect(row_b, Rect2i(0, 0, row_b.get_width(), row_b.get_height()),
		Vector2i((width - row_b.get_width()) / 2, row_a.get_height() + GAP * 2))
	_save(canvas, "b4_lineup.png")


## Elenco completo (Varkhan, Lotes 1 a 4), em 2x.
func _save_lineup_cast() -> void:
	var row: Array = []
	for entry: Dictionary in ALL_CREATURES:
		row.append(_tile(_idle_frame(entry["art"] as GDScript), ZOOM))
	_save(_grid([row], GAP, 1), "b4_lineup_cast.png")


# -------------------------------------------------------------- ataque/derrota

func _save_attack_strips() -> void:
	var rows: Array = []
	for entry: Dictionary in CREATURES:
		rows.append(_strip_tiles(entry["art"] as GDScript, &"attack"))
	_save(_grid(rows, GAP, 1), "b4_attack_strips.png")


func _save_defeat_strips() -> void:
	var rows: Array = []
	for entry: Dictionary in CREATURES:
		rows.append(_strip_tiles(entry["art"] as GDScript, &"defeat"))
	_save(_grid(rows, GAP, 1), "b4_defeat_strips.png")


func _strip_tiles(art: GDScript, anim_name: StringName) -> Array:
	var index: int = int(art.anim_index(anim_name))
	var tiles: Array = []
	for f in int(art.frame_count(index)):
		tiles.append(_tile(art.frame(index, f), ZOOM))
	return tiles


func _save_attack_defeat() -> void:
	var rows: Array = []
	for entry: Dictionary in CREATURES:
		var art: GDScript = entry["art"] as GDScript
		rows.append([_tile(_state_frame(art, &"attack"), ZOOM), _tile(_state_frame(art, &"defeat"), ZOOM)])
	_save(_grid(rows, GAP, 1), "b4_attack_defeat_art.png")


# ------------------------------------------------------ escala real no painel

func _save_real_scale_lineup() -> void:
	var row: Array = []
	for entry: Dictionary in ALL_CREATURES:
		row.append(_panel_tile(entry["id"] as StringName, _idle_frame(entry["art"] as GDScript)))
	_save(_grid([row], GAP, 1), "b4_real_scale_lineup.png")


func _save_zoom_lineup() -> void:
	var row: Array = []
	for entry: Dictionary in CREATURES:
		row.append(_panel_tile(entry["id"] as StringName, _idle_frame(entry["art"] as GDScript)))
	_save(_grid([row], GAP, ZOOM), "b4_zoom2x_lineup.png")


## Campo de arte do painel (240x126, cortado em ART_WINDOW) com o quadro da
## criatura no encaixe de ANIM_LAYOUT (os mesmos numeros do jogo).
func _panel_tile(id: StringName, frame: Image) -> Image:
	var entry: Dictionary = BattleScene.ANIM_LAYOUT.get(id, {})
	var scale_value: float = float(entry.get("scale", BattleScene.ANIM_SCALE_DEFAULT))
	var pos: Vector2 = entry.get("position", BattleScene.ANIM_POSITION_DEFAULT)
	var panel := Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGBA8)
	panel.fill(Palette.UI_FILL)
	var size: int = int(round(FRAME * scale_value))
	var scaled: Image = frame.duplicate() as Image
	scaled.resize(size, size, Image.INTERPOLATE_NEAREST)
	panel.blend_rect(scaled, Rect2i(0, 0, size, size),
		Vector2i(int(round(pos.x - size * 0.5)), int(round(pos.y - size * 0.5))))
	return panel.get_region(ART_WINDOW)


# ------------------------------------------------------------------- helpers

func _idle_frame(art: GDScript) -> Image:
	var index: int = int(art.anim_index(&"idle"))
	if art.has_method("key_frame"):
		return art.frame(index, int(art.key_frame(index)))
	return art.frame(index, 0)


func _state_frame(art: GDScript, anim_name: StringName) -> Image:
	var index: int = int(art.anim_index(anim_name))
	return art.frame(index, int(art.key_frame(index)))


## Quadro da arte sobre o fundo do painel (UI_FILL), ampliado sem suavizacao.
func _tile(image: Image, scale: int) -> Image:
	var out := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	out.blend_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(0, 0))
	return _scale(out, scale)


func _scale(image: Image, scale: int) -> Image:
	if scale <= 1:
		return image
	var out: Image = image.duplicate() as Image
	out.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return out


## Monta uma grade de imagens com espacamento `gap`; `zoom` amplia cada celula
## (as imagens que ja' vem ampliadas usam zoom 1).
func _grid(rows: Array, gap: int, zoom: int) -> Image:
	var cols: int = 0
	var cell_w: int = 0
	var cell_h: int = 0
	for row: Array in rows:
		cols = maxi(cols, row.size())
		for img: Image in row:
			cell_w = maxi(cell_w, img.get_width() * zoom)
			cell_h = maxi(cell_h, img.get_height() * zoom)
	var width: int = cols * cell_w + maxi(0, cols - 1) * gap
	var height: int = rows.size() * cell_h + maxi(0, rows.size() - 1) * gap
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	for r in rows.size():
		var row: Array = rows[r]
		for c in row.size():
			var img: Image = (row[c] as Image).duplicate() as Image
			if zoom != 1:
				img.resize(img.get_width() * zoom, img.get_height() * zoom, Image.INTERPOLATE_NEAREST)
			canvas.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()),
				Vector2i(c * (cell_w + gap), r * (cell_h + gap)))
	return canvas


func _save(image: Image, file_name: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(OUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [file_name, err])
	else:
		print("Apresentacao: ", file_name, " (", image.get_width(), "x", image.get_height(), ")")
