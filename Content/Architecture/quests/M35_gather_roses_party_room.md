# M35 · "Gather roses in the party room"
Tracker: `Tracker_M35_GatherRoses` · QuestTrackers[35] · Counter: `Trig_M35_UpdateCounterHUD`
Prev: [M34_search_recipe_create_substance](M34_search_recipe_create_substance.md) · Next: [M36_pick_up_phoenix_feather](M36_pick_up_phoenix_feather.md)

**Como conclui:** Target **3**. Cada rosa faz `Tracker_M35_GatherRoses.Increment Progress` e dispara `Trig_M35_UpdateCounterHUD`.

**Passos do jogador:** coletar as 3 rosas vermelhas do salão de festas, em qualquer ordem. Cada uma vira o item **[10] Rose** (empilhável).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M34_FindWayToClearVines` When Complete | Habilita `Btn_M34_CollectRedRose1`, `Btn_M34_CollectRedRose2`, `Btn_M34_CollectRedRose3`. |
| 2 | `Btn_M34_CollectRedRose1`, `Btn_M34_CollectRedRose2`, `Btn_M34_CollectRedRose3` | Increment Progress · `Trig_M35_UpdateCounterHUD.Trigger` · se desabilitam · escondem a rosa (`PM_M34_HideRedRose1`, `PM_M34_HideRedRose2`, `PM_M34_HideRedRose3`). |
| 3 | `Trig_M35_UpdateCounterHUD` | **[V]** `Verse_Sys_QuestHUDManager` `UpdateQuestCounterTrigger[35]`: atualiza o contador `X/3` no HUD. |

**Como os itens somem:** Prop Manipulator `PM_M34_HideRedRose1`, `PM_M34_HideRedRose2`, `PM_M34_HideRedRose3`.
**Ao concluir:** `Tracker_M36_PickUpFeather.Assign to All` · habilita `Btn_M34_CollectAncientCageKey`.
**Scripts:** [quests_hud_device](../scripts/quests_hud_device.md), [inventory_manager_device](../scripts/inventory_manager_device.md).
