extends SceneTree
## Icones 16x16 das ferramentas (2026-12-20): machado, picareta e regador.
## Usados na mochila, no bau e na barra de equipamentos. So' cores da paleta.
##   godot --headless --path . --script res://tools/generate_tool_icons.gd

const Palette := preload("res://scripts/art/palette.gd")

## Machado: cabo de madeira na diagonal (w/W), lamina de metal (L claro, M
## meio, D sombra) com o fio claro (E). k = contorno.
const AXE := [
	"................",
	"......kkk.......",
	".....kELLk......",
	"....kELMMDk.....",
	"....kEMMMDk.....",
	".....kLMDWk.....",
	"......kkWwk.....",
	".......kWwk.....",
	"......kWwk......",
	".....kWwk.......",
	"....kWwk........",
	"...kWwk.........",
	"..kWwk..........",
	"..kwk...........",
	"...k............",
	"................",
]
## Picareta: bico curvo dos dois lados e cabo descendo.
const PICKAXE := [
	"................",
	"...kkk....kkk...",
	"..kLLMk..kMMDk..",
	"..kLMMMkkMMMDk..",
	"...kkMMMMMMDk...",
	".....kkMWDkk....",
	"......kWwk......",
	"......kWwk......",
	"......kWwk......",
	"......kWwk......",
	"......kWwk......",
	"......kWwk......",
	"......kWwk......",
	"......kwwk......",
	".......kk.......",
	"................",
]
## Regador: corpo de cobre (C claro, c meio, d sombra), alca em cima,
## bico longo para a direita com a rosa (R) e uma gota (A).
const WATERING_CAN := [
	"................",
	"................",
	"....kkkk........",
	"...kc..ck.......",
	"..kkkkkkkk...kk.",
	"..kCCCCccdk.kRk.",
	"..kCCcccccdkkRk.",
	"..kCcccccccdk.k.",
	"..kCcAAAcccdk...",
	"..kCcccccccdk.A.",
	"..kCccccccddk...",
	"..kcccccdddk..A.",
	"...kkkkkkkk.....",
	"................",
	"................",
	"................",
]


func _initialize() -> void:
	var metal := {"k": Palette.INK_DARK, "E": Palette.PETAL_WHITE, "L": Palette.ROCK_LIGHT,
		"M": Palette.ROCK_MID, "D": Palette.ROCK_DARK, "W": Palette.WOOD_LIGHT, "w": Palette.WOOD_SHADE}
	_write(AXE, metal, "res://assets/items/axe.png")
	_write(PICKAXE, metal, "res://assets/items/pickaxe.png")
	_write(WATERING_CAN, {"k": Palette.INK_DARK, "C": Palette.CARROT_LIGHT, "c": Palette.CARROT_DARK,
		"d": Palette.WOOD_SHADE, "R": Palette.ROCK_LIGHT, "A": Palette.ELEM_WATER}, "res://assets/items/watering_can.png")
	quit()


func _write(rows: Array, colors: Dictionary, out_path: String) -> void:
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if colors.has(row[x]):
				img.set_pixel(x, y, colors[row[x]])
	img.save_png(ProjectSettings.globalize_path(out_path))
	print("Icone: ", out_path)
