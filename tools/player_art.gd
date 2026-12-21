extends RefCounted
## Arte do protagonista (folha 6x5 de quadros 16x24, contrato CH-01..CH-05). A
## quinta linha tem as poses sentadas (baixo, esquerda, direita, cima).
##
## Jovem aventureiro chibi, sem chapeu: cabelo castanho espetado (marca da
## silhueta, CH-02), franja em mechas, olhos de 2 px e bochechas rosadas,
## camiseta vermelha de manga curta, calca jeans, tenis escuros de sola clara e
## uma mochila pequena de couro (alcas na frente, mochila nas costas e no perfil).
## Luz de cima-esquerda (PX-05): realces a esquerda, sombras a direita.
## Estilo de 2026-12-21 (o mesmo da Professora Iara, tools/iara_art.gd): cabelo
## sombreado em faixas (claro em cima a esquerda, escuro embaixo a direita, sem
## pontinhos soltos), olhos de 2 px com a parte de baixo azulada, e borda de luz
## na camiseta e na calca do lado esquerdo.
##
## Desenho por moldes de texto (uma letra = um token da Palette), montados em
## camadas: braco de tras, pernas, tronco, braco da frente e cabeca.
## As poses (POSES) movem o tronco (respiracao/bob), as pernas (passada com pe
## levantado) e os bracos (balanco oposto as pernas). Nenhuma cor nova: so'
## tokens existentes de scripts/art/palette.gd. Deterministico.

const Palette := preload("res://scripts/art/palette.gd")

const FRAME_SIZE := Vector2i(16, 24)
const SHEET_COLUMNS := 6
const SHEET_ROWS := 4
const ROW_DOWN := 0
const ROW_LEFT := 1
const ROW_RIGHT := 2
const ROW_UP := 3
## Linha das poses sentadas (uma coluna por direcao, na ordem das linhas).
const ROW_SIT := 4
## Sentado, o corpo desce estes pixels em relacao aos pes.
const SIT_DROP := 3

## body_dy: tronco/cabeca (+1 desce); stride: -1/+1 passada, 0 pes juntos;
## lift: perna levantada (-1 esquerda/frente, +1 direita/tras, 0 nenhuma);
## arm: balanco do braco (+1 frente/baixo do braco esquerdo).
const POSES: Array[Dictionary] = [
	{"body_dy": 0, "stride": 0, "lift": 0, "arm": 0},   # idle A
	{"body_dy": 1, "stride": 0, "lift": 0, "arm": 0},   # idle B (respira)
	{"body_dy": 0, "stride": -1, "lift": 0, "arm": 1},  # walk A (contato)
	{"body_dy": -1, "stride": 0, "lift": 1, "arm": 0},  # walk B (passagem)
	{"body_dy": 0, "stride": 1, "lift": 0, "arm": -1},  # walk C (contato)
	{"body_dy": -1, "stride": 0, "lift": -1, "arm": 0}, # walk D (passagem)
]

# ------------------------------------------------------------------ moldes
# Cada parte: [linha_inicial, [linhas de 16 caracteres]]. "." = transparente.
# As cabecas comecam na linha 2: no bob da caminhada (body_dy -1) o topo do
# cabelo sobe para a linha 1 e o contorno ainda cabe na linha 0 do quadro.

const HEAD_FRONT := [2, [
	"......HHj.H.....",
	"....HjjHHHHH....",
	"...HjjjHHHHHh...",
	"..HjjHHHHHHHhh..",
	"..HjHSHHSSHHhh..",
	"..HSSSSSSSSShh..",
	"..hSSeSSSSeSSh..",
	"..hSSESSSSESSh..",
	"...SpSSSSSSpS...",
	"....sSSSSSSs....",
]]

const HEAD_BACK := [2, [
	"......HHj.H.....",
	"....HjjHHHHH....",
	"...HjjjHHHHHh...",
	"..HjjHHHHHHHhh..",
	"..HjHHHHHHHhhh..",
	"..HHHHHHHHHhhh..",
	"..hHHHHHHHHhhh..",
	"..hhHHhHHhHhhh..",
	"...Shhhhhhhhs...",
	".....sSSSSs.....",
]]

const TORSO_FRONT := [12, [
	"....FRRssRRr....",
	"....FnRRRRnr....",
	"....RnRRRRnr....",
	"....RRRRRrrr....",
	"....LOOOOOoo....",
	"....LLOOOOOo....",
]]

const TORSO_BACK := [12, [
	"....FRRRRRRr....",
	"....RnnnnnnR....",
	"....RnmmmmnR....",
	"....RnnggnnR....",
	"....LnnnnnmO....",
	"....LOOOOOoo....",
]]

