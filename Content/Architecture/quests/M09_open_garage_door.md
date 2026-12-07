# M09 · "Open the garage door"
Tracker: `Tracker_M09_OpenPoweredGarageDoor` · QuestTrackers[9]
Prev: [M08_power_up_generator](M08_power_up_generator.md) · Next: [M10_find_something_open_door](M10_find_something_open_door.md)

**Como conclui:** `CSD GarageDoorStuck.OnStopped → Tracker_M09_OpenPoweredGarageDoor.Complete`.

**Passos do jogador:** com energia, "Open Garage Door" (3 s) → cutscene: o portão **emperra**, o que leva à M10.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M08_PowerUpGenerator` When Complete → `Btn_M09_OpenGarageDoorPowered.Enable` | Libera o botão. |
| 2 | `Btn_M09_OpenGarageDoorPowered` — On Interact | Se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `CSD GarageDoorStuck.Play` · `Audio_SFX_SwitchOrButton.Play` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `CSD GarageDoorStuck` (`LS_GarageDoorStuck`) — OnStopped | **Completa M9** · `Trig_Sys_ExitCutsceneShowHUD` · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M10_FindHydraulicJack.Assign to All` · `Btn_M10_CollectHydraulicJack.Enable`.

