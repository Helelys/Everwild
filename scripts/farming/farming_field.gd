extends Node2D
## Controlador do canteiro.
##
## Seleciona o lote que o jogador esta encarando (de acordo com a direcao
## olhada) dentro do alcance de interacao, mostra o indicador de selecao e
## repassa a tecla de interacao (acao "interact", tecla E) ao lote escolhido.
##
## Os lotes nao bloqueiam a movimentacao: o jogador caminha sobre eles. Quando
## nao existe lote na direcao olhada, o lote sob os pes do jogador vira o alvo
## (garante acesso a qualquer canteiro, inclusive o centro de uma grade 3x3).
## Arvores, pedras, arbustos e a caixa de vendas bloqueiam a interacao: a linha
## de visao ate o lote e' conferida por raycast na camada fisica World.

## Emitido quando uma colheita e' concluida pela tecla de interacao. O mundo
## escuta este sinal para guardar o item no inventario, sem duplicar a logica
## de colheita (que continua toda em plot.gd).
signal harvested(item_id: StringName, amount: int)
## Aviso curto para a HUD (ex.: "Voce precisa de sementes").
signal message(text: String)

## Aviso de E num lote plantado e seco: quem rega agora e' o regador.
const NEED_CAN_NOTICE := "Use o regador (F) para regar."
const PlotScene := preload("res://scenes/farming/plot.tscn")
const ItemData := preload("res://scripts/inventory/item_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")

## Marca dos lotes abertos com a enxada.
const TILLED_META: StringName = &"tilled_by_hoe"

const TILE_SIZE: int = 16
const INTERACT_ACTION: StringName = &"interact"
## Alcance (pixels) do centro do lote em relacao aos pes do jogador, na direcao olhada.
const REACH_DEPTH: float = 24.0
## Tolerancia lateral (pixels) para considerar o lote "a frente" (alinhado).
const REACH_SIDE: float = 12.0
## Camada fisica "World": arvores, pedras, arbustos e caixa de vendas.
const OBSTACLE_MASK: int = 1
## Feedback visual da colheita: sprite do item subindo e sumindo sobre o lote.
const HARVEST_FEEDBACK_TEXTURE_PATH := "res://assets/farming/harvest_carrot.png"
const HARVEST_FEEDBACK_DURATION: float = 0.7
const HARVEST_FEEDBACK_RISE: float = 10.0
const HARVEST_FEEDBACK_OFFSET := Vector2(0, -6)

## Estufa (2026-12-23): qualquer cultura em qualquer estacao, sem murchar na
## virada, e so' os lotes que ja' vem prontos.
@export var any_season: bool = false

@onready var _cursor: Sprite2D = $Cursor

var _player: Node2D
var _animator: Node
var _plots: Dictionary = {}       # Vector2i (celula) -> lote
var _target_plot: Node2D
## Mochila do jogador: plantar a mao gasta 1 semente dela. Sem mochila ligada
## (cenas de teste isoladas) o plantio a mao continua livre, como antes.
var _inventory: Inventory
## () -> StringName: item escolhido na barra (main.gd liga). Sementes
## escolhidas ali sao as plantadas; sem isso, as primeiras da mochila que
## crescem nesta estacao (2026-12-22).
var selected_item: Callable


func _ready() -> void:
	# Roda depois do movimento do jogador (prioridade padrao 0), para que o
	# indicador acompanhe a posicao atual no mesmo quadro fisico.
	process_physics_priority = 10
	for child in get_children():
		if child.has_method("interact"):
			_plots[_cell_of(child as Node2D)] = child
	if _player == null:
		bind_player(get_parent().find_child("Player", true, false) as Node2D)
	_update_selection()


## Liga o controlador a um jogador (usado tambem pelos testes).
func bind_player(player: Node2D) -> void:
	_player = player
	_animator = player.get_node_or_null("Sprite") if player != null else null
	_target_plot = null
	_update_selection()


