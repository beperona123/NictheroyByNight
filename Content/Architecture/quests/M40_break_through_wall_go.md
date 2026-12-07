# M40 · "Break through the wall and go down to the floor below"
Tracker: `Tracker_M40_SawThroughWoodWall` · QuestTrackers[40]
Prev: [M39_find_way_unlock_door](M39_find_way_unlock_door.md) · Next: [M41_check_servers_unlock_door](M41_check_servers_unlock_door.md)

**Como conclui:** `SI_M38_SawWoodBarricade.OnInteractSuccess → Tracker_M40_SawThroughWoodWall.Complete`.

**Passos do jogador:** examinar a barricada ("Inspect Barricade" → `HUDMsg_M38_WoodBarricadeHint`, dica) → pegar o serrote ("Take Saw" → `CSD PickUpSaw`) → "Saw Through the Planks" → minigame (padrão do servidor; 2 acertos).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M38_CollectHandSaw` (ligado desde o início) — On Interact | Se desliga · habilita `Btn_M38_SawWoodBarricade` e `SI_M38_SawWoodBarricade` · desliga `Btn_M38_InspectWoodBarricade` · `CSD PickUpSaw.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[24] Hand Saw**. |
| 2 | `Btn_M38_SawWoodBarricade` → `SI_M38_SawWoodBarricade` (padrão SI) | **Success:** **completa M40** · `PM_M38_HideBarricadePlankA`, `PM_M38_HideBarricadePlankB` (Hide Props) (a parede some) · `Trig_M38_ConsumeHandSawItem` (**[V]** usa o item **[24] Hand Saw**) |

**Como os itens somem:** o serrote some via **CSD** (`CSD PickUpSaw`). As tábuas da parede via **Prop Manipulator** (`PM_M38_HideBarricadePlankA`, `PM_M38_HideBarricadePlankB`).
**Ao concluir:** `Tracker_M41_HackServersToEscape.Assign to All` · `Btn_M39_HackServerTerminal` + `SI_M39_HackServerTerminal` → Enable.
