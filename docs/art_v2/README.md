# Reforma Visual V2 — Lote 1 (Nerith, Sylvarn, Kaedron e Thalassor)

Arte procedural definitiva e integração **somente visual** de quatro criaturas do FarmRPG, no
mesmo padrão técnico do Varkhan aprovado (sprite 96×96, 5 animações, `SpriteFrames` fora de
`res://assets/`). Nenhuma regra de combate, atributo, dano, IA, barra de vida, catálogo ou
validador foi tocado; o Varkhan e as outras nove criaturas do catálogo seguem iguais.

> **Ajuste posterior (mesma entrega)**: depois da primeira entrega o Sylvarn foi redesenhado
> para ler de forma inequívoca como **besouro-Hércules** (mesma identidade de guardião da
> floresta) e a batalha passou a usar **escala e posição próprias por criatura** no painel
> (`ANIM_LAYOUT` em `scripts/combat/battle_scene.gd`). Nada mais mudou — os arquivos do ajuste
> levam o sufixo `_v2` e a seção **“Ajuste posterior”** no fim deste documento descreve as
> duas coisas, os números e os resultados.

> **Lote 2 (mesma entrega do `art_v2`)**: **Nymbryalis** (caranguejo de água), **Zarveth**
> (salamandra de fogo) e **Caldrak** (roedor gigante de fogo) foram produzidos, integrados e
> capturados sem tocar em regras — os arquivos levam `b2_` / `<id>_b2_` e a seção **“Lote 2”**
> no fim deste documento traz conceito, paleta, animações, escalas, ferramentas, capturas,
> testes e as duas divergências encontradas no catálogo, já **corrigidas** na seção **“Correção
> de catálogo (pós-Lote 2)”** (elementos e descrições de Nymbryalis, Zarveth e Caldrak). O Lote 3
> não foi iniciado (até o Lote 2; o Lote 3 está na seção **“Lote 3”** deste documento).

> **Lote 3 (mesma entrega do `art_v2`)**: **Verdaryn** (guardião folhoso da grama), **Elarion**
> (espírito-gota de água com auréola em chamas) e **Morvane** (fera de couro grosso) foram
> produzidos, integrados e capturados sem tocar em regras — os arquivos levam `b3_` / `<id>_b3_`
> e a seção **“Lote 3”** no fim deste documento traz conceito, paleta, animações, escalas,
> ferramentas, capturas, testes e a troca do adversário do caminho antigo (Morvane → **Draeven**)
> nos validadores e capturas dos lotes anteriores. O catálogo dos três já batia com a arte e
> **não foi editado**. O Lote 4 (último do elenco) está na seção **“Lote 4”** deste documento.

> **Lote 4 (mesma entrega do `art_v2`)**: **Ravok** (urso-panda do bambu), **Myrthalis** (sapo
> samurai dos bregos) e **Draeven** (macaco-aranha robô ninja de aço) foram produzidos, integrados e
> capturados sem tocar em regras — os arquivos levam `b4_` / `<id>_b4_` e a seção **“Lote 4”** no
> fim deste documento traz conceito, paleta, animações, escalas, ferramentas, capturas, testes e as
> três divergências de catálogo encontradas (as descrições dos três `.tres` **não** descrevem a arte
> aprovada; nenhum `.tres` foi editado neste lote). Com ele **os 14 monstros do catálogo passam a ter
> `SpriteFrames`** (fim da Reforma Visual V2). Como nenhuma ficha do catálogo ficou sem animação, o
> caminho antigo (PNG 32×32) passa a ser exercitado por uma **cópia sintética da ficha do Draeven sob
> o id `NO_ANIM_ID`** (`&"sem_animacao"`, fora do catálogo e de `ANIM_SETS`) nos validadores e nas
> capturas dos Lotes 1 a 4. As três divergências de catálogo foram **corrigidas** depois, na seção
> **“Correção de catálogo (pós-Lote 4)”** (elementos e descrições de Ravok, Myrthalis e Draeven).


## Conteúdo da pasta

| Caminho | O que é |
|---|---|
| `captures/<id>_1_entrance.png` … `<id>_5_defeat.png` | 20 capturas da tela de batalha (640×360) com cada criatura como jogadora contra o Morvane (que continua no caminho antigo do PNG 32×32) — `tools/capture_batch1.gd` |
| `captures/<id>_enemy_idle.png`, `<id>_enemy_defeat.png` | 8 recortes do painel adversário (Varkhan × criatura), provando que os dois painéis usam o `SpriteFrames` da criatura |
| `presentation/<id>_idle.png` | idle de cada criatura ampliado 4× sobre o fundo do painel (384×384) |
| `presentation/<id>_states.png` | tira dos 5 estados (entrada, idle, ataque, dano, derrota) em 2× (984×192) |
| `presentation/batch1_lineup.png` | as quatro lado a lado: linha de cima em 2× e linha de baixo na escala real de batalha (64 px) — **comparação obrigatória** (escala uniforme legada; a versão atual é `batch1_v2_lineup.png`) |
| `presentation/batch1_lineup_with_varkhan.png` | as quatro + Varkhan (mesma linguagem artística, 992×192) |
| `presentation/batch1_attack_defeat_art.png` | ataque e derrota de cada criatura em 2× (arte) |
| `presentation/<id>_battle_states.png` | os 5 estados no painel de batalha, escala real 1× (1216×126) |
| `presentation/batch1_battle_states.png` | grade 4 criaturas × 5 estados no painel, escala real 1× (1216×516) |
| `presentation/batch1_battle_lineup.png` | os 4 idles no painel, ampliado 2× (964×508) |
| `presentation/batch1_attack_defeat_battle.png` | ataque × derrota no painel, ampliado 2× (964×1020) |
| `presentation/batch1_enemy_panels.png` | os 4 painéis adversários (idle, 1×) |
| `logs/batch1_generate.log` | execução de `tools/generate_creature_sheets.gd` (folhas, `.tres`, medidas de conteúdo) |
| `logs/batch1_present.log` | execução de `tools/present_batch1.gd` (imagens de apresentação da arte) |
| `logs/batch1_capture.log` | execução de `tools/capture_batch1.gd` (inclui o autoteste da derrota no último quadro) |
| `logs/batch1_audit_summary.log`, `logs/batch1_audit_detail.log` | auditoria de paleta — **FAIL=0, ALERTAS=1**, 36 PNGs / 251 cores (igual à V1) |
| `logs/batch1_regression.log` | validadores 1–7 + `validate_v1` — 886 e 129 `[ OK ]`, 0 falhas |
| `logs/batch1_boot.log` | boot headless da cena principal (`--quit-after 120`), só o banner do engine |
| `logs/batch1_checks.log` | conferências headless dos rascunhos em `tools/_preview/` (`check_batch1_paths.gd`: SpriteFrames por criatura, fallback do PNG 32×32, derrota e retorno ao idle; `check_enemy_defeat.gd`: Varkhan adversário) |
| `logs/integrity_batch1.txt` | o que mudou desde a V1 (só `battle_scene.gd`), conferência dos hashes do Varkhan e hashes dos entregáveis |
| `captures/<id>_v2_*.png`, `captures/pair_v2_*.png` | **ajuste**: as mesmas 32 capturas, refeitas com o Sylvarn novo e o `ANIM_LAYOUT` (`tools/capture_batch1_ajuste.gd`) |
| `presentation/*_v2*.png` | **ajuste**: 15 imagens novas (Sylvarn novo, linha do tempo antigo × novo, escala antiga × nova, painéis) — `present_batch1_ajuste.gd` e `capture_batch1_ajuste.gd` |
| `logs/batch1_ajuste_*.log`, `logs/integrity_batch1_ajuste.txt`, `logs/batch1_ajuste_hashes_before.txt` | **ajuste**: geração, determinismo, apresentação, captura, regressão, boot, auditoria, conferências, integridade e os hashes do estado anterior |
| `reference/sylvarn_art_batch1.txt`, `reference/sylvarn_sheet_batch1.png` | o Sylvarn **como foi entregue no Lote 1** (usado no “antigo × novo”) |
| `reference/sylvarn_art_ajuste.txt`, `reference/sylvarn_sheet_ajuste.png` | o Sylvarn **do ajuste** (cópia do compositor e da folha atuais, para comparação futura) |

## As quatro criaturas

Todas usam quadros 96×96, a mesma grade de animações (`idle`, `attack`, `hit`, `defeat`,
`entrance`), contorno externo de 1 px, luz de cima-esquerda e zero antialias. As paletas são as
rampas que já existiam em `MONSTER_ART` (`tools/generate_pixel_art.gd`) mais hexes que já estavam
no projeto (`palette.gd`) — **nenhuma cor nova** foi criada.

### Nerith — água-viva elemental (Água)

- **Conceito**: sino alto e translúcido (massa de água com duas janelas vazadas que deixam o
  painel aparecer), gota no topo, seis tentáculos de comprimentos variados com bulbos luminosos,
  três fitas laterais, dez manchas verdes luminosas no corpo + três flutuando ao redor, olhos
  grandes com pupila azul e brilho. Curiosa e delicada; nada de assustador.
- **Paleta (12 cores)**: rampa Nerith (`102a4a`, `1d4f96`, `2a6fbe`, `3f93da`, `6cc0f0`,
  `bdeaff`, `e2f7ff`, `10203a`) + `eafaff` (elarion.belly) + acentos do projeto: `9be07a`
  (`ELEM_GRASS`), `4d8a3f` (`MOSS`), `7cc8ff` (`ELEM_WATER`).
- **Animações (28 quadros)**: `idle` 6 @ 6 fps (flutua, pulsa, tentáculos balançam com fases
  próprias, manchas variam, piscada no quadro 4) · `attack` 6 @ 12 fps (encolhe e concentra o
  núcleo, jato de água pela saia direita + chicotada dos tentáculos, clarao `half`) · `hit` 4 @
  12 fps (ondulação, tentáculos retraem, manchas apagam, anéis de ripple) · `defeat` 6 @ 8 fps
  (perde forma, afunda, poça cresce e os tentáculos se derramam; silhueta reconhecível no
  último quadro) · `entrance` 6 @ 10 fps (redemoinho na base → sino se forma → tentáculos abrem
  → manchas acendem → olhos faíscam).

### Sylvarn — besouro-Hércules guardião (Grama)

- **Conceito (versão do ajuste)**: besouro-Hércules de pé e de frente, em camadas de valor que
  leem **cabeça → tórax → abdômen**: **carapaça (élitro)** arredondada e rígida, com sutura
  central, duas estrias por lado, escutelo em triângulo e aro escuro na borda inferior (é o aro
  + as estrias que fazem ler casulo duro, não pele); **pronoto** (placa do tórax) num degrau de
  valor mais escuro que a elite, com costura na frente; **cabeça** redonda com faixa escura de
  pescoço e mandíbulas curtas; **chifres em pinça** — o torácico nasce do pronoto, sobe em arco
  e termina em forquilha apontando para dentro, o da cabeça (curto) sobe pela esquerda e aponta
  para o vão sem fechar o par (fica sempre um vão aberto, para ler como pinça e não como
  argola); antenas curtas com clava, baixas na altura da cabeça; **seis pernas articuladas**
  (fêmur, joelho visível, tíbia e pé com duas unhas), os três pares em alturas diferentes para
  aparecerem todos; **asas membranosas** que abrem em leque atrás da elite no ataque/entrada.
  Vegetação integrada: samambaia no ombro esquerdo, três folhas na carapaça, três flores (pétala
  `e8a4a4` + miolo `ffd95e`) e musgo na base esquerda. Identidade de guardião da floresta
  mantida; personalidade calma e protetora.
- **Paleta (10 cores)**: rampa Sylvarn (`14300f`, `2f6b32`, `3f8a3f`, `5fb254`, `86cf68`,
  `b8e888`, `eaf5c4`, `1c2b16`, `e8a4a4`) + `ffd95e` (`FLOWER_PINK_CENTER`).
- **Animações (29 quadros)**: `idle` 6 @ 6 fps (respiração da elite com `lift`/`squash`, antenas
  e folhas balançam, asas abrem um pouco, piscada no quadro 4) · `attack` 7 @ 14 fps (agacha e
  gira os chifres para trás, abre as asas, investe com os chifres à frente e a perna dianteira
  levantada, batida no chão com estrela de impacto e clarao `half`, folhas soltas) · `hit` 4 @
  12 fps (carapaça recua, cabeça/pronoto balançam para trás com os chifres, asas reagem, clarao
  `full` no primeiro quadro) · `defeat` 6 @ 8 fps (achata, os chifres caem para baixo e para a
  direita, as asas recolhem, as pernas esparramam e o último quadro fecha os olhos em X) ·
  `entrance` 6 @ 10 fps (sai de um monte de folhas, levanta, abre as asas em leque e assenta).

### Kaedron — boneco de treinamento (Normal)

- **Conceito**: poste de madeira com veios, nó e rachadura em zigue-zague, duas cordas, alvo
  pintado no peito (aneis vermelho/creme com brilho), travessa de braço com pinos e nós nas
  pontas, cabeça de tora com anéis de crescimento, base em cruz com mãos-francesas. Sem
  referência animal. **Idle quase inanimado**: olhos são marcas de tinta (`painted`), o topo
  oscila ≤1 px, rangidos e um brilho raro no olho; no ataque ele "acorda" (olhos `focus`, braço
  que gira no ombro e bate com estrela de impacto, lascas e poeira).
- **Paleta (13 cores)**: rampa Kaedron (`3a2a1c`, `7a5a3a`, `a9835a`, `d2b083`, `ecd3a8`,
  `fbf0d8`, `fff6e6`, `2a1d14`, `d99a86`) + vermelhos do projeto (`c8403c` BERRY, `7e1c36`
  RUBY_SHADE, `ff6b7a` RUBY_LIGHT) + corda `6b4a2f` (TRUNK).
- **Animações (27 quadros)**: `idle` 5 @ 3 fps (quase nada se move; 1 quadro com brilho no
  olho) · `attack` 7 @ 14 fps (ganha vida de uma vez: olhos abrem, braço sobe e desce em arco
  com rastro, estrela de impacto + lascas + poeira, clarao) · `hit` 4 @ 12 fps (corpo balança
  como boneco atingido, braços reagem, lascas) · `defeat` 6 @ 8 fps (articulação cede: cabeça
  se solta e cai, braços desabam, poste tomba; último quadro = peças no chão com o alvo
  visível) · `entrance` 5 @ 8 fps (parece só um boneco parado; um rangido, um brilho no olho e
  o braço levanta um pouco — a vida aparece discretamente).

### Thalassor — orca elemental (Água)

- **Conceito**: orca grande e pesada em perfil 3/4 (cabeça à esquerda, cauda à direita), dorso
  azul-escuro com barriga branca que sobe pelo flanco, mancha branca atrás do olho, mancha de
  sela, dorsal alta curvada, peitoral, pedúnculo e cauda com dois lobos. Nada de rosto
  humanoide; a água aparece como esteira de ondulações e, na entrada/impacto, espuma e cristas
  que emolduram o corpo sem esconder o rosto. Nobre e serena: pálpebra baixa, cauda e peitoral
  lentos.
- **Paleta (9 cores)**: rampa Thalassor (`0e2440`, `14406f`, `1e5f96`, `2f84b8`, `58b0d8`,
  `a8e0f5`, `dff5ff`, `0c1c30`, `ffd166`).
- **Animações (30 quadros)**: `idle` 6 @ 5 fps (sobe/desce devagar, peitoral e cauda lentos,
  esteira de água) · `attack` 7 @ 12 fps (empina o corpo, abre a boca, desce com golpe de corpo
  inteiro: espuma, cristas laterais, gotas, clarao) · `hit` 4 @ 10 fps (recua pesada, olhos
  apertam, nadadeiras reagem, gotas) · `defeat` 7 @ 7 fps (desaba devagar, assenta, fecha o
  olho e **dorme** com bolhas subindo devagar; último quadro sereno) · `entrance` 6 @ 10 fps
  (surge de uma onda que emoldura o tamanho, dorsal sobe, olhar acende e assenta).

### Medidas de conteúdo (96×96, todos os quadros de todas as animações)

| Criatura | x | y | Observação |
|---|---|---|---|
| Nerith | 5..91 | 1..89 | manchas flutuantes e gota do topo ocupam y 1 |
| Sylvarn (ajuste) | 5..93 | 1..90 | asas abertas do ataque chegam a y 1; pernas esparramadas da derrota vão a x 5 e x 93; pés do ataque a y 90 |
| Kaedron | 5..92 | 7..89 | estrela de impacto do golpe chega a x 92 |
| Thalassor | 4..92 | 3..90 | cauda e ondas na base dentro do quadro |

Em todos os casos o conteúdo fica dentro do quadro e acima de y 92 — no painel (escala 0.6667,
topo em y 4), o rótulo do nome (y 66) nunca é invadido, como nas capturas de batalha.

## Recursos e ferramentas