func _physics_process(_delta: float) -> void:
	# A selecao consulta o espaco fisico (raycast): atualizada no passo fisico.
	_update_selection()


## Liga a mochila do jogador (main.gd): o plantio a mao passa a gastar sementes.
func bind_inventory(inventory: Inventory) -> void:
	_inventory = inventory


## Cria um lote na celula (o totem cria ja' arado). Devolve o lote, ou o que
## ja' existia na celula. prepared = false deixa o chao normal (testes).
func add_plot(cell: Vector2i, prepared: bool = true) -> Node2D:
	if _plots.has(cell):
		return _plots[cell]
	var plot := PlotScene.instantiate() as Node2D
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	add_child(plot)
	# Fileiras de cima atras: a planta alta de baixo nao fica tapada por um canteiro arado depois.
	var place := plot.get_index()
	for other_cell: Vector2i in _plots:
		if other_cell.y > cell.y:
			place = mini(place, (_plots[other_cell] as Node).get_index())
	move_child(plot, place)
	if _cursor != null:
		# Por cima dos lotes, mas embaixo do jogador (que vem depois na regiao).
		move_child(_cursor, -1)
	plot.global_position = Vector2(cell * TILE_SIZE) + Vector2(TILE_SIZE, TILE_SIZE) * 0.5
	if prepared:
		plot.call("prepare")
	_plots[cell] = plot
	_target_plot = null
	return plot


## Tira o lote da celula (o chao volta ao normal). Devolve false sem lote.
func remove_plot(cell: Vector2i) -> bool:
	var plot: Node2D = _plots.get(cell, null)
	if plot == null:
		return false
	_plots.erase(cell)
	if _target_plot == plot:
		_target_plot = null
	remove_child(plot)
	plot.queue_free()
	_update_selection()
	return true


func get_plot_count() -> int:
	return _plots.size()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION):
		return
	_update_selection()
	if _target_plot == null:
		return
	# Regar so' com o regador na barra (F); E so' cultiva, planta e colhe.
	if int(_target_plot.get("state")) == Plot.State.PLANTED:
		if not bool(_target_plot.get("watered")):
			message.emit(NEED_CAN_NOTICE)
		get_viewport().set_input_as_handled()
		return
	var result: Dictionary
	if _inventory != null and int(_target_plot.get("state")) == Plot.State.PREPARED:
		result = plant_from_bag(_target_plot)
		if not result.get("performed", false):
			message.emit(String(result.get("message", "")))
			get_viewport().set_input_as_handled()
			return
	else:
		result = _target_plot.interact()
	if result.get("performed", false):
		if result.get("action", &"") == &"harvest":
			_spawn_harvest_feedback(_target_plot, result["item"])
			harvested.emit(result.get("item", &""), int(result.get("amount", 0)))
		get_viewport().set_input_as_handled()


## Mostra o item colhido subindo e desaparecendo sobre o lote.
func _spawn_harvest_feedback(plot: Node2D, item_id: StringName) -> void:
	var texture: Texture2D = ItemData.icon(item_id)
	if texture == null:
		return
	var feedback := Sprite2D.new()
	feedback.name = "HarvestFeedback"
	feedback.texture = texture
	feedback.scale = FineSprite.SCALE
	add_child(feedback)
	feedback.global_position = plot.global_position + HARVEST_FEEDBACK_OFFSET
	var tween := feedback.create_tween()
	tween.set_parallel(true)
	tween.tween_property(feedback, "position:y", feedback.position.y - HARVEST_FEEDBACK_RISE, HARVEST_FEEDBACK_DURATION)
	tween.tween_property(feedback, "modulate:a", 0.0, HARVEST_FEEDBACK_DURATION)
	tween.finished.connect(feedback.queue_free)


