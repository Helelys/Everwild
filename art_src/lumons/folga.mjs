// Poe cada imagem no meio de um quadro 96x96 (folga para o movimento). Uso: node art_src/lumons/folga.mjs <entrada.png> <saida.png> [...pares]
import { Tela, abre } from "../scenery/tela.mjs"
for (let i = 2; i < process.argv.length; i += 2) { const t = abre(process.argv[i]), o = new Tela(96, 96); o.cola(t, (96 - t.w) >> 1, (96 - t.h) >> 1); o.salva(process.argv[i + 1]) }
