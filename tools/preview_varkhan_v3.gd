extends SceneTree
## Previas do Varkhan V3 (piloto). Nao toca no jogo: grava so' em docs/art_v3/.
##   godot --headless --path . --script res://tools/preview_varkhan_v3.gd
##
## - varkhan_v3_sheet.png        folha 64x64 nativa (8 x 5 quadros)
## - varkhan_v3_sheet_3x.png     a mesma folha ampliada 3x sobre o fundo do painel
## - varkhan_v3_compare.png      protagonista | Varkhan V2 como aparece na batalha
##                               (96 -> 64, nearest) | Varkhan V3, tudo em 4x
## - varkhan_v3_states.png       entrada, idle, ataque, dano, derrota em 4x

const Art := preload("res://tools/varkhan_v3_art.gd")
const OldArt := preload("res://tools/varkhan_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const OUT_DIR := "res://docs/art_v3/"
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var sheet: Image = Art.sheet()
	_save(sheet, "varkhan_v3_sheet.png")
	_save(_zoom(_on_panel(sheet), 3), "varkhan_v3_sheet_3x.png")
	_save(_compare(), "varkhan_v3_compare.png")
	_save(_states(), "varkhan_v3_states.png")
	_save(_zoom(_on_panel(Art.frame(0, 0)), 8), "varkhan_v3_idle_8x.png")
	quit(0)


func _save(img: Image, name: String) -> void:
	var path: String = ProjectSettings.globalize_path(OUT_DIR + name)
	var err := img.save_png(path)
	print(("Gerado: " if err == OK else "FALHOU: ") + OUT_DIR + name)


func _on_panel(img: Image) -> Image:
	var out := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return out


func _zoom(img: Image, k: int) -> Image:
	var out: Image = img.duplicate()
	out.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return out


func _player_frame() -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	return img.get_region(Rect2i(0, 0, 16, 24))


## Varkhan V2 como a batalha o mostra: 96x96 com escala 0.6667 + nearest.
func _old_as_shown() -> Image:
	var img: Image = OldArt.frame(0, 0)
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	return img


func _compare() -> Image:
	var k := 4
	var pad := 8
	var w: int = 16 + 64 + 64 + pad * 4
	var h: int = 64 + pad * 2
	var base := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	base.fill(Palette.UI_FILL)
	var player: Image = _player_frame()
	base.blend_rect(player, Rect2i(0, 0, 16, 24), Vector2i(pad, pad + 64 - 24 - 6))
	base.blend_rect(_old_as_shown(), Rect2i(0, 0, 64, 64), Vector2i(pad * 2 + 16, pad))
	base.blend_rect(Art.frame(0, 0), Rect2i(0, 0, 64, 64), Vector2i(pad * 3 + 16 + 64, pad))
	return _zoom(base, k)


func _states() -> Image:
	# entrada (ultimo quadro), idle, pico do ataque, dano, derrota (ultimo)
	var picks: Array = [[4, 2], [0, 0], [1, 4], [2, 0], [2, 2], [3, 5]]
	var pad := 4
	var base := Image.create_empty(picks.size() * (64 + pad) + pad, 64 + pad * 2, false, Image.FORMAT_RGBA8)
	base.fill(Palette.UI_FILL)
	for i in picks.size():
		var p: Array = picks[i]
		base.blend_rect(Art.frame(p[0], p[1]), Rect2i(0, 0, 64, 64), Vector2i(pad + i * (64 + pad), pad))
	return _zoom(base, 4)
