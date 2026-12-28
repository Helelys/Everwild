// Trilha do Everwild (2026-12-24): uma melodia por lugar e hora, para a musica
// nao repetir. Cada faixa tem 3 partes de 8 compassos (A, B, A'); no A' o tema
// volta com outro instrumento e outro acompanhamento.
//   chirp build art_src/audio/songs.cx.js  ->  out/music/*.wav
//   node art_src/audio/export.mjs          ->  assets/audio/music/*.wav
// Melodia: "nota:tempos" separados por espaco ("r" = pausa); cada compasso soma 4.

inst("flute", { wave: "triangle", env: [0.03, 0.1, 0.75, 0.16], vol: 0.3, vibrato: { rate: 5, depth: 0.12, delay: 0.2 } })
inst("clarinet", { wave: "square", duty: 0.5, env: [0.025, 0.1, 0.7, 0.1], vol: 0.13, filter: { type: "lp", cutoff: 1700 } })
inst("reed", { wave: "saw", env: [0.02, 0.08, 0.7, 0.08], vol: 0.12, filter: { type: "lp", cutoff: 2100 }, vibrato: { rate: 6, depth: 0.1 } })
inst("horn", { wave: "fm", fm: { ratio: 1, index: 1.6 }, env: [0.05, 0.2, 0.7, 0.2], vol: 0.17 })
inst("violin", { wave: "saw", env: [0.05, 0.1, 0.75, 0.14], vol: 0.12, filter: { type: "lp", cutoff: 2600 }, vibrato: { rate: 5.6, depth: 0.18, delay: 0.12 } })
inst("box", { wave: "fm", fm: { ratio: 3, index: 1.3, decay: 0.25 }, env: [0.001, 0.5, 0, 0.5], vol: 0.24 })
inst("piano", { wave: "fm", fm: { ratio: 1, index: 1.6, decay: 0.35 }, env: [0.002, 0.7, 0.12, 0.25], vol: 0.24 })
inst("marimba", { wave: "sine", env: [0.001, 0.22, 0, 0.12], vol: 0.34 })
inst("guitar", { wave: "saw", env: [0.002, 0.28, 0.05, 0.14], vol: 0.15, filter: { type: "lp", from: 2600, to: 700 } })
inst("strings", { wave: "saw", env: [0.35, 0.3, 0.7, 0.6], vol: 0.05, filter: { type: "lp", cutoff: 1100 } })
inst("glow", { wave: "triangle", env: [0.4, 0.4, 0.7, 0.8], vol: 0.075 })
inst("bass", { wave: "triangle", env: [0.006, 0.12, 0.7, 0.08], vol: 0.36 })
inst("growl", { wave: "saw", env: [0.004, 0.08, 0.75, 0.05], vol: 0.2, filter: { type: "lp", cutoff: 800 } })
inst("shaker", (f, d, a) => [noise({ color: "white", dur: 0.03, env: [0.008, 0.03, 0.1, 0.03], filter: { type: "hp", cutoff: 5200 }, vol: a ? 0.12 : 0.07 })])
inst("rim", (f, d, a) => [tone({ wave: "triangle", freq: 820, to: 610, dur: 0.02, env: [0.001, 0.03, 0, 0.02], vol: 0.2 }), noise({ dur: 0.01, env: [0.001, 0.015, 0, 0.01], filter: { type: "bp", cutoff: 2400 }, vol: 0.18 })])
inst("thump", (f, d, a) => [tone({ wave: "sine", freq: 120, to: 48, slide: 0.08, dur: 0.1, env: [0.002, 0.1, 0.2, 0.06], vol: a ? 0.55 : 0.42 })])
inst("drip", { wave: "sine", env: [0.001, 0.35, 0, 0.6], vol: 0.2 })

const STEPS = 4
const REST = Array(16).fill(".").join(" ")

function bar(text, where) {
  const out = []
  let beats = 0
  for (const token of text.trim().split(/\s+/)) {
    const [note, length] = token.split(":")
    const n = Math.round(Number(length) * STEPS)
    beats += Number(length)
    out.push(note === "r" ? "." : note, ...Array(n - 1).fill(note === "r" ? "." : "-"))
  }
  if (Math.abs(beats - 4) > 1e-6) throw new Error(`${where}: compasso com ${beats} tempos: ${text}`)
  return out.join(" ")
}

const up = (note, n = 1) => note.replace(/-?\d+$/, (d) => String(Number(d) + n))
const grid = (hits) => { const s = Array(16).fill("."); for (const [at, tok, len = 1] of hits) { s[at] = tok; for (let i = 1; i < len && at + i < 16; i++) s[at + i] = "-" } return s.join(" ") }

