# quests_hud_device.verse
Classe: `quest_hud_device` · Instância: `Verse_Sys_QuestHUDManager`
Usado em: todas as quests

## Faz
- **Inicialização:** no servidor da sessão o `OnBegin` deste device não é chamado. `EnsureStarted` faz a inicialização uma vez (assinaturas de jogador, `RoundBeginEvent`, `Trig_Sys_ExitCutsceneShowHUD` / `Trig_Sys_EnterCutsceneHideHUD`, trackers, `SkipToQuestButton`, HUD e modos de diagnóstico) e roda a partir do `OnBegin`, de `HideForModal`, `RefreshMainQuest` e `RestoreMainQuest`.
- `QuestTrackers[0..53]` + `QuestTexts` definem a **ordem** das quests principais. `SideQuestTrackers[0..4]` são as side quests (o HUD delas some depois da última).
- O HUD avança no `CompleteEvent` do tracker atual (tracker *i* concluído → mostra a quest *i+1*). **Quem atribui a próxima quest é o binding** `When Complete → próximo.Assign to All`, não o script.
- **Contador X/Y:** só atualiza no meio da quest se houver um trigger em `UpdateQuestCounterTrigger[i]`. Hoje são cinco:
  - [15] `PlanksAndToolsUpdateTrackerCounterTrigger` (M15: tábuas e ferramentas, X/5)
  - [26] `Trig_M26_UpdateCounterHUD` (M26: fusíveis, X/2)
  - [35] `Trig_M35_UpdateCounterHUD` (M35: rosas, X/3)
  - [44] `Trig_M42_UpdateCounterHUD` (M44: baterias de backup, X/2)
  - [53] `Trig_M53_UpdateCounterHUD` (M53: cruzes viradas no ritual, X/5)
- Dev e testes:
  - `SkipToQuestButton` + `QuestToSkipTo`: pulo manual por botão, com teleporte.
  - `DiagAutoSkip` + `QuestToSkipTo`: pulo automático com teleporte direto.
  - `DiagAutoTestQuests`: teste E2E das quests M00 a M53 (logs `[TEST_RUNNER]` e `[QUEST_LOG]`). Detalhes em [quest_test_automation.md](../systems/quest_test_automation.md).
  - Em versão publicada, `DiagAutoSkip` e `DiagAutoTestQuests` ficam `false`.
- Slots 0..53 de `QuestTrackers` e `QuestTexts` estão totalmente preenchidos.
## Expõe
| Função | Chamada por |
|---|---|
| `RefreshMainQuest(i)` | torch_manager (contador da M00) |
| `RestoreMainQuest(i)` | guard_area_device (reset para a M47) |
## Escuta
CompleteEvent do tracker atual · trigger de contador do slot atual · `Trig_Sys_ExitCutsceneShowHUD` / `Trig_Sys_EnterCutsceneHideHUD`
