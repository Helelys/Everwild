class_name BattleHudArt
extends RefCounted
## Pecas visuais da HUD de batalha (somente visual, nada de regra), em pixel fino:
## - Plate: placa de uma peca do FineBox (nome e vida, mensagens, comandos);
## - Ring: aro de madeira e latao por cima do retrato;
## - round_portrait(): recorte redondo da cabeca do quadro idle, voltado para o centro.

const Palette := preload("res://scripts/art/palette.gd")
## Pixels da tela que o aro cobre em volta do retrato.
const RING_WIDTH := 5.0


## Placa de fundo.
class Plate:
	extends Control

	var piece: StringName = &"plate_dark"

	func _init(piece_name: StringName = &"plate_dark") -> void:
		piece = piece_name
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		FineBox.dress(self)

	func _draw() -> void:
		FineBox.paint(get_canvas_item(), piece, Rect2(Vector2.ZERO, size))


## Aro do retrato.
class Ring:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		FineBox.dress(self)

	func _draw() -> void:
		FineBox.stamp(get_canvas_item(), &"portrait_ring", Vector2.ZERO)


## Centro padrao do recorte: meio da largura usada, 26 px abaixo do topo (a
## cabeca das criaturas chibi fica ali).
static func default_focus(source: Texture2D, density: int = 1) -> Vector2i:
	if source == null:
		return Vector2i.ZERO
	var img: Image = source.get_image()
	if img.is_compressed():
		img.decompress()
	var used: Rect2i = img.get_used_rect()
	return Vector2i(used.position.x + int(used.size.x * 0.5), used.position.y + 26 * density)


## Retrato redondo (diametro `diameter`) recortado em volta de `focus` (o rosto,
## em pixels do quadro). `mirror` espelha o recorte (o mesmo flip_h do sprite em
## campo), para o rosto apontar para o centro da tela. `density`: pixels de arte
## por pixel da tela (2 no pixel fino).
static func round_portrait(source: Texture2D, diameter: int, background: Color, mirror: bool,
		focus: Vector2i, density: int = 1) -> Texture2D:
	diameter *= density
	var out := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	out.fill(Color.TRANSPARENT)
	var src: Image = source.get_image() if source != null else null
	var r: float = float(diameter) * 0.5
	# A beirada fica embaixo do aro.
	var inner: float = r - (RING_WIDTH - 2.0) * density
	var top: int = focus.y - int(r)
	var center_x: int = focus.x
	if src != null:
		if src.is_compressed():
			src.decompress()
		src.convert(Image.FORMAT_RGBA8)
	for y in diameter:
		for x in diameter:
			var dx: float = float(x) + 0.5 - r
			var dy: float = float(y) + 0.5 - r
			var d: float = sqrt(dx * dx + dy * dy)
			if d > inner:
				continue
			var color: Color = background
			if src != null:
				var sx: int = center_x - int(r) + (diameter - 1 - x if mirror else x)
				var sy: int = top + y
				if sx >= 0 and sy >= 0 and sx < src.get_width() and sy < src.get_height():
					var c: Color = src.get_pixel(sx, sy)
					if c.a > 0.5:
						c.a = 1.0
						color = c
			out.set_pixel(x, y, color)
	return ImageTexture.create_from_image(out)
