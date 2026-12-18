# Sistema · Teste Automatizado End-to-End de Quests

## Visão Geral
Sistema de validação automatizada de ponta a ponta que percorre toda a cadeia de missões principais do jogo (**M00** a **M51**), simulando a progressão espacial e de eventos do jogador, monitorando o HUD nativo do jogo e gerando capturas visuais da tela em resolução nativa (**1920×1080**) a partir do cliente Fortnite (`FortniteClient-Win64-Shipping.exe`).

## Componentes do Sistema

### 1. Núcleo em Verse (`quests_hud_device.verse`)
Hospedado no ator `Verse_Sys_QuestHUDManager` (classe `quest_hud_device`).

#### Propriedades de Diagnóstico / Teste:
| Propriedade | Tipo | Padrão | Função |
|---|---|---|---|
| `DiagAutoTestQuests` | `logic` | `false` | Habilita a execução automática da suíte de teste no início da rodada. **Obrigatório: SEMPRE `false` em produção.** |
| `DiagAutoTestDelay` | `float` | `45.0` | Tempo de espera (em segundos) no início da partida para permitir que as cutscenes iniciais (`CSD Intro` e `CSD TurnToNight`) terminem antes do início dos testes. |
| `DiagAutoTestStepDelay` | `float` | `2.5` | Intervalo entre a estabilização do HUD no objetivo e a conclusão do tracker. |
| `DiagAutoTestStartQuest`| `int` | `0` | Índice inicial de teste (padrão: 0 = M00). |
| `DiagAutoTestEndQuest` | `int` | `51` | Índice final de teste (padrão: 51 = M51). |

#### Fluxo de Execução por Quest (`ExecuteQuestTestStep`):
1. **Restauração de Visibilidade:** Chama `RestoreAfterModal(Player)` e `ShowHUDForAll()` para anular qualquer supressão residual de modal ou cinemática.
2. **Teleporte Espacial 3D:** Teleporta o personagem para as coordenadas do objetivo mapeadas em `GetQuestTestLocation(Step : int)` via `TeleportAllPlayers(Loc)` com ajuste recursivo de colisão vertical (`TryTeleportUpward`).
3. **Sincronização Visual:** Aguarda 1,0 s e emite no log:
   `[TEST_RUNNER] [STEP_READY_CAPTURE] Quest={Step} | CurrentQuest={CurrentMainQuestIndex}`
4. **Resolução de Contadores Especiais:**
   - **M42 (Baterias):** Incrementa a primeira bateria, aciona `Trig_M42_UpdateCounterHUD`, emite `Quest=42_BATTERY_1 | Progress=1/2`, incrementa a segunda bateria, aciona `Trig_M42_UpdateCounterHUD`, emite `Quest=42_BATTERY_2 | Progress=2/2` e conclui o tracker.
   - **Demais Quests:** Atribui e conclui o tracker correspondente (`QuestTrackers[Step].Complete(PlayerAgent)`), propagando a transição de HUD para `Step + 1`.

#### Tags Padronizadas de Log (`[QUEST_LOG]` e `[TEST_RUNNER]`):
- `[QUEST_LOG] [STARTED] QuestIndex={Index} | Title="{Title}" | Value={Val}/{Target}`
- `[QUEST_LOG] [UPDATED] QuestIndex={Index} | Progress={Val}/{Target}`
- `[QUEST_LOG] [COMPLETED] QuestIndex={Index} -> NextQuestIndex={NextIndex}`
- `[TEST_RUNNER] [INIT] Iniciando teste automatizado de ponta a ponta...`
- `[TEST_RUNNER] [STEP_START] Quest={Step}`
- `[TEST_RUNNER] [STEP_READY_CAPTURE] Quest={Step} | CurrentQuest={Index}`
- `[TEST_RUNNER] [FINISHED] Todos os passos de teste foram concluidos!`

---

