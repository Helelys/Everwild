// Partes das salas em pixel fino: assoalho, paredes, janelas, tapetes, palha e a casca em corte.
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const { TOM } = P, lim = (k) => Math.max(1, Math.min(5, Math.round(k)))
const PALHA = ["#7a5620", "#9c7428", "#bd9238", "#d6b050", "#e8cb72", "#f6e4a0"], PISO = ["#5a3524", "#7c4c30", "#96603c", "#aa7248", "#bc8658", "#d0a070"], CLARO = ["#8a6c48", "#a88a60", "#bea078", "#ceb48c", "#dcc6a2", "#ecdcbe"], CAPA = ["#1c1218", "#35202a", "#4a2e34", "#6a4440"]
const VERM = ["#3a1018", "#6a1e28", "#8c2c32", "#a83c3e", "#c0544e", "#d8705e"]
const muda = (t, x, y, f) => { if (!t.tem(x, y)) return; const i = (y * t.w + x) * 4; for (let k = 0; k < 3; k++) t.d[i + k] = Math.max(0, Math.min(255, f(t.d[i + k], k))) }
const escurece = (t, x, y, q) => muda(t, x, y, (v, k) => v * (k === 2 ? q + (1 - q) * 0.25 : q))
/** Assoalho: tabuas deitadas de comprimentos variados, com veio, juntas e pregos. */
function assoalho(t, x0, y0, x1, y1, s, C = PISO, h = 12) { for (let y = y0; y < y1; y++) { const q = Math.floor(y / h), v = y - q * h; let x = -Math.floor(acaso(q, 1, s) * 90), n = 0
  while (x < x1) { const L = 56 + Math.floor(acaso(q, n + 3, s) * 60), tom = acaso(q, n + 90, s); for (let i = 0; i < L; i++) { const X = x + i; if (X < x0 || X >= x1) continue; const f = ruido(X + n * 50, y * 5 + q * 30, 13, s), g = ruido(X, y * 9, 6, s + 4); let l = 3 + (tom < 0.22 ? -0.8 : tom > 0.8 ? 0.7 : 0) + (f > 0.72 ? 0.6 : f < 0.26 ? -0.6 : 0) + (g > 0.8 ? 0.5 : 0); if (v === 0) l += 0.8; if (v === h - 1 || i === L - 1) l = 1; else if (v === h - 2) l -= 0.7; if ((i === 3 || i === L - 5) && (v === 3 || v === h - 5)) l = 1; t.p(X, y, C[lim(l)]) } x += L; n++ } } }
/** Janela vista de dentro. */
function janela(t, x, y, w, h, noite, cortina) { const E = TOM.escura
  P.caixa(t, x, y, w, h, (i, j) => { if (i === 0 || j === 0 || i === w - 1 || j === h - 1) return E[0]; if (i < 3 || j < 3) return E[4]; if (i > w - 4 || j > h - 4) return E[2]; const mx = w >> 1, my = h >> 1; if (i === mx || i === mx - 1) return E[i === mx ? 1 : 4]; if (j === my || j === my - 1) return E[j === my ? 1 : 4]
    const v = j / h; if (noite) { const lua = Math.hypot(i - w * 0.74, j - h * 0.3); return lua < 3 ? "#f4f0d0" : acaso(i, j, x) > 0.965 && v < 0.6 ? "#c8d4f0" : v > 0.72 + Math.sin(i * 0.2) * 0.05 ? "#16233a" : v < 0.4 ? "#1a2348" : "#24335e" }
    const morro = 0.66 + Math.sin(i * 0.17 + x) * 0.07; if (v > morro) return v > morro + 0.12 ? "#5a9c4c" : "#7cb860"; const nuvem = Math.hypot((i - w * 0.3) / 2.2, j - h * 0.3); return nuvem < 2.6 ? "#ffffff" : v < 0.32 ? "#7cc0ec" : v < 0.52 ? "#9cd4f4" : "#c4e8f8" })
  P.caixa(t, x - 3, y + h, w + 6, 4, (i, j) => E[j === 0 ? 5 : j === 3 ? 0 : 3])
  if (cortina) { for (const d of [0, 1]) for (let j = 0; j < h + 8; j++) { const L = 11 - (j > h * 0.55 && j < h * 0.75 ? 3 : 0); for (let i = 0; i < L; i++) { const X = d ? x + w + 4 - i : x - 5 + i, dobra = (i + (j > h * 0.6 ? 1 : 0)) % 4; t.p(X, y - 3 + j, i === L - 1 || i === 0 || j === h + 7 ? cortina[0] : Math.abs(j - h * 0.65) < 1.5 ? "#f0c860" : cortina[lim(dobra === 0 ? 4.4 : dobra === 1 ? 3.4 : dobra === 2 ? 2.4 : 1.6)]) } }
    P.caixa(t, x - 10, y - 6, w + 20, 4, (i, j) => i < 3 || i > w + 16 ? ["#fff0a4", "#e8b848", "#b87e30", "#5a3418"][j] : TOM.escura[[5, 4, 2, 0][j]]) } }
