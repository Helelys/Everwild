class_name FineSprite
extends RefCounted
## Pixel fino (2026-12-26): a arte nova tem 2 pixels por pixel do mundo. A
## folha avisa isso no proprio SpriteFrames (metadado `fine_offset`), e quem
## desenha personagens chama `dress`: folhas antigas continuam como sempre.

## Metadado do SpriteFrames: deslocamento (em pixels finos) do meio do quadro
## ate' os pes.
const META_OFFSET: StringName = &"fine_offset"
const SCALE := Vector2(0.5, 0.5)
## Folha antiga: quadro de 16x24 com os pes na borda de baixo.
const OLD_OFFSET := Vector2(0, -12)


static func is_fine(frames: SpriteFrames) -> bool:
	return frames != null and frames.has_meta(META_OFFSET)


## Poe a folha no sprite, com a escala e os pes certos para o tipo de arte.
static func dress(sprite: AnimatedSprite2D, frames: SpriteFrames) -> void:
	var fine := is_fine(frames)
	sprite.sprite_frames = frames
	sprite.centered = true
	sprite.scale = SCALE if fine else Vector2.ONE
	sprite.offset = frames.get_meta(META_OFFSET) if fine else OLD_OFFSET
