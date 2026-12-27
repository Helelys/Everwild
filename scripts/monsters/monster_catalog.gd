class_name MonsterCatalog
extends RefCounted
## Catalogo centralizado de monstros do jogo.
##
## Fonte unica de identificadores e recursos (.tres em assets/monsters/).
## Adicionar uma criatura nova = gerar o sprite e o .tres nos scripts de
## tools/ e incluir a entrada em MONSTER_PATHS; a selecao inicial, os
## encontros e os sistemas futuros consultam sempre por id, sem conhecer
## caminhos de arquivo nem a lista interna do catalogo.

## Iniciais (selecao da nova partida) - Etapa 7 renomeou os ids antigos.
const VARKHAN_ID: StringName = &"varkhan"
const NERITH_ID: StringName = &"nerith"
const SYLVARN_ID: StringName = &"sylvarn"
const KAEDRON_ID: StringName = &"kaedron"
## Criaturas selvagens (encontradas no capim alto da floresta).
const THALASSOR_ID: StringName = &"thalassor"
const NYMBRYALIS_ID: StringName = &"nymbryalis"
const ZARVETH_ID: StringName = &"zarveth"
const CALDRAK_ID: StringName = &"caldrak"
const VERDARYN_ID: StringName = &"verdaryn"
const ELARION_ID: StringName = &"elarion"
const MORVANE_ID: StringName = &"morvane"
const RAVOK_ID: StringName = &"ravok"
const MYRTHALIS_ID: StringName = &"myrthalis"
const DRAEVEN_ID: StringName = &"draeven"
## Criaturas da caverna (2026-12-21): disfarcadas de pedra nos andares de baixo.
const ROKTHAR_ID: StringName = &"rokthar"
const VEYDRAK_ID: StringName = &"veydrak"
const DRAKNID_ID: StringName = &"draknid"
## Lumons de Agua das pocas da praia (2026-12-23).
const MARINIX_ID: StringName = &"marinix"
const AQUARION_ID: StringName = &"aquarion"
const TIDEPUFF_ID: StringName = &"tidepuff"
## Cervo de Grama da floresta (2026-12-23).
const SYLVANIN_ID: StringName = &"sylvanin"
## Lumons Fantasma e Dark do cemiterio (2026-12-27).
const SPECTRION_ID: StringName = &"spectrion"
const UMBRAX_ID: StringName = &"umbrax"
const MARIONYX_ID: StringName = &"marionyx"
const NOCTALIS_ID: StringName = &"noctalis"
const CORVRAX_ID: StringName = &"corvrax"
const VARKOTH_ID: StringName = &"varkoth"
const NYXUNE_ID: StringName = &"nyxune"

## Recursos gerados (um arquivo por monstro, na ordem do catalogo).
const MONSTER_PATHS := {
	VARKHAN_ID: "res://assets/monsters/varkhan.tres",
	NERITH_ID: "res://assets/monsters/nerith.tres",
	SYLVARN_ID: "res://assets/monsters/sylvarn.tres",
	KAEDRON_ID: "res://assets/monsters/kaedron.tres",
	THALASSOR_ID: "res://assets/monsters/thalassor.tres",
	NYMBRYALIS_ID: "res://assets/monsters/nymbryalis.tres",
	ZARVETH_ID: "res://assets/monsters/zarveth.tres",
	CALDRAK_ID: "res://assets/monsters/caldrak.tres",
	VERDARYN_ID: "res://assets/monsters/verdaryn.tres",
	ELARION_ID: "res://assets/monsters/elarion.tres",
	MORVANE_ID: "res://assets/monsters/morvane.tres",
	RAVOK_ID: "res://assets/monsters/ravok.tres",
	MYRTHALIS_ID: "res://assets/monsters/myrthalis.tres",
	DRAEVEN_ID: "res://assets/monsters/draeven.tres",
	ROKTHAR_ID: "res://assets/monsters/rokthar.tres",
	VEYDRAK_ID: "res://assets/monsters/veydrak.tres",
	DRAKNID_ID: "res://assets/monsters/draknid.tres",
	MARINIX_ID: "res://assets/monsters/marinix.tres",
	AQUARION_ID: "res://assets/monsters/aquarion.tres",
	TIDEPUFF_ID: "res://assets/monsters/tidepuff.tres",
	SYLVANIN_ID: "res://assets/monsters/sylvanin.tres",
	SPECTRION_ID: "res://assets/monsters/spectrion.tres",
	UMBRAX_ID: "res://assets/monsters/umbrax.tres",
	MARIONYX_ID: "res://assets/monsters/marionyx.tres",
	NOCTALIS_ID: "res://assets/monsters/noctalis.tres",
	CORVRAX_ID: "res://assets/monsters/corvrax.tres",
	VARKOTH_ID: "res://assets/monsters/varkoth.tres",
	NYXUNE_ID: "res://assets/monsters/nyxune.tres",
}

