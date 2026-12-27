class_name SfxPlayer
extends Node
## Efeitos sonoros do Everwild (autoload "Sfx", 2026-12-24): uma fila fixa de
## tocadores no barramento SFX. Quem quer um som chama SfxPlayer.play(&"axe_hit")
## de qualquer lugar; sem o autoload (cenas soltas, testes) nada acontece.
##
## Cada som tem variantes (id_1.wav, id_2.wav...) sorteadas sem repetir a
## ultima e com a altura levemente mudada, para golpes seguidos nao soarem como
## metralhadora. Todo botao que entra na arvore ganha o clique sozinho.
##
## Os arquivos saem de art_src/audio/sfx_plan.py.

const AUTOLOAD_PATH := ^"/root/Sfx"
const BUS := &"SFX"
const DIR := "res://assets/audio/sfx/"
const POOL := 14
## Quanto a altura varia a cada vez (0.05 = 5% para cima ou para baixo).
const PITCH_JITTER := 0.05

## Som -> quantas variantes existem.
const SOUNDS := {
	# Passos, por tipo de chao (StepSurface).
	&"step_grass": 4, &"step_dirt": 4, &"step_wood": 4, &"step_stone": 4, &"step_sand": 4, &"step_water": 3,
	# Ferramentas e fazenda.
	&"swing": 3, &"axe_hit": 4, &"tree_fall": 2, &"pick_hit": 4, &"pick_clank": 3, &"rock_break": 3,
	&"hoe": 3, &"sickle": 3, &"water": 3, &"fill": 1, &"plant": 3, &"harvest": 4,
	# Itens e dinheiro.
	&"pickup": 4, &"coin": 3, &"buy": 1, &"eat": 2, &"craft": 1, &"cook": 1, &"place": 3, &"lift": 2,
	&"upgrade": 1, &"achievement": 1, &"soul": 1,
	# Pesca.
	&"cast": 2, &"bite": 1, &"fish_catch": 1, &"fish_escape": 1, &"reel": 1,
	# Lugares.
	&"door_open": 2, &"chest_open": 1, &"chest_close": 1, &"travel": 1, &"stairs": 1, &"elevator": 1,
	&"key": 1, &"quake": 1,
	# Dia e missao.
	&"sleep": 1, &"morning": 1, &"faint": 1, &"quest": 1, &"paper": 1, &"heart_bloom": 1,
	# Telas e fala.
	&"ui_click": 2, &"ui_select": 1, &"ui_open": 1, &"ui_close": 1, &"ui_error": 1, &"voice": 3,
	# Batalha.
	&"encounter": 1, &"hit": 4, &"hit_strong": 3, &"hit_weak": 2, &"cast_normal": 2, &"cast_fire": 2,
	&"cast_water": 2, &"cast_grass": 2, &"cast_stone": 2, &"cast_ghost": 2, &"cast_dark": 2,
	&"guard": 1, &"heal": 1, &"weaken": 1,
	&"lumon_in": 1, &"lumon_down": 1, &"flee": 1, &"victory": 1, &"defeat": 1, &"level_up": 1, &"roar": 1,
}
## Tempo minimo (s) entre dois toques do mesmo som: colher nove lotes de uma vez
## soa como uma colheita, nao como nove empilhadas.
const DEFAULT_COOLDOWN := 0.04
const COOLDOWNS := {&"harvest": 0.09, &"pickup": 0.06, &"coin": 0.12, &"buy": 0.12, &"ui_error": 0.25, &"plant": 0.08}
## Sons com altura fixa: melodias desafinariam.
const TUNED: Array[StringName] = [&"sleep", &"morning", &"faint", &"quest", &"heart_bloom", &"victory", &"defeat",
	&"level_up", &"achievement", &"upgrade", &"soul", &"heal", &"craft", &"cook", &"fish_catch", &"buy", &"encounter"]

## Avisa cada som tocado (os testes contam por aqui).
signal played(id: StringName)

var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _streams := {}
var _last_variant := {}
var _last_time := {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	for i in POOL:
		var player := AudioStreamPlayer.new()
		player.name = "Voice%d" % i
		player.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
		add_child(player)
		_pool.append(player)
	get_tree().node_added.connect(_on_node_added)


## Autoload, se existir (null em cenas soltas).
static func instance() -> SfxPlayer:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null(AUTOLOAD_PATH) as SfxPlayer if tree != null else null


## Toca `id`. `pitch` muda a altura (1 = original) e `volume_db` o volume.
## Devolve false se nada tocou (sem autoload, som desconhecido ou repetido
## rapido demais).
static func play(id: StringName, volume_db: float = 0.0, pitch: float = 1.0) -> bool:
	var sfx := instance()
	return sfx != null and sfx._play(id, volume_db, pitch)


## Toca depois de `delay` segundos (o impacto que vem depois do golpe).
static func play_later(id: StringName, delay: float, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx := instance()
	if sfx != null:
		sfx.get_tree().create_timer(delay).timeout.connect(sfx._play.bind(id, volume_db, pitch))


static func path_of(id: StringName, variant: int) -> String:
	return "%s%s_%d.wav" % [DIR, id, variant]


func _play(id: StringName, volume_db: float, pitch: float) -> bool:
	if not SOUNDS.has(id):
		push_warning("Som desconhecido: %s" % id)
		return false
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_time.get(id, -10.0)) < float(COOLDOWNS.get(id, DEFAULT_COOLDOWN)):
		return false
	_last_time[id] = now
	var stream := _stream(id, _pick_variant(id))
	if stream == null:
		return false
	var voice := _free_voice()
	voice.stream = stream
	voice.volume_db = volume_db
	voice.pitch_scale = pitch * (1.0 if TUNED.has(id) else _rng.randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER))
	voice.play()
	played.emit(id)
	return true


## Sorteia uma variante diferente da ultima.
func _pick_variant(id: StringName) -> int:
	var count: int = SOUNDS[id]
	if count == 1:
		return 1
	var last: int = _last_variant.get(id, 0)
	var variant := _rng.randi_range(1, count if last == 0 else count - 1)
	if last > 0 and variant >= last:
		variant += 1
	_last_variant[id] = variant
	return variant


func _stream(id: StringName, variant: int) -> AudioStream:
	var path := path_of(id, variant)
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream
	return _streams[path]


## Um tocador livre; com todos ocupados, o que comecou ha' mais tempo.
func _free_voice() -> AudioStreamPlayer:
	for i in POOL:
		var voice := _pool[(_next + i) % POOL]
		if not voice.playing:
			_next = (_next + i + 1) % POOL
			return voice
	var oldest := _pool[_next]
	_next = (_next + 1) % POOL
	return oldest


## Clique de todos os botoes do jogo, num lugar so'.
func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	if button != null and not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	_play(&"ui_click", 0.0, 1.0)
