class_name CutscenePlayer
extends Node
## Toca cutscenes descritas como lista de passos (2026-12-21). Cada passo e' um
## Dictionary com "do" e os seus campos:
##   region  id, spawn, facing   troca de mapa (apaga os figurantes); alone = sem moradores
##           por perto (quem toca a cena esconde, ver main._play_friend_scene)
##   fade    alpha              escurece (1) ou clareia (0) a tela
##   card    text, time         letreiro sobre a tela preta ("Horas depois...")
##   wait    time
##   time    day, minute        acerta o relogio do jogo
##   pass    minutes ou to      passam tantos minutos, ou ate' o minuto `to` se ainda for cedo
##   spawn   id, frames, at, facing     figurante (CutsceneActor)
##   prop    id, texture, at, fine, drop   objeto de cena (Sprite2D), ex.: onibus; fine = pixel
##           fino; drop = quanto o desenho desce abaixo do ponto (barco com gente em cima);
##           glow = tamanho da luz em volta (fogueira)
##   lumon   id, frames, at, flip, anim   um Lumon parado (folha de batalha; com anim, a
##           folha de andar pelo mapa, no tamanho dela)
##   walk    who, to (ponto ou lista), speed   anda ate' o(s) ponto(s)
##   move    who, to, time      desliza um objeto ate' o ponto
##   face    who, dir
##   show / hide  who
##   say     speaker, lines     fala na caixa de dialogo (espera o fim)
##   choice  speaker, lines, options    pergunta com botoes; cada opcao tem "text" e a
##           resposta: "lines" (e "speaker", se nao for o mesmo)
##   music   track              troca a musica (quem tocou a cena devolve a do lugar)
##   call    fn                 Callable
## "who" e' &"player" (o protagonista) ou o id de um figurante/objeto. Textos
## passam por PlayerProfile.fmt ({nome}, {fazenda}, {ele|ela|elu}).
##
## Segurar Esc por SKIP_HOLD segundos pula: o passo atual termina na hora e os
## seguintes nao rodam; quem tocou decide o estado final (sinal finished).

## Fim da cutscene (skipped = pulada com Esc).
signal finished(skipped: bool)

const Palette := preload("res://scripts/art/palette.gd")
const PLAYER: StringName = &"player"
const SKIP_ACTION: StringName = &"ui_cancel"
const SKIP_HOLD := 1.0
const DEFAULT_WALK_SPEED := 46.0
const DEFAULT_CARD_TIME := 1.8
## Lumon no mapa: tamanho perto do da batalha e distancia do meio aos pes.
const LUMON_SCALE := 0.6
## Luz da fogueira dos encontros.
const GLOW_ENERGY := 0.9
const LUMON_FEET := 27.0

var _regions: RegionManager
var _ui: Node
var _clock: DayClock
var _fade: Callable
var _actors: Dictionary = {}
var _running: bool = false
var _skipped: bool = false
var _hold: float = 0.0


## regions/ui/clock do jogo; fade: Callable(alpha) aguardavel (main._fade_to).
func bind(regions: RegionManager, ui: Node, clock: DayClock, fade: Callable) -> void:
	_regions = regions
	_ui = ui
	_clock = clock
	_fade = fade


func is_running() -> bool:
	return _running


func was_skipped() -> bool:
	return _skipped


func get_actor(id: StringName) -> Node2D:
	return _actors.get(id, null) as Node2D


## Toca os passos em ordem; emite finished ao terminar ou ao ser pulada.
func play(steps: Array) -> void:
	if _running:
		return
	_running = true
	_skipped = false
	_hold = 0.0
	if _ui != null and _ui.has_method("set_cutscene_mode"):
		_ui.call("set_cutscene_mode", true)
	_set_player_puppet(true)
	for step: Dictionary in steps:
		if _skipped:
			break
		await _run(step)
	_clear_actors()
	if _ui != null and _ui.has_method("set_skip_progress"):
		_ui.call("set_skip_progress", 0.0)
	_running = false
	finished.emit(_skipped)


## Pula o resto (o mesmo que segurar Esc).
func skip() -> void:
	if not _running or _skipped:
		return
	_skipped = true
	if _ui != null and bool(_ui.call("is_dialog_open")):
		(_ui.call("get_dialog_box") as Node).call("close")


