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
## com os mesmos numeros. GHOST (Fantasma) e DARK (2026-12-27), idem.
enum Element { FIRE, GRASS, WATER, NORMAL, STONE, GHOST, DARK }

## Identificador unico do monstro (usado em encontros, selecao e estado).
@export var id: StringName = &""
## Nome exibido ao jogador.
@export var display_name: String = ""
## Elemento principal da criatura (fogo, grama, agua, normal, pedra, fantasma ou dark).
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
## Outras aparencias da mesma especie (2026-12-27): pastas de art/ alem da
## propria. So' o desenho muda; atributos, golpes e nome sao os mesmos.
@export var variants: Array[StringName] = []


## Quantas aparencias a especie tem (1 = so' a normal).
func variant_count() -> int:
	return variants.size() + 1


## Pasta da arte da aparencia (0 = a normal; numero invalido tambem).
func art_id(variant: int = 0) -> StringName:
	return variants[variant - 1] if variant > 0 and variant <= variants.size() else id


## Sorteia a aparencia de um selvagem, todas com a mesma chance. Especie de uma
## aparencia so' nao gasta sorteio.
func roll_variant(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(0, variants.size()) if not variants.is_empty() else 0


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
		Element.GHOST:
			return "Fantasma"
		Element.DARK:
			return "Dark"
	return "Normal"
