// Pecas da tela de criar personagem (2 pixels de arte por pixel da tela): paineis de canto redondo, fita do
// titulo, campos, botoes e amostras de cor. As que esticam sao cortadas em 9 partes por scripts/ui/fine_box.gd.
// Uso: node art_src/scenery/creator_ui.mjs <pasta do jogo> [previa.png]
import { Tela, mix, ruido } from "./tela.mjs"
const [, , R, previa] = process.argv, D = `${R}/art/ui/fine`, feitas = []
const salva = (n, t) => { t.salva(`${D}/${n}.png`); feitas.push([n, t]) }
/** Pinta um retangulo de cantos redondos; `c(d, x, y)` recebe a distancia ate a borda (0 = a borda). */
const redondo = (t, x0, y0, w, h, q, c) => { for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const dx = Math.max(q - x - 0.5, x + 0.5 - (w - q), 0), dy = Math.max(q - y - 0.5, y + 0.5 - (h - q), 0), d = dx && dy ? q - Math.hypot(dx, dy) : Math.min(x, y, w - 1 - x, h - 1 - y) + 0.5; if (d < 0) continue; const k = c(Math.floor(d), x, y); if (k) t.p(x0 + x, y0 + y, k) } }

// --- paineis: madeira clara em volta e papel com a beirada quente
const painel = (n, M, papel) => { const w = 80, h = 80, t = new Tela(w, h + 6); redondo(t, 0, 6, w, h, 10, () => M[0]); redondo(t, 0, 0, w, h, 10, (d, x, y) => { const cima = y < w / 2 && y <= Math.min(x, w - 1 - x), esq = x < Math.min(y, h - 1 - y), claro = cima || esq
    if (d === 0) return M[0]; if (d === 1) return claro ? M[5] : M[2]; if (d < 6) return d === 2 && claro ? M[4] : M[3]; if (d === 6) return M[2]; if (d === 7) return M[1]; return papel[Math.min(papel.length - 1, Math.floor((d - 8) / 2))] }); salva(n, t) }
const BR = ["#f0c49c", "#f4d0ac", "#f8dcbe", "#fbe6ce", "#fdeeda"]
painel("sunny_frame", ["#5a2814", "#8a3f1a", "#b4561f", "#d4702c", "#e88c44", "#f8b46c"], BR)
painel("sunny_frame_brown", ["#3f2718", "#5c3b26", "#7a5236", "#946845", "#ad8058", "#caa078"], ["#ecccac", "#f0d6ba", "#f4e0c8", "#f8e8d4", "#faeedd"])
// faixa laranja do alto, por dentro da moldura
{ const w = 48, h = 72, t = new Tela(w, h), A = ["#8a3f1a", "#b04a14", "#c65a18", "#d66a24", "#e8843c"]; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { if ((y === 0 && (x < 3 || x > w - 4)) || (y === 1 && (x < 1 || x > w - 2))) continue; t.p(x, y, y > h - 3 ? A[0] : y > h - 8 ? (y === h - 8 + 1 ? A[4] : A[3]) : y === h - 8 ? A[0] : y < 2 ? A[4] : y % 16 === 15 ? A[1] : A[2]) } salva("sunny_header", t) }
// --- fita de papel com folhas nas duas pontas
{ const w = 332, h = 72, t = new Tela(w, h), P = ["#7a4426", "#c88a58", "#e6b484", "#f6d2a8", "#fde6c6", "#fff4e0"], arco = (x) => Math.round(((x - w / 2) / (w / 2)) ** 2 * 7)
  for (const s of [-1, 1]) for (let i = 0; i < 38; i++) for (let j = 0; j < 40; j++) { const x = s < 0 ? 22 + i : w - 23 - i, y = 26 + j + Math.round((38 - i) * 0.08); if (i < 9 && Math.abs(j - 20) < 9 - i) continue; const b = j < 2 || j > 37 || (i < 11 && Math.abs(j - 20) < 11 - i) || i < 2; t.p(x, y, b ? P[0] : i > 27 ? P[1] : P[2]) }
  for (let x = 40; x < w - 40; x++) for (let j = 0; j < 48; j++) { const y = 6 + arco(x) + j, b = j < 2 || j > 45 || x < 42 || x > w - 43; t.p(x, y, b ? P[0] : j < 4 ? P[5] : j > 41 ? P[2] : x < 52 || x > w - 53 ? P[3] : ruido(x, j * 5, 24, 4) > 0.72 ? P[3] : P[4]) }
  const F = ["#23401c", "#3c6c26", "#5c9430", "#86b83c", "#c0d850"], O = ["#6a4a14", "#a87820", "#d8a830", "#f0cc50", "#fcec90"]
  const folha = (x, y, a, n, K) => { for (let j = -n; j <= n; j++) for (let i = -2; i <= n + 2; i++) { const u = i * Math.cos(a) + j * Math.sin(a), v = -i * Math.sin(a) + j * Math.cos(a); void u; void v }
    for (let py = -n - 2; py <= n + 2; py++) for (let px = -n - 2; px <= n + 2; px++) { const u = (px * Math.cos(a) + py * Math.sin(a)) / n, v = (-px * Math.sin(a) + py * Math.cos(a)) / n; if (u < 0 || u > 1) continue; const m = 0.34 * Math.sin(Math.PI * u ** 0.8) + 0.03; if (Math.abs(v) > m) continue; const b = Math.abs(v) > m - 1.5 / n; t.p(x + px, y + py, b ? K[0] : Math.abs(v) < 0.6 / n ? K[1] : v < 0 ? K[Math.abs(u * 6 % 1.6) < 0.35 ? 2 : 4] : K[Math.abs(u * 6 % 1.6) < 0.35 ? 1 : 2]) } }
  for (const [s, L] of [[-1, [[-0.5, 26, O], [-2.5, 24, F], [-1.9, 26, F], [2.6, 24, F], [-3.05, 28, F], [1.9, 20, F], [-1.2, 22, F]]], [1, [[-2.7, 22, F], [-1.1, 24, F], [-0.4, 26, F], [0.3, 24, O], [1.1, 22, F], [-1.8, 20, F]]]]) for (const [a, n, K] of L) folha(s < 0 ? 38 : w - 38, 32, a, n, K)
  salva("sunny_ribbon", t) }
