<div align="center">

![Nictheroy By Night](docs/media/banner.jpg)

**Survival horror cooperativo em primeira pessoa: os vampiros dominaram o mundo e você acordou capturado em Niterói.**

**Português** | [English](README.en.md)

![UEFN](https://img.shields.io/badge/UEFN-Fortnite-fe171d?style=flat-square&logo=fortnite&logoColor=fe171d&labelColor=0b0506)
![Verse](https://img.shields.io/badge/Verse-linguagem-fe171d?style=flat-square&labelColor=0b0506)
![PC](https://img.shields.io/badge/plataforma-PC-fe171d?style=flat-square&labelColor=0b0506)
![Console](https://img.shields.io/badge/plataforma-console-fe171d?style=flat-square&labelColor=0b0506)
![Mobile](https://img.shields.io/badge/plataforma-mobile-fe171d?style=flat-square&labelColor=0b0506)
![Gênero](https://img.shields.io/badge/g%C3%AAnero-survival%20horror-c6bbbf?style=flat-square&labelColor=0b0506)
![Jogadores](https://img.shields.io/badge/co--op-1%20a%204%20jogadores-c6bbbf?style=flat-square&labelColor=0b0506)

[**Jogar no Fortnite**](https://www.fortnite.com/@playtimehorror/2241-1219-7937) · [Arquitetura](#arquitetura) · [Decisões técnicas](#decisões-técnicas) · [Documentação](#documentação)

</div>

## Índice

- [Sobre o jogo](#sobre-o-jogo)
- [Galeria](#galeria)
- [Principais sistemas](#principais-sistemas)
- [Como jogar](#como-jogar)
- [Arquitetura](#arquitetura)
- [Decisões técnicas](#decisões-técnicas)
- [Explorar o código](#explorar-o-código)
- [Documentação](#documentação)
- [Licença](#licença)

## Sobre o jogo

**Nictheroy By Night** é um jogo de survival horror em primeira pessoa para 1 a 4 jogadores em cooperativo, criado no **UEFN** (Unreal Editor for Fortnite) com **Verse** e publicado no Fortnite com o código de ilha `2241-1219-7937`. Os vampiros dominaram o mundo e você foi capturado, sem saber o porquê, em Niterói, no Rio de Janeiro. Para escapar, é preciso desvendar os mistérios da cidade: acender tochas num galpão, religar um gerador, consertar um barco, fugir de um perseguidor, vasculhar um prédio e seguir até o MAC para o ato final.

O jogo foi desenvolvido em grupo, enquanto eu fazia parte da **Playtime Games**, estúdio de jogos para Fortnite, com foco em experiências para marcas, em parceria com o grupo [**Nictheroy By Night**](https://nictheroybynight.com.br/), cuja campanha de RPG de *Vampiro: A Máscara* se passa em Niterói. Minha atuação foi principalmente como programador, além de level designer e roteirista, em parte.

## Galeria

<div align="center">

<img src="docs/media/gameplay-mac.gif" width="100%" alt="Trecho do trailer">

<img src="docs/media/01-rua-niteroi.jpg" width="49%" alt="Rua de Niterói"> <img src="docs/media/02-morcego.jpg" width="49%" alt="Morcego vampiro">
<img src="docs/media/03-placa-neon.jpg" width="49%" alt="Placa Nictheroy By Night"> <img src="docs/media/04-praia-barco.jpg" width="49%" alt="Praia e barco">

</div>

## Principais sistemas

- **Missões:** o jogo é dividido em missões, mostradas em um HUD próprio, e há missões secundárias que aparecem no mesmo HUD.
- **Interfaces por jogador:** puzzles, terminais e documentos abrem em telas próprias, uma por vez para cada jogador, e o resto do HUD some enquanto elas estão abertas.
- **Itens interativos:** objetos do mapa que abrem uma interface e não podem ser coletados.
  - Teclado numérico
  - Cofre
  - Terminal de segurança
  - Documentos
  - Bancada de crafting do elixir
  - Rádio
  - Ritual das cruzes
  - Minigames de timing
- **Inventário compartilhado:** o time inteiro usa o mesmo inventário, que volta ao estado salvo quando os jogadores reiniciam em um checkpoint.
- **Tocha:** cada jogador tem uma tocha com combustível que atordoa inimigos na luz, e a loja vende tochas especiais.
- **Inimigos:** guardas patrulham e capturam quem encontram, e vampiros perseguem o time em dois momentos da história.
- **Cutscenes e sustos:** cenas cinemáticas e sustos escondem o HUD enquanto acontecem.
- **Áudio:** a música de ambiente muda quando uma perseguição começa.

## Como jogar

No Fortnite, vá em **Buscar** e procure pelo código da ilha **`2241-1219-7937`**, ou abra a [página da ilha](https://www.fortnite.com/@playtimehorror/2241-1219-7937). O jogo está disponível em PC, console e mobile, sozinho ou com até 4 pessoas, e usa os controles habituais do Fortnite em cada plataforma.

Você pode andar, fugir dos monstros, interagir com puzzles, acessar o inventário e usar os itens dele.

## Arquitetura

O projeto foi criado no UEFN, então segue a estrutura base dele: os elementos do jogo são dispositivos (*devices*) colocados no mapa e configurados no editor, e os scripts em Verse controlam o comportamento deles.

### Game loop

O jogo gira em torno de um ciclo que se repete a cada missão: as cutscenes e as falas dos personagens mostram o que está acontecendo, uma missão nova aparece e o time vai atrás do que ela pede, seja coletar um item, avançar para outra área ou interagir com algo. No meio do caminho há puzzles e, em alguns trechos, inimigos para fugir. Ao concluir a missão, a história avança e o ciclo recomeça.

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/gameloop-pt-dark.svg">
  <img src="docs/media/gameloop-pt-light.svg" alt="Ciclo do jogo: entender o contexto, receber a missão, ir atrás do objetivo, resolver puzzles, fugir dos inimigos e concluir a missão. Se os inimigos pegam o time, ele volta ao checkpoint e tenta de novo." width="100%">
</picture>

</div>

Se os inimigos pegam o time, o jogo volta ao último checkpoint. Quando são os guardas do MAC, o checkpoint devolve o inventário, os puzzles e a missão ao estado em que estavam quando a área começou. Nas perseguições de vampiros, o time recomeça do início da perseguição, quantas vezes for preciso.

### Como os sistemas conversam

```mermaid
flowchart TB
    ITENS["Itens interativos"]
    INIM["Inimigos"]
    CHK["Checkpoint"]
    TESTE["Testes automáticos"]
    UI["Interfaces do jogador"]
    INV["Inventário do time"]
    TOCHA["Tocha"]
    HUD["HUD de missões"]

    ITENS -->|"abrem telas"| UI
    ITENS -->|"consomem itens"| INV
    INIM -->|"pegam o time"| CHK
    CHK -->|"devolve os itens salvos"| INV
    CHK -->|"retoma a missão"| HUD
    TESTE -->|"concluem missões"| HUD
    UI -->|"escondem durante telas"| HUD
    UI -->|"escondem durante telas"| INV
    UI -->|"escondem durante telas"| TOCHA
```

## Decisões técnicas

- **Missões configuradas no editor:** o script lê uma lista de trackers e uma de textos preenchidas no painel de detalhes do UEFN, então criar uma missão nova é só acrescentar um item em cada lista, sem mexer em código.
- **Multiplayer por jogador:** o que pertence a um jogador, como a tela aberta e o item selecionado, é guardado por jogador, enquanto o inventário e o progresso das missões são do time.
- **Modo cutscene por sinais:** as cutscenes avisam o resto do jogo com um par de sinais, entrar e sair, e o coordenador de interface esconde e devolve o que for preciso.
- **Checkpoint que desfaz a área:** quando o time entra na área dos guardas, o jogo tira uma foto do inventário; se alguém é pego, ele devolve essa foto, religa os botões, rebobina as cutscenes e reatribui a missão.
- **Inimigos que se recuperam:** guardas e perseguidores percebem quando ficam presos e tentam outro caminho.
- **Cutscenes em multiplayer:** uma cutscene configurada só para quem a ativou aparece para um jogador, então as que todos precisam ver tocam para todos.
- **Minigames que funcionam no controle:** o minigame de segurar e soltar não enche no controle, então os minigames usam o de apertar no momento certo.

## Explorar o código

Este repositório tem só o que dá para ler e revisar: o código em Verse, a documentação e alguns scripts de apoio. Ele **não** traz mapas, modelos 3D nem outros assets do UEFN, então não é possível abri-lo no editor e rodar o jogo a partir daqui. O objetivo é mostrar como o código e os sistemas funcionam.

Para entender o projeto, comece por [`Content/Architecture/INDEX.md`](Content/Architecture/INDEX.md), que liga cada missão ao script que a executa. Para ver o jogo funcionando, jogue pelo [código da ilha](#como-jogar), em qualquer plataforma em que o Fortnite esteja disponível.

### Módulos legados

Dois arquivos ficam no projeto só por compatibilidade com o UEFN e não participam do jogo: `flashlight_manager_device.verse` (o jogo usa tocha, não lanterna, mas o coordenador de interface ainda referencia o tipo) e `inspection_manager.verse` (os itens são coletados direto, sem tela de inspeção). Eles foram mantidos para não alterar nada que roda em produção.

## Documentação

Durante o desenvolvimento usei agentes de IA conectados ao UEFN pelo MCP (Model Context Protocol). Daí saíram alguns scripts de apoio e uma documentação que explica, para cada missão, script e sistema, quais dispositivos participam e o que cada script faz com eles. Os documentos ficam em `Content/Architecture/`, em português.

| Documento | Descrição |
| --- | --- |
| [INDEX.md](Content/Architecture/INDEX.md) | Porta de entrada: todas as missões, os scripts Verse e os sistemas globais. |
| [quest_test_automation.md](Content/Architecture/systems/quest_test_automation.md) | Teste automático de ponta a ponta das missões, para garantir que o jogo pode ser concluído do começo ao fim. |
| [checkpoints_guards.md](Content/Architecture/systems/checkpoints_guards.md) | Checkpoints, guardas, perseguições e segurança dos NPCs. |
| [cutscene_mode.md](Content/Architecture/systems/cutscene_mode.md) | Modo cutscene e visibilidade das cutscenes em multiplayer. |
| [skilled_interaction.md](Content/Architecture/systems/skilled_interaction.md) | Padrão dos minigames e a tabela de dificuldade. |

O teste automático percorre as missões em sequência: leva o jogador até o objetivo de cada uma, conclui a missão, confere o HUD e o estado do mundo e captura a tela do jogo a cada passo. Assim, qualquer mudança no fluxo das missões pode ser conferida do início ao fim do jogo.

## Licença

O código e a documentação deste repositório usam a [PolyForm Noncommercial 1.0.0](LICENSE): dá para ler, estudar e reutilizar sem fins comerciais, mantendo o aviso de copyright. O jogo, o nome e o logotipo *Nictheroy By Night*, as imagens e os assets do mapa não estão incluídos nessa licença.

---

<div align="center">

Obrigado por passar por aqui. Se quiser conhecer o jogo, procure por **`2241-1219-7937`** no Fortnite.

*Vampiro: A Máscara* é marca de seus respectivos detentores. Este projeto não é um produto oficial.

</div>