func _process(delta: float) -> void:
	if not _running or _skipped:
		return
	if Input.is_action_pressed(SKIP_ACTION):
		_hold += delta
	else:
		_hold = maxf(0.0, _hold - delta * 2.0)
	if _ui != null and _ui.has_method("set_skip_progress"):
		_ui.call("set_skip_progress", _hold / SKIP_HOLD)
	if _hold >= SKIP_HOLD:
		skip()


# ------------------------------------------------------------------ passos

func _run(step: Dictionary) -> void:
	match String(step.get("do", "")):
		"region":
			_clear_actors()
			_regions.change_region(step["id"], step.get("spawn", &""))
			await get_tree().process_frame
			_set_player_puppet(true)
			if step.has("facing"):
				_face(PLAYER, step["facing"])
		"fade":
			if _fade.is_valid():
				await _fade.call(float(step.get("alpha", 1.0)))
		"card":
			_ui.call("show_card", PlayerProfile.fmt(String(step.get("text", ""))))
			await _wait(float(step.get("time", DEFAULT_CARD_TIME)))
			_ui.call("hide_card")
		"wait":
			await _wait(float(step.get("time", 0.5)))
		"time":
			if _clock != null:
				_clock.set_time(int(step.get("day", 1)), int(step.get("minute", 360)))
		"pass":
			if _clock != null:
				_clock.set_time(_clock.day, maxi(_clock.minute + int(step.get("minutes", 0)), int(step.get("to", 0))))
		"spawn":
			_spawn_actor(step)
		"prop":
			_spawn_prop(step)
		"lumon":
			_spawn_lumon(step)
		"walk":
			await _walk(step.get("who", PLAYER), step["to"], float(step.get("speed", DEFAULT_WALK_SPEED)))
		"move":
			await _move(step.get("who", &""), step["to"], float(step.get("time", 1.0)))
		"face":
			_face(step.get("who", PLAYER), step.get("dir", Vector2.DOWN))
		"show", "hide":
			var node := _node(step.get("who", PLAYER))
			if node != null:
				node.visible = String(step["do"]) == "show"
		"say":
			await _say(String(step.get("speaker", "{nome}")), step.get("lines", []))
		"choice":
			await _choose(step)
		"music":
			MusicPlayer.request(self, StringName(step["track"]))
		"call":
			var fn: Callable = step.get("fn", Callable())
			if fn.is_valid():
				await fn.call()
		_:
			push_warning("CutscenePlayer: passo desconhecido %s" % str(step))


func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not _skipped:
		await get_tree().process_frame
		left -= get_process_delta_time()


## Pergunta e resposta. A escolha so' muda a conversa: nenhuma fecha caminho.
func _choose(step: Dictionary) -> void:
	var options: Array = step["options"]
	var speaker := String(step.get("speaker", "{nome}"))
	var picked := await _say(speaker, step.get("lines", []), options.map(func(option: Dictionary) -> String: return option["text"]))
	if picked >= 0:
		await _say(String(options[picked].get("speaker", speaker)), options[picked].get("lines", []))


func _say(speaker: String, lines: Array, choices: Array = []) -> int:
	if _skipped or _ui == null or lines.is_empty():
		return -1
	var text := PackedStringArray()
	for line: String in lines:
		text.append(PlayerProfile.fmt(line))
	_ui.call("open_dialog", PlayerProfile.fmt(speaker), text, PlayerProfile.fmt_lines(PackedStringArray(choices)))
	var box := _ui.call("get_dialog_box") as Node
	if box == null or not bool(_ui.call("is_dialog_open")):
		return -1
	await box.finished
	return int(box.call("get_choice"))


## Anda em linha reta por cada ponto (ignora colisoes: e' cena).
func _walk(who: StringName, to: Variant, speed: float) -> void:
	var node := _node(who)
	if node == null:
		return
	var points: Array = to if to is Array else [to]
	for point: Vector2 in points:
		while not _skipped and node.global_position.distance_to(point) > 0.5:
			var direction := (point - node.global_position).normalized()
			_set_walking(who, direction, true)
			await get_tree().process_frame
			node.global_position = node.global_position.move_toward(point, speed * get_process_delta_time())
		if _skipped:
			break
	_set_walking(who, Vector2.ZERO, false)


