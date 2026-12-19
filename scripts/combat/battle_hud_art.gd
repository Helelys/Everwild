class_name BattleHudArt
extends RefCounted
## Pecas visuais da HUD de batalha (somente visual, nada de regra):
## - InfoPlate: placa escura de canto chanfrado para nome, elemento e vida;
## - CommandPlate: painel de comandos angular do canto de baixo a direita, com
##   linhas douradas sob cada opcao e um losango decorativo na borda;
## - round_portrait(): retrato redondo da criatura (recorte da cabeca do quadro
##   idle, mascara circular de pixels, aro dourado), voltado para o centro.
## Desenho em retangulos de 1 px (pixel art, sem antialias) e so' tokens da paleta.

const Palette := preload("res://scripts/art/palette.gd")


static func _r(item: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	if w > 0 and h > 0:
		item.draw_rect(Rect2(x, y, w, h), color)


## Placa de informacoes: chanfro no canto de fora (lado do retrato fica reto).
class InfoPlate:
	extends Control

	## true = chanfro a direita (placa do jogador); false = a esquerda (adversario).
	var cut_right: bool = true
	const CUT := 8

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := int(size.x)
		var h := int(size.y)
		for y in h:
			var inset: int = maxi(0, CUT - y) if not cut_right else maxi(0, y - (h - CUT))
			var x0: int = inset if not cut_right else 0
			var x1: int = w if not cut_right else w - inset
			var color: Color = Palette.UI_FILL
			if y == 0 or y == h - 1:
				color = Palette.INK_DARK
			elif y == 1:
				color = Palette.GOLD_SHADE
			BattleHudArt._r(self, x0, y, x1 - x0, 1, color)
			BattleHudArt._r(self, x0, y, 1, 1, Palette.INK_DARK)
			BattleHudArt._r(self, x1 - 1, y, 1, 1, Palette.INK_DARK)


## Painel de comandos: chanfro grande no alto a esquerda, borda dourada dupla,
## linhas sob as opcoes (rows_y) e um losango na borda direita.
class CommandPlate:
	extends Control

	var rows_y: Array[float] = []
	const CUT := 16

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := int(size.x)
		var h := int(size.y)
		for y in h:
			var x0: int = maxi(0, CUT - y)
			var color: Color = Palette.UI_SLOT_BG
			if y == 0 or y == h - 1:
				color = Palette.INK_DARK
			elif y == 2:
				color = Palette.GOLD_SHADE
			BattleHudArt._r(self, x0, y, w - x0, 1, color)
			BattleHudArt._r(self, x0, y, 1, 1, Palette.INK_DARK)
			if y > 2 and y < h - 2:
				BattleHudArt._r(self, x0 + 2, y, 1, 1, Palette.GOLD_SHADE)
			BattleHudArt._r(self, w - 1, y, 1, 1, Palette.INK_DARK)
		for ry: float in rows_y:
			var lx: float = maxf(float(CUT), 10.0)
			BattleHudArt._r(self, lx, ry, w - lx - 26, 1, Palette.GOLD)
			BattleHudArt._r(self, lx, ry + 1, w - lx - 30, 1, Palette.WOOD_SHADE)
		# Losango decorativo na borda direita, a meia altura.
		var cx: int = w - 13
		var cy: int = int(h * 0.5)
		for k in 6:
			BattleHudArt._r(self, cx - k, cy - 5 + k, 1, 1, Palette.GOLD)
			BattleHudArt._r(self, cx + k, cy - 5 + k, 1, 1, Palette.GOLD)
			BattleHudArt._r(self, cx - k, cy + 5 - k, 1, 1, Palette.GOLD)
			BattleHudArt._r(self, cx + k, cy + 5 - k, 1, 1, Palette.GOLD)
		BattleHudArt._r(self, cx - 1, cy - 1, 3, 3, Palette.GOLD_BRIGHT)


## Centro padrao do recorte: meio da largura usada, 26 px abaixo do topo (a
## cabeca das criaturas chibi fica ali).
static func default_focus(source: Texture2D) -> Vector2i:
	if source == null:
		return Vector2i.ZERO
	var img: Image = source.get_image()
	if img.is_compressed():
		img.decompress()
	var used: Rect2i = img.get_used_rect()
	return Vector2i(used.position.x + int(used.size.x * 0.5), used.position.y + 26)


## Retrato redondo (diametro `diameter`) recortado em volta de `focus` (o rosto,
## em pixels do quadro). `mirror` espelha o recorte (o mesmo flip_h do sprite em
## campo), para o rosto apontar para o centro da tela.
static func round_portrait(source: Texture2D, diameter: int, background: Color, mirror: bool,
		focus: Vector2i) -> Texture2D:
	var out := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	out.fill(Color.TRANSPARENT)
	var src: Image = source.get_image() if source != null else null
	var r: float = float(diameter) * 0.5
	var inner: float = r - 2.0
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
			if d > r:
				continue
			if d > r - 1.0:
				out.set_pixel(x, y, Palette.INK_DARK)
				continue
			if d > inner:
				out.set_pixel(x, y, Palette.GOLD)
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
