extends RefCounted
## Dados centralizados das culturas: estagios, quadros do sprite e tempos.
##
## Fica separado de plot.gd para que o crescimento possa passar de segundos
## para dias (Etapas futuras) sem alterar a maquina de estados do lote.

enum Stage { SEED, GROWING, MATURE }

const CARROT: StringName = &"carrot"

const CROPS := {
	CARROT: {
		"display_name": "Cenoura",
		"harvest_item": &"carrot",
		"harvest_amount": 1,
		# Quadro de cada estagio na folha assets/farming/crop_stages.png.
		"stage_frames": {Stage.SEED: 0, Stage.GROWING: 1, Stage.MATURE: 2},
		# Dias (noites dormidas com o solo regado) para concluir cada estagio.
		# 2026-12-19: o crescimento passou de segundos para dias; cenoura = 3 dias.
		"stage_durations": {Stage.SEED: 1.0, Stage.GROWING: 2.0},
	},
}


static func has_crop(crop_id: StringName) -> bool:
	return CROPS.has(crop_id)


static func display_name(crop_id: StringName) -> String:
	return _crop(crop_id).get("display_name", "Cultura")


static func harvest_item(crop_id: StringName) -> StringName:
	return _crop(crop_id).get("harvest_item", &"")


static func harvest_amount(crop_id: StringName) -> int:
	return _crop(crop_id).get("harvest_amount", 0)


static func stage_frame(crop_id: StringName, stage: int) -> int:
	var frames: Dictionary = _crop(crop_id).get("stage_frames", {})
	return frames.get(stage, frames.get(Stage.SEED, 0))


static func stage_duration(crop_id: StringName, stage: int) -> float:
	var durations: Dictionary = _crop(crop_id).get("stage_durations", {})
	return durations.get(stage, 0.0)


static func _crop(crop_id: StringName) -> Dictionary:
	return CROPS.get(crop_id, CROPS[CARROT])
