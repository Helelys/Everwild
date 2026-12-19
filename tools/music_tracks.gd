extends RefCounted
## Fichas das faixas originais do Everwild, lidas por tools/music_synth.gd.
##
## Cada faixa tem 16 compassos de 4 tempos que formam um loop:
## - chords: um acorde por compasso ("Am", "F#m", "G", "B"...);
## - melody: um texto por compasso, "nota:tempos" separados por espaco
##   ("r" e' pausa); cada compasso soma exatamente 4 tempos;
## - layers: acompanhamento gerado a partir do acorde (pad, arpejo, baixo,
##   acordes curtos e bateria);
## - echo (opcional): eco na melodia, em tempos e realimentacao.

const TRACKS := {
	# Tema do menu: calmo e esperancoso, flauta com eco sobre pad e arpejo.
	"menu": {
		"bpm": 84.0, "lead": "flute", "echo": {"beats": 0.75, "feedback": 0.35},
		"chords": ["D", "Bm", "G", "A", "D", "F#m", "G", "A",
			"Bm", "G", "D", "A", "G", "A", "D", "D"],
		"melody": [
			"F#5:1.5 E5:0.5 D5:1 A4:1", "B4:1.5 C#5:0.5 D5:1 F#5:1",
			"G5:1.5 F#5:0.5 E5:1 D5:1", "E5:3 r:1",
			"A5:1.5 F#5:0.5 D5:1 F#5:1", "A5:1.5 F#5:0.5 C#5:1 E5:1",
			"D5:1 E5:1 G5:1 B5:1", "A5:3 r:1",
			"F#5:1.5 D5:0.5 B4:2", "G5:1.5 E5:0.5 B4:2",
			"A4:1 D5:1 F#5:1 A5:1", "G5:1 F#5:1 E5:2",
			"B5:1.5 A5:0.5 G5:1 E5:1", "C#5:1 E5:1 A5:2",
			"F#5:1.5 E5:0.5 D5:2", "D5:2 r:2",
		],
		"layers": [
			{"kind": "pad", "inst": "pad"},
			{"kind": "arp", "inst": "arp", "step": 0.5, "vel": 0.8},
			{"kind": "bass", "inst": "bass", "vel": 0.8, "pattern": [[0, 0, 1.8], [2, 7, 1.8]]},
		],
	},
	# Fazenda: alegre e saltitante, "um-pa" de baixo e acordes no contratempo.
	"farm": {
		"bpm": 108.0, "lead": "lead",
		"chords": ["G", "C", "G", "D", "G", "C", "D", "G",
			"Em", "C", "G", "D", "Em", "C", "D", "G"],
		"melody": [
			"B4:0.5 D5:0.5 G5:1 F#5:0.5 G5:0.5 A5:1", "G5:1 E5:1 C5:1 E5:1",
			"D5:0.5 B4:0.5 D5:1 G5:0.5 F#5:0.5 G5:1", "A5:2 F#5:1 r:1",
			"B5:0.5 A5:0.5 G5:1 D5:0.5 E5:0.5 G5:1", "E5:1 G5:1 C6:1 B5:1",
			"A5:1 F#5:0.5 E5:0.5 D5:1 F#5:1", "G5:2 r:2",
			"E5:1 G5:0.5 B5:0.5 B5:1 A5:1", "G5:1 E5:0.5 G5:0.5 C6:2",
			"B5:1 A5:0.5 G5:0.5 D5:1 G5:1", "F#5:1 A5:1 D6:2",
			"E6:1 D6:0.5 B5:0.5 G5:1 B5:1", "C6:1 B5:0.5 A5:0.5 G5:1 E5:1",
			"D5:1 F#5:1 A5:1 C6:1", "B5:1 G5:1 r:2",
		],
		"layers": [
			{"kind": "bass", "inst": "bass", "pattern": [[0, 0, 0.6], [1, 7, 0.6], [2, 0, 0.6], [3, 7, 0.6]]},
			{"kind": "stab", "inst": "stab", "beats": [0.5, 1.5, 2.5, 3.5]},
			{"kind": "drum", "inst": "kick", "beats": [0.0, 2.0], "vel": 0.7},
			{"kind": "drum", "inst": "shaker", "beats": [0.5, 1.5, 2.5, 3.5]},
		],
	},
	# Floresta: misteriosa e espacosa, flauta com eco longo, pad e brilhos.
	"forest": {
		"bpm": 72.0, "lead": "flute", "echo": {"beats": 1.0, "feedback": 0.4},
		"chords": ["Am", "G", "F", "Em", "Am", "G", "Dm", "E",
			"F", "G", "Am", "Em", "F", "G", "Am", "Am"],
		"melody": [
			"E5:2 A5:1 G5:1", "D5:3 r:1", "C5:1 D5:1 E5:1 F5:1", "G5:2 E5:2",
			"A5:1.5 B5:0.5 C6:1 B5:1", "G5:3 r:1", "F5:1 E5:1 D5:1 A4:1", "G#4:2 B4:2",
			"A4:1 C5:1 F5:2", "D5:1 G5:1 B5:2", "C6:1.5 B5:0.5 A5:2", "G5:1 E5:1 B4:2",
			"A5:2 G5:1 F5:1", "E5:1 D5:1 B4:2", "A4:4", "r:4",
		],
		"layers": [
			{"kind": "pad", "inst": "pad", "vel": 1.2},
			{"kind": "arp", "inst": "arp", "step": 1.0, "vel": 0.7, "octave": 24},
			{"kind": "bass", "inst": "bass", "vel": 0.7, "pattern": [[0, 0, 3.8]]},
		],
	},
	# Batalha: rapida e tensa, baixo pulsante em colcheias e bateria cheia.
	"battle": {
		"bpm": 144.0, "lead": "lead",
		"chords": ["Em", "Em", "C", "D", "Em", "Em", "C", "B",
			"Am", "C", "D", "Em", "Am", "C", "B", "B"],
		"melody": [
			"E5:0.5 E5:0.5 G5:0.5 E5:0.5 B5:1 A5:0.5 G5:0.5", "F#5:0.5 G5:0.5 F#5:0.5 E5:0.5 D5:1 E5:1",
			"E5:0.5 G5:0.5 C6:1 B5:0.5 A5:0.5 G5:1", "F#5:1 A5:1 D6:1 r:1",
			"B5:0.5 B5:0.5 A5:0.5 G5:0.5 E5:1 G5:1", "A5:0.5 B5:0.5 A5:0.5 G5:0.5 F#5:1 E5:1",
			"G5:1 E5:0.5 G5:0.5 C6:1 E6:1", "D#6:2 B5:1 F#5:1",
			"A5:1 C6:0.5 A5:0.5 E5:1 A5:1", "G5:1 E5:0.5 G5:0.5 C6:2",
			"F#5:0.5 A5:0.5 D6:1 C6:0.5 B5:0.5 A5:1", "B5:2 G5:1 E5:1",
			"E6:1 D6:0.5 C6:0.5 B5:1 A5:1", "G5:1 A5:0.5 B5:0.5 C6:1 E6:1",
			"D#6:1 C6:0.5 B5:0.5 A5:1 F#5:1", "B5:2 D#5:1 F#5:1",
		],
		"layers": [
			{"kind": "bass", "inst": "bass_drive", "pattern": [[0, 0, 0.45], [0.5, 0, 0.45], [1, 12, 0.45],
				[1.5, 0, 0.45], [2, 0, 0.45], [2.5, 0, 0.45], [3, 12, 0.45], [3.5, 7, 0.45]]},
			{"kind": "bass", "inst": "bass", "vel": 0.6, "pattern": [[0, 0, 2], [2, 0, 2]]},
			{"kind": "arp", "inst": "arp", "step": 0.25, "vel": 0.6},
			{"kind": "drum", "inst": "kick", "beats": [0.0, 1.5, 2.5]},
			{"kind": "drum", "inst": "snare", "beats": [1.0, 3.0]},
			{"kind": "drum", "inst": "hat", "beats": [0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5]},
		],
	},
}
