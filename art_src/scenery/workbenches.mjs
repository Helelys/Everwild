// As 5 bancadas de trabalho em pixel fino (uma vista). Uso: node art_src/scenery/workbenches.mjs <pasta do jogo> [previa.png]
import { ruido } from "./tela.mjs"
import { CREME, F, K, M, PO, VERM, W, Z, bola, caixa, contorno, grava, lim, madeira, novo, sombra, tampo } from "./furniture_parts.mjs"
const O = {}
for (const [n, [C, B, L]] of Object.entries(PO)) O["benches/workbench_" + n] = () => { const t = novo(62, 58), x = M + 1, pedra = n !== "wood"
  // pes, prateleira de baixo e travessas de metal
  for (const q of [1, 51]) { madeira(t, x + q, 36, 9, 18, C, q, 2.8); for (const j of [37, 50]) caixa(t, x + q, j, 9, 3, (i, k) => B[[5, 3, 1][k]]) } caixa(t, x + 10, 36, 41, 6, (i, j) => C[lim(j === 5 ? 1 : 2.4)]); caixa(t, x + 10, 42, 41, 7, () => "#1c0f0c"); caixa(t, x + 10, 47, 41, 4, (i, j) => C[[5, 3, 3, 1][j]])
  if (pedra) for (const [q, k] of [[18, 3.4], [26, 4], [34, 3.2]]) { bola(t, x + q, 45, k + 1, k, C); t.p(x + q - 1, 43, L[5]) } else { for (const q of [16, 24, 32]) { bola(t, x + q, 44, 4, 3.6, W, (i, j, d) => d > 0.75 ? W[1] : d > 0.4 && d < 0.6 ? W[2] : W[5]) } }
  tampo(t, x - 1, 14, 62, 18, C, 7, 5); for (const q of [-1, 57]) caixa(t, x + q, 32, 4, 5, (i, j) => B[lim(5 - i - j / 2)]); for (const q of [4, 55]) t.p(x + q, 34, B[5])
  // projeto aberto no meio, com o canto caindo pela borda
  caixa(t, x + 20, 16, 23, 19, (i, j) => j > 16 && i > 18 - (j - 16) ? null : j === 0 || i === 0 ? CREME[5] : (i === 4 || i === 17) && j > 2 && j < 11 || (j === 3 || j === 10) && i > 3 && i < 18 ? "#6484d0" : i + j === 17 && j > 3 && j < 10 ? "#6484d0" : j === 13 && i > 3 && i < 14 ? CREME[1] : CREME[j > 15 ? 2 : 4])
  // martelo
  for (let k = 0; k < 13; k++) for (const e of [0, 1]) t.p(x + 5 + k, 27 - k * 0.5 + e, W[e ? 2 : 5]); caixa(t, x + 15, 15, 5, 9, (i, j) => Z[lim(j === 0 ? 5 : 4 - i / 1.6)])
  // morsa e a peca do material
  caixa(t, x + 47, 20, 11, 7, (i, j) => F[lim(j === 0 ? 5 : j === 6 ? 1 : 4 - i / 4)]); caixa(t, x + 45, 11, 5, 10, (i, j) => F[lim(j === 0 ? 5 : 4 - i / 2)]); caixa(t, x + 54, 11, 5, 10, (i, j) => F[lim(j === 0 ? 5 : 3 - i / 2)]); const G = n === "wood" ? W : n === "obsidian" ? B : C; caixa(t, x + 50, 6, 4, 11, (i, j) => (j === 0 && (i === 0 || i === 3)) ? null : G[lim(5 - i - j / 9)]); caixa(t, x + 56, 23, 5, 2, () => F[4])
  // serrote pendurado na frente
  caixa(t, x + 5, 38, 2, 2, () => K); if (n === "emerald" || n === "obsidian") for (const [q, y] of [[3, 12], [8, 10]]) for (let j = 0; j < 9; j++) for (let i = -2; i <= 2; i++) if (Math.abs(i) <= Math.min(j, 2)) t.p(x + q + i, y + j, (n === "emerald" ? C : B)[lim(i < 0 ? 5 : i === 0 ? 4 : 2)])
  if (n === "copper") for (const q of [2, 9]) caixa(t, x + q, 15, 8, 5, (i, j) => C[j === 0 ? 5 : lim(4.4 - i / 3 - j / 4)]); if (n === "wood") bola(t, x + 7, 17, 4, 3, VERM); if (n === "stone") bola(t, x + 7, 17, 5, 3.6, C)
  return sombra(contorno(t)) }
grava(O, process.argv[2], process.argv[3], 400)
