// Pecas das construcoes em pixel fino: telhado, paredes, janelas, portas. Luz sempre de cima, da esquerda.
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
// tons: contorno, sombra funda, sombra, meio, claro, brilho
export const TOM = {
  tronco: ["#2b1712", "#4a2b1c", "#694227", "#855736", "#a37045", "#c4935e"], tabua: ["#3a1c16", "#6b3622", "#8c4c2e", "#a9633c", "#c17d50", "#d99c6c"], escura: ["#24130f", "#3d2418", "#553521", "#6e482c", "#88603c", "#a57c50"],
  telha: ["#35141a", "#5e2420", "#853526", "#a54a2f", "#c0633d", "#d98a58"], vermelha: ["#42101f", "#741d2c", "#9e2a35", "#c43d3f", "#de5e54", "#f28d78"], pedra: ["#241f2e", "#444a5c", "#626a78", "#828a94", "#a3aab0", "#c8cdd0"],
  reboco: ["#8a6a4c", "#b8966c", "#d2b68a", "#e8d2a6", "#f5e6c2", "#fff6dc"], porta: ["#10261f", "#1b4034", "#265a42", "#337452", "#4b9263", "#79b880"], ferro: ["#17161f", "#2c2c3a", "#44475a", "#666b80", "#9096a8", "#c0c4d0"],
}
const A = "#ffe9a0", B = "#f7cf62", Cc = "#e3a844", Dd = "#b97a34" // vidro aceso
const lim = (k) => Math.max(1, Math.min(5, k))
/** Telhado em trapezio: fiadas de telhas que seguem a inclinacao, com beiral. a = [esq, dir, y] do alto; b = do beiral. */
export function telhado(t, a, b, C, s, { fiada = 10, larg = 12, musgo = 0 } = {}) {
  const cx = (b[0] + b[1]) / 2, mb = (b[1] - b[0]) / 2, H = b[2] - a[2]
  for (let y = a[2]; y < b[2]; y++) { const f = (y - a[2]) / H, x0 = a[0] + (b[0] - a[0]) * f, x1 = a[1] + (b[1] - a[1]) * f, m = (x1 - x0) / 2, c = (x0 + x1) / 2
    for (let x = Math.round(x0); x <= Math.round(x1); x++) {
      const u = (x - c) / m * mb, faixa = (q) => { const g = (u + mb + 400 + (q % 2) * larg / 2) / larg; return [Math.floor(g), g - Math.floor(g)] }
      // a ponta de baixo da telha e' redonda: nos cantos dela aparece a sombra da fiada de baixo
      let q = Math.floor((y - a[2]) / fiada), v = (y - a[2]) % fiada, [n, k] = faixa(q); const canto = Math.abs(k * 2 - 1), corte = canto > 0.82 ? 3 : canto > 0.6 ? 1 : 0
      let som = false; if (v >= fiada - corte) som = true
      const r = acaso(n, q, s); let l = 3 + (r < 0.2 ? -1 : r > 0.82 ? 1 : 0)
      if (som) l = 1; else if (v < 2) l = v === 0 ? 1 : 2; else if (v >= fiada - corte - 1) l = 1; else if (v >= fiada - corte - 3) l += 1; else if (k < 0.12) l += 1; else if (k > 0.9) l = 2
      else if (acaso(x, y, s + 1) < 0.05) l -= 1
      if (u / mb > 0.62 && l > 2) l -= 1; if (f < 0.12 && l > 1 && l < 5) l += 1
      t.p(x, y, C[lim(l)])
      if (musgo && ruido(x, y * 1.5, 13, s + 5) + f * 0.16 > 1 - musgo && l > 1) t.p(x, y, ["#2f5a30", "#3f7a38", "#57964a", "#7bb85c"][Math.min(3, l - 2 + (acaso(x, y, s + 6) < 0.3 ? 1 : 0))] ?? "#3f7a38") } }
  // tabuas da empena e cumeeira
  const M = TOM.escura
  for (let y = a[2]; y < b[2]; y++) { const f = (y - a[2]) / H, x0 = Math.round(a[0] + (b[0] - a[0]) * f), x1 = Math.round(a[1] + (b[1] - a[1]) * f); for (let k = 0; k < 4; k++) { t.p(x0 + k, y, M[[5, 4, 3, 1][k]]); t.p(x1 - k, y, M[[1, 2, 3, 1][k]]) } }
  for (let x = a[0] - 2; x <= a[1] + 2; x++) for (let k = 0; k < 6; k++) { const j = (x - a[0] + 2) % 14; t.p(x, a[2] - 3 + k, k === 5 ? C[0] : j === 0 ? C[1] : j === 1 && k < 4 ? C[5] : C[[5, 4, 3, 2, 1][k]]) }
  for (let x = b[0]; x <= b[1]; x++) for (let k = 0; k < 6; k++) t.p(x, b[2] + k, M[k === 0 ? 5 : k < 3 ? (acaso(x >> 3, k, s) < 0.3 ? 3 : 4) : k < 5 ? 2 : 0])
  for (let x = b[0] + 12; x < b[1] - 4; x += 26) { t.p(x, b[2] + 2, M[0]); t.p(x + 1, b[2] + 2, M[1]) } // pregos
}
/** Sombra do beiral numa parede ja' pintada. */
export function sombraEm(t, x0, x1, y0, n, k = 0.55) { for (let y = y0; y < y0 + n; y++) for (let x = x0; x <= x1; x++) if (t.tem(x, y)) { const i = ((y + t.oy) * t.w + x) * 4, f = y < y0 + n - 3 ? k : k + (1 - k) * 0.5; t.d[i] *= f; t.d[i + 1] *= f; t.d[i + 2] = Math.min(255, t.d[i + 2] * (f + 0.08)) } }
/** Parede de troncos deitados. */
export function troncos(t, x0, x1, y0, y1, s, C = TOM.tronco) { const h = 12
  for (let y = y0; y < y1; y++) for (let x = x0; x <= x1; x++) { const v = (y - y0) % h, q = (y - y0) / h | 0, fib = ruido(x + q * 91, y * 5, 11, s + q), fino = ruido(x + q * 37, y * 7, 5, s + 9 + q)
    let l = v === 0 ? 4 : v < 3 ? 5 : v < 5 ? 4 : v < 8 ? 3 : v < 10 ? 2 : v === 10 ? 1 : 0; if (l > 1 && fib < 0.32) l -= 1; if (l > 1 && l < 5 && fino > 0.76) l += 1; if (l > 2 && x > x1 - (x1 - x0) * (0.08 + acaso(q, 7, s) * 0.14)) l -= 1; t.p(x, y, C[l]) }
  const r = sorte(s); for (let i = 0; i < (x1 - x0) * (y1 - y0) / 1100; i++) { const q = r() * ((y1 - y0) / h | 0) | 0, x = x0 + 8 + (r() * (x1 - x0 - 16) | 0), y = y0 + q * h + 4; t.grade(x, y, ".aaa.\nabcba\n.dbd.", { a: C[2], b: C[1], c: C[0], d: C[4] }) } } // nos
