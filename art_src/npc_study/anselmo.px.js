// Estudo (2026-12-26): Anselmo, o pescador, redesenhado do zero. Fora do jogo.
// Luz do alto, a' esquerda. Cada material tem 4 tons, com sombra fria e luz quente.
pal({ k: "#1a1220",
  1: "#6b3436", 2: "#a35a45", 3: "#d08e62", 4: "#edbf8d",      // pele
  5: "#666c86", 6: "#a0a8b8", 7: "#d5dad8", 8: "#faf6e8",      // barba
  a: "#3a1428", b: "#6e2236", c: "#a43a42", d: "#d0604f",      // gorro
  e: "#1d2540", f: "#2e4266", g: "#46698f", h: "#7099b3",      // malha
  m: "#38262e", n: "#5f443f", o: "#8c6b52", p: "#b99a72",      // lona
  t: "#15151f", u: "#2a2d3b", v: "#474e5f", w: "#7b8492",      // bota
  x: "#3b2222", y: "#75482f", z: "#b07c46",                    // vara
  G: "#b98330", Y: "#f3d67c",                                  // latao
  A: "#2f4a66", B: "#6890a2", C: "#b4d0cb", D: "#f2f4e2" })
ramps("k1234", "k5678", "kabcd", "kefgh", "kmnop", "ktuvw", "kxyz", "kGY", "kABCD")

sprite("_head", `
.....ddccc.....
...dddccccbb...
..ddccccccbbb..
.ddccccccccbbb.
.dcccccccccbbb.
ddccccccccccbba
dbcdbcdbcbbcbba
cbbcbbcbbabbaba
aaaaaaaaaaaaaak
567333333333321
567387773387721
52733kk344kk31.
61333333443321.
67233324441321.
67723277721776.
677778888877765
567788777888765
567788811887765
.5677888888765.
.5677888887765.
..56778887765..
...567787765...
....5677665....
......565......`)

sprite("_fish", `
...kk...
..kABk..
..kBCk..
.kABCDk.
.kABCDk.
.kABCDDk
.kABBCDk
.kABCDDk
.kABCDDk
.kABBCDk
..kABCk.
..kACk..
...kBk..
..kABAk.
.kAk.kAk`)