// --- botoes: chapa lisa com a sombra embaixo; apertado desce
const botao = (n, K, aperta) => { const w = 32, h = 36, t = new Tela(w, h), q = aperta ? 3 : 0, b = aperta ? 2 : 5; redondo(t, 0, q, w, h - q, 6, (d, x, y) => { const f = h - q - 1 - y; if (f < b) return d === 0 ? K[0] : K[1]; if (d === 0) return K[0]; if (d === 1 && y < 6) return K[4]; return f === b ? K[2] : K[3] }); salva(n, t) }
const VE = ["#0f3a2c", "#17543c", "#1f7450", "#2a8c5c", "#58b47c"], MA = ["#3a2416", "#523420", "#6a472c", "#7d5636", "#a07850"]
botao("sunny_green", VE); botao("sunny_green_hover", [VE[0], VE[1], "#2a8c5c", "#36a26c", "#7ccc98"]); botao("sunny_green_pressed", [VE[0], VE[0], VE[1], "#1f7450", "#1f7450"], true)
botao("sunny_brown", MA); botao("sunny_brown_hover", [MA[0], MA[1], "#7d5636", "#946a44", "#bc9468"]); botao("sunny_brown_pressed", [MA[0], MA[0], MA[1], "#68452a", "#68452a"], true)
botao("sunny_off", ["#8c7862", "#a08a72", "#b09a80", "#bca88e", "#ccbaa2"])
// --- campos, caixa da previa e amostras (a amostra e' branca: o jogo tinge)
const campo = (n, K, q = 7) => { const t = new Tela(32, 32); redondo(t, 0, 0, 32, 32, q, (d, x, y) => d === 0 ? K[0] : d === 1 ? K[1] : y < 4 ? K[2] : K[3]); salva(n, t) }
campo("sunny_field", ["#b08460", "#d8b898", "#ece0d0", "#f8f2e8"]); campo("sunny_field_on", ["#b4561f", "#e88c44", "#fbeedc", "#fffaf0"]); campo("sunny_stage", ["#c8b490", "#dccaa8", "#e0d2b2", "#e8dcc0"], 12)
campo("sunny_choice", ["#6e4830", "#8f6340", "#fdf2e2", "#fff8ec"])
{ const t = new Tela(24, 24); redondo(t, 0, 0, 24, 24, 5, (d, x, y) => d === 0 ? "#6c6470" : d === 1 && y < 12 ? "#ffffff" : y > 18 ? "#cfcbd4" : "#eceaf0"); salva("swatch", t) }
{ const t = new Tela(32, 32); redondo(t, 0, 0, 32, 32, 8, (d) => d === 0 ? "#fdf2e2" : d < 3 ? "#6e4830" : d === 3 ? "#fdf2e2" : null); salva("swatch_ring", t) }
{ const seta = (n, e, c) => { const t = new Tela(16, 16); for (let i = 0; i < 7; i++) for (let k = -1.5; k <= 1.5; k += 0.5) { for (const s of [-1, 1]) { const x = e ? 5 + i : 10 - i; t.p(x + k, 8 + s * i, c); t.p(x + k, 7 + s * i, c) } } salva(n, t) }; seta("chevron_left", true, "#6e4830"); seta("chevron_right", false, "#6e4830"); seta("chevron_left_lit", true, "#d4702c"); seta("chevron_right_lit", false, "#d4702c") }
if (previa) { const v = new Tela(700, 420); let x = 6, y = 6, m = 0; for (const [, o] of feitas) { if (x + o.w > 690) { x = 6; y += m + 8; m = 0 } v.cola(o, x, y); x += o.w + 8; m = Math.max(m, o.h) } v.ampliada(2).salva(previa) }
console.log(feitas.map(([n]) => n).join(" "))
