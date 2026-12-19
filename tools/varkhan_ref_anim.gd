extends RefCounted
## Animacoes do Varkhan desenhado a partir da arte de referencia do usuario
## (art_src/pxl/ref/varkhan_ref.webp, convertida em pixel art por
## art_src/pxl/varkhan_ref.px.js). Quatro poses estaticas viram as mesmas
## 5 animacoes / 30 quadros de antes (VarkhanArt.ANIMATIONS), em dois lados:
##   front  vista de frente, olhando para a esquerda: adversario (sem espelhar);
##   back   vista de costas: criatura do jogador.
## Quadros 96x96 (as poses tem ate' 80 px), pes na linha FEET_ROW. Os efeitos
## (respiracao, investida, flash, recuo, afundar, surgir em pontilhado) so'
## deslocam, recortam ou trocam pixels por cores da propria pose, entao a
## folha usa exatamente as 16 cores da conversao. Alfa sempre 0 ou 1 (PX-02).
##
## Para refazer as poses: node <pxl>/bin/pxl.js build art_src/pxl/varkhan_ref.px.js --out art_src/pxl/outref

const VarkhanArt := preload("res://tools/varkhan_art.gd")

const FRAME_SIZE := 96
const FEET_ROW := 88
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const POSE_DIR := "res://art_src/pxl/outref/sprites/"
const SIDES := {
	&"front": {"sheet": "res://art/varkhan/varkhan_sheet.png", "frames": "res://art/varkhan/varkhan_frames.tres"},
	&"back": {"sheet": "res://art/varkhan/varkhan_back_sheet.png", "frames": "res://art/varkhan/varkhan_back_frames.tres"},
}
const PREVIEW_DIR := "res://tools/_preview/"
## Retrato da tela de escolha de inicial: a pose de frente, no tamanho real.
const PORTRAIT_PATH := "res://art/varkhan/varkhan_portrait.png"
const ANIMATIONS: Array[Dictionary] = VarkhanArt.ANIMATIONS
## Linhas acima desta distancia dos pes "respiram" (sobem 1 px).
const BREATH_FROM_FEET := 14

static var _poses: Dictionary = {}


## Folha inteira de um lado: 8 colunas x 5 linhas de quadros, na ordem de ANIMATIONS.
static func sheet(side: StringName) -> Image:
	var img := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	for index in ANIMATIONS.size():
		var info: Dictionary = ANIMATIONS[index]
		for f in int(info["frames"]):
			img.blit_rect(frame(side, String(info["name"]), f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE),
				Vector2i(f * FRAME_SIZE, int(info["row"]) * FRAME_SIZE))
	return img


