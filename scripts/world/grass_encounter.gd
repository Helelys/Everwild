class_name GrassEncounter
extends Node2D
## Capim alto da floresta: encontra criaturas selvagens aleatorias (Etapa 7).
##
## O no guarda as celulas das manchas de capim alto (patch_cells, em tiles) e
## observa o jogador: enquanto ele caminha dentro de uma mancha, a cada
## `check_interval` segundos existe `encounter_chance` de disparar um encontro.
## O monstro e' sorteado por peso na lista dia/noite da regiao
## (RegionCatalog.get_encounter_config + EncounterConfig), entao o capim nunca
## cria encontros fora da configuracao de encontros da regiao.
##
## Regras de seguranca:
## - nunca dispara com o jogador parado, fora do capim ou durante a protecao
##   pos-batalha (post_encounter_protection);
## - nunca dispara mais de um encontro por vez (battle_pending) e ignora tudo
##   enquanto `blocked` estiver ativo (paineis abertos, batalha em andamento);
## - o no apenas emite o sinal: quem abre a batalha e' a cena principal, que
##   depois chama notify_battle_finished() para liberar um novo encontro.

## Emitido quando um encontro e' sorteado; o id sempre existe no catalogo.
signal encounter_triggered(monster_id: StringName)

## Regiao dona do capim (usada para buscar a configuracao de encontros).
@export var region_id: StringName = &"forest"
## Celulas (em coordenadas de tile) que formam as manchas de capim alto.
@export var patch_cells: PackedVector2Array = PackedVector2Array()
## Coluna (em tiles) onde acaba a entrada da regiao: o capim antes dela usa os
## encontros da entrada (RegionData.edge_encounters). 0 = sem entrada.
@export var edge_until_x: int = 0
## Tamanho do tile em pixels (mesmo das regioes: 16).
@export var tile_size: int = 16
## Chance de encontro a cada verificacao enquanto o jogador caminha no capim.
@export_range(0.0, 1.0, 0.01) var encounter_chance: float = 0.26
## Intervalo minimo entre verificacoes (segundos) - o "passo" no capim.
@export var check_interval: float = 0.4
## Tempo (segundos) sem encontros depois de terminar uma batalha.
@export var post_encounter_protection: float = 5.0
## True quando a regiao esta no periodo noturno (usa a lista da noite).
@export var night: bool = false
## Semente do sorteio; 0 sorteia uma semente nova a cada partida.
@export var rng_seed: int = 0
## Franja de folhas desenhada POR CIMA das entidades (este no vem depois de
## Entities na arvore): os pes de quem anda no capim "afundam" nas folhas.
## So' visual; nao muda colisao nem encontros.
@export var draw_front_fringe: bool = true
## Cores das laminas da franja (o vulcao usa a grama cinzenta).
@export var fringe_light: Color = Palette.LEAF_LIGHT
@export var fringe_mid: Color = Palette.LEAF_MID
@export var fringe_highlight: Color = Palette.LEAF_HIGHLIGHT
## Sons de farfalhar tocados enquanto o jogador anda no capim (um por passo,
## sorteado entre as variacoes; tom levemente diferente a cada vez).
@export var rustle_sounds: Array[AudioStream] = [
	preload("res://assets/audio/sfx/grass_rustle_1.wav"),
	preload("res://assets/audio/sfx/grass_rustle_2.wav"),
	preload("res://assets/audio/sfx/grass_rustle_3.wav"),
]
## Intervalo entre dois farfalhares (segundos): o ritmo dos passos no capim.
@export var rustle_interval: float = 0.3
## Variacao maxima de tom do farfalhar (0.08 = entre 92% e 108%).
@export_range(0.0, 0.3, 0.01) var rustle_pitch_jitter: float = 0.08
## Barramento de audio dos efeitos (volume "Efeitos sonoros" nas opcoes).
@export var rustle_bus: StringName = &"SFX"

const Palette := preload("res://scripts/art/palette.gd")
## Folhas da franja em volta dos pes: [x relativo ao jogador, altura, inclinacao].
const FRINGE_BLADES: Array = [[-7, 5, -1], [-5, 7, 0], [-3, 4, 1], [-1, 6, 0], [1, 5, -1],
	[3, 7, 0], [5, 4, 1], [7, 6, 1]]

var _cells: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _timer: float = 0.0
var _protection: float = 0.0
var _blocked: bool = false
var _battle_pending: bool = false
var _config: EncounterConfig
var _edge_config: EncounterConfig
var _player: Node2D
var _last_monster_id: StringName = &""
## Pe' do jogador (local) quando ele esta' no capim; Vector2.INF = fora.
var _fringe_at: Vector2 = Vector2.INF
## Sorteio proprio do som (nao mexe na semente dos encontros).
var _sound_rng := RandomNumberGenerator.new()
var _rustle_player: AudioStreamPlayer
var _rustle_timer: float = 0.0
var _rustle_count: int = 0


