class_name EncounterConfig
extends Resource
## Configuracao de encontros aleatorios de uma regiao.
##
## Cada regiao possui a sua propria lista de criaturas, separada entre dia e
## noite (o GDD preve monstros exclusivos de cada periodo). Na Etapa 5 estas
## listas sao apenas dados: o jogo permite consultar quais monstros estao
## associados a cada regiao/periodo, mas nenhum encontro e' sorteado, nenhuma
## criatura aparece no mapa e nao existe ciclo de dia/noite.
##
## Formato de cada entrada:
##   {"monster_id": StringName, "weight": int}
## O id sempre corresponde a um monstro cadastrado em monster_catalog.gd.

## Regiao dona desta configuracao (mesmo id de RegionData.id).
@export var region_id: StringName = &""
## Criaturas disponiveis durante o dia.
@export var daytime_entries: Array[Dictionary] = []
## Criaturas disponiveis durante a noite.
@export var nighttime_entries: Array[Dictionary] = []


## Monta uma entrada de encontro (usada pelos catalogos de regiao e testes).
static func make_entry(monster_id: StringName, weight: int) -> Dictionary:
	return {"monster_id": monster_id, "weight": weight}


## Entradas validas para o periodo informado (copia, segura para modificar).
func get_entries(is_night: bool) -> Array[Dictionary]:
	if is_night:
		return nighttime_entries.duplicate()
	return daytime_entries.duplicate()


## Ids dos monstros do periodo informado, na ordem configurada.
func get_monster_ids(is_night: bool) -> Array[StringName]:
	var ids: Array[StringName] = []
	for entry: Dictionary in get_entries(is_night):
		var monster_id: StringName = entry.get("monster_id", &"")
		if not monster_id.is_empty():
			ids.append(monster_id)
	return ids


## True se o monstro esta associado a regiao no periodo informado.
func has_monster(monster_id: StringName, is_night: bool) -> bool:
	return get_monster_ids(is_night).has(monster_id)


## Soma dos pesos configurados no periodo (0 se a lista estiver vazia).
func total_weight(is_night: bool) -> int:
	var total := 0
	for entry: Dictionary in get_entries(is_night):
		total += maxi(0, int(entry.get("weight", 0)))
	return total


## True enquanto a regiao nao tiver nenhuma criatura configurada.
func is_empty() -> bool:
	return daytime_entries.is_empty() and nighttime_entries.is_empty()


## Total de criaturas configuradas (dia + noite).
func entry_count() -> int:
	return daytime_entries.size() + nighttime_entries.size()

