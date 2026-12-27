// Gruta das Mares em pixel fino: chao, lago e canal animados, e o pedestal.
// node grotto.mjs <raiz do projeto>. Usa o piso, a rocha e as sombras de cave.mjs (rodar antes).
// O contorno da agua e' o antigo (art/beach/grotto_*.png): as colisoes nao mudam.
import { mkdirSync } from "node:fs"
import { Tela, abre, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
import { bloco } from "./rocks.mjs"
import { celulas } from "./ground.mjs"
const R = process.argv[2], PARA = R + "/art/farm/grotto/", CV = R + "/art/farm/cave/", CENA = R + "/scenes/world/regions/tidal_grotto.tscn", S = 20270102, NF = 6
mkdirSync(PARA, { recursive: true })
const AG = ["#0a2438", "#0f3a55", "#155574", "#1d7896", "#36a5b4", "#7fdcd2", "#defaf0"], PE = ["#101626", "#26344a", "#3a4c62", "#54697e", "#7a909f", "#a9bcc4"], RX = ["#0d0f1c", "#1f2439", "#2e3550", "#414b67", "#5a6683", "#828da6"], AR = ["#4a4740", "#666052", "#7d7561", "#958b71", "#b3a784"]
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16), pont = (x, y) => B4[(y & 3) * 4 + (x & 3)]
const hex = (t, x, y) => { const i = (y * t.w + x) * 4; return "#" + [t.d[i], t.d[i + 1], t.d[i + 2]].map((v) => v.toString(16).padStart(2, "0")).join("") }
function pedra(t, x, pe, w, h, cor, s) { w = Math.round(w); h = Math.round(h); const q = new Tela(w + 6, h + 6); bloco(q, [(w + 6) / 2 | 0, h + 3, w, h], cor, s); q.contorno(cor[0]); t.cola(q, Math.round(x - w / 2 - 3), Math.round(pe - h - 3)) }
/** Tom da agua: a malha de luz balanca em circulo e fecha a volta em NF quadros. */
const agua = (x, y, d, f) => { const a = f / NF * Math.PI * 2, u = x + Math.sin(a + y * 0.09) * 3.4, v = y + Math.cos(a + x * 0.07) * 2.4, t = Math.abs(ruido(u + 400, v * 1.9 + 400, 19, S) - 0.5) + Math.abs(ruido(u + 460, v * 2.1 + 400, 10, S + 1) - 0.5) * 0.35
  let l = d < 4 ? 3 : d < 10 ? 2 : d < 22 ? (ruido(x + 300, y * 1.6 + 300, 30, S + 2) > 0.55 ? 1 : 2) : ruido(x + 300, y * 1.6 + 300, 30, S + 2) > 0.62 ? 0 : 1; return t < 0.035 ? 5 : t < 0.07 ? 4 : t < 0.12 ? Math.max(l, 3) : l }

// ------------------------------------------------------------------ lago (margem de 12 px para as pedras)
{ const v = abre(R + "/art/beach/grotto_pool.png"), M = 12, W = v.w * 2 + M * 2, H = v.h * 2 + M * 2, m = new Float32Array(W * H), r = sorte(S + 5)
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let q = 0; for (let j = -6; j <= 6; j += 2) for (let i = -6; i <= 6; i += 2) if (v.tem((x + i - M) >> 1, (y + j - M) >> 1)) q++; m[y * W + x] = q / 49 }
  const den = (x, y) => x >= 0 && y >= 0 && x < W && y < H && m[y * W + x] > 0.5, D = new Uint8Array(W * H)
  for (let y = 1; y < H; y++) for (let x = 1; x < W; x++) if (den(x, y)) D[y * W + x] = Math.min(60, D[y * W + x - 1] + 1, D[(y - 1) * W + x] + 1); for (let y = H - 2; y >= 0; y--) for (let x = W - 2; x >= 0; x--) if (den(x, y)) D[y * W + x] = Math.min(D[y * W + x], D[y * W + x + 1] + 1, D[(y + 1) * W + x] + 1)
  // pedras em volta, da mais funda para a da frente; ficam falhas para a agua lamber o chao
  const ps = [], cx = W / 2, cy = H / 2; for (let k = 0; k < 46; k++) { const a = k / 46 * 6.2832; let q = 20; while (den(Math.round(cx + Math.cos(a) * q), Math.round(cy + Math.sin(a) * q)) && q < 200) q++; const g = Math.sin(a), falha = g > 0.55 && Math.abs(Math.cos(a)) < 0.42; if (falha || acaso(k, 1, S) < 0.12) continue; ps.push([cx + Math.cos(a) * (q + 1), cy + g * (q + 1) + 8, 13 + r() * 13, 11 + r() * 11, S + k]) }
  ps.sort((a, b) => a[1] - b[1])
  for (let f = 0; f < NF; f++) { const t = new Tela(W, H), a = f / NF * 6.2832
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (den(x, y)) { const d = D[y * W + x]; let l = agua(x, y, d, f); if (!den(x, y - 2)) l = 0; else if (!den(x, y - 6)) l = Math.min(l, 1); const esp = 2 + Math.sin(a + x * 0.12) * 1.3; if (!den(x, y + Math.round(esp))) l = !den(x, y + 1) ? 6 : 5; t.p(x, y, AG[l]) }
    for (const [x, b, w, h, s] of ps) pedra(t, Math.max(w / 2 + 3, Math.min(W - w / 2 - 4, x)), Math.max(h + 3, Math.min(H - 3, b)), w, h, RX, s)
    const br = sorte(S + 6); for (let k = 0; k < 26; k++) { const x = br() * W | 0, y = br() * H | 0, q = (f + (br() * NF | 0)) % NF; if (D[y * W + x] > 9 && q < 2) { t.p(x, y, "#ffffff"); if (!q) for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) t.p(x + i, y + j, AG[5]) } }
    t.salva(PARA + `pool_${f}.png`) } }

