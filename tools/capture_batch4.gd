extends SceneTree
## Capturas do Lote 4 (Ravok, Myrthalis e Draeven) na cena de batalha real.
## Executar SEM --headless:
##   godot --path . --script res://tools/capture_batch4.gd
##
## Nao sobrescreve as capturas dos lotes anteriores - tudo leva `b4_` no nome:
##   docs/art_v2/captures/b4_<id>_1_entrance.png .. b4_<id>_5_defeat.png
##       (tela 640x360, criatura como jogadora contra a ficha sem animacao)
##   docs/art_v2/captures/b4_<id>_enemy_idle.png / b4_<id>_enemy_defeat.png
##       (Varkhan x criatura, painel adversario)
##   docs/art_v2/captures/b4_pair_<a>_<b>_idle.png / ..._attack.png
##       (duas criaturas animadas na mesma batalha: porte relativo no painel)
## E monta em docs/art_v2/presentation/ os recortes dos paineis:
##   <id>_b4_battle_states.png       os 5 estados na escala real (1x)
##   b4_battle_states.png            3 criaturas x 5 estados na escala real
##   b4_battle_lineup.png            os 3 idles no painel, ampliado 2x
##   b4_attack_defeat_battle.png     ataque x derrota no painel, ampliado 2x
##   b4_enemy_panels.png             os 3 paineis adversarios (idle, 1x)
##   b4_pair_panels.png              os dois pares (jogador + adversario, 1x)
## O roteiro e' so' visual: action_delay 0.6 s, sem tocar em regras.

const Palette := preload("res://scripts/art/palette.gd")
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const OUTPUT_DIR := "res://docs/art_v2/captures"
const PRESENT_DIR := "res://docs/art_v2/presentation"
const PLAYER_PANEL := Rect2i(16, 140, 240, 126)
const ENEMY_PANEL := Rect2i(200, 6, 240, 126)
const ACTION_DELAY := 0.6
const GAP := 4
const ZOOM := 2
## Adversario sem animacao propria: prova que o caminho antigo (PNG 32x32) segue igual.
## Lote 4: o Draeven ganhou SpriteFrames e fecha o elenco (14 de 14), entao o
## adversario do caminho antigo passa a ser uma copia da ficha do Draeven sob um
## id sintetico, fora do catalogo e de ANIM_SETS (NO_ANIM_ID).
const NO_ANIM_ID: StringName = &"sem_animacao"
const OPPONENT_ID: StringName = NO_ANIM_ID
const CREATURES: Array[Dictionary] = [
	{"id": &"ravok", "label": "Ravok", "art": preload("res://tools/ravok_art.gd")},
	{"id": &"myrthalis", "label": "Myrthalis", "art": preload("res://tools/myrthalis_art.gd")},
	{"id": &"draeven", "label": "Draeven", "art": preload("res://tools/draeven_art.gd")},
]
## Artes extras (para os pares com criaturas dos lotes anteriores).
const OTHER_ART := {
	&"caldrak": preload("res://tools/caldrak_art.gd"),
	&"varkhan": preload("res://tools/varkhan_art.gd"),
}
## Rotulo das criaturas de fora do lote que aparecem nos pares.
const OTHER_LABELS := {
	&"caldrak": "Caldrak",
	&"varkhan": "Varkhan",
}
## Pares para conferir o porte relativo na mesma tela: o maior do Lote 4 x o
## sapo samurai do Lote 4, e o urso-panda do Lote 4 x o roedor do Lote 2.
const PAIRS: Array[Dictionary] = [
	{"a": &"draeven", "b": &"myrthalis"},
	{"a": &"ravok", "b": &"caldrak"},
]

var _state_shots: Dictionary = {}   # id -> Array[Image] (5 recortes do painel do jogador)
var _enemy_shots: Dictionary = {}   # id -> Array[Image] [idle, defeat] (painel adversario)
var _pair_shots: Dictionary = {}    # "a_b" -> Array[Image] [player_idle, enemy_idle]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PRESENT_DIR))
	print("=== Capturas do Lote 4 (batalha) ===")
	for entry: Dictionary in CREATURES:
		await _capture_player_states(entry)
		await _capture_enemy_side(entry)
	for pair: Dictionary in PAIRS:
		await _capture_pair(pair)
	_save_panels()
	print("Capturas do Lote 4 concluidas.")
	quit(0)


