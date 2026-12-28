// Protagonista no estilo novo: 4 penteados x 8 roupas (2 do criador e 6 do atelie), com cores trocaveis.
// Cada grupo (pele, cabelo, camiseta, calca/saia) tem 5 tons so' dele, trocados um a um.
import { Tela, Quadro, W, H, tons, g, caixa, perna, sapato, tronco, bracos, saia, casaco, faixa, pescoco, rosto, solto, nuca } from "./base.mjs"
import * as C from "./cabelos.mjs"
import { folhaGolpes } from "./golpes.mjs"
import { barraDobrada, costas, lado, folha } from "./vistas.mjs"

const pele = (S, s, t, T, M) => ({ S, s, t, T, M }), cab5 = (K, a, b, c, d) => ({ K, a, b, c, d })
/** Mesma ordem e nomes de PlayerLook.OPTIONS (os saves guardam o indice). */
export const OPCOES = {
  skin: { Clara: pele("#efb484", "#d98f69", "#b7645a", "#7d3f49", "#96504f"), "Morena clara": pele("#dda06f", "#c17d59", "#9c5850", "#673543", "#844644"), Morena: pele("#c58458", "#a66549", "#7f4641", "#52293a", "#6b3538"), Escura: pele("#a06b50", "#825042", "#613739", "#3d2230", "#4f2831"), Retinta: pele("#7d4f42", "#623a38", "#472833", "#2c1a2a", "#3a1f2c") },
  hair: { Castanho: cab5("#2a1524", "#3b1f2c", "#6a3231", "#944936", "#bd6d42"), Preto: cab5("#14111d", "#1f1b2b", "#2e2a3c", "#433f54", "#625f74"), Loiro: cab5("#5f3b2c", "#94683a", "#bf9450", "#dbb972", "#f0dca4"), Ruivo: cab5("#5a2826", "#8f452d", "#bd6a38", "#db9050", "#efb878"), Grisalho: cab5("#454a5e", "#6b7186", "#949bab", "#b8bec8", "#dadddd"), Rosa: cab5("#4d2140", "#7d3557", "#a94f70", "#cc7089", "#e59aa4"), Azul: cab5("#1f2a4a", "#304a73", "#466a92", "#6690ae", "#94b6c4"), Roxo: cab5("#2f2247", "#4b3766", "#6a5187", "#8b71a3", "#b19bbd") },
  shirt: { Vermelha: tons("#ad4c44"), Verde: tons("#5f8560"), Amarela: tons("#cf9f4c"), Azul: tons("#5d7f9c"), Branca: tons("#d9d2c4", 0.5), Rosa: tons("#c27a88"), Laranja: tons("#c98148"), Roxa: tons("#7f6699") },
  pants: { Jeans: tons("#506c86"), Marrom: tons("#7d5c48"), Verde: tons("#557258"), Cinza: tons("#838a96"), Grafite: tons("#4c5264"), Vermelha: tons("#94474a"), Roxa: tons("#6a5583") },
}
export const PENTEADOS = ["spiky", "long", "bun", "ponytail"], CORPOS = ["overall", "skirt"]
const COURO = tons("#8a5a3e"), OURO = tons("#cf9f4c"), LINHO = tons("#d9d2c4", 0.5), TINTA = tons("#4a4659")
const pele5 = (P) => [0, P.T, P.t, P.s, P.S, P.S], pano = (R) => ({ 1: R[1], 2: R[2], 3: R[3], 4: R[4], 5: R[5] })
const linha = (t, x0, x1, y, c) => { for (let x = x0; x <= x1; x++) t.p(x, y, c) }
/** Tom com a luz sempre da esquerda, mesmo no quadro espelhado. */
const luz = (t, R, x, x0, x1) => { let u = (x - x0) / Math.max(1, x1 - x0); if (t.esp) u = 1 - u; return R[u < 0.36 ? 4 : u < 0.74 ? 3 : 2] }
const cinto = (t, y, w, R, fivela) => { for (let x = 32 - w; x < 32 + w; x++) { const u = (x - 32 + w) / (2 * w); t.p(x, y, R[u < 0.35 ? 4 : u < 0.7 ? 3 : 2]); t.p(x, y + 1, R[u < 0.5 ? 2 : 1]) } if (fivela) { caixa(t, 30, y, 4, 2, fivela[4]); t.p(31, y, fivela[5]); t.p(33, y + 1, fivela[2]) } }
const tricoFrente = (t, J, M) => { for (const [j, R] of [[38, LINHO], [39, LINHO], [41, M], [43, LINHO]]) for (let x = 25; x < 39; x++) t.p(x, j, (x + (j === 39 ? 1 : 0)) % (j === 41 ? 2 : 3) ? R[x < 32 ? 4 : 3] : J[2]); linha(t, 25, 38, 54, J[1]) }
const ponchoFrente = (t, J, M) => { for (let j = 33; j < 53; j++) { const w = Math.min(13, 8 + Math.round((j - 33) * 0.7)) - Math.max(0, j - 46) * 2; if (w > 0) { const f = j === 40 || j === 41 ? M : j === 43 ? OURO : J; faixa(t, j, 32 - w, 31 + w, f, j - 33, { a: 0.4, b: 0.75 }); t.p(32 - w, j, f[2]); t.p(31 + w, j, f[1]) } } }
const ponchoLado = (t, a, b, J, M) => { for (let j = 33; j < 52; j++) { const v = Math.max(0, j - 44), x0 = a - Math.min(3, 1 + Math.round((j - 33) * 0.4)) + Math.round(v * 0.5), x1 = b + Math.min(4, Math.round((j - 33) * 0.5)) - Math.round(v * 0.7), R = j === 40 || j === 41 ? M : j === 43 ? OURO : J; for (let x = x0; x <= x1; x++) t.p(x, j, luz(t, R, x + (j % 9 < 4 ? 0 : 1), x0, x1)); t.p(x0, j, R[2]); t.p(x1, j, R[2]) } }
/** Roupas do atelie (2026-12-27): `f` pinta a frente, da perna a gola; `v` completa a ficha das costas e do perfil.
 *  J = cor da peca de cima, M = cor da peca de baixo. Ids na mesma ordem de PlayerLook.BODY_IDS. */