// ------------------------------------------------------------------ canal do barco
{ const v = abre(R + "/art/beach/grotto_channel.png"), W = v.w * 2, H = v.h * 2
  for (let f = 0; f < NF; f++) { const t = new Tela(W, H), a = f / NF * 6.2832
    for (let x = 0; x < W; x++) { const b = 5 + Math.sin(x * 0.11 + a) * 2 + Math.sin(x * 0.05 - a) * 1.6 + ruido(x, 5, 9, S + 8) * 3
      for (let y = 0; y < H; y++) { if (y < b) continue; const k = y - b, d = Math.min(k * 0.7, x + 2, W - x + 1); let l = agua(x + 90, y + 200 - 0, d, f); if (k < 2) l = 6; else if (k < 4) l = 5; else if (k > 8 && k < 10 && ruido(x, f * 9 % 54, 8, S + 9) > 0.5) l = 5; if (x < 5 || x > W - 6) l = Math.min(l, 1); t.p(x, y, AG[l]) } }
    t.salva(PARA + `channel_${f}.png`) } }

// ------------------------------------------------------------------ pedestal: coluna com ondas gravadas e a perola da mare'
{ const t = new Tela(48, 72), cx = 23.5
  const caixa = (y0, y1, m, topo) => { for (let y = y0; y <= y1; y++) for (let x = Math.ceil(cx - m); x <= cx + m; x++) { const u = (x - cx) / m; let l = y < y0 + topo ? 5 : u < -0.72 ? 4 : u > 0.6 ? 1 : u > 0.25 ? 2 : 3; if (y === y1) l = 1; if (ruido(x, y, 5, S + 12) > 0.78 && l > 1) l--; t.p(x, y, PE[l]) } }
  caixa(62, 69, 22, 2); caixa(56, 61, 18, 2); caixa(30, 55, 12.5, 0); caixa(24, 29, 18, 3)
  for (let x = -12; x <= 12; x++) t.p(cx + x, 30, PE[1]); for (const [y, c] of [[37, AG[5]], [44, AG[4]], [51, AG[3]]]) for (let x = -8; x <= 8; x++) { const j = Math.round(Math.sin(x * 0.75) * 1.5); t.p(cx + x, y + j, c); t.p(cx + x, y + j + 1, PE[1]) }
  // cracas e coral no pe'
  for (const [x, y] of [[4, 66], [8, 68], [41, 65], [37, 68]]) t.grade(x - 1, y - 2, ".ab.\nabbc\n.cc.", { a: "#d8d2bc", b: "#a9a28c", c: "#6d6a62" }); t.grade(38, 47, "k..k..k\nak.a.ak\n.aabbk.\n..abk..\n..abk..\n..abk..", { a: "#e88a76", b: "#c25f58", k: "#7c3440" })
  t.contorno(PE[0])
  const o = new Tela(48, 72); for (let y = 0; y < 26; y++) for (let x = 0; x < 48; x++) { const dx = x - cx, dy = y - 13, d = Math.hypot(dx, dy); if (d > 11) continue; const n = Math.hypot(dx + 3.5, dy + 4) + (ruido(x, y, 5, S + 13) - 0.5) * 2; o.p(x, y, n < 2.6 ? "#ffffff" : n < 5 ? AG[6] : n < 8.5 ? AG[5] : n < 11.5 ? AG[4] : AG[3]) } for (let x = -7; x <= 7; x++) o.p(cx + x, 14 + Math.round(Math.sin(x * 0.6) * 2), AG[5]); o.contorno(AG[0]); t.cola(o, 0, 0)
  t.salva(PARA + "pedestal.png") }