const HEAD_SIDE := [2, [
	"......HHj.H.....",
	"....HjjHHHH.....",
	"...HjjjHHHHHh...",
	".HHjjHHHHHHHh...",
	"..HjSHHSHHHhhh..",
	"..SSSSSSHHHhhh..",
	"..SeSSSSSHHhhh..",
	".SSESSSSSHhhh...",
	"..spSSSSSHhh....",
	"...sSSSSsh......",
]]

const TORSO_SIDE := [12, [
	"....FRRRRrnn....",
	"....FRRRRrnm....",
	"....RRRRRrnm....",
	"....RRRRrrnm....",
	"....LOOOOomm....",
	"....LOOOOo......",
]]

## Perna da frente/costas: 3 colunas, 6 linhas (18..23): calca, tenis e a sola
## clara de 4 colunas (o bico do tenis aponta para sole_x).
const LEG := ["LOo", "LOo", "OOo", "OOo", "kkk", "wwww"]
## Perna de tras no perfil (mais escura).
const LEG_BACK := ["ooo", "ooo", "ooo", "ooo", "kkk", "kkkk"]
## Braco: manga curta (2 linhas) + antebraco e mao.
const ARM_LEFT := ["FR", "Rr", "SS", "Ss"]
const ARM_RIGHT := ["rr", "rr", "Ss", "ss"]
const ARM_BACK := ["rr", "rr", "ss", "ss"]
## Braco da frente no perfil: manga mais escura para separar do peito.
const ARM_SIDE := ["rr", "rr", "SS", "Ss"]

## Pernas dobradas: joelho claro, canela curta e o tenis.
const LEG_SIT := ["LOo", "OOo", "Ooo", "kkk", "wwww"]
const THIGH_SIDE := ["LOOOOOo", "OOOOOoo"]
const SHIN_SIDE := ["OOo", "kkk", "wwww"]

const LEG_TOP := 18
const ARM_TOP := 13

# ---------------------------------------------------------- estilos (2026-12-21)
# Criacao de personagem: 4 penteados e 2 corpos. Cada penteado troca as 3
# cabecas; o corpo 1 (saia-jardineira) troca o tronco, as pernas (pele e meias)
# e acrescenta a barra da saia por cima das coxas. As cores (pele, cabelo,
# camiseta e calca/saia) sao trocadas no jogo por shader (scripts/player/player_look.gd).

const HAIR_IDS := PlayerLook.HAIR_IDS
const BODY_IDS := PlayerLook.BODY_IDS