// Acompanhamentos: recebem o acorde e devolvem um compasso.
const ACC = {
  pad: (c) => grid([[0, chord(c, 3), 16]]),
  padHigh: (c) => grid([[0, chord(c, 4), 16]]),
  arp: (c) => { const t = chord(c, 3).split("+"); const s = [t[0], t[1], t[2], up(t[0]), up(t[1]), up(t[0]), t[2], t[1]]; return grid(s.map((n, i) => [i * 2, n, 2])) },
  arpHigh: (c) => { const t = chord(c, 4).split("+"); const s = [t[2], t[1], up(t[0]), t[1], t[2], t[1], up(t[0]), t[2]]; return grid(s.map((n, i) => [i * 2, n, 2])) },
  arpSlow: (c) => { const t = chord(c, 3).split("+"); return grid([t[0], t[2], up(t[1]), t[2]].map((n, i) => [i * 4, n, 4])) },
  roll: (c) => { const t = chord(c, 3).split("+"); const s = [t[0], t[2], up(t[0]), t[2]]; return grid(Array.from({ length: 16 }, (_, i) => [i, s[i % 4]])) },
  offbeat: (c) => grid([2, 6, 10, 14].map((i) => [i, chord(c, 4), 1])),
  strum: (c) => grid([[0, chord(c, 3), 3], [4, chord(c, 4), 2], [7, chord(c, 4), 1], [10, chord(c, 4), 2], [12, chord(c, 4), 2], [14, chord(c, 4), 1]]),
  comp: (c) => grid([[0, chord(c, 3), 5], [6, chord(c, 4), 4], [12, chord(c, 4), 3]]),
  stab: (c) => grid([[0, chord(c, 4), 1], [3, chord(c, 4), 1], [6, chord(c, 4), 1], [10, chord(c, 4), 1], [12, chord(c, 4), 1]]),
  root: (c) => grid([[0, chord(c, 2).split("+")[0], 14]]),
  two: (c) => { const t = chord(c, 2).split("+"); return grid([[0, t[0], 6], [8, t[2], 6]]) },
  bounce: (c) => { const t = chord(c, 2).split("+"); return grid([[0, t[0], 2], [4, t[2], 2], [8, t[0], 2], [12, t[2], 1], [14, t[1], 2]]) },
  groove: (c) => { const t = chord(c, 2).split("+"); return grid([[0, t[0], 3], [6, t[0], 2], [8, t[2], 3], [14, up(t[0]), 1]]) },
  drive: (c) => { const t = chord(c, 2).split("+"); return grid([0, 2, 3, 4, 6, 8, 10, 11, 12, 14].map((i) => [i, i === 6 || i === 14 ? t[2] : t[0], 1])) },
  walk: (c) => { const t = chord(c, 2).split("+"); return grid([t[0], t[1], t[2], t[1]].map((n, i) => [i * 4, n, 3])) },
}
const DRUMS = {
  shaker: { shaker: "x . X . x . X . x . X . x . X ." },
  soft: { shaker: "x . X . x . X . x . X . x . X .", thump: "x . . . . . . . x . . . . . . ." },
  stroll: { thump: "x . . . . . x . x . . . . . . .", rim: ". . . . x . . . . . . . x . . .", shaker: ". . x . . . x . . . x . . . x ." },
  bossa: { thump: "x . . x . . . . x . . x . . . .", rim: "x . . x . . x . . . x . . x . .", shaker: "x x X x x x X x x x X x x x X x" },
  jig: { thump: "x . . . x . . . x . . . x . . .", rim: ". . x . . . x . . . x . . x x .", shaker: "X . x x X . x x X . x x X . x x" },
  tribal: { tom: "x . . x . . x . . . x . x . . .", thump: "X . . . . . . . X . . . . . x .", rim: ". . . . x . . . . . . . x . . x" },
  fight: { kick: "x . . x . . x . x . . x . . x .", snare: ". . . . x . . . . . . . x . . .", hat: "x . x . x . x . x . x . x . x ." },
  charge: { kick: "x . x . x . x . x . x . x . x .", snare: ". . . . x . . x . . . . x . x x", hat: "x x x x x x x x x x x x x x x x" },
}

// Toca `parts` em sequencia. Cada parte: ch (8 acordes), m (8 compassos), lead
// [instrumento, volume, oitavas], acc [[tipo, instrumento, volume]], drums [tipo, volume].
function piece(name, { bpm, swing = 0, vol = 0.7, wet = 0.22, size = 0.6 }, parts) {
  const total = parts.reduce((n, p) => n + p.ch.length, 0)
  const lanes = new Map()
  const put = (key, voice, volume, at, bars) => {
    if (!lanes.has(key)) lanes.set(key, { voice, volume, bars: Array(total).fill(REST) })
    bars.forEach((b, i) => { lanes.get(key).bars[at + i] = b })
  }
  let at = 0
  parts.forEach((p, index) => {
    if (p.m) {
      if (p.m.length !== p.ch.length) throw new Error(`${name}: parte ${index} com ${p.m.length} compassos`)
      for (const [voice, volume, shift = 0] of [p.lead, ...(p.also ? [p.also] : [])]) {
        put(`m${voice}${volume}${shift}`, voice, volume, at, p.m.map((b, i) => {
          const line = bar(b, `${name} parte ${index} compasso ${i + 1}`)
          return shift ? line.split(" ").map((t) => /\d/.test(t) ? up(t, shift) : t).join(" ") : line
        }))
      }
    }
    for (const [kind, voice, volume] of p.acc || []) put(`${kind}${voice}${volume}`, voice, volume, at, p.ch.map((c) => ACC[kind](c)))
    if (p.drums) for (const [voice, line] of Object.entries(DRUMS[p.drums[0]])) put(`d${voice}${p.drums[1]}`, voice, p.drums[1], at, p.ch.map(() => line))
    at += p.ch.length
  })
  song(name, { bpm, swing, vol, fx: [reverb({ mix: wet, size }), limiter({ ceiling: 0.8 })] },
    [...lanes.values()].map((l) => track(l.voice, l.bars.join(" | "), { vol: l.volume })))
}

