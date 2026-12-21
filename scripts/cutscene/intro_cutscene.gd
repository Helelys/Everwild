class_name IntroCutscene
extends RefCounted
## Abertura do jogo (2026-12-21), tocada uma vez depois da criacao de
## personagem (PlayerProfile.intro_pending). Passos do CutscenePlayer:
##  1. Cidade grande, fim de tarde: o protagonista anda ate' a parada, conta que
##     foi demitido e que comprou um sitio no interior com o dinheiro do
##     seguro; o onibus chega e o leva.
##  2. Vila: entra pela estrada do oeste, atravessa ate' a praca e conhece o
##     Seu Lauro e a Professora Iara (que fala dos Lumons).
##  3. Fazenda: chega ao sitio ao anoitecer.
##  4. Cabana, na manha seguinte: acorda e se prepara para o primeiro dia.
## Falas com {nome}, {fazenda} e {ele|ela|elu} (PlayerProfile.fmt).

const LAURO_FRAMES := "res://assets/characters/npc/lauro_frames.tres"
const IARA_FRAMES := "res://assets/characters/npc/iara_frames.tres"
const BUS_TEXTURE := "res://assets/world/city/bus.png"
const LAURO := "Seu Lauro"
const IARA := "Professora Iara"
## Relogio: chegada no fim da tarde; acorda as 6:00 do dia 1.
const ARRIVAL_MINUTE := 17 * 60
const MORNING_MINUTE := 6 * 60

## Pontos (pixels) de cada mapa.
const CITY_STOP := Vector2(276, 130)
const BUS_START := Vector2(470, 176)
const BUS_STOP := Vector2(286, 176)
const BUS_END := Vector2(-120, 176)
const TOWN_PATH: Array = [Vector2(200, 352), Vector2(400, 352)]
const TOWN_LEAVE: Array = [Vector2(200, 352), Vector2(96, 344)]
const LAURO_START := Vector2(328, 268)
const LAURO_SPOT := Vector2(400, 330)
const IARA_START := Vector2(560, 318)
const IARA_SPOT := Vector2(424, 352)
const FARM_WALK := Vector2(780, 344)


## hide_residents: esconde os moradores da vila (os de verdade), para so' os
## figurantes da cena aparecerem.
static func steps(hide_residents: Callable = Callable()) -> Array:
	var out: Array = []
	out.append_array(_city())
	out.append_array(_town(hide_residents))
	out.append_array(_farm())
	out.append_array(_morning())
	return out


static func _city() -> Array:
	return [
		{"do": "fade", "alpha": 1.0},
		{"do": "time", "day": 1, "minute": ARRIVAL_MINUTE},
		{"do": "region", "id": RegionCatalog.CITY_ID, "spawn": &"default", "facing": Vector2.RIGHT},
		{"do": "card", "text": "Cidade grande. Fim do expediente.", "time": 2.0},
		{"do": "fade", "alpha": 0.0},
		{"do": "walk", "to": CITY_STOP, "speed": 40.0},
		{"do": "face", "dir": Vector2.DOWN},
		{"do": "wait", "time": 0.4},
		{"do": "say", "speaker": "{nome}", "lines": [
			"Oito anos naquela empresa... e fui {demitido|demitida|demitide} por um e-mail de duas linhas.",
			"Pelo menos o seguro saiu. Nao e' uma fortuna, mas da' para recomecar.",
			"Com esse dinheiro comprei um sitio la' no interior, perto de uma vila pequena.",
			"Vai se chamar {fazenda}. Chega de transito, de chefe e de planilha!",
		]},
		{"do": "prop", "id": &"bus", "texture": BUS_TEXTURE, "at": BUS_START},
		{"do": "face", "dir": Vector2.RIGHT},
		{"do": "move", "who": &"bus", "to": BUS_STOP, "time": 2.2},
		{"do": "say", "speaker": "{nome}", "lines": ["E' o meu onibus. La' vamos nos!"]},
		{"do": "walk", "to": CITY_STOP + Vector2(0, 14), "speed": 40.0},
		{"do": "hide"},
		{"do": "wait", "time": 0.6},
		{"do": "move", "who": &"bus", "to": BUS_END, "time": 2.6},
		{"do": "fade", "alpha": 1.0},
		{"do": "show"},
		{"do": "card", "text": "Algumas horas de estrada depois...", "time": 2.2},
	]


