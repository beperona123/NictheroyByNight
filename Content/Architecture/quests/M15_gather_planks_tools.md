# M15 · "Gather planks and tools"
Tracker: `Tracker_M15_GatherPlanksAndTools` · QuestTrackers[15]
Prev: [M14_find_way_containers_area](M14_find_way_containers_area.md) · Next: [M16_repair_boat](M16_repair_boat.md)

**Como conclui:** contador, **target 5** = 4 tábuas + 1 kit de ferramentas. Cada botão faz `Tracker_M15_GatherPlanksAndTools.Increment Progress`.

**Passos do jogador:** coletar 4 tábuas ("Gather Wood", 1,5 s cada) e o balde com martelo e pregos ("Grab Tools", 1,5 s), em qualquer ordem.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M14_OpenBoardedFence` When Complete | Habilita os 5 botões. |
| 2 | `Btn_M15_CollectWoodPlank1`, `Btn_M15_CollectWoodPlank2`, `Btn_M15_CollectWoodPlank3`, `Btn_M15_CollectWoodPlank4` — On Interact | `Increment Progress` · se desliga · `PM_M15_HideWoodPlank1`, `PM_M15_HideWoodPlank2`, `PM_M15_HideWoodPlank3`, `PM_M15_HideWoodPlank4` (Hide Props) · `Audio_SFX_PickUpItem.Play` · `PlanksAndToolsUpdateTrackerCounterTrigger.Trigger` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButtons do item **[7] Wood Planks** (empilhável). |
| 3 | `Btn_M15_CollectRepairTools` — On Interact | `Increment Progress` · se desliga · `CSD GetRepairKit.Play` · `HUDMsg_M15_CollectedRepairTools.Show` · `Audio_SFX_PickUpItem.Play` · `PlanksAndToolsUpdateTrackerCounterTrigger.Trigger` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[6] Bucket, Hammer and Nails**. |
| 4 | `PlanksAndToolsUpdateTrackerCounterTrigger` | **[V]** `Verse_Sys_QuestHUDManager` `UpdateQuestCounterTrigger[15]`: atualiza o contador X/5 no HUD a cada coleta. |

**Como os itens somem:** tábuas via **Prop Manipulator** (`PM_M15_HideWoodPlank1`, `PM_M15_HideWoodPlank2`, `PM_M15_HideWoodPlank3`, `PM_M15_HideWoodPlank4`). Kit de ferramentas via **CSD** (`CSD GetRepairKit`).
**Ao concluir:** `Tracker_M16_RepairBoatAndLeave.Assign to All` · `Btn_M16_RepairBoat.Enable` · `Trig_M15_AllPlanksAndToolsCollected.Trigger` (só toca o som de pickup).