/** Pontas dos troncos na quina. */
export function pontas(t, x, y0, y1, lado, C = TOM.tronco) { for (let y = y0; y + 11 <= y1 + 1; y += 12) for (let j = 0; j < 11; j++) for (let i = 0; i < 11; i++) { const d = Math.hypot(i - 5, j - 5); if (d > 5.4) continue; const l = d > 4.4 ? 0 : d > 3.4 ? 2 : Math.abs(d - 2) < 0.6 ? 2 : i + j < 10 ? 5 : 4; t.p(x + i, y + j, C[Math.max(0, l - (lado > 0 && l > 1 ? 1 : 0))]) } }
/** Tabuas em pe'. */
export function tabuas(t, x0, x1, y0, y1, s, C = TOM.tabua, L = 9) { for (let y = y0; y < y1; y++) for (let x = x0; x <= x1; x++) { const q = (x - x0) / L | 0, v = (x - x0) % L, fib = ruido(x * 5, y + q * 71, 10, s + q), r = acaso(q, 3, s); let l = v === 0 ? 1 : v === 1 ? 4 : 3; if (v > 1) { if (r < 0.3) l = 2; if (fib > 0.68) l += 1; else if (fib < 0.27) l -= 1 } if (x > x1 - (x1 - x0) * 0.1 && l > 1) l -= 1; t.p(x, y, C[lim(l)]) } }
/** Blocos de pedra em fiadas de juntas desencontradas. */
export function pedras(t, x0, x1, y0, y1, s, { h = 12, w = 22, C = TOM.pedra, dentro = () => true } = {}) {
  for (let y = y0; y < y1; y++) { const q = (y - y0) / h | 0, v = (y - y0) % h; let x = x0 - (acaso(q, 1, s) * w * 0.8 | 0), n = 0
    while (x <= x1) { const lg = w * (0.7 + acaso(q, n + 2, s) * 0.7) | 0, tom = acaso(q, n + 50, s), alt = Math.min(h, y1 - (y0 + q * h))
      for (let i = 0; i < lg; i++) { const X = x + i; if (X < x0 || X > x1 || !dentro(X, y)) continue; const c = (i === 0 || i === lg - 1) && (v === 0 || v >= alt - 2)
        let l = tom < 0.25 ? 2 : tom > 0.8 ? 4 : 3; if (v >= alt - 1 || i === lg - 1 || c) l = 1; else if (v === 0 || i === 0) l = Math.min(5, l + 1); else if (v === alt - 2 || i === lg - 2) l -= 1; else if (ruido(X, y, 4, s + 3) > 0.76) l -= 1
        if (x > x1 - (x1 - x0) * 0.16 && l > 1) l -= 1; t.p(X, y, C[Math.max(1, l)]) } x += lg; n++ } } }
