extends SceneTree
## Gera a cidade a leste da fazenda em duas fases (as texturas precisam ser
## importadas entre elas):
##   godot --headless --path . --script res://tools/generate_town.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_town.gd -- scenes
## Depois de "scenes" da' para listar so' o que regravar (as outras cenas nao
## mudam): predios (shop, smithy...), "town", "npc", "props" ou um movel.
## "art": PNGs de tools/town_art.gd (predios, moveis, pocao, moradores).
## "scenes": SpriteFrames dos moradores, cena base do morador, cenas dos
## predios e moveis, o mapa da cidade (town.tscn) e os 6 interiores. A venda
## (com a casa do Lauro), a ferraria, o hospital e o Centro de Pesquisa tem salas
## pintadas inteiras (tools/interior_art.gd e civic_art.gd); as casas usam a sala da cabana.
##
## A cidade (64x46 tiles, 2026-12-21) tem a mesma parede de rocha da fazenda, com
## a passagem a oeste nas linhas 20..23 (de frente para a da fazenda). No meio
## fica a praca calcada: fonte, bancos de dois lugares em volta e postes de luz.
## Os predios se espalham ao redor dela, cada um com o seu caminho e a sua porta.
## Os moradores andam entre os pontos de SPOTS (scripts/npc/npc_schedule.gd).

