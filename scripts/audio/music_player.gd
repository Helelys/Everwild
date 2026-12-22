class_name MusicPlayer
extends Node
## Trilha sonora do Everwild (autoload "Music"): toca uma faixa em loop no
## barramento Music e faz crossfade ao trocar de faixa. Sobrevive a troca de
## cena, entao o menu e o jogo dividem o mesmo tocador.
##
## Quem pede musica usa MusicPlayer.request(self, &"farm"): funciona mesmo
## quando o autoload nao existe (testes que instanciam cenas soltas).
##
## O volume escolhido nas Opcoes do menu (set_volume) vai para o barramento
## Music e fica salvo em user://settings.cfg.

const AUTOLOAD_PATH := ^"/root/Music"
const BUS := &"Music"
const SILENT_DB := -60.0

## Faixa -> arquivo e volume (dB) de cada uma, para equilibrar a mixagem.
const TRACKS := {
	&"menu": {"path": "res://assets/audio/music/menu.wav", "volume_db": -6.0},
	&"farm": {"path": "res://assets/audio/music/farm.wav", "volume_db": -8.0},
	&"forest": {"path": "res://assets/audio/music/forest.wav", "volume_db": -6.0},
	&"battle": {"path": "res://assets/audio/music/battle.wav", "volume_db": -7.0},
	# Chefe Thalassor (2026-12-22, art_src/audio/boss.cx.js).
	&"boss": {"path": "res://assets/audio/music/boss.wav", "volume_db": -5.0},
}
## Duracao padrao do crossfade, em segundos.
const DEFAULT_FADE := 1.2
## Volume da musica escolhido pelo jogador (0..1 linear), salvo entre sessoes.
const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SECTION := "audio"
const SETTINGS_KEY := "music_volume"
const DEFAULT_VOLUME := 0.8
## Abaixo disso o barramento fica mudo (linear_to_db(0) seria -inf).
const MUTE_THRESHOLD := 0.01

signal volume_changed(linear: float)

var _volume: float = DEFAULT_VOLUME

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _current: StringName = &""
var _tweens: Array[Tween] = [null, null]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.name = "Deck%d" % i
		player.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)
	_volume = _load_volume()
	_apply_volume()


## Pede a faixa ao autoload, se ele existir. Retorna false sem autoload.
static func request(from: Node, track: StringName, fade: float = DEFAULT_FADE) -> bool:
	if from == null or not from.is_inside_tree():
		return false
	var music := from.get_node_or_null(AUTOLOAD_PATH) as MusicPlayer
	if music == null:
		return false
	music.play(track, fade)
	return true


## Toca a faixa com crossfade. Pedir a faixa que ja' toca nao reinicia nada.
func play(track: StringName, fade: float = DEFAULT_FADE) -> void:
	if track == _current or not TRACKS.has(track):
		return
	var data: Dictionary = TRACKS[track]
	var stream := load(data["path"]) as AudioStream
	if stream == null:
		push_warning("Música '%s' não encontrada em %s" % [track, data["path"]])
		return
	_current = track
	var old := _active
	_active = 1 - _active
	var deck := _players[_active]
	deck.stream = stream
	deck.volume_db = SILENT_DB
	deck.play()
	_fade(_active, float(data["volume_db"]), fade, false)
	_fade(old, SILENT_DB, fade, true)


## Para a musica com fade-out.
func stop(fade: float = DEFAULT_FADE) -> void:
	_current = &""
	for i in 2:
		_fade(i, SILENT_DB, fade, true)


func get_current_track() -> StringName:
	return _current


## Volume da musica (0..1, linear) como o jogador escolheu.
func get_volume() -> float:
	return _volume


## Ajusta o volume do barramento Music e salva a escolha em SETTINGS_PATH.
func set_volume(linear: float) -> void:
	linear = clampf(linear, 0.0, 1.0)
	if is_equal_approx(linear, _volume):
		return
	_volume = linear
	_apply_volume()
	_save_volume()
	volume_changed.emit(_volume)


func _apply_volume() -> void:
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		return
	AudioServer.set_bus_mute(bus, _volume < MUTE_THRESHOLD)
	if _volume >= MUTE_THRESHOLD:
		AudioServer.set_bus_volume_db(bus, linear_to_db(_volume))


func _load_volume() -> float:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return DEFAULT_VOLUME
	return clampf(float(config.get_value(SETTINGS_SECTION, SETTINGS_KEY, DEFAULT_VOLUME)), 0.0, 1.0)


func _save_volume() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)  # preserva outras opcoes, se o arquivo ja' existir
	config.set_value(SETTINGS_SECTION, SETTINGS_KEY, _volume)
	var err := config.save(SETTINGS_PATH)
	if err != OK:
		push_warning("Não foi possível salvar %s: %s" % [SETTINGS_PATH, error_string(err)])


func _fade(index: int, target_db: float, duration: float, stop_after: bool) -> void:
	var deck := _players[index]
	if _tweens[index] != null:
		_tweens[index].kill()
	if not deck.playing:
		return
	if duration <= 0.0:
		deck.volume_db = target_db
		if stop_after:
			deck.stop()
		return
	var tween := create_tween()
	_tweens[index] = tween
	# Fade em escala linear: em dB o volume despencaria no comeco.
	tween.tween_method(func(v: float) -> void: deck.volume_db = linear_to_db(maxf(v, 0.001)),
		db_to_linear(deck.volume_db), db_to_linear(target_db), duration)
	if stop_after:
		tween.tween_callback(deck.stop)