| Caminho | O que é |
|---|---|
| `art/<id>/<id>_sheet.png` | folha de quadros 96×96: Nerith 576×480 (6×5), Sylvarn/Kaedron/Thalassor 672×480 (7×5) |
| `art/<id>/<id>_frames.tres` | `SpriteFrames` com `AtlasTexture` por quadro: 28 / 29 / 27 / 30 quadros em 5 animações |
| `tools/creature_canvas.gd` | primitivas de pixel compartilhadas (elipses giradas, polígonos, anéis, arcos, bézier, recortes e contorno só externo) — nasceu como cópia de `varkhan_art.gd`, que ficou intocado |
| `tools/nerith_art.gd`, `sylvarn_art.gd`, `kaedron_art.gd`, `thalassor_art.gd` | compositores (dados de pose + pixels, determinísticos, sem RNG) |
| `tools/generate_creature_sheets.gd` | gravador único: folhas, `.tres` (2 passadas: PNG → `--import` → `.tres`), prévias em `tools/_preview/` e relatório de conteúdo |
| `tools/present_batch1.gd` | apresentação da arte do Lote 1 (`docs/art_v2/presentation/`), sem janela — a linha “escala real de batalha” usa a **escala uniforme legada de 64 px** (aviso no topo do arquivo) |
| `tools/capture_batch1.gd` | capturas da batalha real do Lote 1 + grades de painéis (precisa de janela) |
| `tools/present_batch1_ajuste.gd` | **ajuste**: Sylvarn novo (idle 4×, 5 estados, antigo × novo), lineups e `batch1_v2_battle_scale_old_vs_new.png`; lê `ANIM_LAYOUT` do `battle_scene.gd`, então a prévia usa os números do jogo |
| `tools/capture_batch1_ajuste.gd` | **ajuste**: as 32 capturas `_v2` da batalha real + as grades de painéis `_v2` (precisa de janela, sem `--headless`) |

### Reproduzir

```powershell
$godot = "C:\Users\Tallys\Documents\Godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tools/generate_creature_sheets.gd
& $godot --headless --path . --import
& $godot --headless --path . --script res://tools/generate_creature_sheets.gd   # agora grava os .tres
& $godot --headless --path . --script res://tools/present_batch1.gd
& $godot --path . --script res://tools/capture_batch1.gd                        # sem --headless
```

Depois: `validate_stage1..7`, `validate_v1` e `audit_palette -- --summary/--detail` como na V1.

Ajuste (Sylvarn besouro-Hércules + escala por criatura) — os mesmo 5 passos, com os scripts `_ajuste`:

```powershell
& $godot --path . --script res://tools/capture_batch1_ajuste.gd           # sem --headless (grava tools/_preview/capture_batch1_ajuste.log)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/run_regression_ajuste.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/make_integrity_ajuste.ps1
```

## Integração na batalha

`scenes/combat/battle_scene.tscn` **não foi alterada** (mantém `EnemyPanel/EnemyAnim` e
`PlayerPanel/PlayerAnim`, escala 0.6667, filtro nearest, e o `SpriteFrames` do Varkhan como
padrão). Em `scripts/combat/battle_scene.gd`:

- `ANIM_SETS` mapeia `MonsterCatalog.<ID>` → `res://art/<id>/<id>_frames.tres` para Varkhan,
  Nerith, Sylvarn, Kaedron e Thalassor (o Varkhan continua no mesmo recurso de antes).
- `_anim_frames(monster)` carrega e guarda o recurso por cena; `_refresh_side` troca
  `anim.sprite_frames` quando muda de criatura, deixa o PNG 32×32 do catálogo no `TextureRect`
  com `modulate.a = 0` (contrato da Etapa 6) e mostra o `AnimatedSprite2D` só para quem tem
  `SpriteFrames`. Quem não está em `ANIM_SETS` segue exatamente como antes.
- `_play_entrance` / `_play_action_anims` / `_on_anim_finished` não mudaram de lógica: a derrota
  para no último quadro (não volta ao idle) e as demais animações retornam ao `idle`.
- `ANIM_LAYOUT` (**ajuste**): escala/posição do `AnimatedSprite2D` por criatura — Thalassor
  `0.72@(120, 34)`, Sylvarn `0.70@(120, 34)`, Nerith `0.68@(120, 34)`, Kaedron `0.62@(120, 38)`
  e Varkhan no padrão do `.tscn` (`0.6667@(120, 36)`). `_refresh_side` chama
  `_apply_anim_layout` em todo caminho, então a escala certa vale também ao trocar de criatura,
  ao voltar para o idle, na derrota e no painel adversário. O `.tscn` continua intocado (a
  escala dele é só o padrão de fábrica); o `TextureRect` do catálogo não muda.
- A lógica é só visual: `BattleManager`, `BattleAI`, `BattleMonster`, catálogo e `.tres` de
  monstro não foram tocados.

## Verificação

- **Validadores**: `validate_stage1..7` = 61+69+139+196+91+194+136 = **886 `[ OK ]`**, 0 falhas;
  `validate_v1` = **129 `[ OK ]`**, 0 falhas (mesmos números da V1 e do Varkhan).
- **Paleta**: `audit_palette -- --summary` = **FAIL=0 | ALERTAS=1** (D-16, alvo 128), 36 PNGs /
  251 cores — idêntico à V1 (a arte nova está fora de `res://assets/`).
- **Boot headless** (`--quit-after 120`): apenas o banner do engine, sem erros.
- **Determinismo**: duas execuções seguidas de `generate_creature_sheets.gd` produziram SHA256
  idêntico para as 4 folhas e os 4 `.tres`.
- **Animação na batalha** (`batch1_capture.log`): para as 4 criaturas, como jogadora e como
  adversária, a derrota termina com `animation=defeat`, quadro no último (5/5 ou 6/6),
  `tocando=false`, `visivel=true` — mesmo comportamento do Varkhan.
- **Conferências headless** (`batch1_checks.log`, rascunhos em `tools/_preview/`):
  `check_batch1_paths.gd` = 18 `[ OK ]` / 0 falhas (5 `SpriteFrames` com nomes, quadros e
  loops esperados; Morvane × Zarveth continua no PNG 32×32 com os `AnimatedSprite2D` ocultos;
  Nerith × Morvane mistura os dois caminhos; Sylvarn × Kaedron usa um recurso por painel;
  Thalassor derrotado para em 6/6; Kaedron ataca e volta ao idle). `check_enemy_defeat.gd`
  (Varkhan adversário) segue em `defeat` 5/5 com `tocando=false`.
- **Inspeção visual** (obrigatória): conferidas as imagens de `presentation/` — silhuetas
  distintas, mesma linguagem entre elas e o Varkhan, escala de 64 px legível, nomes/elementos/
  barras de HP intactos e sem recorte contra os rótulos.
- **Integridade**: só `scripts/combat/battle_scene.gd` difere do baseline (o mesmo arquivo já
  alterado na entrega do Varkhan, agora com `ANIM_SETS`); os 36 PNGs de `assets/**`, o Varkhan
  (`art/varkhan/**`, `tools/varkhan_art.gd`, `generate_varkhan.gd`, `capture_varkhan.gd`,
  `docs/art_v1/**`), `battle_scene.tscn`, `palette.gd`, `ui_theme.gd`, geradores e validadores
  têm SHA256 idêntico — ver `logs/integrity_batch1.txt`.
- **Isto é o registro do momento da entrega do Lote 1.** Depois do ajuste (Sylvarn
  besouro-Hércules + escala por criatura) tudo foi re-executado e os mesmos números se
  mantiveram — ver a seção “Ajuste posterior”, que traz os logs `batch1_ajuste_*.log` e o
  relatório `logs/integrity_batch1_ajuste.txt`.

## Problemas encontrados e correções

1. **Limites do quadro (clipping no painel)**: Nerith encostava em y 0 (gota do topo com o
   `lift` do idle), Sylvarn em x 93 (pernas do meio com `lean` do dano), Kaedron em x 94
   (rastro do arco do braço) e Thalassor em x 0–1 (cabeça no golpe). Corrigido ajustando
   amplitudes de pose, comprimento de membros, recorte do rastro e a cauda; todos os quadros
   agora terminam dentro de x 4..92 / y 1..90 (tabela acima).
2. **Jato da Nerith cobria o olho**: o jato saía na altura do rosto e escondia o olho direito
   no auge do ataque; passou a sair da saia (abaixo do rosto), mais fino e com anel de tensão
   menor.
3. **Asas do Sylvarn pareciam folhas**: o leque tinha lobos largos e uma nervura em
   zigue-zague; virou um leque mais pontudo com três nervuras principais. (O redesenho do ajuste
   refez o Sylvarn inteiro — ver a seção “Ajuste posterior”.)
4. **Esteira do Thalassor parecia uma tábua**: o arco único sob a barriga virou ondulações
   soltas; a onda de entrada/impacto ganhou cristas laterais e espuma na frente da barriga.
5. **Cabeça do Kaedron na derrota**: a primeira versão jogava a cabeça para fora do quadro;
   o tombo foi recalculado (poste inclina, cabeça cai ao lado da base, braços desabam).
6. **Rótulos**: nenhuma captura mostrou nome, elemento ou barra de HP cobertos; a arte foi
   mantida abaixo de y 92 (o painel começa o nome em y 66).

## Observações

- `tools/_preview/` continua rascunho (ignorado pelo git): lá ficam as prévias ampliadas de
  cada criatura, `creature_preview.gd` (folha + zooms 4× + bounds de uma criatura),
  `check_batch1_paths.gd`, `check_enemy_defeat.gd` (Varkhan), `run_regression.ps1`,
  `make_integrity.ps1` e `batch1_capture.log`. Do ajuste, ficam lá também `fit_check.gd`,
  `check_anim_layout.gd`, `measure_mass.gd`, `bounds.gd`, `sylvarn_edges.gd`, `debug_stage1.gd`,
  `run_regression_ajuste.ps1`, `make_integrity_ajuste.ps1`, `capture_batch1_ajuste.log` e a
  cópia do `main.tscn` como estava (`backup_batch1_ajuste/main_tscn_atual.bak`).
- Contagem de arquivos da entrega no relatório de integridade do ajuste (`entregaveis=`):
  muda a cada re-execução só se algum arquivo desta entrega for editado depois; o relatório é
  regerado por `make_integrity_ajuste.ps1` e traz o hash de cada um.
- Linha informativa da auditoria: `tools/*.gd fora do gerador` passou de 58 para 119 literais
  `Color(...)` — são as rampas `PAL` dos 4 compositores e os helpers de pixel; todos os hex já
  existiam no projeto. Ferramentas ficam fora do orçamento de arte e os critérios (a) e (c)
  seguem 0 inline no gerador / 0 em scripts.
- O Godot criou `*.uid` para os scripts novos e `*.png.import` para as capturas/apresentação ao
  rodar `--import`; são artefatos de import (sem lógica) e aparecem como novos em
  `logs/integrity_batch1.txt`.
- Lote 2 não foi iniciado (no momento desta entrega do Lote 1).

## Ajuste posterior (mesma entrega): Sylvarn besouro-Hércules + escala por criatura

Depois da primeira entrega do Lote 1 foram feitas **duas correções de arte**, sem nenhuma
mudança de regra: (1) o Sylvarn passou a ler de forma inequívoca como **besouro-Hércules**,
mantendo a identidade de guardião da floresta; (2) o `AnimatedSprite2D` de cada criatura passou
a ter **escala e posição próprias** no painel, em vez da escala uniforme de 0.6667 do `.tscn`.
O Varkhan e as outras criaturas do catálogo não mudaram, e o Lote 2 não foi iniciado.

### 1. Sylvarn — o que mudou no desenho

Continua sendo `tools/sylvarn_art.gd` → `art/sylvarn/sylvarn_sheet.png` +
`sylvarn_frames.tres`, com a **mesma paleta de 10 cores**, as **mesmas 5 animações / 29
quadros** (mesmos nomes, fps e loops), os mesmos caminhos e as mesmas funções — mudou o
**desenho** (e o retrato das poses). A versão do Lote 1 lia como um casulo arredondado com
chifres finos; a do ajuste é um besouro **de pé e de frente**, em camadas de valor
**cabeça → tórax → abdômen**:

- **Carapaça (élitro)** rígida e arredondada, com **sutura central**, **duas estrias por lado**,
  **escutelo** em triângulo e **aro escuro** na borda inferior — o aro + estrias são o que fazem
  ler casulo duro, não pele/corpo mole.
- **Pronoto** (placa do tórax) num degrau de valor **mais escuro** que a elite, com costura na
  frente; é ele, e não a cabeça, que carrega o chifre longo.
- **Cabeça** redonda, com faixa escura de pescoço, olhos grandes e mandíbulas curtas.
- **Chifres em pinça**: o torácico nasce do pronoto, sobe em arco e termina em **forquilha**
  apontando para dentro; o da cabeça (curto) sobe pela esquerda e aponta para o vão — há sempre
  um **vão aberto** entre os dois, para ler como pinça e não como argola.
- **Antenas** curtas com clava, na altura da cabeça; **seis pernas articuladas** (fêmur, joelho
  visível, tíbia, pé com duas unhas) em três alturas diferentes, para as três aparecerem;
  **asas membranosas** que abrem em leque atrás da elite no ataque/entrada.
- **Vegetação integrada** (identidade preservada): samambaia no ombro esquerdo, três folhas na
  carapaça, três flores (`e8a4a4` + miolo `ffd95e`) e musgo na base esquerda.
- **Poses**: `idle` respira (`lift`/`squash`), antenas/folhas balançam e pisca no quadro 4 ·
  `attack` agacha, joga os chifres para trás, abre as asas, investe com os chifres à frente e a
  perna dianteira no ar, bate no chão (estrela de impacto + clarao `half`) · `hit` recua com a
  carapaça e balança cabeça/pronoto, clarao `full` no 1º quadro · `defeat` achata, os chifres
  caem para baixo/à direita, as asas recolhem, as pernas esparramam e o último quadro fecha os
  olhos em X · `entrance` sai de um monte de folhas, levanta e abre as asas.
- **Conteúdo dentro do quadro**: x 5..93, y 1..90 (era x 8..89, y 2..89) — asas abertas do ataque
  em y 1, pernas da derrota em x 5 e x 93, pés do ataque em y 90 (tabela de medidas acima).
- **Imagens para conferir**: `presentation/sylvarn_v2_idle.png` (4×), `sylvarn_v2_states.png`
  (5 estados em 2×), `sylvarn_v2_old_vs_new.png` (Lote 1 × ajuste), `sylvarn_v2_battle_states.png`
  (escala real) e `captures/sylvarn_v2_*` (batalha de verdade). O desenho anterior está
  preservado em `reference/sylvarn_art_batch1.txt` e `reference/sylvarn_sheet_batch1.png`, e o
  atual em `reference/sylvarn_art_ajuste.txt` / `sylvarn_sheet_ajuste.png` (`sylvarn_sheet_ajuste.png`
  é byte a byte igual à folha em `art/sylvarn/`).

### 2. Escala e posição por criatura (`ANIM_LAYOUT`)

Antes, todas as criaturas do Lote 1 usavam a mesma caixa (escala 0.6667 do `.tscn` = 64 px),
então a baleia (Thalassor) e o totem (Kaedron) liam do mesmo tamanho. Agora
`scripts/combat/battle_scene.gd` tem `ANIM_LAYOUT` (só visual; nenhuma regra é tocada):

| Criatura | Escala | Posição | Caixa usada no painel (x / y) | Folga topo / base |
|----------|--------|---------|-------------------------------|-------------------|
| Thalassor | 0.72 | (120, 34) | x 88.3..152.4 · y 1.6..65.0 | 1.6 / 1.0 |
| Sylvarn | 0.70 | (120, 34) | x 89.9..152.2 · y 1.1..64.1 | 1.1 / 1.9 |
| Nerith | 0.68 | (120, 34) | x 90.8..149.9 · y 2.0..62.6 | 2.0 / 3.4 |
| Kaedron | 0.62 | (120, 38) | x 93.3..147.9 · y 12.6..64.0 | 12.6 / 2.0 |
| Varkhan (padrão do `.tscn`) | 0.6667 | (120, 36) | x 92.7..150.7 · y 4.0..64.7 | 4.0 / 1.3 |

- A ordem segue o **porte que cada uma deve ler** (Thalassor > Sylvarn > Nerith > Kaedron) e não
  a área opaca do quadro (em área: Sylvarn 3512 px > Nerith 3301 > Thalassor 2801 > Kaedron
  2441); cada criatura recebe a **maior escala que cabe** na janela útil do painel (x 0..239,
  y 0..65, acima do rótulo do nome em y 66) em **todos os quadros das 5 animações**
  (`tools/_preview/fit_check.gd`; `tools/_preview/measure_mass.gd` mede a área).
- `_refresh_side` chama `_apply_anim_layout` em todo caminho (troca de criatura, volta ao idle,
  derrota, painel adversário); a escala/posição do `.tscn` fica só como padrão de fábrica. O
  `TextureRect` do catálogo continua com o PNG 32×32 e `modulate.a = 0`, e os monstros sem
  `SpriteFrames` (Morvane, Zarveth...) seguem exatamente como antes.
- **GR-03 / PX-09**: `ART_GUIDELINES.md` é **fixado por hash** na conferência de imutabilidade
  da V1 (`tools/_preview/make_integrity.ps1`), então não foi editado. A escala fracionária em UI
  já existia no `.tscn` desde a V1 (o `AnimatedSprite2D` do Varkhan, dentro de um `Control`, sem
  rotação e com filtro nearest); o ajuste só dá um valor por criatura a essa mesma exceção. A
  justificativa está no cabeçalho de `scripts/combat/battle_scene.gd` (constante `ANIM_LAYOUT`).
  Nenhum sprite de mundo é escalado ou rotacionado.