export const NOVOS = {
  jacket: { f(t, J, M, P) { perna(t, 55, M); sapato(t, 74, COURO); barraDobrada(t, M); tronco(t, 32, 54, 7, LINHO); cinto(t, 54, 7, COURO, OURO); casaco(t, 32, 53, 7, 3, J); bracos(t, 32, 7, J, P, { larg: 5, punho: J }); caixa(t, 25, 47, 3, 1, J[1]); caixa(t, 36, 47, 3, 1, J[1]); caixa(t, 25, 53, 4, 1, J[1]); caixa(t, 35, 53, 4, 1, J[1]) },
    gola(t, J) { g(t, 26, 31, "554....332\n.544..332.\n..54..32..", pano(J)) }, v: (J, M, P) => ({ M, pe: [74, COURO], dobra: 1, manga: 22, punho: J, roupa: "jaleco", V: LINHO, gola: J, fimA: 55 }) },
  dress: { f(t, J, M, P) { perna(t, 66, pele5(P), { liso: 1 }); sapato(t, 78, COURO); tronco(t, 32, 54, 7, J, { acintura: t.colo ? 0 : 1 }); bracos(t, 32, 7, J, P, { larg: 4, manga: 8 }); saia(t, 53, 70, 7, 11, J, { pregas: 6, barra: M, barraN: 2 }); cinto(t, 52, 6, M); for (const y of [38, 42, 46]) t.p(32, y, LINHO[4]) },
    gola(t) { g(t, 26, 31, ".555..444.\n.5444.4333\n..44...33.", pano(LINHO)) }, v: (J, M, P) => ({ larg: 4, M: pele5(P), pe: [78, COURO], perna0: 66, manga: 8, roupa: "tunica", S: J, barra: M, fimS: 70, wS: 11, cinto: [M, 0] }) },
  sweater: { f(t, J, M, P) { perna(t, 55, M); sapato(t, 78, TINTA, { sola: [LINHO[4], LINHO[3]] }); tronco(t, 32, 54, 7, J); tricoFrente(t, J, M); bracos(t, 32, 7, J, P, { larg: 5, punho: J }) },
    gola(t, J) { faixa(t, 30, 27, 36, J, 2); faixa(t, 31, 27, 36, J, 3); linha(t, 28, 35, 32, J[2]) }, v: (J, M, P) => ({ M, pe: [78, TINTA], manga: 22, punho: J, roupa: "sueter",
      nasCostas(t) { tricoFrente(t, J, M) }, cabecaCostas(t, y) { faixa(t, y + 22, 27, 36, J, 2); faixa(t, y + 23, 27, 36, J, 3) },
      ladoCorpo(t, y, a, b) { for (const [j, R] of [[38, LINHO], [39, LINHO], [41, M], [43, LINHO]]) for (let x = a; x <= b; x++) t.p(x, j, (x + (j === 39 ? 1 : 0)) % (j === 41 ? 2 : 3) ? R[3] : J[2]); linha(t, a, b, 54, J[1]) }, ladoCabeca(t, y) { for (const j of [22, 23]) for (let x = 27; x < 36; x++) t.p(x, y + j, luz(t, J, x, 27, 35)) } }) },
  vest: { f(t, J, M, P) { perna(t, 55, M, { liso: 1 }); sapato(t, 79, TINTA); tronco(t, 32, 54, 7, LINHO); bracos(t, 32, 7, LINHO, P, { larg: 5, manga: 14 }); casaco(t, 33, 55, 7, 1, J); for (let j = 33; j < 41; j++) { const w = Math.round((41 - j) * 0.5); for (let x = 32 - w; x < 32 + w; x++) t.p(x, j, LINHO[x < 32 ? 4 : 3]) } for (const j of [44, 48, 52]) t.p(33, j, OURO[5]); caixa(t, 26, 48, 3, 1, J[1]); caixa(t, 26, 49, 1, 1, OURO[4]) },
    gola(t, J, M) { g(t, 27, 31, "555....444\n.544..433.", pano(LINHO)); g(t, 30, 32, "4433\n.43.\n4433\n4432\n.43.", pano(M)) }, v: (J, M, P) => ({ J: LINHO, colete: J, M, pe: [79, TINTA], manga: 14, roupa: "colete" }) },
  coat: { f(t, J, M, P) { perna(t, 55, M); sapato(t, 71, COURO); tronco(t, 32, 54, 7, LINHO); cinto(t, 54, 5, COURO, OURO); casaco(t, 32, 73, 7, 3, J, { borda: OURO, abreEm: 54, abre: 0.17, barra: OURO }); bracos(t, 32, 7, J, P, { larg: 5, punho: OURO }) },
    gola(t, J) { g(t, 25, 31, "554......332\n.5544..3322.\n..554..332..", pano(J)) }, v: (J, M, P) => ({ M, pe: [71, COURO], manga: 22, punho: OURO, roupa: "casacao", V: LINHO, fimA: 73 }) },
  poncho: { f(t, J, M, P) { perna(t, 55, M); sapato(t, 73, COURO); tronco(t, 32, 54, 7, LINHO); cinto(t, 54, 7, COURO, OURO); bracos(t, 32, 7, LINHO, P, { larg: 5, manga: 14 }); if (t.fimBraco) { t.fimBraco(); t.fimBraco = null } ponchoFrente(t, J, M) },
    gola(t, J) { g(t, 27, 31, "544..4332\n.544433.\n...32...", pano(J)) }, v: (J, M, P) => ({ J: LINHO, M, pe: [73, COURO], manga: 14, roupa: "tunica", nasCostas(t) { ponchoFrente(t, J, M) }, ladoCorpo(t, y, a, b) { if (t.semBraco) ponchoLado(t, a, b, J, M) }, ladoFim(t, y, a, b) { ponchoLado(t, a, b, J, M) } }) },
}
const TODOS = [...CORPOS, ...Object.keys(NOVOS)]
/** Cabelo do modelo aprovado (estilo_novo.px.js). */
const ESPETADO = `
  ...........K...........
  ........KK.KbK..K......
  .......KbbKbcbKKbK.....
  .....KKbccccbbbbbbK....
  ....KbccddccbbbbbbaK.K.
  ...KbcdddccbbbbbbbaaKK.
  ..KbcdddccbbcbbbbbbaaK.
  ..KbcddccbbccbbabbbaaaK
  KKKbccccbbccbbbabbbaaaK
  .KbbccbbabcbbbabbabaaaK
  ..KbcbbaabbbbbaabbabaaK
  ..KbcbaabbbbaaabbbaaaaK
  .KbbbaabbaSbbaaSbbaaaKK
  KbbbaaSSSSSSSSSSsaabaaK`