func _ready() -> void:
	add_to_group(&"grass_encounters")
	_rebuild_cells()
	set_rng_seed(rng_seed)
	_config = RegionCatalog.get_encounter_config(region_id)
	_edge_config = RegionCatalog.get_edge_config(region_id) if edge_until_x > 0 else null
	_sound_rng.randomize()
	_rustle_player = AudioStreamPlayer.new()
	_rustle_player.name = "RustlePlayer"
	_rustle_player.bus = rustle_bus if AudioServer.get_bus_index(rustle_bus) >= 0 else &"Master"
	add_child(_rustle_player)
	set_process(true)


func _process(delta: float) -> void:
	_update_fringe()
	_update_rustle(delta)
	if _protection > 0.0:
		_protection = maxf(0.0, _protection - delta)
	if _blocked or _battle_pending or _config == null:
		_timer = 0.0
		return
	if _config_here().total_weight(night) <= 0:
		return
	# Parar ou sair do capim nao zera o passo: atravessar manchas pequenas
	# tambem conta (2026-12-24).
	if not _player_is_walking_in_patch():
		return
	_timer += delta
	if _timer < check_interval:
		return
	_timer = 0.0
	if _protection > 0.0:
		return
	roll_encounter()


## Sorteia (ou nao) um encontro agora. Devolve o id sorteado ou &"".
## E' o unico ponto que emite encounter_triggered.
func roll_encounter() -> StringName:
	if _blocked or _battle_pending or _protection > 0.0:
		return &""
	if _config == null or _config_here().total_weight(night) <= 0:
		return &""
	if _rng.randf() >= encounter_chance:
		return &""
	var monster_id: StringName = pick_monster(_rng.randf())
	if monster_id.is_empty():
		return &""
	_battle_pending = true
	_last_monster_id = monster_id
	encounter_triggered.emit(monster_id)
	return monster_id


## Sorteio ponderado deterministico: `roll` em [0, 1) escolhe a entrada da
## lista do periodo atual. Devolve &"" se nenhuma entrada valida existir.
func pick_monster(roll: float) -> StringName:
	if _config == null:
		return &""
	var config := _config_here()
	var entries: Array[Dictionary] = config.get_entries(night)
	var total: int = config.total_weight(night)
	if entries.is_empty() or total <= 0:
		return &""
	var target: float = clampf(roll, 0.0, 0.999999) * float(total)
	var accumulated: float = 0.0
	var last_valid: StringName = &""
	for entry: Dictionary in entries:
		var weight: int = maxi(0, int(entry.get("weight", 0)))
		if weight <= 0:
			continue
		var monster_id: StringName = StringName(entry.get("monster_id", &""))
		if not MonsterCatalog.has_monster(monster_id):
			continue
		last_valid = monster_id
		accumulated += float(weight)
		if target < accumulated:
			return monster_id
	return last_valid


## Chamado pela cena principal depois de fechar a batalha (vitoria ou fuga):
## libera o proximo encontro e inicia a protecao pos-batalha.
func notify_battle_finished() -> void:
	_battle_pending = false
	_timer = 0.0
	_protection = maxf(0.0, post_encounter_protection)


## Cancela um encontro emitido que nao virou batalha (ex.: painel aberto):
## libera o proximo sorteio sem conceder protecao pos-batalha.
func cancel_pending() -> void:
	_battle_pending = false
	_timer = 0.0


## Bloqueia/libera os encontros (paineis abertos, batalha em andamento).
func set_blocked(value: bool) -> void:
	_blocked = value
	if value:
		_timer = 0.0


func is_blocked() -> bool:
	return _blocked


## True enquanto um encontro disparado ainda nao foi encerrado.
func is_battle_pending() -> bool:
	return _battle_pending


## Segundos restantes de protecao pos-batalha (0 quando livre).
func get_protection_remaining() -> float:
	return _protection


## Ultimo monstro sorteado (&"" antes do primeiro encontro).
func get_last_monster_id() -> StringName:
	return _last_monster_id


## Configuracao de encontros da regiao (null enquanto nao resolvida).
func get_config() -> EncounterConfig:
	return _config


## True quando a celula informada faz parte de uma mancha de capim alto.
func is_in_patch_cell(cell: Vector2i) -> bool:
	return _cells.has(cell)


## True quando a posicao global cai dentro de uma mancha de capim alto.
func is_in_patch_at(world_position: Vector2) -> bool:
	var size: float = float(maxi(1, tile_size))
	var cell := Vector2i(int(floor(world_position.x / size)), int(floor(world_position.y / size)))
	return _cells.has(cell)


## Chave da faixa de nivel dos selvagens onde o jogador esta': a regiao ou a
## entrada dela.
func zone_id() -> StringName:
	return _config_here().region_id if _config != null else region_id


## Encontros da mancha onde o jogador esta' (a entrada ou o resto da regiao).
func _config_here() -> EncounterConfig:
	if _edge_config == null:
		return _config
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
	if _player == null or not is_in_patch_at(_player.global_position):
		return _config
	return _edge_config if _player.global_position.x < float(edge_until_x * tile_size) else _config


