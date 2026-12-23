class_name TroughSpot
extends InteractSpot
## Cocho de racao (2026-12-23) do galinheiro e do celeiro. E ou F poem a racao da
## mochila (main.gd, _on_spot_used); o aviso mostra quanto ha'. Regras em Ranch.

@export var full_texture: Texture2D
@export var empty_texture: Texture2D


func show_feed(amount: int, capacity: int) -> void:
	($Sprite as Sprite2D).texture = full_texture if amount > 0 else empty_texture
	(get_node(^"Prompt") as Label).text = "E  %d/%d" % [amount, capacity]
