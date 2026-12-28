// Versao sombria da folha com passos, sem desenhar de novo: aprende a troca de cor comparando, pixel a pixel, a
// <id>_map_sheet.png com a <id>_dark_map_sheet.png (mesma silhueta) e aplica na <id>_walk_sheet.png.
// Uso: node art_src/lumons/recolore.mjs <pasta do jogo> <id...>
import { abre } from "../scenery/tela.mjs"
const [, , R, ...ids] = process.argv, VIZINHOS = 6
for (const id of ids) {
  const a = abre(`${R}/art/${id}/${id}_map_sheet.png`), b = abre(`${R}/art/${id}_dark/${id}_dark_map_sheet.png`), soma = new Map()
  if (a.w !== b.w || a.h !== b.h) throw new Error(`${id}: folhas de tamanhos diferentes`)
  for (let i = 0; i < a.d.length; i += 4) { if (a.d[i + 3] < 250 || b.d[i + 3] < 250) continue // borda meio transparente engana
    const k = (a.d[i] << 16) | (a.d[i + 1] << 8) | a.d[i + 2], s = soma.get(k) ?? [0, 0, 0, 0]
    for (let c = 0; c < 3; c++) s[c] += b.d[i + c]; s[3]++; soma.set(k, s) }
  const pares = [...soma].map(([k, s]) => ({ de: [k >> 16, (k >> 8) & 255, k & 255], para: s.slice(0, 3).map((v) => v / s[3]), n: s[3] })), feito = new Map()
  const troca = (cor) => { const k = cor.join(); if (feito.has(k)) return feito.get(k)
    const perto = pares.map((p) => ({ p, d: (p.de[0] - cor[0]) ** 2 + (p.de[1] - cor[1]) ** 2 + (p.de[2] - cor[2]) ** 2 })).sort((x, y) => x.d - y.d).slice(0, VIZINHOS)
    let t = 0; const o = [0, 0, 0]; for (const { p, d } of perto) { const w = Math.sqrt(p.n) / (d + 4); t += w; for (let c = 0; c < 3; c++) o[c] += p.para[c] * w }
    const r = o.map((v) => Math.round(v / t)); feito.set(k, r); return r }
  const f = abre(`${R}/art/${id}/${id}_walk_sheet.png`)
  for (let i = 0; i < f.d.length; i += 4) if (f.d[i + 3]) { const n = troca([f.d[i], f.d[i + 1], f.d[i + 2]]); for (let c = 0; c < 3; c++) f.d[i + c] = n[c] }
  f.salva(`${R}/art/${id}_dark/${id}_dark_walk_sheet.png`); console.log(id, pares.length, "cores aprendidas") }