## Sementes que o E planta: as escolhidas na barra, se forem sementes; senao as
## primeiras da mochila que crescem nesta estacao; senao as primeiras da
## mochila (o aviso explica a estacao). &"" sem sementes.
func pick_seed() -> StringName:
	if _inventory == null:
		return &""
	var chosen: StringName = selected_item.call() if selected_item.is_valid() else &""
	if CropData.is_seed(chosen) and _inventory.has_item(chosen):
		return chosen
	var first := &""
	for slot in _inventory.get_slots():
		if slot == null or not CropData.is_seed(slot["id"]):
			continue
		if can_grow(CropData.crop_for_seed(slot["id"])):
			return slot["id"]
		if first == &"":
			first = slot["id"]
	return first


## Planta em `plot` uma semente da mochila (ver pick_seed): so' na estacao certa.
func plant_from_bag(plot: Node2D) -> Dictionary:
	var seed := pick_seed()
	if seed == &"":
		return {"performed": false, "message": "Você precisa de sementes para plantar."}
	var crop := CropData.crop_for_seed(seed)
	if not can_grow(crop):
		return {"performed": false, "message": "%s não cresce %s." % [CropData.display_name(crop), Season.IN_NAMES[Season.current()]]}
	var result: Dictionary = plot.call("plant", crop)
	if result.get("performed", false):
		_inventory.remove_item(seed, 1)
	return result


## True se a cultura cresce aqui hoje.
func can_grow(crop: StringName) -> bool:
	return any_season or CropData.grows_in(crop, Season.current())


## Lote atualmente selecionado (a frente do jogador, ou sob os pes) ou null.
func get_target_plot() -> Node2D:
	return _target_plot


## Recalcula o lote a frente do jogador agora (o regador usa no instante do uso).
func refresh_target() -> Node2D:
	_update_selection()
	return _target_plot


## Rega o lote a frente (o que o regador faz no fim da animacao; tambem testes).
func water_target() -> Dictionary:
	var plot := refresh_target()
	if plot == null:
		return {"performed": false, "message": "Nada para regar aqui."}
	return plot.call("water")


## Colhe os lotes maduros entre `cells` (foice). Cada colheita sai pelo sinal
## "harvested", como na tecla E. Devolve os lotes colhidos.
func harvest_cells(cells: Array[Vector2i]) -> Array[Node2D]:
	var done: Array[Node2D] = []
	for plot in get_mature_plots(cells):
		var result: Dictionary = plot.call("harvest")
		_spawn_harvest_feedback(plot, result["item"])
		harvested.emit(result["item"], int(result["amount"]))
		done.append(plot)
	return done


## Lotes prontos para colher entre `cells`.
func get_mature_plots(cells: Array[Vector2i]) -> Array[Node2D]:
	var plots: Array[Node2D] = []
	for cell in cells:
		var plot := get_plot_at(cell)
		if plot != null and bool(plot.call("is_mature")):
			plots.append(plot)
	return plots


## Ara a celula (enxada): prepara o lote que ja' existe ou cria um. O lote
## criado aqui fica marcado e a picareta pode desfaze-lo.
func till(cell: Vector2i) -> bool:
	var plot := get_plot_at(cell)
	if plot != null:
		return bool((plot.call("prepare") as Dictionary)["performed"])
	add_plot(cell).set_meta(TILLED_META, true)
	return true


## Lote arado com a enxada, ainda sem planta (a picareta desfaz).
func can_untill(cell: Vector2i) -> bool:
	var plot := get_plot_at(cell)
	return plot != null and plot.has_meta(TILLED_META) and int(plot.get("state")) == Plot.State.PREPARED


func get_plot_at(cell: Vector2i) -> Node2D:
	return _plots.get(cell, null)


func _update_selection() -> void:
	var plot := _select_plot()
	if plot == _target_plot:
		return
	_target_plot = plot
	if _cursor != null:
		_cursor.visible = plot != null
		if plot != null:
			_cursor.global_position = plot.global_position


