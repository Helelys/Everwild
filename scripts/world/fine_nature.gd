class_name FineNature
extends RefCounted
## Cenario em pixel fino (2026-12-26): troca o desenho das plantas, pedras,
## construcoes e da arvore de pedra nas regioes ja' redesenhadas (RegionBase.fine_art). As
## cenas dos objetos sao as mesmas em todas as regioes; colisoes, pes e regras
## nao mudam, so' a imagem. A arte vem de art_src/scenery/.

const DIR := "res://art/farm/%s/%s"
## Pasta da arte antiga -> pasta da arte nova (mesmo nome de arquivo).
const FOLDERS := {
	"res://assets/environment/trees": "trees",
	"res://assets/environment/props": "props",
	"res://assets/environment/rocks": "rocks",
	"res://assets/environment/ores": "ores",
	"res://art/heart/sprites": "heart",
	"res://assets/objects": "buildings",
	"res://assets/town": "buildings",
	"res://art/tavern": "buildings",
	"res://art/village/sprites": "village",
	"res://art/computer/sprites": "home",
	"res://assets/environment/cave": "cave",
}
## Moveis: mesmas pastas de origem, guardados separados das construcoes.
const HOME := "home"
const HOME_FROM: Array[String] = ["res://assets/objects", "res://assets/town", "res://art/tavern"]
## Pastas de quem nunca troca de desenho durante o jogo: a regiao veste ao abrir.
const STILL: Array[String] = ["res://assets/environment/props", "res://assets/objects", "res://assets/town",
	"res://art/tavern", "res://art/computer/sprites"]
## Segundo desenho, para quem esta' espelhado no mapa.
const SECOND := "_b"


## A regiao de `node` ja' foi redesenhada? (No editor, sempre a arte antiga.)
static func applies_to(node: Node) -> bool:
	if Engine.is_editor_hint():
		return false
	var region := node
	while region != null and not region is RegionBase:
		region = region.get_parent()
	return region != null and (region as RegionBase).fine_art


## Caminho do desenho novo de `path`, ou "" se ainda nao foi feito.
static func path_for(path: String, mirrored: bool = false) -> String:
	var folder: String = FOLDERS.get(path.get_base_dir(), "")
	if folder.is_empty():
		return ""
	var fine := DIR % [folder, path.get_file()]
	if path.get_base_dir() in HOME_FROM and not ResourceLoader.exists(fine):
		fine = DIR % [HOME, path.get_file()]
	var second := "%s%s.%s" % [fine.get_basename(), SECOND, fine.get_extension()]
	if mirrored and ResourceLoader.exists(second):
		return second
	return fine if ResourceLoader.exists(fine) else ""


## Poe em `sprite` a versao nova de `path`, com o fundo do desenho em `bottom`
## (px do mundo). Devolve false, sem mexer em nada, se ela ainda nao existe.
static func dress(sprite: Sprite2D, path: String, bottom: float) -> bool:
	var mirrored := is_mirrored(sprite)
	var fine := path_for(path, mirrored)
	if fine.is_empty():
		return false
	sprite.texture = load(fine) as Texture2D
	# Desfaz o espelho do objeto: a luz vem sempre da esquerda.
	sprite.scale = FineSprite.SCALE * Vector2(-1.0 if mirrored else 1.0, 1.0)
	sprite.offset = Vector2(0, roundf(bottom / FineSprite.SCALE.y - sprite.texture.get_height() * 0.5))
	return true


## Desenho novo de uma peca de parede da caverna; `side` = "", "south", "right" ou "tip".
static func cave_wall(piece: String, side: String = "") -> String:
	return DIR % ["cave", "wall_%s%s.png" % [piece, "" if side.is_empty() else "_" + side]]


static func is_mirrored(sprite: Sprite2D) -> bool:
	var parent := sprite.get_parent() as Node2D
	return parent != null and parent.scale.x < 0.0


## Pinheiros, arbustos, poco, caixa de venda e moveis fixos da regiao. A casa do jogador,
## as pedras, as arvores da estacao e a arvore de pedra se vestem sozinhas, porque trocam de desenho durante o jogo.
static func dress_props(region: Node) -> void:
	for node in region.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture == null or sprite.texture.resource_path.get_base_dir() not in STILL:
			continue
		if sprite.has_meta(SeasonalTrees.ORIGINAL_META):
			continue
		dress(sprite, sprite.texture.resource_path, sprite.offset.y + sprite.texture.get_height() * 0.5)