- **Prévia**: `presentation/batch1_v2_battle_scale_old_vs_new.png` mostra a mesma criatura com a
  escala uniforme (linha de cima) e com o `ANIM_LAYOUT` (linha de baixo), em 1×; a ferramenta lê
  os números do próprio `battle_scene.gd`, então a prévia não pode divergir do jogo. O
  `tools/present_batch1.gd` do Lote 1 ficou como estava (a linha de 64 px dele é a escala
  uniforme legada; há um aviso no topo do arquivo) e suas imagens sem `_v2` seguem como registro
  histórico.
- **Conferências** (`tools/_preview/check_anim_layout.gd`, `logs/batch1_ajuste_checks.log`):
  `.tscn` intacto, escala/posição certas nos dois painéis para as 4 criaturas, ausência de
  rotação/flip, troca de monstro no mesmo painel reaplicando o encaixe, Varkhan inalterado e
  Morvane seguindo com os `AnimatedSprite2D` ocultos — 14 `[ OK ]`, `FALHAS=0`; e
  `fit_check.gd` = `Estouros: 0`.

### 3. Verificação do ajuste (tudo re-executado depois das correções)

- **Validadores** (`logs/batch1_ajuste_regression.log`): `validate_stage1..7` =
  61+69+139+196+91+194+136 = **886 `[ OK ]` / 0 falhas**; `validate_v1` = **129 `[ OK ]` / 0
  falhas** — mesmos números da V1, do Varkhan e do Lote 1.
- **Paleta** (`logs/batch1_ajuste_audit_summary.log`): **FAIL=0 | ALERTAS=1** (D-16), idêntico
  à V1. (O texto do audit é o do próprio audit; detalhes em `batch1_ajuste_audit_detail.log`.)
- **Boot headless** (`--quit-after 120`): só o banner do engine (69 bytes em
  `logs/batch1_ajuste_boot.log`).
- **Conferências** (`logs/batch1_ajuste_checks.log`): `fit_check.gd` = `Estouros: 0`;
  `check_anim_layout.gd` = `FALHAS=0`; `check_batch1_paths.gd` = 18 `[ OK ]` / 0 falhas (o
  caminho do PNG 32×32, os 5 `SpriteFrames` e a derrota parada em 6/6 continuam iguais) e
  `check_enemy_defeat.gd` (Varkhan) = `defeat` 5/5 `tocando=false`.
- **Batalha real** (`logs/batch1_ajuste_capture.log`): 8 linhas `final=defeat ... tocando=false
  visivel=true` (as 4 criaturas como jogadora e como adversária) e os pares
  Thalassor × Sylvarn (`0.72@(120,34)` × `0.70@(120,34)`) e Nerith × Kaedron
  (`0.68@(120,34)` × `0.62@(120,38)`) confirmando dois encaixes diferentes na mesma tela.
- **Determinismo** (`logs/batch1_ajuste_determinism.log`): `generate_creature_sheets.gd`
  executado duas vezes → **10 de 10** folhas e `SpriteFrames` (5 criaturas × 2 arquivos) com
  SHA256 idêntico; `sylvarn_sheet.png` = `F5CFEC11…`, `sylvarn_frames.tres` = `E1600169…`.
- **Inspeção visual**: `sylvarn_v2_old_vs_new.png` (o novo lê como besouro de casulo duro com
  pinça e seis pernas; o antigo lia como casulo com dois chifres finos),
  `sylvarn_v2_idle.png`/`sylvarn_v2_states.png`, `batch1_v2_lineup.png` /
  `batch1_v2_lineup_with_varkhan.png` (mesma linguagem do Varkhan), os 4
  `<id>_v2_battle_states.png` e `batch1_v2_battle_scale_old_vs_new.png` (porte relativo novo);
  nenhum quadro corta no painel nem cobre nome, elemento ou barra de HP.
- **Integridade** (`logs/integrity_batch1_ajuste.txt`): SHA256 conferido contra **quatro
  referências** — (A) hashes do estado imediatamente anterior ao ajuste
  (`logs/batch1_ajuste_hashes_before.txt`, 20 caminhos), (B) hashes dos entregáveis do Lote 1
  (`logs/integrity_batch1.txt`), (C) `docs/audit_v0/manifest_before.txt` (342 entradas) e (D)
  cópias byte a byte do estado anterior em `tools/_preview/backup_batch1_ajuste/`. Resultado:
  (A) **4 alterados / 16 iguais** — `art/sylvarn/sylvarn_sheet.png`,
  `scripts/combat/battle_scene.gd`, `tools/sylvarn_art.gd` e `tools/present_batch1.gd` (só o
  aviso de legado no cabeçalho, acrescentado no fim do ajuste; a 1ª rodada do relatório, antes
  desse aviso, tinha A = 3); (D) os **3** de arte/batalha (o backup não guarda
  `present_batch1.gd`); (B) **5 alterados** e 0 ausentes — os 3 acima + `tools/present_batch1.gd`
  e este `docs/art_v2/README.md`; (C) 19 alterados = os **17 do Lote 1** +
  `assets/characters/player/player_frames.tres` e `assets/environment/ground_tileset.tres`
  (regravados pelo editor no incidente das 14:56 — formato do `.tres`, não lógica),
  **PNGs de `assets/**` diferentes = 0** e **723** arquivos novos desde a V0 (os do ajuste +
  `tools/_preview/sylvarn_edges.gd`).
  `art/sylvarn/sylvarn_frames.tres`, as folhas e `SpriteFrames` de Nerith, Kaedron, Thalassor
  e Varkhan, `battle_scene.tscn`, `palette.gd`, `ui_theme.gd`, geradores, validadores e
  `docs/art_v1/**` seguem com SHA256 idêntico ao do Lote 1.

### 4. Incidente do `scenes/main.tscn` (resave do editor às 14:56) e correção

- Depois da entrega do Lote 1 e antes deste ajuste, o **editor do Godot** foi aberto e regravou
  `scenes/main.tscn`, `assets/environment/ground_tileset.tres`,
  `assets/characters/player/player_frames.tres` e `project.godot` (este último com conteúdo
  idêntico ao do manifesto). Não foi o gerador nem nenhum script da entrega.
- O resave deixou uma linha a mais no nó `DemoWorld` de `scenes/main.tscn`:
  `position = Vector2(38, -15)`. Efeito: **39 falhas** nas etapas 1, 2, 3, 4 e 6 — exatamente
  as verificações que comparam posições absolutas no mundo (a primeira foi `Rock_023` a 36,9 px
  do ponto esperado, com tolerância de 6 px em `validate_stage1._find_prop_near`). Nada de
  lógica, arte ou dados de jogo estava errado.
- **Correção**: a linha foi removida. `scenes/main.tscn` voltou a
  `3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`, **byte a byte igual ao
  baseline do manifesto V0** (hash conferido no relatório de integridade e o mesmo das
  referências do Lote 1). A versão quebrada ficou guardada em
  `tools/_preview/backup_batch1_ajuste/main_tscn_atual.bak`, só para diagnóstico — **não** é
  estado desejado.
- **Atenção**: abrir o projeto no editor pode repetir o resave. Se isso acontecer, re-conferir o
  SHA256 de `scenes/main.tscn` antes de rodar a regressão
  (`Get-FileHash scenes/main.tscn -Algorithm SHA256`). O caminho seguro é usar o editor só para
  leitura e rodar sempre as ferramentas por linha de comando.
- Os dois `.tres` de `assets/` regravados no mesmo resave (tileset do chão e `SpriteFrames` do
  jogador) ficaram com formato/ids internos novos do Godot 4.8 — nenhum PNG de `assets/**` mudou,
  a paleta e os validadores seguem verdes e nenhuma cena deixou de carregar.

### 5. Arquivos e ferramentas do ajuste

- **Alterados**: `tools/sylvarn_art.gd` (desenho do Sylvarn), `scripts/combat/battle_scene.gd`
  (`ANIM_LAYOUT` + `_apply_anim_layout`), `scenes/main.tscn` (remoção da linha acidental, volta
  ao baseline) — e, como dependência do gerador, `art/sylvarn/sylvarn_sheet.png` regerado.
  Só comentário: `tools/present_batch1.gd` (aviso de escala legada) e este `README.md`.
- **Novos (tools)**: `tools/present_batch1_ajuste.gd`, `tools/capture_batch1_ajuste.gd`;
  rascunhos em `tools/_preview/`: `fit_check.gd`, `check_anim_layout.gd`, `sylvarn_edges.gd`,
  `debug_stage1.gd`, `run_regression_ajuste.ps1`, `make_integrity_ajuste.ps1`,
  `backup_batch1_ajuste/main_tscn_atual.bak`.
- **Novos (docs)**: 32 capturas `_v2` em `docs/art_v2/captures/`, 15 imagens `_v2`/`*_v2*` em
  `docs/art_v2/presentation/`, `reference/sylvarn_art_ajuste.txt`,
  `reference/sylvarn_sheet_ajuste.png`, `logs/batch1_ajuste_*.log`,
  `logs/batch1_ajuste_hashes_before.txt`, `logs/integrity_batch1_ajuste.txt`.
- **Intocados**: `ART_GUIDELINES.md` (fixado por hash), `docs/art_v1/**`, `docs/ART_AUDIT.md`,
  `docs/audit_v0/**`, `art/varkhan/**`, `art/nerith/**`, `art/kaedron/**`, `art/thalassor/**`,
  `art/sylvarn/sylvarn_frames.tres`, `scenes/combat/battle_scene.tscn`, `project.godot`,
  validadores, gerador de assets, catálogo e regras de batalha.
- **Lote 2 não foi iniciado.** (Até esta entrega; o Lote 2 está na seção seguinte.)

## Lote 2 — Nymbryalis, Zarveth e Caldrak

Três criaturas novas no mesmo contrato técnico do Varkhan e do Lote 1: folha 96×96, 5 animações
(`entrance`, `idle`, `attack`, `hit`, `defeat`), `SpriteFrames` fora de `res://assets/`, arte
100% procedural e determinística (Image + `set_pixel`, sem RNG, sem antialias). Nenhuma regra,
atributo, dano, IA, catálogo, barra de vida, cena de batalha ou validador foi tocado; o Varkhan,
o Lote 1 e as criaturas do PNG 32×32 continuam iguais.

> **Nomes e catálogo**: o id do catálogo da Nymbryalis é `nymbryalis`
> (`display_name` `Nymbryalis`), e é esse id que os arquivos usam (`art/nymbryalis/…`). Ao final
> da revisão do lote, o catálogo foi corrigido para bater com a arte aprovada — Zarveth passou a
> **Fogo** e Nymbryalis a **Água** (elemento único), com as descrições reescritas. Detalhes na
> seção **“Correção de catálogo (pós-Lote 2)”**, no fim deste documento.

### 1. As três criaturas

#### Nymbryalis — caranguejo elemental de água (Água)

- **Conceito**: caranguejo pequeno, de frente, com **patas laterais desproporcionalmente
  grandes** e duas **pinças** erguidas; carapaça robusta (aro duro embaixo, três arcos de
  segmento, crista central, sulcos laterais, brilho molhado), olhos grandes em haste que
  acompanham o ambiente (`gaze`), boca que infla num saco antes do jato (`muzzle`), seis pernas
  laterais articuladas (quadril, joelho visível, ponta) e bolhas/gotas. Agitado, curioso e
  sempre pronto para se mexer: no idle troca de passo para os lados, abre e fecha as pinças,
  olha em volta e solta bolhas. Nada de aranha ou inseto: a silhueta é larga, com pinças em
  “mão” e pernas em “V” invertido.
- **Paleta (10 cores)**: rampa de água do **Elarion** (`0f2a44`, `1b4a7a`, `26689e`, `3a8cc4`,
  `62b4e4`, `b8ecff`, `eafaff`, `102038`, `f5e6a0`) + `7cc8ff` (`ELEM_WATER`). Nenhum hex novo.
- **Animações (30 quadros)**: `idle` 6 @ 7 fps (passinho lateral, pinças abrindo/fechando,
  olhar, piscada no quadro 3, bolhas) · `attack` 8 @ 12 fps com os **dois golpes** do conceito:
  quadros 0–3 = investida lateral com fechada de pinça (estrela de impacto + gotas), quadros
  4–7 = corpo infla, saco da boca e **jato de água** para a esquerda · `hit` 4 @ 12 fps (recua,
  pernas agitadas, impacto na carapaça, clarao `full`/`half`) · `defeat` 6 @ 8 fps (entra na
  concha: `tuck` 0→1, pinças recolhem, hastes somem, último quadro = **concha fechada** com
  bolhas) · `entrance` 6 @ 10 fps (entra rápido pelo lado com riscos de velocidade, freia com
  leque de água na base e ergue as pinças).

#### Zarveth — salamandra elemental de fogo (Fogo)

- **Conceito**: réptil esguio em perfil olhando para a esquerda, corpo longo e baixo, cabeça
  estreita com focinho comprido e rombudo, **olho âmbar de pálpebra caída** (arrogante), quatro
  patas finas com três garras, cauda comprida e grossa na base com a **ponta sempre em
  combustão**, e a **gola de membrana em leque** ao redor do pescoço sustentada por espinhos
  finos, com as bordas tremulando como chamas. **Sem asas e sem chifres**; pele de carvão com
  **veias de lava** no flanco (`veins` 0..1 acende as veias uma a uma). Nada de anatomia canina:
  sem focinho de cachorro, sem pelagem, sem orelhas.
- **Paleta (15 cores)**: carvão/rocha da paleta (`17100b`, `241a12`, `2b1f1a`, `34383d`,
  `6b6258`, `8d939b`, `b0b6bd`, `4a3a2a`) + fogo do Varkhan (`e8632a`, `f79a3c`, `ffd166`,
  `fff3b0`, `c23c1f`) + `a82a1a` (caldrak.dark, veia quase apagada). Nenhum hex novo.
- **Animações (38 quadros)**: `idle` 6 @ 6 fps (respiração rasteira, cabeça, gola abrindo e
  fechando, veias pulsando, ponta da cauda queimando sempre, expressão arrogante) · `attack`
  8 @ 14 fps com os **dois golpes**: quadros 0–3 = abre a gola e dispara a **rajada de calor em
  leque** pela boca (raios + arcos de calor), quadros 4–7 = **arrancada em zigue-zague**
  (`zig`/`dash`, riscos de velocidade) e **chicotada da cauda em brasa** (estrela de impacto na
  ponta, faíscas) · `hit` 4 @ 12 fps (recua, a gola fecha na hora, veias oscilam) · `defeat`
  7 @ 9 fps na sequência do conceito: veias apagam uma a uma, gola murcha e fecha, pele fica
  cinza e opaca (`ash` 0→3), corpo deita com a barriga no chão (`flatten`), sai um fio de fumaça
  e o último quadro vira o rosto com expressão emburrada (`turn`) · `entrance` 6 @ 10 fps (sai
  de um monte de brasas, levanta o corpo e abre a gola em exibição).

#### Caldrak — roedor gigante de fogo (Fogo)

- **Conceito**: o maior roedor do elenco — corpo baixo, pesado e largo, **barriga volumosa**,
  pele grossa e enrugada em cinza de carvão, **placas de rocha vulcânica** nos ombros e nas
  costas (três blocos com veio de magma na fenda), **magma aceso nas dobras** (ombro, quadril,
  linha da barriga), quatro patas curtas e fortes com garras, **cauda longa, grossa e sem
  pelos** com a ponta em brasa, orelhas pequenas, olho pequeno e mal-humorado e os **dois dentes
  frontais enormes para fora, incandescentes como ferro quente** (a assinatura visual). Nada de
  porco, castor ou cachorro: focinho rombudo, sem presas laterais, sem cauda achatada.
- **Paleta (18 cores)**: pele/rocha da paleta (`17100b`, `241a12`, `3a2a1c`, `46301c`,
  `6b6258`, `8d939b`, `2b1f1a`, `34383d`, `6d737b`, `b0b6bd`) + fogo do Caldrak (`d64a24`,
  `f07a34`, `ffc45c`, `ffe9a8`, `a82a1a`) + terra da paleta (`8a6444`, `b98f63`, `cba277`).
  Nenhum hex novo.
- **Animações (31 quadros)**: `idle` 6 @ 4 fps (respiração pesada, orelha e focinho mexendo,
  dentes e magma pulsando, cauda lenta, cara rabugenta) · `attack` 8 @ 10 fps com os **três
  golpes**, todos lentos e pesados: quadros 0–3 = **cava** (corpo afunda, terra voa) e
  **irrompe** numa explosão de terra e magma; quadros 4–5 = **cabeçada** com os dentes
  aquecidos (estrela de impacto); quadros 6–7 = **cospe bolas de magma** pelo focinho (voam,
  deixam rastro e a última fica queimando no chão) · `hit` 4 @ 10 fps (recua pesado, **placas
  vibram** com `plates`, cinza sai do corpo, dentes continuam visíveis) · `defeat` 7 @ 7 fps na
  sequência do conceito: magma esfria, pele fica cinza (`ash`), **desaba de lado**
  (`collapse`), dentes perdem o brilho, fumaça pelo focinho (`smoke`) e ele **tenta se arrastar
  até a toca** (`burrow`/`crawl`) · `entrance` 6 @ 9 fps (sai de um monte de terra, sacode a
  terra, levanta a cabeça mostrando os dentes e assume a postura territorial).