/** Faixa de sol no piso, caindo da janela. */
function sol(t, x, y0, w, n, y1) { for (let k = 0; k < n; k++) for (let i = 0; i < w; i++) { const X = Math.round(x + i - k * 0.32), Y = y0 + k; if (Y >= y1) return; if (Math.abs(i - w / 2) < 2) continue; const borda = Math.min(i, w - 1 - i) < 3 || k > n - 8; if (borda && (X + Y) & 1) continue; muda(t, X, Y, (v, c) => v + [26, 22, 8][c] * (1 - k / n * 0.45)) } }
/** Casca da sala: paredes em corte, piso com sombra, vaos. `dentro` = [x0, topo, x1, piso, fim]. */
function casca(t, [x0, y0, x1, yp, y1], piso, parede, vaos = []) { const B = 10
  P.caixa(t, x0 - B, y0 - B + 2, x1 - x0 + B * 2, y1 - y0 + B * 2 - 2, (i, j) => { const w = x1 - x0 + B * 2 - 1, h = y1 - y0 + B * 2 - 3, b = Math.min(i, j, w - i, h - j); return CAPA[b === 0 ? 0 : b === 1 ? 3 : b < 8 ? (acaso((i + j) >> 3, b >> 2, 4) < 0.18 ? 1 : 2) : b === 8 ? 1 : 0] })
  for (const [a, b, c, d, lado] of vaos) { if (lado === "baixo") { P.caixa(t, a - B, b, c - a + B * 2, d - b, (i, j) => { const e = Math.min(i, c - a + B * 2 - 1 - i); return CAPA[e === 0 ? 0 : e === 1 ? 3 : e < 8 ? 2 : 0] }) } else P.caixa(t, a, b - B, c - a, d - b + B * 2, (i, j) => { const e = Math.min(j, d - b + B * 2 - 1 - j); return CAPA[e === 0 ? 0 : e === 1 ? 3 : e < 8 ? 2 : 0] }) }
  piso(x0, yp, x1, y1); for (const [a, b, c, d] of vaos) piso(a, b, c, d)
  parede(x0, y0, x1, yp)
  for (let y = yp; y < yp + 12; y++) for (let x = x0; x < x1; x++) escurece(t, x, y, y < yp + 4 ? 0.6 : y < yp + 8 ? 0.76 : 0.9) // sombra da parede no piso
  for (let y = yp; y < y1; y++) for (let k = 0; k < 6; k++) { if (!vaos.some((v) => v[4] !== "baixo" && y >= v[1] && y < v[3])) { escurece(t, x0 + k, y, k < 3 ? 0.78 : 0.9); escurece(t, x1 - 1 - k, y, k < 3 ? 0.78 : 0.9) } }
  for (const [a, b, c, d, lado] of vaos) if (lado === "baixo") for (let y = b; y < d; y++) for (let x = a; x < c; x++) escurece(t, x, y, 1 - (y - b) / (d - b) * 0.6); else for (let x = a; x < c; x++) for (let k = 0; k < 6; k++) escurece(t, x, b + k, k < 3 ? 0.62 : 0.82) }
