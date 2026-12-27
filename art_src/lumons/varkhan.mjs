// Varkhan, a raposa de fogo.
import { pelo, ruido } from "./pintor.mjs"
const V = "vermelho", C = "creme", F = "fogo", P = "pata", T = "traco", E = "escuro"
const cores = { "#321013": [T, 0], "#471b22": [E, 0.35], "#6d1b1e": [T, 0], "#6e3c3e": [P, 0.6], "#9b2625": [V, 0.25], "#c5272a": [V, 0.3], "#956c5c": [C, 0.2], "#da2f26": [V, 0.55], "#e73c28": [V, 0.6], "#f7432b": [V, 0.62], "#fb5832": [V, 0.78], "#f97f31": [F, 0.45], "#dfa17f": [C, 0.35], "#fdac2b": [F, 0.62], "#fcdc95": [C, 0.85], "#f8f0e8": [C, 1] }
const materiais = {
  vermelho: { rampa: ["#5c1024", "#8c1a2a", "#b8262c", "#dc3a2c", "#f4522e", "#ff7038", "#ff9450", "#ffbc80"], peso: 0.72, luz: 1.35, borra: 1, textura: pelo(0.75, (x, y) => 0.75 + Math.sin(x / 34) * 0.5), traco: "#34101c" },
  creme: { rampa: ["#7a4440", "#b07660", "#d8a27c", "#f0c898", "#fce2b8", "#fff6e2"], base: 0.55, peso: 0.75, luz: 1, borra: 1, textura: pelo(0.6, () => 1.35, 11), traco: "#44202a" },
  fogo: { rampa: ["#c02a20", "#e84a20", "#fc7424", "#ffa22c", "#ffca44", "#ffe884", "#fffbe0"], peso: 1, luz: 0.25, borra: 2, textura: (x, y, s) => (ruido(x, y + s * 5, 7, 5) - 0.5) * 1.1, traco: "#c02a20" },
  pata: { rampa: ["#2a1018", "#45202a", "#633440", "#844c50", "#a86a64"], peso: 0.6, luz: 1.1, textura: pelo(0.5, () => 1.5, 13), traco: "#240c16" },
  escuro: { rampa: ["#2a0f1c", "#421a2a", "#5c2a3a", "#7c404c"], peso: 0.7, luz: 0.9, textura: pelo(0.4, () => 2, 17), traco: "#240c16" },
}
// Rosto e patas sao desenhados 'a mao, por cima da pintura (coordenadas da pose, no dobro).
const O = { k: "#1c0a16", d: "#3c1022", r: "#7c1a2a", R: "#c4342c", o: "#f4782e", w: "#fffaf0", s: "#ecd6c6", n: "#2a1018", N: "#6c4450", l: "#8c3a34", t: "#e8707c", T: "#b8404c", b: "#3a0a18" }
const linha = (t, c, ...ps) => ps.forEach(([x, y, n]) => { for (let k = 0; k < n; k++) if (t.tem(x, y + k)) t.p(x, y + k, c) })
const NARIZ = `
.kkk
kNnk
knnk
.kk.`
const frente = (t) => {
  t.grade(27, 78, `
.....kkkkkk...
...kkkkkkkkk..
..kkkkkkkkkkk.
.kkwwwkkkkkkkw
.kwwwwwkkkkkww
kkwwwwwkkkkkww
kkwwwwwkkkkkww
kkkwwwkkkkkkww
kkkkkkkkkkwkww
kkddkkkkkwwkww
.krrddddrrdksw
.krRRrrRRRrks.
.kroRRRRoRrk..
..kroooooRk...
..kkrRRRrkk...
....kkkkk.....`, O)
  t.grade(12, 81, `
kkk
wkk
wkk
kkk
drk
.rk`, O)
  t.grade(7, 87, NARIZ, O); linha(t, O.l, [13, 97, 1], [14, 98, 1], [15, 99, 1], [16, 99, 1], [17, 99, 1], [18, 98, 1])
  linha(t, "#b07660", [21, 143, 4], [25, 143, 5], [50, 144, 5], [54, 145, 4], [95, 142, 5], [99, 143, 4]) }
const ataque = (t) => {
  t.grade(23, 47, `
kk............
.kkkkkk.......
..kkkkkkkkk...
..kkwwkkkkkkk.
..kwwwwkkkkkww
..kwwwwkkkkkww
..kwwwwkkkkkww
..kkwwkkkkkkww
..kkkkkkkkwkww
..kddddkkwwksw
...krrddrrrks.
...kroRRRork..
....krooork...
.....kkkk.....`, O)
  t.grade(7, 57, NARIZ, O)
  t.grade(17, 66, `
kk............
.kkkk.......k.
..kwbkkkkkkkk.
..kwbbbbbwbk..
...kbbbbbbbk..
...kbTTTbbbk..
...kTtttTbk...
....kTttTk....
.....kkkk.....`, O)
  linha(t, "#b07660", [18, 101, 5], [22, 102, 5], [47, 114, 4], [51, 113, 5], [115, 91, 4]) }
const sentado = (t) => { t.grade(16, 50, `
kk.........k
.kkk....kkk.
...kkkkkk...`, O); t.grade(7, 48, NARIZ, O); linha(t, O.l, [14, 59, 1], [15, 60, 1], [16, 61, 1], [17, 61, 1], [18, 60, 1]); linha(t, "#b07660", [39, 125, 4], [43, 125, 4]) }
const cauda = (area) => (x, y, m, t) => { if (!area(x, y)) return m === F ? [V, 0.8] : null; if (m === C) return [F, t > 0.9 ? 1 : t > 0.5 ? 0.92 : 0.5]; if (m === V) return t > 0.5 ? [F, t > 0.7 ? 0.27 : 0.12] : [V, t] }
/** A regiao do olho vira pelo antes de o olho novo entrar. */
const limpa = (x0, y0, x1, y1, corte, tr) => (x, y, m, t) => x >= x0 && x <= x1 && y >= y0 && y <= y1 && !(m === V || (m === C && y >= corte && t < 0.95)) ? (y < corte ? [V, 0.7] : [C, 0.8]) : tr(x, y, m, t)
const fogo = (area, base, brasas) => ({ area, base, brasas })
const aF = (x, y) => x > 40 && y < 54, aB = (x, y) => x > 28 && y < 63 && x + y * 0.4 > 44, aA = (x, y) => x > 43 && y < 37 && !(x < 50 && y > 28), aS = (x, y) => x > 34 && y < 60 && x + y * 0.35 > 52
// Pose de frente, costas, ataque e derrota. fogo.base: linha onde a chama nasce (parada); brasas: de onde sobem as faiscas.
export default { id: "varkhan", pasta: "outref/sprites", prefixo: "vk_", quadro: 192, pes: 176, ataqueDx: 0, cores, materiais, traco: "#34101c", relevo: 15,
  poses: {
    front: { troca: limpa(9, 33, 17, 44, 40, cauda(aF)), retoque: frente, fogo: fogo(aF, 92, [[112, 60], [138, 52], [126, 30], [148, 70]]) },
    back: { troca: cauda(aB), fogo: fogo(aB, 104, [[84, 60], [118, 66], [102, 34], [130, 84]]) },
    attack: { troca: limpa(8, 19, 15, 27, 25, cauda(aA)), retoque: ataque, fogo: fogo(aA, 60, [[120, 14], [150, 40], [104, 24], [140, 26]]) },
    sit: { troca: limpa(3, 20, 9, 23, 24, cauda(aS)), retoque: sentado, fogo: fogo(aS, 112, [[86, 60], [122, 70], [106, 50], [132, 92]]) } } }
