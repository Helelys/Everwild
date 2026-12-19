extends RefCounted
## Sintetizador chiptune suave das faixas do Everwild (sem amostras externas).
##
## Recebe a ficha de uma faixa (tools/music_tracks.gd) e devolve um
## AudioStreamWAV mono 16 bits pronto para gravar. Cada voz e' gerada nota a
## nota (onda + envelope ADSR + passa-baixa de 1 polo + vibrato opcional) e
## somada num buffer do tamanho exato do loop; o que passa do fim (release,
## eco) volta para o inicio, entao o loop emenda sem clique. Deterministico.

const MIX_RATE := 32000
const TWO_PI := TAU

## Instrumentos: onda, envelope (s), volume, corte do passa-baixa (Hz),
## vibrato (profundidade em semitons) e eco opcional por instrumento.
const INSTRUMENTS := {
	"lead": {"wave": "square", "duty": 0.25, "a": 0.012, "d": 0.12, "s": 0.55, "r": 0.10,
		"vol": 0.30, "cutoff": 3200.0, "vib": 0.12},
	"flute": {"wave": "triangle", "a": 0.06, "d": 0.20, "s": 0.75, "r": 0.25,
		"vol": 0.42, "cutoff": 2600.0, "vib": 0.18},
	"pluck": {"wave": "square", "duty": 0.5, "a": 0.004, "d": 0.22, "s": 0.18, "r": 0.08,
		"vol": 0.26, "cutoff": 2400.0, "vib": 0.0},
	"pad": {"wave": "triangle", "a": 0.45, "d": 0.6, "s": 0.7, "r": 0.8,
		"vol": 0.10, "cutoff": 1400.0, "vib": 0.05},
	"arp": {"wave": "square", "duty": 0.125, "a": 0.003, "d": 0.10, "s": 0.15, "r": 0.05,
		"vol": 0.09, "cutoff": 2800.0, "vib": 0.0},
	"stab": {"wave": "square", "duty": 0.25, "a": 0.003, "d": 0.08, "s": 0.0, "r": 0.04,
		"vol": 0.08, "cutoff": 2000.0, "vib": 0.0},
	"bass": {"wave": "triangle", "a": 0.006, "d": 0.15, "s": 0.8, "r": 0.06,
		"vol": 0.46, "cutoff": 900.0, "vib": 0.0},
	"bass_drive": {"wave": "square", "duty": 0.5, "a": 0.003, "d": 0.08, "s": 0.6, "r": 0.03,
		"vol": 0.20, "cutoff": 700.0, "vib": 0.0},
	"kick": {"wave": "kick", "vol": 0.55},
	"snare": {"wave": "snare", "vol": 0.22},
	"hat": {"wave": "hat", "vol": 0.06},
	"shaker": {"wave": "hat", "vol": 0.035},
}

const NOTE_INDEX := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
const CHORDS := {
	"maj": [0, 4, 7], "min": [0, 3, 7], "maj7": [0, 4, 7, 11], "min7": [0, 3, 7, 10],
	"7": [0, 4, 7, 10], "sus4": [0, 5, 7], "min9": [0, 3, 7, 14],
}


## "C#5" -> 73. Aceita sustenido (#) e bemol (b).
static func midi(note: String) -> int:
	var semis: int = NOTE_INDEX[note[0]]
	var rest := note.substr(1)
	if rest.begins_with("#"):
		semis += 1
		rest = rest.substr(1)
	elif rest.begins_with("b"):
		semis -= 1
		rest = rest.substr(1)
	return 12 * (int(rest) + 1) + semis


## "Am7" -> [raiz midi na oitava 3, intervalos]. Raiz + qualidade.
static func chord(name: String) -> Array:
	var root := name[0]
	var i := 1
	if name.length() > 1 and (name[1] == "#" or name[1] == "b"):
		root += name[1]
		i = 2
	var quality := name.substr(i)
	match quality:
		"": quality = "maj"
		"m": quality = "min"
		"m7": quality = "min7"
		"m9": quality = "min9"
	return [midi(root + "3"), CHORDS[quality]]


