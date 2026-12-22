# Missao do Thalassor (pescador, barco, gruta, chefe) — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Missao | Etapa e dia marcado em `GameState` (`NONE → STORY → YOUR_AGE → ANNOYED → SILENT → LETTER → BOAT → DONE`), regras e textos em `scripts/quest/thalassor_quest.gd` | Uma missao so', linear; a placa de missao da HUD ja' existia (`show_quest`) | houver varias missoes ao mesmo tempo (ai' um sistema de missoes generico) |
| Rejeitado | Sistema de missoes generico (Resource por missao, gatilhos) | Custo alto para uma missao; a etapa em `GameState` segue o padrao do resto do progresso | idem |
| Conversa | Npc com `service = &"fisher"`; `main.gd` escolhe as falas pela etapa (`lines_for`) e avanca no fim da conversa (`after_talk`) | Reusa a caixa de dialogo linear dos moradores | o pescador precisar de escolhas na conversa |
| Etapas (refeitas 2026-12-22) | 1a conversa: a historia e de quando quase morreu; 2a: tinha a sua idade; 3a: "me deixe em paz" (marca o dia); num dia seguinte: so' "..." (marca o dia); 3 dias depois: carta "Venha me ver na praia" de manha; ao chegar na praia: cutscene do conserto do barco; o barco pergunta se quer MESMO ir | Pedido do usuario, no lugar do pedido de "ficar mais forte" | — |
| Requisito de nivel | **Tirado**: as etapas novas nao pedem Lumon no nivel maximo (assumed) | O pedido novo nao fala de nivel | o usuario quiser de volta (por exemplo para a carta chegar) |
| Barco antes da hora | Sem "E" e sem resposta ate' o conserto (`InteractSpot.enabled`); e um morador ao alcance sempre tem a vez do E | Bug: o "E" do barco tapava o do Anselmo | — |
| Alerta de missao | Painel de Sim/Nao novo (`scripts/ui/confirm_panel.gd`), no quadro de madeira do elevador; o "Sim" ainda nao faz nada | Pedido: o fluxo para ai' por enquanto | a proxima etapa ligar o "Sim" a' viagem (`sail_to_grotto`, ja' pronta) |
| Barco e pedestal | `InteractSpot` (StaticBody2D com `kind`), E ou botao direito/F perto dele | Um script para os dois; `main.gd` decide o que cada um faz | — |
| Viagem | Cutscene com o `CutscenePlayer` que ja' existia: anda no pier, fala do pescador, entra no barco (um sprite do barco atras do jogador), rema para o sul, escurece, 2 cartoes, chega na gruta | Sem sistema novo | — |
| Gruta | Regiao `tidal_grotto` gerada por `tools/generate_grotto.gd`: o chao e o paredao da caverna (o mesmo gerador de paredes dos andares), lago no alto, pedestal, canal com o barco de volta | Combina com a caverna e reusa a arte | — |
| Chefe | Thalassor nivel 20, vida x3, outros atributos x1.15, golpes proprios (Mare Abissal 230, Lanca do Tridente 200, Rugido das Mares, Bencao do Oceano), furia abaixo de 50% da vida (+1 ataque e +1 defesa, uma vez), sem fuga, nome "CHEFE" | "Boss battle fodastica" | o chefe ficar facil ou dificil demais nos testes de jogo |
| Rubi | Sempre cai na vitoria (`resolve_reward(..., 0.0)`) | 100% pedido | — |
| Thalassor nos encontros | Saiu da praia; nao esta' em nenhum outro encontro (teste confere todas as regioes) | "APENAS la'" | — |
| Musica | `assets/audio/music/boss.wav` (chirp, `art_src/audio/boss.cx.js`), toca do pedestal ate' o fim da batalha | Pedido; feita no mesmo processo das outras | o usuario trocar pela dele |

## Open / deferred
- A cabana do pescador e' **so' por fora** (assumed): nao da' para entrar.
- Nome do pescador: **Anselmo** (assumed).
- **Perder** do chefe deixa tentar de novo: a missao fica no barco, o pedestal volta a chamar (assumed).
- O chefe e' **uma vez so'**: depois de vencido, o pedestal fica em silencio (assumed).
- A viagem, a gruta, o pedestal e o chefe ja' existem e tem teste, mas so' sao alcancados quando o "Sim" do alerta for ligado.
- O silencio comeca no primeiro dia seguinte em que voce fala com ele; a carta chega na manha do 3o dia depois disso (assumed).
- A etapa da missao fica so' na memoria, como o resto do progresso.
