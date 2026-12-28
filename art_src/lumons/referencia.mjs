// Recorta o Lumon parado (1o quadro da <id>_map_sheet.png) em 80x80, para mandar ao PixelLab girar.
// Uso: node art_src/lumons/referencia.mjs <pasta do jogo> <id> <saida.png>
import { Tela, abre } from "../scenery/tela.mjs"
const [, , R, id, sai] = process.argv, s = abre(`${R}/art/${id}/${id}_map_sheet.png`), o = new Tela(80, 80)
o.cola(s.recorte(10, 0, 80, 72), 0, 4); o.salva(sai)
