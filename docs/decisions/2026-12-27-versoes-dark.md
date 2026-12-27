# Versões Dark e três Lumons novos do cemitério

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| O que é uma versão Dark | Espécie própria (`<id>_dark`), montada em código por `DarkForms` a partir do `.tres` original: mesmos atributos, segundo elemento Dark, nome, descrição, 3 golpes e arte próprios | Rubi, equipe, jogo salvo, Lumonário e batalha funcionam sem caso especial. Rejeitados: `MonsterData.variants` (a aparência não muda elemento nem golpes) e copiar o `.tres` inteiro (dois lugares para ajustar cada atributo) | uma versão precisar de atributos próprios |
| Quem tem | Dois por área: Ravok e Elarion (floresta), Tidepuff e Marinix (praia), Rokthar e Veydrak (caverna), Caldrak e Zarveth (vulcão) | O pedido foi "alguns de cada área". Só entram os de um elemento: Myrthalis e Draeven já têm dois | quiser mais |
| Quando aparecem | Só na tabela da noite, 26 a 28% dos encontros. Na caverna, à noite, a pedra tem 30% de chance de acordar Dark (`CaveConfig.dark_chance`) | Pedido: apenas à noite | acharem raro ou comum demais |
| Prato favorito | O do original | Uma tabela só | - |
| Arte | `art_src/lumons/sombrio.mjs` repinta a mesma pose com outras rampas, contorno violeta e olhos rubros | O bicho continua reconhecível e o elemento também | uma versão ganhar desenho próprio |
| Corvrax, Varkoth e Nyxune | Só Dark, só no cemitério: rápido, tanque e especial | Pedido do usuário; papéis que faltavam ao lado do Umbrax | - |
| Golpes Dark | 9 novos; antes não havia Dark especial, cura nem defesa | A Nyxune e a Marinix atacam pelo especial | - |
| Lumonário | 7 colunas de espaços menores | 36 espaços cabem numa página (limite de 42) | passar de 42 |

Validação: `tools/validate_stage73.gd`; fotos: `tools/capture_dark_forms.gd`.
