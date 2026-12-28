// Anselmo, o pescador: folha completa em PIXEL FINO (2 pixels por pixel do mundo).
// Saida: art/characters/anselmo/anselmo_sheet.png e anselmo_rod_0/1.png
// Quadro 52x68, pes na linha 65. Linhas: baixo, esquerda, direita, cima
// (2 parado + 6 andando); a 5a linha tem sentado x4 e pescando x2.
pal({ k: "#1a1220",
  1: "#6b3436", 2: "#a35a45", 3: "#d08e62", 4: "#edbf8d",      // pele
  5: "#666c86", 6: "#a0a8b8", 7: "#d5dad8", 8: "#faf6e8",      // barba
  a: "#3a1428", b: "#6e2236", c: "#a43a42", d: "#d0604f",      // gorro
  e: "#1d2540", f: "#2e4266", g: "#46698f", h: "#7099b3",      // malha
  m: "#38262e", n: "#5f443f", o: "#8c6b52", p: "#b99a72",      // lona
  t: "#15151f", u: "#2a2d3b", v: "#474e5f", w: "#7b8492",      // bota
  x: "#3b2222", y: "#75482f", z: "#b07c46",                    // vara
  G: "#b98330", Y: "#f3d67c",                                  // latao
  A: "#2f4a66", B: "#6890a2", C: "#b4d0cb", D: "#f2f4e2" })
ramps("k1234", "k5678", "kabcd", "kefgh", "kmnop", "ktuvw", "kxyz", "kGY", "kABCD")



const W = 52, H = 68
const FRENTE = `
..................................................
...........k......................................
..........kyk.....................................
..........kyk.....................................
..........kyk.....................................
..........kyk.....................................
..........kyk.....................................
..........kyk.....................................
.........kyk......................................
.........kyk............kkkk......................
.........kyk..........kkdccckk....................
.........kyk.........kddccccbbk...................
.........kzk........kddcccccbbbk..................
.........kyk........kdcccccccbbak.................
.........kyk.......kdccccccccbbak.................
.........kyk.......kcbcbcbcbabaak.................
.........kyk.......kaaaaaaaaaaaak.................
.........kyk.......k567333333321k.................
.........kyk.......k583882388371k.................
........kyk........k5723kk34kk21k.................
........kyk.........k61333443321k.................
........kyk........k677233443276k.................
........kyk........k677787778776k.................
........kyk........k567781117765k.................
........kyyk.......k567788887765k.................
........kyyk.......kk5678878765k..................
........kyyk.....kkhgg56778765fkk.................
........kyyk....khhooge567765fnnfk................
........kzyk...khhghooeee65eefnnffkk..............
........kzyk...khgggoogeeeeefffnnfffk.............
.......kk21k..khhgggoogggggffffnnfggfk............
......k4443k..khhggfYogggggffffnGfggfk............
......k3332k.khhggfpppppooooooonnnfggfk...........
......k3332kk32gggfppppoooooooonnnfgggk...........
......k32223k22ggffpppoonnnnnoonnnffggk...........
.......kk333332ggffpppoopppppoonnnffggk...........
........k223332gfffpppooooooooonnnfffgk...........
........k122332gfffpppooooooooonnnffffk...........
.......kY3kk321fffepppooooooooonnnkeefk...........
.......kG3k.k21ffeppppooooooooonnnk1222k..........
.......kz2k..kkkkeppppooooooooonnnk332k...........
........kyk.....kpppppooooooooonnnk3322k..........
........kyk.....knnnnnnnnnnnnnnmmmkk322k..........
........kyk.....kppppoooonnoooonnnkk332k..........
........kyk.....kpppppooonnoooonnnkk3322k.........
.......kyyk.....kpppppoonnmoooonnnkk4312k.........
.......kyyk.....kppppooonnmooonnnnkk4331k.........
......kzyyk.....kppppoonnnmoooonnnk.k322k.........
......kzyyk.....kpppppoonnmooooonnk..kzk..........
......kzyyk.....kppppnnnnnmooonnnnk..kzk..........
......kzyyk.....kpppppoonnkooooonnk.kABBkABBk.....
......kzyyk.....kppppooonnkoooonnnkkABCBkBCBAk....
......kzyyk.....kpponnnoonkooonnnnkkABDCkBDCAk....
......kzyyk.....kppppoonnnkoooonnnkkABDCkBDCAk....
......kzyyk....kvwwwwvvvukvwwvvuuukkABDCkBDCAk....
......kzyyk....kuvvvvvuuukuvvvuuuukkABCBkBCBAk....
......kzyyk....kuvwvuuuutkuvwvuuutkkABCCkBCCAk....
......kzyyk....kuvwvuuuutkuvwvuuutkkkABBkBBAkk....
......kzyyk....kuvwvuuuutkuvwvuuutk.kkABkBAkk.....
......kzyk.....kuvwvuuuutkuvwvuuutk..kBAkABk......
......kzyk.....kuvwvuuttukuvwvuutuk.kABAkABAk.....
......kzyk.....kuvvvuuuuukkuvvvuuuukkAkAkAkAk.....
......kzyk.....kuvvvvvwwvuukuvvvvwwvuk.k.k.k......
......kzyk.....kuvvvvvvuuuukuvvvvvuuuk............
......kyyk.....ktttttttttttktttttttttk............
......kyyk......kkkkkkkkkkkkkkkkkkkkk.............
.......kk.........................................`.trim().split("\n")