## Renderiza a faixa completa. Retorna o AudioStreamWAV em loop.
static func render(track: Dictionary) -> AudioStreamWAV:
	var bpm: float = track["bpm"]
	var beat_s: float = 60.0 / bpm
	var bars: Array = track["chords"]
	var length: int = int(round(bars.size() * 4 * beat_s * MIX_RATE))
	var mix := PackedFloat32Array()
	mix.resize(length)
	var echo_buf := PackedFloat32Array()
	echo_buf.resize(length)
	for event: Dictionary in _events(track, beat_s):
		var inst: Dictionary = INSTRUMENTS[event["inst"]]
		var target := echo_buf if event.get("echo", false) else mix
		_render_note(target, inst, event["midi"], event["t"], event["dur"], event["vel"])
	if track.has("echo"):
		var echo: Dictionary = track["echo"]
		_apply_echo(echo_buf, int(echo["beats"] * beat_s * MIX_RATE), echo["feedback"])
	for i in length:
		mix[i] += echo_buf[i]
	return _to_wav(_master(mix))


## Expande melodia, acordes, baixo, arpejo e bateria em notas com tempo (s).
static func _events(track: Dictionary, beat_s: float) -> Array:
	var events: Array = []
	var bars: Array = track["chords"]
	# Melodia: "A5:1 r:0.5 ..." por compasso; tempo continuo.
	if track.has("melody"):
		var t_beats := 0.0
		for bar: String in track["melody"]:
			for token: String in bar.split(" ", false):
				var parts := token.split(":")
				var beats := float(parts[1])
				if parts[0] != "r":
					events.append({"inst": track["lead"], "midi": midi(parts[0]),
						"t": t_beats * beat_s, "dur": beats * beat_s * 0.92, "vel": 1.0,
						"echo": track.has("echo")})
				t_beats += beats
	for b in bars.size():
		var c: Array = chord(bars[b])
		var root: int = c[0]
		var tones: Array = c[1]
		var bar_t: float = b * 4 * beat_s
		for layer: Dictionary in track["layers"]:
			_layer_events(events, layer, root, tones, bar_t, beat_s, b)
	return events


static func _layer_events(events: Array, layer: Dictionary, root: int, tones: Array,
		bar_t: float, beat_s: float, bar_index: int) -> void:
	var kind: String = layer["kind"]
	var inst: String = layer["inst"]
	var vel: float = layer.get("vel", 1.0)
	match kind:
		"pad":
			for tone: int in tones:
				events.append({"inst": inst, "midi": root + 12 + tone, "t": bar_t,
					"dur": 4 * beat_s * 0.98, "vel": vel})
		"arp":
			var step: float = layer["step"]
			var count: int = int(4.0 / step)
			var octave: int = layer.get("octave", 24)
			for i in count:
				var tone: int = tones[i % tones.size()] + (12 if (i / tones.size()) % 2 == 1 else 0)
				events.append({"inst": inst, "midi": root + octave + tone,
					"t": bar_t + i * step * beat_s, "dur": step * beat_s * 0.8, "vel": vel})
		"bass":
			# pattern: lista de [batida, intervalo, duracao] (intervalo em semitons).
			for hit: Array in layer["pattern"]:
				events.append({"inst": inst, "midi": root - 12 + int(hit[1]),
					"t": bar_t + float(hit[0]) * beat_s, "dur": float(hit[2]) * beat_s, "vel": vel})
		"stab":
			for beat: float in layer["beats"]:
				for tone: int in tones:
					events.append({"inst": inst, "midi": root + 12 + tone,
						"t": bar_t + beat * beat_s, "dur": 0.18 * beat_s, "vel": vel})
		"drum":
			if bar_index < int(layer.get("from_bar", 0)):
				return
			for beat: float in layer["beats"]:
				events.append({"inst": inst, "midi": 60, "t": bar_t + beat * beat_s,
					"dur": 0.0, "vel": vel})


