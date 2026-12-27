// Efeitos em pixel fino: particulas (batalha e ferramentas), projeteis dos golpes, boia e ondas da pesca.
// Uso: node art_src/scenery/effects.mjs <pasta de saida>
import { Tela, acaso } from "./tela.mjs"
const OUT = process.argv[2]
const TAU = Math.PI * 2

// Cores de cada material, do escuro para o claro.
const R = {
  estrela: ["#b8742c", "#e8a83c", "#ffd866", "#fff2b0", "#ffffff"],
  chama: ["#8c1c1c", "#d63c1c", "#f47a24", "#ffc044", "#fff6c0"],
  gota: ["#183c8c", "#2468c8", "#48a4f0", "#90dcff", "#f4ffff"],
  folha: ["#1c4a2c", "#2f7a38", "#58a83c", "#94d050", "#d8f490"],
  pedra: ["#2c2838", "#4c485c", "#787488", "#aaa4b0", "#dcd4d4"],
  brilho: ["#8c8c8c", "#b4b4b4", "#dcdcdc", "#f4f4f4", "#ffffff"],
  poeira: ["#8a6a48", "#ac8a60", "#ccac80", "#e6cea4", "#f8ecd0"],
  lasca: ["#4c2c1c", "#7c4a2a", "#ac7040", "#d8a064", "#f4cc94"],
  terra: ["#3c2418", "#5c3a24", "#7e5434", "#a07048", "#c49868"],
  faisca: ["#c86c1c", "#f0a030", "#ffd04c", "#fff09c", "#ffffff"],
  alma: ["#33189c", "#6c44e0", "#a084fa", "#d6c8ff", "#ffffff"],
  sombra: ["#120828", "#34186c", "#6430b4", "#a45cf0", "#ecc8ff"],
}
const cor = (rampa, v) => rampa[Math.max(0, Math.min(4, Math.floor(v * 5)))]

/** Pinta uma forma: `f(x, y)` devolve o tom 0..1 ou null fora dela. Centro em (cx, cy). */
function pinta(t, cx, cy, raio, rampa, f) {
  for (let y = -raio; y <= raio; y++) for (let x = -raio; x <= raio; x++) {
    const v = f(x, y); if (v !== null) t.p(cx + x, cy + y, cor(rampa, Math.min(0.99, Math.max(0, v))))
  }
}
const gira = (x, y, a) => [x * Math.cos(a) + y * Math.sin(a), -x * Math.sin(a) + y * Math.cos(a)]
const luz = (x, y, r) => 0.5 - (x * 0.5 + y * 0.8) / (r * 1.9)
/** Contorno irregular de pedra ou torrao: raio que muda com o angulo, em faces. */
const quina = (x, y, r, s, lados = 7) => { const a = (Math.atan2(y, x) / TAU + 1) % 1 * lados, i = Math.floor(a), f = a - i, p = (n) => r * (0.74 + 0.3 * acaso(n % lados, 3, s)); return Math.hypot(x, y) <= p(i) * (1 - f) + p(i + 1) * f }

