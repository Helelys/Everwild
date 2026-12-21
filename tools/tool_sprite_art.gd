extends RefCounted
## Sprites das ferramentas a partir da imagem do usuario (2026-12-22,
## art_src/pxl/ref/tools/tools_ref.webp): enxada, picareta, foice, machado e
## regador. Cada uma e' desenhada em qualquer angulo e tamanho, direto da
## imagem grande, e cada pixel vira uma cor da paleta (aco ou madeira). O
## contorno da imagem nao e' copiado: quem chama passa um contorno de 1 px.

const Palette := preload("res://scripts/art/palette.gd")
const REF_PATH := "res://art_src/pxl/ref/tools/tools_ref.webp"

## box: recorte na imagem; from/to: eixo do cabo (do pe' a' cabeca); grip: onde
## as maos seguram; tip: ponta da lamina (rastro) ou bico do regador.
const SOURCES := {
	&"hoe": {"box": Rect2i(1040, 28, 215, 160), "from": Vector2(1070, 160), "to": Vector2(1166, 62),
		"grip": Vector2(1092, 137), "tip": Vector2(1225, 112)},
	&"pickaxe": {"box": Rect2i(540, 220, 204, 178), "from": Vector2(570, 370), "to": Vector2(680, 252),
		"grip": Vector2(594, 344), "tip": Vector2(715, 300)},
	&"sickle": {"box": Rect2i(44, 420, 196, 164), "from": Vector2(72, 560), "to": Vector2(120, 490),
		"grip": Vector2(86, 540), "tip": Vector2(220, 480)},
	&"axe": {"box": Rect2i(22, 624, 212, 172), "from": Vector2(50, 770), "to": Vector2(156, 650),
		"grip": Vector2(76, 742), "tip": Vector2(205, 690)},
	&"watering_can": {"box": Rect2i(300, 826, 182, 162), "from": Vector2(0, 0), "to": Vector2(1, 0),
		"grip": Vector2(410, 872), "tip": Vector2(462, 950)},
}
## Pixels da imagem por pixel do jogo, com a ferramenta na mao.
const HAND_SCALE := {&"hoe": 11.5, &"pickaxe": 12.0, &"sickle": 12.5, &"axe": 12.0, &"watering_can": 12.5}
const STEEL: Array[Color] = [Palette.CLIFF_DARK, Palette.CLIFF_MID, Palette.CLIFF_LIGHT, Palette.ROCK_LIGHT,
	Palette.TITLE_SNOW]
const WOOD: Array[Color] = [Palette.TRUNK_DARK, Palette.BARK_BROWN, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_LIGHT]
## Brilho (V) a partir do qual comeca cada tom seguinte da rampa.
const STEEL_STEPS: Array[float] = [0.36, 0.49, 0.62, 0.78]
const WOOD_STEPS: Array[float] = [0.36, 0.50, 0.66]
## Abaixo disto o pixel da imagem e' contorno.
const OUTLINE_V := 0.24
const SAMPLES := 6
## Parte do pixel que precisa estar coberta para ele aparecer.
const COVERAGE := 0.42
## Nos icones o cabo fino precisa de menos cobertura para nao falhar.
const ICON_COVERAGE := 0.3
const ICON_SIZE := 16

static var _ref: Image


## Desenha `tool` com a mao em `hand` e o cabo apontando para `angle` (graus; 0 =
## direita, 90 = baixo). Sem `flip` a lamina fica no lado horario do cabo.
## `stretch` encurta o cabo (perspectiva). O regador gira inteiro.
static func draw(img: Image, tool: StringName, hand: Vector2, angle: float, flip: bool, stretch: float = 1.0) -> void:
	var source: Dictionary = SOURCES[tool]
	_draw(img, source, hand, angle, flip, stretch, HAND_SCALE[tool], source["grip"], COVERAGE)


## Ponto da ferramenta (ponta da lamina ou bico) no quadro.
static func tip_at(tool: StringName, hand: Vector2, angle: float, flip: bool, stretch: float = 1.0) -> Vector2:
	var source: Dictionary = SOURCES[tool]
	var axis: Vector2 = ((source["to"] as Vector2) - (source["from"] as Vector2)).normalized()
	var offset: Vector2 = ((source["tip"] as Vector2) - (source["grip"] as Vector2)) / float(HAND_SCALE[tool])
	var dir := Vector2.from_angle(deg_to_rad(angle))
	var side := dir.orthogonal() * (1.0 if flip else -1.0)
	return hand + dir * offset.dot(axis) * stretch + side * offset.dot(-axis.orthogonal())


## Icone 16x16 (mochila, bau e barra), com contorno.
static func icon(tool: StringName) -> Image:
	var img := Image.create_empty(ICON_SIZE, ICON_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var source: Dictionary = SOURCES[tool]
	var used := _used_rect(source["box"])
	var axis: Vector2 = ((source["to"] as Vector2) - (source["from"] as Vector2)).normalized()
	_draw(img, source, Vector2(ICON_SIZE, ICON_SIZE) * 0.5 - Vector2(0.5, 0.5), rad_to_deg(axis.angle()), false, 1.0,
		float(maxi(used.size.x, used.size.y)) / (ICON_SIZE - 2.0), Vector2(used.get_center()), ICON_COVERAGE)
	return img


static func _draw(img: Image, source: Dictionary, at: Vector2, angle: float, flip: bool, stretch: float,
		px: float, anchor: Vector2, coverage: float) -> void:
	var ref := _reference()
	var box: Rect2i = source["box"]
	var axis: Vector2 = ((source["to"] as Vector2) - (source["from"] as Vector2)).normalized()
	var normal := -axis.orthogonal()
	var dir := Vector2.from_angle(deg_to_rad(angle))
	var side := dir.orthogonal() * (1.0 if flip else -1.0)
	for y in img.get_height():
		for x in img.get_width():
			var steel := 0
			var wood := 0
			var steel_v := 0.0
			var wood_v := 0.0
			for k in SAMPLES * SAMPLES:
				var sub := Vector2(k % SAMPLES, floori(float(k) / SAMPLES)) + Vector2(0.5, 0.5)
				var q := Vector2(x, y) - Vector2(0.5, 0.5) + sub / SAMPLES - at
				var s := Vector2i(anchor + (axis * (q.dot(dir) / stretch) + normal * q.dot(side)) * px)
				if not box.has_point(s):
					continue
				var c := ref.get_pixelv(s)
				if c.a < 0.6 or c.v < OUTLINE_V:
					continue
				if c.r > c.b * 1.15:
					wood += 1
					wood_v += c.v
				else:
					steel += 1
					steel_v += c.v
			if steel + wood < coverage * SAMPLES * SAMPLES:
				continue
			img.set_pixel(x, y, _tone(WOOD, WOOD_STEPS, wood_v / wood) if wood > steel \
				else _tone(STEEL, STEEL_STEPS, steel_v / steel))


static func _tone(ramp: Array[Color], steps: Array[float], value: float) -> Color:
	var i := 0
	while i < steps.size() and value >= steps[i]:
		i += 1
	return ramp[i]


static func _used_rect(box: Rect2i) -> Rect2i:
	var ref := _reference()
	var out := Rect2i()
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var c := ref.get_pixel(x, y)
			if c.a >= 0.6 and c.v >= OUTLINE_V:
				var p := Rect2i(x, y, 1, 1)
				out = out.merge(p) if out.has_area() else p
	return out


static func _reference() -> Image:
	if _ref == null:
		_ref = Image.load_from_file(ProjectSettings.globalize_path(REF_PATH))
		_ref.convert(Image.FORMAT_RGBA8)
	return _ref
