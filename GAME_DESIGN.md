# GAME DESIGN DOCUMENT — Projeto RPG de Fazenda

**Engine:** Godot 4  
**Linguagem:** GDScript  
**Estilo visual:** Pixel Art 2D  
**Perspectiva:** Top-Down  
**Status:** Em desenvolvimento — Protótipo inicial

---

# 1. Visão geral

O projeto consiste em um RPG 2D que combina elementos de jogos de fazenda, exploração e batalhas por turnos.

O jogador possui uma pequena fazenda, onde pode plantar, regar, colher e vender produtos para conseguir dinheiro.

Além da atividade agrícola, o jogador pode explorar regiões do mundo, encontrar monstros e enfrentá-los em batalhas por turnos.

Uma das principais mecânicas é a obtenção de almas de monstros. Quando derrotados, existe a possibilidade de deixarem um rubi contendo sua essência.

Esses rubis podem ser instalados em totens na fazenda, permitindo que os monstros executem determinadas tarefas automaticamente.

O objetivo é criar uma experiência em que agricultura, exploração e combate estejam diretamente conectados.

# 2. Direção visual

O jogo utilizará:

- Pixel Art 2D.
- Perspectiva Top-Down.
- Cenários com aparência de RPG de fantasia.
- Personagens e monstros em Pixel Art.
- Animações simples e fluidas.
- Interface inspirada em RPGs clássicos.

A referência visual é a simplicidade e o charme de Stardew Valley, combinados com elementos de RPG e criaturas colecionáveis.

Não utilizar modelos 3D.

# 3. Primeiro protótipo — Escopo obrigatório

A primeira versão deverá ser pequena e funcional.

Não implementar sistemas futuros antes de concluir e validar os sistemas descritos nesta seção.

## 3.1. Personagem

O jogador deverá possuir:

- Movimentação com WASD.
- Movimentação com as setas direcionais.
- Colisão com obstáculos.
- Animações básicas de movimento.
- Câmera que acompanha o personagem.

## 3.2. Fazenda

Criar uma pequena propriedade contendo:

- Uma casa simples.
- Área de plantação.
- Terrenos cultiváveis.
- Um espaço reservado para um totem.

O jogador deverá conseguir:

1. Preparar o terreno.
2. Plantar uma semente.
3. Regar a plantação.
4. Aguardar o crescimento.
5. Colher o produto.

A plantação deverá possuir estágios visuais de crescimento.

## 3.3. Economia

Implementar um sistema simples de dinheiro.

O jogador poderá:

- Colher produtos.
- Levar os produtos até um ponto de venda.
- Vender a colheita.
- Receber moedas.

Não implementar lojas complexas, economia dinâmica ou sistemas de negociação nesta versão.

## 3.4. Exploração

Criar uma pequena floresta conectada à fazenda.

O jogador poderá sair da propriedade e explorar a região.

A floresta deverá possuir:

- Vegetação.
- Árvores.
- Caminhos.
- Obstáculos.
- Elementos decorativos.
- Sistema de encontros aleatórios com monstros.

Os encontros acontecerão durante a exploração, sem necessidade de monstros visíveis andando pelo mapa.

**Importante:** futuramente, cada região terá sua própria lista de monstros, incluindo criaturas exclusivas do dia e da noite.

Essa diferenciação deverá ser prevista na arquitetura, mas não precisa ser implementada integralmente no primeiro protótipo.

## 3.5. Monstros iniciais

No início do jogo, o jogador deverá escolher um entre quatro monstros iniciais.

Os elementos disponíveis serão:

- Fogo.
- Grama.
- Água.
- Normal.

Cada escolha deverá representar uma criatura diferente.

Os monstros terão:

- Nome.
- Elemento.
- Pontos de vida.
- Ataques.
- Poder de ataque.
- Defesa.

Os valores deverão ser simples e equilibrados para o protótipo.

## 3.6. Sistema de combate

Implementar batalhas por turnos.

O combate deverá possuir:

- Identificação do monstro adversário.
- Barra de vida do jogador.
- Barra de vida do adversário.
- Menu de ataques.
- Exibição do dano causado.
- Alternância entre turnos.
- Condição de vitória.
- Condição de derrota.

Cada monstro deverá possuir ataques relacionados ao seu elemento.

Não precisamos implementar dezenas de habilidades. Dois ataques por criatura são suficientes para começar.

## 3.7. Sistema de rubis e almas

Quando o jogador derrota um monstro, existe uma chance de ele deixar um rubi.

Esse rubi contém a alma da criatura derrotada.

Regras:

- A obtenção do rubi não é garantida.
- A probabilidade aumenta conforme o nível do jogador.
- Monstros mais raros e poderosos devem possuir chances menores.
- O rubi poderá ser recolhido pelo jogador.

Para o protótipo, implementar uma progressão simples de nível e experiência suficiente para testar o aumento da probabilidade de obtenção.

