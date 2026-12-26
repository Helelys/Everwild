class_name Footsteps
extends Node
## Som dos passos do jogador (2026-12-24): um a cada tantos pixels andados, para
## acompanhar o ritmo andando, correndo ou numa cena. Quem diz em que chao ele
## pisa e' `surface` (main.gd liga em StepSurface).

## Distancia (px) entre dois passos: correndo o passo e' mais longo.
const WALK_STRIDE := 27.0
const RUN_STRIDE := 38.0
## Acima disso num quadro e' teletransporte (troca de mapa, cama), nao passo.
const JUMP := 14.0
const RUN_VOLUME := 1.5

## Devolve o id do som do chao atual; sem ela, sem passos.
var surface: Callable

var _body: Player
var _last := Vector2.INF
var _walked := 0.0


func setup(body: Player) -> void:
	_body = body


func _physics_process(_delta: float) -> void:
	if _body == null or not surface.is_valid():
		return
	var moved := _body.global_position.distance_to(_last) if _last != Vector2.INF else INF
	_last = _body.global_position
	if moved > JUMP or _body.is_sitting():
		_walked = 0.0
		return
	if moved < 0.05:
		# Parado: o proximo passo sai logo que ele volta a andar.
		_walked = WALK_STRIDE * 0.7
		return
	_walked += moved
	var running := _body.velocity.length() > (Player.MAX_SPEED + Player.RUN_SPEED) * 0.5
	if _walked >= (RUN_STRIDE if running else WALK_STRIDE):
		_walked = 0.0
		SfxPlayer.play(StringName(surface.call()), RUN_VOLUME if running else 0.0)
