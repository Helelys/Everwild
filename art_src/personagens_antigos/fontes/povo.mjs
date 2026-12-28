// Moradores em pixel fino: node povo.mjs <pasta de saida> [nome...]
// Cada um tem corpo, cabelo, roupa e objeto proprios; as poses vem do boneco.mjs.
// A folha segue a do Anselmo (52x68; baixo, esquerda, direita, cima; sentado).
import { rampa, mix, folha, salva, R, pose, tela } from "./boneco.mjs"

const PELE = { clara: ["#7d3f3c", "#b9705a", "#e6a987", "#f8cfa8"], rosada: ["#83403f", "#c4746a", "#efb196", "#fdd9ba"], bronze: ["#5c2f2c", "#94593f", "#c68a5c", "#e6b482"], escura: ["#3a2024", "#6a3d33", "#97604a", "#bd8864"] }
const COURO = ["#2c1a1f", "#553428", "#825236", "#ad7a4c"], BOTA = ["#17141f", "#2d2833", "#4a4149", "#726563"], OURO = ["#6b3d1c", "#a96f2a", "#dca544", "#f8dc86"], ACO = ["#2b3044", "#59617a", "#8f99ad", "#d5dde4"], LINHO = ["#8b7f8a", "#bdb2b0", "#e6ddcf", "#fbf6ea"], PALHA = ["#7a4a24", "#b98434", "#e3b95a", "#f8e094"]
const bar = (c, x0, y0, x1, y1, cor) => { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1); for (let i = 0; i <= n; i++) c.p(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, cor) }
const caixa = (c, x, y, w, h, cor) => { x = Math.round(x); y = Math.round(y); for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) c.p(x + i, y + j, Array.isArray(cor) ? cor[i < w * 0.25 ? 3 : i < w * 0.65 ? 2 : 1] : cor) }

/** Coque baixo: atras da cabeca, nao aparece de frente. */
const coqueBaixo = (...p) => { const f = coque(...p); return (d, v, ...o) => (v === "f" ? null : f(d, v, ...o)) }
/** Coque: bola de cabelo no alto (ou atras) da cabeca. */
const coque = (dx, dy, r, laco) => (d, v, y, X, a, cor) => { const x = 25.5 + X + (v === "s" ? -dx : 0), yy = y + dy
  a.cola(d, a.camada((c) => { a.membro(c, x, yy, x + 0.1, yy, r, r, cor); for (let t = 0; t < 4; t++) c.em(Math.round(x + r * 0.5 - t), Math.round(yy - r * 0.6 + t), cor[1]); c.em(Math.round(x - 1), Math.round(yy - r * 0.6), cor[3]) }))
  if (laco) a.cola(d, a.camada((c) => { for (let i = -3; i <= 3; i++) c.p(x + i, yy + r - 0.4, laco[i < 0 ? 2 : 1]) }), null) }
/** Chapeu de aba larga. */
const chapeu = (cor, fita, aba = 6) => (d, v, y, X, a) => { a.cola(d, a.camada((c) => {
    for (let j = -4; j <= 2; j++) { const e = [21, 20, 19.4, 19, 18.8, 18.6, 18.4][j + 4], A = Math.round(e + X), B = Math.round(51 - e + X); for (let x = A; x <= B; x++) { const u = (x - A) / (B - A); c.p(x, y + j, j > 0 ? fita[u < 0.5 ? 2 : 1] : cor[u < 0.2 ? 3 : u < 0.6 ? ((x + j) % 4 ? 2 : 3) : u < 0.86 ? 1 : 0]) } } }))
  a.cola(d, a.camada((c) => { for (let j = 0; j < 3; j++) { const e = [3, 1, 0][j], A = 18 - aba + e + X + (v === "s" ? 1 : 0), B = 33 + aba - e + X + (v === "s" ? 1 : 0); for (let x = A; x <= B; x++) { const u = (x - A) / (B - A); if (j === 0 && u > 0.28 && u < 0.72 && v !== "b") continue; c.p(x, y + 3 + j, j === 2 ? cor[u < 0.5 ? 1 : 0] : cor[u < 0.25 ? 3 : u < 0.65 ? ((x * 3 + j) % 5 ? 2 : 3) : 1]) } } })) }
