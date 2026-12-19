extends SceneTree
## Apresentacao visual do AJUSTE do Lote 1 (Sylvarn besouro + escala/encaixe por
## criatura no painel). Nao sobrescreve nada do Lote 1: tudo sai com sufixo _v2
## em docs/art_v2/presentation/:
##   sylvarn_v2_idle.png                idle novo ampliado 4x
##   sylvarn_v2_states.png              os 5 estados novos em 2x (coluna)
##   sylvarn_v2_old_vs_new.png          Lote 1 x ajuste, os 5 estados em 2x
##   batch1_v2_lineup.png               as 4 criaturas: 2x e escala real nova
##   batch1_v2_lineup_with_varkhan.png  as 4 + Varkhan (mesma linguagem)
##   batch1_v2_battle_scale_old_vs_new.png  encaixe no painel, 1x (escala real):
##                                      linha de cima = 0.6667 uniforme do .tscn,
##                                      linha de baixo = ANIM_LAYOUT do battle_scene;
##                                      ordem Nerith, Sylvarn, Kaedron, Thalassor,
##                                      Varkhan (Varkhan fica igual ao Lote 1)
## O encaixe e' lido de battle_scene.gd (ANIM_LAYOUT), entao a previa usa
## exatamente os numeros do jogo. Uso:
##   godot --headless --path . --script res://tools/present_batch1_ajuste.gd

