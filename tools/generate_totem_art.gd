extends SceneTree
## Gera a arte do totem de plantacao e do pacote de sementes (pixel art, so'
## cores de scripts/art/palette.gd):
##   assets/farming/seeds_carrot.png   16x16  pacote de sementes de cenoura
##   assets/farming/farm_totem_icon.png 16x16  icone do totem (mochila)
##   assets/farming/farm_totem.png     16x32  totem fincado no chao (mundo)
## O encaixe do rubi e' desenhado vazio; o brilho do rubi colocado e' feito em
## tempo de jogo (farm_totem.gd) com a cor do elemento.
## Uso: godot --headless --path . --script res://tools/generate_totem_art.gd

const Palette := preload("res://scripts/art/palette.gd")

## Legenda dos mapas de pixels.
var KEYS := {
	"k": Palette.INK_DARK,
	"w": Palette.WOOD_LIGHT, "m": Palette.WOOD_MID, "s": Palette.WOOD_SHADE, "d": Palette.WOOD_DEEP,
	"g": Palette.GOLD, "G": Palette.GOLD_SHADE, "y": Palette.GOLD_BRIGHT,
	"p": Palette.HUD_PAPER_LIGHT, "P": Palette.HUD_PAPER, "q": Palette.HUD_PAPER_SHADE,
	"o": Palette.FLOWER_YELLOW_CENTER, "O": Palette.LITTER_LEAF_RUST,
	"l": Palette.LEAF_LIGHT, "L": Palette.LEAF_MID, "D": Palette.LEAF_DARK, "h": Palette.LEAF_HIGHLIGHT,
	"r": Palette.RUBY_SHADE,
}

const SEEDS := [
	"................",
	"...kkkkkkkkkk...",
	"..kqPPPPPPPPqk..",
	"..kPkkkkkkkkPk..",
	"..kPpppppppqPk..",
	"..kPpphLhppqPk..",
	"..kPppLDlppqPk..",
	"..kPppoOoppqPk..",
	"..kPppoOoppqPk..",
	"..kPpppOoppqPk..",
	"..kPpppOpppqPk..",
	"..kPqqqqqqqqPk..",
	"..kPPPPPPPPPPk..",
	"..kqPPPPPPPPqk..",
	"...kkkkkkkkkk...",
	"................",
]

const TOTEM_ICON := [
	"......lhl.......",
	".....lLhLl......",
	"....kDLlLDk.....",
	"....kkkkkkk.....",
	"....kwmmmsk.....",
	"....kgGkGgk.....",
	"....kwkrksk.....",
	"....kwmkmsk.....",
	"....kgGgGgk.....",
	"....kwmmmsk.....",
	"....kwmmmsk.....",
	"....kwmsmsk.....",
	".....kwmsk......",
	"......kwk.......",
	".......k........",
	"................",
]

const TOTEM := [
	"................",
	"......hlh.......",
	".....lhLhl......",
	"....lLhlLLl.....",
	"...kDLLlLLDk....",
	"...kkDDDDDkk....",
	"...kkkkkkkkk....",
	"...kwwmmmmsk....",
	"...kwmmmmmsk....",
	"...kgyggggGk....",
	"...kwmkkkmsk....",
	"...kwkrrrksk....",
	"...kwkrrrksk....",
	"...kwmkkkmsk....",
	"...kgyggggGk....",
	"...kwmmmmmsk....",
	"...kwmsmmmsk....",
	"...kwmmmsmsk....",
	"...kwmmmmmsk....",
	"...kwsmmmmsk....",
	"...kwmmmsmsk....",
	"...kwmmmmmsk....",
	"...kgyggggGk....",
	"...kwmmmmmsk....",
	"...kwmsmmmsk....",
	"...kwmmmmmsk....",
	"..kkwmmmmmskk...",
	"..kdssssssssk...",
	"..kdddddddddk...",
	"...kkkkkkkkk....",
	"................",
	"................",
]


func _init() -> void:
	_save(SEEDS, "res://assets/farming/seeds_carrot.png")
	_save(TOTEM_ICON, "res://assets/farming/farm_totem_icon.png")
	_save(TOTEM, "res://assets/farming/farm_totem.png")
	quit()


func _save(rows: Array, path: String) -> void:
	var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var key := row[x]
			if KEYS.has(key):
				img.set_pixel(x, y, KEYS[key])
	img.save_png(ProjectSettings.globalize_path(path))
	print("Gerado: ", path, " ", img.get_size())
