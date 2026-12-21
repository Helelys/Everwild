extends RefCounted
## Golpe de ferramenta do protagonista com o corpo inteiro (2026-12-20).
##
## Quadros de 32x40 (o corpo de 16x24 de tools/player_art.gd fica em (8, 8),
## com espaco para a ferramenta acima da cabeca e no chao a frente). Quatro
## tempos por golpe, como nos jogos de fazenda: prepara (agacha e leva a
## ferramenta para tras), alto (estica o corpo com a ferramenta acima da
## cabeca), golpe (inclina para a frente e a ferramenta desce ate' o alvo) e
## recupera. Machadinho e picareta: 2 ferramentas x 4 direcoes = 8 linhas.
## So' cores da paleta (as do corpo e as da ferramenta). Deterministico.

const Palette := preload("res://scripts/art/palette.gd")
const PlayerArt := preload("res://tools/player_art.gd")

const FRAME_SIZE := Vector2i(32, 40)
const BODY_AT := Vector2i(8, 8)
const FRAMES := 5
const TOOLS: Array[StringName] = [&"axe", &"pickaxe", &"watering_can"]
const DIRECTIONS: Array[String] = ["down", "left", "right", "up"]
const SHEET_PATH := "res://assets/characters/player/player_swing_sheet.png"
## Duracao relativa de cada tempo (prepara, alto, golpe, recupera).
## Pronto, puxa para tras, alto (segura um instante), impacto (segura) e volta.
const FRAME_DURATIONS: Array[float] = [0.7, 0.9, 1.5, 1.3, 1.2]
## Quadros por segundo base; Player ajusta speed_scale para a duracao do golpe.
const FPS := 10.0
## Quadro em que a ferramenta acerta o alvo.
const IMPACT_FRAME := 3

## Poses por direcao (frente/costas/lado esquerdo; o direito e' o espelho).
## Pesquisa (2026-12-20): antecipacao forte (a ferramenta vai bem para tras e
## segura no alto), impacto com o corpo afundando e inclinando, a cabeca do
## machado paralela ao chao no golpe de lado, um rastro claro do arco no
## impacto e um quadro de recuperacao.
## dx/dy: deslocamento do tronco e da cabeca; hand: onde as maos seguram o
## cabo; tip: ponta da ferramenta; tool_over / arms_over: ferramenta e bracos
## por cima da cabeca (mais perto da camera); smear: controle da curva do
## rastro (do alto ate' o impacto); stride: passada no perfil.
const POSES := {
	"down": [
		{"dx": 0, "dy": 0, "hand": Vector2i(17, 24), "tip": Vector2i(19, 31), "tool_over": true, "arms_over": true},
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 11), "tip": Vector2i(22, 5), "tool_over": false, "arms_over": true},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 5), "tip": Vector2i(25, 2), "tool_over": false, "arms_over": true},
		{"dx": 0, "dy": 2, "hand": Vector2i(16, 25), "tip": Vector2i(16, 37), "tool_over": true, "arms_over": true,
			"smear": Vector2i(4, 14)},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 23), "tip": Vector2i(18, 32), "tool_over": true, "arms_over": true},
	],
	"up": [
		{"dx": 0, "dy": 0, "hand": Vector2i(20, 24), "tip": Vector2i(23, 31), "tool_over": true, "arms_over": true},
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 9), "tip": Vector2i(23, 19), "tool_over": true, "arms_over": true},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 6), "tip": Vector2i(24, 17), "tool_over": true, "arms_over": true},
		{"dx": 0, "dy": 2, "hand": Vector2i(15, 11), "tip": Vector2i(7, 3), "tool_over": false, "arms_over": false,
			"smear": Vector2i(29, 0)},
		{"dx": 0, "dy": 1, "hand": Vector2i(15, 12), "tip": Vector2i(9, 4), "tool_over": false, "arms_over": false},
	],
	"left": [
		{"dx": 0, "dy": 0, "hand": Vector2i(13, 25), "tip": Vector2i(7, 30), "tool_over": true, "arms_over": true},
		{"dx": 1, "dy": 0, "hand": Vector2i(18, 14), "tip": Vector2i(25, 9), "tool_over": false, "arms_over": true},
		{"dx": 2, "dy": -1, "hand": Vector2i(19, 7), "tip": Vector2i(28, 3), "tool_over": false, "arms_over": true},
		{"dx": -2, "dy": 1, "hand": Vector2i(8, 24), "tip": Vector2i(1, 32), "tool_over": true, "arms_over": true,
			"smear": Vector2i(-1, 0), "stride": -1},
		{"dx": -1, "dy": 1, "hand": Vector2i(9, 25), "tip": Vector2i(3, 34), "tool_over": true, "arms_over": true,
			"stride": -1},
	],
}
## Machadinho de lado: no impacto o cabo fica na horizontal, na altura do
## tronco da arvore, com a cabeca paralela ao chao (a picareta desce ate' a
## pedra no chao, como nas poses acima).
const AXE_SIDE := {
	3: {"dx": -2, "dy": 1, "hand": Vector2i(8, 21), "tip": Vector2i(0, 21), "tool_over": true, "arms_over": true,
		"smear": Vector2i(2, -4), "stride": -1},
	4: {"dx": -1, "dy": 1, "hand": Vector2i(10, 22), "tip": Vector2i(2, 24), "tool_over": true, "arms_over": true,
		"stride": -1},
}


