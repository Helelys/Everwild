class_name RegionManager
extends Node2D
## Gerencia as regioes do mundo (carregar, ativar e trocar de regiao).
##
## Cada regiao e' uma cena independente com RegionBase na raiz. Apenas uma
## regiao fica ativa por vez: a ativa fica visivel, processando e com colisoes
## ligadas; as inativas ficam ocultas, com processamento desligado e colisoes
## desativadas (o estado interno - plantacoes, etc. - e' preservado em
## memoria). O jogador e' um no unico (grupo "player") reparentado para a
## camada "Entities" da regiao ativa, mantendo o Y-sort correto.
##
## Transicoes: qualquer no do grupo "region_exits" (region_exit.gd) da regiao
## ativa pede a troca pelo sinal transition_requested(target_region, target_spawn).
## Novas regioes entram pelo catalogo (region_catalog.gd), sem alterar este
## script: uma regiao pode vir pronta na cena principal (como a fazenda) ou
## ser instanciada sob demanda (como a floresta).

## Emitido depois que a troca de regiao termina (jogador ja reposicionado).
signal region_changed(region_id: StringName, spawn_id: StringName)
## Uma regiao acabou de ser criada (antes da primeira visita): o jogo salvo
## aplica o retrato dela aqui.
signal instance_created(region_id: StringName, instance: Node2D)

## Grupo dos pontos de passagem entre regioes.
const REGION_EXIT_GROUP: StringName = &"region_exits"
const PLAYER_GROUP: StringName = &"player"
const CAMERA_NODE: String = "Camera2D"
const ANIMATOR_NODE: String = "Sprite"

## Regiao carregada ao iniciar o jogo.
@export var start_region_id: StringName = &"farm"
## Ponto de entrada usado ao iniciar o jogo.
@export var start_spawn_id: StringName = &"default"

var _catalog: Dictionary = {}            # id (StringName) -> RegionData
var _instances: Dictionary = {}          # id (StringName) -> Node2D
var _collision_backups: Dictionary = {}  # instancia -> Array[Dictionary]
var _current_id: StringName = &""
var _current_spawn: StringName = &""
var _player: Node2D


func _ready() -> void:
	_build_catalog()
	# Deferido: garante que a cena principal inteira (jogador, UI, main.gd)
	# ja entrou na arvore antes da primeira ativacao.
	_start.call_deferred()


func _build_catalog() -> void:
	for data: RegionData in RegionCatalog.build_all():
		_catalog[data.id] = data


func _start() -> void:
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if not change_region(start_region_id, start_spawn_id):
		push_error("RegionManager: falha ao iniciar na região '%s'." % start_region_id)
		return
	# Qualquer outra instancia pre-existente comeca inativa.
	for id: StringName in _instances:
		if id == _current_id:
			continue
		var instance := _instances[id] as Node2D
		if instance != null:
			_set_instance_active(instance, false)


## Lista de regioes conhecidas (catalogo).
func get_regions() -> Array[RegionData]:
	var result: Array[RegionData] = []
	for id: StringName in _catalog:
		result.append(_catalog[id])
	return result


func get_region_data(region_id: StringName) -> RegionData:
	return _catalog.get(region_id, null)


func get_current_region_id() -> StringName:
	return _current_id


func get_current_spawn_id() -> StringName:
	return _current_spawn


## No da regiao ativa (cena instanciada), ou null antes da primeira ativacao.
func get_current_instance() -> Node2D:
	return _instances.get(_current_id, null)


## No de uma regiao ja carregada (ou null se ainda nao foi instanciada).
func get_instance(region_id: StringName) -> Node2D:
	return _instances.get(region_id, null)


func get_player() -> Node2D:
	return _player


## Troca a regiao ativa, posicionando o jogador no ponto de entrada indicado.
## Devolve false se a regiao nao existe ou a cena nao carrega.
func change_region(region_id: StringName, spawn_id: StringName = &"") -> bool:
	var data: RegionData = get_region_data(region_id)
	if data == null:
		push_warning("RegionManager: região desconhecida '%s'." % region_id)
		return false
	var target := _ensure_instance(data)
	if target == null:
		return false
	var region := target as RegionBase
	if region == null:
		return false
	# Regiao que se remonta a cada entrada (os andares da caverna).
	if region.has_method("prepare_entry"):
		region.call("prepare_entry", spawn_id)
	var requested: StringName = spawn_id if not String(spawn_id).is_empty() else RegionBase.DEFAULT_SPAWN
	var spawn: StringName = requested
	if not region.has_spawn(spawn):
		spawn = RegionBase.DEFAULT_SPAWN
	var previous := _instances.get(_current_id, null) as Node2D
	if not _activate(region, spawn):
		return false
	_current_id = data.id
	_current_spawn = spawn
	if previous != null and previous != target:
		_set_instance_active(previous, false)
	region_changed.emit(_current_id, _current_spawn)
	return true


## Cria a regiao, se ainda nao existe, sem entrar nela.
func ensure_region(id: StringName) -> Node2D:
	var data := get_region_data(id)
	return _ensure_instance(data) if data != null else null