const junta = (...fs) => (...a) => fs.forEach((f) => f(...a))
const naMao = (i, fn, f = 0) => (d, v, m, D, a, sway) => { const [x, y] = v === "s" ? m[0] : m[v === "b" ? 1 - i : i]; fn(d, v === "s" ? x + f : x, y, v, a, sway, v === "b" ? (i ? -1 : 1) : i ? 1 : -1) }

const livro = (cor) => naMao(0, (d, x, y, v, a) => a.cola(d, a.camada((c) => { caixa(c, x - 3, y - 6, 7, 9, cor); caixa(c, x + 3, y - 5, 1, 7, "#fbf6ea"); caixa(c, x - 1, y - 4, 3, 1, OURO[2]) })))
const cesta = naMao(1, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { for (let i = -4; i <= 4; i++) c.p(x + i, y + 1 + Math.round(i * i * 0.2), COURO[2]) }))
  a.cola(d, a.camada((c) => { for (let k = 0; k < 4; k++) a.membro(c, x - 4 + k * 2.6, y + 5, x - 4 + k * 2.6, y + 5, 1.9, 1.9, [rampa("#d8483e"), rampa("#e8a23a"), rampa("#6fae4e"), rampa("#d8483e")][k]) }), null)
  a.cola(d, a.camada((c) => { for (let j = 0; j < 6; j++) for (let i = -6 + (j > 3 ? 1 : 0); i <= 6 - (j > 3 ? 1 : 0); i++) c.p(x + i, y + 6 + j, j === 0 ? PALHA[3] : PALHA[(i + 20 + (j >> 1) * 2) % 4 < 2 ? 2 : 1]) })) })