> **Os golpes múltiplos**: a cena de batalha toca **uma** animação `attack` por criatura
> (`battle_scene.gd` não foi mudado nisso). Para caber os dois golpes da Nymbryalis, os dois da
> Zarveth e os três da Caldrak sem tocar em regra, cada `attack` é uma **sequência de tempos**
> dentro da mesma animação (quadros 0–3 / 4–7, 0–3 / 4–7 e 0–3 / 4–5 / 6–7), com marcos visuais
> distintos em cada tempo — `presentation/b2_attack_strips.png` mostra todos os quadros das três.

### 2. Medidas de conteúdo (96×96, todos os quadros de todas as animações)

| Criatura | x | y | Observação |
|---|---|---|---|
| Nymbryalis | 5..91 | 5..86 | bolhas sobem até y 5; pernas/pinças vão de x 5 a x 91 |
| Zarveth | 7..91 | 19..87 | rajada de calor chega a x 7; cauda em brasa até x 91; topo do leque em y 19 |
| Caldrak | 5..91 | 32..91 | toca em x 5, barriga/patas até y 91; cinza do dano sobe até y 32 |

### 3. Escala individual (`ANIM_LAYOUT`)

| Criatura | Escala | Posição | Caixa usada no painel (x / y) | Folga topo / base |
|----------|--------|---------|-------------------------------|-------------------|
| Caldrak | 0.78 | (120, 30.5) | x 86.5..154.3 · y 18.0..64.8 | 18.0 / 1.2 |
| Zarveth | 0.72 | (120, 36) | x 90.5..151.7 · y 15.1..64.8 | 15.1 / 1.2 |
| Nymbryalis | 0.60 | (120, 38) | x 94.2..146.4 · y 12.2..61.4 | 12.2 / 4.6 |

O Lote 1 (Thalassor 0.72, Sylvarn 0.70, Nerith 0.68, Kaedron 0.62) e o Varkhan (0.6667, padrão
do `.tscn`) não mudaram. A ordem de porte agora é **Caldrak > Thalassor = Zarveth > Sylvarn >
Nerith > Varkhan > Kaedron > Nymbryalis** — o maior roedor lê maior que a baleia, a salamandra
longa e baixa ganha espaço para cauda e gola, e o caranguejo lê claramente pequeno, com patas
e pinças inteiras na janela útil (x 0..239, y 0..65, acima do nome em y 66). Conferido para
**todos os quadros das 5 animações** em `tools/_preview/fit_check.gd` (`Estouros: 0`, 8
criaturas) e nos dois painéis (jogador e adversário) em `tools/_preview/check_anim_layout.gd`.

### 4. Recursos, arquivos e ferramentas do Lote 2

| Caminho | O que é |
|---|---|
| `art/nymbryalis/nymbryalis_sheet.png`, `art/zarveth/zarveth_sheet.png`, `art/caldrak/caldrak_sheet.png` | folhas 768×480: 5 linhas × 8 colunas de quadros 96×96 (Nymbryalis usa 6/8/4/6/6; Zarveth e Caldrak 6/8/4/7/6) |
| `art/<id>/<id>_frames.tres` | `SpriteFrames` com `AtlasTexture` por quadro: 30 / 38 / 31 quadros em 5 animações |
| `tools/nymbryalis_art.gd`, `tools/zarveth_art.gd`, `tools/caldrak_art.gd` | compositores (dados de pose + pixels, determinísticos, sem RNG); usam `tools/creature_canvas.gd`, que não mudou |
| `tools/generate_creature_sheets_batch2.gd` | gravador do lote: folhas, `.tres` (2 passadas: PNG → `--import` → `.tres`), prévias em `tools/_preview/` e relatório de conteúdo. O `generate_creature_sheets.gd` do Lote 1 não mudou |
| `tools/present_batch2.gd` | apresentação da arte do lote (sem janela): idle 4×, 5 estados, silhuetas, lineups, tiras de ataque/derrota, escala real e 2× no painel |
| `tools/capture_batch2.gd` | capturas da batalha real do lote (precisa de janela, sem `--headless`) + grades de painéis |
| `docs/art_v2/captures/b2_<id>_1_entrance.png` … `_5_defeat.png` | 15 capturas da tela de batalha (640×360) com cada criatura como jogadora contra o Morvane (PNG 32×32, caminho antigo) |
| `docs/art_v2/captures/b2_<id>_enemy_idle.png`, `_enemy_defeat.png` | 6 recortes do painel adversário (Varkhan × criatura) |
| `docs/art_v2/captures/b2_pair_<a>_<b>_idle.png`, `_attack.png` | 4 capturas de dois pares na mesma batalha: Caldrak × Nymbryalis e Zarveth × Thalassor |
| `docs/art_v2/presentation/<id>_b2_idle.png`, `<id>_b2_states.png` | idle 4× (384×384) e os 5 estados em 2× (984×192) |
| `docs/art_v2/presentation/b2_silhouettes.png`, `b2_silhouettes_with_previous.png` | as três silhuetas pretas (3×, sobre fundo claro) e o elenco completo em silhueta |
| `docs/art_v2/presentation/b2_lineup.png`, `b2_lineup_with_previous.png` | as três (2× e escala real) e o elenco (Varkhan + Lote 1 + Lote 2) em 2× |
| `docs/art_v2/presentation/b2_attack_strips.png`, `b2_defeat_strips.png`, `b2_attack_defeat_art.png` | todos os quadros do ataque e da derrota (2×) e o ataque × derrota por criatura |
| `docs/art_v2/presentation/b2_real_scale_lineup.png`, `b2_zoom2x_lineup.png` | as 8 criaturas animadas no encaixe real do `ANIM_LAYOUT` (1×) e as três do lote ampliadas 2× |
| `docs/art_v2/presentation/<id>_b2_battle_states.png`, `b2_battle_states.png` | os 5 estados no painel real (1×): por criatura e a grade 3 × 5 |
| `docs/art_v2/presentation/b2_battle_lineup.png`, `b2_attack_defeat_battle.png`, `b2_enemy_panels.png`, `b2_pair_panels.png` | os 3 idles no painel (2×), ataque × derrota no painel (2×), os 3 painéis adversários e os dois pares |
| `docs/art_v2/logs/batch2_generate.log`, `batch2_present.log`, `batch2_capture.log`, `batch2_determinism.log` | geração, apresentação, captura e determinismo |
| `docs/art_v2/logs/batch2_regression.log`, `batch2_boot.log`, `batch2_audit_summary.log`, `batch2_audit_detail.log`, `batch2_checks.log` | validadores 1–7 + `validate_v1`, boot, paleta e conferências |
| `docs/art_v2/logs/batch2_hashes_before.txt`, `integrity_batch2.txt` | hashes do estado anterior ao lote e o relatório de integridade |
| `docs/art_v2/logs/catalog_fix_*.log`, `catalog_fix_hashes_before.txt`, `catalog_fix_hashes_after.txt` | **correção de catálogo (pós-Lote 2)**: regressão, boot, paleta, conferências, integridade e os hashes do antes/depois |
| `docs/art_v2/logs/catalog_fix4_*` | **correção de catálogo (pós-Lote 4)**: os mesmos logs da correção (regressão, boot, paleta, conferências, integridade e hashes antes/depois) para Ravok, Myrthalis e Draeven |

**Reproduzir** (mesmos 5 passos do Lote 1, com os scripts do lote):

```powershell
$godot = "C:\Users\Tallys\Documents\Godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch2.gd
& $godot --headless --path . --import
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch2.gd   # agora grava os .tres
& $godot --headless --path . --script res://tools/present_batch2.gd
& $godot --path . --script res://tools/capture_batch2.gd                                 # sem --headless
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/run_regression_batch2.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/make_integrity_batch2.ps1
```

### 5. Integração na batalha (só visual)

- `scripts/combat/battle_scene.gd`: `ANIM_SETS` ganhou `NYMBRYALIS_ID`, `ZARVETH_ID` e
  `CALDRAK_ID` (`res://art/<id>/<id>_frames.tres`) e `ANIM_LAYOUT` ganhou as três entradas da
  tabela da seção 3. Nada mais mudou no script: `_anim_frames`, `_refresh_side`,
  `_apply_anim_layout`, `_play_anim` e `_on_anim_finished` continuam com a mesma lógica — a
  derrota para no último quadro, as demais animações voltam ao `idle`, o `TextureRect` do
  catálogo continua com o PNG 32×32 e `modulate.a = 0`, e quem não está em `ANIM_SETS` (Morvane,
  Draeven, Elarion, Ravok, Myrthalis, Verdaryn) segue exatamente como antes. *(Depois do Lote 3,
  Verdaryn, Elarion e Morvane também entraram em `ANIM_SETS`; restam no PNG 32×32 apenas
  Draeven, Ravok e Myrthalis.)*
- `scenes/combat/battle_scene.tscn`, `scripts/combat/battle_manager.gd`, `battle_ai.gd`,
  `battle_monster.gd`, `monster_catalog.gd`, `assets/monsters/*.tres` e `scenes/main.tscn` **não
  foram alterados** (o `main.tscn` continua no SHA256 do manifesto V0:
  `3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`).
- `tools/_preview/check_batch1_paths.gd` foi ajustado porque o Zarveth **deixou** de ser exemplo
  de monstro sem animação: o teste do caminho antigo agora usa o Draeven. `fit_check.gd` e
  `check_anim_layout.gd` passaram a incluir as três criaturas novas.

### 6. Testes e verificação (tudo re-executado depois da arte final)

- **Validadores** (`logs/batch2_regression.log`): `validate_stage1..7` =
  61+69+139+196+91+194+136 = **886 `[ OK ]` / 0 falhas**; `validate_v1` = **129 `[ OK ]` / 0
  falhas** — exatamente os mesmos números da V1, do Varkhan, do Lote 1 e do ajuste.
- **Paleta** (`logs/batch2_audit_summary.log`): **FAIL=0 | ALERTAS=1** (D-16, alvo 128), 36 PNGs
  / 251 cores em `assets/**`, idêntico à V1 — a arte nova vive em `res://art/`, fora do
  orçamento auditado.
- **Boot headless** (`--quit-after 120`): só o banner do engine (69 bytes).
- **Determinismo** (`logs/batch2_determinism.log`): `generate_creature_sheets_batch2.gd`
  executado duas vezes → **16 de 16** folhas e `SpriteFrames` (8 criaturas × 2 arquivos, as 5
  antigas + as 3 novas) com SHA256 idêntico.
- **Batalha real** (`logs/batch2_capture.log`): 6 linhas `final=defeat … tocando=false
  visivel=true` (as 3 criaturas como jogadora e como adversária, com o encaixe certo em cada
  linha: Nymbryalis `0.6000@(120,38)`, Zarveth `0.7200@(120,36)`, Caldrak `0.7800@(120,30.5)`)
  e os pares Caldrak × Nymbryalis (`0.78` × `0.60`) e Zarveth × Thalassor (`0.72@(120,36)` ×
  `0.72@(120,34)`) confirmando portes diferentes na mesma tela.
- **Conferências headless** (`logs/batch2_checks.log`, rascunhos em `tools/_preview/`):
  `fit_check.gd` = **Estouros: 0** (8 criaturas, todos os quadros); `check_anim_layout.gd` =
  **FALHAS=0** (21 `[ OK ]`: `.tscn` intacto, encaixe nos dois painéis para as 7 criaturas com
  entrada na tabela, sem rotação/flip, par Caldrak × Nymbryalis, troca de monstro no mesmo
  painel e Morvane voltando à escala do `.tscn` — *no Lote 3 esse último teste passou a usar o
  Draeven, porque o Morvane ganhou animação*); `check_batch1_paths.gd` = 18 `[ OK ]` / 0
  falhas; `check_batch2_paths.gd` = **14 `[ OK ]` / 0 falhas** (3 `SpriteFrames` com nomes,
  quadros e loops; Morvane × Draeven no PNG 32×32; cada criatura nova como jogadora com o
  Morvane no caminho antigo; Caldrak × Zarveth com um recurso por painel; Caldrak derrotado
  parado em 6/6; Nymbryalis ataca e volta ao idle; troca de criatura no mesmo painel; os 14
  monstros do catálogo continuam carregando; os 6 monstros sem animação continuam fora de
  `ANIM_SETS`); `check_enemy_defeat.gd` (Varkhan adversário) segue em `defeat` 5/5.
- **Inspeção visual** (obrigatória): conferidas `b2_silhouettes.png` (caranguejo, salamandra e
  roedor lidos só pela silhueta preta), `b2_silhouettes_with_previous.png`,
  `b2_lineup_with_previous.png` (mesma linguagem do Varkhan e do Lote 1),
  `b2_real_scale_lineup.png` (ordem de porte), `b2_zoom2x_lineup.png`, `b2_attack_strips.png`,
  `b2_defeat_strips.png`, as 3 capturas de tela cheia e a grade `b2_battle_states.png`: nomes,
  elementos, barras de HP e rótulos intactos, nenhum quadro corta no painel.
- **Integridade** (`logs/integrity_batch2.txt`): SHA256 contra três referências — (A) estado
  imediatamente anterior ao lote (`logs/batch2_hashes_before.txt`, 33 caminhos), (B) hashes dos
  entregáveis do ajuste do Lote 1 (`logs/integrity_batch1_ajuste.txt`, 90 caminhos) e (C)
  `docs/audit_v0/manifest_before.txt` (342 entradas). Resultado: (A) **5 alterados / 28 iguais**
  — `scripts/combat/battle_scene.gd` (`ANIM_SETS` + `ANIM_LAYOUT`), `docs/art_v2/README.md` e os
  três rascunhos de conferência (`check_batch1_paths.gd`, `check_anim_layout.gd`,
  `fit_check.gd`); (B) **2 alterados / 0 ausentes** — o script da batalha e este README; (C) 19
  alterados (os mesmos 17 do Lote 1 + 2 `.tres` de `assets/` regravados pelo editor no
  incidente das 14:56), **PNGs de `assets/**` diferentes = 0**, `scenes/main.tscn` no hash do
  manifesto V0 e **851** arquivos novos desde a V0. `art/varkhan/**`, `art/nerith/**`,
  `art/kaedron/**`, `art/thalassor/**`, `art/sylvarn/sylvarn_frames.tres`,
  `tools/creature_canvas.gd`, `tools/generate_creature_sheets.gd`, `battle_scene.tscn`,
  `palette.gd`, `ui_theme.gd`, geradores, validadores e `docs/art_v1/**` seguem byte a byte
  iguais.

### 7. Problemas encontrados e correções

1. **Nymbryalis lia como “bolha com chifres”**: as pinças eram um cone só e as pernas ficavam
   escondidas atrás da concha. A pinça virou **mão grande com dois dedos em cunha** que abrem
   em leque com `open`, a palma foi deslocada para o lado da concha e as pernas viraram “V”
   invertido com joelho acima do quadril (três pares em alturas diferentes).
2. **Nymbryalis: borda do quadro** (ataque em x 95, dano em x 0, entrada em x 95): amplitudes
   de `lean`/`crouch` reduzidas, braço da pinça encurtado e abertura máxima dos dedos de 44°
   para 34°. Todo o conteúdo agora fica em x 5..91.
3. **Nymbryalis: pernas subiam acima da concha na derrota**: o `tuck` puxava os joelhos para
   cima; passou a puxá-los para baixo (dentro da concha) e as pinças são omitidas com
   `tuck ≥ 0.80`, deixando o último quadro com a **concha fechada** limpa.
4. **Nymbryalis: jato saía “por cima do corpo”**: a boca foi movida para a borda de baixo da
   carapaça (`ry*0.70`) e o jato parte de lá para a esquerda; o `flash: half` do quadro do jato
   foi removido para não lavar a cena.
5. **Zarveth lia como cachorro de carvão**: cabeça e pescoço grandes e focinho curto. Cabeça
   mais estreita e baixa, focinho comprido e rombudo, pescoço fino, tronco mais longo (rx 16),
   corpo rebaixado (`by` 68), sem orelhas e sem pelagem, cauda mais longa e afilada; a gola foi
   para trás da cabeça (base no ombro) e a rampa de pele passou de marrom para **cinza de
   carvão** (`34383d`).
6. **Zarveth: sinal de `lift` invertido** (o corpo subia na derrota em vez de afundar) e
   chicotada da cauda para o lado errado: `lift` positivo agora **afunda**, a cauda gira para
   cima no golpe (`tail` negativo) e a estrela de impacto passou a ser desenhada na **ponta da
   cauda**.
7. **Zarveth: veias cobrindo o flanco**: eram 5 veias grossas; agora são 4 mais finas, com
   `veins` acendendo uma a uma (é o que apaga na derrota).
8. **Caldrak: explosão de terra desenhada para baixo** (o leque varria 200°→-20° e saía do
   quadro em y 95): o leque passou a varrer 200°→340° (de cima-esquerda a cima-direita) e a
   terra/magma ficam acima do chão.
9. **Caldrak: dentes atravessando o quadro na derrota**: com o corpo desabado a cabeça desce e
   os dentes passavam de y 95. A cabeça foi limitada (`hy ≤ 69.5`) e o comprimento dos dentes
   encolhe com `collapse` (eles encostam no chão em vez de atravessá-lo).
10. **Caldrak: bola de magma e toca fora do quadro** (x 0): o alcance das bolas caiu para
    `4.5 + 1.6·i` px e a toca foi para x 17 com raio menor; o `lean -4` da cabeçada virou -2.5.
