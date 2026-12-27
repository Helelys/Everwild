class_name SeasonalTrees
extends RefCounted
## Troca a copa dos carvalhos verdes pela arvore da estacao (2026-12-22).
##
## Vale para todo Sprite2D cujo desenho original e' o carvalho verde
## (props/tree.png ou props/tree_big.png): cada um sorteia, pela posicao, uma
## das arvores da estacao em TreeCatalog (sempre a mesma no mesmo lugar). O pe'
## da arvore fica no mesmo ponto (o deslocamento acompanha a altura do desenho).
## Pinheiros e as outras arvores nao mudam. O desenho original fica guardado
## nos metadados do sprite, entao aplicar de novo (outra estacao) funciona.
## Nas regioes em pixel fino (RegionBase.fine_art) usa a folha nova, pela metade
## da escala, das arvores que ja' tem uma.

const ORIGINAL_META: StringName = &"season_original_texture"
## Estacao ja' aplicada na regiao (aplicar de novo a mesma nao percorre as arvores).
const APPLIED_META: StringName = &"season_applied"
const OFFSET_META: StringName = &"season_original_offset"
const OAKS: Array[String] = [
	"res://assets/environment/props/tree.png",
	"res://assets/environment/props/tree_big.png",
]


## Aplica a estacao `season` em todos os carvalhos dentro de `root`. Devolve quantos mudaram.
static func apply(root: Node, season: StringName) -> int:
	if root == null:
		return 0
	if root.get_meta(APPLIED_META, &"") == season:
		return 0
	root.set_meta(APPLIED_META, season)
	var options := TreeCatalog.textures_for(season)
	var fine_region := FineNature.applies_to(root)
	var changed := 0
	for node in root.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if not _is_oak(sprite):
			continue
		var original: Texture2D = sprite.get_meta(ORIGINAL_META) if sprite.has_meta(ORIGINAL_META) else sprite.texture
		var base_offset: Vector2 = sprite.get_meta(OFFSET_META) if sprite.has_meta(OFFSET_META) else sprite.offset
		sprite.set_meta(ORIGINAL_META, original)
		sprite.set_meta(OFFSET_META, base_offset)
		var target := original
		if not options.is_empty():
			var pick: int = absi(hash(Vector2i(sprite.global_position.round()))) % options.size()
			target = load(options[pick]) as Texture2D
		var before := sprite.texture
		# Pe' no mesmo lugar: o fundo do desenho novo fica onde estava o do original.
		var bottom := base_offset.y + original.get_height() * 0.5
		if not (fine_region and FineNature.dress(sprite, target.resource_path, bottom)):
			sprite.texture = target
			sprite.scale = Vector2.ONE
			sprite.offset = Vector2(base_offset.x, roundf(bottom - target.get_height() * 0.5))
		changed += int(sprite.texture != before)
	return changed


static func _is_oak(sprite: Sprite2D) -> bool:
	if sprite.has_meta(ORIGINAL_META):
		return true
	return sprite.texture != null and sprite.texture.resource_path in OAKS
