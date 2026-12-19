extends SceneTree
## Auditoria de paleta do FarmRPG (Etapa V1) — SOMENTE LEITURA.
##
## Confere se as cores do projeto estao centralizadas em
## scripts/art/palette.gd, se o gerador procedural nao tem mais literais
## inline (fora de MONSTER_ART), se os hexes de ART_GUIDELINES §5.8 viraram
## tokens, se ha duplicatas nao documentadas e qual e' o orcamento de cores
## dos PNGs de assets/**. Nenhum arquivo e' criado ou alterado.
##
## Uso:
##   godot --headless --path . --script res://tools/audit_palette.gd
##   godot --headless --path . --script res://tools/audit_palette.gd -- --summary
##   godot --headless --path . --script res://tools/audit_palette.gd -- --detail
##
## Codigo de saida: 0 = FAIL=0; 1 = pelo menos um criterio violado.
## A logica fica em tools/audit_palette_core.gd (reaproveitada por
## tools/validate_v1.gd).

const AuditCore := preload("res://tools/audit_palette_core.gd")


func _initialize() -> void:
	var detail := true
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--summary":
			detail = false
		elif arg == "--detail":
			detail = true
	var data: Dictionary = AuditCore.analyze()
	print(AuditCore.format_report(data, detail))
	quit(AuditCore.exit_code(data))