// Cada forma: (raio, variacao) -> funcao de pintura. A variacao alterna no ar e faz a peca girar.
const FORMAS = {
  estrela: (r, v) => (x, y) => { const [a, b] = v ? gira(x, y, Math.PI / 4) : [x, y], d = Math.sqrt(Math.abs(a)) + Math.sqrt(Math.abs(b)), m = Math.sqrt(r * (v ? 0.95 : 1.05)); return d > m ? null : 1.05 - (d / m) * 0.85 },
  chama: (r, v) => (x, y) => { const u = (y + r * 1.15) / (r * 2.05); if (u < 0 || u > 1) return null; const torto = Math.sin(u * 4 + v * 3) * r * 0.22 * (1 - u), w = r * 0.8 * Math.sqrt(Math.sin(Math.PI * Math.pow(u, 1.5) * 0.93 + 0.05)); const d = Math.abs(x - torto) / w; return d > 1 ? null : (1 - d * d) * (0.35 + u * 0.75) + 0.05 },
  gota: (r, v) => (x, y) => { const [a, b] = v ? gira(x, y, 0.5) : [x, y], u = (b + r * 1.1) / (r * 2); if (u < 0 || u > 1) return null; const w = r * 0.78 * Math.sqrt(Math.sin(Math.PI * Math.pow(u, 1.7) * 0.94 + 0.03)); if (Math.abs(a) > w) return null; return r > 3 && Math.hypot(a + r * 0.28, b - r * 0.15) < r * 0.24 ? 0.95 : luz(a, b, r) * 0.75 + (Math.abs(a) / w > 0.75 ? -0.15 : 0.12) },
  folha: (r, v) => (x, y) => { const [a, b] = gira(x, y, v ? 0.75 : -0.6), u = a / (r * 1.15); if (Math.abs(u) > 1) return null; const w = r * 0.55 * (1 - u * u) * (1 + u * 0.35); if (Math.abs(b) > w) return null; if (r > 3 && Math.abs(b) < 0.55) return 0.85; return b < 0 ? 0.68 - u * 0.1 : 0.32 },
  pedra: (r, v) => (x, y) => { const [a, b] = gira(x, y, v * 1.1); if (r > 2.5 ? Math.max(Math.abs(a) * 0.95 + b * 0.35, -b * 1.1 + a * 0.45, b * 1.2, -a * 0.7 - b * 0.75) > r * 0.86 : Math.hypot(a, b) > r) return null; const l = luz(x, y, r) + (a > b * 0.6 ? -0.12 : 0.1); return l > 0.72 ? 0.88 : l > 0.5 ? 0.62 : l > 0.3 ? 0.42 : 0.15 },
  poeira: (r, v) => (x, y) => { const s = v ? -1 : 1, c = [[0, 0.1, 0.72], [-0.55 * s, 0.3, 0.45], [0.5 * s, -0.2, 0.5]]; if (!c.some(([a, b, q]) => Math.hypot(x - a * r, y - b * r) <= q * r)) return null; return luz(x, y, r) * 0.7 + 0.28 },
  lasca: (r, v) => (x, y) => { const [a, b] = gira(x, y, v ? 1.1 : -0.45), w = r * 0.36; if (Math.abs(a) > r * (b > 0 ? 0.95 : 1.1) || Math.abs(b) > w) return null; return b < -w * 0.35 ? 0.9 : b > w * 0.45 ? 0.2 : 0.5 + (Math.round(a) % 3 === 0 ? -0.12 : 0.08) },
}
FORMAS.brilho = FORMAS.faisca = FORMAS.estrela
FORMAS.terra = (r, v) => FORMAS.pedra(r, v)
// alma: chama fria, clara no miolo; sombra: caco em meia-lua
FORMAS.alma = (r, v) => { const f = FORMAS.chama(r, v); return (x, y) => { const k = f(x, y); return k === null ? null : k * 0.75 + (Math.hypot(x, y - r * 0.35) < r * 0.34 ? 0.45 : 0.08) } }
FORMAS.sombra = (r, v) => (x, y) => { const [a, b] = gira(x, y, v ? 2.2 : 0.5); if (r < 2.5) return Math.abs(a) + Math.abs(b) > r ? null : 0.7; if (Math.hypot(a, b) > r || Math.hypot(a + r * 0.55, b) < r * 0.82) return null; return 0.25 + (a / r) * 0.62 }

// ---- particulas: uma linha por material; colunas = 4 tamanhos (do maior ao menor) x 2 variacoes
export const LINHAS = ["estrela", "chama", "gota", "folha", "pedra", "brilho", "poeira", "lasca", "terra", "faisca", "alma", "sombra"], RAIOS = [6.5, 5, 3.4, 1.8], C = 16
{ const t = new Tela(C * 8, C * LINHAS.length)
  LINHAS.forEach((nome, j) => RAIOS.forEach((r, i) => [0, 1].forEach((v) => pinta(t, (i * 2 + v) * C + 8, j * C + 8, 7, R[nome], FORMAS[nome](r, v)))))
  t.salva(`${OUT}/particles.png`) }

