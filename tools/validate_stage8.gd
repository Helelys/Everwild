extends SceneTree
## Validacao automatizada da Etapa 8: fazenda V2, dia e noite, dormir.
##
## Cobre: DayCycleConfig (valores do .tres), DayClock solto (ritmo de 10 min a
## cada 7 s, 14 min reais por dia, pausa, formato da hora, noite, cor da luz,
## penalidade do desmaio com teto), plot.advance_day (cresce so' regado e o solo
## amanhece seco); e na cena principal: partida nova comeca na cabana ao lado
## da cama, relogio na HUD, o tempo para com a selecao aberta e anda com o
## jogador livre, luz clara dentro de casa e escura na fazenda a noite, dormir
## na cama (dia seguinte 6:00, roca cresce, sem penalidade) e desmaiar as 2:00
## (acorda na cama com 10% a menos de moedas), parede de terra da fazenda com
## colisao que nao vaza para a floresta.
##
## Uso: godot --headless --path . --script res://tools/validate_stage8.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CONFIG_PATH := "res://assets/data/day_cycle.tres"
const CropData = preload("res://scripts/farming/crop_data.gd")
const Plot = preload("res://scripts/farming/plot.gd")

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _economy: Economy
var _clock: DayClock


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 8 (fazenda V2, dia e noite) ===")
	_check_config()
	_check_clock_unit()
	_check_plot_unit()
	await _check_main()
	_finish()


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _finish() -> void:
	GameState.clear_selection()
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_config() -> void:
	var cfg := load(CONFIG_PATH) as DayCycleConfig
	_check(cfg != null, "configuração do dia carregada de %s" % CONFIG_PATH)
	if cfg == null:
		return
	_check(cfg.start_minute == 360 and cfg.end_minute == 1560, "dia das 6:00 as 2:00 (360..1560)")
	var steps: int = (cfg.end_minute - cfg.start_minute) / cfg.tick_minutes
	var real_minutes: float = steps * cfg.seconds_per_tick / 60.0
	_check(cfg.tick_minutes == 10 and is_equal_approx(cfg.seconds_per_tick, 7.0) and is_equal_approx(real_minutes, 14.0),
		"10 minutos do jogo a cada 7 s: o dia dura %.1f minutos reais" % real_minutes)
	_check(cfg.pass_out_penalty_percent == 10 and cfg.pass_out_penalty_max == 1000, "desmaio custa 10% das moedas, no máximo 1000")
	_check(cfg.tint_minutes.size() == cfg.tint_colors.size() and cfg.tint_minutes.size() >= 2, "pares de luz do dia consistentes")


func _new_clock() -> DayClock:
	var clock := DayClock.new()
	clock.config = load(CONFIG_PATH) as DayCycleConfig
	root.add_child(clock)
	clock.set_process(false)
	return clock


func _check_clock_unit() -> void:
	var clock := _new_clock()
	_check(clock.day == 1 and clock.minute == 360 and clock.get_time_text() == "6:00", "relógio começa no Dia 1 as 6:00")
	_check(clock.advance(6.9) == 0 and clock.minute == 360, "antes de 7 s o relógio não anda")
	_check(clock.advance(0.2) == 1 and clock.minute == 370 and clock.get_time_text() == "6:10", "7 s reais = 10 minutos do jogo")
	clock.paused = true
	_check(clock.advance(60.0) == 0 and clock.minute == 370, "pausado, o relógio não anda")
	clock.paused = false
	_check(DayClock.format_minute(13 * 60 + 40) == "13:40" and DayClock.format_minute(25 * 60 + 30) == "1:30",
		"formato da hora (13:40; 1:30 depois da meia-noite)")
	clock.set_time(1, 19 * 60 + 50)
	_check(not clock.is_night(), "19:50 ainda é dia para os encontros")
	clock.set_time(1, 20 * 60)
	_check(clock.is_night(), "a partir das 20:00 é noite")
	var noon: Color = clock.tint_at(12 * 60)
	var late: Color = clock.tint_at(23 * 60)
	_check(noon.is_equal_approx(Color(1, 1, 1)) and late.v < noon.v * 0.75, "luz plena ao meio-dia e escura as 23:00")
	_check(clock.pass_out_penalty(500) == 50 and clock.pass_out_penalty(25000) == 1000 and clock.pass_out_penalty(0) == 0,
		"penalidade: 10% de 500 = 50; teto 1000; sem moedas = 0")
	var ended := [0]
	clock.day_ended.connect(func(_d: int) -> void: ended[0] += 1)
	clock.set_time(1, 1550)
	clock.advance(7.0)
	_check(clock.has_ended() and ended[0] == 1 and clock.minute == 1560, "as 2:00 o dia acaba (sinal day_ended uma vez)")
	_check(clock.advance(70.0) == 0, "depois das 2:00 o relógio para até o dia seguinte")
	clock.start_next_day()
	_check(clock.day == 2 and clock.minute == 360 and not clock.has_ended(), "dia seguinte começa as 6:00")
	clock.queue_free()


func _check_plot_unit() -> void:
	var plot := (load("res://scenes/farming/plot.tscn") as PackedScene).instantiate()
	root.add_child(plot)
	plot.prepare()
	plot.plant(CropData.CARROT)
	plot.advance_day()
	_check(plot.growth_stage == CropData.Stage.SEED, "sem regar, a noite não faz a planta crescer")
	plot.water()
	plot.advance_day()
	_check(plot.growth_stage == CropData.Stage.GROWING and not plot.watered, "regada: brota em 1 noite e amanhece seca")
	plot.water()
	plot.advance_day()
	_check(plot.growth_stage == CropData.Stage.GROWING, "fase de crescimento leva 2 noites (1/2)")
	plot.water()
	plot.advance_day()
	_check(plot.state == Plot.State.MATURE, "cenoura madura em 3 noites regadas")
	plot.queue_free()