# --------------------------------------------------------- roteiro (jogador)

## Criatura como jogadora x ficha sem animacao: entrada, idle, ataque, dano e derrota.
func _capture_player_states(entry: Dictionary) -> void:
	var id: StringName = entry["id"]
	var label: String = String(entry["label"])
	var art: GDScript = entry["art"]
	var battle = await _spawn_battle(id, OPPONENT_ID)
	var manager: BattleManager = battle.get_manager()
	var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
	var anim := battle.get_node("PlayerPanel/PlayerAnim") as AnimatedSprite2D
	var attack_dur: float = _anim_duration(art, &"attack")
	var hit_dur: float = _anim_duration(art, &"hit")
	var defeat_dur: float = _anim_duration(art, &"defeat")
	var shots: Array[Image] = []
	await _wait_frames(3)
	# 1) Entrada: a criatura se forma (0.6 s).
	await _wait_seconds(0.2)
	shots.append(await _capture("b4_%s_1_entrance.png" % id, PLAYER_PANEL))
	# 2) Idle: a entrada terminou e o loop assume.
	await _wait_seconds(0.65)
	shots.append(await _capture("b4_%s_2_idle.png" % id, PLAYER_PANEL))
	# 3) Ataque: o jogador ataca; captura no auge do golpe.
	await _wait_player_ready(battle)
	attack_button.pressed.emit()
	await _wait_seconds(attack_dur * 0.55)
	shots.append(await _capture("b4_%s_3_attack.png" % id, PLAYER_PANEL))
	# 4) Dano: o adversario sem animacao responde sozinho e a criatura leva o golpe.
	while battle.is_resolving():
		await process_frame
	await _wait_seconds(minf(0.12, hit_dur * 0.4))
	shots.append(await _capture("b4_%s_4_hit.png" % id, PLAYER_PANEL))
	# 5) Derrota: com 1 de HP, ataca e cai no contra-ataque; o ultimo quadro fica.
	await _wait_seconds(0.45)
	manager.get_player().take_damage(manager.get_player().hp - 1)
	await _wait_player_ready(battle)
	attack_button.pressed.emit()
	while battle.is_resolving():
		await process_frame
	await _wait_seconds(defeat_dur + 0.2)
	shots.append(await _capture("b4_%s_5_defeat.png" % id, PLAYER_PANEL))
	await _wait_seconds(0.5)
	var last: int = anim.sprite_frames.get_frame_count(anim.animation) - 1
	print("%s (jogador): resultado=%s turnos=%d | encaixe=%s@%s | final=%s quadro=%d/%d tocando=%s visivel=%s" % [
		label, manager.get_outcome(), manager.get_turn_count(), _scale_text(anim.scale), anim.position,
		anim.animation, anim.frame, last, anim.is_playing(), anim.visible])
	_state_shots[id] = shots
	battle.queue_free()
	await _wait_frames(3)


# ------------------------------------------------------ roteiro (adversario)

## Varkhan x criatura: prova que o painel adversario usa o SpriteFrames da
## criatura (idle e derrota, com a derrota parando no ultimo quadro).
func _capture_enemy_side(entry: Dictionary) -> void:
	var id: StringName = entry["id"]
	var label: String = String(entry["label"])
	var art: GDScript = entry["art"]
	var battle = await _spawn_battle(MonsterCatalog.VARKHAN_ID, id)
	var manager: BattleManager = battle.get_manager()
	var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
	var anim := battle.get_node("EnemyPanel/EnemyAnim") as AnimatedSprite2D
	var defeat_dur: float = _anim_duration(art, &"defeat")
	await _wait_frames(3)
	# deixa entrada (e um eventual primeiro turno do adversario) terminarem
	while battle.is_resolving():
		await process_frame
	await _wait_seconds(0.5)
	var enemy_idle: Image = await _capture("b4_%s_enemy_idle.png" % id, ENEMY_PANEL)
	manager.get_opponent().take_damage(manager.get_opponent().hp - 1)
	await _wait_player_ready(battle)
	attack_button.pressed.emit()
	while battle.is_resolving():
		await process_frame
	await _wait_seconds(defeat_dur + 0.2)
	var enemy_defeat: Image = await _capture("b4_%s_enemy_defeat.png" % id, ENEMY_PANEL)
	await _wait_seconds(0.5)
	var last: int = anim.sprite_frames.get_frame_count(anim.animation) - 1
	print("%s (adversario): encaixe=%s@%s | final=%s quadro=%d/%d tocando=%s visivel=%s" % [
		label, _scale_text(anim.scale), anim.position, anim.animation, anim.frame, last,
		anim.is_playing(), anim.visible])
	_enemy_shots[id] = [enemy_idle, enemy_defeat]
	battle.queue_free()
	await _wait_frames(3)