/** Parede de casa: papel listrado em cima, lambri em baixo. */
function papel(t, x0, y0, x1, y1, [a, b, c, flor], s, azulejo) { const L = y1 - 28
  for (let y = y0; y < L; y++) for (let x = x0; x < x1; x++) { const m = (x - x0) % 24, n = (y - y0) % 24; let k = m < 12 ? a : b; if (m === 0 || m === 12) k = c
    if (azulejo) { const u = (x - x0) % 16, v = (y - y0) % 16, q = (x - x0 >> 4) + (y - y0 >> 4); k = u === 0 || v === 0 ? c : u === 1 || v === 1 ? "#ffffff" : a; const d = Math.abs(u - 8) + Math.abs(v - 8); if (q % 4 === 0 && d < 5) k = d === 4 ? flor[1] : d < 2 ? flor[2] : flor[0] } t.p(x, y, k) }
  if (!azulejo) for (let y = y0 + 9; y < L - 6; y += 17) for (let x = x0 + 5 + ((y - y0 - 9) / 17 & 1) * 12; x < x1 - 4; x += 24) t.grade(x - 2, y - 2, ".aa..\naba..\n.aa.c\n..cc.\n..c..", { a: flor[0], b: flor[1], c: flor[2] })
  P.tabuas(t, x0, x1 - 1, L + 5, y1 - 4, s, TOM.tabua, 10); P.viga(t, x0, L, x1 - x0, 6, s); P.viga(t, x0, y1 - 5, x1 - x0, 5, s + 1); P.viga(t, x0, y0, x1 - x0, 8, s + 2); P.sombraEm(t, x0, x1, y0 + 8, 6, 0.8) }
const quadro = (t, x, y, w, h, f) => { const O = ["#5a3418", "#b87e30", "#e8b848", "#fff0a4"]; P.caixa(t, x, y, w, h, (i, j) => { const b = Math.min(i, j, w - 1 - i, h - 1 - j); return b === 0 ? O[0] : b === 1 ? O[i + j < (w + h) / 2 ? 3 : 1] : b === 2 ? O[i + j < (w + h) / 2 ? 2 : 0] : f((i - 3) / (w - 6), (j - 3) / (h - 6), i, j) }); for (let i = 1; i <= w; i++) escurece(t, x + i, y + h, 0.7) }
const paisagem = (u, v) => Math.hypot(u - 0.78, v - 0.25) < 0.11 ? "#fff0a4" : v > 0.72 ? "#4f8f46" : v > 0.55 + Math.sin(u * 7) * 0.08 ? "#7cb860" : v < 0.3 ? "#8cc8ec" : "#c0e4f4"
/** Tapete com franja. */
function tapete(t, x, y, w, h, C, estilo) { P.caixa(t, x, y, w, h, (i, j) => { const b = Math.min(i, j, w - 1 - i, h - 1 - j); if (b === 0) return C[0]; if (b < 4) return C[2]; if (b < 6) return C[5]; if (b === 6) return C[1]; if (b < 13) return (i + j) % 8 < 2 && b > 8 && b < 11 ? C[5] : C[2]; if (b < 15) return C[5]
    if (estilo === "liso") return ((i >> 1) + (j >> 1)) % 5 === 0 ? C[4] : C[3]; const u = ((i - w / 2) % 40 + 60) % 40 - 20, v = j - h / 2, d = Math.abs(u) * 0.7 + Math.abs(v); return d < 3 ? C[5] : d < 5 ? C[1] : d < 9 ? C[4] : d < 11 ? C[5] : (i + (j & 1)) % 4 === 0 ? C[2] : C[3] })
  for (let j = 1; j < h - 1; j += 3) for (let k = 1; k < 5; k++) { t.p(x - k, y + j, k < 4 ? "#f4e8cc" : "#b8a484"); t.p(x + w - 1 + k, y + j, k < 4 ? "#e4d4b0" : "#a08c6c") } for (let i = 0; i < w; i++) { escurece(t, x + i, y + h, 0.7); escurece(t, x + i + 1, y + h + 1, 0.85) } }
