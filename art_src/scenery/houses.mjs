// A casa do jogador nos tres niveis, em pixel fino. node houses.mjs <raiz do projeto> [previa.png]
// Medidas dos desenhos antigos em dobro (porta no meio da base), com G de folga dos lados para a sombra.
import { Tela, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const R = process.argv[2], G = 12, { TOM } = P
/** Quanto o andar da porta cresceu (2026-12-27) para os personagens de 76 px. */
const E = 24
const nova = (w, h) => { const t = new Tela(w + G * 2, h); return t }
/** Hera que sobe pela quina. */
function hera(t, x, y, alt, s) { const r = sorte(s), V = ["#1b3d28", "#2b5a30", "#3f7f3c", "#5da24c", "#8cc968"]; for (let k = 0; k < alt * 1.5; k++) { const v = r(), u = x + Math.sin(v * 9 + s) * 4 * v + (r() - 0.5) * (14 - v * 9), b = y - v * alt; t.grade(u | 0, b | 0, ".cd\nbcd\nab.", { a: V[0], b: V[1], c: V[2], d: V[r() < 0.4 ? 4 : 3] }) } }
function cabana() {
  const t = nova(192, 176 + E), g = G
  t.oy = E; P.troncos(t, g + 10, g + 181, 96 - E, 168, 3); P.pontas(t, g + 4, 97 - E, 168, -1); P.pontas(t, g + 177, 97 - E, 168, 1)
  P.base(t, g + 6, g + 185, 168, 176, 5)
  P.sombraEm(t, g, g + 191, 96 - E, 12)
  P.janela(t, g + 28, 104, 34, 30, { flores: 4 }); P.janela(t, g + 130, 104, 34, 30, { flores: 9 })
  P.porta(t, g + 78, 112 - E, 36, 58 + E, TOM.tabua, { s: 6 }); P.lampiao(t, g + 118, 106); P.degrau(t, g + 68, g + 124, 169, 7)
  t.oy = 0; P.telhado(t, [g + 22, g + 168, 12], [g, g + 191, 90], TOM.telha, 7, { musgo: 0.2 }); P.chamine(t, g + 130, 0, 28, 40, 8)
  hera(t, g + 12, 172 + E, 62 + E, 2)
  t.contorno(TOM.tronco[0]); P.sombraChao(t, g - 8, g + 202, 160 + E, 184 + E); return t }
function casa() {
  const t = nova(256, 208 + E), g = G, C = TOM.reboco
  t.oy = E; P.caixa(t, g + 6, 120 - E, 244, 40 + E, (i, j) => { const k = ruido(i, j * 1.6, 9, 4); return k < 0.24 ? C[3] : k > 0.8 ? C[5] : C[4] })
  P.tabuas(t, g + 6, g + 249, 160, 194, 5); P.viga(t, g + 6, 157, 244, 5, 2)
  for (const x of [6, 82, 166, 242]) P.viga(t, g + x, 122 - E, 8, 72 + E, x)
  P.base(t, g + 4, g + 251, 194, 206, 6); P.sombraEm(t, g, g + 255, 119 - E, 14)
  P.janela(t, g + 32, 120, 32, 32, { venezianas: true, flores: 3 }); P.janela(t, g + 192, 120, 32, 32, { venezianas: true, flores: 8 })
  P.porta(t, g + 110, 140 - E, 36, 56 + E, TOM.porta, { vidro: true, s: 5 }); P.lampiao(t, g + 153, 134)
  // alpendre
  P.degrau(t, g + 88, g + 168, 196, 6); P.degrau(t, g + 82, g + 174, 202, 6)
  P.floreira(t, g + 12, 194, 66, 21); P.floreira(t, g + 178, 194, 66, 22)
  t.oy = 0; P.telhado(t, [g + 30, g + 226, 26], [g, g + 255, 114], TOM.vermelha, 11); P.chamine(t, g + 180, 2, 28, 42, 9); P.mansarda(t, g + 102, 58, 52, 36, TOM.vermelha, 3)
  P.telhado(t, [g + 92, g + 164, 116], [g + 82, g + 174, 128], TOM.telha, 13, { fiada: 6, larg: 9 }); P.sombraEm(t, g + 90, g + 166, 134, 7, 0.66)
  hera(t, g + 244, 200 + E, 60 + E, 5)
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 266, 190 + E, 216 + E); return t }
function casarao() {
  const t = nova(256, 256 + E), g = G
  P.tabuas(t, g + 10, g + 245, 98, 154, 8); t.oy = E; P.pedras(t, g + 6, g + 249, 158 - E, 240, 12); t.oy = 0; P.viga(t, g + 4, 152, 248, 7, 3, TOM.tabua)
  for (const x of [10, 238]) P.viga(t, g + x, 98, 8, 54, x)
  P.base(t, g + 4, g + 251, 240 + E, 254 + E, 7); P.sombraEm(t, g, g + 255, 98, 12); P.sombraEm(t, g + 6, g + 249, 159, 6, 0.7)
  for (const x of [32, 114, 196]) P.janela(t, g + x, 110, 28, 30, { venezianas: true, flores: x === 114 ? 0 : x })
  // sacada do meio
  P.caixa(t, g + 80, 128, 96, 20, (i, j) => j < 3 ? TOM.escura[[5, 4, 1][j]] : i % 8 < 3 ? TOM.escura[[5, 3, 1][i % 8]] : null); P.viga(t, g + 76, 146, 104, 6, 5); for (const x of [84, 168]) P.caixa(t, g + x, 152, 5, 7, (i, j) => i + j < 8 ? TOM.escura[i ? 2 : 4] : null)
  P.floreira(t, g + 98, 124, 60, 31, true)
  t.oy = E; P.janela(t, g + 26, 166, 46, 40, { flores: 12 }); P.janela(t, g + 184, 166, 46, 40, { flores: 15 })
  P.porta(t, g + 104, 178 - E, 48, 62 + E, TOM.escura, { vidro: true, dupla: true, s: 4 }); P.lampiao(t, g + 84, 170); P.lampiao(t, g + 162, 170)
  P.degrau(t, g + 92, g + 164, 240, 8); P.degrau(t, g + 84, g + 172, 248, 8)
  P.floreira(t, g + 10, 242, 70, 41); P.floreira(t, g + 176, 242, 70, 42)
  t.oy = 0; P.telhado(t, [g + 26, g + 230, 24], [g, g + 255, 92], TOM.vermelha, 15); P.chamine(t, g + 34, 4, 26, 38, 10); P.chamine(t, g + 194, 0, 26, 42, 11)
  P.mansarda(t, g + 60, 48, 48, 34, TOM.vermelha, 5); P.mansarda(t, g + 148, 48, 48, 34, TOM.vermelha, 6)
  // cata-vento
  const F = TOM.ferro; P.caixa(t, g + 127, 3, 2, 19, (i) => F[i ? 1 : 4]); t.grade(g + 116, 5, "...........kk...........\n.aa.......kddk.....bb...\n.abb.....kddk...bbbbbb..\n..abbbbbbbbbbbbbbbbbbcc.\n.abb............cccccc..\n.aa................cc...", { a: "#fff0a4", b: "#e8b848", c: "#a87028", d: F[4], k: F[1] })
  hera(t, g + 12, 248 + E, 96 + E, 7)
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 266, 238 + E, 264 + E); return t }
const cs = { cabin: cabana(), house_level1: casa(), house_level2: casarao() }
for (const [n, t] of Object.entries(cs)) t.salva(`${R}/art/farm/buildings/${n}.png`)
if (process.argv[3]) { const v = new Tela(790, 290); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); let x = 4; for (const t of Object.values(cs)) { v.cola(t, x, 286 - t.h); x += t.w + 4 } v.ampliada(3).salva(process.argv[3]) }