## Folha 160x320: colunas = tempos, linhas = ferramenta x direcao.
static func build_sheet() -> Image:
	var sheet := Image.create_empty(FRAME_SIZE.x * FRAMES, FRAME_SIZE.y * TOOLS.size() * DIRECTIONS.size(),
			false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			for f in FRAMES:
				var frame := build_frame(TOOLS[t], DIRECTIONS[d], f)
				sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE),
						Vector2i(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y))
	return sheet


## Nome da animacao no SpriteFrames: "axe_down", "pickaxe_left"...
static func animation_name(tool: StringName, direction: String) -> StringName:
	return StringName("%s_%s" % [tool, direction])


## Acrescenta as 8 animacoes de golpe ao SpriteFrames do protagonista.
static func add_animations(frames: SpriteFrames, sheet: Texture2D) -> void:
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			var anim := animation_name(TOOLS[t], DIRECTIONS[d])
			if frames.has_animation(anim):
				frames.remove_animation(anim)
			frames.add_animation(anim)
			frames.set_animation_speed(anim, FPS)
			frames.set_animation_loop(anim, false)
			for f in FRAMES:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y,
					FRAME_SIZE.x, FRAME_SIZE.y)
				frames.add_frame(anim, atlas, FRAME_DURATIONS[f])


static func build_frame(tool: StringName, direction: String, index: int) -> Image:
	if direction == "right":
		var mirrored := build_frame(tool, "left", index)
		mirrored.flip_x()
		return mirrored
	if tool == &"watering_can":
		return build_watering_frame(direction, index)
	var pose: Dictionary = POSES[direction][index]
	if tool == &"axe" and direction == "left" and AXE_SIDE.has(index):
		pose = AXE_SIDE[index]
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := PlayerArt.colors()
	var dx: int = pose["dx"]
	var dy: int = pose["dy"]
	var hand: Vector2i = pose["hand"]
	var tip: Vector2i = pose["tip"]
	var body := _body_layers(direction, dx, dy, int(pose.get("stride", 0)))
	var shoulders := _shoulders(direction, dx, dy)
	if not bool(pose["tool_over"]):
		_draw_tool(img, tool, hand, tip)
	if not bool(pose["arms_over"]):
		_draw_arms(img, pal, shoulders, hand)
	_paint(img, pal, body["under"])
	_paint(img, pal, body["head"])
	if bool(pose["arms_over"]):
		_draw_arms(img, pal, shoulders, hand)
	if bool(pose["tool_over"]):
		_draw_tool(img, tool, hand, tip)
	if bool(pose["arms_over"]):
		_draw_hands(img, pal, hand)
	PlayerArt._outline(img, Palette.C_OUTLINE)
	# Rastro do golpe: depois do contorno, para ficar claro e fino.
	if pose.has("smear"):
		var peak: Dictionary = POSES[direction][IMPACT_FRAME - 1]
		_draw_smear(img, peak["tip"], pose["smear"], tip)
	return img


## Rastro claro do arco do golpe (curva do alto ate' o impacto), so' nos
## pixels vazios, mais denso perto do impacto.
static func _draw_smear(img: Image, from: Vector2i, control: Vector2i, to: Vector2i) -> void:
	var steps := 28
	for i in range(4, steps - 1):
		var t := float(i) / float(steps)
		var p := Vector2(from).lerp(Vector2(control), t).lerp(Vector2(control).lerp(Vector2(to), t), t)
		var q := Vector2i(roundi(p.x), roundi(p.y))
		if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height():
			continue
		if img.get_pixelv(q).a > 0.0:
			continue
		if t < 0.45 and i % 2 == 1:
			continue
		img.set_pixelv(q, Palette.TEXT_LIGHT if t > 0.6 else Palette.ROCK_LIGHT)