func _check_main() -> void:
	print("--- Cena principal ---")
	GameState.clear_selection()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_economy = _main.get_node("Economy") as Economy
	_clock = _main.call("get_day_clock") as DayClock
	_player = _regions.get_player() as Player
	_check(_clock != null and _clock.config != null, "DayClock em main.tscn com a configuração")
	_check(_main.get_node_or_null("DayTint") is CanvasModulate, "luz do mundo por CanvasModulate (a HUD fica fora)")
	_check(_regions.get_current_region_id() == RegionCatalog.CABIN_ID and _regions.get_current_spawn_id() == &"bed",
		"partida nova começa dentro da cabana, ao lado da cama")
	_check(String(_ui.get_hud().call("get_displayed_clock")) == "Primavera 1 6:00", "relógio na HUD: Primavera 1 6:00")
	# Sem Lumon a selecao so' abre pela pesquisadora (2026-12-20): abre-se
	# aqui como ela faria.
	_ui.open_monster_selection()
	var start_minute := _clock.minute
	await _wait_physics(4)
	_check(_clock.paused and _clock.minute == start_minute, "com a seleção inicial aberta o tempo não anda")
	var selection = _ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _wait_physics(4)
	_check(GameState.is_selection_confirmed() and not _ui.is_monster_selection_open(), "inicial escolhido, seleção fechada")
	# A selecao fecha e libera o jogador em alguns quadros; main.gd atualiza a
	# pausa no _process seguinte.
	var frames := 0
	while _clock.paused and frames < 120:
		await process_frame
		frames += 1
	_check(not _clock.paused, "jogador livre: o tempo corre")
	var tint := _main.get_node("DayTint") as CanvasModulate
	_check(tint.color.is_equal_approx(Color(1, 1, 1)), "dentro de casa a luz é clara")

	# Fazenda a noite.
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	_clock.set_time(1, 23 * 60)
	await _wait_physics(2)
	_check(tint.color.v < 0.8, "na fazenda as 23:00 a luz é escura (%.2f)" % tint.color.v)
	_check(String(_ui.get_hud().call("get_displayed_clock")) == "Primavera 1 23:00", "relógio acompanha a hora (23:00)")
	var farm := _regions.get_current_instance()
	var cliffs := farm.get_node_or_null("Cliffs") as TileMapLayer
	_check(cliffs != null and cliffs.collision_enabled, "parede de terra com colisão ativa na fazenda")

	# Dormir na cama: roca cresce, dia seguinte, sem penalidade.
	var field := farm.get_node("FarmingField")
	# A fazenda nao tem lotes prontos: cria um como o totem faria (ja' arado).
	var plot = field.add_plot(Vector2i(34, 25))
	plot.plant(CropData.CARROT)
	plot.water()
	_economy.remove_coins(_economy.get_coins())  # independe do saldo inicial
	_economy.add_coins(500)
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _wait_physics(2)
	_check(not cliffs.collision_enabled, "colisão da parede da fazenda desligada fora da fazenda")
	var beds := root.get_tree().get_nodes_in_group(&"beds")
	var bed: Bed = null
	for node in beds:
		if _regions.get_current_instance().is_ancestor_of(node):
			bed = node
	_check(bed != null, "cama da cabana no grupo beds")
	if bed != null:
		bed.request_sleep()
		_ui.get_confirm_panel().call("answer", true)  # de dia a cama pergunta: "Até amanhã"
		await _wait_sleep()
	_check(_clock.day == 2 and _clock.minute == 360, "dormir: começa o Dia 2 as 6:00")
	_check(plot.growth_stage == CropData.Stage.GROWING and not plot.watered, "dormir: a roca regada cresce e o solo seca")
	_check(_economy.get_coins() == 500, "dormir na cama não custa moedas")
	_check(_regions.get_current_region_id() == RegionCatalog.CABIN_ID
			and _player.global_position.distance_to(_regions.get_current_instance().get_spawn_position(&"bed")) < 1.0,
		"acorda ao lado da cama")
	_check(_player.is_control_enabled() and not bool(_main.call("is_sleeping")), "jogador livre depois de acordar")
	_check(String(_ui.get_hud().call("get_displayed_clock")) == "Primavera 2 6:00", "HUD mostra Primavera 2 6:00")

	# Desmaio as 2:00 na fazenda.
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	_clock.set_time(2, 1550)
	_clock.advance(7.0)
	await _wait_sleep()
	_check(_clock.day == 3 and _clock.minute == 360, "desmaio as 2:00: começa o Dia 3")
	_check(_economy.get_coins() == 450, "desmaio custa 10%% das moedas (500 -> %d)" % _economy.get_coins())
	_check(_regions.get_current_region_id() == RegionCatalog.CABIN_ID, "desmaio: acorda na cabana")
	_check(String(_ui.get_hud().call("get_notice_text")).contains("desmaiou"), "aviso do desmaio na HUD")


func _wait_sleep() -> void:
	await _wait_physics(2)
	var guard := 0
	while bool(_main.call("is_sleeping")) and guard < 600:
		await process_frame
		guard += 1
	await _wait_physics(2)
