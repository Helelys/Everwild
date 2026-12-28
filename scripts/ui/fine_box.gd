@tool
class_name FineBox
extends StyleBox
## Peca dos menus em pixel fino (2026-12-26): caixa de 9 partes com 2 pixels de
## arte por pixel da interface. Serve de StyleBox (botoes, paineis, barras) e de
## pincel para quem desenha em _draw(), com FineBox.paint().
## Rejeitado: StyleBoxTexture, que so' desenha a arte em tamanho 1:1.

const DIR := "res://art/ui/fine/"
const MATERIAL := preload("res://assets/shaders/sharp_icon.tres")
## Pixels da interface por pixel de arte.
const UNIT := 0.5
## Cortes de cada peca, em pixels de arte: [lados, alto, baixo]. As de TILED
## repetem o veio da madeira; nas outras o meio e' liso e estica.
const CUTS := {
	&"frame": [28, 28, 32], &"divider": [14, 0, 0], &"panel_dark": [20, 20, 22], &"plate_paper": [12, 12, 14],
	&"plate_dark": [12, 12, 14], &"hotbar": [20, 8, 8], &"gauge": [6, 6, 6], &"bar_back": [4, 4, 4],
	&"bar_high": [1, 5, 2], &"bar_mid": [1, 5, 2], &"bar_low": [1, 5, 2], &"scroll": [6, 4, 4],
	&"scroll_grab": [6, 3, 3], &"scroll_grab_lit": [6, 3, 3], &"slot": [6, 6, 6],
	&"sunny_frame": [22, 22, 28], &"sunny_frame_brown": [22, 22, 28], &"sunny_header": [4, 4, 10],
	&"sunny_stage": [12, 12, 12], &"swatch": [6, 6, 7],
}
const DEFAULT_CUT := [8, 8, 8]
const TILED: Array[StringName] = [&"frame", &"divider", &"panel_dark", &"plate_paper", &"plate_dark", &"hotbar"]

## Imagens ja' abertas. O RenderingServer guarda so' o RID: sem esta referencia a
## imagem some e a peca sai branca.
static var _textures := {}

@export var piece: StringName
@export var tint := Color.WHITE


static func create(piece_name: StringName, margin := Vector2(2, 1), color := Color.WHITE) -> FineBox:
	var box := FineBox.new()
	box.piece = piece_name
	box.tint = color
	box.content_margin_left = margin.x
	box.content_margin_right = margin.x
	box.content_margin_top = margin.y
	box.content_margin_bottom = margin.y
	return box


static func texture(piece_name: StringName) -> Texture2D:
	if not _textures.has(piece_name):
		_textures[piece_name] = load("%s%s.png" % [DIR, piece_name]) as Texture2D
	return _textures[piece_name]


## Nitidez igual em qualquer tamanho de janela (o mesmo ajuste dos icones).
static func dress(item: CanvasItem) -> void:
	item.material = MATERIAL
	item.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Botao que se desenha sozinho: sem as caixas do tema.
static func bare(button: Button) -> void:
	dress(button)
	button.flat = true
	button.text = ""
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.mouse_entered.connect(button.queue_redraw)
	button.mouse_exited.connect(button.queue_redraw)


## Desenha a peca em `rect` (pixels da interface).
static func paint(canvas: RID, piece_name: StringName, rect: Rect2, color := Color.WHITE) -> void:
	var art := texture(piece_name)
	if art == null or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var cut: Array = CUTS.get(piece_name, DEFAULT_CUT)
	var full := art.get_size()
	var tiled := piece_name in TILED
	var columns := _spans(rect.position.x, rect.size.x, full.x, cut[0], cut[0], tiled)
	var rows := _spans(rect.position.y, rect.size.y, full.y, cut[1], cut[2], tiled)
	for row: Array in rows:
		for column: Array in columns:
			RenderingServer.canvas_item_add_texture_rect_region(canvas, Rect2(column[0], row[0], column[1], row[1]),
				art.get_rid(), Rect2(column[2], row[2], column[3], row[3]), color, false, true)


## Desenha a peca inteira, sem cortes, com o canto em `at`.
static func stamp(canvas: RID, piece_name: StringName, at: Vector2, color := Color.WHITE) -> void:
	var art := texture(piece_name)
	RenderingServer.canvas_item_add_texture_rect_region(canvas, Rect2(at, art.get_size() * UNIT), art.get_rid(),
		Rect2(Vector2.ZERO, art.get_size()), color, false, true)


## Trechos de um eixo: [inicio na tela, tamanho na tela, inicio na arte, tamanho na arte].
static func _spans(start: float, length: float, full: float, head: float, tail: float, tiled: bool) -> Array:
	var spans := []
	# Caixa menor que as duas pontas: as pontas encolhem.
	var squeeze := minf(1.0, length / maxf((head + tail) * UNIT, 0.001))
	head *= squeeze
	tail *= squeeze
	if head > 0.0:
		spans.append([start, head * UNIT, 0.0, head])
	var middle := length - (head + tail) * UNIT
	var art := full - head - tail
	if squeeze < 1.0:
		middle = 0.0
	var at := start + head * UNIT
	while middle > 0.01:
		var step := minf(middle, art * UNIT) if tiled else middle
		spans.append([at, step, head, step / UNIT if tiled else art])
		at += step
		middle -= step
	if tail > 0.0:
		spans.append([start + length - tail * UNIT, tail * UNIT, full - tail, tail])
	return spans


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	paint(to_canvas_item, piece, rect, tint)