## Camadas do corpo como listas de [x, y, letra], ja' na posicao do quadro.
static func _body_layers(direction: String, dx: int, dy: int, stride: int) -> Dictionary:
	var under: Array = []
	var head: Array = []
	var ox := BODY_AT.x
	var oy := BODY_AT.y
	if direction == "left":
		_rows(under, PlayerArt.LEG_BACK, ox + 7 - stride, oy + PlayerArt.LEG_TOP, ox + 6 - stride)
		_rows(under, PlayerArt.LEG, ox + 4 + stride, oy + PlayerArt.LEG_TOP, ox + 3 + stride)
		_part(under, PlayerArt.TORSO_SIDE, ox + dx, oy + dy)
		_part(head, PlayerArt.HEAD_SIDE, ox + dx, oy + dy)
	else:
		var front := direction == "down"
		_rows(under, PlayerArt.LEG, ox + 4, oy + PlayerArt.LEG_TOP, ox + 3)
		_rows(under, PlayerArt.LEG, ox + 9, oy + PlayerArt.LEG_TOP, ox + 9)
		_part(under, PlayerArt.TORSO_FRONT if front else PlayerArt.TORSO_BACK, ox + dx, oy + dy)
		_part(head, PlayerArt.HEAD_FRONT if front else PlayerArt.HEAD_BACK, ox + dx, oy + dy)
	return {"under": under, "head": head, "over_head": []}


static func _shoulders(direction: String, dx: int, dy: int) -> Array[Vector2i]:
	var y := BODY_AT.y + PlayerArt.ARM_TOP + dy
	if direction == "left":
		return [Vector2i(BODY_AT.x + 7 + dx, y)]
	return [Vector2i(BODY_AT.x + 4 + dx, y), Vector2i(BODY_AT.x + 11 + dx, y)]


static func _part(out: Array, part: Array, x: int, y: int) -> void:
	var rows: Array = part[1]
	for i in rows.size():
		var line: String = rows[i]
		for j in line.length():
			if line[j] != ".":
				out.append([x + j, y + int(part[0]) + i, line[j]])


## Perna (3 colunas e a sola de 4, como em player_art._stamp_leg).
static func _rows(out: Array, leg: Array, x: int, y: int, sole_x: int) -> void:
	for i in leg.size():
		var line: String = leg[i]
		var lx: int = sole_x if line.length() == 4 else x
		for j in line.length():
			if line[j] != ".":
				out.append([lx + j, y + i, line[j]])


static func _paint(img: Image, pal: Dictionary, pixels: Array) -> void:
	for p: Array in pixels:
		_put(img, pal[p[2]], p[0], p[1])


static func _put(img: Image, color: Color, x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, color)


## Linha de pixels (Bresenham) de a ate' b.
static func _line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	var d := b - a
	var steps := maxi(absi(d.x), absi(d.y))
	if steps == 0:
		points.append(a)
		return points
	for i in steps + 1:
		var t := float(i) / float(steps)
		points.append(Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t))))
	return points


## Bracos: manga vermelha perto do ombro e pele ate' as maos, 2 px de largura.
## De frente e de costas, com as maos acima da cabeca, o braco sobe por fora
## da cabeca (cotovelo aberto) antes de fechar nas maos.
static func _draw_arms(img: Image, pal: Dictionary, shoulders: Array[Vector2i], hand: Vector2i) -> void:
	var middle := (shoulders[0].x + shoulders[-1].x) / 2.0
	for s in shoulders:
		var points: Array[Vector2i] = []
		if shoulders.size() == 2 and hand.y < s.y - 6:
			var out := -3 if s.x < middle else 3
			var elbow := Vector2i(s.x + out, hand.y + 6)
			points = _line(s, elbow)
			points.append_array(_line(elbow, hand).slice(1))
		else:
			points = _line(s, hand)
		for i in points.size():
			var key := "R" if i < 2 else ("S" if i % 3 != 2 else "s")
			var p := points[i]
			_put(img, pal[key], p.x, p.y)
			_put(img, pal["r" if key == "R" else "s"], p.x + 1, p.y)


static func _draw_hands(img: Image, pal: Dictionary, hand: Vector2i) -> void:
	for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		_put(img, pal["S" if o.y == 0 else "s"], hand.x + o.x, hand.y + o.y)


