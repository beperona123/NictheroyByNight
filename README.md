<div align="center">

![Nictheroy By Night](docs/media/banner.jpg)

**Survival horror cooperativo em primeira pessoa: os vampiros dominaram o mundo e você acordou capturado em Niterói.**

**Português** | [English](README.en.md)

![UEFN](https://img.shields.io/badge/UEFN-Fortnite-fe171d?style=flat-square&logo=fortnite&logoColor=fe171d&labelColor=0b0506)
![Verse](https://img.shields.io/badge/Verse-linguagem-fe171d?style=flat-square&labelColor=0b0506)
![Ferramentas](https://img.shields.io/badge/ferramentas-Python%20%2B%20PowerShell-fe171d?style=flat-square&logo=python&logoColor=fe171d&labelColor=0b0506)
![Gênero](https://img.shields.io/badge/g%C3%AAnero-survival%20horror-c6bbbf?style=flat-square&labelColor=0b0506)
![Jogadores](https://img.shields.io/badge/co--op-1%20a%204%20jogadores-c6bbbf?style=flat-square&labelColor=0b0506)
![Missões](https://img.shields.io/badge/miss%C3%B5es-52%20%2B%205%20side%20quests-c6bbbf?style=flat-square&labelColor=0b0506)

[**Jogar no Fortnite**](https://www.fortnite.com/@playtimehorror/2241-1219-7937) · [Arquitetura](#arquitetura-e-decisões-técnicas) · [Documentação](#documentação) · [Testes E2E](Content/Architecture/systems/quest_test_automation.md)

</div>

## Índice

- [Sobre o jogo](#sobre-o-jogo)
- [Demonstração](#demonstração)
- [Principais sistemas](#principais-sistemas)
- [Como jogar](#como-jogar)
- [Arquitetura e decisões técnicas](#arquitetura-e-decisões-técnicas)
- [Explorar o código](#explorar-o-código)
- [Documentação](#documentação)
- [Equipe e créditos](#equipe-e-créditos)

## Sobre o jogo

**Nictheroy By Night** é um jogo de survival horror em primeira pessoa para 1 a 4 jogadores em cooperativo, feito no **UEFN** (Unreal Editor for Fortnite) com **Verse**. Os vampiros dominaram o mundo e você foi capturado, sem saber o porquê, em Niterói, no Rio de Janeiro. Para escapar, é preciso desvendar os mistérios ao longo de **52 missões principais e 5 side quests**: acender tochas num galpão, religar um gerador, consertar um barco, fugir de um perseguidor, vasculhar um prédio com terminal de segurança, ritual e elixir, e seguir até o MAC para o ato final.

O jogo foi desenvolvido enquanto eu fazia parte da **Playtime Games**, estúdio de jogos para Fortnite, com foco em experiências para marcas, em parceria com o grupo **Nictheroy By Night**, cuja campanha de RPG de *Vampiro: A Máscara* se passa em Niterói.

**Status:** publicado no Fortnite com o código de ilha `2241-1219-7937`. Este repositório guarda o código Verse, a documentação de arquitetura e as ferramentas de teste; os assets do UEFN não são versionados (veja [Explorar o código](#explorar-o-código)).

## Demonstração

![Jogabilidade: o MAC de Niterói iluminado de vermelho e uma figura de sobretudo branco entrando em cena](docs/media/gameplay-mac.gif)

*O MAC de Niterói iluminado de vermelho e uma figura de sobretudo branco entrando em cena.*

| Garagem e HUD de missões | Placa neon do galpão |
| :---: | :---: |
| ![Garagem iluminada de vermelho com o HUD da missão atual, o atalho do inventário e o da lanterna](docs/media/01-garagem-hud.jpg) | ![Placa neon Nictheroy By Night na fachada do galpão](docs/media/02-placa-neon.jpg) |
| **Praia, barco e cabana** | **Portão de ferro e contador de objetivo** |
| ![Praia à noite com um barco e uma cabana ao fundo](docs/media/03-praia-barco.jpg) | ![Portão de ferro com o objetivo ativo e o contador 0/1 no HUD](docs/media/04-portao-objetivo.jpg) |

*Capturas do trailer oficial da ilha.*

## Principais sistemas

- **Missões e HUD:** 52 missões principais (M00 a M51) e 5 side quests, na ordem de `QuestTrackers`. O HUD avança quando o tracker atual conclui, e seis missões têm contador X/Y (tábuas e ferramentas, fusíveis, ingredientes do elixir, baterias, libertar os pais e cruzes do ritual) (`quests_hud_device`).
- **UI modal por jogador:** uma UI modal por vez para cada jogador (terminal, documento, pinpad, cofre, crafting, loja); enquanto ela ou uma cutscene está ativa, o inventário, o HUD de missões e a barra da tocha são escondidos e os inputs travados (`modal_ui_coordinator`).
- **Inventário do time:** 25 slots configuráveis compartilhados pela equipe, com snapshot e restauração para checkpoints (`inventory_manager_device`).
- **Tocha:** uma por jogador, com combustível, stun em inimigos dentro da luz e tochas especiais (sagrada, incendiária, contenção) vendidas na loja (`torch_manager`).
- **Puzzles:** teclado numérico (`pinpad_device`), cofre com dial (`safe_dial_lock_device`), terminal de segurança com login e teclado virtual (`security_terminal_device`), leitura de documentos (`document_inspector_Device`), bancada de crafting do elixir (`crafting_station_device`), ritual das cruzes (`cross_ritual_device`), side quests do rádio (`radio_puzzle_manager`) e minigames de timing com Skilled Interaction.
- **IA de guardas e perseguições:** guardas com visão por perception trigger, patrulha e captura que reinicia a área (`guard_device`, `guard_area_device`, `guard_game_manager`); duas perseguições, uma pós-praia e uma final (`vampire_chase_manager`, `ritual_chase_manager`); recuperação de NPC que cai pelo piso (`npc_safety`).
- **Cutscenes e sustos:** modo cutscene global, mensagens cinemáticas e sustos (`global_cutscene_manager`, `cinematic_message_manager`, `scare_cinematic_manager`, `intro_sequence_controller_device`).
- **Áudio e loja:** 54 audio players, com a música de ambiente e a de perseguição trocadas pelos gerenciadores de perseguição e de guardas (`ambience_audio_manager`), e uma loja com sustos, velocidade permanente e tochas especiais (`vbucks_shop`).
- **Testes E2E:** suíte que percorre as 52 missões, simula a progressão, lê a telemetria do Verse e captura a tela do cliente do Fortnite em 1080p (`Content/tools/run_quest_automation.py`).

## Como jogar

No Fortnite, vá em **Buscar** e procure pelo código da ilha **`2241-1219-7937`**, ou abra a [página da ilha](https://www.fortnite.com/@playtimehorror/2241-1219-7937). Dá para jogar sozinho ou em até 4 pessoas; o inventário e o progresso das missões são do time.

O HUD mostra os atalhos principais:

| Ação | Entrada |
| --- | --- |
| Abrir o inventário | `I` |
| Ligar e desligar a lanterna | `F` |

## Arquitetura e decisões técnicas

O código de jogo fica em `Content/`, junto da documentação e das ferramentas:

| Caminho | Conteúdo |
| --- | --- |
| `Content/*.verse` | 34 arquivos Verse (cerca de 12,4 mil linhas), com 27 classes que herdam de `creative_device` |
| `Content/Architecture/` | Um documento para cada quest, script e sistema; [`INDEX.md`](Content/Architecture/INDEX.md) é a porta de entrada |
| `Content/tools/` | Ferramentas Python e PowerShell: cliente do MCP do UEFN, suíte E2E, testes de navegação de NPC, capturas de tela e utilitários de documentação |
| `docs/media/` | Banner, capturas e o pipeline que gera essa mídia (`_build/`) |

Como os principais sistemas conversam:

```mermaid
flowchart TB
    PUZ["Puzzles e crafting<br/>pinpad, cofre, terminal,<br/>documentos, elixir, rádio"]
    IA["IA e perseguições<br/>guard_area_device, guard_device,<br/>vampire_chase_manager e<br/>ritual_chase_manager"]
    E2E["Suíte E2E<br/>run_quest_automation.py"]

    subgraph NUCLEO["Núcleo de estado e UI do jogador"]
        direction LR
        MODAL["modal_ui_coordinator<br/>1 UI modal por jogador"]
        INV["inventory_manager_device<br/>inventário do time"]
        TORCH["torch_manager<br/>tocha, combustível, stun"]
        HUD["quests_hud_device<br/>QuestTrackers M00 a M51"]
    end

    PUZ -->|"abrem UI modal"| MODAL
    PUZ -->|"consomem itens"| INV
    IA -->|"snapshot e restore"| INV
    IA -->|"CancelStun"| TORCH
    IA -->|"RestoreMainQuest,<br/>conclui M23 e M24"| HUD
    E2E -->|"MCP: DiagAutoTestQuests"| HUD
    HUD -.->|"logs TEST_RUNNER"| E2E
    MODAL -->|"esconde e restaura"| HUD
    MODAL -->|"esconde e restaura"| INV
    MODAL -->|"esconde e restaura"| TORCH
    TORCH -->|"RefreshMainQuest"| HUD
```

### Decisões técnicas e aprendizados

- **Multiplayer seguro por jogador.** O que pertence a um jogador fica em mapas `[player]`, não em variáveis globais: `ActiveModal` (`modal_ui_coordinator`), `ActiveSessions` (`document_inspector_Device`), `PlayerUIs` e `PlayerSelectedSlot` (`inventory_manager_device`) e `HiddenPlayers` (`guard_game_manager`). O que é do time, como o inventário e o progresso das missões, é compartilhado de propósito, e as metas dinâmicas acompanham quem está na partida: a M00 exige uma tocha por jogador, recalculada em `PlayerAdded` e `PlayerRemoved`.
- **Coordenação de modais e cutscenes.** Só uma UI modal por jogador, controlada por um único coordenador. O modo cutscene é um par de triggers (entrar e sair) que o HUD de missões, o inventário e o coordenador escutam, e o susto fecha tudo à força. Um aprendizado de multiplayer: uma cutscene *Instigator Only* tocada em loop só aparece para um jogador; para todos verem, o ajuste é *Everyone* com `Play()`.
- **Concorrência do Verse.** Esperar respawn, fim de cutscene e tempo de perseguição usa funções `<suspends>`, `spawn` e `race` (177, 100 e 27 ocorrências no código).
- **Automação de testes E2E.** A suíte teleporta o jogador ao objetivo de cada missão, conclui o tracker, lê os eventos `[QUEST_LOG]` e `[TEST_RUNNER]` do Verse e captura a tela do cliente. Uma regra de produção protege o mapa: `DiagAutoTestQuests` e `DiagAutoSkip` precisam voltar a `false`, e o orquestrador faz isso num bloco `finally`. Detalhes em [`quest_test_automation.md`](Content/Architecture/systems/quest_test_automation.md).
- **IA de NPC que se recupera.** O guarda só enxerga quem não está escondido; quando fica 2 s sem se deslocar em perseguição, refaz a ordem, e após 6 s tenta um waypoint distante dos jogadores. Na perseguição pós-praia as tentativas são infinitas, e a captura devolve o jogador ao ponto de partida. Os diagnósticos de rota ficam desligados por padrão.
- **Documentação viva.** Cada script tem um documento, e `check_doc_labels.py` confere se os nomes entre crases correspondem a labels reais do mapa. Inserir uma quest no meio renumera toda a sequência seguinte, e a regra está escrita no [`INDEX.md`](Content/Architecture/INDEX.md).
- **Limites da plataforma anotados.** Registrei o que não funcionou: o tipo *Charge and Release* do Skilled Interaction não enche no controle (o padrão ficou em *Normal*), e um susto nunca compartilha ator com outra cutscene.

## Explorar o código

Os assets binários do UEFN (`.uasset` e `.umap`) **não** estão neste repositório. O mapa usa World Partition com *One File Per Actor*, são mais de 7 mil atores individuais e o projeto completo tem cerca de 5 GB. Tudo isso é gerenciado pelo Unreal Revision Control (Lore) dentro do UEFN, e não pelo Git. O que está versionado aqui é o que dá para ler e revisar sem abrir o editor: o código Verse, a documentação de arquitetura e as ferramentas.

Por isso este repositório não abre sozinho no UEFN. Para entender o projeto, comece por [`Content/Architecture/INDEX.md`](Content/Architecture/INDEX.md), que liga cada quest ao script e ao ator que a executa. Para ver o resultado, jogue pelo [código da ilha](#como-jogar). As ferramentas de teste e captura de `Content/tools/` precisam do UEFN aberto com o servidor MCP ativo, e as de documentação usam um dump local do mapa (`Content/_Local/`, fora do Git).

## Documentação

Os documentos estão em `Content/Architecture/`, em português.

| Documento | Descrição |
| --- | --- |
| [INDEX.md](Content/Architecture/INDEX.md) | Porta de entrada: todas as quests, os scripts Verse e os sistemas globais. |
| [quest_test_automation.md](Content/Architecture/systems/quest_test_automation.md) | Suíte de testes E2E via MCP e Verse, com validação visual do HUD (M00 a M51). |
| [checkpoints_guards.md](Content/Architecture/systems/checkpoints_guards.md) | Regra de checkpoint, guardas do MAC, perseguições e segurança de NPC. |
| [cutscene_mode.md](Content/Architecture/systems/cutscene_mode.md) | Modo cutscene e visibilidade de cutscenes em multiplayer. |
| [skilled_interaction.md](Content/Architecture/systems/skilled_interaction.md) | Padrão dos minigames e a tabela de dificuldade. |
| [media/_build/README.md](docs/media/_build/README.md) | Como o banner, as capturas e o GIF deste README são gerados. |

## Equipe e créditos

O jogo foi feito em grupo. Aqui ficam registrados a minha atuação e as organizações envolvidas.

| Quem | Contribuição |
| --- | --- |
| **Bernardo Gara Perona** ([@beperona123](https://github.com/beperona123)) | Programação (Verse, principal), level design e parte do roteiro. |
| **Playtime Games** | Estúdio em que o jogo foi desenvolvido. |
| **Grupo [Nictheroy By Night](https://nictheroybynight.com.br/)** | Parceiro do projeto, com a campanha de RPG de *Vampiro: A Máscara* ambientada em Niterói. |

*Vampiro: A Máscara* é marca de seus respectivos detentores. Este projeto não é um produto oficial.

<!-- TODO(Bernardo): adicionar a seção "Licença" quando o arquivo LICENSE for definido (subissue #4). -->
