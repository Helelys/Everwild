// Passos no capim alto: farfalhar curto de folhas (ruido filtrado com dois
// "estalos" de folha). Tres variacoes para nao repetir sempre o mesmo som.
sfx("grass_rustle_1", { vol: 0.55 },
  noise({ color: "pink", dur: 0.12, env: [0.006, 0.05, 0.35, 0.08], filter: { type: "bp", from: 4200, to: 1900 }, seed: 3 }),
  at(0.035, noise({ color: "white", dur: 0.06, env: [0.002, 0.03, 0.2, 0.05], filter: { type: "hp", cutoff: 3500 }, vol: 0.5, seed: 11 })))
sfx("grass_rustle_2", { base: "grass_rustle_1", pitch: -2, vol: 0.85 },
  noise({ color: "pink", dur: 0.14, env: [0.008, 0.06, 0.3, 0.09], filter: { type: "bp", from: 3800, to: 1700 }, seed: 7 }))
sfx("grass_rustle_3", { vol: 0.62 },
  noise({ color: "pink", dur: 0.1, env: [0.004, 0.04, 0.4, 0.1], filter: { type: "bp", from: 4600, to: 2200 }, seed: 21 }),
  at(0.05, noise({ color: "white", dur: 0.05, env: [0.002, 0.02, 0.2, 0.04], filter: { type: "hp", cutoff: 4200 }, vol: 0.45, seed: 5 })))