const Palette := preload("res://scripts/art/palette.gd")
const BattleScene := preload("res://scripts/combat/battle_scene.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")
const OUT_DIR := "res://docs/art_v2/presentation"
const OLD_SYLVARN_SHEET := "res://docs/art_v2/reference/sylvarn_sheet_batch1.png"
const GAP := 8
const ZOOM := 2
const FRAME := 96
## Recorte do "campo de arte" do painel (acima do nome, que comeca em y 66).
const ART_WINDOW := Rect2i(72, 0, 96, 66)
const PANEL_SIZE := Vector2i(240, 126)
const STATE_ORDER: Array[StringName] = [&"entrance", &"idle", &"attack", &"hit", &"defeat"]
## Quadros-chave da folha antiga (docs/art_v2/reference), na ordem de STATE_ORDER.
const OLD_KEY_FRAMES: Array[int] = [3, 0, 3, 5, 0]
const CREATURES: Array[Dictionary] = [
	{"id": &"nerith", "art": preload("res://tools/nerith_art.gd")},
	{"id": &"sylvarn", "art": preload("res://tools/sylvarn_art.gd")},
	{"id": &"kaedron", "art": preload("res://tools/kaedron_art.gd")},
	{"id": &"thalassor", "art": preload("res://tools/thalassor_art.gd")},
	{"id": &"varkhan", "art": preload("res://tools/varkhan_art.gd")},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var sylvarn: GDScript = preload("res://tools/sylvarn_art.gd")
	_save_idle(sylvarn)
	_save_states(sylvarn)
	_save_old_vs_new(sylvarn)
	_save_lineup()
	_save_lineup_with_varkhan()
	_save_battle_scale()
	print("Apresentacao do ajuste do Lote 1 gerada em ", OUT_DIR)
	quit(0)


# ------------------------------------------------------------------- Sylvarn

func _save_idle(art: GDScript) -> void:
	_save(_tile(_idle_frame(art), 4), "sylvarn_v2_idle.png")


func _save_states(art: GDScript) -> void:
	var column: Array = []
	for anim_name: StringName in STATE_ORDER:
		column.append(_tile(_state_frame(art, anim_name), ZOOM))
	_save(_grid([column], 6, 1), "sylvarn_v2_states.png")


## Lote 1 (folha de referencia) x ajuste, os 5 estados na mesma ordem.
func _save_old_vs_new(art: GDScript) -> void:
	var old_sheet: Image = Image.load_from_file(ProjectSettings.globalize_path(OLD_SYLVARN_SHEET))
	if old_sheet == null or old_sheet.is_empty():
		push_error("Folha de referencia do Sylvarn nao encontrada: %s" % OLD_SYLVARN_SHEET)
		return
	var rows: Array = []
	for i in STATE_ORDER.size():
		var old_frame: Image = old_sheet.get_region(
			Rect2i(OLD_KEY_FRAMES[i] * FRAME, i * FRAME, FRAME, FRAME))
		rows.append([_tile(old_frame, ZOOM), _tile(_state_frame(art, STATE_ORDER[i]), ZOOM)])
	_save(_grid(rows, 6, 1), "sylvarn_v2_old_vs_new.png")


# ------------------------------------------------------------- escala no painel

## As 4 criaturas: linha de cima em 2x e, embaixo, o encaixe novo na escala real
## do painel (ANIM_LAYOUT), para conferir a leitura e a hierarquia de porte.
func _save_lineup() -> void:
	var big: Array = []
	var small: Array = []
	for entry: Dictionary in CREATURES.slice(0, 4):
		big.append(_tile(_idle_frame(entry["art"] as GDScript), ZOOM))
		small.append(_panel_tile(entry["id"] as StringName, _idle_frame(entry["art"] as GDScript), false))
	var row_a: Image = _grid([big], GAP, 1)
	var row_b: Image = _grid([small], GAP, 1)
	var width: int = maxi(row_a.get_width(), row_b.get_width())
	var height: int = row_a.get_height() + GAP * 2 + row_b.get_height()
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	canvas.blit_rect(row_a, Rect2i(0, 0, row_a.get_width(), row_a.get_height()), Vector2i(0, 0))
	canvas.blit_rect(row_b, Rect2i(0, 0, row_b.get_width(), row_b.get_height()),
		Vector2i((width - row_b.get_width()) / 2, row_a.get_height() + GAP * 2))
	_save(canvas, "batch1_v2_lineup.png")


## Mesma ordem do Lote 1: Varkhan primeiro, depois as 4 criaturas.
func _save_lineup_with_varkhan() -> void:
	var tiles: Array = [_tile(VarkhanArt.frame(0, 0), ZOOM)]
	for entry: Dictionary in CREATURES.slice(0, 4):
		tiles.append(_tile(_idle_frame(entry["art"] as GDScript), ZOOM))
	_save(_grid([tiles], GAP, 1), "batch1_v2_lineup_with_varkhan.png")


## Encaixe no painel: 1x (escala real de batalha). Linha de cima = escala unica
## do .tscn (0.6667 em 120,36); linha de baixo = ANIM_LAYOUT do battle_scene.
func _save_battle_scale() -> void:
	var old_row: Array = []
	var new_row: Array = []
	for entry: Dictionary in CREATURES:
		var frame: Image = _idle_frame(entry["art"] as GDScript)
		old_row.append(_panel_tile(entry["id"] as StringName, frame, true))
		new_row.append(_panel_tile(entry["id"] as StringName, frame, false))
	_save(_grid([old_row, new_row], GAP, 1), "batch1_v2_battle_scale_old_vs_new.png")


## Campo de arte do painel (240x126, cortado em ART_WINDOW) com o quadro da
## criatura no encaixe pedido: `force_default` ignora o ANIM_LAYOUT e usa a
## escala/posicao cruas do .tscn (comparacao "antes").
func _panel_tile(id: StringName, frame: Image, force_default: bool) -> Image:
	var scale_value: float = BattleScene.ANIM_SCALE_DEFAULT
	var pos: Vector2 = BattleScene.ANIM_POSITION_DEFAULT
	if not force_default:
		var entry: Dictionary = BattleScene.ANIM_LAYOUT.get(id, {})
		scale_value = float(entry.get("scale", BattleScene.ANIM_SCALE_DEFAULT))
		pos = entry.get("position", BattleScene.ANIM_POSITION_DEFAULT)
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
	if scale != 1:
		out.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return out


## Monta uma grade de imagens com espacamento `gap`, ampliadas por `zoom`.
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