const RABO_ATRAS = `
  .KKK..
  KcbbK.
  KcbbbK
  KdcbbK
  KdcbaK
  KccbaK
  KccbaK
  KcbbaK
  KcbbaK
  KcbbaK
  KcbaaK
  .KcbaK
  .KcbaK
  .KbaK.
  ..KaK.
  ..KK..`
export function cabecaFrente(t, y, pente, P, L) {
  const pal = { ...P, ...L }
  if (pente === "ponytail") { g(t, 42, y + 8, RABO_ATRAS, L); g(t, 41, y + 9, "45\n34\n23", { 5: OURO[5], 4: OURO[4], 3: OURO[3], 2: OURO[2] }) }
  rosto(t, y, P, L, { olho: "#4b6272" })
  if (pente === "spiky") g(t, 21, y, ESPETADO, pal, 23)
  if (pente === "long") { g(t, 21, y + 1, C.FRANJA, pal, 23); solto(t, y, L, 33, { onda: 0.5 }); nuca(t, y, L) }
  if (pente === "bun") { g(t, 21, y - 4, C.COQUE, L, 23); g(t, 21, y + 1, C.LADO, pal, 23); g(t, 28, y + 1, "45444332", OURO) }
  if (pente === "ponytail") g(t, 21, y + 1, C.MEIO, pal, 23)
}
export function frente(corpo, pente, cores, pose) {
  const t = new Quadro(pose), { skin: P, hair: L, shirt: J, pants: M } = cores, y = 8, vest = corpo === "skirt"
  if (NOVOS[corpo]) { NOVOS[corpo].f(t, J, M, P); pescoco(t, y + 21, P); NOVOS[corpo].gola(t, J, M); cabecaFrente(t, y, pente, P, L); if (t.fimBraco) t.fimBraco(); return t.plano() }
  perna(t, vest ? 66 : 55, vest ? [0, P.T, P.t, P.s, P.S, P.S] : M, vest ? { liso: 1 } : {}); sapato(t, 74, COURO)
  if (!vest) barraDobrada(t, M)
  tronco(t, 32, 54, 7, J, { acintura: vest && !t.colo ? 1 : 0 })
  bracos(t, 32, 7, J, P, { larg: vest ? 4 : 5, manga: 10 })
  if (vest) saia(t, 53, 69, 7, 10, M, { pregas: 5 })
  const f = (x0, x1, y0, y1) => { for (let j = y0; j <= y1; j++) for (let x = x0; x <= x1; x++) { const u = (x - x0) / (x1 - x0), d = j % 9 < 4 ? 0 : 0.09; t.p(x, j, M[u < 0.42 + d ? 4 : u < 0.8 ? 3 : 2]) } }
  f(26, 37, 40, vest ? 53 : 55); caixa(t, 26, 33, 2, 7, M[4]); caixa(t, 36, 33, 2, 7, M[2]); caixa(t, 26, 40, 12, 1, M[5]); caixa(t, 34, 40, 4, 1, M[3])
  t.p(27, 41, OURO[5]); t.p(36, 41, OURO[4])
  caixa(t, 29, 44, 6, 1, M[1]); caixa(t, 29, 45, 6, 4, M[3]); caixa(t, 29, 49, 6, 1, M[2])
  if (!vest) { caixa(t, 25, 54, 14, 1, M[1]); caixa(t, 25, 57, 3, 1, M[1]); caixa(t, 36, 57, 3, 1, M[1]) } else caixa(t, 25, 53, 14, 1, M[1])
  // gola da camiseta
  pescoco(t, y + 21, P); g(t, 27, 32, "44.SSt.32\n.443.332.\n..43332..".replace(/S|t/g, "."), J)
  cabecaFrente(t, y, pente, P, L)
  if (t.fimBraco) t.fimBraco(); return t.plano()
}
export const cores = (s = 0, h = 0, c = 0, p = 0) => ({ skin: Object.values(OPCOES.skin)[s], hair: Object.values(OPCOES.hair)[h], shirt: Object.values(OPCOES.shirt)[c], pants: Object.values(OPCOES.pants)[p] })

