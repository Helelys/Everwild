class_name SoulInventory
extends RefCounted
## Inventario de almas (cada alma fica guardada em um rubi) - Etapa 7.
##
## Capacidade fixa de 5 espacos. Nao aceita almas repetidas: cada criatura
## ocupa um unico espaco. A instancia viva da partida fica em GameState
## (GameState.get_soul_inventory()), a mesma logica usada pelos paineis e
## recompensas; os testes podem criar inventarios proprios.

## Emitido sempre que a lista de almas muda (entrada, saida ou limpeza).
signal changed

## Quantidade inicial de espacos do bau de almas.
const CAPACITY: int = 5

var _souls: Array[SoulData] = []


## Quantidade de espacos disponiveis.
func get_capacity() -> int:
	return CAPACITY


## Quantidade de almas guardadas.
func count() -> int:
	return _souls.size()


func is_empty() -> bool:
	return _souls.is_empty()


## True quando nao ha mais espaco livre.
func is_full() -> bool:
	return count() >= CAPACITY


## True quando o monstro ja tem a alma guardada.
func has_soul(monster_id: StringName) -> bool:
	for soul: SoulData in _souls:
		if soul != null and soul.matches(monster_id):
			return true
	return false


## Guarda uma nova alma (se houver espaco, se for valida e nao repetida).
func add_soul(monster_id: StringName, look: int = 0) -> bool:
	if is_full() or has_soul(monster_id):
		return false
	var data: MonsterData = MonsterCatalog.get_monster(monster_id)
	if data == null:
		return false
	var soul: SoulData = SoulData.from_monster_data(data, look)
	if soul == null:
		return false
	_souls.append(soul)
	changed.emit()
	return true


## Copia da lista de almas, na ordem de entrada (segura para modificar).
func get_souls() -> Array[SoulData]:
	return _souls.duplicate()


## Alma de um espaco especifico (null se o indice estiver vazio/invalido).
func get_soul(index: int) -> SoulData:
	if index < 0 or index >= _souls.size():
		return null
	return _souls[index]


## Ids dos monstros com alma guardada, na ordem de entrada.
func get_monster_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for soul: SoulData in _souls:
		if soul != null:
			ids.append(soul.monster_id)
	return ids


## Aparencia da alma guardada desse monstro (0 se nao houver).
func variant_of(monster_id: StringName) -> int:
	for soul: SoulData in _souls:
		if soul != null and soul.matches(monster_id):
			return soul.variant
	return 0


## Libera o espaco de uma alma (usado pelos testes e por futuras trocas).
func remove_soul(monster_id: StringName) -> bool:
	for index in _souls.size():
		var soul: SoulData = _souls[index]
		if soul != null and soul.matches(monster_id):
			_souls.remove_at(index)
			changed.emit()
			return true
	return false


## Esvazia o bau de almas (nova partida/testes).
func clear() -> void:
	if _souls.is_empty():
		return
	_souls.clear()
	changed.emit()