const martelo = naMao(0, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { bar(c, x, y - 4, x, y + 9, COURO[2]); bar(c, x + 1, y - 4, x + 1, y + 9, COURO[1]) })); a.cola(d, a.camada((c) => { caixa(c, x - 4, y + 9, 10, 6, ACO); bar(c, x - 4, y + 9, x + 5, y + 9, ACO[3]) })) })
const prancheta = naMao(1, (d, x, y, v, a) => a.cola(d, a.camada((c) => { caixa(c, x - 3, y - 7, 8, 11, COURO[2]); caixa(c, x - 2, y - 6, 6, 9, "#fbf6ea"); caixa(c, x - 1, y - 7, 4, 1, ACO[2]); for (const j of [-4, -2, 0]) caixa(c, x - 1, y + j, 4, 1, "#8fa3bd"); caixa(c, x + 1, y - 4, 1, 1, "#d8483e") })))
const serrote = naMao(1, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { for (let j = 0; j < 14; j++) for (let i = 0; i < 6 - j * 0.28; i++) c.p(x - 1 + i, y + 3 + j, i === 0 ? ACO[3] : i > 4 - j * 0.28 && j % 2 ? ACO[0] : ACO[2]) })); a.cola(d, a.camada((c) => { caixa(c, x - 2, y - 1, 6, 4, COURO) })) })
const bengala = naMao(1, (d, x, y, v, a) => a.cola(d, a.camada((c) => { bar(c, x + 1, y - 2, x + 1, 64, COURO[2]); bar(c, x + 2, y - 1, x + 2, 64, COURO[1]); caixa(c, x - 2, y - 3, 5, 2, COURO[3]); c.p(x + 1, 64, ACO[2]).p(x + 2, 64, ACO[1]) })), 2)
const forcado = naMao(0, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { bar(c, x - 1, 16, x - 1, 63, COURO[3]); bar(c, x, 16, x, 63, COURO[1]) })); a.cola(d, a.camada((c) => { for (const i of [-5, -1, 3]) bar(c, x + i, 5, x + i, 13, ACO[i < 0 ? 3 : 2]); bar(c, x - 5, 14, x + 3, 14, ACO[1]); bar(c, x - 1, 14, x - 1, 17, ACO[1]) })) }, 7)
const rede = naMao(1, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { bar(c, x + 1, y - 26, x + 1, y + 8, COURO[3]); })); a.cola(d, a.camada((c) => { for (let j = -6; j <= 9; j++) { const w = j < 0 ? Math.sqrt(36 - j * j) * 0.85 : 5.1 - j * 0.45; for (let i = -Math.floor(w); i <= w; i++) c.p(x + 1 + i, y - 31 + j, j < -4 || (Math.abs(i) >= w - 1 && j <= 0) ? OURO[2] : (i + j + 40) % 3 ? "#dfe9e4" : "#a9c2c4") } })) }, 6)
const bandeja = naMao(1, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { caixa(c, x - 4, y - 2, 10, 2, ACO) })); a.cola(d, a.camada((c) => { caixa(c, x - 2, y - 9, 5, 7, OURO); caixa(c, x - 3, y - 10, 7, 2, "#fffaf0"); caixa(c, x + 3, y - 7, 2, 1, OURO[1]); caixa(c, x + 4, y - 7, 1, 4, OURO[1]) })) })
const trena = naMao(1, (d, x, y, v, a) => a.cola(d, a.camada((c) => { bar(c, x + 1, y - 12, x + 1, y + 9, OURO[2]); bar(c, x + 2, y - 12, x + 2, y + 9, OURO[1]); for (let j = -11; j < 9; j += 3) c.p(x + 1, y + j, "#3a2418") })), 2)
const lanterna = naMao(0, (d, x, y, v, a) => { a.cola(d, a.camada((c) => { bar(c, x, y + 1, x, y + 4, OURO[1]); caixa(c, x - 3, y + 4, 7, 2, OURO); caixa(c, x - 3, y + 13, 7, 2, OURO) })); a.cola(d, a.camada((c) => { caixa(c, x - 2, y + 6, 5, 7, "#fff0a8"); caixa(c, x - 1, y + 8, 3, 4, "#ffffff") })) })
const mochila = (d, v, D, a) => { const y = 25 + D, P = rampa("#a5653a"), T = rampa("#3f8f86"), V = rampa("#c23f4a")
  a.cola(d, a.camada((c) => { if (v === "s") { caixa(c, 8, y, 13, 23, P); caixa(c, 8, y + 11, 13, 1, P[0]) } else { caixa(c, 13, y, 26, 24, P); caixa(c, 13, y + 11, 26, 1, P[0]); if (v === "b") { caixa(c, 20, y + 13, 12, 8, P); caixa(c, 20, y + 13, 12, 1, P[0]); caixa(c, 25, y + 15, 2, 2, OURO[2]) } } }))
  a.cola(d, a.camada((c) => { const [x0, x1] = v === "s" ? [7, 21] : [11, 40]; a.membro(c, x0 + 2, y - 3, x1 - 2, y - 3, 3, 3, T); for (let x = x0; x < x1; x += 5) for (let j = -7; j < 1; j++) c.em(x + 2, y + j, T[3]) }))
  if (v !== "f") a.cola(d, a.camada((c) => { const x = v === "s" ? 9 : 15; caixa(c, x, y + 14, 4, 6, V); caixa(c, x + 1, y + 12, 2, 2, LINHO[2]) })) }

