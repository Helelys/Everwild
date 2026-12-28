# Lumons na fazenda — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Dinheiro da colheita | Preços de venda subidos em `crop_data.gd` (cenoura 45 a abóbora 330); lucro por lote e dia de 10 a 19 (era 2 a 7). Ovo do Haxe 50, leite da Terrabell 100, pratos valem pelo menos ~1,2x os ingredientes | Pedido do usuário: ganhava pouco demais | sobrar dinheiro cedo demais |
| Totem de plantação | Só aceita Lumons de Água ou Grama | Escolha do usuário | — |
| Totem de escavação | Lumon de Pedra; toda manhã dá pedra e o minério do andar mais fundo já alcançado na mina | Escolha do usuário | — |
| Totem da batalha | Lumon de Fogo; toda manhã dá XP para a equipe | Escolha do usuário | nível subir rápido demais |
| Ajudantes e expedições | Quadro na fazenda, com duas abas; expedições de um dia (floresta, praia, caverna) trazem itens e XP | Escolha do usuário | — |
| Companheiro | O 1º Lumon da equipe segue o jogador e ajuda conforme o elemento; pode ser desligado no quadro | Escolha do usuário | — |
| Quem trabalha | Só rubis de alma; o nível não muda o trabalho | Escolha do usuário ("Só rubis") | — |
| Números | `assets/data/lumon_work.tres` | Ajuste sem mexer em código | — |
| Padrão | Regras em `LumonJobs` (dados) separadas do que se vê (`MapLumon`, com estados em enum); rejeitado: cada Lumon do mapa fazer o trabalho de verdade, porque o resultado dependeria de ele chegar a tempo | Fácil de testar e de salvar | um Lumon do mapa ter mais de ~8 estados |
| Arte no mapa | Passos animados feitos no PixelLab a partir do desenho de batalha (`art_src/lumons/andar.mjs` monta `<id>_walk_sheet.png`); rejeitado: desenho de batalha encolhido e pulando | O usuário reprovou o "png saltitando" | — |
| Sombrios | Recoloridos do normal (`art_src/lumons/recolore.mjs`), que aprende as cores comparando os dois desenhos | Mesma silhueta, sem custo | — |

## Em aberto / adiado
- Prontos com passos: Varkhan, Nerith, Rokthar e Rokthar sombrio. Os outros usam a arte provisória (`<id>_map_sheet.png`), que ainda pula, até ganharem a deles.
- **assumido:** o XP do totem da batalha e das expedições vai só para a equipe.
- **assumido:** um Lumon por tarefa e por destino.
- **assumido:** o companheiro só aparece na fazenda.
- **assumido:** o ajudante dos animais usa a ração do próprio jogador.
