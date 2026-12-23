# Celeiro e Terrabell — decisões

> Prédio pronto e animais de graça foram substituídos por compra: `2026-12-22-construir-e-comprar.md`.

Roteiro: `docs/decisions/2026-12-22-roteiro-fazenda-lumons.md`, fase 7 (parte adiantada). Segue o que foi escolhido para o galinheiro (`2026-12-22-galinheiro.md`).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Terrabell | Lumon Normal e Pedra, a partir da folha do usuário | Pedido do usuário | — |
| Celeiro | Prédio na fazenda com interior, região `barn` | O usuário pediu o celeiro; formato igual ao do galinheiro | — |
| Código | Base comum `Ranch` (`scripts/ranch/`), com um `RanchConfig` por prédio (`assets/data/coop.tres`, `barn.tres`) | Dois prédios com as mesmas regras; um terceiro é só dados e sala | um prédio tiver regra própria |
| Alternativa descartada | Copiar os scripts do galinheiro para o celeiro | Toda mudança teria de ser feita duas vezes | — |
| Jogo salvo | Chave `criacao`: produtos esperando em cada prédio | Um dicionário serve a qualquer prédio novo | — |

## Assumido (o usuário pode mudar)
- **assumido:** já pronto, com 3 Terrabells dentro, como o galinheiro.
- **assumido:** cada uma dá 1 leite por manhã, sem ração; os latões guardam até 6.
- **assumido:** o leite vende por 45 moedas (o ovo vende por 25).
- **assumido:** a Terrabell fica fora do `MonsterCatalog`, como o Haxe: os Lumons de criação não lutam (roteiro). Atributos e poses de batalha já existem.
- **assumido:** o celeiro fica a oeste da casa, ao norte da estrada; uma pedra e um pinheiro saíram do lugar.
- A folha só tem uma pose de frente e uma de costas: o andar para baixo e para cima foi montado levantando uma pata de cada vez.
- O prédio foi posto direto em `demo_world.tscn`; gerar a fazenda do zero (`generate_resources.gd`) o apagaria.