11. **`check_batch1_paths.gd` quebrou** porque usava o Zarveth como monstro “sem animação”: o
    teste do caminho antigo passou a usar o **Draeven** (que continua no PNG 32×32).
12. **Caldrak em 0.78 estourava 0.3 px** na base do painel em 5 quadros: a posição vertical
    foi de (120, 31) para **(120, 30.5)** — `Estouros: 0` e 1.2 px de folga na base.
13. **Zarveth pequeno demais no elenco**: a escala subiu de 0.68 para **0.72** (mesma caixa da
    Thalassor), ainda com 1.2 px de folga na base e 15 px no topo.

### 8. Observações

- Os `.tres` de `SpriteFrames` e as folhas ficaram **fora de `res://assets/`**, como no Lote 1;
  o `--import` criou `*.png.import` e `*.uid` para os scripts novos (artefatos de import, sem
  lógica) e eles aparecem como novos no relatório de integridade.
- `docs/art_v2/logs/batch2_hashes_before.txt` guarda o estado **anterior** ao lote (33
  caminhos) — é a referência (A) do relatório de integridade.
- O `ART_GUIDELINES.md` continua **fixado por hash** e não foi editado; a exceção de escala
  fracionária em UI (GR-03/PX-09) segue a mesma justificativa do ajuste do Lote 1, agora com
  três valores a mais na mesma tabela.
- Divergências de catálogo (Zarveth `Grama` × fogo do brief; Nymbryalis `Normal / Água` e
  descrição de “mariposa” × caranguejo; descrição de Caldrak citando “lagarto”) ficaram
  registradas nesta entrega e foram **corrigidas depois**, na seção “Correção de catálogo
  (pós-Lote 2)”.
- **Lote 3 não foi iniciado** (até esta entrega; o Lote 3 está na seção **“Lote 3”** deste documento).

## Correção de catálogo (pós-Lote 2)

Tarefa de **dados**, não de gameplay: só elementos e descrições de Nymbryalis, Zarveth e
Caldrak, em `assets/monsters/*.tres`, mais o espelho no gerador (`MONSTER_SPECS` de
`tools/generate_resources.gd`) e as expectativas do validador da Etapa 7 que conferiam esses
mesmos valores. HP, ataque, defesa, velocidade, `soul_chance`, encontros, XP, almas, arte,
animações, escalas e os outros 11 monstros não mudaram.

| Criatura | Antes | Depois |
|---|---|---|
| Nymbryalis | `element` ausente (= `NORMAL` 3) + `has_secondary_element = true` + `secondary_element = 2` → **Normal / Água** | `element = 2` + `secondary_element = 2`, sem `has_secondary_element` → **Água** (elemento único) |
| Zarveth | `element = 1` + `secondary_element = 1` → **Grama** | `element = 0` + `secondary_element = 0` → **Fogo** |
| Caldrak | `element = 0` + `secondary_element = 0` → **Fogo** | mantido **Fogo** (só a descrição mudou) |

Descrições (estilo do catálogo: ASCII, sem acentos, como os outros 11 `.tres`):

- **Nymbryalis** — antes: “Mariposa das brumas noturnas. As asas deixam um rastro azulado no
  ar.” → agora: “Caranguejo elemental de agua, pequeno, robusto e agitado. Grandes patas
  laterais e pincas expressivas.”
- **Zarveth** — antes: “Criatura espinhosa que se camufla no capim alto. Rija e arisca.” →
  agora: “Salamandra de fogo esguia e veloz. Pele escura com veias incandescentes, gola
  flamejante e cauda em combustao.”
- **Caldrak** — antes: “Lagarto de chifres em brasa, comum nas trilhas ensolaradas da
  floresta.” → agora: “Grande roedor elemental de fogo, robusto e teimoso. Placas vulcanicas,
  magma sob a pele e dois dentes frontais incandescentes.”

**Nome**: o brief de correção grafa “Nymbralis”, mas o projeto inteiro usa **Nymbryalis** — id
`&"nymbryalis"`, `display_name` “Nymbryalis”, `art/nymbryalis/*`, `NYMBRYALIS_ID` em
`battle_scene.gd` e `MonsterCatalog`. Como não há divergência **interna** (nome exibido, id,
catálogo e arte combinam) e renomear id/caminhos mexeria em encontros, almas e saves, nada foi
renomeado.

**Reflexo na interface** (nada de UI editada — tudo vem do recurso): `element_label.text =
monster.get_element_name()` no painel de batalha e `get_element_names()` nas almas. Com isso o
chip de Zarveth passa de “Grama” (verde) para **“Fogo”** (`ff9a6b`), o de Nymbryalis de
“Normal / Água” para **“Água”** (`7cc8ff`) e Caldrak continua “Fogo”. Nymbryalis deixa de ser
dual: o catálogo passa a ter **4 criaturas duais** (Nerith, Elarion, Myrthalis, Draeven) e
**10 de elemento único**.

**Validação desta correção** (`tools/_preview/run_catalog_fix.ps1`, logs
`docs/art_v2/logs/catalog_fix_*.log`):

- `scenes/main.tscn` = `3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`, o hash do
  manifesto V0;
- Etapas 1–7: **886 `[ OK ]` / 0 falhas** (61+69+139+196+91+194+136 — a contagem não mudou, a
  Etapa 7 só atualizou a expectativa de duais); `validate_v1`: **129 `[ OK ]` / 0 falhas**;
- boot headless só com o banner (69 bytes); paleta **FAIL=0 | ALERTAS=1** (36 PNGs / 251 cores,
  o mesmo baseline V1);
- `check_catalog_fix.gd`: 19 `[ OK ]` / `FALHAS=0` — recurso (enum, sem secundário, descrição),
  painel de batalha como jogadora e como adversária (texto **e** cor do chip) e os 11 outros
  monstros com os rótulos de elemento inalterados;
- conferências do Lote 2 repetidas: `fit_check` Estouros 0, `check_anim_layout` 21 OK /
  FALHAS=0, `check_batch1_paths` 18 OK, `check_batch2_paths` 14 OK, `check_enemy_defeat`
  (Varkhan) OK — 72 `[ OK ]` no total de `catalog_fix_checks.log`;
- integridade (`catalog_fix_hashes_before.txt` / `_after.txt`): 628 caminhos nos dois lados,
  **622 iguais / 6 alterados / 0 novos / 0 ausentes** — os 6 são exatamente os desta seção
  (`assets/monsters/{nymbryalis,zarveth,caldrak}.tres`, `tools/generate_resources.gd`,
  `tools/validate_stage7.gd`, `docs/art_v2/README.md`). A comparação ignora `.import`/`.uid`,
  `tools/_preview/**` e `docs/art_v2/logs/catalog_fix*`; `art/**`, `assets/**` (menos os 3
  `.tres`), `scripts/**`, `scenes/**` e os demais `tools/**` estão idênticos.
- O gerador `tools/generate_resources.gd` **não foi executado** (ele regrava também mapas e
  tilesets); o `.tres` foi editado à mão no mesmo formato que o gerador escreve, e o
  `MONSTER_SPECS` foi atualizado junto para que uma futura regeração reproduza os mesmos valores.
- **Lote 3 não foi iniciado** (até esta entrega; o Lote 3 está na seção seguinte).

---

## Lote 3 — Verdaryn, Elarion e Morvane

Três criaturas novas no mesmo contrato técnico do Varkhan e dos Lotes 1 e 2: folha 96×96, 5
animações (`entrance`, `idle`, `attack`, `hit`, `defeat`), `SpriteFrames` fora de
`res://assets/`, arte 100% procedural e determinística (Image + `set_pixel`, sem RNG, sem
antialias). Nenhuma regra, atributo, dano, IA, catálogo, barra de vida, cena de batalha ou
validador de regras foi tocado; o Varkhan, os Lotes 1 e 2 e as criaturas do PNG 32×32
continuam iguais.

> **Catálogo**: as descrições e os elementos dos três `.tres` **já batiam** com a arte aprovada
> (Verdaryn = Grama; Elarion = Água com Fogo secundário, a auréola que queima; Morvane =
> Normal, "fera de chifres e couro grosso"), então **nenhum `.tres`, `generate_resources.gd`,
> `monster_catalog.gd` ou validador de catálogo foi editado** neste lote.

> **Adversário do caminho antigo**: com o Morvane ganhando `SpriteFrames`, o papel de "monstro
> sem animação" nos validadores e nas capturas passou do **Morvane** para o **Draeven** (que
> continua no PNG 32×32). Isso vale para `check_batch1_paths.gd`, `check_batch2_paths.gd`,
> `check_anim_layout.gd`, `fit_check.gd`, `capture_batch1.gd`, `capture_batch1_ajuste.gd` e
> `capture_batch2.gd`. As capturas já guardadas dos Lotes 1 e 2 **não foram refeitas** (são as
> originais, feitas quando o Morvane ainda não animava).

### 1. As três criaturas

#### Verdaryn — guardião folhoso da grama (Grama)

- **Conceito**: guardião baixo e redondo de folhagem: corpo de tronco vegetal com tufos de musgo
  no dorso, **orelhas redondas de folha**, **coroa de três folhas** no topo da cabeça que abre em
  leque (`crown` 0..1), coleira de folhas curtas no ombro, **patas grossas e curtas com três
  dedos** e cauda fina de folha que termina num **broto/flor** (`bud` 0..1). Bochechas menta e
  focinho curto e claro. Lê como guardião do mato, não como um arbusto retangular: a coroa inclina
  com o olhar e a silhueta fica assimétrica.
- **Paleta (18 cores, nenhum hex novo)**: rampa de folha `MONSTER_ART` (`outline 122a14`,
  `deep 2a4f2c`, `dark 3a6e3a`, `mid 528c48`, `light 74ad5e`, `highlight a3cf84`,
  `belly d9ecc0`), `eye 152014`, `accent 8fd0a0` (bochechas), `flower f2cf5b` (broto), terra
  (`soil_light cba277`, `soil b98f63`, `soil_dark 9e7550`, `soil_deep 8a6444`) e rampa seca
  (`dry_gold 9a8442`, `dry_mid 7d5f30`, `dry_dark 5b3c22`, `dry_deep 46301c`).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: respiração lenta, coroa abrindo, broto desabrochando, piscada;
  - `attack` 8 quadros a 12 fps: dois golpes — `0..3` **tempestade de folhas** (leque de folhas
    voando para a esquerda, com rastros e dois arcos de vento), `4..7` **pisada que faz brotar o
    solo** (ondas no chão, torrões jogados para cima e dois brotinhos no ponto do impacto);
  - `hit` 4 quadros a 12 fps: recua, folhas voam e a coroa fecha;
  - `defeat` 7 quadros a 9 fps: murcha — coroa cai sobre o corpo, broto fecha, cores vão para a
    rampa seca e o corpo afunda no monte de terra (último quadro parado);
  - `entrance` 6 quadros a 10 fps: **brota de um monte de terra**, a coroa abre e o broto
    desabrocha até assentar no `idle`.

#### Elarion — espírito-gota de água (Água, Fogo secundário)

- **Conceito**: **gota translúcida flutuante** com espelho branco, duas mãos-orbe soltas e uma
  **auréola em anel com chamas** por cima — o fogo secundário do catálogo vira o halo que queima.
  A cauda se afina numa ponta de aleta; não tem pés, então o corpo balança e gira em vez de
  pisar.
- **Paleta (13 cores, nenhum hex novo)**: rampa de água `MONSTER_ART["elarion"]`
  (`outline 0f2a44`, `deep 1b4a7a`, `dark 26689e`, `mid 3a8cc4`, `light 62b4e4`,
  `highlight b8ecff`, `belly eafaff`), `eye 102038`, `accent f5e6a0` (halo), e as âncoras do
  `palette.gd`: `fire ff9a6b` (`ELEM_FIRE`), `gold_hi ffe680` (`GOLD_BRIGHT`), `gold f0d072`
  (`GOLD_LIGHT`) e `spray 7cc8ff` (`ELEM_WATER`).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: a gota flutua (`bob`), o halo pulsa e queima, a aleta ondula, gotas
    pingam e piscada;
  - `attack` 8 quadros a 12 fps: `0..3` **jato de vapor quente**, `4..7` **estouro do halo** (onda
    em anel);
  - `hit` 4 quadros a 12 fps: recua, o halo apaga e tomba, gotas voam e a onda se espalha;
  - `defeat` 7 quadros a 9 fps: **derrete** — vira poça, o halo cai e apaga, o fogo morre, a cor
    acinza;
  - `entrance` 6 quadros a 10 fps: condensa da poça, sobe como gota e **acende o halo**.

#### Morvane — fera de couro grosso (Normal)

- **Conceito**: quadrúpede maciço de **couro grosso**: tronco com **cúpula no ombro**, duas
  **placas de couro** claras com borda escura no flanco, barriga clara em faixa, **crista de cinco
  espinhos dorsais** que abre (`spines` 0..1), cabeça larga com focinho em cunha, **par de chifres**
  (um grande curvado para cima e para frente, com anel e ponta `accent`, e um menor atrás),
  sobrancelha pesada, duas presas inferiores claras, **patas em coluna com casco** e **cauda
  grossa com clava espinhosa** (três espinhos `accent`). É o bicho mais largo do elenco (ver a
  seção 3).
- **Paleta (9 cores, nenhum hex novo)**: rampa de couro `MONSTER_ART["morvane"]`
  (`outline 2a1c18`, `deep 4f3a34`, `dark 6e544a`, `mid 937468`, `light b89c8c`,
  `highlight dcc6b6`, `belly efdfd2`), `eye 1a1210` e `accent c85a4a` (cascos, pontas dos espinhos,
  garras, presas e clarão do chifre).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: respira, a crista de espinhos abre e fecha, cabeça e cauda balançam,
    piscada;
  - `attack` 8 quadros a 12 fps: `0..3` **cabeçada com os chifres** (onda de impacto em arcos,
    lascas radiais e poeira levantada, com rugido em dois arcos saindo da boca), `4..7` **pisada
    com a pata** (anel e rachaduras no chão + poeira e pedrinhas);
  - `hit` 4 quadros a 12 fps: recua, a crista fecha, a cabeça chicoteia e o corpo assenta no chão;
  - `defeat` 7 quadros a 9 fps: cambaleia, as patas dobram, o corpo desce até o chão e escurece
    (`ash` 0..3 apaga o `accent` e escurece o couro);
  - `entrance` 6 quadros a 10 fps: **levanta de dentro da nuvem de poeira e ruge**.

### 2. Medidas de conteúdo (96×96, todos os quadros das 5 animações)

| Criatura | x | y | Onde bate no limite |
|---|---|---|---|
| Verdaryn | 9..91 | 10..91 | coroa aberta + folhas ao vento chegam ao topo; patas e torrões até a base |
| Elarion | 11..89 | 15..91 | halo com chamas no topo; poça da derrota e gotas até a base |
| Morvane | 1..93 | 21..91 | clava da cauda em x 1, chifre/pata em x 93; patas e pedrinhas até a base |

### 3. Escala individual (`ANIM_LAYOUT`)

| Criatura | Escala | Posição | Caixa no painel (x / y) | Folga topo / base |
|---|---|---|---|---|
| Morvane | 0.82 | (120, 28) | x 81.5..157.7 · y 5.9..64.1 | 5.9 / 1.9 |
| Verdaryn | 0.76 | (120, 30) | x 90.4..153.4 · y 1.1..63.4 | 1.1 / 2.6 |
| Elarion | 0.72 | (120, 33) | x 93.4..150.2 · y 9.2..64.7 | 9.2 / 1.3 |

A ordem de porte agora é **Morvane > Caldrak > Verdaryn > Thalassor = Zarveth = Elarion >
Sylvarn > Nerith > Varkhan > Kaedron > Nymbryalis**: `ANIM_SETS` tem **11 criaturas** e
`ANIM_LAYOUT` tem 10 entradas (o Varkhan segue no padrão do `.tscn`, 0.6667@(120,36)); **Draeven,
Ravok e Myrthalis** continuam no PNG 32×32 do catálogo. Conferido em `tools/_preview/fit_check.gd`
(11 criaturas, **Estouros: 0**) e em `check_anim_layout.gd` nos dois painéis.

### 4. Recursos, arquivos e ferramentas do Lote 3

| Arquivo | Papel |
|---|---|
| `art/verdaryn/`, `art/elarion/`, `art/morvane/` | `*_sheet.png` 768×480 (grade 8×5 de quadros 96×96; 31 quadros usados), `*_frames.tres` (`SpriteFrames` com as 5 animações) e o `*_sheet.png.import` gerado pelo `--import` |
| `tools/verdaryn_art.gd`, `tools/elarion_art.gd`, `tools/morvane_art.gd` | compositores: `PAL` local, `ANIMATIONS` (nomes, linhas, quadros, fps, loop), `KEY_FRAMES` e `POSES`; usam `tools/creature_canvas.gd` (intocado) |
| `tools/generate_creature_sheets_batch3.gd` | gerador (2 passadas, com `--import` no meio); grava folhas e `.tres` |
| `tools/present_batch3.gd` | apresentação (headless): **15 imagens** |
| `tools/capture_batch3.gd` | capturas na **batalha real** (sem `--headless`): **25 telas** em `captures/` + **8 painéis** em `presentation/` |
| `tools/_preview/check_batch3_paths.gd` | conferência headless do lote: **22 `[ OK ]` / 0 falhas** |
| `tools/_preview/run_regression_batch3.ps1` | validadores 1..7, `validate_v1`, hash do `main.tscn`, boot, auditoria de paleta e checks |
| `tools/_preview/make_integrity_batch3.ps1` | determinismo (2 gerações), integridade contra 3 referências e hashes dos entregáveis |
| `docs/art_v2/captures/b3_*.png` | 25 capturas: 5 estados × 3 criaturas, 2 telas de adversário × 3 e 2 pares × 2 estados |
| `docs/art_v2/presentation/b3_*.png`, `<id>_b3_*.png` | 23 imagens: silhuetas, lineups (sozinhas, com os lotes anteriores, escala real e zoom 2×), tiras de ataque/derrota, arte de ataque/derrota, estados, painéis de batalha |
| `docs/art_v2/logs/batch3_*` | `regression`, `boot`, `audit_summary`, `audit_detail`, `checks`, `capture`, `generate`, `present`, `determinism` |

