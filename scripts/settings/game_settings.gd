class_name GameSettings
extends Node
## Opcoes do jogador (autoload "Settings"): video, audio e jogo.
##
## Cada opcao e' uma entrada de OPTIONS (chave, secao, tipo, padrao); a tela de
## opcoes (options_menu.gd) e' montada a partir dessa lista, entao uma opcao
## nova so' precisa entrar aqui e no _apply. Os valores ficam em
## user://settings.cfg, o mesmo arquivo do volume da musica (MusicPlayer), que
## continua dono da chave audio/music_volume: aqui ela so' e' repassada.
##
## Tipos: "choice" (lista de valores com rotulos), "toggle" (bool) e
## "percent" (0..1). Em modo headless (testes) nada de janela e' aplicado.

signal setting_changed(key: StringName, value: Variant)

const AUTOLOAD_PATH := "/root/Settings"
const SETTINGS_PATH := "user://settings.cfg"
const BASE_SIZE := Vector2i(640, 360)
## Multiplos inteiros da resolucao base oferecidos para a janela; o maximo
## e' 1920x1080 (3x), a resolucao alvo do jogo.
const RESOLUTION_SCALES: Array[int] = [1, 2, 3]
const DEFAULT_RESOLUTION := "1280x720"
const MUTE_THRESHOLD := 0.01

const WINDOWED := 0
const FULLSCREEN := 1
const EXCLUSIVE := 2

const OPTIONS: Array[Dictionary] = [
	{"key": &"window_mode", "section": "video", "label": "Modo de tela", "type": "choice",
		"values": [WINDOWED, FULLSCREEN, EXCLUSIVE],
		"labels": ["Janela", "Tela cheia", "Tela cheia exclusiva"], "default": WINDOWED},
	{"key": &"resolution", "section": "video", "label": "Resolução da janela", "type": "choice",
		"values": [], "labels": [], "default": DEFAULT_RESOLUTION},
	{"key": &"pixel_perfect", "section": "video", "label": "Pixels perfeitos (escala inteira)",
		"type": "toggle", "default": true},
	{"key": &"vsync", "section": "video", "label": "Sincronia vertical (VSync)", "type": "toggle",
		"default": true},
	{"key": &"max_fps", "section": "video", "label": "Limite de FPS", "type": "choice",
		"values": [30, 60, 120, 144, 240, 0],
		"labels": ["30", "60", "120", "144", "240", "Sem limite"], "default": 0},
	{"key": &"master_volume", "section": "audio", "label": "Volume geral", "type": "percent",
		"default": 1.0},
	{"key": &"music_volume", "section": "audio", "label": "Música", "type": "percent",
		"default": 0.8},
	{"key": &"sfx_volume", "section": "audio", "label": "Efeitos sonoros", "type": "percent",
		"default": 1.0},
	{"key": &"confine_mouse", "section": "game", "label": "Prender o mouse na janela", "type": "toggle",
		"default": true},
	{"key": &"show_hints", "section": "game", "label": "Mostrar dicas de teclas", "type": "toggle",
		"default": true},
	{"key": &"show_fps", "section": "game", "label": "Mostrar FPS", "type": "toggle",
		"default": false},
]
const SECTION_LABELS := {"video": "Vídeo", "audio": "Áudio", "game": "Jogo"}

var _values: Dictionary = {}
var _path: String = SETTINGS_PATH
var _fps_layer: CanvasLayer
var _fps_label: Label
## Mouse solto por enquanto (jogo em pausa, FocusPause).
var _mouse_free := false


## Troca o arquivo de opcoes; chame antes de adicionar o no' a arvore (testes).
func set_storage_path(path: String) -> void:
	_path = path


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_from(_path)
	_build_fps_overlay()
	apply_all()


func _process(_delta: float) -> void:
	if _fps_label != null and _fps_layer.visible:
		_fps_label.text = "FPS %d" % Engine.get_frames_per_second()


# ------------------------------------------------------------ consulta

## Autoload, quando existe (null em cenas soltas e testes sem autoload).
static func instance(from: Node) -> GameSettings:
	if from == null or not from.is_inside_tree():
		return null
	return from.get_node_or_null(AUTOLOAD_PATH) as GameSettings


