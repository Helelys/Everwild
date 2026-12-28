extends SceneTree
## Validacao da Etapa 23 (2026-12-21): nas casas e lojas, E entra e andar para
## fora sai. Joga com as acoes de verdade (andar e "interact") em cada predio.
##   godot --headless --path . --script res://tools/validate_stage23.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
## [mapa de fora, interior, ponto de entrada la' dentro]
const DOORS: Array = [
	[&"town", &"shop", &"from_town"],
	[&"town", &"smithy", &"from_town"],
	[&"town", &"hospital", &"from_town"],
	[&"town", &"furniture_shop", &"from_town"],
	[&"town", &"house_a", &"from_town"],
	[&"town", &"house_b", &"from_town"],
	[&"town", &"house_c", &"from_town"],
	[&"town", &"atelier", &"from_town"],
	[&"farm", &"cabin", &"from_farm"],
]

var _failures := 0
var _regions: RegionManager
var _player: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	print("[ OK ] " if condition else "[FALHA] ", description)
	if not condition:
		_failures += 1


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _run() -> void:
	print("=== Validação da Etapa 23 (E para entrar, andar para sair) ===")
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(6)
	_regions = main.get_node("Regions") as RegionManager
	_player = _regions.get_player()
	for entry: Array in DOORS:
		await _check_door(entry[0], entry[1], entry[2])
	main.queue_free()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_door(outside: StringName, inside: StringName, entry: StringName) -> void:
	print("--- %s ---" % inside)
	var street := StringName("from_%s" % inside)
	_regions.change_region(outside, street)
	await _physics(4)
	# Fora: andar contra a porta nao entra; E entra.
	await _walk(&"move_up", outside, 40)
	_check(_regions.get_current_region_id() == outside, "andar até a porta de %s não entra sozinho" % inside)
	await _press_e()
	_check(_regions.get_current_region_id() == inside and _regions.get_current_spawn_id() == entry,
		"E na porta entra em %s" % inside)
	if _regions.get_current_region_id() != inside:
		return
	# Dentro: parado nada acontece, E nao sai e nao ha' aviso de E na porta.
	await _physics(40)
	_check(_regions.get_current_region_id() == inside, "chegar em %s não devolve para a rua" % inside)
	var exit := _exit_of(_regions.get_current_instance())
	_check(exit != null and exit.walk_through and not (exit.get_node("Prompt") as Label).visible,
		"a porta de dentro de %s não pede E" % inside)
	await _walk(&"move_up", inside, 6)
	await _press_e()
	_check(_regions.get_current_region_id() == inside, "E dentro de %s não sai" % inside)
	await _walk(&"move_down", inside, 90)
	_check(_regions.get_current_region_id() == outside and _regions.get_current_spawn_id() == street,
		"andar para fora sai de %s para a rua" % inside)
	await _physics(40)
	_check(_regions.get_current_region_id() == outside, "depois de sair de %s fica na rua" % inside)


## Anda ate' `frames` passos de fisica, parando se a regiao mudar.
func _walk(action: StringName, region: StringName, frames: int) -> void:
	Input.action_press(action)
	for i in frames:
		await physics_frame
		if _regions.get_current_region_id() != region:
			break
	Input.action_release(action)
	await _physics(2)


func _press_e() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = pressed
		Input.parse_input_event(event)
		await _physics(3)


func _exit_of(region: Node) -> Node2D:
	for node in get_nodes_in_group(&"region_exits"):
		if region.is_ancestor_of(node):
			return node as Node2D
	return null
