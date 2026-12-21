class_name Seating
extends Node
## Sentar nas cadeiras, poltronas, banquinhos e bancos (2026-12-21).
##
## Os assentos saem do tipo e da direcao do movel (seats_of): cadeira tem um,
## banco tem dois. O jogador chega perto e aperta E; levanta com E ou andando.
## Moradores sentam pelo mesmo caminho (occupy/release), entao dois nunca usam
## o mesmo lugar. main.gd chama toggle() por ultimo, depois que moradores, baus
## e camas ja' tiveram a vez deles na tecla E.
##
## Um assento e' um Dictionary: body (o movel), index, position (onde o no de
## quem senta fica, ja' certo para a ordem de desenho), lift (quanto o desenho
## sobe), facing (para onde olha) e spot (ponto do assento no mundo).

const TAKEN_META: StringName = &"seats_taken"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima dos pes ate o movel.
const SIT_RANGE: float = 12.0
## Altura do desenho de quem senta, por tipo de movel.
const FRONT_LIFT := {&"chair": 4.0, &"armchair": 5.0, &"stool": 6.0, &"bench": 5.0}
## De costas para nos, a pessoa fica do lado de la' do encosto.
const BACK_LIFT := 9.0
const BACK_LIFT_STOOL := 6.0
const PROMPT_GAP := 14.0
## Moveis fixos das lojas que tambem servem para sentar: tipo e tamanho.
const FIXED_SEATS := {
	"res://scenes/town/home_armchair.tscn": [&"armchair", Vector2(24, 28)],
	"res://scenes/town/waiting_sofa.tscn": [&"bench", Vector2(48, 24)],
}
const Palette := preload("res://scripts/art/palette.gd")

var _regions: RegionManager
var _can_act: Callable
var _prompt: Label


## `can_act` diz se o jogador esta' livre no mapa.
func bind(regions: RegionManager, can_act: Callable) -> void:
	_regions = regions
	_can_act = can_act
	_prompt = Label.new()
	_prompt.name = "SeatPrompt"
	_prompt.text = "E"
	_prompt.size = Vector2(40, 14)
	_prompt.z_index = 40
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.add_theme_font_size_override("font_size", 8)
	_prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	_prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	_prompt.add_theme_constant_override("outline_size", 2)
	_prompt.visible = false
	add_child(_prompt)


func _physics_process(_delta: float) -> void:
	if _prompt == null:
		return
	var seat := find_seat() if _is_free() else {}
	_prompt.visible = not seat.is_empty()
	if _prompt.visible:
		var top := seat_height(seat["body"])
		var body: Node2D = seat["body"]
		var spot: Vector2 = seat["spot"]
		_prompt.position = Vector2(spot.x, body.global_position.y - top - PROMPT_GAP) - Vector2(20, 0)


## Tecla E: senta no assento mais perto ou levanta. True se fez algo.
func toggle() -> bool:
	var player := _player()
	if player == null or not _is_free():
		return false
	if player.is_sitting():
		player.stand_up()
		return true
	var seat := find_seat()
	return not seat.is_empty() and player.sit(seat)


## Assento livre ao alcance do jogador, para onde ele esta' olhando ({} = nenhum).
func find_seat() -> Dictionary:
	var player := _player()
	var region := _regions.get_current_instance() if _regions != null else null
	if player == null or region == null or player.is_sitting():
		return {}
	var feet := player.global_position
	var facing := _facing_of(player)
	var best := {}
	var best_distance := INF
	for body in seat_bodies(region):
		var area := _ground_area(body)
		if FurniturePlacer.distance_to_rect(area, feet) > SIT_RANGE:
			continue
		if (area.get_center() - feet).normalized().dot(facing) < 0.3:
			continue
		for seat in seats_of(body):
			var spot: Vector2 = seat["spot"]
			if is_taken(seat) or spot.distance_squared_to(feet) >= best_distance:
				continue
			best = seat
			best_distance = spot.distance_squared_to(feet)
	return best


# ------------------------------------------------------------------ assentos

## Moveis de sentar que estao direto em "Entities" da regiao.
static func seat_bodies(region: Node) -> Array[Node2D]:
	var out: Array[Node2D] = []
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE)
	if entities != null:
		for child in entities.get_children():
			if _kind_of(child) != &"":
				out.append(child as Node2D)
	return out