**Reproduzir** (mesmos passos dos lotes anteriores, com os scripts do lote):

```powershell
$godot = "C:\Users\Tallys\Documents\Godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch3.gd
& $godot --headless --path . --import
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch3.gd   # agora grava os .tres
& $godot --headless --path . --script res://tools/present_batch3.gd
& $godot --path . --script res://tools/capture_batch3.gd                                 # sem --headless
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/run_regression_batch3.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/make_integrity_batch3.ps1
```

### 5. Integração na batalha (só visual)

- `scripts/combat/battle_scene.gd`: `ANIM_SETS` ganhou `VERDARYN_ID`, `ELARION_ID` e `MORVANE_ID`
  (`res://art/<id>/<id>_frames.tres`) e `ANIM_LAYOUT` ganhou as três entradas da tabela da seção 3
  (com o comentário da ordem de porte atualizado). Nenhuma outra linha do script mudou:
  `_anim_frames`, `_refresh_side`, `_apply_anim_layout`, `_play_anim` e `_on_anim_finished`
  seguem com a mesma lógica — a derrota para no último quadro, as demais animações voltam ao
  `idle`, o `TextureRect` do catálogo continua com o PNG 32×32 e `modulate.a = 0`, e quem não está
  em `ANIM_SETS` (**Draeven, Ravok, Myrthalis**) segue exatamente como antes.
- `scenes/combat/battle_scene.tscn`, `scripts/combat/battle_manager.gd`, `battle_ai.gd`,
  `battle_monster.gd`, `monster_catalog.gd`, `assets/monsters/*.tres`, `scenes/main.tscn` **não
  foram alterados** — o `main.tscn` continua no SHA256 do manifesto V0
  (`3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`).
- `tools/_preview/check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_anim_layout.gd`,
  `fit_check.gd` e `tools/capture_batch1.gd`, `capture_batch1_ajuste.gd`, `capture_batch2.gd`
  foram ajustados **só** para trocar o adversário do caminho antigo (Morvane, agora animado → o
  Draeven) e para incluir as três criaturas novas nas listas.

### 6. Testes e verificação (tudo re-executado depois da arte final)

- **Validadores** (`logs/batch3_regression.log`): `validate_stage1..7` =
  61+69+139+196+91+194+136 = **886 `[ OK ]` / 0 falhas**; `validate_v1` = **129 `[ OK ]` / 0
  falhas** — os mesmos números da V1, do Varkhan, do Lote 1, do ajuste, do Lote 2 e da correção de
  catálogo.
- **Paleta** (`logs/batch3_audit_summary.log`): **FAIL=0 | ALERTAS=1** (D-16, alvo 128), 36 PNGs /
  251 cores em `assets/**`, idêntico à V1 — a arte nova vive em `res://art/`, fora do orçamento
  auditado; único número que muda no detalhe é o de literais em `tools/*.gd` fora do gerador
  (179 → **229**, os três compositores novos, fora do orçamento de arte).
- **Boot headless** (`--quit-after 120`): só o banner do engine (70 bytes em `logs/batch3_boot.log`).
- **Determinismo** (`logs/batch3_determinism.log`): `generate_creature_sheets_batch3.gd` executado
  duas vezes → **6 de 6** arquivos (3 criaturas × folha + `SpriteFrames`) com SHA256 idêntico.
- **Batalha real** (`logs/batch3_capture.log`): 6 linhas `resultado=2 turnos=5 … final=defeat
  quadro=6/6 tocando=false visivel=true` (as 3 criaturas como jogadora e como adversária, com o
  encaixe certo em cada linha: Verdaryn `0.7600@(120,30)`, Elarion `0.7200@(120,33)`, Morvane
  `0.8200@(120,28)`), e os pares **Morvane × Elarion** (`0.82@(120,28)` × `0.72@(120,33)`) e
  **Elarion × Thalassor** (`0.72@(120,33)` × `0.72@(120,34)`) confirmando portes diferentes na
  mesma tela.
- **Conferências headless** (`logs/batch3_checks.log`): `fit_check.gd` = **Estouros: 0** (11
  criaturas, todos os quadros); `check_anim_layout.gd` = **FALHAS=0** (27 `[ OK ]`: `.tscn` intacto,
  encaixe nos dois painéis das 10 criaturas com entrada na tabela, sem rotação/flip, os pares
  Caldrak × Nymbryalis, troca de monstro no mesmo painel e Draeven sem animação na escala do
  `.tscn`); `check_batch1_paths.gd` = **18 `[ OK ]`**; `check_batch2_paths.gd` = **14 `[ OK ]`**
  (fallback agora Draeven × Ravok); `check_batch3_paths.gd` = **22 `[ OK ]`** (os três
  `SpriteFrames` com nomes, quadros e loops; prancha 768×480 e quadros 96×96; Draeven × Ravok no
  PNG 32×32; cada criatura como jogadora com o Draeven no caminho antigo; cada uma como adversária
  contra o Varkhan; Verdaryn × Morvane com um recurso por painel; Morvane derrotado parado em 6/6;
  Morvane ataca e volta ao idle; troca de criatura no mesmo painel; os 14 monstros do catálogo
  carregando; `ANIM_SETS` com as 3 novas + as 8 anteriores = 11 animados e Draeven, Ravok e
  Myrthalis fora); `check_enemy_defeat.gd` (Varkhan adversário) segue em `defeat` 5/5. Total:
  **81 `[ OK ]` / 0 falhas**.
- **Inspeção visual** (obrigatória): conferidas `b3_silhouettes.png` (guardião folhoso, gota com
  halo e quadrúpede de chifres lidos só pela silhueta preta), `b3_silhouettes_with_previous.png`
  (2192×192), `b3_lineup.png`, `b3_lineup_with_previous.png` (mesma linguagem dos lotes
  anteriores), `b3_real_scale_lineup.png` (ordem de porte), `b3_zoom2x_lineup.png`,
  `b3_attack_strips.png`, `b3_defeat_strips.png`, `b3_attack_defeat_art.png`, as 3 telas de tela
  cheia e a grade `b3_battle_states.png`: nomes, elementos, barras de HP e rótulos intactos,
  nenhum quadro corta no painel.
- **Integridade** (`logs/integrity_batch3.txt`): SHA256 contra três referências — (A) estado
  imediatamente anterior ao lote (`logs/batch3_hashes_before.txt`, 402 caminhos), (B) hashes dos
  entregáveis do Lote 2 (`logs/integrity_batch2.txt`, 91 caminhos) e (C)
  `docs/audit_v0/manifest_before.txt` (342 entradas). Resultado: (A) **10 alterados / 392 iguais /
  0 ausentes** — `scripts/combat/battle_scene.gd`, `docs/art_v2/README.md`, os quatro rascunhos de
  conferência (`check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_anim_layout.gd`,
  `fit_check.gd`), os três scripts de captura antigos (`capture_batch1.gd`,
  `capture_batch1_ajuste.gd`, `capture_batch2.gd`) e o próprio `batch3_hashes_before.txt` (a lista
  de hash inclui uma entrada para si mesma, gravada antes do fecho do arquivo — artefato da coleta,
  não uma alteração do lote); (B) **7
  alterados / 0 ausentes** — o script da batalha, este README, os três scripts de captura antigos e
  `logs/batch2_audit_summary.log` + `logs/batch2_audit_detail.log` (os hashes guardados em
  `integrity_batch2.txt` foram gravados ~17 s antes da última gravação desses dois logs naquela
  rodada; o conteúdo difere só na linha "gerado em"); (C) **24 alterados** — os 19 do Lote 2 mais
  os 5 da correção de catálogo (`assets/monsters/{caldrak,nymbryalis,zarveth}.tres`,
  `tools/generate_resources.gd`, `tools/validate_stage7.gd`); o Lote 3 **não acrescentou nenhum
  caminho novo** a essa lista (o `battle_scene.gd` e este README já vinham alterados dos lotes
  anteriores), **PNGs de `assets/**` diferentes = 0**, `scenes/main.tscn` no
  hash do manifesto V0 e **987** arquivos novos desde a V0 (986 arquivos do lote + o próprio
  `logs/integrity_batch3.txt`, que ainda não existia quando da primeira varredura). `art/varkhan/**`, `art/nerith/**`,
  `art/kaedron/**`, `art/thalassor/**`, `art/sylvarn/**`, `art/nymbryalis/**`, `art/zarveth/**`,
  `art/caldrak/**` (folhas e `SpriteFrames` dos lotes anteriores), `tools/creature_canvas.gd`,
  `tools/generate_creature_sheets.gd`, `tools/generate_creature_sheets_batch2.gd`,
  `tools/generate_pixel_art.gd` (compositor dos PNGs 32×32), `battle_scene.tscn`, `palette.gd`,
  `ui_theme.gd`, `assets/monsters/*.tres`, os validadores e `docs/art_v1/**` seguem byte a byte
  iguais. **97** entregáveis do lote com hash registrado no fim do arquivo.

### 7. Notas, decisões e armadilhas

1. **Quem ficou sem animação**: com Verdaryn, Elarion e Morvane dentro de `ANIM_SETS`, sobram
   **Draeven, Ravok e Myrthalis** no PNG 32×32 do catálogo. Por isso o "monstro sem animação"
   usado como adversário nos testes e nas capturas dos lotes anteriores virou o **Draeven**:
   `check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_anim_layout.gd`, `fit_check.gd`,
   `capture_batch1.gd`, `capture_batch1_ajuste.gd`, `capture_batch2.gd` e `capture_batch3.gd`
   apontam todos para ele (`MonsterCatalog.DRAEVEN_ID`). **As capturas guardadas dos Lotes 1 e 2
   não foram refeitas** — continuam sendo as originais, feitas quando o adversário do caminho
   antigo ainda era o Morvane; um re-run hoje gera telas com o Draeven no lugar dele.
2. **Adversário mais rápido que a criatura**: o Draeven tem velocidade 7, acima de Verdaryn (5),
   Elarion (6) e Morvane (4) — ele age **antes** do jogador. As capturas do lote esperam o turno
   do jogador (`_wait_player_ready`, em `capture_batch3.gd`) antes de apertar "Atacar"; em
   `check_batch1_paths.gd` o passo "Nerith ataca" trocou o Kaedron (4) pela Nerith (8) justamente
   para o jogador ser o mais rápido contra o Draeven.
3. **GDScript não tem continuação de linha com `\`**: condições longas nos scripts novos foram
   quebradas entre parênteses.
4. **`SpriteFrames` guarda `AtlasTexture`**: o tamanho da prancha se lê por
   `atlas.atlas.get_size()` e a região por `frame_tex.region.size` (é o que `check_batch3_paths.gd`
   usa para provar 768×480 e quadros 96×96).
5. **PowerShell**: `foreach (...) { ... } | ...` é erro de parser; o resultado precisa ir antes
   para uma variável (usado nos scripts `.ps1` de regressão e integridade).
6. **Folgas apertadas, mas dentro do limite**: Verdaryn tem 1.1 px no topo (coroa aberta), Elarion
   1.3 px na base (poça da derrota) e Morvane 1.9 px na base (patas/pedrinhas). Qualquer aumento
   de amplitude nessas animações exige re-rodar `fit_check.gd`. As folgas de largura são maiores
   (Morvane é o mais largo: 82.3 px de cada lado).
7. **Catálogo conferido, não editado**: `assets/monsters/{verdaryn,elarion,morvane}.tres` trazem
   descrições e elementos que já descrevem a arte aprovada (incluindo o Fogo secundário do
   Elarion). Nenhum `.tres`, `generate_resources.gd` ou `monster_catalog.gd` mudou neste lote.

### 8. Pendências

- **Lote 4 não foi iniciado** (até esta entrega; o Lote 4 está na seção seguinte).
- As capturas dos Lotes 1 e 2 guardadas em `docs/art_v2/captures/` mostram o Morvane como
  adversário do caminho antigo (são as originais); os scripts desses lotes hoje usam o Draeven
  (depois do Lote 4, uma cópia sintética dele sob o id `NO_ANIM_ID`). Se for preciso que imagem e
  script voltem a bater, basta re-executar `capture_batch1.gd`, `capture_batch1_ajuste.gd` e
  `capture_batch2.gd` — não foi feito neste lote para não alterar entregáveis já fechados.


---

## Lote 4 — Ravok, Myrthalis e Draeven

As **três últimas criaturas do catálogo sem animação**, no mesmo contrato técnico do Varkhan e dos
Lotes 1 a 3: folha 96×96, 5 animações (`entrance`, `idle`, `attack`, `hit`, `defeat`), `SpriteFrames`
fora de `res://assets/`, arte 100% procedural e determinística (Image + `set_pixel`, sem RNG, sem
antialias). Nenhuma regra, atributo, dano, IA, catálogo, barra de vida, cena de batalha ou validador
de regras foi tocado; o Varkhan, os Lotes 1 a 3 e os PNGs 32×32 de `assets/monsters/` continuam
iguais. **Com o Lote 4 os 14 monstros do catálogo têm `SpriteFrames` — a Reforma Visual V2 fecha o
elenco.**

> **Catálogo NÃO editado — três divergências registradas**: as descrições (e, no caso do Ravok, o
> elemento) dos três `.tres` **não** descrevem a arte aprovada neste lote. **Corrigido depois** na
> seção **“Correção de catálogo (pós-Lote 4)”** (elementos e descrições dos três):
>
> | Criatura | Catálogo (`assets/monsters/<id>.tres`) | Arte do Lote 4 |
> |---|---|---|
> | Ravok | Fogo (`element = 0`, secundário 0), "Silhueta em chamas que corre entre as arvores ao anoitecer." | **urso-panda** com haste de bambu (lê como Normal) |
> | Myrthalis | Água + Grama (`2` + `1`), "Flor aquatica que flutua nos brejos da floresta. Acende fraquinha a noite." | **sapo samurai** dos bregos (o elemento Água + Grama bate) |
> | Draeven | Fogo + Água (`0` + `2`), "Serpente alada de escamas rubras e barbatanas. A criatura mais temida da floresta." | **macaco-aranha robô ninja** de aço escuro com fornalha no peito (o Fogo aparece como brasa/faísca) |
>
> **Nenhum `.tres`, `generate_resources.gd` ou `monster_catalog.gd` foi editado** — o lote é só
> visual, como os anteriores. Fica como pendência decidir se as descrições/elementos são
> reescritos (como foi feito no Lote 2 na seção **“Correção de catálogo (pós-Lote 2)”**). O PNG
> legado 32×32 de `assets/monsters/{ravok,myrthalis,draeven}.png` (e a ficha do Draeven) segue
> desenhando a criatura antiga; na batalha quem aparece é o `SpriteFrames` novo.

> **Adversário do caminho antigo virou ficha sintética (`NO_ANIM_ID`)**: com os 14 monstros do
> catálogo animados, **não sobrou nenhuma** ficha real que exercite o caminho antigo (PNG 32×32). Por
> isso `check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_batch3_paths.gd`,
> `check_batch4_paths.gd`, `check_anim_layout.gd` e `capture_batch1.gd`, `capture_batch1_ajuste.gd`,
> `capture_batch2.gd`, `capture_batch3.gd`, `capture_batch4.gd` passaram
> a usar uma **cópia duplicada da ficha do Draeven** com `.id = NO_ANIM_ID` (`&"sem_animacao"`):
> `MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID).duplicate()` e depois `.id = NO_ANIM_ID`.
> O recurso do catálogo **não** é mutado, o id fica fora do catálogo e fora de `ANIM_SETS`, e o
> sprite continua sendo o PNG 32×32 do Draeven. As capturas já guardadas dos Lotes 1 a 3 **não
> foram refeitas** (continuam sendo as originais, feitas quando o adversário do caminho antigo era o
> Morvane / o Draeven do catálogo).

### 1. As três criaturas

#### Ravok — urso-panda do bambu (catálogo: Fogo)

- **Conceito**: urso-panda robusto e brincalhão, de corpo pesado sentado, **patas curtas com
  almofadas rosadas**, focinho branco, **orelhas redondas** e **manchas oculares escuras**; carrega
  no ombro uma **haste de bambu gigante** (nós, faixa de luz e folhas na ponta) e, no `idle`,
  mastiga um broto de bambu. Lê como panda brincalhão, não como silhueta de fogo: a chama do
  catálogo não aparece na arte (ver a divergência acima).