### 2. Ferramenta de Orquestração (`tools/run_quest_automation.py`)
Script em Python acionado via terminal / MCP para rodar o ciclo completo:
1. Conecta ao MCP do UEFN (`http://127.0.0.1:8000/mcp`).
2. Configura as propriedades `DiagAutoTest*` no sub-objeto `quest_hud_device_0` do ator via `EditorToolset.ObjectToolset.SetProperties` e salva o level com `EditorToolset.LevelToolset.SaveCurrentLevel` (a sessão só enxerga o valor salvo).
3. Inicia a sessão (`SessionToolset.StartSession`) ou envia as alterações (`PushChanges`) e drena o buffer histórico de `GetVerseOutput` para que eventos passados não interfiram na rodada atual. O primeiro envio após alterar o level pode levar vários minutos (cook de conteúdo, estado `UpdatingContent`).
4. Reinicia a partida (`StopGame` → `StartGame`).
5. Aguarda o término das cutscenes iniciais e escuta os eventos `[STEP_READY_CAPTURE]`.
6. Para cada evento:
   - Foca a janela do Fortnite (`FortniteClient-Win64-Shipping.exe`).
   - Troca o desktop de execução da thread para a área de trabalho `default` (`SetThreadDesktop`).
   - Captura o frame de 1920×1080 via `ImageGrab` e salva em `_Local/screenshots/` (ou diretório especificado).
7. No bloco `finally`, **garante a restauração do estado limpo de produção**:
   - `DiagAutoTestQuests = false`
   - `DiagAutoSkip = false`
   - Salva o level (`SaveCurrentLevel`) e encerra a sessão (`StopSession`).

---

## Protocolo de Manutenção Obrigatório (Novas Quests / Alterações de Fluxo)

Sempre que uma nova quest for adicionada, removida ou tiver sua lógica de progressão alterada, **o agente ou desenvolvedor responsável DEVE atualizar este sistema**:

1. **Atualizar Mapeamento de Coordenadas:**
   Em `quests_hud_device.verse`, localize `GetQuestTestLocation(Step : int):vector3` e insira/ajuste a coordenada 3D exata do objetivo da nova quest.
   *Atenção:* Nunca coloque o ponto de teleporte dentro de mutator zones que iniciam cutscenes instantâneas sem controle, para evitar que o HUD seja ocultado antes do frame ser capturado.
2. **Atualizar Intervalo de Teste:**
   Ajuste `DiagAutoTestEndQuest` para cobrir o novo índice máximo de missões.
3. **Atualizar Quests com Sub-Metas / Contadores Dinâmicos:**
   Se a nova quest possuir contadores parciais (ex.: coletar 3 itens), adicione a rotina de incrementos e disparos do trigger correspondente dentro de `ExecuteQuestTestStep` (seguindo o modelo da Quest 42).
4. **Atualizar o Orquestrador Python:**
   Em `tools/run_quest_automation.py`, adicione o slug do título da nova missão na lista `QUEST_TITLES`.
5. **Executar a Validação:**
   Rode `python tools/run_quest_automation.py` e verifique visualmente os screenshots gerados.
6. **Verificação de Publicação:**
   Confirme que `DiagAutoTestQuests` e `DiagAutoSkip` estão com valor `false` no `Verse_Sys_QuestHUDManager`.

## Regressão Obrigatória de Reinício de Partida

O `quest_hud_device` rearma as assinaturas dos trackers em todo `RoundBeginEvent`. Isso é necessário porque
reiniciar a partida dentro da mesma sessão UEFN pode invalidar as assinaturas dos eventos dos trackers sem
executar novamente o `OnBegin` do HUD.

Como proteção para hot reload, `HideForModal` também executa o mesmo rearmamento idempotente durante a
cutscene inicial. Assim, uma instância Verse preservada por `StopSession`/`StartSession` não depende de um
novo `OnBegin` para recuperar a progressão.

Depois de qualquer alteração no ciclo de vida das quests, valide duas partidas consecutivas na mesma sessão:

1. Na primeira partida, conclua a M00 e confirme exatamente uma transição M00 -> M01.
2. Execute `StopGame` e `StartGame` sem encerrar a sessão UEFN.
3. Conclua novamente a M00 e confirme a mesma transição, sem callbacks duplicados ou salto para M02.
4. Confirme que o HUD responde à conclusão da M00 na segunda partida (os logs `[QDIAG]` de rearmamento foram removidos).
