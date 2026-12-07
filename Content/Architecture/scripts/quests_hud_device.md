# quests_hud_device.verse
Classe: `quest_hud_device` · Instância: `Verse_Sys_QuestHUDManager`
Usado em: todas as quests

## Faz
- `QuestTrackers[0..51]` + `QuestTexts` definem a **ordem** das quests principais. `SideQuestTrackers[0..4]` são as side quests (o HUD delas some depois da última).
- O HUD avança no `CompleteEvent` do tracker atual (tracker *i* concluído → mostra a quest *i+1*). **Quem atribui a próxima quest é o binding** `When Complete → próximo.Assign to All`, não o script.
- **Contador X/Y:** só atualiza no meio da quest se houver um trigger em `UpdateQuestCounterTrigger[i]`. Hoje são seis:
  - [15] `PlanksAndToolsUpdateTrackerCounterTrigger` (M15: tábuas e ferramentas, X/5)
  - [26] `Trig_M26_UpdateCounterHUD` (M26: fusíveis, X/3)
  - [35] `Trig_M35_UpdateCounterHUD` (M35: ingredientes do elixir, X/5)
  - [42] `Trig_M42_UpdateCounterHUD` (M42: baterias de backup, X/2)
  - [49] `Trig_M49_UpdateCounterHUD` (M49: libertar os pais, X/2)
  - [51] `Trig_M51_UpdateCounterHUD` (M51: cruzes viradas no ritual, X/5)
- Dev & Automação de Testes:
  - `SkipToQuestButton` + `QuestToSkipTo` + teleporte manual via botão.
  - `DiagAutoSkip` + `QuestToSkipTo`: pulo automático com teleporte direto (usado em testes pontuais).
  - `DiagAutoTestQuests`: sistema automatizado de ponta a ponta que testa sequencialmente as 52 quests (M00 a M51) com teleporte às coordenadas mapeadas de cada objetivo, verificação do tracker e emissão de telemetria `[TEST_RUNNER]` para captura de telas via MCP (ver documentação completa em [quest_test_automation.md](../systems/quest_test_automation.md)).
  - **Convenção de Logs `[QUEST_LOG]`:**
    - `[STARTED] QuestIndex={i} | Title="{title}" | Value={Current}/{Target}`
    - `[UPDATED] QuestIndex={i} | Progress={Current}/{Target}`
    - `[COMPLETED] QuestIndex={i} -> NextQuestIndex={i+1}`
  - **Regra de Produção:** em versão final/publicada, tanto `DiagAutoSkip` quanto `DiagAutoTestQuests` DEVEM permanecer como `false`.
- Slots 0..51 de `QuestTrackers` e `QuestTexts` estão totalmente preenchidos.
## Expõe
| Função | Chamada por |
|---|---|
| `RefreshMainQuest(i)` | torch_manager (contador da M00) |
| `RestoreMainQuest(i)` | guard_area_device (reset para a M45) |
## Escuta
CompleteEvent do tracker atual · trigger de contador do slot atual · `Trig_Sys_ExitCutsceneShowHUD` / `Trig_Sys_EnterCutsceneHideHUD`
