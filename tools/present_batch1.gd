extends SceneTree
## Apresentacao visual do Lote 1 da V2 (Nerith, Sylvarn, Kaedron, Thalassor).
##
## Gera, de forma deterministica e sem janela, as imagens de revisao em
## docs/art_v2/presentation/:
##   <id>_idle.png                  idle ampliado 4x sobre o fundo do painel
##   <id>_states.png                tira dos 5 estados (entrada, idle, ataque,
##                                  dano, derrota) em 2x
##   batch1_lineup.png              as 4 criaturas lado a lado (2x + escala real
##                                  de batalha, 64 px)
##   batch1_lineup_with_varkhan.png as 4 + Varkhan (mesma linguagem artistica)
##   batch1_attack_defeat_art.png   ataque e derrota de cada criatura em 2x
## As capturas da batalha de verdade ficam em docs/art_v2/captures/
## (tools/capture_batch1.gd). Uso:
##   godot --headless --path . --script res://tools/present_batch1.gd
##
## ATENCAO (ajuste posterior do Lote 1): a linha "escala real de batalha" desta
## ferramenta usa a escala unica e legada de 64 px (BATTLE_SCALE abaixo). A
## batalha passou a usar escala/posicao propria por criatura (ANIM_LAYOUT em
## scripts/combat/battle_scene.gd); as imagens com esses valores sao as *_v2*,
## geradas por tools/present_batch1_ajuste.gd. Este script nao foi alterado no
## ajuste - as imagens sem _v2 seguem como referencia historica do Lote 1.

const Palette := preload("res://scripts/art/palette.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")
const OUT_DIR := "res://docs/art_v2/presentation"
const GAP := 8
const ZOOM := 2
## Escala real do AnimatedSprite2D no painel: 96 px x 0.6667 = 64 px.
const BATTLE_SCALE := 64
const STATE_ORDER: Array[StringName] = [&"entrance", &"idle", &"attack", &"hit", &"defeat"]
const CREATURES: Array[Dictionary] = [
	{"id": "nerith", "art": preload("res://tools/nerith_art.gd")},
	{"id": "sylvarn", "art": preload("res://tools/sylvarn_art.gd")},
	{"id": "kaedron", "art": preload("res://tools/kaedron_art.gd")},
	{"id": "thalassor", "art": preload("res://tools/thalassor_art.gd")},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for entry: Dictionary in CREATURES:
		_save_idle(entry["id"] as String, entry["art"] as GDScript)
		_save_states(entry["id"] as String, entry["art"] as GDScript)
	_save_lineup()
	_save_lineup_with_varkhan()
	_save_attack_defeat()
	print("Apresentação do Lote 1 gerada em ", OUT_DIR)
	quit(0)


# ------------------------------------------------------------------ imagens

## Quadro da arte sobre o fundo do painel (UI_FILL), ampliado sem suavizacao.
func _tile(image: Image, scale: int) -> Image:
	var out := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	out.blend_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(0, 0))
	if scale != 1:
		out.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return out


## Idle de uma criatura em um quadrado `size` x `size` sobre o painel.
func _art_idle(art: GDScript, size: int) -> Image:
	var idle: int = int(art.anim_index(&"idle"))
	var img: Image = art.frame(idle, int(art.key_frame(idle)))
	var out := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	out.blend_rect(img, Rect2i(0, 0, 96, 96), Vector2i(0, 0))
	if size != 96:
		out.resize(size, size, Image.INTERPOLATE_NEAREST)
	return out


## Idle ampliado 4x (imagem individual de cada criatura).
func _save_idle(id: String, art: GDScript) -> void:
	_save(_grid([[_tile(_art_idle(art, 96), 4)]], 0), "%s_idle.png" % id)


## Tira dos 5 estados em 2x (entrada, idle, ataque, dano, derrota).
func _save_states(id: String, art: GDScript) -> void:
	var column: Array = []
	for anim_name: StringName in STATE_ORDER:
		var index: int = int(art.anim_index(anim_name))
		var img: Image = art.frame(index, int(art.key_frame(index)))
		column.append(_tile(img, ZOOM))
	_save(_grid([column], 6), "%s_states.png" % id)


## As quatro criaturas lado a lado: linha de cima em 2x e linha de baixo na
## escala real do painel de batalha (64 px), para conferir a leitura.
func _save_lineup() -> void:
	var big: Array = []
	for entry: Dictionary in CREATURES:
		big.append(_art_idle(entry["art"] as GDScript, 96 * ZOOM))
	var row_a: Image = _grid([big], GAP)
	var small: Array = []
	for entry: Dictionary in CREATURES:
		small.append(_art_idle(entry["art"] as GDScript, BATTLE_SCALE))
	var row_b: Image = _grid([small], 0)
	var width: int = maxi(row_a.get_width(), row_b.get_width())
	var height: int = row_a.get_height() + GAP * 2 + row_b.get_height()
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	canvas.blit_rect(row_a, Rect2i(0, 0, row_a.get_width(), row_a.get_height()), Vector2i(0, 0))
	canvas.blit_rect(row_b, Rect2i(0, 0, row_b.get_width(), row_b.get_height()),
		Vector2i((width - row_b.get_width()) / 2, row_a.get_height() + GAP * 2))
	_save(canvas, "batch1_lineup.png")


## As quatro + Varkhan (para conferir que compartilham a mesma linguagem).
func _save_lineup_with_varkhan() -> void:
	var tiles: Array = []
	tiles.append(_tile(VarkhanArt.frame(0, 0), ZOOM))
	for entry: Dictionary in CREATURES:
		tiles.append(_art_idle(entry["art"] as GDScript, 96 * ZOOM))
	_save(_grid([tiles], GAP), "batch1_lineup_with_varkhan.png")


## Ataque e derrota de cada criatura em 2x (4 linhas x 2 colunas).
func _save_attack_defeat() -> void:
	var rows: Array = []
	for entry: Dictionary in CREATURES:
		var art: GDScript = entry["art"]
		var attack: int = int(art.anim_index(&"attack"))
		var defeat: int = int(art.anim_index(&"defeat"))
		rows.append([
			_tile(art.frame(attack, int(art.key_frame(attack))), ZOOM),
			_tile(art.frame(defeat, int(art.key_frame(defeat))), ZOOM),
		])
	_save(_grid(rows, GAP), "batch1_attack_defeat_art.png")


# ------------------------------------------------------------------- helpers

## Monta uma grade de imagens do mesmo tamanho com espacamento `gap`.
func _grid(rows: Array, gap: int) -> Image:
	var cols: int = 0
	var cell_w: int = 0
	var cell_h: int = 0
	for row: Array in rows:
		cols = maxi(cols, row.size())
		for img: Image in row:
			cell_w = maxi(cell_w, img.get_width())
			cell_h = maxi(cell_h, img.get_height())
	var width: int = cols * cell_w + maxi(0, cols - 1) * gap
	var height: int = rows.size() * cell_h + maxi(0, rows.size() - 1) * gap
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	for r in rows.size():
		var row: Array = rows[r]
		for c in row.size():
			var img: Image = row[c]
			canvas.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()),
				Vector2i(c * (cell_w + gap), r * (cell_h + gap)))
	return canvas


func _save(image: Image, file_name: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(OUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [file_name, err])
	else:
		print("Apresentação: ", file_name, " (", image.get_width(), "x", image.get_height(), ")")