static func _render_note(buf: PackedFloat32Array, inst: Dictionary, note: int,
		t0: float, dur: float, vel: float) -> void:
	var length := buf.size()
	var start := int(t0 * MIX_RATE)
	var wave: String = inst["wave"]
	var vol: float = inst["vol"] * vel
	if wave == "kick" or wave == "snare" or wave == "hat":
		_render_drum(buf, wave, start, vol)
		return
	var freq: float = 440.0 * pow(2.0, (note - 69) / 12.0)
	var a: float = inst["a"]
	var d: float = inst["d"]
	var s: float = inst["s"]
	var r: float = inst["r"]
	var vib: float = inst["vib"]
	var duty: float = inst.get("duty", 0.5)
	var lp: float = 1.0 - exp(-TWO_PI * float(inst["cutoff"]) / MIX_RATE)
	var total := int((dur + r) * MIX_RATE)
	var phase := 0.0
	var y := 0.0
	var gate_off: float = dur
	var level_at_release := 0.0
	for i in total:
		var t := float(i) / MIX_RATE
		var env: float
		if t < gate_off:
			if t < a:
				env = t / a
			elif t < a + d:
				env = 1.0 - (1.0 - s) * (t - a) / d
			else:
				env = s
			level_at_release = env
		else:
			env = level_at_release * maxf(0.0, 1.0 - (t - gate_off) / r)
		var f := freq
		if vib > 0.0 and t > 0.15:
			f *= pow(2.0, vib * sin(TWO_PI * 5.2 * t) / 12.0)
		phase = fmod(phase + f / MIX_RATE, 1.0)
		var x: float
		if wave == "square":
			x = 1.0 if phase < duty else -1.0
		else:
			x = 4.0 * absf(phase - 0.5) - 1.0
		y += lp * (x - y)
		var idx := (start + i) % length
		buf[idx] += y * env * vol


static func _render_drum(buf: PackedFloat32Array, wave: String, start: int, vol: float) -> void:
	var length := buf.size()
	var seed: int = 0x2545F491 ^ start
	var n: int
	match wave:
		"kick": n = int(0.22 * MIX_RATE)
		"snare": n = int(0.16 * MIX_RATE)
		_: n = int(0.045 * MIX_RATE)
	var phase := 0.0
	var prev := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		seed = (seed * 1103515245 + 12345) & 0x7fffffff
		var noise := float(seed) / 1073741823.5 - 1.0
		var x := 0.0
		match wave:
			"kick":
				var f := 50.0 + 110.0 * exp(-t * 30.0)
				phase += f / MIX_RATE
				x = sin(TWO_PI * phase) * exp(-t * 14.0)
			"snare":
				phase += 190.0 / MIX_RATE
				x = (noise * 0.7 + sin(TWO_PI * phase) * 0.4) * exp(-t * 22.0)
			_:
				x = (noise - prev) * exp(-t * 70.0)
				prev = noise
		buf[(start + i) % length] += x * vol


## Eco com realimentacao, percorrido duas vezes para a cauda emendar no loop.
static func _apply_echo(buf: PackedFloat32Array, delay: int, feedback: float) -> void:
	var length := buf.size()
	if delay <= 0 or delay >= length:
		return
	var dry := buf.duplicate()
	var wet := PackedFloat32Array()
	wet.resize(length)
	for i in length * 2:
		var idx := i % length
		var src := (i - delay + length * 2) % length
		wet[idx] = dry[src] * 0.55 + wet[src] * feedback if i >= delay else wet[idx]
	for i in length:
		buf[i] = dry[i] + wet[i] * 0.6


## Normaliza para pico 0,8 e aplica saturacao suave (sem clipping duro).
static func _master(mix: PackedFloat32Array) -> PackedFloat32Array:
	var peak := 0.0001
	for v in mix:
		peak = maxf(peak, absf(v))
	var gain := 0.8 / peak
	for i in mix.size():
		var x := mix[i] * gain
		mix[i] = x * (1.0 - absf(x) * 0.15)
	return mix


static func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = samples.size()
	return wav
