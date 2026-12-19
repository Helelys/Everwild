extends RefCounted
## Montador de animacoes do estilo V5 para as criaturas dos lotes (Lote 1:
## Nerith, Sylvarn, Kaedron; Lote 2: Thalassor, Nymbryalis, Zarveth, Caldrak;
## Lote 3: Verdaryn, Elarion, Morvane, Ravok, Myrthalis, Draeven). Mesmo esquema do Varkhan V5 (tools/varkhan_v5_anim.gd):
## quadro 80x80, corpo 64x64 em (8, 14), pes na linha 72, as mesmas 5
## animacoes / 30 quadros e as mesmas tabelas de pose - so' os efeitos mudam
## com o elemento:
##   agua   -> jato d'agua na entrada, gotas, respingo no golpe, bolhas na derrota
##   planta -> moita de folhas na entrada, folhinhas, folhas no golpe, poeira
##   normal -> nuvem de poeira na entrada, estrelinhas, estrela no golpe, poeira
##   fogo   -> labareda na entrada, fagulhas, faisca no golpe, fumaca
## Cores: PAL de cada criatura (V2) + tokens da paleta. Nenhum hex novo.

const Lot1 := preload("res://tools/lot1_v5_art.gd")
const Lot2 := preload("res://tools/lot2_v5_art.gd")
const Lot3 := preload("res://tools/lot3_v5_art.gd")
const V4 := preload("res://tools/varkhan_v4_art.gd")
const VarkhanAnim := preload("res://tools/varkhan_v5_anim.gd")
const Palette := preload("res://scripts/art/palette.gd")
const NerithArt := preload("res://tools/nerith_art.gd")
const SylvarnArt := preload("res://tools/sylvarn_art.gd")
const KaedronArt := preload("res://tools/kaedron_art.gd")
const ThalassorArt := preload("res://tools/thalassor_art.gd")
const NymbryalisArt := preload("res://tools/nymbryalis_art.gd")
const ZarvethArt := preload("res://tools/zarveth_art.gd")
const CaldrakArt := preload("res://tools/caldrak_art.gd")
const VerdarynArt := preload("res://tools/verdaryn_art.gd")
const ElarionArt := preload("res://tools/elarion_art.gd")
const MorvaneArt := preload("res://tools/morvane_art.gd")
const RavokArt := preload("res://tools/ravok_art.gd")
const MyrthalisArt := preload("res://tools/myrthalis_art.gd")
const DraevenArt := preload("res://tools/draeven_art.gd")

const FRAME_SIZE := VarkhanAnim.FRAME_SIZE
const BODY_OFFSET := VarkhanAnim.BODY_OFFSET
const FEET_ROW := VarkhanAnim.FEET_ROW
const SHEET_COLUMNS := VarkhanAnim.SHEET_COLUMNS
const SHEET_ROWS := VarkhanAnim.SHEET_ROWS
const ANIMATIONS: Array[Dictionary] = VarkhanAnim.ANIMATIONS
const POSES: Array = VarkhanAnim.POSES
const LOT1_IDS: Array[StringName] = [&"nerith", &"sylvarn", &"kaedron"]
const LOT2_IDS: Array[StringName] = [&"thalassor", &"nymbryalis", &"zarveth", &"caldrak"]
const LOT3_IDS: Array[StringName] = [&"verdaryn", &"elarion", &"morvane", &"ravok", &"myrthalis", &"draeven"]
const IDS: Array[StringName] = [&"nerith", &"sylvarn", &"kaedron", &"thalassor", &"nymbryalis", &"zarveth", &"caldrak",
	&"verdaryn", &"elarion", &"morvane", &"ravok", &"myrthalis", &"draeven"]

## Ajustes de pose por criatura (somados por cima da tabela comum):
## o boneco gira a travessa dos bracos no golpe.
const POSE_EXTRA := {
	&"kaedron": {
		"attack": [{"arm": -3.0}, {"arm": -4.0}, {"arm": 2.0}, {"arm": 5.0}, {"arm": 5.0}, {"arm": 3.0}, {"arm": 1.0}, {}],
		"hit": [{"arm": 3.0}, {"arm": 4.0}, {"arm": 2.0}, {"arm": 1.0}],
		"defeat": [{"arm": 2.0}, {"arm": 3.0}, {"arm": 4.0}, {"arm": 5.0}, {"arm": 5.0}, {"arm": 5.0}],
	},
}


static func sheet_path(id: StringName) -> String:
	return "res://art/%s/%s_sheet.png" % [id, id]


static func frames_path(id: StringName) -> String:
	return "res://art/%s/%s_frames.tres" % [id, id]


