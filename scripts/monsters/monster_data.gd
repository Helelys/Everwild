class_name MonsterData
extends Resource
## Dados de um monstro (criatura) do jogo.
##
## Recurso reutilizavel: cada monstro e' um arquivo .tres proprio gerado por
## tools/generate_resources.gd (a partir dos sprites criados em
## tools/generate_pixel_art.gd) e registrado em monster_catalog.gd. Os
## atributos sao dados de base: o combate sempre trabalha em copias
## (battle_monster.gd), nunca neste recurso.
##
## Uma criatura pode ter um ou dois elementos (Etapa 7): `element` e' sempre o
## principal (usado em cores e na selecao) e `secondary_element` so vale quando
## `has_secondary_element` for true (ex.: Agua + Grama). Recursos antigos, com
## apenas `element`, continuam validos.

## STONE (Pedra, 2026-12-21) entrou no fim para os .tres antigos continuarem
## com os mesmos numeros.
enum Element { FIRE, GRASS, WATER, NORMAL, STONE }

## Identificador unico do monstro (usado em encontros, selecao e estado).
@export var id: StringName = &""
## Nome exibido ao jogador.
@export var display_name: String = ""
## Elemento principal da criatura (fogo, grama, agua, normal ou pedra).
@export var element: Element = Element.NORMAL
## True quando a criatura possui um segundo elemento.
@export var has_secondary_element: bool = false
## Elemento secundario (ignorado enquanto has_secondary_element for false).
@export var secondary_element: Element = Element.NORMAL
## Descricao curta exibida na selecao inicial.
@export_multiline var description: String = ""
## Sprite 32x32 em Pixel Art (gerado por tools/generate_pixel_art.gd).
@export var sprite: Texture2D
## Vida base.
@export var base_hp: int = 1
## Ataque fisico base (golpes fisicos: garras, mordidas, investidas).
@export var base_attack: int = 1
## Ataque especial base (golpes especiais: fogo cuspido, jatos, petalas).
@export var base_sp_attack: int = 1
## Defesa fisica base.
@export var base_defense: int = 1
## Defesa especial base.
@export var base_sp_defense: int = 1
## Velocidade base.
@export var base_speed: int = 1
## Chance (em %) de deixar um rubi com a propria alma ao ser derrotado.
@export_range(0, 100, 1) var soul_chance: int = 60


## True quando o monstro tem um segundo elemento valido (diferente do primeiro).
func is_dual_element() -> bool:
	return has_secondary_element and secondary_element != element


## Elementos da criatura na ordem: principal e, se houver, o secundario.
func get_elements() -> Array[Element]:
	var elements: Array[Element] = [element]
	if is_dual_element():
		elements.append(secondary_element)
	return elements


## Nomes dos elementos em portugues, na ordem (ex.: ["Água", "Grama"]).
func get_element_names() -> Array[String]:
	var names: Array[String] = []
	for value: Element in get_elements():
		names.append(element_name(value))
	return names


## True se o elemento informado for o principal ou o secundario.
func has_element(value: Element) -> bool:
	return element == value or (is_dual_element() and secondary_element == value)


## Nome do elemento em portugues (ex.: "Fogo"; duplos: "Água / Grama").
func get_element_name() -> String:
	return " / ".join(get_element_names())


## Nome de exibicao de um elemento.
static func element_name(value: Element) -> String:
	match value:
		Element.FIRE:
			return "Fogo"
		Element.GRASS:
			return "Grama"
		Element.WATER:
			return "Água"
		Element.NORMAL:
			return "Normal"
		Element.STONE:
			return "Pedra"
	return "Normal"