const HAIRS: Array[Dictionary] = [
	{},  # 0: espetado (HEAD_FRONT/BACK/SIDE)
	{"front": [2, [
		".....HHjjHH.....",
		"....HjjjHHHHh...",
		"...HjjHHHHHHhh..",
		"..HjjHHHHHHHHh..",
		"..HjHSSHHSSHhh..",
		"..HSSSSSSSSSSh..",
		"..HSSeSSSSeSSh..",
		"..HSSESSSSESSh..",
		"..HhSpSSSSpShh..",
		"..Hh.sSSSSs.hh..",
		"..Hh........hh..",
		"..hh........hh..",
		"...h........h...",
]], "back": [2, [
		".....HHjjHH.....",
		"....HjjjHHHHh...",
		"...HjjHHHHHHhh..",
		"..HjjHHHHHHHHh..",
		"..HjHHHHHHHHhh..",
		"..HHHHHHHHHHhh..",
		"..HHHHHHHHHHhh..",
		"..HhHHHHHHHHhh..",
		"..HhHHhHHhHHhh..",
		"..HhhHhhhhhhhh..",
		"..hhhhhhhhhhhh..",
		"...hhhhhhhhhh...",
		"....hh.hh.hh....",
]], "side": [2, [
		"......HHjjH.....",
		"....HjjjHHHH....",
		"...HjjHHHHHHh...",
		"..HjjHHHHHHHhh..",
		"..HjSHHSHHHHhh..",
		"..SSSSSSHHHHhh..",
		"..SeSSSSSHHHhh..",
		".SSESSSSSHHHhh..",
		"..spSSSSSHHhhh..",
		"...sSSSSsHHhhh..",
		".........Hhhh...",
		".........hhhh...",
		"..........hh....",
]]},
	{"front": [2, [
		"......HjjH......",
		"......hHHh......",
		"....HjjHHHHh....",
		"...HjjHHHHHHh...",
		"..HjHSHHHSSHhh..",
		"..HSSSSSSSSShh..",
		"..hSSeSSSSeSSh..",
		"..hSSESSSSESSh..",
		"...SpSSSSSSpS...",
		"....sSSSSSSs....",
]], "back": [2, [
		"......HjjH......",
		"......hHHh......",
		"....HjjHHHHh....",
		"...HjjHHHHHHh...",
		"..HjHHHHHHHHhh..",
		"..HHHHHHHHHHhh..",
		"..hHHHHHHHHHhh..",
		"..hhHHHHHHHhhh..",
		"...Shhhhhhhhs...",
		".....sSSSSs.....",
]], "side": [2, [
		"........HjjH....",
		"........hHHh....",
		"....HjjHHHHh....",
		"...HjjHHHHHHh...",
		"..HjSHHSHHHhhh..",
		"..SSSSSSHHHhhh..",
		"..SeSSSSSHHhhh..",
		".SSESSSSSHhhh...",
		"..spSSSSSHhh....",
		"...sSSSSsh......",
]]},
	{"front": [2, [
		"................",
		".....HHjjHH.....",
		"....HjjjHHHHh...",
		"...HjjHHHHHHhh..",
		"..HjHSHHSSHHhh..",
		"..HSSSSSSSSShh..",
		"..hSSeSSSSeSSh..",
		"..hSSESSSSESSh..",
		"...SpSSSSSSpS...",
		"....sSSSSSSs....",
]], "back": [2, [
		"................",
		".....HHjjHH.....",
		"....HjjjHHHHh...",
		"...HjjHHHHHHhh..",
		"..HjHHHHHHHHhh..",
		"..HHHHHjHHHHhh..",
		"..hHHHhHhHHhhh..",
		"..hhHHHHHHHhhh..",
		"...ShhhHhhhhs...",
		".....sSHhSs.....",
		"......HHh.......",
		"......Hhh.......",
		".......h........",
]], "side": [2, [
		"................",
		".....HHjjH......",
		"....HjjjHHHH....",
		"...HjjHHHHHHh...",
		"..HjSHHSHHHhhh..",
		"..SSSSSSHHHhhhh.",
		"..SeSSSSSHHhhHh.",
		".SSESSSSSHhhhHh.",
		"..spSSSSSHhh.Hh.",
		"...sSSSSsh...Hh.",
		"............hh..",
		"............h...",
]]},
]

const SKIRT_TORSO_FRONT := [12, [
		"....FRRssRRr....",
		"....FLRRRRor....",
		"....RLOOOOor....",
		"....RLOOOOor....",
		"...LLOOOOOooo...",
		"...LOOOOOOOoo...",
]]
const SKIRT_TORSO_BACK := [12, [
		"....FRRRRRRr....",
		"....RnnnnnnR....",
		"....RnmmmmnR....",
		"....RnnggnnR....",
		"...LLnnnnnmoo...",
		"...LOOOOOOOoo...",
]]
const SKIRT_TORSO_SIDE := [12, [
		"....FRRRRrnn....",
		"....FLRRRonm....",
		"....RLOOOonm....",
		"....RLOOOonm....",
		"...LOOOOOomm....",
		"...LOOOOOOo.....",
]]
## Barra da saia (linhas 18..19), por cima das pernas.
const SKIRT_HEM_FRONT := [18, [
		"...LOOOOOOOoo...",
		"...oooooooooo...",
]]
const SKIRT_HEM_SIDE := [18, [
		"...LOOOOOOoo....",
		"...ooooooooo....",
]]
const SKIRT_LEG := ["SSs", "SSs", "SSs", "www", "kkk", "wwww"]
const SKIRT_LEG_BACK := ["sss", "sss", "sss", "sss", "kkk", "kkkk"]
const SKIRT_LEG_SIT := ["LOo", "SSs", "Sss", "kkk", "wwww"]
const SKIRT_SHIN_SIDE := ["SSs", "kkk", "wwww"]

## Estilo em uso por build_sheet/build_frame e pelos golpes (player_swing_art).
static var _hair: int = 0
static var _body: int = 0


static func set_style(hair: int, body: int) -> void:
	_hair = clampi(hair, 0, HAIRS.size() - 1)
	_body = clampi(body, 0, BODY_IDS.size() - 1)


static func get_hair() -> int:
	return _hair


static func get_body() -> int:
	return _body


## Arquivo da folha de um estilo; o padrao (0, 0) e' a folha original.
static func sheet_path(hair: int, body: int, swing: bool = false) -> String:
	return PlayerLook.sheet_path(hair, body, swing)