static func frame_count(index: int) -> int:
	return VarkhanAnim.frame_count(index)


static func frame(id: StringName, index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var fi: int = clampi(frame_index, 0, poses.size() - 1)
	var pose: Dictionary = (poses[fi] as Dictionary).duplicate()
	var extra: Dictionary = POSE_EXTRA.get(id, {})
	var anim_name: String = String(ANIMATIONS[index]["name"])
	if extra.has(anim_name) and fi < (extra[anim_name] as Array).size():
		pose.merge(extra[anim_name][fi], true)
	return draw_frame(id, pose, index * 100 + frame_index)


static func sheet(id: StringName) -> Image:
	var out := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			out.blit_rect(frame(id, a, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, a * FRAME_SIZE))
	return out


static func draw_frame(id: StringName, pose: Dictionary, seed_value: int) -> Image:
	var fx: Dictionary = _fx(id)
	var out := Image.create_empty(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var dx: int = int(pose.get("dx", 0))
	var dy: int = int(pose.get("dy", 0))
	var burst: float = float(pose.get("burst", 0.0))
	if burst > 0.0:
		if fx["burst"] == "dust":
			_dust(out, burst, fx)
		else:
			_blend(out, _plume(Vector2(32, 58), 13.0 * burst, 46.0 * burst, 0.0, fx), BODY_OFFSET)
	if not bool(pose.get("hide", false)):
		var body: Image
		if LOT1_IDS.has(id):
			body = Lot1.draw(id, pose)
		elif LOT2_IDS.has(id):
			body = Lot2.draw(id, pose)
		else:
			body = Lot3.draw(id, pose)
		_flash(body, String(pose.get("heat", "")), fx)
		_blend(out, body, BODY_OFFSET + Vector2i(dx, -dy))
	var impact: float = float(pose.get("impact", 0.0))
	if impact > 0.0:
		var at := Vector2i(BODY_OFFSET.x + dx + 28, BODY_OFFSET.y - dy - 6)
		if fx["burst"] == "dust":
			_star(out, at + Vector2i(30, 34), int(round(4.0 * impact)) + 1, fx)
		else:
			_blend(out, _plume(Vector2(32, 40), 7.0 * impact, 16.0 * impact, 1.6, fx), at)
	_specks(out, int(pose.get("sparks", 0)), seed_value, dx, fx)
	_smoke(out, float(pose.get("smoke", 0.0)), dx, fx)
	return out


# ------------------------------------------------------------ efeitos

## Cores de efeito por criatura.
static func _fx(id: StringName) -> Dictionary:
	match id:
		&"verdaryn":
			var V: Dictionary = VerdarynArt.PAL
			return {"burst": "plume", "plume": [V["deep"], V["dark"], V["light"], V["belly"]],
				"plume_ink": V["outline"], "speck": [V["light"], V["highlight"]],
				"puff": [Palette.DIRT_SHADOW, Palette.DIRT_LIGHT, Palette.SEED], "full": V["belly"],
				"steps": [[V["outline"], V["deep"], V["dark"], V["mid"], V["light"], V["highlight"], V["belly"]],
					[V["soil_deep"], V["soil_dark"], V["soil"], V["soil_light"]]]}
		&"elarion", &"myrthalis":
			var E: Dictionary = ElarionArt.PAL
			var plume: Array = [E["deep"], E["dark"], E["light"], E["belly"]]
			var steps: Array = [[E["outline"], E["deep"], E["dark"], E["mid"], E["light"], E["highlight"], E["belly"]],
				[Palette.GOLD_SHADE, E["gold"], E["gold_hi"], E["accent"]]]
			var full: Color = E["belly"]
			if id == &"myrthalis":
				var M: Dictionary = MyrthalisArt.PAL
				plume = [M["teal_deep"], M["teal_dark"], M["teal_light"], M["belly"]]
				steps = [[M["outline"], M["teal_deep"], M["teal_dark"], M["teal_mid"], M["teal_light"], M["teal_hi"], M["belly"]],
					[M["leaf_deep"], M["leaf_dark"], M["leaf_mid"], M["leaf_light"], M["leaf_hi"]]]
				full = M["belly"]
			return {"burst": "plume", "plume": plume, "plume_ink": Palette.INK_DARK,
				"speck": [plume[2], plume[3]], "puff": [plume[0], plume[1], plume[2]], "full": full,
				"steps": steps}
		&"morvane", &"ravok":
			var steps2: Array = []
			var full2: Color
			if id == &"morvane":
				var Mo: Dictionary = MorvaneArt.PAL
				steps2 = [[Mo["outline"], Mo["deep"], Mo["dark"], Mo["mid"], Mo["light"], Mo["highlight"], Mo["belly"]]]
				full2 = Mo["belly"]
			else:
				var R: Dictionary = RavokArt.PAL
				steps2 = [[R["outline"], R["fur_deep"], R["fur_dark"], R["fur_mid"], R["white_dark"], R["white_mid"], R["white"]],
					[R["bamboo_deep"], R["bamboo_dark"], R["bamboo_mid"], R["bamboo_light"], R["bamboo_hi"]]]
				full2 = R["white"]
			return {"burst": "dust", "speck": [Palette.GOLD, Palette.GOLD_BRIGHT],
				"puff": [Palette.DIRT_SHADOW, Palette.DIRT_LIGHT, Palette.SEED],
				"star": [Palette.GOLD_SHADE, Palette.GOLD_BRIGHT], "full": full2, "steps": steps2}
		&"draeven":
			var D: Dictionary = DraevenArt.PAL
			return {"burst": "plume", "plume": [D["fire_deep"], D["fire_mid"], D["fire_hi"], D["fire_core"]],
				"plume_ink": D["outline"], "speck": [D["fire_light"], D["fire_hi"]],
				"puff": [D["smoke_dark"], D["smoke_mid"], D["smoke_hi"]], "full": D["fire_core"],
				"steps": [[D["steel_deep"], D["steel_dark"], D["steel_mid"], D["steel_light"]],
					[D["smoke_dark"], D["smoke_mid"], D["smoke_light"], D["smoke_hi"]],
					[D["fire_deep"], D["fire_dark"], D["fire_mid"], D["fire_light"], D["fire_hi"], D["fire_core"]]]}
		&"thalassor", &"nymbryalis":
			var W: Dictionary = ThalassorArt.PAL if id == &"thalassor" else NymbryalisArt.PAL
			return {"burst": "plume", "plume": [W["deep"], W["dark"], W["light"], W["belly"]],
				"plume_ink": W["outline"], "speck": [W["light"], W["belly"]],
				"puff": [W["outline"], W["mid"], W["highlight"]], "full": W["belly"],
				"steps": [[W["outline"], W["deep"], W["dark"], W["mid"], W["light"], W["highlight"], W["belly"]]]}
		&"zarveth", &"caldrak":
			var F: Dictionary = ZarvethArt.PAL if id == &"zarveth" else CaldrakArt.PAL
			var steps: Array = [[F["deep"], F["dark"], F["mid"], F["light"], F["highlight"]],
				[F["dull"], F["vein"], F["flame"], F["hot"], F["core"]]]
			if id == &"caldrak":
				steps.append([F["rock_deep"], F["rock_dark"], F["rock_mid"], F["rock_light"]])
				steps.append([Palette.DIRT_SHADOW, Palette.DIRT_DARK, Palette.DIRT_BASE, Palette.DIRT_LIGHT])
			else:
				steps.append([F["light"], F["highlight"], F["ash_hi"]])
			return {"burst": "plume", "plume": [F["dull"], F["vein"], F["hot"], F["core"]],
				"plume_ink": F["outline"], "speck": [F["flame"], F["hot"]],
				"puff": [Palette.ROCK_OUTLINE, Palette.ROCK_MID, Palette.ROCK_LIGHT], "full": F["core"],
				"steps": steps}
		&"nerith":
			var P: Dictionary = NerithArt.PAL
			return {"burst": "plume", "plume": [P["deep"], P["dark"], P["light"], P["white"]],
				"plume_ink": P["outline"], "speck": [P["light"], P["white"]],
				"puff": [P["outline"], P["mid"], P["highlight"]], "full": P["white"],
				"steps": [[P["deep"], P["dark"], P["mid"], P["light"], P["highlight"], P["belly"], P["white"]]]}
		&"sylvarn":
			var S: Dictionary = SylvarnArt.PAL
			return {"burst": "plume", "plume": [Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_HIGHLIGHT, S["highlight"]],
				"plume_ink": S["outline"], "speck": [Palette.LEAF_LIGHT, S["highlight"]],
				"puff": [Palette.ROCK_OUTLINE, Palette.ROCK_MID, Palette.ROCK_LIGHT], "full": S["belly"],
				"steps": [[S["outline"], S["deep"], S["dark"], S["mid"], S["light"], S["highlight"], S["belly"]],
					[Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT]]}
		_:
			var K: Dictionary = KaedronArt.PAL
			return {"burst": "dust", "speck": [Palette.GOLD, Palette.GOLD_BRIGHT],
				"puff": [Palette.DIRT_SHADOW, Palette.DIRT_LIGHT, Palette.SEED],
				"star": [Palette.GOLD_SHADE, Palette.GOLD_BRIGHT], "full": K["belly"],
				"steps": [[K["outline"], K["deep"], K["dark"], K["mid"], K["light"], K["highlight"], K["belly"]],
					[K["target_sh"], K["target"], K["target_hi"]],
					[Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT]]}


static func _blend(dst: Image, src: Image, at: Vector2i) -> void:
	dst.blend_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), at)