- **Paleta (14 cores, nenhum hex novo)**: rampa de mamífero neutro `MONSTER_ART["morvane"]`
  (`outline 2a1c18`, `fur_deep 4f3a34`, `fur_dark 6e544a`, `fur_mid 937468`, `white_dark b89c8c`,
  `white_mid dcc6b6`, `white efdfd2`, `accent c85a4a`, `eye 1a1210`) mais as âncoras de
  folha/bambu de `scripts/art/palette.gd` (`bamboo_hi 74bd5c`, `bamboo_light 66a84f`,
  `bamboo_mid 4d8a3f`, `bamboo_dark 2b5a30`, `bamboo_deep 1f4529`).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: mastiga um broto de bambu, respira, orelhas e cabeça balançam, piscada;
  - `attack` 8 quadros a 12 fps: dois golpes de bambu — `0..3` **marreta descendente** (haste sobe
    e desce com rastro, choque no chão e folhas soltas), `4..7` **varredura ascendente** (mesma
    haste em arco, segundo choque);
  - `hit` 4 quadros a 12 fps: recua com a haste chicoteando, orelhas para trás e folhas voando;
  - `defeat` 7 quadros a 9 fps: **senta pesado, a haste escorrega e cai, adormece soltando "Z"s**
    (último quadro parado);
  - `entrance` 6 quadros a 10 fps: **cai do alto com o bambu erguido**, aterrissa com squash e
    comemora.

#### Myrthalis — sapo samurai dos bregos (Água + Grama)

- **Conceito**: sapo de corpo baixo e largo em teal, cabeça larga com olhos salientes, **papo
  claro que infla no coaxo**, boca de sapo e pés com natatórias. **Armadura de lírio**: kasa de
  folha de lírio (com entalhe, nervuras e a flor rosa na aba), ombreira e saia de placas de lírio,
  cinto de cipó com nó e pontas soltas que balançam. **Arma: espada de bambu com lâmina de água**
  (crescente azul na borda de corte) e gotas escorrendo da ponta.
- **Paleta (23 cores, nenhum hex novo)**: rampa de água `MONSTER_ART["myrthalis"]` (`outline 102a2a`,
  `eye 0e2020`, `teal_deep 1d4f52`, `teal_dark 27706e`, `teal_mid 3a938a`, `teal_light 62b8a8`,
  `teal_hi b0e8d8`, `belly e8fff4`, `accent f0a8c0`, `pink e87ba6`, `gold ffd95e`) mais as âncoras
  de folha/flor/água de `scripts/art/palette.gd` (`leaf_deep 1f4529`, `leaf_dark 2a5e35`,
  `leaf_mid 377a42`, `leaf_light 4f9a52`, `leaf_hi 74b968`, `bamboo_dark 2b5a30`,
  `bamboo_mid 4d8a3f`, `bamboo_light 66a84f`, `bamboo_hi 74bd5c`, `water 7cc8ff`,
  `water_hi b0e8d8`, `water_white e8fff4`).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: respira, **o papo infla no coaxo**, os olhos piscam, a kasa inclina e
    gotas escorrem da espada;
  - `attack` 8 quadros a 12 fps: `0..3` **corte vertical descendente** (rastro de água e gotas),
    `4..7` **varredura ascendente** (onda de choque no chão e respingo);
  - `hit` 4 quadros a 12 fps: recua, a kasa voa para trás, cipos chicoteiam e gotas voam;
  - `defeat` 7 quadros a 9 fps: **ajoelha apoiado na espada fincada**, o papo esvazia, a poça
    cresce e sobem bolhas;
  - `entrance` 6 quadros a 10 fps: **pula do alto com a espada erguida**, aterrissa respingando e
    assenta.

#### Draeven — macaco-aranha robô ninja de aço (catálogo: Fogo + Água)

- **Conceito**: macaco-aranha **robô** de aço escuro: tronco curvo com placa no dorso, capuz de aço
  com **visor de brasa** e pontas varridas para trás, mandíbula de placa, **fornalha redonda no
  peito** (aro, grelha e brasa que pulsa), **cachecol de fumaça** que sai da nuca, dois braços longos
  com garras de três dedos, **duas pernas de aranha nas costas** (hastes finas com gancho
  incandescente) e pernas curtas digitígradas com pés de garra. É a maior divergência de conceito do
  lote: a ficha de `assets/monsters/draeven.tres` descreve uma serpente alada de escamas rubras — o
  desenho seguiu o pedido do Lote 4 (robô ninja de aço), e a divergência está registrada aqui (e
  citada no cabeçalho de `tools/draeven_art.gd`).
- **Paleta (20 cores, nenhum hex novo)**: rampa de fogo de `MONSTER_ART["draeven"]` (`outline 2b1010`,
  `void 17100b`, `eye 1f1010`, `fire_deep 6e1e22`, `fire_dark 9c2e30`, `fire_mid c84a3e`,
  `fire_light e8735a`, `fire_hi ffae80`, `fire_core ffdcc0`, `fire_gold ffd166`, `belly ffdcc0`)
  mais as âncoras de aço e fumaça de `scripts/art/palette.gd` (`steel_deep 34383d`,
  `steel_dark 6d737b`, `steel_mid 8d939b`, `steel_light b0b6bd`, `steel_hi a9c7d6`,
  `smoke_dark 9a948c`, `smoke_mid b9b4ab`, `smoke_light d9cbb0`, `smoke_hi f5f2e6`).
- **Animações (`KEY_FRAMES` 6 / 8 / 4 / 7 / 6 = 31 quadros)**:
  - `idle` 6 quadros a 6 fps: respira, **a brasa da fornalha pulsa**, o cachecol de fumaça balança,
    as pernas de aranha abrem e fecham e a mandíbula range;
  - `attack` 8 quadros a 12 fps: golpe preciso e rápido — puxa o braço, **corta em arco descendente
    com rastro quente e faíscas**, emenda uma **varredura ascendente** e volta à guarda;
  - `hit` 4 quadros a 12 fps: recua, o visor falha, o cachecol chicoteia e faíscas voam;
  - `defeat` 7 quadros a 9 fps: **ajoelha, a fornalha apaga (brasa → cinza)**, o fumo rareia, as
    pernas de aranha caem e o visor se apaga;
  - `entrance` 6 quadros a 10 fps: **cai do alto com as pernas de aranha abertas**, aterrissa com
    anel de poeira e faíscas e se recompõe.

### 2. Medidas de conteúdo (96×96, todos os quadros das 5 animações)

| Criatura | x | y | Onde bate no limite |
|---|---|---|---|
| Ravok | 6..93 | 4..93 | haste de bambu erguida (ataque/entrada) chega perto do topo; patas e folhas até a base |
| Myrthalis | 11..92 | 8..93 | espada erguida no pulo de entrada; poça da derrota e respingos até a base |
| Draeven | 16..88 | 10..90 | pontas do capuz/garras no topo; pés e anel de poeira até a base |

### 3. Escala individual (`ANIM_LAYOUT`)

| Criatura | Escala | Posição | Caixa no painel (x / y) | Folga topo / base |
|---|---|---|---|---|
| Ravok | 0.70 | (120, 32) | x 90.6..152.2 · y 1.2..64.2 | 1.2 / 1.8 |
| Myrthalis | 0.68 | (120, 33) | x 94.8..150.6 · y 5.8..64.3 | 5.8 / 1.7 |
| Draeven | 0.66 | (120, 34) | x 98.9..147.1 · y 8.9..62.4 | 8.9 / 3.6 |

A ordem de porte agora é **Morvane > Caldrak > Verdaryn > Thalassor = Zarveth = Elarion >
Sylvarn = Ravok > Nerith = Myrthalis > Varkhan > Draeven > Kaedron > Nymbryalis**: `ANIM_SETS` tem
**14 criaturas** (todas as do catálogo) e `ANIM_LAYOUT` tem 13 entradas (o Varkhan segue no padrão do
`.tscn`, 0.6667@(120,36)). Conferido em `tools/_preview/fit_check.gd` (14 criaturas, **Estouros: 0**)
e em `check_anim_layout.gd` nos dois painéis.

### 4. Recursos, arquivos e ferramentas do Lote 4

| Arquivo | Papel |
|---|---|
| `art/ravok/`, `art/myrthalis/`, `art/draeven/` | `*_sheet.png` 768×480 (grade 8×5 de quadros 96×96; 31 quadros usados), `*_frames.tres` (`SpriteFrames` com as 5 animações) e o `*_sheet.png.import` gerado pelo `--import` |
| `tools/ravok_art.gd`, `tools/myrthalis_art.gd`, `tools/draeven_art.gd` | compositores: `PAL` local, `ANIMATIONS` (nomes, linhas, quadros, fps, loop), `KEY_FRAMES` e `POSES`; usam `tools/creature_canvas.gd` (intocado) |
| `tools/generate_creature_sheets_batch4.gd` | gerador (2 passadas, com `--import` no meio); grava folhas e `.tres` |
| `tools/present_batch4.gd` | apresentação (headless): **15 imagens** |
| `tools/capture_batch4.gd` | capturas na **batalha real** (sem `--headless`): **25 telas** em `captures/` + **8 painéis** em `presentation/` |
| `tools/_preview/check_batch4_paths.gd` | conferência headless do lote: **23 `[ OK ]` / 0 falhas** |
| `tools/_preview/run_regression_batch4.ps1` | validadores 1..7, `validate_v1`, hash do `main.tscn`, boot, auditoria de paleta e checks |
| `tools/_preview/make_integrity_batch4.ps1` | determinismo (2 gerações), integridade contra 3 referências e hashes dos entregáveis |
| `docs/art_v2/captures/b4_*.png` | 25 capturas: 5 estados × 3 criaturas, 2 telas de adversário × 3 e 2 pares × 2 estados |
| `docs/art_v2/presentation/b4_*.png`, `<id>_b4_*.png` | **23 imagens**: 15 de `present_batch4.gd` (`<id>_b4_idle` e `<id>_b4_states` ×3, `b4_silhouettes`, `b4_silhouettes_cast`, `b4_lineup`, `b4_lineup_cast`, `b4_attack_strips`, `b4_defeat_strips`, `b4_attack_defeat_art`, `b4_real_scale_lineup`, `b4_zoom2x_lineup`) e 8 painéis recortados por `capture_batch4.gd` (`<id>_b4_battle_states` ×3, `b4_battle_states`, `b4_battle_lineup`, `b4_attack_defeat_battle`, `b4_enemy_panels`, `b4_pair_panels`) |
| `docs/art_v2/logs/batch4_*` | `regression`, `boot`, `audit_summary`, `audit_detail`, `checks`, `capture`, `generate`, `present`, `determinism`, `hashes_before` e `integrity_batch4.txt` |

**Reproduzir** (mesmos passos dos lotes anteriores, com os scripts do lote):

```powershell
$godot = "C:\Users\Tallys\Documents\Godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch4.gd
& $godot --headless --path . --import
& $godot --headless --path . --script res://tools/generate_creature_sheets_batch4.gd   # agora grava os .tres
& $godot --headless --path . --script res://tools/present_batch4.gd
& $godot --path . --script res://tools/capture_batch4.gd                                 # sem --headless
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/run_regression_batch4.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/_preview/make_integrity_batch4.ps1
```

### 5. Integração na batalha (só visual)

- `scripts/combat/battle_scene.gd`: `ANIM_SETS` ganhou `RAVOK_ID`, `MYRTHALIS_ID` e `DRAEVEN_ID`
  (`res://art/<id>/<id>_frames.tres`) e `ANIM_LAYOUT` ganhou as três entradas da tabela da seção 3
  (com o comentário da ordem de porte atualizado). Nenhuma outra linha do script mudou:
  `_anim_frames`, `_refresh_side`, `_apply_anim_layout`, `_play_anim` e `_on_anim_finished` seguem
  com a mesma lógica — a derrota para no último quadro, as demais animações voltam ao `idle`, o
  `TextureRect` do catálogo continua com o PNG 32×32 e `modulate.a = 0`. Com as três entradas,
  `ANIM_SETS` cobre **os 14 monstros do catálogo**; quem não está na tabela (na prática, só o id
  sintético `NO_ANIM_ID` dos testes) cai no caminho antigo, exatamente como antes.
- `scenes/combat/battle_scene.tscn`, `scripts/combat/battle_manager.gd`, `battle_ai.gd`,
  `battle_monster.gd`, `monster_catalog.gd`, `assets/monsters/*.tres`, `scenes/main.tscn` **não
  foram alterados** — o `main.tscn` continua no SHA256 do manifesto V0
  (`3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`), conferido antes e depois do
  `--import` que gerou os `.uid` de `present_batch4.gd` e `capture_batch4.gd`.
- `tools/_preview/check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_batch3_paths.gd`,
  `check_anim_layout.gd` e `tools/capture_batch1.gd`, `capture_batch1_ajuste.gd`,
  `capture_batch2.gd`, `capture_batch3.gd` foram ajustados **só** para trocar o adversário do
  caminho antigo (o Draeven do catálogo, agora animado → a **cópia sintética** `NO_ANIM_ID`) e para
  incluir as três criaturas novas nas listas; `fit_check.gd` só entrou na lista das 14 criaturas
  animadas (não usa `NO_ANIM_ID`). `capture_*` também deixou de chamar
  `confirm_monster_selection` (a batalha passou a ser montada por `GameState.clear_selection()` +
  `battle.start_battle(player, opponent)` com a ficha já resolvida).

### 6. Testes e verificação (tudo re-executado depois da arte final)

- **Validadores** (`logs/batch4_regression.log`): `validate_stage1..7` =
  61+69+139+196+91+194+136 = **886 `[ OK ]` / 0 falhas**; `validate_v1` = **129 `[ OK ]` / 0
  falhas** — os mesmos números da V1, do Varkhan e dos Lotes 1 a 3.
- **Paleta** (`logs/batch4_audit_summary.log`): **FAIL=0 | ALERTAS=1** (D-16, alvo 128), 36 PNGs /
  251 cores em `assets/**`, idêntico à V1 — a arte nova vive em `res://art/`, fora do orçamento
  auditado; no detalhe (`logs/batch4_audit_detail.log`) o único número que muda é o de literais em
  `tools/*.gd` fora do gerador (229 → **292**, os três compositores novos e os scripts do lote, fora
  do orçamento de arte).
- **Boot headless** (`--quit-after 120`): só o banner do engine (69 bytes em `logs/batch4_boot.log`).
- **Determinismo** (`logs/batch4_determinism.log`): `generate_creature_sheets_batch4.gd` executado
  duas vezes → **6 de 6** arquivos (3 criaturas × folha + `SpriteFrames`) com SHA256 idêntico.
- **Batalha real** (`logs/batch4_capture.log`): 6 linhas de conferência — cada criatura como
  jogadora (`resultado=2 turnos=4/5/4`) e como adversária —, todas com `final=defeat quadro=6/6
  tocando=false visivel=true` e o encaixe certo em cada linha: Ravok `0.7000@(120,32)`, Myrthalis
  `0.6800@(120,33)`, Draeven `0.6600@(120,34)`; e os pares **Ravok × Caldrak** (`0.70@(120,32)` ×
  `0.78@(120,30.5)`) e **Draeven × Myrthalis** (`0.66@(120,34)` × `0.68@(120,33)`). 25 capturas + 8
  painéis gravados.
- **Conferências headless** (`logs/batch4_checks.log`): `fit_check.gd` 14 criaturas **Estouros: 0**;
  `check_anim_layout.gd` **35 `[ OK ]` / FALHAS=0**; `check_batch1_paths.gd` 18 `[ OK ]`;
  `check_batch2_paths.gd` 14 `[ OK ]`; `check_batch3_paths.gd` 22 `[ OK ]`; `check_batch4_paths.gd`
  **23 `[ OK ]`** (SpriteFrames 768×480 / quadros 96×96 / 6-8-4-7-6 quadros, `NO_ANIM_ID` no caminho
  antigo, painel adversário, derrota presa no último quadro, ataque → idle, troca de criatura no
  mesmo painel, `ANIM_SETS` com as 14 e `ANIM_LAYOUT` com Ravok 0.70@(120,32), Myrthalis
  0.68@(120,33), Draeven 0.66@(120,34)); `check_enemy_defeat.gd` (Varkhan adversário) segue em
  `defeat` 5/5. Total: **112 `[ OK ]` / 0 falhas**.
- **Inspeção visual** (obrigatória): conferidas `b4_silhouettes.png` (panda com bambu, sapo com kasa,
  robô com pernas de aranha lidos só pela silhueta preta), `b4_silhouettes_cast.png` e
  `b4_lineup_cast.png` (2792×192, **os 14 do catálogo**), `b4_lineup.png`, `b4_real_scale_lineup.png`
  (ordem de porte), `b4_zoom2x_lineup.png`, `b4_attack_strips.png`, `b4_defeat_strips.png`,
  `b4_attack_defeat_art.png`, as 3 telas de tela cheia e `b4_battle_states.png`: nomes, elementos,
  barras de HP e rótulos intactos, nenhum quadro corta no painel.