// ---- quadros como matriz de letras
const novo = (w = W, h = H) => Array.from({ length: h }, () => Array(w).fill("."))
const linhas = (t) => (typeof t === "string" ? t.replace(/^\n/, "").split("\n") : t)
const cola = (d, fonte, x, y, troca) => linhas(fonte).forEach((l, j) => [...l].forEach((c, i) => {
  if (c === "." || !d[y + j] || x + i < 0 || x + i >= d[0].length) return
  d[y + j][x + i] = c === "_" ? "." : troca?.[c] ?? c }))
const corta = (f, x, y, w, h) => linhas(f).slice(y, y + h).map((l) => [...l].slice(x, x + w).join(""))
const espelha = (f) => linhas(f).map((l) => [...l].reverse().join(""))
const texto = (d) => d.map((l) => l.join("")).join("\n")
const reta = (d, x0, y0, x1, y1, c, w = 1) => { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1)
  for (let i = 0; i <= n; i++) { const x = Math.round(x0 + (x1 - x0) * i / n), y = Math.round(y0 + (y1 - y0) * i / n)
    for (let a = 0; a < w; a++) for (let b = 0; b < w; b++) if (d[y + b]?.[x + a] !== undefined) d[y + b][x + a] = c } }
const bloco = (d, x, y, w, h, c) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) if (d[y + j]?.[x + i] !== undefined) d[y + j][x + i] = c }

// ---- pecas da frente
const VARA = FRENTE.map((l) => l.slice(0, 13)).map((l, y) => y >= 30 && y <= 39 ? (y < 38 ? "........kyyk." : "........kyk..") : l)
VARA[38] = ".......kYGk.."; VARA[39] = ".......kGGk.."
const MAO_VARA = corta(FRENTE, 6, 30, 11, 10).map((l, j) => j >= 8 ? "....." + l.slice(5) : l)
const TRONCO = corta(FRENTE, 14, 9, 25, 33).map((l, j) => j + 9 >= 38 ? "..." + l.slice(3) : l)
const BRACO = corta(FRENTE, 34, 37, 8, 13)
const MAO = BRACO.slice(0, 11).concat("..kkk...")
const PEIXES = corta(FRENTE, 33, 50, 14, 13).map((l) => "..." + l.slice(3))
const perna = (x, w) => ({ calca: corta(FRENTE, x, 42, w, 12), bota: corta(FRENTE, x, 54, w, 12) })
const ESQ = perna(15, 11), DIR = perna(25, 11)