const caixa = (t, x, y, w, h, f) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const c = f(i, j); if (c) t.p(x + i, y + j, c) } }
/** Viga (w x h) com veio e quinas. */
export function viga(t, x, y, w, h, s, C = TOM.escura) { const deitada = w > h; caixa(t, x, y, w, h, (i, j) => { const a = deitada ? j : i, n = deitada ? h : w; let l = a === 0 ? 5 : a === n - 1 ? 1 : a > n * 0.6 ? 2 : 3; if (a > 0 && a < n - 1 && ruido(deitada ? x + i : (x + i) * 5, deitada ? (y + j) * 5 : y + j, 9, s) > 0.66) l += 1; return C[l] }) }
/** Janela acesa: batente, cruzeta, cortina e peitoril. */
export function janela(t, x, y, w, h, { venezianas = false, flores = 0, meio = true, C = TOM.escura } = {}) {
  const mx = w >> 1, my = h >> 1
  if (venezianas) for (const l of [-1, 1]) { const V = TOM.porta, X = l < 0 ? x - 10 : x + w; caixa(t, X, y - 1, 10, h + 2, (i, j) => i === 0 || i === 9 || j === 0 || j === h + 1 ? V[0] : i === 1 ? V[4] : i === 8 ? V[1] : j % 4 === 0 ? V[1] : j % 4 === 1 ? V[4] : V[l < 0 ? 3 : 2]) }
  caixa(t, x, y, w, h, (i, j) => { if (i === 0 || j === 0 || i === w - 1 || j === h - 1) return C[0]; if (i === 1 || j === 1) return C[4]; if (i === w - 2 || j === h - 2) return C[2]
    if (i === mx || i === mx - 1) return i === mx ? C[1] : C[3]; if (meio && (j === my || j === my - 1)) return j === my ? C[1] : C[3]
    if (i === 2 || j === 2) return Dd
    const cort = i < 4 + (1 - j / h) * w * 0.16 || i > w - 5 - (1 - j / h) * w * 0.16; if (cort && w > 18) return (i + (j >> 2)) % 3 === 0 ? "#e8c9a0" : "#fbeccb"
    const g = (i + j) % (w > 30 ? 26 : 17); return g < 3 ? "#fffbe0" : j < my ? (g < 7 ? A : B) : j > h * 0.76 ? Cc : B })
  caixa(t, x - 3, y + h, w + 6, 4, (i, j) => C[j === 0 ? 5 : j === 3 ? 0 : i === 0 ? 4 : i === w + 5 ? 1 : 3])
  if (flores) floreira(t, x - 2, y + h - 3, w + 4, flores) }