## Cabo de madeira da mao ate' a ponta e a cabeca de metal na ponta,
## perpendicular ao cabo (machadinho: lamina larga de um lado; picareta:
## bico dos dois lados).
static func _draw_tool(img: Image, tool: StringName, hand: Vector2i, tip: Vector2i) -> void:
	var points := _line(hand, tip)
	for i in points.size():
		var p := points[i]
		_put(img, Palette.WOOD_LIGHT if i % 2 == 0 else Palette.WOOD_MID, p.x, p.y)
	var dir := Vector2(tip - hand).normalized()
	var side := Vector2(-dir.y, dir.x)
	if tool == &"pickaxe":
		for k in range(-4, 5):
			var q := Vector2(tip) + side * k - dir * absf(k) * 0.35
			var c: Color = Palette.ROCK_LIGHT if k < 0 else Palette.ROCK_MID
			_put(img, c, roundi(q.x), roundi(q.y))
			_put(img, Palette.ROCK_DARK, roundi(q.x - dir.x), roundi(q.y - dir.y))
	else:
		for along in range(-1, 2):
			for k in range(1, 5):
				var q := Vector2(tip) + side * k - dir * along
				var c: Color = Palette.TEXT_LIGHT if k == 4 else (Palette.ROCK_LIGHT if along < 0 else Palette.ROCK_MID)
				_put(img, c, roundi(q.x), roundi(q.y))
		_put(img, Palette.ROCK_DARK, tip.x, tip.y)


# --- Regador (2026-12-20) --------------------------------------------------
## Referencias (jogos de fazenda em pixel art): o regador e' segurado na
## frente do corpo, levantado e inclinado devagar; a agua sai pelo bico em
## gotas e vira um fio que cai em arco ate' o chao, onde respinga. O corpo
## acompanha: se inclina para a frente ao derramar e volta no fim.
## Por tempo: hand (onde as maos seguram a alca), tilt (0 = bico para cima,
## 1 = bico para baixo), water (0 nada, 1 primeiras gotas, 2 fio ate' o chao,
## 3 ultimas gotas), can_over (regador na frente da cabeca).
const WATER_POSES := {
	"left": [
		{"dx": 0, "dy": 0, "hand": Vector2i(13, 23), "tilt": 0.0, "water": 0, "can_over": true},
		{"dx": -1, "dy": -1, "hand": Vector2i(11, 19), "tilt": 0.15, "water": 0, "can_over": true},
		{"dx": -1, "dy": 0, "hand": Vector2i(10, 20), "tilt": 0.55, "water": 1, "can_over": true},
		{"dx": -2, "dy": 1, "hand": Vector2i(10, 21), "tilt": 0.95, "water": 2, "can_over": true, "stride": -1},
		{"dx": -1, "dy": 1, "hand": Vector2i(11, 21), "tilt": 0.7, "water": 3, "can_over": true, "stride": -1},
	],
	"down": [
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 25), "tilt": 0.0, "water": 0, "can_over": true},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 23), "tilt": 0.15, "water": 0, "can_over": true},
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 24), "tilt": 0.55, "water": 1, "can_over": true},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 25), "tilt": 0.95, "water": 2, "can_over": true},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 25), "tilt": 0.7, "water": 3, "can_over": true},
	],
	"up": [
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 13), "tilt": 0.0, "water": 0, "can_over": false},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 9), "tilt": 0.15, "water": 0, "can_over": false},
		{"dx": 0, "dy": 0, "hand": Vector2i(16, 8), "tilt": 0.55, "water": 1, "can_over": false},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 8), "tilt": 0.95, "water": 2, "can_over": false},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 9), "tilt": 0.7, "water": 3, "can_over": false},
	],
}
## Para onde o regador aponta e onde a agua toca o chao, por direcao.
const WATER_FORWARD := {"left": Vector2(-1, 0), "down": Vector2(0, 1), "up": Vector2(0, -1)}
const WATER_GROUND_Y := {"left": 36, "down": 38, "up": 1}


static func build_watering_frame(direction: String, index: int) -> Image:
	var pose: Dictionary = WATER_POSES[direction][index]
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := PlayerArt.colors()
	var dx: int = pose["dx"]
	var dy: int = pose["dy"]
	var hand: Vector2i = pose["hand"]
	var body := _body_layers(direction, dx, dy, int(pose.get("stride", 0)))
	var shoulders := _shoulders(direction, dx, dy)
	var spout := Vector2i.ZERO
	if not bool(pose["can_over"]):
		spout = _draw_can(img, direction, hand, float(pose["tilt"]))
		_draw_arms(img, pal, shoulders, hand)
	_paint(img, pal, body["under"])
	_paint(img, pal, body["head"])
	if bool(pose["can_over"]):
		_draw_arms(img, pal, shoulders, hand)
		spout = _draw_can(img, direction, hand, float(pose["tilt"]))
		_draw_hands(img, pal, hand)
	PlayerArt._outline(img, Palette.C_OUTLINE)
	# A agua vem depois do contorno: fina, clara e sem borda escura.
	_draw_water(img, direction, spout, int(pose["water"]))
	return img