const TownArt := preload("res://tools/town_art.gd")
const InteriorArt := preload("res://tools/interior_art.gd")
const CivicArt := preload("res://tools/civic_art.gd")
const FurnitureShopArt := preload("res://tools/furniture_shop_art.gd")
const TavernArt := preload("res://tools/tavern_art.gd")
const PlazaArt := preload("res://tools/plaza_art.gd")
const CabinArt := preload("res://tools/cabin_art.gd")
const CabinLayout := preload("res://tools/cabin_layout.gd")
const CliffArt := preload("res://tools/cliff_art.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const Palette := preload("res://scripts/art/palette.gd")

const TILE := 16
const SIZE := Vector2i(64, 46)
const TOP_ROWS := 5
const WEST_GAP_ROWS := Vector2i(20, 23)
const SEED := 20261220

const ART_DIR := "res://assets/town/"
## Arte da taverna (tools/generate_tavern.gd), fora de assets/.
const TAVERN_DIR := "res://art/tavern/"
const NPC_DIR := "res://assets/characters/npc/"
const POTION_PNG := "res://assets/items/potion.png"
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const PLAYER_FRAMES := "res://assets/characters/player/player_frames.tres"
const SCENE_DIR := "res://scenes/town/"
const NPC_SCENE := "res://scenes/characters/npc.tscn"
const TOWN_SCENE := "res://scenes/world/regions/town.tscn"
const GROUND_TILESET := "res://assets/environment/ground_tileset.tres"
const DOOR_SCENE := "res://scenes/world/door.tscn"
const GATE_SCENE := "res://scenes/world/region_exit.tscn"
const TREE_SCENE := "res://scenes/world/props/tree.tscn"
const TREE_BIG_SCENE := "res://scenes/world/props/tree_big.tscn"
const BUSH_SCENE := "res://scenes/world/props/bush.tscn"
const BED_SCENE := "res://scenes/world/props/bed.tscn"
const TABLE_SCENE := "res://scenes/world/props/table.tscn"
const FURNITURE_SCENE := "res://scenes/furniture/furniture.tscn"
const FOUNTAIN_FRAMES := 5
const FOUNTAIN_CELL := Vector2i(80, 96)
const LAMP_SCRIPT := "res://scripts/objects/lamp_post.gd"
const RUG_PNG := "res://assets/objects/rug.png"
const CABIN_TILESET := "res://assets/environment/cabin_tileset.tres"

const NPC_SCRIPT := "res://scripts/npc/npc.gd"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"

const TOWN_ID := &"town"
const FARM_ID := &"farm"

## Predios: id, arte, centro da base (px), deslocamento da porta, regiao do
## interior, ponto de saida na cidade, placa (texto, retangulo, cor).
const BUILDINGS: Array = [
	{"id": "Shop", "art": "shop", "base": Vector2(279, 248), "door_x": 25, "region": &"shop",
		"sign": ["VENDA", Rect2(8, -39, 38, 10)]},
	{"id": "Smithy", "art": "smithy", "base": Vector2(882, 296), "door_x": 14, "region": &"smithy",
		"sign": ["FERREIRO", Rect2(-9, -40, 46, 10)]},
	{"id": "Hospital", "art": "hospital", "base": Vector2(512, 208), "door_x": 0, "region": &"hospital",
		"sign": ["HOSPITAL", Rect2(-25, -65, 50, 10)]},
	# Loja de moveis (2026-12-21).
	{"id": "FurnitureShop", "art": "furniture_shop", "base": Vector2(740, 232), "door_x": FurnitureShopArt.DOOR_X,
		"region": &"furniture_shop", "sign": ["MOVEIS", Rect2(0, -40, 40, 9)]},
	# Atelie (2026-12-27): arte so' em pixel fino (art_src/scenery/town_houses.mjs) e cena feita a mao.
	{"id": "Atelier", "art": "atelier", "base": Vector2(920, 614), "door_x": 12, "region": &"atelier",
		"sign": ["ATELIÊ", Rect2(0, -40, 40, 9)]},
	# Marcenaria (2026-12-21): a Dalva reforma a casa do jogador.
	{"id": "Carpentry", "art": "carpentry", "base": Vector2(600, 576), "door_x": 0, "region": &"carpentry",
		"sign": ["MARCENARIA", Rect2(-27, -43, 54, 9)]},
	# Taverna (2026-12-23): receitas do dia e os moradores a noite.
	{"id": "Tavern", "art": "tavern", "base": Vector2(400, 576), "door_x": 0, "region": &"tavern",
		"sign": ["TAVERNA", Rect2(-22, -45, 44, 9)]},
	{"id": "HouseA", "art": "house_a", "base": Vector2(144, 200), "door_x": 0, "region": &"house_a"},
	{"id": "HouseB", "art": "house_b", "base": Vector2(240, 576), "door_x": 0, "region": &"house_b"},
	# A antiga casa do Seu Bento virou o centro de pesquisa (2026-12-20); a
	# regiao continua sendo house_c.
	{"id": "HouseC", "art": "lab", "base": Vector2(784, 528), "door_x": 0, "region": &"house_c",
		"sign": ["PESQUISA", Rect2(-20, -44, 40, 10)]},
]

## Trilhas de terra (tiles): estrada leste-oeste, ramais ate as portas e a praca.
const PATHS: Array[Rect2i] = [
	# Estrada do portao ate a ferraria, passando pela praca.
	Rect2i(0, 21, 24, 2), Rect2i(41, 21, 16, 2),
	# A praca.
	Rect2i(23, 15, 18, 13),
	# Da praca para o sul e a rua de baixo.
	Rect2i(31, 28, 2, 8), Rect2i(14, 36, 36, 2),
	# Da rua de baixo ate' a passagem sul: a estrada da praia (2026-12-22).
	Rect2i(31, 38, 2, 8),
	# Ramais ate as portas.
	Rect2i(8, 12, 2, 9), Rect2i(18, 15, 2, 6), Rect2i(31, 13, 2, 2), Rect2i(46, 14, 2, 7), Rect2i(55, 18, 2, 3),
	Rect2i(48, 33, 2, 3),
	# Trilhas dos jardins, a oeste e a leste.
	Rect2i(6, 23, 2, 5), Rect2i(54, 23, 2, 5),
	# Da rua de baixo ate' o atelie (2026-12-27).
	Rect2i(50, 36, 4, 2), Rect2i(52, 38, 9, 2),
]
const WELL_POSITION := Vector2(400, 652)
const FOUNTAIN_POSITION := Vector2(512, 378)
## Canto do calcamento (tools/plaza_art.gd) na cidade.
const PLAZA_POSITION := Vector2(368, 240)

## Bancos de dois lugares: [movel, posicao, direcao do encosto]. Os da praca
## olham para a fonte.
const BENCHES: Array = [
	[&"bench_red", Vector2(456, 276), 0], [&"bench_red", Vector2(568, 276), 0],
	[&"bench_red", Vector2(456, 434), 2], [&"bench_red", Vector2(568, 434), 2],
	[&"bench_red", Vector2(396, 326), 3], [&"bench_red", Vector2(396, 420), 3],
	[&"bench_red", Vector2(628, 326), 1], [&"bench_red", Vector2(628, 420), 1],
	[&"bench_blue", Vector2(112, 482), 0], [&"bench_blue", Vector2(880, 482), 0],
]
## Postes de luz (no maximo 14: cada desenho aceita 15 luzes no Compatibility).
const LAMPS: Array[Vector2] = [
	Vector2(466, 584), Vector2(400, 272), Vector2(624, 272), Vector2(416, 440), Vector2(608, 440),
	Vector2(80, 334), Vector2(216, 334), Vector2(704, 334), Vector2(824, 334),
	Vector2(494, 520), Vector2(300, 574), Vector2(688, 574), Vector2(80, 470), Vector2(912, 470),
]
## Lugares das rotinas: id -> [posicao, para onde olha].
const SPOTS := {
	&"fountain_north": [Vector2(480, 312), Vector2.DOWN], &"fountain_south": [Vector2(512, 400), Vector2.UP],
	&"fountain_west": [Vector2(462, 364), Vector2.RIGHT], &"fountain_east": [Vector2(562, 364), Vector2.LEFT],
	&"bench_north_left": [Vector2(456, 288), Vector2.DOWN], &"bench_north_right": [Vector2(568, 288), Vector2.DOWN],
	&"bench_south_left": [Vector2(456, 414), Vector2.UP], &"bench_south_right": [Vector2(568, 414), Vector2.UP],
	&"bench_west": [Vector2(416, 318), Vector2.RIGHT], &"bench_east": [Vector2(608, 318), Vector2.LEFT],
	&"shop_front": [Vector2(328, 268), Vector2.LEFT], &"shop_front_2": [Vector2(272, 268), Vector2.UP],
	&"smithy_front": [Vector2(924, 316), Vector2.DOWN], &"smithy_front_2": [Vector2(864, 316), Vector2.UP],
	&"furniture_front": [Vector2(780, 252), Vector2.DOWN], &"furniture_front_2": [Vector2(724, 252), Vector2.UP],
	&"hospital_front": [Vector2(552, 250), Vector2.DOWN],
	&"carpentry_front": [Vector2(644, 594), Vector2.LEFT], &"carpentry_front_2": [Vector2(560, 594), Vector2.RIGHT],
	&"lab_front": [Vector2(816, 548), Vector2.LEFT], &"lab_front_2": [Vector2(752, 548), Vector2.RIGHT],
	&"gate": [Vector2(120, 332), Vector2.LEFT], &"gate_2": [Vector2(120, 380), Vector2.UP],
	&"garden_west": [Vector2(144, 504), Vector2.LEFT], &"garden_east": [Vector2(848, 504), Vector2.RIGHT],
	&"well": [Vector2(400, 668), Vector2.UP],
}
## Jardins (tiles): flores bem mais fechadas que no resto da grama.
const GARDENS: Array[Rect2i] = [Rect2i(3, 28, 11, 6), Rect2i(49, 27, 12, 6), Rect2i(24, 39, 16, 4)]
## Saida de borda oeste (2026-12-20): faixa invisivel colada na borda.
const GATE_POSITION := Vector2(8, 352)
const FROM_FARM_SPAWN := Vector2(88, 344)
## Saida de borda sul (2026-12-22): a estrada da praia.
const BEACH_GATE_POSITION := Vector2(512, 728)
const BEACH_GATE_TRIGGER := Vector2(64, 16)
const FROM_BEACH_SPAWN := Vector2(512, 690)

## Arvores e arbustos soltos (px, pes no chao).
const TREES: Array = [
	["Tree", Vector2(56, 140)], ["Tree", Vector2(224, 128)], ["TreeBig", Vector2(376, 140)], ["Tree", Vector2(424, 196)],
	["Tree", Vector2(616, 180)], ["Tree", Vector2(660, 132)], ["TreeBig", Vector2(832, 148)], ["Tree", Vector2(952, 176)],
	["Tree", Vector2(56, 276)], ["Tree", Vector2(972, 300)], ["Tree", Vector2(808, 268)], ["Tree", Vector2(200, 420)],
	["TreeBig", Vector2(296, 452)], ["Tree", Vector2(56, 420)], ["Tree", Vector2(712, 420)], ["Tree", Vector2(968, 420)],
	["Tree", Vector2(56, 640)], ["TreeBig", Vector2(152, 672)], ["Tree", Vector2(312, 676)], ["Tree", Vector2(680, 660)],
	["TreeBig", Vector2(960, 702)], ["Tree", Vector2(868, 704)],
	["Bush", Vector2(208, 256)], ["Bush", Vector2(348, 252)], ["Bush", Vector2(448, 226)], ["Bush", Vector2(580, 226)],
	["Bush", Vector2(676, 244)], ["Bush", Vector2(944, 312)], ["Bush", Vector2(60, 512)], ["Bush", Vector2(176, 512)],
	["Bush", Vector2(824, 470)], ["Bush", Vector2(936, 512)], ["Bush", Vector2(456, 640)],
	["Bush", Vector2(568, 640)], ["Bush", Vector2(712, 536)],
]

## Moradores: id da folha, nome, regiao da casa, posicao dentro dela, falas,
## servico e estoque. Todos tambem existem na cidade, para a rotina.
const NPCS: Array = [
	{"id": &"lauro", "name": "Seu Lauro", "region": &"shop", "pos": Vector2(72, 80), "range": 46.0,
		"service": &"shop", "title": "Venda do Lauro", "stock": [&"carrot_seeds", &"fertilizer_rich"],
		"lines": ["Bem-vindo a Venda do Lauro!", "Sementes fresquinhas, direto da roca. E adubo forte, para colher mais prata e ouro!",
			"Eu moro ali do lado, passando a porta. Fique a vontade!"]},
	# Ferreiro (2026-12-21): melhora as ferramentas (servico "smith").
	{"id": &"bras", "name": "Mestre Bras", "region": &"smithy", "pos": Vector2(206, 82), "range": 46.0,
		"service": &"smith", "title": "Ferraria do Mestre Bras", "stock": [],
		"lines": ["Opa! Eu sou o Bras, o ferreiro da vila.",
			"Traga o seu machado, a picareta ou o regador que eu deixo melhor do que novo.",
			"Mas preciso de minério, e isso só existe nas cavernas..."]},
	{"id": &"clara", "name": "Enfermeira Clara", "region": &"hospital", "pos": Vector2(176, 82), "range": 46.0,
		"service": &"hospital", "title": "Hospital da Vila", "stock": [&"potion"],
		"lines": ["Olá! Aqui no hospital cuidamos do seu Lumon.",
			"A cura é grátis. As poções ficam a venda para as suas viagens."]},
	# Loja de moveis (2026-12-21): vende o catalogo inteiro (FurnitureCatalog).
	{"id": &"lena", "name": "Moveleira Lena", "region": &"furniture_shop", "pos": Vector2(170, 82), "range": 46.0,
		"service": &"shop", "title": "Móveis da Lena", "stock": "furniture",
		"lines": ["Oi! Eu sou a Lena. Cada cama, mesa e armário daqui sai da minha oficina.",
			"Em casa, clique no móvel para guardar na mochila e clique de novo para colocar.",
			"E o botão direito do mouse gira o móvel. Fique a vontade!"]},
	# Marceneira (2026-12-21): reforma e aumenta a casa (servico "carpenter").
	{"id": &"dalva", "name": "Marceneira Dalva", "region": &"carpentry", "pos": Vector2(176, 82), "range": 46.0,
		"service": &"carpenter", "title": "Marcenaria da Dalva", "stock": [],
		"lines": ["Olá! Eu sou a Dalva, a marceneira da vila.",
			"Sua cabana é charmosa, mas cabe pouca coisa nela, não é?",
			"Eu aumento a sua casa: cômodos novos por dentro e uma fachada caprichada por fora.", "E construo galinheiro e celeiro na sua fazenda: você escolhe o lugar, e fica pronto na manhã seguinte."]},
	{"id": &"rosa", "name": "Dona Rosa", "region": &"house_a", "pos": Vector2(216, 112),
		"lines": ["Bom dia! Eu cuido das flores da praça.",
			"Dizem que de noite aparecem Lumons diferentes na floresta..."]},
	{"id": &"tito", "name": "Tito", "region": &"house_b", "pos": Vector2(216, 112),
		"lines": ["Ei! Você é o novo fazendeiro?", "Leve sempre poções quando for para a floresta. Confia em mim!"]},
	# Pesquisadora: na primeira conversa entrega o Lumon inicial (servico
	# "research"); depois disso usa as falas de `lines_after`.
	{"id": &"iara", "name": "Professora Iara", "region": &"house_c", "pos": Vector2(176, 82), "range": 46.0,
		"service": &"research", "title": "Centro de Pesquisa", "stock": [],
		"lines": ["Ah, você deve ser o novo fazendeiro! Eu sou a Professora Iara.",
			"Eu estudo os Lumons, as criaturas que vivem por aqui.",
			"Ninguém deve andar pelo capim alto sem um Lumon. Tenho quatro filhotes que precisam de um lar.",
			"Escolha um deles para ser o seu parceiro!"],
		"lines_after": ["Como vai o seu Lumon? Cuide bem dele!",
			"Lumons ficam mais fortes a cada batalha. Na floresta, ao sul da fazenda, os da entrada são os mais fracos.",
			"Se tiver um rubi de alma, eu desperto o Lumon que mora nele. Ele vem direto para a sua equipe."]},
	{"id": &"lia", "name": "Lia", "region": &"house_a", "pos": Vector2(112, 128),
		"lines": ["Adoro o barulho da fonte da praça! Dá até para encher o regador nela.",
			"A floresta fica ao sul da sua fazenda. Cuidado no capim alto!"]},
	{"id": &"joca", "name": "Seu Joca", "region": &"house_b", "pos": Vector2(112, 128),
		"lines": ["De noite os postes da praça acendem sozinhos. Fica uma beleza!", "A venda é a do telhado verde.", "O ferreiro é o da chaminé soltando fumaça. E o hospital, o de telhado rosa. Não tem erro!"]},
]

## Taverneiro (2026-12-23): so' existe dentro da taverna, sem rotina.
const KEEPER := {"id": &"nilo", "name": "Taverneiro Nilo", "pos": Vector2(224, 84), "range": 46.0,
	"service": &"tavern", "title": "Receitas do Nilo", "stock": [], "frames": "res://art/tavern/nilo_frames.tres",
	"lines": ["Bem-vindo à taverna! Puxe uma cadeira.",
		"Todo dia eu separo cinco receitas para vender. Amanhã já são outras!",
		"E de noite a vila inteira aparece por aqui."]}

## O que cada morador diz na taverna, no lugar das falas de sempre.
const TAVERN_LINES := {
	&"lauro": ["Ah, sentar depois de um dia inteiro no balcão...", "Mas se precisar de sementes, eu trouxe umas no bolso."],
	&"bras": ["O calor da lareira não é nada perto da minha forja!", "Diga, quer que eu olhe alguma ferramenta?"],
	&"clara": ["Até enfermeira precisa descansar.", "Trouxe a maleta comigo. O seu Lumon está bem?"],
	&"lena": ["Essas cadeiras? Fui eu que fiz! Firmes, não é?", "Se quiser uma igual, a gente conversa aqui mesmo."],
	&"dalva": ["O telhado daqui também é obra minha.", "Está pensando em alguma obra na fazenda?"],
	&"iara": ["Estou contando para a Dalva sobre os Lumons da floresta.", "Trouxe algum rubi de alma para mim?"],
	&"rosa": ["A torta de abóbora do Nilo é uma perdição.", "Colhi flores hoje cedo só para enfeitar as mesas."],
	&"tito": ["Aposto que eu como mais omelete do que a Lia!", "Você viu o tamanho daquele caneco?"],
	&"lia": ["O Tito já perdeu essa aposta três vezes.", "Fica com a gente! Tem lugar sobrando."],
	&"joca": ["Na minha juventude, esta taverna já era assim, cheia de risada.", "A vida é boa quando a gente divide a mesa."],
}

## Faixa do corredor da porta nas salas pintadas: pisar nela sai do predio.
const PAINTED_EXIT_TRIGGER := Vector2(40, 8)

## Moveis das salas pintadas: id -> [colisao (largura, altura), base no chao].
## A colisao fica na base; o resto do movel e' altura.
const ROOM_PROPS := {
	"shop_counter": Vector2(44, 12), "stall_bread": Vector2(28, 10), "stall_fruit": Vector2(28, 10),
	"stall_onion": Vector2(28, 10), "stall_carrot": Vector2(28, 10), "tall_shelf": Vector2(26, 10),
	"low_shelf": Vector2(26, 10), "jar_rack": Vector2(36, 10), "bread_basket": Vector2(18, 8),
	"crate_seeds": Vector2(24, 8), "crate_bottles": Vector2(24, 8), "crate_flowers": Vector2(24, 8),
	"barrels": Vector2(14, 10), "home_bed": Vector2(30, 42), "home_stove": Vector2(28, 14),
	"home_wardrobe": Vector2(26, 10), "home_table": Vector2(40, 12), "home_armchair": Vector2(20, 12),
	"home_bookcase": Vector2(26, 10), "anvil": Vector2(20, 10), "smithy_counter": Vector2(60, 12),
	"quench_barrel": Vector2(18, 10), "crate_coal": Vector2(26, 10), "crate_ore": Vector2(26, 10),
	"grindstone": Vector2(20, 8), "forge": Vector2(54, 16),
	"hospital_counter": Vector2(72, 12), "hospital_bed": Vector2(26, 42), "medicine_cabinet": Vector2(32, 10),
	"hospital_sink": Vector2(26, 10), "healing_cradle": Vector2(38, 12), "waiting_sofa": Vector2(48, 12),
	"waiting_table": Vector2(20, 8), "folding_screen": Vector2(38, 8), "medicine_cart": Vector2(30, 8),
	"lab_counter": Vector2(72, 12), "lab_bookcase": Vector2(56, 10), "lab_incubator": Vector2(32, 12),
	"lab_terrarium": Vector2(44, 12), "lab_nests": Vector2(62, 10), "lab_telescope": Vector2(24, 8),
	"lab_samples": Vector2(36, 10), "furniture_counter": Vector2(72, 12),
	"workbench": Vector2(56, 12), "lumber_rack": Vector2(40, 10),
	"tavern_counter": Vector2(120, 12), "tavern_hearth": Vector2(54, 14), "tavern_table_0": Vector2(30, 10),
	"tavern_table_1": Vector2(30, 10), "tavern_table_2": Vector2(30, 10), "tavern_table_3": Vector2(30, 10),
}
## Paredes do hospital e do Centro de Pesquisa (mesma planta).
const CIVIC_WALLS: Array = [Rect2(16, 16, 320, 48), Rect2(8, 16, 16, 176), Rect2(328, 16, 16, 176),
	Rect2(8, 168, 152, 24), Rect2(192, 168, 152, 24)]
## Salas pintadas: arte, tamanho (tiles), paredes (px), porta, moveis.
const PAINTED_ROOMS := {
	&"shop": {
		"art": "shop_room", "size": Vector2i(28, 12), "exit": Vector2(144, 182), "spawn": Vector2(144, 156),
		"walls": [Rect2(16, 16, 416, 48), Rect2(8, 16, 16, 176), Rect2(424, 16, 16, 176),
			Rect2(8, 168, 120, 24), Rect2(160, 168, 280, 24), Rect2(248, 16, 14, 86), Rect2(248, 142, 14, 30)],
		"props": [["stall_bread", Vector2(126, 78)], ["stall_fruit", Vector2(157, 78)], ["tall_shelf", Vector2(187, 78)],
			["stall_onion", Vector2(217, 78)], ["barrels", Vector2(240, 79)], ["shop_counter", Vector2(72, 104)],
			["low_shelf", Vector2(166, 122)], ["stall_carrot", Vector2(196, 122)], ["jar_rack", Vector2(46, 166)],
			["bread_basket", Vector2(78, 166)], ["crate_seeds", Vector2(178, 166)], ["crate_bottles", Vector2(205, 166)],
			["crate_flowers", Vector2(232, 166)],
			["home_stove", Vector2(282, 80)], ["home_bookcase", Vector2(346, 78)], ["home_wardrobe", Vector2(376, 78)],
			["home_bed", Vector2(407, 104)], ["home_table", Vector2(330, 142)], ["home_armchair", Vector2(404, 160)],
			["plant", Vector2(276, 164)]],
	},
	&"smithy": {
		"art": "smithy_room", "size": Vector2i(20, 12), "exit": Vector2(160, 182), "spawn": Vector2(160, 156),
		"walls": [Rect2(48, 16, 224, 48), Rect2(40, 16, 16, 176), Rect2(264, 16, 16, 176),
			Rect2(40, 168, 104, 24), Rect2(176, 168, 104, 24)],
		"props": [["forge", Vector2(98, 76)], ["quench_barrel", Vector2(140, 80)], ["anvil", Vector2(144, 112)],
			["smithy_counter", Vector2(206, 106)], ["crate_coal", Vector2(74, 112)], ["crate_ore", Vector2(76, 164)],
			["grindstone", Vector2(244, 162)]],
	},
	&"hospital": {
		"art": "hospital_room", "size": Vector2i(22, 12), "exit": Vector2(176, 182), "spawn": Vector2(176, 156),
		"walls": CIVIC_WALLS,
		"props": [["medicine_cabinet", Vector2(43, 80)], ["hospital_sink", Vector2(77, 80)],
			["hospital_counter", Vector2(176, 106)], ["hospital_bed", Vector2(256, 104)],
			["hospital_bed", Vector2(284, 104)], ["hospital_bed", Vector2(312, 104)],
			["healing_cradle", Vector2(72, 126)], ["waiting_sofa", Vector2(52, 166)], ["waiting_table", Vector2(90, 166)],
			["folding_screen", Vector2(246, 144)], ["medicine_cart", Vector2(300, 144)],
			["plant", Vector2(124, 166)], ["plant", Vector2(316, 166)]],
	},
	&"furniture_shop": {
		"art": "furniture_shop_room", "size": Vector2i(22, 12), "exit": Vector2(176, 182), "spawn": Vector2(176, 156),
		"walls": CIVIC_WALLS,
		"props": [["furniture_counter", Vector2(170, 106)], ["plant", Vector2(150, 166)], ["plant", Vector2(202, 166)]],
		# Mostruario: [movel, posicao, direcao].
		"furniture": [[&"bookcase_wood", Vector2(42, 100), 0], [&"bed_double_blue", Vector2(78, 100), 0],
			[&"bed_canopy_cream", Vector2(116, 102), 0], [&"bed_royal", Vector2(236, 102), 0],
			[&"wardrobe_royal", Vector2(274, 100), 0], [&"bed_gold_green", Vector2(308, 100), 0],
			[&"chair_red", Vector2(46, 134), 0], [&"armchair_blue", Vector2(76, 136), 0], [&"stool_green", Vector2(104, 132), 0],
			[&"bench_red", Vector2(60, 162), 0], [&"table_white", Vector2(108, 162), 0],
			[&"throne", Vector2(266, 142), 0], [&"armchair_green", Vector2(230, 140), 0], [&"armchair_cream", Vector2(304, 138), 0],
			[&"bench_blue", Vector2(296, 162), 0], [&"stool_wood", Vector2(240, 162), 0]],
	},
	&"carpentry": {
		"art": "carpentry_room", "size": Vector2i(22, 12), "exit": Vector2(176, 182), "spawn": Vector2(176, 156),
		"walls": CIVIC_WALLS,
		"props": [["lumber_rack", Vector2(50, 80)], ["lumber_rack", Vector2(302, 80)],
			["furniture_counter", Vector2(176, 106)], ["workbench", Vector2(70, 120)], ["workbench", Vector2(282, 120)],
			["barrels", Vector2(240, 166)], ["crate_flowers", Vector2(46, 166)],
			["plant", Vector2(150, 166)], ["plant", Vector2(202, 166)]],
	},
	# Mesas com quatro lugares: tres para os moradores e um de costas para nos.
	&"tavern": {
		"art": "tavern_room", "size": Vector2i(28, 15), "exit": Vector2(224, 230), "spawn": Vector2(224, 204),
		"script": "res://scripts/npc/tavern_interior.gd",
		"walls": [Rect2(16, 16, 416, 48), Rect2(8, 16, 16, 224), Rect2(424, 16, 16, 224),
			Rect2(8, 216, 200, 24), Rect2(240, 216, 200, 24)],
		"props": [["tavern_counter", Vector2(224, 106)], ["tavern_hearth", Vector2(386, 76)],
			["barrels", Vector2(36, 78)], ["barrels", Vector2(53, 78)], ["plant", Vector2(342, 72)],
			["plant", Vector2(196, 212)], ["plant", Vector2(252, 212)],
			["tavern_table_0", Vector2(86, 138)], ["tavern_table_1", Vector2(362, 138)],
			["tavern_table_2", Vector2(86, 202)], ["tavern_table_3", Vector2(362, 202)]],
		"furniture": [[&"chair_wood", Vector2(59, 138), 3], [&"chair_wood", Vector2(113, 138), 1],
			[&"chair_wood", Vector2(86, 120), 0], [&"stool_red", Vector2(86, 152), 2],
			[&"chair_wood", Vector2(335, 138), 3], [&"chair_wood", Vector2(389, 138), 1],
			[&"chair_wood", Vector2(362, 120), 0], [&"stool_red", Vector2(362, 152), 2],
			[&"chair_wood", Vector2(59, 202), 3], [&"chair_wood", Vector2(113, 202), 1],
			[&"chair_wood", Vector2(86, 184), 0], [&"stool_red", Vector2(86, 214), 2],
			[&"chair_wood", Vector2(335, 202), 3], [&"chair_wood", Vector2(389, 202), 1],
			[&"chair_wood", Vector2(362, 184), 0], [&"stool_red", Vector2(362, 214), 2],
			[&"stool_wood", Vector2(178, 124), 2], [&"stool_wood", Vector2(270, 124), 2]],
		# Lugares da rotina: no chao, ao lado de cada cadeira.
		"spots": {&"tavern_01": Vector2(59, 134), &"tavern_02": Vector2(113, 134), &"tavern_03": Vector2(86, 116),
			&"tavern_04": Vector2(335, 134), &"tavern_05": Vector2(389, 134), &"tavern_06": Vector2(362, 116),
			&"tavern_07": Vector2(59, 198), &"tavern_08": Vector2(113, 198),
			&"tavern_09": Vector2(335, 198), &"tavern_10": Vector2(389, 198)},
	},
	&"house_c": {
		"art": "lab_room", "size": Vector2i(22, 12), "exit": Vector2(176, 182), "spawn": Vector2(176, 156),
		"walls": CIVIC_WALLS,
		"props": [["lab_bookcase", Vector2(54, 80)], ["lumon_computer", Vector2(94, 80)], ["plant", Vector2(110, 166)], ["lab_counter", Vector2(176, 106)],
			["lab_incubator", Vector2(254, 80)], ["lab_terrarium", Vector2(300, 80)], ["lab_nests", Vector2(284, 128)],
			["lab_telescope", Vector2(304, 166)], ["lab_samples", Vector2(46, 166)], ["home_armchair", Vector2(42, 124)],
			["plant", Vector2(236, 166)]],
	},
}

var _failures := 0
## Nomes pedidos na linha de comando (vazio = tudo).
var _only: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var phase: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	match phase:
		"art":
			_build_art()
		"scenes":
			_only = OS.get_cmdline_user_args().slice(1)
			_build_npc_frames()
			if _wants("npc"):
				_build_npc_scene()
			_build_props()
			if _wants("fountain") or _wants("props"):
				_build_fountain()
			if _wants("lamp_post") or _wants("props"):
				_build_lamp()
			_build_room_props()
			if _wants("town"):
				_build_town()
			for building: Dictionary in BUILDINGS:
				if not _wants(String(building.region)):
					continue
				if PAINTED_ROOMS.has(building.region):
					_build_painted_room(building)
				else:
					_build_interior(building)
		_:
			push_error("Use -- art ou -- scenes")
			_failures += 1
	quit(1 if _failures > 0 else 0)


func _wants(what: String) -> bool:
	return _only.is_empty() or _only.has(what)


# ---------------------------------------------------------------- arte

func _build_art() -> void:
	_save_png(TownArt.shop(), ART_DIR + "shop.png")
	_save_png(TownArt.smithy(), ART_DIR + "smithy.png")
	_save_png(InteriorArt.shop_room(), ART_DIR + "shop_room.png")
	_save_png(InteriorArt.smithy_room(), ART_DIR + "smithy_room.png")
	var room_art := {
		"shop_counter": InteriorArt.shop_counter(), "stall_bread": InteriorArt.stall("bread", "cabbage"),
		"stall_fruit": InteriorArt.stall("tomato", "grapes"), "stall_onion": InteriorArt.stall("onion", "leek"),
		"stall_carrot": InteriorArt.stall("cabbage", "carrot"), "tall_shelf": InteriorArt.tall_shelf(),
		"low_shelf": InteriorArt.low_shelf(), "jar_rack": InteriorArt.jar_rack(),
		"bread_basket": InteriorArt.bread_basket(), "crate_seeds": InteriorArt.crate("seeds"),
		"crate_bottles": InteriorArt.crate("bottles"), "crate_flowers": InteriorArt.crate("flowers"),
		"barrels": InteriorArt.barrels(), "home_bed": InteriorArt.home_bed(), "home_stove": InteriorArt.home_stove(),
		"home_wardrobe": InteriorArt.home_wardrobe(), "home_table": InteriorArt.home_table(),
		"home_armchair": InteriorArt.home_armchair(), "home_bookcase": InteriorArt.home_bookcase(),
		"anvil": InteriorArt.anvil(), "smithy_counter": InteriorArt.smithy_counter(),
		"quench_barrel": InteriorArt.quench_barrel(), "crate_coal": InteriorArt.ore_crate("coal"),
		"crate_ore": InteriorArt.ore_crate("ore"), "grindstone": InteriorArt.grindstone(), "forge": InteriorArt.forge(),
		"hospital_counter": CivicArt.hospital_counter(), "hospital_bed": CivicArt.hospital_bed(),
		"medicine_cabinet": CivicArt.medicine_cabinet(), "hospital_sink": CivicArt.hospital_sink(),
		"healing_cradle": CivicArt.healing_cradle(), "waiting_sofa": CivicArt.waiting_sofa(),
		"waiting_table": CivicArt.waiting_table(), "folding_screen": CivicArt.folding_screen(),
		"medicine_cart": CivicArt.medicine_cart(), "lab_counter": CivicArt.lab_counter(),
		"lab_bookcase": CivicArt.lab_bookcase(), "lab_incubator": CivicArt.lab_incubator(),
		"lab_terrarium": CivicArt.lab_terrarium(), "lab_nests": CivicArt.lab_nests(),
		"furniture_counter": FurnitureShopArt.counter(),
		"lab_telescope": CivicArt.lab_telescope(), "lab_samples": CivicArt.lab_samples(),
	}
	for prop_name: String in room_art:
		_save_png(room_art[prop_name], ART_DIR + "%s.png" % prop_name)
	for ore: StringName in TownArt.ORE_COLORS:
		_save_png(TownArt.ore_icon(ore), "res://assets/items/%s_ore.png" % ore)
	_save_png(PlazaArt.build(), ART_DIR + "plaza_floor.png")
	_save_png(FurnitureShopArt.facade(), ART_DIR + "furniture_shop.png")
	_save_png(FurnitureShopArt.room(), ART_DIR + "furniture_shop_room.png")
	_save_png(CivicArt.hospital_room(), ART_DIR + "hospital_room.png")
	_save_png(CivicArt.lab_room(), ART_DIR + "lab_room.png")
	_save_png(CivicArt.hospital_facade(), ART_DIR + "hospital.png")
	for i in 3:
		_save_png(TownArt.house(i), ART_DIR + "house_%s.png" % ["a", "b", "c"][i])
	_save_png(CivicArt.lab_facade(), ART_DIR + "lab.png")
	_save_png(TownArt.well(), ART_DIR + "well.png")
	_save_png(TownArt.counter(false), ART_DIR + "counter_shop.png")
	_save_png(TownArt.counter(true), ART_DIR + "counter_hospital.png")
	for kind in ["seeds", "potions", "books"]:
		_save_png(TownArt.shelf(kind), ART_DIR + "shelf_%s.png" % kind)
	_save_png(TownArt.plant(), ART_DIR + "plant.png")
	_save_png(TownArt.potion_icon(), POTION_PNG)
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	for npc_id: StringName in TownArt.town_npcs():
		_save_png(TownArt.npc_sheet(sheet, npc_id), NPC_DIR + "%s_sheet.png" % npc_id)


# ---------------------------------------------------------------- moradores

## SpriteFrames de cada morador: as animacoes do jogador com a folha trocada.
func _build_npc_frames() -> void:
	var base := load(PLAYER_FRAMES) as SpriteFrames
	for npc_id: StringName in TownArt.town_npcs():
		if not _wants(String(npc_id)):
			continue
		# Pixel fino: o desenho atual vem de generate_fine_characters.gd.
		var current := NPC_DIR + "%s_frames.tres" % npc_id
		if ResourceLoader.exists(current) and FineSprite.is_fine(load(current) as SpriteFrames):
			continue
		var sheet := load(NPC_DIR + "%s_sheet.png" % npc_id) as Texture2D
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		for anim: StringName in base.get_animation_names():
			frames.add_animation(anim)
			frames.set_animation_speed(anim, base.get_animation_speed(anim))
			frames.set_animation_loop(anim, base.get_animation_loop(anim))
			for i in base.get_frame_count(anim):
				var src := base.get_frame_texture(anim, i) as AtlasTexture
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = src.region if src != null else Rect2()
				frames.add_frame(anim, atlas, base.get_frame_duration(anim, i))
		_save_resource(frames, NPC_DIR + "%s_frames.tres" % npc_id)


## Cena base: corpo com colisao nos pes, sprite animado e o "E" de conversa.
func _build_npc_scene() -> void:
	var root := StaticBody2D.new()
	root.name = "Npc"
	root.collision_mask = 0
	root.set_script(load(NPC_SCRIPT))
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.offset = Vector2(0, -12)
	sprite.sprite_frames = load(NPC_DIR + "lauro_frames.tres")
	sprite.animation = &"idle_down"
	root.add_child(sprite)
	root.add_child(_rect_shape(Vector2(10, 6), Vector2(0, -3)))
	root.add_child(_prompt(-40.0))
	_own(root, root)
	_save_scene(root, NPC_SCENE)


func _add_npc(parent: Node, npc: Dictionary) -> Node2D:
	var node := (load(NPC_SCENE) as PackedScene).instantiate() as Node2D
	node.name = "Npc_%s" % String(npc.id).capitalize()
	node.position = npc.pos
	node.set("npc_name", npc.name)
	node.set("lines", PackedStringArray(npc.lines))
	node.set("talk_range", float(npc.get("range", 26.0)))
	if npc.has("service"):
		node.set("service", npc.service)
		node.set("service_title", npc.title)
		var stock: Array[StringName] = []
		for item: StringName in FurnitureCatalog.ids() if npc.stock is String else npc.stock:
			stock.append(item)
		node.set("stock", stock)
	if npc.has("lines_after"):
		node.set("lines_after", PackedStringArray(npc.lines_after))
	node.set("routine_id", npc.id)
	node.set("frames", load(String(npc.get("frames", NPC_DIR + "%s_frames.tres" % npc.id))))
	parent.add_child(node)
	return node


# ---------------------------------------------------------------- predios e moveis

func _build_props() -> void:
	for building: Dictionary in BUILDINGS:
		if not _wants(String(building.art)):
			continue
		var tex := load(_art(building.art)) as Texture2D
		var root := _prop(building.id, tex, Vector2(tex.get_width() - 16, 36), Vector2(0, -18))
		var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node2D
		door.name = "Door"
		door.position = Vector2(building.door_x, 2)
		door.set("target_region", building.region)
		door.set("target_spawn", &"from_town")
		root.add_child(door)
		if building.has("sign"):
			root.add_child(_sign(building.sign[0], building.sign[1]))
		if building.art == "smithy":
			root.add_child(_chimney_smoke(Vector2(-29, -90)))
		if building.art == "tavern":
			root.add_child(_chimney_smoke(Vector2(32, -103)))
		for child in root.get_children():
			child.owner = root
		_save_scene(root, SCENE_DIR + "%s.tscn" % String(building.art))
	var simple := {
		"well": [Vector2(26, 10), Vector2(0, -5)],
		"counter_shop": [Vector2(60, 10), Vector2(0, -5)],
		"counter_hospital": [Vector2(60, 10), Vector2(0, -5)],
		"shelf_seeds": [Vector2(28, 8), Vector2(0, -4)],
		"shelf_potions": [Vector2(28, 8), Vector2(0, -4)],
		"shelf_books": [Vector2(28, 8), Vector2(0, -4)],
		"plant": [Vector2(10, 6), Vector2(0, -3)],
	}
	for prop_name: String in simple:
		if not _wants(prop_name) and not _wants("props"):
			continue
		var tex := load(ART_DIR + "%s.png" % prop_name) as Texture2D
		var root := _prop(prop_name.capitalize().replace(" ", ""), tex, simple[prop_name][0], simple[prop_name][1])
		_own(root, root)
		_save_scene(root, SCENE_DIR + "%s.tscn" % prop_name)


## Fonte da praca: cinco quadros de agua; a bacia e' solida.
func _build_fountain() -> void:
	var sheet := load(ART_DIR + "fountain.png") as Texture2D
	var root := _prop("Fountain", sheet, Vector2(66, 32), Vector2(0, -19))
	var old := root.get_node("Sprite")
	root.remove_child(old)
	old.free()
	root.add_child(_animated(sheet, FOUNTAIN_CELL, FOUNTAIN_FRAMES, 7.0))
	_own(root, root)
	_save_scene(root, SCENE_DIR + "fountain.tscn")


## Poste de luz: apagado/aceso e uma luz redonda que so' liga de noite.
func _build_lamp() -> void:
	var tex := load(ART_DIR + "lamp_post.png") as Texture2D
	var root := _prop("LampPost", tex, Vector2(8, 5), Vector2(0, -2.5))
	root.set_script(load(LAMP_SCRIPT))
	(root.get_node("Sprite") as Sprite2D).hframes = 2
	var fade := Gradient.new()
	fade.set_color(0, Color(Palette.TEXT_GOLD, 1.0))
	fade.set_color(1, Color(Palette.TEXT_GOLD, 0.0))
	fade.add_point(0.35, Color(Palette.TEXT_GOLD, 0.45))
	var glow := GradientTexture2D.new()
	glow.gradient = fade
	glow.width = 176
	glow.height = 176
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	var light := PointLight2D.new()
	light.name = "Light"
	light.texture = glow
	light.position = Vector2(0, -34)
	light.enabled = false
	root.add_child(light)
	_own(root, root)
	_save_scene(root, SCENE_DIR + "lamp_post.tscn")


## Moveis da venda, da casa do Lauro e da ferraria. A forja e' animada.
func _build_room_props() -> void:
	for prop_name: String in ROOM_PROPS:
		if not _wants(prop_name) and not _wants("props"):
			continue
		var tex := load(_art(prop_name)) as Texture2D
		var box: Vector2 = ROOM_PROPS[prop_name]
		var root := _prop(prop_name.to_pascal_case(), tex, box, Vector2(0, -box.y * 0.5))
		if prop_name == "forge":
			var old := root.get_node("Sprite")
			root.remove_child(old)
			old.free()
			root.add_child(_animated(tex, Vector2i(InteriorArt.FORGE_SIZE), InteriorArt.FORGE_FRAMES, 7.0))
		if prop_name == "tavern_hearth":
			var still := root.get_node("Sprite")
			root.remove_child(still)
			still.free()
			root.add_child(_animated(tex, TavernArt.HEARTH_SIZE, TavernArt.HEARTH_FRAMES, 7.0))
		_own(root, root)
		_save_scene(root, SCENE_DIR + "%s.tscn" % prop_name)


## Sprite animado de uma tira de quadros lado a lado, com a base no chao.
func _animated(sheet: Texture2D, cell: Vector2i, count: int, fps: float) -> AnimatedSprite2D:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", fps)
	for i in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(Vector2(cell.x * i, 0), cell)
		frames.add_frame(&"default", atlas)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = frames
	sprite.autoplay = "default"
	sprite.offset = Vector2(0, -cell.y * 0.5)
	return sprite


## Fumaca da chamine da ferraria.
func _chimney_smoke(at: Vector2) -> CPUParticles2D:
	var smoke := CPUParticles2D.new()
	smoke.name = "Smoke"
	smoke.position = at
	smoke.amount = 10
	smoke.lifetime = 3.2
	smoke.preprocess = 3.0
	smoke.local_coords = true
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	smoke.emission_rect_extents = Vector2(5, 1)
	smoke.direction = Vector2(0.25, -1)
	smoke.spread = 10.0
	smoke.gravity = Vector2.ZERO
	smoke.initial_velocity_min = 7.0
	smoke.initial_velocity_max = 12.0
	smoke.scale_amount_min = 3.0
	smoke.scale_amount_max = 5.0
	var fade := Gradient.new()
	fade.set_color(0, Color(Palette.PETAL_WHITE, 0.55))
	fade.set_color(1, Color(Palette.ROCK_LIGHT, 0.0))
	smoke.color_ramp = fade
	return smoke


## Placa com o nome do predio (texto nitido por cima da arte).
func _sign(text: String, rect: Rect2) -> Label:
	var label := Label.new()
	label.name = "SignLabel"
	label.text = text
	# O Label tem um tamanho minimo maior que a placa (margens do tema): a
	# caixa fica centrada na placa, com folga, e o texto centralizado nela.
	var center := rect.get_center()
	label.offset_left = center.x - 32.0
	label.offset_right = center.x + 32.0
	label.offset_top = center.y - 13.0
	label.offset_bottom = center.y + 13.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", Palette.HUD_INK)
	return label


# ---------------------------------------------------------------- cidade

func _build_town() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var root := Node2D.new()
	root.name = "Town"
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", TOWN_ID)
	root.set_meta(WalkGrid.ROAD_META, PATHS)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(GROUND_TILESET)
	root.add_child(ground)
	var decor := TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = load(GROUND_TILESET)
	root.add_child(decor)
	var cliffs := TileMapLayer.new()
	cliffs.name = "Cliffs"
	root.add_child(cliffs)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	# Chao: grama + trilhas.
	var path := {}
	for r: Rect2i in PATHS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				path[Vector2i(x, y)] = true
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, FarmLayout._dirt_coords(cell, path) if path.has(cell)
				else Vector2i(FarmLayout._hash(cell) % FarmLayout.GRASS_VARIANTS, 0))
	var wall := CliffArt.paint(cliffs, &"town")

	# Predios, poco, arvores, moradores da rua.
	var blocked := {}
	for cell: Vector2i in wall:
		blocked[cell] = true
	for cell: Vector2i in path:
		blocked[cell] = true
	for building: Dictionary in BUILDINGS:
		var node := (load(SCENE_DIR + "%s.tscn" % String(building.art)) as PackedScene).instantiate() as Node2D
		node.name = building.id
		node.position = building.base
		entities.add_child(node)
		var tex_w: int = 112 if building.art in ["shop", "hospital", "smithy", "lab", "tavern"] else 96
		_block(blocked, Rect2(building.base - Vector2(tex_w / 2.0, 100), Vector2(tex_w, 104)))
		var door_spawn := Marker2D.new()
		door_spawn.name = "from_%s" % String(building.region)
		door_spawn.position = building.base + Vector2(building.door_x, 18)
		door_spawn.rotation = PI * 0.5
		spawns.add_child(door_spawn)
	var well := (load(SCENE_DIR + "well.tscn") as PackedScene).instantiate() as Node2D
	well.name = "Well"
	well.position = WELL_POSITION
	entities.add_child(well)
	_block(blocked, Rect2(WELL_POSITION - Vector2(24, 44), Vector2(48, 52)))
	_instance(entities, SCENE_DIR + "fountain.tscn", "Fountain", FOUNTAIN_POSITION)
	for i in BENCHES.size():
		var bench := _instance(entities, FURNITURE_SCENE, "Bench_%02d" % (i + 1), BENCHES[i][1])
		bench.set("piece_id", BENCHES[i][0])
		bench.set("orientation", BENCHES[i][2])
		_block(blocked, Rect2(Vector2(BENCHES[i][1]) - Vector2(18, 24), Vector2(36, 24)))
	for i in LAMPS.size():
		_instance(entities, SCENE_DIR + "lamp_post.tscn", "Lamp_%02d" % (i + 1), LAMPS[i])
	var spots := Node2D.new()
	spots.name = "Spots"
	root.add_child(spots)
	for spot: StringName in SPOTS:
		var place := Marker2D.new()
		place.name = String(spot)
		place.position = SPOTS[spot][0]
		place.rotation = Vector2(SPOTS[spot][1]).angle()
		spots.add_child(place)
	var counts := {}
	for entry: Array in TREES:
		var kind: String = entry[0]
		var scene_path: String = {"Tree": TREE_SCENE, "TreeBig": TREE_BIG_SCENE, "Bush": BUSH_SCENE}[kind]
		var prop := (load(scene_path) as PackedScene).instantiate() as Node2D
		counts[kind] = int(counts.get(kind, 0)) + 1
		prop.name = "%s_%02d" % [kind, counts[kind]]
		prop.position = entry[1]
		if rng.randf() < 0.5:
			prop.scale = Vector2(-1, 1)
		entities.add_child(prop)
		_block(blocked, Rect2(entry[1] - Vector2(16, 24), Vector2(32, 28)))
	# Na rua o morador esta' na porta de casa e sem balcao entre voces.
	for npc: Dictionary in NPCS:
		var walker := npc.duplicate()
		walker["pos"] = (spawns.get_node("from_%s" % String(npc.region)) as Marker2D).position
		walker.erase("range")
		_add_npc(entities, walker)
	var gate := (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
	gate.name = "ExitToFarm"
	gate.position = GATE_POSITION
	gate.set("target_region", FARM_ID)
	gate.set("target_spawn", &"from_town")
	gate.set("walk_through", true)
	gate.set("trigger_size", Vector2(16, 64))
	entities.add_child(gate)
	for id in [&"default", &"from_farm"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = FROM_FARM_SPAWN
		marker.rotation = 0.0
		spawns.add_child(marker)
	var beach_gate := (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
	beach_gate.name = "ExitToBeach"
	beach_gate.position = BEACH_GATE_POSITION
	beach_gate.set("target_region", &"beach")
	beach_gate.set("target_spawn", &"from_town")
	beach_gate.set("walk_through", true)
	beach_gate.set("trigger_size", BEACH_GATE_TRIGGER)
	entities.add_child(beach_gate)
	var from_beach := Marker2D.new()
	from_beach.name = "from_beach"
	from_beach.position = FROM_BEACH_SPAWN
	from_beach.rotation = -PI * 0.5
	spawns.add_child(from_beach)
	# Flores e capim baixo na grama livre.
	for y in range(TOP_ROWS + 1, SIZE.y - 2):
		for x in range(2, SIZE.x - 2):
			var cell := Vector2i(x, y)
			if blocked.has(cell):
				continue
			var garden := GARDENS.any(func(r: Rect2i) -> bool: return r.has_point(cell))
			if rng.randf() < (0.55 if garden else 0.14 if FarmLayout._near_path(cell, path) else 0.06):
				decor.set_cell(cell, 0, FarmLayout.DECOR[rng.randi_range(0, FarmLayout.DECOR.size() - 1)])
	# Grama V3: chao de terra + o PNG da grama (tools/grass_overlay.gd).
	GrassOverlay.apply(root, SIZE, path, SEED, GrassOverlay.TOWN_PNG)
	var plaza := Sprite2D.new()
	plaza.name = "PlazaFloor"
	plaza.texture = load(ART_DIR + "plaza_floor.png")
	plaza.centered = false
	plaza.position = PLAZA_POSITION
	root.add_child(plaza)
	root.move_child(plaza, decor.get_index() + 1)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, TOWN_SCENE)


func _block(blocked: Dictionary, rect: Rect2) -> void:
	for y in range(int(floor(rect.position.y / TILE)), int(ceil(rect.end.y / TILE))):
		for x in range(int(floor(rect.position.x / TILE)), int(ceil(rect.end.x / TILE))):
			blocked[Vector2i(x, y)] = true


# ---------------------------------------------------------------- interiores

## Interior de um predio: a mesma sala da cabana (piso, paredes, porta embaixo)
## com os moveis e o morador de cada um.
func _build_interior(building: Dictionary) -> void:
	var region: StringName = building.region
	var root := Node2D.new()
	root.name = "%sInterior" % String(building.id)
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", region)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(CABIN_TILESET)
	root.add_child(ground)
	_paint_room(ground)
	var floor_decor := Node2D.new()
	floor_decor.name = "FloorDecor"
	root.add_child(floor_decor)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var rug := Sprite2D.new()
	rug.name = "Rug"
	rug.texture = load(RUG_PNG)
	rug.position = Vector2(160, 104)
	floor_decor.add_child(rug)
	_instance(entities, BED_SCENE, "Bed", Vector2(72, 82))
	_instance(entities, TABLE_SCENE, "Table", Vector2(160, 112))
	_instance(entities, SCENE_DIR + "shelf_books.tscn", "Shelf", Vector2(232, 64))
	_instance(entities, SCENE_DIR + "plant.tscn", "PlantLeft", Vector2(72, 150))
	_instance(entities, SCENE_DIR + "plant.tscn", "PlantRight", Vector2(248, 150))
	for npc: Dictionary in NPCS:
		if npc.region == region:
			_add_npc(entities, npc)
	var exit := _instance(entities, DOOR_SCENE, "ExitToTown", CabinLayout.INTERIOR_EXIT)
	exit.set("target_region", TOWN_ID)
	exit.set("target_spawn", StringName("from_%s" % String(region)))
	exit.set("walk_through", true)
	exit.set("trigger_size", CabinLayout.INTERIOR_EXIT_TRIGGER)
	root.add_child(_walls())
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	for id in [&"default", &"from_town"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = CabinLayout.INTERIOR_SPAWN
		marker.rotation = CabinLayout.INTERIOR_SPAWN_FACING
		spawns.add_child(marker)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, "res://scenes/world/regions/%s_interior.tscn" % String(region))


## Interior de sala pintada: o fundo inteiro e' uma imagem (Ground so' da' o
## tamanho do mapa a' camera), com as paredes em retangulos e os moveis soltos.
func _build_painted_room(building: Dictionary) -> void:
	var region: StringName = building.region
	var room: Dictionary = PAINTED_ROOMS[region]
	var root := Node2D.new()
	root.name = "%sInterior" % String(building.id)
	root.set_script(load(String(room.get("script", REGION_BASE_SCRIPT))))
	root.set("region_id", region)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(CABIN_TILESET)
	var size: Vector2i = room.size
	for y in size.y:
		for x in size.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(CabinArt.TILE_VOID, 0))
	root.add_child(ground)
	var art := Sprite2D.new()
	art.name = "RoomArt"
	art.texture = load(_art(String(room.art)))
	art.centered = false
	root.add_child(art)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var used := {}
	for entry: Array in room.props:
		# Repetidos ganham numero: HospitalBed, HospitalBed2...
		var prop_name := String(entry[0]).to_pascal_case()
		used[prop_name] = int(used.get(prop_name, 0)) + 1
		var node_name := prop_name if used[prop_name] == 1 else "%s%d" % [prop_name, used[prop_name]]
		_instance(entities, SCENE_DIR + "%s.tscn" % String(entry[0]), node_name, entry[1])
	for entry: Array in room.get("furniture", []):
		var piece := _instance(entities, FURNITURE_SCENE, String(entry[0]).to_pascal_case(), entry[1])
		piece.set("piece_id", entry[0])
		piece.set("orientation", entry[2])
	if region == &"tavern":
		_add_npc(entities, KEEPER)
		# Todos passam a noite aqui; TownLife mostra quem ja' chegou.
		for npc: Dictionary in NPCS:
			var guest := npc.duplicate()
			# Na propria cadeira, longe da porta por onde o jogador chega.
			for step: Array in NpcSchedule.DAYS[npc.id]:
				if String(step[1]).begins_with(NpcSchedule.TAVERN_PREFIX):
					guest["pos"] = room.spots[step[1]]
			guest["lines"] = TAVERN_LINES[npc.id]
			guest.erase("lines_after")
			guest.erase("range")
			_add_npc(entities, guest)
	if room.has("spots"):
		var spots := Node2D.new()
		spots.name = "Spots"
		root.add_child(spots)
		for spot: StringName in room.spots:
			var place := Marker2D.new()
			place.name = String(spot)
			place.position = room.spots[spot]
			spots.add_child(place)
	for npc: Dictionary in NPCS:
		if npc.region == region:
			_add_npc(entities, npc)
	var exit := _instance(entities, DOOR_SCENE, "ExitToTown", room.exit)
	exit.set("target_region", TOWN_ID)
	exit.set("target_spawn", StringName("from_%s" % String(region)))
	exit.set("walk_through", true)
	exit.set("trigger_size", PAINTED_EXIT_TRIGGER)
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	walls.collision_mask = 0
	var rects: Array = room.walls
	# A faixa abaixo da porta fecha o recorte da saida.
	rects = rects + [Rect2(0, size.y * TILE - 4, size.x * TILE, 8)]
	for i in rects.size():
		var rect: Rect2 = rects[i]
		var shape := _rect_shape(rect.size, rect.get_center())
		shape.name = "Wall%d" % i
		walls.add_child(shape)
	root.add_child(walls)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	for id: StringName in [&"default", &"from_town"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = room.spawn
		marker.rotation = CabinLayout.INTERIOR_SPAWN_FACING
		spawns.add_child(marker)
	if region == &"hospital":
		# Onde o jogador acorda depois de perder uma batalha: ao pe' das camas, entre o biombo e o carrinho.
		var bedside := Marker2D.new()
		bedside.name = "from_faint"
		bedside.position = Vector2(274, 122)
		bedside.rotation = PI / 2.0
		spawns.add_child(bedside)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, "res://scenes/world/regions/%s_interior.tscn" % String(region))


func _paint_room(ground: TileMapLayer) -> void:
	var room := CabinLayout.ROOM_RECT
	for y in CabinLayout.INTERIOR_SIZE.y:
		for x in CabinLayout.INTERIOR_SIZE.x:
			var cell := Vector2i(x, y)
			var column := CabinArt.TILE_VOID
			if room.has_point(cell):
				var edge := x == room.position.x or x == room.end.x - 1 \
					or y == room.position.y or y == room.end.y - 1
				if CabinLayout.DOOR_CELLS.has(cell):
					column = CabinArt.TILE_DOOR
				elif edge:
					column = CabinArt.TILE_BEAM
				elif y == room.position.y + 1:
					column = CabinArt.TILE_WALL_WINDOW if CabinLayout.WINDOW_COLUMNS.has(x) else CabinArt.TILE_WALL
				else:
					column = CabinArt.TILE_FLOOR_A if (x + y * 3) % 5 != 0 else CabinArt.TILE_FLOOR_B
			ground.set_cell(cell, 0, Vector2i(column, 0))


func _walls() -> StaticBody2D:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	walls.collision_mask = 0
	var room := CabinLayout.ROOM_RECT
	var left := room.position.x * TILE
	var right := room.end.x * TILE
	var top := room.position.y * TILE
	var bottom := room.end.y * TILE
	var width := right - left
	var specs := [
		[Vector2(width, 2 * TILE), Vector2(left + width * 0.5, top + TILE)],
		[Vector2(TILE, bottom - top), Vector2(left + TILE * 0.5, (top + bottom) * 0.5)],
		[Vector2(TILE, bottom - top), Vector2(right - TILE * 0.5, (top + bottom) * 0.5)],
		[Vector2(width, TILE), Vector2(left + width * 0.5, bottom - TILE * 0.5)],
	]
	for i in specs.size():
		var shape := _rect_shape(specs[i][0], specs[i][1])
		shape.name = "Wall%d" % i
		walls.add_child(shape)
	return walls


# ---------------------------------------------------------------- helpers

## Caminho de uma arte da vila (a da taverna mora em TAVERN_DIR).
func _art(art_name: String) -> String:
	return (TAVERN_DIR if art_name.begins_with("tavern") else ART_DIR) + "%s.png" % art_name


func _prop(prop_name: String, texture: Texture2D, shape_size: Vector2, shape_pos: Vector2) -> StaticBody2D:
	var root := StaticBody2D.new()
	root.name = prop_name
	root.collision_mask = 0
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	sprite.offset = Vector2(0, -texture.get_height() * 0.5)
	root.add_child(sprite)
	root.add_child(_rect_shape(shape_size, shape_pos))
	return root


func _prompt(top: float) -> Label:
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.visible = false
	prompt.offset_left = -20.0
	prompt.offset_top = top
	prompt.offset_right = 20.0
	prompt.offset_bottom = top + 14.0
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.text = "E"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return prompt


func _rect_shape(shape_size: Vector2, shape_pos: Vector2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = shape_size
	var node := CollisionShape2D.new()
	node.name = "CollisionShape2D"
	node.shape = shape
	node.position = shape_pos
	return node


func _instance(parent: Node, path: String, node_name: String, position: Vector2) -> Node2D:
	var node := (load(path) as PackedScene).instantiate() as Node2D
	node.name = node_name
	node.position = position
	parent.add_child(node)
	return node


func _own(node: Node, root: Node) -> void:
	for child in node.get_children():
		child.owner = root
		_own(child, root)


func _own_local(node: Node, root: Node) -> void:
	node.owner = root
	if not node.scene_file_path.is_empty():
		return
	for child in node.get_children():
		_own_local(child, root)


func _save_png(img: Image, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := img.save_png(ProjectSettings.globalize_path(path))
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1


func _save_resource(res: Resource, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := ResourceSaver.save(res, path)
	if err != OK:
		print("%s: %s" % [path, error_string(err)])
		_failures += 1


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1
	root.free()