## Jato/moita: a mesma silhueta da labareda do Varkhan, pintada na rampa do elemento.
static func _plume(base: Vector2, half_w: float, h: float, bend: float, fx: Dictionary) -> Image:
	var cv = V4.Canvas.new()
	V4.paint_flame(cv, base, half_w, h, bend, {"flame": fx["plume"]})
	V4.outline(cv, fx["plume_ink"])
	return cv.img


## Nuvem de poeira da entrada do boneco (bolas que crescem com `amount`).
static func _dust(img: Image, amount: float, fx: Dictionary) -> void:
	var puffs: Array = [[Vector2(28, 66), 7.0], [Vector2(44, 64), 8.0], [Vector2(36, 54), 9.0],
		[Vector2(22, 56), 5.5], [Vector2(52, 55), 6.0], [Vector2(38, 42), 6.5]]
	for p: Array in puffs:
		_puff(img, p[0], float(p[1]) * amount, fx["puff"])


static func _star(img: Image, c: Vector2i, r: int, fx: Dictionary) -> void:
	var dark: Color = fx["star"][0]
	var light: Color = fx["star"][1]
	for i in range(-r, r + 1):
		_px(img, c.x + i, c.y, light)
		_px(img, c.x, c.y + i, light)
	for i in range(-r / 2, r / 2 + 1):
		_px(img, c.x + i, c.y + i, dark)
		_px(img, c.x + i, c.y - i, dark)
	_px(img, c.x, c.y, light)