## Monstros oferecidos na selecao inicial de uma nova partida.
const STARTER_IDS := [VARKHAN_ID, NERITH_ID, SYLVARN_ID, KAEDRON_ID]

## Criaturas selvagens (fora da selecao inicial), na ordem do catalogo.
const WILD_IDS := [THALASSOR_ID, NYMBRYALIS_ID, ZARVETH_ID, CALDRAK_ID, VERDARYN_ID,
	ELARION_ID, MORVANE_ID, RAVOK_ID, MYRTHALIS_ID, DRAEVEN_ID, SYLVANIN_ID]
## Criaturas da caverna (fora do capim alto).
const CAVE_IDS := [ROKTHAR_ID, VEYDRAK_ID, DRAKNID_ID]
## Criaturas que so' vivem na praia (fora do capim alto).
const BEACH_IDS := [MARINIX_ID, AQUARION_ID, TIDEPUFF_ID]
## Criaturas do cemiterio (RegionCatalog._cemetery_encounters).
const GRAVEYARD_IDS := [SPECTRION_ID, UMBRAX_ID, MARIONYX_ID, NOCTALIS_ID,
	CORVRAX_ID, VARKOTH_ID, NYXUNE_ID]

static var _cache: Dictionary = {}   # StringName -> MonsterData


## Todos os ids cadastrados, na ordem do catalogo (as versoes Dark no fim).
static func monster_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in MONSTER_PATHS:
		ids.append(StringName(id))
	ids.append_array(DarkForms.ids())
	return ids


## Ids oferecidos na selecao inicial (ordem de exibicao na tela).
static func starter_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in STARTER_IDS:
		ids.append(StringName(id))
	return ids


static func has_monster(monster_id: StringName) -> bool:
	return MONSTER_PATHS.has(monster_id) or DarkForms.is_dark(monster_id)


## Recurso do monstro (null se o id nao existir).
static func get_monster(monster_id: StringName) -> MonsterData:
	if not has_monster(monster_id):
		return null
	if _cache.has(monster_id):
		return _cache[monster_id] as MonsterData
	if DarkForms.is_dark(monster_id):
		_cache[monster_id] = DarkForms.build(monster_id, get_monster(DarkForms.base_of(monster_id)))
		return _cache[monster_id] as MonsterData
	var data := load(MONSTER_PATHS[monster_id]) as MonsterData
	if data == null:
		push_error("MonsterCatalog: falha ao carregar '%s'." % MONSTER_PATHS[monster_id])
		return null
	_cache[monster_id] = data
	return data


## Todos os monstros cadastrados, na ordem do catalogo.
static func get_all() -> Array[MonsterData]:
	var result: Array[MonsterData] = []
	for id in monster_ids():
		var data := get_monster(id)
		if data != null:
			result.append(data)
	return result


## Monstros da selecao inicial, na ordem de exibicao.
static func starter_monsters() -> Array[MonsterData]:
	var result: Array[MonsterData] = []
	for id in starter_ids():
		var data := get_monster(id)
		if data != null:
			result.append(data)
	return result


## Ids das criaturas selvagens (fora da selecao inicial), na ordem do catalogo.
static func wild_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in WILD_IDS:
		ids.append(StringName(id))
	return ids


## Recursos das criaturas selvagens, na ordem do catalogo.
static func wild_monsters() -> Array[MonsterData]:
	var result: Array[MonsterData] = []
	for id in wild_ids():
		var data := get_monster(id)
		if data != null:
			result.append(data)
	return result
