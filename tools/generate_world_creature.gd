extends SceneTree
## SpriteFrames das criaturas que andam no mapa (galinheiro e celeiro) a partir
## da folha de quadros art/<id>/<id>_world_sheet.png. Cada linha da folha e' uma
## animacao (ver art_src/pxl/haxe_walk.px.js e terrabell_walk.px.js); de lado a
## criatura olha para a esquerda, o lado direito e' o espelho.
## Uso: godot --headless --path . --script res://tools/generate_world_creature.gd -- haxe terrabell
##      (rode --import antes, para o PNG virar textura)

## Por criatura: tamanho do quadro e animacao -> [linha, colunas, repete, quadros/s].
const CREATURES := {
	"haxe": {"cell": Vector2i(24, 24), "rows": {
		&"walk_down": [0, [0, 1, 2, 3], true, 6.0],
		&"walk_side": [1, [0, 1, 2, 3], true, 6.0],
		&"walk_up": [2, [0, 1, 2, 3], true, 6.0],
		&"flap": [3, [0, 1, 2, 3], true, 8.0],
		&"peck": [4, [0, 1, 2, 3], true, 6.0],
		&"faint": [5, [0, 1, 2, 3], false, 6.0],
		&"sleep": [6, [2], true, 1.0],
	}},
	# "peck" da Terrabell e' pastar (o nome e' o mesmo para RanchLumon).
	"terrabell": {"cell": Vector2i(40, 32), "rows": {
		&"walk_down": [0, [0, 1, 2, 3], true, 5.0],
		&"walk_side": [1, [0, 1, 2, 3, 4, 5, 6], true, 7.0],
		&"walk_up": [2, [0, 1, 2, 3], true, 5.0],
		&"run": [3, [0, 1, 2, 3, 4, 5], true, 10.0],
		&"peck": [4, [0, 1, 2, 3], true, 1.5],
		&"faint": [5, [0, 1, 2, 3], false, 6.0],
		&"sleep": [6, [0], true, 1.0],
	}},
}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var id := String(arg)
		if StringName(id) in LumonArt.FINE:
			print("%s já está em pixel fino: use art_src/lumons/trocar.mjs." % id)
			continue
		var sheet := load("res://art/%s/%s_world_sheet.png" % [id, id]) as Texture2D
		if sheet == null or not CREATURES.has(id):
			push_error("Folha do mapa não encontrada para %s (rode --import)." % id)
			continue
		var cell: Vector2i = CREATURES[id]["cell"]
		var rows: Dictionary = CREATURES[id]["rows"]
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		for anim: StringName in rows:
			var cfg: Array = rows[anim]
			frames.add_animation(anim)
			frames.set_animation_loop(anim, bool(cfg[2]))
			frames.set_animation_speed(anim, float(cfg[3]))
			for col: int in cfg[1]:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(Vector2i(col, int(cfg[0])) * cell, cell)
				frames.add_frame(anim, atlas)
		var path := "res://art/%s/%s_world_frames.tres" % [id, id]
		var err := ResourceSaver.save(frames, path)
		print("Gravado: ", path, " (", err, ")")
	quit(0)