export const POVO = {
  // Seu Lauro, da venda: risca de lado, bigode, avental verde sobre camisa clara.
  lauro: { pele: PELE.clara, homem: 1, rugas: 1, ombros: 10, cintura: 9.4, quadril: 8.6, barriga: 2, olho: "#35506b", camisa: LINHO, calca: rampa("#6a4c3c"), sapato: BOTA, punho: LINHO, manga: 0.45, bigode: 2, oculos: OURO[2],
    cabelo: { cor: ["#5a5f74", "#8d94a6", "#c1c6cd", "#eef0ec"], franja: [4, 4, 3, 2, 1, 0, 0, 0, 1, 1, 2, 3], lados: 4, nuca: 12 }, roupa: [R.gola(LINHO[1]), R.lista("#cfd3cf", 3), R.peitilho(rampa("#3d7d4a"))], panos: [{ len: 13, abre: 0.6, cor: rampa("#3d7d4a"), vistas: "fs", f0: 0.12, f1: 0.12, s0: 0.45, s1: -0.05, pregas: 2, pinta: (u, j, x, v, n) => (j === 5 && u > 0.2 && u < 0.8 ? "#27553a" : null) }] },
  // Mestre Bras, ferreiro: largo, barba ruiva, bracos nus e avental de couro.
  bras: { pele: PELE.bronze, homem: 1, ombros: 12.4, cintura: 10.6, quadril: 9.6, fundo: 0.66, barriga: 1.6, grosso: 3.5, braco: 7.8, perna: 7, olho: "#2f2433", camisa: ["#3a3a48", "#64636f", "#94908f", "#c2bbb0"], calca: rampa("#4b4350"), sapato: BOTA, bota: 10, manga: 0.3, luva: COURO, barba: 4, bigode: 2, item: martelo,
    cabelo: { cor: ["#54201f", "#8f3a22", "#c15e2c", "#e98f48"], franja: [2, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 2], lados: 5, nuca: 11, costeleta: 3, crespo: 1 }, roupa: [R.peitilho(rampa("#7c4a30"))], panos: [{ len: 17, abre: 0.4, cor: rampa("#7c4a30"), vistas: "fs", f0: 0.08, f1: 0.08, s0: 0.4, s1: -0.05, pregas: 1, pinta: (u, j) => (j === 6 ? "#4c2a24" : j === 7 && u > 0.6 && u < 0.75 ? ACO[2] : null) }] },
  // Dra. Clara, do hospital: cabelo rosa no ombro, jaleco e estetoscopio.
  clara: { pele: PELE.rosada, ombros: 8.2, cintura: 6.2, quadril: 7.4, busto: 1, grosso: 2.3, perna: 5, olho: "#3f7a5c", camisa: rampa("#e8675f"), calca: rampa("#5d6f94"), sapato: LINHO, mangaCor: LINHO, item: prancheta,
    cabelo: { cor: ["#8a2c56", "#c44a78", "#ee7fa2", "#ffb9c4"], franja: [6, 5, 5, 4, 3, 2, 1, 1, 2, 3, 4, 5], franjaLado: [3, 4, 4, 5, 4, 3], lados: 9, nuca: 15, volume: 1, solto: 18, onda: 0.3 },
    roupa: [R.decote(PELE.rosada), R.casaco(LINHO), { f: (u, v) => (v < 8 && Math.abs(Math.abs(u - 0.5) - 0.2 + v * 0.012) < 0.045 ? "#33405c" : v === 9 && Math.abs(u - 0.36) < 0.09 ? ACO[3] : v === 5 && u > 0.76 && u < 0.88 ? "#d8483e" : null) }], panos: [{ len: 13, abre: 1, cor: LINHO, fenda: 1, pregas: 3 }],
    enfeite: (d, v, y, X, a) => a.cola(d, a.camada((c) => { const x = v === "f" ? 30 : v === "s" ? 23 : 20; c.p(x + X, y + 3, "#fffaf0").p(x + 1 + X, y + 3, "#d8483e").p(x + 2 + X, y + 3, "#fffaf0").p(x + 1 + X, y + 2, "#fffaf0").p(x + 1 + X, y + 4, "#fffaf0") }), "#8a2c56") },
  // Lena, dos moveis: trancas laranja, camisa verde, macacao e a regua de medir.
  lena: { pele: PELE.rosada, ombros: 8.6, cintura: 6.8, quadril: 8, busto: 1, grosso: 2.4, perna: 5.6, olho: "#4a7a3a", camisa: rampa("#79ab4c"), calca: rampa("#a4573e"), sapato: COURO, manga: 0.55, item: trena,
    cabelo: { cor: ["#8a3a20", "#c9622a", "#f0923c", "#ffc873"], franja: [4, 3, 3, 3, 2, 2, 3, 3, 3, 3, 4, 5], lados: 6, nuca: 13 }, roupa: [R.gola("#5b8a3c"), R.macacao(rampa("#a4573e"))],
    enfeite: (d, v, y, X, a, cor) => { const t = (x, y1) => { a.cola(d, a.camada((c) => { for (let k = 0; k < 5; k++) a.membro(c, x, y1 + k * 3, x + (k % 2 ? 0.8 : -0.4), y1 + 1 + k * 3, 2.1 - k * 0.12, 1.8 - k * 0.12, cor) })); a.cola(d, a.camada((c) => { caixa(c, x - 1.6, y1 + 14, 4, 2, "#5fb0a8") })) }; if (v === "s") t(20.5 + X, y + 14); else { t(17.6 + X, y + 14); t(33.4 + X, y + 14) } } },
  // Dalva, marceneira: forte, lenco vermelho na cabeca, cinto de ferramentas.
  dalva: { pele: PELE.bronze, ombros: 10, cintura: 8, quadril: 9, busto: 1, grosso: 2.9, perna: 6.2, olho: "#5a3a24", camisa: rampa("#8fb0dc"), calca: rampa("#4c8a4c"), sapato: COURO, bota: 9, manga: 0.4, item: serrote,
    cabelo: { cor: ["#3c1828", "#672a3c", "#93434c", "#c06a60"], franja: [3, 3, 4, 3, 2, 1, 1, 2, 2, 3, 3, 4], lados: 5, nuca: 12 }, roupa: [R.gola("#6786bc"), R.macacao(rampa("#4c8a4c")), R.cinto(COURO[1]), { f: (u, v, x, n) => (v > n - 4 && (u < 0.22 || u > 0.8) ? COURO[2] : null) }],
    enfeite: junta(coqueBaixo(9, 8, 3.6), (d, v, y, X, a) => { a.cola(d, a.camada((c) => { const P = rampa("#c8403e"); for (let j = 1; j < 5; j++) { const e = [0, 20, 19, 18.4, 18][j], A = Math.round(e + X), B = Math.round(51 - e + X); for (let x = A; x <= B; x++) { if (v === "f" && j === 4 && x > 22 + X && x < 29 + X) continue; c.p(x, y + j, (x * 2 + j * 3) % 9 === 0 ? "#fbe9d0" : P[x < A + 4 ? 3 : x < A + 10 ? 2 : 1]) } } if (v !== "s") for (const [i, j] of [[30, -1], [31, -2], [32, -1], [29, 0], [33, 0]]) c.p(i + X, y + j, P[2]) })) }) },
  // Dona Rosa: loira de coque baixo, vestido azul florido, avental e cesta.
  rosa: { pele: PELE.rosada, rugas: 1, ombros: 9.4, cintura: 8.2, quadril: 10, busto: 1, grosso: 2.7, perna: 5, olho: "#3a6aa0", camisa: rampa("#d9607c"), calca: PELE.rosada, sapato: COURO, bota: 5, manga: 0.5, item: cesta, saia: rampa("#6f8fd8"), boca: "#b8323f",
    cabelo: { cor: ["#8a5a22", "#c08a30", "#ecc058", "#ffe9a0"], franja: [5, 4, 4, 3, 2, 1, 0, 1, 2, 3, 4, 5], lados: 6, nuca: 13, onda: 0.4, volume: 1 }, roupa: [R.gola("#fbf6ea"), R.peitilho(LINHO)],
    panos: [{ len: 17, abre: 3, cor: rampa("#6f8fd8"), pregas: 6, barra: rampa("#4a64ae"), pinta: (u, j, x, v, n) => ((x * 3 + j * 5) % 17 === 0 && j < n - 1 ? "#fbe3ea" : null) }, { len: 12, abre: 1.4, cor: LINHO, vistas: "fs", f0: 0.18, f1: 0.18, s0: 0.5, s1: 0, sobra: 0, pregas: 3 }], enfeite: coqueBaixo(9, 10, 3.8) },
  // Tito: jovem, pele escura, cabelo crespo, camisa laranja aberta e lenco.
  tito: { pele: PELE.escura, homem: 1, ombros: 9.6, cintura: 7.4, quadril: 7.4, olho: "#1c1420", camisa: rampa("#e88a34"), calca: rampa("#3f7a56"), sapato: COURO, bota: 6, manga: 0.42, boca: "#7c3a38",
    cabelo: { cor: ["#1b1220", "#35212a", "#573630", "#805440"], franja: [2, 2, 1, 1, 1, 0, 1, 1, 1, 1, 2, 2], lados: 4, nuca: 11, volume: 1, crespo: 1 }, roupa: [R.decote(LINHO), R.colete(rampa("#e88a34"), 0.1), R.cinto(COURO[1])],
    enfeite: (d, v, y, X, a) => a.cola(d, a.camada((c) => { const P = rampa("#3f9a94"); for (let x = 20; x <= 31; x++) c.p(x + X, y + 18, P[x < 24 ? 3 : x < 28 ? 2 : 1]).p(x + X, y + 19, P[x < 26 ? 2 : 1]); if (v === "f") c.p(25 + X, y + 20, P[2]).p(26 + X, y + 20, P[1]).p(26 + X, y + 21, P[1]) })) },
  // Professora Iara: igual ao retrato (coque com lapis, oculos, casaco com barra dourada).
  iara: { pele: PELE.rosada, rugas: 1, ombros: 8.6, cintura: 7, quadril: 8, grosso: 2.6, perna: 5, olho: "#5a4bc4", camisa: rampa("#9a63d0"), calca: rampa("#7a4ab0"), sapato: COURO, bota: 5, mangaCor: rampa("#5f35a0"), punho: OURO, boca: "#c23a58", oculos: OURO[2], item: livro(rampa("#3f8f86")), saia: rampa("#9a63d0"),
    cabelo: { cor: ["#74456e", "#a992b4", "#ddd3da", "#fffaf2"], franja: [4, 3, 2, 2, 1, 1, 1, 1, 2, 2, 3, 4], lados: 5, nuca: 12 }, roupa: [R.casaco(rampa("#5f35a0"), OURO[2]), { f: (u, v, x) => (v === 6 && (x === 25 || x === 26) ? "#e0365a" : v === 5 && (x === 25 || x === 26) ? OURO[3] : null) }],
    panos: [{ len: 19, abre: 0.6, cor: rampa("#9a63d0"), pregas: 4, vistas: "fs" }, { len: 20, abre: 1.6, cor: rampa("#5f35a0"), barra: OURO, fenda: 1, pregas: 4 }],
    enfeite: junta((d, v, y, X, a) => a.cola(d, a.camada((c) => { const s = v === "s" ? -4 : 0; bar(c, 18 + X + s, y + 1, 33 + X + s, y - 6, OURO[2]); c.p(34 + X + s, y - 6, "#e0607a").p(35 + X + s, y - 7, "#e0607a") })), coque(4, -3, 4.4, OURO)) },
  // Lia: menina de cabelo castanho-avermelhado, macacao laranja e rede de borboletas.
  lia: { pele: PELE.bronze, baixo: 5, curto: 3, ombros: 7.6, cintura: 6.6, quadril: 6.8, grosso: 2.3, braco: 6, perna: 5, passo: 0.8, olho: "#4a2c1e", blush: "#d8705c", camisa: LINHO, calca: rampa("#ec8a30"), sapato: rampa("#c8403e"), bota: 5, manga: 0.4, item: rede, itemFrente: 4,
    cabelo: { cor: ["#4a1a20", "#82302a", "#b4523a", "#dd8250"], franja: [4, 4, 5, 4, 4, 3, 4, 4, 5, 4, 4, 5], franjaLado: [4, 4, 5, 4, 4, 3], lados: 6, nuca: 13 }, roupa: [R.macacao(rampa("#ec8a30"))],
    enfeite: (d, v, y, X, a, cor) => { const m = (x) => { a.cola(d, a.camada((c) => { a.membro(c, x, y + 7, x + (x < 25 ? -2 : 2), y + 12, 2.9, 1.8, cor) })); a.cola(d, a.camada((c) => caixa(c, x - 1, y + 5, 3, 2, "#5fb0a8"))) }; if (v === "s") m(17 + X); else { m(16 + X); m(35 + X) } } },
  // Seu Joca: calvo, bigode branco, cardiga azul e bengala.
  joca: { pele: PELE.rosada, homem: 1, rugas: 1, baixo: 2, curto: 1, ombros: 9, cintura: 8.6, quadril: 8.2, barriga: 1.4, passo: 0.7, olho: "#3b4a63", camisa: LINHO, calca: rampa("#6e4e38"), sapato: BOTA, bota: 6, mangaCor: rampa("#5a78b8"), bigode: 2, barba: 0, item: bengala, itemFrente: 5, pelo: ["#8d94a6", "#c1c6cd", "#eceeea", "#ffffff"],
    cabelo: { cor: ["#8d94a6", "#bcc2ca", "#e8eae6", "#ffffff"], calvo: 1, franja: Array(12).fill(0), franjaLado: [0, 0, 0, 0, 0, 0], lados: 6, nuca: 12, costeleta: 2, sobr: "#d5d9d8" }, roupa: [R.gola("#c8403e"), R.casaco(rampa("#5a78b8"), "#48639e"), R.botoes(OURO[2], 4)] },
  // Nilo, taverneiro: bigodao, colete vinho, avental claro e a caneca.
  nilo: { pele: PELE.clara, homem: 1, ombros: 11, cintura: 10.4, quadril: 9.2, barriga: 3, grosso: 3, perna: 6.6, olho: "#3a2430", camisa: LINHO, calca: rampa("#4a3a4c"), sapato: BOTA, manga: 0.55, bigode: 2, item: bandeja, itemFrente: 7,
    cabelo: { cor: ["#24121e", "#4a2430", "#74403e", "#a0665a"], franja: [3, 2, 2, 1, 1, 0, 0, 0, 1, 1, 2, 3], lados: 6, nuca: 12, costeleta: 3 }, roupa: [R.gola(LINHO[1]), R.colete(rampa("#93304a"), 0.15), R.botoes(OURO[2], 3), { f: (u, v) => (v === 1 && Math.abs(u - 0.5) < 0.12 ? "#1c1420" : null) }], panos: [{ len: 15, abre: 0.6, cor: rampa("#e9d9b4"), vistas: "fs", f0: 0.04, f1: 0.04, s0: 0.35, s1: -0.1, pregas: 3, pinta: (u, j) => (j < 2 ? "#a88a5c" : null) }] },
  // Seu Tiao, do sitio: chapeu de palha, barba grisalha, macacao jeans e forcado.
  tiao: { pele: PELE.bronze, homem: 1, rugas: 1, ombros: 11, cintura: 9.6, quadril: 9, barriga: 1.6, grosso: 3, perna: 6.6, olho: "#2f2433", camisa: rampa("#6fae4e"), calca: rampa("#4a68ae"), sapato: COURO, bota: 11, manga: 0.6, barba: 2, bigode: 1, item: forcado, itemFrente: 4,
    cabelo: { cor: ["#565b70", "#878d9e", "#b9bec4", "#e4e6e2"], franja: Array(12).fill(1), lados: 5, nuca: 12, costeleta: 2 }, roupa: [R.lista("#4f8a42", 4), R.macacao(rampa("#4a68ae"))], enfeite: chapeu(PALHA, rampa("#c8403e")) },
  // Mascate Zuri: chapeu, tunica dourada com faixa e a mochila enorme de mercadorias.
  mascate: { pele: PELE.escura, ombros: 9, cintura: 7.6, quadril: 8.4, busto: 1, grosso: 2.6, perna: 5.4, olho: "#1c1420", camisa: rampa("#eab63e"), calca: rampa("#8a2c4a"), sapato: COURO, bota: 8, punho: rampa("#8a2c4a"), boca: "#a03a48",
    cabelo: { cor: ["#1b1220", "#3a2030", "#5c343c", "#8a5648"], franja: [4, 4, 3, 3, 2, 2, 1, 1, 2, 2, 3, 4], lados: 9, nuca: 15, solto: 19, onda: 0.35 }, roupa: [R.gola("#8a2c4a"), { f: (u, v, x, n) => (v > n - 6 && v < n - 2 ? rampa("#8a2c4a") : (Math.abs(u - 0.2) < 0.06 || Math.abs(u - 0.8) < 0.06) && v < n - 5 ? COURO[1] : null), s: (u, v, x, n) => (v > n - 6 && v < n - 2 ? rampa("#8a2c4a") : Math.abs(u - 0.45) < 0.09 && v < n - 5 ? COURO[1] : null) }],
    panos: [{ len: 11, abre: 1.8, cor: rampa("#eab63e"), barra: rampa("#8a2c4a"), pregas: 5 }], costas: mochila, enfeite: chapeu(rampa("#b5583c"), OURO, 5) },
  // Aurora: espirito; cabelo de folha comprido, vestido de luar e coroa de flores.
  aurora: { pele: PELE.rosada, ombros: 8, cintura: 6, quadril: 7.6, busto: 1, grosso: 2.3, perna: 4.8, olho: "#2f8f7c", camisa: rampa("#eef0f4", 0.7), calca: PELE.rosada, sapato: LINHO, bota: 4, manga: 0.95, item: lanterna, saia: rampa("#b9c8f4"), mangaCor: rampa("#dfe6fa", 0.7),
    cabelo: { cor: ["#2c6248", "#4b9458", "#86c565", "#cbec94"], franja: [6, 5, 4, 3, 2, 1, 0, 1, 2, 3, 5, 6], lados: 10, nuca: 15, solto: 34, volume: 1, onda: 0.32 }, roupa: [R.decote(PELE.rosada), R.cinto(OURO[2], "#e0365a")], panos: [{ len: 20, abre: 3.4, cor: rampa("#b9c8f4", 0.8), pregas: 6, barra: rampa("#e8edfc", 0.6), pinta: (u, j, x) => ((x * 7 + j * 3) % 23 === 0 && j > 5 ? "#ffffff" : null) }],
    enfeite: (d, v, y, X, a) => a.cola(d, a.camada((c) => { for (let i = 0; i < 8; i++) { const x = 18 + i * 2 + X; c.p(x, y + 3 - (i > 1 && i < 6 ? 1 : 0), i % 2 ? "#ffb9c4" : "#fffaf0"); c.p(x + 1, y + 3 - (i > 1 && i < 6 ? 1 : 0), i % 2 ? "#ee7fa2" : "#f8dc86") } }), "#2c6248") },
}

const [saida, ...so] = process.argv.slice(2)
if (saida) for (const [nome, f] of Object.entries(POVO)) if (!so.length || so.includes(nome)) salva(`${saida}/${nome}_sheet.png`, folha(f))
if (saida && process.env.PREVIA) { // todos lado a lado: frente, lado, costas, passo, sentado
  const nomes = Object.keys(POVO).filter((n) => !so.length || so.includes(n)), l = nomes.map((n) => { const F = folha(POVO[n]); return [F[0][0], F[2][0], F[3][0], F[0][3], F[2][2], F[4][0], F[4][2]] })
  const larg = 3, L = []; for (let i = 0; i < l.length; i += larg) L.push(l.slice(i, i + larg).flat())
  salva(process.env.PREVIA, L, larg * 7)
}
