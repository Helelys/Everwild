// Monta as folhas de um Lumon em pixel fino: frente e costas (8 colunas x 5 linhas), retrato e SpriteFrames.
// Uso: node art_src/lumons/folha.mjs <pasta do jogo> <id> [previa.png]
import { readFileSync, writeFileSync, existsSync, copyFileSync } from "node:fs"
import { prepara, pinta, Tela, acaso } from "./pintor.mjs"
import { olho, brasa } from "./materiais.mjs"
const [, , R, id, previa] = process.argv, cfg = (await import(`./${id}.mjs`)).default, Q = cfg.quadro, D = `${R}/art/${id}`, TAU = Math.PI * 2, feitas = {}
/** Uma pose no instante `f` (0..5) do ciclo do fogo. */
function pose(nome, f) { const k = nome + f; if (feitas[k]) return feitas[k]; const c = { ...cfg, ...cfg.poses[nome] }, g = c.mapa ??= (feitas["g" + nome] ??= prepara(`${R}/art_src/pxl/${cfg.pasta}/${cfg.prefixo}${nome}.png`, c)), q = c.fogo, fase = f / 6 * TAU, m = g.margem; let onda = null
  // fogo: a chama sobe a partir de `base`; ondas: partes que balancam (baixo: penduradas, a ponta e' embaixo)
  const partes = [...(q ? [q] : []), ...(c.ondas ?? [])]
  if (partes.length) { const move = (q, x, y) => { const dentro = (x, y) => q.area((x - m) / 2, (y - m) / 2), d = q.baixo ? y - q.base : q.base - y; if (!dentro(x, y) || d < 0) return null; const p = Math.min(1, d / (q.alcance ?? 64)), a = p * p * (q.forca ?? 1); const X = x + Math.sin(y * 0.13 + fase) * 3.4 * a + Math.sin(y * 0.29 + fase * 2) * 1.2 * a, Y = y + Math.sin(x * 0.17 + y * 0.05 + fase) * 2.6 * a; return dentro(X, Y) ? [X, Y] : null }
    onda = (x, y) => { for (const q of partes) { const r = move(q, x, y); if (r) return r } return null } }
  const t = pinta(g, c, onda, 0); c.olhos?.forEach((e) => e.fora || olho(t, e)); c.brasasOlhos?.forEach((e) => brasa(t, e)); c.retoque?.(t)
  const B = q?.brasas ?? c.brasas; if (B) B.forEach(([x, y], i) => { const v = ((f + i * 1.6) % 6) / 6, X = Math.round(x + Math.sin(v * 5 + i) * 3), Y = Math.round(y - v * 26), cor = (cfg.faisca ?? ["#fff0a0", "#ffca44", "#fc7424", "#c02a20"])[Math.min(3, v * 4 | 0)]; for (const [a, b] of v < 0.5 ? [[0, 0], [1, 0], [0, 1], [1, 1]] : v < 0.8 ? [[0, 0], [0, 1]] : [[0, 0]]) if (t.dentro(X + a, Y + b) && !t.tem(X + a, Y + b)) t.p(X + a, Y + b, cor) })
  return feitas[k] = t }
