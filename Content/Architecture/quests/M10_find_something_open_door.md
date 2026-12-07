# M10 · "Find something to open the door"
Tracker: `Tracker_M10_FindHydraulicJack` · QuestTrackers[10]
Prev: [M09_open_garage_door](M09_open_garage_door.md) · Next: [M11_use_hidraulic_jack](M11_use_hidraulic_jack.md)

**Como conclui:** `Btn_M10_CollectHydraulicJack.On Interact → Tracker_M10_FindHydraulicJack.Complete`.

**Passos do jogador:** achar o macaco hidráulico → "Grab Hidraulic Jack ✋" (1 s).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M09_OpenPoweredGarageDoor` When Complete → `Btn_M10_CollectHydraulicJack.Enable` | Libera o botão. |
| 2 | `Btn_M10_CollectHydraulicJack` — On Interact | **Completa M10** · se desliga · `PM_M10_HideHydraulicJack.Hide Props` · `Audio_SFX_PickUpItem.Play` · `Accolades_Sys_XPRewards.Award`. |
| 3 | **[V]** `Verse_Sys_InventoryManager` | CollectButton do item **[1] Car Jack**. |

**Como os itens somem:** **Prop Manipulator** (`PM_M10_HideHydraulicJack`).
**Ao concluir:** `Tracker_M11_UseHydraulicJack.Assign to All` · `Btn_M11_UseHydraulicJack.Enable`.