function pernas(d, e, r, tras) {
  for (const [p, x, k] of [[ESQ, 15, e], [DIR, 25, r]]) {
    cola(d, p.calca.slice(1, 3), x, 40); cola(d, p.calca.slice(0, 12 - k), x, 42)
    cola(d, tras ? p.bota.map((l) => l.replace(/w/g, "v")) : p.bota, x, 54 - k)
  }
}
function frente({ corpo = 0, vara = 0, e = 0, r = 0, peixe = 0 } = {}) {
  const d = novo()
  cola(d, VARA, 0, vara)
  pernas(d, e, r)
  cola(d, BRACO, 34, 37 + corpo); cola(d, PEIXES, 33 + peixe, 50 + corpo)
  cola(d, TRONCO, 14, 9 + corpo)
  cola(d, MAO_VARA, 6, 30 + vara)
  return d
}

// ---- de costas
const NUCA = `
......kkkk....
....kkdccckk..
..kkdccccbbk..
..kddcccccbbbk
.kdcccccccbbak
kdccccccccbbak
kcbcbcbcbabaak
kaaaaaaaaaaaak
k677777777665k
k677777776665k
k567776777655k
k567767776655k
k556677666555k
.k5566666555k.
..kk333322kk..
...k322221k...`
const COSTAS = `
.......kkkeeeeeeekkk.....
.....kkhoogggggffoofkk...
....khhhooogggffnnofffk..
...khhgggooogggnnofffffk.
..khhggggfooognnoffffffek
..khgggggggooonoffffffeek
..khggggggggYnnnfffffffek
..khhggggggfonnoffffffeek
..khhgggggfoogfnnfffffeek
..kkhgggpppppooooonnneek.
...kkfgpppooooooooonnnk..
...kkkpppooooooooooonnnk.
....kkpppooooooooooooonnk
.....kppponnnooonnnooonn.
.....kpppoooooooooooonnk.
.....knnnnnnnnnnnnnnnmmk.`
function costas({ corpo = 0, vara = 0, e = 0, r = 0, peixe = 0 } = {}) {
  const d = novo()
  const sombra = { "4": "3", "3": "2", h: "f", g: "f" }
  cola(d, espelha(VARA), 38, vara)
  pernas(d, e, r, true)
  cola(d, espelha(PEIXES), 5 - peixe, 50 + corpo)
  cola(d, espelha(BRACO), 10, 37 + corpo, { "2": "3" })
  cola(d, COSTAS, 13, 26 + corpo)
  bloco(d, 23, 24 + corpo, 6, 3, "2")
  cola(d, NUCA, 19, 9 + corpo)
  cola(d, espelha(MAO_VARA), 34, 30 + vara, sombra)
  return d
}

