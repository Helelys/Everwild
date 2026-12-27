class_name LumonArt
extends RefCounted
## Retratos dos Lumons em pixel fino (2026-12-27): a arte tem 2 pixels por
## pixel da tela. Quem ja' foi redesenhado esta' em FINE; os outros continuam
## no tamanho antigo, entao a troca pode ser feita um por um. As folhas de
## batalha avisam sozinhas (FineSprite.is_fine).

## Redesenhados por art_src/lumons/.
const FINE: Array[StringName] = [
	&"aquarion", &"caldrak", &"caldrak_dark", &"corvrax", &"draeven", &"draknid",
	&"elarion", &"elarion_dark", &"haxe", &"kaedron", &"marinix", &"marinix_dark",
	&"marionyx", &"morvane", &"myrthalis", &"nerith", &"noctalis", &"nymbryalis",
	&"nyxune", &"ravok", &"ravok_dark", &"rokthar", &"rokthar_dark", &"spectrion",
	&"spectrion_b", &"sylvanin", &"sylvarn", &"terrabell", &"thalassor", &"tidepuff",
	&"tidepuff_dark", &"umbrax", &"varkhan", &"varkoth", &"verdaryn", &"veydrak",
	&"veydrak_dark", &"zarveth", &"zarveth_dark",
]
const PORTRAIT_SUFFIX := "_portrait"


static func is_fine(texture: Texture2D) -> bool:
	if texture == null:
		return false
	var file := texture.resource_path.get_file().get_basename()
	return file.ends_with(PORTRAIT_SUFFIX) and StringName(file.trim_suffix(PORTRAIT_SUFFIX)) in FINE


## Tamanho do retrato na tela.
static func size_of(texture: Texture2D) -> Vector2:
	if texture == null:
		return Vector2.ZERO
	return texture.get_size() * (FineBox.UNIT if is_fine(texture) else 1.0)


## Poe o retrato em tamanho real, nitido em qualquer janela.
static func show(rect: TextureRect, texture: Texture2D) -> void:
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sharpen(rect, is_fine(texture))
	rect.size = size_of(texture)


## Liga ou desliga a nitidez do pixel fino num desenho.
static func sharpen(item: CanvasItem, fine: bool) -> void:
	if fine:
		FineBox.dress(item)
	else:
		item.material = null
		item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
