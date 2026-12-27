class_name CoconutPalm
extends StaticBody2D
## Coqueiro da praia (2026-12-22). Nao e' cortado nem quebrado (fora da
## fazenda nada quebra): so' bloqueia a passagem e, se for desenhado com cocos,
## pode dar um Coco por dia. A cada dia cada coqueiro tem `coconut_chance` de
## ter um coco maduro; o sorteio e' fixo para o par (coqueiro, dia), entao
## tentar de novo no mesmo dia nao muda o resultado. Colhido, so' no dia seguinte.
## Quem colhe e' main.gd (F ou botao direito olhando para o coqueiro).

const GROUP: StringName = &"coconut_palms"
## Desenhos em pixel fino (art_src/scenery/beach_props.mjs): com cocos e sem.
const FINE_ART := "res://art/farm/beach/palm_%d.png"
const FINE_WITH_COCONUTS: Array[int] = [0, 1, 2, 3, 4, 5]
const FINE_BARE: Array[int] = [6, 7, 8, 9]
## Linha do pe' no desenho fino, contada de cima (px da arte).
const FINE_FOOT := 146

## Identificador unico no mapa (guardado no GameState com o dia da colheita).
@export var palm_id: StringName = &""
## True se a arte tem cocos (os outros nunca dao coco).
@export var has_coconuts: bool = true
## Chance por dia de ter um coco maduro.
@export_range(0.0, 1.0, 0.01) var coconut_chance: float = 0.25
## Semente do sorteio diario (a mesma para todos os coqueiros da praia).
@export var roll_seed: int = 20261222
## Balanco ao ser clicado: inclinacao maxima (radianos) e duracao (segundos).
@export var sway_angle: float = 0.07
@export var sway_time: float = 0.7

var _sway: Tween


func _ready() -> void:
	add_to_group(GROUP)
	if FineNature.applies_to(self):
		_dress()


## Cada coqueiro tem sempre o mesmo desenho, escolhido pelo `palm_id`; quem nao
## da' coco aparece sem cocos.
func _dress() -> void:
	var sprite := get_node_or_null("Sprite") as Sprite2D
	if sprite == null:
		return
	var options := FINE_WITH_COCONUTS if has_coconuts else FINE_BARE
	sprite.texture = load(FINE_ART % options[absi(hash(String(palm_id))) % options.size()])
	sprite.scale = FineSprite.SCALE
	sprite.offset = Vector2(0, sprite.texture.get_height() * 0.5 - FINE_FOOT)


## True se hoje este coqueiro tem um coco para colher.
func has_coconut(day: int) -> bool:
	if not has_coconuts or GameState.get_coconut_day(palm_id) == day:
		return false
	return roll(day) < coconut_chance


## Sorteio fixo de 0..1 para o dia (mesmo coqueiro + mesmo dia = mesmo valor).
func roll(day: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([roll_seed, String(palm_id), day])
	return rng.randf()


## Colhe o coco de hoje. Devolve true se havia um.
func harvest(day: int) -> bool:
	if not has_coconut(day):
		return false
	GameState.set_coconut_day(palm_id, day)
	return true


## Balanca o coqueiro (o tronco gira pela base): chamado ao usar F ou o botao
## direito nele, com ou sem coco. Um balanco por vez; outro clique recomeca.
func sway() -> void:
	var sprite := get_node_or_null("Sprite") as Node2D
	if sprite == null:
		return
	if _sway != null and _sway.is_valid():
		_sway.kill()
	sprite.rotation = 0.0
	_sway = create_tween().set_trans(Tween.TRANS_SINE)
	var lean := -sway_angle if sprite.get("flip_h") else sway_angle
	_sway.tween_property(sprite, ^"rotation", lean, sway_time * 0.2).set_ease(Tween.EASE_OUT)
	_sway.tween_property(sprite, ^"rotation", -lean * 0.6, sway_time * 0.3).set_ease(Tween.EASE_IN_OUT)
	_sway.tween_property(sprite, ^"rotation", lean * 0.3, sway_time * 0.25).set_ease(Tween.EASE_IN_OUT)
	_sway.tween_property(sprite, ^"rotation", 0.0, sway_time * 0.25).set_ease(Tween.EASE_IN)


## True enquanto o coqueiro esta' balancando (usado pelos testes).
func is_swaying() -> bool:
	return _sway != null and _sway.is_valid() and _sway.is_running()