// ----------------------------------------------------------------- fazenda
{
  const A = ["C", "G", "Am", "F", "C", "F", "G", "C"]
  const a = ["E5:1 G5:.5 E5:.5 C5:1 D5:.5 E5:.5", "D5:1.5 B4:.5 G4:2", "C5:1 E5:.5 C5:.5 A4:1 B4:.5 C5:.5", "A4:3 r:1",
    "E5:1 G5:.5 A5:.5 G5:1 E5:1", "F5:1 A5:.5 F5:.5 C5:1 D5:1", "B4:.5 D5:.5 G5:1 F5:.5 D5:.5 B4:1", "C5:3 r:1"]
  const B = ["F", "G", "Em", "Am", "F", "G", "C", "G"]
  const b = ["A5:1.5 G5:.5 F5:1 A5:1", "G5:1.5 F5:.5 D5:2", "G5:1 E5:1 B4:1 E5:1", "C5:2 r:1 A4:1",
    "A4:.5 C5:.5 F5:1 E5:.5 F5:.5 A5:1", "G5:1 D5:1 B4:1 D5:1", "E5:1.5 D5:.5 C5:2", "D5:1 B4:1 G4:1 r:1"]
  piece("farm_morning", { bpm: 100 }, [
    { ch: A, m: a, lead: ["flute", 1], acc: [["arp", "guitar", .8], ["two", "bass", .9]], drums: ["shaker", .8] },
    { ch: B, m: b, lead: ["clarinet", 1.1], acc: [["offbeat", "marimba", .35], ["bounce", "bass", .9], ["pad", "strings", .8]], drums: ["soft", .8] },
    { ch: A, m: a, lead: ["marimba", 1.1], also: ["flute", .35, 1], acc: [["strum", "guitar", .5], ["bounce", "bass", .9]], drums: ["stroll", .7] },
  ])
}
{
  const A = ["Fmaj7", "Dm7", "Gm7", "C7", "Fmaj7", "Bbmaj7", "C7", "F"]
  const a = ["r:1 A4:.5 C5:.5 E5:1.5 C5:.5", "D5:2.5 r:.5 A4:1", "Bb4:1 D5:.5 F5:.5 D5:1 Bb4:1", "C5:3 r:1",
    "r:1 A4:.5 C5:.5 F5:1.5 E5:.5", "D5:1 F5:1 A5:1 F5:1", "G5:1.5 E5:.5 C5:1 E5:1", "F5:3 r:1"]
  const B = ["Bbmaj7", "Am7", "Gm7", "Fmaj7", "Bbmaj7", "Am7", "Gm7", "C7"]
  const b = ["D5:1.5 C5:.5 Bb4:1 D5:1", "C5:2 E5:1 G5:1", "F5:1.5 D5:.5 Bb4:2", "A4:1 C5:1 E5:2",
    "F5:1 D5:1 A5:1.5 F5:.5", "E5:1 C5:1 G5:2", "D5:1 F5:.5 D5:.5 Bb4:1 G4:1", "Bb4:1 C5:1 E5:1 r:1"]
  piece("farm_afternoon", { bpm: 84, swing: 0.2 }, [
    { ch: A, m: a, lead: ["clarinet", 1.1], acc: [["comp", "piano", .5], ["groove", "bass", .8]], drums: ["shaker", .7] },
    { ch: B, m: b, lead: ["piano", 1], acc: [["pad", "strings", .9], ["groove", "bass", .8], ["arpHigh", "box", .2]], drums: ["stroll", .6] },
    { ch: A, m: a, lead: ["flute", .9], acc: [["arp", "guitar", .7], ["groove", "bass", .8]], drums: ["stroll", .6] },
  ])
}
// ------------------------------------------------------------------- vila
{
  const A = ["D", "A", "Bm", "G", "D", "G", "A", "D"]
  const a = ["F#5:.5 G5:.5 A5:1 F#5:.5 E5:.5 D5:1", "E5:1 C#5:1 A4:2", "D5:.5 E5:.5 F#5:1 D5:.5 C#5:.5 B4:1", "B4:1 D5:1 G5:2",
    "F#5:.5 G5:.5 A5:1 D6:1 A5:1", "B5:1 G5:.5 A5:.5 B5:1 G5:1", "A5:1 G5:.5 F#5:.5 E5:1 C#5:1", "D5:3 r:1"]
  const B = ["G", "D", "Em", "Bm", "G", "D", "E7", "A"]
  const b = ["B4:1 D5:.5 G5:.5 B5:1.5 A5:.5", "A5:1 F#5:1 D5:2", "G5:1 E5:.5 F#5:.5 G5:1 B5:1", "F#5:2 D5:1 r:1",
    "G5:1 B5:.5 A5:.5 G5:1 D5:1", "F#5:1 A5:.5 G5:.5 F#5:1 D5:1", "E5:1 G#5:1 B5:1 G#5:1", "A5:2 C#5:1 E5:1"]
  piece("town_day", { bpm: 112 }, [
    { ch: A, m: a, lead: ["reed", 1.1], acc: [["offbeat", "guitar", .4], ["bounce", "bass", .9]], drums: ["stroll", .8] },
    { ch: B, m: b, lead: ["violin", 1.05], acc: [["arp", "piano", .5], ["two", "bass", .9], ["pad", "strings", .7]], drums: ["soft", .8] },
    { ch: A, m: a, lead: ["flute", .9], also: ["reed", .45, -1], acc: [["strum", "guitar", .5], ["bounce", "bass", .9]], drums: ["stroll", .8] },
  ])
}
{
  const A = ["A", "F#m", "D", "E", "A", "C#m", "D", "E"]
  const a = ["C#5:1.5 E5:.5 A5:2", "F#5:1.5 E5:.5 C#5:2", "D5:1 F#5:1 A5:1 F#5:1", "E5:2 B4:1 r:1",
    "C#5:1.5 E5:.5 A5:1 B5:1", "G#5:1.5 E5:.5 C#5:2", "F#5:1 D5:1 A4:1 D5:1", "E5:1 G#5:1 B4:1 r:1"]
  const B = ["D", "E", "C#m", "F#m", "Bm", "E", "A", "A"]
  const b = ["A4:.5 D5:.5 F#5:1 A5:1 F#5:1", "G#5:1.5 F#5:.5 E5:2", "E5:.5 G#5:.5 C#6:1 B5:.5 G#5:.5 E5:1", "F#5:2 A5:1 C#5:1",
    "D5:1 F#5:.5 D5:.5 B4:1 D5:1", "E5:1.5 D5:.5 B4:1 G#4:1", "A4:1 C#5:1 E5:1 C#5:1", "A4:2 r:2"]
  piece("town_walk", { bpm: 96, swing: 0.12 }, [
    { ch: A, m: a, lead: ["piano", 1.05], acc: [["groove", "bass", .8], ["offbeat", "marimba", .3]], drums: ["bossa", .6] },
    { ch: B, m: b, lead: ["flute", .95], acc: [["comp", "guitar", .6], ["groove", "bass", .8], ["pad", "strings", .8]], drums: ["bossa", .6] },
    { ch: A, m: a, lead: ["clarinet", 1.1], also: ["box", .3, 1], acc: [["arp", "guitar", .7], ["two", "bass", .9]], drums: ["soft", .7] },
  ])
}
// ------------------------------------------------------------------ noite
{
  const A = ["Em7", "Cmaj7", "G", "D", "Em7", "Cmaj7", "Am7", "Bm7"]
  const a = ["B4:2 D5:1 G5:1", "E5:3 r:1", "D5:2 B4:1 D5:1", "A4:3 r:1", "G5:2 E5:1 D5:1", "B4:2 C5:1 E5:1", "C5:1.5 E5:.5 A5:2", "F#5:3 r:1"]
  const B = ["Cmaj7", "D", "Em7", "G", "Cmaj7", "D", "Em7", "Em7"]
  const b = ["G5:2 E5:2", "F#5:1.5 E5:.5 D5:2", "B4:1 E5:1 G5:2", "D5:3 r:1", "E5:1 G5:1 B5:2", "A5:2 F#5:2", "G5:2 E5:2", "B4:3 r:1"]
  piece("night_calm", { bpm: 66, wet: 0.34, size: 0.8 }, [
    { ch: A, m: a, lead: ["box", .9], acc: [["pad", "glow", 1], ["root", "bass", .6]] },
    { ch: B, m: b, lead: ["flute", .75], acc: [["arpSlow", "piano", .5], ["pad", "glow", .9], ["root", "bass", .6]] },
    { ch: A, m: a, lead: ["piano", .8], also: ["box", .25, 1], acc: [["pad", "strings", .9], ["arpSlow", "guitar", .5], ["root", "bass", .6]] },
  ])
}
{
  const A = ["Dbmaj7", "Bbm7", "Gbmaj7", "Ab", "Dbmaj7", "Fm7", "Gbmaj7", "Ab"].map((c) => c)
  const a = ["r:.5 F5:.5 Ab5:1 C5:2", "Db5:1 F5:1 Ab4:2", "Bb4:1 Db5:1 F5:1.5 Eb5:.5", "C5:3 r:1",
    "r:.5 F5:.5 Ab5:1 C6:2", "Ab5:1 F5:.5 Eb5:.5 C5:2", "Db5:1 Bb4:1 F5:2", "Eb5:3 r:1"]
  const B = ["Gbmaj7", "Fm7", "Ebm7", "Dbmaj7", "Gbmaj7", "Fm7", "Ebm7", "Ab"]
  const b = ["Bb5:1.5 Ab5:.5 F5:2", "Ab5:1.5 F5:.5 C5:2", "Gb5:1 Eb5:1 Bb4:2", "C5:1 Db5:1 F5:2",
    "Db5:1 F5:1 Bb5:2", "C6:1 Ab5:1 F5:2", "Eb5:1 Gb5:1 Db5:2", "C5:2 Eb5:1 r:1"]
  piece("night_stars", { bpm: 72, wet: 0.3, size: 0.75, swing: 0.1 }, [
    { ch: A, m: a, lead: ["piano", .9], acc: [["pad", "glow", .9], ["two", "bass", .6]] },
    { ch: B, m: b, lead: ["clarinet", .8], acc: [["arp", "piano", .4], ["pad", "strings", .8], ["two", "bass", .6]], drums: ["shaker", .4] },
    { ch: A, m: a, lead: ["box", .8], acc: [["arpSlow", "piano", .45], ["pad", "glow", .9], ["root", "bass", .6]] },
  ])
}
// --------------------------------------------------------------- floresta
{
  const A = ["Dm", "G", "Dm", "C", "Dm", "G", "Am", "Dm"]
  const a = ["D5:1.5 E5:.5 F5:1 A5:1", "B5:1.5 A5:.5 G5:2", "F5:1 E5:.5 D5:.5 A4:2", "C5:1.5 D5:.5 E5:2",
    "D5:1 F5:1 A5:1.5 C6:.5", "B5:1 G5:1 D5:2", "E5:1 C5:1 A4:1 E5:1", "D5:3 r:1"]
  const B = ["Bb", "F", "C", "Dm", "Bb", "F", "Gm", "A"]
  const b = ["D5:1 F5:1 Bb5:1.5 A5:.5", "A5:1.5 G5:.5 F5:2", "G5:1 E5:1 C5:1 E5:1", "F5:1.5 E5:.5 D5:2",
    "Bb4:1 D5:1 F5:1 D5:1", "C5:1 F5:1 A5:2", "G5:1 Bb5:.5 A5:.5 G5:1 D5:1", "E5:2 C#5:1 r:1"]
  piece("forest_deep", { bpm: 80, wet: 0.32, size: 0.8 }, [
    { ch: A, m: a, lead: ["flute", .9], acc: [["arp", "guitar", .7], ["root", "bass", .7]] },
    { ch: B, m: b, lead: ["horn", .9], acc: [["arpHigh", "box", .3], ["pad", "strings", 1], ["two", "bass", .7]], drums: ["shaker", .5] },
    { ch: A, m: a, lead: ["marimba", 1], also: ["flute", .35, 1], acc: [["pad", "glow", .8], ["arpSlow", "guitar", .7], ["two", "bass", .7]], drums: ["soft", .5] },
  ])
}
// ------------------------------------------------------------------ praia
{
  const A = ["G", "Em", "C", "D", "G", "Em", "Am", "D"]
  const a = ["B4:.75 D5:.75 G5:1 F#5:.5 G5:1", "E5:1.5 G5:.5 B4:2", "C5:.75 E5:.75 G5:1 A5:.5 G5:1", "F#5:1.5 E5:.5 D5:1 r:1",
    "B5:.75 A5:.75 G5:1 D5:.5 G5:1", "G5:1.5 F#5:.5 E5:2", "C5:.75 E5:.75 A5:1 G5:.5 E5:1", "D5:3 r:1"]
  const B = ["C", "D", "Bm", "Em", "C", "D", "G", "G"]
  const b = ["E5:1.5 G5:.5 C6:1 G5:1", "A5:1.5 F#5:.5 D5:2", "D5:.75 F#5:.75 B5:1.5 A5:1", "G5:2 E5:1 r:1",
    "G5:.75 E5:.75 C5:1 E5:.5 G5:1", "F#5:.75 D5:.75 A4:1 D5:.5 F#5:1", "G5:1.5 D5:.5 B4:2", "G4:1 B4:1 D5:1 r:1"]
  piece("beach_day", { bpm: 104 }, [
    { ch: A, m: a, lead: ["marimba", 1.1], acc: [["strum", "guitar", .6], ["groove", "bass", .9]], drums: ["bossa", .6] },
    { ch: B, m: b, lead: ["flute", .9], acc: [["strum", "guitar", .55], ["groove", "bass", .9], ["pad", "strings", .6]], drums: ["bossa", .6] },
    { ch: A, m: a, lead: ["reed", 1], also: ["marimba", .5, 0], acc: [["offbeat", "guitar", .5], ["bounce", "bass", .9]], drums: ["stroll", .7] },
  ])
}
// --------------------------------------------------- montanha, caverna, vulcao
{
  const A = ["Em", "C", "G", "D", "Em", "C", "D", "Em"]
  const a = ["E5:2 B4:1 E5:1", "G5:2 E5:2", "D5:1.5 G5:.5 B5:2", "A5:2 F#5:1 D5:1", "E5:1 G5:1 B5:1.5 G5:.5", "C6:2 G5:2", "A5:1.5 G5:.5 F#5:1 D5:1", "E5:3 r:1"]
  const B = ["G", "D", "Am", "C", "G", "D", "Am", "B"]
  const b = ["G5:1 B5:1 D6:2", "A5:1.5 F#5:.5 D5:2", "C5:1 E5:1 A5:2", "G5:1.5 E5:.5 C5:2", "B4:1 D5:1 G5:1 B5:1", "A5:3 F#5:1", "E5:1 A5:1 C6:1 A5:1", "B5:2 F#5:1 r:1"]
  piece("mountain_wind", { bpm: 88, wet: 0.34, size: 0.85 }, [
    { ch: A, m: a, lead: ["horn", 1], acc: [["pad", "strings", 1.2], ["two", "bass", .8]] },
    { ch: B, m: b, lead: ["flute", .9], acc: [["arp", "guitar", .8], ["two", "bass", .8], ["pad", "strings", .8]], drums: ["soft", .6] },
    { ch: A, m: a, lead: ["violin", 1], also: ["horn", .5, -1], acc: [["roll", "guitar", .4], ["two", "bass", .8]], drums: ["stroll", .5] },
  ])
}
{
  const A = ["Cm", "Ab", "Fm", "G", "Cm", "Ab", "Fm", "G"]
  const a = ["G4:3 r:1", "Eb5:2 C5:2", "r:1 Ab4:1 C5:2", "B4:3 r:1", "C5:2 G5:2", "Eb5:3 r:1", "F5:1 Eb5:1 C5:2", "D5:3 r:1"]
  const B = ["Eb", "Bb", "Cm", "Ab", "Eb", "Bb", "Fm", "G"]
  const b = ["G5:2 Eb5:2", "F5:2 D5:2", "Eb5:1 D5:1 C5:2", "C5:3 r:1", "Bb4:1 Eb5:1 G5:2", "F5:3 D5:1", "Ab5:2 F5:1 C5:1", "D5:2 B4:1 r:1"]
  piece("cave_echo", { bpm: 64, wet: 0.45, size: 0.92 }, [
    { ch: A, m: a, lead: ["drip", 1.3], acc: [["pad", "glow", 1.1], ["root", "bass", .7]] },
    { ch: B, m: b, lead: ["box", .7], acc: [["arpSlow", "marimba", .5], ["pad", "strings", .9], ["root", "bass", .7]] },
    { ch: A, m: a, lead: ["horn", .7], acc: [["arpHigh", "drip", .4], ["pad", "glow", 1], ["root", "bass", .7]] },
  ])
}
{
  const A = ["Em", "F", "Em", "Dm", "Em", "F", "G", "Em"]
  const a = ["E5:.75 F5:.75 E5:.5 B4:2", "C5:.75 F5:.75 A5:.5 F5:2", "G5:1 F5:.5 E5:.5 B4:2", "D5:1 F5:.5 D5:.5 A4:2",
    "E5:.75 F5:.75 G5:.5 B5:2", "A5:1 G5:.5 F5:.5 C5:2", "D5:1 G5:1 B5:1 G5:1", "E5:3 r:1"]
  const B = ["Am", "F", "C", "G", "Am", "F", "Dm", "B"]
  const b = ["A5:1.5 G5:.5 E5:2", "F5:1.5 A5:.5 C6:2", "G5:1 E5:1 C5:1 E5:1", "D5:2 B4:1 r:1", "C6:1.5 B5:.5 A5:2", "A5:1 F5:1 C5:2", "D5:1 F5:1 A5:2", "B5:2 F#5:1 D#5:1"]
  piece("volcano_heart", { bpm: 108, wet: 0.2 }, [
    { ch: A, m: a, lead: ["reed", 1.15], acc: [["drive", "growl", .8], ["pad", "strings", 1]], drums: ["tribal", .7] },
    { ch: B, m: b, lead: ["horn", 1.05], acc: [["drive", "growl", .8], ["arpHigh", "marimba", .35], ["pad", "strings", 1]], drums: ["tribal", .7] },
    { ch: A, m: a, lead: ["violin", 1.1], also: ["horn", .6, -1], acc: [["groove", "growl", .9], ["stab", "guitar", .5]], drums: ["tribal", .8] },
  ])
}
// Cemiterio: caixinha de musica lenta em la' menor, com o si bemol que nunca resolve.
{
  const A = ["Am", "Bb", "Am", "E", "Am", "Dm", "Bb", "E"]
  const a = ["A5:1.5 E5:.5 C5:2", "D5:3 r:1", "E5:1 C5:1 A4:2", "G#4:3 r:1", "A5:1.5 E5:.5 C6:2", "A5:1 F5:1 D5:2", "Bb5:2 F5:1 D5:1", "E5:3 r:1"]
  const B = ["F", "C", "Dm", "Am", "F", "Dm", "Bb", "E"]
  const b = ["C5:3 A4:1", "G4:2 E5:2", "F5:1.5 E5:.5 D5:2", "C5:3 r:1", "A4:1 C5:1 F5:2", "D5:3 r:1", "D5:1 F5:1 Bb5:2", "G#5:2 E5:1 r:1"]
  piece("graveyard", { bpm: 58, wet: 0.45, size: 0.92 }, [
    { ch: A, m: a, lead: ["box", 1.1], acc: [["pad", "strings", .8], ["root", "bass", .7]] },
    { ch: B, m: b, lead: ["violin", .8], acc: [["pad", "glow", 1], ["arpSlow", "drip", .45], ["root", "bass", .7]] },
    { ch: A, m: a, lead: ["reed", .7], also: ["box", .5, 1], acc: [["pad", "strings", .9], ["root", "bass", .7]] },
  ])
}
// ----------------------------------------------------------- dentro de casa
{
  const A = ["Cmaj7", "Am7", "Dm7", "G7", "Cmaj7", "Em7", "Fmaj7", "G7"]
  const a = ["E5:1 G5:1 B4:2", "C5:1.5 B4:.5 A4:2", "F5:1 D5:1 A4:2", "B4:1 D5:1 G4:1 r:1", "G4:1 C5:1 E5:2", "D5:1.5 B4:.5 G4:2", "A4:1 C5:1 F5:1 E5:1", "D5:3 r:1"]
  const B = ["Fmaj7", "Em7", "Dm7", "Cmaj7", "Fmaj7", "Em7", "Dm7", "G7"]
  const b = ["A5:1.5 G5:.5 E5:2", "G5:1.5 E5:.5 D5:2", "F5:1 E5:.5 D5:.5 C5:2", "E5:3 r:1", "C5:1 F5:1 A5:2", "G5:1 B4:1 E5:2", "D5:1 A4:1 F5:2", "D5:1.5 B4:.5 G4:1 r:1"]
  piece("home", { bpm: 76, swing: 0.15 }, [
    { ch: A, m: a, lead: ["piano", 1], acc: [["pad", "glow", .7], ["two", "bass", .6]] },
    { ch: B, m: b, lead: ["box", .85], acc: [["comp", "piano", .4], ["two", "bass", .6]], drums: ["shaker", .4] },
    { ch: A, m: a, lead: ["clarinet", .85], acc: [["arp", "piano", .45], ["two", "bass", .6]], drums: ["shaker", .4] },
  ])
}
{
  const A = ["D", "C", "G", "D", "D", "C", "G", "A"]
  const a = ["A5:.5 F#5:.5 D5:.5 F#5:.5 A5:1 D6:1", "C6:.5 G5:.5 E5:.5 G5:.5 C6:1 G5:1", "B5:.5 G5:.5 D5:.5 G5:.5 B5:1 G5:1", "A5:1 F#5:1 D5:2",
    "D5:.5 F#5:.5 A5:1 F#5:.5 A5:.5 D6:1", "E5:.5 G5:.5 C6:1 G5:.5 E5:.5 C5:1", "B4:.5 D5:.5 G5:1 A5:.5 B5:.5 G5:1", "A5:2 E5:1 r:1"]
  const B = ["Bm", "G", "D", "A", "Bm", "G", "A", "D"]
  const b = ["B5:1 F#5:1 D5:.5 F#5:.5 B5:1", "G5:1 D5:1 B4:.5 D5:.5 G5:1", "F#5:.5 A5:.5 D6:1 A5:1 F#5:1", "E5:1 A5:1 C#5:2",
    "D6:1 B5:.5 F#5:.5 D5:1 F#5:1", "G5:.5 A5:.5 B5:1 G5:1 D5:1", "E5:.5 A5:.5 C#6:1 B5:.5 A5:.5 E5:1", "D5:3 r:1"]
  piece("tavern", { bpm: 126, wet: 0.12, size: 0.35 }, [
    { ch: A, m: a, lead: ["violin", 1.1], acc: [["strum", "guitar", .7], ["walk", "bass", .9]], drums: ["jig", .7] },
    { ch: B, m: b, lead: ["reed", 1.1], acc: [["offbeat", "guitar", .6], ["walk", "bass", .9]], drums: ["jig", .7] },
    { ch: A, m: a, lead: ["flute", 1], also: ["violin", .5, -1], acc: [["strum", "guitar", .7], ["bounce", "bass", .9]], drums: ["jig", .8] },
  ])
}
// ---------------------------------------------------------------- batalhas
{
  const A = ["Em", "C", "D", "B", "Em", "C", "Am", "B"]
  const a = ["E5:.5 B4:.5 E5:.5 G5:.5 B5:1 G5:1", "C6:1 G5:.5 E5:.5 G5:2", "A5:.5 F#5:.5 D5:.5 F#5:.5 A5:1 D6:1", "B5:2 F#5:1 D#5:1",
    "E5:.5 G5:.5 B5:1 E6:1 B5:1", "C6:.5 B5:.5 G5:1 E5:1 G5:1", "A5:1 E5:.5 A5:.5 C6:1 A5:1", "B5:1.5 A5:.5 F#5:1 D#5:1"]
  const B = ["G", "D", "Em", "C", "G", "D", "C", "B"]
  const b = ["D5:1 G5:1 B5:1.5 A5:.5", "A5:1 F#5:1 D5:2", "G5:1 E5:.5 G5:.5 B5:2", "G5:1 E5:1 C5:2", "B5:1 D6:1 B5:.5 A5:.5 G5:1", "F#5:1 A5:1 D6:2", "E6:1 C6:1 G5:1 E5:1", "D#5:1 F#5:1 B5:2"]
  piece("battle_wild", { bpm: 152, wet: 0.1, size: 0.35, vol: 0.62 }, [
    { ch: A, m: a, lead: ["reed", 1.2], acc: [["drive", "growl", .9], ["stab", "guitar", .5]], drums: ["fight", .55] },
    { ch: B, m: b, lead: ["violin", 1.2], acc: [["drive", "growl", .9], ["pad", "strings", 1.2], ["arpHigh", "piano", .3]], drums: ["fight", .55] },
    { ch: A, m: a, lead: ["horn", 1.2], also: ["reed", .7, 0], acc: [["drive", "growl", .9], ["roll", "guitar", .4]], drums: ["charge", .5] },
  ])
}
{
  const A = ["Am", "Am", "F", "G", "Am", "Am", "F", "E"]
  const a = ["A4:.75 C5:.75 E5:.5 A5:1 E5:1", "G5:.5 E5:.5 C5:1 E5:2", "F5:.75 A5:.75 C6:.5 A5:2", "B5:1 G5:1 D5:1 G5:1",
    "A5:.75 E5:.75 C5:.5 E5:1 A5:1", "C6:.5 B5:.5 A5:1 E5:2", "F5:1 A5:.5 G5:.5 F5:1 C5:1", "E5:1 G#5:1 B5:2"]
  const B = ["Dm", "Am", "Dm", "E", "F", "G", "Am", "E"]
  const b = ["D5:1 F5:1 A5:1.5 F5:.5", "E5:1.5 C5:.5 A4:2", "F5:.5 A5:.5 D6:1 A5:1 F5:1", "G#5:2 E5:1 B4:1", "A5:1 C6:1 F5:2", "B5:1 G5:.5 B5:.5 D6:2", "C6:1 A5:1 E5:1 A5:1", "B5:1.5 G#5:.5 E5:1 r:1"]
  piece("battle_dance", { bpm: 138, wet: 0.12, size: 0.35, vol: 0.62 }, [
    { ch: A, m: a, lead: ["marimba", 1.4], also: ["reed", .7, 0], acc: [["groove", "growl", 1], ["offbeat", "guitar", .6]], drums: ["fight", .5] },
    { ch: B, m: b, lead: ["violin", 1.2], acc: [["groove", "growl", 1], ["arp", "piano", .4], ["pad", "strings", 1]], drums: ["bossa", .9] },
    { ch: A, m: a, lead: ["reed", 1.2], also: ["flute", .5, 1], acc: [["drive", "growl", .9], ["strum", "guitar", .6]], drums: ["charge", .45] },
  ])
}
// ------------------------------------------- "Trezentos e Treze", da Sandy
{
  const A = ["Em", "C", "G", "D", "Em", "C", "Am", "B7"]
  const a = ["r:1 E4:.5 G4:.5 B4:1.5 A4:.5", "G4:2 r:1 E4:1", "D4:.5 G4:.5 B4:1 D5:1 B4:1", "A4:3 r:1",
    "r:1 E4:.5 G4:.5 B4:1 E5:1", "D5:1.5 C5:.5 G4:2", "A4:1 C5:1 E5:1 D5:1", "B4:2 D#5:1 r:1"]
  const B = ["C", "D", "Em", "G", "C", "D", "B7", "Em"]
  const b = ["E5:1.5 D5:.5 C5:1 E5:1", "F#5:1.5 E5:.5 D5:2", "G5:1 F#5:.5 E5:.5 B4:2", "D5:1 B4:1 G4:2",
    "E5:1 G5:1 E5:1 C5:1", "D5:1 F#5:1 A5:1.5 G5:.5", "F#5:1 D#5:1 B4:2", "E5:3 r:1"]
  piece("sandy_song", { bpm: 92, wet: 0.28, size: 0.7 }, [
    { ch: A, m: a, lead: ["clarinet", 1.1], acc: [["arp", "guitar", 1]] },
    { ch: B, m: b, lead: ["violin", 1], also: ["clarinet", .5, -1], acc: [["strum", "guitar", .9], ["groove", "bass", .8]], drums: ["stroll", .8] },
    { ch: A, m: a, lead: ["violin", .8], acc: [["arp", "guitar", .9], ["groove", "bass", .8], ["pad", "strings", 1]], drums: ["soft", .8] },
  ])
}
