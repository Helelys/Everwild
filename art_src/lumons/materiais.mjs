// Receitas prontas para os Lumons: materiais a partir das cores da pose, texturas e olhos.
import { pelo, ruido } from "./pintor.mjs"
import { h2 } from "../scenery/tela.mjs"
const hex = (c) => "#" + c.map((v) => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, "0")).join("")
export const mistura = (a, b, k) => { const p = h2(a), q = h2(b); return hex([0, 1, 2].map((i) => p[i] + (q[i] - p[i]) * k)) }
/** Escurece ate' a luminosidade `max`, puxando para o roxo. */
const escuro = (c, max) => { for (let k = 0; k < 1; k += 0.05) { const q = mistura(c, "#0c0616", k), [r, g, b] = h2(q); if (r * 0.3 + g * 0.6 + b * 0.1 <= max) return q } return c }
const diag = (a, u, v, s) => (x, y) => { const c = Math.cos(a), d = Math.sin(a); return ruido((x * c + y * d) / u, (y * c - x * d) / v, 1, s) - 0.5 }
/** Texturas: quanto somar ao tom em cada pixel. */
export const TEX = {
  pelo: (f = 0.7, a = 1.1) => pelo(f, (x) => a + Math.sin(x / 34) * 0.4),
  pena: (f = 0.6) => pelo(f, (x, y) => 0.9 + Math.sin(y / 20) * 0.3, 19),
  folha: (a = -0.7) => { const n = diag(a, 14, 1.7, 5), m = diag(a, 9, 6, 8); return (x, y) => n(x, y) * 0.9 + m(x, y) * 0.7 },
  madeira: (a = 1.5) => { const n = diag(a, 20, 1.5, 3), m = diag(a, 26, 5, 4); return (x, y) => n(x, y) * 1.3 + m(x, y) * 1.1 },
  pedra: (f = 1) => (x, y) => ((ruido(x, y, 7, 3) * 5 | 0) / 5 - 0.4) * 1.1 * f + (ruido(x, y, 1.6, 9) - 0.5) * 0.7 * f,
  couro: (f = 0.6) => (x, y) => (ruido(x, y, 2.6, 4) - 0.5) * f * 1.5 + (ruido(x, y, 9, 6) - 0.5) * f,
  agua: (f = 0.6) => (x, y, s) => (ruido(x + Math.sin(y / 9) * 3, y, 11, 5) - 0.5) * f * 1.4 + Math.sin((x + y * 1.7) / 13) * f * 0.25,
  musgo: () => (x, y) => (ruido(x, y, 2.2, 21) - 0.5) * 1.9 }
/**
 * Junta tudo: `mats` = { nome: [cores da pose do escuro ao claro, textura, extras] }; `traco` = cores de contorno.
 * `como`: cores de transicao -> [material, tom]; `miudo`: materiais com detalhes de um pixel so'.
 * A rampa e' a das proprias cores, com um tom mais escuro e um mais claro nas pontas.
 */
export function receita(traco, mats, como = {}, miudo = []) { const cores = Object.fromEntries(traco.map((c) => ["#" + c, ["traco", 0]])), materiais = {}
  for (const [n, [lista, textura, extra = {}]] of Object.entries(mats)) { const cs = lista.split(" ").map((c) => "#" + c), meio = []; cs.forEach((c, i) => { if (i && cs.length < 4) meio.push(mistura(cs[i - 1], c, 0.5)); meio.push(c) })
    const rampa = [mistura(meio[0], extra.sombra ?? "#140a24", 0.42), ...(cs.length < 3 ? [mistura(meio[0], extra.sombra ?? "#140a24", 0.2)] : []), ...meio, mistura(meio.at(-1), extra.brilho ?? "#fffbe8", 0.45)], L = rampa.length - 1, peso = extra.peso ?? 0.84
    cs.forEach((c) => { cores[c] = [n, rampa.indexOf(c) / L] }); materiais[n] = { rampa, textura, peso, base: (1 - peso) * L * 0.5, luz: L * 0.17, borra: 1, traco: escuro(rampa[0], 30), linha: escuro(rampa[0], 58), ...extra } }
  for (const [c, q] of Object.entries(como)) cores["#" + c] = q; return { cores, materiais, miudo, traco: "#0e0818" } }
const P = (v) => Math.round(v * 2 + 8)
/**
 * Um olho (coordenadas da pose): x, y, rx, ry; iris = [escuro, meio, claro]; branco = cor da esclera em volta;
 * boca = [fundo, lingua] desenha uma boca aberta; fechado = curva do olho fechado; fora = so' limpa o lugar;
 * bravo = inclinacao da palpebra (positivo: desce para a direita); lado = -1/1, para onde olha.
 */
