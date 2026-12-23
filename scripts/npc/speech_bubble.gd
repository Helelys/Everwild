class_name SpeechBubble
extends Sprite2D
## Balao de conversa sobre a cabeca de um morador (2026-12-23): mostra um
## desenho por um instante e some sozinho. Quadros em tools/tavern_art.gd
## (EMOTES).

const SHEET := preload("res://art/tavern/emotes.png")
const FRAMES := 8
const NODE_NAME := "SpeechBubble"
const HOLD := 1.4
## Distancia (px) entre o balao e os pes de quem fala, sem contar o assento.
const HEIGHT := 33.0


## Mostra um balao em `npc` (`topic` < 0 = sorteado). Um por pessoa.
static func pop(npc: Npc, topic: int = -1) -> SpeechBubble:
	var old := npc.get_node_or_null(NODE_NAME)
	if old != null:
		npc.remove_child(old)
		old.queue_free()
	var bubble := SpeechBubble.new()
	bubble.name = NODE_NAME
	bubble.texture = SHEET
	bubble.hframes = FRAMES
	bubble.frame = topic if topic >= 0 else randi() % FRAMES
	bubble.z_index = 30
	npc.add_child(bubble)
	bubble._play(npc.get_node("Sprite") as Node2D)
	return bubble


func _play(body: Node2D) -> void:
	position = body.position - Vector2(0, HEIGHT)
	var rest := position
	scale = Vector2(0.4, 0.4)
	var show := create_tween()
	show.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Dois pulinhos do balao, como quem conta algo.
	for i in 2:
		show.tween_property(self, "position:y", rest.y - 1.0, 0.12)
		show.tween_property(self, "position:y", rest.y, 0.12)
	show.tween_interval(HOLD)
	show.tween_property(self, "modulate:a", 0.0, 0.2)
	show.tween_callback(queue_free)
