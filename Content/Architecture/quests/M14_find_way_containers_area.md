# M14 · "Find a way to the other side of the fence"
Tracker: `Tracker_M14_OpenBoardedFence` · QuestTrackers[14]
Prev: [M13_investigate_boat](M13_investigate_boat.md) · Next: [M15_gather_planks_tools](M15_gather_planks_tools.md)

**Como conclui:** `Btn_M14_RemoveGatePlanks.On Interact → Tracker_M14_OpenBoardedFence.Complete`.

**Passos do jogador:** achar o pé de cabra ("Pick Up Crowbar", 0,5 s) → no portão de tábuas, "Remove Planks" (3 s) → o portão abre.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M13_InvestigateBoat` When Complete → `Btn_M14_CollectCrowbar.Enable` | Libera o pé de cabra. |
| 2 | `Btn_M14_CollectCrowbar` — On Interact | Se desliga · `PM_M14_HideCrowbar.Hide Props` · **habilita `Btn_M14_RemoveGatePlanks`** · desliga `Btn_M13_InspectBoardedGate` · `Audio_SFX_PickUpItem.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[3] Crowbar**. |
| 3 | `Btn_M14_RemoveGatePlanks` — On Interact | **Completa M14** · se desliga · `Lock_M14_BoardedFenceGate` → **Unlock + Open** · `CSD RemovePlanks.Play` · `Audio_SFX_PlanksDrop.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[3] Crowbar**, que sai do inventário. |

**Como os itens somem:** pé de cabra via **Prop Manipulator** (`PM_M14_HideCrowbar`). As tábuas do portão via **CSD** (`CSD RemovePlanks`).
**Ao concluir:** `Tracker_M15_GatherPlanksAndTools.Assign to All` · habilita `Btn_M15_CollectWoodPlank1`, `Btn_M15_CollectWoodPlank2`, `Btn_M15_CollectWoodPlank3`, `Btn_M15_CollectWoodPlank4` e `Btn_M15_CollectRepairTools`.

Nota: a raiz da M14 não é o tracker anterior, e sim o `Btn_M14_CollectCrowbar` (o botão de remover só existe depois de pegar o pé de cabra).