export function olho(t, o) { const cx = o.x * 2 + 8.5, cy = o.y * 2 + 8.5, rx = o.rx * 2, ry = o.ry * 2, [e, m, c] = o.iris ?? ["#1c2a6c", "#3c62d0", "#8cc8ff"], k = o.k ?? "#0c0a1c", L = o.lado ?? -1
  if (o.boca) { for (let y = -Math.ceil(ry); y <= ry; y++) for (let x = -Math.ceil(rx); x <= rx; x++) { const d = (x / rx) ** 2 + (y / ry) ** 2; if (d <= 1.04) t.p(Math.round(cx + x), Math.round(cy + y), d > (1 - 1.5 / Math.min(rx, ry)) ** 2 ? k : y > ry * 0.15 ? o.boca[1] : o.boca[0]) } return }
  if (o.fechado) { for (let x = -rx; x <= rx; x++) { const y = Math.round(cy + (1 - (x / rx) ** 2) * ry * 0.8 * o.fechado + x * (o.bravo ?? 0)); for (let q = 0; q < 2; q++) t.p(Math.round(cx + x), y + q, k) } return }
  const corte = (x) => o.bravo === undefined ? -99 : -ry * (o.abre ?? 0.35) + x * o.bravo
  for (let y = -Math.ceil(ry); y <= ry; y++) for (let x = -Math.ceil(rx); x <= rx; x++) { const d = (x / rx) ** 2 + (y / ry) ** 2; if (d > 1.04 || y < corte(x)) continue
    const borda = d > (1 - 1.5 / Math.min(rx, ry)) ** 2 || y < corte(x) + 1.6, X = Math.round(cx + x), Y = Math.round(cy + y); let cor
    if (o.branco) { const ix = (x - L * rx * 0.22) / (rx * 0.6), iy = y / (ry * 0.78), i = ix * ix + iy * iy; cor = borda ? k : i > 1 ? (y < -ry * 0.35 ? mistura(o.branco, "#6070a0", 0.35) : o.branco) : i > 0.72 ? k : iy > 0.45 ? m : iy > 0.05 ? e : k }
    else cor = borda ? k : y > ry * 0.52 ? c : y > ry * 0.18 ? m : y > -ry * 0.1 ? e : k
    t.p(X, Y, cor) }
  const bx = cx + (o.branco ? L * rx * 0.22 : 0) + (o.luz ?? -1) * rx * 0.28, by = cy - ry * (o.bravo === undefined ? 0.42 : 0.12), r = Math.max(0.9, Math.min(rx, ry) * 0.3); for (let y = -2; y <= 2; y++) for (let x = -2; x <= 2; x++) if (x * x + y * y * 0.7 <= r * r) t.p(Math.round(bx + x), Math.round(by + y), "#ffffff")
  if (rx > 3) t.p(Math.round(cx + (o.branco ? L * rx * 0.22 : 0) - (o.luz ?? -1) * rx * 0.4), Math.round(cy + ry * 0.4), "#ffffff") }
/**
 * Olho de fantasma: orbita escura (`forma`, poligono em pixels da pose) com uma pupila acesa em `x, y, rx, ry`.
 * cores = [fundo, fundo claro, anel, meio, centro].
 */
export function brasa(t, o) { const [f, g, a, m, c] = o.cores ?? ["#0a0533", "#1c1060", "#7426d8", "#c06cff", "#fff0ff"], pol = o.forma.map(([x, y]) => [x * 2 + 8, y * 2 + 8]), ys = pol.map((q) => q[1]), y0 = Math.min(...ys), y1 = Math.max(...ys)
  const cx = o.x * 2 + 8.5, cy = o.y * 2 + 8.5, dentro = (x, y) => { let d = false; for (let i = 0, j = pol.length - 1; i < pol.length; j = i++) { const [xi, yi] = pol[i], [xj, yj] = pol[j]; if (yi > y !== yj > y && x < (xj - xi) * (y - yi) / (yj - yi) + xi) d = !d } return d }
  for (let y = Math.floor(y0); y <= y1; y++) for (let x = 0; x < t.w; x++) if (dentro(x + 0.5, y + 0.5)) { const d = Math.hypot((x + 0.5 - cx) / (o.rx * 2), (y + 0.5 - cy) / (o.ry * 2)); t.p(x, y, d < 0.55 ? c : d < 0.95 ? m : d < 1.4 ? a : (y - y0) / (y1 - y0) > 0.55 && d < 2.6 ? g : f) } }
/** Desenho livre em cima da pose (grade de letras; x e y em pixels da pose). */
export const grade = (t, x, y, s, cores) => t.grade(P(x), P(y), s, cores)
export const caixa = (x0, y0, x1, y1) => (x, y) => x >= x0 && x <= x1 && y >= y0 && y <= y1