func _move(who: StringName, to: Vector2, seconds: float) -> void:
	var node := _node(who)
	if node == null:
		return
	var from := node.global_position
	var t := 0.0
	while t < seconds and not _skipped:
		await get_tree().process_frame
		t += get_process_delta_time()
		node.global_position = from.lerp(to, clampf(t / seconds, 0.0, 1.0))


# ------------------------------------------------------------------ atores

func _node(who: StringName) -> Node2D:
	if who == PLAYER:
		return _player()
	return _actors.get(who, null) as Node2D


func _player() -> Player:
	return get_tree().get_first_node_in_group(&"player") as Player


func _set_player_puppet(on: bool) -> void:
	var player := _player()
	if player != null:
		player.set_puppet(on)


func _face(who: StringName, direction: Vector2) -> void:
	var node := _node(who)
	if node is Player:
		(node as Player).puppet_step(direction, false)
	elif node is CutsceneActor:
		(node as CutsceneActor).face(direction)


func _set_walking(who: StringName, direction: Vector2, walking: bool) -> void:
	var node := _node(who)
	if node is Player:
		(node as Player).puppet_step(direction, walking)
	elif node is CutsceneActor:
		var actor := node as CutsceneActor
		if direction != Vector2.ZERO:
			actor.face(direction)
		actor.set_walking(walking)


func _stage() -> Node2D:
	var region := _regions.get_current_instance() as RegionBase if _regions != null else null
	if region == null:
		return null
	var entities := region.get_entities()
	return entities if entities != null else region


func _spawn_actor(step: Dictionary) -> void:
	var stage := _stage()
	var frames := load(String(step["frames"])) as SpriteFrames
	if stage == null or frames == null:
		return
	var actor := CutsceneActor.new()
	actor.name = "Cutscene_" + String(step["id"])
	stage.add_child(actor)
	actor.global_position = step.get("at", Vector2.ZERO)
	actor.setup(frames, step.get("facing", Vector2.DOWN))
	_actors[StringName(step["id"])] = actor


func _spawn_prop(step: Dictionary) -> void:
	var stage := _stage()
	var texture := load(String(step["texture"])) as Texture2D
	if stage == null or texture == null:
		return
	var prop := Sprite2D.new()
	prop.name = "Cutscene_" + String(step["id"])
	prop.texture = texture
	prop.centered = true
	prop.offset = Vector2(0, -texture.get_height() / 2.0 + float(step.get("drop", 0.0)))
	stage.add_child(prop)
	prop.global_position = step.get("at", Vector2.ZERO)
	if bool(step.get("fine", false)):
		prop.scale = FineSprite.SCALE
	if step.has("glow"):
		prop.add_child(GlowLight.make("Glow", int(step["glow"] / prop.scale.x), Palette.GOLD_AMBER, GLOW_ENERGY))
	_actors[StringName(step["id"])] = prop


func _spawn_lumon(step: Dictionary) -> void:
	var stage := _stage()
	var frames := load(String(step["frames"])) as SpriteFrames
	if stage == null or frames == null:
		return
	var body := Node2D.new()
	body.name = "Cutscene_" + String(step["id"])
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	var anim: StringName = step.get("anim", &"")
	if anim != &"":
		FineSprite.dress(sprite, frames)
	else:
		var fine := FineSprite.is_fine(frames)
		LumonArt.sharpen(sprite, fine)
		sprite.scale = Vector2.ONE * LUMON_SCALE * (FineBox.UNIT if fine else 1.0)
		sprite.position.y = -LUMON_FEET * LUMON_SCALE
	sprite.flip_h = bool(step.get("flip", false))
	body.add_child(sprite)
	stage.add_child(body)
	body.global_position = step.get("at", Vector2.ZERO)
	sprite.play(anim if anim != &"" else &"idle")
	_actors[StringName(step["id"])] = body


func _clear_actors() -> void:
	for id: StringName in _actors:
		var node := _actors[id] as Node
		if is_instance_valid(node):
			node.queue_free()
	_actors.clear()