# ------------------------------------------------------- par (porte relativo)

## Duas criaturas animadas na mesma batalha (jogador x adversario): idle dos dois
## paineis e o ataque do jogador (o quadro mais largo) na mesma tela.
func _capture_pair(pair: Dictionary) -> void:
	var id_a: StringName = pair["a"]
	var id_b: StringName = pair["b"]
	var art_a: GDScript = _art_of(id_a)
	var label_a: String = _label_of(id_a)
	var label_b: String = _label_of(id_b)
	var battle = await _spawn_battle(id_a, id_b)
	var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
	var player_anim := battle.get_node("PlayerPanel/PlayerAnim") as AnimatedSprite2D
	var enemy_anim := battle.get_node("EnemyPanel/EnemyAnim") as AnimatedSprite2D
	var attack_dur: float = _anim_duration(art_a, &"attack")
	await _wait_frames(3)
	while battle.is_resolving():
		await process_frame
	await _wait_seconds(0.6)
	var player_idle: Image = await _capture("b4_pair_%s_%s_idle.png" % [id_a, id_b], PLAYER_PANEL)
	var enemy_idle: Image = await _capture("b4_pair_%s_%s_idle.png" % [id_a, id_b], ENEMY_PANEL, false)
	await _wait_player_ready(battle)
	attack_button.pressed.emit()
	await _wait_seconds(attack_dur * 0.55)
	await _capture("b4_pair_%s_%s_attack.png" % [id_a, id_b], PLAYER_PANEL)
	print("Par %s x %s: jogador=%s@%s adversario=%s@%s" % [
		label_a, label_b, _scale_text(player_anim.scale), player_anim.position,
		_scale_text(enemy_anim.scale), enemy_anim.position])
	_pair_shots["%s_%s" % [id_a, id_b]] = [player_idle, enemy_idle]
	while battle.is_resolving():
		await process_frame
	battle.queue_free()
	await _wait_frames(3)


func _art_of(id: StringName) -> GDScript:
	for entry: Dictionary in CREATURES:
		if entry["id"] == id:
			return entry["art"] as GDScript
	return OTHER_ART.get(id, null) as GDScript


func _label_of(id: StringName) -> String:
	for entry: Dictionary in CREATURES:
		if entry["id"] == id:
			return String(entry["label"])
	return String(OTHER_LABELS.get(id, id))


func _scale_text(scale_value: Vector2) -> String:
	return "%.4f" % scale_value.x


## Ficha de batalha do id pedido; NO_ANIM_ID e' uma copia da ficha do Draeven
## com outro id (o recurso do catalogo nunca e' alterado).
func _monster(id: StringName) -> MonsterData:
	if id != NO_ANIM_ID:
		return MonsterCatalog.get_monster(id)
	var copy: MonsterData = (MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID) as MonsterData).duplicate()
	copy.id = NO_ANIM_ID
	return copy


## Monta a cena de batalha com as duas fichas pedidas. Sem selecao em GameState o
## _ready da cena nao inicia nada (fica no estado "sem batalha"); em seguida
## comecamos a batalha na mao, pelo mesmo start_battle que os testes usam.
func _spawn_battle(player_id: StringName, opponent_id: StringName):
	GameState.clear_selection()
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	var battle = packed.instantiate()
	battle.set_action_delay(ACTION_DELAY)
	root.add_child(battle)
	battle.start_battle(_monster(player_id), _monster(opponent_id))
	return battle