- **Integridade** (`logs/integrity_batch4.txt`): SHA256 contra três referências — (A) estado
  imediatamente anterior ao lote (`logs/batch4_hashes_before.txt`, 864 caminhos), (B) hashes dos
  entregáveis do Lote 3 (`logs/integrity_batch3.txt`, 97 caminhos) e (C)
  `docs/audit_v0/manifest_before.txt` (342 entradas). Resultado: (A) **11 alterados / 851 iguais /
  2 ausentes** — `scripts/combat/battle_scene.gd`, `docs/art_v2/README.md`, os cinco rascunhos de
  conferência (`check_batch1_paths.gd`, `check_batch2_paths.gd`, `check_batch3_paths.gd`,
  `check_anim_layout.gd`, `fit_check.gd`) e os quatro scripts de captura antigos (`capture_batch1.gd`,
  `capture_batch1_ajuste.gd`, `capture_batch2.gd`, `capture_batch3.gd`); os dois **ausentes** são
  rascunhos temporários que existiam quando da coleta dos hashes e foram apagados na limpeza
  (`tools/_preview/_imp_before.txt` e `_imp_after.txt`); (B) **6 alterados / 0 ausentes** — o script
  da batalha, este README e os quatro scripts de captura antigos; (C) **24 alterados / 0 ausentes**
  — exatamente os mesmos 24 da entrega do Lote 3 (19 do Lote 2 + 5 da correção de catálogo): o Lote
  4 **não acrescentou nenhum caminho novo** a essa lista, **PNGs de `assets/**` diferentes = 0**,
  `scenes/main.tscn` no hash do manifesto V0 e **1165** arquivos novos desde a V0 (acumulado dos
  Lotes 1 a 4; fora `.godot/` e `tools/_preview/`, e o último é o próprio
  `logs/integrity_batch4.txt`, que não existia na primeira varredura). `art/varkhan/**` até
  `art/morvane/**` (folhas e `SpriteFrames` dos lotes anteriores),
  `tools/creature_canvas.gd`, `tools/generate_creature_sheets.gd` e os
  `generate_creature_sheets_batch{2,3}.gd`, `tools/generate_pixel_art.gd`, `battle_scene.tscn`,
  `palette.gd`, `ui_theme.gd`, `assets/monsters/*.tres`, os validadores e `docs/art_v1/**` seguem
  byte a byte iguais. **103** entregáveis do lote com hash registrado no fim do arquivo.

### 7. Notas, decisões e armadilhas

1. **Ninguém ficou sem animação**: com Ravok, Myrthalis e Draeven dentro de `ANIM_SETS`, **todas as
   14 fichas do catálogo** têm `SpriteFrames`. O caminho antigo (PNG 32×32 do catálogo) passou a ser
   exercitado por uma **cópia duplicada da ficha do Draeven** com `.id = NO_ANIM_ID`
   (`&"sem_animacao"`), fora do catálogo e fora de `ANIM_SETS`. O padrão é o mesmo nos cinco
   validadores (`check_batch{1,2,3,4}_paths.gd` e `check_anim_layout.gd`; o `fit_check.gd` só lista
   as 14 criaturas animadas) e nos cinco `capture_batch*.gd`:
   `var ficha: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID).duplicate()` e
   `ficha.id = NO_ANIM_ID`. O recurso do catálogo **nunca** é mutado.
2. **Os scripts de captura não usam mais `confirm_monster_selection`**: com a ficha sintética o
   caminho pela UI não resolve o adversário, então `capture_batch{1,1_ajuste,2,3}.gd` passaram a
   montar a batalha por `GameState.clear_selection()` + `battle.start_battle(player_id, opponent_id)`
   (o mesmo caminho de `start_battle` usado nos testes), e o `capture_batch4.gd`, novo, já nasceu
   assim. Nenhuma lógica do jogo mudou.
3. **Divergências de catálogo registradas, não corrigidas**: as descrições de Ravok ("silhueta em
   chamas"), Myrthalis ("flor aquática") e Draeven ("serpente alada de escamas rubras") **não**
   descrevem a arte aprovada; o Ravok também tem `element = FIRE` no `.tres` e a arte lê como Normal
   (panda). O lote é só visual e **não editou nenhum `.tres`**; a decisão de reescrever descrições e
   elementos fica para um passo posterior, como foi a **“Correção de catálogo (pós-Lote 2)”** — e
   saiu na seção **“Correção de catálogo (pós-Lote 4)”** (elementos e descrições corrigidos).
4. **Draeven: arte nova × PNG legado**: os dois desenhos do Draeven são coisas diferentes — o
   `SpriteFrames` novo é o macaco-aranha robô ninja de aço e o PNG 32×32 de
   `assets/monsters/draeven.png` (mais a descrição do `.tres`) é a criatura antiga. Na batalha vale o
   `SpriteFrames`; fora da batalha (ícones do catálogo) continua o PNG legado, como nos lotes
   anteriores.
5. **`.uid` dos scripts novos**: `present_batch4.gd` e `capture_batch4.gd` ganharam `.uid` no
   `--import` desta rodada; o `scenes/main.tscn` teve o SHA256 conferido antes e depois do
   `--import` e não mudou (segue o do manifesto V0).
6. **Folgas apertadas, mas dentro do limite**: Ravok tem 1.2 px no topo (haste de bambu erguida) e
   1.8 px na base; Myrthalis 1.7 px na base (poça da derrota); Draeven é o mais folgado
   (8.9 px no topo, 3.6 px na base). Qualquer aumento de amplitude nessas animações exige re-rodar
   `fit_check.gd`.
7. **`art/` continua fora do orçamento auditado**: as folhas novas vivem em `res://art/<id>/`, então
   a auditoria V1 segue com 36 PNGs / 251 cores em `assets/**`. O único número que muda no detalhe
   são os literais de cor em `tools/*.gd` (fora do gerador), que não fazem parte do orçamento de arte.

### 8. Pendências

- **Descrições/elementos divergentes no catálogo** (Ravok, Myrthalis, Draeven — ver a tabela da
  abertura do lote): decidir se o catálogo é reescrito para a arte aprovada (padrão da “Correção de
  catálogo (pós-Lote 2)”) ou se a arte é que deve mudar. Nada foi editado neste lote — a decisão
  saiu depois na seção **“Correção de catálogo (pós-Lote 4)”** (elementos e descrições corrigidos).
- **PNGs 32×32 legados**: `assets/monsters/{ravok,myrthalis,draeven}.png` continuam sendo os
  desenhos antigos (ícones do catálogo); só a batalha usa a arte nova.
- As capturas dos Lotes 1 a 3 guardadas em `docs/art_v2/captures/` mostram o adversário do caminho
  antigo de cada época (Morvane nas dos Lotes 1 e 2, Draeven nas do Lote 3); os scripts de hoje usam
  a ficha sintética `NO_ANIM_ID`. Re-executar os `capture_batch*.gd` antigos atualizaria as imagens,
  e não foi feito para não alterar entregáveis já fechados.
- **Fim da Reforma Visual V2**: com o Lote 4, todos os 14 monstros do catálogo têm `SpriteFrames`
  próprios. Não há lote 5 previsto.


---

## Correção de catálogo (pós-Lote 4)

Tarefa de **dados**, não de gameplay: só os elementos e as descrições de **Ravok**, **Myrthalis** e
**Draeven**, em `assets/monsters/*.tres`, mais o espelho no gerador (`MONSTER_SPECS` de
`tools/generate_resources.gd`) e as expectativas do validador da Etapa 7 que conferiam esses mesmos
valores. IDs, `display_name`, HP, ataque, defesa, velocidade, `soul_chance`, habilidades, encontros,
pesos, regiões, XP, almas, arte, `SpriteFrames`, animações, escalas, cenas, scripts de jogo e os
outros 11 monstros **não** mudaram. Nenhuma arte nova foi produzida e nenhuma etapa nova de reforma
visual foi iniciada — segue valendo o **fim da Reforma Visual V2** (14/14 criaturas com
`SpriteFrames`).

Enumeração conferida em `scripts/monsters/monster_data.gd`:
`enum Element { FIRE = 0, GRASS = 1, WATER = 2, NORMAL = 3 }`. Convenção do catálogo: `element` é
sempre o principal (é o que define a cor do chip na seleção e na batalha);
`has_secondary_element` liga o segundo elemento e `secondary_element` guarda o valor dele (só vale
quando `has_secondary_element` é true e o valor difere do principal — ver `is_dual_element()`).

| Criatura | Antes | Depois |
|---|---|---|
| Ravok | `element = 0` + `secondary_element = 0`, sem `has_secondary_element` → **Fogo** | sem `element`/`secondary_element` (= `NORMAL` 3) → **Normal**, elemento único |
| Myrthalis | `element = 2` + `has_secondary_element = true` + `secondary_element = 1` → **Água / Grama** | **mantido Água / Grama** (só a descrição mudou) |
| Draeven | `element = 0` + `has_secondary_element = true` + `secondary_element = 2` → **Fogo / Água** | `element = 0` + `has_secondary_element = true`, sem `secondary_element` (= `NORMAL` 3) → **Fogo / Normal** |

**Formato do `.tres`**: o `ResourceSaver` omite propriedades iguais ao padrão do script. Por isso o
`ravok.tres` perdeu as duas linhas de elemento (igual ao `kaedron.tres`, que também é Normal) e o
`draeven.tres` perdeu `secondary_element = 2` — o secundário Normal fica implícito no padrão de
`MonsterData.secondary_element`. Não é dado faltando: o Draeven continua `is_dual_element() == true`
e `secondary_element == Element.NORMAL` é conferido pelo `validate_stage7.gd` e pelo
`tools/_preview/check_catalog_fix4.gd`. O formato foi conferido **antes** de editar com uma sonda
descartável (gravada em `user://` e apagada), que salvou `MonsterData` Normal e Fogo + Normal pelo
mesmo `ResourceSaver` usado pelo gerador.

Descrições (estilo do catálogo: ASCII, sem acentos, como as dos outros 11 `.tres`):

- **Ravok** — antes: “Silhueta em chamas que corre entre as arvores ao anoitecer.” → agora:
  “Urso-panda robusto e brincalhao que vive entre os bambus. Forte, calmo e adora brincar com a
  haste.” (urso/panda, porte robusto, brincalhão, bambu).
- **Myrthalis** — antes: “Flor aquatica que flutua nos brejos da floresta. Acende fraquinha a
  noite.” → agora: “Sapo samurai dos brejos com armadura de vitoria-regia. Disciplinado, luta com
  espada de bambu e lamina de agua.” (sapo samurai, armadura de vitória-régia, espada de bambu com
  lâmina de água, disciplina).
- **Draeven** — antes: “Serpente alada de escamas rubras e barbatanas. A criatura mais temida da
  floresta.” → agora: “Ninja robo de aco escuro, com fornalha incandescente no peito. Bracos
  longos, cauda preensil e lenco de fumaca.” (ninja robótico de aço escuro, fornalha incandescente
  no peito, braços longos, cauda preênsil, lenço de fumaça).

**Reflexo na interface** (nada de UI editada — tudo vem do recurso): na seleção inicial o cartão usa
`monster.get_element_name()` e `_element_color_for()`, e o painel de batalha usa
`element_label.text = monster.get_element_name()` com `ELEMENT_COLORS[monster.element]` (sempre o
elemento **principal**). Com isso o chip de **Ravok** passa de “Fogo” (`ff9a6b`) para **“Normal”**
(`d9cbb0`, `Palette.ELEM_NORMAL`) nas duas telas; **Myrthalis** continua “Água / Grama” (`7cc8ff`);
**Draeven** passa de “Fogo / Água” para **“Fogo / Normal”** e mantém a cor de Fogo (`ff9a6b`), porque
o principal não mudou. As almas (`SoulData.from_monster_data`) copiam os nomes dos elementos, então
uma alma de Draeven obtida daqui em diante nasce como “Fogo / Normal”; almas já gravadas em save
antigo não são migradas (não há save no repositório). O catálogo continua com **4 criaturas duais**
(Nerith, Elarion, Myrthalis, Draeven) e **10 de elemento único** — nada mudou nas duais além do
secundário do Draeven.

**Validação desta correção** (`tools/_preview/run_catalog_fix4.ps1`, logs
`docs/art_v2/logs/catalog_fix4_*`):

- `scenes/main.tscn` = `3C1CBE3E2F0F0F03E2747BEFAFC7BA88CB02143ABFDDC85D8BED9F159E5079CD`, o hash do
  manifesto V0 (conferido no início e no fim da rodada; não houve `--import` — nenhum recurso novo
  em `res://`);
- Etapas 1–7: **886 `[ OK ]` / 0 falhas** (61+69+139+196+91+194+136 — a contagem não mudou: a
  Etapa 7 só atualizou as expectativas que conferiam os elementos e as descrições dos três);
  `validate_v1`: **129 `[ OK ]` / 0 falhas**;
- boot headless só com o banner (69 bytes); paleta **FAIL=0 | ALERTAS=1** — o `--detail` saiu
  **idêntico ao do Lote 4** (36 PNGs / 251 cores; 292 literais em `tools/*.gd`), ou seja, a correção
  não mexeu em cor nem em arte;
- `check_catalog_fix4.gd`: **22 `[ OK ]` / `FALHAS=0`** — recurso (enum, dual × único, descrição,
  atributos e `soul_chance` preservados, `SpriteFrames` do Lote 4 e PNG de catálogo ligados), painel
  de batalha como jogadora e como adversária (texto **e** cor do chip, com o `SpriteFrames` do lote
  tocando) e os outros 11 monstros com os rótulos inalterados (14 no catálogo: 4 duais, 10 únicos);
- conferências repetidas no mesmo log (**153 `[ OK ]` / 0 `[FALHA]`** = 22 + 19 das duas conferências
  de catálogo + os 112 das conferências do Lote 4): `check_catalog_fix.gd` (pós-Lote 2) 19 OK — a
  expectativa do Draeven foi atualizada para “Fogo / Normal” e o script continua rodando;
  `fit_check` **Estouros: 0**; `check_anim_layout` 35 OK e `check_batch{1,2,3,4}_paths` 18/14/22/23 OK,
  todos com `FALHAS=0`; `check_enemy_defeat` (Varkhan como adversário) OK, com a derrota segurando o
  último quadro (5/5) — nenhum caminho de animação foi tocado;
- o que mudou no `tools/validate_stage7.gd` (tudo dentro de `_check` já existentes, por isso os 136
  `[ OK ]` da Etapa 7 continuam 136): `DUAL_ELEMENTS[DRAEVEN_ID]` = “Fogo / Normal”; o check de
  rótulos agora exige Ravok “Normal”, Myrthalis “Água / Grama” e Draeven “Fogo / Normal”; o check de
  `has_element/get_elements` exige Ravok Normal **sem** secundário (`not is_dual_element()`,
  `not has_secondary_element`, `get_elements().size() == 1`), Myrthalis `WATER` + `GRASS` e Draeven
  `FIRE` + `NORMAL` (e **não** mais `WATER`); o check da cópia de batalha e o do `SoulData` passaram a
  “Fogo / Normal”; o check de contagem agora afirma 4 duais **e** 10 únicos; e o check “14 criaturas
  com nome único, sprite, descrição e id” ganhou a conferência das três descrições novas
  (`_description_is()` + as constantes `RAVOK_DESCRIPTION`, `MYRTHALIS_DESCRIPTION`,
  `DRAEVEN_DESCRIPTION`);
- integridade (`catalog_fix4_hashes_before.txt` / `_after.txt`): 778 caminhos nos dois lados,
  **772 iguais / 6 alterados / 0 novos / 0 ausentes** — os 6 são exatamente os desta seção:
  `assets/monsters/{ravok,myrthalis,draeven}.tres`, `tools/generate_resources.gd`,
  `tools/validate_stage7.gd` e `docs/art_v2/README.md` (este documento). A comparação ignora
  `.import`/`.uid`, `tools/_preview/**` e `docs/art_v2/logs/catalog_fix4*`; `art/**`, `assets/**`
  (menos os 3 `.tres`), `scripts/**`, `scenes/**`, as capturas e os demais `tools/**` estão
  idênticos. O `logs/integrity_batch4.txt` continua sendo o retrato do fechamento do Lote 4 (o hash
  do README que ele registra é o daquela entrega); esta correção tem relatório próprio
  (`logs/catalog_fix4_*`), como aconteceu com o `integrity_batch2.txt` depois da correção pós-Lote 2.
- O gerador `tools/generate_resources.gd` **não foi executado** (ele regrava também mapas e
  tilesets); os três `.tres` foram editados à mão no mesmo formato que o gerador escreve, e o
  `MONSTER_SPECS` foi atualizado junto (`ravok`: `"element": "normal"`; `myrthalis`: descrição nova,
  `"water"` + `"grass"` mantidos; `draeven`: `"secondary_element": "normal"`), para que uma futura
  regeração reproduza os mesmos valores. Nenhum outro monstro foi tocado no gerador.
- Nenhuma nova etapa de reforma visual foi iniciada: a **Reforma Visual V2** continua encerrada no
  Lote 4 (14/14 monstros com `SpriteFrames`), sem Lote 5 previsto.
- **Capturas não foram refeitas**: as `b4_*` (e as `b2_*`, da correção anterior) são retratos da
  época e mostram o chip de elemento como estava — Ravok “Fogo”, Draeven “Fogo / Água”. Reexecutar
  `capture_batch*.gd` (janela, sem `--headless`) atualizaria imagens de entregas já fechadas e
  exigiria refazer o `integrity_batch4.txt`, então nada foi recapturado. A interface de hoje está
  coberta pelo `check_catalog_fix4.gd` (rótulo **e** cor nos dois painéis, nas duas posições), pelo
  `validate_stage5.gd` (cartões da seleção) e pelo `validate_stage6.gd` (painéis da batalha).

