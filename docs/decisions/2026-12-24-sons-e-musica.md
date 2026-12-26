# Sons e musica variada — decisions

Pedido (2026-12-24): o jogo dava tedio, com musica repetitiva e sem efeitos.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Padrao dos efeitos | Um tocador global (autoload `Sfx`, `SfxPlayer.play(&"id")`), 14 vozes no barramento SFX | Uma linha por acao; mesmo molde da trilha | for preciso som vindo de um lado da tela |
| Rejeitado | Um no de audio em cada objeto | Dezenas de cenas para manter; o som seria cortado quando o objeto some | — |
| Repeticao | 1 a 4 variantes por som, nunca a mesma duas vezes seguidas, altura +-5% (melodias nao variam) | Golpes seguidos nao soam iguais | — |
| Passos | Um a cada 27 px (38 correndo); o chao vem da camada desenhada debaixo dos pes (`StepSurface`) | O chao de baixo dos mapas e' todo terra; a grama e' um desenho por cima | houver chao novo |
| Botoes e telas | Clique ligado sozinho em todo botao; abrir e fechar detectado num lugar (`GameUI`) | Tela nova ja' nasce com som | — |
| Fala | Um "blip" a cada 5 letras, com altura propria para cada nome | Da' voz aos moradores | — |
| Musica | Lista por lugar, de dia e de noite (`Soundscape`); ~110 s por musica, respiro de 8 a 18 s so' com o ambiente | Repeticao vem do loop sem pausa | — |
| Volta de batalha | A musica do lugar retoma de onde parou | Recomecar a cada batalha soaria repetido | — |
| Batalha comum | Sorteio entre 3 temas, sem repetir o anterior; chefe tem o dele | — | — |
| Ambiente | Passaros, grilos, ondas, goteiras, lava, vento e lareira, no volume de Efeitos | Preenche os respiros | pedirem um controle separado |
| Origem | Tudo sintetizado aqui (`art_src/audio`), sem material de terceiros | Sem licenca | — |

## Refazer os arquivos
1. Efeitos: `python art_src/audio/sfx_plan.py` e `soundpass.py pack art_src/audio/sfx.json`.
2. Musicas e ambientes: `chirp build` em `songs.cx.js` e `ambience.cx.js`.
3. `node art_src/audio/export.mjs` nivela e copia para `assets/audio/`; depois `--import` no Godot.

## Open / deferred
- Medido por numeros, nao ouvido: volumes e timbres dependem do ouvido do usuario.
- `assets/audio` tem 70 MB (era ~14,5): WAV, sem OGG. Converter para OGG reduziria bastante; falta o conversor.