static func _town(hide_residents: Callable) -> Array:
	return [
		{"do": "region", "id": RegionCatalog.TOWN_ID, "spawn": &"from_farm", "facing": Vector2.RIGHT},
		{"do": "call", "fn": hide_residents},
		{"do": "spawn", "id": &"lauro", "frames": LAURO_FRAMES, "at": LAURO_START, "facing": Vector2.DOWN},
		{"do": "spawn", "id": &"iara", "frames": IARA_FRAMES, "at": IARA_START, "facing": Vector2.LEFT},
		{"do": "fade", "alpha": 0.0},
		{"do": "walk", "to": TOWN_PATH, "speed": 44.0},
		{"do": "say", "speaker": "{nome}", "lines": [
			"Entao essa e' a vila. Da' ate' para ouvir passarinho!",
		]},
		{"do": "walk", "who": &"lauro", "to": LAURO_SPOT, "speed": 40.0},
		{"do": "face", "who": &"lauro", "dir": Vector2.DOWN},
		{"do": "face", "dir": Vector2.UP},
		{"do": "say", "speaker": LAURO, "lines": [
			"Opa! Cara nova por aqui! Voce deve ser {o|a|e} {nome}, que comprou o sitio velho do oeste.",
		]},
		{"do": "say", "speaker": "{nome}", "lines": ["Sou eu! Agora o sitio se chama {fazenda}."]},
		{"do": "say", "speaker": LAURO, "lines": [
			"{fazenda}... gostei! Eu sou o Lauro, da venda. Sementes, ferramentas, o que precisar.",
		]},
		{"do": "walk", "who": &"iara", "to": [Vector2(IARA_SPOT.x + 40, IARA_START.y), IARA_SPOT], "speed": 36.0},
		{"do": "face", "who": &"iara", "dir": Vector2.LEFT},
		{"do": "face", "dir": Vector2.RIGHT},
		{"do": "say", "speaker": IARA, "lines": [
			"Seja {bem-vindo|bem-vinda|bem-vinde} a nossa vila! Sou a Professora Iara, do Centro de Pesquisa.",
			"Por aqui vivem os Lumons, criaturas que guardam a energia da natureza.",
			"Muitos fazendeiros trabalham ao lado deles. Quando estiver {pronto|pronta|pronte}, me procure.",
			"Tenho um parceiro esperando por voce.",
		]},
		{"do": "say", "speaker": "{nome}", "lines": ["Lumons? Um parceiro? ...Acho que vou gostar daqui."]},
		{"do": "face", "dir": Vector2.UP},
		{"do": "say", "speaker": LAURO, "lines": [
			"Agora va' descansar, que a estrada cansa. Amanha cedo a terra te espera!",
		]},
		{"do": "walk", "to": TOWN_LEAVE, "speed": 48.0},
		{"do": "fade", "alpha": 1.0},
	]


static func _farm() -> Array:
	return [
		{"do": "time", "day": 1, "minute": ARRIVAL_MINUTE + 90},
		{"do": "region", "id": RegionCatalog.FARM_ID, "spawn": &"from_town", "facing": Vector2.LEFT},
		{"do": "fade", "alpha": 0.0},
		{"do": "walk", "to": FARM_WALK, "speed": 40.0},
		{"do": "say", "speaker": "{nome}", "lines": [
			"Entao essa e' a {fazenda}. Precisa de um bom trato... mas e' minha.",
		]},
		{"do": "fade", "alpha": 1.0},
		{"do": "card", "text": "Na manha seguinte...", "time": 2.0},
	]


static func _morning() -> Array:
	return [
		{"do": "time", "day": 1, "minute": MORNING_MINUTE},
		{"do": "region", "id": RegionCatalog.CABIN_ID, "spawn": &"bed", "facing": Vector2.DOWN},
		{"do": "fade", "alpha": 0.0},
		{"do": "wait", "time": 0.6},
		{"do": "say", "speaker": "{nome}", "lines": [
			"Ahhh... dormi como uma pedra. Nada de despertador, nada de chefe.",
			"Primeiro dia de verdade como {fazendeiro|fazendeira|fazendeire}. E quem sabe, como {treinador|treinadora|treinadore} de Lumons!",
			"As ferramentas devem estar no bau. Depois passo no Centro de Pesquisa da Professora Iara.",
		]},
	]