## Regador de cobre como um mini-sprite (h alca, L luz, C cobre, d sombra) com
## a alca nas maos; o bico sai do corpo e gira de "para cima" (tilt 0) a "para
## baixo" (tilt 1). Devolve onde a agua sai do bico.
const CAN_SIDE := ["...hhh.", "..h...h", ".LLLLLd", ".LCCCCd", ".CCCCCd", ".CCCCdd", "..dddd."]
const CAN_FRONT := ["..hhh..", ".h...h.", ".LLLLL.", ".LCCCd.", ".CCCCd.", "..ddd.."]


static func _draw_can(img: Image, direction: String, hand: Vector2i, tilt: float) -> Vector2i:
	var rows: Array = CAN_SIDE if direction == "left" else CAN_FRONT
	var handle := Vector2i(4, 0) if direction == "left" else Vector2i(3, 0)
	var origin := hand - handle - Vector2i(0, 1)
	var colors := {"h": Palette.CARROT_DARK, "L": Palette.CARROT_LIGHT, "C": Palette.CARROT_DARK,
		"d": Palette.WOOD_SHADE}
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if colors.has(row[x]):
				_put(img, colors[row[x]], origin.x + x, origin.y + y)
	# Bico: de lado sai da frente do corpo; de frente/costas, de um lado.
	var start: Vector2
	var up: Vector2
	var down: Vector2
	match direction:
		"left":
			start = Vector2(origin) + Vector2(0, 3)
			up = Vector2(-0.8, -0.7)
			down = Vector2(-0.5, 0.9)
		"down":
			start = Vector2(origin) + Vector2(0, 3)
			up = Vector2(-0.8, -0.5)
			down = Vector2(-0.3, 1.0)
		_:
			start = Vector2(origin) + Vector2(6, 2)
			up = Vector2(0.8, -0.3)
			down = Vector2(0.3, -1.0)
	var dir := up.lerp(down, tilt).normalized()
	var tip := start
	for k in 4:
		tip = start + dir * k
		_put(img, Palette.CARROT_LIGHT if k % 2 == 0 else Palette.CARROT_DARK, roundi(tip.x), roundi(tip.y))
	# Crivo do bico, mais claro.
	_put(img, Palette.ROCK_LIGHT, roundi(tip.x), roundi(tip.y))
	return Vector2i(roundi(tip.x + dir.x), roundi(tip.y + dir.y))


## Agua saindo do bico: 1 = primeiras gotas, 2 = fio em arco ate' o chao com
## respingo, 3 = ultimas gotas caindo e o respingo se abrindo.
static func _draw_water(img: Image, direction: String, spout: Vector2i, stage: int) -> void:
	if stage == 0:
		return
	var ground := Vector2(maxi(1, spout.x - (2 if direction == "left" else 0)), WATER_GROUND_Y[direction])
	var from := Vector2(spout)
	var steps := 14
	for i in steps + 1:
		var t := float(i) / float(steps)
		var p := from.lerp(ground, t)
		# Arco: a agua sai para a frente e cai acelerando.
		if direction == "left":
			p.x = lerpf(from.x, ground.x, sqrt(t))
		var q := Vector2i(roundi(p.x), roundi(p.y))
		var draw := false
		match stage:
			1:
				draw = i in [1, 3, 6]
			2:
				draw = true
			3:
				draw = i in [9, 12]
		if draw and q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() \
				and img.get_pixelv(q).a == 0.0:
			img.set_pixelv(q, Palette.WET_GLINT if i % 3 == 0 else Palette.ELEM_WATER)
	if stage >= 2:
		var g := Vector2i(roundi(ground.x), roundi(ground.y))
		var spread := 2 if stage == 2 else 3
		for o: Vector2i in [Vector2i(-spread, 0), Vector2i(spread, 0), Vector2i(-1, -1), Vector2i(1, -1)]:
			var q := g + o
			if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a == 0.0:
				img.set_pixelv(q, Palette.WET_GLINT)
