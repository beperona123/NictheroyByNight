# M16 · "Repair the boat"
Tracker: `Tracker_M16_RepairBoatAndLeave` · QuestTrackers[16]
Prev: [M15_gather_planks_tools](M15_gather_planks_tools.md) · Next: [M17_find_way_off_beach](M17_find_way_off_beach.md)

**Como conclui:** `CSD RepairBoatAndLeave.OnStopped → Tracker_M16_RepairBoatAndLeave.Complete`.

**Passos do jogador:** no barco, "Repair Boat" (3 s) → cutscene: conserta o barco e sai → **todos os jogadores são teleportados para a praia**.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M15_GatherPlanksAndTools` When Complete → `Btn_M16_RepairBoat.Enable` | Libera o botão. |
| 2 | `Btn_M16_RepairBoat` — On Interact | Se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `CSD RepairBoatAndLeave.Play` · `PlayerCounter_M16_TeleportAllToBeach.Transmit For All Counted Players` · `Chkpt_M16_BeachArrival.Enable` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton dos itens **[6] Bucket, Hammer and Nails** e **[7] Wood Planks** (`UseItem` remove a pilha inteira). |
| 3 | `PlayerCounter_M16_TeleportAllToBeach` | Conta quem nasceu nos `SpawnPad_P0_Player1`, `SpawnPad_P0_Player2`, `SpawnPad_P0_Player3`, `SpawnPad_P0_Player4` ("Register Player" no spawn). No Transmit, para cada jogador: `Teleporter_M16_ToBeach.Teleport` + `Chkpt_M16_BeachArrival.Register` (padrão "todos os jogadores", ver memória all-players). Também é acionado pelo `Btn_Dev_SkipToBeach` (debug). |
| 4 | `CSD RepairBoatAndLeave` (`LS_FixBoatAndLeave`) — OnStopped | **Completa M16** · `Trig_Sys_ExitCutsceneShowHUD` · para `Audio_SFX_HeavyBreathing` · `Análise4.Submit` · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** os itens saem do inventário. O barco consertado aparece via **CSD**.
**Ao concluir:** `Tracker_M17_FindWayOffBeach.Assign to All`.

**Vampiro ao fundo:** a `CSD VampireWalkingBackground` (*Loop ON*) começa quando a **intro termina** (`CSD Intro.OnStopped → Play`) e fica em loop até o **fim desta quest** (`CSD RepairBoatAndLeave.OnStopped → Stop`). Corrigido em 2026-11-03: antes ela começava no susto `CSD VampireScareEyes2` e tinha uma ligação de Pause quebrada (evento "None").

