class_name VillageConfig
extends Resource
## Dados dos projetos da vila (2026-12-23), em assets/data/village_projects.tres.
## As regras ficam em VillageProjects.
##
## Cada projeto: "id", "name", "text" (o que e'), "reward" (o que libera),
## "ready" (aviso da manha em que fica pronto), "requires" (ids que precisam
## estar prontos antes) e "needs". Cada entrega em "needs": "kind" (KIND_*),
## "item" (so' em KIND_ITEM), "amount", "step" (quanto vai por clique) e
## "quality" (so' em KIND_CROP: a menor qualidade aceita, &"" = qualquer uma).

const PATH := "res://assets/data/village_projects.tres"
const KIND_COINS: StringName = &"coins"
const KIND_ITEM: StringName = &"item"
const KIND_CROP: StringName = &"crop"
const KIND_FISH: StringName = &"fish"
const KIND_DISH: StringName = &"dish"
const KIND_RUBY: StringName = &"ruby"

@export var projects: Array[Dictionary] = []
@export_group("Centro de pesquisa")
## Nivel em que a Iara desperta um Lumon, antes e depois do projeto.
@export_range(1, 50) var awaken_level: int = 5
@export_range(1, 50) var awaken_level_upgraded: int = 10
@export_group("Mascate da praca (Zuri)")
@export var vendor_stock: Array[StringName] = []

static var _shared: VillageConfig


## A configuracao do jogo (lida uma vez).
static func shared() -> VillageConfig:
	if _shared == null:
		_shared = load(PATH) as VillageConfig
	return _shared


## Projeto pelo id ({} se nao existir).
func project(id: StringName) -> Dictionary:
	for entry in projects:
		if entry["id"] == id:
			return entry
	return {}


func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry in projects:
		out.append(StringName(entry["id"]))
	return out