## Uma animacao lado a lado (previas).
static func strip(side: StringName, index: int) -> Image:
	var info: Dictionary = ANIMATIONS[index]
	var count: int = int(info["frames"])
	var img := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	for f in count:
		img.blit_rect(frame(side, String(info["name"]), f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return img


## Um quadro 96x96. `toward` e' a direcao do adversario: -1 (esquerda) na
## frente, +1 (direita) nas costas.
static func frame(side: StringName, anim: String, f: int) -> Image:
	var base: String = "vk_front" if side == &"front" else "vk_back"
	var toward: int = -1 if side == &"front" else 1
	match anim:
		"idle":
			var breath: Array[int] = [0, 0, 1, 1, 1, 0]
			return _place(_breathe(_pose(base), breath[f]), 0, 0)
		"attack":
			var lunge: String = "vk_attack" if side == &"front" else base
			var dx: Array[int] = [0, -1, 2, 5, 7, 5, 2, 0]
			var dy: Array[int] = [0, 1, 1, -2, -1, 0, 0, 0]
			var pose: String = lunge if f >= 2 and f <= 5 else base
			var img: Image = _pose(pose)
			if f == 1:
				img = _breathe(img, -1)   # agacha antes do bote
			return _place(img, dx[f] * toward, dy[f])
		"hit":
			var recoil: Array[int] = [2, 4, 2, 0]
			var img: Image = _pose(base)
			if f <= 1:
				img = _flash(img, f == 0)
			return _place(img, -recoil[f] * toward, 0)
		"defeat":
			var sink: Array[int] = [0, 0, 3, 8, 16, 30]
			var pose: String = "vk_sit" if side == &"front" else base
			var img: Image = _pose(pose)
			if f == 1:
				img = _breathe(img, -1)
			if f >= 4:
				img = _dither(img, 2 if f == 4 else 3)
			return _place(img, 0, -sink[f], true)
		"entrance":
			var img: Image = _pose(base)
			var steps: Array[int] = [3, 2, 1, 0, 0, 0]
			var hop: Array[int] = [0, 0, 0, 3, 1, 0]
			if steps[f] > 0:
				img = _dither(img, steps[f])
			return _place(img, 0, hop[f])
	return Image.create_empty(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)


## Pose de frente inteira (retrato da escolha de inicial), alfa 0/1.
static func portrait() -> Image:
	var pose: Image = _pose("vk_front")
	return _place_tight(pose)


static func _place_tight(pose: Image) -> Image:
	var out: Image = pose.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var c: Color = out.get_pixel(x, y)
			out.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= 0.5 else Color(0, 0, 0, 0))
	return out


# ------------------------------------------------------------------ poses

static func _pose(pose_name: String) -> Image:
	if not _poses.has(pose_name):
		var path: String = ProjectSettings.globalize_path(POSE_DIR + pose_name + ".png")
		var img := Image.load_from_file(path)
		if img == null:
			push_error("Pose nao encontrada: %s (rode o build do pxl)" % path)
			img = Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.convert(Image.FORMAT_RGBA8)
		_poses[pose_name] = img
	return (_poses[pose_name] as Image).duplicate() as Image


## Cola a pose no quadro: centrada na horizontal, pes em FEET_ROW, deslocada
## por (dx, dy) (dy > 0 = sobe). `clip_feet` corta o que afundar abaixo do chao.
static func _place(pose: Image, dx: int, dy: int, clip_feet: bool = false) -> Image:
	var out := Image.create_empty(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	var ox: int = (FRAME_SIZE - pose.get_width()) / 2 + dx
	var oy: int = FEET_ROW - pose.get_height() - dy
	for y in pose.get_height():
		var ty: int = oy + y
		if ty < 0 or ty >= FRAME_SIZE or (clip_feet and ty >= FEET_ROW):
			continue
		for x in pose.get_width():
			var tx: int = ox + x
			if tx < 0 or tx >= FRAME_SIZE:
				continue
			var c: Color = pose.get_pixel(x, y)
			if c.a >= 0.5:
				c.a = 1.0
				out.set_pixel(tx, ty, c)
	return out


## Respiracao: as linhas acima de BREATH_FROM_FEET sobem `amount` px (negativo
## desce), e a linha de corte se estica para nao abrir buraco.
static func _breathe(pose: Image, amount: int) -> Image:
	if amount == 0:
		return pose
	var out: Image = pose.duplicate() as Image
	var split: int = pose.get_height() - BREATH_FROM_FEET
	for y in split:
		var sy: int = clampi(y + amount, 0, pose.get_height() - 1)
		for x in pose.get_width():
			out.set_pixel(x, y, pose.get_pixel(x, mini(sy, split)))
	return out


## Flash de impacto: troca cada pixel pela cor mais clara da propria pose
## (`full`) ou so' os pixels de cima/esquerda de cada area (meio flash).
static func _flash(pose: Image, full: bool) -> Image:
	var lightest := Color(0, 0, 0, 1)
	for y in pose.get_height():
		for x in pose.get_width():
			var c: Color = pose.get_pixel(x, y)
			if c.a >= 0.5 and c.get_luminance() > lightest.get_luminance():
				lightest = c
	var out: Image = pose.duplicate() as Image
	for y in pose.get_height():
		for x in pose.get_width():
			if pose.get_pixel(x, y).a < 0.5:
				continue
			if full or (x + y) % 2 == 0:
				out.set_pixel(x, y, lightest)
	return out


## Pontilhado para surgir/sumir: `level` 1..3 apaga 1/4, 1/2 ou 3/4 dos pixels
## (padrao Bayer 2x2), sem alfa parcial.
static func _dither(pose: Image, level: int) -> Image:
	var order := [[0, 2], [3, 1]]
	var out: Image = pose.duplicate() as Image
	for y in pose.get_height():
		for x in pose.get_width():
			if int(order[y % 2][x % 2]) < level:
				out.set_pixel(x, y, Color(0, 0, 0, 0))
	return out
