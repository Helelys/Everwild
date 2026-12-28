// Protagonista em pixel fino: node protagonista.mjs <pasta de saida>
// Uma folha de andar (52x68, 8x5) e uma de golpes (112x136, 6 quadros x 20 linhas)
// por roupa e penteado. As cores de pele, cabelo, camiseta e calca saem dos tokens
// da paleta pela mesma conta de PlayerLook.ramp (o jogo troca essas cores exatas).
import { readFileSync } from "node:fs"
import { rampa, folha, salva, R, pose, tela, espelha, camada, cola, membro } from "./boneco.mjs"

const paleta = readFileSync(new URL("../../scripts/art/palette.gd", import.meta.url), "utf8")
const token = (n) => { const m = paleta.match(new RegExp(`const ${n}\\b[^\\n]*?Color\\(([^)]*)\\)`)); if (!m) throw Error("token " + n)
  const a = m[1].trim(); return a.startsWith('"') ? a.slice(1, -1).replace(/^#?/, "#").slice(0, 7).toLowerCase() : "#" + a.split(",").slice(0, 3).map((v) => Math.round(parseFloat(v) * 255).toString(16).padStart(2, "0")).join("") }
const lerp = (a, b, t) => "#" + [1, 3, 5].map((i) => { const x = parseInt(a.slice(i, i + 2), 16), y = parseInt(b.slice(i, i + 2), 16); return Math.floor(x + (y - x) * t + 0.5).toString(16).padStart(2, "0") }).join("")
/** [base, sombra, luz?] -> 4 tons, igual a PlayerLook.ramp. */
const ramp = (base, sombra, luz) => { const b = token(base), s = token(sombra); return [lerp(s, token("INK_DARK"), 0.45), s, b, luz ? token(luz) : lerp(b, token("PETAL_WHITE"), 0.4)] }
export const PELE = ramp("C_SKIN", "C_SKIN_SHADE"), CABELO = ramp("C_HAIR", "C_HAIR_DARK", "WOOD_LIGHT"), CAMISA = ramp("BERRY", "C_BAND"), CALCA = ramp("C_OVERALL", "C_OVERALL_SHADE", "C_OVERALL_LIGHT")
const BOTA = ["#2a1a20", "#543229", "#835239", "#b27e50"], MADEIRA = ["#4a2c22", "#7b4a2c", "#a86e3c", "#d29a58"], ACO = ["#2c3146", "#5b637c", "#929cb0", "#dbe3e8"]

// ------------------------------------------------ penteados
const tufo = (pts) => (d, v, y, X, a, cor) => a.cola(d, a.camada((c) => { for (const [x, yy, dx, dy] of pts[v]) a.membro(c, x + X, y + yy, x + X + dx, y + yy + dy, 2.3, 0.7, cor) }))
const CABELOS = {
  spiky: { cab: { franja: [4, 5, 3, 4, 2, 3, 4, 2, 3, 2, 4, 3], franjaLado: [3, 4, 3, 4, 3, 2], lados: 5, nuca: 12, volume: 0, fase: 0.6 },
    enf: tufo({ f: [[20, 3, -2, -2], [23, 1.4, -1.5, -3], [27, 1, 1, -3.4], [31, 2.6, 2.4, -2.4]], s: [[20, 3, -3, -1.6], [23, 1.4, -2.4, -3], [27, 1, -0.6, -3.4], [31, 3, 2, -2], [18.6, 7, -2.6, 0]], b: [[20, 3, -2, -2], [24, 1, -1, -3.4], [28, 1.4, 1.5, -3], [31, 3, 2.4, -2]] }) },
  long: { cab: { franja: [6, 5, 4, 3, 2, 1, 1, 2, 3, 4, 5, 6], franjaLado: [3, 4, 4, 5, 4, 3], lados: 10, nuca: 15, solto: 25, onda: 0.3 } },
  bun: { cab: { franja: [5, 4, 4, 3, 3, 2, 1, 1, 2, 3, 4, 5], lados: 6, nuca: 12 }, enf: (d, v, y, X, a, cor) => { const x = 25.5 + X - (v === "s" ? 6 : 0)
    a.cola(d, a.camada((c) => { a.membro(c, x, y - 1.4, x + 0.1, y - 1.4, 3.6, 3.6, cor); for (let t = 0; t < 4; t++) c.em(Math.round(x + 1.8 - t), Math.round(y - 3.6 + t), cor[1]) })) } },
  ponytail: { cab: { franja: [5, 5, 4, 4, 3, 3, 2, 2, 1, 2, 4, 5], lados: 5, nuca: 12 }, enf: (d, v, y, X, a, cor) => { if (v === "f") return; const [x, dx] = v === "s" ? [17 + X, -3] : [25.5 + X, 0]
    a.cola(d, a.camada((c) => { a.membro(c, x, y + 6, x + dx, y + 13, 2.8, 2.9, cor); a.membro(c, x + dx, y + 13, x + dx * 0.7, y + 21, 2.9, 0.9, cor) })); a.cola(d, a.camada((c) => { for (let i = -2; i <= 2; i++) c.p(x + i, y + 5, i < 0 ? "#f4c94e" : "#c98f30") })) }, atras: 1 },
}
export function ficha(corpo, pente) { const h = CABELOS[pente], saia = corpo === "skirt"
  return { pele: PELE, ombros: saia ? 8.6 : 9.2, cintura: saia ? 7 : 7.8, quadril: 7.8, grosso: 2.5, perna: 5.6, olho: "#2f4a78", boca: "#a2504e", blush: PELE[2], camisa: CAMISA, calca: saia ? PELE : CALCA, saia: saia ? CALCA : null, sapato: BOTA, bota: 8, manga: 0.42,
    cabelo: { cor: CABELO, ...h.cab }, enfeite: h.enf, roupa: [R.gola(CAMISA[1]), R.macacao(CALCA, "#f4c94e")], panos: saia ? [{ len: 14, abre: 2.4, cor: CALCA, pregas: 5 }] : [],
    costas: pente === "ponytail" ? (d, v, D, a) => { if (v === "f") a.cola(d, a.camada((c) => { a.membro(c, 32, 17 + D, 35.5, 22 + D, 2.4, 2.4, CABELO); a.membro(c, 35.5, 22 + D, 35, 29 + D, 2.4, 0.9, CABELO) })) } : null } }

// ------------------------------------------------ ferramentas: cor em (u ao longo do cabo, v para o lado do golpe)
const cabo = (u, v, a, b) => (u >= a && u <= b && v >= -1.1 && v < 1.1 ? (v < 0 ? MADEIRA[2] : MADEIRA[1]) : null)
const FERR = {
  axe: { r: 24, cor: (u, v) => { const m = 3 + Math.max(0, v) * 0.42; if (v >= -2.4 && v <= 8.5 && Math.abs(u - 16) <= m) return v > 6.6 ? ACO[3] : v < 0 ? ACO[0] : u < 15 ? ACO[2] : ACO[1]; return cabo(u, v, -7, 20) } },
  pickaxe: { r: 24, cor: (u, v) => { const e = u - (18 - v * v * 0.06), g = 2.1 - Math.abs(v) * 0.13; if (Math.abs(v) <= 11 && Math.abs(e) <= g) return Math.abs(v) > 8 ? ACO[3] : e > 0 ? ACO[2] : ACO[1]; return cabo(u, v, -7, 20) } },
  hoe: { r: 24, cor: (u, v) => { if (v >= 1 && v <= 9 && Math.abs(u - 18 + v * 0.35) <= (v > 4 ? 2.6 : 1.4)) return v > 7.4 ? ACO[3] : u > 17 - v * 0.35 ? ACO[2] : ACO[1]; return cabo(u, v, -7, 20) } },
  sickle: { r: 24, cor: (u, v) => { const x = u - 13, y = v - 2, q = Math.hypot(x, y), a = Math.atan2(y, x), g = 1.9 - Math.max(0, a + 1) * 0.6; if (a > -2.9 && a < 1.25 && Math.abs(q - 7.4) < g) return q > 7.6 ? ACO[2] : q < 6.8 ? ACO[3] : ACO[2]; return cabo(u, v, -4, 6) } },
}
const LATA = { r: 22, cor: (x, y) => { // regador: alca no (0,0), corpo embaixo, bico a direita
  const e = Math.hypot(x, (y - 3) * 0.9); if (y < 5 && e > 4.4 && e < 6.2) return ACO[1]
  if (y >= 4 && y <= 14 && Math.abs(x) <= 6.4) return y < 5.4 ? ACO[3] : y > 7 && y < 8.4 ? ACO[1] : x < -3 ? ACO[3] : x < 2 ? ACO[2] : ACO[1]
  if (x > 6 && x < 15 && Math.abs(y - 12.5 + (x - 6) * 0.8) < 1.5) return ACO[2]
  if (x >= 14 && x < 17 && Math.abs(y - 4.6 + (x - 14) * 0.5) < 3) return ACO[x > 15.4 ? 3 : 1]; return null } }
const poeFerr = (d, F, x, y, grau, k = 1) => { const a = grau * Math.PI / 180, c0 = Math.cos(a), s0 = Math.sin(a)
  cola(d, camada((c) => { for (let j = -F.r - 4; j <= F.r + 4; j++) for (let i = -F.r - 4; i <= F.r + 4; i++) { const u = (i * c0 + j * s0) / k, v = -i * s0 + j * c0, q = F.cor(u, v); if (q) c.p(Math.round(x) + i, Math.round(y) + j, q) } })) }
const rastro = (d, x, y, r, a0, a1) => cola(d, camada((c) => { for (let j = -r - 2; j <= r + 2; j++) for (let i = -r - 2; i <= r + 2; i++) { let a = Math.atan2(j, i) * 180 / Math.PI; const t0 = (a - a0) / (a1 - a0), t1 = (a + 360 - a0) / (a1 - a0), t2 = (a - 360 - a0) / (a1 - a0), t = [t0, t1, t2].find((v) => v >= 0 && v <= 1); if (t === undefined) continue
  const q = Math.hypot(i, j); if (q <= r && q >= r - 1 - t * 5) c.p(x + i, y + j, q > r - 1.4 ? "#f4f8ffd8" : t > 0.5 ? "#d5e0f8a8" : "#d5e0f870") } }), null)
const agua = (d, x, y, fase, sobe) => cola(d, camada((c) => { const C = ["#e4f6ff", "#8fd0f4", "#5aa6e0"], s = sobe ? -1 : 1
  if (fase === 0) for (let j = 0; j < 4; j++) c.p(x + j * 0.4, y + s * j, C[1])
  if (fase === 1) for (const [o, n] of sobe ? [[-2, 5], [0, 7], [2, 6]] : [[-2, 13], [0, 17], [2, 14], [1, 9]]) for (let j = 0; j < n; j++) if ((j + o * 3 + 9) % 5) c.p(x + o + (sobe ? 0 : j * 0.12), y + s * j, C[(j + o + 9) % 3])
  if (fase >= 1) for (const [i, j] of sobe ? [[-5, 5], [-3, 7], [4, 6], [6, 4], [0, 8]] : [[-6, 15], [-4, 13], [5, 14], [8, 16], [0, 18], [-1, 16], [3, 18]]) c.p(x + i + 1, y + s * j, C[(i + 9) % 3]) }), null)

// golpes: [mao x, mao y, angulo, dx, dy, inclina, tamanho]
const ALTO = {
  f: [[30, 41, 50, 0, 0, 0], [32, 15, -62, 0, -1, 0], [26, 10, -88, 0, -1, 0], [34, 25, -20, 0, 1, 0], [27, 42, 88, 0, 3, 0], [28, 41, 72, 0, 2, 0]],
  s: [[33, 42, 28, 0, 1, 0], [29, 15, -108, -1, 0, -1], [24, 11, -140, -1, -1, -1], [38, 22, -42, 1, 1, 1], [38, 41, 24, 2, 3, 2], [37, 40, 12, 1, 2, 1]],
  b: [[35, 38, -35, 0, 0, 0], [32, 16, -60, 0, -1, 0, 0.8], [26, 11, -88, 0, -1, 0, 0.8], [32, 17, -58, 0, 0, 0], [26, 22, -90, 0, 1, 0, 1.15], [27, 24, -80, 0, 1, 0, 1.1]] }
const VARRE = {
  f: [[36, 41, 30, 0, 0, 0], [39, 36, -8, 1, 0, 0], [40, 34, -24, 1, 0, 0], [30, 45, 80, 0, 2, 0], [14, 42, 160, -1, 2, 0], [13, 40, 172, -1, 1, 0]],
  s: [[20, 41, 140, 0, 0, 0], [15, 37, 172, -1, 0, -1], [14, 35, 184, -1, 0, -1], [32, 45, 60, 1, 2, 1], [39, 38, -6, 2, 2, 2], [38, 37, -16, 1, 1, 1]],
  b: [[15, 39, 205, 0, 0, 0], [12, 35, 190, -1, 0, 0], [12, 33, 200, -1, 0, 0], [24, 25, -92, 0, 1, 0], [39, 33, -30, 1, 1, 0], [39, 36, -16, 1, 0, 0]] }
const REGA = {
  f: [[31, 38, 0, 0, 0, 0], [31, 36, -6, 0, 0, 0], [31, 37, 8, 0, 1, 0], [32, 37, 20, 0, 1, 0], [32, 37, 30, 0, 1, 0], [32, 37, 26, 0, 1, 0]],
  s: [[34, 37, 0, 0, 0, 0], [35, 35, -8, 0, 0, 0], [36, 36, 8, 1, 0, 1], [37, 36, 22, 1, 1, 1], [37, 36, 34, 1, 1, 1], [37, 36, 30, 1, 1, 1]],
  b: [[35, 36, -4, 0, 0, 0], [36, 34, -12, 0, 0, 0], [36, 31, -14, 0, 0, 0], [36, 29, -18, 0, 0, 0], [36, 28, -22, 0, 0, 0], [36, 28, -18, 0, 0, 0]] }
function golpe(f, tool, v) { const lata = tool === "watering_can", foice = tool === "sickle", Q = (lata ? REGA : foice ? VARRE : ALTO)[v]
  return Q.map(([x, y, ang, dx, dy, inc, k = 1], i) => { const a = ang * Math.PI / 180, d = tela(112, 136, 30, 34)
    const outra = lata ? [x - (v === "s" ? 2 : 5), y + 5] : foice ? (v === "s" ? [27, 43] : [x > 26 ? 15 : 36, 43 + dy]) : [x - Math.cos(a) * 6, y - Math.sin(a) * 6]
    const troca = v !== "s" && x > 25.5, maos = v === "s" ? [[x, y], outra] : troca ? [outra, [x, y]] : [[x, y], outra]
    const usa = (dd) => { if (i === 3 && !lata) { const c = foice ? (v === "f" ? [26, 34, 24, -20, 80] : v === "s" ? [26, 34, 24, 175, 60] : [26, 34, 26, -170, -92]) : v === "s" ? [27, 28, 32, -142, -46] : v === "f" ? [27, 26, 32, -88, -24] : null; if (c) rastro(dd, ...c) }
      if (lata) { poeFerr(dd, LATA, x, y, ang, 1); if (i >= 3) { const r = ang * Math.PI / 180, bx = 16 * Math.cos(r) - 4 * Math.sin(r), by = 16 * Math.sin(r) + 4 * Math.cos(r); agua(dd, Math.round(x + bx), Math.round(y + by + (v === "b" ? -4 : 1)), i - 3, v === "b") } } else poeFerr(dd, FERR[tool], x, y, ang, k) }
    const passo = v === "s" && !lata ? { perto: [-3 - (i > 2 ? 1 : 0), 0], longe: [5, 0] } : { perto: [-1, 0], longe: [2, 0] }
    return pose(y < 28 ? { ...f, braco: 10.4 } : f, v, { dx, dy: Math.max(0, dy), inclina: inc, maos, dobra: v === "s" ? [y < 28 ? 1 : -1, y < 28 ? 1 : -1] : y < 28 ? [1, -1] : [-1, 1], item: (dd, fase) => { if (fase === 0) usa(dd) }, ...passo }, d) }) }
export const FERRAMENTAS = ["axe", "pickaxe", "watering_can", "hoe", "sickle"]
export const golpes = (f) => FERRAMENTAS.flatMap((t) => { const lado = golpe(f, t, "s"); return [golpe(f, t, "f"), lado.map(espelha), lado, golpe(f, t, "b")] })

const saida = process.argv[2]
if (saida) for (const corpo of ["overall", "skirt"]) for (const pente of Object.keys(CABELOS)) { const f = ficha(corpo, pente)
  salva(`${saida}/${corpo}_${pente}.png`, folha(f)); salva(`${saida}/${corpo}_${pente}_swing.png`, golpes(f), 6, 112, 136) }