## direction: "down", "up" ou "left".
static func head(direction: String) -> Array:
	if _hair > 0:
		var key := "front" if direction == "down" else ("back" if direction == "up" else "side")
		return HAIRS[_hair][key]
	return HEAD_FRONT if direction == "down" else (HEAD_BACK if direction == "up" else HEAD_SIDE)


static func torso(direction: String) -> Array:
	if _body == 1:
		return SKIRT_TORSO_FRONT if direction == "down" else (SKIRT_TORSO_BACK if direction == "up" else SKIRT_TORSO_SIDE)
	return TORSO_FRONT if direction == "down" else (TORSO_BACK if direction == "up" else TORSO_SIDE)


## Barra da saia ([] no macacao).
static func hem(direction: String) -> Array:
	if _body != 1:
		return []
	return SKIRT_HEM_SIDE if direction == "left" else SKIRT_HEM_FRONT


static func leg() -> Array:
	return SKIRT_LEG if _body == 1 else LEG


static func leg_back() -> Array:
	return SKIRT_LEG_BACK if _body == 1 else LEG_BACK


static func leg_sit() -> Array:
	return SKIRT_LEG_SIT if _body == 1 else LEG_SIT


static func shin_side() -> Array:
	return SKIRT_SHIN_SIDE if _body == 1 else SHIN_SIDE



static func colors() -> Dictionary:
	return {
		"H": Palette.C_HAIR, "h": Palette.C_HAIR_DARK, "j": Palette.WOOD_LIGHT,
		"S": Palette.C_SKIN, "s": Palette.C_SKIN_SHADE, "e": Palette.C_EYE, "E": Palette.TITLE_MOUNT_FAR,
		"p": Palette.FLOWER_PINK,
		"R": Palette.BERRY, "r": Palette.C_BAND, "F": Palette.SHOP_ROSE,
		"O": Palette.C_OVERALL, "o": Palette.C_OVERALL_SHADE, "L": Palette.C_OVERALL_LIGHT,
		"n": Palette.WOOD_MID, "m": Palette.WOOD_SHADE, "g": Palette.GOLD,
		"k": Palette.C_BOOT_DARK, "w": Palette.TEXT_LIGHT,
	}


## Folha completa 96x120 (6 colunas de pose x 4 direcoes, mais as sentadas).
static func build_sheet() -> Image:
	var sheet := Image.create_empty(FRAME_SIZE.x * SHEET_COLUMNS, FRAME_SIZE.y * (SHEET_ROWS + 1),
			false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in SHEET_ROWS:
		for col in POSES.size():
			var frame := build_frame(row, POSES[col])
			sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE),
					Vector2i(col * FRAME_SIZE.x, row * FRAME_SIZE.y))
		sheet.blit_rect(build_frame(row, {"sit": true}), Rect2i(Vector2i.ZERO, FRAME_SIZE),
				Vector2i(row * FRAME_SIZE.x, ROW_SIT * FRAME_SIZE.y))
	return sheet


static func build_frame(direction: int, pose: Dictionary) -> Image:
	if direction == ROW_RIGHT:
		# Direita = espelho da esquerda (a luz troca de lado, como no V0).
		var mirrored := build_frame(ROW_LEFT, pose)
		mirrored.flip_x()
		return mirrored
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := colors()
	if pose.has("sit"):
		_draw_sitting(img, pal, direction)
	elif direction == ROW_LEFT:
		_draw_side(img, pal, pose)
	else:
		_draw_front_back(img, pal, pose, direction == ROW_DOWN)
	_outline(img, Palette.C_OUTLINE)
	return img


static func _draw_front_back(img: Image, pal: Dictionary, pose: Dictionary, front: bool) -> void:
	var dy: int = pose["body_dy"]
	var lift: int = pose["lift"]
	var stride: int = pose["stride"]
	var arm: int = pose["arm"]
	# Pernas: na passada de frente/costas a perna "de tras" encurta 1 px (o pe
	# sobe); na passagem a perna levantada sobe 1 px.
	var left_up: int = 1 if (lift < 0 or stride > 0) else 0
	var right_up: int = 1 if (lift > 0 or stride < 0) else 0
	var dir := "down" if front else "up"
	_stamp_leg(img, pal, leg(), 4, left_up, 3)
	_stamp_leg(img, pal, leg(), 9, right_up, 9)
	_stamp(img, pal, torso(dir), 0, dy)
	_stamp_hem(img, pal, dir, dy)
	_stamp_rows(img, pal, ARM_LEFT, 2, ARM_TOP + dy + arm)
	_stamp_rows(img, pal, ARM_RIGHT, 12, ARM_TOP + dy - arm)
	_stamp(img, pal, head(dir), 0, dy)