func _ensure_instance(data: RegionData) -> Node2D:
	if _instances.has(data.id):
		return _instances[data.id]
	var instance := _find_preloaded(data)
	if instance == null:
		var packed := load(data.scene_path) as PackedScene
		if packed == null:
			push_error("RegionManager: falha ao carregar a cena '%s'." % data.scene_path)
			return null
		instance = packed.instantiate() as Node2D
		if instance == null or not (instance is RegionBase):
			push_error("RegionManager: '%s' não tem RegionBase na raiz." % data.scene_path)
			if instance != null:
				instance.free()
			return null
		instance.name = String(data.id).capitalize()
		add_child(instance)
		instance.visible = false
		instance.process_mode = Node.PROCESS_MODE_DISABLED
	(instance as RegionBase).region_id = data.id
	connect_exits(instance)
	_instances[data.id] = instance
	instance_created.emit(data.id, instance)
	return instance


## Regiao que ja veio montada na cena principal (ex.: a fazenda em main.tscn).
func _find_preloaded(data: RegionData) -> Node2D:
	var parent := get_parent()
	if parent == null:
		return null
	for child in parent.get_children():
		if child is RegionBase and child.scene_file_path == data.scene_path:
			return child as Node2D
	return null


## Liga as saidas da regiao (idempotente: main.gd repete quando um predio novo
## aparece na fazenda).
func connect_exits(instance: Node2D) -> void:
	var callback := Callable(self, "_on_transition_requested")
	for node in get_tree().get_nodes_in_group(REGION_EXIT_GROUP):
		if not instance.is_ancestor_of(node):
			continue
		if not node.has_signal("transition_requested"):
			continue
		if not node.is_connected(&"transition_requested", callback):
			node.connect(&"transition_requested", callback)


func _on_transition_requested(target_region: StringName, target_spawn: StringName) -> void:
	if target_region.is_empty() or target_region == _current_id:
		return
	change_region(target_region, target_spawn)


## Ativa a instancia, move o jogador para o ponto de entrada e atualiza a camera.
func _activate(region: RegionBase, spawn_id: StringName) -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		push_error("RegionManager: jogador (grupo 'player') não encontrado.")
		return false
	_set_instance_active(region, true)
	region.refresh_edges()
	var entities := region.get_entities()
	if entities != null and _player.get_parent() != entities:
		_player.reparent(entities)
	_player.global_position = region.get_spawn_position(spawn_id)
	if _player is CharacterBody2D:
		(_player as CharacterBody2D).velocity = Vector2.ZERO
	var animator := _player.get_node_or_null(ANIMATOR_NODE)
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", region.get_spawn_facing(spawn_id))
		if animator.has_method("set_moving"):
			animator.call("set_moving", false)
	var camera := _player.get_node_or_null(CAMERA_NODE) as Camera2D
	if camera != null:
		region.apply_camera_limits(camera)
		camera.make_current()
		camera.reset_smoothing()
		# Reposiciona a camera imediatamente (sem arrastar da regiao anterior).
		camera.force_update_scroll()
	return true


## Liga/desliga visibilidade, processamento e colisoes de uma regiao inteira.
func _set_instance_active(instance: Node2D, active: bool) -> void:
	instance.visible = active
	instance.process_mode = Node.PROCESS_MODE_PAUSABLE if active else Node.PROCESS_MODE_DISABLED
	_set_collisions_active(instance, active)
	# Camadas de tiles com colisao (paredes de terra da fazenda) nao sao
	# CollisionObject2D: desliga a colisao delas junto com a regiao.
	for layer in instance.find_children("*", "TileMapLayer", true, false):
		(layer as TileMapLayer).collision_enabled = active
		# Vale ja': esperando o fim do quadro, os paredoes da regiao anterior
		# ainda empurravam o jogador na chegada (2026-12-22).
		(layer as TileMapLayer).update_internals()


func _set_collisions_active(instance: Node, active: bool) -> void:
	var objects: Array[CollisionObject2D] = []
	_collect_collision_objects(instance, objects)
	if not active:
		var backup: Array[Dictionary] = []
		for object in objects:
			backup.append({
				"node": object,
				"layer": object.collision_layer,
				"mask": object.collision_mask,
			})
			object.collision_layer = 0
			object.collision_mask = 0
		_collision_backups[instance] = backup
		return
	if not _collision_backups.has(instance):
		return
	for entry: Dictionary in _collision_backups[instance]:
		# A regiao pode ter trocado objetos enquanto estava fora (reforma da casa).
		if not is_instance_valid(entry["node"]):
			continue
		var object := entry["node"] as CollisionObject2D
		if object != null:
			object.collision_layer = int(entry["layer"])
			object.collision_mask = int(entry["mask"])
	_collision_backups.erase(instance)


func _collect_collision_objects(node: Node, result: Array[CollisionObject2D]) -> void:
	if node is CollisionObject2D:
		result.append(node as CollisionObject2D)
	for child in node.get_children():
		_collect_collision_objects(child, result)
