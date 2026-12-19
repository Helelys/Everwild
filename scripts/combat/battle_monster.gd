class_name BattleMonster
extends RefCounted
## Copia de trabalho de um monstro durante uma batalha.
##
## Guarda os valores que mudam no combate (HP atual e efeito de defesa) sem
## nunca alterar o MonsterData original do catalogo: todos os atributos sao
## copiados na criacao por from_monster_data(). A logica de turnos e dano fica
## em battle_manager.gd; a exibicao fica em battle_scene.gd.

## Identificador do monstro no catalogo.
var monster_id: StringName = &""
## Nome exibido ao jogador.
var display_name: String = ""
## Elemento principal da criatura (usado para exibicao/cor).
var element: MonsterData.Element = MonsterData.Element.NORMAL
## True quando a criatura tem um segundo elemento (copia de MonsterData).
var has_secondary_element: bool = false
## Elemento secundario (so vale quando has_secondary_element for true).
var secondary_element: MonsterData.Element = MonsterData.Element.NORMAL
## Sprite 32x32 do catalogo.
var sprite: Texture2D
## Vida maxima da batalha (copia de MonsterData.base_hp).
var max_hp: int = 1
## Vida atual da batalha.
var hp: int = 1
## Poder de ataque (copia de MonsterData.base_attack).
var attack: int = 1
## Defesa (copia de MonsterData.base_defense).
var defense: int = 1
## Velocidade (copia de MonsterData.base_speed): define quem comeca.
var speed: int = 1
## True enquanto o efeito de Defender estiver ativo (proximo dano reduzido).
var defending: bool = false
## Ultima acao executada (&"", &"attack" ou &"defend"): a IA nao repete Defender.
var last_action: StringName = &""


## Cria a copia de batalha a partir dos dados do catalogo (o recurso original
## nunca e' modificado). Devolve null se os dados forem invalidos.
static func from_monster_data(data: MonsterData) -> BattleMonster:
	if data == null:
		return null
	var monster := BattleMonster.new()
	monster.monster_id = data.id
	monster.display_name = data.display_name
	monster.element = data.element
	monster.has_secondary_element = data.is_dual_element()
	monster.secondary_element = data.secondary_element
	monster.sprite = data.sprite
	monster.max_hp = maxi(1, data.base_hp)
	monster.hp = monster.max_hp
	monster.attack = maxi(1, data.base_attack)
	monster.defense = maxi(1, data.base_defense)
	monster.speed = maxi(1, data.base_speed)
	monster.defending = false
	return monster


func is_dual_element() -> bool:
	return has_secondary_element and secondary_element != element


## Elementos da copia na ordem: principal e, se houver, o secundario.
func get_elements() -> Array[MonsterData.Element]:
	var elements: Array[MonsterData.Element] = [element]
	if is_dual_element():
		elements.append(secondary_element)
	return elements


## Nomes dos elementos em portugues (ex.: ["Fogo"] ou ["Agua", "Grama"]).
func get_element_names() -> Array[String]:
	var names: Array[String] = []
	for value: MonsterData.Element in get_elements():
		names.append(MonsterData.element_name(value))
	return names


func get_element_name() -> String:
	return " / ".join(get_element_names())


func is_defeated() -> bool:
	return hp <= 0


## Fracao da vida restante (0.0 a 1.0), usada pela IA e pela barra de vida.
func get_hp_ratio() -> float:
	if max_hp <= 0:
		return 0.0
	return clampf(float(hp) / float(max_hp), 0.0, 1.0)


## Aplica dano no HP atual (nunca fica negativo). Devolve o HP restante.
func take_damage(amount: int) -> int:
	if amount > 0:
		hp = maxi(0, hp - amount)
	return hp


## Ativa o efeito de Defender. Nao acumula: continua sendo uma unica reducao.
func start_defending() -> void:
	defending = true


## Consome o efeito de Defender ao receber um ataque. Devolve true se havia efeito.
func consume_defense() -> bool:
	var had_defense: bool = defending
	defending = false
	return had_defense
