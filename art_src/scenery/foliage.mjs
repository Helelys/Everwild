// Folhagem em pixel fino, usada por arvores, arbustos e pela arvore de pedra.
// Tufos pequenos, dos de cima para os de baixo; as folhas sao celulas de 3 a 5 px que recebem um tom inteiro.
import { Tela, acaso } from "./tela.mjs"
/** `copa`: circulos [x, y, raio] que dao a forma; `cor`: 6 tons, do contorno ao brilho; `r`: sorteio; `passo`: distancia entre tufos; `folha`: tamanho das folhas. */
export function folhagem({ W, H, CX, s, cor, copa, r, passo = [16, 9.5], raio = [9.5, 3.5], inicio = 11, folha = 1 }) {
  // copa: folhas = celulas de Voronoi esticadas na horizontal
  const FX = 4.6 * folha, FY = 3.6 * folha
  const semente = (i, j) => [(i + 0.5) * FX + (acaso(i, j, s) - 0.5) * 3.6 * folha, (j + 0.5) * FY + (acaso(i, j, s + 1) - 0.5) * 2.8 * folha]
  const folhaEm = (x, y) => { let m = 1e9, k = null; const a = Math.floor(x / FX), b = Math.floor(y / FY); for (let j = b - 1; j <= b + 1; j++) for (let i = a - 1; i <= a + 1; i++) { const [u, v] = semente(i, j), d = ((x - u) * 0.8) ** 2 + (y - v) ** 2; if (d < m) { m = d; k = [i, j, u, v] } } return k }
  const topo = Math.min(...copa.map((b) => b[1] - b[2])), base = Math.max(...copa.map((b) => b[1] + b[2])), larg = Math.max(...copa.map((b) => Math.abs(b[0] - CX) + b[2]))
  const naCopa = (x, y) => copa.some(([bx, by, br]) => ((x - bx) / 1.1) ** 2 + (y - by) ** 2 < br * br)
  const tufos = []
  for (let y = topo + inicio; y < base - 3; y += passo[1]) for (let x = CX - larg - 4 + (Math.round((y - topo - inicio) / passo[1]) & 1) * passo[0] / 2; x < CX + larg + 6; x += passo[0]) { const a = x + (r() - 0.5) * 6, b = y + (r() - 0.5) * 4; if (naCopa(a, b)) tufos.push([a, b, raio[0] + r() * raio[1], r() * 6.3]) }
  tufos.sort((p, q) => p[1] - q[1])
  const cp = new Tela(W, H), tom = new Int8Array(W * H).fill(-1)
  for (const [bx, by, br, f] of tufos) {
    const b = new Tela(W, H), tb = new Int8Array(W * H).fill(-1), g = (by - topo) / (base - topo), lado = (bx - CX) / larg
    for (let y = Math.floor(by - br * 1.2); y <= by + br * 1.2; y++) for (let x = Math.floor(bx - br * 1.4); x <= bx + br * 1.4; x++) {
      const [i, j, u, v] = folhaEm(x, y), dx = (u - bx) / 1.18, dy = v - by, an = Math.atan2(dy, dx), R = br * (0.94 + 0.1 * Math.sin(an * 5 + f) + 0.06 * Math.sin(an * 9 - f))
      if (Math.hypot(dx, dy) > R) continue // a folha inteira entra ou sai: beirada recortada
      const l = -(dx * 0.45 + dy * 0.95) / br * 0.72 + 0.44 - g * 0.44 - lado * 0.24 + (acaso(i, j, s + 2) - 0.5) * 0.34
      let k = l > 0.8 ? 5 : l > 0.42 ? 4 : l > 0.06 ? 3 : l > -0.32 ? 2 : 1
      if (y - v > 0.7 && k > 1 && acaso(i, j, s + 3) < 0.8) k-- // barriga da folha
      else if (y - v < -0.6 && x - u < 0.4 && k < 5 && acaso(i, j, s + 4) < 0.35) k++ // ponta que pega luz
      if (b.dentro(x, y)) { b.p(x, y, cor[k]); tb[y * W + x] = k } }
    // o tufo da frente faz sombra suave no de tras, mais funda perto dele
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (cp.tem(x, y) && !b.tem(x, y)) { const z = y * W + x; let q = 0
      if (b.tem(x, y + 1)) q = 2; else if (b.tem(x, y + 2)) q = 1; else if ((b.tem(x, y + 3) || b.tem(x, y + 4)) && acaso(x >> 1, y >> 1, s + 6) < 0.55) q = 1; else if (b.tem(x - 1, y) || b.tem(x + 1, y)) q = 1
      if (q) { tom[z] = Math.max(g > 0.6 && q === 2 ? 0 : 1, tom[z] - q); cp.p(x, y, cor[tom[z]]) } }
    for (let i = 0; i < W * H; i++) if (tb[i] >= 0) tom[i] = tb[i]
    cp.cola(b, 0, 0) }
  // tira folhas soltas no ar e fecha furos: vale so' a maior mancha, e o fundo e' o que toca a borda da tela
  const mancha = (cheio, x0, y0, visto) => { const f = [[x0, y0]], o = []; visto[y0 * W + x0] = 1; while (f.length) { const [x, y] = f.pop(); o.push([x, y]); for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const u = x + i, v = y + j; if (cp.dentro(u, v) && !visto[v * W + u] && cp.tem(u, v) === cheio) { visto[v * W + u] = 1; f.push([u, v]) } } } return o }
  for (const cheio of [true, false]) { const visto = new Uint8Array(W * H), ms = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!visto[y * W + x] && cp.tem(x, y) === cheio) ms.push(mancha(cheio, x, y, visto))
    ms.sort((p, q) => q.length - p.length); for (const m of ms.slice(1)) for (const [x, y] of m) if (cheio) cp.d[(y * W + x) * 4 + 3] = 0; else if (!m.some(([u, v]) => u === 0 || v === 0 || u === W - 1 || v === H - 1)) cp.p(x, y, cor[2]) }
  cp.contorno(cor[0])
  return cp }
