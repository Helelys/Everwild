class_name CutsceneActor
extends Node2D
## Figurante de cutscene (2026-12-21): um morador desenhado com as animacoes de
## um SpriteFrames (idle_<direcao>, walk_<direcao>), sem rotina, colisao nem
## conversa. O CutscenePlayer cria, move e apaga.

var sprite: AnimatedSprite2D
var _facing: StringName = &"down"
var _walking: bool = false


func setup(frames: SpriteFrames, facing: Vector2 = Vector2.DOWN) -> void:
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = frames
	sprite.centered = true
	sprite.offset = Vector2(0, -12)
	add_child(sprite)
	face(facing)


func face(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		_facing = Npc._direction_name(direction)
	_play()


func set_walking(walking: bool) -> void:
	_walking = walking
	_play()


func get_facing() -> StringName:
	return _facing


func _play() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var anim := StringName(("walk_" if _walking else "idle_") + String(_facing))
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)