/** Respira: tudo acima das patas estica `n` pixels (negativo encolhe). */
const respira = (t, n) => { if (!n) return t; const o = new Tela(t.w, t.h + Math.max(0, n)), pe = 26, H = t.h - pe; for (let y = 0; y < H + n; y++) { const s = Math.min(H - 1, Math.floor(y * H / (H + n))); t.d.copy(o.d, (o.h - t.h - n + y) * t.w * 4, s * t.w * 4, (s + 1) * t.w * 4) } t.d.copy(o.d, (o.h - pe) * t.w * 4, H * t.w * 4); return o }
const muda = (t, fn) => { const o = new Tela(t.w, t.h); for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y)) { const i = (y * t.w + x) * 4, c = fn(x, y, [t.d[i], t.d[i + 1], t.d[i + 2]]); if (c) o.p(x, y, c) } return o }
const some = (t, n) => muda(t, (x, y, c) => [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]][(y >> 1) & 3][(x >> 1) & 3] < n ? null : c)
const clarao = (t, a) => muda(t, (x, y, c) => c.map((v, k) => Math.round(v + ([255, 246, 226][k] - v) * a)))
const ANIM = [["idle", 6], ["attack", 8], ["hit", 4], ["defeat", 6], ["entrance", 6]]
function quadro(lado, anim, f) { const o = new Tela(Q, Q), v = lado === "front" ? -1 : 1; let t, dx = 0, dy = 0, corta = false
  if (anim === "idle") { t = cfg.voo ? pose(lado, f) : respira(pose(lado, f), [0, 1, 2, 2, 1, 0][f]); if (cfg.voo) dy = [0, 2, 4, 5, 4, 2][f] }
  if (anim === "attack") { const bote = lado === "front" && f > 1 && f < 6; t = pose(bote ? "attack" : lado, f % 6); if (f === 1) t = respira(t, -3); dx = [0, -3, 4, 10, 14, 10, 4, 0][f] * v + (bote ? cfg.ataqueDx * 2 : 0); dy = [0, 0, 3, -3, -1, 0, 0, 0][f] }
  if (anim === "hit") { t = pose(lado, f); if (f < 2) t = clarao(t, f ? 0.45 : 0.92); dx = -[5, 8, 3, 0][f] * v }
  if (anim === "defeat") { t = pose(lado === "front" ? "sit" : lado, f); if (f === 1) t = respira(t, -2); if (f > 3) t = some(t, f === 4 ? 7 : 12); dy = -Math.round([0, 0, 5, 16, 32, 60][f] * (cfg.afunda ?? 1)); /* afunda < 1: pose caida baixa demais para descer tudo */ corta = true }
  if (anim === "entrance") { t = pose(lado, f); if (f < 3) t = some(t, [12, 8, 4][f]); dy = [0, 0, 0, 6, 2, 0][f] }
  if (cfg.voo && anim !== "defeat") dy += cfg.voo // quem flutua fica acima do chao e so' cai ao ser derrotado
  const ox = ((Q - t.w) >> 1) + dx, oy = cfg.pes - t.h + 8 - dy; for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y) && !(corta && oy + y >= cfg.pes)) { const i = (y * t.w + x) * 4; o.p(ox + x, oy + y, [t.d[i], t.d[i + 1], t.d[i + 2]]) } return o }
for (const lado of ["front", "back"]) { const F = new Tela(Q * 8, Q * 5); ANIM.forEach(([n, q], j) => { for (let f = 0; f < q; f++) F.cola(quadro(lado, n, f), f * Q, j * Q) }); F.salva(`${D}/${id}${lado === "back" ? "_back" : ""}_sheet.png`); feitas[lado] = F
  // o SpriteFrames guarda as regioes no dobro e avisa que e' pixel fino (ver scripts/art/fine_sprite.gd)
  const arq = `${D}/${id}${lado === "back" ? "_back" : ""}_frames.tres`; const s = readFileSync(`${R}/art_src/lumons_antigos/${id}/${id}${lado === "back" ? "_back" : ""}_frames.tres`, "utf8"); writeFileSync(arq, s.replace(/Rect2\((\d+), (\d+), (\d+), (\d+)\)/g, (_, ...n) => `Rect2(${n.slice(0, 4).map((k) => k * 2).join(", ")})`).trimEnd() + `\nmetadata/fine_offset = Vector2(0, ${Q / 2 - cfg.pes})\n`) }
// quem anda no mapa (galinheiro e celeiro): a folha pronta vem de art_src/pxl/<id>_walk_fino.px.js
{ const M = `${R}/art_src/lumons/mundo/${id}_world_sheet.png`; if (existsSync(M)) { copyFileSync(M, `${D}/${id}_world_sheet.png`); const s = readFileSync(`${R}/art_src/lumons_antigos/${id}/${id}_world_frames.tres`, "utf8"), h = +s.match(/Rect2\(\d+, \d+, \d+, (\d+)\)/)[1]; writeFileSync(`${D}/${id}_world_frames.tres`, s.replace(/Rect2\((\d+), (\d+), (\d+), (\d+)\)/g, (_, ...n) => `Rect2(${n.slice(0, 4).map((k) => k * 2).join(", ")})`).trimEnd() + `\nmetadata/fine_offset = Vector2(0, ${2 - h})\n`) } }
// retrato: a pose de frente sem sobra em volta
{ const t = pose("front", 0); let x0 = t.w, y0 = t.h, x1 = 0, y1 = 0; for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y)) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y) } const w = (x1 - x0 + 2) & ~1, h = (y1 - y0 + 2) & ~1; t.recorte(x0, y0, w, h).salva(`${D}/${id}_portrait.png`); console.log(id, "retrato", w, h) }
if (previa) { const v = new Tela(Q * 8, Q * 10); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#6a8a6a"); v.cola(feitas.front, 0, 0); v.cola(feitas.back, 0, Q * 5); v.salva(previa) }
