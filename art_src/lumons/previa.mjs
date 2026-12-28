// Junta imagens lado a lado, ampliadas sobre verde, para conferir. Uso: node art_src/lumons/previa.mjs <saida.png> <zoom> <imagens...>
import { Tela, abre } from "../scenery/tela.mjs"
const [, , sai, z, ...f] = process.argv, t = f.map((x) => abre(x)), L = Math.max(...t.map((x) => x.w)), A = Math.max(...t.map((x) => x.h)), o = new Tela(L * t.length, A)
for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) o.p(x, y, "#57964a")
t.forEach((x, i) => o.cola(x, i * L, 0)); o.ampliada(+z).salva(sai)
