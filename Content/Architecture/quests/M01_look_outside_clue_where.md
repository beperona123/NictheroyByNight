# M01 · "Look outside for a clue of where you are"
Tracker: `Tracker_M01_LookOutsideClue` · QuestTrackers[1]
Prev: [M00_find_something_light_way](M00_find_something_light_way.md) · Next: [M02_open_garage_door](M02_open_garage_door.md)

**Como conclui:** `CSD BrokenWall.OnStopped → Tracker_M01_LookOutsideClue.Complete`.

**Passos do jogador:** sair pela parede quebrada da garagem → entrar na `Zone_M01_BrokenWallTrigger` → assistir à cutscene da parede quebrada.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M00_LightTheWay` When Complete | Habilita `Zone_M01_BrokenWallTrigger` e `Trig_M01_StartBrokenWallCutscene` (os dois começam desligados). |
| 2 | `Zone_M01_BrokenWallTrigger` — On Player Entering Zone | `Trig_M01_StartBrokenWallCutscene.Trigger` · desliga a dica (`Timer Device FirstQuest.Disable`, `Beacon GarageWindow.Disable`) · `Análise.Submit` (analytics). |
| 3 | `Trig_M01_StartBrokenWallCutscene` — OnTriggered | `Trig_Sys_EnterCutsceneHideHUD` (entra em modo cutscene) · `CSD BrokenWall.Play` · desliga a própria zona · para `Audio_BGM_AmbienceMusic`. |
| 4 | `CSD BrokenWall` (`LS_BrokenWall`) — OnStopped | **Completa M1** · `Trig_Sys_ExitCutsceneShowHUD` · `Accolades_Sys_XPRewards.Award` · volta `Audio_BGM_AmbienceMusic` · **habilita `Btn_M02_FlipGarageSwitchNoPower`** (já deixa pronta a M2) · desliga o trigger. |

**Dica de tempo:** se ninguém entrar na zona em 10 min depois da intro, `Timer Device FirstQuest` acende o `Beacon GarageWindow` (ver Pré-jogo).
**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M02_TryGarageSwitch.Assign to All`.