## Todos os assentos de um movel ([] se nao for de sentar).
static func seats_of(body: Node2D) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var kind := _kind_of(body)
	if kind == &"":
		return out
	var orientation := (body as Furniture).orientation if body is Furniture else 0
	var size := _size_of(body)
	var base := body.global_position
	var offsets := PackedFloat32Array([0.0])
	if kind == &"bench" and orientation % 2 == 0:
		offsets = PackedFloat32Array([-size.x * 0.22, size.x * 0.22])
	elif kind == &"bench":
		offsets = PackedFloat32Array([-size.y * 0.42, -size.y * 0.12])
	for i in offsets.size():
		var seat := {"body": body, "index": i}
		var front := float(FRONT_LIFT[kind])
		if orientation % 2 == 0:
			seat["facing"] = Vector2.DOWN if orientation == 0 else Vector2.UP
			var ahead := orientation == 0 or kind == &"stool"
			seat["position"] = base + Vector2(offsets[i], 1.0 if ahead else -1.0)
			seat["lift"] = front + 1.0 if ahead else (BACK_LIFT_STOOL if kind == &"stool" else BACK_LIFT)
			seat["spot"] = base + Vector2(offsets[i], -4)
		else:
			# 1 = encosto a direita (olha para a esquerda); 3 = o contrario.
			var side := -1.0 if orientation == 1 else 1.0
			seat["facing"] = Vector2(side, 0)
			seat["position"] = base + Vector2(side * (0.0 if kind == &"stool" else 2.0), 1.0 + i)
			seat["lift"] = front + 1.0 + i - offsets[i]
			seat["spot"] = base + Vector2(side * 3.0, offsets[i] - 4.0)
		out.append(seat)
	return out


static func is_taken(seat: Dictionary) -> bool:
	return sitter_of(seat) != null


## Quem esta' sentado ali (null = livre).
static func sitter_of(seat: Dictionary) -> Node:
	var taken: Dictionary = (seat["body"] as Node).get_meta(TAKEN_META, {})
	var id := int(taken.get(seat["index"], 0))
	return instance_from_id(id) as Node if id != 0 and is_instance_id_valid(id) else null


## Reserva o assento para `who`. False se outro ja' estiver nele.
static func occupy(seat: Dictionary, who: Node) -> bool:
	var sitter := sitter_of(seat)
	if sitter != null and sitter != who:
		return false
	var body: Node = seat["body"]
	var taken: Dictionary = body.get_meta(TAKEN_META, {})
	taken[seat["index"]] = who.get_instance_id()
	body.set_meta(TAKEN_META, taken)
	return true


static func release(seat: Dictionary) -> void:
	if seat.is_empty() or not is_instance_valid(seat["body"]):
		return
	var taken: Dictionary = (seat["body"] as Node).get_meta(TAKEN_META, {})
	taken.erase(seat["index"])


static func seat_height(body: Node2D) -> float:
	return _size_of(body).y


static func _kind_of(node: Node) -> StringName:
	if node is Furniture and (node as Furniture).is_movable():
		var kind := FurnitureCatalog.kind_of((node as Furniture).piece_id)
		return kind if FRONT_LIFT.has(kind) else &""
	return FIXED_SEATS[node.scene_file_path][0] if FIXED_SEATS.has(node.scene_file_path) else &""


static func _size_of(body: Node2D) -> Vector2:
	if body is Furniture:
		return Vector2(FurnitureCatalog.view_size((body as Furniture).piece_id, (body as Furniture).orientation))
	return FIXED_SEATS[body.scene_file_path][1]


static func _ground_area(body: Node2D) -> Rect2:
	if body is Furniture:
		return (body as Furniture).get_footprint()
	var size := _size_of(body)
	return Rect2(body.global_position - Vector2(size.x * 0.5, 12), Vector2(size.x, 12))


func _player() -> Player:
	return get_tree().get_first_node_in_group(PLAYER_GROUP) as Player


func _is_free() -> bool:
	return _can_act.is_valid() and bool(_can_act.call())


static func _facing_of(player: Player) -> Vector2:
	match (player.get_node("Sprite") as PlayerAnimator).get_facing():
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN
