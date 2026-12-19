extends SceneTree
## Gera as faixas de musica do Everwild em assets/audio/music/<id>.wav a
## partir das fichas de tools/music_tracks.gd. Uso:
##   godot --headless --path . --script res://tools/generate_music.gd [-- id ...]
## Depois de gerar, rode o import (godot --headless --path . --import); os
## .import das faixas ja' pedem loop continuo (edit/loop_mode=2).

const MusicSynth := preload("res://tools/music_synth.gd")
const MusicTracks := preload("res://tools/music_tracks.gd")
const OUT_DIR := "res://assets/audio/music"


func _initialize() -> void:
	var only: PackedStringArray = OS.get_cmdline_user_args()
	var failures := 0
	for id: String in MusicTracks.TRACKS:
		if not only.is_empty() and not only.has(id):
			continue
		var track: Dictionary = MusicTracks.TRACKS[id]
		if not _bars_ok(id, track):
			failures += 1
			continue
		var start := Time.get_ticks_msec()
		var wav: AudioStreamWAV = MusicSynth.render(track)
		var path := "%s/%s.wav" % [OUT_DIR, id]
		var err := wav.save_to_wav(ProjectSettings.globalize_path(path))
		var seconds := wav.data.size() / 2.0 / MusicSynth.MIX_RATE
		print("%s: %s (%.1f s de loop, %d ms)" % [path, error_string(err), seconds, Time.get_ticks_msec() - start])
		if err != OK:
			failures += 1
	quit(1 if failures > 0 else 0)


## Cada compasso da melodia precisa somar 4 tempos e casar com os acordes.
func _bars_ok(id: String, track: Dictionary) -> bool:
	var bars: Array = track["melody"]
	if bars.size() != (track["chords"] as Array).size():
		push_error("%s: %d compassos de melodia para %d acordes" % [id, bars.size(), track["chords"].size()])
		return false
	for i in bars.size():
		var total := 0.0
		for token: String in (bars[i] as String).split(" ", false):
			total += float(token.split(":")[1])
		if not is_equal_approx(total, 4.0):
			push_error("%s: compasso %d soma %.2f tempos" % [id, i + 1, total])
			return false
	return true