sprite("anselmo", { w: 62, h: 84, outline: "k" },
  // vara de pescar, plantada no chao
  line(8, 82, 11, 30, "y", 2), line(11, 30, 13, 1, "y"), vline(8, 60, 22, "z"), line(10, 44, 10, 34, "z"),
  rect(9, 48, 3, 3, "G"), px(9, 48, "Y"), px(11, 24, "G"), px(12, 14, "G"),
  layer("corpo", { y: 12 },
    // perna de tras e bota
    poly([31, 42, 41, 41, 43, 58, 34, 58], "n"), poly([31, 42, 36, 42, 38, 58, 34, 58], "o"),
    line(40, 46, 41, 56, "m"), line(33, 47, 37, 45, "n"),
    poly([33, 56, 44, 56, 43, 65, 47, 67, 48, 69, 48, 71, 36, 71, 36, 64], "u"), poly([34, 58, 37, 58, 38, 66, 43, 69, 37, 69], "v"),
    rect(33, 56, 11, 2, "v"), hline(34, 56, 5, "w"), hline(36, 70, 12, "t"), line(36, 60, 36, 65, "w"), line(41, 63, 42, 66, "t"), hline(42, 67, 4, "v"), px(43, 67, "w"),
    // perna da frente
    poly([21, 41, 32, 42, 31, 58, 21, 58], "o"), poly([21, 41, 25, 41, 24, 58, 21, 58], "p"), poly([29, 44, 32, 42, 31, 58, 28, 58], "n"),
    line(24, 50, 28, 52, "n"), line(23, 54, 27, 55, "n"), vline(31, 45, 11, "m"),
    poly([20, 56, 32, 56, 31, 64, 33, 66, 34, 69, 34, 71, 20, 71], "u"), poly([21, 58, 25, 58, 25, 66, 30, 69, 21, 69], "v"),
    vline(22, 59, 7, "w"), rect(20, 56, 12, 2, "v"), hline(21, 56, 6, "w"), hline(20, 70, 14, "t"), vline(32, 57, 8, "k"), rect(34, 64, 2, 7, "_"), vline(33, 62, 3, "k"), vline(30, 59, 5, "t"), hline(28, 67, 4, "v"), hline(29, 67, 2, "w"), hline(25, 64, 3, "t"),
    rect(23, 47, 5, 5, "p"), hline(23, 51, 5, "n"), vline(27, 47, 4, "o"), px(24, 48, "o"), px(26, 50, "o"),
    // tronco de malha
    poly([19, 24, 25, 20, 37, 20, 42, 24, 40, 42, 21, 42], "g"), poly([34, 20, 37, 20, 42, 24, 40, 42, 35, 42], "f"),
    poly([19, 24, 25, 20, 27, 22, 23, 28, 22, 34], "h"),
    // macacao: peito, alcas, bolso
    poly([24, 28, 37, 28, 40, 43, 21, 43], "o"), poly([24, 28, 28, 28, 26, 43, 21, 43], "p"), poly([34, 28, 37, 28, 40, 43, 36, 43], "n"),
    line(24, 21, 26, 28, "o", 2), line(37, 21, 35, 28, "n", 2), px(26, 28, "Y"), px(35, 28, "G"),
    rect(28, 32, 7, 5, "n"), rect(28, 33, 6, 4, "o"), hline(28, 32, 6, "p"),
    hline(22, 42, 18, "n"), line(25, 40, 29, 41, "n"), line(26, 30, 25, 36, "o"), line(36, 38, 33, 40, "n"), px(23, 41, "o"),
    // remendo no joelho e cordinha no cinto
    vline(37, 33, 5, "m"),
    // braco que pende, com os peixes
    line(40, 26, 44, 34, "f", 6), line(39, 25, 42, 32, "g", 2), line(43, 36, 46, 37, "e", 1),
    line(45, 38, 47, 44, "2", 4), line(44, 38, 46, 44, "3", 2),
    rect(45, 45, 4, 4, "3"), px(45, 45, "4"), hline(46, 48, 3, "2"), vline(48, 45, 3, "1"),
    // braco da vara
    line(21, 26, 16, 34, "g", 6), line(19, 25, 14, 33, "h", 2), line(20, 31, 17, 36, "f", 2), line(13, 32, 17, 37, "f", 1),
    line(14, 34, 11, 31, "3", 4), line(13, 33, 10, 30, "4", 1), line(16, 36, 12, 33, "2", 1),
    rect(8, 27, 5, 5, "3"), hline(8, 27, 4, "4"), vline(12, 28, 4, "2"), hline(9, 29, 3, "2"), hline(9, 31, 3, "2"),
    // dobras da malha: cotovelo, axila, barra enrolada
    line(18, 28, 16, 31, "g"), line(21, 33, 21, 40, "f"), line(38, 30, 39, 40, "e"), line(41, 29, 44, 33, "g"), px(43, 30, "h"), px(42, 28, "h"),
    // gola
    poly([26, 20, 37, 20, 35, 25, 28, 25], "e")),
  stamp("_head", 24, 11),
  line(27, 26, 28, 30, "6"), line(35, 26, 34, 30, "6"), line(31, 29, 31, 32, "7"),
  // linha da vara
  layer("peixes", { y: 12 }, vline(47, 49, 2, "z"), stamp("_fish", 41, 50), stamp("_fish", 46, 51, { flip: "x" })))

// Mesma pessoa no tamanho do jogo: 32 px de altura (hoje sao 24), de frente.
sprite("anselmo_jogo", { outline: "k" }, `
.y.....dccb.....
.y....dccccb....
.y...dcccccbb...
.y...dcbcbcba...
.y...aaaaaaaa...
.y...63333321...
.y...6k34k321...
.y...73344321...
.y...77887776...
.y...78811876...
.y...67888765...
.y..h.677765f...
.y.hhg.6765gff..
.y.hgepeeenegf..
43hhgfpooonfgf..
332gfooooonnfe..
.y2.gYooooGn.3..
.y..gppooonn.32.
.y..foopponn.32.
.y...pooooon.3..
.z...ooooonn.B..
.z...nnnnnnm.CB.
.z...ppo.oon.DC.
.z...poo.onn.CB.
.z...ppo.oon.B..
.z..wvvu.vuut...
.z..wvuu.vuut...
.z..wvuu.vuut...
.y..vvuuuvuuut..
.y..tttt.tttt...`)
