extends RefCounted
## Animacoes das criaturas desenhadas a partir das artes de referencia do
## usuario (art_src/pxl/ref/), convertidas em pixel art pelo pxl
## (art_src/pxl/<id>_ref.px.js). Quatro poses estaticas por criatura (frente,
## costas, ataque, derrota) viram as 5 animacoes / 30 quadros de sempre
## (VarkhanArt.ANIMATIONS), em dois lados:
##   front  vista de frente, olhando para a esquerda: adversario (sem espelhar);
##   back   vista de costas: criatura do jogador.
## Os efeitos (respiracao, investida, flash, recuo, afundar, surgir em
## pontilhado) so' deslocam, recortam ou trocam pixels por cores da propria
## pose, entao cada folha usa exatamente as 16 cores da conversao. Alfa sempre
## 0 ou 1 (PX-02).
##
## Para refazer as poses de uma criatura:
##   node <pxl>/bin/pxl.js build art_src/pxl/<id>_ref.px.js --out art_src/pxl/out_<id>

const VarkhanArt := preload("res://tools/varkhan_art.gd")

const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const PREVIEW_DIR := "res://tools/_preview/"
const ANIMATIONS: Array[Dictionary] = VarkhanArt.ANIMATIONS
## Linhas acima desta distancia dos pes "respiram" (sobem 1 px).
const BREATH_FROM_FEET := 14