func _select_plot() -> Node2D:
	if _player == null or not is_instance_valid(_player):
		return null
	var origin: Vector2 = _player.global_position
	var facing: Vector2 = _facing_vector()
	# 1) Lotes na direcao olhada, do mais perto para o mais longe.
	var candidates: Array[Dictionary] = []
	for plot: Node2D in _plots.values():
		var delta: Vector2 = plot.global_position - origin
		if _faces_plot(facing, delta):
			candidates.append({"plot": plot, "distance": absf(delta.x) + absf(delta.y)})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["distance"] < b["distance"])
	for candidate in candidates:
		var candidate_plot: Node2D = candidate["plot"]
		if _has_line_of_sight(candidate_plot.global_position):
			return candidate_plot
	if not candidates.is_empty():
		# Havia lote a frente, mas um obstaculo solido impediu a interacao.
		return null
	# 2) Sem lote na direcao olhada: usa o lote sob os pes do jogador. Garante
	# acesso a qualquer canteiro, inclusive o centro de uma grade 3x3.
	return _plots.get(_cell_of(_player), null)


func _has_line_of_sight(target_position: Vector2) -> bool:
	# Nao permite interagir atraves de arvores, pedras, arbustos ou da caixa.
	if _player == null or not is_instance_valid(_player):
		return false
	var query := PhysicsRayQueryParameters2D.create(_player.global_position, target_position, OBSTACLE_MASK)
	query.collide_with_areas = false
	query.hit_from_inside = false
	if _player is CollisionObject2D:
		query.exclude = [(_player as CollisionObject2D).get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _facing_vector() -> Vector2:
	var facing: String = "down"
	if _animator != null and _animator.has_method("get_facing"):
		facing = _animator.get_facing()
	match facing:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _faces_plot(facing: Vector2, delta: Vector2) -> bool:
	# O lote precisa estar no sentido olhado, dentro do alcance e alinhado
	# lateralmente com o jogador.
	var along: float = delta.dot(facing)
	var side: float = absf(delta.cross(facing))
	return along > 0.0 and along <= REACH_DEPTH and side <= REACH_SIDE


func _cell_of(node: Node2D) -> Vector2i:
	var position: Vector2 = node.global_position
	return Vector2i(floori(position.x / TILE_SIZE), floori(position.y / TILE_SIZE))


## Lotes do canteiro para o jogo salvo: celula, estado, rega e crescimento.
func save_plots() -> Array:
	var out: Array = []
	for cell: Vector2i in _plots:
		var plot: Node2D = _plots[cell]
		if not is_instance_valid(plot) or plot.is_queued_for_deletion():
			continue
		out.append({"x": cell.x, "y": cell.y, "estado": int(plot.get("state")), "regado": bool(plot.get("watered")),
			"estagio": int(plot.get("growth_stage")), "tempo": float(plot.get("growth_elapsed")),
			"cultura": String(plot.get("crop_id")), "adubo": String(plot.get("fertilizer"))})
	return out


## Troca os lotes do canteiro pelos do jogo salvo.
func load_plots(saved: Array) -> void:
	for cell: Vector2i in _plots.keys():
		remove_plot(cell)
	for entry: Variant in saved:
		if not entry is Dictionary:
			continue
		var data := entry as Dictionary
		var plot := add_plot(Vector2i(int(data.get("x", 0)), int(data.get("y", 0))), false)
		plot.set("crop_id", StringName(str(data.get("cultura", "carrot"))))
		plot.set("state", int(data.get("estado", 0)))
		plot.set("watered", bool(data.get("regado", false)))
		plot.set("growth_stage", int(data.get("estagio", 0)))
		plot.set("growth_elapsed", float(data.get("tempo", 0.0)))
		plot.set("fertilizer", StringName(str(data.get("adubo", ""))))
		plot.call("_refresh_visuals")
	_update_selection()