// ---- projeteis: 7 elementos x 4 quadros, voando para a direita
const D = 48
{ const t = new Tela(D * 4, D * 7)
  for (let q = 0; q < 4; q++) {
    const cx = q * D + 30, fase = q / 4 * TAU
    // recorta na celula
    const cel = (j) => ({ p: (x, y, c) => { if (x >= q * D + 1 && x < (q + 1) * D - 1 && y >= j * D + 1 && y < (j + 1) * D - 1) t.p(x, y, c) } })
    const cauda = (j, r, comp, onda, rampa, tom) => { const g = cel(j), cy = j * D + 24; for (let x = 0; x <= comp; x++) { const u = x / comp, meio = Math.sin(u * 5 + fase) * onda * u; for (let y = -r; y <= r; y++) { const w = r * (1 - u) * (0.82 + 0.3 * Math.sin(u * 11 - fase * 2)), d = Math.abs(y - meio) / Math.max(0.6, w); if (d <= 1) g.p(cx - x, Math.round(cy + y), cor(rampa, Math.max(0, tom(u, d)))) } } }
    // normal: estrela que gira dentro de um rastro dourado
    cauda(0, 7, 26, 3, R.estrela, (u, d) => (1 - u) * 0.6 * (1 - d * 0.5) + 0.12)
    pinta(cel(0), cx, 24, 15, R.estrela, (x, y) => { const [a, b] = gira(x, y, q * Math.PI / 8); const e = (s, k) => { const n = Math.sqrt(Math.abs(s)) + Math.sqrt(Math.abs(k)); return n / Math.sqrt(15) }, [c, d] = gira(a, b, Math.PI / 4), n = Math.min(e(a, b), e(c, d) * 1.25); return n > 1 ? null : 1.12 - n * 0.9 })
    // fogo: bola com labaredas
    { const g = cel(1), cy = D + 24; for (let y = -14; y <= 14; y++) for (let x = -28; x <= 12; x++) {
      // frente redonda; atras, linguas de fogo que tremem a cada quadro
      let d; if (x >= 0) d = Math.hypot(x, y) / 11; else { const lingua = [[-7, 17], [0, 27], [7, 15]].map(([c, comp], n) => { const k = comp + 3 * Math.sin(fase + n * 2.1), u = -x / k, m = c * Math.min(1, u * 1.6) + Math.sin(u * 5 + fase + n) * 1.6 * u; return u > 1 ? 9 : Math.abs(y - m) / Math.max(0.5, (11 - Math.abs(c) * 0.7 * Math.min(1, u * 2)) * Math.pow(1 - u, 0.75)) + u * 0.45 }); d = Math.min(...lingua) }
      if (d <= 1) g.p(cx + x, cy + y, cor(R.chama, Math.min(0.99, 1.2 - d * 1.12))) } }
    // agua: esfera com brilho e gotas atras
    cauda(2, 9, 24, 3, R.gota, (u, d) => 0.62 - d * 0.35 - u * 0.2)
    pinta(cel(2), cx, D * 2 + 24, 12, R.gota, (x, y) => { const a = Math.atan2(y, x), r = 10.4 + 0.9 * Math.sin(a * 3 + fase), d = Math.hypot(x, y) / r; if (d > 1) return null; if (Math.hypot(x + 3.5, y + 4) < 2.6 || Math.hypot(x - 0.5, y + 6) < 1.1) return 0.95; return d > 0.86 ? 0.22 : y > 3 && d > 0.55 && x > -4 ? 0.72 : 0.5 + luz(x, y, 11) * 0.15 })
    ;[[-19, -9, 2.6], [-24, 5, 2.2], [-15, 11, 1.8]].forEach(([x, y, r], n) => pinta(cel(2), cx + x + (q + n) % 3, D * 2 + 24 + y + (q + n) % 2, 4, R.gota, FORMAS.gota(r + 1, 0)))
    // grama: folhas em redemoinho em volta de um miolo claro
    for (let n = 0; n < 9; n++) { const a = n / 9 * TAU + fase / 2.25, d = n % 2 ? 11 : 7, x = Math.cos(a) * d, y = Math.sin(a) * d; pinta(cel(3), Math.round(cx - 3 + x), Math.round(D * 3 + 24 + y), 7, R.folha, (u, v) => { const [p, s] = gira(u, v, a + 1.9), k = p / 6.5; if (Math.abs(k) > 1) return null; const w = 3 * (1 - k * k); return Math.abs(s) > w ? null : Math.abs(s) < 0.6 ? 0.82 : s < 0 ? 0.62 : 0.3 }) }
    pinta(cel(3), cx - 3, D * 3 + 24, 5, R.folha, (x, y) => { const d = Math.hypot(x, y) / 4.6; return d > 1 ? null : 1.1 - d * 0.5 })
    ;[[-22, -6, 0], [-25, 7, 1]].forEach(([x, y, v], n) => pinta(cel(3), cx + x + (q + n) % 3, D * 3 + 24 + y, 5, R.folha, FORMAS.folha(3.6, (v + q) % 2)))
    // pedra: rocha girando com lascas atras
    pinta(cel(4), cx - 2, D * 4 + 24, 14, R.pedra, (x, y) => { const [a, b] = gira(x, y, fase / 4 * 1.57); if (!quina(a, b, 13, 5, 8)) return null; const trinca = Math.abs(a * 0.7 + b * 0.4 + Math.sin(b * 0.8) * 1.2 - 1) < 0.55 && b > -6; if (trinca) return 0.05; const f = quina(a + 2, b + 3, 8.5, 9, 6) ? 0.16 : 0, l = luz(x, y, 12) + f; return l > 0.8 ? 0.9 : l > 0.58 ? 0.66 : l > 0.34 ? 0.44 : 0.14 })
    ;[[-20, -8, 3], [-23, 4, 3.8], [-18, 11, 2.6]].forEach(([x, y, r], n) => pinta(cel(4), cx + x + (q * 2 + n) % 3, D * 4 + 24 + y, 5, R.pedra, FORMAS.pedra(r, (q + n) % 2)))
    // fantasma: orbe de miolo branco com a cauda de chama fria enrolando
    { const g = cel(5), cy = D * 5 + 24; for (let y = -15; y <= 15; y++) for (let x = -28; x <= 13; x++) {
      let d = Math.hypot(x, y) / 11.5; if (x < 0) d = Math.min(d, ...[[-8, 20], [3, 27], [9, 14]].map(([c, comp], n) => { const k = comp + 2.5 * Math.sin(fase + n * 2.4), u = -x / k, m = c * Math.min(1, u * 1.5) + Math.sin(u * 6 - fase + n) * 3.2 * u; return u > 1 ? 9 : Math.abs(y - m) / Math.max(0.5, 8.5 * Math.pow(1 - u, 0.7)) * 0.8 + 0.18 + u * 0.4 }))
      if (d <= 1) g.p(cx + x, cy + y, cor(R.alma, Math.min(0.99, Math.hypot(x - 1, y) < 5.2 ? 0.95 : 1.12 - d * 1.05))) } }
    // dark: lamina em lua crescente, com cacos ficando para tras
    { const g = cel(6), cy = D * 6 + 24, gira1 = Math.sin(fase) * 0.16; for (let y = -21; y <= 21; y++) for (let x = -24; x <= 16; x++) { const [a, b] = gira(x, y, gira1), r = Math.hypot(a + 5, b), i = Math.hypot(a + 11.5, b); if (r > 18.5 || i < 17) continue; const e = (18.5 - r) / 6.5; g.p(cx + x, cy + y, cor(R.sombra, Math.max(0.05, e < 0.16 ? 0.95 : 0.8 - e * 0.95))) } }
    ;[[-14, -8, 4], [-20, 3, 5], [-13, 10, 3.4]].forEach(([x, y, r], n) => pinta(cel(6), cx + x - (q + n) % 3 * 2, D * 6 + 24 + y, 6, R.sombra, (u, v) => { const k = Math.abs(u) / (r * 1.5) + Math.abs(v) / (r * 0.55); return k > 1 ? null : 0.75 - k * 0.5 }))
  }
  t.salva(`${OUT}/shots.png`) }

