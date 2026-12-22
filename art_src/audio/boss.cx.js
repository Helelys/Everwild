// Tema do chefe Thalassor (2026-12-22): epico, em Re menor, 150 bpm.
// Saida: out/music/boss.wav -> copiada para assets/audio/music/boss.wav.
// Estrutura (16 compassos, em loop): 4 de introducao (tambores + metais
// graves), 8 da melodia principal e 4 de ponte que sobe ate' voltar ao inicio.

inst("brass", { wave: "fm", fm: { ratio: 1, index: 3 }, env: [0.02, 0.15, 0.7, 0.12], vol: 0.22 })
inst("lead", { wave: "saw", env: [0.01, 0.1, 0.65, 0.1], vol: 0.13, vibrato: { rate: 5.5, depth: 0.15 },
  filter: { type: "lp", cutoff: 3200 } })
inst("bass", { wave: "saw", env: [0.004, 0.08, 0.8, 0.05], vol: 0.24, filter: { type: "lp", cutoff: 900 } })
inst("choir", { wave: "triangle", env: [0.25, 0.3, 0.8, 0.5], vol: 0.09, vibrato: { rate: 4, depth: 0.1 } })
inst("bell", { wave: "fm", fm: { ratio: 3.5, index: 4, decay: 0.4 }, env: [0.001, 0.3, 0.2, 0.4], vol: 0.07 })

const prog = ["Dm", "Bb", "C", "Am", "Dm", "Bb", "Gm", "A"]
const pad = prog.map((c) => chord(c, 3) + " - - - - - - - - - - - - - - -")

// Baixo em colcheias galopantes.
const gallop = (n) => `${n} . ${n} ${n} ${n} . ${n} ${n} ${n} . ${n} ${n} ${n} . ${n} ${n}`
const roots = ["D2", "Bb1", "C2", "A1", "D2", "Bb1", "G1", "A1"]

const intro_brass = [
  "D3 - - - - - - - F3 - - - E3 - - -",
  "D3 - - - - - - - A2 - - - - - - -",
  "D3 - - - - - - - F3 - - - G3 - - -",
  "A3 - - - - - - - A3 . A3 . A3 - - -",
]
const melody = [
  "D5 - - - A4 - - - D5 - E5 - F5 - - -",
  "F5 - E5 - D5 - - - Bb4 - - - - - - -",
  "C5 - - - G4 - - - C5 - D5 - E5 - - -",
  "E5 - D5 - C5 - - - A4 - - - - - - -",
  "D5 - - - A4 - - - D5 - E5 - F5 - G5 -",
  "A5 - - - G5 - F5 - D5 - - - - - - -",
  "Bb4 - D5 - G5 - - - F5 - E5 - D5 - - -",
  "C#5 - - - E5 - - - A5 - - - - - - -",
]
const bridge = [
  "F5 - - - E5 - - - D5 - - - C5 - - -",
  "Bb4 - - - C5 - - - D5 - - - E5 - - -",
  "F5 - - - G5 - - - A5 - - - Bb5 - - -",
  "A5 - - - - - - - A5 . G5 . F5 . E5 .",
]
const bridgeRoots = ["F2", "Bb1", "D2", "A1"]
const bridgePad = ["F", "Bb", "Dm", "A"].map((c) => chord(c, 3) + " - - - - - - - - - - - - - - -")

const rest = ". . . . . . . . . . . . . . . ."
const join = (a) => a.join(" | ")

song("boss", { bpm: 150, vol: 0.6, fx: [reverb({ mix: 0.18 }), limiter({ ceiling: 0.92 })] },
  track("brass", join([...intro_brass, ...prog.map((c, i) => roots[i].replace(/\d/, "3") + " - - - - - - - . . . . . . . ."), ...bridgeRoots.map((r) => r.replace(/\d/, "3") + " - - - - - - - - - - - - - - -")])),
  track("lead", join([rest, rest, rest, rest, ...melody, ...bridge])),
  track("bass", join([...["D2", "D2", "D2", "A1"].map(gallop), ...roots.map(gallop), ...bridgeRoots.map(gallop)])),
  track("choir", join([rest, rest, chord("Dm", 4) + " - - - - - - - - - - - - - - -", chord("A", 4) + " - - - - - - - - - - - - - - -", ...pad.map((p) => p.replace(/3/g, "4")), ...bridgePad.map((p) => p.replace(/3/g, "4"))])),
  track("bell", join([rest, rest, rest, rest, ...prog.map(() => "A5 . . . . . . . D6 . . . . . . ."), rest, rest, rest, "A5 . A5 . A5 . A5 . A5 . A5 . A5 . A5 ."])),
  track("kick", join(Array(16).fill("x . . . x . . x x . . . x . . ."))),
  track("snare", join([...Array(3).fill(rest), ". . . . . . . . x . x . x x x x", ...Array(12).fill(". . . . x . . . . . . . x . . .")])),
  track("tom", join([..."x . . . . . . . x . . . . . . .".split("|"), "x . . . x . . . x . . . x . x .", "x . . . . . . . x . . . . . . .", "x . . x . . x . x . x . x x x x", ...Array(12).fill(". . . . . . . . . . . . . . . .")])),
  track("hat", join([...Array(4).fill(rest), ...Array(12).fill("x . x . x . x . x . x . x . x .")])),
)