## Quantidade de celulas de capim alto registradas.
func get_patch_cell_count() -> int:
	return _cells.size()


## Lista das celulas (em tiles), na ordem em que foram registradas.
func get_patch_cells() -> PackedVector2Array:
	var result := PackedVector2Array()
	for cell: Vector2i in _cells.keys():
		result.append(Vector2(cell.x, cell.y))
	return result


## Recomeca o sorteio com uma semente fixa (0 = aleatoria) e limpa o estado.
func set_rng_seed(seed_value: int) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_timer = 0.0
	_protection = 0.0
	_battle_pending = false
	_last_monster_id = &""


## Troca o periodo do dia (dia/noite) e reinicia o intervalo do passo.
func set_night(value: bool) -> void:
	night = value
	_timer = 0.0


## Substitui as celulas do capim (usado pela geracao do mapa e por testes).
func set_patch_cells(cells: PackedVector2Array) -> void:
	patch_cells = cells
	_rebuild_cells()
	_timer = 0.0


func _rebuild_cells() -> void:
	_cells.clear()
	for point: Vector2 in patch_cells:
		_cells[Vector2i(int(round(point.x)), int(round(point.y)))] = true


## Acompanha o pe' do jogador: so' redesenha quando ele entra, sai ou anda no capim.
func _update_fringe() -> void:
	var at: Vector2 = Vector2.INF
	if draw_front_fringe:
		if _player == null or not is_instance_valid(_player):
			_player = get_tree().get_first_node_in_group(&"player") as Node2D
		if _player != null and is_in_patch_at(_player.global_position):
			at = to_local(_player.global_position).round()
	if at != _fringe_at:
		_fringe_at = at
		queue_redraw()


## Franja da frente: folhas na altura dos pes de quem esta' no capim, por cima
## do sprite, em pixel art (retangulos de 1 px, rampa LEAF_* do tile do capim).
func _draw() -> void:
	if _fringe_at == Vector2.INF:
		return
	if FineNature.applies_to(self):
		_draw_fine_fringe()
		return
	for b: Array in FRINGE_BLADES:
		var x: float = _fringe_at.x + float(b[0])
		var h: int = int(b[1])
		var lean: int = int(b[2])
		for j in h:
			var dx: float = float(lean) if j >= h - 2 else 0.0
			var y: float = _fringe_at.y + 1.0 - float(j)
			draw_rect(Rect2(x + dx, y, 1, 1), fringe_light)
			if j < h - 3:
				draw_rect(Rect2(x + dx + 1.0, y, 1, 1), fringe_mid)
		draw_rect(Rect2(x + float(lean), _fringe_at.y + 2.0 - float(h), 1, 1), fringe_highlight)


## A mesma franja em pixel fino: duas folhas finas por folha antiga, que curvam
## e clareiam da raiz para a ponta.
func _draw_fine_fringe() -> void:
	var unit := FineSprite.SCALE.x
	for i in FRINGE_BLADES.size() * 2:
		var b: Array = FRINGE_BLADES[i / 2]
		var second := i % 2
		var steps := int(b[1]) * 2 + 1 - second * 3
		var lean := float(b[2]) + (0.5 if second == 1 else -0.5)
		for j in steps:
			var t := float(j) / float(steps - 1)
			var x := snappedf(float(b[0]) + second + lean * 1.5 * t * t, unit)
			var color := fringe_mid if t < 0.4 else (fringe_light if t < 0.8 else fringe_highlight)
			draw_rect(Rect2(_fringe_at + Vector2(x, 1.0 - j * unit), Vector2.ONE * unit), color)


## Farfalhar dos passos: o primeiro toca assim que o jogador entra andando no
## capim; depois um a cada rustle_interval enquanto ele continuar andando.
func _update_rustle(delta: float) -> void:
	if not _player_is_walking_in_patch():
		_rustle_timer = 0.0
		return
	_rustle_timer -= delta
	if _rustle_timer > 0.0:
		return
	_rustle_timer = rustle_interval
	play_rustle()


## Toca um farfalhar agora (variacao e tom sorteados). Devolve false sem sons.
func play_rustle() -> bool:
	if rustle_sounds.is_empty() or _rustle_player == null:
		return false
	_rustle_player.stream = rustle_sounds[_sound_rng.randi_range(0, rustle_sounds.size() - 1)]
	_rustle_player.pitch_scale = 1.0 + _sound_rng.randf_range(-rustle_pitch_jitter, rustle_pitch_jitter)
	_rustle_player.play()
	_rustle_count += 1
	return true


## Quantos farfalhares tocaram desde que a regiao abriu (usado pelos testes).
func get_rustle_count() -> int:
	return _rustle_count


func _player_is_walking_in_patch() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
	if _player == null:
		return false
	if _player is CharacterBody2D and (_player as CharacterBody2D).velocity.length() < 1.0:
		return false
	return is_in_patch_at(_player.global_position)