// ------------------------------------------------------------------ chao
{ const CW = 30, CH = 22, W = CW * 32, H = CH * 32, piso = abre(CV + "floor.png"), rocha = abre(CV + "rock.png"), alto = abre(CV + "shade_top.png"), lado = abre(CV + "shade_side.png"), t = new Tela(W, H), r = sorte(S + 20)
  const muro = new Set(celulas(CENA, "Walls").map(([x, y]) => x + "," + y)), livre = (x, y) => x >= 0 && y >= 0 && x < CW && y < CH && !muro.has(x + "," + y)
  const px = 480, py = 208, lago = (x, y) => Math.hypot((x - px) / 136, (y - py) / 68), canal = (x, y) => Math.hypot(Math.max(0, Math.abs(x - 480) - 60), Math.max(0, 584 - y))
  const areia = (x, y) => Math.max(1.75 - lago(x, y) * 0.82, 1.15 - canal(x, y) / 110) + (ruido(x, y, 26, S + 21) - 0.5) * 0.5 + (ruido(x, y, 6, S + 22) - 0.5) * 0.2
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { if (!livre(x >> 5, y >> 5)) { t.p(x, y, hex(rocha, x % 256, y % 256)); continue }
    const a = areia(x, y); let c = mix(hex(piso, x % 512, y % 512), "#23566a", 0.24)
    if (a > 0.4) { const n = ruido(x, y * 2, 14, S + 23) * 0.7 + ruido(x, y, 4, S + 24) * 0.3 + Math.sin(y * 0.5 + ruido(x, y, 30, S + 25) * 9) * 0.07; let l = n < 0.34 ? 1 : n < 0.62 ? 2 : 3; if (a < 0.45) l = 0; c = mix(AR[l], "#3a5560", 0.24) }
    const molhado = Math.min(lago(x, y) * 68 - 68, canal(x, y)); if (molhado < 22 + (ruido(x, y, 12, S + 26) - 0.5) * 14) c = mix(c, "#123c50", molhado < 10 ? 0.5 : 0.32)
    const k = Math.floor((1 - (lago(x, y) - 1) / 0.95) * 4 + pont(x, y) * 0.9); if (k > 0 && lago(x, y) > 0.9) c = mix(c, "#3fc4c8", Math.min(4, k) * 0.055); t.p(x, y, c) }
  // caminho antigo de lajes: do canal ate' uma roda em volta do pedestal
  const laje = (x0, y0, w, h, s) => { const some = acaso(s, 1, S + 30); if (some < 0.1) return; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const canto = (x < 3 || x > w - 4) && (y < 3 || y > h - 4) && acaso(s, x + y, S) < 0.8, q = ruido(x0 + x, y0 + y, 9, S + 31); if (canto || q < 0.2 && some < 0.4) continue; let l = 2 + (some > 0.7 ? 1 : 0); if (y < 2 || x < 2) l++; if (y > h - 3 || x > w - 2) l = 1; if (q > 0.76) l = Math.max(1, l - 1); t.p(x0 + x, y0 + y, mix(PE[l], "#2f4a55", 0.25)); if (y === h - 1) t.p(x0 + x, y0 + y + 1, PE[0]) } }
  let n = 0; for (let y = 390; y < 572; y += 21) { const z = (n & 1) * 9; laje(446 + z + r() * 3, y, 27 + r() * 5, 18, n * 3); laje(480 + z - 4 + r() * 3, y + r() * 2, 25 + r() * 6, 18, n * 3 + 1); n++ }
  for (let k = 0; k < 14; k++) { const a = k / 14 * 6.2832; laje(480 + Math.cos(a) * 52 - 11, 348 + Math.sin(a) * 30 - 7, 21, 13, 90 + k) }
  // conchas, estrelas, algas, seixos
  const CO = [["#f0dcc8", "#c9a08a", "#7d5a58"], ["#e8c0c0", "#b87c8a", "#6c4458"], ["#dfe6e2", "#9fb3b4", "#566c78"]]
  const ok = (x, y) => { for (const [i, j] of [[0, 0], [14, 0], [0, 12], [14, 12]]) if (!livre((x + i) >> 5, (y + j) >> 5)) return false; return lago(x + 6, y + 5) > 1.22 && canal(x + 6, y + 5) > 16 && !(Math.abs(x + 6 - 480) < 46 && y > 330) && Math.hypot(x + 6 - 480, (y - 348) * 1.6) > 74 }
  for (let i = 0; i < 520; i++) { const x = 40 + r() * (W - 90) | 0, y = 70 + r() * (H - 160) | 0, q = r(), c = CO[r() * 3 | 0]; if (!ok(x, y)) continue; const a = areia(x, y) > 0.4
    if (a && q < 0.2) t.grade(x, y, ".aabb..\naabaabc\nabaabac\n.abbbc.\n..kkk..", { a: c[0], b: c[1], c: c[2], k: AR[0] })
    else if (a && q < 0.26) t.grade(x, y, "....k....\n...kak...\nkkkkabkkk\nkaaabbbck\n.kaabbck.\n.kabbbck.\n.kabkkbck\nkabk..kck\nkkk....kk", { k: "#6e2f34", a: "#f2a07a", b: "#dc6f58", c: "#a84a4a" })
    else if (q > 0.93) { for (let k = 0; k < 5; k++) { const h = 7 + r() * 9; for (let j = 0; j < h; j++) t.p(x + k * 2.4 + Math.sin(j * 0.5 + k) * 1.4, y + 8 - j, j > h - 3 ? "#5fae84" : j > h / 2 ? "#357a62" : "#1d4c48") } }
    else if (q > 0.72) pedra(t, x + 6, y + 8, 6 + r() * 8, 5 + r() * 6, RX, i + 500) }
  // cristais azuis no pe' das paredes
  const luz = []; let nc = 0; for (let cy = 2; cy < 17; cy++) for (let cx = 2; cx < 28; cx++) { if (!livre(cx, cy) || livre(cx, cy - 1) && livre(cx - 1, cy) && livre(cx + 1, cy) || acaso(cx, cy, S + 40) > 0.3 || Math.abs(cx - 14.5) < 3 && cy > 14) continue; nc++; const X = cx * 32 + 9 + acaso(cx, cy, 2) * 12, Y = cy * 32 + 27; luz.push(`${X / 2 | 0},${Y / 2 | 0}`)
    for (let y = -26; y <= 14; y++) for (let x = -34; x <= 34; x++) { const a = X + x | 0, b = Y + y | 0; if (!livre(a >> 5, b >> 5)) continue; const k = Math.floor((1 - Math.hypot(x / 34, (y - 0) / 20)) * 4 + pont(a, b) * 0.9); if (k > 0) t.p(a, b, mix(hex(t, a, b), "#49d6dc", Math.min(3, k) * 0.09)) }
    for (const [dx, h, i, w] of [[-7, 12, -0.35, 3], [6, 13, 0.32, 3], [0, 21, 0.04, 4], [11, 7, 0.45, 2]]) for (let j = 0; j < h; j++) { const l = j > h - w - 1 ? h - j - 1 : w, m = X + dx + i * j; for (let a = -l; a <= l; a++) t.p(m + a, Y - j, Math.abs(a) === l || !j ? "#123a5a" : a < -l * 0.2 ? "#c2fbf4" : a < l * 0.4 ? "#5fd4dc" : "#2b8fb0") } }
  const cobre = (s, x0, y0, vira) => { for (let y = 0; y < s.h; y++) for (let x = 0; x < s.w; x++) { const i = (y * s.w + x) * 4, X = x0 + (vira ? s.w - 1 - x : x), Y = y0 + y; if (s.d[i + 3] && t.dentro(X, Y)) t.p(X, Y, mix(hex(t, X, Y), "#0b0d18", s.d[i + 3] / 255)) } }
  for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) if (livre(x, y)) { if (!livre(x, y - 1)) cobre(alto, x * 32, y * 32); if (!livre(x - 1, y)) cobre(lado, x * 32, y * 32); if (!livre(x + 1, y)) cobre(lado, x * 32 + 32 - lado.w, y * 32, true) }
  t.salva(PARA + "ground.png"); console.log("cristais", nc, luz.join(" ")) }
