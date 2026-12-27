// Canteiro em pixel fino: 3 quadros de 32x32 (bruto, arado seco, arado molhado).
// node plots.mjs <saida.png>
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
const t = new Tela(96, 32), r = sorte(41)
const Q = [{ borda: "#684628", c: ["#8f6944", "#a37b53", "#b28a60", "#c39c72"] }, { borda: "#4a2f1d", c: ["#5f3f28", "#7d5535", "#946948", "#ab805b"] }, { borda: "#2a1c14", c: ["#3a281c", "#4f3626", "#624631", "#7a5a42"] }]
Q.forEach(({ borda, c }, q) => { const X = q * 32
  for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) {
    const canto = Math.min(x, 31 - x) + Math.min(y, 31 - y), tremor = acaso(x >> 1, y >> 1, 7 + q) < 0.35 ? 1 : 0, b = Math.min(x, y, 31 - x, 31 - y)
    if (canto < 3 || (b === 0 && tremor)) continue
    if (b <= 0 + tremor || canto < 5) { t.p(X + x, y, y > 16 ? borda : c[0]); continue }
    if (q === 0) { const n = ruido(x + 40, y * 1.4, 7, 5) * 0.7 + ruido(x, y, 3, 6) * 0.3; t.p(X + x, y, n < 0.32 ? c[0] : n < 0.62 ? c[1] : n < 0.78 ? c[2] : c[3]); continue }
    const o = Math.round((ruido(x, y >> 3, 6, 9) - 0.5) * 2.2), f = (y + o + 30) % 8 // leiras de 8 px: crista clara, encosta, sulco escuro
    t.p(X + x, y, f === 0 ? c[2] : f === 1 ? c[3] : f <= 3 ? c[2] : f <= 5 ? c[1] : f === 6 ? c[0] : borda) }
  for (let i = 0; i < (q ? 13 : 8); i++) { const x = X + 4 + (r() * 23 | 0), y = 4 + (r() * 22 | 0); t.p(x, y, c[3]); t.p(x + 1, y, c[2]); t.p(x + 1, y + 1, c[0]); t.p(x, y + 1, c[1]) } // torroes
  if (q === 2) for (let i = 0; i < 10; i++) { const x = X + 4 + (r() * 22 | 0), y = 3 + (i % 3) * 8 + (r() * 2 | 0); for (let k = 0; k < 2 + r() * 3; k++) t.p(x + k, y, "#7b9bad") } })
t.salva(process.argv[2]); if (process.argv[3]) t.ampliada(8).salva(process.argv[3])
