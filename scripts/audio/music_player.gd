class_name MusicPlayer
extends Node
## Trilha sonora do Everwild (autoload "Music"): toca as faixas no barramento
## Music e faz crossfade ao trocar. Sobrevive a troca de cena, entao o menu e o
## jogo dividem o mesmo tocador.
##
## Dois jeitos de pedir (2026-12-24):
## - request(self, &"boss"): uma faixa so', em loop (menu, batalhas, chefe);
## - request_place(self, &"farm", noite): a lista de musicas do lugar
##   (Soundscape). Cada uma toca por volta de SONG_TIME segundos, some, deixa um
##   respiro so' com o som de ambiente e entra a proxima. Sair e voltar (uma
##   batalha, uma casa) retoma a musica de onde ela parou.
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
	&"forest": {"path": "res://assets/audio/music/forest.wav", "volume_db": -9.0},
	&"battle": {"path": "res://assets/audio/music/battle.wav", "volume_db": -7.0},
	# Chefe Thalassor (2026-12-22, art_src/audio/boss.cx.js).
	&"boss": {"path": "res://assets/audio/music/boss.wav", "volume_db": -5.0},
	# Musicas dos lugares (2026-12-24, art_src/audio/songs.cx.js).
	&"farm_morning": {"path": "res://assets/audio/music/farm_morning.wav", "volume_db": -3.0},
	&"farm_afternoon": {"path": "res://assets/audio/music/farm_afternoon.wav", "volume_db": -3.0},
	&"town_day": {"path": "res://assets/audio/music/town_day.wav", "volume_db": -3.0},
	&"town_walk": {"path": "res://assets/audio/music/town_walk.wav", "volume_db": -3.0},
	&"night_calm": {"path": "res://assets/audio/music/night_calm.wav", "volume_db": -4.0},
	&"night_stars": {"path": "res://assets/audio/music/night_stars.wav", "volume_db": -4.0},
	&"forest_deep": {"path": "res://assets/audio/music/forest_deep.wav", "volume_db": -3.0},
	&"beach_day": {"path": "res://assets/audio/music/beach_day.wav", "volume_db": -3.0},
	&"mountain_wind": {"path": "res://assets/audio/music/mountain_wind.wav", "volume_db": -3.0},
	&"cave_echo": {"path": "res://assets/audio/music/cave_echo.wav", "volume_db": -4.0},
	&"volcano_heart": {"path": "res://assets/audio/music/volcano_heart.wav", "volume_db": -3.0},
	&"graveyard": {"path": "res://assets/audio/music/graveyard.wav", "volume_db": -3.0},
	&"home": {"path": "res://assets/audio/music/home.wav", "volume_db": -4.0},
	&"tavern": {"path": "res://assets/audio/music/tavern.wav", "volume_db": -3.0},
	# A musica que a Sandy compoe (2026-12-27): toca so' na ultima cena dela.
	&"sandy_song": {"path": "res://assets/audio/music/sandy_song.wav", "volume_db": -3.0},
	&"battle_wild": {"path": "res://assets/audio/music/battle_wild.wav", "volume_db": -2.5},
	&"battle_dance": {"path": "res://assets/audio/music/battle_dance.wav", "volume_db": -2.5},
}
## Sons de ambiente (art_src/audio/ambience.cx.js), no volume dos efeitos.
const AMBIENCE_DIR := "res://assets/audio/ambience/"
const AMBIENCE_BUS := &"SFX"
const AMBIENCE_DB := -3.0
const AMBIENCE_FADE := 2.0
## Quanto (s) uma musica do lugar toca, arredondado para voltas inteiras.
const SONG_TIME := 110.0
const SONG_FADE := 4.0
## Respiro (s) entre duas musicas, so' com o ambiente.
const PAUSE_MIN := 8.0
const PAUSE_MAX := 18.0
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

## Lugar tocando agora ("farm/night"; "" = faixa unica ou nada).
var _place: String = ""
var _songs: Array = []
## Segundos que faltam para a musica atual acabar, ou para a proxima entrar.
var _song_left: float = 0.0
var _pause_left: float = 0.0
## Lugar -> {song, position, left}: onde a musica parou ao sair dele.
var _memory := {}
var _last_battle: StringName = &""
var _finished_song: StringName = &""
var _ambience: StringName = &""
var _ambience_decks: Array[AudioStreamPlayer] = []
var _ambience_active := 0
var _ambience_tweens: Array[Tween] = [null, null]
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.name = "Deck%d" % i
		player.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)
		var bed := AudioStreamPlayer.new()
		bed.name = "Ambience%d" % i
		bed.bus = AMBIENCE_BUS if AudioServer.get_bus_index(AMBIENCE_BUS) >= 0 else &"Master"
		bed.volume_db = SILENT_DB
		add_child(bed)
		_ambience_decks.append(bed)
	_rng.randomize()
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


## Pede as musicas e o ambiente de um lugar. Retorna false sem autoload ou com
## um lugar desconhecido (a trilha atual continua).
static func request_place(from: Node, place: StringName, night: bool, fade: float = DEFAULT_FADE) -> bool:
	if from == null or not from.is_inside_tree():
		return false
	var music := from.get_node_or_null(AUTOLOAD_PATH) as MusicPlayer
	return music != null and music.play_place(place, night, fade)


## Cala a musica e o ambiente (dormir), se o autoload existir.
static func request_stop(from: Node, fade: float = DEFAULT_FADE) -> void:
	var music := from.get_node_or_null(AUTOLOAD_PATH) as MusicPlayer if from != null and from.is_inside_tree() else null
	if music != null:
		music.stop(fade)