## Por criatura: pasta das poses, prefixo dos arquivos, quadro, linha dos pes
## e ajuste horizontal da pose de ataque (o golpe sai do lado esquerdo).
const CREATURES := {
	&"varkhan": {"poses": "res://art_src/pxl/outref/sprites/", "prefix": "vk_",
		"frame": 96, "feet": 88, "attack_dx": 0},
	&"nerith": {"poses": "res://art_src/pxl/out_nerith/sprites/", "prefix": "ne_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"sylvarn": {"poses": "res://art_src/pxl/out_sylvarn/sprites/", "prefix": "sy_",
		"frame": 128, "feet": 120, "attack_dx": -6},
	&"kaedron": {"poses": "res://art_src/pxl/out_kaedron/sprites/", "prefix": "ka_",
		"frame": 96, "feet": 88, "attack_dx": -4},
	&"caldrak": {"poses": "res://art_src/pxl/out_caldrak/sprites/", "prefix": "cd_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"verdaryn": {"poses": "res://art_src/pxl/out_verdaryn/sprites/", "prefix": "vd_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"elarion": {"poses": "res://art_src/pxl/out_elarion/sprites/", "prefix": "el_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"morvane": {"poses": "res://art_src/pxl/out_morvane/sprites/", "prefix": "mv_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"ravok": {"poses": "res://art_src/pxl/out_ravok/sprites/", "prefix": "rv_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"myrthalis": {"poses": "res://art_src/pxl/out_myrthalis/sprites/", "prefix": "my_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"draeven": {"poses": "res://art_src/pxl/out_draeven/sprites/", "prefix": "dv_",
		"frame": 128, "feet": 120, "attack_dx": -8},
	&"thalassor": {"poses": "res://art_src/pxl/out_thalassor/sprites/", "prefix": "th_",
		"frame": 128, "feet": 120, "attack_dx": -6},
	&"nymbryalis": {"poses": "res://art_src/pxl/out_nymbryalis/sprites/", "prefix": "ny_",
		"frame": 128, "feet": 120, "attack_dx": -6},
	&"zarveth": {"poses": "res://art_src/pxl/out_zarveth/sprites/", "prefix": "zv_",
		"frame": 128, "feet": 120, "attack_dx": -6},
	&"rokthar": {"poses": "res://art_src/pxl/out_rokthar/sprites/", "prefix": "rk_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	&"veydrak": {"poses": "res://art_src/pxl/out_veydrak/sprites/", "prefix": "vy_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	&"draknid": {"poses": "res://art_src/pxl/out_draknid/sprites/", "prefix": "dk_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	# Os tres Lumons de Agua da praia (2026-12-23), tirados da mesma folha.
	&"marinix": {"poses": "res://art_src/pxl/out_marinix/sprites/", "prefix": "mx_",
		"frame": 128, "feet": 120, "attack_dx": -2},
	&"aquarion": {"poses": "res://art_src/pxl/out_aquarion/sprites/", "prefix": "aq_",
		"frame": 128, "feet": 120, "attack_dx": -2},
	&"tidepuff": {"poses": "res://art_src/pxl/out_tidepuff/sprites/", "prefix": "tp_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	# Sylvanin, cervo de Grama da floresta (2026-12-23).
	&"sylvanin": {"poses": "res://art_src/pxl/out_sylvanin/sprites/", "prefix": "sv_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	# Lumon de criacao (galinheiro, fase 7 do roteiro); fora do MonsterCatalog por enquanto.
	&"haxe": {"poses": "res://art_src/pxl/out_haxe/sprites/", "prefix": "hx_",
		"frame": 128, "feet": 120, "attack_dx": -4},
	# Lumon de criacao do celeiro (idem).
	&"terrabell": {"poses": "res://art_src/pxl/out_terrabell/sprites/", "prefix": "tb_",
		"frame": 128, "feet": 120, "attack_dx": -4},
}


static func frame_size(id: StringName) -> int:
	return int(CREATURES[id]["frame"])


static func sheet_path(id: StringName, side: StringName) -> String:
	return "res://art/%s/%s_%ssheet.png" % [id, id, "" if side == &"front" else "back_"]


static func frames_path(id: StringName, side: StringName) -> String:
	return "res://art/%s/%s_%sframes.tres" % [id, id, "" if side == &"front" else "back_"]


## Retrato da tela de escolha de inicial: a pose de frente, no tamanho real.
static func portrait_path(id: StringName) -> String:
	return "res://art/%s/%s_portrait.png" % [id, id]


static var _poses: Dictionary = {}


## Folha inteira de um lado: 8 colunas x 5 linhas de quadros, na ordem de ANIMATIONS.
static func sheet(id: StringName, side: StringName) -> Image:
	var FRAME_SIZE: int = frame_size(id)
	var img := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	for index in ANIMATIONS.size():
		var info: Dictionary = ANIMATIONS[index]
		for f in int(info["frames"]):
			img.blit_rect(frame(id, side, String(info["name"]), f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE),
				Vector2i(f * FRAME_SIZE, int(info["row"]) * FRAME_SIZE))
	return img


## Uma animacao lado a lado (previas).
static func strip(id: StringName, side: StringName, index: int) -> Image:
	var FRAME_SIZE: int = frame_size(id)
	var info: Dictionary = ANIMATIONS[index]
	var count: int = int(info["frames"])
	var img := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	for f in count:
		img.blit_rect(frame(id, side, String(info["name"]), f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return img


## Um quadro (frame_size x frame_size). `toward` e' a direcao do adversario: -1 (esquerda) na
## frente, +1 (direita) nas costas.
static func frame(id: StringName, side: StringName, anim: String, f: int) -> Image:
	var cfg: Dictionary = CREATURES[id]
	var pre: String = String(cfg["prefix"])
	var base: String = pre + ("front" if side == &"front" else "back")
	var toward: int = -1 if side == &"front" else 1
	match anim:
		"idle":
			var breath: Array[int] = [0, 0, 1, 1, 1, 0]
			return _place(cfg, _breathe(_pose(cfg, base), breath[f]), 0, 0)
		"attack":
			var lunge: String = pre + "attack" if side == &"front" else base
			var dx: Array[int] = [0, -1, 2, 5, 7, 5, 2, 0]
			var dy: Array[int] = [0, 1, 1, -2, -1, 0, 0, 0]
			var pose: String = lunge if f >= 2 and f <= 5 else base
			var img: Image = _pose(cfg, pose)
			if f == 1:
				img = _breathe(img, -1)   # agacha antes do bote
			var shift: int = int(cfg["attack_dx"]) if pose != base else 0
			return _place(cfg, img, dx[f] * toward + shift, dy[f])
		"hit":
			var recoil: Array[int] = [2, 4, 2, 0]
			var img: Image = _pose(cfg, base)
			if f <= 1:
				img = _flash(img, f == 0)
			return _place(cfg, img, -recoil[f] * toward, 0)
		"defeat":
			var sink: Array[int] = [0, 0, 3, 8, 16, 30]
			var pose: String = pre + "sit" if side == &"front" else base
			var img: Image = _pose(cfg, pose)
			if f == 1:
				img = _breathe(img, -1)
			if f >= 4:
				img = _dither(img, 2 if f == 4 else 3)
			return _place(cfg, img, 0, -sink[f], true)
		"entrance":
			var img: Image = _pose(cfg, base)
			var steps: Array[int] = [3, 2, 1, 0, 0, 0]
			var hop: Array[int] = [0, 0, 0, 3, 1, 0]
			if steps[f] > 0:
				img = _dither(img, steps[f])
			return _place(cfg, img, 0, hop[f])
	return Image.create_empty(frame_size(id), frame_size(id), false, Image.FORMAT_RGBA8)


## Pose de frente inteira (retrato da escolha de inicial), alfa 0/1.
static func portrait(id: StringName) -> Image:
	var cfg: Dictionary = CREATURES[id]
	var pose: Image = _pose(cfg, String(cfg["prefix"]) + "front")
	return _place_tight(pose)


static func _place_tight(pose: Image) -> Image:
	var out: Image = pose.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var c: Color = out.get_pixel(x, y)
			out.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= 0.5 else Color(0, 0, 0, 0))
	return out


# ------------------------------------------------------------------ poses

static func _pose(cfg: Dictionary, pose_name: String) -> Image:
	if not _poses.has(pose_name):
		var path: String = ProjectSettings.globalize_path(String(cfg["poses"]) + pose_name + ".png")
		var img := Image.load_from_file(path)
		if img == null:
			push_error("Pose não encontrada: %s (rode o build do pxl)" % path)
			img = Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.convert(Image.FORMAT_RGBA8)
		_poses[pose_name] = img
	return (_poses[pose_name] as Image).duplicate() as Image


## Cola a pose no quadro: centrada na horizontal, pes em FEET_ROW, deslocada
## por (dx, dy) (dy > 0 = sobe). `clip_feet` corta o que afundar abaixo do chao.
static func _place(cfg: Dictionary, pose: Image, dx: int, dy: int, clip_feet: bool = false) -> Image:
	var FRAME_SIZE: int = int(cfg["frame"])
	var FEET_ROW: int = int(cfg["feet"])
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
