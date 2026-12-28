// Modelo APROVADO do estilo novo de personagem (2026-12-27). Regras: .claude/rules/estilo-personagens.md
// Desenhado do zero; ainda fora do jogo.
pal({
  k: "#1f1a2e", a: "#3b1f2c", b: "#6a3231", c: "#944936", d: "#bd6d42",
  K: "#2a1524", M: "#96504f",
  S: "#efb484", s: "#d98f69", t: "#b7645a", T: "#7d3f49",
  w: "#f8f4f0", e: "#231d33", i: "#4b6272", g: "#cfc8ca",
  1: "#251e34", 2: "#322f47", 3: "#3c4157", 4: "#475768", 5: "#5b7d86",
  h: "#2c4040", H: "#43614f", J: "#587c60",
  Y: "#d2a052", y: "#b28044", u: "#7f5741",
  p: "#2f2e47", 6: "#3f4d62", 7: "#4f6877", 8: "#688a91", 9: "#5a586c",
})
sprite("rapaz", { w: 31, h: 78 },
  hline(0, 76, 31, "9"),
  // pernas
  grid(8, 48, `
    p7666666p766666
    776666pp776666p
    876666pp776666p
    87666pkkp77666p
    8766ppk.kp7666p
    87666pk..k8766p
    88766pk..k8766p
    88766pk..k8776p
    87766pk..k8776p
    87666pk..k8766p
    78766pk..k7766p
    77766pk..k7766p
    67776pk..k6776p
    666pppk..k66ppp
    p7766k...kp776p
    87766k...k7766p
    77766k...k7766p
    77666k...k7766p
    77666k...k7766p
    66p6pk...k66p6p
    pppppk...kppppk`),
  grid(7, 69, `
    k77766k...k77766k
    k88776k...k88766k
    kk666pk...kk666pk`),
  // tenis
  grid(6, 72, `
    ..k99kk....kk99kk...
    ..k191k....kk1991k..
    .k9991k....k99911k..
    kwwwg9k....k9wwgg9k.
    kkkkkkk....kkkkkkkk.`),
  // pescoco
  grid(13, 22, `
    TTTTTT
    tSSstT
    tSSstT
    tsSstT
    TssttT`),
  // camisa
  grid(14, 25, `
    uyyu
    yYyu
    YYyu
    YYyu
    YYYu
    YYYu
    YYYu
    YYYu
    YYYu
    YYYu
    yYYu
    yYYu
    yYyu
    yYyu
    yyyu
    yyyu
    yyyu
    yyyu
    yyyu
    yyyu
    yyuu`),
  // casaco, lado iluminado
  grid(3, 26, `
    ....4443333
    ...44433332
    ..544333332
    ..544333332
    .5543333331
    .5443314332
    .4443314332
    .4433214332
    44433214332
    44433214432
    44433214432
    44433114431
    44433114432
    44332114432
    44332113432
    44322113432
    44322113432
    44332113432
    44332113332
    k1111k13332
    433211k2222
    533221k1111
    k1111kkkkkk`),
  // casaco, lado da sombra
  grid(18, 26, `
    33322.....
    333222....
    2333222...
    2333222...
    23332222..
    13332222..
    23312222..
    23312222..
    233122222.
    233122222.
    233112222.
    133112222.
    233112222.
    233112222.
    223112222.
    223112222.
    233112222.
    233112222.
    223112222.
    22221k111k
    2222k32221
    1111k32221
    kkkkkk111k`),
  hline(13, 46, 6, "2"), hline(9, 47, 14, "1"), hline(8, 48, 15, "k"),
  // capuz
  grid(6, 21, `
    ....kHk....kh....
    ..JHHhk....kHh...
    .JJHHhk....kHHhh.
    JJHHHhk....kHHhhh
    JHHHhhk....kHHhhh
    hHHHhhk....khHhhk
    .hhhhk......khhk.
    ..hhk........hk..`),
  // maos
  grid(3, 49, `
    SSst.
    SsstT
    tsst.
    .TT..`),
  grid(23, 49, `
    .SSst
    TSsst
    .tsst
    ..TT.`),
  // cabeca
  grid(4, 0, `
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
    KbbbaaSSSSSSSSSSsaabaaK
    .KKSkSeeeSSSseeetkstKK.
    ..KSsSweiSSSsweiststK..
    ..KstSwegSSSswegsttTK..
    ..kkTSSSSSttssssstTkk..
    ....kSSSSSSSsssstk.....
    ....kSSSSSMMMssstk.....
    ....kksSSSSSssstkk.....
    .....kkksSSssttkkk.....
    .......kttttttk........`),
)