static func _flash(img: Image, heat: String, fx: Dictionary) -> void:
	if heat == "":
		return
	var step := {}
	for ramp: Array in fx["steps"]:
		for i in ramp.size() - 1:
			if not step.has(ramp[i]):
				step[ramp[i]] = ramp[i + 1]
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5 or c == Palette.INK_DARK:
				continue
			if heat == "full":
				img.set_pixel(x, y, fx["full"])
			elif step.has(c):
				img.set_pixel(x, y, step[c])


static func _specks(img: Image, count: int, seed_value: int, dx: int, fx: Dictionary) -> void:
	var a: Color = fx["speck"][0]
	var b: Color = fx["speck"][1]
	for i in count:
		var hx: int = VarkhanAnim._hash(i, seed_value, 31)
		var hy: int = VarkhanAnim._hash(i, seed_value, 57)
		var x: int = 4 + (hx % 72)
		var y: int = 6 + (hy % 40)
		if x > 24 + dx and x < 62 + dx and y > 22 and y < 52:
			y = 6 + (hy % 12)
		_px(img, x, y, b)
		if (hx / 7) % 2 == 0:
			_px(img, x - 1, y, a)
			_px(img, x + 1, y, a)
			_px(img, x, y - 1, a)
			_px(img, x, y + 1, a)


static func _smoke(img: Image, amount: float, dx: int, fx: Dictionary) -> void:
	if amount <= 0.0:
		return
	var puffs: Array = [
		[Vector2(18, 40), 3.5], [Vector2(48, 24), 3.0], [Vector2(14, 30), 2.6],
		[Vector2(54, 15), 2.4], [Vector2(22, 20), 2.0], [Vector2(46, 7), 1.8],
	]
	var count: int = clampi(int(ceil(amount * float(puffs.size()))), 1, puffs.size())
	for i in count:
		_puff(img, puffs[i][0] + Vector2(dx, -6.0 * amount), float(puffs[i][1]), fx["puff"])


static func _puff(img: Image, c: Vector2, radius: float, colors: Array) -> void:
	if radius < 1.0:
		return
	var r2: float = radius * radius
	var inner: float = (radius - 1.0) * (radius - 1.0)
	for y in range(int(c.y - radius) - 1, int(c.y + radius) + 2):
		for x in range(int(c.x - radius) - 1, int(c.x + radius) + 2):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var dd: float = d.length_squared()
			if dd > r2:
				continue
			var color: Color = colors[0]
			if dd <= inner:
				color = colors[2] if d.x + d.y < -radius * 0.4 else colors[1]
			_px(img, x, y, color)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)