static func _draw_side(img: Image, pal: Dictionary, pose: Dictionary) -> void:
	var dy: int = pose["body_dy"]
	var stride: int = pose["stride"]
	var lift: int = pose["lift"]
	var arm: int = pose["arm"]
	# Passada: -1 = perna da frente adiantada (x-1) e a de tras atrasada (x+1).
	var front_x: int = 4 + stride
	var back_x: int = 7 - stride
	var front_up: int = 1 if lift < 0 else 0
	var back_up: int = 1 if lift > 0 else 0
	_stamp_rows(img, pal, ARM_BACK, 8 + arm, ARM_TOP + dy)
	_stamp_leg(img, pal, leg_back(), back_x, back_up, back_x - 1)
	_stamp_leg(img, pal, leg(), front_x, front_up, front_x - 1)
	_stamp(img, pal, torso("left"), 0, dy)
	_stamp_hem(img, pal, "left", dy)
	_stamp_rows(img, pal, ARM_SIDE, 6 - arm, ARM_TOP + dy)
	_stamp(img, pal, head("left"), 0, dy)


## Sentado: o tronco desce, as coxas vem para a frente e os pes ficam no lugar.
## De costas as pernas nao aparecem (ficam do outro lado).
static func _draw_sitting(img: Image, pal: Dictionary, direction: int) -> void:
	if direction == ROW_LEFT:
		var shin := shin_side()
		_stamp(img, pal, torso("left"), 1, SIT_DROP)
		_stamp_rows(img, pal, THIGH_SIDE, 2, 19)
		_stamp_rows(img, pal, [shin[0], shin[1]], 2, 21)
		_stamp_rows(img, pal, [shin[2]], 1, 23)
		_stamp_rows(img, pal, ARM_SIDE, 6, ARM_TOP + SIT_DROP - 1)
		_stamp(img, pal, head("left"), 1, SIT_DROP)
		return
	var front := direction == ROW_DOWN
	var dir := "down" if front else "up"
	_stamp(img, pal, torso(dir), 0, SIT_DROP)
	if front:
		var sit_leg := leg_sit()
		for i in 2:
			_stamp_rows(img, pal, sit_leg.slice(0, 4), [4, 9][i], 19)
			_stamp_rows(img, pal, sit_leg.slice(4), [3, 9][i], 23)
	_stamp_rows(img, pal, ARM_LEFT, 2, ARM_TOP + SIT_DROP)
	_stamp_rows(img, pal, ARM_RIGHT, 12, ARM_TOP + SIT_DROP)
	_stamp(img, pal, head(dir), 0, SIT_DROP)


## Barra da saia: acompanha o tronco e cobre o alto das pernas.
static func _stamp_hem(img: Image, pal: Dictionary, direction: String, dy: int) -> void:
	var part := hem(direction)
	if not part.is_empty():
		_stamp(img, pal, part, 0, dy)


## Perna de 3 colunas com sola de 4 (o bico do tenis aponta para sole_x).
static func _stamp_leg(img: Image, pal: Dictionary, leg: Array, x: int, up: int, sole_x: int) -> void:
	for i in leg.size():
		var y: int = LEG_TOP + i - up
		var line: String = leg[i]
		var ox: int = sole_x if line.length() == 4 else x
		for j in line.length():
			_put(img, pal, ox + j, y, line[j])


static func _stamp(img: Image, pal: Dictionary, part: Array, dx: int, dy: int) -> void:
	_stamp_rows(img, pal, part[1], dx, int(part[0]) + dy)


static func _stamp_rows(img: Image, pal: Dictionary, rows: Array, x: int, y: int) -> void:
	for i in rows.size():
		var line: String = rows[i]
		for j in line.length():
			_put(img, pal, x + j, y + i, line[j])


static func _put(img: Image, pal: Dictionary, x: int, y: int, key: String) -> void:
	if key == "." or x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, pal[key])


## Contorno externo de 1 px (PX-03) na cor de tinta do personagem.
static func _outline(img: Image, color: Color) -> void:
	var paint: Array[Vector2i] = []
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + o
				if n.x >= 0 and n.y >= 0 and n.x < img.get_width() and n.y < img.get_height() \
						and img.get_pixel(n.x, n.y).a > 0.0:
					paint.append(Vector2i(x, y))
					break
	for p in paint:
		img.set_pixel(p.x, p.y, color)