func _anim_duration(art: GDScript, anim_name: StringName) -> float:
	var index: int = int(art.anim_index(anim_name))
	var info: Dictionary = (art.ANIMATIONS as Array)[index]
	return float(int(info["frames"])) / float(info["fps"])


# --------------------------------------------------------------- utilitarios

## Captura a tela (salva o PNG 640x360 quando `save`) e devolve o recorte do painel.
func _capture(file_name: String, rect: Rect2i, save: bool = true) -> Image:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if save:
		var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
		var err := image.save_png(absolute)
		if err != OK:
			push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
		else:
			print("Captura: ", file_name)
	return image.get_region(rect)


## Espera a resolucao terminar e o turno chegar ao jogador.
func _wait_player_ready(battle) -> void:
	while battle.is_resolving():
		await process_frame
	var manager: BattleManager = battle.get_manager()
	var guard: int = 0
	while not manager.is_player_turn() and guard < 900:
		await process_frame
		guard += 1


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _wait_seconds(seconds: float) -> void:
	if seconds <= 0.0:
		await process_frame
		return
	await create_timer(seconds).timeout


# ------------------------------------------------------------ paineis (crops)

func _save_panels() -> void:
	for entry: Dictionary in CREATURES:
		var id: String = String(entry["id"])
		var shots: Array = _state_shots[entry["id"]]
		_save(_grid([shots], GAP, 1), "%s_b4_battle_states.png" % id)
	var rows: Array = []
	for entry: Dictionary in CREATURES:
		rows.append(_state_shots[entry["id"]])
	_save(_grid(rows, GAP, 1), "b4_battle_states.png")
	# lineup dos idles (ampliado 2x)
	var line: Array = []
	for entry: Dictionary in CREATURES:
		line.append((_state_shots[entry["id"]][1] as Image).duplicate())
	_save(_grid([line], GAP, ZOOM), "b4_battle_lineup.png")
	# ataque x derrota (ampliado 2x)
	var rows_ad: Array = []
	for entry: Dictionary in CREATURES:
		rows_ad.append([_state_shots[entry["id"]][2], _state_shots[entry["id"]][4]])
	_save(_grid(rows_ad, GAP, ZOOM), "b4_attack_defeat_battle.png")
	# paineis adversarios (idle, 1x)
	var enemy_icons: Array = []
	for entry: Dictionary in CREATURES:
		enemy_icons.append(_enemy_shots[entry["id"]][0])
	_save(_grid([enemy_icons], GAP, 1), "b4_enemy_panels.png")
	# os dois pares (jogador e adversario na mesma tela, idle, 1x)
	var pair_rows: Array = []
	for pair: Dictionary in PAIRS:
		var key: String = "%s_%s" % [pair["a"], pair["b"]]
		pair_rows.append(_pair_shots[key])
	_save(_grid(pair_rows, GAP, 1), "b4_pair_panels.png")


## Grade de recortes do mesmo tamanho, espacamento `gap`, ampliados por `zoom`.
func _grid(rows: Array, gap: int, zoom: int) -> Image:
	var cols: int = 0
	var cell_w: int = 0
	var cell_h: int = 0
	for row: Array in rows:
		cols = maxi(cols, row.size())
		for img: Image in row:
			cell_w = maxi(cell_w, img.get_width() * zoom)
			cell_h = maxi(cell_h, img.get_height() * zoom)
	var width: int = cols * cell_w + maxi(0, cols - 1) * gap
	var height: int = rows.size() * cell_h + maxi(0, rows.size() - 1) * gap
	var canvas := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(Palette.UI_FILL)
	for r in rows.size():
		var row: Array = rows[r]
		for c in row.size():
			var img: Image = (row[c] as Image).duplicate() as Image
			if zoom != 1:
				img.resize(img.get_width() * zoom, img.get_height() * zoom, Image.INTERPOLATE_NEAREST)
			canvas.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()),
				Vector2i(c * (cell_w + gap), r * (cell_h + gap)))
	return canvas


func _save(image: Image, file_name: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(PRESENT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [file_name, err])
	else:
		print("Paineis: ", file_name, " (", image.get_width(), "x", image.get_height(), ")")