## Entrada de OPTIONS da chave, com os valores da resolucao preenchidos.
func option(key: StringName) -> Dictionary:
	for entry: Dictionary in OPTIONS:
		if entry["key"] == key:
			var copy: Dictionary = entry.duplicate(true)
			if key == &"resolution":
				var sizes: Array = resolution_choices()
				copy["values"] = sizes
				copy["labels"] = sizes.map(func(s: String) -> String: return s.replace("x", " x "))
			return copy
	return {}


## Chaves de uma secao, na ordem de OPTIONS.
func keys_in(section: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for entry: Dictionary in OPTIONS:
		if entry["section"] == section:
			out.append(entry["key"])
	return out


func get_value(key: StringName) -> Variant:
	if key == &"music_volume":
		var music := get_node_or_null(MusicPlayer.AUTOLOAD_PATH) as MusicPlayer
		if music != null:
			return music.get_volume()
	return _values.get(key, option(key).get("default"))


## Texto do valor atual (escolhas e liga/desliga); porcentagens em "80%".
func value_label(key: StringName) -> String:
	var entry := option(key)
	var value: Variant = get_value(key)
	match String(entry.get("type", "")):
		"toggle":
			return "Ligado" if bool(value) else "Desligado"
		"percent":
			return "%d%%" % roundi(float(value) * 100.0)
		"choice":
			var index: int = (entry["values"] as Array).find(value)
			return String(entry["labels"][index]) if index >= 0 else str(value)
	return str(value)


## Resolucoes da janela: multiplos de BASE_SIZE que cabem na tela (pelo
## menos 640x360). A resolucao salva entra mesmo que a tela tenha mudado.
func resolution_choices() -> Array:
	var screen := Vector2i(7680, 4320)
	if not _headless():
		screen = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
	var out: Array = []
	for factor in RESOLUTION_SCALES:
		var size: Vector2i = BASE_SIZE * factor
		if factor == 1 or (size.x <= screen.x and size.y <= screen.y):
			out.append("%dx%d" % [size.x, size.y])
	var saved: String = String(_values.get(&"resolution", DEFAULT_RESOLUTION))
	if not out.has(saved):
		out.append(saved)
	return out


# ------------------------------------------------------------ mudanca

## Troca uma opcao: valida, aplica, salva e avisa (setting_changed).
func set_value(key: StringName, value: Variant) -> void:
	var entry := option(key)
	if entry.is_empty():
		push_warning("Opção desconhecida: %s" % key)
		return
	value = _sanitize(entry, value)
	if key == &"music_volume":
		var music := get_node_or_null(MusicPlayer.AUTOLOAD_PATH) as MusicPlayer
		if music != null:
			music.set_volume(float(value))
	_values[key] = value
	_apply(key)
	save_to(_path)
	setting_changed.emit(key, value)


## Avanca uma escolha/liga-desliga (`step` = +1 ou -1), com volta no fim.
func cycle(key: StringName, step: int) -> void:
	var entry := option(key)
	match String(entry.get("type", "")):
		"toggle":
			set_value(key, not bool(get_value(key)))
		"choice":
			var values: Array = entry["values"]
			var index: int = maxi(values.find(get_value(key)), 0)
			set_value(key, values[posmod(index + step, values.size())])
		"percent":
			set_value(key, float(get_value(key)) + 0.1 * step)


## Volta todas as opcoes ao padrao.
func reset_defaults() -> void:
	for entry: Dictionary in OPTIONS:
		set_value(entry["key"], entry["default"])


func _sanitize(entry: Dictionary, value: Variant) -> Variant:
	match String(entry["type"]):
		"toggle":
			return bool(value)
		"percent":
			return snappedf(clampf(float(value), 0.0, 1.0), 0.01)
		"choice":
			var values: Array = entry["values"]
			return value if values.has(value) else entry["default"]
	return value


# ------------------------------------------------------------ arquivo

## Le as opcoes de `path` (ausente = padroes). Usado pelos testes com outro arquivo.
func load_from(path: String) -> void:
	_path = path
	_values.clear()
	var config := ConfigFile.new()
	var loaded: bool = config.load(path) == OK
	for entry: Dictionary in OPTIONS:
		var key: StringName = entry["key"]
		if key == &"music_volume":
			continue
		var value: Variant = entry["default"]
		if loaded:
			value = config.get_value(entry["section"], String(key), value)
		_values[key] = _sanitize(option(key), value)


## Grava as opcoes em `path`, preservando o resto do arquivo (volume da musica).
func save_to(path: String) -> void:
	var config := ConfigFile.new()
	config.load(path)
	for entry: Dictionary in OPTIONS:
		var key: StringName = entry["key"]
		if key == &"music_volume":
			continue
		config.set_value(entry["section"], String(key), _values.get(key, entry["default"]))
	var err := config.save(path)
	if err != OK:
		push_warning("Não foi possível salvar %s: %s" % [path, error_string(err)])


# ------------------------------------------------------------ aplicacao

func apply_all() -> void:
	for entry: Dictionary in OPTIONS:
		_apply(entry["key"])


func _apply(key: StringName) -> void:
	var value: Variant = get_value(key)
	match key:
		&"window_mode", &"resolution":
			_apply_window()
		&"pixel_perfect":
			if is_inside_tree():
				get_tree().root.content_scale_stretch = (Window.CONTENT_SCALE_STRETCH_INTEGER if bool(value)
					else Window.CONTENT_SCALE_STRETCH_FRACTIONAL)
		&"vsync":
			if not _headless():
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(value)
					else DisplayServer.VSYNC_DISABLED)
		&"max_fps":
			Engine.max_fps = int(value)
		&"master_volume":
			_apply_bus(&"Master", float(value))
		&"sfx_volume":
			_apply_bus(&"SFX", float(value))
		&"confine_mouse":
			_apply_mouse()
		&"show_fps":
			if _fps_layer != null:
				_fps_layer.visible = bool(value)