// ---- boia da pesca (12 x 16)
{ const t = new Tela(12, 16); const v = ["#6c1420", "#a82430", "#dc4444", "#f88070", "#ffd0c0"], b = ["#6c6478", "#a8a0b0", "#dcd4d8", "#f8f4f0", "#ffffff"]
  for (let y = 0; y < 11; y++) for (let x = 0; x < 11; x++) { const a = x - 5, c = y - 5, d = Math.hypot(a, c); if (d > 5.1) continue; const l = luz(a, c, 5) + 0.1; t.p(x, y + 4, d > 4.3 ? "#3c1420" : cor(c < 0.5 ? v : b, l)) }
  for (let x = 1; x < 10; x++) t.p(x, 9, "#3c1420"); t.p(3, 7, "#fff0e8"); t.p(4, 6, "#fff0e8")
  for (let y = 0; y < 4; y++) { t.p(5, y, "#d8a064"); t.p(6, y, "#7c4a2a") } t.p(5, 0, "#f4cc94")
  t.salva(`${OUT}/bobber.png`) }

// ---- ondas em volta da boia: 6 quadros de 48 x 24, anel que abre
{ const t = new Tela(48 * 6, 24)
  for (let q = 0; q < 6; q++) for (const [r0, claro] of [[5, 1], [0, 0]]) { const r = r0 + q * 3; if (r < 4) continue; for (let i = 0; i < 160; i++) { const a = i / 160 * TAU; if (acaso(Math.floor(i / 9), q, 7 + claro) < q * 0.11) continue; const x = 24 + Math.cos(a) * r, y = 12 + Math.sin(a) * r * 0.45; t.p(q * 48 + x, y, Math.sin(a) < 0 ? "#90dcff" : claro ? "#f4ffff" : "#c4f0ff") } }
  t.salva(`${OUT}/ripple.png`) }