/** Tapete redondo trancado. */
function redondo(t, cx, cy, rx, ry, C) { for (let j = -ry - 2; j <= ry + 2; j++) for (let i = -rx - 2; i <= rx + 2; i++) { const d = Math.hypot(i / rx, j / ry); if (d > 1) { if (d < 1.06 && j > 0) escurece(t, cx + i, cy + j, 0.74); continue } const an = Math.floor(d * 7), g = Math.floor(Math.atan2(j / ry, i / rx) * (an + 2) * 4), l = [3, 4, 2, 5, 3, 4, 2][Math.min(6, an)]; t.p(cx + i, cy + j, d > 0.965 ? C[0] : C[lim(l + (g % 3 === 0 ? -1 : 0))]) } }
/** Cama de palha. */
function palha(t, cx, cy, rx, ry, s) { const r = sorte(s), dentro = (x, y, f = 1) => ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < f
  for (let y = cy - ry - 4; y <= cy + ry + 5; y++) for (let x = cx - rx - 5; x <= cx + rx + 5; x++) { const b = 1 + (ruido(x, y, 5, s) - 0.5) * 0.2; if (dentro(x, y, b)) t.p(x, y, PALHA[lim(2.7 + (ruido(x, y * 1.6, 9, s + 1) - 0.5) * 2 - (y - cy) / ry * 0.6)]); else if (dentro(x - 1, y - 3, b)) escurece(t, x, y, 0.66) }
  for (let i = 0; i < rx * ry * 0.26; i++) { const a = r() * 6.28, d = Math.sqrt(r()) * 1.02, x = cx + Math.cos(a) * d * rx, y = cy + Math.sin(a) * d * ry, an = (r() - 0.5) * 2.2, L = 4 + r() * 5, l = lim(3.4 + (r() - 0.5) * 3.4 - Math.sin(a) * d * 0.9); for (let k = 0; k < L; k++) { const X = x + Math.cos(an) * k, Y = y + Math.sin(an) * k * 0.6; t.p(X, Y, PALHA[l]); if (l > 3) t.p(X, Y + 1, PALHA[l - 2]) } } }
const fiapos = (t, x0, y0, x1, y1, n, s) => { const r = sorte(s); for (let i = 0; i < n; i++) { const x = x0 + r() * (x1 - x0), y = y0 + r() * (y1 - y0), a = (r() - 0.5) * 2.4; for (let k = 0; k < 4 + r() * 3; k++) { const X = Math.round(x + Math.cos(a) * k), Y = Math.round(y + Math.sin(a) * k * 0.6); t.p(X, Y, PALHA[k < 2 ? 4 : 3]); if (!(k & 1)) escurece(t, X, Y + 1, 0.8) } } }
const CORT = ["#4c1428", "#7a2038", "#9c2c44", "#bc3e52", "#d85c68", "#f08c8c"], AZUL = ["#2c3468", "#43509a", "#5a6cba", "#7a8cd4", "#a0b0ea", "#f2ead2"], VERMT = ["#4c1428", "#7a2038", "#9c2c44", "#b43a50", "#cc5460", "#f0cc7c"], OURO = ["#7a4a20", "#a8682c", "#c88a40", "#dca858", "#ecc47c", "#fff0c4"]
export { PALHA, VERM, muda, escurece, assoalho, janela, sol, casca, papel, quadro, paisagem, tapete, redondo, palha, fiapos, PISO, CLARO, CAPA, lim, TOM, AZUL, VERMT, OURO, CORT }
