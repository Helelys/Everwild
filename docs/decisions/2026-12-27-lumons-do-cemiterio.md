# Lumons do cemitério, tipos Fantasma e Dark

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Vantagens | Fogo > Grama > Água > Fogo; Pedra > Fogo; Água e Grama > Pedra; Fantasma > Normal > Dark > Fantasma | Pedido do usuário. Vencer dobra o dano, perder corta pela metade, o resto é neutro | entrar outro tipo |
| Segunda aparência do Spectrion | `MonsterData.variants` lista pastas de arte; a aparência é um número que passa pela batalha, rubi, equipe, totem e jogo salvo | Rejeitado: outra espécie no catálogo, que duplicaria atributos, golpes, página do Lumonário e rubi | uma aparência precisar de atributos próprios |
| Sorteio | Mesma chance para cada aparência | Nenhuma foi pedida como rara | quiser uma versão rara |
| Rubi | Um por espécie, com a aparência do Lumon vencido | Regra que já existia para todos | permitir rubis repetidos |
| Onde vivem | Lista `GRAVEYARD_IDS`, fora de todas as regiões | O cemitério ainda não existe | criar a região |
| Jogo salvo antigo | Campo ausente vale a aparência normal | Não quebra partidas existentes | - |

## Em aberto
- O Noctalis não tem pose de costas na folha: usa o voo virado para a direita.
- Validação: `tools/validate_stage71.gd`; fotos: `tools/capture_graveyard_lumons.gd`.