/** Ficha para as costas e o perfil de vistas.mjs, com as medidas da frente. */
export function ficha(corpo, pente, c) { const v = corpo === "skirt", P = c.skin
  if (NOVOS[corpo]) return { P, L: c.hair, olho: "#4b6272", y: 8, o: 32, c: 54, w: 7, wl: 6, larg: 5, J: c.shirt, cab: pente === "long" ? "solto" : pente, fimC: pente === "long" ? 30 : 0, topo: ESPETADO, ...NOVOS[corpo].v(c.shirt, c.pants, P) }
  return { P, L: c.hair, olho: "#4b6272", y: 8, o: 32, c: 54, w: 7, wl: 6, larg: v ? 4 : 5, J: c.shirt, B: c.pants, M: v ? [0, P.T, P.t, P.s, P.S, P.S] : c.pants, pe: [74, COURO], manga: 10, roupa: "macacao", dobra: !v, perna0: v ? 66 : 55,
    ...(v ? { S: c.pants, fimS: 69, wS: 10 } : {}), cab: pente === "long" ? "solto" : pente, fimC: pente === "long" ? 30 : 0, topo: ESPETADO } }
export const andar = (corpo, pente, c) => folha(ficha(corpo, pente, c), (_, pose) => frente(corpo, pente, c, pose))
if (process.argv[2] && process.argv[1].endsWith("protagonista.mjs")) {
  const saida = process.argv[2], z = +(process.env.ZOOM || 7), folha = (lista, col, zoom, arq) => { const v = new Tela(W * col, H * Math.ceil(lista.length / col)); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#ece7da"); lista.forEach((o, i) => v.cola(o, i % col * W, (i / col | 0) * H)); v.ampliada(zoom).salva(`${saida}/${arq}.png`) }
  folha((process.env.NOVAS ? Object.keys(NOVOS) : CORPOS).flatMap((c) => PENTEADOS.map((p) => frente(c, p, cores()))), 4, z, "protagonista")
  const mix = [[1, 1, 1, 1], [2, 4, 3, 4], [3, 1, 2, 2], [4, 1, 4, 0], [0, 2, 7, 6], [4, 2, 6, 3], [0, 3, 1, 1], [2, 6, 5, 5], [1, 5, 4, 4], [3, 7, 2, 0], [0, 4, 3, 5], [4, 4, 0, 2], [0, 1, 6, 4], [1, 2, 0, 1], [2, 1, 4, 6], [3, 3, 1, 3]]
  folha(mix.map((m, i) => frente(CORPOS[(i >> 2) % 2], PENTEADOS[i % 4], cores(...m))), 8, 4, "protagonista_cores")
  // conferencia: trocar as cores exatas da folha padrao tem que dar o mesmo que desenhar com elas
  const lista = (c) => ["skin", "hair", "shirt", "pants"].flatMap((k) => Object.values(c[k]).filter((v) => typeof v === "string")), de = lista(cores()), hex = (d, i) => "#" + [0, 1, 2].map((k) => d[i + k].toString(16).padStart(2, "0")).join("")
  console.log("tons:", de.length, "repetidos:", de.length - new Set(de).size); let ruins = 0
  for (const m of mix) for (const c of TODOS) for (const p of PENTEADOS) { const para = lista(cores(...m)), a = frente(c, p, cores()), b = frente(c, p, cores(...m)); for (let i = 0; i < a.d.length; i += 4) { if (!a.d[i + 3]) continue; const q = de.indexOf(hex(a.d, i)); if ((q < 0 ? hex(a.d, i) : para[q]) !== hex(b.d, i)) ruins++ } }
  console.log("pixels com troca errada:", ruins)
}
export const golpear = (corpo, pente, c) => folhaGolpes(ficha(corpo, pente, c), (pose) => frente(corpo, pente, c, pose))
if (process.argv[2] && process.argv[1].endsWith("protagonista.mjs") && process.env.FOLHAS) for (const c of process.env.NOVAS ? Object.keys(NOVOS) : TODOS) for (const p of PENTEADOS) { andar(c, p, cores()).salva(`${process.argv[2]}/${c}_${p}.png`); golpear(c, p, cores()).salva(`${process.argv[2]}/${c}_${p}_swing.png`) }
