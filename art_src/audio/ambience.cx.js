// Sons de ambiente em loop (2026-12-24): tocam baixinho por baixo da musica e
// enchem a pausa entre uma faixa e outra. Um gerador proprio (semente fixa)
// espalha os cantos, para nunca parecerem um metronomo.
const LOOP = 24
const rng = (seed) => () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647 }
const spread = (seed, count, make) => { const r = rng(seed); return Array.from({ length: count }, (_, i) => at(((i + 0.15 + r() * 0.7) * LOOP) / count, make(r, i))) }
const bed = (color, type, cutoff, vol, rate, depth) => noise({ color, dur: LOOP + 1, env: [0.4, 0.1, 1, 0.6], filter: { type, cutoff }, vol, tremolo: { rate, depth } })
const N = 1 / LOOP

// Dia: folhas ao vento e tres passarinhos diferentes.
sfx("birds", { dur: LOOP, loop: true, vol: 0.5, fx: [reverb({ mix: 0.3, size: 0.7 })] },
  bed("pink", "bp", 900, 0.05, N * 3, 0.6),
  spread(11, 7, (r) => { const f = 2700 + r() * 500, p = r() * 1.4 - 0.7; return Array.from({ length: 2 + Math.floor(r() * 3) }, (_, k) => at(k * 0.13, tone({ wave: "sine", freq: f, to: f * 1.22, dur: 0.07, env: [0.01, 0.03, 0.5, 0.04], vol: 0.12, pan: p }))) }),
  spread(29, 5, (r) => { const f = 3600 + r() * 500, p = r() * 1.4 - 0.7; return [tone({ wave: "sine", freq: f, to: f * 0.72, dur: 0.24, env: [0.02, 0.1, 0.6, 0.08], vol: 0.08, pan: p, vibrato: { rate: 26, depth: 0.7 } })] }),
  spread(53, 3, (r) => { const f = 1650 + r() * 200, p = r() - 0.5; return [tone({ wave: "sine", freq: f, dur: 0.16, env: [0.03, 0.05, 0.7, 0.08], vol: 0.09, pan: p }), at(0.24, tone({ wave: "sine", freq: f * 0.84, dur: 0.26, env: [0.03, 0.08, 0.7, 0.12], vol: 0.09, pan: p }))] }))

// Noite: grilos em dois tons, um sapo longe e a coruja.
sfx("crickets", { dur: LOOP, loop: true, vol: 0.5, fx: [reverb({ mix: 0.25, size: 0.7 })] },
  bed("brown", "lp", 400, 0.06, N * 2, 0.5),
  spread(7, 26, (r) => Array.from({ length: 3 }, (_, k) => at(k * 0.055, tone({ wave: "sine", freq: 4150, dur: 0.028, env: [0.006, 0.01, 0.7, 0.014], vol: 0.055, pan: -0.5 })))),
  spread(83, 15, (r) => Array.from({ length: 5 }, (_, k) => at(k * 0.045, tone({ wave: "sine", freq: 3550, dur: 0.022, env: [0.005, 0.01, 0.7, 0.012], vol: 0.035, pan: 0.6 })))),
  spread(17, 3, (r) => [tone({ wave: "triangle", freq: 210, to: 185, dur: 0.16, env: [0.02, 0.05, 0.6, 0.06], vol: 0.06, pan: 0.4, tremolo: { rate: 32, depth: 0.8 } })]),
  at(9, tone({ wave: "sine", freq: 392, to: 370, dur: 0.35, env: [0.08, 0.1, 0.7, 0.2], vol: 0.07 })),
  at(9.7, tone({ wave: "sine", freq: 370, to: 349, dur: 0.7, env: [0.08, 0.2, 0.7, 0.3], vol: 0.07 })))

// Praia: quatro ondas que chegam e voltam, e gaivotas.
sfx("waves", { dur: LOOP, loop: true, vol: 0.55 },
  bed("brown", "lp", 500, 0.16, N * 4, 0.4),
  [0, 6.4, 11.8, 18].map((t, i) => at(t, noise({ color: "pink", dur: 2.6, env: [2.1, 0.8, 0.5, 2.6], filter: { type: "lp", from: 600, to: 2600 + i * 250 }, vol: 0.26, seed: 5 + i }), at(2.4, noise({ color: "white", dur: 1.2, env: [0.5, 0.6, 0.3, 1.6], filter: { type: "hp", cutoff: 3200 }, vol: 0.04, seed: 15 + i })))),
  [4.6, 15.2].map((t, i) => at(t, [0, 0.42, 0.8].map((d) => at(d, tone({ wave: "triangle", freq: 1250 - i * 120, to: 860, dur: 0.24, env: [0.03, 0.08, 0.6, 0.1], vol: 0.035, pan: i ? 0.6 : -0.6 }))))))

// Caverna e gruta: ar parado e gotas com eco.
sfx("cave_drips", { dur: LOOP, loop: true, vol: 0.6, fx: [reverb({ mix: 0.5, size: 0.92 })] },
  bed("brown", "lp", 260, 0.2, N * 2, 0.4),
  spread(41, 9, (r) => { const f = 900 + r() * 900; return [tone({ wave: "sine", freq: f, to: f * 1.5, slide: 0.05, dur: 0.05, env: [0.002, 0.05, 0.1, 0.05], vol: 0.12 + r() * 0.08, pan: r() * 1.6 - 0.8 })] }))

// Vulcao: ronco grave, lava borbulhando e estalos.
sfx("lava", { dur: LOOP, loop: true, vol: 0.6, fx: [reverb({ mix: 0.2, size: 0.6 })] },
  bed("brown", "lp", 180, 0.42, N * 3, 0.4),
  bed("pink", "bp", 420, 0.05, N * 5, 0.5),
  spread(61, 22, (r) => { const f = 90 + r() * 110; return [tone({ wave: "sine", freq: f, to: f * 2.1, dur: 0.09, env: [0.01, 0.05, 0.4, 0.05], vol: 0.16, pan: r() * 1.4 - 0.7 })] }),
  spread(97, 18, (r) => [noise({ dur: 0.012, env: [0.001, 0.012, 0.1, 0.01], filter: { type: "bp", cutoff: 1500 + r() * 1800 }, vol: 0.14, pan: r() * 1.4 - 0.7, seed: 3 + Math.floor(r() * 900) })]))

// Montanha e cidade: rajadas de vento.
sfx("wind", { dur: LOOP, loop: true, vol: 0.55 },
  bed("pink", "lp", 420, 0.16, N * 2, 0.5),
  [1, 9, 16.5].map((t, i) => at(t, noise({ color: "pink", dur: 3.6, env: [2.6, 1, 0.6, 3], filter: { type: "bp", from: 420, to: 900 + i * 160, q: 1.6 }, vol: 0.24, seed: 31 + i, pan: i - 1 > 0 ? 0.4 : -0.3 }))))

// Casas: lareira baixinha.
sfx("hearth", { dur: LOOP, loop: true, vol: 0.5 },
  bed("brown", "lp", 320, 0.14, N * 5, 0.4),
  spread(71, 60, (r) => [noise({ dur: 0.008, env: [0.001, 0.01, 0.1, 0.008], filter: { type: "bp", cutoff: 1100 + r() * 2200 }, vol: 0.04 + r() * r() * 0.22, seed: 7 + Math.floor(r() * 900) })]))