/** Jardineira com folhas e flores. */
export function floreira(t, x, y, w, s, chao = false) { const r = sorte(s), C = TOM.tabua, V = ["#1f4a2a", "#2f6b35", "#4a8f42", "#74b858", "#a4d878"], F = [["#ffd6e6", "#ef86ae", "#b94f80"], ["#fff3b0", "#f5cf52", "#c8963a"], ["#ffffff", "#e4e8f2", "#a9b6c8"], ["#ff9c8a", "#dc4a48", "#962a40"]]
  if (!chao) caixa(t, x, y + 5, w, 8, (i, j) => j === 0 ? C[5] : j === 7 || i === 0 || i === w - 1 ? C[0] : j > 5 ? C[1] : i % 9 === 0 ? C[1] : C[3])
  const b = y + 5; for (let i = 1; i < w - 1; i++) { const n = 3 + r() * 5; for (let j = 0; j < n; j++) t.p(x + i + (j > 3 ? (r() - 0.5) * 2 : 0), b - j, V[j < 1 ? 0 : j < 3 ? 1 : r() < 0.35 ? 3 : 2]); if (!chao && r() < 0.35) for (let j = 1; j < 2 + r() * 4; j++) t.p(x + i, b + j, V[j < 2 ? 1 : 2]) }
  for (let i = 3; i < w - 4; i += 5 + (r() * 3 | 0)) { const c = F[r() * F.length | 0]; t.grade(x + i, b - 6 - (r() * 3 | 0), ".a.\naba\n.bc", { a: c[0], b: c[1], c: c[2] }) } }
/** Porta de tabuas com ferragens; `vidro` abre um visor. */
export function porta(t, x, y, w, h, C, { vidro = false, dupla = false, s = 1 } = {}) {
  const E = TOM.escura; caixa(t, x - 5, y - 5, w + 10, h + 5, (i, j) => i === 0 || j === 0 || i === w + 9 ? E[0] : i < 5 && j >= i ? E[[0, 5, 4, 3, 1][i]] : i > w + 4 && j >= w + 9 - i ? E[[1, 2, 3, 2, 0][i - w - 5]] : E[[0, 5, 4, 3, 1][Math.min(4, j)]])
  const folhas = dupla ? 2 : 1, L = w / folhas
  for (let f = 0; f < folhas; f++) { const X = x + f * L; caixa(t, X, y, L, h, (i, j) => { if (i === 0 || i === L - 1 || j === 0) return C[0]; const v = i % 7, n = ruido((X + i) * 5, y + j, 9, s); let l = v === 0 ? 1 : v === 1 ? 4 : 3; if (v > 1) { if (n > 0.66) l++; else if (n < 0.3) l-- } if (j < 5) l = Math.max(1, l - 1); return C[l] })
    const vh = h > 66 ? 26 : 15; for (const j of h > 66 ? [13, (h >> 1) + 6, h - 14] : [13, h - 14]) if (!vidro || j > vh + 5) caixa(t, X + 1, y + j, L - 2, 5, (i, k) => C[k === 0 ? 5 : k === 4 ? 0 : i % 6 === 2 && k === 2 ? 0 : 2])
    if (vidro) caixa(t, X + 5, y + 6, L - 10, vh, (i, j) => i === 0 || j === 0 || i === L - 11 || j === vh - 1 ? C[0] : (i === (L - 10 >> 1) && !dupla) ? C[1] : (i + j) % 13 < 3 ? "#fffbe0" : j < vh >> 1 ? A : B)
    const mx = dupla ? (f ? X + 3 : X + L - 6) : X + L - 8; t.grade(mx, y + (h >> 1), ".aa.\nabbc\n.cc.", { a: "#fff0a4", b: "#e8b848", c: "#8a5a24" }) } }