Os percentuais deverão ser configuráveis, evitando valores espalhados pelos scripts.

Não implementar evolução de monstros nesta etapa.

## 3.8. Sistema de totens

Criar um totem funcional na fazenda.

O jogador poderá inserir um rubi contendo uma alma no totem.

Enquanto estiver instalado, o monstro executará uma tarefa automaticamente.

Primeiras habilidades planejadas:

| Elemento | Habilidade |
|---|---|
| Água | Regar plantações |
| Grama | Colher plantações |
| Água + Grama | Combinação futura de irrigação e colheita |

O sistema deverá permitir retirar a alma do totem sem perdê-la.

Para o protótipo, implementar apenas as habilidades de Água e Grama.

Os elementos Fogo e Normal terão suas funções agrícolas definidas futuramente.

# 4. Progressão futura

Os sistemas abaixo fazem parte da visão do projeto, mas NÃO devem ser implementados no primeiro protótipo.

## 4.1. Sistema de regiões

O mundo deverá crescer progressivamente, contendo diferentes ambientes:

- Florestas.
- Cavernas.
- Montanhas.
- Pântanos.
- Outras regiões a definir.

Cada região possuirá criaturas próprias.

## 4.2. Ciclo de dia e noite

O mundo terá um ciclo de dia e noite.

Uma mesma região poderá apresentar criaturas diferentes dependendo do horário.

Exemplo:

**Floresta durante o dia:**
- Monstro A.
- Monstro B.
- Monstro C.

**Floresta durante a noite:**
- Monstro X.
- Monstro Y.
- Monstro Z.

## 4.3. Evolução dos monstros

Futuramente, os monstros poderão evoluir e adquirir novas características e habilidades.

As regras de evolução ainda serão definidas.

## 4.4. Inventário de almas

O jogador poderá armazenar rubis com almas de diferentes monstros.

A capacidade inicial planejada será de cinco almas.

As regras de expansão dessa capacidade serão definidas posteriormente.

## 4.5. Novas criaturas e elementos

Adicionar novas criaturas, raridades, habilidades e elementos conforme a expansão do mundo.

## 4.6. Expansão da fazenda

Adicionar novos terrenos, melhorias, construções, totens e possibilidades de automação.

# 5. Diretrizes técnicas

A implementação deverá seguir estas orientações:

- Utilizar Godot 4 e GDScript.
- Separar sistemas em scripts e cenas independentes.
- Evitar scripts gigantes que concentrem toda a lógica do jogo.
- Manter os dados dos monstros configuráveis.
- Manter os dados das plantações configuráveis.
- Evitar valores importantes espalhados pelo código.
- Reutilizar componentes quando fizer sentido.
- Utilizar recursos nativos do Godot sempre que possível.

A arquitetura deverá permitir adicionar novos monstros, regiões, plantações e habilidades sem precisar reconstruir os sistemas existentes.

# 6. Organização do desenvolvimento

O desenvolvimento será dividido em etapas.

| Etapa | Entrega |
|---|---|
| 1 | Personagem, câmera e cenário |
| 2 | Fazenda e plantações |
| 3 | Economia e vendas |
| 4 | Floresta e exploração |
| 5 | Monstros e seleção inicial |
| 6 | Combate por turnos |
| 7 | Rubis e obtenção de almas |
| 8 | Totens e automação |

Cada etapa deverá ser testada e validada antes do início da próxima.

# 7. Regras de desenvolvimento para a IA

O agente de desenvolvimento deverá respeitar rigorosamente estas regras:

1. Ler este documento antes de iniciar qualquer implementação.
2. Não implementar funcionalidades futuras sem autorização.
3. Não alterar sistemas já funcionais sem necessidade.
4. Não realizar refatorações desnecessárias.
5. Não substituir funcionalidades existentes por versões simplificadas sem autorização.
6. Executar testes após alterações importantes.
7. Corrigir erros antes de avançar.
8. Manter a organização do projeto.
9. Informar quais arquivos foram criados ou modificados.
10. Não considerar uma funcionalidade concluída apenas porque seu código foi escrito. Ela precisa ser testada no Godot.

# 8. Objetivo do primeiro protótipo

Ao concluir a primeira versão, o jogador deverá conseguir realizar este ciclo:

1. Escolher um monstro inicial.
2. Administrar uma pequena fazenda.
3. Plantar e colher produtos.
4. Vender a produção.
5. Explorar uma floresta.
6. Encontrar monstros aleatoriamente.
7. Enfrentar monstros em batalhas por turnos.
8. Ter a possibilidade de conseguir um rubi após uma vitória.
9. Instalar uma alma em um totem.
10. Observar o monstro executando sua tarefa automaticamente.

**Critério de conclusão:** todos esses sistemas deverão funcionar em conjunto em uma versão jogável, mesmo que os gráficos e conteúdos ainda sejam provisórios.

O foco inicial é construir uma base sólida, funcional e expansível.