// ---- de lado (olhando para a direita)
const PERFIL = `
.....kkkkkk.....
...kkddccckk....
..kddcccccbbk...
.kddccccccbbbk..
.kdcccccccccbk..
kdccccccccccbbk.
kcbcbcbcbcbcbbk.
kaaaaaaaaaaaaak.
k6777333333332k.
k677322333888k..
k6773243334k3kk.
k66773333333343k
k5667783333332k.
.k566788877888k.
.k556788888811k.
..k56778888887k.
..k55677888877k.
...k5567888876k.
....kk5677877k..
......k55677k...
.......kkkkk....`
const LADO = `
....kkggggkk....
..kkhhggggffkk..
.khhhgoogggffek.
.khhggoogggfffk.
khhgggoogggfffk.
khhgggYoooooonk.
khhggppoooooonk.
khggfppooooooonk
kggffppooooooonk
.kgffpppoooooonk
.kgffppooooooonk
.kkffppooooooonk
..kkeppooooooonk
..kkpppoooooonk.
..kknnnnnnnnnmk.
...kpppoooonnk..`
const BRACO_LADO = `
.kkkk.............
khhggk............
khhgggk...........
khhgggfk......kkk.
khhggffkk....k433k
khhggff43kkkk3332k
.khgff44333333332k
.kfffe3333322233k.
..kkk22222222kkk..
.....kkkkkkkk.....`
function pernaLado(d, hip, pe, sobe, longe) {
  const t = longe ? ["o", "n", "n", "n", "n", "m", "m"] : ["p", "p", "o", "o", "o", "o", "n"]
  const fim = 54 - sobe
  for (let y = 39; y < fim; y++) {
    const x = Math.round(hip + (pe - hip) * (y - 41) / (fim - 41))
    d[y][x - 1] = "k"; t.forEach((c, i) => (d[y][x + i] = c)); d[y][x + 7] = "k"
  }
  const bota = longe ? { w: "v", v: "u", u: "t" } : {}
  cola(d, `
kvwwwwvvk....
kuvvvvuuk....
kuvwvuutk....
kuvwvuutk....
kuvwvuutk....
kuvwvuutk....
kuvwvuuukk...
kuvvvuuuvvkk.
kuvvvvuwwvvuk
kuvvvvvvvuuuk
ktttttttttttk
.kkkkkkkkkkk.`, pe - 1, fim, bota)
}
function lado({ corpo = 0, vara = 0, perto = [0, 0], longe = [2, 0], peixe = 0 } = {}) {
  const d = novo(), x = 17
  cola(d, PEIXES, x - 9 + peixe, 47 + corpo)
  reta(d, x + 1, 43 + corpo, x - 1 + peixe, 47 + corpo, "2", 2)
  pernaLado(d, x + 5, x + 5 + longe[0], longe[1], true)
  pernaLado(d, x + 4, x + 4 + perto[0], perto[1], false)
  cola(d, LADO, x, 26 + corpo)
  cola(d, PERFIL, x, 9 + corpo)
  cola(d, VARA, x + 9, vara)
  cola(d, BRACO_LADO, x + 3, 28 + corpo)
  return d
}

// ---- sentado: o corpo desce e a perna encurta
const DESCE = 9
function sentadoFrente(tras) {
  const d = novo()
  cola(d, tras ? espelha(VARA) : VARA, tras ? 38 : 0, 0)
  for (const [p, x] of [[ESQ, 15], [DIR, 25]]) cola(d, p.bota, x, 54)
  if (tras) {
    cola(d, espelha(MAO), 10, 34 + DESCE, { "2": "3" })
    cola(d, COSTAS, 13, 26 + DESCE); bloco(d, 23, 24 + DESCE, 6, 3, "2"); cola(d, NUCA, 19, 9 + DESCE)
    cola(d, FRENTE.slice(43, 47).map((l) => l.slice(16, 36)), 16, 42 + DESCE)
    cola(d, espelha(MAO_VARA), 34, 30 + DESCE, { "4": "3", "3": "2", h: "f", g: "f" })
  } else {
    cola(d, MAO, 34, 36 + DESCE); cola(d, TRONCO, 14, 9 + DESCE)
    cola(d, FRENTE.slice(43, 47).map((l) => l.slice(16, 35)), 16, 42 + DESCE)
    cola(d, MAO_VARA, 6, 30 + DESCE)
  }
  return d
}
function sentadoLado() {
  const d = novo(), x = 14
  pernaLado(d, x + 14, x + 14, 0, false)
  bloco(d, x + 13, 41, 10, 10, ".")
  cola(d, LADO, x, 26 + DESCE); cola(d, PERFIL, x, 9 + DESCE)
  cola(d, `
kkkkkkkkkkkkkkkkkk.
kppppppppppoooooonk
kppoooooooooooooonk
koooooooooonnooonnk
knnnnnnnnnnnnooonnk
.kkkkkkkkkkkkooonk.`, x + 3, 49)
  cola(d, VARA, x + 14, 0); cola(d, BRACO_LADO, x + 8, 28 + DESCE)
  return d
}

