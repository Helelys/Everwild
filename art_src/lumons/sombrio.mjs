// Versao Dark de um Lumon (2026-12-27): a mesma pose e a mesma pintura, com outras rampas de cor,
// contorno violeta, olhos rubros e faiscas roxas. Cada <id>_dark.mjs so' diz o que muda.
import { h2 } from "../scenery/tela.mjs"
import { mistura } from "./materiais.mjs"
const RUBRO = ["#14040e", "#6c1030", "#d8284c", "#ff6c84", "#ffe0dc"], IRIS = ["#5c0c28", "#e02c54", "#ffa0b0"]
const lum = ([r, g, b]) => (r * 0.3 + g * 0.6 + b * 0.1) / 255
/** Cor comum -> penumbra roxa (sem rampa propria em `rampas`). */
const penumbra = (c) => mistura(c, "#1a0c3a", 0.5)
/**
 * o.rampas = { material: "hex hex ..." } do escuro ao claro; o.rubro = { pose: [indices de `fiel` que sao olhos] }
 * (sem a pose: todos); o.brasas = { pose: [[x, y]...] } de onde sobem as faiscas.
 */
export function sombrio(base, o = {}) {
  const materiais = Object.fromEntries(Object.entries(base.materiais).map(([n, m]) => { const rampa = o.rampas?.[n]?.split(" ").map((c) => "#" + c) ?? m.rampa.map(penumbra), k = (rampa.length - 1) / (m.rampa.length - 1)
    return [n, { ...m, rampa, base: (m.base ?? 0) * k, luz: (m.luz ?? 1.2) * k, traco: o.contorno ?? "#34187c", linha: mistura(rampa[0], "#04020c", 0.55) }] }))
  const poses = Object.fromEntries(Object.entries(base.poses).map(([nome, p]) => [nome, { ...p,
    olhos: p.olhos?.map((e) => e.boca || e.fechado || e.fora ? e : { ...e, iris: IRIS, k: "#0c0414" }),
    fielCor: (c, i) => { if (o.rubro?.[nome] && !o.rubro[nome].includes(i)) return h2(penumbra("#" + c.slice(0, 3).map((v) => v.toString(16).padStart(2, "0")).join(""))); return h2(RUBRO[Math.min(4, Math.floor(lum(c) * 5.4))]) },
    ...(o.brasas?.[nome] ? { brasas: o.brasas[nome], fogo: p.fogo && { ...p.fogo, brasas: undefined } } : {}) }]))
  return { ...base, id: base.id + "_dark", materiais, poses, traco: "#34187c", faisca: ["#f4e0ff", "#c084ff", "#8c48e8", "#4c1ca0"] } }
