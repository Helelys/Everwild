// Lumons andando de verdade (PixelLab): junta os quadros de art_src/lumons/andar/<id>/<animacao>/<0..7>.png em
// art/<id>/<id>_walk_sheet.png (8 colunas de 96x80; linhas na ordem de LINHAS; pes em y 76).
// Uso: node art_src/lumons/andar.mjs <pasta do jogo> [id...]. Sem id = todos os que tem quadros.
import { readdirSync } from "node:fs"
import { Tela, abre } from "../scenery/tela.mjs"
const [, , R, ...quais] = process.argv, L = 96, A = 80, PES = 76, N = 8, LINHAS = ["side", "front", "back", "work", "sleep", "idle"], F = `${R}/art_src/lumons/andar`

/** Ultima linha com desenho de corpo (3+ pixels: faisca solta nao conta). */
const chao = (t) => { for (let y = t.h - 1; y >= 0; y--) { let n = 0; for (let x = 0; x < t.w; x++) n += t.tem(x, y); if (n >= 3) return y } return t.h - 1 }
/** Sem pixel meio transparente: borda limpa como no resto do jogo. */
const firme = (t) => { for (let i = 3; i < t.d.length; i += 4) t.d[i] = t.d[i] >= 128 ? 255 : 0; return t }

for (const id of quais.length ? quais : readdirSync(F)) { const s = new Tela(L * N, A * LINHAS.length)
  LINHAS.forEach((nome, j) => { const q = Array.from({ length: N }, (_, i) => firme(abre(`${F}/${id}/${nome}/${i}.png`))), pe = Math.max(...q.map(chao)) // um chao so' por animacao: nao treme
    q.forEach((t, i) => { const o = new Tela(L, A); o.cola(t, Math.round((L - t.w) / 2), PES - 1 - pe); s.cola(o, i * L, j * A) }) })
  s.salva(`${R}/art/${id}/${id}_walk_sheet.png`); console.log(id) }