// ---- pescando: as duas maos no cabo; a vara lancada e' outra imagem
function pescando(corpo) {
  const d = novo()
  pernas(d, 0, 0)
  cola(d, TRONCO.map((l, j) => j + 9 >= 37 ? l.slice(0, 20) + "k" : j + 9 >= 34 ? ".." + l.slice(2) : l), 14, 9 + corpo)
  const y = corpo
  for (const [c, w, o] of [["k", 5, -1], ["3", 3, 0]]) {
    reta(d, 16 + o, 34 + o + y, 24 + o, 37 + o + y, c, w); reta(d, 34 + o, 34 + o + y, 28 + o, 36 + o + y, c, w)
  }
  reta(d, 16, 34 + y, 23, 36 + y, "4"); reta(d, 17, 36 + y, 24, 39 + y, "2"); reta(d, 36, 36 + y, 30, 38 + y, "2")
  cola(d, `
.kkkkkk.
k443343k
k332332k
k332332k
.k22222k
..kkkkk.`, 23, 35 + y)
  cola(d, "kk\nzk\nyk", 21, 39 + y)
  return d
}

const esquerda = (d) => d.map((l) => [...l].reverse())
const PASSO = [7, 4, -1, -6, -4, 2], SOBE = [0, 0, 0, 1, 4, 3], BOB = [1, 0, -1, 1, 0, -1]
const FL = [0, 2, 4, 1, 0, 0], FR = [1, 0, 0, 0, 2, 4], CX = [0, 1, 0, 0, -1, 0]
const andar = [0, 1, 2, 3, 4, 5]
const DIREITA = [lado(), lado({ corpo: 1 }), ...andar.map((i) => lado({ corpo: BOB[i], vara: Math.min(BOB[i], 0) - (i % 3 ? 1 : 0),
  perto: [PASSO[i], SOBE[i]], longe: [PASSO[(i + 3) % 6], SOBE[(i + 3) % 6]], peixe: CX[i] }))]
const vai = (f) => [f(), f({ corpo: 1 }), ...andar.map((i) => f({ corpo: BOB[i], vara: Math.min(BOB[i], 0) - (i % 3 ? 1 : 0), e: FL[i], r: FR[i], peixe: CX[i] }))]
const FOLHA = [vai(frente), DIREITA.map(esquerda), DIREITA, vai(costas),
  [sentadoFrente(false), esquerda(sentadoLado()), sentadoLado(), sentadoFrente(true), pescando(0), pescando(1)]]
const folha = novo(W * 8, H * 5)
FOLHA.forEach((l, j) => l.forEach((q, i) => cola(folha, q.map((r) => r.join("")), i * W, j * H)))
sprite("anselmo_sheet", { crop: false }, texto(folha))

// Vara lancada (o cabo fica no canto da mao, em 0,16) + linha + boia.
for (const n of [0, 1]) {
  const d = novo(60, 84)
  const p = [[0, 17], [12, 12], [26, 7], [38, 4 + n], [47, 5 + n], [52, 8 + n]]
  for (let i = 0; i < 5; i++) reta(d, p[i][0], p[i][1], p[i + 1][0], p[i + 1][1], i < 2 ? "z" : "y", 1)
  for (let i = 0; i < 5; i++) reta(d, p[i][0], p[i][1] + 1, p[i + 1][0], p[i + 1][1] + 1, i < 2 ? "y" : "x", 1)
  reta(d, 0, 19, 12, 14, "k"); bloco(d, 7, 16, 3, 3, "G"); d[16][7] = "Y"
  reta(d, 52, 9 + n, 54, 40, "C"); reta(d, 54, 40, 53, 72 + n, "C")
  cola(d, ".kkk.\nkddck\nkccbk\nk877k\n.kkk.", 51, 72 + n)
  cola(d, n ? "C...........C\n.CC.......CC." : "...CC.....CC..", n ? 47 : 46, 76 + n)
  sprite("anselmo_rod_" + n, { crop: false }, texto(d))
}