## Pede um tema de batalha, diferente do da batalha anterior.
static func request_battle(from: Node, fade: float = DEFAULT_FADE) -> bool:
	if from == null or not from.is_inside_tree():
		return false
	var music := from.get_node_or_null(AUTOLOAD_PATH) as MusicPlayer
	if music == null:
		return false
	music._last_battle = music._pick(Soundscape.BATTLES, music._last_battle)
	music.play(music._last_battle, fade)
	return true


## Toca uma faixa so', em loop, com crossfade (sai da lista do lugar e cala o
## ambiente). Pedir a faixa que ja' toca nao reinicia nada.
func play(track: StringName, fade: float = DEFAULT_FADE) -> void:
	if not TRACKS.has(track):
		return
	_leave_place()
	_set_ambience(&"", fade)
	_start(track, fade)


## Toca a lista de musicas do lugar. Pedir o mesmo lugar nao muda nada.
func play_place(place: StringName, night: bool, fade: float = DEFAULT_FADE) -> bool:
	var songs := Soundscape.songs(place, night)
	if songs.is_empty():
		return false
	_set_ambience(Soundscape.ambience(place, night), AMBIENCE_FADE)
	var key := "%s/%s" % [place, "night" if night else "day"]
	if key == _place:
		return true
	_leave_place()
	_place = key
	_songs = songs
	if songs.has(_current):
		# O lugar novo tambem toca esta musica: ela segue sem corte.
		_song_left = maxf(_song_left, SONG_TIME * 0.5)
		return true
	var saved: Dictionary = _memory.get(key, {})
	if saved.is_empty():
		_play_song(songs[0], fade)
	else:
		_play_song(saved["song"], fade, saved["position"], saved["left"])
	return true


## Musica do lugar: toca voltas inteiras ate' perto de SONG_TIME.
func _play_song(song: StringName, fade: float, from_position: float = 0.0, left: float = 0.0) -> void:
	_pause_left = 0.0
	_start(song, fade, from_position)
	var length := _players[_active].stream.get_length() if _players[_active].stream != null else SONG_TIME
	_song_left = left if left > 0.0 else maxf(1.0, roundf(SONG_TIME / maxf(1.0, length))) * length


## Guarda onde a musica do lugar parou.
func _leave_place() -> void:
	if not _place.is_empty() and _songs.has(_current):
		_memory[_place] = {"song": _current, "position": _players[_active].get_playback_position(),
			"left": maxf(_song_left, SONG_FADE * 2.0)}
	_place = ""
	_songs = []
	_pause_left = 0.0


func _process(delta: float) -> void:
	if _place.is_empty():
		return
	if _pause_left > 0.0:
		_pause_left -= delta
		if _pause_left <= 0.0:
			_play_song(_next_song(), SONG_FADE * 0.5)
		return
	_song_left -= delta
	if _song_left <= 0.0:
		_finished_song = _current
		_current = &""
		_fade(_active, SILENT_DB, SONG_FADE, true)
		_pause_left = SONG_FADE + _rng.randf_range(PAUSE_MIN, PAUSE_MAX)


## Proxima da lista, na ordem dela.
func _next_song() -> StringName:
	return _songs[(_songs.find(_finished_song) + 1) % _songs.size()]


## Sorteia da lista sem repetir `last`.
func _pick(options: Array[StringName], last: StringName) -> StringName:
	var choices := options.filter(func(id: StringName) -> bool: return id != last)
	return choices[_rng.randi_range(0, choices.size() - 1)]


func get_place() -> String:
	return _place


func get_ambience() -> StringName:
	return _ambience


## Troca o som de ambiente (&"" cala).
func _set_ambience(id: StringName, fade: float) -> void:
	if id == _ambience:
		return
	_ambience = id
	_fade_deck(_ambience_decks, _ambience_tweens, _ambience_active, SILENT_DB, fade, true)
	if id.is_empty():
		return
	_ambience_active = 1 - _ambience_active
	var deck := _ambience_decks[_ambience_active]
	deck.stream = load("%s%s.wav" % [AMBIENCE_DIR, id]) as AudioStream
	deck.volume_db = SILENT_DB
	deck.play()
	_fade_deck(_ambience_decks, _ambience_tweens, _ambience_active, AMBIENCE_DB, fade, false)


func _start(track: StringName, fade: float, from_position: float = 0.0) -> void:
	if track == _current:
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
	deck.play(from_position)
	_fade(_active, float(data["volume_db"]), fade, false)
	_fade(old, SILENT_DB, fade, true)


## Para a musica e o ambiente com fade-out.
func stop(fade: float = DEFAULT_FADE) -> void:
	_leave_place()
	_set_ambience(&"", fade)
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
	_fade_deck(_players, _tweens, index, target_db, duration, stop_after)


func _fade_deck(decks: Array[AudioStreamPlayer], tweens: Array[Tween], index: int, target_db: float,
		duration: float, stop_after: bool) -> void:
	var deck := decks[index]
	if tweens[index] != null:
		tweens[index].kill()
	if not deck.playing:
		return
	if duration <= 0.0:
		deck.volume_db = target_db
		if stop_after:
			deck.stop()
		return
	var tween := create_tween()
	tweens[index] = tween
	# Fade em escala linear: em dB o volume despencaria no comeco.
	tween.tween_method(func(v: float) -> void: deck.volume_db = linear_to_db(maxf(v, 0.001)),
		db_to_linear(deck.volume_db), db_to_linear(target_db), duration)
	if stop_after:
		tween.tween_callback(deck.stop)
