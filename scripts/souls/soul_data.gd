class_name SoulData
extends RefCounted
## Alma de um monstro guardada dentro de um rubi (Etapa 7).
##
## E' uma copia leve dos dados de exibicao do catalogo: a alma registra de qual
## criatura ela veio, sem manter referencia ao recurso MonsterData (o catalogo
## nunca e' alterado). O rubi em si e' apenas a representacao visual da alma.

## Id do monstro dono da alma.
var monster_id: StringName = &""
## Aparencia do Lumon derrotado (MonsterData.variants); quem desperta sai igual.
var variant: int = 0
## Nome exibido do monstro.
var display_name: String = ""
## Nomes dos elementos do monstro (ex.: ["Agua", "Grama"]).
var element_names: Array[String] = []
## Sprite 32x32 do monstro (usado como icone no painel de almas).
var sprite: Texture2D
## Chance original de queda da alma (informativa).
var soul_chance: int = 0


## Cria a alma a partir do catalogo. Devolve null se os dados forem invalidos.
static func from_monster_data(data: MonsterData, look: int = 0) -> SoulData:
	if data == null or data.id.is_empty():
		return null
	var soul := SoulData.new()
	soul.monster_id = data.id
	soul.variant = look
	soul.display_name = data.display_name
	soul.element_names = data.get_element_names()
	soul.sprite = data.sprite
	soul.soul_chance = data.soul_chance
	return soul


## Elementos em texto unico (ex.: "Fogo" ou "Agua / Grama").
func get_element_name() -> String:
	return " / ".join(element_names)


## True quando a alma pertence ao monstro informado.
func matches(monster_id: StringName) -> bool:
	return not monster_id.is_empty() and monster_id == self.monster_id