## Solta o mouse durante a pausa, seja qual for a opcao.
func set_mouse_free(free: bool) -> void:
	_mouse_free = free
	_apply_mouse()


## O mouse nao sai da janela do jogo (Alt+Tab solta: o Windows so' prende na
## janela em foco).
func _apply_mouse() -> void:
	if is_inside_tree() and owns_window(get_tree()):
		Input.mouse_mode = mouse_mode()


func mouse_mode() -> Input.MouseMode:
	return Input.MOUSE_MODE_CONFINED if bool(get_value(&"confine_mouse")) and not _mouse_free else Input.MOUSE_MODE_VISIBLE


## True no jogo de verdade. Nos testes (SceneTree com script) a janela nao prende
## o mouse nem pausa: ela fica aberta enquanto se usa o computador.
static func owns_window(tree: SceneTree) -> bool:
	return tree != null and tree.get_script() == null and DisplayServer.get_name() != "headless"


func _apply_window() -> void:
	if _headless():
		return
	var mode: int = int(get_value(&"window_mode"))
	match mode:
		FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		EXCLUSIVE:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var size := parse_resolution(String(get_value(&"resolution")))
			var screen := DisplayServer.window_get_current_screen()
			var usable := DisplayServer.screen_get_usable_rect(screen)
			DisplayServer.window_set_size(size)
			DisplayServer.window_set_position(usable.position + (usable.size - size) / 2)


## "1280x720" -> Vector2i(1280, 720); texto invalido vira a resolucao padrao.
static func parse_resolution(text: String) -> Vector2i:
	var parts := text.split("x")
	if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
		return Vector2i(maxi(int(parts[0]), BASE_SIZE.x), maxi(int(parts[1]), BASE_SIZE.y))
	return parse_resolution(DEFAULT_RESOLUTION)


func _apply_bus(bus_name: StringName, linear: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return
	AudioServer.set_bus_mute(bus, linear < MUTE_THRESHOLD)
	if linear >= MUTE_THRESHOLD:
		AudioServer.set_bus_volume_db(bus, linear_to_db(linear))


func _headless() -> bool:
	return DisplayServer.get_name() == "headless"


## Contador de FPS no canto de baixo a direita, acima de tudo.
func _build_fps_overlay() -> void:
	_fps_layer = CanvasLayer.new()
	_fps_layer.name = "FpsOverlay"
	_fps_layer.layer = 128
	add_child(_fps_layer)
	_fps_label = Label.new()
	_fps_label.name = "FpsLabel"
	_fps_label.label_settings = preload("res://scripts/ui/ui_theme.gd").label_settings("small")
	_fps_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_fps_label.offset_left = -44.0
	_fps_label.offset_top = -12.0
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_layer.add_child(_fps_label)
	_fps_layer.visible = false
