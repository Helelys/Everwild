extends SceneTree
## Gera as folhas dos estilos da criacao de personagem (2026-12-21): para cada
## corpo x penteado fora do padrao, a folha de andar (tools/player_art.gd) e a
## dos golpes (tools/player_swing_art.gd), em assets/characters/player/styles/.
## O padrao (espetado, macacao) continua em player_sheet.png e
## player_swing_sheet.png (generate_player.gd / generate_player_swing.gd).
## As cores nao entram aqui: o jogo troca por shader (scripts/player/player_look.gd).
## Uso: godot --headless --path . --script res://tools/generate_player_styles.gd
## e depois --import.

const PlayerArt := preload("res://tools/player_art.gd")
const SwingArt := preload("res://tools/player_swing_art.gd")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/player/styles"))
	var count := 0
	for body in PlayerArt.BODY_IDS.size():
		for hair in PlayerArt.HAIR_IDS.size():
			if hair == 0 and body == 0:
				continue
			PlayerArt.set_style(hair, body)
			PlayerArt.build_sheet().save_png(ProjectSettings.globalize_path(PlayerArt.sheet_path(hair, body)))
			SwingArt.build_sheet().save_png(ProjectSettings.globalize_path(PlayerArt.sheet_path(hair, body, true)))
			count += 2
	PlayerArt.set_style(0, 0)
	print("Folhas de estilo geradas: %d" % count)
	quit()