/** Chamine' de pedra: a base entra no telhado. */
export function chamine(t, x, y, w, h, s) { pedras(t, x + 2, x + w - 3, y + 7, y + h, s, { h: 8, w: 12 }); caixa(t, x, y, w, 7, (i, j) => { const C = TOM.pedra; return i === 0 || i === w - 1 || j === 0 || j === 6 ? C[0] : j === 1 ? C[5] : j < 4 ? C[4] : C[i % 11 === 0 ? 1 : 2] }); for (let j = 7; j < h; j++) { t.p(x + 1, y + j, TOM.pedra[0]); t.p(x + w - 2, y + j, TOM.pedra[0]); t.p(x + w - 3, y + j, TOM.pedra[1]); t.p(x + w - 4, y + j, TOM.pedra[1]) } caixa(t, x + 1, y + h, w - 2, 3, (i, j) => TOM.escura[j < 2 ? 1 : 0]) }
/** Lampiao de parede. */
export function lampiao(t, x, y) { t.grade(x, y, "....kk....\n...kffk...\n..kffffk..\n.kkkkkkkk.\n.kabbbbck.\n.kabaabck.\n.kbaaabck.\n.kbaaabck.\n.kbbabbck.\n.kcbbbcck.\n.kkkkkkkk.\n..kffffk..\n...kkkk...", { k: "#17161f", f: "#666b80", a: "#fffbe0", b: "#ffe08a", c: "#e8a848" }) }
/** Alicerce e degraus. */
export function base(t, x0, x1, y0, y1, s) { pedras(t, x0, x1, y0, y1, s, { h: y1 - y0, w: 26 }) }
export function degrau(t, x0, x1, y, h) { caixa(t, x0, y, x1 - x0, h, (i, j) => { const C = TOM.pedra, n = x1 - x0; return i === 0 || i === n - 1 || j === h - 1 ? C[0] : j === 0 ? C[5] : j < h * 0.55 ? (ruido(x0 + i, y + j, 5, 4) > 0.7 ? C[3] : C[4]) : C[2] }) }
/** Mansarda: janelinha com telhadinho sobre o telhado. */
export function mansarda(t, x, y, w, h, C, s) { const R = TOM.reboco; caixa(t, x, y, w, h, (i, j) => i === 0 || i === w - 1 || j === h - 1 ? TOM.escura[0] : i < 3 ? R[5] : i > w - 5 ? R[2] : j < 5 ? R[1] : ruido(x + i, y + j, 6, s) > 0.72 ? R[3] : R[4])
  janela(t, x + (w - 26 >> 1), y + 6, 26, h - 12, { meio: false }); for (let j = 0; j < 9; j++) for (let i = -6 + (j < 3 ? 3 - j : 0); i < w + 6 - (j < 3 ? 3 - j : 0); i++) { const g = (i + 20 + (j > 4 ? 5 : 0)) % 10; t.p(x + i, y - 7 + j, j === 8 ? TOM.escura[0] : j === 7 ? TOM.escura[3] : C[g === 0 ? 1 : j === 4 ? 1 : j < 1 ? 5 : j === 3 || j === 6 ? 4 : 3]) } }
export { caixa }
/** Sombra no chao: faixa oval atras do que ja' foi pintado. */
export function sombraChao(t, x0, x1, y0, y1) { const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2; for (let y = Math.floor(y0); y < Math.min(t.h, y1); y++) for (let x = Math.floor(x0); x <= x1; x++) if (t.dentro(x, y) && !t.tem(x, y) && Math.abs((x - cx) / (x1 - x0) * 2) ** 6 + Math.abs((y - cy) / (y1 - y0) * 2) ** 2.4 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 } }
